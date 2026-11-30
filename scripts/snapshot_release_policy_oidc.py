"""Read snapshot release policy from a protected GitHub OIDC lane."""
from __future__ import annotations

from http.client import HTTPException
import os
import json
from pathlib import Path
import re
import sys
import time
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit
from urllib.request import Request, build_opener

if __name__ == "__main__" and sys.flags.isolated:
    sys.path.insert(0, str(Path(__file__).resolve().parent))

from snapshot_receipt_inspect import ReceiptError, decode_receipt_json
from snapshot_gateway_completion import require_frozen_tag, verify_completion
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


def token_field(document: object, field: str) -> str:
    value = document.get(field) if isinstance(document, dict) else None
    if not isinstance(value, str) or not re.fullmatch(r"[!-~]{1,8192}", value):
        raise ReleasePolicyHeld("protected credential response is invalid")
    return value


def protected_completion_binding(grant: dict, repository: int, version: str) -> dict:
    anchor = json.loads(Path(__file__).with_name("snapshot_completion_route.json").read_bytes())
    if "completion_policy" not in grant:
        if not re.fullmatch(r"refs/heads/test/1954-policy-broker-[a-z0-9-]+", os.environ.get("GITHUB_REF", "")):
            raise ReleasePolicyHeld("protected broker completion binding is required")
        return anchor
    binding = grant["completion_policy"]
    scope = ["https://github.com", str(repository), f"refs/tags/{version}", anchor["scope"][3]]
    if (not isinstance(binding, dict) or set(binding) != anchor.keys() - {"publicKey"}
            or binding["scope"] != scope or type(binding["ruleset"]) is not int
            or binding["ruleset"] < 1 or not isinstance(binding["ruleRevision"], str)
            or not isinstance(binding["tagObject"], str) or not re.fullmatch(r"[0-9a-f]{40}", binding["tagObject"])
            or any(not isinstance(binding[name], str) or not re.fullmatch(r"sha256:[0-9a-f]{64}", binding[name])
                   for name in ("payloadSha256", "subjectSha256"))
            or binding["subjectId"] != anchor["subjectId"].split("@", 1)[0] + "@" + binding["subjectSha256"]):
        raise ReleasePolicyHeld("protected broker completion binding is invalid")
    return binding | {"publicKey": anchor["publicKey"]}


def resolve_brokered_release_policy(
    repository: int, oidc_url: str, oidc_credential: str, *,
    phase: str | None = None, contract_ref: str = "", completion_request: tuple[str, str] | None = None,
) -> tuple[SnapshotReleaseMode, tuple[dict, int] | None]:
    if repository != DEMO_REPOSITORY_ID:
        raise ReleasePolicyHeld("repository has no admitted broker route")
    if phase is not None and phase not in PHASES:
        raise ReleasePolicyHeld("snapshot policy phase is invalid")
    if phase is not None and not re.fullmatch(r"[0-9a-f]{40}", contract_ref):
        raise ReleasePolicyHeld("snapshot policy contract is invalid")
    if completion_request is not None and (phase not in ("preflight", "publish") or not all(completion_request)):
        raise ReleasePolicyHeld("authenticated gateway completion and an explicit version are required")
    audience = DEMO_BROKER if phase is None else f"{DEMO_BROKER}/{phase}/{contract_ref}"
    try:
        _, body = request("GET", assertion_endpoint(oidc_url, audience), oidc_credential)
        assertion = token_field(decode_receipt_json(body, max_bytes=MAX_METADATA_BYTES), "value")
        _, body = request("POST", DEMO_BROKER, assertion)
        grant = decode_receipt_json(body, max_bytes=MAX_METADATA_BYTES)
        policy_token = token_field(grant, "token")
        try:
            def fetch(path: str) -> bytes:
                return request("GET", GITHUB_API + path, policy_token)[1]

            mode = resolve_release_policy(repository, api_get=fetch)
            if completion_request is None:
                return mode, None
            if mode is not SnapshotReleaseMode.AUTHENTICATED_HANDOFF:
                raise ReleasePolicyHeld("gateway completion requires current authenticated handoff policy")
            version, evidence = completion_request
            binding = protected_completion_binding(grant, repository, version)
            try:
                completion = verify_completion(evidence, binding, repository=str(repository), version=version,
                                               now=int(time.time()))
                rule = fetch(f"repos/verJSON/demo-repository/rulesets/{binding['ruleset']}")
                require_frozen_tag(decode_receipt_json(rule, max_bytes=MAX_METADATA_BYTES), binding)
            except ReceiptError as error:
                raise ReleasePolicyHeld(str(error)) from error
            return mode, completion
        finally:
            status, _ = request("DELETE", GITHUB_API + "installation/token", policy_token)
            if status != 204:
                raise ReleasePolicyHeld("GitHub did not accept policy-token revocation")
    except (OSError, ValueError, HTTPException, ReceiptError) as error:
        raise ReleasePolicyHeld("protected snapshot policy is unavailable") from error


def main() -> int:
    args = sys.argv[1:]
    if (not args or args[0] not in ("--require-ordinary", "--require-completion") or len(args) not in (1, 3)
            or (args[0] == "--require-completion" and (len(args) != 3 or args[1] not in ("preflight", "publish")))):
        print("Usage: snapshot_release_policy_oidc.py {--require-ordinary|--require-completion} [phase contract-ref]", file=sys.stderr)
        return 2
    repository = os.environ.get("GITHUB_REPOSITORY_ID", "")
    completion = args[0] == "--require-completion"
    try:
        if not re.fullmatch(r"[1-9][0-9]{0,18}", repository):
            raise ReleasePolicyHeld("dispatch repository ID is invalid")
        completion_request = None
        if completion:
            completion_request = (os.environ.get("RELEASE_VERSION", ""), os.environ.get("GATEWAY_COMPLETION", ""))
        mode, verified = resolve_brokered_release_policy(
            int(repository), os.environ.get("ACTIONS_ID_TOKEN_REQUEST_URL", ""),
            os.environ.get("ACTIONS_ID_TOKEN_REQUEST_TOKEN", ""),
            phase=args[1] if len(args) == 3 else None,
            contract_ref=args[2] if len(args) == 3 else "",
            completion_request=completion_request,
        )
        if verified is not None:
            snapshot, expires = verified
            with open(os.environ["GITHUB_OUTPUT"], "a", encoding="ascii") as output:
                output.write(f"tag_object={snapshot['tagObject']}\nsnapshot_commit={snapshot['snapshotCommit']}\n"
                             f"completion_expires={expires}\n")
        elif mode is not SnapshotReleaseMode.ORDINARY:
            raise ReleasePolicyHeld("repository requires authenticated downstream completion")
    except (ReleasePolicyHeld, ReceiptError, OSError, ValueError, KeyError) as error:
        print(f"Release policy held: {error}", file=sys.stderr)
        return 1
    print(mode.value)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
