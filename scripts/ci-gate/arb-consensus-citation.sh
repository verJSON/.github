#!/usr/bin/env bash
# Companion to independent-review-receipt.sh (ADR 0271 / #2184 Gate R).
#
# After an ADR 0202 exact-head marker receipt is selected, require a *preceding*
# COMMENTED review on the same head whose entire trimmed body is the canonical
# arb-consensus citation marker, then fail-closed-verify the cited slate digest
# against an immutable archived chair record / ledger locator.
#
# The ADR 0202 marker body stays digest-free. Digest and run id live only here.
#
# usage: arb-consensus-citation.sh <owner/repo> <pr-number> <40-hex-head> \
#          <receipt-review-id> <reviews-json-file>
#
# reviews-json-file is the paginated reviews array already fetched by the receipt
# verifier (jq -s '.' shape: array of page arrays, or a flat array). Exit codes
# match independent-review-receipt.sh: 0 ok, 1 refused, 2 bad args, 3 unanswered.
#
# Archive-only admission lane (ADR 0309): a verJSON/.github pull request whose exact
# head only adds ADR chair records with their READMEs, regenerates the decision index
# and adds NEXT fragments passes without a citation, with a ::notice:: naming the lane,
# once each added record parses as a cited archive would. Any other pull request falls
# back to the citation requirement; an unreadable file list or record exits 3.
set -euo pipefail

[ "$#" -eq 5 ] || {
  echo "usage: $0 <owner/repo> <pr-number> <40-hex-head> <receipt-review-id> <reviews-json-file>" >&2
  exit 2
}
TARGET_REPO="$1"
PR_NUMBER="$2"
EXPECTED_HEAD_SHA="$3"
RECEIPT_REVIEW_ID="$4"
REVIEWS_FILE="$5"

[[ "$TARGET_REPO" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+$ ]] \
  || { echo "::error::target repository identity is malformed"; exit 2; }
[[ "$PR_NUMBER" =~ ^[123456789][0123456789]{0,14}$ ]] \
  || { echo "::error::pull request number is malformed"; exit 2; }
[[ "$EXPECTED_HEAD_SHA" =~ ^[0123456789abcdef]{40}$ ]] \
  || { echo "::error::expected head SHA is malformed"; exit 2; }
[[ "$RECEIPT_REVIEW_ID" =~ ^[123456789][0123456789]{0,17}$ ]] \
  || { echo "::error::receipt review id is malformed"; exit 2; }
[ -f "$REVIEWS_FILE" ] || { echo "::error::reviews json file is missing"; exit 2; }

# Exact citation marker. Digest stays out of the ADR 0202 receipt marker.
# archive locator: owner/repo@40-hex:relative/path (no .., no absolute path).
citation_re='^<!-- arb-consensus:v1 run:(arb-[A-Za-z0-9][A-Za-z0-9._-]{1,62}) slate:([0-9a-f]{64}) archive:([A-Za-z0-9._-]+/[A-Za-z0-9._-]+)@([0-9a-f]{40}):([A-Za-z0-9._/-]+[A-Za-z0-9._-]) -->$'

# Print the decoded content of <path> at <ref> in <repo>. On failure print the reason
# and return 3 when the read failed or its response is malformed (unanswered), or 1
# when the record is refused. Parse .content locally so test stubs that return the
# Contents JSON object work without implementing gh's --jq filter.
read_record_text() { # repo ref path
  local repo="$1" ref="$2" path="$3" json verdict err_file text err
  local locator="arb-consensus archive $repo@$ref:$path"
  # gh api ?ref= must sit beside a live sha guard (default-branch-uri-encoding.test.sh).
  [[ "$ref" =~ ^[0-9a-f]{40}$ ]] || {
    printf 'arb-consensus archive ref %s is not a 40-hex object name' "$ref"
    return 1
  }
  json="$(gh api "repos/$repo/contents/$path?ref=$ref")" || {
    printf 'could not fetch %s' "$locator"
    return 3
  }
  # One parse. A directory answers with an array, and a symlink to a non-file or a
  # submodule with an object of its own type and no content: definite answers, refused.
  # A symlink to a file answers as the target file at the target's path, so only a file
  # served at the requested path is that file, and only base64 carries its bytes.
  verdict="$(jq -er --arg path "$path" '
      def shown: gsub("[[:cntrl:]]"; " ");
      if type == "array" then "refuse\tis a directory"
      elif type == "object" and (.type | type) == "string" and .type != "file" then
        "refuse\tis a \(.type | shown), not a file"
      elif type == "object" and .type == "file" and (.path | type) == "string"
        and (.encoding | type) == "string" and (.content | type) == "string" then
        if .path != $path then "refuse\tis served as \(.path | shown)"
        elif .encoding != "base64" then "refuse\tis encoded as \(.encoding | shown), not base64"
        else "content\t\(.content)" end
      else error("malformed contents response") end' <<<"$json" 2>/dev/null)" || {
    printf '%s returned a malformed contents response' "$locator"
    return 3
  }
  [[ "$verdict" == content$'\t'* ]] || {
    printf '%s %s' "$locator" "${verdict#refuse$'\t'}"
    return 1
  }
  # Decode and check the bytes in Python: Bash drops NUL bytes before anything hashes them.
  err_file="$(mktemp)"
  text="$(python3 -c '
import base64, binascii, re, sys
try:
    data = base64.b64decode(re.sub(r"\s", "", sys.stdin.read()), validate=True)
except (binascii.Error, ValueError):
    sys.exit("is not decodable")
if not data:
    sys.exit("has no content")
if b"\0" in data:
    sys.exit("contains a NUL byte")
try:
    data.decode("utf-8")
except UnicodeDecodeError:
    sys.exit("is not valid UTF-8")
sys.stdout.buffer.write(data)
' <<<"${verdict#content$'\t'}" 2>"$err_file")" || {
    err="$(tr -d '\r' <"$err_file")"
    err="${err%%$'\n'*}"
    rm -f "$err_file"
    printf '%s %s' "$locator" "${err:-could not be decoded}"
    return 1
  }
  rm -f "$err_file"
  printf '%s' "$text"
}

# Encoding (ADR 0271): UTF-8 bytes of the single-line JSON object inside the first
# ```canonical-slate-json fence, with one trailing newline removed if present.
# Schema: JSON object whose string run_id is non-empty. Prints "<digest>\t<run_id>",
# or the specific reason and returns 1.
parse_slate_fence() { # record-text
  local err_file out err
  err_file="$(mktemp)"
  out="$(python3 -c '
import hashlib, json, re, sys
text = sys.stdin.read()
match = re.search(
    r"^[ \t]*```canonical-slate-json\r?\n(.*?)^[ \t]*```",
    text,
    re.M | re.S,
)
if match is None:
    sys.stderr.write("arb-consensus archive has no canonical-slate-json fence\n")
    sys.exit(1)
body = match.group(1)
if body.endswith("\n"):
    body = body[:-1]
if body.endswith("\r"):
    body = body[:-1]
if "\n" in body or "\r" in body:
    sys.stderr.write("canonical-slate-json fence must contain a single JSON line\n")
    sys.exit(1)
if not body:
    sys.stderr.write("canonical-slate-json fence is empty\n")
    sys.exit(1)
try:
    obj = json.loads(body)
except json.JSONDecodeError as exc:
    sys.stderr.write(f"canonical-slate-json fence is not valid JSON: {exc}\n")
    sys.exit(1)
if not isinstance(obj, dict):
    sys.stderr.write("canonical-slate-json fence must be a JSON object\n")
    sys.exit(1)
archived_run = obj.get("run_id")
if not isinstance(archived_run, str) or not archived_run:
    sys.stderr.write("canonical-slate-json fence is missing string run_id\n")
    sys.exit(1)
digest = hashlib.sha256(body.encode("utf-8")).hexdigest()
sys.stdout.write(f"{digest}\t{archived_run}\n")
' <<<"$1" 2>"$err_file")" || {
    # Read the whole stderr file, then take the first line — do not pipe into
    # head (pipefail-sigpipe / #1430).
    err="$(tr -d '\r' <"$err_file")"
    err="${err%%$'\n'*}"
    rm -f "$err_file"
    printf '%s' "${err:-arb-consensus archive slate verification failed}"
    return 1
  }
  rm -f "$err_file"
  printf '%s' "$out"
}

MAX_CANDIDATE_LOOKUPS=20
select_preceding_citation() {
  # Walk privileged COMMENTED reviews from highest id down; skip junk comments
  # whose body is not the canonical citation marker so an intervening note cannot
  # hide a lower-id valid citation (#2184 / Bugbot).
  local reviews_json="$1" rid rlogin role attempts=0 body
  local -A seen_role=()
  while IFS=$'\t' read -r rid rlogin body; do
    [ -n "$rid" ] || continue
    # Only citation-shaped rows cost a permission lookup, so only they count toward the
    # cap: a flood of other COMMENTED reviews cannot push a valid citation out of reach.
    [[ "$body" =~ $citation_re ]] || continue
    # Each author costs one lookup however many rows they post, so the cap counts distinct
    # authors: one account cannot exhaust it to hide a valid citation.
    if [ -n "${seen_role[$rlogin]+x}" ]; then
      role="${seen_role[$rlogin]}"
    else
      attempts=$((attempts + 1))
      [ "$attempts" -le "$MAX_CANDIDATE_LOOKUPS" ] || return 1
      role="$(gh api "repos/$TARGET_REPO/collaborators/$rlogin/permission" \
        --jq '.role_name // ""')" || {
        echo "::error::could not read the repository permission of $rlogin on $TARGET_REPO" >&2
        return 3
      }
      seen_role[$rlogin]="$role"
    fi
    case "$role" in
      admin|maintain)
        printf '%s\t%s\t%s\n' "$rid" "$rlogin" "$body"
        return 0
        ;;
    esac
  done < <(jq -r --arg head "$EXPECTED_HEAD_SHA" --argjson receipt "$RECEIPT_REVIEW_ID" '
      (if type == "array" and (.[0] | type) == "array" then [.[][]] else . end) as $all
      | [ $all[]
        | select(
            (.id | tonumber) < $receipt and
            .commit_id == $head and
            .state == "COMMENTED" and
            .user.type == "User" and
            (.user.login | type == "string" and test("^[A-Za-z0-9][A-Za-z0-9-]*$")) and
            (.body | type == "string")
          )
        | {id, login: .user.login, body: (.body | gsub("^\\s+|\\s+$"; ""))}
      ]
      | sort_by(.id) | reverse
      | .[] | [.id, .login, .body] | @tsv
    ' <<<"$reviews_json")
  return 1
}

# Archive-only admission lane (ADR 0309 / #2285). A verJSON/.github pull request that
# only archives ARB chair records needs no citation of its own: requiring one is
# circular. Prints the reason the lane does not apply and returns 1, or returns 0.
readonly PR_FILES_PAGE_SIZE=100
readonly ADR_DIRECTORY_RE='^docs/decisions/[0-9]{4}-[a-z0-9][a-z0-9-]*/'
archive_only_lane() {
  local files outside unpaired tree irregular records record text status
  # One request only: pages are separate requests against a base that can move between
  # them, so a paginated list can skip a row.
  files="$(gh api "repos/$TARGET_REPO/pulls/$PR_NUMBER/files?per_page=$PR_FILES_PAGE_SIZE" | jq -c '
      if type == "array" and all(.[]; type == "object" and (.filename | type == "string")
        and (.status | type == "string"))
      then . else error("not a file list") end')" || {
    printf 'could not list the files of %s#%s' "$TARGET_REPO" "$PR_NUMBER"
    return 3
  }
  # The list is the current head's, which can move after the receipt. Each entry's
  # contents_url names its commit: the head, or the base for a removed file. A list of
  # any other head cannot vouch for the one being merged, archive-shaped or not.
  jq -e --arg head "$EXPECTED_HEAD_SHA" 'all(.[] | select(.status != "removed");
      .contents_url | type == "string" and test("[?&]ref=" + $head + "(&|\\z)"))' <<<"$files" >/dev/null || {
    printf 'the file list of %s#%s does not describe head %s' "$TARGET_REPO" "$PR_NUMBER" "$EXPECTED_HEAD_SHA"
    return 3
  }
  # A full page may continue on another, which this single read never sees.
  [ "$(jq length <<<"$files")" -lt "$PR_FILES_PAGE_SIZE" ] || {
    printf 'the file list fills a page of %s rows, so it is not read in one request' "$PR_FILES_PAGE_SIZE"
    return 1
  }
  # jq's `$` also matches before a trailing newline, so every lane pattern ends at `\z`.
  # Every changed file is an added record, an added ADR README, the regenerated
  # decision index, or an added release-note fragment; anything else needs a citation.
  outside="$(jq -r --arg adr "$ADR_DIRECTORY_RE" 'first(.[] | select(
      (.status == "added" and (.filename | test($adr + "(arb-record|README)[.]md\\z")))
      or (.status == "modified" and .filename == "docs/decisions/README.md")
      or (.status == "added" and (.filename | test("^NEXT/[A-Za-z0-9][A-Za-z0-9._-]*[.]md\\z")))
      | not)
    | "\(.filename | gsub("[[:cntrl:]]"; " ")) (\(.status))") // empty' <<<"$files")" \
    || { printf 'could not evaluate the archive-only shape'; return 3; }
  [ -z "$outside" ] || { printf '%s is outside the archive-only shape' "$outside"; return 1; }
  unpaired="$(jq -r '[.[] | .filename | select(startswith("docs/decisions/") and . != "docs/decisions/README.md")
      | capture("^(?<dir>docs/decisions/[^/]+/)(?<file>.+)\\z")]
    | group_by(.dir) | map(select((map(.file) | sort) != ["README.md", "arb-record.md"]) | .[0].dir)
    | first(.[]) // empty' <<<"$files")" || { printf 'could not evaluate the archive-only shape'; return 3; }
  [ -z "$unpaired" ] || { printf '%s must add both README.md and arb-record.md' "$unpaired"; return 1; }
  # The head's tree, not the Contents API, says what each path is: the Contents API
  # follows symlinks. Every listed path must be a regular, non-executable blob.
  # gh api git/trees/ must sit beside a live sha guard (default-branch-uri-encoding.test.sh).
  [[ "$EXPECTED_HEAD_SHA" =~ ^[0-9a-f]{40}$ ]] || {
    printf 'head %s is not a 40-hex object name' "$EXPECTED_HEAD_SHA"
    return 3
  }
  tree="$(gh api "repos/$TARGET_REPO/git/trees/$EXPECTED_HEAD_SHA?recursive=1" | jq -c '
      if type == "object" and (.truncated | type == "boolean") and (.tree | type == "array")
      then . else error("not a tree") end')" || {
    printf 'could not read the tree of %s@%s' "$TARGET_REPO" "$EXPECTED_HEAD_SHA"
    return 3
  }
  [ "$(jq -r .truncated <<<"$tree")" = false ] || {
    printf 'the tree of head %s is truncated' "$EXPECTED_HEAD_SHA"
    return 1
  }
  irregular="$(printf '%s\n%s\n' "$tree" "$files" | jq -rs --arg head "$EXPECTED_HEAD_SHA" '
      .[0].tree as $entries | .[1] as $files
      | ($entries | map({key: (.path | tostring), value: "\(.type) \(.mode)"}) | from_entries) as $at
      | first($files[] | select(.status != "removed") | .filename | select($at[.] != "blob 100644")
        | "\(gsub("[[:cntrl:]]"; " ")) is not a regular file at head \($head) (\($at[.] // "absent"))")
      // empty')" || { printf 'could not evaluate the archive-only shape'; return 3; }
  [ -z "$irregular" ] || { printf '%s' "$irregular"; return 1; }
  records="$(jq -r --arg adr "$ADR_DIRECTORY_RE" '.[] | select(.status == "added")
    | .filename | select(test($adr + "arb-record[.]md\\z"))' <<<"$files")" \
    || { printf 'could not evaluate the archive-only shape'; return 3; }
  [ -n "$records" ] || { printf 'the pull request adds no arb-record.md'; return 1; }
  while IFS= read -r record; do
    text="$(read_record_text "$TARGET_REPO" "$EXPECTED_HEAD_SHA" "$record")" || {
      status=$?
      printf '%s' "$text"
      return "$status"
    }
    text="$(parse_slate_fence "$text")" || { printf '%s: %s' "$record" "$text"; return 1; }
  done <<<"$records"
}

# Fall back to the citation requirement when the lane does not apply, keeping its reason.
lane_reason=""
target_repo_cf="$(printf '%s' "$TARGET_REPO" | tr '[:upper:]' '[:lower:]')"
if [ "$target_repo_cf" = "verjson/.github" ]; then
  lane_status=0
  lane_reason="$(archive_only_lane)" || lane_status=$?
  case "$lane_status" in
    0)
      echo "::notice::archive-only admission lane: $TARGET_REPO#$PR_NUMBER head $EXPECTED_HEAD_SHA only archives ARB chair records; no arb-consensus citation is required (ADR 0309)"
      exit 0
      ;;
    1) ;;
    *) echo "::error::$lane_reason"; exit 3 ;;
  esac
fi

reviews="$(cat "$REVIEWS_FILE")"
selected="$(select_preceding_citation "$reviews")" || {
  status=$?
  [ "$status" -eq 3 ] && exit 3
  echo "::error::an exact-head preceding arb-consensus citation COMMENT is required before autonomous merge${lane_reason:+; the archive-only admission lane does not apply: $lane_reason}"
  exit 1
}

citation_id="$(cut -f1 <<<"$selected")"
citation_login="$(cut -f2 <<<"$selected")"
citation_body="$(cut -f3- <<<"$selected")"

[[ "$citation_body" =~ $citation_re ]] \
  || { echo "::error::preceding arb-consensus citation COMMENT on review $citation_id is not the canonical marker"; exit 1; }
run_id="${BASH_REMATCH[1]}"
slate_digest="${BASH_REMATCH[2]}"
archive_repo="${BASH_REMATCH[3]}"
archive_sha="${BASH_REMATCH[4]}"
archive_path="${BASH_REMATCH[5]}"

[[ "$archive_path" != *..* && "$archive_path" != /* && "$archive_path" == *[!/] ]] \
  || { echo "::error::arb-consensus archive locator path is unsafe"; exit 1; }

# Fail closed: only the org policy repository's chair records are trusted archives.
# A self-authored file in the PR repo (or any other locator) cannot satisfy Gate R.
archive_repo_cf="$(printf '%s' "$archive_repo" | tr '[:upper:]' '[:lower:]')"
[ "$archive_repo_cf" = "verjson/.github" ] \
  || { echo "::error::arb-consensus archive locator must name verJSON/.github, not $archive_repo"; exit 1; }
[[ "$archive_path" =~ ^docs/decisions/[A-Za-z0-9._-]+/arb-record\.md$ ]] \
  || { echo "::error::arb-consensus archive path must be docs/decisions/<adr>/arb-record.md"; exit 1; }

# Fail closed: recompute SHA-256 over the archive's canonical-slate-json fence
# (ADR 0271 / #2189). Substring presence of the digest string is not enough.
archive_text="$(read_record_text "$archive_repo" "$archive_sha" "$archive_path")" || {
  status=$?
  echo "::error::$archive_text"
  exit "$status"
}
slate_verify_out="$(parse_slate_fence "$archive_text")" || {
  echo "::error::$slate_verify_out"
  exit 1
}
IFS=$'\t' read -r computed_digest archived_run_id <<<"$slate_verify_out"
[[ "$computed_digest" =~ ^[0-9a-f]{64}$ ]] \
  || { echo "::error::arb-consensus archive slate digest computation failed"; exit 1; }
[ "$archived_run_id" = "$run_id" ] \
  || { echo "::error::arb-consensus archive run_id $archived_run_id does not match citation run id $run_id"; exit 1; }
[ "$computed_digest" = "$slate_digest" ] \
  || { echo "::error::arb-consensus archive slate digest $computed_digest does not match citation digest $slate_digest"; exit 1; }

# The archived board must have approved this pull request at this head (ADR 0521).
# Digest and run id prove only which record is cited; without this binding any approving
# record on main could be replayed on an unrelated pull request. The slate names its
# subject either as heads {"owner/repo#n": sha} or as pr "owner/repo#n" with head sha.
# Every verdict field the slate carries must approve; a field this check does not know
# is not consulted, but a known one that disagrees refuses.
approval="$(python3 -c '
import json, re, sys
text, repo, pr, head = sys.stdin.read(), sys.argv[1], sys.argv[2], sys.argv[3]
match = re.search(r"^[ \t]*```canonical-slate-json\r?\n(.*?)^[ \t]*```", text, re.M | re.S)
slate = json.loads(match.group(1).rstrip("\n").rstrip("\r"))
subject = f"{repo}#{pr}".lower()
approving = {"APPROVED", "APPROVED_WITH_CONSTRAINTS", "ESCALATED_THEN_OWNER_APPROVED"}
def refuse(reason):
    print(reason); sys.exit(0)
if slate.get("status") not in approving:
    refuse("slate status %r is not an approving board outcome" % (slate.get("status"),))
for field, ok in (("merge_decision", {"APPROVED", "APPROVED_AT_EXACT_HEAD"}),
                  ("ledger_status", approving), ("board_status", approving)):
    if field in slate and slate[field] not in ok:
        refuse(f"slate {field} {slate[field]!r} does not approve a merge")
if "board_consensus" in slate and slate["board_consensus"] is not True:
    refuse("slate board_consensus is not true")
if "validator_status" in slate and slate["validator_status"] != "APPROVED":
    refuse("slate validator_status %r is not APPROVED" % (slate["validator_status"],))
if "run_state_verified" in slate and slate["run_state_verified"] is not True:
    refuse("slate run_state_verified is not true")
if "supermajority_met" in slate and slate["supermajority_met"] is not True:
    refuse("slate supermajority_met is not true")
next_ok = {"RUN_VERIFICATION", "MERGE_GATES", "MERGE_UNDER_PLATFORM_GATES_THEN_ROLLOUT", "NONE"}
if "next_action" in slate and slate["next_action"] not in next_ok:
    refuse("slate next_action %r does not lead to a merge" % (slate["next_action"],))
subject_ok = {"APPROVED", "APPROVED_AT_EXACT_HEAD", "MAY_MERGE_AT_PINNED_HEAD_SUBJECT_TO_PLATFORM_GATES"}
subjects = slate.get("subjects", [])
if not isinstance(subjects, list):
    refuse("slate subjects is not a list")
for entry in subjects:
    if not isinstance(entry, dict):
        refuse("slate subjects carries a non-object entry")
    if "merge_decision" in entry and entry["merge_decision"] not in subject_ok:
        refuse("a slate subject records merge_decision %r" % (entry["merge_decision"],))
    if "decision" in entry and entry["decision"] not in {"eligible", "conditionally_eligible"}:
        refuse("a slate subject records decision %r" % (entry["decision"],))
# delivery_conditions_clear and custody describe delivery readiness after the merge, which
# an architecture approval does not establish; they do not gate the merge (ADR 0521).
if "kind_a_blocking" in slate and slate["kind_a_blocking"] != []:
    refuse("slate kind_a_blocking is not empty")
heads = slate.get("heads")
bound = []
if isinstance(heads, dict):
    bound = [v for k, v in heads.items() if isinstance(k, str) and k.lower() == subject]
elif isinstance(slate.get("pr"), str) and slate["pr"].lower() == subject:
    bound = [slate.get("head")]
if len(bound) != 1:
    refuse(f"the archived slate does not name {repo}#{pr} as its subject")
if bound[0] != head:
    refuse(f"the archived slate approves {repo}#{pr} at {bound[0]!r}, not {head}")
print("ok")
' "$TARGET_REPO" "$PR_NUMBER" "$EXPECTED_HEAD_SHA" <<<"$archive_text")" || {
  echo "::error::arb-consensus archive slate approval could not be evaluated"; exit 1;
}
[ "$approval" = ok ] || { echo "::error::arb-consensus $approval"; exit 1; }

# The archive must be on main, not only on a branch (#2283): a self-consistent record
# pushed to any branch would otherwise satisfy this check. Resolve the branch tip first,
# so a tag named main cannot stand in for it; compare/<archive>...<tip> is "ahead" or
# "identical" exactly when the archive commit is an ancestor of that tip.
[[ "$archive_sha" =~ ^[0-9a-f]{40}$ ]] \
  || { echo "::error::arb-consensus archive commit $archive_sha is not a 40-hex object name"; exit 1; }
main_sha="$(gh api "repos/$archive_repo/git/ref/heads/main" --jq '.object.sha')" || {
  echo "::error::could not read the main branch of $archive_repo"
  exit 3
}
[[ "$main_sha" =~ ^[0-9a-f]{40}$ ]] \
  || { echo "::error::the main branch of $archive_repo did not resolve to a 40-hex commit"; exit 3; }
reach="$(gh api "repos/$archive_repo/compare/$archive_sha...$main_sha" --jq '.status')" || {
  echo "::error::could not compare arb-consensus archive $archive_sha with $archive_repo main"
  exit 3
}
case "$reach" in
  ahead|identical) ;;
  *) echo "::error::arb-consensus archive $archive_sha is not reachable from $archive_repo main ($reach)"; exit 1 ;;
esac
# Reachability alone admits a record that a merged branch added and then removed, or one
# later corrected on main. The record must be present with the same content at the main
# tip; a record absent there cannot be read, which leaves Gate R unanswered (exit 3).
tip_text="$(read_record_text "$archive_repo" "$main_sha" "$archive_path")" || {
  status=$?
  echo "::error::$tip_text at the main tip"
  exit "$status"
}
[ "$tip_text" = "$archive_text" ] \
  || { echo "::error::arb-consensus archive $archive_path differs at the $archive_repo main tip from the cited commit $archive_sha"; exit 1; }

# Re-fetch the citation review to prove it was not edited after listing.
live="$(gh api "repos/$TARGET_REPO/pulls/$PR_NUMBER/reviews/$citation_id")" || {
  echo "::error::could not re-fetch arb-consensus citation review $citation_id"
  exit 1
}
jq -e --argjson id "$citation_id" --arg head "$EXPECTED_HEAD_SHA" \
  --arg login "$citation_login" --arg body "$citation_body" '
    .id == $id and
    .state == "COMMENTED" and
    .commit_id == $head and
    .user.type == "User" and
    .user.login == $login and
    (.body | type == "string" and gsub("^\\s+|\\s+$"; "") == $body)
  ' <<<"$live" >/dev/null || {
    echo "::error::arb-consensus citation review $citation_id is edited, withdrawn, dismissed, or not approving"
    exit 1
  }

printf '%s\t%s\t%s\t%s\n' "$citation_id" "$citation_login" "$run_id" "$slate_digest"
