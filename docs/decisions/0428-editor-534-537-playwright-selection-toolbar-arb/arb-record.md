# ARB chair record — arb-ed534-537-r1: verjson-editor Playwright server isolation and selection formatting toolbar (verjson-editor#534, #537)

- **Run ID:** `arb-ed534-537-r1` (one round, no extension).
- **Date:** 2026-12-13 (UTC)
- **Subject heads:** verjson-editor#534 at `0a9b395e2e08537a2fb2dc85aea7281545ced760` and verjson-editor#537 at `912525433cd0421c4aa8f0a49baeebc9a63f6036` (base main `632d53ee4270cb08f538e93633619de7e7f6c8ae`). Discovery ran at #534 `1eed4eaceb46b27e5216793e9380bc1f53a8d255` / #537 `2150b94be80691c9a2bb964de2aff747b3266703`.
- **Verdict: APPROVED.** verjson-editor#534 may merge at exact head `0a9b395e2e08537a2fb2dc85aea7281545ced760`, and verjson-editor#537 at exact head `912525433cd0421c4aa8f0a49baeebc9a63f6036`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `262571d7aa4b8db57a9b0b1a19d289ccbfbead38b691a31e3ccbf9ae27cdded4` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#534":"0a9b395e2e08537a2fb2dc85aea7281545ced760","verJSON/verjson-editor#537":"912525433cd0421c4aa8f0a49baeebc9a63f6036"},"items":["M-1","C-1","C-2","R-1","R-2","R-3","R-4","R-5","R-6","R-7"],"ledger_slate_sha256":"262571d7aa4b8db57a9b0b1a19d289ccbfbead38b691a31e3ccbf9ae27cdded4","run_id":"arb-ed534-537-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed534-537-r1`
- **Citation slate digest (SHA-256 of the fence body):** `e62d5b3dcc124e004cb2ffd52972eb960c84ee83cc7cddc43763b7a6b07cf23f`
- **Ledger slate digest:** `262571d7aa4b8db57a9b0b1a19d289ccbfbead38b691a31e3ccbf9ae27cdded4`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#534 and #537 each merge at its exact head?
  - **#534** fixes #514. Playwright always starts its own Vite server: `reuseExistingServer` is false and Vite uses `--strictPort`, so an occupied port fails before any test. A configuration test covers every `CI`/`PLAYWRIGHT_PORT` combination, and the README tells developers what to do.
  - **#537** fixes #533. It is a selection formatting toolbar pilot for the shipped Tiptap editor:
    - Bold, Italic and Clear formatting beside a desktop selection;
    - Alt+F10 to enter, arrow keys to move and Escape to leave;
    - a shared one-undo clear command;
    - a guard that drops stale activations.

    After the board, it also returns focus to the draft whenever the toolbar closes while focused, and opens for a select-all selection that holds text. README and NEXT record that only Chromium and axe checked it; manual screen-reader evidence is tracked in #545.
- **Decision owner:** Pouya (pyousefi). The team lead relayed the owner's task "fix and finish outstanding PRs and issues in verjson-editor" (2026-12-13). The standing authority (portal, 2026-12-11) covers the review: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Preparation:**
  - Both branches were rebased onto `main` at `632d53e` (#536's merge) without conflicts and marked ready.
  - Hosted CI at the rebased heads was green.
  - The chair ran `npm test` and `npm run lint` at both heads, and #537's touched browser specs (41/41). It also confirmed that an occupied port 5173 makes Playwright exit before any test.
- **Discovery** (#534 `1eed4ea` / #537 `2150b94`):
  - claude-opus-5-5: #534 MERGE (534-P1). #537 CHANGES: 537-D1 is a defect (focus falls to `<body>` when the toolbar closes while focused); P1-P5 are proposals.
  - claude-sonnet-5-5: MERGE on both (F1-F10). F4 includes the same focus-loss scenario.
  - deepseek-v4-pro: #534 MERGE (F534-1). #537 CHANGES: F537-1 is a defect (select-all makes an `AllSelection`, which never opened the toolbar); F537-2 and F537-3 are proposals.
- **Chair verification:** both #537 defects reproduced as new browser tests that failed at `2150b94`.
- **Fixes:**
  - **#537 at `9125254`:**
    - a layout effect returns focus to the draft, or to the read-only draft, which has `tabindex="0"`;
    - `readTarget` accepts a `TextSelection` or `AllSelection` only when the range holds text;
    - the `AllSelection` native-range check is added;
    - the existing specs scope the persistent toolbar by its exact name;
    - the README and NEXT disclose the screen-reader gap.
  - **#534 at `0a9b395`:** the configuration test is parametrized and the README gains the port note.
  - The remaining proposals are in #545.
- **Review before push:**
  - Three independent claude-opus-5-5 code-reviewer passes ran on the #537 fix deltas.
  - Pass 1 found that select-all opened the toolbar on an empty draft. Pass 2 found that the `"\n"` block separator still did so across several empty paragraphs.
  - Both were fixed with tests seen to fail first. Pass 3 found no defects.
- **Chair checks at the heads** (trusted runner, Node 26.13.1):
  - `npm test` and `npm run lint` pass.
  - The full functional browser project passes at #537's head (164/164, two workers).
  - `prepare_review.py` reports no blocking result for either head. Its checks were targeted tests and lint, `render-next` with `git diff --check`, and NEXT base-to-head additions.
- **arb-ed534-537-r1, round 1:** unanimous ACCEPT on all 10 candidates.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T23:13:11.265668+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T23:13:15.183919+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T23:13:17.306311+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#534 MAY merge at exact head 0a9b395e2e08537a2fb2dc85aea7281545ced760 and verJSON/verjson-editor#537 MAY merge at exact head 912525433cd0421c4aa8f0a49baeebc9a63f6036. Every discovery finding (claude-opus 534-P1, 537-D1, 537-P1..P5; claude-sonnet F1-F10; deepseek-v4-pro F537-1..3, F534-1), recorded at 1eed4ea/2150b94, and every code-reviewer finding is resolved or dispositioned as C-1, C-2 and R-1..R-7 state, and the changes 1eed4ea..0a9b395 and 2150b94..9125254 introduce no new defect
- **C-1:** #534 direction (all three MERGE): playwright.config.ts sets reuseExistingServer false unconditionally and Vite runs with --strictPort, so a run never tests another checkout's server and an occupied port fails before any test (chair: a plain HTTP server on 127.0.0.1:5173 made Playwright exit with 'is already used'); CI already ran with false, no script or workflow relied on reuse, and the dev script binds 127.0.0.1 like the probe; the NEXT fragment is patch
- **C-2:** #537 design confirmed by all three: the dispatch guard re-reads the editor state and requires the same document and selection as the displayed and retained target, the pointerdown's selection version for pointer clicks, and toolbar focus or editor focus with a matching native range; canFormatDraft blocks disabled, non-editing, destroyed, non-editable and review modes; Clear formatting is one transaction after closeHistory over the clearable-mark allowlist, so one undo restores it and links and block structure survive; role toolbar with a distinct name, aria-pressed including mixed, 44 px targets, inert and hidden while closed; viewport clamping on resize, scroll and zoom; minor NEXT fragment
- **R-1:** Focus fell to <body> when the toolbar closed while it held focus (claude-opus 537-D1; claude-sonnet F4 scenario B): window blur, a document or mode change or a stale activation made the focused control inert; a layout effect now returns focus to the draft whenever the toolbar closes while it contains the active element, via editor.view.focus() when formattable, otherwise the read-only draft, which carries tabindex 0 (src/editor.tsx); the new test focuses Bold with Alt+F10, dispatches a window blur and asserts the draft is focused with its selection; the chair saw it fail before the fix
- **R-2:** Select-all never opened the toolbar (deepseek-v4-pro F537-1; claude-sonnet F7): Ctrl+A makes a ProseMirror AllSelection, which readTarget refused; readTarget now admits a TextSelection or AllSelection only when doc.textBetween(from, to, '') is nonempty, and hasNativeRange accepts a native range that covers the first to last text position for an AllSelection; two independent code-reviewer passes found that an empty draft, and then the '\n' block separator over several empty paragraphs, still opened it, and both were fixed; tests cover select-all with text (Bold formats the whole draft) and an emptied draft with three empty paragraphs (stays hidden, also after Alt+F10), each seen to fail before its fix
- **R-3:** Existing specs (consequence of R-2): select-all now shows the selection toolbar too, so the persistent toolbar's non-exact 'Formatting' name matched both; formatting.spec.ts and review.spec.ts now use exact: true, as the PR's other five specs already did; the full functional browser project passed locally (164/164, two workers) and runs in hosted CI
- **R-4:** #534 coverage and documentation (claude-sonnet F2, claude-opus 534-P1, deepseek-v4-pro F534-1): the configuration test now asserts reuseExistingServer false and the URL for all four CI/PLAYWRIGHT_PORT combinations (the default-local case fails on the old expression); the README says the suite never reuses a server and to stop npm run dev or set PLAYWRIGHT_PORT; an explicit reuse opt-in is deliberately not offered, because reuse is what #514 removes
- **R-5:** Screen-reader evidence gap stays honest and durable (deepseek-v4-pro F537-3, claude-opus 537-P4): the README and the NEXT fragment state that only Chromium and axe checked the toolbar and that manual screen-reader evidence is missing, tracked in verjson-editor#545, which also lists adding the steps to docs/accessibility-smoke-test.md and the NVDA harness's step list
- **R-6:** Non-blocking follow-ups filed as verjson-editor#545: Tab/Shift+Tab leaving the body-portalled toolbar (claude-opus 537-P1), a stale-activation test after a keyboard-only mode change (537-P2; the guard exists and was reviewed), a real touch context (537-P3), overlap with large selections or the sticky menu (537-P5), Alt+F10 with the selection off-screen (claude-sonnet F4 scenario A), mid-drag opening (F6), triple-click and hard-break edges (F7), the toolbar staying dismissed after a blur and return now that focus returns (F8, deepseek-v4-pro F537-2), and aria-keyshortcuts when the shortcut cannot act (F9); claude-sonnet F5 (any document change closes the toolbar) fails closed and F10 (Escape not stopped) is intended, so neither changes
- **R-7:** Review before push and process disclosure: the chair reproduced 537-D1 and F537-1 with failing browser tests before fixing; three independent claude-opus-5-5 code-reviewer passes ran on the fix deltas before push, the first two found one defect each (select-all on an empty draft; the block separator), both fixed with failing-first tests, and the third found none; local checks at both heads on Node 26.13.1: npm test, lint, render-next and git diff --check pass

## Ballots

- **Round 1** (revision 1, slate `262571d7aa4b8db57a9b0b1a19d289ccbfbead38b691a31e3ccbf9ae27cdded4`): claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, deepseek ACCEPT ×10.
  - Recorded response SHA-256: claude-opus `17dab90c3a6a4971f3aa126f56a59ceb6204aa5e469c6714e567e6cbf0cb1afd`, claude-sonnet `34df83d4538f8bd049fbf26f1bfbb3d0c3550acdab9c7a7bacefb0f2652b64ce`, deepseek `560d3a3207fbc36033411722b606f68bc42086191ecfe4d683205dd3293dd354`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,922,275 input and 94,980 output tokens, as reported by the providers;
- 816 s of accounted call time;
- 21 actionable findings;
- no extension; one of the two reserved rounds was used.

The three independent code-reviewer passes, the provider probes and the chair's local Playwright runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot with both heads' full trees, and DeepSeek the same diffs, bodies and logs inline with a budget note. Two members independently classified a different #537 defect (focus loss; select-all), and the chair turned each into a failing test before fixing it, which kept the dispositions verifiable. Every member echoed revision 1 and the slate digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b534/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
