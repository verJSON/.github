#!/usr/bin/env bash
# §2.2 must stop on any release, linked package, LFS use anywhere in reachable history,
# or a listing it cannot read (ARB Q1-D, #1264). GitHub's API is faked; Git is real,
# served from local bare repositories through an isolated insteadOf rewrite.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
runbook=$root/docs/infrastructure/gitlab-rehearsal-wave0.md
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
# Load the functions directly from the Markdown runbook.
# shellcheck source=/dev/null
source <(sed -n '/^wave0_lfs_free() {$/,/^}$/p; /^none() {$/,/^}$/p; /^linked_packages() {$/,/^}$/p; /^wave0_source_preflight() {$/,/^}$/p' "$runbook")
declare -F wave0_lfs_free none linked_packages wave0_source_preflight >/dev/null

export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=$scratch/gitconfig GIT_TERMINAL_PROMPT=0
git config --file "$GIT_CONFIG_GLOBAL" "url.file://$scratch/github/.insteadOf" https://github.com/fixture/
git config --file "$GIT_CONFIG_GLOBAL" user.name fixture
git config --file "$GIT_CONFIG_GLOBAL" user.email fixture@invalid.example
# shellcheck disable=SC2034 # Read by the sourced functions.
GH_ORG=fixture

# fixture_source <name> <shape>: a GitHub-side bare repository with main and a side branch.
fixture_source() {
  local work=$scratch/build-$1
  git init -q -b main "$work"
  printf 'readme\n' > "$work/README.md"
  git -C "$work" add README.md && git -C "$work" commit -q -m base
  git -C "$work" switch -q -c side
  case $2 in
    historical-pointer)
      printf 'version https://git-lfs.github.com/spec/v1\noid sha256:%064d\nsize 1\n' 0 > "$work/asset.bin"
      git -C "$work" add asset.bin && git -C "$work" commit -q -m 'add pointer'
      git -C "$work" rm -q asset.bin && git -C "$work" commit -q -m 'drop pointer' ;;
    nested-attributes)
      mkdir -p "$work/media"
      printf '*.png filter=lfs diff=lfs merge=lfs -text\n' > "$work/media/.gitattributes"
      git -C "$work" add media && git -C "$work" commit -q -m 'track media in lfs'
      git -C "$work" tag v0 && git -C "$work" rm -q -r media && git -C "$work" commit -q -m 'drop'
      git -C "$work" switch -q main && git -C "$work" branch -q -D side ;;
    merged-attributes)
      mkdir -p "$work/media"
      printf '*.png filter=lfs diff=lfs merge=lfs -text\n' > "$work/media/.gitattributes"
      git -C "$work" add media && git -C "$work" commit -q -m 'track media in lfs'
      git -C "$work" rm -q -r media && git -C "$work" commit -q -m 'drop'
      git -C "$work" switch -q main && git -C "$work" merge -q --no-ff -m merge side
      git -C "$work" branch -q -D side ;;
    *) printf 'side\n' > "$work/side.txt"; git -C "$work" add side.txt && git -C "$work" commit -q -m side ;;
  esac
  git clone -q --bare "$work" "$scratch/github/$1.git"
}

gh() {
  [[ $1 == api ]] || return 99
  case "$*" in
    "api repos/fixture/$repo")
      if [[ $scenario == unreadable-repo ]]; then return 1; fi
      echo '{"id":7,"full_name":"fixture/x","visibility":"private","archived":false,"default_branch":"main"}' ;;
    "api repos/fixture/$repo/hooks --jq length") echo 0 ;;
    "api repos/fixture/$repo/actions/secrets --jq .total_count"|"api repos/fixture/$repo/environments --jq .total_count") echo 0 ;;
    "api repos/fixture/$repo/releases?per_page=100 --jq length")
      case $scenario in release) echo 1 ;; unreadable-releases) return 1 ;; *) echo 0 ;; esac ;;
    'api --paginate orgs/fixture/packages?package_type='*'&per_page=100')
      case $scenario:$* in
        linked-package:*npm*) printf '%s\n' '[{"name":"a","repository":{"full_name":"fixture/other"}}]' \
          "[{\"name\":\"b\",\"repository\":{\"full_name\":\"Fixture/$repo\"}}]" ;;
        unreadable-packages:*container*) return 1 ;;
        malformed-packages:*maven*) echo '{"message":"not a page"}' ;;
        *) echo '[]' ;;
      esac ;;
    *) printf 'Unexpected fake GitHub request: %s\n' "$*" >&2; return 1 ;;
  esac
}

WORK=$scratch/work
mkdir "$WORK"
for scenario in clean historical-pointer nested-attributes merged-attributes; do fixture_source "$scenario" "$scenario"; done
repo=clean scenario=clean
wave0_source_preflight clean >/dev/null
[[ $(cat "$WORK/clean.default") == main && $(cat "$WORK/clean.github.id") == 7 ]]
[[ $(wc -l < "$WORK/clean.pre.refs") == 2 ]]

expect_stop() {
  local output
  if output=$(wave0_source_preflight "$repo" 2>&1); then
    echo "Preflight passed for $repo ($scenario)" >&2; exit 1
  fi
  grep -qxF "STOP: $1" <<<"$output" || { echo "Wrong reason for $repo ($scenario): $output" >&2; exit 1; }
}
repo=clean
for scenario in unreadable-repo release unreadable-releases linked-package unreadable-packages malformed-packages; do
  case $scenario in
    unreadable-repo) expect_stop 'cannot read clean' ;;
    release) expect_stop 'clean has 1 releases' ;;
    unreadable-releases) expect_stop 'cannot list releases of clean; gh needs Contents: read (or admin)' ;;
    linked-package) expect_stop 'clean has 1 linked packages' ;;
    *) expect_stop 'cannot list packages linked to clean; gh needs a classic token with read:packages' ;;
  esac
done
scenario=clean
for repo in historical-pointer nested-attributes merged-attributes; do
  expect_stop "$repo uses Git LFS in history reachable from a branch or tag"
done
repo=absent
expect_stop 'cannot fetch the full history of absent'
# A history with a missing object is unreadable, never LFS-free.
broken=$scratch/broken.git
git clone -q --bare "$scratch/github/clean.git" "$broken"
git -C "$broken" repack -q -a -d
mv "$broken"/objects/pack/*.pack "$scratch/broken.pack"
rm "$broken"/objects/pack/*
git -C "$broken" unpack-objects -q < "$scratch/broken.pack"
blob=$(git -C "$broken" rev-parse HEAD:README.md)
rm "$broken/objects/${blob:0:2}/${blob:2}"
rc=0; wave0_lfs_free "$broken" --all 2>/dev/null || rc=$?
[[ $rc == 1 ]] || { echo "Missing object read as rc=$rc" >&2; exit 1; }
printf 'Wave 0 source preflight tests passed\n'
