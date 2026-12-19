#!/usr/bin/env bash
# Exercises scripts/ci-gate/merge-admission-fingerprint.sh, the digest of every input the
# merge-admission evaluation reads for one head (ADR 0260, 2026-11-30 amendment, #2323),
# against a stubbed `gh` that serves one fixture file per REST path.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0
pass() { printf 'ok   - %s\n' "$1"; }
fail() { printf 'FAIL - %s\n' "$1"; fails=$((fails + 1)); }

REPO=Verjson/example
HEAD_SHA=4f00000000000000000000000000000000000042
PR=42
AI_REVIEW_APP_ID=4528902

# The fingerprint covers the evaluation code it sits beside, so the scratch tree carries
# every file of that contract.
mkdir -p "$tmp/bin" "$tmp/tree/scripts/ci-gate" "$tmp/tree/.github/workflows" "$tmp/fix"
cp "$here/merge-admission-fingerprint.sh" "$tmp/tree/scripts/ci-gate/merge-admission-fingerprint.sh"
for file in scripts/assert-mergeable-head.sh scripts/ci-gate/independent-review-receipt.sh \
  scripts/ci-gate/arb-consensus-citation.sh scripts/ci-gate/merge-admission.sh \
  scripts/ci-gate/merge-admission-plan.sh .github/workflows/merge-admission.yml; do
  printf '# stand-in for %s\n' "$file" >"$tmp/tree/$file"
done
fingerprint="$tmp/tree/scripts/ci-gate/merge-admission-fingerprint.sh"

# The stub answers each GET from the fixture named for its path; FAIL_PATH names a path
# whose read fails.
cat >"$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
set -uo pipefail
path="${*: -1}"
printf '%s\n' "$path" >>"$CALLS"
[ -z "${FAIL_PATH:-}" ] || [[ "$path" != *"$FAIL_PATH"* ]] || { echo "gh: Server Error (HTTP 502)" >&2; exit 1; }
key="$(printf '%s' "$path" | tr '/?&=' '____')"
[ -f "$FIX/$key" ] || { echo "gh: unstubbed call: $*" >&2; exit 1; }
[ "$(cat "$FIX/$key")" != __404__ ] || { echo "gh: Not Found (HTTP 404)" >&2; exit 1; }
cat "$FIX/$key"
GH
chmod +x "$tmp/bin/gh"
export PATH="$tmp/bin:$PATH" CALLS="$tmp/calls" FIX="$tmp/fix"

fixture() { # path json
  printf '%s\n' "$2" >"$FIX/$(printf '%s' "$1" | tr '/?&=' '____')"
}
# A readable head: one pull request with one review by a user, one Actions check, one
# commit status, one workflow run, and a base ref whose rules name one workflows ruleset.
seed() {
  rm -f "$FIX"/*
  : >"$CALLS"
  unset FAIL_PATH
  fixture "repos/$REPO/pulls/$PR" "{\"number\":$PR,\"state\":\"open\",\"draft\":false,\"updated_at\":\"2026-11-30T10:00:00Z\",\"head\":{\"sha\":\"$HEAD_SHA\",\"ref\":\"feat/x\",\"repo\":{\"full_name\":\"$REPO\"}},\"base\":{\"ref\":\"main\",\"sha\":\"b000000000000000000000000000000000000001\"},\"user\":{\"login\":\"alice\"}}"
  fixture "repos/$REPO/pulls/$PR/reviews?per_page=100" "[{\"id\":5001,\"state\":\"COMMENTED\",\"commit_id\":\"$HEAD_SHA\",\"body\":\"receipt\",\"user\":{\"login\":\"bob\",\"type\":\"User\"}}]"
  fixture "repos/$REPO/pulls/$PR/files?per_page=100" "[{\"filename\":\"docs/a.md\",\"status\":\"added\",\"contents_url\":\"https://api.github.com/repos/$REPO/contents/docs/a.md?ref=$HEAD_SHA\"}]"
  fixture "repos/$REPO/collaborators/bob/permission" '{"permission":"admin","role_name":"admin"}'
  fixture "repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100" "{\"total_count\":1,\"check_runs\":[{\"id\":9001,\"name\":\"actions-ci\",\"status\":\"completed\",\"conclusion\":\"success\",\"head_sha\":\"$HEAD_SHA\",\"app\":{\"id\":15368},\"output\":{\"annotations_count\":0},\"pull_requests\":[{\"number\":$PR,\"base\":{\"sha\":\"b000000000000000000000000000000000000001\"}}]}]}"
  fixture "repos/$REPO/commits/$HEAD_SHA/status?per_page=100" "{\"state\":\"success\",\"total_count\":1,\"statuses\":[{\"id\":7001,\"context\":\"legacy\",\"state\":\"success\"}],\"repository\":{\"full_name\":\"$REPO\",\"pushed_at\":\"2026-11-30T10:00:00Z\"}}"
  fixture "repos/$REPO/actions/runs?head_sha=$HEAD_SHA&per_page=100" "{\"total_count\":1,\"workflow_runs\":[{\"id\":8001,\"name\":\"actions-ci\",\"status\":\"completed\",\"conclusion\":\"success\",\"run_attempt\":1,\"head_repository\":{\"full_name\":\"$REPO\",\"pushed_at\":\"2026-11-30T10:00:00Z\"},\"repository\":{\"full_name\":\"$REPO\"},\"pull_requests\":[{\"number\":$PR,\"base\":{\"sha\":\"b000000000000000000000000000000000000001\"}}]}]}"
  fixture "repos/$REPO/rules/branches/main" '[{"type":"required_status_checks","ruleset_id":11,"parameters":{"required_status_checks":[{"context":"actions-ci","integration_id":15368}]}},{"type":"workflows","ruleset_id":20722935,"parameters":{"workflows":[{"path":".github/workflows/gate-rearm.yml","repository_id":1}]}}]'
  fixture "repos/$REPO/rulesets/20722935" '{"id":20722935,"updated_at":"2026-11-01T00:00:00Z"}'
}
run() {
  OUT="$(bash "$fingerprint" "$@" 2>"$tmp/err")"
  RC=$?
  ERR="$(cat "$tmp/err")"
}

# --- a readable head has one stable digest ------------------------------------------------------
seed
run "$REPO" "$HEAD_SHA" "$PR"
first="$OUT" first_rc="$RC"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$first_rc" -eq 0 ] && [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" = "$first" ]; then
  pass "unchanged admission inputs print the same 64-hex digest"
else
  fail "unchanged admission inputs print the same 64-hex digest (rc=$first_rc/$RC, output: $first / $OUT, stderr: $ERR)"
fi

# --- every input the evaluation reads is part of the digest --------------------------------------
# A change no event reports (a non-Actions check, a permission, a ruleset) is seen only by
# the sweep, so a digest that missed one would let the sweep skip a head whose verdict
# changed. Each row is <label>~<fixture path>~<jq edit of that fixture>.
mutate() { # path jq-filter
  local file
  file="$FIX/$(printf '%s' "$1" | tr '/?&=' '____')"
  # An edit that cannot be applied is a broken fixture, never a passing row.
  if ! jq -c "$2" "$file" >"$file.new"; then
    echo "unbuildable fixture: $1 <- $2" >&2
    exit 3
  fi
  mv "$file.new" "$file"
}
seed
run "$REPO" "$HEAD_SHA" "$PR"
baseline="$OUT"
while IFS='~' read -r label path edit; do
  seed
  mutate "$path" "$edit"
  run "$REPO" "$HEAD_SHA" "$PR"
  if [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$baseline" ]; then
    pass "a changed $label changes the digest"
  else
    fail "a changed $label changes the digest (rc=$RC, output: $OUT, baseline: $baseline, stderr: $ERR)"
  fi
done <<ROWS
check-run conclusion~repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100~.check_runs[0].conclusion = "failure"
check run from an App other than GitHub Actions~repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100~.total_count = 2 | .check_runs += [{"id":9002,"name":"external","status":"in_progress","conclusion":null,"app":{"id":99}}]
merge-admission check from another App~repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100~.total_count = 2 | .check_runs += [{"id":9003,"name":"merge-admission","status":"completed","conclusion":"success","app":{"id":15368}}]
differently named check from the merge-admission App~repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100~.total_count = 2 | .check_runs += [{"id":9004,"name":"ai-review","status":"completed","conclusion":"success","app":{"id":$AI_REVIEW_APP_ID}}]
check-run annotation count~repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100~.check_runs[0].output.annotations_count = 1
commit status~repos/$REPO/commits/$HEAD_SHA/status?per_page=100~.statuses[0].state = "failure"
workflow-run attempt~repos/$REPO/actions/runs?head_sha=$HEAD_SHA&per_page=100~.workflow_runs[0].run_attempt = 2
workflow-run head repository~repos/$REPO/actions/runs?head_sha=$HEAD_SHA&per_page=100~.workflow_runs[0].head_repository.full_name = "fork/example"
review state~repos/$REPO/pulls/$PR/reviews?per_page=100~.[0].state = "DISMISSED"
review body~repos/$REPO/pulls/$PR/reviews?per_page=100~.[0].body = "edited"
reviewer permission~repos/$REPO/collaborators/bob/permission~.role_name = "write"
base-ref rule~repos/$REPO/rules/branches/main~.[0].parameters.required_status_checks += [{"context":"lint","integration_id":15368}]
workflows-ruleset version~repos/$REPO/rulesets/20722935~.updated_at = "2026-11-30T00:00:00Z"
pull-request head repository~repos/$REPO/pulls/$PR~.head.repo.full_name = "fork/example"
pull-request head ref~repos/$REPO/pulls/$PR~.head.ref = "feat/y"
pull-request author~repos/$REPO/pulls/$PR~.user.login = "mallory"
pull-request draft flag~repos/$REPO/pulls/$PR~.draft = true
pull-request file list~repos/$REPO/pulls/$PR/files?per_page=100~.[0].status = "removed"
ROWS
# The develop rules exist so a base change reads a readable ref rather than failing.
seed
mutate "repos/$REPO/pulls/$PR" '.base.ref = "develop"'
fixture "repos/$REPO/rules/branches/develop" "$(cat "$FIX/$(printf '%s' "repos/$REPO/rules/branches/main" | tr '/?&=' '____')")"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [ "$OUT" != "$baseline" ]; then
  pass "a base ref with the same rules still changes the digest"
else
  fail "a base ref with the same rules still changes the digest (rc=$RC, output: $OUT, stderr: $ERR)"
fi

# The set of pull requests at the head is an input: the check run stands for each of them.
seed
mutate "repos/$REPO/pulls/$PR" '.'
fixture "repos/$REPO/pulls/43" "$(jq -c '.number = 43' "$FIX/$(printf '%s' "repos/$REPO/pulls/$PR" | tr '/?&=' '____')")"
fixture "repos/$REPO/pulls/43/reviews?per_page=100" '[]'
fixture "repos/$REPO/pulls/43/files?per_page=100" '[]'
run "$REPO" "$HEAD_SHA" "$PR" 43
if [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$baseline" ]; then
  pass "another pull request at the head changes the digest"
else
  fail "another pull request at the head changes the digest (rc=$RC, output: $OUT, stderr: $ERR)"
fi

# Gate R reads every review page, so a review the walk reaches only on a later page counts.
seed
fixture "repos/$REPO/pulls/$PR/reviews?per_page=100" "$(cat "$FIX/$(printf '%s' "repos/$REPO/pulls/$PR/reviews?per_page=100" | tr '/?&=' '____')")
[{\"id\":5002,\"state\":\"APPROVED\",\"commit_id\":\"$HEAD_SHA\",\"body\":\"page two\",\"user\":{\"login\":\"bob\",\"type\":\"User\"}}]"
run "$REPO" "$HEAD_SHA" "$PR"
two_pages="$OUT" two_pages_rc="$RC"
mutate "repos/$REPO/pulls/$PR/reviews?per_page=100" 'if .[0].id == 5002 then .[0].state = "DISMISSED" else . end'
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$two_pages_rc" -eq 0 ] && [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$two_pages" ]; then
  pass "a changed review on a later page changes the digest"
else
  fail "a changed review on a later page changes the digest (rc=$two_pages_rc/$RC, output: $two_pages / $OUT, stderr: $ERR)"
fi

# Each workflows ruleset is read once, however many rules name it; an id that is a prefix of
# one already read is another ruleset, and its version counts.
seed
mutate "repos/$REPO/rules/branches/main" '. += [{"type":"workflows","ruleset_id":2072293,"parameters":{"workflows":[]}}]'
fixture "repos/$REPO/rulesets/2072293" '{"id":2072293,"updated_at":"2026-11-01T00:00:00Z"}'
run "$REPO" "$HEAD_SHA" "$PR"
prefixed="$OUT" prefixed_rc="$RC"
mutate "repos/$REPO/rulesets/2072293" '.updated_at = "2026-11-30T00:00:00Z"'
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$prefixed_rc" -eq 0 ] && [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$prefixed" ]; then
  pass "a changed workflows ruleset whose id prefixes another changes the digest"
else
  fail "a changed workflows ruleset whose id prefixes another changes the digest (rc=$prefixed_rc/$RC, output: $prefixed / $OUT, stderr: $ERR)"
fi

# The evaluation code is an input too: a stricter assertion must re-evaluate every head.
seed
printf '# a stricter gate\n' >>"$tmp/tree/scripts/assert-mergeable-head.sh"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$baseline" ]; then
  pass "a changed evaluation contract changes the digest"
else
  fail "a changed evaluation contract changes the digest (rc=$RC, output: $OUT, stderr: $ERR)"
fi
printf '# stand-in for %s\n' scripts/assert-mergeable-head.sh >"$tmp/tree/scripts/assert-mergeable-head.sh"

# --- what is not an input leaves the digest alone ------------------------------------------------
# Every evaluation posts a new bound-App merge-admission check, so a digest that read it
# would never match the one recorded on it and the sweep would never skip anything.
seed
mutate "repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100" ".total_count = 2 | .check_runs += [{\"id\":9100,\"name\":\"merge-admission\",\"status\":\"in_progress\",\"conclusion\":null,\"app\":{\"id\":$AI_REVIEW_APP_ID},\"output\":{\"summary\":\"x\"}}]"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [ "$OUT" = "$baseline" ]; then
  pass "the producer's own merge-admission check is not an input"
else
  fail "the producer's own merge-admission check is not an input (rc=$RC, output: $OUT, baseline: $baseline, stderr: $ERR)"
fi

# The digest sets aside exactly the bound-App merge-admission checks the assertion sets aside,
# read from the assertion's own normalization and exclusion programs: a check the digest drops
# but the assertion still reads (a failed one, say) would let the sweep skip a head whose
# verdict changed. Each row is one REST check run's <status>~<conclusion> (empty for null).
assertion="$here/../assert-mergeable-head.sh"
normalize="$(awk '/^check_runs="\$scratch\/check-runs.json"$/{f=1; next} f' "$assertion" \
  | sed -n "1,/kind: \"check_run\" } \]'/p" | sed -e "1s/^jq -s '//" -e "\$s/' <.*//")"
set_aside="$(awk '/^admitted_checks=/{f=1; next} f' "$assertion" \
  | sed -n "1,/| not) \]'/p" | sed -e '1d' -e "\$s/' \\\\\$//")"
assertion_keeps() { # status conclusion -> prints true or false
  jq -cn --arg s "$1" --arg c "$2" --argjson app "$AI_REVIEW_APP_ID" \
    '{check_runs: [{id: 9200, name: "merge-admission", head_sha: "x", app: {id: $app},
       status: (if $s == "" then null else $s end), conclusion: (if $c == "" then null else $c end)}]}' \
    | jq -s "$normalize" \
    | jq -c --arg context merge-admission --argjson app "$AI_REVIEW_APP_ID" "$set_aside" \
    | jq -e 'if type == "array" then length == 1 else error("not an inventory") end'
}
# A program that could not be read out of the assertion is a broken test, never a pass.
if [ -z "$normalize" ] || [ -z "$set_aside" ] || [ "$(assertion_keeps completed failure)" != true ] \
  || [ "$(assertion_keeps completed success)" != false ]; then
  echo "unbuildable: the assertion's merge-admission exclusion could not be read from $assertion" >&2
  exit 3
fi
diverged=""
while IFS='~' read -r status conclusion; do
  seed
  mutate "repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100" \
    ".total_count = 2 | .check_runs += [{\"id\":9200,\"name\":\"merge-admission\",\"head_sha\":\"$HEAD_SHA\",\"app\":{\"id\":$AI_REVIEW_APP_ID},\"status\":(\"$status\" | if . == \"\" then null else . end),\"conclusion\":(\"$conclusion\" | if . == \"\" then null else . end)}]"
  run "$REPO" "$HEAD_SHA" "$PR"
  [ "$RC" -eq 0 ] || { diverged+=" $status/$conclusion(rc=$RC)"; continue; }
  fingerprint_keeps=false
  [ "$OUT" = "$baseline" ] || fingerprint_keeps=true
  [ "$fingerprint_keeps" = "$(assertion_keeps "$status" "$conclusion")" ] || diverged+=" $status/$conclusion(digest keeps: $fingerprint_keeps)"
done <<ROWS
queued~
in_progress~
waiting~
requested~
pending~
completed~success
completed~stale
completed~failure
completed~neutral
completed~cancelled
completed~skipped
completed~timed_out
completed~action_required
completed~
~success
~failure
ROWS
if [ -z "$diverged" ]; then
  pass "the digest sets aside exactly the bound-App merge-admission checks the assertion sets aside"
else
  fail "the digest sets aside exactly the bound-App merge-admission checks the assertion sets aside (diverged:$diverged)"
fi

# Each push to the base moves the base SHA GitHub embeds in check runs, workflow runs, and
# the pull request, and repository records carry push times. The assertion reads none of
# them; reading them would re-evaluate every head on every base push.
seed
for path in "repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100" "repos/$REPO/actions/runs?head_sha=$HEAD_SHA&per_page=100"; do
  mutate "$path" '(.. | objects | select(has("base")) | .base.sha) = "b000000000000000000000000000000000000002"'
done
mutate "repos/$REPO/pulls/$PR" '.base.sha = "b000000000000000000000000000000000000002" | .updated_at = "2026-11-30T11:00:00Z"'
mutate "repos/$REPO/actions/runs?head_sha=$HEAD_SHA&per_page=100" '.workflow_runs[0].head_repository.pushed_at = "2026-11-30T11:00:00Z"'
mutate "repos/$REPO/commits/$HEAD_SHA/status?per_page=100" '.repository.pushed_at = "2026-11-30T11:00:00Z"'
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [ "$OUT" = "$baseline" ]; then
  pass "a base push, which moves only fields the assertion does not read, leaves the digest unchanged"
else
  fail "a base push, which moves only fields the assertion does not read, leaves the digest unchanged (rc=$RC, output: $OUT, baseline: $baseline, stderr: $ERR)"
fi

# --- an unreadable input is never an unchanged one -------------------------------------------------
# A digest of partial data could equal a recorded one while the unread part changed, so any
# failed read exits 1 and prints no digest.
for path in "repos/$REPO/pulls/$PR" "repos/$REPO/pulls/$PR/reviews" "repos/$REPO/pulls/$PR/files" "repos/$REPO/collaborators/bob/permission" \
  "repos/$REPO/commits/$HEAD_SHA/check-runs" "repos/$REPO/commits/$HEAD_SHA/status" "repos/$REPO/actions/runs" \
  "repos/$REPO/rules/branches/main" "repos/$REPO/rulesets/20722935"; do
  seed
  export FAIL_PATH="$path"
  run "$REPO" "$HEAD_SHA" "$PR"
  if [ "$RC" -eq 1 ] && [ -z "$OUT" ] && grep -qF "::warning::merge-admission could not fingerprint $REPO head $HEAD_SHA:" <<<"$ERR"; then
    pass "an unreadable $path prints no digest and exits 1"
  else
    fail "an unreadable $path prints no digest and exits 1 (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done

# A page walk that collected fewer records than GitHub counted is a truncated read.
for path in "repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100" "repos/$REPO/commits/$HEAD_SHA/status?per_page=100" \
  "repos/$REPO/actions/runs?head_sha=$HEAD_SHA&per_page=100"; do
  seed
  mutate "$path" '.total_count = 2'
  run "$REPO" "$HEAD_SHA" "$PR"
  if [ "$RC" -eq 1 ] && [ -z "$OUT" ] && grep -qF "is truncated" <<<"$ERR"; then
    pass "a listing of $path shorter than its total_count prints no digest"
  else
    fail "a listing of $path shorter than its total_count prints no digest (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done

# A record of the wrong shape is no record: a check-run listing without its array, a
# permission without a role, a ruleset without its version.
while IFS='~' read -r label path edit; do
  seed
  mutate "$path" "$edit"
  run "$REPO" "$HEAD_SHA" "$PR"
  if [ "$RC" -eq 1 ] && [ -z "$OUT" ]; then
    pass "a malformed $label prints no digest"
  else
    fail "a malformed $label prints no digest (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done <<ROWS
check-run listing~repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100~{total_count: 1}
reviewer permission~repos/$REPO/collaborators/bob/permission~{}
workflows ruleset~repos/$REPO/rulesets/20722935~del(.updated_at)
pull request~repos/$REPO/pulls/$PR~{message: "Not Found"}
ROWS

# A reviewer login is placed in an API path, so one that is not a login is refused unread.
seed
mutate "repos/$REPO/pulls/$PR/reviews?per_page=100" '.[0].user.login = "../../orgs/Verjson"'
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 1 ] && [ -z "$OUT" ] && grep -qF "a reviewer login is malformed" <<<"$ERR" && ! grep -q 'collaborators/' "$CALLS"; then
  pass "a malformed reviewer login prints no digest and is never read"
else
  fail "a malformed reviewer login prints no digest and is never read (rc=$RC, output: $OUT, calls: $(cat "$CALLS"), stderr: $ERR)"
fi

# An empty answer is no record. jq 1.6, which some runners carry, exits 0 on empty input
# even with -e, so a record that silently drops out would shrink the digest instead.
for path in "repos/$REPO/pulls/$PR" "repos/$REPO/collaborators/bob/permission" "repos/$REPO/rulesets/20722935" \
  "repos/$REPO/pulls/$PR/files?per_page=100" "repos/$REPO/pulls/$PR/reviews?per_page=100" "repos/$REPO/rules/branches/main"; do
  seed
  : >"$FIX/$(printf '%s' "$path" | tr '/?&=' '____')"
  run "$REPO" "$HEAD_SHA" "$PR"
  if [ "$RC" -eq 1 ] && [ -z "$OUT" ]; then
    pass "an empty answer for $path prints no digest"
  else
    fail "an empty answer for $path prints no digest (rc=$RC, output: $OUT, stderr: $ERR)"
  fi
done

# The evaluation code that is part of the digest must be there to be read.
seed
rm "$tmp/tree/scripts/ci-gate/arb-consensus-citation.sh"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 1 ] && [ -z "$OUT" ] && grep -qF "arb-consensus-citation.sh is not readable" <<<"$ERR"; then
  pass "a missing evaluation contract file prints no digest"
else
  fail "a missing evaluation contract file prints no digest (rc=$RC, output: $OUT, stderr: $ERR)"
fi
printf '# stand-in for %s\n' scripts/ci-gate/arb-consensus-citation.sh >"$tmp/tree/scripts/ci-gate/arb-consensus-citation.sh"

# --- a large inventory is read whole --------------------------------------------------------------
# Live heads carry check-run summaries far beyond one argument's 128 KiB limit; the digest
# must be of that inventory, never of an empty document after a failed hand-off.
EMPTY_DIGEST=e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
seed
mutate "repos/$REPO/commits/$HEAD_SHA/check-runs?per_page=100" ".check_runs[0].output.summary = (\"x\" * 300000)"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$EMPTY_DIGEST" ] && [ "$OUT" != "$baseline" ]; then
  pass "a check-run inventory larger than one argument is fingerprinted whole"
else
  fail "a check-run inventory larger than one argument is fingerprinted whole (rc=$RC, output: $OUT, stderr: ${ERR:0:300})"
fi

# --- the cited record's blob at main is an input (ADR 0514) ----------------------------------------
# A record corrected, removed or newly landed on main changes Gate R's answer without an event
# to the pull request, so it must change the digest; a missing record is a recorded absence.
cite_seed() {
  seed
  citation="<!-- arb-consensus:v1 run:arb-x slate:$(printf 'a%.0s' {1..64}) archive:verJSON/.github@$(printf 'c%.0s' {1..40}):docs/decisions/0600-x-arb/arb-record.md -->"
  fixture "repos/$REPO/pulls/$PR/reviews?per_page=100" "$(jq -nc --arg b "$citation" --arg h "$HEAD_SHA" '[{id:5000,state:"COMMENTED",commit_id:$h,body:$b,user:{login:"bob",type:"User"}},{id:5001,state:"COMMENTED",commit_id:$h,body:"receipt",user:{login:"bob",type:"User"}}]')"
  local blob='{"sha":"1111111111111111111111111111111111111111"}'
  [ "$#" -eq 0 ] || blob="$1"
  fixture "repos/verJSON/.github/git/ref/heads/main" '{"object":{"sha":"4444444444444444444444444444444444444444","type":"commit"}}'
  fixture "repos/verJSON/.github/contents/docs/decisions/0600-x-arb/arb-record.md?ref=4444444444444444444444444444444444444444" "$blob"
}
cite_seed; run "$REPO" "$HEAD_SHA" "$PR"; cited="$OUT" cited_rc="$RC"
cite_seed '{"sha":"2222222222222222222222222222222222222222"}'; run "$REPO" "$HEAD_SHA" "$PR"
if [ "$cited_rc" -eq 0 ] && [ "$RC" -eq 0 ] && [ "$OUT" != "$cited" ]; then
  pass "a cited record changed on main changes the digest"
else fail "a cited record changed on main changes the digest (rc=$cited_rc/$RC, stderr: $ERR)"; fi
cite_seed __404__; run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && [ "$OUT" != "$cited" ]; then
  pass "a cited record absent from main is a recorded absence that changes the digest"
else fail "a cited record absent from main is a recorded absence (rc=$RC, stderr: $ERR)"; fi
cite_seed; export FAIL_PATH="contents/docs/decisions/0600-x-arb"; run "$REPO" "$HEAD_SHA" "$PR"; unset FAIL_PATH
if [ "$RC" -eq 1 ] && [ -z "$OUT" ] && grep -qF "could not read the cited archive" <<<"$ERR"; then
  pass "an unreadable cited record leaves the head unfingerprinted"
else fail "an unreadable cited record leaves the head unfingerprinted (rc=$RC, output: $OUT, stderr: $ERR)"; fi
cite_seed
fixture "repos/$REPO/pulls/$PR/reviews?per_page=100" "$(jq -nc --arg h "$HEAD_SHA" --arg b "<!-- arb-consensus:v1 run:arb-x slate:$(printf 'a%.0s' {1..64}) archive:verJSON/.github@$(printf 'c%.0s' {1..40}):docs/decisions/0600-x/sub/arb-record.md -->" '[{id:5000,state:"COMMENTED",commit_id:$h,body:$b,user:{login:"bob",type:"User"}}]')"
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [[ "$OUT" =~ ^[0123456789abcdef]{64}$ ]] && ! grep -q 'contents/docs/decisions/0600-x/sub' "$CALLS"; then
  pass "a cited path outside the admitted shape is no input and does not disable the fingerprint"
else fail "a cited path outside the admitted shape (rc=$RC, output: $OUT, stderr: $ERR)"; fi
cite_seed
fixture "repos/$REPO/pulls/$PR/reviews?per_page=100" "$(jq -nc --arg h "$HEAD_SHA" --arg b "<!-- arb-consensus:v1 run:arb-x slate:$(printf 'a%.0s' {1..64}) archive:verJSON/.github@$(printf 'c%.0s' {1..40}):docs/decisions/0602-z-arb/arb-record.md -->" '[{id:5000,state:"COMMENTED",commit_id:$h,body:$b,user:{login:"mallory",type:"User"}},{id:5001,state:"COMMENTED",commit_id:$h,body:"receipt",user:{login:"bob",type:"User"}}]')"
fixture "repos/$REPO/collaborators/mallory/permission" '{"permission":"read","role_name":"read"}'
run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && ! grep -q 'contents/docs/decisions/0602-z-arb' "$CALLS"; then
  pass "an unprivileged citation-shaped review costs no archive read"
else fail "an unprivileged citation-shaped review costs no archive read (rc=$RC, stderr: $ERR)"; fi
cite_seed '{"sha":"1111111111111111111111111111111111111111","path":"docs/decisions/0601-y-arb/arb-record.md","type":"file"}'
run "$REPO" "$HEAD_SHA" "$PR"
cite_seed '{"sha":"1111111111111111111111111111111111111111","path":"docs/decisions/0600-x-arb/arb-record.md","type":"file"}'
served="$OUT"; run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 0 ] && [ "$OUT" != "$served" ]; then
  pass "a cited record served at another path with the same blob changes the digest"
else fail "a cited record served at another path (rc=$RC, stderr: $ERR)"; fi
cite_seed; fixture "repos/verJSON/.github/git/ref/heads/main" '{"object":{}}'; run "$REPO" "$HEAD_SHA" "$PR"
if [ "$RC" -eq 1 ] && [ -z "$OUT" ] && grep -qF "main tip is malformed" <<<"$ERR"; then
  pass "a malformed verJSON/.github main tip leaves the head unfingerprinted"
else fail "a malformed verJSON/.github main tip (rc=$RC, output: $OUT, stderr: $ERR)"; fi

# --- every read of the evaluation is accounted for -------------------------------------------------
# The sweep's skip is sound only while the digest covers everything the assertion reads, so a
# new REST read in the assertion or its verifiers fails here until it is fingerprinted or shown
# to be fixed for the head. Each row is <endpoint>~<how the digest covers it>.
declared="$(cat <<'MAP'
gh pr view~fingerprinted: repos/{}/pulls/{}
repos/{}/actions/runs~fingerprinted
repos/{}/actions/runs/{}/attempts/{}/jobs~a job list changes only with its run's record (status, attempt, updated_at), which is fingerprinted
repos/{}/check-runs/{}/annotations~annotations are appended through a check run's output, whose annotations_count is fingerprinted
repos/{}/collaborators/{}/permission~fingerprinted for every reviewing user
repos/{}/commits/{}/check-runs~fingerprinted
repos/{}/commits/{}/status~fingerprinted
repos/{}/compare/{}...{}~the cited record's blob at main is fingerprinted, so a cited archive that lands on main changes the digest
repos/{}/git/ref/heads/main~resolves the main tip the comparison and the tip read use; the cited record's blob at main is fingerprinted
repos/{}/contents/{}~read at a 40-hex ref; at the main tip, the cited record's blob at main is fingerprinted
repos/{}/git/trees/{}~read only at the exact head, which is immutable
repos/{}/pulls/{}/files~fingerprinted
repos/{}/pulls/{}/reviews~fingerprinted
repos/{}/pulls/{}/reviews/{}~one record of the fingerprinted review listing
repos/{}/rules/branches/{}~fingerprinted
repos/{}/rulesets/{}~fingerprinted (updated_at of each workflows ruleset)
MAP
)"
evaluation_code() { # the assertion and its verifiers, continuation lines joined, comments dropped
  cat "$here/../assert-mergeable-head.sh" "$here/independent-review-receipt.sh" "$here/arb-consensus-citation.sh" \
    | sed -e ':a' -e '/\\$/{N;s/\\\n[[:space:]]*/ /;ba' -e '}' | grep -vE '^[[:space:]]*#'
}
READ_RE='gh (api( +--paginate)?( +-X GET)? +"repos/[^"]*"|pr view)'
read_endpoints="$(evaluation_code \
  | grep -oE "$READ_RE" \
  | sed -E 's/^gh api( +--paginate)?( +-X GET)? +//; s/"//g; s/\?.*//; s/\$\{?[A-Za-z_][A-Za-z_0-9]*\}?/{}/g' | sort -u)"
declared_endpoints="$(cut -d'~' -f1 <<<"$declared" | sort -u)"
if [ -n "$read_endpoints" ] && [ "$read_endpoints" = "$declared_endpoints" ]; then
  pass "every REST read of the assertion and its verifiers is fingerprinted or fixed for the head"
else
  fail "every REST read of the assertion and its verifiers is fingerprinted or fixed for the head (read: $(paste -sd, <<<"$read_endpoints"); declared: $(paste -sd, <<<"$declared_endpoints"))"
fi

# A read the pattern above cannot parse (graphql, a path in a variable, another subcommand)
# must fail too, not pass unseen. The only other `gh` text is prose inside a message.
# Each call starts its own line, so a call sharing a line with a recognized read is still seen.
unrecognized="$(evaluation_code | sed -E 's/(^|[^A-Za-z0-9_./-])(gh [a-z]+)/\1\n\2/g' \
  | grep -E '^gh [a-z]+' | grep -vE "^($READ_RE)" | cut -d ' ' -f 1-4 | sort -u)"
if [ "$unrecognized" = "gh run rerun answers" ]; then
  pass "every gh call of the assertion and its verifiers is a recognized read"
else
  fail "every gh call of the assertion and its verifiers is a recognized read (unrecognized: $unrecognized)"
fi

# The assertion reads these pull-request fields; the digest records each of them.
pr_view_fields="$(evaluation_code | grep -oE 'gh pr view [^)]*--json [A-Za-z,]+' | sed -E 's/.*--json //')"
if [ "$pr_view_fields" = "headRefOid,baseRefName,headRefName,headRepository,author" ]; then
  pass "the pull-request fields the assertion reads are the ones the digest records"
else
  fail "the pull-request fields the assertion reads are the ones the digest records (read: $pr_view_fields)"
fi

# --- usage -----------------------------------------------------------------------------------------
for args in "$REPO ${HEAD_SHA^^} $PR" "$REPO $HEAD_SHA 0" "not/a/repo $HEAD_SHA $PR" "$REPO $HEAD_SHA"; do
  seed
  # shellcheck disable=SC2086 # each row is deliberately split into arguments
  run $args
  if [ "$RC" -eq 2 ] && [ ! -s "$CALLS" ] && [ -z "$OUT" ]; then
    pass "malformed arguments ($args) are a usage error before any call"
  else
    fail "malformed arguments ($args) are a usage error before any call (rc=$RC, calls: $(cat "$CALLS"), output: $OUT)"
  fi
done

if [ "$fails" -ne 0 ]; then
  printf '%s merge-admission fingerprint case(s) failed\n' "$fails" >&2
  exit 1
fi
echo "merge-admission fingerprint: all cases passed"
