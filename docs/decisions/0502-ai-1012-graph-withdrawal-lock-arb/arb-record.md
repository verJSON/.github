# ARB chair record — arb-ai1012-r1: graph withdrawal lock (verjson-ai#1012)

- **Run ID:** `arb-ai1012-r1`.
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-ai#1012 at `017f2c250fe0ccb72382fa2bbcc32a9434754dde` (base main `3c414f09e9023ae7a8dd16f34ec912e376bb01ed`). Discovery ran at `c800a5c3b04c076cae73c16c72e0edb147921270` (claude-opus-5-5, claude-sonnet-5-5) and `9535fde6b561f048b698d371ed2808b63f227bc8` (deepseek-v4-pro); all three recommended MERGE.
- **Verdict: APPROVED.** verjson-ai#1012 may merge at exact head `017f2c250fe0ccb72382fa2bbcc32a9434754dde`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `5ac265e9572efc27786e39ebf095505f18fe82d71115f75ebf26afe381458b08` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1012":"017f2c250fe0ccb72382fa2bbcc32a9434754dde"},"items":["M-1","C-1","C-2","C-3","C-4","C-5","R-1"],"ledger_slate_sha256":"5ac265e9572efc27786e39ebf095505f18fe82d71115f75ebf26afe381458b08","run_id":"arb-ai1012-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1012-r1`
- **Citation slate digest (SHA-256 of the fence body):** `839545a25c7606f1620c1dadf4eb6d0a62289a5e40fdefd51ef6f5232152caa7`
- **Ledger slate digest:** `5ac265e9572efc27786e39ebf095505f18fe82d71115f75ebf26afe381458b08`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1012 merge at its exact head?
- **Change** (closes #1007): `Neo4jGraphStore.deleteByDocument` read each record's provenance and then wrote with no lock, so a concurrent upsert was erased or deleted with a record thought orphaned, silently. Each of the four withdrawal statements now locks, re-matches by `elementId`, reads, releases the marker and then filters; an edge deleted under a concurrent upsert is retried on the statement's one retry budget and then refused as `GraphWriteConflictError` with a cause; `AgeGraphStore` retries `Entity could not be locked for updating`; `checkGraphStoreConformance` gains two withdrawal-race checks; the port states the withdrawal contract; ADR 0179; a `minor` NEXT fragment. Ported from the owner's preserved stash `7af37f3`.
- **Decision owner:** Pouya (pyousefi). The owner asked on 2026-12-17 to go through the branches and fix issues and PRs (verjson-ai#1006, which put this silent data-loss fix first); the standing authority (portal, 2026-12-11) lets independent adversarial review replace the owner's approval.
- **Code review** (claude-opus-5-5, two passes): pass 1 found one defect (a nested retry made the per-statement bound 8 x 8) and five proposals; pass 2 found no defects. All applied or dispositioned; #1011 opened for concurrent withdrawals leaving an uncited record (pre-existing).
- **Discovery:** claude-opus-5-5 MERGE (F1-F5 proposals), claude-sonnet-5-5 MERGE (F1-F6 proposals), deepseek-v4-pro MERGE (F1-F3 proposals, on its retried call). The chair adopted the port contract, the AGE docblock, a cause on vanished-edge refusals, the lock-footprint and scope notes in ADR 0179, and source labels for the stash's figures; rejected `major` impact (NEXT/README.md makes a newly red adapter `minor`) and retrying AGE's post-lock fallback, with reasons.
- **Evidence:** live Neo4j 2026.10.1 Community, 24 writers racing one withdrawal: main failed the node check in 11 of 12 runs (1 to 16 contributions lost) and the edge check in 12 of 12; the change passed 10 of 10. Hosted CI passed the live AGE suite with both new checks (at `74ca091` and at the head).
- **Chair checks at the head** (trusted runner, Node 26.13.1, live Neo4j): build, typecheck and `eslint src`; Jest `src/graph` and `src/conformance` with the live Neo4j suite; `scripts/changelog-contract.test.sh`; the NEXT additions check.
- **Round 1** (revision 1): claude-opus asked to revise C-4's title; adopted verbatim.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Not verified:** Neo4j Enterprise and Aura; the pinned AGE image's own source.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 67654b9d002908b4cb6a8f3765724e37da2224026d02e27fcc3572a25eeef694 (resolver-manifest-v1)
- binding_sha256: 68c5f6889a3d760018bf4c0fabc7856744be365b0d683fb942d3c1e75af48a1e (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T23:05:59.326705+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T23:06:03.729634+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T23:06:05.921220+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1012 MAY merge at exact head 017f2c250fe0ccb72382fa2bbcc32a9434754dde. It closes #1007: every Neo4j withdrawal statement locks and re-reads the records it decides on, so a concurrent upsert of those records is no longer erased; every discovery finding is resolved or dispositioned as R-1 states
- **C-1:** Each of deleteByDocument's four statements takes the write lock, re-matches by elementId, reads prior provenance, removes the lock marker and only then filters, keeping ADR 0065's statement order and tenant pinning (ADR 0029); no statement can leave a marker behind, and the unlocked candidate selection is sound because only an upsert of the withdrawn document can add it to a record
- **C-2:** An edge deleted between an upsert's MERGE and its lock is retried on the statement's single WRITE_CONFLICT_ATTEMPTS budget, shared with lock conflicts through run()'s conflicted check, then refused as GraphWriteConflictError with a cause; a genuinely missing endpoint still returns no row and is reported as a skip
- **C-3:** checkGraphStoreConformance's two withdrawal-race checks (node and edge, 24 writers, reading edge reports) fail main's unlocked Neo4j adapter and pass the change on live Neo4j 2026.10.1 Community and live AGE, and they are fair to a correct adapter: a withdrawal refused as GraphWriteConflictError passes, and upsert refusals keep the existing tolerance
- **C-4:** AgeGraphStore's write-conflict match adds only 'Entity could not be locked for updating' (XX000). In apache/age 2c8be68 delete_entity (the pinned image's source was not checked), that error follows a blocking heap_lock_tuple that returned TM_Updated or TM_Deleted, a concurrent transaction's committed change, so it is transient. The same function's 'Entity failed to be update' fallback stays unmatched because it runs only after the lock succeeded. The existing 'Entity failed to be updated/deleted' and tenant-index 23505 matches are unchanged.
- **C-5:** The port's deleteByDocument docblock, ADR 0179 and the minor NEXT fragment state the contract accurately: ordering against concurrent upserts, the licensed refusal, partial application and re-drive, the lock footprint, the relationship-only scope, first-hand measurements separated from the owner's stash figures, and minor impact per NEXT/README.md because the kit turns an out-of-tree adapter newly red
- **R-1:** Every discovery finding (claude-opus F1-F5, claude-sonnet F1-F6, deepseek-v4-pro F1-F3) is resolved at the head or dispositioned with a reason in _arb_context/dispositions.md; none is an open defect

## Ballots

- **arb-ai1012-r1, round 1** (revision 1, slate `b0052c8bff51518b32f1824649ce0cd550e014762c6d9d102db0ea9484552d17`, head `017f2c2`): claude-opus ACCEPT x6 and REVISE on C-4 (its title said AGE retries this message only, where the change adds only this match; and it should name the AGE source revision), claude-sonnet ACCEPT x7, deepseek ACCEPT x7. The chair adopted the correction verbatim in revision 2.
  - Recorded response SHA-256: claude-opus `449bf528ab400f3855c04b0add1aa31ac0b3a14c0145ca652fb7c0bdf3b06063`, claude-sonnet `a65ecbd20d51f1ec84741144dbc8c53028f33c435be6325f607d11a4e7fd3e1e`, deepseek `8dcd1e0c76a9b05df5b395a41217c3e7ef29ea502e36d76b063d39a3da720728`.
- **arb-ai1012-r1, round 2** (revision 2, slate `5ac265e9572efc27786e39ebf095505f18fe82d71115f75ebf26afe381458b08`, head `017f2c2`): claude-opus ACCEPT x7, claude-sonnet ACCEPT x7, deepseek ACCEPT x7.
  - Recorded response SHA-256: claude-opus `4f3df682630e5447eca69db3e946bcff787fac94c2d8f8a32b00e60ff4786b1b`, claude-sonnet `7af405ddf1e7ad061a192f5db45a03cbe109ab7a11df04174cf3cc1ca11e083c`, deepseek `7a9a0386352840e953c7257deb571400de18b6c25c6099a79573dbb626c182fd`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 1 of them failed;
- 4,715,784 input and 186,397 output tokens, as reported by the providers;
- 1,559 s of accounted call time;
- 1 actionable findings.

Two independent code-review passes (claude-opus-5-5) before the board are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot; deepseek-v4-pro read the same material inline. Its first discovery call spent its whole 65,536-token output on reasoning and returned nothing (recorded as a failed call); the retry, with an explicit output budget placed right before the inline material and a request not to re-derive the whole diff, returned a report. Lesson for the chair: put the output budget next to the inline material for every DeepSeek call, not only at the end of the task text.

## Files (`/home/aiciv/arb-runs/vai-p2/b1007/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
