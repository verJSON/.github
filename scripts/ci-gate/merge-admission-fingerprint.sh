#!/usr/bin/env bash
# Prints one SHA-256 digest of every input the merge-admission evaluation reads for one
# pull-request head (ADR 0260, 2026-11-30 amendment, #2323).
#
#   merge-admission-fingerprint.sh <owner/repo> <head-sha> <pr-number>...
#
# GH_TOKEN reads the inputs. The digest is printed only when every input was read whole;
# any failed or truncated read exits 1 and prints nothing, so no caller can mistake an
# unreadable head for an unchanged one.
set -uo pipefail

usage() { echo "usage: $0 <owner/repo> <head-sha> <pr-number>..." >&2; exit 2; }

# The AI review App, whose merge-admission checks are this producer's output (the same
# binding as MERGE_ADMISSION_APP_ID in merge-admission.sh and assert-mergeable-head.sh).
readonly MERGE_ADMISSION_APP_ID=4528902

unreadable() { printf '::warning::merge-admission could not fingerprint %s head %s: %s\n' "$repo" "$head_sha" "$1" >&2; exit 1; }

# Every record is kept in a file and joined with --slurpfile: a head's inventory routinely
# exceeds the 128 KiB a single argument may carry, and a failed hand-off must never leave
# a digest of less than the whole document. Each single record must also be non-empty:
# jq 1.6 exits 0 on empty input even under -e, which would silently drop the record.
work="$(mktemp -d)" || unreadable "no scratch directory"
trap 'rm -rf "$work"' EXIT

# Reads one paginated listing whose pages each carry total_count beside the array <field>
# into <file>, only when the walk collected exactly that many records: a page walk can
# skip rows while the listing moves, and a short read must not pass for a whole one.
listing() { # label path field file
  gh api --paginate "$2" </dev/null >"$work/pages" || unreadable "could not list the $1"
  jq -cse --arg f "$3" '
      if length > 0 and all(.[]; type == "object" and (.total_count | type) == "number"
                                  and (.[$f] | type) == "array")
      then {total: (map(.total_count) | max), records: [.[][$f][]]}
      else error("malformed") end' "$work/pages" >"$work/listing" || unreadable "the $1 listing is malformed"
  jq -e '(.records | length) == .total' "$work/listing" >/dev/null || unreadable "the $1 listing is truncated"
  jq -c '.records' "$work/listing" >"$4" || unreadable "the $1 listing"
}

# The arguments are checked after every helper is defined, so each API path below sits in
# one block with the constraint that makes it safe (default-branch-uri-encoding.test.sh).
[ "$#" -ge 3 ] || usage
repo="$1"
head_sha="$2"
shift 2
prs=("$@")
[[ "$repo" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+$ ]] || usage
[[ "$head_sha" =~ ^[0123456789abcdef]{40}$ ]] || { echo "usage: $0 <owner/repo> <head-sha> <pr-number>..." >&2; exit 2; }
for pr in "${prs[@]}"; do [[ "$pr" =~ ^[123456789][0123456789]*$ ]] || usage; done

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# The code that turns these inputs into a verdict is an input too: a changed assertion,
# verifier, or producer must re-evaluate every head, not inherit an older verdict.
contract_files=(
  "$here/../assert-mergeable-head.sh"
  "$here/independent-review-receipt.sh"
  "$here/arb-consensus-citation.sh"
  "$here/merge-admission.sh"
  "$here/merge-admission-plan.sh"
  "$here/merge-admission-fingerprint.sh"
  "$here/../../.github/workflows/merge-admission.yml"
)
for file in "${contract_files[@]}"; do
  [ -f "$file" ] && [ -r "$file" ] || unreadable "evaluation contract file ${file#"$here/"} is not readable"
done
contract="$(cat "${contract_files[@]}" | sha256sum | cut -c1-64)" || unreadable "the evaluation contract could not be read"

# The fields of each pull request the assertion and the planner read (gh pr view in
# assert-mergeable-head.sh), and its reviews, which Gate R reads whole.
: >"$work/pulls"
: >"$work/reviews"
for pr in "${prs[@]}"; do
  gh api "repos/$repo/pulls/$pr" </dev/null >"$work/pull" || unreadable "could not read #$pr"
  jq -ce --argjson n "$pr" '
      if type == "object" and .number == $n and (.head.sha | type) == "string"
         and (.base.ref | type) == "string" then
        {number, state, draft, head: {sha: .head.sha, ref: .head.ref, repo: .head.repo.full_name?},
         base: {ref: .base.ref}, author: .user.login}
      else error("not #\($n)") end' "$work/pull" >"$work/record" && [ -s "$work/record" ] \
    || unreadable "#$pr is not a pull request record"
  cat "$work/record" >>"$work/pulls"
  gh api --paginate "repos/$repo/pulls/$pr/reviews?per_page=100" </dev/null >"$work/pages" \
    || unreadable "could not list the reviews of #$pr"
  jq -cse --argjson n "$pr" 'if length > 0 and all(.[]; type == "array") then {pr: $n, reviews: (add | sort_by(.id))}
      else error("malformed") end' "$work/pages" >>"$work/reviews" || unreadable "the reviews of #$pr are malformed"
done

# The archive-only lane (ADR 0309) reads one page of each pull request's file list, which a
# base merge can change without an event to the pull request; it is read the same way here.
: >"$work/files"
for pr in "${prs[@]}"; do
  gh api "repos/$repo/pulls/$pr/files?per_page=100" </dev/null >"$work/page" || unreadable "could not list the files of #$pr"
  jq -ce --argjson n "$pr" 'if type == "array" then {pr: $n, files: .} else error("malformed") end' "$work/page" \
    >"$work/record" && [ -s "$work/record" ] || unreadable "the file list of #$pr is malformed"
  cat "$work/record" >>"$work/files"
done

# Gate R reads each candidate reviewer's live permission, which changes without an event.
: >"$work/permissions"
jq -r '.reviews[] | select(.user.type? == "User") | .user.login' "$work/reviews" | sort -u >"$work/logins" \
  || unreadable "the reviewers"
while IFS= read -r login; do
  [[ "$login" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-]*$ ]] \
    || unreadable "a reviewer login is malformed"
  gh api "repos/$repo/collaborators/$login/permission" </dev/null >"$work/permission" \
    || unreadable "could not read the permission of $login"
  jq -ce --arg l "$login" '
      if (.role_name | type) == "string" and (.permission | type) == "string"
      then {login: $l, permission, role_name} else error("no role") end' "$work/permission" >"$work/record" \
    && [ -s "$work/record" ] || unreadable "the permission of $login is malformed"
  cat "$work/record" >>"$work/permissions"
done <"$work/logins"

# Gate R's citation reads the cited record at the verJSON/.github main tip (ADR 0514): a
# record corrected, removed or newly landed on main changes the verdict without any event
# to this pull request. Record each cited path's blob at main, or its absence; an
# unrelated push to main leaves these unchanged.
: >"$work/archives"
archive_main=""
jq -r --arg head "$head_sha" --slurpfile perms "$work/permissions" '
    # Only what the citation can read: exact-head COMMENTED reviews by a current admin or
    # maintain user, so unprivileged reviews cannot inflate these reads.
    .reviews[]
    | select(.commit_id == $head and .state == "COMMENTED" and .user.type? == "User")
    | select(.user.login as $l | $perms | any(.login == $l and (.role_name == "admin" or .role_name == "maintain")))
    | (.body // "") | gsub("^\\s+|\\s+$"; "")
    | capture("^<!-- arb-consensus:v1 run:[^ ]+ slate:[0-9a-f]{64} archive:(?<repo>[A-Za-z0-9._-]+/[A-Za-z0-9._-]+)@[0-9a-f]{40}:(?<path>[A-Za-z0-9._/-]+) -->$")?
    | select((.repo | ascii_downcase) == "verjson/.github")
    | select(.path | test("^docs/decisions/[A-Za-z0-9._-]+/arb-record\\.md$")) | .path' "$work/reviews" | sort -u >"$work/archive_paths" \
  || unreadable "the cited archives"
[ "$(wc -l <"$work/archive_paths")" -le 20 ] || unreadable "more cited archives than the citation's lookup cap"
while IFS= read -r archive_path; do
  # Only the shape the citation accepts is read; the citation refuses any other path
  # without reading main, so it is no input (and a stray review cannot disable this).
  [[ "$archive_path" =~ ^docs/decisions/[A-Za-z0-9._-]+/arb-record\.md$ && "$archive_path" != *..* ]] || continue
  if [ -z "$archive_main" ]; then
    # The branch tip, as the citation resolves it, so a tag named main cannot stand in.
    gh api "repos/verJSON/.github/git/ref/heads/main" </dev/null >"$work/main_ref" \
      || unreadable "could not read the verJSON/.github main tip"
    archive_main="$(jq -r 'if type == "object" and (.object.sha | type) == "string" then .object.sha else "" end' "$work/main_ref")" \
      || unreadable "the verJSON/.github main tip is malformed"
    [[ "$archive_main" =~ ^[0-9a-f]{40}$ ]] || unreadable "the verJSON/.github main tip is malformed"
  fi
  [[ "$archive_main" =~ ^[0-9a-f]{40}$ ]] || { unreadable "the verJSON/.github main tip is malformed"; exit 1; }
  if gh api "repos/verJSON/.github/contents/$archive_path?ref=$archive_main" </dev/null >"$work/archive" 2>"$work/archive.err"; then
    # The citation also refuses a record served at another path (a symlink) or as a non-file.
    jq -ce --arg p "$archive_path" 'if type == "object" and (.sha | type) == "string"
        then {path: $p, blob: .sha, served: .path, type: .type}
        else error("malformed") end' "$work/archive" >"$work/record" && [ -s "$work/record" ] \
      || unreadable "the cited archive $archive_path is malformed"
  elif grep -q 'HTTP 404' "$work/archive.err"; then
    jq -cn --arg p "$archive_path" '{path: $p, blob: null}' >"$work/record"
  else
    unreadable "could not read the cited archive $archive_path"
  fi
  cat "$work/record" >>"$work/archives"
done <"$work/archive_paths"

# Every evaluation posts a new merge-admission check as the bound App, so those are the
# producer's own output and not an input. Exactly the checks the assertion sets aside are
# dropped, normalized as it normalizes them: the bound App's merge-admission checks still in
# progress, completed as success, or stale. A completed one with any other conclusion is a
# failure the assertion reads, and a same-named check from any other App stays, so both are
# inputs. Each record keeps every field the assertion may read; the pull requests GitHub
# embeds carry the base SHA, which moves on every base push and which the assertion never
# reads, so they are dropped, as are repository records.
listing "check runs" "repos/$repo/commits/$head_sha/check-runs?per_page=100" check_runs "$work/check_runs.raw"
jq -c --argjson app "$MERGE_ADMISSION_APP_ID" '
    [.[] | select(((.name // "") == "merge-admission" and .app.id? == $app
                   and (((.status // "completed") | ascii_upcase) != "COMPLETED"
                        or ((.conclusion // "") | ascii_upcase) == "SUCCESS"
                        or ((.conclusion // "") | ascii_upcase) == "STALE")) | not)
     | del(.pull_requests)]
    | sort_by(.id)' "$work/check_runs.raw" >"$work/check_runs" || unreadable "the check runs"
listing "commit statuses" "repos/$repo/commits/$head_sha/status?per_page=100" statuses "$work/statuses.raw"
jq -c 'sort_by(.id)' "$work/statuses.raw" >"$work/statuses" || unreadable "the commit statuses"
listing "workflow runs" "repos/$repo/actions/runs?head_sha=$head_sha&per_page=100" workflow_runs "$work/runs.raw"
jq -c '[.[] | del(.pull_requests, .repository) | .head_repository |= (.full_name? // null)] | sort_by(.id)' \
  "$work/runs.raw" >"$work/runs" || unreadable "the workflow runs"

# Gate A reads the base ref's rules; Gate W reads when each workflows ruleset last changed.
: >"$work/rules"
: >"$work/rulesets"
: >"$work/ruleset_ids"
jq -r '.base.ref' "$work/pulls" | sort -u >"$work/bases" || unreadable "the base refs"
while IFS= read -r base; do
  base_path="$(jq -rn --arg b "$base" '$b | @uri')"
  [ -n "$base_path" ] || unreadable "base ref $base cannot be encoded"
  gh api --paginate "repos/$repo/rules/branches/$base_path" </dev/null >"$work/pages" \
    || unreadable "could not read the rules of $base"
  jq -cse --arg b "$base" 'if length > 0 and all(.[]; type == "array") then {base: $b, rules: add}
      else error("malformed") end' "$work/pages" >"$work/base_rules" || unreadable "the rules of $base are malformed"
  cat "$work/base_rules" >>"$work/rules"
  while IFS= read -r ruleset_id; do
    ! grep -qx "$ruleset_id" "$work/ruleset_ids" || continue
    printf '%s\n' "$ruleset_id" >>"$work/ruleset_ids"
    gh api "repos/$repo/rulesets/$ruleset_id" </dev/null >"$work/ruleset" || unreadable "could not read ruleset $ruleset_id"
    jq -ce --argjson id "$ruleset_id" 'if (.updated_at | type) == "string" then {id: $id, updated_at}
        else error("unversioned") end' "$work/ruleset" >"$work/record" && [ -s "$work/record" ] \
      || unreadable "ruleset $ruleset_id has no version"
    cat "$work/record" >>"$work/rulesets"
  done < <(jq -r '.rules[] | select(.type == "workflows") | .ruleset_id | numbers' "$work/base_rules")
done <"$work/bases"

# The document is built whole before it is hashed; only then is a digest printed.
jq -cnS --arg contract "$contract" --arg head "$head_sha" \
  --slurpfile pulls "$work/pulls" --slurpfile reviews "$work/reviews" --slurpfile files "$work/files" \
  --slurpfile permissions "$work/permissions" --slurpfile check_runs "$work/check_runs" \
  --slurpfile statuses "$work/statuses" --slurpfile runs "$work/runs" \
  --slurpfile rules "$work/rules" --slurpfile rulesets "$work/rulesets" --slurpfile archives "$work/archives" \
  '{version: 1, contract: $contract, head: $head, pulls: $pulls, reviews: $reviews, files: $files,
    permissions: ($permissions | sort_by(.login)), check_runs: $check_runs[0],
    statuses: $statuses[0], runs: $runs[0], rules: $rules, rulesets: ($rulesets | sort_by(.id)),
    archives: ($archives | sort_by(.path))}' \
  >"$work/document" || unreadable "the fingerprint document could not be built"
digest="$(sha256sum "$work/document" | cut -c1-64)" || unreadable "the fingerprint document could not be hashed"
[[ "$digest" =~ ^[0123456789abcdef]{64}$ ]] || unreadable "the digest is malformed"
printf '%s\n' "$digest"
