# ARB chair record — arb-tq1042-r2: toquorum consent check Access redirects (toquorum#1043)

- **Run ID:** `arb-tq1042-r2`, chained from `arb-tq1042-r1`.
- **Date:** 2026-12-17 (UTC)
- **Subject head:** toquorum#1043 at `65595e3538b84490606ed83557ed7cc7a5f1cfff` (base main `a1b5d26b0afa092f90d0d8bb191d1b3fc2a297b9`). Discovery ran at `0a43c46790e474721dbf9799aa82ef535f30f6d5`.
- **Verdict: APPROVED.** toquorum#1043 may merge at exact head `65595e3538b84490606ed83557ed7cc7a5f1cfff`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `a8ef4f0241c250787a2682d4c43f472e81e112556ab69d4090452d4c6d971907` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN-r2.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1043":"65595e3538b84490606ed83557ed7cc7a5f1cfff"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7"],"ledger_slate_sha256":"a8ef4f0241c250787a2682d4c43f472e81e112556ab69d4090452d4c6d971907","run_id":"arb-tq1042-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1042-r2`
- **Citation slate digest (SHA-256 of the fence body):** `c8cb8833bed47fe09ff4b9becc182c6d9851a02cb7345dad1ca05e11507f393e`
- **Ledger slate digest:** `a8ef4f0241c250787a2682d4c43f472e81e112556ab69d4090452d4c6d971907`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1043 merge at its exact head? It closes toquorum#1042: the consent browser check (toquorum#1040, D-202) failed live against nonprod because its Cloudflare Access route lost the service token on a same-origin redirect.
- **Direction:** the fix follows the proposal recorded on toquorum#1031 (issuecomment-7785922408) and was decided under the standing authorities, quoted verbatim:
  - Pouya, portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Pouya, portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **Change** (the check only; no production code):
  - `e2e/consent/support.ts`: `accessRouteHandler(context, origin, token)` fetches every hop alone through the context's request client with the token and `maxRedirects: 0`; a same-origin redirect of a navigation becomes a marked 200 document that `location.replace()`s to the Location, so the page ends on the chain's last address; a same-origin redirect of any other request is followed in the handler; a cross-origin redirect is handed to the browser unchanged; more than 10 hops fail the request; `settleRedirects(page)`.
  - `e2e/consent/clarity-consent.spec.ts`: `settleRedirects` in `settle()` and before test 4 reads the landed URL. No assertion changes.
  - `e2e/consent/access-token.spec.ts`: 5 hermetic tests against two local servers.
  - `scripts/test-consent.mjs`: `DEBUG` values that enable Playwright's request log are refused with a token; contract test.
  - README, D-204 (amends D-202), changelog, updatelog and NEXT fragments.
- **Discovery** at `0a43c46`:
  - claude-opus-5-5: MERGE, six findings (O1 to O6);
  - claude-sonnet-5-5: CHANGES (ARB-S1 to ARB-S6);
  - deepseek-v4-pro: CHANGES (items 1 to 4).
- **Chair dispositions** at `058c2d0`, each checked by running the hermetic test and a mutant:
  - every hop fetched explicitly through `context.request.fetch`, after the hermetic assertion showed `route.fetch` re-sending the first request's body on a 303's GET as well as its body headers (mutant B fails);
  - the chain key without its fragment, with an alternating fragment loop (mutant C ran to 13,599 requests; the fix stops at 11);
  - a null-safe `settleRedirects` predicate, kept as defence (mutant D not killed in 20 runs with a 300 ms delayed final document);
  - cookies on every hop asserted for a navigation and for a fetch;
  - the trampoline's differences from a browser (referrer, document requests, GET-only navigation, `response.url`) documented and asserted;
  - README wording on test order and "12 of 12"; the `DEBUG` refusal.
- **arb-tq1042-r1, round 1** at `058c2d0`:
  - deepseek-v4-pro: ACCEPT ×9.
  - claude-opus-5-5: REVISE M-1 and R-6: `DEBUG=*` and wildcards such as `p*` enable `pw:api` and were not refused; the ballot material carried the discovery snapshot's files rather than the head's.
  - claude-sonnet-5-5: REVISE M-1, R-4 and R-6: the Access cookie claim was stated as fact rather than as observed on nonprod; `DEBUG` was split on commas only, so `express pw:api` passed.
  - Every correction was adopted as written: `debugWouldPrintHeaders` reads `DEBUG` as the `debug` package does (comma or whitespace separated entries, `*` wildcards, `-` exclusions), with contract cases for each (`7b65248`); the handler comment, README and D-204 state the cookie point as observed on nonprod with Cloudflare's documentation cited (`65595e3`); the run-2 ballot carries the head's files. The head changed, so the run was chained.
- **arb-tq1042-r2** at `65595e3`: see Ballots.
- **Chair checks at the head** (`prepare_review.py`, Node 26.15.0), with no blocking result: every `scripts/*.test.mjs`, the four doc render checks, the secret scan, the full vitest suite, `tsc`, eslint on the changed files.
- **Local verification:** hermetic 5/5 and the navigation case 20/20; mutants A (the old behaviour) fails 3 of 5 and lands on `/cdn-cgi/access/login/…`, B and C fail their target, D not killed; stub mode against a production build: 12 passed at `058c2d0`, `7b65248` and `65595e3`.
- **Live** (recorded on #1031, not attested by this board): run 1 at `0a43c46` and run 2 at `058c2d0`, 12 passed each (10.3 min) against `https://nonprod.toquorum.com`, the `nonprod-smoke` token read from Infisical into the process environment only, no token text in any log. The three runs at the merge head follow on #1031.
- **Not verified by this board:** hosted CI at the head, which the merge gate reads; the workflow dispatch after the merge. Merging deploys nothing.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: a4026e9e3ef15bf1e6b3206ac2958f77e962de0e0eca016832ad3b68b8342411 (resolver-manifest-v1)
- binding_sha256: d6cc55448a69828b05236fbc9a7ef1ed349cf6e1fb85fcbad65e99893589f940 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T09:56:56.275358+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T09:57:02.204638+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T09:58:21.676904+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek. The DeepSeek seat's discovery report ended with a wrong self-reported model id ("claude-sonnet-5-5"); identity is taken from the API response's `model` field (`deepseek-v4-pro`, fingerprint `d400d062347a13495558bb956f2a0a0c`), never from the text.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1043 MAY merge at exact head 65595e3538b84490606ed83557ed7cc7a5f1cfff. It closes toquorum#1042 as C-1 states, every discovery finding recorded at 0a43c46 (claude-opus O1 to O6; claude-sonnet ARB-S1 to ARB-S6; deepseek-v4-pro items 1 to 4) is resolved or dispositioned as R-1 to R-7 state, the change 0a43c46..65595e3 (the discovery fixes, their hermetic assertions, the DEBUG refusal with the debug package's wildcard, whitespace and exclusion semantics, and the documentation) introduces no new defect, and no assertion of the seven consent tests is weakened. arb-tq1042-r1 round 1 (at 058c2d0) had deepseek-v4-pro ACCEPT all 9, claude-opus REVISE on M-1 and R-6 (DEBUG=* and wildcard patterns were not refused; the ballot material showed the discovery snapshot's files) and claude-sonnet REVISE on M-1, R-4 and R-6 (the cookie claim stated as fact; DEBUG split on commas only); every correction is adopted as written in 058c2d0..65595e3 (scripts/test-consent.mjs, its contract test, the handler comment, README and D-204 only) and in this ballot's material, which carries the head's files. arb-tq1042-r2 round 1 (revision 1, at this head) had claude-sonnet and deepseek-v4-pro ACCEPT all 9 and claude-opus REVISE on M-1 and R-7 (R-7 attested the stub run at the head while it was still in progress, and omitted live run 2); revision 2 states both as they stand in R-7, with no code change
- **C-1:** Direction: a change to the check only, following the proposal recorded on toquorum#1031 (issuecomment-7785922408) and decided under the owner's standing authorities. With a service token set, every request for https://nonprod.toquorum.com is fetched by the check alone, with the token and maxRedirects 0, through the context's request client with an explicit method, headers and body; a same-origin 3xx of a navigation becomes a 200 document marked data-consent-e2e-redirect that location.replace()s to the Location, so the next hop is intercepted again and the page ends on the chain's last address, which test 4 reads after settleRedirects; a same-origin 3xx of any other request is followed inside the handler; a cross-origin 3xx is handed to the browser unchanged; more than ACCESS_MAX_REDIRECTS (10) hops abort the request. No assertion of the seven consent tests changes (the diff only adds settleRedirects calls). D-204 (amends D-202) records the options: route.continue({ headers }) restricted to same-origin (Chromium keeps overridden headers across every redirect it follows), returning the final document under the first address (test 4 would decide on the wrong address), dropping /dashboard (a diagnosis, not a result), an Access policy that sets the cookie (a nonprod configuration change for a test)
- **R-1:** settleRedirects could reject on a document that has an execution context but no <html> yet (claude-opus O1, claude-sonnet ARB-S1). Adopted as defence: the predicate reads document.documentElement once and returns false while it is null, so waitForFunction keeps polling. The race did not reproduce: with the hermetic server delaying the final document by 300 ms, the navigation test passed 20 of 20 times with the guard and 20 of 20 without it (mutant D not killed). Recorded as a hardening, not a demonstrated defect
- **R-2:** A hop that changed method kept the first request's body headers (claude-opus O2, claude-sonnet ARB-S2, deepseek 1), and, found when the hermetic assertion was added, route.fetch with postData unset re-sent the first request's body on the GET after a 303. Resolved: every hop is fetched through context.request.fetch with an explicit method, headers and data (undefined after a 303, or a 301/302 of a POST), and BODY_HEADERS (content-type, content-length, content-encoding, content-language, content-location, transfer-encoding) are dropped when the method changed. The hermetic test asserts the POST to /api/see-other arrives with its body and both headers and the GET to /api/final arrives with neither; mutant B (headers kept) fails it
- **R-3:** The chain bookkeeping keyed on the Location with its fragment, which the browser's next request drops, so a loop whose Locations carry fragments was unbounded; stale or shared entries were undocumented (claude-opus O4, claude-sonnet ARB-S4, deepseek 3). Resolved: chainKey strips the fragment on both sides; a /fragment case asserts the hop count carries and the page lands on /login#consent-e2e; an alternating /loop-a and /loop-b#fragment loop ends after 11 requests, where mutant C (key with fragment) ran to 13,599 requests before the test timed out. The one-navigation-at-a-time assumption behind the map is stated in the handler comment. A Location that differs from the current address only by its fragment would not navigate and settleRedirects would time out after 15 s, an honest failure the app cannot produce
- **R-4:** Where walking a redirect through the trampoline differs from a browser following it was undocumented (claude-opus O3, O5; claude-sonnet ARB-S3, ARB-S5): the document a hop reaches has an empty document.referrer and each hop is a top-level document request of its own; a navigation is always re-issued as a GET, even after a 307 or 308 of a POST; a fetch whose redirect the handler followed reports the first address as response.url. Adopted: the handler comment, README and D-204 state each difference and why the consent tests do not notice (page.goto sends no referrer and no page the tests count document loads on redirects; no test submits a form; no test reads response.url); the hermetic navigation test asserts history.length grows by one, document.referrer is empty and the top-level document requests are one per hop; the fetch test's title no longer says 'as a browser would'; the handler comment, README and D-204 state the Access cookie point as what was observed on nonprod (run 49901588028 and curl: no CF_Authorization cookie for the service token), cite Cloudflare's documentation of strict service-token authentication, and say the design does not depend on a cookie either way (arb-tq1042-r1 round 1 claude-sonnet REVISE, adopted as written at 65595e3)
- **R-5:** Cookie behaviour across hops was asserted from documentation only (deepseek 2, claude-sonnet ARB-S3): whether a Set-Cookie on a redirect is stored and sent on the next hop, for a navigation whose redirect response the browser never sees and for a fetch followed in the handler. Verified at the head by the hermetic test: the 307 from /dashboard sets hop=dashboard and the request for /login carries it; the 307 from /api/hop sets hop=api and /api/final and the later requests carry it. context.request shares the browser context's cookies, so nothing in the handler forwards cookies by hand. Disposition: not a defect; now evidenced
- **R-6:** README said the hermetic test 'runs first in every run, whatever the mode', which only name order on the one worker and no -g filter give (claude-opus O6, claude-sonnet ARB-S6, deepseek 4), and Playwright's request log (DEBUG) would print the token (ARB-S6). Adopted: the README says it runs with the suite, first because the files run in name order on the one worker, unless -g filters it, and that a recorded result means 12 of 12; test:consent refuses to start with a token in the environment while DEBUG, read as the debug package reads it (comma or space separated entries, * as a wildcard, - entries as exclusions), enables pw:api or pw:protocol, directly or through a wildcard such as *, app,*, p* or pw* (debugWouldPrintHeaders), with contract cases for each and for the exclusions *,-pw:* and *,-pw:api,-pw:protocol in scripts/test-consent.test.mjs. arb-tq1042-r1 round 1 claude-opus REVISE (DEBUG=* and p* were not refused, and no contract case covered *) and claude-sonnet REVISE (DEBUG was split on commas only, so 'express pw:api' passed) adopted as written at 7b65248 and 65595e3. Not taken: a prepareContext-level hermetic case through an injectable host check (claude-opus O6 optional), because the refusal is already tested through prepareContext itself and the origin predicate and stub branch are unchanged from #1040 and exercised by every stub run
- **R-7:** Verification at the head: hermetic test 5/5; mutants A (every redirect handed to the browser, the old behaviour) fails 3 of 5 and lands on /cdn-cgi/access/login/…, B (body headers kept on a method change) fails the fetch test, C (chain key with fragment) runs the fragment loop to 13,599 requests and fails, D (no null guard in settleRedirects) is not killed in 20 runs with a 300 ms delayed final document; the navigation test passes 20 of 20 at the head; stub mode against a production build: 12 passed at 058c2d0 (stub-run2.log, 1.9 min), at 7b65248 (stub-run3.log, 1.8 min) and at the head 65595e3 (stub-run4.log, 1.8 min, finished before this revision was circulated; the last two heads differ from 058c2d0 only in the DEBUG refusal, its contract test, comments and documentation); prepare_review.py chair checks at the head (every scripts/*.test.mjs, the four doc render checks, the secret scan, the full vitest suite, tsc, eslint) pass; tsc and eslint pass. Live against https://nonprod.toquorum.com with the nonprod-smoke token read from Infisical into the environment only and no token text in any log: run 1 at the first head 0a43c46, 12 passed in 10.3 min (live-run1.log); run 2 at 058c2d0, 12 passed in 10.3 min (live-run2.log); the three runs at the merge head, and the workflow dispatch after the merge, are recorded on #1031 and are not attested by this board. Not verified: hosted CI at the head, which the merge gate reads. arb-tq1042-r2 round 1 claude-opus REVISE (the stub run at the head was in progress when round 1 was circulated, and live run 2 was not listed) adopted as written in this revision

## Ballots

- **arb-tq1042-r1, round 1** (at `058c2d0`, revision 1, slate `282935ba21046e3721cee7ea07d575d2fbf24d71b509df2c1c39437ff7a3c24b`): deepseek ACCEPT ×9; claude-opus REVISE on M-1 and R-6 (`DEBUG=*` and wildcard patterns were not refused, and the ballot material carried the discovery snapshot's files); claude-sonnet REVISE on M-1, R-4 and R-6 (the Access cookie claim stated as fact, not as observed on nonprod; `DEBUG` split on commas only). `validate_ledger.py`: `CHANGES_REQUESTED`, `next_action: REVISE`. Every correction was adopted as written at `7b65248` and `65595e3`; the head changed, so the run was chained after an `extend` entry quoting the owner's standing authority.
  - Recorded response SHA-256: claude-opus `b111ba7b2acc5773eddf667bab167c7455b493307856912533cf29096bde5988`, claude-sonnet `4ee487acb1fc230f008b8e75487e71be1e7403699ac88bc2cb47a3605447752a`, deepseek `26a02f75c31e3a2ede6b88b865fc301cc2380f48e4a2699b81e70587c167a2a3`.
- **arb-tq1042-r2, round 1** (at `65595e3`, revision 1, slate `ec6349a06fbcc09a89e3880b673142fb1244b298e450ce95695f52832525fd5b`): claude-sonnet ACCEPT ×9; deepseek ACCEPT ×9; claude-opus REVISE on M-1 and R-7, because R-7 attested the stub-mode run at the head while the ballot's status note said it was still in progress, and omitted live run 2. `CHANGES_REQUESTED`, `next_action: REVISE`. Disposed as `adopted` in revision 2 (`review_rounds.py dispose`, retained in the ledger's `retained_dissent`): R-7 states the stub run at `65595e3` as finished (12 passed, `stub-run4.log`) and lists live run 2; M-1 records the dissent and its adoption; nothing else changed and the head is the same.
  - Recorded response SHA-256: claude-opus `cdd2ab16e43c9c9bdf7a13a71555b5b567c39ea177b87ed7063d92cb5730cb9c`, claude-sonnet `498ddb0b40522338f88120e1e27f622c843ba89b4061677601b38b18a6ac12fb`, deepseek `035b78254af7fa4457f10acc321708889a9b531327e47d47028a01fc1cf0bc38`.
- **arb-tq1042-r2, round 2** (revision 2, slate `a8ef4f0241c250787a2682d4c43f472e81e112556ab69d4090452d4c6d971907`): claude-opus ACCEPT ×9, claude-sonnet ACCEPT ×9, deepseek ACCEPT ×9.
  - Recorded response SHA-256: claude-opus `fac5abf37549697529798c68609314a766065dc3a81326156877f5e47a63f49b`, claude-sonnet `9ccbc9bddd86fd4c0c128bdb2db5aa326ff25dc96680227343539b3ac45a0705`, deepseek `5e92f91260c16c5fb167fcfdd9ce7e6ffb12cdfc2b1eb4f01adc6b26dbccf7bb`.
- **Retained dissent:** the round-1 REVISE of this run, disposed as adopted (above). No dissent stands against the approved slate.
- **Round audit:** every candidate keeps `introduced_round: 1`; no candidate carries `critical_security`; revision 2 changed the titles and acceptance of R-7 and M-1 only.

## Process accounting

- 12 substantive calls by counted members, 0 of them failed;
- 2,428,821 input and 157,659 output tokens, as reported by the providers;
- 1,823 s of accounted call time;
- 22 actionable findings;
- 2 runs, 4 rounds reserved, 3 used (r1 round 1; r2 rounds 1 and 2), with one `extend` entry quoting the owner's standing authority verbatim.

The provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- The hermetic test did more than its authors intended: the assertion added for a discovery finding (body headers on a method-changing hop) exposed a second defect the finding had not named (`route.fetch` re-sending the body). Asking members for an acceptance criterion that names an observable, and then writing that assertion, found more than the finding itself.
- Two members judged round 1 from the diff after noticing that the "at the head" file blocks were the discovery snapshot's copies, and said so. The ballot material must be regenerated from the head for every round; the chair now copies the head's files into a separate `snapshot-head/` for each ballot.
- The DeepSeek seat's discovery report ended with a wrong self-reported model id. Served-model identity comes from the API response, never from the text; the record says so.
- A mutant that cannot be killed (D) is recorded as such rather than dropped; the board accepted a hardening on that basis.

## Files (`/home/aiciv/arb-runs/consent-fix/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery: `PROMPT-claude.md`, `PROMPT-inline.md`, `snapshot/`, discovery envelopes and reports (`disc-*`)
- Ledgers and packets: `draft0.json`, `draft1.json`, `ledger-r1.json`, `draft1-r2.json`, `ledger-r2-round1.json`, `draft2-r2.json`, `ledger.json`, `packet.json`, `slate-items.json`, `retained-dissent.json`, `extend.json`
- Checks and prompts: `checks.json`, `prepare-plan*.json`, `prepare*.json`, `BALLOT.md`, `BALLOT-r2.md`, `BALLOT-r2-round2.md`, `pr-head.diff`, `snapshot-head/`, ballot envelopes and responses (`ballot-*`, `ballot-r2-*`, `ballot-r2b-*`)
- Results: `submit-r1.json`, `submit-r2-round1.json`, `submit.json`, `validate-r1.json`, `validate.json`, `RUN.sqlite`, `RUN-r2.sqlite`, `citation-digest.txt`
- Test logs (`../`): `harness-fixed3.log`, `harness-nav-x20.log`, `mutant-a-old-redirects.log`, `mutant-b-body-headers.log`, `mutant-c-fragment-key.log`, `mutant-d-null-guard.log`, `stub-run2.log`, `stub-run3.log`, `stub-run4.log`, `live-run1.log`, `live-run2.log`
- This record.
