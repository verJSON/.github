# ARB chair record — arb-vpn21-r3: scoped delta round for verJSON/verjson-vpn-policy#21

- **Run ID:** `arb-vpn21-r3`. Chained to `arb-vpn21-r2` (`../r2/chair-record.md`; slate `42b0ae9c…0eb5`; CHANGES_REQUESTED, escalated at `5057677`) and to `arb-vpn21-r1` (`../chair-record.md`; slate `bedabf476270d47f8beb9766564215ecc2e9c348211fb47b16affa050b89d0b8`; CHANGES_REQUESTED at `ddbfe17`).
- **Date:** 2026-12-11 (UTC)
- **Subject head:** `3a88f850cf524f2fddaa52c8647960f4957c8f87`. Base main `f0ab55ee87214b728599399d702065e9dc8c1319` is an ancestor of it. PR head re-read after ballots: still `3a88f850cf524f2fddaa52c8647960f4957c8f87`.
- **Verdict: APPROVED. PR #21 may merge at exact head `3a88f850cf524f2fddaa52c8647960f4957c8f87`.** Both verified members unanimously accepted every candidate. There are no delivery conditions. Non-blocking notes are listed below.
- **Ledger slate digest:** `584760467203077ade9bda62d51b93bbacb2365c30179a15902328f01f41f421` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py r3/ledger.json --state r3/RUN.sqlite` reports `ARB ledger valid` (exit 0). Report: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `approval_includes_unverified_votes: []`.
- **change_impact:**
  - `assess` (`change-impact-assess.json`) invalidated the r2 binding, because the slate changed and the amended owner confirmation is decision-class (touches authority and scope). It required a fresh board review, which this round is.
  - `conclude` (`change-impact-conclude.json`) returned `delta_accepted: true` and `original_decision_concluded: true`. Both members' recorded words endorse concluding `arb-vpn21-r1` at `3a88f850cf524f2fddaa52c8647960f4957c8f87`.

## ADR 0271 receipt citation (item 5 / amendment #2189)

The consumer's input is the first `canonical-slate-json` fence below. Its body is a single JSON line, and its SHA-256 is the **citation slate digest**. That digest differs from the ledger slate digest; the ledger digest is carried inside the line.

```canonical-slate-json
{"head":"3a88f850cf524f2fddaa52c8647960f4957c8f87","items":["M-1","D-1","D-2","D-3","P-1","T-1","P-2"],"ledger_slate_sha256":"584760467203077ade9bda62d51b93bbacb2365c30179a15902328f01f41f421","pr":"verJSON/verjson-vpn-policy#21","run_id":"arb-vpn21-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-vpn21-r3`
- **Citation slate digest (SHA-256 of the fence body):** `6e5800363ea03eea02b045fc8476d3910aaba79f4140e495e339ac185dac79cd`
- **Ledger slate digest:** `584760467203077ade9bda62d51b93bbacb2365c30179a15902328f01f41f421`

The chair checked the fence locally with the consumer's own `parse_slate_fence` from `verJSON/.github@aaa759b:scripts/ci-gate/arb-consensus-citation.sh`; see `fence-check.txt`.

**Archive prerequisite (not done here; it needs GitHub writes, which this board was not authorized to make).**
- Gate R accepts only an archive at `verJSON/.github@<40-hex>:docs/decisions/<adr>/arb-record.md` that contains this fence byte for byte.
- The preceding COMMENTED review on PR #21 at head `3a88f850cf524f2fddaa52c8647960f4957c8f87` must then be exactly:
  `<!-- arb-consensus:v1 run:arb-vpn21-r3 slate:6e5800363ea03eea02b045fc8476d3910aaba79f4140e495e339ac185dac79cd archive:verJSON/.github@<ARCHIVE_COMMIT_SHA>:docs/decisions/<ADR_DIR>/arb-record.md -->`
- The ADR 0202 receipt follows it: `<!-- independent-review:v1 pr:21 head:3a88f850cf524f2fddaa52c8647960f4957c8f87 verdict:approved -->`.

## Charter

- **Question:** Scoped delta round arb-vpn21-r3, chained to arb-vpn21-r2 (slate 42b0ae9cfb3493981c087fd16e02c5eafde9e99e4cd53930d9bf017446dd0eb5, CHANGES_REQUESTED/escalated at 5057677637978cacc7a66b9e41f2813abe49f908) and arb-vpn21-r1 (slate bedabf476270d47f8beb9766564215ecc2e9c348211fb47b16affa050b89d0b8). At exact head 3a88f850cf524f2fddaa52c8647960f4957c8f87 (base main f0ab55ee87214b728599399d702065e9dc8c1319), with the amended decision 6 confirmation (comment 7608456882), are the r2 dissent items (D-1 wording and binding; real-clock test time bomb) resolved, are D-2, D-3 and P-1 still resolved, does the delta introduce any new defect, and may PR verJSON/verjson-vpn-policy#21 merge at this exact head? The PR declares access group `purebrain` (live, one peer lightkeeper 100.119.45.40), destination group `verjson-netcup-server` (verjson-netcup 100.119.209.81), and enabled managed rule `purebrain-verjson-netcup` (tcp 22 and 443, one direction), with a NEXT fragment, a test and a fixture. Judge conformance to verjson-vpn-policy ADR 0001 and ADR 0003 and the precedent of PRs #13 and #15, least privilege and disclosure of the layer-4 443 grant on a host whose 443 listener serves GitLab, Nexus and object storage, and test adequacy. Acceptance: every candidate on the slate is accepted by every required member. Non-goals: applying anything to NetBird, re-reviewing the apply engine (ADR 0003) or ADR 0001 itself, posting a receipt or merging.
- **Decision rule:** `unanimous`, quorum 2, both members required, `max_rounds` 1, `discover_verify_escalate`.
- **Budget:** the same decision log (`../accounting.jsonl`) was extended by 1 round (`extend.json`). The authority recorded is the decision owner's portal-chat instruction of 2026-12-11, "continue with this process of code reviews for PRs", as relayed by the coordinator; the chair did not independently verify it. The round was reserved as `arb-vpn21-r3`.
- **Decision owner:** Pouya (pyousefi). His delegation was "if there are no issues and CI is green".
- **Source pins:**
  - `pr-head`: `3a88f850cf524f2fddaa52c8647960f4957c8f87`
  - `prior-head`: `5057677` (supporting)
  - `main-base`: `f0ab55e` (baseline)
  - `org-github`: verJSON/.github@`aaa759b` (context)
- **Delta packet:** identical bytes to both members. It held a `git archive` of `3a88f850cf524f2fddaa52c8647960f4957c8f87` plus `_arb_context/`:
  - the r3 and cumulative correction diffs and the full PR diff;
  - all PR #21 comments with author and timestamps, and the PR body;
  - the r1 and r2 decisions with the r2 dissent and its dispositions;
  - the #13 and #15 owner records and the netcup exposure note.
  - Ballot prompt sha256 `7f41bde5…4be31`. Citation packet `8cbf38af…7681c` (`check_review_packet.py` ok, 16 snippets).
- **Preparation:** `prepare_review.py` at `3a88f850cf524f2fddaa52c8647960f4957c8f87` returned `substantive_review_allowed: true`.
  - Checks: the NEXT base-to-head check; `npm test` 248/248; typecheck, lint, format and the changelog contract.
  - `plan` exits 0: group add is ready, and the policy add is blocked-on-input.
  - **Chair reproduction:** with a Date preload set to 2027-02-10 and to 2027-03-01, the full suite passes 248/248 both times. At 5057677 the same preload produced 2 failures.
- **CI:** the check-runs API returns 403 for this token, so individual check-run conclusions could not be read. The Actions workflow-runs API at `3a88f850cf524f2fddaa52c8647960f4957c8f87` shows:
  - `CI`: success
  - `changelog contract`: success
  - `generated artifacts`: success
  - `gate re-arm`: success
  - `AI review authorization arm`: success

  The AI review authorization bot APPROVED this head, and `mergeable_state` is `clean`. The merge gate still runs its own exact-head checks.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 9df07a9cc027b9a28b3b7749de00b12178a34f05
- manifest_sha256: 8a0b4d7b0b0149e4864b388f6d6708c32d76875dab07914d2556b7d453500642 (resolver-manifest-v1)
- binding_sha256: 0450b7ece912991973db570aca14602c82d4b051a7e617e00d81c15d6ddbb1c1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@aaa759b32d93d200d52eb687c0e03b496c9149ed:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@9df07a9cc027b9a28b3b7749de00b12178a34f05:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

Organization standards status: `complete_ungrounded (explicit_origin)`. The installed source is unconfigured. The run makes no standards-compliance claim.

## Owner record verified for this round

- **Comment 7608456882** by pyousefi, created == updated at 2026-12-11T03:12:09Z.
  - It is an amended ADR 0001 decision 6 confirmation that supersedes 7608102766.
  - It quotes the instruction 'Add "nothing else is granted" to my confirmation.' and confirms evidence 7608102514.
  - It states tcp 22 host SSH, tcp 443 layer-4 reach, the expiry, "Nothing else is granted.", and "After the first apply I will confirm nothing else references verjson-netcup-server."
  - It does **not** contain the sentence binding that check to the second apply's invariant 11 confirmation. The owner did not adopt that sentence, and the board did not treat it as present.
- Decision 4 agreement 7608103013 and evidence 7608102514 are unchanged and unedited.
- All of these were posted by an agent session through the owner's account (shared identity; .github#1964).

## Members and identity (single provider, ADR 0046)

| Member | Served model (`modelUsage`) | Verified | Raw response sha256 |
| --- | --- | --- | --- |
| claude-opus | claude-opus-5-5 | yes | `3e2c714dcf5820aee5894da937bede57f0003168421cda3e4f70c9332b2fba06` |
| claude-sonnet | claude-sonnet-5-5 | yes | `ef0b89429087c5b823f42de26ad6ea8911ddc099ad87e7e6f75305114f1806e1` |

Both members are Anthropic models called through one CLI and one account. claude-fable-5-2 was unavailable. The call shape and prompt transport are the same as in r1 and r2.

## Ballots

| Candidate | Kind | claude-opus | claude-sonnet |
| --- | --- | --- | --- |
| M-1 | alignment | ACCEPT | ACCEPT |
| D-1 | alignment | ACCEPT | ACCEPT |
| D-2 | alignment | ACCEPT | ACCEPT |
| D-3 | alignment | ACCEPT | ACCEPT |
| P-1 | alignment | ACCEPT | ACCEPT |
| T-1 | alignment | ACCEPT | ACCEPT |
| P-2 | proposal | ACCEPT | ACCEPT |

Both M-1 reasons begin with the required endorsement of concluding `arb-vpn21-r1` at `3a88f850cf524f2fddaa52c8647960f4957c8f87`.

## Resolution of the r2 dissent (opus, M-1 and D-1, escalated)

- **(b) Time-bomb defect.** Fixed by the clock pin at `tests/policy.test.ts:16`. The chair reproduced the fix, and opus confirmed no other test reaches the real clock.
- **(a) D-1.** Both members verified the structural gate independently in the source:
  - `collectEvidence` (`src/providers/netbird/evidence.ts`) covers every enabled, unexpired, group-addressed rule. That includes this rule before its group exists.
  - `src/apply.ts:298-316` returns `confirmation-required` unless an unedited owner confirmation on the apply log quotes the current evidence digest and names every granted port. The digest covers the grant, routes, networks, network routers, resources, setup-key and user auto-groups, and peers.
  - The first apply creates `verjson-netcup-server`, which changes the peers and references in the evidence. So the second apply, which adds the policy, cannot run without a fresh owner confirmation.
  - With "Nothing else is granted" now on the record, D-1 is resolved under ADR 0001 decision 6 as written. opus accepted D-1 and M-1 in this round.

## Non-blocking observations (recorded, not conditions)

1. **Unquoted wording in the amended confirmation.** It contains "The rule expires on 2027-02-09.", which the quoted instruction did not cover. Both members judged this harmless: the value is in the reviewed rule file, it only narrows the grant, and the owner's 60-day choice is reported from the portal chat. It is still owner wording that the PR quote does not support. Future records should quote every added sentence.
2. **Evidence gap.** The invariant 10/11 evidence does not cover nameserver groups, which ADR 0001 decision 7 lists as a possible group reference. The owner's commitment to check after the first apply covers "nothing else". This is a possible follow-up for the apply engine, not for this PR.
3. **Optional test (P-2).** A second-apply test (group live, fresh confirmation required) is still an optional follow-up.

## Process accounting (one decision log, three runs)

- Calls: 10 substantive, 0 failed, 0 retries.
- Rounds: budget 4 (2 plus two 1-round extensions); 4 reserved across 3 runs.
- Tokens (provider-reported, including cache): 1,255,400 input and 39,980 output.
- Cost: r3 calls about USD 0.58, provider-reported.
- `summary` reconciliation errors: none.

## Communication-contract assessment

- **What held up.** The delta mechanism (`change_impact` assess and conclude) bound the approval to `3a88f850cf524f2fddaa52c8647960f4957c8f87` and to members' own endorsement words. The r1 and r2 ballots stay bound to their own heads and are not counted for `3a88f850cf524f2fddaa52c8647960f4957c8f87`.
- **Observation.** The ADR 0271 fence digest and the ledger digest are different values. The fence embeds `ledger_slate_sha256` so that a consumer can cross-check them. This is the same r1 proposal: a machine-readable verdict in the fence. It needs no schema change for this board.

## Files (`/home/aiciv/arb-runs/vpn21/r3/`, private)

- `ledger.json` (ledger), `RUN.sqlite` (round state)
- `validate.json`, `validate.txt` (validator output)
- `correction.json`, `change-impact-assess.json`, `delta.json`, `change-impact-conclude.json` (change_impact)
- `prepare.json`, `plan.json` (preparation)
- `packet.json` (citation packet)
- `extend.json`, `accounting-summary.json` (accounting)
- `resolve.json`, `grounding.md` (standards grounding)
- `checklist.json` (delivery checklist; empty)
- `citation-digest.txt`, `fence-check.txt` (citation)
- `ballot-*` (raw ballots; private)
