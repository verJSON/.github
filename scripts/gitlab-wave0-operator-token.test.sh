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
  printf '%s\n' 'set -euo pipefail' 'WORK=$1 scenario=$2'
  sed -n "/^WAVE0_OPERATOR_TOKEN_EXPIRES='[0-9-]*'$/p; /^operator_token_ok() {$/,/^}$/p" "$runbook"
  cat <<'FAKE'
gl() {
  case "$*" in
    user)
      if [[ $scenario == other-user ]]; then echo '{"is_admin":true,"username":"someone"}'
      else echo '{"is_admin":true,"username":"root"}'; fi ;;
    personal_access_tokens/self)
      if [[ -e $WORK/revoked ]]; then
        case $scenario in
          unreachable) echo 'glab: request failed (HTTP 502)' >&2 ;;
          *) echo 'glab: 401 Unauthorized (HTTP 401)' >&2 ;;
        esac
        return 1
      fi
      case $scenario in
        other-token) echo '{"active":true,"revoked":false,"expires_at":"2026-12-31","scopes":["api"]}' ;;
        *) echo '{"active":true,"revoked":false,"expires_at":"2026-12-30","scopes":["api","sudo"]}' ;;
      esac ;;
    '-X DELETE personal_access_tokens/self')
      printf 'DELETE\n' >> "$WORK/writes"
      if [[ $scenario != ignored ]]; then touch "$WORK/revoked"; fi ;;
    *) printf 'Unexpected fake GitLab request: %s\n' "$*" >&2; return 1 ;;
  esac
}
FAKE
  cat "$scratch/revoke-body"
} > "$scratch/revoke"
grep -q '^operator_token_ok() {$' "$scratch/revoke"

for scenario in accepted other-token other-user ignored unreachable; do
  work=$scratch/$scenario; mkdir "$work"
  rc=0; output=$(bash "$scratch/revoke" "$work" "$scenario" 2>&1) || rc=$?
  case $scenario in
    accepted)
      [[ $rc == 0 && $output == *'REVOKED: the operator token (GitLab answers HTTP 401)'* ]] ;;
    other-token|other-user)
      [[ $rc != 0 && $output == *'STOP: the GitLab credential is not the one §0 approved'* && ! -e $work/writes ]] ;;
    *)
      [[ $rc != 0 && $output == *'FAIL: the operator token still answers or its state is unknown'* ]] ;;
  esac || { echo "Unexpected revocation outcome for $scenario: $rc $output" >&2; exit 1; }
done
printf 'Wave 0 operator token tests passed\n'
