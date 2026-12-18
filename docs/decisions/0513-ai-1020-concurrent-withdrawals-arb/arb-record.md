# ARB chair record — arb-ai1020-r1: concurrent graph withdrawals (verjson-ai#1020)

- **Run ID:** `arb-ai1020-r1`.
- **Date:** 2026-12-18 (UTC)
- **Subject head:** verjson-ai#1020 at `9583544e4c20dc3430aaf13e4d15c5fff4841097` (base main `91c6ea7620324eab4b086d7f2c85abb0b3fa415f`). No separate discovery round ran; four independent code-review passes (claude-opus-5-5) preceded the board, and every finding is resolved at the head.
- **Verdict: escalated at the round limit, then approved by the decision owner.** verjson-ai#1020 may merge at exact head `9583544e4c20dc3430aaf13e4d15c5fff4841097` on the owner's ruling of 2026-12-18T10:05:33Z ([comment](https://github.com/verJSON/verjson-ai/pull/1020#issuecomment-7837147182)): reject deepseek's round-2 C-2 evidence-line correction and approve slate `5dbe4c93feed570e93c21a1bd7f9ed09416fbdf3cd9cfc7be71547c73f8d01aa` as balloted, with no further rounds. In round 2, claude-opus and claude-sonnet accepted every candidate; deepseek accepted every candidate but C-2.
- **Ledger slate digest:** `5dbe4c93feed570e93c21a1bd7f9ed09416fbdf3cd9cfc7be71547c73f8d01aa` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` reports `CHANGES_REQUESTED`, `scope: none`, `next_action: ESCALATE`, `run_state_verified: true`, with the escalation to the decision owner recorded in the ledger. The validator does not record an owner's ruling; this record does.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1020":"9583544e4c20dc3430aaf13e4d15c5fff4841097"},"items":["M-1","C-1","C-2","C-3","C-4","R-1"],"ledger_slate_sha256":"5dbe4c93feed570e93c21a1bd7f9ed09416fbdf3cd9cfc7be71547c73f8d01aa","run_id":"arb-ai1020-r1","status":"ESCALATED_THEN_OWNER_APPROVED"}
```

- **Citation run id:** `arb-ai1020-r1`
- **Citation slate digest (SHA-256 of the fence body):** `af7b6363193308059984b412ca0483b019ca3dd092753017d7d2c4aba322422b`
- **Ledger slate digest:** `5dbe4c93feed570e93c21a1bd7f9ed09416fbdf3cd9cfc7be71547c73f8d01aa`

## Decision owner's ruling

- **Decision owner:** Pouya (repository owner, GitHub pyousefi), the charter's `decision_owner`, to whom the ledger's `escalation` is addressed.
- **Ruling:** https://github.com/verJSON/verjson-ai/pull/1020#issuecomment-7837147182, posted 2026-12-18T10:05:33Z by `pyousefi` on verjson-ai#1020, with no app attribution (`performed_via_github_app: null`). The chair's session did not post it; because the chair's token is also that account's, the API alone cannot distinguish a web-interface post:

> Decision (owner override — Option 1): Reject `deepseek`'s C-2 line-number correction as off by one, approve slate `5dbe4c93feed570e93c21a1bd7f9ed09416fbdf3cd9cfc7be71547c73f8d01aa` as balloted, and proceed to merge at head `9583544e4c20dc3430aaf13e4d15c5fff4841097`.
> 
> Basis:
> - Verified `src/graph/age-adapter.ts` lines 188 (`function collectClaimed`) and 193 (`WHERE size(pdoc) = 0 AND size(pc) = 0`) match the cited evidence at head; the objection is a line-offset error and raises no behavioral defect.
> - All three reviewers agree on the behavioral substance across the slate, code review cleared pass 4 with zero defects, and red-first / hosted CI verification is green for both Neo4j and AGE.
> - No further ARB rounds authorized for `arb-ai1020-r1`.

- **Chair's audit behind the escalation:** at the head, `src/graph/age-adapter.ts` line 188 is `function collectClaimed` and line 193 is `WHERE size(pdoc) = 0 AND size(pc) = 0`, exactly as C-2 cites (line 192 is `withPriorProvenance`). deepseek's correction (189/194) is off by one and changes no claim about behaviour; its own reason calls C-2's title correct.

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1020 merge at its exact head?
- **Change** (closes #1011): two concurrent withdrawals of the only documents citing a node or an edge left it citing nothing. Neo4j now decides delete-or-prune for each record in one statement on its one locked read (ADR 0179's lock), two statements instead of four. AGE cannot hold both outcomes in one statement (it discards a `SET` followed by a reading clause, and, as hosted CI showed, a `DELETE` followed by `WITH … WHERE`), so the prune always runs and claims a record it empties (`withdrawn_by`), and a collect deletes the claim if the record cites no document and no chunk; AGE's existing write check and retry make one withdrawal the claimant. No new retry. `checkGraphStoreConformance` gains two checks racing two withdrawals per record (`minor`). ADR 0181 records it and supersedes in part ADR 0065 and 0179.
- **Decision owner:** Pouya (pyousefi). The owner's 2026-12-17 request (verjson-ai#1006), relayed with the instruction to reproduce #1011 first and prefer a real concurrency guard, and the standing authority (portal, 2026-12-11).
- **Evidence:** RED first (kit only): live Neo4j 2026.10.1 Community failed 6 of 6 runs (3 to 7 of 8 nodes, 7 to 8 of 8 edges left citing nothing); hosted AGE failed 8 of 8 of each. GREEN: live Neo4j 15 of 15; hosted AGE failed on two intermediate designs (`could not find rte for orphaned`; the discarded `DELETE`) and passed at `db02730` and at the head.
- **Code review** (claude-opus-5-5): pass 1 four findings, pass 2 five, pass 3 two and two preferences; all resolved or dispositioned (one preference kept with a reason). Pass 4: no defects.
- **Chair checks at the head** (trusted runner, Node 26.13.1): build, typecheck and `eslint src`; Jest `src/graph` and `src/conformance`; the Neo4j integration suite against live Neo4j (kit included); `scripts/changelog-contract.test.sh`; `scripts/gen-adr-index.sh --check`; the NEXT additions check.
- **Round 1** (revision 1): claude-opus revised two evidence labels (C-3, R-1), adopted verbatim. **Round 2** (revision 2): deepseek revised C-2's evidence lines (off by one); round limit reached; escalated to the decision owner.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: e69c7eef69fccb3fe29daa33b3eb857d05b4adefbe8fbca23911af21c86869f0 (resolver-manifest-v1)
- binding_sha256: e3ed83e0f2d53c9847ce6d99683b1e41fbde401f221a2810bc7f5e38bd845433 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@91be1f771fb463402e7f757cf54ff7729af33769:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T07:58:37.435597+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T07:58:41.418092+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T07:58:43.653942+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate (revision 2)

- **M-1:** Merge verdict: verJSON/verjson-ai#1020 MAY merge at exact head 9583544e4c20dc3430aaf13e4d15c5fff4841097. It closes #1011: two concurrent withdrawals of the only documents citing a node or an edge no longer leave it citing nothing, on Neo4j and on Apache AGE, through each engine's existing writer ordering rather than a new retry; the conformance kit catches the defect; and every code-review finding is resolved as R-1 states
- **C-1:** Neo4j: each deleteByDocument statement locks and re-matches each record (lockedContributionsOf, ADR 0179), then decides delete-or-prune on that one read (withdrawContribution: bind to null unless orphaned, DELETE / DETACH DELETE it, filter the orphans with orphaned listed in the filtering WITH, prune the rest last); edges before nodes; two statements instead of four. Live Neo4j 2026.10.1 Community: the new checks failed 6 of 6 runs on main's adapter (3 to 7 of 8 nodes and 7 to 8 of 8 edges left citing nothing) and passed 15 of 15 with the fix
- **C-2:** AGE: the prune always runs and, when it leaves nothing citing the record, sets withdrawn_by to the withdrawn document (clearing it otherwise); a collect then deletes the records that withdrawal claimed that cite no document and no chunk, on a fresh read; each statement ends on its only write because AGE discards a SET followed by a reading clause and, as hosted CI on d57571f showed, a DELETE followed by WITH … WHERE. AGE's write check refuses the second of two concurrent prunes and isWriteConflict's existing bounded retry re-reads, so exactly one withdrawal claims the record; no interleaving with upserts or another withdrawal erases an accepted contribution, deletes a cited record or leaves the withdrawn document cited; withdrawn_by never reaches callers
- **C-3:** checkGraphStoreConformance gains two checks that withdraw, all at once, the only two documents citing each of eight nodes and of eight edges (endpoints held by a third document), verify the seeding, tolerate typed GraphWriteConflictError refusals up to a quarter of the sixteen withdrawals and re-drive them alone, then require every record gone; the unit tests prove a two-read withdrawal double fails both, a lost-update store fails them, a store refusing two per race passes, and one refusing every overlapping withdrawal fails; impact minor
- **C-4:** ADR 0181 accurately records both halves, the evidence (including the two failed AGE designs) and the alternatives; ADR 0065 and 0179 carry 'superseded in part' notes with their bodies left as written; the NEXT fragment (issue 1011, impact minor) and the regenerated ADR index are correct
- **R-1:** Every code-review finding (pass 1 findings 1-4, pass 2 findings 1-5, pass 3 findings 1-2 and preferences 3-4) is resolved at the head or dispositioned with a reason in _arb_context/dispositions.md, and pass 4's result is recorded there

## Ballots

- **Round 1** (revision 1): claude-opus ACCEPT x4 and REVISE on C-3 and R-1 (evidence labels); claude-sonnet ACCEPT x6; deepseek ACCEPT x6. Both corrections were adopted verbatim in revision 2; titles, owners, acceptance and head unchanged.
  - Recorded response SHA-256: claude-opus `7fe2dd84f69e54da655a4db97bd509e6dba375827f9efa3a1347688325e88dd9`, claude-sonnet `82b95ba18880961f48937a29f998c719d5e2e5173dcbac030cda2f0b9c30a8ca`, deepseek `f180fc475ccddd81edc86b5da28fc2891bfb40f04c9ff2ce6a076b57a712ff10`.
- **Round 2** (revision 2, slate `5dbe4c93feed570e93c21a1bd7f9ed09416fbdf3cd9cfc7be71547c73f8d01aa`, head `9583544`): claude-opus ACCEPT x6, claude-sonnet ACCEPT x6, deepseek ACCEPT x5 and REVISE on C-2 (evidence line numbers). Round limit reached; escalated.
  - Recorded response SHA-256: claude-opus `63a78d85f8709c97e6b37edc55f3e74972864887cf9c46ae46d02a9ed2106c90`, claude-sonnet `8112c523494f32c967f9264a51248df46b8c3a1b8703dfefc5e73f9807b395fe`, deepseek `3ca1fc36cd23432da13cd899bef07fd2882929f0d8f72f403fa75167d2781389`.

## Retained dissent

- Round 1, claude-opus on C-3 (REVISE): Replace the second evidence entry with {path: "src/conformance/graph-store.test.ts", line: 776, claim: "The two-step withdrawal double the new checks must fail"}, or keep the claim "The positive control" and change the line to 1109 (the test 'passes a store that refuses a few racing withdrawals and completes each when re-driven (#1011)'). Disposition: `adopted` in revision 2, by chair (Lightkeeper agent session): Adopted claude-opus's correction verbatim (first option): C-3's second evidence entry now reads graph-store.test.ts:776 'The two-step withdrawal double the new checks must fail'; it is the negative control, not the positive one. Title, owner and acceptance unchanged; head unchanged.
- Round 1, claude-opus on R-1 (REVISE): Replace the evidence entry with {path: "src/graph/age-adapter.ts", line: 183, claim: "A pass-3 fix (finding 1: 'any upsert that contributed a document or a chunk')"}, or use {path: "src/graph/age-adapter.test.ts", line: 327, claim: "A pass-3 fix (preference 3: ELSE null pinned)"}. Disposition: `adopted` in revision 2, by chair (Lightkeeper agent session): Adopted claude-opus's correction verbatim (first option): R-1's evidence now cites age-adapter.ts:183, 'A pass-3 fix (finding 1: any upsert that contributed a document or a chunk)'; the withdrawn_by CASE line was not changed by the pass-3 fixes. Title, owner and acceptance unchanged; head unchanged.
- Round 2, deepseek on C-2 (REVISE): Replace the C-2 evidence entries with {path:"src/graph/age-adapter.ts", line:189, claim:"The collect"} and {path:"src/graph/age-adapter.ts", line:194, claim:"The cites-nothing re-check"}. Disposition: `escalated`, by chair (Lightkeeper agent session): Escalated to the decision owner at the round limit. Chair audit at head 9583544: src/graph/age-adapter.ts line 188 is 'function collectClaimed' and line 193 is 'WHERE size(pdoc) = 0 AND size(pc) = 0', exactly as C-2 cites (192 is withPriorProvenance), so the correction is off by one; the chair proposes rejecting it but cannot decide it at the limit.
- The round-2 C-2 correction is rejected by the decision owner's ruling above.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,649,888 input and 69,917 output tokens, as reported by the providers;
- 991 s of accounted call time;
- 3 actionable findings.

The four independent code-review passes before the board are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change to the published port; AGE records gain an internal withdrawn_by storage property that no reader maps. The two Claude members read the snapshot and deepseek-v4-pro the same material inline, with an explicit output budget beside the inline material.

## Files (`/home/aiciv/arb-runs/vai-p3/b1020/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review: `cr*.report.md`
- Ledger drafts and packet: `charter.json`, `draft*.json`, `ledger*.json`, `packet.json`, `packet-check.json`, `retained-dissent.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
