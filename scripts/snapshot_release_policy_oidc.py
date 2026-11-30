"""Read snapshot release policy from a protected GitHub OIDC lane."""
from __future__ import annotations

from http.client import HTTPException
import os
from pathlib import Path
import re
import sys
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit
from urllib.request import Request, build_opener

if __name__ == "__main__" and sys.flags.isolated:
    sys.path.insert(0, str(Path(__file__).resolve().parent))

from snapshot_receipt_inspect import ReceiptError, decode_receipt_json
from snapshot_release_policy import (
    MAX_METADATA_BYTES,
    ReleasePolicyHeld,
    SnapshotReleaseMode,
    _NoRedirect,
    resolve_release_policy,
)


GITHUB_API = "https://api.github.com/"
DEMO_REPOSITORY_ID = 1281540063
DEMO_BROKER = "https://nonprod.snapshot.verjson.com/v1/policy-token"
PHASES = ("preflight", "snapshot", "publish")
GITHUB_OIDC_HOST = re.compile(
    r"(?:pipelines[a-z0-9-]*|run-actions-[0-9]+-azure-[a-z0-9]+(?:-[a-z0-9]+)*)\.actions\.githubusercontent\.com"
)


def assertion_endpoint(url: str, audience: str) -> str:
    parsed = urlsplit(url)
    host = parsed.hostname or ""
    if (parsed.scheme != "https" or parsed.netloc != host or parsed.fragment
            or not (host == "token.actions.githubusercontent.com" or GITHUB_OIDC_HOST.fullmatch(host))):
        raise ReleasePolicyHeld("GitHub OIDC request endpoint is invalid")
    query = parse_qsl(parsed.query, keep_blank_values=True)
    if any(name == "audience" for name, _ in query):
        raise ReleasePolicyHeld("GitHub OIDC request endpoint already sets an audience")
    query.append(("audience", audience))
    return urlunsplit(parsed._replace(query=urlencode(query)))


def request(method: str, url: str, bearer: str) -> tuple[int, bytes]:
    if not re.fullmatch(r"[!-~]{1,8192}", bearer):
        raise ReleasePolicyHeld("protected request credential is invalid")
    req = Request(url, method=method, headers={
        "Authorization": "Bearer " + bearer, "Accept": "application/json",
        "Cache-Control": "no-cache",
    })
    with build_opener(_NoRedirect()).open(req, timeout=15) as result:
        return result.status, result.read(MAX_METADATA_BYTES + 1)


def token_field(body: bytes, field: str) -> str:
    result = decode_receipt_json(body, max_bytes=MAX_METADATA_BYTES)
    value = result.get(field) if isinstance(result, dict) else None
    if not isinstance(value, str) or not re.fullmatch(r"[!-~]{1,8192}", value):
        raise ReleasePolicyHeld("protected credential response is invalid")
    return value


def resolve_brokered_release_policy(
    repository: int, oidc_url: str, oidc_credential: str, *,
    phase: str | None = None, contract_ref: str = "",
) -> SnapshotReleaseMode:
    if repository != DEMO_REPOSITORY_ID:
        raise ReleasePolicyHeld("repository has no admitted broker route")
    if phase is not None and phase not in PHASES:
        raise ReleasePolicyHeld("snapshot policy phase is invalid")
    if phase is not None and not re.fullmatch(r"[0-9a-f]{40}", contract_ref):
        raise ReleasePolicyHeld("snapshot policy contract is invalid")
    audience = DEMO_BROKER if phase is None else f"{DEMO_BROKER}/{phase}/{contract_ref}"
    try:
        _, body = request("GET", assertion_endpoint(oidc_url, audience), oidc_credential)
        assertion = token_field(body, "value")
        _, grant = request("POST", DEMO_BROKER, assertion)
        policy_token = token_field(grant, "token")
        try:
            def fetch(path: str) -> bytes:
                return request("GET", GITHUB_API + path, policy_token)[1]

            return resolve_release_policy(repository, api_get=fetch)
        finally:
            status, _ = request("DELETE", GITHUB_API + "installation/token", policy_token)
            if status != 204:
                raise ReleasePolicyHeld("GitHub did not accept policy-token revocation")
    except (OSError, ValueError, HTTPException, ReceiptError) as error:
        raise ReleasePolicyHeld("protected snapshot policy is unavailable") from error


def main() -> int:
    args = sys.argv[1:]
    if args[:1] != ["--require-ordinary"] or len(args) not in (1, 3):
        print("Usage: snapshot_release_policy_oidc.py --require-ordinary [phase contract-ref]", file=sys.stderr)
        return 2
    repository = os.environ.get("GITHUB_REPOSITORY_ID", "")
    try:
        if not re.fullmatch(r"[1-9][0-9]{0,18}", repository):
            raise ReleasePolicyHeld("dispatch repository ID is invalid")
        mode = resolve_brokered_release_policy(
            int(repository), os.environ.get("ACTIONS_ID_TOKEN_REQUEST_URL", ""),
            os.environ.get("ACTIONS_ID_TOKEN_REQUEST_TOKEN", ""),
            phase=args[1] if len(args) == 3 else None,
            contract_ref=args[2] if len(args) == 3 else "",
        )
        if mode is not SnapshotReleaseMode.ORDINARY:
            raise ReleasePolicyHeld("repository requires authenticated downstream completion")
    except ReleasePolicyHeld as error:
        print(f"Release policy held: {error}", file=sys.stderr)
        return 1
    print(mode.value)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
