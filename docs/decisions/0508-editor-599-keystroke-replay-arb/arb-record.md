# ARB chair record — arb-ed597-r1: verjson-editor keystroke replay diagnostics (verjson-editor#599)

- **Run ID:** `arb-ed597-r1` (1 round of 2 reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#599 at `fb2023d9952a575b680a4b00c0e3be9fc4335e1c` (base main `d27fa3eaca37d45484cbc75259d1101ea3e8e2f8`). Discovery ran at `622f1a8f79b073544d057a9fcfb17bf513905bd5`.
- **Verdict: APPROVED.** verjson-editor#599 may merge at exact head `fb2023d9952a575b680a4b00c0e3be9fc4335e1c`. All three verified members unanimously accepted every candidate on the slate in round 1.
- **Ledger slate digest:** `b55d4c909aa0c9e47398b7aed926eb2aafdf8d1f930d131843c4d513e476db8f` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#599":"fb2023d9952a575b680a4b00c0e3be9fc4335e1c"},"items":["M-1","C-1","R-1","R-2","R-3"],"ledger_slate_sha256":"b55d4c909aa0c9e47398b7aed926eb2aafdf8d1f930d131843c4d513e476db8f","run_id":"arb-ed597-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed597-r1`
- **Citation slate digest (SHA-256 of the fence body):** `751f9b63dc9ee4528238329f04a69cfb510836d5eead9793a3ae4dd1a9816e50`
- **Ledger slate digest:** `b55d4c909aa0c9e47398b7aed926eb2aafdf8d1f930d131843c4d513e476db8f`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#599 merge at its exact head? #599 closes #597, piece 3 of the closed #460: after the keystroke-p95 gate's prose corpus fails its 16 ms budget, the spec replays the 600 prose keys once on a fresh page under a Chromium trace and CPU profile, bounded at 120 s, logs a one-line JSON summary (phase p95s, layout attribution, the 10 slowest keys) and attaches both files, then runs the unchanged expect. Test-only; ADR 0059's budget, corpora and no-retry rule are unchanged.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Review before push:** implemented by an agent session; two independent claude-opus-5-5 passes (pass 1: timeout on a slow runner, a quiet renderer, wording; pass 2: debug-run timeout, bounded page blanking), all fixed.
- **Discovery** (`622f1a8`): claude-opus MERGE (P1–P4), claude-sonnet CHANGES (F1, F2; F3, F4), deepseek-v4-pro CHANGES (1; 2, 3). All three found that on hosted CI the attachments never reach disk; that needs a verJSON/.github workflow change and is filed as #600, held as a proposal; the docs now say so and the logged summary is made self-sufficient. The rest was fixed in agent commits at the head (a 120 s replay bound, a warning on failed blanking, wording, five guard tests).
- **arb-ed597-r1, round 1** (revision 1, at `fb2023d`): unanimous ACCEPT on all 5 candidates; validator APPROVED, full_slate, run_state_verified.
- **Checks:** the implementer: `tsc` (root and browser), lint, the unit test (8), changelog contract; injected-delay runs show the gate failing at the p95 expect, the replay summary with 600 keys and both attachments; without the delay the gate passes and no replay runs. Chair light receipts via `prepare_review.py`, no blocking result.
- **Hosted CI at the head:** CI run 50222553706 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50222553190), generated artifacts (50222553686) and AI review authorization arm (50222550627) succeeded at the first attempt; mergeStateStatus CLEAN at finalization.
- **Not verified:** the 120 s timeout path (reviewed, not exercised); hosted persistence (#600); gate flakiness under runner load (#601).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3a4a6df9a53f4f50b5bd8f738126cc20af695a589989602d877989a6edb63506 (resolver-manifest-v1)
- binding_sha256: f6ffea7ac9623501d377d8a63cb9ce97d21b1d55f35d3e79c3fd1720f9015aa4 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@08bd9c73ff653eff666e26a214475003d5213af9:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T03:57:07.795732+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T03:57:11.924002+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T03:57:14.194116+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#599 MAY merge at exact head fb2023d9952a575b680a4b00c0e3be9fc4335e1c. Every discovery finding (claude-opus P1-P4; claude-sonnet F1-F4; deepseek-v4-pro 1-3), recorded at 622f1a8, is resolved or dispositioned as C-1 and R-1..R-3 state, and the change 622f1a8..fb2023d introduces no new defect
- **C-1:** Direction (all three seats): a diagnostic replay that runs only after a failing prose gate, on a fresh page, after p95 is computed and the report attached, and before the unchanged expect, adds no samples, cannot change the verdict and is no retry, so ADR 0059 (budget, corpora, no retries, the gate alone in its level) holds; it makes a red keystroke-p95 run on main diagnosable from its log; impact patch for a test-only change
- **R-1:** Hosted persistence (all three seats), dispositioned: on hosted CI the trace and profile cannot reach disk because test:keystrokes:ci uses --reporter=line and the reusable verJSON/.github node-ci.yml (pinned d112b30f) uploads no artifacts; changing either is an org workflow and package-script change on a different approval path (and ADR 0059 item 5 forbids a pre-merge dispatch for script changes), filed as verjson-editor#600; CORPUS.md and the NEXT note say plainly that on hosted CI only the logged line survives, and that line is one compact JSON summary with the phase p95s, layout attribution and the 10 slowest keys with their phase timings
- **R-2:** Robustness and wording (claude-opus P2/P3, claude-sonnet F2/F3, deepseek-v4-pro 2/3), adopted: the whole replay races a 120 s budget and on timeout logs and falls through to the unchanged p95 expect, with its rejection handled; a failed about:blank logs a warning; keystroke-trace.ts says a p95 summary and the 10 slowest keys; CORPUS.md says the timings come from the trace and the CPU profile only contributes the sampled and caret-sync layout counts; the NEXT note is reflowed
- **R-3:** Summariser guard tests (claude-opus P4, claude-sonnet F4), adopted: keydowns on two threads or processes, keydowns outside the profile window and a profile without timeDeltas are rejected; a layout crossing the dispatch end is clipped; out-of-order keydowns are paired in time order; each test fails when its guard alone is removed

## Ballots

- **Round 1** (revision 1, slate `b55d4c909aa0c9e47398b7aed926eb2aafdf8d1f930d131843c4d513e476db8f`, head `fb2023d`): claude-opus ACCEPT ×5, claude-sonnet ACCEPT ×5, deepseek ACCEPT ×5.
  - Recorded response SHA-256: claude-opus `6cbd69c5f9dba4ac7cd09167901bf6477d5f88acba89f8191f7f59a804e93503`, claude-sonnet `5cbea710d5ae064adb81b16946458b572f6332210ea4a86c496745781799c98c`, deepseek `e96a29652f8b594be88966b0b4251f4e32e86ae0d4e2fe8b01660636c88243a2`.
- No retained dissent.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,409,348 input and 69,750 output tokens, as reported by the providers;
- 820 s of accounted call time;
- 11 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. Seats ran one after another; the Claude seats read a read-only snapshot and DeepSeek the same material inline. All three seats found the same real gap (hosted CI keeps no attachments); the fix belongs to an org workflow and a different approval path, so the chair recorded it as a disposition with a follow-up instead of widening this PR. Two rounds were reserved.

## Files (`/home/aiciv/arb-runs/cto-editor/b597/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
