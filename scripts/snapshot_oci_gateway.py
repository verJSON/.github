"""Serve the committed OCI tag for one isolated Nexus image."""
from __future__ import annotations

import base64
from collections.abc import Iterator
from contextlib import ExitStack, closing, contextmanager, suppress
from hashlib import sha256
import hmac
from http.client import HTTPConnection, HTTPException
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from io import BytesIO
from ipaddress import IPv4Address
import json
from pathlib import Path
import re
from socket import SHUT_RDWR, socket
import sqlite3
import subprocess
import sys
from tempfile import TemporaryFile
from threading import BoundedSemaphore, Thread, Timer
import time
from typing import BinaryIO

from snapshot_gateway_completion import encode, sign_completion
from snapshot_publication import PublicationHeld, SnapshotPublicationStore
from snapshot_publication_service import Publisher, serve
from snapshot_receipt_inspect import ReceiptError, decode_receipt_json


MANIFEST = "application/vnd.oci.image.manifest.v1+json"
CONFIG = "application/vnd.oci.image.config.v1+json"
LAYER_TYPES = frozenset("application/vnd.oci.image.layer.v1.tar" + suffix for suffix in ("", "+gzip", "+zstd"))
MAX_OBJECT = 65536
MAX_LAYER_BYTES = 2 * 1024**3
MAX_IMAGE_BYTES = 4 * 1024**3
ORIGIN_READ_SECONDS = 120
ORIGIN_IDLE_SECONDS = 5
ORIGIN_DEADLINE_MESSAGE = "Nexus object verification exceeded its deadline"
CLIENT_SEND_SECONDS = 120
BLOB_TRANSFERS = 4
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


def _origin_remaining(deadline: float) -> float:
    remaining = deadline - time.monotonic()
    if remaining <= 0:
        raise PublicationHeld(ORIGIN_DEADLINE_MESSAGE)
    return remaining


def _interrupt_origin(connected: socket) -> None:
    with suppress(OSError):
        connected.shutdown(SHUT_RDWR)


class NexusImage:
    def __init__(self, host: str, port: int, repository: str, digest: str, authorization: str, *,
                 max_layer_bytes: int = 0, max_image_bytes: int = 0) -> None:
        if (not isinstance(host, str) or not IPv4Address(host).is_private
                or type(port) is not int or not 1 <= port <= 65535
                or not REPOSITORY.fullmatch(repository) or not DIGEST.fullmatch(digest)):
            raise ValueError("invalid isolated Nexus image route")
        if (type(max_layer_bytes) is not int or not 0 <= max_layer_bytes <= MAX_LAYER_BYTES
                or type(max_image_bytes) is not int or not 0 <= max_image_bytes <= MAX_IMAGE_BYTES
                or bool(max_layer_bytes) != bool(max_image_bytes) or max_layer_bytes > max_image_bytes):
            raise ValueError("invalid protected Nexus image limits")
        self.host, self.port = host, port
        self.path = f"/v2/{repository}"
        self.digest = digest
        self.authorization = authorization
        self.max_layer_bytes, self.max_image_bytes = max_layer_bytes, max_image_bytes
        self.blob_slots = BoundedSemaphore(BLOB_TRANSFERS)

    def _download(self, resource: str, digest: str, media_type: str, limit: int,
                  target: BinaryIO | None, deadline: float) -> int:
        connect_timeout = min(ORIGIN_IDLE_SECONDS, _origin_remaining(deadline))
        checksum = sha256()
        size = 0
        try:
            with closing(HTTPConnection(self.host, self.port, timeout=connect_timeout)) as connection, ExitStack() as exchange:
                connection.connect()
                connected = connection.sock
                if connected is None:
                    raise PublicationHeld("Nexus origin socket is unavailable")
                # HTTPConnection can detach this socket while a response still reads from it.
                watchdog = Timer(_origin_remaining(deadline), _interrupt_origin, (connected,))
                watchdog.daemon = True
                exchange.callback(watchdog.cancel)
                watchdog.start()

                connected.settimeout(min(ORIGIN_IDLE_SECONDS, _origin_remaining(deadline)))
                connection.request("GET", f"{self.path}/{resource}/{digest}", headers={
                    "Authorization": self.authorization, "Accept": media_type,
                })
                connected.settimeout(min(ORIGIN_IDLE_SECONDS, _origin_remaining(deadline)))
                response = exchange.enter_context(closing(connection.getresponse()))
                if response.status != 200 or response.getheader("Docker-Content-Digest") != digest:
                    raise PublicationHeld("Nexus object is unavailable at the authorized digest")
                if resource == "manifests" and response.getheader("Content-Type", "").split(";")[0] != media_type:
                    raise PublicationHeld("Nexus returned an unexpected manifest type")
                while True:
                    connected.settimeout(min(ORIGIN_IDLE_SECONDS, _origin_remaining(deadline)))
                    chunk = response.read1(min(MAX_OBJECT, limit - size + 1))
                    if not chunk:
                        break
                    size += len(chunk)
                    if size > limit:
                        raise PublicationHeld("Nexus object exceeds its authorized size")
                    checksum.update(chunk)
                    if target is not None:
                        target.write(chunk)
                _origin_remaining(deadline)
        except (OSError, HTTPException) as error:
            if time.monotonic() >= deadline:
                raise PublicationHeld(ORIGIN_DEADLINE_MESSAGE) from error
            raise
        if "sha256:" + checksum.hexdigest() != digest:
            raise PublicationHeld("Nexus object bytes differ from the authorized digest")
        return size

    def _get(self, resource: str, digest: str, media_type: str, deadline: float) -> bytes:
        with BytesIO() as body:
            self._download(resource, digest, media_type, MAX_OBJECT, body, deadline)
            return body.getvalue()

    @staticmethod
    def _descriptor(value: object, media_types: frozenset[str], maximum: int) -> tuple[str, int]:
        if (not isinstance(value, dict) or not isinstance(value.get("mediaType"), str)
                or value["mediaType"] not in media_types or "urls" in value or "data" in value
                or not isinstance(value.get("digest"), str) or not DIGEST.fullmatch(value["digest"])
                or type(value.get("size")) is not int or not 0 < value["size"] <= maximum):
            raise PublicationHeld("Nexus manifest has an unauthorized OCI descriptor")
        return value["digest"], value["size"]

    def manifest(self, *, deadline: float | None = None) -> tuple[bytes, dict[str, int]]:
        if deadline is None:
            deadline = time.monotonic() + ORIGIN_READ_SECONDS
        body = self._get("manifests", self.digest, MANIFEST, deadline)
        data = decode_receipt_json(body, max_bytes=MAX_OBJECT)
        if (not isinstance(data, dict) or type(data.get("schemaVersion")) is not int or data["schemaVersion"] != 2
                or data.get("mediaType") != MANIFEST or not isinstance(data.get("layers"), list)
                or "artifactType" in data or "subject" in data):
            raise PublicationHeld("Nexus route requires a single OCI image manifest")
        config_digest, config_size = self._descriptor(data.get("config"), frozenset({CONFIG}), MAX_OBJECT)
        descriptors = {config_digest: config_size}
        size = config_size
        for layer in data["layers"]:
            layer_digest, layer_size = self._descriptor(layer, LAYER_TYPES, self.max_layer_bytes)
            if layer_digest == config_digest or descriptors.setdefault(layer_digest, layer_size) != layer_size:
                raise PublicationHeld("Nexus manifest has conflicting OCI descriptors")
            size += layer_size
        if self.max_image_bytes and size > self.max_image_bytes:
            raise PublicationHeld("Nexus manifest exceeds its protected image size")
        return body, descriptors

    def _verify_blob(self, digest: str, size: int, target: BinaryIO | None, deadline: float) -> None:
        actual = self._download("blobs", digest, "application/octet-stream", size, target, deadline)
        if actual != size:
            raise PublicationHeld("Nexus blob size differs from the authorized manifest")

    @contextmanager
    def blob(self, digest: str, size: int, *, include_body: bool, deadline: float) -> Iterator[BinaryIO | None]:
        if not self.blob_slots.acquire(blocking=False):
            raise PublicationHeld("Nexus blob transfer capacity reached")
        try:
            # Keep the request slot through delivery to bound aggregate temporary disk use.
            with ExitStack() as files:
                body = files.enter_context(TemporaryFile()) if include_body else None
                self._verify_blob(digest, size, body, deadline)
                if body is not None:
                    body.seek(0)
                yield body
        finally:
            self.blob_slots.release()

    def check_staged(self) -> None:
        if not self.blob_slots.acquire(blocking=False):
            raise PublicationHeld("Nexus blob transfer capacity reached")
        try:
            deadline = time.monotonic() + ORIGIN_READ_SECONDS
            _, descriptors = self.manifest(deadline=deadline)
            for digest, size in descriptors.items():
                self._verify_blob(digest, size, None, deadline)
        except HTTPException as error:
            raise PublicationHeld("Nexus did not return a complete staged object") from error
        finally:
            self.blob_slots.release()


class OCIReader:
    def __init__(self, publisher: Publisher, origin: NexusImage, tag: str, authorization: str) -> None:
        if not TAG.fullmatch(tag) or tag != publisher.delivery.snapshot_context["version"]:
            raise ValueError("OCI tag differs from the protected release version")
        if (publisher.delivery.subject_sha256 != origin.digest
                or publisher.delivery.subject_id != f"oci:{origin.path.removeprefix('/v2/')}@{origin.digest}"):
            raise ValueError("Nexus image differs from the protected delivery")
        self.publisher, self.origin, self.tag = publisher, origin, tag
        self.authorization = authorization.encode("ascii")

    @contextmanager
    def read(
        self, path: str, accept: str | None, *, include_body: bool = True,
    ) -> Iterator[tuple[int, str, str, BinaryIO | None] | None]:
        if not path.startswith(self.origin.path + "/"):
            yield None
            return
        resource, _, reference = path.removeprefix(self.origin.path + "/").partition("/")
        if resource == "manifests" and reference not in (self.tag, self.origin.digest):
            yield None
            return
        if resource not in ("manifests", "blobs") or (resource == "blobs" and not DIGEST.fullmatch(reference)):
            yield None
            return
        published = self.publisher.store.lookup(self.publisher.scope_text, self.publisher.payload)
        if published is None:
            yield None
            return
        if published["manifest"]["subjectSha256"] != self.origin.digest:
            raise PublicationHeld("committed subject differs from the protected route")
        if resource == "manifests" and accept is not None and not accepts_manifest(accept):
            raise LookupError("OCI manifest type is unacceptable")
        deadline = time.monotonic() + ORIGIN_READ_SECONDS
        body, descriptors = self.origin.manifest(deadline=deadline)
        if resource == "manifests":
            with BytesIO(body) as stream:
                yield len(body), MANIFEST, self.origin.digest, stream if include_body else None
        elif reference in descriptors:
            with self.origin.blob(reference, descriptors[reference], include_body=include_body, deadline=deadline) as stream:
                yield descriptors[reference], "application/octet-stream", reference, stream
        else:
            yield None


class OCIRequest(BaseHTTPRequestHandler):
    timeout = 10

    def log_message(self, *_):
        pass

    def _reply(self, status, body=b"", media_type="application/json", digest=None, size=None):
        self.send_response(status)
        self.send_header("Docker-Distribution-API-Version", "registry/2.0")
        self.send_header("Cache-Control", "private, no-store")
        self.send_header("Content-Type", media_type)
        self.send_header("Content-Length", str(len(body) if size is None else size))
        if status == 401:
            self.send_header("WWW-Authenticate", 'Basic realm="snapshot-nonprod"')
        if digest is not None:
            self.send_header("Docker-Content-Digest", digest)
        self.end_headers()
        if self.command == "GET":
            self.wfile.write(body)

    def _bound_send_timeout(self, deadline: float) -> None:
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            raise TimeoutError("OCI client send deadline elapsed")
        self.connection.settimeout(min(self.timeout, remaining))

    def _reply_verified(self, size: int, media_type: str, digest: str, stream: BinaryIO | None) -> None:
        deadline = time.monotonic() + CLIENT_SEND_SECONDS
        try:
            self._bound_send_timeout(deadline)
            self._reply(200, media_type=media_type, digest=digest, size=size)
            if stream is not None:
                while chunk := stream.read(MAX_OBJECT):
                    self._bound_send_timeout(deadline)
                    self.wfile.write(chunk)
        except (TimeoutError, BrokenPipeError, ConnectionResetError):
            self.close_connection = True

    def do_GET(self):
        presented = self.headers.get("Authorization", "").encode("latin-1")
        if not hmac.compare_digest(presented, self.server.reader.authorization):
            self._reply(401)
            return
        if self.path == "/v2/":
            self._reply(200, b"{}")
            return
        with ExitStack() as resources:
            try:
                accepted = self.headers.get_all("Accept")
                resolved = resources.enter_context(self.server.reader.read(
                    self.path, ",".join(accepted) if accepted else None, include_body=self.command == "GET",
                ))
            except LookupError:
                self._reply(406)
                return
            except (PublicationHeld, ReceiptError, OSError, HTTPException, sqlite3.Error):
                self._reply(503)
                return
            if resolved is None:
                self._reply(404)
                return
            self._reply_verified(*resolved)

    do_HEAD = do_GET


def main(route: Path, state: Path, witness: Path, credentials: Path) -> None:
    config = json.loads((route / "oci.json").read_bytes())
    secrets = json.loads((credentials / "oci-reader").read_bytes())
    username = config.get("nexusUser", "snapshot-1954-reader")
    if (not re.fullmatch(r"[0-9a-f]{64}", secrets["gatewayPassword"])
            or not isinstance(username, str) or not re.fullmatch(r"[A-Za-z0-9_.-]{1,128}", username)
            or not isinstance(secrets["nexusPassword"], str) or not secrets["nexusPassword"]
            or secrets["nexusUser"] != username):
        raise ValueError("invalid independent OCI reader credentials")
    origin = NexusImage(config["host"], config["port"], config["repository"], config["digest"],
                        basic(username, secrets["nexusPassword"]),
                        max_layer_bytes=config.get("maxLayerBytes", 0), max_image_bytes=config.get("maxImageBytes", 0))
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
