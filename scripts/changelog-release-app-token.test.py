"""Semantic and mutation contract for release authorization App token minting."""

from __future__ import annotations

import copy
import hashlib
import pathlib
import sys

import yaml


ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import gen_app_client_id_guards
WORKFLOW = ROOT / ".github/workflows/changelog-release.yml"
TOKEN_ACTION = (
    "actions/create-github-app-token@"
    "bcd2ba49218906704ab6c1aa796996da409d3eb1"
)


def workflow_call(document: dict) -> dict:
    return document.get("on", document.get(True))["workflow_call"]


def validate(document: dict, raw: str) -> list[str]:
    problems: list[str] = []
    call = workflow_call(document)
    inputs = call.get("inputs") or {}
    secrets = call.get("secrets") or {}
    release = document["jobs"]["release"]
    steps = release.get("steps") or []
    mint = next((step for step in steps if step.get("id") == "release-app-token"), {})
    checkout = next(
        (step for step in steps if str(step.get("uses", "")).startswith("actions/checkout@")),
        {},
    )
    policy = next((step for step in steps if step.get("name") == "Require ordinary policy before snapshot authorization"), {})

    if document.get("permissions") != {"actions": "read", "contents": "read"}:
        problems.append("workflow GITHUB_TOKEN is not contents-read-only")
    if release.get("permissions") != {"contents": "read"}:
        problems.append("release-job GITHUB_TOKEN is not contents-read-only")
    if not (inputs.get("release_app_client_id") or {}).get("required"):
        problems.append("release_app_client_id is not required")
    if (
        not policy or not mint or steps.index(policy) >= steps.index(mint)
        or policy.get("if") != "inputs.require_snapshot_release_policy && github.repository_owner_id == '279365001'"
        or "continue-on-error" in policy
        or policy.get("env", {}).get("RELEASE_POLICY_READ_TOKEN") != "${{ secrets.SNAPSHOT_RELEASE_POLICY_READ_TOKEN }}"
        or 'rev-list --first-parent FETCH_HEAD | grep -Fx -- "$CONTRACT_REF"' not in policy.get("run", "")
        or "sha256sum --check --status" not in policy.get("run", "")
        or 'python3 -I "$policy_dir/snapshot_release_policy.py" --require-ordinary' not in policy.get("run", "")
    ):
        problems.append("protected snapshot policy must precede release-token minting")
    policy_script = policy.get("run", "")
    for name in ("snapshot_release_policy.py", "snapshot_receipt_inspect.py"):
        digest = hashlib.sha256((ROOT / "scripts" / name).read_bytes()).hexdigest()
        if f"{digest}  {name}" not in policy_script.splitlines():
            problems.append(f"protected snapshot policy must pin the exact {name} bytes")
    if secrets or not (inputs.get("release_environment") or {}).get("required"):
        problems.append("release must require an environment instead of forwarded App keys")
    if mint.get("uses") != TOKEN_ACTION:
        problems.append("token action pin changed")
    expected_inputs = {
        "client-id": "${{ inputs.release_app_client_id }}",
        "private-key": "${{ secrets.RELEASE_APP_PRIVATE_KEY }}",
        "owner": "${{ github.repository_owner }}",
        "repositories": "${{ github.event.repository.name }}",
        "permission-contents": "write",
    }
    if mint.get("with") != expected_inputs:
        problems.append("mint is not constrained to current-repository contents-write")
    if (checkout.get("with") or {}).get("token") != "${{ steps.release-app-token.outputs.token }}":
        problems.append("checkout does not persist the minted token")
    if "ORG_ADMIN_TOKEN" in raw or "secrets.push_token" in raw:
        problems.append("temporary broad release credential remains")
    try:
        problems.extend(gen_app_client_id_guards._guard_problems(WORKFLOW, raw))
    except gen_app_client_id_guards.GuardGenerationError as error:
        problems.append(str(error))
    return problems


def require_rejected(label: str, document: dict, raw: str) -> None:
    if not validate(document, raw):
        raise AssertionError(f"mutation survived: {label}")
    print(f"ok - rejects {label}")


def main() -> int:
    raw = WORKFLOW.read_text(encoding="utf-8")
    document = yaml.safe_load(raw)
    problems = validate(document, raw)
    if problems:
        print("FAIL - " + "; ".join(problems))
        return 1
    print("ok - release token is pinned and repository-scoped")

    call = workflow_call(document)
    release = document["jobs"]["release"]
    steps = release["steps"]
    mint_index = next(i for i, step in enumerate(steps) if step.get("id") == "release-app-token")
    checkout_index = next(
        i for i, step in enumerate(steps) if str(step.get("uses", "")).startswith("actions/checkout@")
    )

    mutations = []
    mutant = copy.deepcopy(document)
    mutable_steps = mutant["jobs"]["release"]["steps"]
    policy_index = next(i for i, step in enumerate(steps) if step.get("name") == "Require ordinary policy before snapshot authorization")
    mutable_steps.insert(mint_index, mutable_steps.pop(policy_index))
    mutations.append(("snapshot policy checked after the release token", mutant, raw))
    mutant = copy.deepcopy(document)
    policy_run = mutant["jobs"]["release"]["steps"][policy_index]
    policy_run["run"] = policy_run["run"].replace("rev-list --first-parent", "rev-list")
    mutations.append(("snapshot policy executes a side-branch contract", mutant, raw))

    mutant = copy.deepcopy(document)
    mutant["permissions"]["contents"] = "write"
    mutations.append(("a write-capable workflow GITHUB_TOKEN", mutant, raw))

    mutant = copy.deepcopy(document)
    mutant["jobs"]["release"]["permissions"]["contents"] = "write"
    mutations.append(("a write-capable release-job GITHUB_TOKEN", mutant, raw))

    mutable = copy.deepcopy(document)
    mutable["jobs"]["release"]["steps"][mint_index]["uses"] = "actions/create-github-app-token@v3"
    mutations.append(("a mutable token-action ref", mutable, raw))

    for key in ("owner", "repositories", "permission-contents"):
        mutant = copy.deepcopy(document)
        del mutant["jobs"]["release"]["steps"][mint_index]["with"][key]
        mutations.append((f"minting without {key}", mutant, raw))

    mutant = copy.deepcopy(document)
    mint_inputs = mutant["jobs"]["release"]["steps"][mint_index]["with"]
    mint_inputs["app-id"] = mint_inputs.pop("client-id")
    mutations.append(("the deprecated numeric app-id action input", mutant, raw))

    mutant = copy.deepcopy(document)
    mutant["jobs"]["release"]["steps"][mint_index]["with"]["permission-pull-requests"] = "write"
    mutations.append(("an extra App-token permission", mutant, raw))

    mutant = copy.deepcopy(document)
    mutant["jobs"]["release"]["steps"][checkout_index]["with"]["token"] = "${{ github.token }}"
    mutations.append(("checkout with GITHUB_TOKEN", mutant, raw))

    mutant = copy.deepcopy(document)
    workflow_call(mutant).setdefault("secrets", {})["push_token"] = {"required": True}
    mutations.append(("the temporary push_token secret", mutant, raw + "\nsecrets.push_token"))

    guardless = raw.replace(
        'if [[ ! "$APP_CLIENT_ID" =~ ^Iv[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.]{8,126}$ ]]; then',
        "if true; then",
        1,
    )
    mutations.append(("a missing App client ID guard", copy.deepcopy(document), guardless))

    for label, mutant, mutant_raw in mutations:
        require_rejected(label, mutant, mutant_raw)
    return 0


if __name__ == "__main__":
    sys.exit(main())
