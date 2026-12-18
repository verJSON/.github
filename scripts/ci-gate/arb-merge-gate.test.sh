#!/usr/bin/env bash
# Exercises scripts/ci-gate/arb-merge-gate.sh (ADR 0514) against a stubbed `gh`, a
# stand-in merge assertion and a stand-in receipt verifier, then runs the real
# arb-consensus-citation.sh once to prove the evidence it hands the gate.
#
# Every negative case asserts the exit code and the gate's reason.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fails=0
pass() { printf 'ok   - %s\n' "$1"; }
fail() { printf 'FAIL - %s\n' "$1"; fails=$((fails + 1)); }

REPO=verJSON/verjson-editor
PR=604
HEAD_SHA=42b781969c80cba830a3728ec6e4ae7a438f3de8
OTHER_SHA=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
ARCHIVE_SHA=fcd9159d731d2ce704e40fffce0000000000abcd
RUN=arb-ed594-r2

# The gate runs from a canonical tree: itself, its config, and the files it calls.
tree="$tmp/tree"
mkdir -p "$tree/scripts/ci-gate" "$tree/config" "$tmp/bin"
cp "$here/arb-merge-gate.sh" "$tree/scripts/ci-gate/"
cp "$root/config/arb-merge-gate.json" "$tree/config/"
cat >"$tree/scripts/assert-mergeable-head.sh" <<'SH'
#!/usr/bin/env bash
# Stand-in: Gate R writes the citation evidence only on a promotion-enabled base.
[ -z "${FAKE_ASSERT_EVIDENCE:-}" ] || printf '%s\n' "$FAKE_ASSERT_EVIDENCE" >"$ARB_CITATION_EVIDENCE"
[ "${FAKE_ASSERT_STATUS:-0}" -ne 0 ] || echo true
exit "${FAKE_ASSERT_STATUS:-0}"
SH
cat >"$tree/scripts/ci-gate/independent-review-receipt.sh" <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$RECEIPT_CALLS"
[ -z "${FAKE_RECEIPT_EVIDENCE:-}" ] || printf '%s\n' "$FAKE_RECEIPT_EVIDENCE" >"$ARB_CITATION_EVIDENCE"
exit "${FAKE_RECEIPT_STATUS:-0}"
SH

cat >"$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
set -uo pipefail
args="$*"
case "$args" in
  "api repos/$TARGET/pulls/$PR")
    [ "${FAIL_PR:-0}" -eq 0 ] || { echo "gh: Server Error (HTTP 502)" >&2; exit 1; }
    printf '%s\n' "$PR_FIXTURE" ;;
  "api --paginate repos/$TARGET/pulls/$PR/files?per_page=100")
    printf '%s\n' "$FILES_FIXTURE" ;;
  "api repos/verJSON/.github/compare/"*"...main --jq .status")
    [ "${FAIL_COMPARE:-0}" -eq 0 ] || { echo "gh: Server Error (HTTP 502)" >&2; exit 1; }
    printf '%s\n' "${COMPARE_STATUS:-ahead}" ;;
  *) echo "gh: unstubbed call: $args" >&2; exit 1 ;;
esac
GH
chmod +x "$tmp/bin/gh"
export PATH="$tmp/bin:$PATH" RECEIPT_CALLS="$tmp/receipt-calls" PR

pr_fixture() { # head draft labels-json title [head-repo]
  jq -nc --arg head "$1" --argjson draft "$2" --argjson labels "$3" --arg title "$4" \
    --arg repo "$TARGET" --arg head_repo "${5:-$TARGET}" '
    {state: "open", draft: $draft, title: $title, changed_files: 2,
     labels: ($labels | map({name: .})),
     head: {sha: $head, repo: {full_name: $head_repo}},
     base: {ref: "main", repo: {full_name: $repo, default_branch: "main"}}}'
}
files_fixture() { # head path...
  local head="$1"; shift
  printf '%s\n' "$@" | jq -Rnc --arg head "$head" --arg repo "$TARGET" '
    [inputs | {filename: ., status: "modified",
      contents_url: "https://api.github.com/repos/\($repo)/contents/\(.)?ref=\($head)"}]'
}
cited_evidence() { # bound-key bound-head status
  jq -nc --arg key "$1" --arg head "$2" --arg status "$3" --arg run "$RUN" --arg sha "$ARCHIVE_SHA" '
    {lane: "cited", citation_review_id: 7, run_id: $run, slate_digest: ("a" * 64),
     archive_repo: "verJSON/.github", archive_sha: $sha,
     archive_path: "docs/decisions/0512-x-arb/arb-record.md",
     slate: {run_id: $run, status: $status, heads: {($key): $head}}}'
}

reset() {
  export TARGET="$REPO"
  export PR_FIXTURE; PR_FIXTURE="$(pr_fixture "$HEAD_SHA" false '["arb-merge-ready"]' 'fix(pdf): code-run hangs')"
  export FILES_FIXTURE; FILES_FIXTURE="$(files_fixture "$HEAD_SHA" src/pdf/paint.ts src/pdf/paint.test.ts)"
  export FAKE_ASSERT_STATUS=0
  export FAKE_ASSERT_EVIDENCE; FAKE_ASSERT_EVIDENCE="$(cited_evidence "verJSON/verjson-editor#$PR" "$HEAD_SHA" APPROVED)"
  unset FAKE_RECEIPT_EVIDENCE FAKE_RECEIPT_STATUS FAIL_PR FAIL_COMPARE COMPARE_STATUS
  : >"$RECEIPT_CALLS"
}

run_gate() { # [repo]
  OUT="$(bash "$tree/scripts/ci-gate/arb-merge-gate.sh" "${1:-$TARGET}" "$PR" "$HEAD_SHA" "$tmp/result" 2>&1)"
  RC=$?
}
expect() { # name rc reason
  if [ "$RC" -eq "$2" ] && grep -qF -- "$3" <<<"$OUT"; then pass "$1"
  else fail "$1 (exit $RC, wanted $2 and '$3'): $OUT"; fi
}

reset; rm -f "$tmp/result"; run_gate
if [ "$RC" -eq 0 ] && [ "$(cat "$tmp/result")" = "cited	$RUN" ] && [ ! -s "$RECEIPT_CALLS" ]; then
  pass "a cited head the archived slate binds is admitted without a second receipt read"
else fail "cited happy path (exit $RC): $OUT"; fi

reset; export TARGET=verJSON/verjson-access; run_gate
expect "a repository outside the config is refused" 1 "is not a repository the merge-gate App serves"

reset; PR_FIXTURE="$(pr_fixture "$HEAD_SHA" true '["arb-merge-ready"]' t)"; run_gate
expect "a draft is refused" 1 "is a draft"
reset; PR_FIXTURE="$(pr_fixture "$OTHER_SHA" false '["arb-merge-ready"]' t)"; run_gate
expect "a moved head is refused" 1 "head is $OTHER_SHA"
reset; PR_FIXTURE="$(pr_fixture "$HEAD_SHA" false '["arb-merge-ready","Do__Not--Merge"]' t)"; run_gate
expect "a normalized DO NOT MERGE label holds" 1 "carries a hold label"
reset; PR_FIXTURE="$(pr_fixture "$HEAD_SHA" false '["arb-merge-ready"]' '[do not merge] wip')"; run_gate
expect "a DO NOT MERGE title holds" 1 "is titled DO NOT MERGE"
reset; PR_FIXTURE="$(pr_fixture "$HEAD_SHA" false '[]' t)"; run_gate
expect "a pull request without the request label is not a candidate" 1 "does not carry the arb-merge-ready label"
reset; PR_FIXTURE="$(pr_fixture "$HEAD_SHA" false '["arb-merge-ready"]' t someone/fork)"; run_gate
expect "a fork is refused" 1 "comes from another repository"
reset; export FAIL_PR=1; run_gate
expect "an unreadable pull request is unanswered" 3 "could not read"

for path in .github/workflows/ci.yml .github/CODEOWNERS deploy/allowed_signers infra/secrets.ts \
    config/RuleSet.json .releaserc.json src/billing/plan.ts packages/x/action.yml; do
  reset; FILES_FIXTURE="$(files_fixture "$HEAD_SHA" src/a.ts "$path")"; run_gate
  expect "Tier C path $path stays owner-merged" 1 "$path is a Tier C path"
done
reset
FILES_FIXTURE="$(jq -c '.[1] += {status: "renamed", previous_filename: "CODEOWNERS"}' <<<"$FILES_FIXTURE")"
run_gate
expect "a rename away from a Tier C path is Tier C" 1 "CODEOWNERS is a Tier C path"
reset; FILES_FIXTURE="$(files_fixture "$HEAD_SHA" src/a.ts)"; run_gate
expect "a file list shorter than changed_files is refused" 1 "is incomplete"
reset; FILES_FIXTURE="$(files_fixture "$OTHER_SHA" src/a.ts src/b.ts)"; run_gate
expect "another head's file list cannot vouch" 1 "does not describe head"

reset; export FAKE_ASSERT_STATUS=6 FAKE_ASSERT_EVIDENCE=; run_gate
expect "a refused assertion refuses" 1 "refused head $HEAD_SHA (exit 6)"
reset; export FAKE_ASSERT_STATUS=1 FAKE_ASSERT_EVIDENCE=; run_gate
expect "an unevaluated assertion is unanswered" 3 "could not be evaluated"

reset; export FAKE_ASSERT_EVIDENCE= FAKE_RECEIPT_STATUS=1; run_gate
if [ "$RC" -eq 1 ] && grep -qF "no valid ADR 0202 receipt" <<<"$OUT" && [ -s "$RECEIPT_CALLS" ]; then
  pass "without Gate R in the assertion, the gate runs the receipt verifier and honours its refusal"
else fail "receipt fallback refusal (exit $RC): $OUT"; fi
reset; export FAKE_ASSERT_EVIDENCE= FAKE_RECEIPT_EVIDENCE; FAKE_RECEIPT_EVIDENCE="$(cited_evidence "verJSON/verjson-editor#$PR" "$HEAD_SHA" APPROVED)"; run_gate
expect "the receipt fallback admits a valid cited head" 0 ""
reset; export FAKE_ASSERT_EVIDENCE= FAKE_RECEIPT_STATUS=3; run_gate
expect "an unreadable receipt is unanswered" 3 "could not read its evidence"
reset; export FAKE_ASSERT_EVIDENCE=; run_gate
expect "a verifier pass that names no lane is refused" 1 "without saying which lane"

reset; FAKE_ASSERT_EVIDENCE="$(cited_evidence "verJSON/verjson-editor#$PR" "$OTHER_SHA" APPROVED)"; run_gate
expect "a slate bound to another head is refused" 1 "not $HEAD_SHA"
reset; FAKE_ASSERT_EVIDENCE="$(cited_evidence "verJSON/verjson-editor#999" "$HEAD_SHA" APPROVED)"; run_gate
expect "a slate for another pull request is refused" 1 "does not bind verjson/verjson-editor#$PR"
reset; FAKE_ASSERT_EVIDENCE="$(cited_evidence "verJSON/verjson-editor#$PR" "$HEAD_SHA" APPROVED_WITH_CONSTRAINTS)"; run_gate
expect "a constrained approval stays owner-merged" 1 "APPROVED_WITH_CONSTRAINTS is not admissible"
reset; FAKE_ASSERT_EVIDENCE="$(jq -c 'del(.slate.heads)' <<<"$FAKE_ASSERT_EVIDENCE")"; run_gate
expect "a slate that binds no head is refused" 1 "binds no head"
reset; export COMPARE_STATUS=diverged; run_gate
expect "a branch-commit archive cannot approve" 1 "is not reachable from verJSON/.github main (diverged)"
reset; export FAIL_COMPARE=1; run_gate
expect "an unreadable comparison is unanswered" 3 "could not compare"

reset; FAKE_ASSERT_EVIDENCE='{"lane":"archive-only"}'; run_gate
expect "the archive-only lane is not served outside verJSON/.github" 1 "the archive-only lane is not one"
reset; export TARGET=verJSON/.github
PR_FIXTURE="$(pr_fixture "$HEAD_SHA" false '["arb-merge-ready"]' 'docs(adr): archive a board')"
FILES_FIXTURE="$(files_fixture "$HEAD_SHA" docs/decisions/0600-x-arb/README.md docs/decisions/0600-x-arb/arb-record.md)"
FAKE_ASSERT_EVIDENCE='{"lane":"archive-only"}'; rm -f "$tmp/result"; run_gate
if [ "$RC" -eq 0 ] && [[ "$(cat "$tmp/result")" == archive-only$'\t'* ]]; then
  pass "an ADR 0309 archive in verJSON/.github is admitted on the archive-only lane"
else fail "archive lane (exit $RC): $OUT"; fi
FAKE_ASSERT_EVIDENCE="$(cited_evidence "verJSON/.github#$PR" "$HEAD_SHA" APPROVED)"; run_gate
expect "a cited verJSON/.github change stays owner-merged" 1 "the cited lane is not one"
FILES_FIXTURE="$(files_fixture "$HEAD_SHA" docs/decisions/0600-x-arb/README.md .github/workflows/x.yml)"
FAKE_ASSERT_EVIDENCE='{"lane":"archive-only"}'; run_gate
expect "Tier C refuses before any lane in verJSON/.github" 1 ".github/workflows/x.yml is a Tier C path"

# --- The real citation verifier hands the gate its evidence ------------------------------
slate="$(jq -nc --arg run "$RUN" --arg head "$HEAD_SHA" \
  '{heads: {"verJSON/verjson-editor#604": $head}, run_id: $run, status: "APPROVED"}')"
digest="$(printf '%s' "$slate" | sha256sum | awk '{print $1}')"
record="# chair"$'\n'"\`\`\`canonical-slate-json"$'\n'"$slate"$'\n'"\`\`\`"$'\n'
archive_path=docs/decisions/0512-x-arb/arb-record.md
citation="<!-- arb-consensus:v1 run:$RUN slate:$digest archive:verJSON/.github@$ARCHIVE_SHA:$archive_path -->"
reviews="$(jq -nc --arg head "$HEAD_SHA" --arg body "$citation" \
  '[{id: 11, state: "COMMENTED", commit_id: $head, user: {login: "publisher", type: "User"}, body: $body}]')"
printf '%s\n' "$reviews" >"$tmp/reviews.json"
mkdir -p "$tmp/real-bin"
cat >"$tmp/real-bin/gh" <<'GH'
#!/usr/bin/env bash
args="$*"
case "$args" in
  *"/collaborators/publisher/permission"*) echo maintain ;;
  *"/contents/"*) jq -nc --arg c "$RECORD_B64" --arg p "$ARCHIVE_PATH" '{type: "file", path: $p, encoding: "base64", content: $c}' ;;
  *"/pulls/604/reviews/11") jq -c '.[0]' <<<"$REVIEWS" ;;
  *) echo "gh: unstubbed call: $args" >&2; exit 1 ;;
esac
GH
chmod +x "$tmp/real-bin/gh"
evidence="$tmp/real-evidence.json"
OUT="$(PATH="$tmp/real-bin:$PATH" RECORD_B64="$(printf '%s' "$record" | base64 -w0)" ARCHIVE_PATH="$archive_path" \
  REVIEWS="$reviews" ARB_CITATION_EVIDENCE="$evidence" \
  bash "$here/arb-consensus-citation.sh" verJSON/verjson-editor 604 "$HEAD_SHA" 12 "$tmp/reviews.json" 2>&1)"
RC=$?
if [ "$RC" -eq 0 ] && jq -e --arg sha "$ARCHIVE_SHA" --arg head "$HEAD_SHA" '
    .lane == "cited" and .archive_sha == $sha and .citation_review_id == 11
    and .slate.heads["verJSON/verjson-editor#604"] == $head and .slate.status == "APPROVED"' "$evidence" >/dev/null; then
  pass "arb-consensus-citation.sh writes the verified citation and slate as evidence"
else fail "citation evidence (exit $RC): $OUT $(cat "$evidence" 2>/dev/null)"; fi
rm -f "$evidence"
OUT="$(PATH="$tmp/real-bin:$PATH" RECORD_B64="$(printf '%s' "$record" | base64 -w0)" ARCHIVE_PATH="$archive_path" \
  REVIEWS="$reviews" bash "$here/arb-consensus-citation.sh" verJSON/verjson-editor 604 "$HEAD_SHA" 12 "$tmp/reviews.json" 2>&1)"
RC=$?
if [ "$RC" -eq 0 ] && [ ! -e "$evidence" ]; then pass "without ARB_CITATION_EVIDENCE the verifier writes nothing"
else fail "citation without evidence path (exit $RC): $OUT"; fi

# The merge workflow never reaches for an owner bypass (ADR 0269).
if grep -qE -- '--admin|pr merge --auto' "$root/.github/workflows/arb-merge-gate.yml"; then
  fail "arb-merge-gate.yml must merge without an admin bypass or auto-merge"
else pass "arb-merge-gate.yml merges without an admin bypass or auto-merge"; fi

[ "$fails" -eq 0 ] || { echo "$fails failure(s)"; exit 1; }
echo "all arb-merge-gate checks passed"
