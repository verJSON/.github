"""Serve the committed OCI tag for one isolated, layerless Nexus pilot image."""
from __future__ import annotations

import base64
from hashlib import sha256
import hmac
from http.client import HTTPConnection, HTTPException
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from ipaddress import IPv4Address
import json
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
from threading import Thread
import time

from snapshot_gateway_completion import encode, sign_completion
from snapshot_publication import PublicationHeld, SnapshotPublicationStore
from snapshot_publication_service import Publisher, serve
from snapshot_receipt_inspect import ReceiptError, decode_receipt_json


MANIFEST = "application/vnd.oci.image.manifest.v1+json"
CONFIG = "application/vnd.oci.image.config.v1+json"
MAX_OBJECT = 65536
DIGEST = re.compile(r"sha256:[0-9a-f]{64}")
REPOSITORY = re.compile(r"[a-z0-9]+(?:[._/-][a-z0-9]+)*")
TAG = re.compile(r"[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}")


def basic(username: str, password: str) -> str:
    return "Basic " + base64.b64encode(f"{username}:{password}".encode()).decode("ascii")


def accepts_manifest(accept: str) -> bool:
    qualities = {}
    for entry in accept.split(","):
        media, *parameters = entry.split(";")
        quality = next((value.strip()[2:] for value in parameters if value.strip().startswith("q=")), "1")
        if re.fullmatch(r"(?:0(?:\.[0-9]{0,3})?|1(?:\.0{0,3})?)", quality):
            key = media.strip().lower()
            qualities[key] = max(qualities.get(key, 0), float(quality))
    return next((qualities[key] > 0 for key in (MANIFEST, "application/*", "*/*") if key in qualities), False)


class NexusImage:
    def __init__(self, host: str, port: int, repository: str, digest: str, authorization: str) -> None:
        if (not IPv4Address(host).is_private or type(port) is not int or not 1 <= port <= 65535
                or not REPOSITORY.fullmatch(repository) or not DIGEST.fullmatch(digest)):
            raise ValueError("invalid isolated Nexus image route")
        self.host, self.port = host, port
        self.path = f"/v2/{repository}"
        self.digest = digest
        self.authorization = authorization

    def _get(self, resource: str, digest: str, media_type: str) -> bytes:
        connection = HTTPConnection(self.host, self.port, timeout=5)
        try:
            connection.request("GET", f"{self.path}/{resource}/{digest}", headers={
                "Authorization": self.authorization, "Accept": media_type,
            })
            response = connection.getresponse()
            if response.status != 200 or response.getheader("Docker-Content-Digest") != digest:
                raise PublicationHeld("Nexus object is unavailable at the authorized digest")
            if resource == "manifests" and response.getheader("Content-Type", "").split(";")[0] != media_type:
                raise PublicationHeld("Nexus returned an unexpected manifest type")
            body = response.read(MAX_OBJECT + 1)
        finally:
            connection.close()
        if len(body) > MAX_OBJECT or "sha256:" + sha256(body).hexdigest() != digest:
            raise PublicationHeld("Nexus object bytes differ from the authorized digest")
        return body

    def manifest(self) -> tuple[bytes, str, int]:
        body = self._get("manifests", self.digest, MANIFEST)
        data = decode_receipt_json(body, max_bytes=MAX_OBJECT)
        if (not isinstance(data, dict) or data.get("schemaVersion") != 2
                or data.get("mediaType") != MANIFEST or data.get("layers") != []):
            raise PublicationHeld("Nexus pilot requires a layerless OCI manifest")
        config = data.get("config")
        if (not isinstance(config, dict) or config.get("mediaType") != CONFIG
                or not isinstance(config.get("digest"), str) or not DIGEST.fullmatch(config["digest"])
                or type(config.get("size")) is not int or not 0 < config["size"] <= MAX_OBJECT):
            raise PublicationHeld("Nexus manifest has an invalid image config")
        return body, config["digest"], config["size"]

    def blob(self, digest: str, size: int) -> bytes:
        body = self._get("blobs", digest, "application/octet-stream")
        if len(body) != size:
            raise PublicationHeld("Nexus config size differs from the authorized manifest")
        return body

    def check_staged(self) -> None:
        try:
            _, digest, size = self.manifest()
            self.blob(digest, size)
        except HTTPException as error:
            raise PublicationHeld("Nexus did not return a complete staged object") from error


class OCIReader:
    def __init__(self, publisher: Publisher, origin: NexusImage, tag: str, authorization: str) -> None:
        if not TAG.fullmatch(tag) or tag != publisher.delivery.snapshot_context["version"]:
            raise ValueError("OCI tag differs from the protected release version")
        if (publisher.delivery.subject_sha256 != origin.digest
                or publisher.delivery.subject_id != f"oci:{origin.path.removeprefix('/v2/')}@{origin.digest}"):
            raise ValueError("Nexus image differs from the protected delivery")
        self.publisher, self.origin, self.tag = publisher, origin, tag
        self.authorization = authorization.encode("ascii")

    def read(self, path: str, accept: str | None) -> tuple[bytes, str, str] | None:
        if not path.startswith(self.origin.path + "/"):
            return None
        resource, _, reference = path.removeprefix(self.origin.path + "/").partition("/")
        if resource == "manifests" and reference not in (self.tag, self.origin.digest):
            return None
        if resource not in ("manifests", "blobs") or (resource == "blobs" and not DIGEST.fullmatch(reference)):
            return None
        published = self.publisher.store.lookup(self.publisher.scope_text, self.publisher.payload)
        if published is None:
            return None
        if published["manifest"]["subjectSha256"] != self.origin.digest:
            raise PublicationHeld("committed subject differs from the protected route")
        if resource == "manifests" and accept is not None and not accepts_manifest(accept):
            raise LookupError("OCI manifest type is unacceptable")
        body, digest, size = self.origin.manifest()
        if resource == "manifests":
            return body, MANIFEST, self.origin.digest
        if reference == digest:
            return self.origin.blob(digest, size), "application/octet-stream", digest
        return None


class OCIRequest(BaseHTTPRequestHandler):
    timeout = 10

    def log_message(self, *_):
        pass

    def _reply(self, status, body=b"", media_type="application/json", digest=None):
        self.send_response(status)
        self.send_header("Docker-Distribution-API-Version", "registry/2.0")
        self.send_header("Cache-Control", "private, no-store")
        self.send_header("Content-Type", media_type)
        self.send_header("Content-Length", str(len(body)))
        if status == 401:
            self.send_header("WWW-Authenticate", 'Basic realm="snapshot-nonprod"')
        if digest is not None:
            self.send_header("Docker-Content-Digest", digest)
        self.end_headers()
        if self.command == "GET":
            self.wfile.write(body)

    def do_GET(self):
        presented = self.headers.get("Authorization", "").encode("latin-1")
        if not hmac.compare_digest(presented, self.server.reader.authorization):
            self._reply(401)
            return
        if self.path == "/v2/":
            self._reply(200, b"{}")
            return
        try:
            accepted = self.headers.get_all("Accept")
            resolved = self.server.reader.read(self.path, ",".join(accepted) if accepted else None)
        except LookupError:
            self._reply(406)
            return
        except (PublicationHeld, ReceiptError, OSError, HTTPException, sqlite3.Error):
            self._reply(503)
            return
        if resolved is None:
            self._reply(404)
            return
        self._reply(200, *resolved)

    do_HEAD = do_GET


def main(route: Path, state: Path, witness: Path, credentials: Path) -> None:
    config = json.loads((route / "oci.json").read_bytes())
    secrets = json.loads((credentials / "oci-reader").read_bytes())
    if (not re.fullmatch(r"[0-9a-f]{64}", secrets["gatewayPassword"])
            or not secrets["nexusPassword"] or secrets["nexusUser"] != "snapshot-1954-reader"):
        raise ValueError("invalid independent OCI reader credentials")
    origin = NexusImage(config["host"], config["port"], config["repository"], config["digest"],
                        basic(secrets["nexusUser"], secrets["nexusPassword"]))
    store = SnapshotPublicationStore(state / "publication.db", witness=witness)
    def check_staged_and_clock() -> None:
        origin.check_staged()
        sync = subprocess.run(["/usr/bin/timedatectl", "show", "-p", "NTPSynchronized", "--value"],
                              capture_output=True, timeout=3, check=True)
        if sync.stdout.strip() != b"yes":
            raise PublicationHeld("publication requires a synchronized clock")

    publisher = Publisher(route, state, credentials / "actors", store=store, check_staged=check_staged_and_clock)
    reader = OCIReader(publisher, origin, config["tag"], basic("reader", secrets["gatewayPassword"]))
    with ThreadingHTTPServer(("127.0.0.1", config["listenPort"]), OCIRequest) as server:
        server.reader = reader
        thread = Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            serve(route, state, credentials / "actors", publisher=publisher)
        finally:
            server.shutdown()
            thread.join()


def attest(route: Path, state: Path, witness: Path) -> None:
    protected = json.loads((route / "route.json").read_bytes())
    snapshot = protected["delivery"]["snapshot_context"]
    policy = protected["policy"]
    scope = [policy["repository_authority"], policy["repository_id"], f"refs/tags/{snapshot['version']}",
             policy["destination_id"]]
    store = SnapshotPublicationStore(state / "publication.db", witness=witness)
    outcome = store.lookup(encode(scope).decode("ascii"), protected["payloadSha256"])
    if outcome is None:
        raise PublicationHeld("gateway publication has not committed")
    key = sys.stdin.buffer.read(4097)
    if not 0 < len(key) <= 4096:
        raise PublicationHeld("gateway completion key is unavailable")
    print(sign_completion(outcome, key, now=int(time.time())))


if __name__ == "__main__":
    if len(sys.argv) == 4 and sys.argv[1] == "initialize":
        SnapshotPublicationStore.initialize_pilot(Path(sys.argv[2]), Path(sys.argv[3]))
    elif len(sys.argv) == 5 and sys.argv[1] == "attest":
        attest(*(Path(argument) for argument in sys.argv[2:]))
    elif len(sys.argv) == 5:
        main(*(Path(argument) for argument in sys.argv[1:]))
    else:
        raise SystemExit("usage: snapshot_oci_gateway.py ROUTE STATE WITNESS CREDENTIALS | initialize DATABASE WITNESS | attest ROUTE STATE WITNESS")
