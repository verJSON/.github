# ARB chair record — arb-ai1021-r1: dense PDF coverage wording (verjson-ai#1021)

- **Run ID:** `arb-ai1021-r1`.
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-ai#1021 at `7f484a8d4164fbdc069c4518d25a8f37cf1bef54` (base main `8a7ce3a37f07ecbf9eaba1d6b0b4f04ca34ccb79`). No separate discovery round ran: the change is one documentation paragraph and a NEXT fragment.
- **Verdict: APPROVED.** verjson-ai#1021 may merge at exact head `7f484a8d4164fbdc069c4518d25a8f37cf1bef54`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `d30cbb187293549bc6d778d1c668b0cd2c9ca815d5c8f23004e882db940865c0` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1021":"7f484a8d4164fbdc069c4518d25a8f37cf1bef54"},"items":["M-1","C-1"],"ledger_slate_sha256":"d30cbb187293549bc6d778d1c668b0cd2c9ca815d5c8f23004e882db940865c0","run_id":"arb-ai1021-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1021-r1`
- **Citation slate digest (SHA-256 of the fence body):** `7c2944b880b294fc1b58944720b194499dafd260711236a44b24f69da06244cb`
- **Ledger slate digest:** `d30cbb187293549bc6d778d1c668b0cd2c9ca815d5c8f23004e882db940865c0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1021 merge at its exact head?
- **Change:** `docs/document-evidence.md` replaces the out-of-date sentence that no fixture or coverage result existed for the dense 600-page case in #973 with one naming what `src/document-evidence/pdf-native-styles-range.test.ts` covers; the wording comes from the preserved stash `003f809`, checked against the tests. NEXT fragment with an `id` identity and `refs: 973` (the `issue: 973` identity is already taken by a pending fragment).
- **Decision owner:** Pouya (pyousefi), under the 2026-12-17 cleanup request (verjson-ai#1006) and the standing authority (portal, 2026-12-11).
- **Chair checks at the head:** `scripts/changelog-contract.test.sh`; the canonical changelog engine at `d112b30f` (`check-pr`); the NEXT additions check.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3754b204f5ec044f21c97d3eaa6d5cbefb16d3a13be3716ebb097a93faee76e9 (resolver-manifest-v1)
- binding_sha256: 5e0174fd388b50c02a8e7514e4ac4a58b19c4bebbdb50a5860bd6a9701dd2fe9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T08:09:56.890438+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T08:10:01.286233+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T08:10:03.863662+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1021 MAY merge at exact head 7f484a8d4164fbdc069c4518d25a8f37cf1bef54: it is documentation only, and its sentence about large-PDF coverage matches the tests on main
- **C-1:** Each claim in the new sentence has a test on main: full style and line results with the outline read on a 600-page source whose evidence fits; four-page windows at the front and back of buildDensePdf(600, 250) (150,000 lines, more than 1.49 million characters); and the dense full-book target stays explicitly unclaimed

## Ballots

- **arb-ai1021-r1, round 1** (revision 1, slate `d30cbb187293549bc6d778d1c668b0cd2c9ca815d5c8f23004e882db940865c0`, head `7f484a8`): claude-opus ACCEPT x2, claude-sonnet ACCEPT x2, deepseek ACCEPT x2.
  - Recorded response SHA-256: claude-opus `5b1e542c62cc0dc6e5c33ae138f662ec4c9a9ffa3098415eedf784d3cb4d3121`, claude-sonnet `f655c8f2cb450982074851da8e405ed9afef4670faa4af5038d94e0de0945759`, deepseek `a3f2f5578cfa918123ee67811ec82185af79ca8138edf6d7de57bd806083372c`.

## Process accounting

The decision's log covers the run:
- 3 substantive calls by counted members, 0 of them failed;
- 481,502 input and 16,513 output tokens, as reported by the providers;
- 164 s of accounted call time;
- 0 actionable findings.

No separate code-review pass ran for this documentation change. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/vai-p4/b1021/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
