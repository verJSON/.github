# ARB chair record — arb-ed566-r1: verjson-editor source-text mode and prosemirror-view 1.44 (verjson-editor#574)

- **Run ID:** `arb-ed566-r1` (two rounds of two reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#574 at `28402f10eb396556e3b7a9f1d6765ae166b48bc1` (base main `4ff1d73832300cb5175d7a9d3ace360e9edd8cd9`). Discovery ran at `32ebf7d3e37ad3b197c9237dc6cb5d2f1f140a8f`.
- **Verdict: APPROVED.** verjson-editor#574 may merge at exact head `28402f10eb396556e3b7a9f1d6765ae166b48bc1`. All three verified members unanimously accepted every candidate on the revision-2 slate; round 1 had five REVISE votes from claude-opus on evidence lines and wording (M-1, R-1, R-2, R-6, R-7), all adopted at revision 2.
- **Ledger slate digest:** `a29532c6db9af55ae32f5ce5f4a5a0801e9bc62aaea4a641ad0c395644203be0` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#574":"28402f10eb396556e3b7a9f1d6765ae166b48bc1"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7"],"ledger_slate_sha256":"a29532c6db9af55ae32f5ce5f4a5a0801e9bc62aaea4a641ad0c395644203be0","run_id":"arb-ed566-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed566-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b7f110a3710544e574d318fde182bc0961004d7fa7ad055c7b6dfb67c938b3e6`
- **Ledger slate digest:** `a29532c6db9af55ae32f5ce5f4a5a0801e9bc62aaea4a641ad0c395644203be0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#574 merge at its exact head? #574 closes #566 and #552, the two host-facing fixes toquorum's integration (toquorum#1004, #1012) relies on:
  - **#552:** `prosemirror-view` resolved to 1.44.4 (the #553 hold lifted; only that package moves). From 1.44.1 the view restores its own selection on focus, so Playwright `fill()` appended; the browser tests now replace the draft as a user does (focus, keyboard select-all, insertText) through one shared helper, `replaceDraftText`; assertions unchanged.
  - **#566:** an opt-in `sourceText` prop on `DocumentEditor`: StarterKit input/paste rules and autolink off; every paste or drop plain text, one paragraph per line, blank lines kept (`transformPasted`, `clipboardTextParser`, `handlePaste`, `handleDrop`, `clipboardTextSerializer`); Edit › Paste prefers `text/plain`; file-only pastes and text-less drops change nothing; a draft opened from text or a parsed `CanonicalDocument` is paragraphs only; formatting toolbars and the Insert menu hidden; formatting shortcuts swallowed by a priority-10000 keymap whose coverage a unit test checks against every draft extension's `addKeyboardShortcuts()`; `aria-keyshortcuts` omitted; the prop is captured once at mount. Default behaviour unchanged. Fragments 552 patch, 566 minor; README documents the mode.
- **Decision owner:** Pouya (pyousefi). The owner's clarification (2026-12-17, relayed by the team lead): review and resolve the outstanding verjson-editor PRs and issues, bugs first, then anything toquorum's integration relies on, through PRs with the normal process. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`32ebf7d`):
  - claude-opus-5-5: CHANGES. D1 (defect: a draft opened from a parsed document with heading blocks created heading nodes), P1 (shortcut test checked the list against itself), P2 (prop partly reactive), P3 (`aria-keyshortcuts` with no handler), P4 (say what #552 changes for hosts).
  - claude-sonnet-5-5: CHANGES. F1 (same defect), F2 (blocklist self-test), F3 (Suggesting-mode paste and drop coverage), F4 (README line on untrusted content), F5 (#552 guidance and regression test), F6 (impact fine).
  - deepseek-v4-pro: CHANGES. F1 (Mod-k link shortcut not blocked, high), F2 (HTML-only drop with no text inserts a blank paragraph).
- **Chair dispositions** (`28402f1`, one commit by the implementing agent, then a fifth independent code-review pass with no defects):
  - **D1 / F1:** fixed; `contentFromText` gets no source in source-text mode (initial content and `replace()`); `?markdown-source` fixture; browser tests on mount and import plus a default-mode control; README.
  - **deepseek F2:** fixed as a guard (`transformPasted` returns `Slice.empty` for empty flattened text; `handleDrop` swallows an empty non-move drop), with unit tests that fail on the previous commit; the blank paragraph could not be reproduced in Chromium, so the browser test is a regression guard.
  - **deepseek F1:** disproved. No tiptap extension binds Mod-k; the editor's Ctrl/Cmd+K is a `FormattingToolbar` keydown listener that is unmounted in source-text mode; a browser test proves it inert.
  - **P1 / F2:** a unit test enumerates every draft extension's shortcuts against the blocklist and an explicit allowlist; a second requires every blocked key to be bound; a browser control shows Ctrl/Cmd+B formats in the default editor.
  - **P2, P3, P4 / F5, F4:** prop captured once; `aria-keyshortcuts` omitted; editor-API select-all test and host guidance; README line on untrusted content.
  - **F3:** paste half proven (Suggesting mode refuses pastes in source-text mode exactly as in the default editor; two browser tests); the drop half deferred to #577.
- **Review before push:** implemented by an agent session; five independent claude-opus-5-5 code-review passes (pass 1 three defects fixed together in 2909723; pass 2 one in 84fc24a; pass 3 one in 32ebf7d; pass 4 none; pass 5 on the ARB-fix commit none), each fix with tests that fail on the previous commit.
- **arb-ed566-r1, round 1** (revision 1, at `28402f1`): claude-sonnet ACCEPT ×9, deepseek-v4-pro ACCEPT ×9, claude-opus ACCEPT ×4 + REVISE M-1, R-1, R-2, R-6, R-7 (evidence lines and wording: which assertions each D1 test makes, the exact new unit tests for the empty-slice guard, the missing Suggesting-mode drop disposition, the commit-per-defect claim; and a stale `#570` in the chair's ballot header). All adopted as revision 2 (#577 filed for the drop half).
- **arb-ed566-r1, round 2** (revision 2, at `28402f1`): unanimous ACCEPT on all 9 candidates; validator APPROVED, full_slate, run_state_verified.
- **Chair checks at the head** (trusted runner, Node 26.15.0), with no blocking result from `prepare_review.py`:
  - build, `npm test`, lint and `npm ls --all` (receipt ed-suite); the changelog contract test, `render-next.sh` and `git diff --check` (ed-contract); the NEXT base-to-head check (ed-next);
  - functional browser project 188/188 (2 workers);
  - keystroke-to-paint p95 prose 14.0 / page-references 14.3 ms (pass; 13.9 / 14.7 at the discovery head; ADR 0059 item 5).
- **Hosted CI at the head:** CI run 50062810284 (`ci / build-test`, `ci / eligibility`, `ci-node-floor`, `test-levels`), changelog contract (50062809641), generated artifacts (50062810226) and AI review authorization arm (50062802215) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:**
  - Suggesting-mode drops in source-text mode (#577);
  - toquorum's adoption of the mode (its own PR after the release);
  - the native Windows NVDA listening run.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T12:49:29.179976+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T12:49:32.855520+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T12:49:35.218226+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#574 MAY merge at exact head 28402f10eb396556e3b7a9f1d6765ae166b48bc1. Every discovery finding (claude-opus D1, P1-P4; claude-sonnet F1-F6; deepseek-v4-pro F1-F2), recorded at 32ebf7d, is resolved or dispositioned as C-1 and R-1..R-7 state in revision 2 (R-1 and R-2 cite the exact tests, R-6 defers Suggesting-mode drops to #577, R-7 names the commits), and the change 32ebf7d..28402f1 (one commit: parsed source as paragraphs, empty-slice guards, shortcut inventory test, aria/mount-time hardening, tests and README) introduces no new defect
- **C-1:** Direction (all three seats): an opt-in prop with every new branch gated on it is the right shape; default-mode hosts see no change (pasteClipboard's preferText defaults to false, sourceTextEditorProps are spread only when set, contentFromText still receives the document source when the prop is unset); the #552 adaptation is a test-side change answering a prosemirror-view behaviour change, not a hidden editor bug (the editor's own select-all paths go through ProseMirror state and are unaffected; only a DOM selection set right after focus is), and the lockfile moves only prosemirror-view 1.42.8 -> 1.44.4; impact minor for #566 (additive public prop) and patch for #552 are right
- **R-1:** Parsed source blocks (claude-opus D1, claude-sonnet F1, filed as defects and fixed at the head): in source-text mode contentFromText receives no document source for the initial content and in replace() at revision 0, so a CanonicalDocument whose parser reports heading blocks opens as paragraphs; the harness gained a ?markdown-source fixture ("## Title\nBody" with a heading block); browser tests assert no h1-h6 and a paragraph-only getJSON on mount and on import, the mount test also asserts the empty outline ("Add headings to organize your draft.") and the import test also asserts session.text "## Title\nBody", with a default-mode control that still shows the heading; the README's bullet says a draft opened from text or a parsed document is paragraphs only, while initialDraft.content and JSON import keep formatting
- **R-2:** Text-less drops (deepseek-v4-pro F2, filed as a defect; fixed as a guard): transformPasted returns Slice.empty when the flattened text is empty and handleDrop swallows a non-move drop with no text/plain and an empty parsed slice; the chair's implementer could not reproduce a blank paragraph in Chromium (an image-only HTML slice parsed to an empty paragraph whose open slice inserted nothing), so the browser test for image HTML dropped inside and between lines is a regression guard and the unit tests (empty flattened text -> Slice.empty; handleDrop swallows an empty drop, returns false for a move) fail on the previous commit
- **R-3:** Mod-k (deepseek-v4-pro F1, filed as a high defect; disproved and tested): no tiptap extension binds Mod-k and the Link extension has no shortcut; the editor's Ctrl/Cmd+K is a keydown listener in FormattingToolbar (src/toolbar.tsx), which is not mounted in source-text mode; a browser test selects a URL, presses ControlOrMeta+k and asserts the draft stays focused, no dialog or Link URL field appears, no `a` mark exists and session.text is unchanged; the unit test 'blocks only shortcuts some draft extension binds' would fail if Mod-k were added to the blocklist; the README lists +K among the inert shortcuts
- **R-4:** Shortcut coverage (claude-opus P1, claude-sonnet F2): a unit test resolves the draft extensions as DocumentEditor configures them, collects every key from each extension's addKeyboardShortcuts() (plus ArrowRight for exitable marks) and requires each to be in SOURCE_TEXT_BLOCKED_SHORTCUTS or on an explicit non-formatting allowlist (Enter/Shift-Enter/Mod-Enter, Backspace/Delete variants, Tab/Shift-Tab list sink/lift, arrows, undo/redo incl. Cyrillic Mod-я, Mod-f/Mod-h, Mod-Alt-0 setParagraph); a second test requires every blocked key to be bound by some extension; a browser control shows Ctrl/Cmd+B does format in the default editor; the inventory found no unblocked formatting key
- **R-5:** Mount-time semantics and ARIA (claude-opus P2, P3): the prop is captured once (useState(requestedSourceText)) so a host toggling it without a key change cannot produce a mixed mode, and the README says later changes are ignored; aria-keyshortcuts is omitted in source-text mode because the selection toolbar that handles Alt+F10 is not mounted (browser test: absent in source-text, Alt+F10 in default)
- **R-6:** #552 host guidance and Suggesting mode (claude-opus P4, claude-sonnet F3, F4, F5): a browser test runs editor.commands.focus() then selectAll() then types and asserts the text was replaced (the editor-API path hosts should use), and the README and the 552 fragment tell hosts to select through the editor API rather than a DOM selection right after focus; Suggesting-mode pastes are refused in source-text mode exactly as in the default editor (DocumentEditor's capture listener), proven by two browser tests (one-line and multi-line paste: notice shown, draft unchanged, 0 pending changes), and the README says so and tells hosts loading content they do not control via initialDraft.content or JSON import to check the onChange content before saving; the drop half of claude-sonnet F3 (a one-line or multi-line drop in Suggesting mode in source-text mode, where handleDrop dispatches its own replaceRange and review.ts decides) is not tested here and is deferred to verjson-editor#577, which asks for the expected behaviour (most likely refusal like paste), two browser tests and a README sentence
- **R-7:** Review before push (disclosure): implemented by an agent session; five independent claude-opus-5-5 code-review passes: pass 1 three defects (drop bypassed flattening; Edit > Paste dropped text/plain and merged hardBreak lines; file-only paste deleted the selection), pass 2 one (drop with text/plain and text/html used the HTML's text), pass 3 one (copy-drag/copy-paste doubled blank lines: no clipboardTextSerializer), pass 4 none, pass 5 (on the ARB-fix commit) none; pass 1's three defects fixed together in 2909723, pass 2's in 84fc24a, pass 3's in 32ebf7d, each with tests that fail on the previous commit; keystroke p95 at 32ebf7d prose 13.9 / page-refs 14.7 ms (pass) and re-measured at the head for the record

## Ballots

- **Round 1** (revision 1, slate `3c89af1a55257f305434836464820e948ab2a62705ec4318ad30571c11cd5a3c`, head `28402f1`): claude-sonnet ACCEPT ×9, deepseek ACCEPT ×9, claude-opus ACCEPT ×4 + REVISE M-1, R-1 (which assertions each D1 test makes), R-2 (cite the new unit tests, not the pre-existing one), R-6 (no disposition for Suggesting-mode drops; deferred to #577), R-7 (pass 1's three defects were fixed in one commit, not one each). Corrections adopted at revision 2; dispositions recorded in the run state by the chair. The round-1 ballot header carried a stale "#574" from the chair's template; the slate, pins and reports named #574, and revision 2's header reads #574.
  - Recorded response SHA-256: claude-opus `dac90a82e5929309c23aa21642cfdafa3447bba04529b31e28248e9c4f932d92`, claude-sonnet `31843a32a138250b4b6f8227bfd8eb72f442dbcf438d70dd6cc1dbc3c75878cd`, deepseek `df87bc9d141a941d6b09ae1dfcb95a0e224c7c4393b93fc3be23d7c3dd93f11e`.
- **Round 2** (revision 2, slate `a29532c6db9af55ae32f5ce5f4a5a0801e9bc62aaea4a641ad0c395644203be0`, head `28402f1`): claude-opus ACCEPT ×9, claude-sonnet ACCEPT ×9, deepseek ACCEPT ×9.
  - Recorded response SHA-256: claude-opus `5b51c148d9633843d236248904b994395a0d5978f8025daaada60c117babdb94`, claude-sonnet `0b2ea3fc11872135906b11163d47ad5b8807d02879e938fd08d28599ab8576ad`, deepseek `43ca256c67917a1b12f9e7c83385e416e74600a6f3a1bae0456da2d86e25dee4`.
- **Retained dissent** carried into revision 2: the five round-1 REVISE votes with their adopted dispositions (`retained_dissent` in the ledger).

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 4,104,352 input and 111,760 output tokens, as reported by the providers;
- 1,380 s of accounted call time;
- 18 actionable findings;
- no extension; both reserved rounds were used (round 2 adopted five wording and evidence corrections).

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. Discovery produced two real defects (the same one from both Claude seats, one more from DeepSeek) and one disproved high-severity claim (Mod-k), all answered with code, tests and evidence rather than argument. Round 1's dissent came from one seat and was entirely about the chair's own record (evidence lines, a missing disposition, an over-claim in the disclosure, a stale PR number in the ballot header), which the other two seats had accepted; the chair adopted every correction. The implementation was done by a separate agent session under five independent review passes, and the board's material records which pass found what. Every member echoed the circulated revision and digest in both rounds.

## Files (`/home/aiciv/arb-runs/cto-editor/b566/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes and reports (`disc-*`), the five code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
