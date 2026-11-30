#!/usr/bin/env bash
# ADR 0258 §3 and the runbook must name the same wave 0 repositories, and the §8.2
# probe fixture must be one of them (ARB Q1-B, Q2-A, #1264).
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
runbook=$root/docs/infrastructure/gitlab-rehearsal-wave0.md
adr=$root/docs/decisions/0258-gitlab-estate-migration/README.md

plan_repos=$(sed -n "s/^REPOS='\(.*\)'$/\1/p" "$runbook" | tr ' ' '\n' | LC_ALL=C sort)
adr_repos=$(awk '/^\*\*Wave 0 candidates\.\*\*/{table=1} table && /^Not chosen:/{exit}
  table && /^\| `[^`]+` \|/{split($0, cell, "`"); print cell[2]}' "$adr" | LC_ALL=C sort)
probe_repo=$(sed -n 's/^R=\([a-z0-9-][a-z0-9-]*\)$/\1/p' "$runbook")

[[ $(wc -l <<<"$plan_repos") == 3 && -n $probe_repo ]] || { echo 'Cannot read the wave 0 set' >&2; exit 1; }
[[ $plan_repos == "$adr_repos" ]] || {
  echo 'Runbook REPOS and the ADR 0258 §3 wave 0 table differ' >&2
  diff <(printf '%s\n' "$plan_repos") <(printf '%s\n' "$adr_repos") >&2 || true
  exit 1
}
grep -qx "$probe_repo" <<<"$plan_repos" || { echo "Probe fixture $probe_repo is not in the wave 0 set" >&2; exit 1; }
printf 'Wave 0 repository set tests passed\n'
