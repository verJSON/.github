# ARB chair record — arb-ed575-r1: verjson-editor PDF wide-table policy (editor ADR 0063) (verjson-editor#586)

- **Run ID:** `arb-ed575-r1` (1 round of 2 reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#586 at `358fd0eb6c2a79fe1334fe78132f4c5388649b68` (base main `d5086041b883eea4a7ac22c16d5cfbf34f7b846b`). Discovery ran at `a9699fccb13ddf746efb7d622603f61c92abc003`.
- **Verdict: APPROVED.** verjson-editor#586 may merge at exact head `358fd0eb6c2a79fe1334fe78132f4c5388649b68`. All three verified members unanimously accepted every candidate on the slate in round 1.
- **Ledger slate digest:** `de28776c8256001e59a6b7e63240ab2132fd621c269b0acc4870d904493aa943` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#586":"358fd0eb6c2a79fe1334fe78132f4c5388649b68"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"de28776c8256001e59a6b7e63240ab2132fd621c269b0acc4870d904493aa943","run_id":"arb-ed575-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed575-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b96ef73eb9b73fb0b934fd47868aea46441e42ea76ea2080f7902420c6daeefa`
- **Ledger slate digest:** `de28776c8256001e59a6b7e63240ab2132fd621c269b0acc4870d904493aa943`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#586 merge at its exact head? #586 closes #575 and records editor ADR 0063, the PDF wide-table policy: the exporter refuses, before any asset or drawing, exactly the tables in which some cell cannot hold its padding, list indent and the widest unbreakable piece it draws (a WinAnsi glyph other than U+0020, or a whole page-field or note label), or has no positive line width, with a typed `ExportTableColumnsError` (`tableId`, `columns`, `maxColumns`, `contentWidth`, `cellId`). Before, such tables failed with `ExportLayoutMismatchError`, the error for inconsistent layouts. Rejected: scaling, landscape, refusing in layout, keeping the mismatch error, a fixed worst-case count; deferred: splitting columns across pages (#480). `@verjson/editor-export-pdf` is a private workspace.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and make the right engineering decisions, with options and a recommendation, durable ones as editor ADRs. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Review before push:** implemented by an agent session; two independent claude-opus-5-5 passes. Pass 1 found that page-field and note labels are wider than one glyph and that a fixed worst-case count refused drawable tables; the chair changed the rule to refuse exactly what cannot be drawn. Pass 2 raised grapheme clusters, tabs and a missing `finally`, all handled.
- **Discovery** (`a9699fc`, seats one after another): claude-opus CHANGES (D1 the column check ran before the cell content guards; D2 Unicode spaces charged 0; P1 centred-line claim wrong; P2 maxColumns is advice; P3 #584 not blocking), claude-sonnet MERGE (F1 scope the ADR mismatch claim, link #584; F2-F8), deepseek-v4-pro MERGE (F1 #584 outside the policy; F2 centred lines; F3 page labels depend on layout). Both defects fixed and every proposal adopted in one agent commit (`358fd0e`); the grapheme/tab handling became unreachable once the guards ran first and was removed.
- **arb-ed575-r1, round 1** (revision 1, at `358fd0e`): unanimous ACCEPT on all 6 candidates; validator APPROVED, full_slate, run_state_verified.
- **Checks:** the implementer, Node 26.15.0, one job at a time: `build:packages`, export-pdf typecheck, export-pdf tests 166/166, lint, root `tsc --noEmit`, ADR index regenerated and its test, render-next, changelog contract; each new test fails on the code it replaces where meaningful. Chair light receipts via `prepare_review.py` at the head, no blocking result.
- **Hosted CI at the head:** CI run 50182510754 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50182510319), generated artifacts (50182510696) and AI review authorization arm (50182506148) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:** #584 (empty cell, hanging trailing space) is out of scope; `maxColumns` is advice for the current content and page labels.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: b70cd466addd10c2ce6605796bfe59690d10b6f1da13956ffbf45617e17dffbc (resolver-manifest-v1)
- binding_sha256: f10f7145c3c993e209afec2323bf1fc936e76a82fe37f14ba90a73db95c22fe1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T23:05:25.446020+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T23:05:29.563723+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T23:05:32.048993+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#586 MAY merge at exact head 358fd0eb6c2a79fe1334fe78132f4c5388649b68. Every discovery finding (claude-opus D1, D2, P1-P3; claude-sonnet F1-F8; deepseek-v4-pro F1-F3), recorded at a9699fc, is resolved or dispositioned as C-1 and R-1..R-4 state, and the change a9699fc..358fd0e introduces no new defect
- **C-1:** Policy (all three seats; editor ADR 0063): refuse in the PDF exporter, before any asset or drawing, exactly the tables in which some cell cannot hold its padding, list indent and the widest unbreakable piece it draws, or has no positive line width, with a typed ExportTableColumnsError (tableId, columns, maxColumns, contentWidth, cellId), is the right engineering decision under the owner's standing authority; scaling, landscape, refusing in layout, keeping the mismatch error and a fixed worst-case count are rejected and splitting columns across pages is deferred to column widths (#480), each with its reason; layout, the on-screen pages and DOCX export are unchanged; export-pdf is a private workspace, so impact patch and no host change
- **R-1:** Guard order (claude-opus D1), resolved: the cell content guards run before the column check (assertSupportedTableParagraphs first; inside the check each cell paragraph gets assertSupportedMarks and each run the shared assertSupportedRunFont, the same font-family and WinAnsi refusals as assertSupportedFonts) so content no standard font can draw is refused with its own typed error at any column count; the grapheme/tab handling is dropped as unreachable; tab and combining-accent cells at 40 columns now get ExportUnsupportedContentError font glyph
- **R-2:** Drawn spaces (claude-opus D2, claude-sonnet F4), resolved: only U+0020, which layout absorbs at a line break, is charged 0; NBSP and every other glyph are measured; 50 NBSP cells at 24 pt on Letter are refused with ExportTableColumnsError (maxColumns 43) instead of ExportLayoutMismatchError
- **R-3:** Accuracy of ADR 0063 and the error (claude-opus P1/P2, claude-sonnet F1/F3/F5, deepseek-v4-pro F1-F3), adopted: a line too wide for its cell starts flush left whatever the alignment (alignmentOffset clamps), with centred and right-aligned boundary tests at 28 columns on Letter; maxColumns is advice for the table's current content and page labels (message, JSDoc, ADR, README, fragment); the ADR's mismatch claim is limited to cells holding non-empty text and links #584, as does the fragment; the 9-column tab figure is removed
- **R-4:** #584 (all three seats), dispositioned: an empty table cell or a trailing space hanging past a cell fails with ExportLayoutMismatchError at any column count; this predates #586, is orthogonal to the column count, is filed as verjson-editor#584 and recorded in ADR 0063's Consequences, and does not block this merge

## Ballots

- **Round 1** (revision 1, slate `de28776c8256001e59a6b7e63240ab2132fd621c269b0acc4870d904493aa943`, head `358fd0e`): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6.
  - Recorded response SHA-256: claude-opus `b71c1d17bf2b17b74cebb15f89fe3380564eeabd8fc6ac9a8d605852135a867d`, claude-sonnet `9c142f71e600e5953b07c9b3f21111aae983a3edccde58410be020b8ae403ea0`, deepseek `cf4432a66471a44ee82377a52a9a1ebfda934ab31b500ac4ddbb4e69dc4b6034`.
- No retained dissent.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 2,443,355 input and 75,623 output tokens, as reported by the providers;
- 681 s of accounted call time;
- 16 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The seats ran one after another; the Claude seats read a read-only snapshot and DeepSeek the same material inline. claude-opus's discovery found two real defects the two code-review passes had missed (guard ordering and the Unicode-space trim), which the chair had fixed before the ballot; the other seats' proposals overlapped and were adopted. Every member echoed the revision and digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b575/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
