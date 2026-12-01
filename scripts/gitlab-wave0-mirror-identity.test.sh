#!/usr/bin/env bash
# §5 creates the service account and deploy keys under create receipts, bound to this
# run's identity and to each key's exact fingerprint and project, so teardown removes
# only what this run created (ARB Q1-E(a), #1264).
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
runbook=$root/docs/infrastructure/gitlab-rehearsal-wave0.md
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
awk 'index($0,"## 5.")==1{section=1} section && /^\x60\x60\x60sh$/{block=1;next} block && /^\x60\x60\x60$/{exit} block && !/^\. /{print}' \
  "$runbook" > "$scratch/section-5"
[[ -s $scratch/section-5 ]]

cat > "$scratch/fake" <<'FAKE'
set -euo pipefail
WORK=$1
scenario=$2
REPOS=demo
GL_HOST=fixture.invalid
pid() { cat "$WORK/$1.project.id"; }
rehearsal_group() { echo '{"id":4}'; }
operator_token_ok() { [[ $scenario != other-credential ]]; }
log() { printf '%s\n' "$*" >> "$WORK/writes"; }
key_response() {
  local body=$1 id=$2 fp
  printf '%s\n' "$(jq -r .key <<<"$body")" > "$WORK/response.pub"
  fp=$(ssh-keygen -E sha256 -lf "$WORK/response.pub" | awk '{print $2}')
  [[ $scenario != wrong-fingerprint ]] || fp=SHA256:fixture-other-key
  jq -c --argjson id "$id" --arg fp "$fp" '{id: $id, title, key, can_push, fingerprint_sha256: $fp}' <<<"$body" \
    | tee "$WORK/key-$id.json"
}
gl() {
  local body
  case "$*" in
    '-X POST groups/4/service_accounts '*)
      body=$(cat); log 'POST service_accounts'
      [[ $scenario != sa-rejected ]] || return 1
      if [[ $scenario == sa-wrong-identity ]]; then body=$(jq -c '.name = "verJSON mirror (wave 0 rehearsal)"' <<<"$body"); fi
      jq -c '{id: 9, name, username}' <<<"$body" ;;
    '-X POST projects/7/members -F user_id=9 -F access_level=40') log 'POST members' ;;
    '-X POST groups/4/service_accounts/9/personal_access_tokens '*)
      cat >/dev/null; log 'POST token'; touch "$WORK/token-active"; echo '{"id":31,"token":"fixture-token"}' ;;
    groups/4/service_accounts/9/personal_access_tokens)
      if [[ -e $WORK/token-active ]]; then echo '[{"id":31,"active":true}]'; else echo '[]'; fi ;;
    '-X DELETE groups/4/service_accounts/9/personal_access_tokens/31') log 'DELETE token'; rm -f "$WORK/token-active" ;;
    '-X POST projects/7/deploy_keys '*) body=$(cat); log 'POST read-only key'; key_response "$body" 62 ;;
    projects/7/deploy_keys/61|projects/7/deploy_keys/62)
      [[ $scenario != wrong-project ]] || return 1
      cat "$WORK/key-${1##*/}.json" ;;
    '-X POST projects/7/protected_'*) cat >/dev/null; log "POST ${3##*/}" ;;
    *) printf 'Unexpected fake GitLab request: %s\n' "$*" >&2; return 1 ;;
  esac
}
curl() {
  local header body=''
  read -r header
  [[ $header == 'PRIVATE-TOKEN: fixture-token' && -e $WORK/token-active ]] || return 1
  # The key is created, but its receipt can no longer be written.
  if [[ $scenario == receipt-unwritable ]]; then rm "$WORK/demo.key.id"; mkdir "$WORK/demo.key.id"; fi
  while (($#)); do case $1 in --data) body=$2; shift 2 ;; *) shift ;; esac; done
  log 'POST write key'
  key_response "$body" 61
}
FAKE
sed -n '/^snapshot_ok() {$/,/^}$/p; /^reserve_receipt() {$/,/^}$/p; /^capture_create_id() {$/,/^}$/p; /^captured_id() {$/,/^}$/p; /^wave0_run_id() {$/,/^}$/p' \
  "$runbook" >> "$scratch/fake"
printf '. "$WORK/section-5"\n' >> "$scratch/fake"
grep -q '^wave0_run_id() {$' "$scratch/fake"

arrange() {
  local work=$scratch/$1
  mkdir "$work"
  cp "$scratch/section-5" "$work/"
  printf '[]\n' > "$work/pre-users.json"
  printf '[]\n' > "$work/pre-deploy_keys.json"
  printf '4\n' > "$work/group.id"
  printf '7\n' > "$work/demo.project.id"
  printf 'main\n' > "$work/demo.default"
  printf '0123456789ab\n' > "$work/run.id"
  printf '%s\n' "$work"
}
work=$(arrange accepted)
bash "$scratch/fake" "$work" accepted 2>/dev/null
[[ $(cat "$work/sa.id") == 9 && $(cat "$work/demo.key.id") == 61 && $(cat "$work/demo.ro.key.id") == 62 ]]
[[ ! -e $work/token-active ]]
grep -qx 'POST protected_tags' "$work/writes"

for scenario in other-credential sa-rejected sa-wrong-identity retry wrong-fingerprint wrong-project receipt-unwritable; do
  work=$(arrange "$scenario")
  if [[ $scenario == retry ]]; then printf '9\n' > "$work/sa.id"; fi
  if output=$(bash "$scratch/fake" "$work" "$scenario" 2>&1); then
    echo "Unverified §5 create accepted for $scenario" >&2; exit 1
  fi
  case $scenario in
    other-credential)
      [[ $output == 'STOP: the GitLab credential is not the one §0 approved' && ! -e $work/writes && ! -e $work/sa.id ]] ;;
    sa-*)
      [[ $output == *'STOP: service account creation outcome unverified'* ]]
      [[ -f $work/sa.id && ! -s $work/sa.id && $(cat "$work/writes") == 'POST service_accounts' ]] ;;
    retry)
      [[ $output == *'STOP: existing or unwritable create receipt'* && ! -e $work/writes ]] ;;
    receipt-unwritable)
      # A key whose receipt was not written stops §5 before anything depends on it.
      [[ $output == *'STOP: demo write deploy key creation outcome unverified'* && ! -e $work/token-active ]]
      if grep -q -e 'read-only key' -e 'protected_' "$work/writes"; then exit 1; fi ;;
    *)
      [[ $output == *'STOP: demo write deploy key creation outcome unverified'* && ! -e $work/token-active ]]
      # An unmatched response stays unidentified; an identified key that does not read
      # back on its project keeps its receipt, so teardown can still remove it.
      if [[ $scenario == wrong-fingerprint ]]; then
        [[ -f $work/demo.key.id && ! -s $work/demo.key.id ]]
      else
        [[ $(cat "$work/demo.key.id") == 61 ]]
      fi
      if grep -q 'protected_' "$work/writes"; then exit 1; fi ;;
  esac
done
printf 'Wave 0 mirror identity create tests passed\n'
