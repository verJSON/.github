# ARB chair record — arb-ed594-r2: verjson-editor PDF code-run hangs and note references (verjson-editor#604)

- **Run ID:** `arb-ed594-r2` (a scoped delta run after `arb-ed594-r1`; two rounds reserved under a logged extension, one used).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#604 at `42b781969c80cba830a3728ec6e4ae7a438f3de8` (base main `b0e3fa7b8795aa73826e5c17934c0eadc63b6b00`). Discovery ran at `a718af8b3e919b90935a5c5a011821136f2eb111`.
- **Verdict: APPROVED.** verjson-editor#604 may merge at exact head `42b781969c80cba830a3728ec6e4ae7a438f3de8`. All three verified members unanimously accepted every candidate in this run's first round, after `arb-ed594-r1` ended at its two-round limit on an evidence-citation correction that the chair adopted.
- **Ledger slate digest:** `5fe7bf006de3bf5e1865ea39198b26f2ed2dcb473aa3c2a309c9ea908476f161` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#604":"42b781969c80cba830a3728ec6e4ae7a438f3de8"},"items":["M-1","C-1","R-1","R-2"],"ledger_slate_sha256":"5fe7bf006de3bf5e1865ea39198b26f2ed2dcb473aa3c2a309c9ea908476f161","run_id":"arb-ed594-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-ed594-r2`
- **Citation slate digest (SHA-256 of the fence body):** `6fded33140a63e4f78856f457c807a597aa5eeb9e372e3b9981690a8e0257da1`
- **Ledger slate digest:** `5fe7bf006de3bf5e1865ea39198b26f2ed2dcb473aa3c2a309c9ea908476f161`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#604 merge at its exact head? #604 closes #594: there is no product bug. The failure came from the test's fixed-width measurer; the exporter's zero-tolerance run-boundary refusal is the no-overlap guarantee. The README now states the measurer contract precisely, and tests pin both outcomes. #604 also closes #595: a line's hanging spaces are left out of code ink rects and of the text-overlap obstacles.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and make the right engineering decisions. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." The coordinator's decision of 2026-12-18 (keep glyph-versus-block-box comparison; layout must measure with the export fonts) governs #594 and #603.
- **Review before push:** implemented by an agent session; one independent claude-opus-5-5 pass. It found two items, both fixed: the #595 obstacle side, and the README's run-boundary wording.
- **Discovery** (`a718af8`): all three seats MERGE. The chair applied claude-opus's README correction in a docs commit (`42b7819`), and filed the test-hardening and diagnostics proposals as #605 (items 1–7).
- **Checks:** the implementer, Node 26.15.0, one job at a time: `build:packages`, export-pdf typecheck and 197 tests, layout 238, lint, root `tsc`, changelog contract. The commits were cherry-picked unchanged onto `main` after #593. Chair light receipts via `prepare_review.py`, no blocking result.
- **Hosted CI at the head:** CI run 50237860934 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50237860366), generated artifacts (50237860993) and AI review authorization arm (50237858211) succeeded at the first attempt; mergeStateStatus CLEAN at finalization.
- **Not verified:** #605's items; #603 (a code descender before a break), which is in its own PR.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 8cf2d4d3cca427f0d2bcd2a808eb4921d1432e4cd398bd5c1631dd8a2f91ef17 (resolver-manifest-v1)
- binding_sha256: f0b93937fc0fa14e1e6117d3115c130abf502f6890e2c44053ce99dd8f4b2111 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@6cac29d99199613bc489cc74e61fa669c422fa86:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T06:00:39.719762+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T06:00:44.295795+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T06:00:47.257799+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#604 MAY merge at exact head 42b781969c80cba830a3728ec6e4ae7a438f3de8. Every discovery finding (claude-opus P1, P2, P3; claude-sonnet F1-F4; deepseek-v4-pro F1-F3), recorded at a718af8, is resolved or dispositioned as C-1, R-1 and R-2 state, and the change a718af8..42b7819 (README wording) introduces no new defect
- **C-1:** #594 contract call (all three seats): the failing case came from the test's fixed-width measurer disagreeing with PDFKit's Helvetica; the exporter's zero-tolerance refusal at a run boundary is the deliberate no-overlapping-text guarantee, so there is no product bug; the README states the contract precisely (layout measures with the PDF's fonts; advance-ratio drift tolerated; the 0.2 em overhang applies to the embedded code font, standard-font runs are bounded by the column; no tolerance at a run boundary, where after a note reference the reference's laid-out width counts) and tests pin both outcomes; a run-boundary epsilon is not taken and is reconsidered only with evidence from a real-font measurer
- **R-1:** #595 fix (all three seats): a line's hanging trailing U+0020 is left out of a code run's ink rect (self side) and of the text-overlap obstacles (obstacle side) with the same hangStartIndex rule as #593; runs with ink keep their rects (spaces have no ink), atoms are never stripped; tests for a 200-space code line, a standard-font hang into column 2 and an all-space code line beside column-2 text, each failing without the fix; impact patch for a private workspace
- **R-2:** Test hardening, diagnostics and pre-existing edges (claude-sonnet F1/F2/F3/F4, deepseek-v4-pro F2/F3, claude-opus P2/P3), dispositioned: verjson-editor#605 (issue body inline in the ballot material) lists, each with acceptance criteria, multi-run, aligned and table-cell obstacle cases; an isolated code-obstacle test with its geometry asserted; a non-hanging all-space code run as an obstacle; a second hanging space run past the column; a reason field on ExportLayoutMismatchError (sonnet F3); renaming the local drawnRuns that shadows the import (sonnet F4); and a control case proving the run-boundary check refuses the #594 test (opus P3)

## Ballots

- **arb-ed594-r1, round 1** (slate `4a6ff0d43e2d979e5ae20ddec0c104a92d6886aa443cd7d5e3164f490f998488`, head `42b7819`): claude-sonnet ACCEPT ×4; claude-opus and deepseek ACCEPT ×2 + REVISE M-1, R-2 (three discovery items lacked a disposition; R-2's evidence did not show #605). Adopted: #605 gained items 5–7.
  - Recorded response SHA-256: claude-opus `c9339321dd2c0201168ce3a99b1769aa8587e6e523a681b8aee222027ae0cdd9`, claude-sonnet `0d4c2ac5de1bef5182bc02a91fd8891d368d4b8ac39e63530bccb7f651a55578`, deepseek `62bf6a83d8eeeff4a8a2e1dbfd0787bbabf13c765799b80199da336aedd56dbf`.
- **arb-ed594-r1, round 2** (slate `71f5e293ae4376124b6aeae5b2970c5db1b6aa84658ea1f7273ad01574da9834`): claude-opus ACCEPT ×4, claude-sonnet ACCEPT ×4, deepseek ACCEPT ×3 + REVISE R-2 (evidence should cite #605, not the #594 fragment). Escalation recorded at the round limit; the chair adopted the intent.
  - Recorded response SHA-256: claude-opus `290fbc422079e445a1f736caae76a04368e845091775bf49c992e1688b46ddb3`, claude-sonnet `030ca59b8a007f9a503c7651b41255ee08b3fb40472add3f0c626098fa7cff6a`, deepseek `38d3e52306b1a5bae127d8597bd7e20c6b9da31c8872ee3d54844321876640da`.
- **arb-ed594-r2, round 1** (slate `5fe7bf006de3bf5e1865ea39198b26f2ed2dcb473aa3c2a309c9ea908476f161`, same head): claude-opus ACCEPT ×4, claude-sonnet ACCEPT ×4, deepseek ACCEPT ×4.
  - Recorded response SHA-256: claude-opus `8c4b8e818cb864c841231c2526f1aaafd0b65e42b3bdf7ddd31a301de85f8a9a`, claude-sonnet `3eaca5472f3e4a639f17943b8af5b4ca4dadb74ba49f7200f2ac875cf72df5c2`, deepseek `670af8ef86184223759ea3bca4791e1f4371d8a7f052e5105009b9179c40cae0`.

## Process accounting

The decision's log covers the run:
- 12 substantive calls by counted members, 0 of them failed;
- 2,130,455 input and 102,914 output tokens, as reported by the providers;
- 1,303 s of accounted call time;
- 14 actionable findings;
- one logged extension of two rounds: `arb-ed594-r1` used its two rounds and ended with one evidence-citation REVISE escalated to the decision owner; the chair adopted it under the owner's standing authority.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

One finding for the board process. Repository-line evidence cannot show that a follow-up issue exists or what it contains, so a seat asked for a citation the ledger can't express. The issue body was passed inline as material instead. A ledger evidence type for issue URLs, with a content digest, would avoid this. No schema change is made here; seats ran one after another.

## Files (`/home/aiciv/arb-runs/cto-editor/b594r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
