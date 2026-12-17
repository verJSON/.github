# ARB chair record — arb-ed536-r1: verjson-editor CI restore and keystroke gate placement (verjson-editor#536)

- **Run ID:** `arb-ed536-r1` (two rounds, no extension).
- **Date:** 2026-12-13 (UTC)
- **Subject head:** verjson-editor#536 at `fb3ba95dec4624d9d786ccdbe06ad1cf710a3d0b` (base main `3902db8237e6235903a6d10a0812b1a348f410e0`). Discovery ran at `8a082b0087636ef04ee240c42688fb52e91c3f35`.
- **Verdict: APPROVED.** verjson-editor#536 may merge at exact head `fb3ba95dec4624d9d786ccdbe06ad1cf710a3d0b`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `af310ac78e01cb7c068ab51cc41e91d74bdf04730fc12666b06684eda58133e0` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#536":"fb3ba95dec4624d9d786ccdbe06ad1cf710a3d0b"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10"],"ledger_slate_sha256":"af310ac78e01cb7c068ab51cc41e91d74bdf04730fc12666b06684eda58133e0","run_id":"arb-ed536-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed536-r1`
- **Citation slate digest (SHA-256 of the fence body):** `f0f97570c9c712d04247bd35a6047953820801f9a54b94aca0b64dfe061938a6`
- **Ledger slate digest:** `af310ac78e01cb7c068ab51cc41e91d74bdf04730fc12666b06684eda58133e0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#536 merge at its exact head? #536 fixes #535 and #538 and supersedes #532. It makes three decisions:
  - **Callers:** it regenerates the Node CI and changelog caller set at the released contract v5.0.0 (`d112b30f`). There is one documented hand edit, the `test-levels` untrusted-lane `runs-on`, which verjson-cli also carries at `0365f9c`; .github#2412 asks the generator to emit it.
  - **Dependency floor:** package retention deleted `@verjson/ai` 11.x, so the lockfiles move to ai 14.0.0 and the editor-family harness to `@verjson/document-contracts` 0.4.1. The Node floor rises to 26.13.1 in engines (root, every workspace, both harnesses), the floor lane, the release caller and the README. Manifest `@verjson` ranges stay floating before production (#378).
  - **ADR 0059:** the keystroke-to-paint p95 gate (16 ms) runs alone in its own generated `keystroke-p95` level on push to `main` and on dispatch (`secretless-trusted-ref`). Pull requests run the functional browser project. A hot-path change is measured before merge by a local benchmark or a maintainer dispatch bound to the reviewed head SHA.
- **Decision owner:** Pouya (pyousefi). The team lead relayed the owner's task "fix and finish outstanding PRs and issues in verjson-editor" (2026-12-13). The decisions were made under the standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`8a082b0`):
  - claude-opus-5-5: MERGE, with proposals P1-P7.
  - claude-sonnet-5-5: MERGE. F1 is a defect: the push/dispatch level had never executed. F2-F9 are proposals.
  - deepseek-v4-pro: MERGE, with proposals REQ-536-1..6.
- **Chair verification of the keystroke decision** (hosted ubuntu-24.04, single runs):
  - **Dispatch** of a throwaway branch (`8a082b0` plus one empty commit; the branch was deleted afterwards), run 49170809491: the level executed in `secretless-trusted-ref` mode with the gate alone and passed. prose p95 was 13.1 ms and page-references 13.2 ms. This resolves F1.
  - **Isolated pull-request level:** the chair tried a stronger control, the gate alone in its own `pull_request` level, at `f0f0509`. Run 49171881957 measured 21.5 ms and 16.9 ms. Earlier, the gate after the functional suite in the pull-request sandbox measured 21.4 ms and 17.1 ms (run 49158354452). The chair reverted that change.
  - **Result:** isolation did not help in the pull-request sandbox, and the trusted mode did. ADR 0059 was rewritten on this evidence, with seven options:
    - the budget, corpora and measurement are unchanged, and no retries are added;
    - a red run on `main` is a regression of that push;
    - the hot-path dispatch is bound to the reviewed SHA, never runs fork code, and never covers a diff that touches workflows, `ci-levels.json` or `package.json` scripts;
    - the decision reverses only after an explicit pull-request-mode campaign under option 6.
  - At the head, `ci.yml` and `ci-levels.json` are byte-identical to `8a082b0`.
- **Other dispositions:**
  - `check-browser-ci.mjs` asserts the exact job condition, push branches, the dispatch trigger, trusted-ref mode and the absence of `needs`. Mutation tests confirm it fails when it should.
  - CONTRIBUTING states the hot-path rule.
  - The NVDA harness floor moves to 26.13.1.
  - The fragments are corrected.
  - Follow-ups: #541 (`@types/node`), #542 (stale `@verjson/ai` version text in docs, which predates this PR) and .github#2412. #540 has the new evidence.
- **Review before push:** five independent claude-opus-5-5 code-reviewer passes ran on the fix deltas. Their accepted findings are fixed, including the mode confounder that the `f0f0509` run then confirmed. The last pass found one wording defect, which was fixed.
- **arb-ed536-r1, round 1** (revision 1):
  - claude-sonnet and deepseek: ACCEPT ×12.
  - claude-opus: ACCEPT ×11 and REVISE R-8. The R-8 title overstated the #540 fragment's run citations. The chair adopted the correction verbatim in revision 2.
- **Round 2** (revision 2): unanimous ACCEPT on all 12 candidates.
- **Chair checks at the head** (trusted runner, Node 26.13.1), with no blocking result from `prepare_review.py`:
  - `npm run build`, `npm test`, `npm run lint`, the changelog contract test, `gen-adr-index.test.sh`, `render-next.sh` and `git diff --check`;
  - the NEXT base-to-head check.
- **Hosted CI at the head** (run 49173403132 and siblings): every required check succeeded, plus `test-levels`, Actionlint and generated artifacts. `mergeStateStatus` is CLEAN.
- **Not verified:**
  - the first push-to-`main` `keystroke-p95` run, a delivery check to record on #540;
  - that the pull-request sandbox causes the overhead, which rests on single-run evidence.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 611153713715cb3e6778ccd768679e777905f32103977ab415987ae4b77b83a0 (resolver-manifest-v1)
- binding_sha256: 7ce0ab4553cf9a5398de5835df573d16898037f1dcc75205241e115adfa1657c (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@9ec66fbd5448478a69889940cd7d878b9e120d43:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T22:01:14.466480+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T22:01:18.285284+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T22:01:20.714014+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#536 MAY merge at exact head fb3ba95dec4624d9d786ccdbe06ad1cf710a3d0b. Every discovery finding (claude-opus P1-P7; claude-sonnet F1-F9; deepseek-v4-pro REQ-536-1..6), recorded at 8a082b0, and every code-reviewer finding is resolved or dispositioned as C-1 and R-1..R-10 state, and the change 8a082b0..fb3ba95 introduces no new defect
- **C-1:** Direction (all three MERGE): both lockfiles resolve only retained @verjson releases (ai 14.0.0, document-contracts 0.4.1); one Node floor of 26.13.1 across engines (root, every workspace, the editor-family and NVDA harnesses), the floor CI lane, the release caller and the README, which ai 14 requires (verjson-ai ADR 0175) and consumers already need (toquorum#1000); ai 13 with a 24.22.2 floor is rejected as the oldest retained line; manifest @verjson ranges stay floating before production (#378, enforced by packages/import-pdf/test/package.test.ts); every generated caller is byte-identical to the v5.0.0 (d112b30f) generator output except the one documented test-levels runs-on edit, which verjson-cli carries at 0365f9c and .github#2412 asks the generator to emit; the #538 fragment is impact major
- **R-1:** Keystroke gate placement rests on measured evidence (claude-opus P1/P2, claude-sonnet F1 defect and F2, deepseek-v4-pro REQ-536-1): the chair dispatched the push/dispatch level on a throwaway branch (run 49170809491, secretless-trusted-ref, gate alone) and it executed and passed at 13.1/13.2 ms, so the level runs and a red run on main is attributable to that push; an isolated pull_request level was tried at f0f0509 (run 49171881957, secretless-pr) and still measured 21.5/16.9 ms, so the pull-request sandbox, not job sharing, appears to cost the budget (single runs, stated as strong evidence, not proof); ADR 0059 is rewritten on this evidence with seven options, the budget, corpora and measurement unchanged and no retries; the first push-to-main keystroke-p95 run after merge is recorded on #540 as a delivery check
- **R-2:** Reversal trigger (claude-opus P4, claude-sonnet F3, deepseek-v4-pro REQ-536-2): ADR 0059 item 7 reverses only when option 6 lands and five consecutive pull-request-mode runs pass, produced by an explicit campaign (such as #460's) of temporary secretless-pr levels on a dedicated branch; a single green run is not enough; the PR that moves the gate back supersedes the ADR
- **R-3:** Hot-path measurement before merge (claude-opus P3, claude-sonnet F2 mitigation): ADR 0059 item 5 and CONTRIBUTING.md require a change touching packages/input, layout, render-canvas or the editor under src/ to state both corpus p95 values, from a local benchmark or a maintainer CI dispatch bound to the reviewed head SHA, never for fork code and never for a diff touching .github/workflows/**, ci-levels.json or package.json scripts, because a dispatch runs the branch's code with the trusted package credential
- **R-4:** Wiring assertions (claude-sonnet F1, independent code-reviewer passes): scripts/check-browser-ci.mjs (run inside npm test) asserts the keystroke level's events, no needs in ci-levels.json or ci.yml, the exact job condition, the trusted-ref mode, the cached browser, push branches equal to [main], the workflow_dispatch trigger and that test:browser:ci runs only the functional project; chair mutation tests confirm it fails when pull_request is added to the condition or a branch is added to push
- **R-5:** Leftover Node 24 floors (claude-opus P5, claude-sonnet F6): scripts/nvda package.json, its lockfile root and README move to 26.13.1 to match the editor; @types/node ^24 is follow-up verjson-editor#541; historical CHANGELOG and older ADRs keep their 24.19 text; pre-existing @verjson/ai version drift in docs (packages/import-pdf/README.md 'AI 7', scripts/editor-family/README.md 'AI 10.0.0', docs/editor-family-surfaces.md 'AI 7.1.0'), which predates this PR, is follow-up verjson-editor#542
- **R-6:** Checks and merge path (claude-sonnet F4, deepseek-v4-pro REQ-536-3): ADR 0059 states test-levels and keystroke-p95 are not required checks (required: ci / build-test, ci / eligibility, changelog-contract, changelog / validate), there is no merge queue, and main takes changes only through pull requests, each of which has passed ci / build-test; the pull-request levels therefore need no push trigger
- **R-7:** ADR status and numbering (claude-sonnet F9, deepseek-v4-pro REQ-536-6, claude-opus P6): ADR 0059 says Proposed in #536 and takes effect when arb-ed536-r1 approves; the 0054, 0057 and 0058 gaps are numbers used by open PRs #460 (0054, 0058) and #502 (0057); the generated render-next.sh comment's 'ADR 0059' is the organization's ADR and changes only upstream
- **R-8:** Fragments (claude-opus P6, claude-sonnet F8): the #535 fragment now says the functional browser suite; the #540 fragment cites the trusted-mode run 49170809491 with its head (8a082b0 plus an empty commit), gives the pull-request-sandbox figures without run IDs (they are cited with heads in ADR 0059's evidence table) and hedges the sandbox claim; the #535 fragment keeps its 2026-11-23 date as its identity; impact major for #538 and patch for #535/#540 are kept
- **R-9:** Consumers (deepseek-v4-pro REQ-536-5): the impact-major #538 fragment tells consumers about the 26.13.1 floor; the floating-range test and prepublishOnly guard still block a release with floating @verjson ranges; the known consumer toquorum already runs Node 26.13.1 with @verjson/ai ^14 (toquorum#1000)
- **R-10:** Review before push and process disclosure: five independent claude-opus-5-5 code-reviewer passes ran on the fix deltas before each push; accepted findings (ADR status and triage wording, NVDA fragment reasoning, an evidence-mode confounder that the f0f0509 run then confirmed, dispatch SHA binding and exclusions, CONTRIBUTING rule, reversal mechanism, assertion strength, citation SHA) were fixed and the last pass found one wording defect, fixed; the throwaway probe branch was deleted after the dispatch; generator follow-up .github#2412 and #541 were filed

## Ballots

- **Round 1** (revision 1, slate `1a215ca6a622ba5fda20f4651189b0d7fdb5948caa7a34613302a48d92508313`, head `fb3ba95`):
  - claude-sonnet and deepseek: ACCEPT ×12.
  - claude-opus: ACCEPT ×11 and REVISE R-8. The chair adopted the correction verbatim in revision 2 (disposition recorded in RUN.sqlite).
  - Recorded response SHA-256: claude-opus `54a7d3e07ac3655ee13351dbce7b6b084304117046db8976a66c64d4bcfb969e`, claude-sonnet `d2441b2818c2b1775799a3b21a122690c8e30ed1ed855640784a725511ff9360`, deepseek `66488ddcdf3bfa4edb5f4b14a4e381a41202441d183daae1576340c4cde2c414`.
- **Round 2** (revision 2, slate `af310ac78e01cb7c068ab51cc41e91d74bdf04730fc12666b06684eda58133e0`): claude-opus ACCEPT ×12, claude-sonnet ACCEPT ×12, deepseek ACCEPT ×12.
  - Recorded response SHA-256: claude-opus `0ba86b1b152f63b8589f505a5a26709b899884ddeeaacdb199c5c56e2f6ccc51`, claude-sonnet `beef23b75dd0dcb08b9555cf4862672e25fdfa977a813923a5fc523f5c21a3c9`, deepseek `6b8d5bf57cf899e10b7226f78aec0d920079924495548fc0321cf9a4c255debe`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 1,871,571 input and 84,003 output tokens, as reported by the providers;
- 761 s of accounted call time;
- 23 actionable findings;
- no extension; both reserved rounds were used.

The five independent code-reviewer passes, the provider probes and the chair's three hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. All three discovery reports independently raised the same core issue: a gate that has never run, or is always red, gives no regression signal. That made the chair verify it with a hosted dispatch, which changed the evidence base of ADR 0059. The round-2 prompt templated the revision, and every member echoed revision 2.

## Files (`/home/aiciv/arb-runs/cto-editor/b536/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
