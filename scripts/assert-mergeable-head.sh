#!/usr/bin/env bash
# Replacement for the organization's pre-merge assertion
#
#   gh pr view N --json statusCheckRollup --jq \
#     '[.statusCheckRollup[].conclusion] | all(. == "SUCCESS" or . == "NEUTRAL" or . == "SKIPPED")'
#
# which ADR 0178 made ambiguous in the one direction that matters. That form
# answers a single question — "is anything red?" — so a deferred head, a head
# missing a required check entirely, and a head with a genuinely failing
# advisory check all collapse into one bare `false`. The predictable field fix
# for an opaque `false` is to widen the accepted-conclusion list, which is
# precisely how `Verjson/verjson-cli#251`'s unexercised-head class returns.
#
# This script answers five separable questions and names which one failed, so
# that relaxing any of them is a deliberate, reviewable act rather than an
# allowlist edit made under time pressure:
#
#   Gate A  every REQUIRED context for the base ref exists on the head, was
#           produced by the app the ruleset binds it to, has completed, and
#           passed. An absent required check fails closed (ADR 0024) instead of
#           being silently satisfied by its own absence. Every required context
#           needs a SUCCESS of its own (a skip is not evidence its work ran), and
#           any workflow run on the head that has not finished is pending (ADR 0229).
#   Gate W  every required workflow a ruleset `workflows` rule names for the base ref
#           has a successful provider-recorded run on the head, created after that
#           ruleset last changed; only a later run of the SAME required workflow
#           supersedes a cancelled one, and no set-aside below ever satisfies it
#           (ADR 0255, #1905). A precondition only: it is not AI-authorization
#           evidence, and merge admission stays with #1945.
#   Gate B  positive evidence that verification actually executed: the head
#           carries no ADR 0178 `deferred-ci` check that ran, and no ADR 0156
#           deferral annotation. This is the gate a deferred Renovate head
#           fails, and it says so in those words.
#   Gate C  no other check on the head is pending or non-passing.
#   Gate R  on a promotion-enabled repository (its base ref's workflows rules name the
#           organization's arm, verJSON/.github gate-rearm.yml), the head carries a
#           valid ADR 0202 independent-review receipt bound to this exact head,
#           checked by the verifier the terminal merge runs (ADR 0257, #2031).
#
# Gates A and C also set aside this assertion's own output: every `merge-admission` check
# run produced by the AI review App that is still in progress, concluded success, or
# concluded stale (GitHub's own conclusion for a run left in progress 14 days), and the
# `merge-admission` context only where the ruleset binds it to that App (ADR 0260, #1990).
# A same-named check from any other App, any other completed conclusion from that App, or a
# same-named commit status is never set aside.
#
# An optional third argument names the head the caller answers for; when the pull
# request's head is another SHA the assertion exits 1 (ADR 0260).
#
# Beyond that, Gates A and C set aside two shapes only. First, a non-passing check run whose
# workflow run was cancelled and then superseded by a later successful run of the same
# workflow, event, and head that reports that check as SUCCESS -- or, for a CANCELLED
# check only, not at all (ADR 0226, #1754; a non-CANCELLED conclusion such as an
# `if: always()` aggregator's FAILURE only when it completed after the latest CANCELLED
# check of its own run, per the 2026-10-15 amendment, #1824) -- the
# draft-then-ready concurrency cancel. Second, a CANCELLED run that never started because a
# later run of ANOTHER workflow in its declared concurrency family displaced it from
# the group's pending slot, when the newest later-created successful family run on
# the head reports only SUCCESS and both runs carry this pull request's head branch and
# repository (ADR 0226 amendment 2026-10-15, verjson-agents#432). A run of a caller the
# map declares a yield for, whose suite is exactly its guard's SUCCESS and its calling
# job's SKIPPED, never entered the group and is no candidate (amendment 2026-11-12, #1905).
# No conclusion is added to the passing set, and Gate B always reads the raw inventory.
#
# Prints "true" and exits 0 only when all five hold. Every other outcome is a
# fault: a `::error::` naming the gate, and a distinct exit code — never a bare
# "false", and never a zero exit on an unanswered question.
#
# PERMISSIONS. The script reads pull-request metadata, check runs, commit statuses,
# and `repos/{owner}/{repo}/rules/branches/{base}`; the last is Gate A's ONLY source
# of the required set. Workflow runs (`actions/runs`) are read for every head (ADR 0229):
# an unfinished run is pending, and ADR 0226 places cancelled check runs in their runs.
# The job listing of a cancelled concurrency-family run is read under that same grant.
# Gate R, on a promotion-enabled repository only, runs scripts/ci-gate/
# independent-review-receipt.sh beside this script, which reads the pull request's
# reviews (Pull requests read) and each candidate reviewer's live collaborator
# permission (repository read). The script must therefore run from a canonical
# checkout; without the verifier it exits 1.
# Gate W reads `repos/{owner}/{repo}/rulesets/{id}` for each ruleset carrying a
# `workflows` rule, for its `updated_at`; like the rules endpoint it needs only
# repository read (verified 2026-11-03: `repos/verJSON/.github/rulesets/20722935`
# answers a wholly unauthenticated caller).
# A caller missing any read cannot evaluate the assertion, and
# this script refuses rather than falling back to partial data. `administration` is
# NOT required, and an organization-level ruleset is returned through this repository
# endpoint without organization read, verified against
# `repos/Verjson/.github/rules/branches/main`, which returns its org-sourced
# `required_status_checks` rule to a wholly unauthenticated caller.
#
# The complete grant per token type is stated in `permission_help()` below and quoted
# into access-related failures. Each endpoint also names its specific fine-grained and
# Actions grant so an early refusal is actionable. An authorization refusal (401/403, or the 404
# GitHub substitutes when it masks an unauthorized read of a private repository)
# exits 1 with a message naming the token as the cause and quoting that help; it is
# never a silent pass and never an undifferentiated API error.
#
# An adopter lacking that read therefore fails CLOSED with a message naming the token as
# the cause -- it is never handed a degraded or empty required set. That matters because
# the converse was once assumed: that a token able to read the repository but not the
# organization's rulesets would receive a 200 carrying an empty rule list, and so be
# misreported as an ungoverned ref. It does not. Verified against the live endpoint
# (2026-09-18): `repos/Verjson/.github/rules/branches/main` returns its organization-sourced
# rules in full, `ruleset_source_type: Organization` included, to a WHOLLY UNAUTHENTICATED
# caller; a caller without repository read is refused 401/403/404 instead. Read access to
# the repository is the whole requirement, and an unreadable ruleset is not a cause of an
# empty list. What does produce a 200 with an empty list is an ungoverned ref OR a ref that
# does not exist under the path requested -- also verified: a nonexistent branch answers
# 200 `[]` exactly as an ungoverned one does. Gate A names that ambiguity outright rather
# than asserting either cause, because the two remedies are opposite (#1437).
#
#   2  usage error
#   3  Gate A failed (required contexts absent, misattributed, pending, or not passing),
#      or Gate W failed (a required workflow's run absent, unbound, stale, ambiguous,
#      undated, cancelled without a same-workflow successor, or not successful; a
#      workflows rule with an empty list, changed between reads, or sharing a path). Each Gate W
#      refusal ends with the runbook's recovery for every reason it names.
#   4  Gate B failed (the head was deferred; nothing on it was verified)
#   5  Gate C failed (some other check is pending or non-passing)
#   6  Gate R failed (no valid exact-head independent-review receipt on a
#      promotion-enabled repository; the refusal names the verifier's reason). A
#      review or permission read that fails is exit 1, not 6.
#   1  the assertion could not be evaluated (API failure, unresolvable state)
#
# There is deliberately NO environment override for any gate's matching rule.
# An earlier draft exposed the deferral patterns as tunable variables, which
# made disabling Gate B a one-variable edit — cheaper than the allowlist
# widening this script exists to prevent, and invisible in the output. A gate
# whose strictness is configurable at the call site is not a gate.
# `-e` is deliberately absent: the advisory-check loop below ends on a test that
# is legitimately false, which would abort under `-e`. Correctness therefore
# rests on every command substitution carrying its own `|| fault` — do not add
# an unguarded `$(...)` here.
set -uo pipefail

usage() { echo "usage: $0 <owner/repo> <pr-number> [expected-head-sha]" >&2; exit 2; }
[ "$#" -eq 2 ] || [ "$#" -eq 3 ] || usage
repo="$1"
pr="$2"
# Optional: the head the caller is answering for (ADR 0260). The merge-admission producer
# creates its check run on one SHA, so a pull request whose head moved since then is not
# evaluated on that check's behalf.
expected_head="${3-}"
[[ "$repo" =~ ^[^/[:space:]]+/[^/[:space:]]+$ ]] || usage
[[ "$pr" =~ ^[0-9]+$ ]] || usage
[ "$#" -eq 2 ] || [[ "$expected_head" =~ ^[0-9a-f]{40}$ ]] || usage

# ADR 0178 fixes the job id. A caller renames its own job, not the reusable's,
# so the deferral surfaces as `deferred-ci` or `<caller-job> / deferred-ci`, and
# a matrix value is appended in parentheses. A commit-status context uses the
# conventional `prefix/deferred-ci` form with no space, so both separators are
# accepted on each side. Names are matched as reported, never trimmed: Gate A's
# exact-name comparison must stay whitespace-sensitive, so a padded name reports
# `absent` and fails closed rather than silently satisfying a required context.
readonly DEFERRED_JOB_PATTERN='(^|[/ ])deferred-ci([ (/]|$)'
readonly DEFERRED_ANNOTATION_PATTERN='^CI deferred$'
readonly PASSING='["SUCCESS","NEUTRAL","SKIPPED"]'
# The organization's required authorization arm (ADR 0091, ADR 0255): verJSON/.github's
# gate-rearm.yml. A base ref whose workflows rules name it is promotion-enabled, and
# Gate R demands its independent-review receipt (ADR 0257). The values equal the
# reviewed arm ruleset image in config/ai-review-required-workflow-rollout.json, and
# scripts/assert-mergeable-head.review-receipt.test.sh fails when the two disagree.
readonly ARM_WORKFLOW_REPOSITORY_ID=1269388380
readonly ARM_WORKFLOW_PATH=.github/workflows/gate-rearm.yml
# The merge-admission producer (ADR 0260, #1990) creates its `merge-admission` check run
# in progress on the head before it runs this assertion, and leaves it in progress on
# every refusal, so Gates A and C set aside exactly that context from exactly this App:
# the AI review App, whose key the producer mints from. A same-named check run from any
# other App (GitHub Actions included) and a same-named commit status, which carries no
# App, stay in the inventory. scripts/ci-gate/merge-admission.sh and the conformance
# policy's merge_admission_binding bind the same id, and
# scripts/assert-mergeable-head.merge-admission.test.sh fails when any of the three disagree.
readonly MERGE_ADMISSION_CONTEXT=merge-admission
readonly MERGE_ADMISSION_APP_ID=4528902
# Declared concurrency families (ADR 0226, amendment 2026-10-15). A family is one
# workflow-level concurrency group that a reusable workflow declares and every caller
# inherits, so runs of DIFFERENT workflows displace each other from it. Membership is
# this list and nothing else -- never a name resemblance -- and
# scripts/ci-gate/concurrency-family-map.test.py derives it from the workflows and
# generators that declare and inherit the group, failing when the two disagree.
# A caller's `yield` names the guard job that gates its calling job and that calling
# job (ADR 0226 amendment 2026-11-12); the same test derives it from the generator.
readonly CONCURRENCY_FAMILIES='[{"group_prefix":"ai-review-arm-","group_key":"github.event.pull_request.number","event":"pull_request_target","declared_by":{"repository":"verjson/.github","path":".github/workflows/gate-rearm.yml","name":"AI review authorization arm"},"callers":[{"name":"gate re-arm","path":".github/workflows/gate-rearm.yml","yield":{"guard":"guard","arm":"rearm"}},{"name":"AI review label re-arm","path":".github/workflows/ai-review-label-rearm.yml"},{"name":"AI review lifecycle re-arm","path":".github/workflows/ai-review-lifecycle-rearm.yml"}]}]'
# The recovery for each Gate W refusal reason, keyed by the label the refusal opens
# with. docs/arm-recovery-runbook.md's "Recovery by refusal reason" table is the source
# of truth; scripts/assert-mergeable-head.required-workflow.test.sh fails when the two
# disagree, with the runbook's links rendered as "label (path#anchor)".
readonly GATE_W_REMEDIES='{"cancelled":"Interim recovery (docs/arm-recovery-runbook.md#interim-recovery-close-and-reopen), or push a new head.","stale":"Re-arm sweep (docs/arm-recovery-runbook.md#re-arm-sweep-after-a-ruleset-edit): one close-and-reopen under the interim rules.","absent":"The head has no required run. Check that the repository is enrolled and the base ref carries the rule. Then use the interim recovery.","not successful":"The required run failed or skipped. Read its log and fix the cause before re-arming.","unbound":"Do not re-arm. The evidence cannot be attributed. Re-run the read-only assertion. If the refusal persists, escalate on #1905 with the message.","ambiguous":"Do not re-arm. The evidence cannot be attributed. Re-run the read-only assertion. If the refusal persists, escalate on #1905 with the message.","undated":"Do not re-arm. The evidence cannot be attributed. Re-run the read-only assertion. If the refusal persists, escalate on #1905 with the message.","changed":"Do not re-arm. The evidence cannot be attributed. Re-run the read-only assertion. If the refusal persists, escalate on #1905 with the message.","unreadable rule":"Do not re-arm. The evidence cannot be attributed. Re-run the read-only assertion. If the refusal persists, escalate on #1905 with the message.","duplicate paths":"Do not re-arm. The evidence cannot be attributed. Re-run the read-only assertion. If the refusal persists, escalate on #1905 with the message."}'
# The jq definitions every program reading CONCURRENCY_FAMILIES shares (passed as
# $families), so the candidate read and the verdict cannot disagree on membership.
# "Owner/Repo/path@ref" -> "owner/repo/path": owner and repository are
# case-insensitive on GitHub, the path within the repository is not.
# `read -d ''` returns non-zero at end of input by design; the heredoc cannot fail.
read -r -d '' FAMILY_JQ_DEFS <<'JQ'
  def reference_target:
    if type == "string" then
      [ capture("^(?<o>[^/@]+)/(?<r>[^/@]+)/(?<p>[^@]+)@") ][0]
      | if . == null then null else "\(.o | ascii_downcase)/\(.r | ascii_downcase)/\(.p)" end
    else null end;
  # A caller of the declaring workflow: a listed (name, path) whose run references it.
  def family_caller($f):
    . as $run
    | any($f.callers[]; .name == $run.name and .path == $run.path)
      and any($run.referenced_workflows[]? | select(type == "object") | .path | reference_target;
              . == "\($f.declared_by.repository)/\($f.declared_by.path)");
  # The declaring workflow itself: run directly in the declaring repository, or by
  # the organization ruleset as a required workflow elsewhere -- which GitHub names
  # in workflow_url, and a repository cannot forge.
  def family_declarer($f):
    .workflow_id as $id
    | .name == $f.declared_by.name and .path == $f.declared_by.path
      and (($repo | ascii_downcase) == $f.declared_by.repository
           or ((.workflow_url | type) == "string"
               and (.workflow_url | endswith("/actions/required_workflows/\($id)"))));
  # A second-granular ISO 8601 time as epoch seconds, or null when absent or unreadable.
  def epoch: if type == "string" then (try fromdateiso8601 catch null) else null end;
  # GitHub reports no run's resolved concurrency group, and `pull_requests` is empty on
  # pull_request_target runs, so the group key (the pull-request number) is unobservable.
  # The closest binding exposed is the head branch plus head repository, which must
  # match the pull request's own; an unknown pull-request identity binds nothing.
  def bound_to_pr:
    $pr_head_ref != "" and $pr_head_repo != ""
    and .head_branch == $pr_head_ref
    and ((.head_repository | if type == "object" then .full_name else null end) | type) == "string"
    and (.head_repository.full_name | ascii_downcase) == ($pr_head_repo | ascii_downcase);
  # The index of the declared family this run belongs to, or null.
  def family_index:
    . as $run
    | [ $families | to_entries[]
        | .value as $f
        | select($run.event == $f.event
                 and (($run | family_caller($f)) or ($run | family_declarer($f))))
        | .key ][0];
JQ
readonly FAMILY_JQ_DEFS

# Every line this script prints that starts with `::` is a workflow command when it runs
# inside Actions, and messages carry names a pull request's author controls: a workflow's
# `name:`, a job name, a check-run name, all defined in the head under judgment. A CR or
# LF in one would start a new line, and `::error::...` there would be EXECUTED as a
# command (Actions splits on either byte). So the one encoder for annotations replaces
# every control character with a space at this sink, rather than trusting each
# interpolation site to remember: a future message cannot forget it. Names are only
# rewritten for display; every comparison above still sees the exact reported bytes.
annotate() { # kind message
  printf '::%s::%s\n' "$1" "${2//[[:cntrl:]]/ }" >&2
}
fault() { annotate error "$2"; exit "$1"; }

# The complete caller permission set. Access-related failures append this list after naming
# the endpoint-specific grant, and the PERMISSIONS header points here to avoid a second list
# that could drift.
# Printed as one line, because `fault` emits one `::error::` annotation.
permission_help() {
  printf '%s' \
    "fine-grained token: Repository permissions > Metadata (read), Pull requests (read), Checks (read), Commit statuses (read), and Actions (read); " \
    "classic OAuth token: 'repo' for a private repository, no scope at all for a public one; " \
    "inside Actions: permissions.contents: read, permissions.pull-requests: read, permissions.checks: read, permissions.statuses: read, permissions.actions: read. " \
    "The 'administration' scope is NOT required, and an organization-level ruleset is " \
    "returned through this repository endpoint without organization read. " \
    "Note that GitHub masks an unauthorized read of a private repository as 404, so do " \
    "not conclude from a 404 that the repository or base ref is missing until the token " \
    "has been checked."
}

# The recovery the runbook gives for each distinct Gate W refusal reason, in order.
# Total by design: a reason the table lacks is still a Gate W refusal (exit 3, never
# exit 1's "fix access and retry"), so it escalates rather than guessing a recovery.
readonly GATE_W_NO_RECOVERY='no runbook recovery recorded for this reason; escalate on #1905'
gate_w_recovery() { # reason-labels-json
  local heading='Recovery by refusal reason (docs/arm-recovery-runbook.md#recovery-by-refusal-reason): '
  jq -rn --argjson reasons "$1" --argjson remedies "$GATE_W_REMEDIES" --arg none "$GATE_W_NO_RECOVERY" --arg heading "$heading" '
    reduce $reasons[] as $reason ([]; if any(.[]; . == $reason) then . else . + [$reason] end)
    | map("[\(.)] \($remedies[.] // $none)")
    | $heading + join(" ")' 2>/dev/null \
    || printf '%s%s\n' "$heading" "$GATE_W_NO_RECOVERY"
}
permission_fault() {
  local message="$1" fine_grained="$2" actions="$3"
  fault 1 "$message; if authorization failed, this endpoint needs fine-grained $fine_grained (read) or Actions permissions.$actions: read. Full caller requirements: $(permission_help)"
}

# Both inventory endpoints state how many entries exist. Reconciling that claim
# against what the page walk actually collected is what turns a truncated walk
# into a fault instead of a short green inventory. Defaulting the CLAIM to the
# OBSERVATION would make the check vacuous exactly when it matters — an empty
# body, or a shape without `total_count`, would reconcile 0 against 0 and let the
# gate reason over nothing at all. So the attestation is required, not optional.
reconcile_pages() { # response-file field
  jq -se --arg field "$2" '
    [.[]] as $pages
    | if ($pages | length) == 0 then
        error("\($field): the response carried no page at all")
      elif ($pages[0].total_count | type) != "number" then
        error("\($field): the response states no total_count, so the walk is unattested")
      else . end
    | ($pages | map(.[$field]? // []) | add // [] | length) as $got
    | $pages[0].total_count as $claimed
    | if $got == $claimed then true
      else error("\($field): the page walk returned \($got) of \($claimed)") end' \
    >/dev/null <"$1"
}

# Every page's collection must BE an array, checked by type, never by truthiness, and
# before the walk is reconciled (#1786). `reconcile_pages` counts with `length`, which also
# measures a string, an object's keys, and a number, and the readers below iterate with
# `[]?`, which yields nothing from a string, null, or number and iterates an object's
# values. So a sole page whose wrong-typed collection happened to match `total_count`, or
# a null collection on any page, reconciled and was read as an empty or forged inventory,
# and the gate answered `true` over checks, statuses, or runs it never saw. A page that is
# not an object fails here too. `-e` exits 0 only on a literal `true`; a `false`, a jq
# error, and unparseable input all exit non-zero, so every one of them fails closed. An
# empty response passes (no page is malformed) and `reconcile_pages` refuses it.
require_array_pages() { # response-file field
  jq -se --arg field "$2" '
    all(.[]; if type == "object" then (.[$field] | type) == "array" else false end)' \
    >/dev/null <"$1"
}

# API payloads never reach `jq` through argv (#1784). Linux refuses any single argument
# over 128 KiB (MAX_ARG_STRLEN), so `--argjson x "$payload"` fails the exec -- `jq:
# Argument list too long` -- on exactly the heads with many re-triggered runs or checks,
# and the gate faults instead of answering. Every response and every value derived from
# one is written to this directory and read back by `jq` as a file (`--slurpfile`, which
# wraps the value in an array, so each program rebinds `$x[0] as $x`) or on stdin. Only
# script-controlled constants and validated scalars travel as arguments: `$PASSING`, the
# two deferral patterns, the 40-hex head SHA, a field name, and the base ref -- a ref
# name, not a payload, whose single-line encoder the URI-encoding scan pins below. The
# one EXIT trap owns the whole directory.
scratch="$(mktemp -d)" \
  || fault 1 "could not allocate a scratch directory for the API responses this assertion reads"
trap 'rm -rf "$scratch"' EXIT

pr_json="$(gh pr view "$pr" --repo "$repo" --json headRefOid,baseRefName,headRefName,headRepository,author </dev/null)" \
  || permission_fault "failed to fetch pull request metadata for $repo#$pr" "Pull requests" "pull-requests"

head_sha="$(jq -r '.headRefOid // ""' <<<"$pr_json")"
[[ "$head_sha" =~ ^[0-9a-f]{40}$ ]] \
  || fault 1 "could not resolve a head SHA for $repo#$pr"
[ -z "$expected_head" ] || [ "$head_sha" = "$expected_head" ] \
  || fault 1 "$repo#$pr head $head_sha is not the expected head $expected_head; the head moved, so this assertion does not answer for $expected_head"
base_ref="$(jq -r '.baseRefName // ""' <<<"$pr_json")"
[ -n "$base_ref" ] \
  || fault 1 "could not resolve a base ref for $repo#$pr"
# The pull request's head branch and repository bind a concurrency-family run to THIS
# pull request (ADR 0226 amendment 2026-10-15). They are optional: an empty value
# binds no run, so displacement is simply never established.
pr_head_ref="$(jq -r '.headRefName // "" | strings' <<<"$pr_json")" \
  || fault 1 "could not read the head branch of $repo#$pr"
pr_head_repo="$(jq -r '.headRepository.nameWithOwner? // "" | strings' <<<"$pr_json")" \
  || fault 1 "could not read the head repository of $repo#$pr"
# The head's checks are read from REST rather than from `gh pr view`'s
# `statusCheckRollup`, because the rollup projection carries no app identity and
# Gate A has to know WHO produced a required check, not merely that something
# with the right display name reported.
# `total_count` is reconciled against what was actually collected: a truncated
# pagination would otherwise shrink the inventory silently, and a gate that
# reasons over a short inventory is the failure this script exists to prevent.
check_runs_raw="$scratch/check-runs.raw.json"
gh api --paginate "repos/$repo/commits/$head_sha/check-runs?per_page=100" </dev/null >"$check_runs_raw" \
  || permission_fault "failed to fetch check runs for $repo@$head_sha" "Checks" "checks"
require_array_pages "$check_runs_raw" check_runs \
  || fault 1 "the check-run inventory for $repo@$head_sha carries a malformed page: every page must carry a check_runs array; it cannot be reasoned over"
reconcile_pages "$check_runs_raw" check_runs \
  || fault 1 "the check-run inventory for $repo@$head_sha is incomplete or unattested; it cannot be reasoned over"
check_runs="$scratch/check-runs.json"
jq -s '[ .[].check_runs[]? | {
      name: (.name // ""),
      status: ((.status // "completed") | ascii_upcase),
      conclusion: ((.conclusion // "") | ascii_upcase),
      app_id: (.app.id // null),
      id: .id,
      suite_id: (.check_suite.id // null),
      completed_at: (.completed_at // null),
      kind: "check_run" } ]' <"$check_runs_raw" >"$check_runs" \
  || fault 1 "failed to normalize check runs for $repo@$head_sha"

# Legacy commit statuses are a separate endpoint and carry no app id at all.
# `--paginate` matters here as much as on check runs: this endpoint returns 30
# statuses per page by default, and a `failure` stranded on page 2 would be
# invisible to Gate C, which is the gate that exists to see it.
statuses_raw="$scratch/statuses.raw.json"
gh api --paginate "repos/$repo/commits/$head_sha/status?per_page=100" </dev/null >"$statuses_raw" \
  || permission_fault "failed to fetch commit statuses for $repo@$head_sha" "Commit statuses" "statuses"
require_array_pages "$statuses_raw" statuses \
  || fault 1 "the commit-status inventory for $repo@$head_sha carries a malformed page: every page must carry a statuses array; it cannot be reasoned over"
reconcile_pages "$statuses_raw" statuses \
  || fault 1 "the commit-status inventory for $repo@$head_sha is incomplete or unattested; it cannot be reasoned over"
statuses="$scratch/statuses.json"
jq -s '[ .[] | .statuses[]? | {
      name: (.context // ""),
      status: (if ((.state // "") | ascii_upcase) == "PENDING" then "IN_PROGRESS" else "COMPLETED" end),
      conclusion: (((.state // "") | ascii_upcase) | if . == "PENDING" then "" elif . == "ERROR" then "FAILURE" else . end),
      app_id: null,
      id: null,
      kind: "status" } ]' <"$statuses_raw" >"$statuses" \
  || fault 1 "failed to normalize commit statuses for $repo@$head_sha"

checks="$scratch/checks.json"
jq -n --slurpfile a "$check_runs" --slurpfile b "$statuses" '$a[0] + $b[0]' >"$checks" \
  || fault 1 "failed to assemble the check inventory for $repo@$head_sha"

# ------------------------------------------------- superseded cancellations ----
# ADR 0226 (#1754). A pull request opened as a draft and then marked ready starts a
# second run of the same workflow on the same head, and concurrency cancels the
# first. Both runs are separate check suites, so the check-run endpoint's default
# `filter=latest` (which collapses re-run attempts WITHIN a suite) keeps both, and
# the union of conclusions per context reads `SUCCESS,CANCELLED` on a green head.
#
# A non-passing check run is set aside for Gates A and C when its own workflow run
# concluded `cancelled` -- whatever the check concluded: an `if: always()` aggregator
# runs on after the cancel and reports FAILURE (amendment 2026-10-15, #1824) -- and
# the NEWEST later run of the
# SAME workflow (workflow_id), under the SAME event, on THIS head, completed with
# conclusion `success` AND its own check suite reports that check name only as a
# completed SUCCESS, or not at all. A run concludes `success` with its guarded jobs
# SKIPPED, and `event` cannot tell a draft-time run from a ready-time one, so the
# run-level conclusion alone would let a skip vouch for work never done. Omission
# is accepted for a CANCELLED check only, because a matrix parent is reported only as
# its expanded legs; a check that ran and concluded otherwise needs the superseder to
# have re-done it to SUCCESS, as a passing re-run attempt would. Gate A
# then requires a required context set aside this way to carry a SUCCESS of its
# own. "Later" is `run_number`: GitHub's per-workflow event
# sequence, an integer assigned at creation and unique within a workflow, so two
# distinct runs never tie; it is the order concurrency itself supersedes by. Job
# timestamps are second-granular and a cancelled job can report completed_at before
# started_at; check-run ids are re-issued by a re-run of an OLDER event. Neither is
# trusted to order events. App id is no provenance here: every workflow's checks are
# published by the one GitHub Actions app.
#
# Everything else is untouched: failures, pending checks, a cancellation that nothing
# later superseded, a cancellation in a run that ended any other way, commit
# statuses, and every check Gate B reads (it keeps the raw inventory). Dismissal
# removes evidence and never manufactures it: a required context reported only by a
# superseded cancellation is then ABSENT, which Gate A refuses.
#
# Amendment 2026-10-15. GitHub keeps one PENDING run per concurrency group, so a newer
# run of a DIFFERENT workflow sharing a declared group (CONCURRENCY_FAMILIES) replaces a
# pending one, which is cancelled before any runner or step. Such a run is also set
# aside -- see `displacer` below for the exact conditions; every one is pinned by
# scripts/assert-mergeable-head.concurrency-family.test.sh.
#
# The workflow-run inventory this reasons over is read for every head (below, ADR 0229).
# ------------------------------------------------------------ workflow runs ----
# ADR 0229 (#1755). Every workflow run on the head is read, not only when a cancelled
# check run makes supersession worth asking about (ADR 0226 made the read conditional;
# ADR 0229 supersedes that clause). Marking a draft ready creates a run BEFORE that run
# creates any job, so the check inventory alone cannot see the verification that is
# about to replace the draft-time skips; only the run inventory can.
runs_raw="$scratch/runs.raw.json"
gh api --paginate "repos/$repo/actions/runs?head_sha=$head_sha&per_page=100" </dev/null >"$runs_raw" \
  || permission_fault "failed to fetch workflow runs for $repo@$head_sha" "Actions" "actions"
require_array_pages "$runs_raw" workflow_runs \
  || fault 1 "the workflow-run inventory for $repo@$head_sha carries a malformed page: every page must carry a workflow_runs array; it cannot be reasoned over"
reconcile_pages "$runs_raw" workflow_runs \
  || fault 1 "the workflow-run inventory for $repo@$head_sha is incomplete or unattested; it cannot be reasoned over"
# Types are checked, never truthiness: jq orders every string above every number,
# so a string run_number would always read as "later", and two absent workflow ids
# or events would compare equal (`null == null`) and forge a same-workflow match.
runs="$scratch/runs.json"
jq -s --arg head "$head_sha" '
  def well_formed:
    type == "object"
    and (.id | type) == "number"
    and (.check_suite_id | type) == "number"
    and (.workflow_id | type) == "number"
    and (.run_number | type) == "number"
    and (.event | type) == "string" and .event != ""
    and (.status | type) == "string"
    and ((.conclusion | type) == "string" or .conclusion == null)
    # A completed run without a conclusion never settled; reading it as finished
    # would release the unfinished-run guard in Gate A (ADR 0229).
    and (.status != "completed" or ((.conclusion | type) == "string" and .conclusion != ""))
    and .head_sha == $head;
  [ .[].workflow_runs[]? ]
  | if all(.[]; well_formed) | not then error("malformed workflow run")
    elif (map(.check_suite_id) | unique | length) != length then error("check suite claimed twice")
    else . end' <"$runs_raw" >"$runs" \
  || fault 1 "the workflow-run inventory for $repo@$head_sha carries a malformed record; it cannot be reasoned over"

gated_checks="$checks"
superseded_names="$scratch/superseded-names.json"
printf '[]\n' >"$superseded_names" \
  || fault 1 "failed to record the empty superseded-name list for $repo@$head_sha"
# Any completed check run that did not pass may sit in a superseded cancelled run: the
# cancellation itself, or an `if: always()` aggregator that concluded FAILURE on its
# cancelled inputs (amendment 2026-10-15).
nonpassing_count="$(jq --argjson passing "$PASSING" '
  [ .[] | select(.kind == "check_run" and .status == "COMPLETED"
                 and ((.conclusion as $c | $passing | index($c)) == null)) ] | length' <"$checks")" \
  || fault 1 "failed to count non-passing check runs for $repo@$head_sha"
if [ "$nonpassing_count" -gt 0 ]; then
  verdict="$scratch/superseded-verdict.json"
  # A run displaced from a concurrency family is told apart from one cancelled after it
  # started only by its jobs, so the job listing of every cancelled family run is read
  # -- pinned to the attempt the run record reports -- and validated like the other
  # inventories. Only cancelled runs of a declared family are read.
  displacement_candidates="$scratch/displacement-candidates.tsv"
  jq -r --argjson families "$CONCURRENCY_FAMILIES" --arg repo "$repo" \
    --arg pr_head_ref "$pr_head_ref" --arg pr_head_repo "$pr_head_repo" "$FAMILY_JQ_DEFS"'
    .[] | select(.status == "completed" and .conclusion == "cancelled" and family_index != null and bound_to_pr)
    | if (.run_attempt | type) == "number" and .run_attempt >= 1 and (.run_attempt | floor) == .run_attempt
      then [.id, .run_attempt] | @tsv
      else error("a cancelled family run carries no attempt number") end' <"$runs" >"$displacement_candidates" \
    || fault 1 "the workflow-run inventory for $repo@$head_sha carries a cancelled concurrency-family run without a valid attempt; it cannot be reasoned over"
  jobs_by_run="$scratch/jobs-by-run.json"
  printf '{}\n' >"$jobs_by_run" \
    || fault 1 "failed to record the empty job inventory for $repo@$head_sha"
  while IFS=$'\t' read -r candidate_run candidate_attempt; do
    jobs_raw="$scratch/jobs-$candidate_run.raw.json"
    gh api --paginate "repos/$repo/actions/runs/$candidate_run/attempts/$candidate_attempt/jobs?per_page=100" </dev/null >"$jobs_raw" \
      || permission_fault "failed to fetch the jobs of workflow run $candidate_run attempt $candidate_attempt for $repo@$head_sha" "Actions" "actions"
    require_array_pages "$jobs_raw" jobs \
      || fault 1 "the job inventory of workflow run $candidate_run for $repo@$head_sha carries a malformed page: every page must carry a jobs array; it cannot be reasoned over"
    reconcile_pages "$jobs_raw" jobs \
      || fault 1 "the job inventory of workflow run $candidate_run for $repo@$head_sha is incomplete or unattested; it cannot be reasoned over"
    # Types are checked, never truthiness: a missing `steps` measures as length 0 and a
    # missing runner id compares as null, either of which would read as "never started".
    # Every job must belong to this run and this head, and to this attempt or an earlier one.
    jq -s --slurpfile acc "$jobs_by_run" --arg run "$candidate_run" \
      --argjson attempt "$candidate_attempt" --arg head "$head_sha" '
      def well_formed:
        type == "object"
        and (.id | type) == "number"
        and .run_id == ($run | tonumber)
        # A re-run-failed-jobs attempt may list jobs it carried over under the
        # earlier attempt they ran in; a later attempt than the one listed is malformed.
        and (.run_attempt | type) == "number" and (.run_attempt | floor) == .run_attempt
        and .run_attempt >= 1 and .run_attempt <= $attempt
        and .head_sha == $head
        and (.status | type) == "string"
        and ((.conclusion | type) == "string" or .conclusion == null)
        and (.steps | type) == "array"
        and has("runner_id") and ((.runner_id | type) == "number" or .runner_id == null);
      [ .[].jobs[] ]
      | if all(.[]; well_formed) then $acc[0] + { ($run): . }
        else error("malformed job") end' <"$jobs_raw" >"$jobs_by_run.next" \
      || fault 1 "the job inventory of workflow run $candidate_run for $repo@$head_sha carries a malformed record; it cannot be reasoned over"
    mv "$jobs_by_run.next" "$jobs_by_run" \
      || fault 1 "failed to record the job inventory of workflow run $candidate_run for $repo@$head_sha"
  done <"$displacement_candidates"

  jq -c --slurpfile runs "$runs" --slurpfile jobs "$jobs_by_run" --argjson families "$CONCURRENCY_FAMILIES" --argjson passing "$PASSING" --arg repo "$repo" \
    --arg pr_head_ref "$pr_head_ref" --arg pr_head_repo "$pr_head_repo" "$FAMILY_JQ_DEFS"'
    $runs[0] as $runs
    | . as $all
    # A displaced run never started: its attempt has jobs, every one of them was
    # cancelled, none acquired a runner (GitHub reports runner_id 0 for a job that
    # never left the queue), and none ran a step.
    # The cancelled check run must be one of those jobs (a job id is its check run id).
    # Only the jobs of THIS attempt are its shape: carried-over jobs ran in another.
    | def displacement_shaped($o; $check_id):
        [ ($jobs[0]["\($o.id)"] // [])[] | select(.run_attempt == $o.run_attempt) ] as $own_jobs
        | ($own_jobs | length) > 0
          and any($own_jobs[]; .id == $check_id)
          and all($own_jobs[];
                  .status == "completed" and .conclusion == "cancelled"
                  and (.steps | length) == 0 and (.runner_id == null or .runner_id == 0));
    # ADR 0226 amendment 2026-11-12 (#1905). A run of the caller the family map declares
    # a yield for (F-1R, ADR 0255 amendment 2026-11-06) whose guard yielded: the run
    # concluded success and its own suite is exactly two check runs, the guard'"'"'s
    # SUCCESS and the calling job'"'"'s SKIPPED. The group is declared by the called
    # workflow and engages only when the calling job starts, so this run never entered
    # it: it displaced nothing and says nothing about the arm, and is no candidate for
    # the newest family run. Any other shape -- a failed or cancelled guard, a calling
    # job that ran, an extra or missing check, another caller -- stays a candidate.
    # Leaving a run out only narrows the candidates; the newest one left must still
    # pass every condition below, so no non-success check is ever admitted. Only a
    # first attempt (ARB-2059-2026-11-12 C2): the inventory'"'"'s `filter=latest` collapses
    # re-run attempts within a suite, so a later attempt'"'"'s yield-shaped suite can hide
    # an earlier attempt that entered the group. jq'"'"'s `==` is type-strict, so a missing
    # or string attempt keeps the run a candidate.
    def guard_yielded($f):
      . as $run
      | [ $f.callers[] | select(.name == $run.name and .path == $run.path) | .yield | objects ] as $yield
      | [ $all[] | select(.kind == "check_run" and .suite_id == $run.check_suite_id) ] as $suite
      | ($yield | length) == 1
        and .run_attempt == 1
        and .status == "completed" and .conclusion == "success"
        and ($suite | length) == 2
        and any($suite[]; .name == $yield[0].guard and .conclusion == "SUCCESS")
        and any($suite[]; .name == $yield[0].arm and .conclusion == "SKIPPED");
    # The newest later-created successful run of the cancelled run'"'"'s declared
    # concurrency family on this head, or null.
    def displacer($o; $check_id):
      ($o | family_index) as $fam
      | if $fam == null or ($o | bound_to_pr | not) or (displacement_shaped($o; $check_id) | not) then null
        else ($o.run_started_at | fromdateiso8601) as $start
        | [ $runs[]
            | select(.status == "completed" and .conclusion == "success"
                     and (family_index) == $fam and bound_to_pr
                     and (.created_at | fromdateiso8601) > $start
                     and (guard_yielded($families[$fam]) | not)) ]
        | max_by(.created_at | fromdateiso8601)
        | if . == null then null
          # created_at is second-granular: when any other family run on this head shares
          # the newest displacer'"'"'s second, which is newest cannot be told.
          elif (.created_at | epoch) as $newest
               | ([ $runs[] | select((family_index) == $fam and (.created_at | epoch) == $newest
                                     and (guard_yielded($families[$fam]) | not)) ]
                  | length) != 1
            then null
          else .check_suite_id as $ssid
          # A different workflow names its checks differently, so there is no
          # same-named check to consult, and a run concludes `success` with its
          # guarded jobs SKIPPED. Only the NEWEST such run is consulted (no older
          # full run is cherry-picked over a newer skip), and every check in its
          # own suite must be a completed SUCCESS.
          | [ $all[] | select(.kind == "check_run" and .suite_id == $ssid) ] as $done
          | if ($done | length) > 0
               and all($done[]; .status == "COMPLETED" and .conclusion == "SUCCESS")
            then { cancelled_run: $o.id, superseded_by: .id,
                   group: "\($families[$fam].group_prefix)<pull request>" }
            else null end
          end
        end;
    # The latest successful later run of the same workflow and event -- provided its
    # own check suite did that check'"'"'s work -- or null.
    # A completed check that did not pass. CANCELLED is the concurrency cancel itself;
    # any other conclusion (an `if: always()` aggregator reading cancelled inputs and
    # concluding FAILURE) is set aside only on the stricter same-name SUCCESS rule below.
    def superseder:
      if .kind == "check_run" and .status == "COMPLETED" and ((.conclusion as $c | $passing | index($c)) == null) then
        .name as $name
        | .conclusion as $conclusion
        | (.completed_at | epoch) as $completed
        | .suite_id as $sid
        | .id as $check_id
        | [ $runs[] | select(.check_suite_id == $sid) ] as $own
        | if ($own | length) != 1 then null
          else $own[0] as $o
          | if $o.status != "completed" or $o.conclusion != "cancelled" then null
            else ([ $runs[]
                   | select(.status == "completed" and .conclusion == "success"
                            and .workflow_id == $o.workflow_id and .event == $o.event
                            and .run_number > $o.run_number) ]
                 | max_by(.run_number)
                 | if . == null then null
                   else .check_suite_id as $ssid
                   # A run concludes `success` with its guarded jobs SKIPPED, and its
                   # event cannot say whether it was a draft-time run. So the
                   # superseder must not report this check as anything but a
                   # completed SUCCESS; it may omit it (a matrix parent is reported
                   # only as expanded legs), which Gate A then backs with a SUCCESS.
                   # Omission vouches only for a CANCELLED check (the unexpanded matrix
                   # parent); a check that ran and concluded any other way is set aside
                   # only when the superseder re-did that exact check to SUCCESS.
                   | [ $all[] | select(.kind == "check_run" and .suite_id == $ssid and .name == $name) ] as $redone
                   # A same-named SUCCESS is necessary but not sufficient for a check
                   # that ran: a new run is a different event whose event-gated steps
                   # may do nothing, unlike a re-run, which replays the same payload. So
                   # a non-CANCELLED check is set aside only when it completed strictly
                   # after the cancel landed -- a failure the cancel caused, never one
                   # that finished before it. The run-level cancel cancels every
                   # in-flight job at once, so it lands at the LATEST completion of a
                   # CANCELLED check in the same suite; an earlier cancellation (a
                   # fail-fast leg, a job timeout) anchors nothing. With no CANCELLED
                   # check there is no observable cancel time -- the superseding run'"'"'s
                   # creation is not one, since a run can outlive it -- so the check
                   # stays red, as it does when any time is unknown.
                   | ([ $all[] | select(.kind == "check_run" and .suite_id == $sid and .conclusion == "CANCELLED")
                        | .completed_at | epoch ]) as $cancel_times
                   | (if ($cancel_times | length) == 0 then null
                      elif any($cancel_times[]; . == null) then null
                      else ($cancel_times | max) end) as $cancelled_at
                   | if ($conclusion == "CANCELLED" or ($redone | length) > 0)
                        and all($redone[]; .status == "COMPLETED" and .conclusion == "SUCCESS")
                        and ($conclusion == "CANCELLED"
                             or ($completed != null and $cancelled_at != null and $completed > $cancelled_at))
                     then { cancelled_run: $o.id, superseded_by: .id }
                     else null end
                   end)
                 # ADR 0226 amendment 2026-10-15: a run displaced from its declared
                 # concurrency family by a later-created successful run of the family.
                 // (if $conclusion == "CANCELLED" then displacer($o; $check_id) else null end)
            end
          end
      else null end;
    map(. + { superseded: superseder })
    | { kept: [ .[] | select(.superseded == null) | del(.superseded) ],
        names: [ .[] | select(.superseded != null) | .name ] | unique,
        dismissed: [ .[] | select(.superseded != null)
                     | if .superseded.group == null
                       then "\(.name) (check run \(.id), run \(.superseded.cancelled_run) superseded by run \(.superseded.superseded_by))"
                       else "\(.name) (check run \(.id), run \(.superseded.cancelled_run) displaced by run \(.superseded.superseded_by) within declared concurrency family \(.superseded.group))" end ] }
  ' <"$checks" >"$verdict" \
    || fault 1 "failed to evaluate superseded cancellations for $repo@$head_sha"
  gated_checks="$scratch/gated-checks.json"
  jq -c '.kept' <"$verdict" >"$gated_checks" \
    || fault 1 "failed to assemble the gated check inventory for $repo@$head_sha"
  jq -c '.names' <"$verdict" >"$superseded_names" \
    || fault 1 "failed to list superseded check names for $repo@$head_sha"
  dismissed="$(jq -r '.dismissed | join("; ")' <"$verdict")" \
    || fault 1 "failed to list superseded cancellations for $repo@$head_sha"
  [ -z "$dismissed" ] \
    || annotate notice "Gates A and C set aside non-passing check runs of cancelled runs superseded by a later successful run of the same workflow, event, and head, or cancelled check runs displaced by a later-created successful run of their declared concurrency family on this head, both bound to this pull request by head branch and head repository because GitHub reports neither a run's resolved concurrency group nor, for these runs, its pull request (ADR 0226): $dismissed"
fi

# ------------------------------------------------------- merge admission ----
# ADR 0260. The producer's own `merge-admission` check runs are this assertion's output,
# never its input. Only check runs whose App is the bound one, and only in the states the
# producer leaves them in, are set aside: still in progress, completed as success, or stale,
# which GitHub alone concludes after 14 days on a run left in progress. Any other completed
# conclusion from that App is not the producer's output and stays a failure.
# Gate B keeps reading the raw inventory.
admitted_checks="$scratch/admission-gated-checks.json"
jq -c --arg context "$MERGE_ADMISSION_CONTEXT" --argjson app "$MERGE_ADMISSION_APP_ID" '
  [ .[] | select((.kind == "check_run" and .name == $context and .app_id == $app
                  and (.status != "COMPLETED"
                       or .conclusion == "SUCCESS" or .conclusion == "STALE")) | not) ]' \
  <"$gated_checks" >"$admitted_checks" \
  || fault 1 "failed to set aside the merge-admission producer's own checks for $repo@$head_sha"
gated_checks="$admitted_checks"

# ---------------------------------------------------------------- Gate A ----
# The required set is read from the ruleset that actually governs the pull
# request's BASE REF. It is never inferred from the head: that is the same
# error as trusting an adopter-supplied header, and it lets a head satisfy the
# gate by reporting nothing at all.
# `gh api` exits 1 for an authorization refusal and for a transient 5xx alike,
# so the exit code alone cannot tell an operator whether to retry or to fix a
# token. Gate A is not merely failed when this read is refused -- it is
# UNEVALUABLE, which is the fail-open shape this script exists to prevent, so
# the status is read off stderr and the permission cause is named outright.
rules_err="$scratch/rules.err"
# Pipefail preserves a failed `gh` exit even if some pages were read. Check each
# page before combining them because jq's `add` otherwise ignores a `null` page.
# The base ref is spent as ONE path segment of `rules/branches/<ref>`, so it is
# percent-encoded in full: a `release/1.x` base ref travels as `release%2F1.x`.
# Measured live on 2026-09-26 (#1470): `rules/branches/` resolves the same ruleset
# for `release%2F2026.09` and `release/2026.09`, so the path form is the strictly
# safer spelling, and it is the one every other `rules/branches/` reader here uses.
# Keep this assignment bare (no `|| fault` guard, no continuation): the URI-encoding
# scan recognizes the encoder only in this exact single-line shape, and a jq failure
# here still fails closed below (an empty segment cannot read a ruleset).
base_ref_path="$(jq -rn --arg r "$base_ref" '$r | @uri')"
readonly base_ref_path
# Check raw numeric tokens before using jq-normalized rule identities.
# Keep shape, optional-field, and other value checks in jq below.
check_rule_ids() { # raw-file [expected-ruleset-id]
  python3 - "$@" <<'PY'
import json
import re
import sys
from decimal import Decimal, DecimalException

# Adjacent IDs must stay distinct when jq represents numbers as binary64.
MAX_SAFE_INTEGER = 2**53 - 1

class NumberToken(str):
    pass

def integer_id(value, expected=None):
    if not isinstance(value, NumberToken):
        return True  # The jq schema owns missing and nonnumeric fields.
    try:
        number = Decimal(value)
        return (number.is_finite() and -MAX_SAFE_INTEGER <= number <= MAX_SAFE_INTEGER
                and number == number.to_integral_value()
                and (expected is None or number == expected))
    except DecimalException:
        return False

def objects(values):
    if isinstance(values, list):
        yield from (value for value in values if isinstance(value, dict))

def entries(rule, name):
    parameters = rule.get("parameters")
    if isinstance(parameters, dict):
        yield from objects(parameters.get(name))

def invalid_workflow_repo(rule):
    return any(not integer_id(entry.get("repository_id")) for entry in entries(rule, "workflows"))

with open(sys.argv[1], encoding="utf-8") as response:
    raw = response.read()
decoder = json.JSONDecoder(parse_int=NumberToken, parse_float=NumberToken, parse_constant=NumberToken)
whitespace = re.compile(r"[ \t\r\n]*")
offset = whitespace.match(raw).end()
while offset < len(raw):
    page, end = decoder.raw_decode(raw, offset)
    offset = whitespace.match(raw, end).end()
    if len(sys.argv) == 3:
        if isinstance(page, dict) and (
            not integer_id(page.get("id"), Decimal(sys.argv[2]))
            or any(rule.get("type") == "workflows" and invalid_workflow_repo(rule)
                   for rule in objects(page.get("rules")))
        ):
            sys.exit(1)
    else:
        for rule in objects(page):
            if rule.get("type") == "required_status_checks" and any(
                not integer_id(entry.get("integration_id"))
                for entry in entries(rule, "required_status_checks")
            ):
                sys.exit(3)
            if rule.get("type") == "workflows" and (
                not integer_id(rule.get("ruleset_id")) or invalid_workflow_repo(rule)
            ):
                sys.exit(4)
PY
}
rules_raw="$scratch/rules.raw"
rules_json="$(gh api --paginate "repos/$repo/rules/branches/$base_ref_path" </dev/null 2>"$rules_err" |
  tee "$rules_raw" | jq -cs '
  if length > 0 and all(.[]; type == "array") then add else null end')"
rules_rc=$?
# Replay unconditionally, not only on failure. Capturing stderr to inspect the status
# redirects it away from the caller on the SUCCESS path too, and a 200 can still carry a
# rate-limit or deprecation warning -- which reached the caller before this capture
# existed and is precisely the notice that is worth acting on BEFORE the limit is hit.
[ -s "$rules_err" ] && cat "$rules_err" >&2
if [ "$rules_rc" -ne 0 ]; then
  # Match the LAST status in the stream: `--paginate` may emit several lines,
  # and the refusal that ended the walk is the one that explains it.
  rules_status="$(sed -n 's/.*(HTTP \([0-9]\{3\}\)).*/\1/p' "$rules_err" | tail -1)"
  case "$rules_status" in
    401 | 403 | 404)
      fault 1 "Gate A cannot read the ruleset at repos/$repo/rules/branches/$base_ref_path (HTTP $rules_status): the token presented cannot read it. Gate A's required set comes only from this endpoint and is never inferred from the head, so this refusal is fatal rather than degraded. Grant the caller read access to $repo -- $(permission_help)" ;;
  esac
  fault 1 "failed to read branch rules for $repo@$base_ref; cannot establish the required-check set"
fi
[ "$rules_json" != null ] \
  || fault 1 "$repo@$base_ref returned a rules response that is not a JSON array on each page, so Gate A cannot establish a required set. Re-read repos/$repo/rules/branches/$base_ref_path directly and check for a proxy, a cached error body, or an API change."

check_rule_ids "$rules_raw" 2>/dev/null
case $? in
  0) ;;
  3) fault 1 "Gate A found a malformed branch rule for $repo@$base_ref: a required-check integration ID is not an integer within jq's safe range" ;;
  4) fault 1 "Gate W: the workflows rules of $base_ref carry a rule it cannot read: a workflow ruleset or repository ID is not an integer within jq's safe range. Required workflows for $repo#$pr cannot be established. $(gate_w_recovery '["unreadable rule"]')" ;;
  *) fault 1 "could not validate exact numeric branch-rule IDs for $repo@$base_ref" ;;
esac
required="$scratch/required.json"
jq -c '
  def check:
    type == "object" and (.context | type == "string")
    and (.integration_id | . == null or (type == "number" and floor == .));
  def rule:
    type == "object" and (.type | type == "string" and length > 0)
    and (if .type == "required_status_checks" then
      (.parameters | type == "object")
      and (.parameters.required_status_checks | type == "array" and all(.[]; check))
    else true end);
  if all(.[]; rule) then
    [ .[] | select(.type == "required_status_checks") | .parameters.required_status_checks[]?
      | { context, integration_id } ] | unique
  else error("malformed branch rule") end
' <<<"$rules_json" >"$required" \
  || fault 1 "Gate A found a malformed branch rule for $repo@$base_ref and cannot establish the required-check set"

# The branch and ruleset endpoints use the same workflow-entry schema. Validate
# fields used in the gate, keeping the complete entry for comparison across reads.
required_workflow_shape='
  def integer: type == "number" and floor == .;
  def optional_string: . == null or type == "string";
  def workflow_entry:
    type == "object" and (.path | type == "string" and length > 0)
    and (.repository_id | integer)
    and (.ref | optional_string) and (.sha | optional_string);
  def workflow_parameters:
    (.parameters | type == "object")
    and (.parameters.workflows | type == "array" and all(.[]; workflow_entry));
'
required_workflows="$scratch/required-workflows.json"
# Compute the validated ruleset ID once for the URL and inventory key, since
# jq can preserve decimal or exponent spellings when emitting a raw number.
jq -ce "$required_workflow_shape"'
  [ .[] | select(.type == "workflows") ]
  | if all(.[]; (.ruleset_id | integer and . >= 1) and workflow_parameters)
    then [ .[] | (.ruleset_id | floor) as $ruleset
      | .parameters.workflows[] | { ruleset_id: $ruleset, path: .path, entry: . } ]
    else false end
' <<<"$rules_json" >"$required_workflows" \
  || fault 1 "Gate W: the workflows rules of $base_ref carry a rule it cannot read, so the required workflows of $repo#$pr cannot be established. $(gate_w_recovery '["unreadable rule"]')"
empty_workflow_list="$(jq -r 'any(.[]; .type == "workflows" and (.parameters.workflows | length == 0))' <<<"$rules_json")" \
  || fault 1 "failed to check for empty workflows lists for $repo@$base_ref"
[ "$empty_workflow_list" != true ] \
  || fault 3 "Gate W: the workflows rules of $base_ref carry an empty workflows list, so the required workflows of $repo#$pr cannot be established. $(gate_w_recovery '["unreadable rule"]')"

required_count="$(jq 'length' <"$required")" \
  || fault 1 "failed to count the required contexts of $repo@$base_ref"
# A zero required set has more than one cause, and they have OPPOSITE remedies. On a merge
# gate a wrong attribution is a wrong remedy: the ungoverned-ref sentence tells an operator
# to add a ruleset, which is the wrong move when the ref already has one -- or when the ref
# itself is what is missing. So the two shapes are named separately (#1437). Both still fail
# closed with exit 3; the taxonomy ADR 0184 fixed is deliberately not touched here.
if [ "$required_count" -eq 0 ]; then
  rule_count="$(jq 'length' <<<"$rules_json")" \
    || fault 1 "failed to count the rules returned for $repo@$base_ref"
  if [ "$rule_count" -gt 0 ]; then
    rule_types="$(jq -r 'map(.type) | unique | join(", ")' <<<"$rules_json")" \
      || rule_types="unreadable"
    fault 3 "$repo@$base_ref declares no required status checks, so a green rollup proves nothing about it; this assertion cannot gate an ungoverned ref. Its ruleset WAS read and does govern the ref -- $rule_count rule(s) of type: $rule_types -- so the remedy is to add a required_status_checks rule to the ruleset that already exists, not to create a ruleset."
  fi
  fault 3 "$repo@$base_ref returned an EMPTY rule list, so Gate A has nothing to evaluate. An empty list does NOT by itself establish an ungoverned ref, so do not act on it by adding a ruleset before confirming which cause it is. A ruleset the token cannot SEE is not one of the causes: this endpoint returns organization-sourced rules in full even to a wholly unauthenticated caller, and a caller that cannot read the repository is refused 401/403/404 rather than handed an empty list -- that refusal is already fatal above. The two causes that do produce this shape are indistinguishable from the response alone: (1) the ref exists and no ruleset targets it -- remedy: add a ruleset carrying a required_status_checks rule; (2) nothing matches the path requested, repos/$repo/rules/branches/$base_ref_path, because the ref was deleted, renamed, or encoded wrongly -- this endpoint answers 200 with an empty list for a nonexistent branch exactly as it does for an ungoverned one -- remedy: fix the ref, do NOT add a ruleset. Check that the ref exists under that exact path before choosing."
fi

# A required context is matched by EXACT name — the form branch protection
# itself uses — and, when the ruleset binds it to an app, by that app's id.
# An earlier draft also matched a synthesized "<workflowName> / <name>", which
# let any workflow satisfy a required context by naming a job after it.
gate_a="$(jq -rn --argjson pass "$PASSING" --slurpfile required "$required" \
  --slurpfile checks "$gated_checks" --slurpfile superseded "$superseded_names" --slurpfile runs "$runs" \
  --arg admission "$MERGE_ADMISSION_CONTEXT" --argjson admission_app "$MERGE_ADMISSION_APP_ID" '
  $required[0] as $required | $checks[0] as $checks
  | $superseded[0] as $superseded | $runs[0] as $runs
  | [ $required[]
    # ADR 0260: this assertion computes merge-admission, so it is not one of its inputs,
    # but only where the ruleset binds that context to the producer App.
    | select((.context == $admission and .integration_id == $admission_app) | not)
    | . as $req
    | ([ $checks[] | select(.name == $req.context) ]) as $named
    | if ($named | length) == 0 then "absent: \($req.context)"
      else
        ( if $req.integration_id == null then $named
          else [ $named[] | select(.app_id == $req.integration_id) ] end ) as $owned
        | if ($owned | length) == 0 then
            "wrong producer: \($req.context) (ruleset binds app \($req.integration_id); head has \($named | map(.app_id | tostring) | join(",")))"
          elif ($owned | any(.status != "COMPLETED")) then "pending: \($req.context)"
          elif ($owned | any(.conclusion as $c | ($pass | index($c)) == null)) then
            "not passing: \($req.context) (\($owned | map(.conclusion) | join(",")))"
          # A set-aside cancellation was backed by nothing in its superseder when that
          # run omitted the check (ADR 0226), so the context needs a SUCCESS of its own.
          elif any($superseded[]; . == $req.context) and ($owned | any(.conclusion == "SUCCESS") | not) then
            "not passing: \($req.context) (\($owned | map(.conclusion) | join(",")); a superseded cancellation needs a SUCCESS)"
          # ADR 0229 (#1755). SKIPPED and NEUTRAL stay passing conclusions, but neither
          # is evidence that the work of the context ran on this head: a draft-time run skips
          # the heavy jobs (ADR 0223), and until the ready-time run creates its jobs that
          # skip is the only report the context has. So a required context needs a SUCCESS.
          elif ($owned | any(.conclusion == "SUCCESS") | not) then
            "not passing: \($req.context) (\($owned | map(.conclusion) | join(",")); a required context needs a SUCCESS report, and a skip is not evidence its work ran)"
          else empty end
      end
  ]
  # ADR 0229 (#1755). A run that has not finished may not have created its jobs yet,
  # so it is pending whatever the check inventory says; which contexts it will report
  # is unknowable until it does, so every unfinished run on the head counts.
  #
  # A run can stay unfinished for days (a queued run with no runner, or one a
  # concurrency group holds behind such a run on an OLDER head), so the refusal names
  # the run, links it, and states its age. Those fields are display only: they are not
  # validated, never select anything, and an unreadable one is left out.
  + ( [ $runs[] | select(.status != "completed")
        | ( try ((now - (.created_at | fromdateiso8601)) | floor | if . < 0 then 0 else . end)
            catch null ) as $age
        | [ (.name | strings),
            ( if $age == null then empty
              else "created \(.created_at) (\(
                if $age >= 86400 then "\($age / 86400 | floor)d \($age % 86400 / 3600 | floor)h"
                elif $age >= 3600 then "\($age / 3600 | floor)h \($age % 3600 / 60 | floor)m"
                else "\($age / 60 | floor)m" end) ago)" end ),
            (.html_url | strings) ] as $detail
        | "pending: workflow run \(.id) (\(.status | ascii_upcase))"
          + (if ($detail | length) > 0 then " " + ($detail | join(", ")) else "" end) ]
      | if length > 0
        then . + [ "a workflow run on the head has not finished: cancel the stuck run, or wait for it; never widen the admission gate" ]
        else . end )
  | join("; ")
')" \
  || fault 1 "failed to evaluate required contexts for $repo#$pr"

[ -z "$gate_a" ] \
  || fault 3 "Gate A: $repo#$pr head $head_sha does not satisfy every required context of $base_ref — $gate_a"

# A ruleset may declare a required context without binding it to an app. Gate A
# then has nothing to check provenance against and matches on display name
# alone, which is the ADR 0024 class it otherwise closes. That degradation is
# real and must be visible rather than silent; it is a warning and not a fault
# because refusing every unbound context would refuse rulesets that are
# currently correct, including this organization's own hub.
unbound="$(jq -rn --slurpfile required "$required" '
  $required[0] as $required
  | [ $required[] | select(.integration_id == null) | .context ] | join(", ")')" \
  || fault 1 "failed to evaluate unbound required contexts for $repo#$pr"
[ -z "$unbound" ] \
  || annotate warning "Gate A matched these required contexts on display name alone, because $base_ref binds them to no app: $unbound"

# ---------------------------------------------------------------- Gate W ----
# ADR 0255 (#1905). A ruleset `workflows` rule blocks the merge unless its required
# workflow succeeded on the head, and nothing above reads it: Gate A reads only
# `required_status_checks`, and the ADR 0226 family set-aside dismisses exactly the run
# such a rule needs. Gate W is a fail-closed precondition, never authorization evidence.
# A run reports its path but not the repository its workflow came from, so two required
# workflows at one path could each be satisfied by the other's run.
duplicate_paths="$(jq -r '[ group_by(.path)[] | select(length > 1) | "\(length) required workflows at \(.[0].path)" ] | join(", ")' \
  <"$required_workflows")" \
  || fault 1 "failed to check the workflows rules of $repo@$base_ref for shared paths"
[ -z "$duplicate_paths" ] \
  || fault 3 "Gate W: the workflows rules of $base_ref name $duplicate_paths, and a run binds to its rule only by path, so no run on $repo#$pr head $head_sha can be attributed to one of them; this is ambiguous, not missing evidence, and Gate W refuses rather than guess. $(gate_w_recovery '["duplicate paths"]')"

# No provider field binds a run to the rule's pinned SHA, so a run created before the
# ruleset last changed is stale (owner timing rule, ADR 0255). Each ruleset's change
# time is read from the repository endpoint, which needs no grant beyond repository read.
ruleset_ids="$scratch/ruleset-ids.txt"
jq -r '[ .[].ruleset_id ] | unique | .[]' <"$required_workflows" >"$ruleset_ids" \
  || fault 1 "failed to list the rulesets carrying workflows rules for $repo@$base_ref"
rulesets="$scratch/rulesets.json"
printf '{}\n' >"$rulesets" \
  || fault 1 "failed to record the empty ruleset inventory for $repo@$base_ref"
while IFS= read -r ruleset_id; do
  ruleset_raw="$scratch/ruleset-$ruleset_id.json"
  gh api "repos/$repo/rulesets/$ruleset_id" </dev/null >"$ruleset_raw" \
    || permission_fault "Gate W failed to read ruleset $ruleset_id of $repo, which dates its workflows rule" "Metadata" "contents"
  check_rule_ids "$ruleset_raw" "$ruleset_id" 2>/dev/null \
    || fault 1 "the response for ruleset $ruleset_id of $repo is not that ruleset or carries malformed ruleset details: could not validate exact numeric rule IDs, so it cannot date the workflows rule"
  jq -cs --slurpfile acc "$rulesets" --arg id "$ruleset_id" "$required_workflow_shape"'
    def rule:
      type == "object" and (.type | type == "string" and length > 0)
      and (if .type == "workflows" then workflow_parameters else true end);
    def detail:
      type == "object" and .id == ($id | tonumber)
      and (if has("updated_at") then (.updated_at | type == "string") else true end)
      and (if has("rules") then (.rules | type == "array" and all(.[]; rule)) else true end);
    if length == 1 and (.[0] | detail) then
      .[0] | $acc[0] + { ($id): { updated_at: .updated_at,
                           workflows: [ .rules[]? | select(.type == "workflows")
                                        | .parameters.workflows[] ] } }
    else error("malformed ruleset details or incorrect ruleset ID") end' \
    <"$ruleset_raw" >"$rulesets.next" \
    || fault 1 "the response for ruleset $ruleset_id of $repo is not that ruleset or carries malformed ruleset details, so it cannot date the workflows rule"
  mv "$rulesets.next" "$rulesets" \
    || fault 1 "failed to record ruleset $ruleset_id of $repo"
done <"$ruleset_ids"

gate_w="$(jq -cn --slurpfile required "$required_workflows" --slurpfile runs "$runs" --slurpfile rulesets "$rulesets" \
  --argjson families "$CONCURRENCY_FAMILIES" --arg repo "$repo" \
  --arg pr_head_ref "$pr_head_ref" --arg pr_head_repo "$pr_head_repo" "$FAMILY_JQ_DEFS"'
  $required[0] as $required | $runs[0] as $runs | $rulesets[0] as $rulesets
  # An ISO 8601 instant, with optional fractional seconds and a Z or +-HH:MM offset, as
  # epoch seconds; null when absent or unreadable. The rulesets endpoint reports both
  # `16:39:01.138Z` and `11:39:01.138-05:00` for the same instant.
  | def instant:
      if type != "string" then null
      else (capture("^(?<base>[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(?<frac>[.][0-9]+)?(?<zone>Z|[+-][0-9]{2}:[0-9]{2})$") // null)
        | if . == null then null
          else ((.base + "Z") | try fromdateiso8601 catch null) as $seconds
          | if $seconds == null then null
            else $seconds + ((.frac // ".0") | "0" + . | tonumber)
              - (if .zone == "Z" then 0
                 else (if .zone[0:1] == "-" then -1 else 1 end)
                      * ((.zone[1:3] | tonumber) * 3600 + (.zone[4:6] | tonumber) * 60) end) end end end;
  [ $required[]
      | . as $rule
      | $rulesets["\($rule.ruleset_id)"].updated_at as $changed_at
      | ($changed_at | instant) as $changed
      # Runs at the path that GitHub records as SOME required workflow. A repository-local
      # caller shares the path, never the required-workflow URL.
      | [ $runs[] | select(.path == $rule.path and (.workflow_url | type) == "string"
                           and (.workflow_url | test("/actions/required_workflows/[0-9]+$"))) ] as $at_path
      # Provider fields only (ADR 0255): a required-workflow URL naming the workflow id of the run
      # itself, which a repository cannot forge, the event, and the head branch
      # and repository of this pull request. The run name is never read: a caller
      # chooses it.
      | [ $at_path[]
          | .workflow_id as $id
          | select((.event == "pull_request" or .event == "pull_request_target")
                   and (.workflow_url | type) == "string"
                   and (.workflow_url | endswith("/actions/required_workflows/\($id)"))
                   and bound_to_pr) ] as $bound
      | [ $bound[] | select((.created_at | instant) > $changed) ] as $fresh
      | ($fresh | max_by(.run_number)) as $newest
      | if (any($rulesets["\($rule.ruleset_id)"].workflows[]?; . == $rule.entry) | not) then
          "changed: ruleset \($rule.ruleset_id) no longer reports the required workflow \($rule.path)@\($rule.entry.sha // $rule.entry.ref // "an unpinned ref") that the branch rules returned, so its change time does not date that rule"
        elif $changed == null then
          "undated: ruleset \($rule.ruleset_id) reports no readable change time, so a run of \($rule.path) cannot be shown to postdate the current rule"
        elif ($at_path | length) == 0 then
          "absent: no run of required workflow \($rule.path) (ruleset \($rule.ruleset_id)) is recorded on this head; a repository-local run at that path is not one"
        elif ($bound | length) == 0 then
          "unbound: run \($at_path | map(.id | tostring) | join(", ")) at \($rule.path) is not bound to ruleset \($rule.ruleset_id)'"'"'s required workflow for this pull request: none is a run from pull_request or pull_request_target that GitHub names by a required-workflow URL for its own workflow id, on this pull request'"'"'s head branch and repository"
        elif any($bound[]; (.created_at | instant) == null) then
          ([ $bound[] | select((.created_at | instant) == null) | .id | tostring ] | join(", ")) as $undated
          | "undated: run \($undated) of required workflow \($rule.path) reports no readable creation time, so it cannot be ordered against the change of ruleset \($rule.ruleset_id)"
        elif ($fresh | length) == 0 then
          "stale: every run of required workflow \($rule.path) (ruleset \($rule.ruleset_id)) on this head was created at or before the ruleset last changed at \($changed_at), so none is evidence under the current rule"
        # Only fresh runs can vouch, so only they can be ambiguous: a required-workflow
        # id seen only before the ruleset changed is no candidate for this rule.
        elif ($fresh | map(.workflow_id) | unique | length) > 1 then
          ($fresh | map(.workflow_id) | unique) as $ids
          | "ambiguous: runs of \($ids | length) required workflows (\($ids | map(tostring) | join(", "))) at \($rule.path) bind to ruleset \($rule.ruleset_id), and no field the rule carries tells which one it requires"
        elif $newest.status == "completed" and $newest.conclusion == "success" then empty
        elif $newest.conclusion == "cancelled" then
          "cancelled: required run \($newest.id) of \($rule.path) (ruleset \($rule.ruleset_id)) was cancelled and no later run of the same required workflow on this head succeeded"
        else "not successful: required run \($newest.id) of \($rule.path) (ruleset \($rule.ruleset_id)) is \($newest.status)/\($newest.conclusion)" end ]')" \
  || fault 1 "failed to evaluate the required workflows of $repo#$pr"

if [ "$gate_w" != "[]" ]; then
  # Stating the refusal never changes its exit: every fallback below still faults 3.
  gate_w_reasons="$(jq -r 'join("; ")' <<<"$gate_w")" || gate_w_reasons="$gate_w"
  gate_w_labels="$(jq -c 'map((capture("^(?<reason>[^:]+): ") // { reason: "unlabeled" }).reason)' <<<"$gate_w")" \
    || gate_w_labels='["unlabeled"]'
  gate_w_recovery="$(gate_w_recovery "$gate_w_labels")"
  fault 3 "Gate W: $repo#$pr head $head_sha does not carry a successful run of every required workflow of $base_ref — $gate_w_reasons. GitHub's workflows rule blocks this merge whatever Gates A and C say. A required run cannot be re-run (gh run rerun answers 404) and must never be bypassed, and this gate is never widened. $gate_w_recovery"
fi

# ---------------------------------------------------------------- Gate B ----
# A check entry proves a check REPORTED; it does not prove the check did work.
# ADR 0178's `deferred-ci` runs only on a defer, so its having RUN at all — any
# conclusion other than SKIPPED, including one this gate would otherwise call
# passing — is direct evidence the head was never exercised.
deferred_checks="$(jq -rn --arg pat "$DEFERRED_JOB_PATTERN" --slurpfile checks "$checks" '
  $checks[0] as $checks
  | [ $checks[]
    | select(.name | test($pat; "i"))
    | select(.conclusion != "SKIPPED")
    | "\(.name)=\(if .status != "COMPLETED" then .status else .conclusion end)"
  ] | unique | join(", ")
')" \
  || fault 1 "failed to evaluate deferral checks for $repo#$pr"

[ -z "$deferred_checks" ] \
  || fault 4 "Gate B: $repo#$pr head $head_sha was DEFERRED, not verified — $deferred_checks. No test, lint, type check, or repository-local contract guard ran on this head (ADR 0178, Verjson/verjson-cli#251). Wait for the release-age gate to clear and Renovate to rebase, or force a real run with workflow_dispatch. Do not merge, and do not relax this gate to make the head look green."

# ADR 0156's annotation still covers consumers of the `ci-eligibility` composite
# action, which build their own jobs and never emit a `deferred-ci` check.
check_run_ids="$(jq -rn --slurpfile checks "$checks" \
  '$checks[0] as $checks | [ $checks[] | select(.kind == "check_run" and .conclusion != "") | .id ] | unique | .[]')" \
  || fault 1 "failed to enumerate check runs for $repo@$head_sha"

# The annotations endpoint states no total_count, so its walk cannot be reconciled, and
# an empty walk would read as "no deferral annotation". So a success must at least be
# what the endpoint sends: one or more pages, each a JSON array (#1786). An empty or
# blank body, an object, a null, or a string page is a fault, never "none"; `[]` is the
# genuine none. `-e` exits 0 only on a literal `true`, so a jq error fails closed too.
annotations="$scratch/annotations.json"
deferred_annotations=""
while IFS= read -r id; do
  [ -n "$id" ] || continue
  gh api --paginate "repos/$repo/check-runs/$id/annotations?per_page=100" </dev/null >"$annotations" \
    || permission_fault "failed to fetch annotations for check-run $id on $repo" "Checks" "checks"
  jq -se 'length > 0 and all(.[]; type == "array")' >/dev/null <"$annotations" \
    || fault 1 "the annotations response for check-run $id on $repo is empty or not a JSON array on every page, so it is no evidence that the check carries no deferral annotation; it cannot be reasoned over"
  titles="$(jq -s -r --arg pat "$DEFERRED_ANNOTATION_PATTERN" '
      [.[][]? | select(.title != null and (.title | test($pat))) | .title] | join(", ")
    ' <"$annotations")" \
    || permission_fault "failed to fetch annotations for check-run $id on $repo" "Checks" "checks"
  [ -n "$titles" ] && deferred_annotations="${deferred_annotations:+$deferred_annotations; }check-run $id: $titles"
done <<<"$check_run_ids"

[ -z "$deferred_annotations" ] \
  || fault 4 "Gate B: $repo#$pr head $head_sha carries a deferral annotation, so a check reported without executing its work — $deferred_annotations (ADR 0156)"

# ---------------------------------------------------------------- Gate C ----
gate_c="$(jq -rn --argjson pass "$PASSING" --slurpfile checks "$gated_checks" '
  $checks[0] as $checks
  | [ $checks[]
    | select(.conclusion as $c | (.status != "COMPLETED") or (($pass | index($c)) == null))
    | "\(.name)=\(if .status != "COMPLETED" then .status else .conclusion end)"
  ] | unique | join(", ")
')" \
  || fault 1 "failed to evaluate non-required checks for $repo#$pr"

[ -z "$gate_c" ] \
  || fault 5 "Gate C: $repo#$pr head $head_sha has pending or non-passing checks outside the required set — $gate_c"

# ---------------------------------------------------------------- Gate R ----
# ADR 0257 (#2031). A promotion-enabled repository is one whose base ref carries the
# organization's required authorization arm: a `workflows` rule naming
# verJSON/.github's gate-rearm.yml. Reading the effective rule, not a property, keeps
# this true under either arm selector (ADR 0206) and false where ADR 0252 excludes a
# paused repository. There, an autonomous merge needs the ADR 0202 independent-review
# receipt for this exact head, checked by the same verifier the terminal merge runs.
# Types are checked, never truthiness: an entry at the arm's path whose repository is
# unreadable would otherwise read as "not promotion-enabled", the direction that skips
# the receipt.
promotion_enabled="$(jq -r --argjson id "$ARM_WORKFLOW_REPOSITORY_ID" --arg path "$ARM_WORKFLOW_PATH" '
  [ .[]? | select(type == "object" and .type == "workflows") | .parameters.workflows[]?
    | select(type == "object" and .path == $path) ]
  | if all(.[]; (.repository_id | type) == "number") then any(.[]; .repository_id == $id)
    else error("unclassifiable arm entry") end' <<<"$rules_json")" \
  || fault 1 "Gate R cannot establish whether $repo@$base_ref is promotion-enabled: a workflows rule names $ARM_WORKFLOW_PATH without a numeric repository_id"
if [ "$promotion_enabled" = true ]; then
  receipt_verifier="$(dirname "${BASH_SOURCE[0]}")/ci-gate/independent-review-receipt.sh"
  [ -r "$receipt_verifier" ] \
    || fault 1 "Gate R cannot evaluate $repo#$pr: its receipt verifier $receipt_verifier is missing; run the assertion from a canonical verJSON/.github checkout"
  # Only the verifier's documented results are trusted: 0 passes, 1 refuses the receipt
  # (exit 6), and 3 means evaluation failed, so the receipt is unanswered, an evaluation
  # fault like every other API failure here. Any other status, a usage error or a
  # signal, is an evaluation fault too, never a refusal and never a pass.
  receipt_status=0
  # Open the capture before running the verifier so its status cannot be a shell
  # redirection failure. Write through that descriptor without reopening the path.
  { exec {receipt_output_fd}>"$scratch/receipt.out"; } 2>/dev/null \
    || fault 1 "Gate R cannot evaluate $repo#$pr head $head_sha: could not open the receipt verifier's output"
  bash "$receipt_verifier" "$repo" "$pr" "$head_sha" "$scratch/receipt.tsv" </dev/null >&"$receipt_output_fd" 2>&1 \
    || receipt_status=$?
  exec {receipt_output_fd}>&- \
    || fault 1 "Gate R cannot evaluate $repo#$pr head $head_sha: could not close the receipt verifier's output"
  receipt_reason="$(sed -n 's/^::error:://p' "$scratch/receipt.out" | tail -n 1)"
  case "$receipt_status" in
    0)
      # Re-emit the verifier's notices, such as the archive-only lane's (ADR 0309).
      while IFS= read -r receipt_notice; do
        annotate notice "${receipt_notice#::notice::}"
      done < <(grep '^::notice::' "$scratch/receipt.out" || true)
      ;;
    1) fault 6 "Gate R: $repo#$pr head $head_sha has no valid ADR 0202 independent-review receipt — $receipt_reason" ;;
    3) fault 1 "Gate R cannot evaluate $repo#$pr head $head_sha: $receipt_reason" ;;
    *) fault 1 "Gate R cannot evaluate $repo#$pr head $head_sha: its receipt verifier exited with unexpected status $receipt_status" ;;
  esac
  # A pass is believed only with the result it promises. This script runs without -e,
  # so an unread or malformed result must fault here rather than reach `echo true`.
  IFS=$'\t' read -r receipt_id receipt_reviewer <"$scratch/receipt.tsv" \
    || fault 1 "Gate R cannot evaluate $repo#$pr head $head_sha: could not read the verifier's result"
  [[ "$receipt_id" =~ ^[123456789][0123456789]*$ ]] && [ -n "$receipt_reviewer" ] \
    || fault 1 "Gate R cannot evaluate $repo#$pr head $head_sha: the verifier's result is malformed"
  # ADR 0257's time-boxed exception: until #1964 issues separate identities, agents
  # author and review through one account. Such a receipt still counts, but is named so
  # it is never presented as plain independent review. Visibility only: it gates
  # nothing, and its absence does not prove distinct identity, because pushers and
  # committers of the head range are not compared until the #1964 switch-on.
  pr_author="$(jq -r '.author.login? // "" | strings' <<<"$pr_json")" || pr_author=""
  [ -z "$pr_author" ] || [ "$receipt_reviewer" != "$pr_author" ] \
    || annotate notice "Gate R: receipt $receipt_id on $repo#$pr head $head_sha is a shared-identity-review: its reviewer $receipt_reviewer is the pull request's author, accepted only as ADR 0257's time-boxed exception until #1964 issues distinct identities, not as independent review"
fi

echo true
