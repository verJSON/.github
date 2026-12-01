#!/usr/bin/env bash
# Drops from a scheduled sweep's plan each head whose last evaluation still answers for it
# (ADR 0260, 2026-11-30 amendment, #2323). Reads the plan merge-admission-plan.sh printed
# on stdin and prints the heads that must still be evaluated, in the same form and order.
#
#   merge-admission-sweep-filter.sh <owner/repo> < plan.json
#
# GH_TOKEN reads the head's merge-admission checks and, through the fingerprint beside this
# script, every input of its evaluation.
set -uo pipefail

usage() { echo "usage: $0 <owner/repo> < plan.json" >&2; exit 2; }
[ "$#" -eq 1 ] || usage
repo="$1"
[[ "$repo" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+$ ]] || usage

# The AI review App, the only producer whose merge-admission records are read (the same
# binding as MERGE_ADMISSION_APP_ID in merge-admission.sh).
readonly MERGE_ADMISSION_APP_ID=4528902
fingerprinter="$(dirname "${BASH_SOURCE[0]}")/merge-admission-fingerprint.sh"
# (c) An evaluation answers for at most six hours from its check's start. This is the one
# time-based condition the sweep owns: no input of the assertion depends on the clock, and
# the ceiling bounds both GitHub's 14-day stale conclusion on a check left in progress and
# any input the fingerprint might yet miss. The next sweep is counted as late as three
# missed 15-minute schedules, the outage monitor's heartbeat.
readonly MAX_EVALUATION_AGE_SECONDS=21600
readonly NEXT_SWEEP_BOUND_SECONDS=2700
# The clock is injectable for tests only; a sweep reads the runner's.
now="${MERGE_ADMISSION_NOW:-$(date -u +%s)}"
[[ "$now" =~ ^[0123456789]+$ ]] || { echo "merge-admission sweep: the clock is unreadable" >&2; exit 1; }

# The plan is validated whole before anything is dropped from it; a plan this filter cannot
# trust fails, and the caller then evaluates the whole plan.
plan="$(jq -ce '
    if type == "array" and all(.[]; type == "object"
         and (.head_sha | type) == "string" and (.head_sha | test("^[0123456789abcdef]{40}$"))
         and (.prs | type) == "array" and (.prs | length) > 0
         and all(.prs[]; type == "number" and . >= 1 and floor == .))
    then . else error("malformed plan") end')" && [ -n "$plan" ] \
  || { echo "merge-admission sweep: the plan is malformed" >&2; exit 1; }
kept='[]'
while IFS= read -r entry; do
  head_sha="$(jq -r '.head_sha' <<<"$entry")"
  [[ "$head_sha" =~ ^[0123456789abcdef]{40}$ ]] || { echo "merge-admission sweep: a planned head is malformed" >&2; exit 1; }
  mapfile -t prs < <(jq -r '.prs[]' <<<"$entry")
  # (b) The record is read only from the head's current merge-admission check: the newest of
  # that name from any producer in GitHub's latest listing (filter=latest, named rather than
  # left to the API's default), which must be the bound App's, on this head, in the state
  # its record claims (admitted: completed success; refused: still in progress). A newer
  # evaluation, one still running, one GitHub concluded stale, or another producer's check
  # supersedes the record. A listing that fails part-way is unreadable, never its first page,
  # and so is one that collected fewer checks than GitHub counted: the one left out could be
  # the newest.
  current="$(gh api --paginate "repos/$repo/commits/$head_sha/check-runs?check_name=merge-admission&filter=latest&per_page=100" </dev/null \
    | jq -cs --argjson app "$MERGE_ADMISSION_APP_ID" --arg head "$head_sha" '
        if length > 0 and all(.[]; type == "object" and (.total_count | type) == "number"
                                    and (.check_runs | type) == "array")
           and ([.[].check_runs[]] | length) == (map(.total_count) | max)
        then [.[].check_runs[] | select(.name == "merge-admission")] | max_by(.id) // empty
             | select(.app.id? == $app and .head_sha == $head)
        else error("incomplete listing") end')" || current=""
  record="$(jq -r '.output.summary // ""' <<<"$current" \
    | grep -oE '<!-- merge-admission-evaluation:v1 fingerprint:[0123456789abcdef]{64} verdict:(admitted|refused) -->')"
  recorded_fingerprint="$(sed -E 's/.*fingerprint:([0123456789abcdef]{64}).*/\1/' <<<"$record")"
  verdict="$(sed -E 's/.* verdict:([a-z]+) .*/\1/' <<<"$record")"
  state="$(jq -r '"\(.status)/\(.conclusion)"' <<<"$current")"
  case "$verdict/$state" in
    admitted/completed/success | refused/in_progress/null) ;;
    *) record="" ;;
  esac
  started="$(jq -r '.started_at | strings | try fromdateiso8601 catch empty' <<<"$current" 2>/dev/null)"
  [[ "$started" =~ ^[0123456789]+$ ]] \
    && [ $((started + MAX_EVALUATION_AGE_SECONDS)) -gt $((now + NEXT_SWEEP_BOUND_SECONDS)) ] \
    || record=""
  # (a) Only a record that could be honored is worth the inputs' ten-odd reads.
  fingerprint=""
  [ -z "$record" ] || fingerprint="$(bash "$fingerprinter" "$repo" "$head_sha" "${prs[@]}" </dev/null)" || fingerprint=""
  if [ -n "$record" ] && [[ "$fingerprint" =~ ^[0123456789abcdef]{64}$ ]] && [ "$fingerprint" = "$recorded_fingerprint" ]; then
    # A plain log line: GitHub keeps ten notice annotations per step, and the marker below
    # must be one of them.
    printf 'merge-admission sweep skipped head %s: its inputs are unchanged since check run %s (%s)\n' \
      "$head_sha" "$(jq -r '.id' <<<"$current")" "$verdict" >&2
    continue
  fi
  kept="$(jq -c --argjson entry "$entry" '. + [$entry]' <<<"$kept")"
done < <(jq -c '.[]' <<<"$plan")
# The outage monitor counts this marker as a live producer run (ADR 0260, 2026-11-30
# amendment): every planned head was read and shown unchanged, so none needed evaluation.
[ "$(jq 'length' <<<"$plan")" -eq 0 ] || [ "$(jq 'length' <<<"$kept")" -ne 0 ] \
  || echo '::notice::merge-admission sweep verified every planned head unchanged since its evaluation' >&2
printf '%s\n' "$kept"
