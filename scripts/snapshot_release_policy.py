"""Resolve explicit GitHub organization policy for a snapshot release caller."""
from __future__ import annotations

from collections.abc import Callable
from enum import Enum
from http.client import HTTPException
import os
from pathlib import Path
import re
import sys
from urllib.request import HTTPRedirectHandler, Request, build_opener

if __name__ == "__main__" and sys.flags.isolated:
    sys.path.insert(0, str(Path(__file__).resolve().parent))

from snapshot_receipt_inspect import ReceiptError, decode_receipt_json


PROPERTY = "verjson-snapshot-release"
ORGANIZATION = "verJSON"
ORGANIZATION_ID = 279365001
MAX_METADATA_BYTES = 256 * 1024


class SnapshotReleaseMode(str, Enum):
    ORDINARY = "ordinary"
    AUTHENTICATED_HANDOFF = "authenticated-handoff"


class ReleasePolicyHeld(Exception):
    """The release cannot proceed without explicit protected policy."""


def resolve_release_policy(repository_id: int, *, api_get: Callable[[str], bytes]) -> SnapshotReleaseMode:
    """Classify the immutable dispatch repository using authenticated GitHub reads."""
    if type(repository_id) is not int or not 0 < repository_id < 2**63:
        raise ReleasePolicyHeld("invalid dispatch repository ID")

    def fetch(path: str) -> dict:
        try:
            data = decode_receipt_json(api_get(path), max_bytes=MAX_METADATA_BYTES)
        except (OSError, HTTPException, ReceiptError) as error:
            raise ReleasePolicyHeld("authenticated GitHub policy read failed") from error
        if not isinstance(data, dict):
            raise ReleasePolicyHeld("invalid GitHub policy response")
        return data

    schema_path = f"orgs/{ORGANIZATION}/properties/schema/{PROPERTY}"
    schema = fetch(schema_path)
    allowed = schema.get("allowed_values")
    if (
        schema.get("property_name") != PROPERTY or schema.get("source_type") != "organization"
        or schema.get("value_type") != "single_select"
        or schema.get("values_editable_by") != "org_actors" or schema.get("required") is not False
        or schema.get("default_value") is not None
        or not isinstance(allowed, list) or not all(isinstance(value, str) for value in allowed)
        or sorted(allowed) != sorted(mode.value for mode in SnapshotReleaseMode)
    ):
        raise ReleasePolicyHeld("GitHub property schema does not establish explicit organization control")
    repository = fetch(f"repositories/{repository_id}")
    owner = repository.get("owner")
    if (
        type(repository.get("id")) is not int or repository["id"] != repository_id or not isinstance(owner, dict)
        or type(owner.get("id")) is not int or owner["id"] != ORGANIZATION_ID or owner.get("type") != "Organization"
    ):
        raise ReleasePolicyHeld("GitHub policy repository differs from the authorized organization or dispatch")
    properties = repository.get("custom_properties")
    mode = properties.get(PROPERTY) if isinstance(properties, dict) else None
    try:
        resolved = SnapshotReleaseMode(mode)
    except ValueError as error:
        raise ReleasePolicyHeld("repository has no explicit snapshot release classification") from error
    if fetch(schema_path) != schema:
        raise ReleasePolicyHeld("GitHub property schema changed during resolution")
    return resolved


class _NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def main() -> int:
    repository = os.environ.get("GITHUB_REPOSITORY_ID", "")
    token = os.environ.get("RELEASE_POLICY_READ_TOKEN", "")
    args = sys.argv[1:]
    if args not in ([], ["--require-ordinary"]):
        print("Usage: snapshot_release_policy.py [--require-ordinary]", file=sys.stderr)
        return 2
    if not re.fullmatch(r"[1-9][0-9]{0,18}", repository) or not re.fullmatch(r"[!-~]{1,1024}", token):
        print("Release policy held: invalid immutable repository ID or protected policy read credential", file=sys.stderr)
        return 1
    opener = build_opener(_NoRedirect())

    def fetch(path: str) -> bytes:
        request = Request("https://api.github.com/" + path, headers={
            "Authorization": "Bearer " + token, "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28",
        })
        with opener.open(request, timeout=15) as response:
            return response.read(MAX_METADATA_BYTES + 1)

    try:
        mode = resolve_release_policy(int(repository), api_get=fetch)
        if args and mode is not SnapshotReleaseMode.ORDINARY:
            raise ReleasePolicyHeld("repository requires authenticated downstream completion")
    except ReleasePolicyHeld as error:
        print(f"Release policy held: {error}", file=sys.stderr)
        return 1
    print(mode.value)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
