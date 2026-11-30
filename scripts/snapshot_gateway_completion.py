"""Sign and verify short-lived evidence of an authoritative gateway commit."""
from __future__ import annotations

import base64
import binascii
from datetime import datetime
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

from snapshot_receipt_inspect import ReceiptError, decode_receipt, decode_receipt_json


LIMIT = 8192
LIFETIME = 900
DOMAIN = b"verjson-snapshot-gateway-completion-v1\n"


def encode(value: object) -> bytes:
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=True).encode("ascii")


def unbase(value: str) -> bytes:
    try:
        decoded = base64.b64decode(value, validate=True)
        if base64.b64encode(decoded).decode("ascii") == value:
            return decoded
    except (ValueError, TypeError, binascii.Error):
        pass
    raise ReceiptError("gateway completion encoding is invalid")


def sign_completion(outcome: dict, key: bytes, *, now: int) -> str:
    payload = encode({"issuedAt": now, "outcome": outcome})
    with tempfile.TemporaryDirectory(prefix="completion-sign-") as directory:
        root = Path(directory)
        (root / "key").write_bytes(key)
        (root / "message").write_bytes(DOMAIN + payload)
        signature = subprocess.run(
            ["openssl", "pkeyutl", "-sign", "-rawin", "-inkey", str(root / "key"), "-in", str(root / "message")],
            check=True, capture_output=True, timeout=10,
        ).stdout
    encoded = base64.b64encode(encode({"payload": base64.b64encode(payload).decode("ascii"),
                                      "signature": base64.b64encode(signature).decode("ascii")}))
    if len(encoded) > LIMIT:
        raise ReceiptError("gateway completion is too large")
    return encoded.decode("ascii")


def verify_completion(evidence: str, policy: dict, *, repository: str, version: str, now: int) -> tuple[dict, int]:
    scope = policy["scope"]
    if scope[:3] != ["https://github.com", repository, f"refs/tags/{version}"] or not version:
        raise ReceiptError("workflow repository or version has no protected gateway route")
    if not evidence or len(evidence) > LIMIT:
        raise ReceiptError("authenticated gateway completion is required")
    envelope = decode_receipt_json(unbase(evidence), max_bytes=LIMIT)
    if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
        raise ReceiptError("gateway completion envelope is invalid")
    payload, signature = unbase(envelope["payload"]), unbase(envelope["signature"])
    with tempfile.TemporaryDirectory(prefix="completion-verify-") as directory:
        root = Path(directory)
        (root / "key").write_text(policy["publicKey"], encoding="ascii")
        (root / "message").write_bytes(DOMAIN + payload)
        (root / "signature").write_bytes(signature)
        verified = subprocess.run(
            ["openssl", "pkeyutl", "-verify", "-rawin", "-pubin", "-inkey", str(root / "key"),
             "-in", str(root / "message"), "-sigfile", str(root / "signature")],
            capture_output=True, timeout=10,
        )
    if verified.returncode:
        raise ReceiptError("gateway completion signature is invalid")
    body = decode_receipt_json(payload, max_bytes=LIMIT)
    if (not isinstance(body, dict) or set(body) != {"issuedAt", "outcome"}
            or type(body["issuedAt"]) is not int or not body["issuedAt"] <= now < body["issuedAt"] + LIFETIME):
        raise ReceiptError("gateway completion is stale or issued in the future")
    result = body["outcome"]
    if (not isinstance(result, dict) or set(result) != {"manifest", "committedAt"}
            or type(result["committedAt"]) is not int or not 0 < result["committedAt"] <= body["issuedAt"]):
        raise ReceiptError("gateway did not attest a committed publication")
    manifest = result["manifest"]
    if not isinstance(manifest, dict) or set(manifest) != {
        "operationId", "publicationScope", "payloadSha256", "snapshot", "subjectId", "subjectSha256",
    }:
        raise ReceiptError("gateway publication fields are invalid")
    expected = {
        "publicationScope": scope,
        "operationId": "sha256:" + hashlib.sha256(encode(scope)).hexdigest(),
        "payloadSha256": policy["payloadSha256"],
        "subjectId": policy["subjectId"],
        "subjectSha256": policy["subjectSha256"],
    }
    if any(manifest[field] != value for field, value in expected.items()):
        raise ReceiptError("gateway publication does not match protected scope, receipt and subject")
    snapshot = decode_receipt(encode(manifest["snapshot"]))
    if (snapshot["repositoryId"] != repository or snapshot["version"] != version
            or snapshot["tagObject"] != policy["tagObject"]):
        raise ReceiptError("gateway completion does not bind the protected immutable tag")
    return snapshot, body["issuedAt"] + LIFETIME


def require_frozen_tag(ruleset: object, policy: dict) -> None:
    """Pin the rule revision at which an administrator verified the empty bypass list."""
    try:
        conditions = ruleset["conditions"]["ref_name"]
        updated = datetime.fromisoformat(ruleset["updated_at"])
        expected = datetime.fromisoformat(policy["ruleRevision"])
        if (ruleset["id"] == policy["ruleset"] and ruleset["target"] == "tag"
                and ruleset["enforcement"] == "active" and updated == expected
                and ruleset.get("bypass_actors", []) == [] and conditions["exclude"] == []
                and policy["scope"][2] in conditions["include"]
                and {rule["type"] for rule in ruleset["rules"]} == {"update", "deletion"}):
            return
    except (KeyError, TypeError, ValueError):
        pass
    raise ReceiptError("protected tag ruleset no longer matches the admitted revision")
