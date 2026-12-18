#!/usr/bin/env bash
# Verjson/.github#173/#174: keep this published workflow package portable
# without allowing Verjson-owned jobs to drift back to GitHub-hosted runners.
set -uo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
workflows="$root/.github/workflows"
# Both suffixes. Every sweep below used to glob `*.yml` alone, so a workflow
# named `.yaml` — which GitHub runs identically — evaded all of them (#401 review).
shopt -s nullglob
workflow_files=("$workflows"/*.yml "$workflows"/*.yaml)
shopt -u nullglob
# An empty array would make every `grep … "${workflow_files[@]}"` below read
# STDIN and hang forever instead of failing — a sweep that scans nothing must
# not look like a sweep that found nothing.
[ "${#workflow_files[@]}" -gt 0 ] || { echo "FAIL - no workflow files found under $workflows"; exit 1; }
fails=0
pass() { printf 'ok   - %s\n' "$1"; }
fail() { printf 'FAIL - %s\n' "$1"; fails=$((fails + 1)); }

if python3 - "$root/renovate.json" <<'PY'
import json
import sys

rules = json.load(open(sys.argv[1], encoding="utf-8")).get("packageRules", [])
runner_rules = [
    rule for rule in rules
    if rule.get("matchManagers") == ["github-actions"]
    and rule.get("matchDepTypes") == ["github-runner"]
]
digest_rules = [
    rule for rule in rules
    if rule.get("groupName") == "github actions digests"
]
if len(runner_rules) != 1 or runner_rules[0].get("enabled") is not False:
    raise SystemExit("github-runner dependencies must be disabled for Renovate")
if (
    len(digest_rules) != 1
    or digest_rules[0].get("matchManagers") != ["github-actions", "custom.regex"]
    or digest_rules[0].get("matchPackageNames") != ["!ubuntu"]
):
    raise SystemExit("the action digest group must keep its manager scope and exclude the ubuntu runner package")
PY
then
  pass "Renovate leaves hosted runner labels under the coordinated baseline"
else
  fail "Renovate can propose an uncoordinated hosted runner migration"
fi

# A literal hosted selector is allowed only where fixed hosted placement is a
# reviewed security boundary. Inventory file AND job identity so another job in
# an allowed workflow cannot inherit the exception by proximity.
literal_hosted_job_sites() {
  local workflow
  for workflow in "$@"; do
    awk -v file="$(basename "$workflow")" '
      /^  [A-Za-z0-9_-]+:$/ {
        job = $1
        sub(/:$/, "", job)
      }
      /^    runs-on:[[:space:]]+(\[)?ubuntu-(24\.04|latest)([][:space:],]|$)/ {
        print file ":" job ":" $0
      }
    ' "$workflow"
  done | sort
}

literal_hosted_sites="$(literal_hosted_job_sites "${workflow_files[@]}")"
expected_literal_hosted_sites=$'actions-ci.yml:hosted-compatibility-tests:    runs-on: ubuntu-24.04\ncontainer-deployment.yml:verify-default-branch:    runs-on: ubuntu-24.04\nai-privileged-merge.yml:cleanup_arm_receipt:    runs-on: ubuntu-24.04\nai-privileged-merge.yml:invalid_verjson_route:    runs-on: ubuntu-24.04\nai-privileged-merge.yml:validate_privileged_lane:    runs-on: ubuntu-24.04\napp-key-environment.yml:validate:    runs-on: ubuntu-24.04\ngate-rearm.yml:app-key-policy:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:acquire-private-node-dependencies:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:attest-sbom:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:candidate-manifest:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:evict-node-modules-transfer:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:mirror-gar:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:post-publish-smoke:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:prepare:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:publish-base:    runs-on: ubuntu-24.04\ncontainer-candidate-publish.yml:publish-derived:    runs-on: ubuntu-24.04\ncontainer-release.yml:promote:    runs-on: ubuntu-24.04\nprivileged-merge-conformance.yml:audit:    runs-on: ubuntu-24.04'
expected_literal_hosted_sites="$(printf '%s\n' \
  "$expected_literal_hosted_sites" \
  $'container-candidate-publish.yml:public-call-guard:    runs-on: ubuntu-24.04' \
  $'changelog-contract-fleet-report.yml:report:    runs-on: ubuntu-24.04' \
  $'quality-review.yml:review:    runs-on: ubuntu-24.04' \
 $'ai-privileged-merge.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\nai-promotion-retry.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\nai-review-merge.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04' \
 $'changelog-release.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\ncontainer-deployment-review-producer.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\ncontainer-deployment.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04' \
 $'container-release.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\nnotify-umbrella.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\nrelease-dispatch.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04' \
 $'release-propose.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04\nrenovate-compatibility-canary.yml:reject-public-pull-request-caller:    runs-on: ubuntu-24.04' \
  $'cli-projects-package-surface-required.yml:admission:    runs-on: ubuntu-24.04\ncli-projects-package-surface-required.yml:package-surface:    runs-on: ubuntu-24.04' \
  $'node-release.yml:prepare:    runs-on: ubuntu-24.04\nnode-release.yml:public-call-guard:    runs-on: ubuntu-24.04\nnode-release.yml:release:    runs-on: ubuntu-24.04\nnode-release.yml:retention:    runs-on: ubuntu-24.04' \
  $'node-ci.yml:artifact-mode-gate:    runs-on: ubuntu-24.04\nnode-ci.yml:artifact-preflight:    runs-on: ubuntu-24.04\nnode-ci-protected.yml:artifact-mode-gate:    runs-on: ubuntu-24.04\nnode-ci-protected.yml:artifact-preflight:    runs-on: ubuntu-24.04' \
  $'node-ci.yml:deferred-ci:    runs-on: ubuntu-24.04\nnode-ci-protected.yml:deferred-ci:    runs-on: ubuntu-24.04' \
 $'verjson-ci.yml:ci:    runs-on: ubuntu-24.04\nverjson-ci.yml:reject-profile:    runs-on: ubuntu-24.04\nverjson-ci.yml:reject-public-profile:    runs-on: ubuntu-24.04' \
  $'playwright-profile-hosted-acceptance.yml:hosted-profile-acceptance:    runs-on: ubuntu-24.04' \
  $'snapshot-release-policy.yml:check:    runs-on: ubuntu-24.04' \
  $'arb-merge-gate.yml:merge:    runs-on: ubuntu-24.04\narb-merge-gate-sweep.yml:sweep:    runs-on: ubuntu-24.04\narb-merge-gate-sweep.yml:dispatch:    runs-on: ubuntu-24.04' \
  | sort)"

validate_literal_hosted_inventory() {
  local sites="$1"
  [ "$sites" = "$expected_literal_hosted_sites" ] || {
    printf 'fixed hosted selector inventory drifted: %s\n' "$sites" >&2
    return 1
  }
}
if inventory_error="$(validate_literal_hosted_inventory "$literal_hosted_sites" 2>&1)"; then
  pass "reviewed security-boundary jobs use exact fixed hosted selectors"
else
  fail "$inventory_error"
fi

if python3 - "$workflows/playwright-profile-hosted-acceptance.yml" <<'PY'
import re
import sys

path = sys.argv[1]
with open(path, encoding="utf-8") as stream:
    lines = stream.read().splitlines()
source = "\n".join(lines)
# Expression conjunctions are the only ampersands; any other is a YAML anchor.
assert "&" not in source.replace("&&", "") and "*" not in source and "<<:" not in source
on_index = lines.index("on:")
next_top_level = next(
    (index for index in range(on_index + 1, len(lines))
     if lines[index] and not lines[index][0].isspace()),
    len(lines),
)
trigger_keys = {
    match.group(1)
    for line in lines[on_index + 1:next_top_level]
    if (match := re.fullmatch(r"  ([A-Za-z0-9_-]+):", line))
}
permissions_index = lines.index("permissions:")
permissions_end = next(
    (index for index in range(permissions_index + 1, len(lines))
     if lines[index] and not lines[index][0].isspace()),
    len(lines),
)
permission_lines = [
    line for line in lines[permissions_index + 1:permissions_end]
    if line.strip() and not line.lstrip().startswith("#")
]
jobs_index = lines.index("jobs:")
job_headers = [
    match.group(1)
    for line in lines[jobs_index + 1:]
    if (match := re.fullmatch(r"  ([A-Za-z0-9_-]+):", line))
]
job_start = lines.index("  hosted-profile-acceptance:")
job_end = next(
    (index for index in range(job_start + 1, len(lines))
     if lines[index].startswith("  ") and not lines[index].startswith("    ")
     and lines[index].endswith(":")),
    len(lines),
)
job_lines = lines[job_start + 1:job_end]
run_index = next((index for index, line in enumerate(job_lines)
                  if line == "    runs-on: ubuntu-24.04"), None)
assert trigger_keys == {"pull_request"}
assert permission_lines == ["  contents: read"]
assert job_headers == ["hosted-profile-acceptance"]
assert "    if: github.event.pull_request.head.repo.full_name == github.repository && !github.event.pull_request.draft" in job_lines
assert not any(re.match(r"^ {4}(strategy|uses|with|permissions|secrets)\s*:", line)
               for line in job_lines)
assert not re.search(r"\bsecrets\b|\bgithub\.token\b", source, re.IGNORECASE)
assert run_index is not None and run_index > 0
assert job_lines[run_index - 1] == "    # runner-lane: fixed-hosted-profile-acceptance"
PY
then
pass "fixed hosted acceptance has only the authorized workflow/job/marker/selector tuple"
else
fail "fixed hosted acceptance exceeded its exact same-repository hosted boundary"
fi
if python3 - "$root/.github/workflows/actions-ci.yml" <<'PY'
import copy
import sys

import yaml

with open(sys.argv[1], encoding="utf-8") as stream:
    document = yaml.safe_load(stream)


def validate_hosted_compatibility_job(candidate):
    jobs = candidate["jobs"]
    fixed_hosted_jobs = {
        "hosted-compatibility-tests",
    }
    unexpected = sorted(
        job_id
        for job_id, job in jobs.items()
        if job_id not in fixed_hosted_jobs
        and isinstance(job, dict)
        and job.get("runs-on") == "ubuntu-24.04"
    )
    if unexpected:
        raise AssertionError(
            "literal hosted selector escaped compatibility job: "
            + ",".join(unexpected)
        )
    for target in fixed_hosted_jobs:
        if jobs.get(target, {}).get("runs-on") != "ubuntu-24.04":
            raise AssertionError(f"{target} must own literal hosted selector")


validate_hosted_compatibility_job(document)
mutant = copy.deepcopy(document)
mutant["jobs"]["hosted-compatibility-tests"]["runs-on"] = (
    document["jobs"]["shell-tests"]["runs-on"]
)
mutant["jobs"]["shell-tests"]["runs-on"] = "ubuntu-24.04"
assert sum(
    isinstance(job, dict) and job.get("runs-on") == "ubuntu-24.04"
    for job in mutant["jobs"].values()
) == 1
try:
    validate_hosted_compatibility_job(mutant)
except AssertionError as error:
    assert str(error) == (
        "literal hosted selector escaped compatibility job: shell-tests"
    )
    print("ok   - another actions-ci job cannot occupy the hosted exception")
else:
    raise AssertionError("another actions-ci job occupied the hosted exception")
PY
then
  pass "actions-ci hosted exception is bound to the compatibility job identity"
else
  fail "actions-ci hosted exception escaped the compatibility job identity"
fi

literal_hosted="$(
  awk 'NR == FNR { reviewed[$0] = 1; next } !($0 in reviewed)' \
    <(printf '%s\n' "$expected_literal_hosted_sites") \
    <(printf '%s\n' "$literal_hosted_sites")
)"
[ -z "$literal_hosted" ] \
  && pass "Verjson-local jobs contain no unreviewed literal GitHub-hosted runs-on selector" \
  || fail "unreviewed literal GitHub-hosted selectors found: $literal_hosted"

# A hosted fallback may only ever be reached by a caller OUTSIDE Verjson. A
# Verjson-owned job that resolves to `ubuntu-24.04` is not a soft fallback — it
# is a guaranteed failure, because GitHub-hosted minutes are unfunded for this
# org (#189). Every Verjson route must therefore land on self-hosted capacity
# the caller is actually admitted to (ADR 0033).
# The premise above is FALSE as stated and is corrected by ADR 0047/0048:
# hosted minutes are free for PUBLIC repositories (billing measured 2026-08-01);
# private ones are capped by a spending limit, which is a budget knob rather than
# an impossibility. The invariant that still holds is narrower — a Verjson job
# must not land on hosted *by accident*. Deliberate, reviewed routes are allowed.
#
# Sanctioned exceptions:
#  * actionlint's `github-hosted-runner` input (ADR 0026) — explicit per-caller
#    opt-in, never a default a Verjson caller falls into.
#  * `CI_RUNNER_FASTLANE` (ADR 0047/0048) — the fast lane. Selected by an
#    org variable, so it is repointable at self-hosted capacity without editing
#    a workflow, and it always carries a fallback.
#  * `fleet-watchdog.yml` — polices the self-hosted fleet, so gating it on that
#    fleet would leave it queued behind the jam it exists to clear. It runs only
#    in this repository, which is public, so its minutes are free.
#  * `arb-merge-gate.yml` and `arb-merge-gate-sweep.yml` (ADR 0514) — hold the
#    merge-gate App key or its tokens, so, as for privileged-merge-conformance below,
#    an exact fixed hosted selector keeps mutable variables and persistent workers from
#    choosing where they run. They run only in this public repository.
#  * `privileged-merge-conformance.yml` — holds the privileged audit token, so
#    its exact fixed hosted selector prevents mutable variables or a persistent
#    worker from choosing the token's execution environment (ADR 0089).
#  * `snapshot-release-policy.yml`'s `check` job — the broker admits only
#    GitHub-hosted OIDC assertions for this exact policy workflow (ADR 0324).
#  * `ai-privileged-merge.yml`'s one-minute `cleanup_arm_receipt` job — carries
#    no secret or environment, receives only a validated artifact ID after the
#    exact merged head is confirmed, and uses fixed hosted capacity to keep the
#    deletion cleanup independent of persistent fleet state (ADR 0207).
#  * `ai-privileged-merge.yml`'s invalid-route guard — deliberately carries no
#    credential and uses fixed hosted capacity so unavailable visibility or an
#    unregistered route produces an observable failure without trusting a
#    persistent worker or mutable placement variable (ADR 0089).
#  * container candidate publication and release promotion — every job that
#    contributes deployable bytes or attestations uses fixed hosted capacity so
#    the managed fleet cannot act as its own provenance root (ADR 0148).
#  * `actions-ci.yml`'s compatibility-contract job — the contract requires
#    bubblewrap, which the persistent platform image does not provide. Its
#    literal hosted image is pinned by ADR 0146 and aggregated into the existing
#    required context rather than falling back or passing conditionally.
#  * the tail of a lane chain, `vars.CI_LANE_FALLBACK || '["ubuntu-24.04"]'`
#    — ADR 0040's portability contract. It is only reached when an organization
#    has no lane variable set at all, and hosted is the one landing that works
#    without knowing anything about its fleet. The tail it replaces named a
#    Verjson fleet label, which put a fleet rename inside a file that every
#    consumer would have had to edit (#401).
#  * node-ci's secretless acquisition job (ADR 0086) — it carries a package
#    credential while reading a PR-controlled lockfile, so it may use only the
#    isolated untrusted lane or a fresh hosted runner, never the trusted fallback.
#  * node-ci's `deferred-ci` job (ADR 0178) — it exists only on a defer, checks
#    nothing out, declares `permissions: {}`, and runs one `echo` plus `exit 1`.
#    Its entire purpose is to CONCLUDE non-SUCCESS, and a saturated or offline
#    self-hosted lane would leave it PENDING instead — indistinguishable from a
#    queued run to the rollup assertion that reads it. It consumes none of the
#    compute or credential reach this policy protects, so fixed hosted placement
#    is the reviewed route. Job identity is bound by the exact inventory above.
# * node-ci `build-test`'s secretless fallback (ADR 0234 amendment) — the
#   literal hosted term is used only on non-success eligibility or a falsy
#   parsed lane. The configured lane remains authoritative on success; an
#   exact-site check below binds the exception to both node-ci twins.
# Exact raw hosted selectors are governed by the file/job inventory above;
# this expression sweep handles portable fallbacks and other embedded routes.
# The generated release callers' selector (gen-changelog-caller.sh
# release_runner_expr) is a verJSON-guarded route whose hosted fallback is
# reachable only outside verJSON; it is governed by
# generated-changelog-selector-policy.test.py and appears here since this
# repository adopted its own generated release-snapshot caller (#1374).
# node-ci build-test's literal secretless fallback is an exact-site exception.
# Bind it to jobs.build-test in both twins and reject every other job/workflow.
if python3 - "$workflows" <<'PY'
from pathlib import Path
import sys

import yaml

workflow_dir = Path(sys.argv[1])
secretless_fallback = "(inputs.secretless-pr || inputs.secretless-trusted-ref) && 'ubuntu-24.04'"
actual = []
for path in sorted((*workflow_dir.glob("*.yml"), *workflow_dir.glob("*.yaml"))):
    document = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    jobs = document.get("jobs", {}) if isinstance(document, dict) else {}
    if not isinstance(jobs, dict):
        continue
    for job_name, job in jobs.items():
        if not isinstance(job, dict):
            continue
        runs_on = job.get("runs-on", "")
        if isinstance(runs_on, str) and secretless_fallback in runs_on:
            actual.extend((path.name, job_name) for _ in range(runs_on.count(secretless_fallback)))
expected = [("node-ci-protected.yml", "build-test"), ("node-ci.yml", "build-test")]
if sorted(actual) != expected:
    print(f"secretless literal fallback sites: {sorted(actual)!r}")
    raise SystemExit(1)
PY
then
  pass "the literal secretless hosted fallback is confined to both node-ci build-test jobs"
else
  fail "the literal secretless hosted fallback is not confined to both node-ci build-test jobs"
fi

unsafe_portable="$(
  grep -HnE "^    runs-on:.*ubuntu-(24\\.04|latest)" "${workflow_files[@]}" \
    | grep -v "github.repository_owner != 'Verjson' && 'ubuntu-24.04'" \
    | grep -v "github.repository_owner == 'Verjson'.*|| 'ubuntu-24.04'" \
    | grep -vF "github.repository_owner == 'Verjson' && (vars.CI_RUNNER_DEFAULT || '[\"self-hosted\",\"general\"]') || '[\"ubuntu-24.04\"]'" \
    | awk -F: -v expected="    runs-on: \${{ fromJSON(github.event.repository.private != true && '[\"ubuntu-24.04\"]' || github.repository_owner == 'verJSON' && (vars.CI_RUNNER_DEFAULT || '[\"self-hosted\",\"general\"]') || '[\"ubuntu-24.04\"]') }}" \
      '!($1 ~ /(^|\/)release\.yml$/ && $2 ~ /^[0-9]+$/ && NF == 4 && $3 ":" $4 == expected)' \
    | grep -vE '/ai-privileged-merge\.yml:[0-9]+:.*github\.event\.repository\.visibility == '\''public'\'' && '\''ubuntu-24\.04'\''.*self-hosted.*general' \
    | grep -vE ':[0-9]+:[[:space:]]+runs-on: ubuntu-24\.04$' \
    | grep -v "inputs.github-hosted-runner" \
    | grep -v "vars.CI_RUNNER_FASTLANE" \
 | grep -vF "runs-on: \${{ (github.event_name == 'pull_request' || github.event_name == 'pull_request_review' || github.event_name == 'pull_request_review_comment' || github.event_name == 'merge_group' || github.event_name == 'pull_request_target') && github.event.repository.private != true && 'ubuntu-24.04' || (github.event.repository.private == true && fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]') || 'ubuntu-24.04') }}" \
    | grep -vF "runs-on: \${{ (github.event_name == 'pull_request' || github.event_name == 'pull_request_review' || github.event_name == 'pull_request_review_comment' || github.event_name == 'merge_group' || github.event_name == 'pull_request_target') && github.event.repository.private != true && 'ubuntu-24.04' || (fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]')) }}" \
    | grep -v "vars.CI_LANE_UNTRUSTED || '\[\"ubuntu-24.04\"\]'" \
    | sed "s/vars\.CI_LANE_FALLBACK || '\\[\"ubuntu-24\.04\"\\]'//" \
    | grep -E "ubuntu-(24\\.04|latest)" \
    || true
)"

# Every self-hosted lane selector must end at CI_LANE_FALLBACK. A chain that
# stops at its own lane variable leaves an org that set only the fallback with an
# empty `runs-on`, and one that stops before the hosted tail leaves an org with no
# lane variables unplaceable — the queue-forever failure, one level up from the
# literal labels this replaced.
#
# The OS-scoped lanes of ADR 0103 (#814) are the one exception, and it runs the
# other way: `CI_LANE_TRUSTED_MACOS` and `_WINDOWS` must carry NO fallback,
# because degrading a macOS leg to Linux produces a non-installable artifact
# behind a green check. The trailing `([^A-Z_]|$)` is what encodes that — without
# it, `CI_LANE_TRUSTED_MACOS` matches the `TRUSTED` alternative and this
# rule would demand exactly the fallback ADR 0103 forbids. The exception is
# encoded here rather than left for the OS lane to evade.
lane_selector_pattern="vars\\.CI_LANE_(TRUSTED|UNTRUSTED|PRIVILEGED)([^A-Z_]|\$)"
lane_without_fallback="$(
  grep -HnE "^    runs-on:.*$lane_selector_pattern" "${workflow_files[@]}" \
    | grep -v "vars.CI_LANE_FALLBACK" \
    | grep -v "vars.CI_LANE_UNTRUSTED || '\[\"ubuntu-24.04\"\]'" || true
)"

# The exception, asserted directly rather than inferred from a green sweep. This
# repository has no OS-lane workflow — R5 forbids one — so the narrowing above
# is unobservable against the live tree, and a revert to the unanchored pattern
# would leave every assertion in this file passing. Both polarities, because
# over-narrowing (dropping the ordinary lanes) fails just as silently.
grep -qE "$lane_selector_pattern" \
  <<<"    runs-on: \${{ fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK) }}" \
  && ! grep -qE "$lane_selector_pattern" \
    <<<"    runs-on: \${{ fromJSON(vars.CI_LANE_TRUSTED_MACOS) }}" \
  && pass "the fallback rule binds the ordinary lanes and exempts the OS-scoped lanes (ADR 0103)" \
  || fail "the fallback rule's OS-lane exception drifted: it must match CI_LANE_TRUSTED and not CI_LANE_TRUSTED_MACOS"
[ -z "$lane_without_fallback" ] \
  && pass "every lane selector falls through to CI_LANE_FALLBACK" \
  || fail "lane selector that cannot degrade: $lane_without_fallback"

# No `runs-on` may name a fleet label. The lane variables exist so that a relabel,
# a provider move, or a pool rename is an org-variable edit — never a pull request
# in this repository, and never one in each of ~90 consumers (ADR 0041).
# Keyed on the LITERAL ARRAY, not on the word `self-hosted`: `runs-on: [general]`
# is just as unplaceable after a relabel, and keying on the word let it through
# (#401 review). Hosted literals are caught separately by `literal_hosted`.
fleet_label="$(
  grep -HnE "^    runs-on:[[:space:]]*\[" "${workflow_files[@]}" \
    | grep -vE '/ai-privileged-merge\.yml:[0-9]+:[[:space:]]+runs-on: \[self-hosted, general\]$' \
    | grep -vE "/runner-canary\\.yml:[0-9]+:[[:space:]]+runs-on: \\[self-hosted, '\\\$\\{\\{ inputs\\.runner_label \\}\\}'\\]$" \
    || true
)"
[ -z "$fleet_label" ] \
  && pass "no runs-on names a fleet label; lanes are selected by intent" \
  || fail "runs-on names a fleet label instead of a lane: $fleet_label"

# The fast lane must keep a fallback: a bare `fromJSON(vars.X)` with no `||`
# breaks every consumer the moment the variable is unset.
fastlane_no_fallback="$(
  grep -HnE "^    runs-on:.*CI_RUNNER_FASTLANE" "${workflow_files[@]}" \
    | grep -v "CI_RUNNER_FASTLANE ||" || true
)"
[ -z "$fastlane_no_fallback" ] \
  && pass "every fast-lane selector keeps a fallback for an unset variable" \
  || fail "fast-lane selector without a fallback: $fastlane_no_fallback"
[ -z "$unsafe_portable" ] \
  && pass "hosted fallbacks are reachable only by callers outside Verjson" \
  || fail "hosted fallback reachable by a Verjson caller: $unsafe_portable"

grep -qF "github.event.repository.private != true && 'ubuntu-24.04' || (fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK" "$workflows/gate-rearm.yml" \
  && pass "the required authorization arm routes through the trusted organization lane" \
  || fail "gate-rearm required-workflow lane routing drifted"

grep -qF "github.repository_owner != 'Verjson'" "$workflows/actionlint.yml" \
  && grep -qF 'vars.CI_LANE_FALLBACK' "$workflows/actionlint.yml" \
  && pass "actionlint preserves its bounded external hosted compatibility path" \
  || fail "actionlint runner contract drifted"

# ADR 0047 moved this suite off the shared pool through the fast-lane variable;
# ADR 0235 narrows it further. Every actions-ci job runs code a pull request
# controls in a public repository, so each one selects the ephemeral untrusted
# lane with the hosted tail and NO persistent fallback: an unset untrusted lane
# must degrade to hosted, never to CI_LANE_FALLBACK. Pinned per job, inverted, so
# an appended job on any other selector fails here as well as in
# public-pr-runner-isolation.test.py. The compatibility job's literal hosted
# image is bound by the exact inventory at the top of this file.
off_untrusted="$(
  grep -E '^    runs-on:' "$workflows/actions-ci.yml" \
    | grep -vxF "    runs-on: \${{ fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]') }}" \
    | grep -vxF '    runs-on: ubuntu-24.04' \
    || true
)"
untrusted_jobs="$(grep -cxF "    runs-on: \${{ fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]') }}" "$workflows/actions-ci.yml")"
[ -z "$off_untrusted" ] && [ "$untrusted_jobs" -ge 5 ] \
  && pass "repository shell validation routes every job through the untrusted lane with a hosted tail (ADR 0235)" \
  || fail "actions-ci untrusted-lane routing drifted (ADR 0235): ${off_untrusted:-only $untrusted_jobs routed jobs}"

# These used to be pinned to the literal `[self-hosted, general]`. A literal label
# is a rename away from an unplaceable job, and GitHub does not fail an
# unplaceable job — it queues it with no diagnostic. That is not hypothetical:
# the fleet moved GCP→DigitalOcean and `Verjson/verjson-identity-lifecycle`'s
# `generated-docs` job asked for `[self-hosted, GCP]`, a label no runner carries
# any more, until `35c1efa1` (#401). Repository-local jobs now select the lane the same way
# every reusable workflow does — through the variable, with a fallback — so a
# relabel is an org-variable flip rather than a pull request per workflow, which
# is what ADR 0041 requires.
#
# runner-admission-reconcile.yml is absent because it must observe the general
# pool from outside that pool (#401, ADR 0054).
local_workflow=rework-reconcile.yml
# Part of #1831: private keeps TRUSTED||FALLBACK; public/unclassified take
# the untrusted hosted lane (same shape as the observe-set batch).
expected_local_runs_on="runs-on: \${{ github.event.repository.private == true && fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]') || fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]') }}"
off_lane="$(
  grep -E '^    runs-on:' "$workflows/$local_workflow" \
    | grep -vF "$expected_local_runs_on" \
    || true
)"
if [ -n "$off_lane" ]; then
  fail "$local_workflow has a repository-local job that drifted from the private→trusted / else→untrusted shape: $off_lane"
else
  pass "$local_workflow selects private→trusted / else→untrusted by name"
fi

# Inverted AND pinned to the whole line. "No line says [self-hosted, general]"
# would stay green if a second job were appended on any other literal; a prefix
# match on `fromJSON(vars.CI_RUNNER_FASTLANE` would stay green if the
# selector were tidied into the chained form actions-ci.yml uses, which ends at
# the general pool — putting the monitor back inside what it watches (#401 review).
off_fastlane="$(
  grep -E '^    runs-on:' "$workflows/runner-admission-reconcile.yml" \
    | grep -vF "runs-on: \${{ fromJSON(vars.CI_RUNNER_FASTLANE || '[\"ubuntu-24.04\"]') }}" \
    || true
)"
if [ -n "$off_fastlane" ]; then
  fail "runner-admission-reconcile.yml has a job off the fast lane, watching the pool from inside it (#401): $off_fastlane"
else
  pass "the admission monitor is routed off the pool it watches"
fi


# --------------------------------------------------------------------------
# Runner routing policy (ADR 0033, supersedes the ADR 0031 allowlist).
#
# Three tiers, resolved in order:
#   1. an explicit `runner` input                      — per-caller override
#   2. caller outside Verjson                          — 'ubuntu-24.04'
#   3. private Verjson repository                     — default org variable
#   4. public or unresolved Verjson repository        — untrusted org variable
#
# Every case below evaluates the REAL `runs-on:` expression awk-extracted from
# the workflow (single source of truth — no copy of any expression lives here).
# --------------------------------------------------------------------------

# With no lane variable set at all, the defined landing is the portable hosted
# default — the trailing `'["ubuntu-24.04"]'` in every lane chain. That is the
# portability contract of ADR 0040, not a safety net: it exists so an org with
# none of these variables lands somewhere sane. It replaces a hardcoded
# `["self-hosted","general"]` tail, which named a fleet label from inside a file
# a rename cannot reach (#401).
UNSET_LANDING='["ubuntu-24.04"]'

# Extract the `runs-on:` value of one job block, verbatim.
extract_runs_on() {
  awk -v job="  $2:" '
    $0 == job { in_job = 1; next }
    in_job && /^  [^[:space:]#]/ { in_job = 0 }
    in_job && /^    runs-on:/ {
      sub(/^    runs-on:[[:space:]]*/, "")
      print
      exit
    }
  ' "$1"
}

evaluator="$(mktemp)"
mutated_workflow="$(mktemp)"
mutated_workflow_second="$(mktemp)"
trap 'rm -f "$evaluator" "$mutated_workflow" "$mutated_workflow_second"' EXIT
cat >"$evaluator" <<'JS'
// Evaluate the GitHub Actions expression subset used by `runs-on:`. The
// operators (&&, ||, ==, !=), single-quoted strings and value-returning
// short-circuit semantics are shared with JavaScript, so the extracted
// expression is evaluated as-is rather than reimplemented.
//
// `private` arrives as 'true' | 'false' | '' — the empty case models an event
// payload that carries no repository visibility, which tier 4 must catch.
//
// Actions compares mixed types by coercing to number (null -> 0, false -> 0,
// true -> 1), so `null == false` is TRUE there while JS `null == false` is
// false. Modelling unresolved visibility as 0 rather than undefined/null makes
// JS's own loose `==` agree with Actions on BOTH polarities: 0 == true is
// false, 0 == false is true. That matters because ai-review-merge.yml already
// makes this same decision with `== false`; a future flip here must be
// validated against real semantics, not against a model that only happens to
// agree with the polarity in use today.
const vm = require('node:vm');
const [, , raw, repository, runnerInput, priv, varDefault, varUntrusted, varFastlane, runnerLabelsInput, varOverflow] = process.argv;
// `inputs.github-hosted-runner` is a legal Actions reference and an illegal JS
// one — bare, it parses as `inputs.github - hosted - runner`. Rewriting it to a
// bracket access is what lets actionlint.yml be EVALUATED here rather than only
// grepped, which is how its visibility polarity went untested until ADR 0050.
const body = raw.trim().replace(/^\$\{\{/, '').replace(/\}\}$/, '')
  .replace(/inputs\.github-hosted-runner/g, "inputs['github-hosted-runner']")
  .replace(/inputs\.secretless-pr/g, "inputs['secretless-pr']")
  .replace(/inputs\.secretless-trusted-ref/g, "inputs['secretless-trusted-ref']");
const github = {
  repository,
  repository_owner: repository.split('/')[0],
  // EVENT_NAME selects ADR 0235's pull_request branches; every other case
  // models a push, which is what an unset event_name evaluated as before.
  event_name: process.env.EVENT_NAME ?? 'push',
  event: {
    repository: {
      private: priv === '' ? 0 : priv === 'true',
      // A STRING, and the reason ADR 0050 routes on it. `private` is a boolean
      // that Actions coerces to 0 when the payload omits it, so `private ==
      // false` is TRUE for an unreadable repository as well as a public one —
      // a fail-OPEN that would spend hosted minutes on a repo it could not
      // read. `visibility` is '' in that case, and '' == 'public' is false.
      visibility: priv === '' ? '' : priv === 'true' ? 'private' : 'public',
    },
  },
};
// `github-hosted-runner` is modelled as false throughout: it is the per-caller
// opt-in of ADR 0026, so every case here is the default one where a Verjson
// caller has NOT opted in.
//
// `runner_labels` is the merge workflows' equivalent override and is modelled
// as '' when omitted, which is what Actions passes for an optional string input
// with no default. Modelling it as undefined would agree by accident: both are
// falsy, so the omitted-input cases would pass while nothing proved a SUPPLIED
// value is honoured — the assertion that fails when it is not modelled at all.
const inputs = {
  runner: runnerInput,
  runner_labels: runnerLabelsInput === undefined ? '' : runnerLabelsInput,
  privileged_lane: varDefault,
  'github-hosted-runner': false,
  // node-ci's two mutually exclusive secretless modes (ADR 0086, ADR 0097).
  // SECRETLESS_MODE selects at most one; unset models a credentialed caller.
  'secretless-pr': process.env.SECRETLESS_MODE === 'pr',
  'secretless-trusted-ref': process.env.SECRETLESS_MODE === 'trusted-ref',
};
// preflight resolves the TARGET repository's visibility and publishes it as a
// STRING ('true' | 'false' | '' when unreadable). gate and dispatch-merge route
// on that rather than on `github.event.repository`, because on the dispatch path
// the event repository is the dispatcher, not the target.
  const needs = {
    // Secretless build-test evaluates this dependency before its configured
    // untrusted lane; other expressions do not read this fixture.
    eligibility: { result: process.env.ELIGIBILITY_RESULT ?? 'success' },
    // TARGET_PRIVATE separates preflight's API lookup from the event payload.
    preflight: { outputs: { target_private: process.env.TARGET_PRIVATE ?? priv } },
    resolve_privileged_route: { outputs: { selector: '' } },
  };
// An unset Actions variable is the empty string, not undefined.
const vars = {
  // Lane variables name what the work IS (ADR 0040). The pool variables they
  // replace are kept in the model, not because any workflow still reads them,
  // but because an org mid-migration still has both set and a stray reference
  // would otherwise resolve to undefined here and pass.
  CI_LANE_TRUSTED: varDefault,
  CI_LANE_UNTRUSTED: varUntrusted,
  // Privileged and fallback share the private-lane fixture, following the same
  // reasoning the isolated lane used: call sites supply one self-hosted value,
  // and the preference ORDER is pinned by the structural assertions below
  // rather than by these values. A case that sets varDefault to '' therefore
  // models "this org has no lane variables at all", whose defined landing is
  // the portable hosted default.
  CI_LANE_PRIVILEGED: varDefault,
  CI_LANE_FALLBACK: varDefault,
  CI_RUNNER_DEFAULT: varDefault,
  CI_RUNNER_UNTRUSTED: varUntrusted,
  CI_RUNNER_ISOLATED: varDefault,
  CI_RUNNER_FASTLANE: varFastlane,
  // ADR 0053's overflow lane, and the one variable that MUST come from its own
  // fixture rather than being left off the model. It is the FIRST term of the
  // tail in all three ai-review-merge.yml chains, and the organization sets it
  // org-wide today, so omitting it from `vars` resolves it to `undefined` here
  // and every case silently asserts a route production cannot currently
  // produce. Unset is '' (an unset Actions variable is the empty string), so a
  // case that leaves it out still models "this org has not enabled overflow" —
  // deliberately, rather than by accident.
  CI_RUNNER_OVERFLOW: varOverflow === undefined ? '' : varOverflow,
};
const fromJSON = (value) => JSON.parse(value);
// GitHub Actions string equality and contains() are case-insensitive; JS === is not.
// This evaluator is therefore stricter than production. `contains` is kept even
// though the routing expressions no longer use it (the ADR 0031 allowlist is
// retired) because ai-review-merge.yml still does, and this evaluator is the
// obvious thing to reach for the next time a runs-on expression needs checking.
const contains = (haystack, needle) =>
  Array.isArray(haystack)
    ? haystack.some((item) => item === needle)
    : String(haystack).includes(needle);

// Evaluate in a fresh vm context rather than `new Function` (#187). The input is
// awk-extracted from workflow files in this repository, so it is not untrusted
// today — anyone who can edit those can already edit this .test.sh, which bash
// executes outright. The change is about the pattern, not this call site: a
// context built from a null-prototype object exposes no `process`, `require`,
// `fetch`, or module loader, so the same helper stays safe if it is ever pointed
// at a workflow from a fork or another org.
//
// This is hardening, not a security boundary — Node documents `vm` as not a
// sandbox against hostile code. What it does buy: ambient authority is gone by
// construction, and the timeout bounds a pathological expression instead of
// hanging CI.
const context = vm.createContext(
  Object.assign(Object.create(null), { github, inputs, needs, vars, fromJSON, contains }),
);
const resolved = vm.runInContext(`(${body})`, context, {
  timeout: 5000,
  filename: 'runs-on-expression',
});
process.stdout.write(
  typeof resolved === 'string' ? resolved : JSON.stringify(resolved),
);
JS

# A missing evaluator must fail the suite, never silently skip these cases.
if ! command -v node >/dev/null 2>&1; then
  fail "node is required to evaluate the extracted runs-on expression"
  exit 1
fi

# The evaluator must carry no ambient authority (#187). These probes are what
# stops a future revert to `new Function` for ambient globals such as `process`;
# the `require` probe separately documents that neither evaluator exposes the
# CommonJS wrapper's module-local loader.
assert_no_ambient() {
  local expression="$1" symbol="$2"
  local out
  out="$(node "$evaluator" "$expression" Verjson/example '' true '' '' 2>&1)" && {
    fail "evaluator resolved '$symbol' instead of rejecting it: $out"
    return
  }
  case "$out" in
    *"$symbol is not defined"*) pass "evaluator context exposes no $symbol" ;;
    *) fail "evaluator rejected '$symbol' for the wrong reason: $out" ;;
  esac
}

assert_no_ambient '${{ process.env.HOME }}' process
assert_no_ambient '${{ require("node:fs") }}' require

# assert_route <workflow> <job> <repo> <runner-input> <private> <var-default> <var-untrusted> <expected> <label> [var-fastlane] [runner-labels-input] [var-overflow]
#
# `runner-labels-input` is separate from `runner-input` rather than folded into
# it: they are different inputs on different workflows (`inputs.runner` on the
# reusable CI workflows, `inputs.runner_labels` on the two merge workflows), and
# one fixture feeding both would make a case pass for the wrong reason the first
# time a workflow reads both.
assert_route() {
  local workflow="$1" job="$2" repository="$3" runner_input="$4" priv="$5"
  local var_default="$6" var_untrusted="$7" expected="$8" label="$9"
  local var_fastlane="${10-}" runner_labels="${11-}" var_overflow="${12-}"
  local resolved
  resolved="$(resolve_route "$workflow" "$job" "$repository" "$runner_input" \
    "$priv" "$var_default" "$var_untrusted" "$var_fastlane" "$runner_labels" \
    "$var_overflow")" || {
    fail "$label — $resolved"
    return
  }
  [ "$resolved" = "$expected" ] \
    && pass "$label" \
    || fail "$label (expected '$expected', got '$resolved')"
}

resolve_route() {
  local workflow="$1" job="$2" repository="$3" runner_input="$4" priv="$5"
  local var_default="$6" var_untrusted="$7" var_fastlane="$8"
  local runner_labels="$9" var_overflow="${10-}"
  local expression
  expression="$(extract_runs_on "$workflow" "$job")"
  if [ -z "$expression" ]; then
    echo "could not extract runs-on for job '$job' from $(basename "$workflow")"
    return 1
  fi
  if [ "$expression" = "ubuntu-24.04" ]; then
    printf '%s' "$expression"
    return 0
  fi
  node "$evaluator" "$expression" "$repository" "$runner_input" \
    "$priv" "$var_default" "$var_untrusted" "$var_fastlane" "$runner_labels" \
    "$var_overflow" 2>&1
}

mutate_job_expression() {
  local source="$1" job="$2" old="$3" new="$4" destination="$5"
  awk -v job="  $job:" -v old="$old" -v new="$new" '
    $0 == job { in_job = 1 }
    in_job && /^    runs-on:/ {
      at = index($0, old)
      if (at > 0) {
        $0 = substr($0, 1, at - 1) new substr($0, at + length(old))
      }
      in_job = 0
    }
    { print }
  ' "$source" >"$destination"
}

fixed_hosted_provenance_targets() {
  cat <<'TARGETS'
ai-privileged-merge.yml cleanup_arm_receipt
container-candidate-publish.yml prepare
container-candidate-publish.yml acquire-private-node-dependencies
container-candidate-publish.yml publish-base
container-candidate-publish.yml publish-derived
container-candidate-publish.yml attest-sbom
container-candidate-publish.yml candidate-manifest
container-candidate-publish.yml mirror-gar
container-candidate-publish.yml post-publish-smoke
container-release.yml promote
TARGETS
}

validate_fixed_hosted_provenance_job() {
  local workflow="$1" job="$2" expression
  expression="$(extract_runs_on "$workflow" "$job")"
  [ "$expression" = "ubuntu-24.04" ] || {
    printf "hosted-provenance job %s/%s must use exact hosted selector 'ubuntu-24.04' (got '%s')\n" \
      "$(basename "$workflow")" "$job" "$expression" >&2
    return 1
  }
}

while read -r provenance_workflow provenance_job; do
  provenance_path="$workflows/$provenance_workflow"
  if provenance_error="$(validate_fixed_hosted_provenance_job \
    "$provenance_path" "$provenance_job" 2>&1)"; then
    pass "$provenance_workflow/$provenance_job uses exact hosted provenance"
  else
    fail "$provenance_error"
  fi

  for provenance_mutation in trusted-lane ubuntu-latest wrong-version; do
    case "$provenance_mutation" in
      trusted-lane)
        provenance_replacement='${{ fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK) }}'
        ;;
      ubuntu-latest)
        provenance_replacement='ubuntu-latest'
        ;;
      wrong-version)
        provenance_replacement='ubuntu-22.04'
        ;;
    esac
    mutate_job_expression "$provenance_path" "$provenance_job" \
      'ubuntu-24.04' "$provenance_replacement" "$mutated_workflow"
    if provenance_error="$(validate_fixed_hosted_provenance_job \
      "$mutated_workflow" "$provenance_job" 2>&1)"; then
      fail "$provenance_workflow/$provenance_job $provenance_mutation mutation survived"
    else
      case "$provenance_error" in
        *"must use exact hosted selector 'ubuntu-24.04'"*)
          pass "$provenance_workflow/$provenance_job rejects $provenance_mutation for exact hosted-provenance reason"
          ;;
        *)
          fail "$provenance_workflow/$provenance_job $provenance_mutation failed for wrong reason: $provenance_error"
          ;;
      esac
    fi
  done
done < <(fixed_hosted_provenance_targets)

retention_expression="$(extract_runs_on "$workflows/container-release.yml" retention)"
mutate_job_expression "$workflows/container-release.yml" retention \
  "$retention_expression" 'ubuntu-24.04' "$mutated_workflow"
mutated_release_sites="$(
  literal_hosted_job_sites "$mutated_workflow" \
    | sed "s#^$(basename "$mutated_workflow"):#container-release.yml:#"
)"
mutated_literal_hosted_sites="$(
  {
    printf '%s\n' "$literal_hosted_sites" | grep -v '^container-release\.yml:'
    printf '%s\n' "$mutated_release_sites"
  } | sort
)"
if inventory_error="$(validate_literal_hosted_inventory \
  "$mutated_literal_hosted_sites" 2>&1)"; then
  fail "unallowlisted container-release retention literal-hosted mutation survived"
else
  case "$inventory_error" in
    *"fixed hosted selector inventory drifted:"*)
      pass "unallowlisted literal-hosted job fails the exact inventory"
      ;;
    *)
      fail "unallowlisted literal-hosted mutation failed for wrong reason: $inventory_error"
      ;;
  esac
fi

# GitHub context selects terminal capacity directly; no runner-produced output
# is trusted to place the secret-bearing job. The exact admission guard is
# covered by the semantic privileged-caller contract, while this sweep executes
# the hosted, persistent, and external routing expressions.
# shellcheck disable=SC2043 # Keep this loop aligned with the privileged workflow set.
for privileged_workflow in ai-privileged-merge.yml; do
  privileged_path="$workflows/$privileged_workflow"
  privileged_runs_on="$(extract_runs_on "$privileged_path" privileged_merge)"
  ! grep -qE 'needs\..*outputs|resolve_privileged_route' <<<"$privileged_runs_on" \
    && pass "$privileged_workflow terminal route trusts no runner-produced selector" \
    || fail "$privileged_workflow terminal route trusts runner-produced placement data"

  mutate_job_expression "$privileged_path" privileged_merge \
    "$privileged_runs_on" '${{ fromJSON(needs.route.outputs.selector) }}' \
    "$mutated_workflow"
  mutated_privileged_runs_on="$(extract_runs_on "$mutated_workflow" privileged_merge)"
  grep -qE 'needs\..*outputs|resolve_privileged_route' <<<"$mutated_privileged_runs_on" \
    && pass "$privileged_workflow rejects runner-produced secret-bearing selector" \
    || fail "$privileged_workflow runner-produced selector mutation escaped"

  assert_route "$privileged_path" privileged_merge Verjson/.github '' false \
    '[]' '[]' \
    'ubuntu-24.04' \
    "$privileged_workflow — exact public canonical consumer takes fixed hosted capacity"

  assert_route "$privileged_path" privileged_merge Verjson/private-consumer '' true \
    '["ubuntu-24.04"]' '[]' \
    '["ubuntu-24.04"]' \
    "$privileged_workflow — private Verjson consumer takes the exact hosted lane"

  assert_route "$privileged_path" privileged_merge Acme/widgets '' true \
    '["self-hosted","isolated-canary"]' '["self-hosted","untrusted-canary"]' \
    'ubuntu-24.04' \
    "$privileged_workflow — external privileged caller retains hosted portability"

  # The escape hatch, exercised rather than assumed: a self-hosted consumer
  # OUTSIDE Verjson has no lane variables, so the input must still beat the
  # hosted portability route. Keeping the input is the reason #405 makes it
  # optional instead of deleting it.
  assert_route "$privileged_path" privileged_merge Acme/widgets '' true \
    '' '' \
    '["self-hosted","acme-fleet"]' \
    "$privileged_workflow — an off-Verjson fleet still wins via runner_labels" \
    '' '["self-hosted","acme-fleet"]'

  # #676 cutover: compare the input-backed expression with its exact admitted
  # hosted literal. This proves every current caller shape resolves as intended
  # without allowing a fallback or runner-produced selector.
  legacy_workflow="$mutated_workflow"
  mutate_job_expression "$privileged_path" privileged_merge \
    'fromJSON(inputs.privileged_lane)' \
    'fromJSON('\''["ubuntu-24.04"]'\'')' "$legacy_workflow"

  assert_same_existing_route() {
    local label="$1" repository="$2" private="$3" lane="$4" runner_labels="$5"
    local before after
    before="$(resolve_route "$legacy_workflow" privileged_merge "$repository" '' \
      "$private" "$lane" '' '' "$runner_labels" '')" || {
      fail "$label — legacy resolution failed: $before"
      return
    }
    after="$(resolve_route "$privileged_path" privileged_merge "$repository" '' \
      "$private" "$lane" '' '' "$runner_labels" '')" || {
      fail "$label — input-backed resolution failed: $after"
      return
    }
    [ "$after" = "$before" ] \
      && pass "$label resolves byte-identically before and after" \
      || fail "$label changed from '$before' to '$after'"
  }

  assert_same_existing_route "public Verjson caller without privileged_lane" \
    Verjson/.github false '' ''
  assert_same_existing_route "private Verjson generated caller with the admitted hosted literal" \
    Verjson/private-consumer true '["ubuntu-24.04"]' ''
  assert_same_existing_route "external hosted caller without privileged_lane" \
    Acme/widgets true '' ''
  assert_same_existing_route "external self-hosted caller without privileged_lane" \
    Acme/widgets true '' '["self-hosted","acme-fleet"]'
done

# #487 / ADR 0064. The requirement travels with the JOB, not with the file, so it
# is DISCOVERED rather than listed. #487 existed because ADR 0042 split
# `privileged_merge` into its own file and the overflow term did not follow it; a
# hardcoded pair list here would have had exactly the same blind spot, since
# nobody updates a list they do not know exists. Discovery means the next split
# fails this assertion instead of shipping silently.
#
# The predicate is deliberately NARROWER than "has a sleep loop". What ADR 0053
# is about is a job that holds a pool runner while waiting on OTHER WORK THAT
# ALSO NEEDS A POOL RUNNER — that circularity is the deadlock. So both halves are
# required: a `sleep` (it parks) AND a query against GitHub for the state of
# checks it does not itself run (what it parks ON).
#
# `sleep` alone is a false positive, and there is a live one: `node-ci.yml`'s
# `build-test` sleeps waiting for its own Docker Postgres to accept connections.
# That wait needs no runner and starves nothing, and routing the fleet's CI onto
# hosted overflow would be a far larger decision than #487 — reached by accident,
# through a loose regex, on a job nobody was looking at.
polling_jobs="$(
  for wf in "${workflow_files[@]}"; do
    awk -v file="$wf" '
      /^jobs:[[:space:]]*$/ { in_jobs = 1; next }
      !in_jobs { next }
      /^[^[:space:]#]/ { in_jobs = 0; next }
      # A job key: exactly two spaces of indent, inside `jobs:`. The optional
      # trailing comment is not cosmetic — without it, `  gate:  # note` is not
      # recognised as a key, so the job body that follows is attributed to the
      # PREVIOUS job. That misattribution is a false NEGATIVE in the direction
      # that matters: a poller inheriting a neighbour that already has overflow
      # passes while being unrouted.
      /^  [^[:space:]#][^:]*:[[:space:]]*(#.*)?$/ {
        if (job != "") print file "\t" job "\t" (parks && waits_on_checks && !delegates) "\t" runs_on
        job = $0
        sub(/^  /, "", job); sub(/:[[:space:]]*(#.*)?$/, "", job)
        parks = 0; waits_on_checks = 0; delegates = 0; runs_on = ""
        next
      }
      job == "" { next }
      /^    runs-on:/ && runs_on == "" {
        runs_on = $0
        sub(/^    runs-on:[[:space:]]*/, "", runs_on)
      }
      # A job-level `uses:` calls a reusable workflow and declares no runner of
      # its own; the requirement belongs to the CALLED workflow, which this sweep
      # scans on its own if it lives here. Without this, such a job reports an
      # empty `runs-on` and fails for a reason that is not #487.
      /^    uses:/ { delegates = 1 }
      /[^[:alnum:]_]sleep[[:space:]]+[0-9]/ { parks = 1 }
      /statusCheckRollup|check-runs|commits\/[^ ]*\/status/ { waits_on_checks = 1 }
      END { if (job != "") print file "\t" job "\t" (parks && waits_on_checks && !delegates) "\t" runs_on }
    ' "$wf"
  done | awk -F'\t' '$3 == 1'
)"
# ADR 0079's desired state is no runner-held merge-gate polling job.
[ -z "$polling_jobs" ] \
  && pass "no merge-gate job parks a runner while waiting on checks" \
  || fail "a merge-gate polling job remains after the event-driven redesign"
while IFS=$'\t' read -r poll_file poll_job _ poll_runs_on; do
  [ -n "$poll_file" ] || continue
  case "$poll_runs_on" in
    *'vars.CI_RUNNER_OVERFLOW'*)
      pass "$(basename "$poll_file") — polling job '$poll_job' can reach the overflow lane" ;;
    *)
      fail "$(basename "$poll_file") — polling job '$poll_job' holds a pool runner while polling but cannot reach vars.CI_RUNNER_OVERFLOW (#487, ADR 0064 — add it at the head of the LANE tail, after inputs.runner_labels, never before): $poll_runs_on" ;;
  esac
done <<<"$polling_jobs"

dispatch_workflow="$workflows/ai-review-merge.yml"
grep -qF 'CI_LANE_PRIVILEGED || vars.CI_LANE_FALLBACK' "$dispatch_workflow" \
  && pass "dispatch-merge prefers the privileged lane, then the fallback" \
  || fail "dispatch-merge lost its privileged/fallback preference"
# ADR 0235's complete visibility matrix for the relay jobs gate-rearm.yml
# dispatches. These assertions evaluate each exact job expression
# independently; a repository-wide substring check could stay green when one
# job inverted its polarity and another retained the right text. A public or
# payload-less target always takes the ephemeral untrusted lane; only a
# private event repository reaches a persistent lane. The overflow fixture is
# set where it is the only thing that separates the two (preflight's private
# chain also contains CI_LANE_UNTRUSTED).
assert_route "$dispatch_workflow" preflight Verjson/.github '' false \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "preflight — public Verjson event takes the untrusted lane, never the overflow pool" \
  '["fastlane-canary"]' '' '["overflow-canary"]'
assert_route "$dispatch_workflow" preflight Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["overflow-canary"]' \
  "preflight — private Verjson event keeps its overflow-first chain" \
  '["fastlane-canary"]' '' '["overflow-canary"]'
# preflight has not resolved TARGET_REPO yet. Actions coerces a missing
# `private` to 0, and `0 == true` is false, so an event without visibility
# takes the ephemeral lane.
assert_route "$dispatch_workflow" preflight Verjson/.github '' '' \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "preflight — unresolved event visibility takes the untrusted lane" \
  '["fastlane-canary"]' '' '["overflow-canary"]'
assert_route "$dispatch_workflow" preflight Acme/widgets '' true '' '' \
  'ubuntu-24.04' "preflight — external callers retain hosted portability"

assert_route "$dispatch_workflow" gate Verjson/.github '' false \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "gate — public target takes the untrusted lane" '["fastlane-canary"]'
assert_route "$dispatch_workflow" gate Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["trusted-canary"]' \
  "gate — private target stays on the trusted lane" '["fastlane-canary"]'
assert_route "$dispatch_workflow" gate Verjson/.github '' '' \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "gate — a payload without visibility takes the untrusted lane" '["fastlane-canary"]'
TARGET_PRIVATE='' assert_route "$dispatch_workflow" gate Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["trusted-canary"]' \
  "gate — a private payload with an unreadable lookup stays on the trusted lane" '["fastlane-canary"]'
TARGET_PRIVATE=false assert_route "$dispatch_workflow" gate Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "gate — a lookup that says public overrides a private payload" '["fastlane-canary"]'
assert_route "$dispatch_workflow" gate Acme/widgets '' true '' '' \
  'ubuntu-24.04' "gate — external callers retain hosted portability"

assert_route "$dispatch_workflow" dispatch-merge Verjson/.github '' false \
  '["privileged-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "dispatch-merge — public target takes the untrusted lane" '["fastlane-canary"]'
assert_route "$dispatch_workflow" dispatch-merge Verjson/verjson-authn '' true \
  '["privileged-canary"]' '["untrusted-canary"]' '["privileged-canary"]' \
  "dispatch-merge — private target stays on the privileged lane" '["fastlane-canary"]'
assert_route "$dispatch_workflow" dispatch-merge Verjson/.github '' '' \
  '["privileged-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "dispatch-merge — a payload without visibility takes the untrusted lane" '["fastlane-canary"]'
TARGET_PRIVATE='' assert_route "$dispatch_workflow" dispatch-merge Verjson/verjson-authn '' true \
  '["privileged-canary"]' '["untrusted-canary"]' '["privileged-canary"]' \
  "dispatch-merge — a private payload with an unreadable lookup stays privileged" '["fastlane-canary"]'
assert_route "$dispatch_workflow" dispatch-merge Acme/widgets '' true '' '' \
  'ubuntu-24.04' "dispatch-merge — external callers retain hosted portability"

assert_route "$dispatch_workflow" complete-authorization Verjson/.github '' false \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "complete-authorization — public target takes the untrusted lane" '["fastlane-canary"]'
assert_route "$dispatch_workflow" complete-authorization Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["fastlane-canary"]' \
  "complete-authorization — private target keeps the fast lane" '["fastlane-canary"]'
assert_route "$workflows/app-key-environment.yml" validate-ai-review-key Verjson/.github '' false \
  '["trusted-canary"]' '["untrusted-canary"]' '["untrusted-canary"]' \
  "validate-ai-review-key — public caller takes the untrusted lane"
assert_route "$workflows/app-key-environment.yml" validate-ai-review-key Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["trusted-canary"]' \
  "validate-ai-review-key — private caller keeps the trusted lane"
EVENT_NAME=pull_request_target assert_route "$workflows/gate-rearm.yml" validate-ai-review-key Verjson/.github '' false \
  '["trusted-canary"]' '["self-hosted","general"]' 'ubuntu-24.04' \
  "gate-rearm key validation — public target ignores persistent lane values"
EVENT_NAME=pull_request_target assert_route "$workflows/gate-rearm.yml" validate-ai-review-key Verjson/verjson-authn '' true \
  '["trusted-canary"]' '["untrusted-canary"]' '["trusted-canary"]' \
  "gate-rearm key validation — private target follows the trusted lane"
EVENT_NAME=pull_request_target assert_route "$workflows/gate-rearm.yml" validate-ai-review-key Verjson/.github '' '' \
  '["trusted-canary"]' '["self-hosted","general"]' 'ubuntu-24.04' \
  "gate-rearm key validation — unresolved visibility stays hosted"

# #411 and ADR 0235. A supplied runner_labels value is explicit fleet
# authority off Verjson and for a private Verjson repository, and must beat
# every inferred route there. A public or payload-less Verjson target ignores
# it: a pull request that edits the caller could otherwise name the pool.
for dispatch_override_case in \
  'Verjson/.github|false|["untrusted-canary"]|is ignored for a public Verjson target' \
  'Verjson/verjson-authn|true|["consumer-fleet"]|overrides a private Verjson target' \
  'Verjson/.github||["untrusted-canary"]|is ignored for an unresolved Verjson target' \
  'Acme/widgets|true|["consumer-fleet"]|overrides an external target' \
  'Acme/widgets|false|["consumer-fleet"]|overrides a public external target'; do
  IFS='|' read -r override_repo override_private override_expected override_label <<<"$dispatch_override_case"
  for override_job in preflight gate dispatch-merge; do
    assert_route "$dispatch_workflow" "$override_job" "$override_repo" '' "$override_private" \
      '["privileged-canary"]' '["untrusted-canary"]' "$override_expected" \
      "$override_job — runner_labels $override_label" \
      '["fastlane-canary"]' '["consumer-fleet"]' '["overflow-canary"]'
  done
done

# Mutation fixtures prove that every matrix row is bound to its own job. The
# inverted private predicate must send a public target to that job's
# persistent lane; if a mutation is not applied or the evaluator reads a
# different job, these assertions fail.
for mutation in \
  'preflight|github.event.repository.private == true \&\& fromJSON|github.event.repository.private == false \&\& fromJSON|["overflow-canary"]' \
  "gate|github.event.repository.private == true \&\& needs.preflight.outputs.target_private != 'false'|github.event.repository.private == false|[\"overflow-canary\"]" \
  "dispatch-merge|github.event.repository.private == true \&\& needs.preflight.outputs.target_private != 'false'|github.event.repository.private == false|[\"privileged-canary\"]" \
  'complete-authorization|github.event.repository.private == true|github.event.repository.private == false|["fastlane-canary"]'; do
  IFS='|' read -r mutation_job old_predicate new_predicate mutation_expected <<<"$mutation"
  mutate_job_expression "$dispatch_workflow" "$mutation_job" \
    "${old_predicate//\\/}" "${new_predicate//\\/}" "$mutated_workflow"
  assert_route "$mutated_workflow" "$mutation_job" Verjson/.github '' false \
    '["privileged-canary"]' '["untrusted-canary"]' "$mutation_expected" \
    "$mutation_job — inverted-polarity mutation changes its own semantic route" \
    '["fastlane-canary"]' '' '["overflow-canary"]'
done

# The same two #405 polarities for the gate job, the one a cross-org consumer
# actually calls: a Verjson caller that omits the input must still be lane-routed,
# and an off-Verjson self-hosted fleet must still be able to name itself.
#
# BOTH overflow polarities, because `CI_RUNNER_OVERFLOW` precedes the lane
# variables in this chain and the organization has it SET. Asserting only the
# unset case would claim a route production does not take: with overflow set,
# "not by label" still holds, but the lane the caller lands on is the overflow
# lane, not CI_LANE_TRUSTED. That is ADR 0053 working as designed — it is
# recorded here so the next reader does not take the lane-routing claim to mean
# the trusted lane specifically.
assert_route "$dispatch_workflow" gate Verjson/verjson-authn '' true \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","trusted-canary"]' \
  "gate — omitting runner_labels routes by lane, not by label (overflow unset)" \
  '' '' ''

assert_route "$dispatch_workflow" gate Verjson/verjson-authn '' true \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["ubuntu-24.04"]' \
  "gate — with the overflow lane set, as in production, the omitted input lands there" \
  '' '' '["ubuntu-24.04"]'

assert_route "$dispatch_workflow" gate Acme/widgets '' true '' '' \
  '["self-hosted","acme-fleet"]' \
  "gate — an off-Verjson fleet still wins via runner_labels" \
  '' '["self-hosted","acme-fleet"]'

# The un-regenerated consumer, which is most of them until the #365 sweep: a
# caller still passing the input must keep beating the overflow lane. This is the
# precedence ADR 0053's exclusion paragraph rests on, so it is asserted rather
# than assumed to survive #405.
assert_route "$dispatch_workflow" gate Verjson/verjson-authn '' true \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","general"]' \
  "gate — a caller generated before #405 still overrides the overflow lane" \
  '' '["self-hosted","general"]' '["ubuntu-24.04"]'

# ADR 0050, narrowed 2026-11-15 (Part of #1831). actionlint is a short,
# secretless CPU job. CI_RUNNER_FASTLANE now names the persistent general pool,
# so a public target — including workflow_call whose caller event is not a
# public pull request — takes the untrusted lane with a hosted tail and does
# not read the fast lane or CI_LANE_FALLBACK. Private targets stay on the
# trusted lane. Unresolved visibility still prefers the untrusted lane and may
# use CI_LANE_FALLBACK only when that lane is unset.
assert_route "$workflows/actionlint.yml" actionlint Verjson/.github '' false \
  '["self-hosted","d"]' '["ubuntu-24.04"]' '["ubuntu-24.04"]' \
  "actionlint — a public Verjson repo takes the untrusted hosted tail, not the persistent fast lane" \
  '["self-hosted","general"]'

assert_route "$workflows/actionlint.yml" actionlint Verjson/verjson-authn '' true \
  '["self-hosted","d"]' '["self-hosted","u"]' '["self-hosted","d"]' \
  "actionlint — a private Verjson repo stays on CI_RUNNER_DEFAULT" '["ubuntu-24.04"]'

# The load-bearing one. The test is `== false`, never `!= true`, so a visibility
# that fails to resolve falls through to self-hosted instead of silently
# spending hosted minutes on an unreadable repository (ADR 0048's polarity rule).
assert_route "$workflows/actionlint.yml" actionlint Verjson/.github '' '' \
  '["self-hosted","d"]' '["self-hosted","u"]' '["self-hosted","u"]' \
  "actionlint — unresolved visibility still fails safe to CI_RUNNER_UNTRUSTED" '["ubuntu-24.04"]'

assert_route "$workflows/actionlint.yml" actionlint Acme/widgets '' true \
  '["self-hosted","d"]' '["self-hosted","u"]' 'ubuntu-24.04' \
  "actionlint — external callers retain hosted portability" '["ubuntu-24.04"]'

assert_route "$workflows/actionlint.yml" actionlint Verjson/.github '' false \
  '["self-hosted","d"]' '' '["ubuntu-24.04"]' \
  "actionlint — a public repo with an unset untrusted lane takes the hosted tail, not the fast lane or fallback" \
  '["self-hosted","general"]'

# ADR 0235 public PR events use the literal hosted runner before any
# caller-selected or lane-variable selector; private calls retain their lane.
EVENT_NAME=pull_request assert_route "$workflows/actionlint.yml" actionlint Verjson/.github '' false \
  '["self-hosted","d"]' '' 'ubuntu-24.04' \
  "actionlint — a public pull request takes the untrusted lane's hosted tail, not the fast lane" \
  '["self-hosted","fast"]'
EVENT_NAME=pull_request assert_route "$workflows/actionlint.yml" actionlint Verjson/.github '' false \
  '["self-hosted","d"]' '["untrusted-canary"]' 'ubuntu-24.04' \
  "actionlint — a public pull request uses hosted before a configured untrusted lane" '["self-hosted","fast"]'
EVENT_NAME=pull_request_target assert_route "$workflows/actionlint.yml" actionlint Verjson/.github '' '' \
  '["self-hosted","d"]' '["untrusted-canary"]' 'ubuntu-24.04' \
  "actionlint — pull_request_target with unknown visibility uses hosted" '["self-hosted","fast"]'
EVENT_NAME=pull_request assert_route "$workflows/actionlint.yml" actionlint Verjson/verjson-authn '' true \
  '["self-hosted","d"]' '' '["self-hosted","d"]' \
  "actionlint — a private pull request keeps the trusted lane" '["self-hosted","fast"]'
# Mutation check. The obvious way to write the public branch —
# `private == false` — is FAIL-OPEN: Actions coerces a missing `private` to 0,
# and 0 == false, so an unreadable repository would reach the fast lane. That
# form passed the three positive cases above and failed only the unresolved one,
# which is exactly how it would have shipped. Pin its absence directly, so the
# regression cannot return through a rewrite that keeps the tests passing.
grep -qF "github.event.repository.visibility == 'public'" "$workflows/actionlint.yml" \
  && ! grep -qF 'github.event.repository.private == false' "$workflows/actionlint.yml" \
  && ! grep -qF 'vars.CI_RUNNER_FASTLANE' "$workflows/actionlint.yml" \
  && grep -qF "visibility == 'public' && fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" "$workflows/actionlint.yml" \
  && pass "actionlint routes public on the visibility STRING to the untrusted hosted tail, not the fast lane" \
  || fail "actionlint public routing drifted back to the fast lane or the fail-open 'private == false' form (ADR 0050)"

# Every job that carries the policy, across every reusable workflow. A job
# missing from this list is caught by the no-owner-wide-route sweep below.
# Part of #1831: node-ci build-test left the migration FALLBACK loop; its
# public-first hosted gate is asserted with the dedicated build-test block.
policy_jobs() {
  cat <<'TARGETS'
TARGETS
}

# ADR 0235 / Part of #1831: container-candidate's public visibility branch takes
# the untrusted lane with a hosted tail and does not honor inputs.runner or
# CI_LANE_FALLBACK on a public Verjson repository. Keep these jobs out of the
# shared policy_jobs loop above — that loop still expects public untrusted to
# fall back to CI_LANE_FALLBACK during migration.
for candidate_job in prepare pull-request-build skip-private-node-build; do
  assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/verjson-authn '' true \
    '["self-hosted","private-canary"]' '["self-hosted","public-canary"]' \
    '["self-hosted","private-canary"]' \
    "container-candidate $candidate_job — private Verjson repo uses the trusted lane"
  assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/.github '' false \
    '["self-hosted","default-only"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "container-candidate $candidate_job — public Verjson takes the untrusted hosted tail, not FALLBACK" \
    '["self-hosted","general"]'
  assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/.github '' false \
    '["self-hosted","default-only"]' '' \
    '["ubuntu-24.04"]' \
    "container-candidate $candidate_job — public with unset untrusted lane takes the hosted tail, not FALLBACK" \
    '["self-hosted","general"]'
  assert_route "$workflows/container-candidate.yml" "$candidate_job" Acme/widgets '' true '' '' \
    'ubuntu-24.04' \
    "container-candidate $candidate_job — external callers stay portable on hosted"
  assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/.github '["self-hosted","manish"]' false \
    '["self-hosted","default-only"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "container-candidate $candidate_job — public Verjson ignores inputs.runner" \
    '["self-hosted","general"]'
done
grep -qF "visibility == 'public' && fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/container-candidate.yml" \
  && grep -qF "(github.repository_owner != 'Verjson' || github.event.repository.private == true) && inputs.runner" \
  "$workflows/container-candidate.yml" \
  && pass "container-candidate public routing uses the visibility STRING and gates inputs.runner" \
  || fail "container-candidate public routing drifted (ADR 0235 / Part of #1831)"

# Part of #1831: shared untrusted||FALLBACK adopters leave the shared policy_jobs
# loop once public visibility takes the hosted untrusted tail.
shared_fallback_jobs() {
  cat <<'TARGETS'
changelog-release.yml release
changelog-validate.yml validate
generated-artifacts.yml validate
helm-ci.yml lint-template
notify-umbrella.yml dispatch
pulumi-ci.yml preview
pulumi-ci.yml preview-admission
pulumi-ci.yml validate
release-dispatch.yml release-dispatch
release-propose.yml release-propose
repo-hygiene.yml hygiene
ui-ci.yml build-test
TARGETS
}
shared_runner_input_jobs() {
  cat <<'TARGETS'
changelog-release.yml release
changelog-validate.yml validate
generated-artifacts.yml validate
helm-ci.yml lint-template
notify-umbrella.yml dispatch
pulumi-ci.yml preview
release-dispatch.yml release-dispatch
release-propose.yml release-propose
repo-hygiene.yml hygiene
ui-ci.yml build-test
TARGETS
}
while read -r wf_name job; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml} $job"
  assert_route "$wf" "$job" Verjson/verjson-authn '' true \
    '["self-hosted","private-canary"]' '["self-hosted","public-canary"]' \
    '["self-hosted","private-canary"]' \
    "$name — private Verjson repo uses the trusted lane"
  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","default-only"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "$name — public Verjson takes the untrusted hosted tail, not FALLBACK" \
    '["self-hosted","general"]'
  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","default-only"]' '' \
    '["ubuntu-24.04"]' \
    "$name — public with unset untrusted lane takes the hosted tail, not FALLBACK" \
    '["self-hosted","general"]'
  assert_route "$wf" "$job" Acme/widgets '' true '' '' \
    'ubuntu-24.04' \
    "$name — external callers stay portable on hosted"
done < <(shared_fallback_jobs)
while read -r wf_name job; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml} $job"
  assert_route "$wf" "$job" Verjson/.github '["self-hosted","manish"]' false \
    '["self-hosted","default-only"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "$name — public Verjson ignores inputs.runner" \
    '["self-hosted","general"]'
  assert_route "$wf" "$job" Verjson/verjson-authn '["self-hosted","manish"]' true '' '' \
    '["self-hosted","manish"]' \
    "$name — private Verjson honors inputs.runner"
done < <(shared_runner_input_jobs)
grep -qF "visibility == 'public' && fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/notify-umbrella.yml" \
  && grep -qF "(github.repository_owner != 'Verjson' || github.event.repository.private == true) && inputs.runner" \
  "$workflows/notify-umbrella.yml" \
  && pass "shared FALLBACK adopters route public on the visibility STRING and gate inputs.runner" \
  || fail "shared FALLBACK adopter public routing drifted (Part of #1831)"



while read -r wf_name job; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml} $job"

  # Both live variables temporarily select general, but each visibility class
  # must consult its own variable so #204 can harden public work with one flip.
  assert_route "$wf" "$job" Verjson/verjson-authn '' true \
    '["self-hosted","private-canary"]' '["self-hosted","public-canary"]' \
    '["self-hosted","private-canary"]' "$name — private Verjson repo uses CI_RUNNER_DEFAULT"

  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","private-canary"]' '["self-hosted","public-canary"]' \
    '["self-hosted","public-canary"]' "$name — public Verjson repo uses CI_RUNNER_UNTRUSTED"

  assert_route "$wf" "$job" Verjson/verjson-authn '' '' \
    '["self-hosted","private-canary"]' '["self-hosted","public-canary"]' \
    '["self-hosted","public-canary"]' "$name — unresolved visibility fails safe to CI_RUNNER_UNTRUSTED"

  # Tier 2 — the published package stays usable outside the org.
  assert_route "$wf" "$job" Acme/widgets '' true '' '' \
    'ubuntu-24.04' "$name — caller outside Verjson stays portable on hosted"

  assert_route "$wf" "$job" Verjson/verjson-authn '' true '' '' \
    "$UNSET_LANDING" "$name — no lane variable set lands on the portable hosted default"

  assert_route "$wf" "$job" Verjson/.github '' false '["self-hosted","default-only"]' '' \
    '["self-hosted","default-only"]' "$name — untrusted falls back to default during migration"

  # A configured pool must never leak to an external caller's job.
  assert_route "$wf" "$job" Acme/widgets '' true '["self-hosted","do"]' '["self-hosted","do-isolated"]' \
    'ubuntu-24.04' "$name — configured pools do not leak to callers outside Verjson"
done < <(policy_jobs)

# ADR 0235 decision 4: container-candidate's pull_request build never falls
# through to CI_LANE_FALLBACK, so an unset untrusted lane lands on hosted.
for candidate_job in prepare pull-request-build skip-private-node-build; do
  EVENT_NAME=pull_request assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/.github '' false \
    '["self-hosted","private-canary"]' '' 'ubuntu-24.04' \
    "container-candidate $candidate_job — a public pull request uses the literal hosted runner"
  EVENT_NAME=pull_request_target assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/.github '' '' \
    '["self-hosted","private-canary"]' '["untrusted-canary"]' 'ubuntu-24.04' \
    "container-candidate $candidate_job — pull_request_target with unknown visibility uses hosted"
  EVENT_NAME=pull_request assert_route "$workflows/container-candidate.yml" "$candidate_job" Verjson/verjson-authn '' true \
    '["self-hosted","private-canary"]' '' '["self-hosted","private-canary"]' \
    "container-candidate $candidate_job — a private pull request keeps the trusted lane"
done
while read -r wf_name job; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml} $job"
  assert_route "$wf" "$job" Verjson/verjson-authn '["self-hosted","manish"]' true '' '' \
    '["self-hosted","manish"]' "$name — explicit runner input wins"
done <<'TARGETS'
node-ci.yml build-test
container-candidate.yml prepare
container-candidate.yml pull-request-build
TARGETS

# Secretless build-test needs a GitHub-hosted runner in BOTH modes: its
# lifecycle rebuild and candidate script sandbox exit unless
# RUNNER_ENVIRONMENT=github-hosted. The trusted-ref (push/main) build must
# therefore take the same ephemeral hosted lane as the PR build, overriding a
# caller's self-hosted `runner` input. Eligibility itself is also on the
# untrusted hosted lane (Part of #1831), so it no longer follows inputs.runner.
assert_secretless_route() {
  local mode="$1"
  shift
  SECRETLESS_MODE="$mode" assert_route "$@"
}
for wf_name in node-ci.yml node-ci-protected.yml; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml}"
  assert_secretless_route trusted-ref "$wf" build-test Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' "$name build-test — secretless trusted-ref overrides a self-hosted runner input with the hosted untrusted lane"
  assert_secretless_route trusted-ref "$wf" build-test Verjson/verjson-cli \
    '' true '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' "$name build-test — secretless trusted-ref without a runner input skips the self-hosted trusted lane"
  ELIGIBILITY_RESULT=success assert_secretless_route trusted-ref "$wf" build-test Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-22.04"]' \
    '["ubuntu-22.04"]' "$name build-test — trusted-ref uses the eligible configured untrusted lane"
  assert_secretless_route trusted-ref "$wf" build-test Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '' \
    "$UNSET_LANDING" "$name build-test — secretless trusted-ref with no untrusted lane lands on the portable hosted default"
  assert_secretless_route pr "$wf" build-test Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' "$name build-test — secretless PR keeps the hosted untrusted lane"
  for secretless_mode in pr trusted-ref; do
    for eligibility_result in failure skipped; do
      ELIGIBILITY_RESULT="$eligibility_result" assert_secretless_route "$secretless_mode" "$wf" build-test Verjson/verjson-cli \
        '["self-hosted","general"]' true '["self-hosted","general"]' '["self-hosted","general"]' \
        'ubuntu-24.04' "$name build-test — secretless $secretless_mode with $eligibility_result eligibility uses literal hosted fallback"
    done
  done
  assert_secretless_route trusted-ref "$wf" build-test Acme/widgets \
    '["self-hosted","acme"]' true '' '' \
    "$UNSET_LANDING" "$name build-test — an external secretless trusted-ref caller also gets hosted capacity"
  assert_secretless_route '' "$wf" build-test Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["self-hosted","general"]' "$name build-test — a credentialed push keeps the caller's runner (no extra hosted spend)"
  assert_secretless_route trusted-ref "$wf" eligibility Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' "$name eligibility — secretless trusted-ref stays on the untrusted hosted lane"
  assert_secretless_route pr "$wf" eligibility Verjson/verjson-cli \
    '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' "$name eligibility — secretless PR stays on the untrusted hosted lane"
done

# Mutation probes ensure both secretless selector terms independently keep trusted-ref.
for wf in node-ci.yml node-ci-protected.yml; do
  mutate_job_expression "$workflows/$wf" build-test \
    "(inputs.secretless-pr || inputs.secretless-trusted-ref) && needs.eligibility.result == 'success' &&" \
    "inputs.secretless-pr && needs.eligibility.result == 'success' &&" \
    "$mutated_workflow"
  route="$(SECRETLESS_MODE=trusted-ref ELIGIBILITY_RESULT=success resolve_route "$mutated_workflow" build-test Verjson/verjson-cli \
      '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-22.04"]' '' '' '')"
  if [ "$route" = 'ubuntu-24.04' ]; then
    pass "$wf routing checks detect removing trusted-ref from the eligible secretless term"
  else
    fail "$wf routing checks expected the literal hosted fallback after mutation (route=$route)"
  fi

  mutate_job_expression "$workflows/$wf" build-test \
    "(inputs.secretless-pr || inputs.secretless-trusted-ref) && 'ubuntu-24.04'" \
    "inputs.secretless-pr && 'ubuntu-24.04'" \
    "$mutated_workflow_second"
  if [ "$(SECRETLESS_MODE=trusted-ref ELIGIBILITY_RESULT=failure resolve_route "$mutated_workflow_second" build-test Verjson/verjson-cli \
      '["self-hosted","general"]' true '["self-hosted","general"]' '["ubuntu-24.04"]' '' '' '')" = '["self-hosted","general"]' ]; then
    pass "$wf routing checks detect removing trusted-ref from the hosted fallback term"
  else
    fail "$wf routing checks did not detect removing trusted-ref from the hosted fallback term"
  fi
done

for job in publish-base publish-derived post-publish-smoke candidate-manifest; do
  assert_route "$workflows/container-candidate-publish.yml" "$job" Verjson/.github '' false \
    '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
    'ubuntu-24.04' "container-candidate $job — Verjson publication uses fixed hosted provenance"
  assert_route "$workflows/container-candidate-publish.yml" "$job" Acme/widgets '' false '' '' \
    'ubuntu-24.04' "container-candidate $job — external publication uses fixed hosted provenance"
  expression="$(extract_runs_on "$workflows/container-candidate-publish.yml" "$job")"
  case "$expression" in
    *inputs.runner*) fail "container-candidate $job must not accept the build-only runner override" ;;
    *) pass "container-candidate $job rejects the build-only runner override" ;;
  esac
done

assert_route "$workflows/container-release.yml" promote Verjson/.github '' false \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  'ubuntu-24.04' "container-release promote — Verjson release uses fixed hosted provenance"
assert_route "$workflows/container-release.yml" promote Acme/widgets '' false '' '' \
  'ubuntu-24.04' "container-release promote — external release uses fixed hosted provenance"

# Part of #1831: container deployment/review/release retention leave the
# Verjson→TRUSTED||FALLBACK shape; public Verjson takes the untrusted hosted tail.
deploy_trusted_jobs() {
  cat <<'TARGETS'
container-deployment.yml deploy
container-deployment.yml dry-run
container-deployment-review-producer.yml analyze
container-deployment-review-producer.yml environment-preflight
container-deployment-review-producer.yml publish-ai
container-deployment-review-producer.yml publish-code
container-deployment-review-producer.yml publish-security
container-release.yml retention
TARGETS
}
while read -r wf_name job; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml} $job"
  assert_route "$wf" "$job" Verjson/verjson-authn '' true \
    '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
    '["self-hosted","trusted-canary"]' \
    "$name — private Verjson keeps the trusted lane"
  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
    '["self-hosted","untrusted-canary"]' \
    "$name — public Verjson takes the untrusted hosted tail, not TRUSTED/FALLBACK"
  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","trusted-canary"]' '' \
    '["ubuntu-24.04"]' \
    "$name — public with unset untrusted lane takes the hosted tail, not FALLBACK"
  assert_route "$wf" "$job" Acme/widgets '' false '' '' \
    'ubuntu-24.04' "$name — external callers retain hosted portability"
  expression="$(extract_runs_on "$wf" "$job")"
  case "$expression" in
    *inputs.runner*) fail "$name must not accept a caller runner override" ;;
    *) pass "$name rejects caller-selected runner routing" ;;
  esac
done < <(deploy_trusted_jobs)
grep -qF "visibility == 'public' && fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/container-deployment.yml" \
  && grep -qF "visibility == 'public' && fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/container-release.yml" \
  && pass "container deploy/release public routing uses the visibility STRING" \
  || fail "container deploy/release public routing drifted (Part of #1831)"

# Part of #1831: plain TRUSTED||FALLBACK observe/reconcile/canary/receipt jobs
# leave; private keeps trusted, public and unclassified take untrusted hosted.
trusted_observe_jobs() {
  cat <<'TARGETS'
dependency-supersession-observe.yml observe
dependency-supersession-reconcile.yml reconcile
release-app-canary.yml canary
renovate-compatibility-canary.yml receipt
renovate-compatibility-reconcile.yml observe
renovate-grouping-plan.yml plan
rework-reconcile.yml reconcile
TARGETS
}
while read -r wf_name job; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml} $job"
  assert_route "$wf" "$job" Verjson/verjson-authn '' true \
    '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
    '["self-hosted","trusted-canary"]' \
    "$name — private Verjson keeps the trusted lane"
  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
    '["self-hosted","untrusted-canary"]' \
    "$name — public Verjson takes the untrusted hosted lane, not TRUSTED/FALLBACK"
  assert_route "$wf" "$job" Verjson/.github '' false \
    '["self-hosted","trusted-canary"]' '' \
    '["ubuntu-24.04"]' \
    "$name — public with unset untrusted lane takes the hosted tail"
  assert_route "$wf" "$job" Verjson/.github '' '' \
    '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
    '["self-hosted","untrusted-canary"]' \
    "$name — unresolved visibility fails safe to the untrusted lane"
done < <(trusted_observe_jobs)
grep -qF "github.event.repository.private == true && fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]') || fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/dependency-supersession-observe.yml" \
  && grep -qF "github.event.repository.private == true && fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]') || fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/rework-reconcile.yml" \
  && pass "TRUSTED||FALLBACK observe set routes public/unclassified onto the untrusted hosted lane" \
  || fail "TRUSTED||FALLBACK observe set public routing drifted (Part of #1831)"

# Part of #1831: capability-floor-observe leaves; private keeps
# PRIVILEGED||FALLBACK, public and unclassified take untrusted hosted.
assert_route "$workflows/capability-floor-observe.yml" observe Verjson/verjson-authn '' true \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","trusted-canary"]' \
  "capability-floor-observe observe — private Verjson keeps the privileged lane"
assert_route "$workflows/capability-floor-observe.yml" observe Verjson/.github '' false \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","untrusted-canary"]' \
  "capability-floor-observe observe — public Verjson takes the untrusted hosted lane, not PRIVILEGED/FALLBACK"
assert_route "$workflows/capability-floor-observe.yml" observe Verjson/.github '' false \
  '["self-hosted","trusted-canary"]' '' \
  '["ubuntu-24.04"]' \
  "capability-floor-observe observe — public with unset untrusted lane takes the hosted tail"
assert_route "$workflows/capability-floor-observe.yml" observe Verjson/.github '' '' \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","untrusted-canary"]' \
  "capability-floor-observe observe — unresolved visibility fails safe to the untrusted lane"
grep -qF "github.event.repository.private == true && fromJSON(vars.CI_LANE_PRIVILEGED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]') || fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/capability-floor-observe.yml" \
  && pass "capability-floor-observe routes public/unclassified onto the untrusted hosted lane" \
  || fail "capability-floor-observe public routing drifted (Part of #1831)"

# Part of #1831: ai-promotion-retry resolve leaves; private keeps
# TRUSTED||FALLBACK, public and unclassified take untrusted hosted.
assert_route "$workflows/ai-promotion-retry.yml" resolve Verjson/verjson-authn '' true \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","trusted-canary"]' \
  "ai-promotion-retry resolve — private Verjson keeps the trusted lane"
assert_route "$workflows/ai-promotion-retry.yml" resolve Verjson/.github '' false \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","untrusted-canary"]' \
  "ai-promotion-retry resolve — public Verjson takes the untrusted hosted lane, not TRUSTED/FALLBACK"
assert_route "$workflows/ai-promotion-retry.yml" resolve Verjson/.github '' false \
  '["self-hosted","trusted-canary"]' '' \
  '["ubuntu-24.04"]' \
  "ai-promotion-retry resolve — public with unset untrusted lane takes the hosted tail"
assert_route "$workflows/ai-promotion-retry.yml" resolve Verjson/.github '' '' \
  '["self-hosted","trusted-canary"]' '["self-hosted","untrusted-canary"]' \
  '["self-hosted","untrusted-canary"]' \
  "ai-promotion-retry resolve — unresolved visibility fails safe to the untrusted lane"
grep -qF "github.event.repository.private == true && fromJSON(vars.CI_LANE_TRUSTED || vars.CI_LANE_FALLBACK || '[\"ubuntu-24.04\"]') || fromJSON(vars.CI_LANE_UNTRUSTED || '[\"ubuntu-24.04\"]')" \
  "$workflows/ai-promotion-retry.yml" \
  && pass "ai-promotion-retry resolve routes public/unclassified onto the untrusted hosted lane" \
  || fail "ai-promotion-retry resolve public routing drifted (Part of #1831)"

# Part of #1831: node-ci eligibility leaves the relay backlog on untrusted-lane.
eligibility_untrusted="$(PYTHONPATH="$root/scripts" python3 -c 'from runner_lane_catalog import expression; print(expression("untrusted-lane"))')"
for wf_name in node-ci.yml node-ci-protected.yml; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml}"
  assert_route "$wf" eligibility Verjson/verjson-cli '' true \
    '["self-hosted","private-canary"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "$name eligibility — private Verjson uses the untrusted hosted lane"
  assert_route "$wf" eligibility Verjson/.github '' false \
    '["self-hosted","default-only"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "$name eligibility — public Verjson uses the untrusted hosted lane" \
    '["self-hosted","general"]'
  assert_route "$wf" eligibility Verjson/verjson-cli '["self-hosted","manish"]' true \
    '["self-hosted","general"]' '["ubuntu-24.04"]' \
    '["ubuntu-24.04"]' \
    "$name eligibility — ignores inputs.runner"
done
grep -qF "$eligibility_untrusted" "$workflows/node-ci.yml" \
  && grep -qF "$eligibility_untrusted" "$workflows/node-ci-protected.yml" \
  && pass "node-ci eligibility stamps the catalog untrusted-lane selector" \
  || fail "node-ci eligibility untrusted-lane stamp drifted (Part of #1831)"


# Part of #1831: node-ci build-test leaves the relay backlog — public takes
# untrusted before inputs.runner via the secretless-first catalog shape.
build_test_secretless="$(PYTHONPATH="$root/scripts" python3 -c 'from runner_lane_catalog import expression; print(expression("secretless-first"))')"
for wf_name in node-ci.yml node-ci-protected.yml; do
  wf="$workflows/$wf_name"
  name="${wf_name%.yml}"
  assert_route "$wf" build-test Verjson/.github '["self-hosted","manish"]' false \
    '["self-hosted","default-only"]' '["ubuntu-24.04"]' \
    'ubuntu-24.04' \
    "$name build-test — public Verjson ignores inputs.runner (Part of #1831)" \
    '["self-hosted","general"]'
  assert_route "$wf" build-test Verjson/verjson-cli '' true \
    '["self-hosted","private-canary"]' '["ubuntu-24.04"]' \
    '["self-hosted","private-canary"]' \
    "$name build-test — private Verjson keeps the trusted lane"
done
grep -qF "$build_test_secretless" "$workflows/node-ci.yml" \
  && grep -qF "$build_test_secretless" "$workflows/node-ci-protected.yml" \
  && pass "node-ci build-test stamps the catalog secretless-first selector" \
  || fail "node-ci build-test secretless-first stamp drifted (Part of #1831)"



for job in validate preview-admission; do
  expr_no_override="$(extract_runs_on "$workflows/pulumi-ci.yml" "$job")"
  case "$expr_no_override" in
    *inputs.runner*)
      fail "pulumi-ci $job must not accept a caller runner override (ADR 0027/0029)" ;;
    '')
      fail "could not extract runs-on for pulumi-ci $job" ;;
    *)
      pass "pulumi-ci $job keeps its credential-boundary runner fixed" ;;
  esac
done

# --------------------------------------------------------------------------
# Exhaustive, not enumerated. Every check above names specific (file, job)
# pairs, so a NEW job added to any of these files escapes all of them. Review
# demonstrated that: appending a job with an INVERTED policy — public repos to
# the persistent pool — left the suite fully green. That is the exact invariant
# ADR 0033 is built on, so the sweep has to bind every `runs-on:` line that
# exists, not a list someone has to remember to update.
#
# Prefixes legitimately differ, but every routed job must name both lanes by
# intent and degrade through CI_LANE_FALLBACK to the portable hosted tail.
# --------------------------------------------------------------------------
policy_files="node-ci.yml node-release.yml notify-umbrella.yml helm-ci.yml ui-ci.yml pulumi-ci.yml actionlint.yml changelog-validate.yml changelog-release.yml generated-artifacts.yml"
deviant=""
job_count=0
expected_node_untrusted_selector="$(PYTHONPATH="$root/scripts" python3 -c 'from runner_lane_catalog import expression; print(expression("untrusted-lane"))')"
for name in $policy_files; do
  while IFS=$'\t' read -r job line; do
    [ -n "$line" ] || continue
    value="${line#*runs-on:}"
    value="${value# }"
    # Node release jobs deliberately use fresh GitHub-hosted VMs because their
    # lifecycle scripts and publication credentials cross a trust boundary.
    # Their exact job inventory is pinned above; they are not generic routed jobs.
    if [ "$name" = node-release.yml ] && [ "$value" = 'ubuntu-24.04' ]; then
      continue
    fi
    if [ "$name" = node-ci.yml ] \
        && [ "$value" = '${{ fromJSON(vars.CI_LANE_UNTRUSTED || '\''["ubuntu-24.04"]'\'') }}' ]; then
      continue
    fi
    if { [ "$name" = node-ci.yml ] || [ "$name" = node-ci-protected.yml ]; } \
        && { [ "$job" = acquire-secretless-dependencies ] || [ "$job" = eligibility ]; } \
      && [ "$value" = "\${{ $expected_node_untrusted_selector }}" ]; then
      continue
    fi
    # ADR 0178's deferral check. Keyed on the exact literal value, which alone
    # would excuse any node-ci job that adopted it — the exact-site inventory at
    # the top of this file is what binds it to `deferred-ci` specifically, so
    # moving the literal to another job fails there instead of passing silently.
    if [ "$name" = node-ci.yml ] && [ "$value" = 'ubuntu-24.04' ]; then
      continue
    fi
    job_count=$((job_count + 1))
    if ! grep -qF 'CI_LANE_TRUSTED' <<<"$value" \
        || ! grep -qF 'CI_LANE_UNTRUSTED' <<<"$value" \
        || ! grep -qF 'CI_LANE_FALLBACK' <<<"$value"; then
      deviant="$deviant$name: $line"$'\n'
    fi
done <<EOF
$(awk '
  /^  [A-Za-z0-9_-]+:$/ { job = $1; sub(/:$/, "", job) }
  /^    runs-on:/ && job != "reject-public-pull-request-caller" { print job "\t" NR ":" $0 }
' "$workflows/$name")
EOF
done

[ "$job_count" -ge 10 ] \
  && pass "sweep covered $job_count routed jobs across the reusable workflows" \
  || fail "sweep found only $job_count routed jobs — extraction is broken"

[ -z "$deviant" ] \
  && pass "every routed job names both lanes and degrades through CI_LANE_FALLBACK" \
  || fail "job(s) deviate from the routing policy:"$'\n'"$deviant"

# --------------------------------------------------------------------------
# Guidance is routing too. helm-ci.yml told callers to pin their kind smoke
# tests to `[self-hosted, docker]` long after the Docker lane stopped existing;
# a caller who followed it got a job that queued forever with no check run
# (#271, #182's silent mode). Nothing caught it because the pin lived in a
# COMMENT, and every check above reads `runs-on:` lines only.
#
# So bind every self-hosted label named in a bracketed selector list — in code
# or in a comment — to the declared set in .github/actionlint.yaml. That file is
# the organization-wide actionlint policy, i.e. the list of labels a Verjson
# workflow may name at all, which makes it the right authority: a label absent
# from it is one nothing may route on, so recommending it in prose is the same
# defect as routing on it.
#
# SCOPE, stated precisely because a guard trusted past its reach is worse than
# none. This matches the bracketed forms — `["self-hosted","general"]` and
# `[self-hosted, docker]` — on a single line. It does NOT match the YAML
# block-sequence spelling, nor a bare mention like "the self-hosted docker
# lane" in prose. Those remain unguarded; widening to bare words would need a
# deny-list of retired labels rather than this allow-list shape.
#
# The surface includes `.github/actions/**` docs, not just workflows: the same
# defect shipped a second time in setup-verjson-node's README, where a consumer
# copies the usage block verbatim.
#
# Also unguarded, and known: prose ATTRIBUTIONS in actionlint.yaml's own comments
# ("gate — carried today by the gha-general-* runners"). Those name runners
# rather than labels, so no selector-shaped check can see them going stale. If
# that class recurs, it needs a live-fleet check, not a wider regex here.
# --------------------------------------------------------------------------
declared="$(sed -n '/^self-hosted-runner:/,/^[^ #]/p' "$root/.github/actionlint.yaml" \
  | sed -n 's/^    - \([A-Za-z0-9._-]*\).*/\1/p')"
[ -n "$declared" ] \
  && pass "read $(printf '%s\n' "$declared" | wc -l | tr -d ' ') declared runner label(s) from actionlint.yaml" \
  || fail "could not read declared labels from .github/actionlint.yaml — extraction is broken"

# actionlint.yml's self-test feeds actionlint a workflow pinned to this label to
# prove the central policy actually rejects an unknown one. It is a NEGATIVE
# CONTROL, so it must stay undeclared — declaring it would leave the self-test
# passing while proving nothing.
control_label="retired-runner-label"
grep -qxF "$control_label" <<<"$declared" \
  && fail "$control_label is declared in actionlint.yaml — actionlint.yml's negative control no longer proves anything" \
  || pass "the actionlint self-test's negative control label stays undeclared"

# Both halves, or this asserts something about a control that no longer exists:
# deleting the invalid-runner fixture would leave the check above green while
# nothing proves the policy rejects an unknown label at all.
grep -qF "$control_label" "$workflows/actionlint.yml" \
  && pass "actionlint.yml still exercises the undeclared-runner negative control" \
  || fail "actionlint.yml's undeclared-runner negative control is missing — nothing proves the policy rejects unknown labels"

undeclared=""
for f in "${workflow_files[@]}" "$root"/.github/actions/*/README.md "$root"/.github/actions/*/action.yml; do
  [ -f "$f" ] || continue
  # The exemption is scoped to the file that owns the fixture. Repo-wide, it
  # would silently excuse a genuine `runs-on: [self-hosted, retired-runner-label]`
  # anywhere else — the exact "exemption hides a real label" hole.
  exempt="self-hosted"
  [ "$(basename "$f")" = "actionlint.yml" ] && exempt="self-hosted|$control_label"
  # The dispatch-only canonical canary's exact dynamic selector is validated by
  # hosted-selector-policy.test.py. Keep this duplicate inventory scan from
  # treating that expression as a literal fleet label without widening policy
  # for another workflow or symlink.
  if [ "$f" = "$root/.github/workflows/runner-canary.yml" ] && [ ! -L "$f" ]; then
    exempt='self-hosted|\$\{\{ inputs\.runner_label \}\}'
  fi
  # `tr -d "\"'"` strips BOTH quote styles: `['self-hosted', 'general']` is legal
  # YAML, and stripping only double quotes made it fail as the bogus label
  # `'general'`. Blank lines are dropped with a second grep rather than an empty
  # ERE alternation, which is undefined in POSIX and errors outright on non-GNU
  # grep — leaving the scan silently empty and passing forever.
  mentioned="$(grep -oE '\[[^][]*self-hosted[^][]*\]' "$f" \
    | tr -d "\"'" | tr ',[]' '\n\n\n' | sed 's/^ *//; s/ *$//' \
    | grep -vxE "$exempt" | grep -v '^$' | sort -u)"
  # Quoted: an unquoted expansion word-splits a prose label containing a space.
  while IFS= read -r label; do
    [ -n "$label" ] || continue
    grep -qxF "$label" <<<"$declared" \
      || undeclared="$undeclared$(basename "$f"): $label"$'\n'
  done <<<"$mentioned"
done

[ -z "$undeclared" ] \
  && pass "every self-hosted label in a bracketed selector — workflows and action docs — is declared" \
  || fail "workflow(s) name a runner label absent from .github/actionlint.yaml:"$'\n'"$undeclared"

# The declared set is BOUNDED, not just a superset of what is used. Undeclaring
# `gce`/`GCP`/`gate`/`meta`/`isolated` is the whole detection mechanism — a
# consumer naming one gets a lint failure instead of a job that queues forever —
# and re-adding one passed every other assertion in this suite (#401 review).
# Adding a label here is therefore a reviewed edit to this list, which is the
# point: it should cost a pull request, because it silences a detector.
declared_labels="$(
  awk '/^self-hosted-runner:/{f=1;next} f&&/^[a-z]/{f=0} f&&/^ *- /{sub(/#.*/,"");gsub(/[ \t-]/,"");if($0!="")print}' \
    "$root/.github/actionlint.yaml" | sort
)"
expected_labels="$(printf '%s\n' general | sort)"
[ "$declared_labels" = "$expected_labels" ] \
  && pass "the declared runner-label set is exactly the lanes the fleet serves" \
  || fail "declared runner labels drifted from the bounded set:"$'\n'"got: $(printf '%s' "$declared_labels" | tr '\n' ' ')"$'\n'"want: $(printf '%s' "$expected_labels" | tr '\n' ' ')"

# --------------------------------------------------------------------------
# The metered hosted SKUs (#814, ADR 0103). Every literal-selector assertion
# above keys on `ubuntu-(24\.04|latest)`, so `runs-on: macos-latest` passed this
# entire file — the two families at 10x and 2x multipliers were the two it could
# not see. With the organization raising its Actions spending limit for AiB's
# installer legs (#810), that check is the only remaining bound on hosted spend.
#
# The rules live in a separate, parameterized script rather than in more
# assertions here, for two reasons. This repository has no macOS or Windows
# selector and no OS-scoped lane, so an assertion against the live tree could
# never fail and would prove nothing — the negative path is provable only
# against fixtures, which `hosted-selector-policy.test.py` owns. And #815 has to
# point the same rules at a consumer's checkout, which a check hardcoded to
# `$root/.github/workflows` cannot do.
#
# It is Python, and that is a correctness decision rather than a preference. The
# first implementation matched `runs-on:` with shell patterns like the ones
# above, and two review passes found five parser-level false negatives in shapes
# GitHub accepts — a flow-style job body, a flow-mapping `jobs:`, a space before
# the colon, a matrix indirection, and a TAB/IFS field collapse — each returning
# exit 0 on a genuinely metered job. `yaml.safe_load` understands the language
# instead of recognising shapes, and refuses what it cannot resolve.
#
# `--visibility public` is the measured fact about THIS repository, not a
# default: `Verjson/.github` is public, so its hosted minutes are free and the
# Tier B literal-Linux rule does not fire here. The stricter standard `.github`
# is actually held to is the closed, exact-site ADR 0089 inventory above, which
# this change does not touch.
hosted_selector_policy="$root/scripts/ci-gate/hosted-selector-policy.py"
if ! command -v python3 >/dev/null 2>&1; then
  fail "python3 is required to run the hosted-selector policy"
else
  hosted_selector_out="$(cd -- "$root" && python3 "$hosted_selector_policy" --visibility public "$workflows" 2>&1)"
  hosted_selector_rc=$?
  case "$hosted_selector_rc" in
    0) pass "no workflow names a metered hosted runner family or an unbounded OS lane" ;;
    1) fail "hosted-selector policy violation: $hosted_selector_out" ;;
    # Exit 2 is reported separately from exit 1 on purpose: "the sweep could not
    # decide" and "the sweep found a violation" are different problems, and
    # collapsing them is how a check that scanned nothing gets read as a pass.
    2) fail "hosted-selector policy could not run: $hosted_selector_out" ;;
    # Anything else is the script failing to execute at all — a missing
    # interpreter or an import error. Left in the catch-all it would have been
    # reported as a policy violation, which sends the reader to the workflows.
    *) fail "hosted-selector policy exited $hosted_selector_rc (it did not run): $hosted_selector_out" ;;
  esac
fi

if [ "$fails" -eq 0 ]; then
  echo "All tests passed."
  exit 0
fi
echo "$fails test(s) failed."
exit 1
