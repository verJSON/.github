"""Run an isolated snapshot manifest publisher on an activated Unix socket."""
from __future__ import annotations

import base64
import binascii
from dataclasses import asdict
import hmac
import json
import os
from pathlib import Path
import socket
import socketserver
import sqlite3
import subprocess
import sys
import tempfile
import time

from snapshot_handoff import HandoffDelivery, HandoffPolicy, MAX_ENVELOPE_BYTES, verify_snapshot_handoff
from snapshot_publication import PublicationClaim, PublicationHeld, SnapshotPublicationStore
from snapshot_receipt_inspect import ReceiptError, decode_receipt_json


MAX_REQUEST_BYTES = 2 * MAX_ENVELOPE_BYTES


class Publisher:
    def __init__(self, route: Path, state: Path, credentials: Path, *, store=None, check_staged=None) -> None:
        self.route = route
        config = json.loads((route / "route.json").read_bytes())
        self.delivery = HandoffDelivery(**config["delivery"])
        self.policy = HandoffPolicy(**config["policy"], verify_signature=self.verify_signature)
        self.payload = config["payloadSha256"]
        self.scope = (
            self.policy.repository_authority, self.policy.repository_id,
            f"refs/tags/{self.delivery.snapshot_context['version']}", self.policy.destination_id,
        )
        self.scope_text = json.dumps(self.scope, separators=(",", ":"), ensure_ascii=True)
        self.actors = json.loads(credentials.read_bytes())
        if (
            len(self.actors) < 2 or len(set(self.actors.values())) != len(self.actors)
            or any(not isinstance(token, str) or len(token) != 64 or not token.isascii()
                   for token in self.actors.values())
            or "operator" not in self.actors
        ):
            raise ValueError("invalid publisher credentials")
        self.store = store if store is not None else SnapshotPublicationStore(state / "publication.db")
        self.check_staged = check_staged

    def verify_signature(self, frame: bytes, signature: bytes) -> bool:
        with tempfile.TemporaryDirectory() as temporary:
            message, detached = Path(temporary) / "message", Path(temporary) / "signature"
            message.write_bytes(frame)
            detached.write_bytes(signature)
            verified = subprocess.run(
                ["openssl", "pkeyutl", "-verify", "-rawin", "-pubin", "-inkey", str(self.route / "issuer-public.pem"),
                 "-in", str(message), "-sigfile", str(detached)],
                capture_output=True, timeout=10,
            )
        return verified.returncode == 0

    def authenticate(self, token: object) -> str:
        if isinstance(token, str) and token.isascii() and len(token) == 64:
            for actor, expected in self.actors.items():
                if hmac.compare_digest(token, expected):
                    return actor
        raise PermissionError("publisher authorization required")

    def claim_from_request(self, request: dict, actor: str) -> PublicationClaim:
        claim = request["claim"]
        generation, fence, payload = (claim[name] for name in ("generation", "fence", "payload"))
        if (
            any(type(value) is not int or not 0 < value < 2**63 for value in (generation, fence))
        ):
            raise ValueError("invalid publication claim")
        if payload != self.payload:
            raise PublicationHeld("claim differs from the protected receipt")
        return PublicationClaim(
            scope=self.scope_text, generation=generation, fence=fence, owner=actor, payload=payload,
        )

    def apply(self, request: object) -> dict | None:
        if not isinstance(request, dict):
            raise ValueError("publisher request must be an object")
        actor = self.authenticate(request.get("credential"))
        method = request["method"]
        if actor == "operator":
            if method == "policy":
                self.store.set_policy(
                    self.scope, revision=request["revision"], tag_object=request["tagObject"],
                    generation=request["generation"],
                )
                return None
            if method == "transfer":
                previous, replacement = request["previous"], request["replacement"]
                if previous not in self.actors or replacement not in self.actors or previous == "operator" or replacement == "operator":
                    raise ValueError("claim transfer requires two worker identities")
                claim = self.claim_from_request(request, previous)
                return asdict(self.store.advance_fence(claim, new_owner=replacement))
            raise PermissionError("operator is restricted to policy and claim administration")
        if method in ("claim", "deliver"):
            try:
                receipt = verify_snapshot_handoff(
                    base64.b64decode(request["envelope"], validate=True), delivery=self.delivery, policy=self.policy,
                    now=int(time.time()), repository=self.route / "snapshot.git",
                )
                if receipt.payload_sha256 != self.payload:
                    raise PublicationHeld("receipt differs from the protected payload")
                claim = self.store.claim(receipt, owner=actor)
                if method == "claim":
                    return asdict(claim)
                publication = self.publish(claim)
            except (PublicationHeld, ReceiptError):
                if method == "deliver":
                    print("Snapshot delivery held.", flush=True)
                raise
            print("Snapshot delivery committed or reconciled.", flush=True)
            return publication
        if method == "publish":
            return self.publish(self.claim_from_request(request, actor))
        if method == "reconcile":
            return self.store.reconcile(self.claim_from_request(request, actor))
        raise PermissionError("worker is restricted to publication and reconciliation")

    def publish(self, claim: PublicationClaim) -> dict:
        if self.check_staged is not None:
            self.check_staged()
        return self.store.publish(claim)


class RequestHandler(socketserver.StreamRequestHandler):
    timeout = 10

    def handle(self):
        try:
            data = self.rfile.readline(MAX_REQUEST_BYTES + 1)
            if not data.endswith(b"\n") or len(data) > MAX_REQUEST_BYTES:
                raise ValueError("invalid publisher request frame")
            request = decode_receipt_json(data, max_bytes=MAX_REQUEST_BYTES)
            response = {"result": self.server.publisher.apply(request)}
        except PermissionError:
            response = {"error": "unauthorized"}
        except (PublicationHeld, ReceiptError) as error:
            response = {"error": "held", "detail": str(error)}
        except (ValueError, KeyError, TypeError, binascii.Error):
            response = {"error": "invalid request"}
        except (OSError, sqlite3.Error, subprocess.SubprocessError):
            response = {"error": "unavailable"}
        try:
            self.wfile.write(json.dumps(response, separators=(",", ":")).encode() + b"\n")
        except (BrokenPipeError, ConnectionResetError):
            pass


def serve(route: Path, state: Path, credentials: Path, *, publisher=None) -> None:
    if os.environ.get("LISTEN_PID") != str(os.getpid()) or os.environ.get("LISTEN_FDS") != "1":
        raise RuntimeError("publisher requires an activated Unix socket")
    if publisher is None:
        publisher = Publisher(route, state, credentials)
    with socketserver.ThreadingUnixStreamServer("", RequestHandler, bind_and_activate=False) as server:
        server.socket.close()
        server.socket = socket.socket(fileno=3)
        if server.socket.family != socket.AF_UNIX or not server.socket.getsockopt(socket.SOL_SOCKET, socket.SO_ACCEPTCONN):
            raise RuntimeError("publisher requires an activated Unix listener")
        server.publisher = publisher
        server.serve_forever()


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: snapshot_publication_service.py ROUTE STATE CREDENTIAL_FILE")
    serve(*(Path(value) for value in sys.argv[1:]))
