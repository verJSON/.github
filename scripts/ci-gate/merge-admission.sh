#!/usr/bin/env bash
# One merge-admission evaluation for one pull-request head (ADR 0260, #1990, #2031).
#
#   merge-admission.sh <owner/repo> <head-sha> <pr-number>...
#
# The pull-request numbers are every open pull request at the head: a check run belongs to
# the commit, so its success stands for each of them, and each must be admitted.
#
# Environment: APP_TOKEN, an AI review App installation token with Checks write, used only
# for the merge-admission check run; GH_TOKEN, the read-only token the assertion reads
# with; DETAILS_URL, optionally, the producer run that evaluated the head.
#
# Order is the contract (ADR 0260, action 4). First, a NEW `merge-admission` check run is
# created in progress on the exact head, superseding any earlier result. Then the
# canonical assertion beside this script runs for each pull request at that head.
set -uo pipefail

usage() { echo "usage: $0 <owner/repo> <head-sha> <pr-number>..." >&2; exit 2; }
[ "$#" -ge 3 ] || usage
repo="$1"
head_sha="$2"
shift 2
prs=("$@")
[[ "$repo" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+$ ]] || usage
for pr in "${prs[@]}"; do [[ "$pr" =~ ^[123456789][0123456789]*$ ]] || usage; done
[[ "$head_sha" =~ ^[0123456789abcdef]{40}$ ]] || usage
# Named in messages as `owner/repo#7,#9`.
printf -v pr '%s,#' "${prs[@]}"
pr="${pr%,#}"

# The AI review App, the only producer whose merge-admission checks the assertion sets
# aside. It equals MERGE_ADMISSION_APP_ID in scripts/assert-mergeable-head.sh and the
# conformance policy's merge_admission_binding, and scripts/ci-gate/merge-admission.test.sh
# fails when any of the three disagree.
readonly MERGE_ADMISSION_APP_ID=4528902
assertion="$(dirname "${BASH_SOURCE[0]}")/../assert-mergeable-head.sh"
planner="$(dirname "${BASH_SOURCE[0]}")/merge-admission-plan.sh"
fingerprinter="$(dirname "${BASH_SOURCE[0]}")/merge-admission-fingerprint.sh"

# Precondition (a) of ADR 0260: a producer that cannot evaluate says why and succeeds; the
# check it may have left in progress is the only blocking signal.
skip() { printf '::warning::merge-admission for %s#%s head %s was not evaluated: %s\n' "$repo" "$pr" "$head_sha" "$1" >&2; exit 0; }

[ -n "${APP_TOKEN:-}" ] || skip "no AI review App token is available"

create_fields=(-f name=merge-admission -f head_sha="$head_sha" -f status=in_progress)
[ -z "${DETAILS_URL:-}" ] || create_fields+=(-f details_url="$DETAILS_URL")
created="$(GH_TOKEN="$APP_TOKEN" gh api -X POST "repos/$repo/check-runs" "${create_fields[@]}" </dev/null)" \
  || skip "could not create its merge-admission check run"
# An empty body is no JSON value, on which `jq -e` exits 0, so the App is read as a value
# and compared here, never left to jq's exit status.
created_app="$(jq -r 'if (.app.id? | type) == "number" then .app.id else "" end' <<<"$created" 2>/dev/null)"
[ "$created_app" = "$MERGE_ADMISSION_APP_ID" ] \
  || skip "the created check run is not the AI review App's (app $MERGE_ADMISSION_APP_ID)"
check_id="$(jq -r 'if (.id? | type) == "number" then .id else "" end' <<<"$created" 2>/dev/null)"
[[ "$check_id" =~ ^[123456789][0123456789]*$ ]] \
  || skip "the created check run carries no numeric id"

# The inputs are fingerprinted after the superseding check exists and before any assertion
# reads them (ADR 0260, 2026-11-30 amendment): a change in between is one this fingerprint
# does not describe, so the sweep re-evaluates rather than trusting this verdict.
# Read again after the verdict, and recorded only when both reads agree: an input that
# changed after the first read and is still changed at the second may be what the assertion
# saw, so the record would describe inputs the verdict was not reached on. A change made and
# reverted entirely between the two reads leaves them equal and is not detected here; the
# sweep's six-hour re-evaluation target bounds it (ADR 0260, 2026-11-30 amendment, #2325).
# A read that hangs is bounded and records nothing.
read_fingerprint() {
  local digest
  digest="$(env -u APP_TOKEN timeout 120 bash "$fingerprinter" "$repo" "$head_sha" "${prs[@]}" </dev/null)" || digest=""
  [[ "$digest" =~ ^[0123456789abcdef]{64}$ ]] || digest=""
  printf '%s' "$digest"
}
fingerprint="$(read_fingerprint)"
# The record the sweep reads back (merge-admission-sweep-filter.sh). Only this App writes
# merge-admission checks the sweep trusts, so the record needs no signature of its own.
record_fields() { # verdict summary
  [ -n "$fingerprint" ] || return 0
  [ "$(read_fingerprint)" = "$fingerprint" ] || return 0
  printf '%s\0' -f 'output[title]=merge-admission' \
    -f "output[summary]=$2 <!-- merge-admission-evaluation:v1 fingerprint:$fingerprint verdict:$1 -->"
}

# Admission is exit 0 AND the exact output `true` for EVERY pull request at the head; anything
# else leaves the check in progress, which blocks natively (ADR 0260, action 4). The
# assertion reads with GH_TOKEN alone; the App token, which can write check runs, is
# withheld from it.
for one_pr in "${prs[@]}"; do
  verdict="$(env -u APP_TOKEN bash "$assertion" "$repo" "$one_pr" "$head_sha" </dev/null)"
  assertion_status=$?
  if [ "$assertion_status" -ne 0 ] || [ "$verdict" != true ]; then
    printf '::notice::merge-admission for %s#%s head %s stays in progress: #%s was not admitted\n' "$repo" "$pr" "$head_sha" "$one_pr" >&2
    # Only a gate refusal answers for these inputs; a fault or a malformed verdict does not.
    case "$assertion_status" in 3|4|5|6) ;; *) exit 0 ;; esac
    mapfile -d '' fields < <(record_fields refused "Not admitted: the assertion refused #$one_pr (exit $assertion_status). This check stays in progress.")
    [ "${#fields[@]}" -eq 0 ] \
      || GH_TOKEN="$APP_TOKEN" gh api -X PATCH "repos/$repo/check-runs/$check_id" "${fields[@]}" </dev/null >/dev/null \
      || printf '::warning::merge-admission for %s#%s head %s was refused, but its record could not be written to check run %s\n' \
        "$repo" "$pr" "$head_sha" "$check_id" >&2
    exit 0
  fi
done
# The set is read again immediately before completion: a pull request that reached the head
# since the plan was read has had no evaluation, and an unreadable listing is no evidence.
now="$(env -u APP_TOKEN bash "$planner" "$repo" "$head_sha" </dev/null \
  | jq -r --arg head "$head_sha" '[ .[] | select(.head_sha == $head) | .prs[] ] | sort | map(tostring) | join(" ")' 2>/dev/null)"
evaluated="$(printf '%s\n' "${prs[@]}" | sort -n | paste -sd' ')"
if [ "$now" != "$evaluated" ]; then
  printf '::warning::merge-admission for %s#%s head %s stays in progress: the open pull requests at the head changed during the evaluation (evaluated: %s; now: %s)\n' \
    "$repo" "$pr" "$head_sha" "$evaluated" "${now:-none readable}" >&2
  exit 0
fi
mapfile -d '' fields < <(record_fields admitted "Admitted: every open pull request at this head passed the canonical assertion.")
GH_TOKEN="$APP_TOKEN" gh api -X PATCH "repos/$repo/check-runs/$check_id" \
  -f status=completed -f conclusion=success "${fields[@]}" </dev/null >/dev/null \
  || printf '::warning::merge-admission for %s#%s head %s was admitted, but check run %s could not be completed as success, so it stays in progress\n' \
    "$repo" "$pr" "$head_sha" "$check_id" >&2
exit 0
