#!/usr/bin/env bash
# The read-only decision of the ARB-gated merge App (ADR 0514). It answers one question:
# may the merge-gate App squash-merge this pull request at this exact head without the
# owner? It mints nothing and merges nothing; .github/workflows/arb-merge-gate.yml runs it
# under a read-only installation token and mints the merge token only after it exits 0.
#
# usage: arb-merge-gate.sh <owner/repo> <pr-number> <40-hex-head> <result-file>
#
# Every rule comes from config/arb-merge-gate.json beside this checkout, and every
# evidence check is the existing one, run from beside this script:
#
#   Gate P  the pull request is open, not a draft, from a branch of the same repository,
#           based on the default branch, at exactly <head>, carries the request label,
#           and carries no hold or DO NOT MERGE label or title (ADR 0012).
#   Gate T  its complete file list, bound to <head>, touches no Tier C path. Tier C
#           pull requests stay owner-merged.
#   Gate M  scripts/assert-mergeable-head.sh prints true for <head>: every required
#           context and required workflow passed and nothing else is pending or red
#           (Gates A, W, B, C), and, on a promotion-enabled base, Gate R.
#   Gate R  the ADR 0202 exact-head receipt and its ADR 0271 citation (or the ADR 0309
#           archive-only lane) pass scripts/ci-gate/independent-review-receipt.sh. When
#           the assertion did not run Gate R, this script runs the verifier itself.
#   Gate L  the lane that admitted the head is one config allows for the repository.
#           For a cited head, the archived slate binds this repository, pull request and
#           exact head, its status is admissible, and the archive commit is reachable
#           from verJSON/.github main (#2283), so a branch commit cannot approve.
#
# On success it writes "<lane>\t<detail>" to <result-file> and exits 0. Exit 1 is a
# refusal, exit 3 an unanswered read (API failure), exit 2 a malformed argument. Every
# failure prints one `::error::` line naming its gate.
set -uo pipefail

[ "$#" -eq 4 ] || { echo "usage: $0 <owner/repo> <pr-number> <40-hex-head> <result-file>" >&2; exit 2; }
TARGET_REPO="$1"
PR_NUMBER="$2"
HEAD_SHA="$3"
result_file="$4"
[[ "$TARGET_REPO" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] \
  || { echo "::error::target repository identity is malformed"; exit 2; }
[[ "$PR_NUMBER" =~ ^[1-9][0-9]{0,14}$ ]] \
  || { echo "::error::pull request number is malformed"; exit 2; }
[[ "$HEAD_SHA" =~ ^[0-9a-f]{40}$ ]] \
  || { echo "::error::expected head SHA is malformed"; exit 2; }

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
config="$root/config/arb-merge-gate.json"
assertion="$root/scripts/assert-mergeable-head.sh"
receipt_verifier="$here/independent-review-receipt.sh"
for f in "$config" "$assertion" "$receipt_verifier"; do
  [ -f "$f" ] || { echo "::error::canonical gate file $f is missing"; exit 1; }
done

refuse() { echo "::error::$1"; exit 1; }
unanswered() { echo "::error::$1"; exit 3; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
repo_cf="$(lower "$TARGET_REPO")"

# The repository must be listed; its lanes are read from the same entry.
lanes="$(jq -er --arg repo "$repo_cf" '
    [.repositories[] | select((.name | ascii_downcase) == $repo) | .lanes[]] | join(" ")
  ' "$config")" || refuse "config/arb-merge-gate.json is unreadable"
[ -n "$lanes" ] || refuse "Gate P: $TARGET_REPO is not a repository the merge-gate App serves"
request_label="$(jq -er '.request_label' "$config")" || refuse "config/arb-merge-gate.json names no request label"
max_files="$(jq -er '.max_changed_files' "$config")" || refuse "config/arb-merge-gate.json names no file bound"

# --- Gate P: the pull request itself ---------------------------------------------------
# hold and DO NOT MERGE compare after dropping case and every non-alphanumeric byte, as
# the AI gate's hold predicate does (ADR 0012).
pr_json="$(gh api "repos/$TARGET_REPO/pulls/$PR_NUMBER")" || unanswered "Gate P: could not read $TARGET_REPO#$PR_NUMBER"
pr_verdict="$(jq -r --arg head "$HEAD_SHA" --arg label "$request_label" '
    def norm: ascii_downcase | gsub("[^a-z0-9]"; "");
    if .state != "open" then "is not open"
    elif .draft != false then "is a draft"
    elif .head.sha != $head then "head is \(.head.sha), not \($head)"
    elif (.head.repo.full_name // "" | ascii_downcase) != (.base.repo.full_name | ascii_downcase) then "comes from another repository"
    elif .base.ref != .base.repo.default_branch then "is not based on the default branch"
    elif ([.labels[].name | norm] | any(. == "hold" or . == "donotmerge")) then "carries a hold label"
    elif (.title | norm | contains("donotmerge")) then "is titled DO NOT MERGE"
    elif ([.labels[].name] | index($label)) == null then "does not carry the \($label) label"
    else "ok\t\(.changed_files)" end
  ' <<<"$pr_json")" || unanswered "Gate P: the pull request response is malformed"
[[ "$pr_verdict" == ok$'\t'* ]] || refuse "Gate P: $TARGET_REPO#$PR_NUMBER $pr_verdict"
changed_files="${pr_verdict#ok$'\t'}"
[[ "$changed_files" =~ ^[0-9]+$ ]] || unanswered "Gate P: changed file count is malformed"
[ "$changed_files" -le "$max_files" ] \
  || refuse "Gate T: $TARGET_REPO#$PR_NUMBER changes $changed_files files, more than the $max_files the gate reads"

# --- Gate T: no Tier C path --------------------------------------------------------------
files="$(gh api --paginate "repos/$TARGET_REPO/pulls/$PR_NUMBER/files?per_page=100" | jq -s 'add // []')" \
  || unanswered "Gate T: could not list the files of $TARGET_REPO#$PR_NUMBER"
# The list must be the whole list, and it must be the evaluated head's (ADR 0309 item 6).
jq -e --argjson n "$changed_files" 'length == $n' <<<"$files" >/dev/null \
  || refuse "Gate T: the file list of $TARGET_REPO#$PR_NUMBER is incomplete"
jq -e --arg head "$HEAD_SHA" 'all(.[] | select(.status != "removed");
    .contents_url | type == "string" and test("[?&]ref=" + $head + "(&|\\z)"))' <<<"$files" >/dev/null \
  || refuse "Gate T: the file list of $TARGET_REPO#$PR_NUMBER does not describe head $HEAD_SHA"
tier_c="$(jq -r --slurpfile cfg "$config" '
    ($cfg[0].tier_c_path_patterns) as $patterns
    | [ .[] | (.filename, (.previous_filename // empty)) ]
    | map(select(. as $path | ($path | ascii_downcase) as $p | $patterns | any(. as $re | $p | test($re))))
    | first // empty
  ' <<<"$files")" || unanswered "Gate T: could not classify the file list"
[ -z "$tier_c" ] || refuse "Gate T: $(printf '%s' "$tier_c" | tr -d '[:cntrl:]') is a Tier C path; the owner merges this pull request"

# --- Gates M and R: the existing assertion and receipt verifier --------------------------
evidence="$work/evidence.json"
export ARB_CITATION_EVIDENCE="$evidence"
assert_out="$(bash "$assertion" "$TARGET_REPO" "$PR_NUMBER" "$HEAD_SHA")"
assert_status=$?
case "$assert_status" in
  0) [ "${assert_out##*$'\n'}" = true ] || refuse "Gate M: the merge assertion did not print true" ;;
  1) unanswered "Gate M: the merge assertion could not be evaluated (exit 1)" ;;
  *) refuse "Gate M: the merge assertion refused head $HEAD_SHA (exit $assert_status)" ;;
esac
if [ ! -s "$evidence" ]; then
  # The base ref is not promotion-enabled, so the assertion did not read the receipt.
  receipt_status=0
  bash "$receipt_verifier" "$TARGET_REPO" "$PR_NUMBER" "$HEAD_SHA" "$work/receipt" || receipt_status=$?
  case "$receipt_status" in
    0) ;;
    3) unanswered "Gate R: the receipt verifier could not read its evidence" ;;
    *) refuse "Gate R: no valid ADR 0202 receipt and ADR 0271 citation at head $HEAD_SHA" ;;
  esac
fi
[ -s "$evidence" ] || refuse "Gate R: the receipt verifier passed without saying which lane admitted the head"

# --- Gate L: the lane and, for a cited head, what the archive approves -------------------
lane="$(jq -er '.lane' "$evidence")" || refuse "Gate L: the receipt evidence is malformed"
[[ " $lanes " == *" $lane "* ]] || refuse "Gate L: the $lane lane is not one the merge-gate App serves in $TARGET_REPO"
case "$lane" in
  archive-only)
    printf 'archive-only\t%s\n' "ADR 0309 lane" >"$result_file"
    exit 0
    ;;
  cited) ;;
  *) refuse "Gate L: unknown lane $lane" ;;
esac

slate_verdict="$(jq -r --slurpfile cfg "$config" --arg key "$repo_cf#$PR_NUMBER" --arg head "$HEAD_SHA" '
    .slate as $s
    | ($cfg[0].admissible_slate_statuses) as $ok
    | if ($s.status | type) != "string" or ($ok | index($s.status)) == null then
        "slate status \($s.status | tostring) is not admissible"
      elif ($s.heads | type) != "object" then "the archived slate binds no head"
      else
        [ $s.heads | to_entries[] | select((.key | ascii_downcase) == $key) | .value ] as $bound
        | if ($bound | length) != 1 then "the archived slate does not bind \($key)"
          elif $bound[0] != $head then "the archived slate binds \($key) to \($bound[0] | tostring), not \($head)"
          else "ok" end
      end
  ' "$evidence")" || refuse "Gate L: the archived slate is malformed"
[ "$slate_verdict" = ok ] || refuse "Gate L: $slate_verdict"

archive_repo="$(jq -er '.archive_repo' "$evidence")" || refuse "Gate L: the receipt evidence names no archive"
archive_sha="$(jq -er '.archive_sha' "$evidence")" || refuse "Gate L: the receipt evidence names no archive commit"
run_id="$(jq -er '.run_id' "$evidence")" || refuse "Gate L: the receipt evidence names no run"
[ "$(lower "$archive_repo")" = verjson/.github ] || refuse "Gate L: the archive is not in verJSON/.github"
[[ "$archive_sha" =~ ^[0-9a-f]{40}$ ]] || refuse "Gate L: the archive commit is malformed"
# compare/<archive>...main is "ahead" or "identical" exactly when the archive commit is
# an ancestor of main; "diverged" or "behind" means a branch commit.
reach="$(gh api "repos/verJSON/.github/compare/$archive_sha...main" --jq '.status')" \
  || unanswered "Gate L: could not compare archive $archive_sha with verJSON/.github main"
case "$reach" in
  ahead|identical) ;;
  *) refuse "Gate L: archive $archive_sha is not reachable from verJSON/.github main ($reach)" ;;
esac

printf 'cited\t%s\n' "$run_id" >"$result_file"
exit 0
