#!/usr/bin/env bash
# The merge App is a ruleset bypass actor (ADR 0269 Decision 2). The merge admission
# assertion models only `required_status_checks` and `workflows` rules, so a rule of any
# other kind on the base ref would be bypassed without evaluation. This refuses a base
# ref whose effective rules include a kind outside the reviewed set (arb-dg2520-r1).
#
# usage: terminal-rule-scope.sh <owner/repo> <default-branch>
# Exit 0 when every effective rule kind is admitted, 1 when one is not, 3 when the rules
# cannot be read. Needs a token that can read the repository (GH_TOKEN).
set -euo pipefail

[ "$#" -eq 2 ] || { echo "usage: $0 <owner/repo> <default-branch>" >&2; exit 2; }
TARGET_REPO="$1"
DEFAULT_BRANCH="$2"
[[ "$TARGET_REPO" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] || { echo "::error::target repository identity is malformed"; exit 2; }
[[ "$DEFAULT_BRANCH" =~ ^[A-Za-z0-9._/-]+$ ]] || { echo "::error::default branch is malformed"; exit 2; }

# Kinds the assertion evaluates, and kinds that constrain only pushes, never a merge.
readonly ADMITTED='["required_status_checks","workflows","deletion","non_fast_forward","creation","required_linear_history"]'

# PATH segment: encode with @uri alone, so a branch name cannot re-address the endpoint.
branch_path="$(jq -rn --arg branch "$DEFAULT_BRANCH" '$branch | @uri')"
# Keep the response shape: an empty body or a null page is not an empty rule list. The
# merge admission assertion already refuses a ref with no rules, so an empty list here
# means the two reads disagree, which is unanswered too.
pages="$(gh api --paginate "repos/$TARGET_REPO/rules/branches/$branch_path?per_page=100")" || {
  echo "::error::could not read the effective rules of $TARGET_REPO $DEFAULT_BRANCH"; exit 3;
}
rules="$(jq -cse 'if length > 0 and all(.[]; type == "array") then add else error("malformed") end
    | if length > 0 then . else error("empty") end' <<<"$pages")" || {
  echo "::error::the effective rules of $TARGET_REPO $DEFAULT_BRANCH are empty or malformed"; exit 3;
}
# A strict required_status_checks rule (branch must be up to date) is a constraint the
# assertion does not evaluate either, so it is out of scope too; a policy that is not a
# boolean cannot be classified.
outside="$(jq -r --argjson admitted "$ADMITTED" '
    if type != "array" then error("malformed") else . end
    | [.[]
       | if (.type | type) != "string" then "(malformed)"
         elif .type == "required_status_checks" then
           (.parameters.strict_required_status_checks_policy // false) as $strict
           | if ($strict | type) != "boolean" then error("malformed")
             elif $strict then "required_status_checks (strict)" else empty end
         else .type end
       | select(. as $t | $admitted | index($t) | not)]
    | unique | join(", ")' <<<"$rules")" || {
  echo "::error::the effective rules of $TARGET_REPO $DEFAULT_BRANCH are malformed"; exit 3;
}
[ -z "$outside" ] || {
  echo "::error::$TARGET_REPO $DEFAULT_BRANCH carries rule kinds the merge admission assertion does not evaluate ($outside); the bypassing merge App does not merge here"
  exit 1
}
