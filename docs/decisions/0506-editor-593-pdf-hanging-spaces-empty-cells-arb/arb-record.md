# ARB chair record — arb-ed584-r1: verjson-editor PDF hanging spaces and empty cells (verjson-editor#593)

- **Run ID:** `arb-ed584-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#593 at `5ac023ee533c9cf07d03a82fe63a2ff8bb0ed0ff` (base main `d27fa3eaca37d45484cbc75259d1101ea3e8e2f8`). Discovery ran at `397b3978819e02809726bdb5fc332d1a20f227a3`.
- **Verdict: APPROVED.** verjson-editor#593 may merge at exact head `5ac023ee533c9cf07d03a82fe63a2ff8bb0ed0ff`. All three verified members unanimously accepted every candidate on the revision-2 slate; round 1 had two wording REVISEs (claude-opus R-4, deepseek C-1), both adopted.
- **Ledger slate digest:** `99d5f346a88a5d3326449c1b24a7f71acef3be84e3b7e025775a7b5bb00a4b5c` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#593":"5ac023ee533c9cf07d03a82fe63a2ff8bb0ed0ff"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"99d5f346a88a5d3326449c1b24a7f71acef3be84e3b7e025775a7b5bb00a4b5c","run_id":"arb-ed584-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed584-r1`
- **Citation slate digest (SHA-256 of the fence body):** `f0d9d08dc3226440794061cf97a04d81dad0ba9f913da93af23aa43e4c7896d8`
- **Ledger slate digest:** `99d5f346a88a5d3326449c1b24a7f71acef3be84e3b7e025775a7b5bb00a4b5c`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#593 merge at its exact head? #593 closes #584. Layout lets a line's trailing U+0020 hang past the content edge, and gives an empty paragraph width 0, in body text and cells alike; the PDF exporter refused both with `ExportLayoutMismatchError` (in one probe, 6 of 20 ordinary 120-word paragraphs). The exporter now holds paragraphs, lines and runs to their drawn extent (the trailing hang excluded, atoms never trimmed, an inflated box still refused) in body text, columns, table cells, headers and footers, and accepts zero-width cell blocks; layout is unchanged; editor ADR 0063 gains a dated note.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and make the right engineering decisions. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Review before push:** implemented by an agent session; two independent claude-opus-5-5 passes (pass 1: inflated block accepted, non-discriminating guard test, empty-run scan, unstated U+0020/LTR assumptions, all fixed; pass 2: no defects).
- **Discovery** (`397b397`): claude-opus MERGE (P1–P3), claude-sonnet CHANGES (F1–F5), deepseek-v4-pro CHANGES (A1, P1, P2). Fixed or answered in one agent commit (`5ac023e`): header and footer bands, the hang rule (atoms stop it, only trailing runs trimmed, space-only runs still bounded), more tests, a layout test pinning the trim set; deepseek's A1 answered with the ink-box evidence. Filed #594 (a note reference directly after text).
- **Checks:** the implementer, Node 26.15.0, one job at a time: `build:packages`, export-pdf typecheck, export-pdf tests 192/192, layout tests 238/238, lint, root `tsc`, changelog contract, ADR index, render-next. Chair light receipts via `prepare_review.py`, no blocking result.
- **Hosted CI at the head:** CI run 50200979734 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50200979332), generated artifacts (50200979595) and AI review authorization arm (50200976078) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:** #594, #595 (an all-space code run's fallback rect), bidirectional text (#487).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 7c21fc31d48be3d8af20550843adad34672c9507960aa889d0d8cb3afa8781ec (resolver-manifest-v1)
- binding_sha256: 143b82d3ff3e6d4ddc9421b245e7e679cc854b957dc9c3f01eea0a681230b0c4 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T01:10:23.751420+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T01:10:27.275623+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T01:10:29.685116+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#593 MAY merge at exact head 5ac023ee533c9cf07d03a82fe63a2ff8bb0ed0ff. Every discovery finding (claude-opus P1-P3; claude-sonnet F1-F5; deepseek-v4-pro A1, P1, P2), recorded at 397b397, is resolved or dispositioned as C-1 and R-1..R-4 state, and the change 397b397..5ac023e introduces no new defect
- **C-1:** Direction (all three seats): fixing the PDF exporter rather than layout is right: layout's line fit trims only a trailing U+0020 and keeps it on the line, as it always has for body text, and every empty paragraph has width 0; the exporter now holds paragraphs, lines and runs to their drawn extent (the trailing hang excluded, atoms never trimmed, a box wider than layout's own extent kept and refused) in body text, columns, table cells, headers and footers, accepts zero-width blocks in cells, and leaves layout and the screen unchanged; ExportLayoutMismatchError again means an inconsistent layout; ADR 0063 gains a dated append-only note; impact patch for a private workspace
- **R-1:** Header and footer bands (claude-opus P1, claude-sonnet F1), resolved: band geometry is checked by the drawn extent; a header and a footer of 78 x plus ' y' (block 474 pt in a 468 pt band) export and read back, and both failed at the discovery head; footnote areas already used drawn-tolerant checks and a footnote hang is pinned by a test
- **R-2:** Hang rule precision (claude-opus P2/P3, deepseek-v4-pro P2, claude-sonnet F2), adopted: hangStartIndex stops at an atom (even an empty one) and trimming applies only to the line's trailing runs, not to interior runs ending in a space; the cell check skips only empty-text runs and checks a space-only run as a zero-width rect, so a space run moved out of its cell is refused; unit and integration tests
- **R-3:** Coverage and drift (claude-sonnet F3/F4/F5, deepseek-v4-pro P1), adopted: tests for right- and centre-aligned cell hangs, a hang as a separate bold run, a two-column section, and a last visible glyph leaving its cell by less than the hang (refused); a layout test (packages/layout/test/trailing-spaces.test.ts, referenced from drawn-extent.ts) proves only U+0020 is trimmed so exporter and layout cannot drift silently; the fragment says the 6-of-20 figure comes from one probe; per-run re-measurement and layout's visibleWidth go through the same measurer, which the two-run test pins
- **R-4:** Embedded-text ink rect (deepseek-v4-pro A1), answered without code; wording corrected in round 1 per claude-opus: for code runs embeddedFontTextRect builds the rect from glyph ink boxes and skips inkless glyphs, so a run with visible ink never includes its hanging spaces; a code run made only of spaces falls back to a zero-height rect of its full advance, which can still meet an obstacle that starts above it, a niche case filed as verjson-editor#595; clamping would hide real ink overhang; the comment at the call site records the ink rule; a note reference directly after text, found while testing, is filed as #594

## Ballots

- **Round 1** (revision 1, slate `11780c3a84a945dd00bb4cd1b02af107164059d4a6535306d9e022a517050b13`, head `5ac023e`): claude-sonnet ACCEPT ×6; claude-opus ACCEPT ×5 + REVISE R-4 (the embedded-rect claim was too absolute: an all-space code run falls back to a full-advance zero-height rect; filed #595); deepseek ACCEPT ×5 + REVISE C-1 (an evidence line). Both adopted at revision 2; dispositions recorded in the run state.
  - Recorded response SHA-256: claude-opus `e787d0fc4e581ecb68eb2c9ef1b6e88742c87fd1a20a84a9b826099645c0d380`, claude-sonnet `0c47618b919651705dcd29684cc2052216dad47e90ae510317944e75885337a9`, deepseek `8070b0fc87d5ca2fe7f2dac2eeb2385a44d28c460e0356ef0836028001bd47a6`.
- **Round 2** (revision 2, slate `99d5f346a88a5d3326449c1b24a7f71acef3be84e3b7e025775a7b5bb00a4b5c`, same head): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6.
  - Recorded response SHA-256: claude-opus `750ea5622fa1b6bb9141c47e0245a71c79749aaf69341ac2477d740bcb951abb`, claude-sonnet `7801ff0e11f5167611d6e42ea2ed5f2cda2831814c50d03fe56d09f65312cbb1`, deepseek `e25f851a79e92ad77035f1ed1827660a76c90301085590fbb4d5951ef02d0560`.
- **Retained dissent** carried into revision 2: the two round-1 REVISEs with their adopted dispositions (`retained_dissent` in the ledger).

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,787,571 input and 149,463 output tokens, as reported by the providers;
- 1,648 s of accounted call time;
- 13 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. Seats ran one after another; the Claude seats read a read-only snapshot and DeepSeek the same material inline. Discovery widened the fix to header and footer bands (two seats independently) and tightened the hang rule; deepseek's defect claim was answered with evidence (glyph ink boxes) rather than code. Two rounds were reserved.

## Files (`/home/aiciv/arb-runs/cto-editor/b584/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
