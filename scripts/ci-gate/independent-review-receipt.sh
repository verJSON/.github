#!/usr/bin/env bash
# The one definition of an ADR 0202 independent-review receipt check. The terminal
# merge workflow (ai-privileged-merge.yml) and the merge admission assertion
# (scripts/assert-mergeable-head.sh, Gate R, ADR 0257) both run this file, so the two
# merge paths cannot disagree on what a valid receipt is.
#
# usage: independent-review-receipt.sh <owner/repo> <pr-number> <40-hex-head> <result-file>
#
# Exits 0 and writes "<review-id>\t<reviewer-login>" to <result-file> only when the
# newest exact-head review from a current maintain/admin account is a COMMENTED review
# whose entire trimmed body is the canonical approval marker, and a second read finds
# no later verdict. Failures exit non-zero and report their reason when diagnostic
# output is writable. Exit 1 means no valid receipt. Exit 3 means a review listing, the
# selected review, or a reviewer permission could not be read, the citation
# verifier could not be evaluated, or the result could not be written. Gate R reports status 3
# as an evaluation fault (exit 1), and the terminal workflow blocks on either status.
# Exit 2 is a malformed argument. Needs a token that can read pull-request reviews
# and collaborator permission (GH_TOKEN).
set -euo pipefail

report_error() {
  # Isolate the diagnostic so SIGPIPE cannot replace the caller's status.
  (printf '::error::%s\n' "$1" >&"${2:-1}") || true
}

evaluation_fault() {
  report_error "$@"
  exit 3
}

[ "$#" -eq 4 ] || {
  (printf 'usage: %s <owner/repo> <pr-number> <40-hex-head> <result-file>\n' "$0" >&2) || true
  exit 2
}
TARGET_REPO="$1"
PR_NUMBER="$2"
EXPECTED_HEAD_SHA="$3"
result_file="$4"
[[ "$TARGET_REPO" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+$ ]] \
  || { report_error "target repository identity is malformed"; exit 2; }
[[ "$PR_NUMBER" =~ ^[123456789][0123456789]{0,14}$ ]] \
  || { report_error "pull request number is malformed"; exit 2; }
[[ "$EXPECTED_HEAD_SHA" =~ ^[0123456789abcdef]{40}$ ]] \
  || { report_error "expected head SHA is malformed"; exit 2; }

marker="<!-- independent-review:v1 pr:${PR_NUMBER} head:${EXPECTED_HEAD_SHA} verdict:approved -->"

# author_association is not used as a gate: it reflects the *calling token's*
# visibility into org membership, not the reviewer's actual standing (#1615 — a
# default GITHUB_TOKEN without org-membership read access reports a real MEMBER as
# "NONE"). The live collaborator-permission check is the authoritative eligibility
# test instead.
#
# In a PUBLIC repository, dropping author_association means ANY GitHub account can
# leave a review at the exact head SHA. Picking "whichever candidate has the highest
# review ID" outright would let such a review — if posted after the real approval —
# block or supersede it. Selection therefore walks candidates from the highest ID down
# and accepts the first whose account currently holds admin/maintain, skipping any that
# don't, rather than trusting the highest ID unconditionally. The same walk is run
# again later to revalidate that nothing supersedes the accepted receipt, so a single
# function is the one place this selection is defined (ADR 0208).
#
# The walk is bounded: without a cap, an attacker posting enough junk reviews above
# the real approval could force this step through an unbounded number of live
# permission lookups. Capping at MAX_CANDIDATE_LOOKUPS makes the worst case a
# predictable, small amount of API calls rather than a griefing PR's review count —
# exceeding it fails closed (no autonomous merge), same as finding no candidate at
# all, rather than exhausting the token's request budget.
#
# A permission that cannot be read is unknown, not unprivileged. Skipping that candidate
# would let an older receipt govern past a newer verdict that may have withdrawn it, so
# the walk stops and the check refuses, naming the lookup (return status 3 below, which
# the script exits with).
MAX_CANDIDATE_LOOKUPS=20
select_privileged_candidate() {
  local reviews_json="$1" cid clogin role attempts=0
  while IFS=$'\t' read -r cid clogin; do
    [ -n "$cid" ] || continue
    attempts=$((attempts + 1))
    [ "$attempts" -le "$MAX_CANDIDATE_LOOKUPS" ] || return 1
    role="$(gh api "repos/$TARGET_REPO/collaborators/$clogin/permission" \
      --jq '.role_name // ""')" || {
      report_error "could not read the repository permission of $clogin on $TARGET_REPO" 2
      return 3
    }
    case "$role" in
      admin|maintain) printf '%s\t%s\n' "$cid" "$clogin"; return 0 ;;
    esac
  done < <(jq -r --arg head "$EXPECTED_HEAD_SHA" '
      [ .[][]
        | select(
            .commit_id == $head and
            .user.type == "User" and
            (.user.login | type == "string" and test("^[A-Za-z0-9][A-Za-z0-9-]*$"))
          )
        | {id, login: .user.login}
      ]
      | sort_by(.id) | reverse | .[] | [.id, .login] | @tsv
    ' <<<"$reviews_json")
  return 1
}

reviews="$(gh api --paginate \
  "repos/$TARGET_REPO/pulls/$PR_NUMBER/reviews?per_page=100" | jq -s '.')" \
  || evaluation_fault "could not list the reviews of $TARGET_REPO#$PR_NUMBER"
selected="$(select_privileged_candidate "$reviews")" || {
  [ "$?" -eq 3 ] && exit 3
  echo "::error::an exact-head independent-review verdict is required before autonomous merge"; exit 1;
}
review_id="$(cut -f1 <<<"$selected")"
reviewer="$(cut -f2 <<<"$selected")"

live_review_file="$(mktemp)" || exit 3
trap 'rm -f "$live_review_file" || (echo "::error::could not remove temporary independent-review response" >&2) || true' EXIT
gh api "repos/$TARGET_REPO/pulls/$PR_NUMBER/reviews/$review_id" >"$live_review_file" 2>/dev/null \
  || evaluation_fault "could not re-fetch independent-review verdict $review_id"
# Validate the exact numeric ID before Bash or jq can normalize the response.
live_review="$(python3 -c '
import json, sys
from decimal import Decimal

class FloatToken(str):
    pass

def unique_members(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate JSON member")
        result[key] = value
    return result
with open(sys.argv[1], "rb") as response:
    body = response.read().decode("utf-8")
review = json.loads(body, object_pairs_hook=unique_members, parse_float=FloatToken)
review_id = review.get("id") if isinstance(review, dict) else None
if isinstance(review_id, FloatToken):
    review_id = Decimal(review_id)
elif type(review_id) is not int:
    raise ValueError("expected a numeric review id")
expected_id = Decimal(sys.argv[2])
if (not expected_id.is_finite() or expected_id != expected_id.to_integral_value()
        or review_id != expected_id):
    raise ValueError("expected the requested integer review id")
# Keep the existing normalization and finite-number checks for the other fields.
del review
normalized = json.loads(body)
normalized["id"] = int(expected_id)
print(json.dumps(normalized, allow_nan=False))
' "$live_review_file" "$review_id" 2>/dev/null)" \
  || evaluation_fault "independent-review verdict $review_id returned a malformed response"
receipt_matches="$(jq -r --argjson id "$review_id" --arg head "$EXPECTED_HEAD_SHA" \
  --arg login "$reviewer" --arg marker "$marker" '
    if type != "object" or (.id | type != "number" or floor != .) or .id != $id
        or (.state | type) != "string" or (.body | type) != "string"
        or (has("commit_id") and has("user") | not)
        or (.commit_id | type != "string" and type != "null")
        or (.user | if . == null then false elif type != "object" then true
            else (.login | type) != "string" or (.type | type) != "string" end) then
      error("expected one pull request review object")
    else
      .state == "COMMENTED" and
        .commit_id == $head and
        .user.type == "User" and
        .user.login == $login and
        (.body | type == "string" and gsub("^\\s+|\\s+$"; "") == $marker)
    end
  ' <<<"$live_review" 2>/dev/null)" \
  || evaluation_fault "independent-review verdict $review_id returned a malformed response"
rm -f "$live_review_file" || evaluation_fault "could not remove temporary independent-review response"
trap - EXIT
[ "$receipt_matches" = true ] || {
    echo "::error::latest independent-review verdict is edited, withdrawn, dismissed, or not approving"; exit 1;
  }

latest_reviews="$(gh api --paginate \
  "repos/$TARGET_REPO/pulls/$PR_NUMBER/reviews?per_page=100" | jq -s '.')" \
  || evaluation_fault "could not list the reviews of $TARGET_REPO#$PR_NUMBER"
latest_selected="$(select_privileged_candidate "$latest_reviews")" || {
  [ "$?" -eq 3 ] && exit 3
  echo "::error::could not revalidate latest independent-review verdict"; exit 1;
}
[ "$latest_selected" = "$selected" ] || {
  echo "::error::a later independent-review verdict superseded receipt $review_id"; exit 1;
}

# ADR 0271 / #2184: marker bytes stay digest-free; a preceding COMMENT must cite
# ARB run id + slate digest and verify against an archived chair/ledger locator.
citation_verifier="$(dirname "${BASH_SOURCE[0]}")/arb-consensus-citation.sh"
[[ -f "$citation_verifier" && -r "$citation_verifier" ]] \
  || evaluation_fault "arb-consensus citation verifier $citation_verifier is missing or unreadable"
reviews_tmp="$(mktemp)" || evaluation_fault "could not create temporary citation review inventory"
trap 'rm -f "$reviews_tmp" || true' EXIT
(printf '%s\n' "$latest_reviews" >"$reviews_tmp") \
  || evaluation_fault "could not write temporary citation review inventory"
citation_status=0
citation_out="$(bash "$citation_verifier" "$TARGET_REPO" "$PR_NUMBER" "$EXPECTED_HEAD_SHA" \
  "$review_id" "$reviews_tmp" 2>&1)" || citation_status=$?
rm -f "$reviews_tmp" || evaluation_fault "could not remove temporary citation review inventory"
trap - EXIT
case "$citation_status" in
  0)
    # Surface a lane notice (ADR 0309) that would otherwise be discarded with the output.
    grep '^::notice::' <<<"$citation_out" >&2 || true
    ;;
  1|3)
    citation_reason="$(sed -n 's/^::error:://p' <<<"$citation_out" | tail -n 1)" || citation_reason=""
    if [ -z "$citation_reason" ]; then
      if [ "$citation_status" -eq 1 ]; then
        citation_reason="an exact-head preceding arb-consensus citation COMMENT is required before autonomous merge"
      else
        citation_reason="arb-consensus citation verifier could not evaluate the review"
      fi
    fi
    (printf '::error::%.3000s\n' "$citation_reason" >&2) || true
    exit "$citation_status"
    ;;
  *)
    evaluation_fault "arb-consensus citation verifier exited with unexpected status $citation_status"
    ;;
esac

(printf '%s\t%s\n' "$review_id" "$reviewer" >"$result_file") \
  || evaluation_fault "could not write independent-review receipt result" 2
