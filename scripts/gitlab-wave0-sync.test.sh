#!/usr/bin/env bash
# The rehearsal sync is one atomic destination push, re-checks newly fetched history for
# LFS before pushing, and records the ref map that verify compares both forges against
# (ARB Q1-F, Q1-D, Q1-E(b), #1264). Both forges are real local bare repositories; the
# GitLab side rejects tags in an update hook, as a protected-tag refusal does.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
runbook=$root/docs/infrastructure/gitlab-rehearsal-wave0.md
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
for section in 6 7; do
  awk -v heading="## $section." 'index($0,heading)==1{section=1} section && /^\x60\x60\x60sh$/{block=1;next} block && /^\x60\x60\x60$/{exit} block && !/^\. /{print}' \
    "$runbook" > "$scratch/section-$section.body"
  [[ -s $scratch/section-$section.body ]]
  {
    printf '%s\n' 'set -euo pipefail' 'WORK=$FIXTURE_WORK GH_ORG=fixture GL_GROUP=rehearsal' \
      'GL_SSH=$FIXTURE_GITLAB' 'ssh_with() { printf false; }'
    sed -n '/^wave0_lfs_free() {$/,/^}$/p' "$runbook"
    cat "$scratch/section-$section.body"
  } > "$scratch/section-$section"
done
grep -q '^wave0_lfs_free() {$' "$scratch/section-6"

export GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0

# arrange <name>: a GitHub source with main and side, a GitLab copy already in step with
# it, and the ref map of that earlier sync.
arrange() {
  local dir=$scratch/$1
  mkdir -p "$dir/work" "$dir/gitlab/rehearsal"
  export GIT_CONFIG_GLOBAL=$dir/gitconfig
  git config --file "$GIT_CONFIG_GLOBAL" user.name fixture
  git config --file "$GIT_CONFIG_GLOBAL" user.email fixture@invalid.example
  git init -q -b main "$dir/build"
  printf 'base\n' > "$dir/build/README.md"
  git -C "$dir/build" add README.md && git -C "$dir/build" commit -q -m base
  git -C "$dir/build" branch side
  git clone -q --bare "$dir/build" "$dir/github.git"
  git clone -q --mirror "$dir/github.git" "$dir/gitlab/rehearsal/demo.git"
  git -C "$dir/github.git" remote remove origin
  git config --file "$GIT_CONFIG_GLOBAL" "url.file://$dir/github.git.insteadOf" \
    https://github.com/fixture/demo.git
  printf 'main\n' > "$dir/work/demo.default"
  git ls-remote "$dir/github.git" | awk '$2 ~ /^refs\/(heads|tags)\//' | LC_ALL=C sort -k2 > "$dir/work/demo.sync.refs"
  export FIXTURE_WORK=$dir/work FIXTURE_GITLAB=file://$dir/gitlab
  dest=$dir/gitlab/rehearsal/demo.git
  build=$dir/build
}
source_commit() {
  printf '%s\n' "$2" > "$build/$2"
  git -C "$build" switch -q "$1" && git -C "$build" add "$2" && git -C "$build" commit -q -m "$2"
  git -C "$build" push -q "$scratch/$fixture/github.git" "$1"
}
refs() { git -C "$1" for-each-ref --format='%(objectname) %(refname)'; }

fixture=rejected-tag; arrange "$fixture"
source_commit main next
git -C "$build" tag -a -m release v1 main
git -C "$build" push -q "$scratch/$fixture/github.git" v1
printf '%s\n' '#!/bin/sh' 'case $1 in refs/tags/*) echo "protected tag" >&2; exit 1 ;; esac' > "$dest/hooks/update"
chmod +x "$dest/hooks/update"
before=$(refs "$dest"); map=$(cat "$FIXTURE_WORK/demo.sync.refs")
if output=$(bash "$scratch/section-6" demo 2>&1); then echo 'A rejected tag did not fail the sync' >&2; exit 1; fi
[[ $output == *'protected tag'* ]] || { echo "The sync failed before the push: $output" >&2; exit 1; }
[[ $(refs "$dest") == "$before" ]] || { echo 'A rejected tag left branch updates on GitLab' >&2; exit 1; }
[[ $(cat "$FIXTURE_WORK/demo.sync.refs") == "$map" ]] || { echo 'A failed sync replaced the ref map' >&2; exit 1; }

fixture=lfs-drift; arrange "$fixture"
printf 'version https://git-lfs.github.com/spec/v1\noid sha256:%064d\nsize 1\n' 0 > "$build/asset.bin"
git -C "$build" switch -q side && git -C "$build" add asset.bin && git -C "$build" commit -q -m pointer
git -C "$build" push -q "$scratch/$fixture/github.git" side
before=$(refs "$dest"); rc=0
output=$(bash "$scratch/section-6" demo 2>&1) || rc=$?
[[ $rc == 3 && $output == *'REFUSE demo: Git LFS in history reachable from GitHub'* ]] \
  || { echo "LFS drift after preflight was not refused: $rc $output" >&2; exit 1; }
[[ $(refs "$dest") == "$before" ]]

# Ref-policy refusals: exit 3 with the reason, before any push or ref map change.
for fixture in moved-tag deleted-tag rewound-default missing-default; do
  arrange "$fixture"
  git -C "$build" tag -a -m release v1 main
  git -C "$build" push -q "$scratch/$fixture/github.git" v1
  git -C "$build" push -q "$dest" v1
  git ls-remote "$scratch/$fixture/github.git" | awk '$2 ~ /^refs\/(heads|tags)\//' | LC_ALL=C sort -k2 > "$FIXTURE_WORK/demo.sync.refs"
  case $fixture in
    moved-tag)
      source_commit main next
      git -C "$scratch/$fixture/github.git" update-ref refs/tags/v1 "$(git -C "$build" rev-parse HEAD)"
      expected='REFUSE demo: tag v1 moved or was deleted on GitHub' ;;
    deleted-tag)
      git -C "$scratch/$fixture/github.git" update-ref -d refs/tags/v1
      expected='REFUSE demo: tag v1 moved or was deleted on GitHub' ;;
    rewound-default)
      git -C "$build" switch -q --orphan other && git -C "$build" commit -q --allow-empty -m other
      git -C "$build" push -q --force "$scratch/$fixture/github.git" other:main
      expected='REFUSE demo: main on GitHub is not a fast-forward of GitLab'"'"'s' ;;
    missing-default)
      git -C "$scratch/$fixture/github.git" symbolic-ref HEAD refs/heads/side
      git -C "$scratch/$fixture/github.git" update-ref -d refs/heads/main
      expected='REFUSE demo: default branch main is missing on GitHub' ;;
  esac
  before=$(refs "$dest"); map=$(cat "$FIXTURE_WORK/demo.sync.refs"); rc=0
  output=$(bash "$scratch/section-6" demo 2>&1) || rc=$?
  [[ $rc == 3 ]] && grep -qxF "$expected" <<<"$output" \
    || { echo "$fixture was not refused: $rc $output" >&2; exit 1; }
  [[ $(refs "$dest") == "$before" && $(cat "$FIXTURE_WORK/demo.sync.refs") == "$map" ]] \
    || { echo "$fixture changed GitLab refs or the ref map" >&2; exit 1; }
done

fixture=deleted-branch; arrange "$fixture"
source_commit main next
git -C "$build" tag -a -m release v1 main
git -C "$build" push -q "$scratch/$fixture/github.git" v1
git -C "$scratch/$fixture/github.git" update-ref -d refs/heads/side
bash "$scratch/section-6" demo >/dev/null
diff <(refs "$scratch/$fixture/github.git") <(refs "$dest") >/dev/null \
  || { echo 'GitLab did not follow the update and the deletion' >&2; exit 1; }
diff <(git ls-remote "$scratch/$fixture/github.git" | awk '$2 ~ /^refs\/(heads|tags)\//' | LC_ALL=C sort -k2) \
  "$FIXTURE_WORK/demo.sync.refs" >/dev/null \
  || { echo 'The sync did not record the ref map it pushed' >&2; exit 1; }

fixture=source-moved; arrange "$fixture"
bash "$scratch/section-7" demo >/dev/null
source_commit side renovate
if output=$(bash "$scratch/section-7" demo 2>&1); then echo 'Verify passed after GitHub moved' >&2; exit 1; fi
grep -qx 'FAIL demo: GitHub refs moved since the last sync' <<<"$output"
if grep -q 'GitLab refs differ' <<<"$output"; then exit 1; fi
fixture=unsynced-write; arrange "$fixture"
source_commit side outside
git -C "$build" push -q "$dest" side
if output=$(bash "$scratch/section-7" demo 2>&1); then echo 'Verify passed after a write no sync made' >&2; exit 1; fi
grep -qx "FAIL demo: GitLab refs differ from the last sync's ref map" <<<"$output"
printf 'Wave 0 atomic sync and captured ref map tests passed\n'
