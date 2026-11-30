#!/usr/bin/env bash
# Every wave 0 rehearsal suite must run in hosted Actions. An unregistered suite
# keeps passing locally while the runbook it extracts from drifts (ARB Q1-C, #1264).
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
manifest=$root/scripts/actions-ci-groups.tsv
mapfile -t suites < <(git -C "$root" ls-files 'scripts/gitlab-wave0*.test.sh')
[[ ${#suites[@]} -gt 0 ]] || { echo 'No wave 0 suites found' >&2; exit 1; }
missing=0
for suite in "${suites[@]}"; do
  count=$(awk -F '\t' -v cmd="bash $suite" '$1 == "docs" && $2 == cmd { n++ } END { print n + 0 }' "$manifest")
  [[ $count == 1 ]] || { echo "Not registered once in the docs group: $suite" >&2; missing=1; }
done
[[ $missing == 0 ]]
printf 'Wave 0 suite registration tests passed\n'
