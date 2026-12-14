# ARB chair record — arb-tq1004-r1: toquorum verJSON editor integration (toquorum#1004)

- **Run ID:** `arb-tq1004-r1`
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1004 at `25dd8df6fa160c863400de6da7036c7750dd2d3e` (base main `cf9e6c46b20e87e694a22caac829f5172f53fb7a`). Discovery ran at `24359e14498edcdb77675689c36b226b7ea623df`.
- **Verdict: APPROVED.** toquorum#1004 may merge at exact head `25dd8df6fa160c863400de6da7036c7750dd2d3e`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `3f805e4a54cd433614a379d7b62dbe6f83e655d631a8753be8c9f46e5544d285` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1004":"25dd8df6fa160c863400de6da7036c7750dd2d3e"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"3f805e4a54cd433614a379d7b62dbe6f83e655d631a8753be8c9f46e5544d285","run_id":"arb-tq1004-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1004-r1`
- **Citation slate digest (SHA-256 of the fence body):** `36b401642d83fa6fbed99c44639ee930fe9de37e591495d8016747aaf0e4fe4f`
- **Ledger slate digest:** `3f805e4a54cd433614a379d7b62dbe6f83e655d631a8753be8c9f46e5544d285`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1004 merge at its exact head?
  - #1004 (refs toquorum#1003) adds the published `@verjson/editor` 1.0.0 (`^1.0.0` from GitHub Packages; lockfile resolved from `npm.pkg.github.com` with the registry's integrity; CI allowlist) and an opt-in, `React.lazy`-loaded "verJSON editor" view beside the Markdown source in the project repository Markdown editor.
  - The view opens the file one paragraph per line and saves the editor's text through the existing commit action, stale-base check and unsaved-changes diff. Save is blocked while the editor's draft holds formatting, because the editor's input rules consume typed Markdown syntax. D-188 records the options.
- **Decision owner:** Pouya (pyousefi). The owner's task, relayed by the team lead (2026-12-13): "incorporate verjson-editor in toquorum and deploy to nonprod.toquorum.com for testing". Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." Standing authority (portal, 2026-12-14): "standing authority for you to go on every blocker that needs my approval to proceed: go 1006".
- **Discovery** (`24359e1`):
  - claude-opus-5-5: CHANGES. F1 is a defect: Markdown typed in the view is turned into formatting by the editor's input rules, and its text then drops the syntax. F2-F7 are proposals.
  - claude-sonnet-5-5: CHANGES. F1 (input rules), F2 (CRLF) and F3 (pending suggestions) were defects pending evidence. F4-F8 are proposals.
  - deepseek-v4-pro: MERGE, with P1-P5.
- **Chair verification** against `@verjson/editor` 1.0.0's dist and with real-editor tests:
  - StarterKit runs with its default input rules, and the editor cannot turn them off. Typing `## H` produced a heading and the text "H". F1 is confirmed.
  - A CRLF file opens without a change and keeps the endings of untouched lines; typed lines end in LF.
  - A hard break is `\n` in the text; pending suggestions are `trackedChange` marks; plain-text paste collapses blank lines.
  - All 180 selectors in the editor stylesheet are `.vje`-scoped classes.
- **Chair dispositions** (head `25dd8df`):
  - `describeFormatting` reports formatting in the editor's content, and Save is blocked with a labelled alert, which names pending suggestions and asks for them to be accepted or rejected.
  - Revised UI copy; an in-view error boundary that keeps the draft; a 1,300-line cap (the editor's measured keystroke corpus) with `aria-disabled` and a description; Discard returns to source over the cap.
  - Real-editor tests for the shortcuts, plain typing with a hard break, CRLF and paste; component tests; D-188, NEXT, CHANGELOG and UPDATELOG updated.
  - New issues: verjson-editor#566 (a source-text mode with input and paste rules off) and toquorum#1012 (browser smoke test at the first deploy that serves the app).
- **Review before push** (toquorum CLAUDE.md): four independent claude-opus-5-5 code-reviewer passes on the fix delta found 5, 3 and 3 issues, all fixed; the fourth found no defects. The chair's mutations (detection removed, Save guard removed, Discard cap removed) each make tests fail.
- **Chair checks at the head** (trusted runner, Node 26.15.0), all passed with no blocking result from `prepare_review.py`:
  - non-incremental `tsc` and lint (0 errors, 27 warnings, as on main);
  - every `scripts/*.test.mjs`, the changelog contract test and the render checks;
  - the repository and security-overrides unit suites;
  - `npm audit --omit=dev`: 5 moderate, 0 high, 0 critical, the same as main;
  - the NEXT base-to-head check.
  - Also at the head: `test:results:check` (2626 tests) and `next build`.
- **Hosted CI at the head:** CI (run 49303175778), Integration & E2E (run 49303174795), changelog contract, generated artifacts and the AI review authorization arm all succeeded. The secretless install of `@verjson/editor` from GitHub Packages succeeded, so no package-access change was needed.
- **Delivery boundary:** merging deploys nothing. No deploy workflow runs on push to main, and production `deploy.yml` is gated by an unset `DEPLOY_ENABLED` (toquorum#1010). nonprod.toquorum.com is not provisioned (toquorum-infra ADR 0003 owner steps, toquorum#1009), so the nonprod part of the owner's task stays open.
- **Not verified:** the view in a real browser against a running app (no Postgres on the chair host, toquorum#1012), and any deployment.
- **arb-tq1004-r1, round 1:** unanimous ACCEPT on all 13 candidates.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 51c39dade6deb57ae88e82f666e2a82575147c2d3c4564bc2178d3adcf21ad24 (resolver-manifest-v1)
- binding_sha256: 583f6a6c3bf578b50f51d5a12d7e876f044559909d8519fa65d39bfbf87300a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T13:29:57.716398+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T13:30:02.789384+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T13:30:05.480894+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1004 MAY merge at exact head 25dd8df6fa160c863400de6da7036c7750dd2d3e. Every discovery finding (claude-opus F1-F7; claude-sonnet F1-F8; deepseek-v4-pro P1-P5), recorded at 24359e1, is resolved or dispositioned as C-1 and R-1..R-11 state, and the change 24359e1..25dd8df introduces no new defect
- **C-1:** Direction (all three confirmed): a published, versioned @verjson/editor 1.0.0 (^1.0.0, lockfile resolved from npm.pkg.github.com with the registry's integrity, peers @verjson/ai ^14 and React 19 met) rendered as a React.lazy client component inside the existing Markdown editor beats the options D-188 rejects (the Vite demo, a separate service, replacing the textarea, a git or tarball dependency); the view starts on Markdown source so SSR never renders the editor; the draft views sit outside the commit form and Save uses form={id}; the 52 added packages are MIT; npm audit --omit=dev is unchanged at 5 moderate; the CI allowlist adds @verjson/editor; hosted CI's secretless install of the package succeeded at 24359e1
- **R-1:** Typed Markdown consumed by input rules (claude-opus F1, claude-sonnet F1, both defects; confirmed by the chair: @verjson/editor 1.0.0 configures StarterKit with default input rules and DocumentEditorProps cannot turn them off): describeFormatting inspects the editor's onChange content and reports any node other than doc, paragraph, text and hardBreak, any mark, and paragraph alignment or direction; Save is disabled while the rich draft holds any and a role=alert message names it; the misleading 'write Markdown syntax instead' copy is replaced; real-editor tests type '## ', '- ', '> ' and '**b** ' through handleTextInput and assert the formatting is reported and the syntax gone; verjson-editor#566 asks for a source-text mode after which the guard can go
- **R-2:** Pending suggestions (claude-opus F3, claude-sonnet F3, deepseek-v4-pro P3): the editor's pending suggestions are trackedChange marks, so the guard blocks Save while any are pending, and the alert names them 'pending suggestions' and adds 'accept or reject the pending suggestions'; D-188 no longer says pending suggestions count as accepted text
- **R-3:** CRLF files (claude-sonnet F2, claude-opus F5, deepseek-v4-pro P2): a real-editor test opens 'a\r\nb\r\n' with no onChange and, after a one-character edit, reports 'xa\r\nb\r\n' with no formatting, so untouched lines keep CRLF; lines typed in the editor end in LF, recorded in D-188 as a known limit
- **R-4:** Paste (claude-opus F2): ProseMirror's plain-text paste splits on runs of newlines; a real-editor test pastes 'one\n\ntwo' and asserts 'one\ntwo'; the view and D-188 state that pasted text loses its blank lines; verjson-editor#566 includes paste in its source-text mode
- **R-5:** Load or render failure (claude-sonnet F5, deepseek-v4-pro P1): an EditorBoundary keyed by the remount counter wraps the lazy view, clears the formatting block on error, and shows a role=alert fallback that keeps the draft and points to Markdown source or a reload; a component test makes the stand-in throw and asserts the draft survives
- **R-6:** Large files (claude-sonnet F6, deepseek-v4-pro P4): the rich view is not offered above 1,300 lines (verjson-editor's measured 1,300-paragraph keystroke corpus; a final newline adds one empty paragraph); lineCount ignores the empty piece after a final newline; the toggle uses aria-disabled with aria-describedby to a hint beside it and aria-disabled styling; Discard returns to Markdown source when the saved file is over the cap; tests cover the over-limit, exactly-at-limit and Discard cases
- **R-7:** Stylesheet and real-browser behaviour (claude-opus F6, claude-sonnet F7, deepseek-v4-pro P5): the chair checked @verjson/editor 1.0.0's styles.css and all 180 selectors are .vje-scoped classes (no element, :root or universal selectors); a real-browser pass (light and dark, desktop and mobile, console and hydration, axe, the Save block) is not possible here without Postgres and is tracked in toquorum#1012 for the first deploy that serves the app
- **R-8:** Editor File menu (claude-opus F4, claude-sonnet F8): File, New document stays available; the editor confirms first, the result shows in the unsaved-changes diff and Discard draft recovers it; D-188 records this under 'Not tested here'
- **R-9:** Test strength (claude-opus F7, claude-sonnet F4): the vacuous loop in the opening test is replaced by expect(onTextChange).not.toHaveBeenCalled(); real-editor tests now edit the document (shortcuts, plain typing with a hard break reported as '\n', CRLF edit, paste); the chair's mutations (detection removed, Save guard removed, Discard cap removed) each make tests fail
- **R-10:** Review before push (toquorum CLAUDE.md code-reviewer rule): the feature had two independent claude-opus-5-5 passes before its first push (two defects fixed); the board-fix delta had four passes, which found a cap inconsistent with its cited corpus, a final-newline off-by-one, a boundary that never reset, raw type names in the alert, an inaccessible disabled toggle, missing aria-disabled styling, misleading 'clear the formatting' advice for suggestions, D-188 wording, and Discard reopening an over-cap file; each was fixed, and the fourth pass found no defects
- **R-11:** Delivery boundary (owner task: 'incorporate verjson-editor in toquorum and deploy to nonprod.toquorum.com for testing'): merging deploys nothing (no deploy workflow runs on push to main; production deploy.yml is gated by an unset DEPLOY_ENABLED, toquorum#1010), and nonprod.toquorum.com is not provisioned (toquorum-infra ADR 0003 owner steps); the nonprod part of the task stays open on those owner steps and toquorum#1009

## Ballots

- **Round 1** (revision 1, slate `3f805e4a54cd433614a379d7b62dbe6f83e655d631a8753be8c9f46e5544d285`): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `b12e06f3974f0a16f13e2019b145a536435fdfa976897771b1cf424f10286cff`, claude-sonnet `3b5ae311e1573253aee637143e3e5e70824aafff4a506672a7dfffd86606461e`, deepseek `566417177816ff65ec42ce0d412fc29d760da8a6ee9dcdc4340e5d298e5d188f`.
- **Retained dissent:** none.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,858,836 input and 79,847 output tokens, as reported by the providers;
- 991 s of accounted call time;
- 20 actionable findings;
- no `extend` entry; one of two reserved rounds was used.

The log does not include the six independent code-reviewer passes (two on the feature, four on the fix delta) or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot of the head with the published package's README, `package.json` and type entry points; DeepSeek received the same material inline. Both Claude seats flagged the input-rule risk from the type surface alone and marked it unverified, and the chair confirmed it from the package's dist and with real-editor tests, which is the evidence path the protocol expects for provider behaviour. The head changed before the ballot round, so discovery ran at one head and the ballots at the next, with the full discovery-to-head delta inline. The run concluded in one round.

## Files (`/home/aiciv/arb-runs/cto-editor/tq1004-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger.json`, `packet.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
