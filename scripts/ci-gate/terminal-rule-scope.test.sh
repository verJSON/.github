#!/usr/bin/env bash
# Exercises scripts/ci-gate/terminal-rule-scope.sh against a stubbed `gh` (arb-dg2520-r1).
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0
pass() { printf 'ok   - %s\n' "$1"; }
fail() { printf 'FAIL - %s\n' "$1"; fails=$((fails + 1)); }
mkdir -p "$tmp/bin"
cat >"$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$CALLS"
[ "${FAIL_RULES:-0}" -eq 0 ] || { echo "gh: Server Error (HTTP 502)" >&2; exit 1; }
printf '%s\n' "$RULES"
GH
chmod +x "$tmp/bin/gh"
export PATH="$tmp/bin:$PATH" CALLS="$tmp/calls"
run() { : >"$CALLS"; OUT="$(bash "$here/terminal-rule-scope.sh" verJSON/example "${BRANCH:-main}" 2>&1)"; RC=$?; }
expect() { if [ "$RC" -eq "$2" ] && grep -qF -- "$3" <<<"$OUT"; then pass "$1"; else fail "$1 (rc=$RC): $OUT"; fi; }

export RULES='[{"type":"workflows"},{"type":"required_status_checks"},{"type":"deletion"},{"type":"non_fast_forward"}]'
run; expect "modelled and push-only rule kinds are admitted" 0 ""
for body in '[]' '' 'null' 'false' '{"message":"x"}'; do
  export RULES="$body"
  run; expect "an empty or malformed rules response ($body) is unanswered" 3 "are empty or malformed"
done
for kind in pull_request merge_queue required_signatures required_deployments code_scanning commit_message_pattern update; do
  export RULES="[{\"type\":\"required_status_checks\"},{\"type\":\"$kind\"}]"
  run; expect "a $kind rule refuses the bypassing merge" 1 "rule kinds the merge admission assertion does not evaluate ($kind)"
done
export RULES='[{"type":"required_status_checks","parameters":{"strict_required_status_checks_policy":true}}]'
run; expect "a strict required-status-checks rule refuses the bypassing merge" 1 "(required_status_checks (strict))"
export RULES='[{"type":"required_status_checks","parameters":{"strict_required_status_checks_policy":false}}]'
run; expect "a non-strict required-status-checks rule is admitted" 0 ""
export RULES='[{"type":"required_status_checks","parameters":{"strict_required_status_checks_policy":"yes"}}]'
run; expect "a non-boolean strict policy is unanswered" 3 "malformed"
export RULES='[{"type":7}]'
run; expect "a non-string rule kind refuses" 1 "(malformed)"
export RULES='[]' FAIL_RULES=1
run; expect "an unreadable rules response is unanswered" 3 "could not read the effective rules"
unset FAIL_RULES
BRANCH='release/a b'; run; expect "a malformed branch is refused before any read" 2 "default branch is malformed"
BRANCH='release/1.x'; run
grep -qF 'rules/branches/release%2F1.x?per_page=100' "$CALLS" && pass "the branch is one encoded path segment" || fail "branch path was not encoded: $(cat "$CALLS")"

[ "$fails" -eq 0 ] || { echo "$fails failure(s)"; exit 1; }
echo "all terminal-rule-scope checks passed"
