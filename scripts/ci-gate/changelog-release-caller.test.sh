#!/usr/bin/env bash
# Contract tests for the generated release caller
# (`scripts/gen-changelog-caller.sh release-node`, Verjson/.github#463/#464/#465).
#
# The release caller was the one adopter file the generator did not emit, so
# every adopter hand-copied it from a sibling and every defect in the copied
# shape reached ~21 repositories by inheritance. All three defects fire only on a
# real dispatch, and the first symptom of each is a burned version number: a
# tagged, changelog-bearing commit on ruleset-protected `main` with nothing
# published, recoverable by neither re-dispatch.
#
# Two kinds of assertion, because neither alone is evidence:
#
#   1. `check_shape` reads the emitted YAML structurally and is re-run against a
#      table of mutations, each of which breaks exactly one invariant. A guard
#      that no mutation kills is a guard that cannot fail.
#   2. The verify job's guards are EXECUTED — extracted from the emitted YAML and
#      run against stubs — because a release guard that is only grepped for has
#      never been observed to say "no".
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
gen="$root/scripts/gen-changelog-caller.sh"
sha="$(git -C "$root" rev-parse HEAD)"
fails=0

pass() { printf 'ok   - %s\n' "$1"; }
fail() { printf 'FAIL - %s\n' "$1"; fails=$((fails + 1)); }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

python3 -c 'import yaml' 2>/dev/null \
  || { echo "FAIL - PyYAML is required to check the emitted release caller"; exit 1; }

release="$tmp/release.yml"
if bash "$gen" release-node "$sha" >"$release" 2>"$tmp/gen.err"; then
  pass "release-node mode emits a file"
else
  fail "release-node mode failed: $(cat "$tmp/gen.err")"
  echo "$fails test(s) failed."
  exit 1
fi

# --- the shape checker, and the mutation table that proves it can fail --------

cat >"$tmp/check_shape.py" <<'PY'
"""Assert the invariants #463/#464/#465 exist to establish.

Structural, not textual: a grep for `needs: verify` passes on a file where the
key sits under the wrong job, and that is precisely the mistake the hand-copied
shape made with `runner:`.
"""
import re
import sys

import yaml

path = sys.argv[1]
raw = open(path, encoding="utf-8").read()
doc = yaml.safe_load(raw)
problems = []


def bad(message):
    problems.append(message)


# `on` is the YAML 1.1 boolean True once parsed, which is a footgun worth
# spelling out rather than tripping over.
triggers = doc.get("on", doc.get(True))
if not isinstance(triggers, dict):
    bad("the workflow declares no mapping of triggers")
    triggers = {}
if set(triggers) != {"workflow_dispatch"}:
    bad(
        "triggers are %r; a release states the version it cuts and is never "
        "derived from a merge (ADR 0038, ADR 0060)" % sorted(triggers)
    )
inputs = (triggers.get("workflow_dispatch") or {}).get("inputs") or {}
version_input = inputs.get("version") or {}
if version_input.get("required") is not False or version_input.get("default") != "":
    bad("workflow_dispatch must make `version` optional with an empty default")
if (inputs.get("prefix") or {}).get("default") != "v":
    bad("workflow_dispatch does not default the independent release prefix to `v`")
for receipt_input in ("expected_head", "selector_digest"):
    if (inputs.get(receipt_input) or {}).get("default") != "":
        bad("workflow_dispatch does not expose empty-default `%s`" % receipt_input)
if (inputs.get("component") or {}).get("default") != "":
    bad("workflow_dispatch does not expose an empty-default `component` input")

jobs = doc.get("jobs") or {}
for name in ("verify", "snapshot", "publish"):
    if name not in jobs:
        bad("no `%s` job" % name)
if problems:
    print("\n".join(problems))
    sys.exit(1)

verify, snapshot, publish = jobs["verify"], jobs["snapshot"], jobs["publish"]

header, trigger_separator, _ = raw.partition("\non:")
header_warning = """# The verification suite runs after package.json has been stamped to the
# dispatched version. Its expected version must be read dynamically from
# package.json; never assert a hardcoded version literal. This order is
# intentional: the suite verifies the exact package metadata that will ship."""
if not trigger_separator or header_warning not in header:
    bad("the stamped-version warning is not inside the generated header before `on:` (#862)")


def needs_of(job):
    value = job.get("needs") or []
    return [value] if isinstance(value, str) else list(value)


# #463/#464. The snapshot push is atomic and irreversible; anything that can say
# "no" has to have said it already.
if "verify" not in needs_of(snapshot):
    bad("`snapshot` does not declare `needs: verify`, so the irreversible "
        "snapshot can run before anything has verified the tree (#463, #464)")
if set(needs_of(publish)) != {"verify", "snapshot"}:
    bad("`publish` must depend on both verify and snapshot for restart-safe publication")
if "always()" not in str(publish.get("if") or ""):
    bad("`publish` does not run after a deliberately skipped existing snapshot")
if str(snapshot.get("if") or "") != "needs.verify.outputs.selected == 'true' && needs.verify.outputs.snapshot-exists != 'true'":
    bad("`snapshot` does not skip empty selections and verified existing immutable snapshots")
verify_outputs = verify.get("outputs") or {}
if verify_outputs.get("selected") != "${{ steps.release-version.outputs.selected }}":
    bad("`verify` does not expose the resolved selection state")
if verify_outputs.get("version") != "${{ steps.release-version.outputs.version }}":
    bad("`verify` does not expose the resolved release version")
if verify_outputs.get("selection-digest") != "${{ steps.release-version.outputs.selection-digest }}":
    bad("`verify` does not expose the resolved selection digest")
if verify_outputs.get("snapshot-exists") != "${{ steps.release-state.outputs.snapshot-exists }}":
    bad("`verify` does not expose the restart-safe snapshot state")
resume_checkouts = [
    step for step in verify.get("steps") or []
    if step.get("uses", "").startswith("actions/checkout@")
    and (step.get("with") or {}).get("ref") == "${{ steps.release-version.outputs.version }}"
]
if len(resume_checkouts) != 1 or str(resume_checkouts[0].get("if") or "") != "steps.release-version.outputs.selected == 'true' && steps.release-state.outputs.snapshot-exists == 'true'":
    bad("`verify` does not switch to the existing tagged snapshot before resumed verification")

uses = snapshot.get("uses", "")
match = re.fullmatch(
    r"verJSON/\.github/\.github/workflows/changelog-release\.yml@([0-9a-f]{40})", uses
)
if not match:
    bad("`snapshot` does not call changelog-release.yml at an immutable "
        "40-character commit; it uses %r" % uses)
else:
    with_ = snapshot.get("with") or {}
    if with_.get("contract_ref") != match.group(1):
        bad("`snapshot` passes contract_ref %r but calls the workflow at %s"
            % (with_.get("contract_ref"), match.group(1)))
    if with_.get("component") != "${{ inputs.component }}":
        bad("`snapshot` does not pass the selected component stream")
    if with_.get("prefix") != "${{ inputs.prefix }}":
        bad("`snapshot` does not pass the selected release namespace")
    if with_.get("selection_digest") != "${{ needs.verify.outputs.selection-digest }}":
        bad("`snapshot` does not pass the resolved selection digest")

# #465(2). One release, one pool. The expression is compared, not merely
# required: two different expressions that happen to resolve identically today
# are the drift that hid this defect until a lane migration moved one half.
with_ = snapshot.get("with") or {}
runner = str(with_.get("runner") or "").strip()
if not runner:
    bad("`snapshot` passes no explicit `runner:`, so changelog-release.yml "
        "routes it by its own default while this caller's jobs route by "
        "another — on a private repository the snapshot half then queues "
        "silently on hosted runners (#465)")
else:
    expr = re.fullmatch(r"\$\{\{(.*)\}\}", runner, re.S)
    snapshot_pool = expr.group(1).strip() if expr else None
    if snapshot_pool is None:
        bad("`snapshot` runner %r is not a single expression" % runner)
    for name, job in (("verify", verify),):
        runs_on = str(job.get("runs-on") or "").strip()
        inner = re.fullmatch(r"\$\{\{\s*fromJSON\((.*)\)\s*\}\}", runs_on, re.S)
        pool = inner.group(1).strip() if inner else None
        if pool != snapshot_pool:
            bad("`%s` routes on %r but `snapshot` routes on %r; the two halves "
                "of one release must share one pool (#465)" % (name, pool, snapshot_pool))

GITHUB_TOKEN = re.compile(
    r"\$\{\{\s*(secrets\.GITHUB_TOKEN|github\.token)\s*\}\}", re.I
)


def steps_of(job):
    return job.get("steps") or []


cache_steps = [
    step for step in steps_of(verify)
    if step.get("name") == "Prepare job-scoped changelog tool cache"
]
if (
    len(cache_steps) != 1
    or not steps_of(verify)
    or steps_of(verify)[0] is not cache_steps[0]
    or "if" in cache_steps[0]
    or "continue-on-error" in cache_steps[0]
    or cache_steps[0].get("run") != 'echo "VERJSON_CHANGELOG_TOOL_CACHE=$RUNNER_TEMP/verjson-changelog-tools" >> "$GITHUB_ENV"'
):
    bad("`verify` does not export a job-writable runner.temp cache before repository steps (#630)")

head_receipts = [
    step for step in steps_of(verify)
    if step.get("name") == "Bind a proposer dispatch to its exact derived head"
]
if len(head_receipts) != 1:
    bad("`verify` does not contain exactly one exact-head proposer guard")
else:
    head_receipt = head_receipts[0]
    receipt_env = head_receipt.get("env") or {}
    receipt_run = str(head_receipt.get("run") or "")
    if receipt_env.get("EXPECTED_HEAD") != "${{ inputs.expected_head }}":
        bad("the proposer guard does not read expected_head")
    if receipt_env.get("COMPONENT") != "${{ inputs.component }}":
        bad("the proposer guard does not preserve component selection for its preview command")
    if receipt_env.get("CONTRACT_REF") != (snapshot.get("with") or {}).get("contract_ref"):
        bad("the proposer preview does not use the canonical contract pin")
    if receipt_env.get("DEFAULT_BRANCH") != "${{ github.event.repository.default_branch }}":
        bad("the proposer guard does not name the default branch in its re-dispatch command")
    if receipt_env.get("FRAGMENTS") != "${{ inputs.fragments }}":
        bad("the proposer guard does not preserve fragment selection for its preview command")
    if receipt_env.get("PREFIX") != "${{ inputs.prefix }}":
        bad("the proposer guard does not preserve the version prefix for its preview command")
    if receipt_env.get("SELECTOR_DIGEST") != "${{ inputs.selector_digest }}":
        bad("the proposer guard does not bind selector_digest with expected_head")
    if '"$GITHUB_SHA" != "$EXPECTED_HEAD"' not in receipt_run:
        bad("the proposer guard does not fail a mutable-branch TOCTOU head change")
    if "GITHUB_WORKFLOW_REF" not in receipt_run or "printf -v dispatch_command" not in receipt_run:
        bad("the proposer guard does not print an exact workflow re-dispatch command")
    for preview_piece in (
        'git -C "$repo_root" rev-parse HEAD',
        'rev-parse --is-shallow-repository',
        'status --porcelain --untracked-files=all',
        'contents/scripts/changelog.py?ref=$2',
        '>"$preview_dir/changelog.py"',
        'python3 -I "$preview_dir/changelog.py"',
        '--repo-root "$repo_root"',
    ):
        if preview_piece not in receipt_run:
            bad(f"the release-plan preview does not pin its source tree and contract: {preview_piece}")
    if any(command in receipt_run for command in ("git clone", "git fetch", "git checkout")):
        bad("the local preview must not introduce repository materialization into the workflow job")
    if "printf -v preview_command" not in receipt_run:
        bad("the proposer guard does not print a reproducible release-plan preview command")
    for dispatch_input in (
        '"version=$INPUT_VERSION"',
        '"prefix=$PREFIX"',
        '"component=$COMPONENT"',
        '"fragments=$FRAGMENTS"',
        '"selector_digest=$SELECTOR_DIGEST"',
    ):
        if dispatch_input not in receipt_run:
            bad(f"the proposer guard does not preserve re-dispatch input {dispatch_input}")

selector_receipts = [
    step for step in steps_of(verify)
    if step.get("name") == "Resolve the release selection and version"
]
if len(selector_receipts) != 1:
    bad("`verify` does not contain exactly one canonical release-plan step")
else:
    selector_run = str(selector_receipts[0].get("run") or "")
    selector_env = selector_receipts[0].get("env") or {}
    if "release-plan" not in selector_run or "EXPECTED_SELECTOR_DIGEST" not in selector_run:
        bad("the release-plan step does not resolve and bind the canonical selection digest")
    if "GITHUB_STEP_SUMMARY" not in selector_run or "GITHUB_SHA" not in selector_run:
        bad("the release-plan step does not publish the operator-facing resolution summary")
    if selector_env.get("INPUT_VERSION") != "${{ inputs.version }}":
        bad("the release-plan step does not read the optional version input")


# #465(1). A repository-scoped GITHUB_TOKEN cannot read a private GitHub
# Packages package owned by another repository, so acquisition wired to it 401s
# for every adopter with a private @verjson dependency. ADR 0220 (2026-10-18):
# the package token reaches only the contract's acquisition script, and
# `npm ci` builds the tree from its cache with no credential, because
# `npm ci --ignore-scripts` still hands the token to git dependency preparation.
acquisitions = 0
installs = 0
for name, job in jobs.items():
    for step in steps_of(job):
        run = step.get("run") or ""
        token = str((step.get("env") or {}).get("NODE_AUTH_TOKEN") or "")
        if "scripts/npm-private-acquisition.sh" in run:
            acquisitions += 1
            if not token:
                bad("the dependency acquisition step in `%s` passes no NODE_AUTH_TOKEN" % name)
            elif GITHUB_TOKEN.search(token):
                bad("the dependency acquisition step in `%s` uses GITHUB_TOKEN, which "
                    "cannot read a private @verjson package owned by another "
                    "repository (#465)" % name)
        if not re.search(r"\bnpm ci\b", run):
            continue
        installs += 1
        if token:
            bad("the `npm ci` step in `%s` builds the dependency tree with a credential" % name)
if acquisitions != 1:
    bad("expected one dependency acquisition step in `verify`, found %d" % acquisitions)
if installs != 1:
    bad("expected one install step in `verify`, found %d" % installs)

# Publication is centralized in the publish-only reusable workflow at the same
# immutable contract pin. It consumes the version chosen by the snapshot job.
publish_uses = str(publish.get("uses") or "")
expected_publish = (
    "verJSON/.github/.github/workflows/node-release.yml@%s" % match.group(1)
    if match else ""
)
if not expected_publish or publish_uses != expected_publish:
    bad("`publish` does not call node-release.yml at the contract pin")
publish_with = publish.get("with") or {}
if str(publish_with.get("version") or "").strip() != "${{ needs.verify.outputs.version }}":
    bad("`publish` does not pass the resolved contract-selected version")
if str(publish_with.get("prefix") or "").strip() != "${{ inputs.prefix }}":
    bad("`publish` does not pass the independent release namespace")
if str(publish_with.get("node-version") or "") != "${{ '24' }}":
    bad("`publish` does not pass the generated Node version to node-release.yml")
if str(publish_with.get("scope") or "") != "@verjson":
    bad("`publish` does not pass the generated npm scope to node-release.yml")
publish_secret = str((publish.get("secrets") or {}).get("NODE_AUTH_TOKEN") or "")
if not publish_secret or GITHUB_TOKEN.search(publish_secret):
    bad("`publish` does not pass the private-dependency read token")
publish_runner = str(publish_with.get("runner") or "").strip()
publish_expr = re.fullmatch(r"\$\{\{(.*)\}\}", publish_runner, re.S)
if not publish_expr or publish_expr.group(1).strip() != snapshot_pool:
    bad("`publish` and `snapshot` do not route on the same pool")

# ADR 0099: the reusable workflow mints the ruleset-bypassing token, while the
# generated caller passes only the dedicated App identity material.
snapshot_with = snapshot.get("with") or {}
if snapshot_with.get("release_app_client_id") != "${{ vars.RELEASE_APP_CLIENT_ID }}":
    bad("`snapshot` does not pass vars.RELEASE_APP_CLIENT_ID")
snapshot_secrets = snapshot.get("secrets")
if snapshot_secrets != "inherit":
    bad("`snapshot` does not inherit its caller's environment context (ADR 0171)")
if snapshot_with.get("release_environment") != "release-app":
    bad("`snapshot` does not select the release-app environment (ADR 0166)")
if "ORG_ADMIN_TOKEN" in raw or "push_token:" in raw:
    bad("release caller retains the temporary broad push credential")

# verify must verify the content the snapshot will take, and must actually run
# a suite rather than merely existing as a gate-shaped no-op.
checkouts = [
    step for step in steps_of(verify) if str(step.get("uses", "")).startswith("actions/checkout@")
]
if not checkouts:
    bad("`verify` checks nothing out")
elif "${{ github.sha }}" not in str((checkouts[0].get("with") or {}).get("ref") or ""):
    bad("`verify` does not check out github.sha, so it proves nothing about "
        "the tree the snapshot will tag")
# The branch guard's shell logic is executed further down, but a guard is only
# as good as what it is handed: fed `github.ref_name` as DEFAULT_BRANCH it
# compares the dispatch ref to itself, passes for every branch, and no executed
# test can see it, because the harness supplies the env directly (#466).
branch_guard_env = {}
for step in steps_of(verify):
    if "refs/heads/$DEFAULT_BRANCH" in (step.get("run") or ""):
        branch_guard_env = step.get("env") or {}
        break
if not branch_guard_env:
    bad("`verify` carries no default-branch guard, so a release can be "
        "dispatched from any ref (#466)")
else:
    if "github.event.repository.default_branch" not in str(branch_guard_env.get("DEFAULT_BRANCH", "")):
        bad("the default-branch guard does not read DEFAULT_BRANCH from "
            "github.event.repository.default_branch, so it cannot tell the "
            "default branch from the ref it was dispatched on (#466)")
    if str(branch_guard_env.get("DISPATCH_REF", "")).strip() != "${{ github.ref }}":
        bad("the default-branch guard does not read DISPATCH_REF from "
            "github.ref, so it does not check the ref the release runs on (#466)")

suite = "\n".join(step.get("run") or "" for step in steps_of(verify))
if "npm test" not in suite:
    bad("`verify` never runs the repository's suite")
if "scripts/release-verify.sh" not in suite:
    bad("`verify` offers no scripts/release-verify.sh hook, so an adopter whose "
        "suite is not `npm test` must edit a generated artifact")

# #1712. The verification hook runs repository-controlled code after private
# dependencies have been acquired, so it must explicitly clear the package token.
suite_steps = [
    step for step in steps_of(verify)
    if step.get("name") == "Run the release verification suite"
]
if len(suite_steps) != 1:
    bad("`verify` must contain exactly one named release verification suite step")
else:
    suite_step = suite_steps[0]
    suite_env = suite_step.get("env") or {}
    if suite_env.get("NODE_AUTH_TOKEN") != "":
        bad("the release verification hook/default suite must explicitly "
            "clear NODE_AUTH_TOKEN (#1712)")
    if str(suite_env.get("PACKAGE_VERSION") or "").strip() != "${{ steps.release-version.outputs.package-version }}":
        bad("the release verification suite cannot diagnose the stamped dispatch version (#862)")
    if str(suite_env.get("VERJSON_CHANGELOG_TOOL_CACHE") or "").strip() != "${{ steps.release-verification-runtime.outputs.cache }}":
        bad("the release verification suite does not use its captured job-scoped cache (#1717)")
    diagnostic_command = (
        'echo "::error::Release verification failed against stamped dispatch version '
        '$PACKAGE_VERSION. Check for the hardcoded-version footgun: version assertions '
        'can pass in pull requests and local runs, then fail only here; read the expected '
        'version dynamically from package.json."'
    )
    if not any(
        line.strip() == diagnostic_command
        for line in str(suite_step.get("run") or "").splitlines()
    ):
        bad("the release verification step does not execute the canonical "
            "stamped-version failure diagnostic (#862)")
# Used to reject the private credential anywhere outside dependency acquisition.
private_token = "${{ secrets.NODE_AUTH_TOKEN }}"
for job_name, job in jobs.items():
    job_token = str((job.get("env") or {}).get("NODE_AUTH_TOKEN") or "")
    if job_token == private_token:
        bad("`%s` exposes the private-package token at job scope instead of "
            "only to commands that need it (#569)" % job_name)
    for step in steps_of(job):
        token = str((step.get("env") or {}).get("NODE_AUTH_TOKEN") or "")
        run = step.get("run") or ""
        if token == private_token and not (
            "scripts/npm-private-acquisition.sh" in run
            or step.get("name") == "Run the release verification suite"
        ):
            bad("an unrelated step in `%s` receives the private-package token "
                "(#569)" % job_name)

# Provenance, so an adopter's own contract test can tell a regenerated caller
# from a hand-copied one.
if not re.search(r"gen-changelog-caller\.sh release-node [0-9a-f]{40}", raw):
    bad("the emitted caller carries no generator provenance marker")

if problems:
    print("\n".join(problems))
    sys.exit(1)
print("shape ok")
PY

check_shape() { LC_ALL=C python3 "$tmp/check_shape.py" "$1" >"$tmp/shape.out" 2>&1; }

if check_shape "$release"; then
  pass "the generated release caller satisfies every #463/#464/#465 invariant"
else
  fail "the generated release caller fails its own shape check: $(cat "$tmp/shape.out")"
fi

# Each mutation breaks exactly one invariant in a copy of the generated file.
# A mutation the checker survives is a guard that cannot fail.
# The checker reports every invariant it finds broken and exits 1; a crash also
# exits 1, so the case passes only when the mutated invariant's own report is
# among the lines printed.
mutate_seq=0
expect_shape_rejection() {
  # expect_shape_rejection <label> <sed-or-fn> <report of the broken invariant>
  local label="$1" mutator="$2" reason="$3" copy shape_rc=0
  mutate_seq=$((mutate_seq + 1))
  copy="$tmp/mutant-$mutate_seq.yml"
  cp "$release" "$copy"
  "$mutator" "$copy"
  if cmp -s "$release" "$copy"; then
    fail "mutation '$label' changed nothing; the case is vacuous"
    return
  fi
  check_shape "$copy" || shape_rc=$?
  if [ "$shape_rc" -eq 0 ]; then
    fail "shape check accepted $label"
  elif [ "$shape_rc" -eq 1 ] && grep -qxF -- "$reason" "$tmp/shape.out"; then
    pass "shape check rejects $label"
  else
    fail "shape check rejected $label for another reason (exit $shape_rc): $(cat "$tmp/shape.out")"
  fi
}

drop_needs_verify() { sed -i '/^    needs: verify$/d' "$1"; }
drop_needs_snapshot() { sed -i 's/^    needs: \[verify, snapshot\]$/    needs: verify/' "$1"; }
drop_snapshot_restart_condition() { sed -i "/^    if: needs.verify.outputs.selected == 'true' && needs.verify.outputs.snapshot-exists != 'true'$/d" "$1"; }
drop_publish_restart_condition() { sed -i "/^    if: always() && needs.verify.result == 'success'/d" "$1"; }
drop_snapshot_state_output() { sed -i '/^      snapshot-exists: .*steps.release-state.outputs.snapshot-exists/d' "$1"; }
drop_resume_snapshot_checkout() {
  sed -i "/^      - name: Check out the existing snapshot for resumed verification$/,+6d" "$1"
}
install_with_github_token() {
  # Only the verify job's acquisition wiring. node-release.yml publishes with
  # its own internal GITHUB_TOKEN, which this caller never passes; the caller's
  # publish job passes the same NODE_AUTH_TOKEN line as its private-dependency
  # read token, which drop_publish_token_for_github_token covers.
  sed -i '/^  verify:$/,/^  snapshot:$/ s|NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}|NODE_AUTH_TOKEN: ${{ secrets.GITHUB_TOKEN }}|g' "$1"
}
drop_publish_token_for_github_token() {
  # The private-dependency read token handed to node-release.yml cannot be the
  # caller's GITHUB_TOKEN, which cannot read another repository's package.
  sed -i '/^  publish:/,$ s|NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}|NODE_AUTH_TOKEN: ${{ secrets.GITHUB_TOKEN }}|' "$1"
}
drop_explicit_runner() { sed -i '/^      runner: /d' "$1"; }
diverge_runner_pool() {
  sed -i "/^  publish:/,\$ s@^      runner: .*@      runner: \${{ vars.CI_RUNNER_OVERFLOW || '[\"ubuntu-24.04\"]' }}@" "$1"
}
add_push_trigger() { sed -i 's|^on:$|on:\n  push:\n    branches: [main]|' "$1"; }
unpin_reusable_ref() {
  sed -i "s|changelog-release.yml@$sha|changelog-release.yml@main|" "$1"
}
skew_contract_ref() {
  sed -i "s|^      contract_ref: $sha|      contract_ref: deadbeefdeadbeefdeadbeefdeadbeefdeadbeef|" "$1"
}
drop_component_selection() {
  sed -i '/^      component: /d' "$1"
}
drop_release_app_client_id() { sed -i '/^      release_app_client_id: /d' "$1"; }
drop_release_environment() { sed -i '/^      release_environment: /d' "$1"; }
drop_snapshot_context() { sed -i '/^    secrets: inherit$/d' "$1"; }
restore_org_admin_token() {
  sed -i '/^      release_environment: /c\      push_token: ${{ secrets.ORG_ADMIN_TOKEN }}' "$1"
}
verify_a_different_ref() {
  sed -i 's|          ref: ${{ github.sha }}|          ref: ${{ github.ref }}|' "$1"
}
hollow_out_the_suite() {
  sed -i '/npm test || verification_status=/c\              echo skipping || verification_status=$?' "$1"
}
drop_verify_hook() { sed -i '/scripts\/release-verify.sh/d' "$1"; }
drop_verify_suite_token_blank() {
  # Bounded to the verify job: the step range otherwise runs on into publish
  # and deletes its private-dependency secret as well.
  sed -i '/^  verify:$/,/^  snapshot:$/ { /^      - name: Run the release verification suite$/,/^      - name:/ {/NODE_AUTH_TOKEN:/d;} }' "$1"
}
shadow_stamped_version_header() {
  python3 - "$1" <<'PY'
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
warning = """# The verification suite runs after package.json has been stamped to the
# dispatched version. Its expected version must be read dynamically from
# package.json; never assert a hardcoded version literal. This order is
# intentional: the suite verifies the exact package metadata that will ship.
"""
if text.count(warning) != 1:
    raise SystemExit("stamped-version header fixture no longer matches generated output")
open(path, "w", encoding="utf-8").write(text.replace(warning, "", 1) + "\n" + warning)
PY
}
noop_stamped_version_diagnostic() {
  sed -i 's|echo "::error::Release verification failed against stamped dispatch version|: "::error::Release verification failed against stamped dispatch version|' "$1"
}
strip_provenance() { sed -i '/gen-changelog-caller.sh release-node/d' "$1"; }
drop_publish_token() { sed -i '/^      NODE_AUTH_TOKEN: /d' "$1"; }
drop_publish_node_version() {
  sed -i '/^  publish:/,$ { /^      node-version: /d; }' "$1"
}
drop_publish_scope() {
  sed -i '/^  publish:/,$ { /^      scope: /d; }' "$1"
}
tautological_branch_guard() {
  # The guard's shell logic survives this untouched — only its inputs change, so
  # it compares github.ref against itself and can never say "no". Executing the
  # extracted script proves nothing here, because the harness supplies the env
  # the workflow would have got wrong (#466).
  sed -i 's|          DEFAULT_BRANCH: ${{ github.event.repository.default_branch }}|          DEFAULT_BRANCH: ${{ github.ref_name }}|' "$1"
}
tautological_exact_head_guard() {
  sed -i 's/"$GITHUB_SHA" != "$EXPECTED_HEAD"/"$EXPECTED_HEAD" != "$EXPECTED_HEAD"/' "$1"
}
drift_selector_receipt() {
  sed -i '/^      - name: Resolve the release selection and version$/,/^      - name: Resolve restart-safe release state$/ s/release-plan/next-version/' "$1"
}
drop_publish_prefix() {
  sed -i '/^  publish:/,$ { /^      prefix: /d; }' "$1"
}

expect_shape_rejection "snapshot without needs: verify (#463, #464)" drop_needs_verify \
  '`snapshot` does not declare `needs: verify`, so the irreversible snapshot can run before anything has verified the tree (#463, #464)'
expect_shape_rejection "publish without needs: snapshot" drop_needs_snapshot \
  '`publish` must depend on both verify and snapshot for restart-safe publication'
expect_shape_rejection "snapshot without restart condition (#588)" drop_snapshot_restart_condition \
  '`snapshot` does not skip empty selections and verified existing immutable snapshots'
expect_shape_rejection "publish skipped after a reused snapshot (#588)" drop_publish_restart_condition \
  '`publish` does not run after a deliberately skipped existing snapshot'
expect_shape_rejection "verify without snapshot state output (#588)" drop_snapshot_state_output \
  '`verify` does not expose the restart-safe snapshot state'
expect_shape_rejection "resumed verification without the tagged snapshot checkout (#591)" drop_resume_snapshot_checkout \
  '`verify` does not switch to the existing tagged snapshot before resumed verification'
expect_shape_rejection "dependency acquisition with GITHUB_TOKEN (#465)" install_with_github_token \
  'the dependency acquisition step in `verify` uses GITHUB_TOKEN, which cannot read a private @verjson package owned by another repository (#465)'
expect_shape_rejection "snapshot without an explicit runner (#465)" drop_explicit_runner \
  "\`snapshot\` passes no explicit \`runner:\`, so changelog-release.yml routes it by its own default while this caller's jobs route by another — on a private repository the snapshot half then queues silently on hosted runners (#465)"
expect_shape_rejection "snapshot and publish on different pools (#465)" diverge_runner_pool \
  '`publish` and `snapshot` do not route on the same pool'
expect_shape_rejection "a push: trigger that derives a release from a merge" add_push_trigger \
  "triggers are ['push', 'workflow_dispatch']; a release states the version it cuts and is never derived from a merge (ADR 0038, ADR 0060)"
expect_shape_rejection "an unpinned reusable ref" unpin_reusable_ref \
  "\`snapshot\` does not call changelog-release.yml at an immutable 40-character commit; it uses 'verJSON/.github/.github/workflows/changelog-release.yml@main'"
expect_shape_rejection "a contract_ref that disagrees with the uses: pin" skew_contract_ref \
  "\`snapshot\` passes contract_ref 'deadbeefdeadbeefdeadbeefdeadbeefdeadbeef' but calls the workflow at $sha"
expect_shape_rejection "a snapshot that drops the selected component" drop_component_selection \
  '`snapshot` does not pass the selected component stream'
expect_shape_rejection "snapshot without RELEASE_APP_CLIENT_ID (ADR 0099)" drop_release_app_client_id \
  '`snapshot` does not pass vars.RELEASE_APP_CLIENT_ID'
expect_shape_rejection "snapshot without release environment (ADR 0166)" drop_release_environment \
  '`snapshot` does not select the release-app environment (ADR 0166)'
expect_shape_rejection "snapshot without inherited environment context (ADR 0171)" drop_snapshot_context \
  "\`snapshot\` does not inherit its caller's environment context (ADR 0171)"
expect_shape_rejection "the temporary ORG_ADMIN_TOKEN release credential" restore_org_admin_token \
  'release caller retains the temporary broad push credential'
expect_shape_rejection "verifying a ref other than github.sha" verify_a_different_ref \
  '`verify` does not check out github.sha, so it proves nothing about the tree the snapshot will tag'
expect_shape_rejection "a verify job that runs no suite" hollow_out_the_suite \
  "\`verify\` never runs the repository's suite"
expect_shape_rejection "a verify job with no release-verify.sh hook" drop_verify_hook \
  '`verify` offers no scripts/release-verify.sh hook, so an adopter whose suite is not `npm test` must edit a generated artifact'
expect_shape_rejection "a release verification suite without an explicit credential blank (#1712)" drop_verify_suite_token_blank \
  'the release verification hook/default suite must explicitly clear NODE_AUTH_TOKEN (#1712)'
expect_shape_rejection "stamped-version warning text shadowed outside the generated header (#862)" shadow_stamped_version_header \
  'the stamped-version warning is not inside the generated header before `on:` (#862)'
grep -qF 'the stamped-version warning is not inside the generated header before `on:` (#862)' "$tmp/shape.out" \
  && pass "the shape validator rejects the shadowed warning for leaving the header" \
  || fail "the shadowed warning failed shape validation for another reason: $(cat "$tmp/shape.out")"
expect_shape_rejection "a no-op stamped-version failure diagnostic (#862)" noop_stamped_version_diagnostic \
  'the release verification step does not execute the canonical stamped-version failure diagnostic (#862)'
grep -qF 'does not execute the canonical stamped-version failure diagnostic (#862)' "$tmp/shape.out" \
  && pass "the shape validator rejects the no-op diagnostic as non-executable" \
  || fail "the no-op diagnostic failed shape validation for another reason: $(cat "$tmp/shape.out")"
expect_shape_rejection "a caller carrying no generator provenance" strip_provenance \
  'the emitted caller carries no generator provenance marker'
expect_shape_rejection "a publish job without its private dependency token" drop_publish_token \
  '`publish` does not pass the private-dependency read token'
expect_shape_rejection "a publish job without its generated Node version" drop_publish_node_version \
  '`publish` does not pass the generated Node version to node-release.yml'
expect_shape_rejection "a publish job without its generated npm scope" drop_publish_scope \
  '`publish` does not pass the generated npm scope to node-release.yml'
expect_shape_rejection "a branch guard that compares github.ref to itself" tautological_branch_guard \
  'the default-branch guard does not read DEFAULT_BRANCH from github.event.repository.default_branch, so it cannot tell the default branch from the ref it was dispatched on (#466)'
expect_shape_rejection "an exact-head guard made tautological across the dispatch race" tautological_exact_head_guard \
  'the proposer guard does not fail a mutable-branch TOCTOU head change'
expect_shape_rejection "a selector receipt not recomputed by the canonical digest" drift_selector_receipt \
  'the release-plan step does not resolve and bind the canonical selection digest'
expect_shape_rejection "a publish job reading private dependencies with GITHUB_TOKEN" drop_publish_token_for_github_token \
  '`publish` does not pass the private-dependency read token'
expect_shape_rejection "a publish job without the release namespace" drop_publish_prefix \
  '`publish` does not pass the independent release namespace'

# The hand-copied shape every adopter carries today must be rejected, otherwise
# regenerating changes nothing observable.
legacy="$tmp/legacy-release.yml"
cat >"$legacy" <<YAML
name: Release
on:
  workflow_dispatch:
    inputs:
      version:
        required: true
        type: string
permissions:
  contents: write
  packages: write
jobs:
  snapshot:
    uses: Verjson/.github/.github/workflows/changelog-release.yml@$sha
    with:
      contract_ref: $sha
      version: \${{ inputs.version }}
    secrets:
      push_token: \${{ secrets.ORG_ADMIN_TOKEN }}
  publish:
    needs: snapshot
    runs-on: \${{ fromJSON(vars.CI_RUNNER_DEFAULT || '["self-hosted","general"]') }}
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7
        with:
          ref: \${{ inputs.version }}
      - run: npm ci
        env:
          NODE_AUTH_TOKEN: \${{ secrets.GITHUB_TOKEN }}
      - run: npm test
      - name: Publish
        env:
          NODE_AUTH_TOKEN: \${{ secrets.GITHUB_TOKEN }}
          VERSION: \${{ inputs.version }}
        run: npm publish
YAML
if check_shape "$legacy"; then
  fail "shape check accepts the hand-copied verjson-payments shape"
else
  pass "shape check rejects the hand-copied verjson-payments shape"
fi
# Rejected for the stated reason, not incidentally: the legacy shape's defining
# defect is that nothing verifies anything before the snapshot.
# Matched on the whole phrase, not the bare word: `verify` is a substring of
# several unrelated rejection messages, so a loose grep would report this case
# green no matter which defect actually fired.
if grep -qF 'no `verify` job' "$tmp/shape.out"; then
  pass "the legacy shape is rejected for having no verify job"
else
  fail "the legacy rejection never mentions verify: $(cat "$tmp/shape.out")"
fi

# --- the verify guards, executed ---------------------------------------------

extract_run() {
  # extract_run <job> <step-name-substring>
  RELEASE_YML="$release" JOB="$1" STEP="$2" python3 - <<'PY'
import os
import sys

import yaml

doc = yaml.safe_load(open(os.environ["RELEASE_YML"], encoding="utf-8"))
for step in doc["jobs"][os.environ["JOB"]]["steps"]:
    if os.environ["STEP"] in str(step.get("name", "")):
        sys.stdout.write(step["run"])
        break
else:
    sys.exit("no such step")
PY
}

branch_guard="$tmp/branch-guard.sh"
extract_run verify "default branch" >"$branch_guard" || fail "cannot extract the branch guard"
head_guard="$tmp/head-guard.sh"
extract_run verify "exact derived head" >"$head_guard" || fail "cannot extract the exact-head guard"
version_guard="$tmp/version-guard.sh"
extract_run verify "selection and version" >"$version_guard" || fail "cannot extract the selection and version plan"
tag_guard="$tmp/tag-guard.sh"
extract_run verify "restart-safe release state" >"$tag_guard" || fail "cannot extract the tag guard"
runtime_step="$tmp/runtime-step.sh"
extract_run verify "Capture trusted release verification runtime" >"$runtime_step" \
  || fail "cannot extract trusted release runtime capture"
suite_step="$tmp/suite.sh"
extract_run verify "verification suite" >"$suite_step" || fail "cannot extract the suite step"

run_guard() { # run_guard <script> [env assignments...]
  # `bash -e`, because that is what Actions runs a `run:` block under
  # (`shell: bash` expands to `bash --noprofile --norc -eo pipefail {0}`).
  # Plain `bash` hides every regression in a non-final command: a suite step
  # whose build breaks would still exit on its last line and report green here
  # while failing in CI — or, worse, the reverse.
  ( cd "$tmp/sandbox" && env \
      GITHUB_WORKSPACE="$tmp/sandbox" \
      RUNNER_TEMP="$tmp/runner" \
      GITHUB_STEP_SUMMARY="$tmp/summary" \
      GITHUB_SHA="$(printf 'c%.0s' {1..40})" \
      GITHUB_REPOSITORY=VerJSON/example \
      GITHUB_WORKFLOW_REF=VerJSON/example/.github/workflows/release.yml@refs/heads/main \
      CONTRACT_REF="$(printf 'e%.0s' {1..40})" \
      COMPONENT= \
      DEFAULT_BRANCH=main \
      FRAGMENTS= \
      EXPECTED_SELECTOR_DIGEST= \
      PREFIX=v \
      CI_PACKAGE_RETENTION_KEEP=3 \
      LC_ALL=C \
      "${@:2}" bash -eo pipefail "$1" ) >"$tmp/guard.out" 2>&1
}

# A guard refuses with its own exit status and its own line. Any other failure of
# the extracted step is nonzero too, so the line is what names the guard.
expect_guard_rejection() {
  # expect_guard_rejection <pass label> <accepted label> <exit status> <reason> <script> [env...]
  local label="$1" accepted="$2" want_rc="$3" reason="$4" guard_rc=0
  shift 4
  run_guard "$@" || guard_rc=$?
  if [ "$guard_rc" -eq 0 ]; then
    fail "$accepted"
  elif [ "$guard_rc" -eq "$want_rc" ] && grep -qF -- "$reason" "$tmp/guard.out"; then
    pass "$label"
  else
    fail "$label: rejected for another reason (exit $guard_rc, expected $want_rc): $(cat "$tmp/guard.out")"
  fi
}

mkdir -p "$tmp/sandbox/CHANGELOG" "$tmp/sandbox/NEXT" "$tmp/sandbox/.changelog-contract/scripts" "$tmp/runner" "$tmp/bin"
cp "$root/scripts/changelog.py" "$tmp/sandbox/.changelog-contract/scripts/changelog.py"
printf 'previous\n' >"$tmp/sandbox/CHANGELOG/v1.2.2.md"
cat >"$tmp/sandbox/NEXT/2026-07-30-issue-249-plan.md" <<'EOF'
---
date: 2026-07-30
issue: 249
impact: patch
title: Plan
---

Plan preview.
EOF
git init -q --bare "$tmp/release-remote.git"
git -C "$tmp/sandbox" init -q --initial-branch=main
git -C "$tmp/sandbox" config user.name 'Changelog caller test'
git -C "$tmp/sandbox" config user.email 'changelog-caller-test@example.invalid'
git -C "$tmp/sandbox" add CHANGELOG NEXT .changelog-contract
git -C "$tmp/sandbox" commit -qm 'Set up release-state fixture'
git -C "$tmp/sandbox" remote add origin "$tmp/release-remote.git"
git -C "$tmp/sandbox" push -qu origin main

if run_guard "$branch_guard" DISPATCH_REF=refs/heads/main DEFAULT_BRANCH=main; then
  pass "the branch guard admits a dispatch from the default branch"
else
  fail "the branch guard rejected the default branch: $(cat "$tmp/guard.out")"
fi
for ref in refs/heads/topic refs/tags/v1.0.0 refs/heads/mainline; do
  expect_guard_rejection "the branch guard rejects a dispatch from $ref" \
    "the branch guard admitted a dispatch from $ref" \
    1 "::error::A release must be dispatched from main, but this run was dispatched from '$ref'." \
    "$branch_guard" "DISPATCH_REF=$ref" DEFAULT_BRANCH=main
done

expected_head="$(printf 'a%.0s' {1..40})"
selector_digest="$(printf 'b%.0s' {1..64})"
if run_guard "$head_guard" INPUT_VERSION=v1.2.3 EXPECTED_HEAD= SELECTOR_DIGEST= GITHUB_SHA="$(printf 'c%.0s' {1..40})"; then
  pass "the exact-head guard preserves explicit manual dispatch"
else
  fail "the exact-head guard rejected a manual dispatch: $(cat "$tmp/guard.out")"
fi
if run_guard "$head_guard" INPUT_VERSION=v1.2.3 "EXPECTED_HEAD=$expected_head" "SELECTOR_DIGEST=$selector_digest" "GITHUB_SHA=$expected_head"; then
  pass "the exact-head guard accepts the derived default-branch head"
else
  fail "the exact-head guard rejected its derived head: $(cat "$tmp/guard.out")"
fi
expect_guard_rejection "the exact-head guard rejects the mutable-branch TOCTOU race before verification" \
  "the exact-head guard admitted a newer branch head after proposer derivation" \
  1 "::error::The default branch moved from stated head $expected_head to dispatch head $(printf 'd%.0s' {1..40})." \
  "$head_guard" INPUT_VERSION=v1.2.3 "EXPECTED_HEAD=$expected_head" "SELECTOR_DIGEST=$selector_digest" "GITHUB_SHA=$(printf 'd%.0s' {1..40})"
expect_guard_rejection "the exact-head guard rejects partial proposer receipts" \
  "the exact-head guard admitted a partial proposer receipt" \
  1 "::error::expected_head and selector_digest must either both be empty or both be canonical lowercase digests." \
  "$head_guard" INPUT_VERSION=v1.2.3 "EXPECTED_HEAD=$expected_head" SELECTOR_DIGEST= "GITHUB_SHA=$expected_head"
# A blank version derives its release from the dispatched tree, so the operator
# must state the exact default-branch commit the derivation authorizes (#1939).
expect_guard_rejection "the exact-head guard requires a stated head for a blank version" \
  "the exact-head guard admitted a blank version without a stated head" \
  1 "::error title=Release head required::Blank-version release dispatched at commit $expected_head needs expected_head set to that exact default-branch SHA." \
  "$head_guard" INPUT_VERSION= EXPECTED_HEAD= SELECTOR_DIGEST= "GITHUB_SHA=$expected_head"
grep -qF "Re-dispatch from main: gh workflow run release.yml --repo VerJSON/example --ref main -f version= -f prefix=v -f component= -f fragments= -f selector_digest= -f expected_head=$expected_head" "$tmp/guard.out" \
  && pass "the blank-version error prints an exact re-dispatch command" \
  || fail "the blank-version error omitted or changed its re-dispatch command: $(cat "$tmp/guard.out")"
test_contract_ref="$(printf 'e%.0s' {1..40})"
grep -qF "Preview locally (full, clean checkout at the dispatched SHA required): bash -euo pipefail -c" "$tmp/guard.out" \
  && grep -qF "$expected_head $test_contract_ref --prefix v --version ''" "$tmp/guard.out" \
  && grep -qF 'git -C "$repo_root" rev-parse HEAD' "$tmp/guard.out" \
  && pass "the blank-version preview verifies the dispatched tree and pinned contract" \
  || fail "the blank-version error omitted or changed its pinned local preview: $(cat "$tmp/guard.out")"
custom_selector_digest="$(printf 'a%.0s' {1..64})"
custom_fragments=$'NEXT/first.md\nNEXT/second.md'
expect_guard_rejection "the re-dispatch command preserves custom selection inputs" \
  "the re-dispatch command omitted custom selection inputs" \
  1 "::error title=Release head required::Blank-version release dispatched at commit $expected_head needs expected_head set to that exact default-branch SHA." \
  "$head_guard" INPUT_VERSION= EXPECTED_HEAD= PREFIX=schema-v COMPONENT=python "FRAGMENTS=$custom_fragments" "SELECTOR_DIGEST=$custom_selector_digest" "GITHUB_SHA=$expected_head"
grep -qF -- "Re-dispatch from main: gh workflow run release.yml --repo VerJSON/example --ref main -f version= -f prefix=schema-v -f component=python -f \$'fragments=NEXT/first.md\\nNEXT/second.md' -f selector_digest=$custom_selector_digest -f expected_head=$expected_head" "$tmp/guard.out" \
  && pass "the custom-selection re-dispatch retains every selector" \
  || fail "the custom-selection re-dispatch changed its selectors: $(cat "$tmp/guard.out")"
grep -qF -- "$expected_head $test_contract_ref --prefix schema-v --version '' --component python --fragment NEXT/first.md --fragment NEXT/second.md" "$tmp/guard.out" \
  && pass "the custom-selection preview retains every selected fragment" \
  || fail "the custom-selection preview changed its selection: $(cat "$tmp/guard.out")"
mutated_head_guard="$tmp/head-guard-mutated.sh"
python3 - "$head_guard" "$mutated_head_guard" <<'PY'
from pathlib import Path
import sys

guard = Path(sys.argv[1]).read_text(encoding="utf-8")
mutations = (
    ('if [[ ! "$EXPECTED_HEAD" =~ ^[0123456789abcdef]{40}$ ]]; then', "if false; then"),
    ('if [ "$GITHUB_SHA" != "$EXPECTED_HEAD" ]; then', "if false; then"),
)
for original, replacement in mutations:
    if guard.count(original) != 1:
        raise SystemExit(f"expected one guard anchor, found {guard.count(original)}: {original}")
    guard = guard.replace(original, replacement, 1)
Path(sys.argv[2]).write_text(guard, encoding="utf-8")
PY
if run_guard "$mutated_head_guard" INPUT_VERSION= EXPECTED_HEAD= SELECTOR_DIGEST= "GITHUB_SHA=$expected_head"; then
  grep -qF "Dispatch is bound to head" "$tmp/guard.out" \
    && pass "mutation evidence: bypassing the blank-head and stated-head checks admits the dispatch" \
    || fail "the guard mutation unexpectedly passed for another reason: $(cat "$tmp/guard.out")"
else
  fail "the guard mutation did not demonstrate the fail-closed checks: $(cat "$tmp/guard.out")"
fi
if run_guard "$head_guard" INPUT_VERSION= "EXPECTED_HEAD=$expected_head" SELECTOR_DIGEST= "GITHUB_SHA=$expected_head"; then
  pass "the exact-head guard accepts a blank version bound to its stated head without a selector digest"
else
  fail "the exact-head guard rejected a blank version bound to its stated head: $(cat "$tmp/guard.out")"
fi
expect_guard_rejection "the exact-head guard rejects a malformed selector digest on a blank version" \
  "the exact-head guard admitted a malformed selector digest on a blank version" \
  1 "::error::selector_digest must be empty or a canonical lowercase 64-hex digest." \
  "$head_guard" INPUT_VERSION= "EXPECTED_HEAD=$expected_head" "SELECTOR_DIGEST=${selector_digest^^}" "GITHUB_SHA=$expected_head"
expect_guard_rejection "the exact-head guard rejects a blank version once the branch moved from its stated head" \
  "the exact-head guard admitted a blank version after the branch moved from its stated head" \
  1 "::error::The default branch moved from stated head $expected_head to dispatch head $(printf 'd%.0s' {1..40})." \
  "$head_guard" INPUT_VERSION= "EXPECTED_HEAD=$expected_head" SELECTOR_DIGEST= "GITHUB_SHA=$(printf 'd%.0s' {1..40})"
# release-artifact and release-snapshot each emit their own copy of the guard, so
# each copy is executed rather than matched by its step text (#1995).
for mode_args in "release-artifact --build-runner ubuntu-24.04" release-snapshot; do
  read -r -a mode_argv <<<"$mode_args"
  mode="${mode_argv[0]}"
  mode_release="$tmp/head-$mode.yml"
  mode_guard="$tmp/head-guard-$mode.sh"
  if ! bash "$gen" "$mode" "$sha" "${mode_argv[@]:1}" >"$mode_release" 2>"$tmp/gen.err" \
    || ! release="$mode_release" extract_run verify "exact derived head" >"$mode_guard" 2>"$tmp/extract.err"; then
    fail "cannot extract the $mode exact-head guard: $(cat "$tmp/gen.err" "$tmp/extract.err" 2>/dev/null)"
  elif run_guard "$mode_guard" INPUT_VERSION=v1.2.3 "EXPECTED_HEAD=$expected_head" "SELECTOR_DIGEST=$selector_digest" "GITHUB_SHA=$(printf 'd%.0s' {1..40})"; then
    fail "the $mode exact-head guard admitted a newer branch head after proposer derivation"
  elif grep -qF "::error::The default branch moved from stated head $expected_head" "$tmp/guard.out"; then
    pass "the $mode exact-head guard rejects the mutable-branch TOCTOU race before verification"
  else
    fail "the $mode exact-head guard failed for another reason: $(cat "$tmp/guard.out")"
  fi
done

while IFS=' ' read -r prefix good; do
  : >"$tmp/version-output"
  if run_guard "$version_guard" "PREFIX=$prefix" "INPUT_VERSION=$good" "GITHUB_OUTPUT=$tmp/version-output"; then
    pass "the version guard accepts $good in namespace $prefix"
  else
    fail "the version guard rejected $good in namespace $prefix: $(cat "$tmp/guard.out")"
  fi
done <<'GOOD'
v v1.2.3
v v1.2.3-rc.1
v v1.2.3+build.5
python-v python-v1.2.3
worker_2-v worker_2-v3.4.5
GOOD
# `1.2.3` is the case #464 names: the engine strips a leading v, so a bare
# version cuts a tag that sorts apart from every v-prefixed sibling. The engine
# exits 1 for every refusal; its `changelog:` line names the check.
not_semver='changelog: version must be v-prefixed SemVer, optionally with a stream prefix'
while IFS= read -r bad; do
  expect_guard_rejection "the version guard rejects '${bad//$'\n'/\\n}'" \
    "the version guard accepted '$bad'" 1 "$not_semver" \
    "$version_guard" PREFIX=v "INPUT_VERSION=$bad" "GITHUB_OUTPUT=$tmp/version-output"
done <<'BAD'
1.2.3
v1.2
v1.2.3.4
v01.2.3
vlatest
V1.2.3
v1.2.3-
v.1.2.3
BAD

# Anchored against the whole string, not per line: a version carrying a second
# line would otherwise be admitted on the strength of its first.
expect_guard_rejection "the version guard rejects a multi-line version" \
  "the version guard accepted a multi-line version" 1 "$not_semver" \
  "$version_guard" PREFIX=v "$(printf 'INPUT_VERSION=v1.0.0\nevil')" "GITHUB_OUTPUT=$tmp/version-output"

# A well-formed prefix that the version does not carry is a namespace mismatch;
# a malformed prefix is refused before the version is compared with it.
while IFS=' ' read -r prefix version guard; do
  case "$guard" in
    mismatch) reason="changelog: version namespace '${version%%[0-9]*}' does not match prefix '$prefix'" ;;
    prefix) reason='changelog: version prefix must be v or a lowercase stream name followed by -v' ;;
  esac
  expect_guard_rejection "the version guard rejects namespace '$prefix' for '$version'" \
    "the version guard accepted namespace '$prefix' for '$version'" 1 "$reason" \
    "$version_guard" "PREFIX=$prefix" "INPUT_VERSION=$version" "GITHUB_OUTPUT=$tmp/version-output"
done <<'BAD_NAMESPACE'
python-v v1.2.3 mismatch
v python-v1.2.3 mismatch
Python-v Python-v1.2.3 prefix
python python1.2.3 prefix
BAD_NAMESPACE

: >"$tmp/version-output"
: >"$tmp/summary"
if run_guard "$version_guard" PREFIX=v INPUT_VERSION= GITHUB_OUTPUT="$tmp/version-output"; then
  grep -q '^version=v1.2.3$' "$tmp/version-output" \
    && pass "the blank version derives the canonical next version" \
    || fail "the blank version did not expose the canonical derived version"
  grep -q 'Assembled release notes' "$tmp/summary" \
    && pass "the blank version writes the operator-facing release preview" \
    || fail "the blank version did not write the operator-facing release preview"
else
  fail "the blank version failed to derive the canonical next version: $(cat "$tmp/guard.out")"
fi
for whitespace in ' ' $'\302\240'; do
  expect_guard_rejection "the release plan rejects whitespace-only explicit version input" \
    "the release plan accepted whitespace-only explicit version input" 1 "$not_semver" \
    "$version_guard" PREFIX=v "INPUT_VERSION=$whitespace" "GITHUB_OUTPUT=$tmp/version-output"
done
: >"$tmp/version-output"
if run_guard "$version_guard" PREFIX=v INPUT_VERSION= COMPONENT=python GITHUB_OUTPUT="$tmp/version-output"; then
  grep -q '^selected=false$' "$tmp/version-output" \
    && pass "an empty component stream resolves to a no-release plan" \
    || fail "an empty component stream did not expose a no-release plan"
  grep -q '^version=$' "$tmp/version-output" \
    && pass "an empty component stream exposes no release version" \
    || fail "an empty component stream exposed a release version"
  grep -q 'Source commit' "$tmp/summary" \
    && pass "an empty component stream still records its source commit" \
    || fail "an empty component stream omitted its source commit"
else
  fail "an empty component stream failed instead of producing a no-release plan: $(cat "$tmp/guard.out")"
fi

printf 'immutable\n' >"$tmp/sandbox/CHANGELOG/v1.2.3.md"
git -C "$tmp/sandbox" add CHANGELOG/v1.2.3.md
git -C "$tmp/sandbox" commit -qm 'Add tagged immutable release snapshot'
git -C "$tmp/sandbox" tag v1.2.3
git -C "$tmp/sandbox" push -qu origin main
git -C "$tmp/sandbox" push -qu origin refs/tags/v1.2.3
: >"$tmp/release-state"
if run_guard "$tag_guard" VERSION=v1.2.3 GITHUB_OUTPUT="$tmp/release-state"; then
  grep -q '^snapshot-exists=true$' "$tmp/release-state" \
    && pass "the release-state guard resumes a matching existing snapshot" \
    || fail "the release-state guard did not expose an existing snapshot"
else
  fail "the release-state guard rejected a matching existing snapshot: $(cat "$tmp/guard.out")"
fi
printf 'changed after release\n' >"$tmp/sandbox/CHANGELOG/v1.2.3.md"
git -C "$tmp/sandbox" add CHANGELOG/v1.2.3.md
git -C "$tmp/sandbox" commit -qm 'Change released snapshot on default branch'
git -C "$tmp/sandbox" push -qu origin main
: >"$tmp/release-state"
expect_guard_rejection "the release-state guard rejects a conflicting existing tag" \
  "the release-state guard admitted a conflicting existing tag" \
  1 "::error::Tag v1.2.3 exists but is not the immutable release snapshot reachable from this default-branch head." \
  "$tag_guard" VERSION=v1.2.3 GITHUB_OUTPUT="$tmp/release-state"
: >"$tmp/release-state"
if run_guard "$tag_guard" VERSION=v1.2.4 GITHUB_OUTPUT="$tmp/release-state"; then
  grep -q '^snapshot-exists=false$' "$tmp/release-state" \
    && pass "the release-state guard admits an unused version" \
    || fail "the release-state guard did not expose unused release state"
else
  fail "the release-state guard rejected an unused version: $(cat "$tmp/guard.out")"
fi
: >"$tmp/release-state"
git -C "$tmp/sandbox" remote remove origin
# The guard exits with git ls-remote's own status, which git chooses; it is
# neither 1 (a refusal) nor 2 (no such tag), and the line names that status.
tag_state_rc=0
run_guard "$tag_guard" VERSION=v1.2.4 GITHUB_OUTPUT="$tmp/release-state" || tag_state_rc=$?
if [ "$tag_state_rc" -eq 0 ]; then
  fail "the release-state guard admitted a version when remote tag state was unavailable"
elif [ "$tag_state_rc" -ne 1 ] && [ "$tag_state_rc" -ne 2 ] \
  && grep -qxF "::error::Unable to resolve remote release tag state (git ls-remote exited $tag_state_rc)." "$tmp/guard.out"; then
  pass "the release-state guard fails closed when remote tag state is unavailable"
else
  fail "the release-state guard fails closed when remote tag state is unavailable: rejected for another reason (exit $tag_state_rc): $(cat "$tmp/guard.out")"
fi
git -C "$tmp/sandbox" remote add origin "$tmp/release-remote.git"
printf 'immutable\n' >"$tmp/sandbox/CHANGELOG/v1.2.4.md"
: >"$tmp/release-state"
expect_guard_rejection "the release-state guard rejects an untagged released snapshot" \
  "the release-state guard admitted an untagged released snapshot" \
  1 "::error::CHANGELOG/v1.2.4.md already exists, and a released snapshot is immutable (ADR 0059)." \
  "$tag_guard" VERSION=v1.2.4 GITHUB_OUTPUT="$tmp/release-state"
runtime_temp="$tmp/runtime-runner"
runtime_output="$tmp/runtime-output"
mkdir -p "$runtime_temp"
if run_guard "$runtime_step" "RUNNER_TEMP=$runtime_temp" \
  "VERJSON_CHANGELOG_TOOL_CACHE=$runtime_temp/verjson-changelog-tools" \
  "GITHUB_OUTPUT=$runtime_output"; then
  grep -Fx "cache=$runtime_temp/verjson-changelog-tools" "$runtime_output" \
    && pass "the runtime capture pins the job-scoped changelog cache before verification" \
    || fail "the runtime capture omitted the trusted changelog cache output"
else
  fail "the runtime capture rejected its canonical cache path: $(cat "$tmp/guard.out")"
fi
: >"$runtime_output"
if run_guard "$runtime_step" "RUNNER_TEMP=$runtime_temp" \
  "VERJSON_CHANGELOG_TOOL_CACHE=$tmp/attacker-cache" \
  "GITHUB_OUTPUT=$runtime_output"; then
  fail "the runtime capture accepted a cache outside runner.temp"
else
  grep -qF "release verification cache must be job-scoped" "$tmp/guard.out" \
    && pass "the runtime capture rejects a cache redirected through GITHUB_ENV" \
    || fail "the runtime capture rejected an attacker cache for another reason: $(cat "$tmp/guard.out")"
fi
rm -rf "$tmp/sandbox/CHANGELOG"

# The escape hatch that keeps the generated file un-edited: an adopter whose
# suite is not `npm test` commits scripts/release-verify.sh instead.
printf '%s\n' '#!/usr/bin/env bash' 'echo "npm $*"' >"$tmp/bin/npm"
chmod +x "$tmp/bin/npm"
if run_guard "$suite_step" "PATH=$tmp/bin:$PATH" "RELEASE_VERIFICATION_PATH=$tmp/bin:$PATH"; then
  pass "the default suite runs when no release-verify.sh is present"
else
  fail "the default suite failed: $(cat "$tmp/guard.out")"
fi
grep -q '^npm test$' "$tmp/guard.out" \
  && pass "the default suite runs npm test" \
  || fail "the default suite never ran npm test: $(cat "$tmp/guard.out")"

printf '%s\n' '#!/usr/bin/env bash' \
  'echo "npm $*"' \
  'if [ "$1 $2" = "run typecheck" ]; then exit 4; fi' >"$tmp/bin/npm"
if run_guard "$suite_step" "PATH=$tmp/bin:$PATH" "RELEASE_VERIFICATION_PATH=$tmp/bin:$PATH" PACKAGE_VERSION=4.5.6; then
  fail "a failing default suite still passed the verify job"
else
  suite_rc=$?
  [ "$suite_rc" -eq 4 ] \
    && pass "a failing default suite preserves its exit status" \
    || fail "a failing default suite exited $suite_rc instead of 4"
  grep -qF 'Release verification failed against stamped dispatch version 4.5.6. Check for the hardcoded-version footgun:' "$tmp/guard.out" \
    && pass "a default-suite failure receives the stamped-version diagnostic (#862)" \
    || fail "a default-suite failure omits the stamped-version diagnostic: $(cat "$tmp/guard.out")"
  ! grep -qE '^npm run lint|^npm test$' "$tmp/guard.out" \
    && pass "the default suite stops at its first failing command" \
    || fail "the default suite continued after typecheck failed: $(cat "$tmp/guard.out")"
fi
printf '%s\n' '#!/usr/bin/env bash' 'echo "npm $*"' >"$tmp/bin/npm"
chmod +x "$tmp/bin/npm"

mkdir -p "$tmp/sandbox/scripts"
cat >"$tmp/sandbox/scripts/release-verify.sh" <<EOF
#!/usr/bin/env bash
set -e
test "\$VERJSON_CHANGELOG_TOOL_CACHE" = "\$RUNNER_TEMP/verjson-changelog-tools" \\
  || { echo HOOK_CACHE_NOT_JOB_SCOPED; exit 5; }
mkdir -p "\$VERJSON_CHANGELOG_TOOL_CACHE/$sha"
printf verified >"\$VERJSON_CHANGELOG_TOOL_CACHE/$sha/changelog.py"
echo REPO_HOOK_RAN
EOF
chmod +x "$tmp/sandbox/scripts/release-verify.sh"
release_runner_temp="$tmp/release-runner-temp"
mkdir -p "$release_runner_temp"
ambient_release_cache="/proc/verjson-persistent-changelog-cache"
export VERJSON_CHANGELOG_TOOL_CACHE="$ambient_release_cache"
verify_cache_step="$tmp/verify-cache-step.sh"
python3 - "$release" >"$verify_cache_step" <<'PY'
import sys, yaml
doc = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))
for step in doc["jobs"]["verify"]["steps"]:
    if step.get("name") == "Prepare job-scoped changelog tool cache":
        print(step["run"])
PY
verify_github_env="$tmp/verify-github-env"
RUNNER_TEMP="$release_runner_temp" GITHUB_ENV="$verify_github_env" \
  bash -eo pipefail "$verify_cache_step"
release_cache="$(sed -n 's/^VERJSON_CHANGELOG_TOOL_CACHE=//p' "$verify_github_env")"
if run_guard "$suite_step" "PATH=$tmp/bin:$PATH" "RELEASE_VERIFICATION_PATH=$tmp/bin:$PATH" \
  "RUNNER_TEMP=$release_runner_temp" "VERJSON_CHANGELOG_TOOL_CACHE=$release_cache"; then
  pass "the suite step runs an adopter's release-verify.sh"
else
  fail "the suite step failed with a hook present: $(cat "$tmp/guard.out")"
fi
{ grep -q '^REPO_HOOK_RAN$' "$tmp/guard.out" && ! grep -q '^npm test$' "$tmp/guard.out"; } \
  && pass "the hook replaces the default suite instead of running alongside it" \
  || fail "the hook did not replace the default suite: $(cat "$tmp/guard.out")"
[ "$(cat "$release_cache/$sha/changelog.py" 2>/dev/null)" = verified ] \
  && [ "$VERJSON_CHANGELOG_TOOL_CACHE" = "$ambient_release_cache" ] \
  && [ ! -e "$ambient_release_cache" ] \
  && pass "the verify hook overrides a hostile persistent cache and populates a cold SHA beneath runner.temp (#630)" \
  || fail "the verify hook cannot populate its job-scoped changelog cache"

# Removing the generated job override must reproduce the adopter failure: the
# repository hook inherits the hostile host cache and cannot create its cold SHA.
verify_without_cache="$tmp/release-without-verify-cache.yml"
cp "$release" "$verify_without_cache"
sed -i '/^      - name: Prepare job-scoped changelog tool cache$/,+1d' "$verify_without_cache"
missing_cache_step="$tmp/missing-verify-cache-step.sh"
python3 - "$verify_without_cache" >"$missing_cache_step" <<'PY'
import sys, yaml
doc = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))
for step in doc["jobs"]["verify"]["steps"]:
    if step.get("name") == "Prepare job-scoped changelog tool cache":
        print(step["run"])
PY
[ ! -s "$missing_cache_step" ] || fail "the verify-cache removal mutation left an override step"
# The hook's own cache check exits 5, which the suite step passes through; any
# earlier refusal in the step exits 1.
expect_guard_rejection "removing the verify override reproduces the hostile persistent-cache failure (#630)" \
  "the verify hook survived removal of the runner.temp cache override" \
  5 HOOK_CACHE_NOT_JOB_SCOPED \
  "$suite_step" "PATH=$tmp/bin:$PATH" "RELEASE_VERIFICATION_PATH=$tmp/bin:$PATH" \
  "VERJSON_CHANGELOG_TOOL_CACHE=$ambient_release_cache"
unset VERJSON_CHANGELOG_TOOL_CACHE

# A failing hook must fail the job, or the verify gate is decorative.
printf '%s\n' '#!/usr/bin/env bash' 'exit 3' >"$tmp/sandbox/scripts/release-verify.sh"
if run_guard "$suite_step" "PATH=$tmp/bin:$PATH" "RELEASE_VERIFICATION_PATH=$tmp/bin:$PATH" PACKAGE_VERSION=9.8.7 NODE_AUTH_TOKEN=do-not-print-this; then
  fail "a failing release-verify.sh still passed the verify job"
else
  suite_rc=$?
  [ "$suite_rc" -eq 3 ] \
    && pass "a failing release-verify.sh preserves its exit status" \
    || fail "a failing release-verify.sh exited $suite_rc instead of 3"
  grep -qF 'Release verification failed against stamped dispatch version 9.8.7. Check for the hardcoded-version footgun:' "$tmp/guard.out" \
    && pass "a suite failure diagnoses the stamped version and hardcoded-version footgun (#862)" \
    || fail "a suite failure omits the stamped-version diagnostic: $(cat "$tmp/guard.out")"
  ! grep -qF 'do-not-print-this' "$tmp/guard.out" \
    && pass "the stamped-version diagnostic does not expose the verification credential" \
    || fail "the stamped-version diagnostic leaked the verification credential"
fi

# Committing the hook without the executable bit is the ordinary way to get this
# wrong, and an existence test that only asks `-x` reads it as "no hook here" and
# silently runs `npm test` instead. The adopter then watches a green release
# verified by a suite they deliberately replaced.
printf '%s\n' '#!/usr/bin/env bash' 'echo REPO_HOOK_RAN' >"$tmp/sandbox/scripts/release-verify.sh"
chmod 644 "$tmp/sandbox/scripts/release-verify.sh"
expect_guard_rejection "a non-executable release-verify.sh fails the job instead of falling back" \
  "a non-executable release-verify.sh was ignored and the job passed on the wrong suite" \
  1 "::error::scripts/release-verify.sh exists but is not executable, so this release would silently fall back to the default Node suite." \
  "$suite_step" "PATH=$tmp/bin:$PATH" "RELEASE_VERIFICATION_PATH=$tmp/bin:$PATH"
if grep -q 'chmod' "$tmp/guard.out"; then
  pass "the failure tells the adopter to chmod +x the hook"
else
  fail "the non-executable failure does not name the fix: $(cat "$tmp/guard.out")"
fi
if grep -q '^npm test$' "$tmp/guard.out"; then
  fail "the default suite ran anyway, which is the fallback this case exists to reject"
else
  pass "the default suite does not run behind an unusable hook"
fi
rm -rf "$tmp/sandbox/scripts"

# The generated caller is dispatch-only, and no repository workflow triggered
# by pull_request may acquire the private release credential. Comments showing
# caller examples do not count; executable YAML does.
while IFS= read -r workflow; do
  if grep -qE '^  pull_request:|^  pull_request_target:' "$workflow" \
    && grep -qF 'secrets.NODE_AUTH_TOKEN' "$workflow"; then
    fail "an untrusted pull-request workflow exposes secrets.NODE_AUTH_TOKEN: $workflow"
  fi
done < <(find "$root/.github/workflows" -maxdepth 1 -type f -name '*.yml' -print)
pass "pull-request workflows do not receive the private release credential"

# --- generator hygiene, matching the sibling modes ---------------------------

# Every generator refusal exits 2 on stderr with nothing on stdout; the stderr
# line is what names the guard.
expect_generator_rejection() {
  # expect_generator_rejection <pass label> <accepted label> <first stderr line> <generator args...>
  local label="$1" accepted="$2" reason="$3" gen_rc=0
  shift 3
  LC_ALL=C bash "$gen" "$@" >"$tmp/gen.out" 2>"$tmp/gen.err" || gen_rc=$?
  if [ "$gen_rc" -eq 0 ]; then
    fail "$accepted"
  elif [ "$gen_rc" -eq 2 ] && [ ! -s "$tmp/gen.out" ] && [ "$(head -n 1 "$tmp/gen.err")" = "$reason" ]; then
    pass "$label"
  else
    fail "$label: rejected for another reason (exit $gen_rc): $(cat "$tmp/gen.err")"
  fi
}

for bad in 'main' "$(printf 'main\n    if: false')" '../../evil' "${sha^^}" "${sha}0" ''; do
  expect_generator_rejection "release-node rejects a non-commit ref: '${bad//$'\n'/\\n}'" \
    "release-node accepted a non-commit ref: '$bad'" \
    'gen-changelog-caller.sh: ref must be a 40-character lowercase commit SHA' \
    release-node "$bad"
done

expect_generator_rejection "a bare 'release' mode is refused so no stack is chosen implicitly" \
  "a bare 'release' mode emitted output; the stack must be named explicitly" \
  'gen-changelog-caller.sh: unknown mode; the usage line lists every mode' \
  release "$sha"

# A called workflow cannot exceed its caller's grant: a callee job asking for a
# scope the caller withheld ends the dispatch as a zero-job startup_failure with
# no annotation (#1747). Compare the real callee file, so the next permission
# change there cannot ship unnoticed.
cat >"$tmp/check_callee_grants.py" <<'PY'
import os
import re
import sys

import yaml

caller_path, workflows_dir = sys.argv[1:]
RANK = {"none": 0, "read": 1, "write": 2}
SCOPES = (
    "actions", "attestations", "checks", "contents", "deployments", "discussions",
    "id-token", "issues", "models", "packages", "pages", "pull-requests",
    "repository-projects", "security-events", "statuses",
)
# GitHub resolves owner/repo case-insensitively (#1682); the path and ref are exact.
CALLER_USES = re.compile(r"([^/]+/[^/]+)/\.github/workflows/([\w.-]+\.ya?ml)@\S+")
THIS_REPOSITORY = "verjson/.github"
NESTED_USES = re.compile(r"\./\.github/workflows/([\w.-]+\.ya?ml)")


def declared(job, top):
    """Expand a job's permissions, inherited from the top level; None when neither declares any."""
    block = job.get("permissions") if job.get("permissions") is not None else top
    if block is None:
        return None
    if isinstance(block, str):
        if block not in ("read-all", "write-all"):
            raise SystemExit(f"unsupported permissions value: {block!r}")
        return {scope: block.split("-")[0] for scope in SCOPES}
    unknown = [k for k, v in block.items() if k not in SCOPES or v not in RANK]
    if unknown:
        raise SystemExit(f"unrecognized permission entries: {unknown}")
    return {scope: block.get(scope, "none") for scope in SCOPES}


def capped(asked, cap):
    return {scope: min(asked[scope], cap[scope], key=RANK.__getitem__) for scope in SCOPES}


def check_callee(label, callee_file, grant, chain=()):
    """Every job in callee_file must fit inside grant, the calling job's token."""
    if callee_file in chain:
        cycle = " -> ".join(chain + (callee_file,))
        problems.append(f"{label} closes a reusable-workflow cycle: {cycle}")
        return
    callee_path = os.path.join(workflows_dir, callee_file)
    if not os.path.exists(callee_path):
        problems.append(f"{label} delegates to {callee_file}, which is not in this repository")
        return
    callee = yaml.safe_load(open(callee_path, encoding="utf-8"))
    callee_top = callee.get("permissions")
    for job_name, job in callee["jobs"].items():
        # A called job that declares nothing inherits the grant; it cannot ask for more.
        asked = declared(job, callee_top) or grant
        for scope, level in asked.items():
            if RANK[grant[scope]] < RANK[level]:
                problems.append(
                    f"{label} grants {scope}: {grant[scope]} but "
                    f"{callee_file} job {job_name} needs {scope}: {level}"
                )
        if "uses" not in job:
            continue
        nested = NESTED_USES.fullmatch(str(job["uses"]))
        if not nested:
            problems.append(
                f"{callee_file} job {job_name} calls {job['uses']!r}, "
                "which is not a local reusable workflow"
            )
            continue
        check_callee(
            f"{label} via {callee_file} job {job_name}",
            nested.group(1),
            capped(asked, grant),
            chain + (callee_file,),
        )


caller = yaml.safe_load(open(caller_path, encoding="utf-8"))
caller_top = caller.get("permissions")
problems = []
checked = 0
for name, job in caller["jobs"].items():
    if "uses" not in job:
        continue
    checked += 1
    match = CALLER_USES.fullmatch(str(job["uses"]))
    if not match or match.group(1).lower() != THIS_REPOSITORY:
        problems.append(f"{name} calls {job['uses']!r}, which is not a reusable workflow in this repository")
        continue
    granted = declared(job, caller_top)
    if granted is None:
        problems.append(f"caller job {name} declares no permissions")
        continue
    check_callee(name, match.group(2), granted)
if not checked:
    problems.append("no job delegates to a reusable workflow")
print("\n".join(problems))
sys.exit(1 if problems else 0)
PY

callee_workflows="$root/.github/workflows"

# Every generated workflow that calls a reusable workflow is compared, not only
# release-node: each mode is an independent emitter, so one mode's grant being
# right says nothing about the next. Modes are classified against the
# generator's dispatch arms, which must match its usage list, so a new mode
# cannot escape the comparison by being left out of this table.
grant_cases=(
  "workflow"
  "generated-artifacts"
  "generated-artifacts-with-adr-index"
  "release-node"
  "release-artifact --build-runner ubuntu-24.04"
  "release-snapshot"
  "release-propose --autonomy propose"
  "release-propose --autonomy dispatch"
)
no_reusable_call_modes=(pr-gate)
non_workflow_modes=(adr-index-generator adr-index-test codeowners renderer contract-test)

# Prints one line per coverage gap in the generator at $1, nothing when every
# mode it dispatches is classified.
mode_coverage_problems() {
  local generator="$1" usage_modes arm_modes classified_modes case_args generator_mode
  usage_modes="$(sed -n 's/.*usage: $(basename "$0") {\([^}]*\)}.*/\1/p' "$generator" | tr '|' '\n' | sort -u)"
  local dispatch_arms unrecognized_arm
  # Every column-2 line of the last top-level `case "$mode" in` is an arm. Labels
  # may be quoted or alternated; anything else is reported as "!<line>" rather
  # than skipped, so an arm the parser cannot read fails the guard.
  dispatch_arms="$(awk '/^case "\$mode" in$/ { arms = ""; in_case = 1; next }
    in_case && /^esac$/ { in_case = 0; dispatch = arms; next }
    in_case && /^  [^ ]/ && !/^  (#|;;)/ {
      line = $0; pattern = substr(line, 3); close_at = index(pattern, ")")
      if (!close_at) { arms = arms "!" line "\n"; next }
      count = split(substr(pattern, 1, close_at - 1), labels, "|")
      for (i = 1; i <= count; i++) {
        label = labels[i]; gsub(/^ +| +$/, "", label)
        if (label ~ /^".*"$/ || label ~ /^\047.*\047$/) label = substr(label, 2, length(label) - 2)
        if (label == "*") continue
        arms = arms (label ~ /^[a-z][a-z0-9-]*$/ ? label : "!" line) "\n"
      }
    }
    END { printf "%s", dispatch }' "$generator")"
  arm_modes="$(grep -v '^!' <<<"$dispatch_arms" | sort -u)"
  while IFS= read -r unrecognized_arm; do
    echo "generator dispatch arm '$unrecognized_arm' is not a recognized mode label"
  done < <(grep '^!' <<<"$dispatch_arms" | sed 's/^!//' | sort -u)
  if [ -z "$usage_modes" ]; then
    echo "could not read the generator's mode list from its usage line"
  fi
  if [ -z "$arm_modes" ]; then
    echo "could not read the generator's mode dispatch arms"
    return
  fi
  comm -23 <(printf '%s\n' "$arm_modes") <(printf '%s\n' "$usage_modes") \
    | sed 's/.*/generator mode & is dispatched but missing from its usage line/'
  comm -13 <(printf '%s\n' "$arm_modes") <(printf '%s\n' "$usage_modes") \
    | sed 's/.*/generator usage lists mode & but no dispatch arm handles it/'
  classified_modes=" ${no_reusable_call_modes[*]} ${non_workflow_modes[*]} "
  for case_args in "${grant_cases[@]}"; do
    classified_modes+="${case_args%% *} "
  done
  while IFS= read -r generator_mode; do
    case "$classified_modes" in
      *" $generator_mode "*) ;;
      *) echo "generator mode $generator_mode is not classified for the callee grant comparison" ;;
    esac
  done <<<"$arm_modes"
}

mode_coverage_problems "$gen" >"$tmp/modes.out"
if [ -s "$tmp/modes.out" ]; then
  fail "the generator's modes are not all classified: $(cat "$tmp/modes.out")"
else
  pass "every mode the generator dispatches is classified for the callee grant comparison"
fi

# The usage line is documentation; the dispatch arms are what runs. A mode added
# as an arm alone must still be caught, however its label is written: $1
# describes the arm, $2 is its column-2 line, the rest are lines the guard must
# report.
expect_arm_caught() {
  local description="$1" arm="$2" unlisted_gen="$tmp/gen-unlisted-mode.sh" expected missing=""
  shift 2
  awk -v arm="$arm" '{ print } /^case "\$mode" in$/ { print arm; print "    exit 0"; print "    ;;" }' \
    "$gen" >"$unlisted_gen"
  mode_coverage_problems "$unlisted_gen" >"$tmp/modes.out"
  for expected in "$@"; do
    grep -qxF "$expected" "$tmp/modes.out" || missing+=" [$expected]"
  done
  if cmp -s "$gen" "$unlisted_gen"; then
    fail "the $description mutation changed nothing; the mode guard is unproven"
  elif [ -z "$missing" ]; then
    pass "a dispatch-only $description is caught"
  else
    fail "a dispatch-only $description was not caught; missing$missing in: $(cat "$tmp/modes.out")"
  fi
}

expect_arm_caught "arm" '  release-foo)' \
  'generator mode release-foo is dispatched but missing from its usage line' \
  'generator mode release-foo is not classified for the callee grant comparison'
expect_arm_caught "quoted arm" '  "release-foo")' \
  'generator mode release-foo is dispatched but missing from its usage line' \
  'generator mode release-foo is not classified for the callee grant comparison'
expect_arm_caught "alternation arm" "  release-foo | 'release-bar')" \
  'generator mode release-foo is dispatched but missing from its usage line' \
  'generator mode release-bar is dispatched but missing from its usage line'
expect_arm_caught "unparseable arm" '  release-+([a-z]))' \
  "generator dispatch arm '  release-+([a-z]))' is not a recognized mode label"

for case_args in "${grant_cases[@]}"; do
  read -r -a gen_args <<<"$case_args"
  caller="$tmp/grants-${case_args// /_}.yml"
  if ! bash "$gen" "${gen_args[0]}" "$sha" "${gen_args[@]:1}" >"$caller" 2>"$tmp/gen.err"; then
    fail "$case_args failed to generate: $(cat "$tmp/gen.err")"
  elif python3 "$tmp/check_callee_grants.py" "$caller" "$callee_workflows" >"$tmp/grants.out" 2>&1; then
    pass "$case_args grants every reusable-workflow job what its callee declares (#1747)"
  else
    fail "$case_args under-grants a reusable workflow: $(cat "$tmp/grants.out")"
  fi
done

# pr-gate runs its job inline; assert that rather than leaving it out silently.
for excluded_mode in "${no_reusable_call_modes[@]}"; do
  caller="$tmp/grants-$excluded_mode.yml"
  if ! bash "$gen" "$excluded_mode" "$sha" >"$caller" 2>"$tmp/gen.err"; then
    fail "$excluded_mode failed to generate: $(cat "$tmp/gen.err")"
  elif python3 "$tmp/check_callee_grants.py" "$caller" "$callee_workflows" >"$tmp/grants.out" 2>&1; then
    fail "$excluded_mode is excluded from the grant comparison but the checker accepted it as a caller"
  elif [ "$(cat "$tmp/grants.out")" = "no job delegates to a reusable workflow" ]; then
    pass "$excluded_mode calls no reusable workflow, so it has no callee grant to compare"
  else
    fail "$excluded_mode is excluded from the grant comparison but: $(cat "$tmp/grants.out")"
  fi
done

# A mode listed as non-workflow must not emit a reusable-workflow call; otherwise
# moving a caller mode into that list would skip the comparison. Match the YAML
# key, not the substring: contract-test greps for a caller's uses: line.
reusable_call_pattern='^[[:space:]]*(-[[:space:]]+)?uses:[[:space:]]*[^[:space:]]*\.github/workflows/'
snapshot_calls="$(grep -cE "$reusable_call_pattern" "$tmp/grants-release-snapshot.yml")"
snapshot_edges="$(grep -E "$reusable_call_pattern" "$tmp/grants-release-snapshot.yml" | awk '{print $2}')"
expected_snapshot_edges="$(printf 'verJSON/.github/.github/workflows/%s@%s\n' \
  snapshot-release-policy.yml "$sha" changelog-snapshot-policy.yml "$sha" snapshot-release-policy.yml "$sha")"
if [ "$snapshot_calls" = 3 ] && [ "$snapshot_edges" = "$expected_snapshot_edges" ]; then
  pass "the reusable-call pattern finds the three pinned snapshot and policy calls"
else
  fail "the reusable-call pattern must find the three pinned snapshot and policy calls"
fi
for excluded_mode in "${non_workflow_modes[@]}"; do
  if ! bash "$gen" "$excluded_mode" "$sha" >"$tmp/non-workflow.out" 2>"$tmp/gen.err"; then
    fail "$excluded_mode failed to generate: $(cat "$tmp/gen.err")"
  elif grep -nE "$reusable_call_pattern" "$tmp/non-workflow.out" >"$tmp/non-workflow.hits"; then
    fail "$excluded_mode is listed as non-workflow but calls a reusable workflow: $(cat "$tmp/non-workflow.hits")"
  else
    pass "$excluded_mode emits no reusable-workflow call"
  fi
done
# The negative control: contract-test does name a caller's uses: line, inside a
# grep, and the pattern must not mistake that for a call.
if [ "$(bash "$gen" contract-test "$sha" | grep -cF 'uses: verJSON/.github/.github/workflows/')" -ge 1 ] \
  && [ "$(bash "$gen" contract-test "$sha" | grep -cE "$reusable_call_pattern")" = 0 ]; then
  pass "the reusable-call pattern ignores contract-test's quoted uses: reference"
else
  fail "the reusable-call pattern does not separate contract-test's quoted uses: reference from a call"
fi

# --- fixtures for each checker branch ------------------------------------------

# Asserts the checker rejects $2 against the workflows in $3 with exactly $4 as
# its whole report, so an extra or missing finding fails too.
expect_grant_report() {
  local description="$1" caller="$2" workflows="$3" expected="$4"
  if python3 "$tmp/check_callee_grants.py" "$caller" "$workflows" >"$tmp/grants.out" 2>&1; then
    fail "$description was accepted"
  elif [ "$(cat "$tmp/grants.out")" = "$expected" ]; then
    pass "$description is rejected"
  else
    fail "$description was rejected for the wrong reason: $(cat "$tmp/grants.out")"
  fi
}

# Copies this repository's workflows to a fixture directory named $1 and applies
# each JSON edit in $2.. to the workflow it names: ["file", "set"|"del",
# "dotted.key", value]. A missing key fails loudly, so a fixture cannot go stale
# into a no-op.
cat >"$tmp/edit_workflows.py" <<'PY'
import json
import os
import sys

import yaml

workflows_dir, *edits = sys.argv[1:]
for edit in edits:
    name, op, dotted, *value = json.loads(edit)
    path = os.path.join(workflows_dir, name)
    doc = yaml.safe_load(open(path, encoding="utf-8"))
    *parents, leaf = dotted.split(".")
    node = doc
    for key in parents:
        node = node[key]
    if op == "del":
        del node[leaf]
    elif op == "set":
        node[leaf] = value[0]
    else:
        raise SystemExit(f"unknown fixture edit: {op!r}")
    open(path, "w", encoding="utf-8").write(yaml.safe_dump(doc, sort_keys=False))
PY
fixture_workflows() {
  local fixture="$tmp/fixture-$1"
  shift
  rm -rf "$fixture"
  cp -R "$callee_workflows" "$fixture"
  # Runs inside $(...), where fail would not count: report on stderr and print no
  # path, so the caller's exact-report assertion fails instead.
  python3 "$tmp/edit_workflows.py" "$fixture" "$@" || { echo "fixture edit failed: $*" >&2; return 1; }
  printf '%s\n' "$fixture"
}

grant_caller="$tmp/grants-changelog-release.yml"
cat >"$grant_caller" <<EOF
name: Changelog release permission test
on:
  workflow_call:
jobs:
  release:
    uses: verJSON/.github/.github/workflows/changelog-release.yml@$sha
    permissions:
      actions: read
      contents: read
      pull-requests: read
    with:
      release_environment: release-app
      contract_ref: $sha
      version: 1.2.3
EOF
grant_uses="verJSON/.github/.github/workflows/changelog-release.yml@$sha"

# A calling job with no permissions anywhere gets the repository's default token,
# which this test cannot see; guessing write-all would accept any callee.
ungranted="$tmp/no-permissions.yml"
python3 - "$grant_caller" "$ungranted" <<'PY'
import sys
import yaml
caller = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))
del caller["jobs"]["release"]["permissions"]
yaml.safe_dump(caller, open(sys.argv[2], "w", encoding="utf-8"), sort_keys=False)
PY
if python3 "$tmp/check_callee_grants.py" "$ungranted" "$callee_workflows" >"$tmp/grants.out" 2>&1; then
  fail "a calling job that declares no permissions was accepted"
elif grep -qxF 'caller job release declares no permissions' "$tmp/grants.out"; then
  pass "a calling job with no declared permissions is rejected rather than assumed write-all"
else
  fail "the no-permissions case was rejected for the wrong reason: $(cat "$tmp/grants.out")"
fi

# The caller grants pull-request reads, but the intermediate job caps them.

expect_grant_report "a nested callee asking for more than its calling job grants" \
  "$grant_caller" \
  "$(fixture_workflows nested-over-ask \
    '["app-key-environment.yml", "set", "jobs.validate-ai-review-key.permissions.pull-requests", "read"]')" \
  "release via changelog-release.yml job app-key-policy grants pull-requests: none but app-key-environment.yml job validate-ai-review-key needs pull-requests: read"
without_nested_cap="$(fixture_workflows nested-cap-removed \
  '["changelog-release.yml", "set", "jobs.app-key-policy.permissions.pull-requests", "read"]' \
  '["app-key-environment.yml", "set", "jobs.validate-ai-review-key.permissions.pull-requests", "read"]')"
if python3 "$tmp/check_callee_grants.py" "$grant_caller" "$without_nested_cap" >"$tmp/grants.out" 2>&1; then
  if [ -z "$(cat "$tmp/grants.out")" ]; then
    pass "nested pull-request request succeeds when the intermediate cap is removed"
  else
    fail "removing the intermediate cap left unexpected findings: $(cat "$tmp/grants.out")"
  fi
else
  fail "removing the intermediate cap did not clear the nested request: $(cat "$tmp/grants.out")"
fi

# GitHub rejects a reusable-workflow cycle; the recursion must report one rather
# than overflow the stack.
expect_grant_report "a reusable-workflow cycle" \
  "$grant_caller" \
  "$(fixture_workflows cycle \
    '["changelog-release.yml", "set", "jobs.loop", {"uses": "./.github/workflows/changelog-release.yml", "permissions": {"actions": "read", "contents": "read"}}]')" \
  "release via changelog-release.yml job loop closes a reusable-workflow cycle: changelog-release.yml -> changelog-release.yml"

# Only this repository's reusable workflows are on disk here; a foreign
# owner/repo with the same file name is a different workflow (#1682 casing aside).
foreign_caller="$tmp/foreign-owner.yml"
sed "s#uses: verJSON/.github/.github/workflows/changelog-release.yml@$sha#uses: someone-else/.github/.github/workflows/changelog-release.yml@$sha#" \
  "$grant_caller" >"$foreign_caller"
expect_grant_report "a caller delegating to another repository's workflow of the same name" \
  "$foreign_caller" "$callee_workflows" \
  "release calls 'someone-else/.github/.github/workflows/changelog-release.yml@$sha', which is not a reusable workflow in this repository"

local_caller="$tmp/local-uses.yml"
sed "s#uses: $grant_uses#uses: ./.github/workflows/changelog-release.yml#" "$grant_caller" >"$local_caller"
expect_grant_report "a caller job whose uses: is not a reusable workflow in this repository" \
  "$local_caller" "$callee_workflows" \
  "release calls './.github/workflows/changelog-release.yml', which is not a reusable workflow in this repository"

missing_caller="$tmp/missing-callee.yml"
sed "s#/changelog-release\.yml@#/missing-callee.yml@#" "$grant_caller" >"$missing_caller"
expect_grant_report "a caller delegating to a workflow absent from this repository" \
  "$missing_caller" "$callee_workflows" \
  "release delegates to missing-callee.yml, which is not in this repository"

remote_nested="verJSON/.github/.github/workflows/app-key-environment.yml@$sha"
expect_grant_report "a nested uses: that is not a local reusable workflow" \
  "$grant_caller" \
  "$(fixture_workflows remote-nested \
    '["changelog-release.yml", "set", "jobs.app-key-policy.uses", "'"$remote_nested"'"]')" \
  "changelog-release.yml job app-key-policy calls '$remote_nested', which is not a local reusable workflow"

# A job with no declared grant inherits its callee's top-level grant, and that
# inherited grant remains bounded by the caller's permission set.
expect_grant_report "a nested callee over-asking beneath a job that inherits its grant" \
  "$grant_caller" \
  "$(fixture_workflows inherited-grant \
    '["changelog-release.yml", "del", "permissions"]' \
    '["changelog-release.yml", "del", "jobs.app-key-policy.permissions"]' \
    '["app-key-environment.yml", "set", "jobs.validate-ai-review-key.permissions.issues", "write"]')" \
  "release via changelog-release.yml job app-key-policy grants issues: none but app-key-environment.yml job validate-ai-review-key needs issues: write"

# A callee's top level is the default for jobs that declare nothing, and only
# for those jobs.
expect_grant_report "a callee top-level over-asking for a job that inherits it" \
  "$grant_caller" \
  "$(fixture_workflows callee-top-level \
    '["changelog-release.yml", "set", "permissions.issues", "write"]' \
    '["changelog-release.yml", "del", "jobs.release.permissions"]')" \
  "release grants issues: none but changelog-release.yml job release needs issues: write"

recased_caller="$tmp/recased-owner.yml"
sed "s#uses: verJSON/.github/#uses: Verjson/.GitHub/#" "$grant_caller" >"$recased_caller"
if cmp -s "$grant_caller" "$recased_caller"; then
  fail "the owner-casing mutation changed nothing; case-insensitive matching is unproven"
elif python3 "$tmp/check_callee_grants.py" "$recased_caller" "$callee_workflows" >"$tmp/grants.out" 2>&1; then
  pass "this repository's owner/repo is matched case-insensitively"
else
  fail "a re-cased verJSON/.github reference was not compared: $(cat "$tmp/grants.out")"
fi

withheld="$tmp/release-withheld-actions.yml"
awk '/^    uses: .*node-release\.yml@/ { in_publish = 1 }
  in_publish && /^      actions: read$/ { in_publish = 0; next }
  { print }' "$release" >"$withheld"
if cmp -s "$release" "$withheld"; then
  fail "the actions: read mutation changed nothing; the grant comparison is unproven"
elif python3 "$tmp/check_callee_grants.py" "$withheld" "$callee_workflows" >"$tmp/grants.out" 2>&1; then
  fail "a caller withholding actions: read from the publish job was accepted"
elif grep -qF 'publish grants actions: none but node-release.yml job release needs actions: read' "$tmp/grants.out"; then
  pass "a caller withholding actions: read is rejected by the grant comparison"
else
  fail "the grant comparison rejected the mutation for the wrong reason: $(cat "$tmp/grants.out")"
fi

[ "$fails" -eq 0 ] || { echo "$fails test(s) failed."; exit 1; }
echo "All tests passed."
