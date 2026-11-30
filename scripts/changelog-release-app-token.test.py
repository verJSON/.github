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
WRAPPER = WORKFLOW.with_name("changelog-snapshot-policy.yml")
POLICY = WORKFLOW.with_name("snapshot-release-policy.yml")
TOKEN_ACTION = (
    "actions/create-github-app-token@"
    "bcd2ba49218906704ab6c1aa796996da409d3eb1"
)
POLICY_ATTEMPT = "snapshot_policy_attempt"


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
    if document.get("permissions") != {"actions": "read", "contents": "read"}:
        problems.append("workflow GITHUB_TOKEN is not contents-read-only")
    if release.get("permissions") != {"contents": "read"}:
        problems.append("release-job GITHUB_TOKEN is not contents-read-only")
    if not (inputs.get("release_app_client_id") or {}).get("required"):
        problems.append("release_app_client_id is not required")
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
    attempt_guard = {
        "name": "Require snapshot policy from this attempt",
        "if": "inputs.snapshot_policy_attempt != '' && inputs.snapshot_policy_attempt != github.run_attempt",
        "run": "echo '::error::Snapshot policy must be checked again. Re-run all jobs or dispatch a new release.'\nexit 1\n",
    }
    if (inputs.get(POLICY_ATTEMPT, {}).get("default") != ""
            or attempt_guard not in steps or not mint or steps.index(attempt_guard) >= steps.index(mint)):
        problems.append("snapshot policy must belong to this attempt before minting")
    try:
        problems.extend(gen_app_client_id_guards._guard_problems(WORKFLOW, raw))
    except gen_app_client_id_guards.GuardGenerationError as error:
        problems.append(str(error))
    return problems



def validate_snapshot_policy(wrapper: dict, policy: dict, inputs: dict) -> list[str]:
    inputs = {name: value for name, value in inputs.items() if name != POLICY_ATTEMPT}
    jobs = wrapper.get("jobs") or {}
    expected_policy = {
        "uses": "./.github/workflows/snapshot-release-policy.yml",
        "permissions": {"id-token": "write"},
        "with": {"phase": "snapshot", "contract_ref": "${{ inputs.contract_ref }}"},
    }
    expected_release = {
        "needs": "policy",
        "uses": "./.github/workflows/changelog-release.yml",
        "permissions": {"actions": "read", "contents": "read"},
        "secrets": "inherit",
        "with": {name: "${{ inputs." + name + " }}" for name in inputs} | {
            POLICY_ATTEMPT: "${{ needs.policy.outputs.checked_attempt || 'missing' }}",
        },
    }
    problems = []
    if (wrapper.get("permissions") != {} or workflow_call(wrapper) != {"inputs": inputs}
            or jobs != {"policy": expected_policy, "release": expected_release}):
        problems.append("snapshot policy must succeed before the release App key can be accessed")
    policy_jobs = policy.get("jobs") or {}
    check = policy_jobs.get("check") or {}
    steps = check.get("steps") or []
    if (policy.get("permissions") != {} or set(policy_jobs) != {"check"}
            or set(check) != {"name", "runs-on", "timeout-minutes", "permissions", "steps", "outputs"}
            or check.get("runs-on") != "ubuntu-24.04" or check.get("permissions") != {"id-token": "write"}
            or len(steps) != 2):
        return problems + ["snapshot OIDC must be confined to the protected GitHub-hosted policy job"]
    step = steps[0]
    code = step.get("run", "")
    env = {"CONTRACT_REF": "${{ inputs.contract_ref }}", "POLICY_PHASE": "${{ inputs.phase }}",
           "REQUIRE_COMPLETION": "${{ inputs.require_completion }}", "GATEWAY_COMPLETION": "${{ inputs.gateway_completion }}",
           "RELEASE_VERSION": "${{ inputs.release_version }}"}
    if (set(step) != {"name", "id", "if", "shell", "env", "run"} or step.get("id") != "policy"
            or step.get("if") != "github.repository_owner_id == '279365001' || inputs.require_completion"
            or step.get("env") != env or 'python3 -I -' not in code
            or "sha256(content).hexdigest() != expected" not in code or "NoRedirect()" not in code
            or 'mode = "--require-completion" if os.environ["REQUIRE_COMPLETION"] == "true" else "--require-ordinary"' not in code
            or 'mode, phase, ref' not in code):
        problems.append("snapshot policy must run only the pinned broker client")
    if (steps[1] != {"name": "Record the checked run attempt", "id": "attempt", "shell": "bash",
                     "run": "printf 'number=%s\\n' \"$GITHUB_RUN_ATTEMPT\" >> \"$GITHUB_OUTPUT\""}
            or check.get("outputs") != {"checked_attempt": "${{ steps.attempt.outputs.number }}",
                                         "tag_object": "${{ steps.policy.outputs.tag_object }}",
                                         "snapshot_commit": "${{ steps.policy.outputs.snapshot_commit }}",
                                         "completion_expires": "${{ steps.policy.outputs.completion_expires }}"}
            or workflow_call(policy).get("outputs") != {
                "checked_attempt": {"value": "${{ jobs.check.outputs.checked_attempt }}"},
                "tag_object": {"value": "${{ jobs.check.outputs.tag_object }}"},
                "snapshot_commit": {"value": "${{ jobs.check.outputs.snapshot_commit }}"},
                "completion_expires": {"value": "${{ jobs.check.outputs.completion_expires }}"},
            }):
        problems.append("policy success must attest this GitHub run attempt")
    for name in ("snapshot_release_policy_oidc.py", "snapshot_release_policy.py", "snapshot_receipt_inspect.py",
                 "snapshot_gateway_completion.py", "snapshot_completion_route.json"):
        digest = hashlib.sha256((ROOT / "scripts" / name).read_bytes()).hexdigest()
        if f'"{name}": "{digest}"' not in code:
            problems.append(f"protected snapshot policy must pin the exact {name} bytes")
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
    wrapper = yaml.safe_load(WRAPPER.read_text())
    policy = yaml.safe_load(POLICY.read_text())
    problems = validate_snapshot_policy(wrapper, policy, call["inputs"])
    if problems:
        print("FAIL - " + "; ".join(problems))
        return 1
    unguarded = copy.deepcopy(wrapper)
    del unguarded["jobs"]["release"]["needs"]
    assert "must succeed before" in "; ".join(validate_snapshot_policy(unguarded, policy, call["inputs"]))
    forwarded = copy.deepcopy(wrapper)
    forwarded["jobs"]["release"]["permissions"]["id-token"] = "write"
    assert "must succeed before" in "; ".join(validate_snapshot_policy(forwarded, policy, call["inputs"]))
    unhashed = copy.deepcopy(policy)
    policy_step = unhashed["jobs"]["check"]["steps"][0]
    policy_step["run"] = policy_step["run"].replace("sha256(content).hexdigest()", "unchecked")
    assert "only the pinned broker client" in "; ".join(validate_snapshot_policy(wrapper, unhashed, call["inputs"]))
    stale = copy.deepcopy(document)
    guard = next(step for step in stale["jobs"]["release"]["steps"]
                 if step.get("name") == "Require snapshot policy from this attempt")
    guard["if"] = "false"
    assert "must belong to this attempt" in "; ".join(validate(stale, raw))
    print("ok - snapshot policy is isolated and precedes the release App job")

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
