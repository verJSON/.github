# ARB chair record — arb-ed548-r1: verjson-editor export capacity test budgets (verjson-editor#548)

- **Run ID:** `arb-ed548-r1` (one round of two reserved, no extension).
- **Date:** 2026-12-14 (UTC)
- **Subject head:** verjson-editor#548 at `aa29b09392c7a2a828cfe5d5054d0d5877764748` (base main `0e1b05eb683ba7dfd8a6b6dafd90999c94a78b23`). Discovery ran at `9523338dc8dc0c95371fd68a9247802fa03ae739`.
- **Verdict: APPROVED.** verjson-editor#548 may merge at exact head `aa29b09392c7a2a828cfe5d5054d0d5877764748`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `9d7212468b8d29e0f6b41ee4c530fddef4caed8fc6b77ccec9cb29da64d72e05` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#548":"aa29b09392c7a2a828cfe5d5054d0d5877764748"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5"],"ledger_slate_sha256":"9d7212468b8d29e0f6b41ee4c530fddef4caed8fc6b77ccec9cb29da64d72e05","run_id":"arb-ed548-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed548-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b44dbec3622973c7dd4a9971f23aeb95794892f83dfa4050427edd6554b6bfd7`
- **Ledger slate digest:** `9d7212468b8d29e0f6b41ee4c530fddef4caed8fc6b77ccec9cb29da64d72e05`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#548 merge at its exact head? #548 fixes #547 and changes tests only.
  - **What failed:** after #544, the first v1.0.0 release dispatch (run 49181268262) failed in the release `verify` job on the shared self-hosted runner `gha-general-3`, before any snapshot, tag or publish. The export-docx maximum-column-dimension capacity test took 8,783 ms against Vitest's 5 s default; on hosted runners it takes about 1–1.5 s.
  - **The change:** the five capacity tests now pass an explicit 60 s budget as `it`'s third argument: export-docx row, column and oversized cell, and export-pdf row and oversized cell. Assertions are unchanged and no retries are added. The NEXT fragment is `impact: patch`.
- **Decision owner:** Pouya (pyousefi). The team lead relayed the owner's tasks: "fix and finish outstanding PRs and issues in verjson-editor" and "incorporate verjson-editor in toquorum and deploy to nonprod.toquorum.com for testing" (2026-12-13). This was decided under the standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`9523338`): all three seats returned MERGE with no defects.
  - claude-opus-5-5: proposals P1-P5.
  - claude-sonnet-5-5: proposals F1-F5.
  - deepseek-v4-pro: proposals ARB-1..4.
- **Chair dispositions** (`aa29b09`):
  - The fragment's hosted timing now reads "about 1–1.5 s".
  - A note on #547 records that the budget is a hang guard, not a performance gate, and that other tests' margins are confirmed by the next release `verify` run.
  - Follow-up #549 asks for a PDF maximum-column capacity test.
- **Review before push:**
  - One independent claude-opus-5-5 code-reviewer pass found no defects. Its one gap, the PDF budget, is closed by the chair's mutation run: with the budget at 1 ms, exactly the five capacity tests time out.
  - The one-line fragment fix was pushed without a separate pass. It was in the circulated delta.
- **arb-ed548-r1, round 1** (revision 1, at `aa29b09`): unanimous ACCEPT on all 7 candidates.
- **Chair checks at the head** (trusted runner, Node 26.13.1), with no blocking result from `prepare_review.py`:
  - the export-docx and export-pdf suites;
  - eslint;
  - the changelog contract test, `render-next.sh` and `git diff --check`;
  - the NEXT base-to-head check.
- **Hosted CI at the head:**
  - **First attempt:** CI run 49183172612 failed one browser test unrelated to this change, `test/browser/selection-toolbar.spec.ts:222` from #537. The shared `selectDraft` helper never saw the toolbar, while 163 other browser tests passed. This is filed as #550.
  - **Rerun:** one rerun of the failed jobs was requested and documented. Attempt 2 passed `ci / build-test`, `ci-node-floor / build-test` and `test-levels`. Changelog contract and generated artifacts succeeded.
- **Not verified:** the release re-dispatch, which follows the merge, and other tests' margins on the self-hosted release pool.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 5223b3daff2230926014ea0d18337215660429d8b64775f6ed422b664d07eaa5 (resolver-manifest-v1)
- binding_sha256: b6c5006b504ae54e634e81e958133d8d3d9e7ea99d729ebcba3fa02aa35cdac1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T00:07:42.818048+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T00:07:46.561138+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T00:07:48.633472+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#548 MAY merge at exact head aa29b09392c7a2a828cfe5d5054d0d5877764748. Every discovery finding (claude-opus P1-P5; claude-sonnet F1-F5; deepseek-v4-pro ARB-1..4), recorded at 9523338, is resolved or dispositioned as C-1 and R-1..R-5 state, and the change 9523338..aa29b09 introduces no new defect
- **C-1:** Direction (all three MERGE, no defects): the five tests chosen are exactly the size-limit export tests (the 10,000-deep nesting tests are rejected before export and stay on the default); a per-test budget is the right layer, matching existing precedent (packages/import-pdf/test/packed.test.ts 30_000, packages/layout/test/properties.test.ts 20_000) and keeping the release verify suite identical to pull-request CI, whereas a package or lane-wide testTimeout would loosen hang detection for every test; 60 s gives about 7x headroom over the worst observed 8.8 s and still fails a hang well inside verify's 30-minute job timeout; assertions are unchanged, no retries, nothing skipped; the chair's 1 ms mutation makes exactly the five capacity tests time out
- **R-1:** Not a performance gate (claude-opus P1, claude-sonnet F1, deepseek-v4-pro ARB-1): the 60 s budget is a hang guard; Vitest's 5 s default was never a deliberate performance check; a capacity-path performance signal, if wanted, belongs in an explicit hosted-lane duration assertion or benchmark; recorded on #547 (issuecomment-7683247452)
- **R-2:** Other tests' margins on the release pool (claude-opus P2, claude-sonnet F3, deepseek-v4-pro ARB-2): the release excerpt shows only the capacity tests; the next release verify run is the confirmation; a non-capacity test crossing 5 s there goes to a runner-routing follow-up rather than reopening #548 (recorded on #547)
- **R-3:** Fragment wording (claude-sonnet F5): the fragment, which becomes part of an immutable release snapshot, now compares 8.8 s with 'about 1-1.5 s on hosted runners' instead of the faster of two hosted runs; impact patch is kept (all three agree)
- **R-4:** Coverage asymmetry (claude-opus P5): export-pdf has no maximum-column-dimension capacity test; follow-up verjson-editor#549 asks for one using CAPACITY_TEST_TIMEOUT_MS
- **R-5:** Review before push: one independent claude-opus-5-5 code-reviewer pass on the change found no defects (its one gap, the PDF budget, is closed by the chair's mutation run); the one-line fragment wording fix (R-3) was pushed without a separate pass and is in the circulated delta

## Ballots

- **Round 1** (revision 1, slate `9d7212468b8d29e0f6b41ee4c530fddef4caed8fc6b77ccec9cb29da64d72e05`, head `aa29b09`): claude-opus ACCEPT ×7, claude-sonnet ACCEPT ×7, deepseek ACCEPT ×7.
  - Recorded response SHA-256: claude-opus `17ef00141abb14c6c78c501f8a40ec4af2dc59d9378550b9a23f4919892ffad7`, claude-sonnet `47ab5b36c1ee5b7c511d9936db41d3b6f8c71e934c6767ea44280f65c8399415`, deepseek `0d66b4693fdcbff373401ef6eb3dfa79c27a0a8386bb506cc5a7c9741b715591`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 973,985 input and 44,317 output tokens, as reported by the providers;
- 367 s of accounted call time;
- 14 actionable findings;
- no extension; one of the two reserved rounds was used.

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. All three seats independently reached MERGE with overlapping proposals: the budget is a hang guard and not a performance gate, and other tests' margins are unverified. That made the dispositions easy to deduplicate. Every member echoed revision 1 and the digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b548/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
