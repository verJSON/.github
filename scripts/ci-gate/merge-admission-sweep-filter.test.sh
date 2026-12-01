#!/usr/bin/env bash
# Exercises scripts/ci-gate/merge-admission-sweep-filter.sh, which drops from a scheduled
# sweep's plan each head whose evaluation still answers for it (ADR 0260, 2026-11-30
# amendment, #2323), against a stubbed `gh` and a stubbed fingerprint.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0
pass() { printf 'ok   - %s\n' "$1"; }
fail() { printf 'FAIL - %s\n' "$1"; fails=$((fails + 1)); }

REPO=Verjson/example
SHA_A=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
SHA_B=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
AI_REVIEW_APP_ID=4528902
FP_A=$(printf 'a%.0s' {1..64})
FP_B=$(printf 'b%.0s' {1..64})
# 2026-11-30T12:00:00Z
NOW=1796040000
# One hour before NOW.
STARTED=2026-11-30T11:00:00Z

mkdir -p "$tmp/bin" "$tmp/tree/scripts/ci-gate"
cp "$here/merge-admission-sweep-filter.sh" "$tmp/tree/scripts/ci-gate/merge-admission-sweep-filter.sh"
filter="$tmp/tree/scripts/ci-gate/merge-admission-sweep-filter.sh"

# The stub fingerprint prints the digest FP_<head>, or fails when that is unset.
cat >"$tmp/tree/scripts/ci-gate/merge-admission-fingerprint.sh" <<'FINGERPRINT'
#!/usr/bin/env bash
printf 'fingerprint %s\n' "$*" >>"$CALLS"
var="FP_$2"
[ -n "${!var:-}" ] || { echo "::warning::stub: no fingerprint for $2" >&2; exit 1; }
printf '%s\n' "${!var}"
FINGERPRINT

# The stub answers the merge-admission check listing of a head from CHECKS_<head>. It answers
# only a listing that asks for GitHub's latest check runs by name, the filter the completeness
# reconciliation is defined against, rather than one that relies on the API's default.
cat >"$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
set -uo pipefail
printf 'gh %s\n' "$*" >>"$CALLS"
case "$*" in
  *"repos/"*"/commits/"*"/check-runs?check_name=merge-admission&filter=latest&per_page=100"*)
    path="${*: -1}"; head="${path##*/commits/}"; head="${head%%/*}"
    [ "${FAIL_CHECKS:-}" != "$head" ] || { echo "gh: Server Error (HTTP 502)" >&2; exit 1; }
    var="CHECKS_$head"
    printf '%s\n' "${!var:-{\"total_count\":0,\"check_runs\":[]\}}"
    # A page walk that fails after printing its first page, as `gh --paginate` does.
    [ "${TRUNCATE_CHECKS:-}" != "$head" ] || { echo "gh: Server Error (HTTP 502)" >&2; exit 1; } ;;
  *) echo "gh: unstubbed call: $*" >&2; exit 1 ;;
esac
GH
chmod +x "$tmp/bin/gh"
export PATH="$tmp/bin:$PATH" CALLS="$tmp/calls"

record() { # fingerprint verdict
  printf 'Done. <!-- merge-admission-evaluation:v1 fingerprint:%s verdict:%s -->' "$1" "$2"
}
check() { # id head status conclusion summary [app] [started, or none for null]
  jq -cn --argjson id "$1" --arg head "$2" --arg status "$3" --arg conclusion "$4" --arg summary "$5" \
    --argjson app "${6:-$AI_REVIEW_APP_ID}" --arg started "${7:-$STARTED}" '
    {id: $id, name: "merge-admission", head_sha: $head, status: $status,
     conclusion: (if $conclusion == "" then null else $conclusion end),
     started_at: (if $started == "none" then null else $started end), app: {id: $app}, output: {title: "merge-admission", summary: $summary}}'
}
listing() { # check...
  jq -cn --args '[$ARGS.positional[] | fromjson] | {total_count: length, check_runs: .}' "$@"
}
# Two planned heads, each last admitted on the inputs it still has.
reset_env() {
  : >"$CALLS"
  unset FAIL_CHECKS TRUNCATE_CHECKS
  export MERGE_ADMISSION_NOW="$NOW"
  export "FP_$SHA_A=$FP_A" "FP_$SHA_B=$FP_B"
  export "CHECKS_$SHA_A=$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" admitted)")")"
  export "CHECKS_$SHA_B=$(listing "$(check 502 "$SHA_B" completed success "$(record "$FP_B" admitted)")")"
  PLAN="[{\"head_sha\":\"$SHA_A\",\"prs\":[7]},{\"head_sha\":\"$SHA_B\",\"prs\":[8,9]}]"
}
run() {
  OUT="$(bash "$filter" "$REPO" <<<"$PLAN" 2>"$tmp/err")"
  RC=$?
  ERR="$(cat "$tmp/err")"
}

# --- a head whose evaluation still answers for it is not evaluated again --------------------------
# (a) its inputs digest to the fingerprint recorded on (b) its current bound-App check, whose
# state matches the recorded verdict, and (c) nothing expires before the next sweep.
reset_env
export "CHECKS_$SHA_B=$(listing "$(check 502 "$SHA_B" completed success "$(record "$FP_A" admitted)")")"
run
if [ "$RC" -eq 0 ] && [ "$OUT" = "[{\"head_sha\":\"$SHA_B\",\"prs\":[8,9]}]" ] \
  && grep -qxF "merge-admission sweep skipped head $SHA_A: its inputs are unchanged since check run 501 (admitted)" <<<"$ERR"; then
  pass "an admitted head with unchanged inputs and a current check is dropped from the sweep"
else
  fail "an admitted head with unchanged inputs and a current check is dropped from the sweep (rc=$RC, output: $OUT, stderr: $ERR)"
fi

# A refusal left in progress answers for its inputs too: asking again would refuse again.
reset_env
export "CHECKS_$SHA_A=$(listing "$(check 501 "$SHA_A" in_progress '' "$(record "$FP_A" refused)")")"
export "FP_$SHA_B="
run
if [ "$RC" -eq 0 ] && [ "$OUT" = "[{\"head_sha\":\"$SHA_B\",\"prs\":[8,9]}]" ] \
  && grep -qxF "merge-admission sweep skipped head $SHA_A: its inputs are unchanged since check run 501 (refused)" <<<"$ERR"; then
  pass "a refused head with unchanged inputs, still in progress, is dropped from the sweep"
else
  fail "a refused head with unchanged inputs, still in progress, is dropped from the sweep (rc=$RC, output: $OUT, stderr: $ERR)"
fi

# --- anything else is evaluated as today ------------------------------------------------------------
# Each row sets head A's merge-admission listing; A must stay in the plan. A changed input,
# a missing or superseded record, or a check whose state does not match its record is no
# evidence that the last evaluation still answers.
kept_a() { [ "$RC" -eq 0 ] && jq -e --arg a "$SHA_A" 'any(.[]; .head_sha == $a)' <<<"$OUT" >/dev/null 2>&1; }
dropped_a() { [ "$RC" -eq 0 ] && jq -e --arg a "$SHA_A" 'type == "array" and all(.[]; .head_sha != $a)' <<<"$OUT" >/dev/null 2>&1; }
while IFS='~' read -r label listing_json; do
  reset_env
  export "CHECKS_$SHA_A=$listing_json"
  run
  if kept_a; then
    pass "$label: the head is evaluated"
  else
    fail "$label: the head is evaluated (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done <<ROWS
a changed input~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_B" admitted)")")
no merge-admission check~$(listing)
a newer check without a record~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" admitted)")" "$(check 503 "$SHA_A" in_progress '' 'Evaluating.')")
a newer check on a later page~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" admitted)")" | jq -c '.total_count = 2') $(listing "$(check 503 "$SHA_A" in_progress '' 'Evaluating.')" | jq -c '.total_count = 2')
a newer check the listing counts but omits~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" admitted)")" | jq -c '.total_count = 2')
an admitted record on a check still in progress~$(listing "$(check 501 "$SHA_A" in_progress '' "$(record "$FP_A" admitted)")")
a refused record on a completed check~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" refused)")")
a refused record on a check GitHub concluded stale~$(listing "$(check 501 "$SHA_A" completed stale "$(record "$FP_A" refused)")")
an admitted record on a cancelled check~$(listing "$(check 501 "$SHA_A" completed cancelled "$(record "$FP_A" admitted)")")
an admitted record on a failed check~$(listing "$(check 501 "$SHA_A" completed failure "$(record "$FP_A" admitted)")")
a record only on another App's same-named check~$(listing "$(check 504 "$SHA_A" completed success "$(record "$FP_A" admitted)" 15368)")
another App's newer same-named check~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" admitted)")" "$(check 505 "$SHA_A" completed success '' 15368)")
two records on one check~$(listing "$(check 501 "$SHA_A" completed success "$(record "$FP_A" admitted) $(record "$FP_A" admitted)")")
a record of another head~$(listing "$(check 501 "$SHA_B" completed success "$(record "$FP_A" admitted)")")
a record of an unknown version~$(listing "$(check 501 "$SHA_A" completed success "Done. <!-- merge-admission-evaluation:v2 fingerprint:$FP_A verdict:admitted -->")")
ROWS

# --- (c) nothing expires before the next sweep --------------------------------------------------
# An evaluation answers for at most six hours from its check's start, and the next sweep is
# counted as late as 45 minutes away (three missed 15-minute schedules), so a record whose
# six hours end by then is evaluated now. Each row is <label>~<started_at>~<kept: yes|no>.
iso() { date -u -d "@$1" +%Y-%m-%dT%H:%M:%SZ; }
while IFS='~' read -r label started expect; do
  reset_env
  export "CHECKS_$SHA_A=$(listing "$(check 501 "$SHA_A" in_progress '' "$(record "$FP_A" refused)" "$AI_REVIEW_APP_ID" "$started")")"
  run
  if { [ "$expect" = yes ] && kept_a; } \
    || { [ "$expect" = no ] && dropped_a; }; then
    pass "$label"
  else
    fail "$label (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done <<ROWS
an evaluation that expires before the next sweep is evaluated again~$(iso $((NOW - 5 * 3600 - 20 * 60)))~yes
an evaluation that expires exactly at the next sweep is evaluated again~$(iso $((NOW - 5 * 3600 - 15 * 60)))~yes
an evaluation that outlives the next sweep by one second is not~$(iso $((NOW - 5 * 3600 - 15 * 60 + 1)))~no
an evaluation without a start time is evaluated again~none~yes
an evaluation with an unreadable start time is evaluated again~yesterday~yes
ROWS

# --- unreadable state is evaluated, never skipped -------------------------------------------------
reset_env
export FAIL_CHECKS="$SHA_A"
run
if kept_a; then
  pass "an unreadable merge-admission listing: the head is evaluated"
else
  fail "an unreadable merge-admission listing: the head is evaluated (rc=$RC, output: $OUT, stderr: $ERR)"
fi
# A page walk that fails after its first page could hide the newest check on a later one, so
# the record read before the failure is no evidence either.
reset_env
export TRUNCATE_CHECKS="$SHA_A"
run
if kept_a; then
  pass "a merge-admission listing whose page walk fails after a page: the head is evaluated"
else
  fail "a merge-admission listing whose page walk fails after a page: the head is evaluated (rc=$RC, output: $OUT, stderr: $ERR)"
fi
for listing_json in 'not json' '{"total_count":1}' '[]'; do
  reset_env
  export "CHECKS_$SHA_A=$listing_json"
  run
  if kept_a; then
    pass "a malformed merge-admission listing ($listing_json): the head is evaluated"
  else
    fail "a malformed merge-admission listing ($listing_json): the head is evaluated (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done
reset_env
export "FP_$SHA_A="
run
if kept_a; then
  pass "inputs that cannot be fingerprinted: the head is evaluated"
else
  fail "inputs that cannot be fingerprinted: the head is evaluated (rc=$RC, output: $OUT, stderr: $ERR)"
fi

# The fingerprint answers for every pull request at the head, as the evaluation did.
reset_env
run
if grep -qxF "fingerprint $REPO $SHA_B 8 9" "$CALLS"; then
  pass "the head is fingerprinted with every pull request the plan found at it"
else
  fail "the head is fingerprinted with every pull request the plan found at it (calls: $(cat "$CALLS"))"
fi

# A record that could not be skipped anyway spends no fingerprint, which costs ten reads.
reset_env
export "CHECKS_$SHA_A=$(listing)"
run
if kept_a && ! grep -q "^fingerprint $REPO $SHA_A " "$CALLS"; then
  pass "a head without a usable record is not fingerprinted"
else
  fail "a head without a usable record is not fingerprinted (rc=$RC, output: $OUT, calls: $(cat "$CALLS"))"
fi

# --- the plan only shrinks ----------------------------------------------------------------------
# The kept heads are the planned ones, unchanged and in order; nothing is added.
SHA_C=cccccccccccccccccccccccccccccccccccccccc
reset_env
export "FP_$SHA_C=$FP_A" "CHECKS_$SHA_C=$(listing)"
PLAN="[{\"head_sha\":\"$SHA_C\",\"prs\":[3]},{\"head_sha\":\"$SHA_B\",\"prs\":[8,9]},{\"head_sha\":\"$SHA_A\",\"prs\":[7]}]"
export "CHECKS_$SHA_A=$(listing)"
run
if [ "$RC" -eq 0 ] && [ "$OUT" = "[{\"head_sha\":\"$SHA_C\",\"prs\":[3]},{\"head_sha\":\"$SHA_A\",\"prs\":[7]}]" ]; then
  pass "the kept heads are the planned entries, unchanged and in plan order"
else
  fail "the kept heads are the planned entries, unchanged and in plan order (rc=$RC, output: $OUT, stderr: $ERR)"
fi

# --- a sweep that skips every head says so ------------------------------------------------------
# The outage monitor counts a sweep that verified every planned head unchanged as a live
# producer run, so only that outcome carries the marker: never a sweep that evaluates any
# head, and never an empty plan, which verified nothing.
HEARTBEAT='::notice::merge-admission sweep verified every planned head unchanged since its evaluation'
reset_env
run
if [ "$RC" -eq 0 ] && [ "$OUT" = "[]" ] && grep -qxF "$HEARTBEAT" <<<"$ERR"; then
  pass "a sweep that skips every planned head emits the verified-unchanged marker"
else
  fail "a sweep that skips every planned head emits the verified-unchanged marker (rc=$RC, output: $OUT, stderr: $ERR)"
fi
# GitHub keeps at most ten notice annotations per step, so a notice per skipped head would
# bury the marker on any repository with ten or more open heads.
reset_env
PLAN='['
for i in $(seq 10 21); do
  sha="$(printf '%040x' "$i")"
  export "FP_$sha=$FP_A" "CHECKS_$sha=$(listing "$(check "$((600 + i))" "$sha" completed success "$(record "$FP_A" admitted)")")"
  PLAN+="{\"head_sha\":\"$sha\",\"prs\":[$i]},"
done
PLAN="${PLAN%,}]"
run
if [ "$RC" -eq 0 ] && [ "$OUT" = "[]" ] && [ "$(grep -c '^::notice::' <<<"$ERR")" -eq 1 ] && grep -qxF "$HEARTBEAT" <<<"$ERR"; then
  pass "a sweep that skips twelve heads emits the marker as its only notice"
else
  fail "a sweep that skips twelve heads emits the marker as its only notice (rc=$RC, output: $OUT, notices: $(grep -c '^::notice::' <<<"$ERR"))"
fi
for case_name in 'one head evaluated' 'an empty plan'; do
  reset_env
  case "$case_name" in
    'one head evaluated') export "FP_$SHA_A=$FP_B" ;;
    'an empty plan') PLAN='[]' ;;
  esac
  run
  if [ "$RC" -eq 0 ] && ! grep -qF "$HEARTBEAT" <<<"$ERR"; then
    pass "$case_name emits no verified-unchanged marker"
  else
    fail "$case_name emits no verified-unchanged marker (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done

# --- input the filter cannot trust fails, so the workflow evaluates the whole plan --------------
for bad in 'not json' '{}' "[{\"head_sha\":\"${SHA_A^^}\",\"prs\":[7]}]" "[{\"head_sha\":\"$SHA_A\",\"prs\":[]}]" \
  "[{\"head_sha\":\"$SHA_A\",\"prs\":[\"7; rm\"]}]"; do
  reset_env
  PLAN="$bad"
  run
  if [ "$RC" -ne 0 ] && [ -z "$OUT" ]; then
    pass "a malformed plan ($bad) fails with no output"
  else
    fail "a malformed plan ($bad) fails with no output (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done
# An empty plan on stdin is no plan: the planner always prints at least `[]`.
reset_env
OUT="$(bash "$filter" "$REPO" </dev/null 2>"$tmp/err")"
RC=$?
if [ "$RC" -ne 0 ] && [ -z "$OUT" ]; then
  pass "an empty plan input fails with no output"
else
  fail "an empty plan input fails with no output (rc=$RC, output: $OUT, stderr: $(cat "$tmp/err"))"
fi
reset_env
export MERGE_ADMISSION_NOW=soon
run
if [ "$RC" -ne 0 ] && [ -z "$OUT" ]; then
  pass "an unreadable clock fails with no output"
else
  fail "an unreadable clock fails with no output (rc=$RC, output: $OUT, stderr: $ERR)"
fi

if [ "$fails" -ne 0 ]; then
  printf '%s merge-admission sweep filter case(s) failed\n' "$fails" >&2
  exit 1
fi
echo "merge-admission sweep filter: all cases passed"
