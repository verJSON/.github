# ARB chair record — arb-ed545-r1: verjson-editor selection toolbar follow-ups (verjson-editor#590)

- **Run ID:** `arb-ed545-r1` (1 round of 2 reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#590 at `eeed1d3a796676f9a9a59318830a1cd6283b6c42` (base main `e09c54b041686b7a7ff4840fc047a563eb19a2c0`). Discovery ran at `6fb29d22164f7e32077d981f3f5de2e61f1fafd4`.
- **Verdict: APPROVED.** verjson-editor#590 may merge at exact head `eeed1d3a796676f9a9a59318830a1cd6283b6c42`. All three verified members unanimously accepted every candidate on the slate in round 1 (deepseek on a second request after a failed call; its point is filed as #592).
- **Ledger slate digest:** `c826e378dcf522101b8fce5c165ee69b67727cef2210b9fc9ec0066c09ee5169` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#590":"eeed1d3a796676f9a9a59318830a1cd6283b6c42"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"c826e378dcf522101b8fce5c165ee69b67727cef2210b9fc9ec0066c09ee5169","run_id":"arb-ed545-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed545-r1`
- **Citation slate digest (SHA-256 of the fence body):** `450ba6184f0bdacd00d6e57d7ba4f1137c24af81d759be5b0d5d6a804281a13a`
- **Ledger slate digest:** `c826e378dcf522101b8fce5c165ee69b67727cef2210b9fc9ec0066c09ee5169`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#590 merge at its exact head? #590 does every automatable item of #545, the selection formatting toolbar follow-ups from the #537 board, in the shipped editor: `aria-keyshortcuts` only while Alt+F10 can act; Tab and Shift+Tab return focus to the draft (WCAG 2.4.3); Alt+F10 scrolls an off-screen selection into view (also with smooth scrolling) without a history entry; the toolbar opens on release of a primary-button selection drag, tracked by pointer id, and stays closed during a native drag-and-drop; README decisions; smoke-test steps B14–B16 and the NVDA harness at 31 steps. #545 stays open for the human NVDA/VoiceOver run (an owner decision on #539).
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and fix and merge PRs through the normal process. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Review before push:** implemented by an agent session; two independent claude-opus-5-5 passes, both with defects (a drag flag a context-menu press could leave stuck; the attribute advertised mid-drag; modifier keys ending a drag; Ctrl excluded on every platform; non-discriminating tests), all fixed.
- **Discovery** (`6fb29d2`): claude-opus MERGE (P1–P6), claude-sonnet CHANGES (D1, D2, P1–P6), deepseek-v4-pro CHANGES (ARB-1, ARB-2). The three defects and most proposals were fixed in one agent commit (`eeed1d3`); host-integration items were filed as #591.
- **Checks:** the implementer, Node 26.15.0, one job at a time with one worker: `tsc` (both configs), lint, NVDA harness 37, platform unit test, render-next, changelog contract, toolbar spec 44, full functional browser project 227; each new behaviour test fails with its code removed. Chair light receipts via `prepare_review.py`, no blocking result.
- **Hosted CI at the head:** CI run 50194124500 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50194123896), generated artifacts (50194124420) and AI review authorization arm (50194119383) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:** the human NVDA and VoiceOver runs (#545); hosts with modal dialogs or overflow containers (#591); the right-click-during-drag case (#592).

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T00:16:30.900402+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T00:16:35.013789+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T00:16:36.835219+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#590 MAY merge at exact head eeed1d3a796676f9a9a59318830a1cd6283b6c42. Every discovery finding (claude-opus P1-P6; claude-sonnet D1, D2, P1-P6; deepseek-v4-pro ARB-1, ARB-2), recorded at 6fb29d2, is resolved or dispositioned as C-1 and R-1..R-4 state, and the change 6fb29d2..eeed1d3 introduces no new defect
- **C-1:** Direction (all three seats): the automatable #545 items are done in the shipped selection toolbar: aria-keyshortcuts only while Alt+F10 can act, Tab and Shift+Tab return focus to the draft with its selection (WCAG 2.4.3), Alt+F10 scrolls an off-screen selection into view without a history entry, the toolbar opens on release of a primary-button selection drag, and the README records the window-return, tall-selection, line-break and touch decisions; #545 stays open for the human NVDA/VoiceOver run; impact patch; toquorum receives it with the next editor patch release
- **R-1:** Drag robustness (deepseek-v4-pro ARB-1, claude-opus P1, claude-sonnet P1/P2), resolved: the drag is tracked by the primary press's pointerId, so a secondary button pressed and released while the primary is held, or another pointer moving with no button, does not end it, while a new primary press restarts it; the drag and touch flags live in refs and survive a mode or disabled change; a native drag-and-drop of the selection keeps the toolbar closed until dragend or drop
- **R-2:** Test discrimination (claude-sonnet D1/D2, deepseek-v4-pro ARB-2, claude-opus P6), resolved: tests for the pointercancel and window-blur lost-release paths each fail with their code removed; both platform-dependent Ctrl tests pin the platform through one stub, and a unit test covers the platform helper for userAgentData and navigator.platform values; the off-screen Alt+F10 test asserts Undo and Redo stay disabled
- **R-3:** Smooth scrolling, attribute hygiene and the smoke test (claude-opus P3/P5, claude-sonnet P3/P4a/P6), adopted: when the selection is still off screen after the scroll, Alt+F10 waits for scrollend (1 s fallback) and then opens and focuses the toolbar, tested with auto and smooth scrolling; aria-keyshortcuts is written only when its value changes and no longer sits on the toolbar itself; smoke-test B14 has a recovery note if the browser takes the first Alt+F10 and B16 says Alt+F10 is pressed again before Shift+Tab
- **R-4:** Host-integration follow-ups (claude-opus P4, claude-sonnet P4b/P5/P6c), dispositioned: the toolbar portalled to the body inside modal dialogs or focus traps, selections clipped by overflow containers, and short selections under a sticky host header predate this PR and need host fixtures; they are filed as verjson-editor#591 with acceptance criteria and a toquorum nonprod check (toquorum#1012)

## Ballots

- **Round 1** (revision 1, slate `c826e378dcf522101b8fce5c165ee69b67727cef2210b9fc9ec0066c09ee5169`, head `eeed1d3`): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6 (second request).
  - Recorded response SHA-256: claude-opus `dbfe030192a64156cf16075ae98ad2b4c99c9e646c30e8737eedc55344e893bc`, claude-sonnet `587936e9194e03e5239099e769ee6287f659c6211456aa62944c81e86b34f5ca`, deepseek `7b9e75528417234f5323f30162a968bac9ecf3e86fb40acc10e5afa2c2b49e1e`.
- **Failed call, disclosed:** deepseek's first response (SHA-256 `b03ef2cb1265d0f36bc48b8cb9dba097d0cdae6e1d6ce7291aa320966648ce64`) was rejected by the round engine as incomplete dissent (a REJECT of M-1 with a non-string `no_correction`). It also raised a substantive point on R-1: the capture `contextmenu` listener ends a selection drag even while the primary button is held, so a right-click during a left drag shows the toolbar early. The chair verified the point; it is cosmetic (nothing sticks and the drag still ends on release) and is filed as verjson-editor#592. The member's re-requested ballot accepted every candidate. Per the protocol the failed ballot is not counted and was not repaired.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 1 of them failed;
- 1,228,714 input and 149,847 output tokens, as reported by the providers;
- 1,328 s of accounted call time;
- 17 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. Seats ran one after another; the Claude seats read a read-only snapshot and DeepSeek the same material inline. Discovery found three real defects the two code-review passes had missed (untested lost-release paths, a runner-dependent test, and multi-button drags); the chair had them fixed before the ballot and moved host-integration items that need a host to a follow-up issue. Two rounds were reserved.

## Files (`/home/aiciv/arb-runs/cto-editor/b545/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
