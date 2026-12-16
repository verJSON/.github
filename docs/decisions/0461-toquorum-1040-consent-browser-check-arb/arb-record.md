# ARB chair record — arb-tq1039-r3: toquorum consent browser check (toquorum#1040)

- **Run ID:** `arb-tq1039-r3`, chained from `arb-tq1039-r2` and `arb-tq1039-r1`.
- **Date:** 2026-12-16 (UTC)
- **Subject head:** toquorum#1040 at `ae093b414181de2038c14a8afbdb883843522c6c` (base main `eee4c16b5d014839dd6dbad9de639447386648cb`). Discovery ran at `1d4d98c6c9bfbede489080d3ddffd60ec5a2a72d`.
- **Verdict: APPROVED.** toquorum#1040 may merge at exact head `ae093b414181de2038c14a8afbdb883843522c6c`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `535e0c52f03eb1768298899a59d687bef17562c96cc225211d59f0d2644ba499` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN-r3.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1040":"ae093b414181de2038c14a8afbdb883843522c6c"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12"],"ledger_slate_sha256":"535e0c52f03eb1768298899a59d687bef17562c96cc225211d59f0d2644ba499","run_id":"arb-tq1039-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1039-r3`
- **Citation slate digest (SHA-256 of the fence body):** `b013fb390ce81fb1027d453736a1beb898c8fe4ede9ebef24cbeddede5716451`
- **Ledger slate digest:** `535e0c52f03eb1768298899a59d687bef17562c96cc225211d59f0d2644ba499`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1040 merge at its exact head? It closes toquorum#1039 with an on-demand browser check of the @verjson/consent 0.3.0 and Microsoft Clarity integration.
- **Direction:** owner request (Pouya, 2026-12-16), verbatim: "Set up a UI test for this that can be run independently of CI." Recorded on toquorum#1039. Decided under the standing authorities, quoted verbatim:
  - Pouya, portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Pouya, portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **Change** (no production code):
  - `e2e/consent` (own Playwright config, 7 tests) and `npm run test:consent -- --base-url <url>`.
  - Stub and live modes. An optional Cloudflare Access service token is sent only to `https://nonprod.toquorum.com`.
  - `consent-e2e.yml`, run on `workflow_dispatch` only, in the main-only `consent-e2e` environment.
  - A contract test in `project-contracts`, and the main suite's `testIgnore`.
  - D-202, a NEXT fragment and the docs fragments.
- **Code review before discovery:** nine independent claude-opus-5-5 passes. They found:
  - the token reaching any host, following redirects, or leaking through a fetch call log;
  - Clarity's final upload on stop not allowed for;
  - vacuous checks;
  - flags that got around the trace setting;
  - a narrow workflow-input check.
  
  All were fixed, and the ninth pass reported NO DEFECTS.
- **Discovery** at `1d4d98c`:
  - claude-opus-5-5: CHANGES (O1 to O8);
  - claude-sonnet-5-5: CHANGES (ARB-S1 to ARB-S8);
  - deepseek-v4-pro: MERGE with five proposals. Its first call used its whole output budget and returned no content; it is recorded as a failed call and was repeated.
- **Chair dispositions** at `0004a31`, checked against the clarity-js source (`metadata.ts`, `upload.ts`):
  - a positive control before each stop;
  - live windows of at least 31 s;
  - a stub that models clarity-js's handling of a consent denial (it erases the cookies, then restarts after 250 ms);
  - test 5's cookie assertion dropped, with verjson-consent#21 opened;
  - `_clsk` polled;
  - the grant checked to be in force on unrecorded pages;
  - Bing hosts observed;
  - literal project ids;
  - token scope, the environment and the `base_url` guard;
  - wording.
  
  A tenth code-review pass found one punctuation error, which was fixed.
- **Rebase:** main moved to `eee4c16` (#1035), which took D-201. The branch merged main, and this decision was renumbered D-202. The generated-artifacts check then required a NEXT fragment for package.json's change, so one was added.
- **arb-tq1039-r1** at `0004a31`:
  - claude-sonnet and deepseek: ACCEPT ×14.
  - claude-opus: REVISE M-1, R-5 and R-6, on the D-202 wording and on where the Access secrets may live.
  - The corrections were adopted as written at `ae093b4`. The head changed, so the run was chained.
- **arb-tq1039-r2** at `ae093b4`:
  - claude-sonnet and deepseek: ACCEPT ×14.
  - claude-opus: REVISE M-1, because the workflow's `secrets.NODE_AUTH_TOKEN` had not been evidenced.
  - At the round limit this was escalated and decided under the standing authority. The options were:
    1. record the evidence;
    2. switch to another secret;
    3. drop the workflow.
  - Option 1 was chosen: hosted run 49773065790 at this head installed the private @verjson packages with that secret, as ci.yml and e2e.yml do.
- **arb-tq1039-r3** at `ae093b4`: unanimous ACCEPT on all 14 candidates.
- **Chair checks at the head** (`prepare_review.py`, Node 26.15.0), with no blocking result:
  - every `scripts/*.test.mjs`;
  - the four doc render checks and the secret scan;
  - the full vitest suite, `tsc`, and eslint on the changed files;
  - the canonical changelog engine's `check-pr`.
- **Local verification:**
  - Stub mode: 7 passed against a production build of the merged head.
  - Mutants: a stub that ignores stop failed tests 5 and 7; `recordUrl` allowing every page failed tests 4 and 5; a withdrawal reload without the marker failed test 6.
  - Probes: a cross-origin redirect hop got no `CF-Access-*` header, and a failed fetch's call log is withheld.
- **Settings change:** the chair created the `consent-e2e` environment, whose deployment branch policy allows `main` only. It holds no secrets yet.
- **Not verified:**
  - a dispatch of `consent-e2e.yml`;
  - live mode against nonprod and real Clarity, because nonprod is not up;
  - whether any organisation-level `CF_ACCESS_*` secret exists (that list returns 403 to the chair's token).
  
  Merging deploys nothing. The live nonprod runs are recorded on #1031.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: a617d096e45d1038cf63a080e69138d7abac694d380c1f70ac393c8c37bee219 (resolver-manifest-v1)
- binding_sha256: 47558193937772d5c47b81e35346a0faab1a6f0abf88166898600e45be95ef15 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-16T08:54:48.468701+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-16T08:54:54.051540+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-16T08:54:55.986851+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1040 MAY merge at exact head ae093b414181de2038c14a8afbdb883843522c6c. It implements the owner's request of 2026-12-16, every discovery finding recorded at 1d4d98c (claude-opus O1 to O8; claude-sonnet ARB-S1 to ARB-S8; deepseek-v4-pro items 1 to 5) is resolved or dispositioned as C-1 and R-1 to R-12 state, and the change 1d4d98c..ae093b4 (a merge of main #1035, which took D-201 so this decision is D-202, plus the discovery fixes) introduces no new defect. arb-tq1039-r1 round 1 (at 0004a31) had claude-sonnet and deepseek-v4-pro ACCEPT all 14 and claude-opus REVISE on M-1, R-5 and R-6; those corrections are adopted as written in 0004a31..ae093b4, which also adds the NEXT fragment that the generated-artifacts check requires for package.json's change; it touches only D-202, the workflow header, e2e/consent/README.md and NEXT. arb-tq1039-r2 at this head had claude-sonnet and deepseek-v4-pro ACCEPT all 14 and claude-opus REVISE on M-1 (consent-e2e.yml's secrets.NODE_AUTH_TOKEN was not evidenced); escalated at the round limit and decided under the owner's standing authority: the evidence is recorded in R-12 (hosted run 49773065790 at this head installed the private @verjson packages with that secret, as ci.yml and e2e.yml do), with no code change
- **C-1:** Direction (owner request 2026-12-16, 'Set up a UI test for this that can be run independently of CI.'): the consent/Clarity check is an on-demand Playwright suite in e2e/consent with its own config, run by npm run test:consent -- --base-url <url> against any running deployment, ignored by the main e2e suite, run by no push or pull-request workflow and by no required check; consent-e2e.yml is workflow_dispatch only. Stub mode (default on localhost) serves the consent configuration and a stand-in Clarity runtime; live mode (default elsewhere) stubs nothing. D-202 records the options (pull-request CI with stubs, the main e2e suite, extraHTTPHeaders, an app-side project-id override, proving the stop only through the reloading withdrawal) and why each was rejected
- **R-1:** Silence after a stop could be vacuous in live mode (claude-opus O1): expectRecording only proved one collect, and clarity-js can go quiet by itself (growing upload gap, server END, lean mode). Resolved: expectStillSending requires a new collect request while the visitor interacts immediately before each stop in tests 5, 6 and 7, and fails as inconclusive otherwise
- **R-2:** Live _clsk race (claude-opus O2): clarity-js writes _clsk only after its first upload is answered. Resolved: expectClarityCookies polls for _clck and _clsk instead of reading once
- **R-3:** Test 5 asserted that a route-gate stop keeps Clarity's cookies (claude-opus O3), which only the stub satisfied: the package's deny() sends a consent denial and clarity-js consentv2 then calls clear(true), erasing _clck and _clsk, and schedules a cookieless restart after 250 ms (microsoft/clarity metadata.ts, chair-verified). Resolved: the assertion is removed with the reason in a comment; the stub now models the denial (erase cookies, stop, restart after 250 ms that only a later stop ends); the package README's contrary sentence is reported as verjson-consent#21
- **R-4:** Live silence windows could be too short (claude-opus O4): clarity-js uploads at most every 30 s while it has events (Setting.MaxUploadDelay), and the package repeats its stop for 10 s. Adopted: live windows default to 35 s and must be at least 31 s (LIVE_MIN_WINDOW_MS); stub windows at least 1 s; the grace is at most 5 s and is waited out before every window, so each observation lasts the full window; live tests may run up to 15 min
- **R-5:** Overclaims (claude-opus O5, claude-sonnet ARB-S2, deepseek item 4): the README and D-202 said tests 5 and 7 prove Clarity's stop command and that the check is the recorded nonprod check. Resolved: both now say the package's deny-and-stop sequence ends Microsoft's collection, without separating Clarity's stop from the consent denial sent with it, and that no live run is recorded yet. Round 1's claude-opus REVISE on R-5 is adopted as written: D-202 now says 'No live run is recorded yet; the first nonprod runs are recorded on #1031.' and 'is to be shown, in live mode, by'
- **R-6:** Access-token reach (claude-opus O6, claude-sonnet ARB-S5, deepseek item 5): repository secrets reach a dispatch from any branch, production is not behind Access, and base_url was unconstrained on the runner. Adopted: the token is added only for https://nonprod.toquorum.com (ACCESS_HOST); the job uses the consent-e2e environment, created with a main-only deployment branch policy, where the secrets are to live; the workflow refuses a base_url other than the three toquorum origins. Per-hop fetch with maxRedirects 0, withheld fetch errors and no traces stay
- **R-7:** Expected project id taken from the code under test (claude-opus O7, claude-sonnet ARB-S4). Adopted: EXPECTED_PROJECTS writes out zszrfp46pd for toquorum.com and www.toquorum.com and zszpzx6f8c for nonprod.toquorum.com; constants.ts is no longer imported, so a changed or swapped id fails requirement (b)
- **R-8:** Unobserved Microsoft hosts and cookies (claude-opus O8, claude-sonnet ARB-S3). Adopted: Clarity traffic is any request to *.clarity.ms or *.bing.com (stubbed in stub mode), and tests 1 and 2 assert no _clck/_clsk and no cookie on a Clarity or Bing domain before consent or after a refusal
- **R-9:** Requirement (c) could pass with no consent in force (claude-sonnet ARB-S1). Resolved: on every unrecorded address where consent runs, test 4 requires consent mounted and the banner hidden (the stored grant in force) before and after the silence window, and afterwards Clarity records again back on /
- **R-10:** Live tuning is an integration constraint (claude-sonnet ARB-S7, deepseek item 3): clarity-js upload retries and the timing of its final upload are known only from source, not from a live run. Disposition: the README tells the operator to run live three times before recording a result and to tune the grace or window only from what those runs show; retries stay 0. The first nonprod run, recorded on #1031, is the environment that settles it
- **R-11:** Smaller discovery items: deepseek item 1 (a queued stop before the stub's timer existed would throw) is resolved by the rewritten stub, whose state is declared before the queue drains; deepseek item 2 (a 15 s wait where consent never mounts) is resolved by a 3 s wait when the mount is not required; claude-sonnet ARB-S6 and ARB-S8 are alignment notes needing no change
- **R-12:** Verification at the head: ten independent claude-opus-5-5 code-review passes (nine before discovery with every finding fixed, the ninth NO DEFECTS; the tenth, on the discovery fixes, found one punctuation error in D-202, fixed); stub mode 7/7 against a production build of the merged head; mutants each failed their target test (a stub ignoring stop failed tests 5 and 7, recordUrl allowing every page failed tests 4 and 5, a withdrawal reload without the marker failed test 6); local probes showed a cross-origin redirect hop and a failed fetch never carry or print the token; prepare_review.py chair checks pass at the head (every scripts/*.test.mjs, the doc render checks, the secret scan, the full vitest suite, tsc, eslint); the canonical changelog engine's check-pr passes at the head after the NEXT fragment that package.json's change requires was added. The manual workflow's npm ci uses secrets.NODE_AUTH_TOKEN, as ci.yml and e2e.yml do; that secret resolves for this repository: hosted run 49773065790 (Integration & E2E, job integration) at this head ran npm ci --ignore-scripts with it and installed the private @verjson packages (arb-tq1039-r2 claude-opus REVISE on M-1, adopted). Not verified: a dispatch of consent-e2e.yml itself, live mode against nonprod and real Clarity (nonprod is not up). Merging deploys nothing

## Ballots

- **arb-tq1039-r1, round 1** (at `0004a31`): claude-sonnet ACCEPT ×14; deepseek ACCEPT ×14; claude-opus REVISE on M-1, R-5 and R-6 (D-202 still named constants.ts and *.clarity.ms only and did not say no live run is recorded; R-6's acceptance did not cover where the Access secrets may live). The corrections were adopted as written at `ae093b4`, together with the NEXT fragment that package.json's change requires.
- **arb-tq1039-r2** (at `ae093b4`): claude-sonnet ACCEPT ×14; deepseek ACCEPT ×14; claude-opus REVISE on M-1 (the workflow's `secrets.NODE_AUTH_TOKEN` was not evidenced). The round-limit escalation was decided under the standing authority: record the evidence (hosted run 49773065790 at this head installed the private @verjson packages with that secret) in M-1 and R-12, and chain one run at the same head.
- **This run, round 1** (revision 1, slate `535e0c52f03eb1768298899a59d687bef17562c96cc225211d59f0d2644ba499`): claude-opus ACCEPT ×14, claude-sonnet ACCEPT ×14, deepseek ACCEPT ×14.
  - Recorded response SHA-256: claude-opus `52405ce42f59fcd5a3833d611234c168f3b2c5946b45197dce3f2597a0407b0e`, claude-sonnet `b450de161c35b7356c29d8a8ac77dea99fc0efc874b58076b1d86e053ff2cee8`, deepseek `3015fa22c70c434cb111ee73900c8ad971c70930a977923ea08afb10ac9f7fa5`.
- **Retained dissent:** none. Every dissent was resolved by the correction it asked for.

## Process accounting

The decision's log covers all three runs:
- 12 substantive calls by counted members, 1 of them failed;
- 2,749,763 input and 288,259 output tokens, as reported by the providers;
- 3,599 s of accounted call time;
- 23 actionable findings;
- one failed DeepSeek discovery call (its output budget was used with no content) and its retry;
- two `extend` entries (for r2 and r3), each quoting the owner's standing authority verbatim.

The provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- Discovery's Claude seats each found a live-mode blind spot that nine code-review passes and the stub runs had missed: a silence after a stop that a Clarity gone quiet by itself would also produce, and cookie behaviour only the stub satisfied. Checking claims against the vendor's runtime source (clarity-js), not only the package README, settled them. This supports giving members the vendor source for any claim about its runtime.
- DeepSeek's first discovery call spent its whole output budget on reasoning and returned nothing. The ballots' budget note kept later calls within it.
- Each later dissent concerned evidence or wording in the decision record rather than code. Ask members to check every artefact the slate cites, workflow secrets included.

## Files (`/home/aiciv/arb-runs/consent-e2e/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`, `extend.json`
- Discovery: `PROMPT-claude.md`, `PROMPT-inline.md`, `snapshot/`, discovery envelopes and reports (`disc-*`)
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `ledger.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `BALLOT*.md`, clarity-js excerpts, ballots in `r1/`, `r2/` and `r3/`
- Results: `submit-r1.json`, `submit-r2.json`, `submit-r3.json`, `validate-r2.json`, `validate.json`, `RUN.sqlite`, `RUN-r2.sqlite`, `RUN-r3.sqlite`, `citation-digest.txt`
- This record.
