# ARB chair record — arb-tq1050-r1: toquorum adoption of @verjson/editor 1.1.0 source-text mode (toquorum#1051)

- **Run ID:** `arb-tq1050-r1` (one round of two reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** toquorum#1051 at `f15a178ff95ac53caa89ce1a82636566abfd08dd` (base main `0a6941715540f68f834b32300c3d146e0c3da34f`). Discovery ran at `2a7c103e817ee7bc259c3374023db42197cb3f65`.
- **Verdict: APPROVED.** toquorum#1051 may merge at exact head `f15a178ff95ac53caa89ce1a82636566abfd08dd`. All three verified members unanimously accepted every candidate on the slate in round 1.
- **Ledger slate digest:** `fbb23aa38b94d6ff1eda604b6b30b50b49e9cff72410a852a176133ca5d2475b` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1051":"f15a178ff95ac53caa89ce1a82636566abfd08dd"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"fbb23aa38b94d6ff1eda604b6b30b50b49e9cff72410a852a176133ca5d2475b","run_id":"arb-tq1050-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1050-r1`
- **Citation slate digest (SHA-256 of the fence body):** `a9803a1e1edaa87f6251c7345311d088b1a6bc0edfe1d5a6ea904fcfe33cc42b`
- **Ledger slate digest:** `fbb23aa38b94d6ff1eda604b6b30b50b49e9cff72410a852a176133ca5d2475b`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1051 merge at its exact head? #1051 closes #1050: `@verjson/editor` ^1.1.0 (released from verjson-editor#574/#576, ADR 0484/0485); the project Markdown editor view switched to the editor's opt-in source-text mode (typed and pasted Markdown stays literal, one paragraph per line, parsed heading blocks open as paragraphs, toolbars and Insert menu hidden, formatting shortcuts inert); the D-188 Save guard narrowed to two cases, pending suggestions and formatting that cannot come from typing (File › Import of the editor's JSON), plus a failed-editor rule and the 1,300-line cap in the open rich view; D-205 (supersedes D-188 in part); UPDATELOG, CHANGELOG and NEXT (minor) fragments; tests against the real package in jsdom; `e2e/consent/*` untouched.
- **Decision owner:** Pouya (pyousefi). The owner's clarification (2026-12-17, relayed by the team lead): keep the editor library properly incorporated into toquorum, bump it when released and make the integration exercise the fixed behaviour. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`2a7c103`):
  - claude-opus-5-5: MERGE. P1 (#1050's acceptance text said the guard is removed), P2 (import test not through File › Import), P3 (no keydown test), P4 (no concrete #1012 steps).
  - claude-sonnet-5-5: MERGE. F1 (the error boundary cleared the guard state), F2 (import test), F3 (switching to source accepts suggestions silently), F4 (D-205 casing), F5 (blank line).
  - deepseek-v4-pro: CHANGES. F-1 (the same error-boundary hole, defect, high), P-1 (line cap not re-enforced in the open rich view), P-2 (pasted CRLF normalised to LF vs "stays as written").
- **Chair dispositions** (`f15a178`: the implementing agent's 9740224 and one help-text fix by the chair):
  - **F-1 / F1:** the boundary sets `editorFailed`; Save is disabled while the rich view is in the failed fallback, whose text sends the user to Markdown source; switching or discarding resets it; a component test fails on 2a7c103.
  - **P-1:** over the cap in the open rich view a limit alert shows and Save is blocked until under the cap or in source view; tested.
  - **P2 / F2, P3:** a real-editor test drives the editor's file input with a structured JSON export holding an h2; a Ctrl+B keydown test with a non-sourceText control.
  - **F3, P-2, F4, F5:** alert and help wording (switching to source accepts suggestions; new lines, typed or pasted, end in LF while lines left in place keep the file's), D-205 records both and reads Accepted; blank line removed.
  - **P1, P4:** amended acceptance recorded on #1050 (issuecomment-7809391800); five nonprod smoke steps recorded on #1012 (issuecomment-7809392426).
- **Review before push:** implemented by an agent session in three commits (5e7c536 mode and guard removal; 2a7c103 the narrow guard at the chair's request; 9740224 the ARB findings); two independent claude-opus-5-5 code-review passes (pass 1 on the branch: no defects; pass 2 on the ARB-fix commit: one help-text contradiction, fixed by the chair in f15a178 with the reviewer's wording).
- **arb-tq1050-r1, round 1** (revision 1, at `f15a178`): unanimous ACCEPT on all 8 candidates (claude-opus, claude-sonnet, deepseek-v4-pro); validator APPROVED, full_slate, run_state_verified.
- **Chair checks at the head** (trusted runner, Node 26.15.0), with no blocking result from `prepare_review.py`: lint, typecheck, `next build`, `npm ls --all` (tq-static); `test:results:check` (tq-tests); changelog contract, `render-next.sh`, the four `render-*.sh --check`, `check-no-secrets.sh`, `git diff --check` (tq-contract); NEXT base-to-head (tq-next). The agent's runs at 9740224: repository folder 46/46; `test:results:check` 2,806 tests across 277 files; scripts tests 228/228; `next build` 38/38 pages.
- **Hosted CI at the head:** CI run 50079101852 (`ci / build-test` and its gates), Integration & E2E (50079100967), changelog contract (50079101159), generated artifacts (50079101781) and AI review authorization arm (50079097512) all succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:**
  - the rich view in a real browser against nonprod (the five steps on #1012, after the next nonprod deploy);
  - the e2e and consent browser suites (dispatch-only).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 4565b13a6f589dc453e0bacfc1154683fec576d626a077170aa7908ae11941ea (resolver-manifest-v1)
- binding_sha256: 8e9cebf1db0b0b9631a38592fbddbe73cdaa607d3b82e67c3b57858c7a3bee46 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@73b11e9b33e122f8c4dc796f0ce1a4127d4293ef:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T10:55:47.404600+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T10:55:51.559971+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T10:55:53.898392+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1051 MAY merge at exact head f15a178ff95ac53caa89ce1a82636566abfd08dd. Every discovery finding (claude-opus P1-P4; claude-sonnet F1-F5; deepseek-v4-pro F-1, P-1, P-2), recorded at 2a7c103, is resolved or dispositioned as C-1 and R-1..R-6 state, and the change 2a7c103..f15a178 (the editorFailed guard, the open-view line cap, the import-path and keydown tests, wording, D-205 updates) introduces no new defect
- **C-1:** Direction (all three seats): adopting @verjson/editor 1.1.0's opt-in sourceText mode is the right way to let toquorum users type and paste Markdown in the rich view (input/paste rules and autolink off, one paragraph per line, parsed heading blocks open as paragraphs, toolbars and Insert menu hidden, shortcuts inert), and the D-188 guard is narrowed rather than removed: Save is blocked in the rich view only while the content holds pending suggestions or formatting that cannot come from typing (File > Import of the editor's JSON), a default-deny check over a whitelist of source nodes; the lockfile moves only @verjson/editor 1.0.0 -> 1.1.0; RICH_VIEW_MAX_LINES (1,300), the lazy load, the form/draft-view separation and the could-not-load fallback stay; D-205 lists the three options with accurate rejection reasons and supersedes D-188 in part; the tests mount the real package in jsdom (only ./actions mocked) and 10 of the new tests fail with sourceText off
- **R-1:** Editor failure in the rich view (deepseek-v4-pro F-1, filed as a high defect; claude-sonnet F1): the error boundary used to clear the reported formatting, so after an editor crash the rich view stayed with Save enabled and a draft holding imported text with its syntax dropped, or suggestions counted as accepted, could be committed; at the head the boundary sets an editorFailed flag instead, Save is disabled while the rich view is in the failed fallback, the fallback text tells the user to switch to Markdown source (which shows exactly the text that will be committed) and switching or discarding resets the flag; a component test (imported formatting and suggestions, then a render error) fails on 2a7c103 and passes at the head
- **R-2:** Line cap in the open rich view (deepseek-v4-pro P-1): a paste can grow the draft past RICH_VIEW_MAX_LINES after the rich view opened; at the head a limit alert shows and Save is blocked until the draft is back under the cap or the user switches to Markdown source (always available; the editor button is then aria-disabled); the check measures the draft, which in the rich view is the editor-reported text that would be committed; covered by a test
- **R-3:** Test coverage (claude-opus P2, P3; claude-sonnet F2): a real-editor test drives the editor's own file input with a structured JSON export holding an h2 and asserts the imported-content alert and a disabled Save (the import path, replace() with its explicit onChange, not setContent); a Ctrl+B keydown test on a selection shows no strong, no alert and Save enabled, with a control without sourceText that does make the selection strong; the setContent test is kept
- **R-4:** Wording (claude-sonnet F3, deepseek-v4-pro P-2; second code-review pass): the suggestions alert says that switching to Markdown source accepts pending suggestions (insertions kept, deletions removed), which is existing behaviour; the help text says pasted line endings become LF and new lines, typed or pasted, end in LF while lines left in place keep the file's (the editor splits pastes on CR/LF and joins lines with LF; the CRLF test already recorded mixed endings); D-205 records both; D-205's status reads Accepted like D-188/D-204 (claude-sonnet F4)
- **R-5:** Process records (claude-opus P1, P4): #1050's acceptance text said the guard is removed; the chair recorded on #1050 that it is narrowed per D-205 (issuecomment-7809391800); the nonprod browser smoke steps for the rich view (type `## `, `- `, `**b**`; paste from a rich source; Ctrl+B; save and compare the blob byte for byte; open a parsed .md with headings) are recorded on #1012 (issuecomment-7809392426) as the post-deploy acceptance, since jsdom cannot cover the real clipboard
- **R-6:** Review before push (disclosure): implemented by an agent session in three commits (5e7c536 mode + guard removal; 2a7c103 narrow guard at the chair's request before any review; 9740224 the ARB findings); two independent claude-opus-5-5 code-review passes: pass 1 on the branch found no defects, pass 2 on the ARB-fix commit found one help-text contradiction (typed lines said to keep the file's endings) fixed by the chair in f15a178 with the reviewer's wording; every check (lint, typecheck, test:results:check 2,806 tests, scripts tests, render checks, changelog contract, no-secrets, next build) passed on the agent's runs and the chair's receipts at the head

## Ballots

- **Round 1** (revision 1, slate `fbb23aa38b94d6ff1eda604b6b30b50b49e9cff72410a852a176133ca5d2475b`, head `f15a178`): claude-opus ACCEPT ×8, claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8.
  - Recorded response SHA-256: claude-opus `ba4d9a1bb062f8f736b76c38a0623f5463416219010988cba9ae2ed096779202`, claude-sonnet `35b1265590ac2a23e31470f0cb416a35f0ad0d1e38545ab978c35b1678006fd7`, deepseek `305a838165d4d3b7cdfa73ba5d7e806e56dcd71aec1ff478a28bf69389a80347`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 2,586,577 input and 53,365 output tokens, as reported by the providers;
- 675 s of accounted call time;
- 12 actionable findings;
- no extension; one of the two reserved rounds was used.

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. Discovery found one real defect (the editor's error boundary cleared the Save guard's state), raised by two seats and fixed with a test that fails on the previous commit, plus proposals that were each answered with a change or a recorded disposition. The brief handed to the seats said the guard was "removed"; it had already been narrowed before the board at the chair's request, and claude-opus corrected the brief, which the chair carried into the charter. Every member echoed the revision and digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b1004/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes and reports (`disc-*`), the two code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
