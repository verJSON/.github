#!/usr/bin/env bash
# Wave 0 runs on the owner-accepted existing operator token (ADR 0258 amendment
# 2026-11-30, ARB Q5-A deviation): preflight refuses any other credential, and teardown
# counts the token as revoked only when GitLab refuses it with HTTP 401.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
runbook=$root/docs/infrastructure/gitlab-rehearsal-wave0.md
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
awk '/^\*\*Revoke the operator token\*\*/{section=1} section && /^\x60\x60\x60sh$/{block=1;next} block && /^\x60\x60\x60$/{exit} block && !/^\. /{print}' \
  "$runbook" > "$scratch/revoke-body"
[[ -s $scratch/revoke-body ]]
{
  sed -n "/^WAVE0_OPERATOR_TOKEN_EXPIRES='[0-9-]*'$/p; /^operator_token_ok() {$/,/^}$/p" "$runbook"
  cat <<'FAKE'
GL_HOST=fixture.invalid
glab() { [[ $* == 'auth logout --hostname fixture.invalid' ]] && touch "$WORK/logged-out"; }
gl() {
  case "$*" in
    user)
      case $scenario in
        other-user) echo '{"is_admin":true,"username":"someone"}' ;;
        not-admin) echo '{"is_admin":false,"username":"root"}' ;;
        *) echo '{"is_admin":true,"username":"root"}' ;;
      esac ;;
    personal_access_tokens/self)
      if [[ -e $WORK/revoked ]]; then
        case $scenario in
          unreachable) echo 'glab: request failed (HTTP 502)' >&2 ;;
          *) echo 'glab: 401 Unauthorized (HTTP 401)' >&2 ;;
        esac
        return 1
      fi
      case $scenario in
        other-token) echo '{"id":41,"active":true,"revoked":false,"expires_at":"2026-12-31"}' ;;
        different-token) echo '{"id":42,"active":true,"revoked":false,"expires_at":"2026-12-30"}' ;;
        inactive) echo '{"id":41,"active":false,"revoked":false,"expires_at":"2026-12-30"}' ;;
        *) echo '{"id":41,"active":true,"revoked":false,"expires_at":"2026-12-30"}' ;;
      esac ;;
    '-X DELETE personal_access_tokens/self')
      printf 'DELETE\n' >> "$WORK/writes"
      if [[ $scenario != ignored ]]; then touch "$WORK/revoked"; fi ;;
    *) printf 'Unexpected fake GitLab request: %s\n' "$*" >&2; return 1 ;;
  esac
}
FAKE
} > "$scratch/lib"
printf '%s\n' 'set -euo pipefail' 'WORK=$1 scenario=$2' ". '$scratch/lib'" > "$scratch/revoke"
cat "$scratch/revoke-body" >> "$scratch/revoke"
grep -q '^operator_token_ok() {$' "$scratch/lib"

# §2.1 records the approved token's ID once; a later different token is refused.
work=$scratch/record; mkdir "$work"
WORK=$work scenario=accepted bash -c ". '$scratch/lib'; operator_token_ok record"
[[ $(cat "$work/operator.token.id") == 41 ]]
if WORK=$work scenario=different-token bash -c ". '$scratch/lib'; operator_token_ok record"; then exit 1; fi
[[ $(cat "$work/operator.token.id") == 41 ]]
if WORK=$scratch/unrecorded scenario=accepted bash -c ". '$scratch/lib'; operator_token_ok"; then
  echo 'A token check passed with no §2.1 record' >&2; exit 1
fi

for scenario in accepted other-token different-token inactive other-user not-admin ignored unreachable; do
  work=$scratch/$scenario; mkdir "$work"
  printf '41\n' > "$work/operator.token.id"
  rc=0; output=$(bash "$scratch/revoke" "$work" "$scenario" 2>&1) || rc=$?
  case $scenario in
    accepted)
      [[ $rc == 0 && $output == *'REVOKED: the operator token (GitLab answers HTTP 401)'* && -e $work/logged-out ]] ;;
    other-token|different-token|inactive|other-user|not-admin)
      [[ $rc != 0 && $output == *'STOP: the GitLab credential is not the one §0 approved'* && ! -e $work/writes ]] ;;
    *)
      [[ $rc != 0 && $output == *'FAIL: the operator token still answers or its state is unknown'* ]] ;;
  esac || { echo "Unexpected revocation outcome for $scenario: $rc $output" >&2; exit 1; }
done
# Every runbook block that writes to GitLab through glab checks the token before its first
# write and stops on failure, so no block can act on a credential §2.1 did not record.
# Only sh and text fences exist, so no shell block escapes the scan under another label.
fences=$(grep -n '^```.' "$runbook" | grep -v -e ':```sh$' -e ':```text$' || true)
[[ -z $fences ]] || { echo "Runbook fences other than sh or text: $fences" >&2; exit 1; }
unguarded=$(awk '
  /^```sh$/ { block = 1; start = NR; guarded = 0; fn = 0; next }
  block && /^```$/ { block = 0; next }
  block && /^[A-Za-z_][A-Za-z0-9_]*\(\) \{$/ { fn = 1 }
  block && fn && /^\}$/ { fn = 0; next }
  block && !fn && /^operator_token_ok( record)? \|\| (stop .*|\{ echo .*; exit 1; \})$/ { guarded = 1 }
  block && /(^|[^_[:alnum:]])(gl|glab api) ([^|;]* )?(-X|--method|-[fF] |--field|--raw-field|--input)/ && !guarded {
    print start; block = 0 }' "$runbook")
[[ -z $unguarded ]] || { echo "GitLab write blocks without a stopping operator_token_ok, starting at lines: $unguarded" >&2; exit 1; }
[[ $(grep -c '^operator_token_ok record || ' "$runbook") == 1 ]] \
  || { echo '§2.1 must record the operator token exactly once' >&2; exit 1; }
# The revoke block sources <work>/env.sh and the receipt reads <work>, so every removal of
# the workspace itself comes after the revoke block, with no runbook block after it
# (ARB D-ORD). Any rm flag spelling, `--`, a trailing slash and `find -delete` count.
work_ref="['\"]?(<work>|\\\$WORK|\\\$\{WORK\})[/'\"]*"
removals=$(grep -nE \
  -e "(^|[^[:alnum:]_-])rm( +-[-a-zA-Z]*)* +$work_ref([^/[:alnum:]_'\"]|$)" \
  -e "(^|[^[:alnum:]_-])find +$work_ref([^/[:alnum:]_'\"].*)? -delete([^[:alnum:]_]|$)" \
  "$runbook" | cut -d: -f1)
[[ -n $removals ]] || { echo 'The runbook never removes <work>' >&2; exit 1; }
revoke=$(grep -n '^\*\*Revoke the operator token\*\*' "$runbook" | cut -d: -f1)
last_block=$(grep -n '^```' "$runbook" | tail -n 1 | cut -d: -f1)
[[ $revoke =~ ^[0-9]+$ ]] || { echo 'No single revoke block heading' >&2; exit 1; }
for line in $removals; do
  ((line > revoke && line > last_block)) \
    || { echo "<work> is removed at line $line, before the revoke block or a later runbook block" >&2; exit 1; }
done
printf 'Wave 0 operator token tests passed\n'
