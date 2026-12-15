# ARB chair record — arb-tq1036-r2: toquorum#1036 nonprod seed and smoke identities

- **Run ID:** `arb-tq1036-r2`, chained from `arb-tq1036-r1` (one round at `7a3470e`). Discovery ran at `bcb17720712676712635ca82ccf60fbe2a72e3e2`.
- **Date:** 2026-12-15 (UTC)
- **Subject head:** toquorum#1036 at `7f67197bcb36295302b9c727f9d38754d74910a1`. Its base is main `09cca9f64828be3da4995d312a73ee694ede675e`.
- **Verdict: APPROVED.** toquorum#1036 may merge at exact head `7f67197bcb36295302b9c727f9d38754d74910a1`, subject to the delivery conditions below. All three verified members accepted every candidate unanimously.
- **Ledger slate digest:** `7fa0eaa1caf916479d1bb6de9ca7ee45eff9c3c813f401353551fec1d182d4ba` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py r2/ledger.json --state r2/RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1036":"7f67197bcb36295302b9c727f9d38754d74910a1"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12","R-13","R-14"],"ledger_slate_sha256":"7fa0eaa1caf916479d1bb6de9ca7ee45eff9c3c813f401353551fec1d182d4ba","run_id":"arb-tq1036-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1036-r2`
- **Citation slate digest (SHA-256 of the fence body):** `7dc202d8c64fae05c0cc09138b5d46a0465f723622faeb3359b9bc4cbd7c0c41`
- **Ledger slate digest:** `7fa0eaa1caf916479d1bb6de9ca7ee45eff9c3c813f401353551fec1d182d4ba`

## Charter and process

- **Question:** Merge adjudication under verJSON/.github ADR 0271: may verJSON/toquorum#1036 merge at exact head 7f67197bcb36295302b9c727f9d38754d74910a1 (base main 09cca9f64828be3da4995d312a73ee694ede675e)? #1036 adds scripts/nonprod-seed-and-smoke-identities.sh, scripts/nonprod-identities.ts and src/server/ops/nonprod-identities.ts. Together they make one reviewed operator run that gives the empty nonprod database its first identities (#1012, D-199):
- the documented seed with a throwaway password, then each seed account rotated to its own password;
- a smoke user signed up through a superadmin-minted invite;
- an Access service token, with a policy that admits only that token.
Every value is piped to the operator's sha256-pinned lk-infisical-put before it goes live. The coordinator runs it after the first nonprod deploy and before DNS. The coordinator and the cto chose option (a), the documented seed, under the owner's blanket go, as recorded on #1012. Discovery ran at bcb1772: claude-opus, claude-sonnet and deepseek-v4-pro all returned CHANGES, and the head above resolves or dispositions every finding. Non-goals: running anything; the first nonprod deploy; the DNS record. This is chained run arb-tq1036-r2 after arb-tq1036-r1 (one round at 7a3470e): claude-opus and claude-sonnet returned REVISE on R-3, deepseek-v4-pro REVISE on M-1, R-3 and R-10. All corrections were adopted; the orphan-policy warning (claude-opus P9) is new code at this head, so the run is chained under an extension authorized by the decision owner.
- **Authority:**
  - The coordinator and the cto chose option (a), the documented seed, under the owner's blanket go. This is recorded on [toquorum#1012](https://github.com/verJSON/toquorum/issues/1012#issuecomment-7722220735). The owner's go (portal, 2026-12-14), verbatim: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006".
  - The standing authority (portal, 2026-12-11), verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - The extension that chained `arb-tq1036-r2` quotes both verbatim in the run accounting log.
- **The store tool:** the script calls the operator's `lk-infisical-put` only after checking that its SHA-256 is `d3e227b8f94dc736ff08f4c1bd6e5b73fe232528fe89e371225aa8c31a48bd7d`. That is the version the coordinator fixed to read values from stdin only.
- **Chair checks at the head** (`prepare_review.py`, re-run for the chained run, Node 26.15.0):
  - every `scripts/*.test.mjs` passes, including the 12 identity-script tests, along with the four documentation renders;
  - vitest passes (275 files, 2730 tests), including the 9 cases in `src/server/ops/nonprod-identities.test.ts`;
  - `tsc` passes;
  - the NEXT base-to-head check passes;
  - the secret scan `scripts/check-no-secrets.sh range` of main..head passes.
  - Hosted CI at the head is green (CI 49658365727, Integration & E2E 49658364844, changelog contract 49658364774, generated artifacts 49658365724), and the PR is CLEAN.
- **Reviewer passes:** independent claude-opus-5-5 reviewer and audit passes ran during delivery. Their findings and resolutions are stated in R-14.
- **Decision rule:** `unanimous`, quorum 3, all members required.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T17:08:43.481097+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T17:08:48.656548+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T17:08:50.883995+00:00; every call's API response `model`, kept as JSON output) | yes |

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1036 MAY merge at exact head 7f67197bcb36295302b9c727f9d38754d74910a1. Every discovery finding recorded at bcb1772 (claude-opus D1-D5 and P1-P10; claude-sonnet D1-D5 and P1-P7; deepseek-v4-pro D1-D6 and P1-P3) is resolved or dispositioned as C-1 and R-1 to R-14 state, and the change bcb1772..7f67197 introduces no new defect
- **C-1:** Direction (all three members). These choices stand:
- option (a), the documented seed, over turning INVITE_ONLY off or a one-off bootstrap script;
- one reviewed, dry-runnable operator run through the app's own domain functions;
- every password generated in the run, and the Access client id and secret Cloudflare returns, stored through the sha256-pinned lk-infisical-put before it goes live (the seed throwaway is never stored and is proven dead), never in the script's argv, a file, a log or an agent (the store tool's own former handling, now fixed, is disclosed in R-14);
- the seed's shared throwaway is rotated per account and proven dead;
- production isolation: hard-coded nonprod project, VM, Access app and IdP, and the VM .env check;
- a separately revocable Access service token for automation;
- the clean-environment re-exec and SHA-pinned checkout.
The decision is renumbered D-199 because main took D-198 while the PR was open, which had failed CI's decision-ID uniqueness check at the discovery head
- **R-1:** Before DNS is checked (claude-opus D1, claude-sonnet D4). The run refuses to start while nonprod.toquorum.com resolves (getent hosts), in the dry run too. A test covers it
- **R-2:** The stdin path is proven before anything is stored (claude-opus D2, claude-sonnet P1). A probe mode in the entry point parses a throwaway payload of the same shape and returns its sha256. The run, including the dry run, sends a random payload through ssh, sudo and compose run -T, and refuses unless the hash comes back. A test covers a bad answer
- **R-3:** Partial failures name their recovery (claude-opus D3, claude-sonnet D3 and D5,).
- Once anything is stored, every failure message names the keys already stored. That covers the store failures, a password that cannot be generated (including a failing openssl rand), the token rollback whether it succeeds or fails, the read-back failures and an unexpected VM result. The VM-step failure names the password keys as a group.
- After the policy exists, the store-failure and password-generation messages also say to remove the token and its policy, and the VM-step failure lists that removal in its recovery. The read-back failures and an unexpected VM result name the stored keys and point to deploy/DEPLOY.md, which says to remove the policy, the token and its two keys before a rerun.
- If the policy request was sent but its answer was lost or refused (claude-opus P9), the rollback deletes the token and says to check the nonprod Access application for a `nonprod-smoke service token` policy and remove it before a rerun; deploy/DEPLOY.md says the same.
- The VM-step failure and an unexpected VM result point to the full recovery.
- deploy/DEPLOY.md lists each failure point (before any write; the Access step, including ROLLBACK NEEDED; while storing the passwords; the VM step) and what to do.
Tests assert, each on its own:
- the failed-store message with its token note;
- the password-generation failure;
- the rollback's stored keys;
- the VM-step recovery text;
- the unexpected-result message;
- the orphan-policy warning after a refused policy request, and its absence when the policy request was never sent.
- **R-4:** The any-service-token guard reads everything it needs to (claude-opus D4 and P2, claude-sonnet P3, deepseek-v4-pro D5).
- It searches Access apps, groups and account-level reusable policies for any_valid_service_token.
- Each of those listings, and the name-filtered token lookup, must report result_info.total_count as an integer equal to the entries returned, otherwise the run stops.
Tests cover a group, a reusable policy and a multi-page listing
- **R-5:** The remote code is the deploy's build tagged with the reviewed commit (claude-sonnet D1, deepseek-v4-pro D1).
- The remote command refuses unless all of these hold:
  - toquorum-app exists and is running;
  - its configured image is <repo>/app:<expected SHA>;
  - that tag's local image is the image the container runs;
  - the builder image <repo>/builder:<expected SHA> is on the VM.
- Deploy tags are commit SHAs. The images are selected by tag and their content is not separately verified; the script, runbook and D-199 say so.
- It runs compose with IMAGE_REPO from that image and IMAGE_TAG set to the SHA, through sudo env. Neither is in .env: the deploy exports them.
- The runbook says to deploy the reviewed commit first.
A test executes the captured remote command, with its working directory redirected, against stub sudo and docker. It covers the quoting, all six refusals (.env not nonprod, no container, not running, another build, not the tag's local image, no builder image) and the compose environment
- **R-6:** Cloudflare comes before the irreversible database step (claude-sonnet D2). The order is token, the stored client id and secret, policy and read-back; then the four passwords, stored; then the VM step. A Cloudflare failure therefore leaves the database untouched. The order test asserts this sequence: probe, token POST, both credential stores, policy POST, the four password stores, then provision
- **R-7:** The store's third argument is part of its interface (claude-sonnet D3, deepseek-v4-pro D2 and P3). lk-infisical-put's own usage line is 'lk-infisical-put <SECRET_NAME> <secretPath> [comment]', and it sends the comment as secretComment. The script passes NAME, path and a comment that holds no secret. The test stub refuses more than three arguments
- **R-8:** Runbook corrections (claude-sonnet D5, deepseek-v4-pro D3, claude-opus P4 and P5).
- **Two layers:** a person passes Access with their own @verjson.com one-time PIN and automation with the service token, then either signs in to the app as the user. deepseek-v4-pro's D3 is resolved by stating this, not by a new path.
- **App-user rotation:** note the current password, generate and store the new one with LK_INFISICAL_UPDATE=1 without argv, then change it on the account page.
- **Token rotation:** point the existing policy at the new token.
- **Removal:** delete the policy with the token.
- **Before the run:** deploy the reviewed commit first.
- **R-9:** Not defects, with reasons.
- **deepseek-v4-pro D4:** the harness already calls git -c user.name=t -c user.email=t@t, and all tests run.
- **claude-opus D5 and deepseek's untested-adapter concern:** tsconfig includes **/*.ts, so tsc --noEmit type-checks scripts/nonprod-identities.ts against the real domain functions; it passes locally and in CI. A database integration test is left out: nonprod runs the same functions in production use.
- **deepseek-v4-pro D6:** once the policy is created, the token and its stored secret are complete and are kept on purpose. The read-back failure message and the runbook say so
- **R-10:** In-image hardening (claude-opus P6 and P7, claude-sonnet P2, claude-sonnet P4 for the entry point, deepseek-v4-pro P1).
- The entry point refuses a DATABASE_URL whose host is not the stack's postgres service.
- The seed roles must be exactly admin SUPERADMIN, demo USER and counsel COUNSEL, before any rotation.
- An unexpected error reports its class and code only.
The vitest suite has nine cases, including the role refusal
- **R-11:** Read-back precision and signals (deepseek-v4-pro P2; claude-sonnet P7, as the read-back failure says the token and its stored secret stay).
- The read-back requires the new policy's precedence to equal the computed max+1.
- The token id and the policy id must have the 8-4-4-4-12 lowercase UUID shape before they are used.
- HUP, INT and TERM run the token rollback.
- **R-12:** Proposals not adopted, with reasons.
- **claude-opus P1** (rotate demo and counsel to unstored values): not adopted, because the cto's condition stores the seed passwords for human testers. The runbook lists both as known nonprod accounts.
- **claude-opus P10** (store check mode): lk-infisical-put has none. A store failure stops the run, and the runbook covers it.
- **claude-opus P3** (token expiry alert): tracked as toquorum#1037.
- **claude-sonnet P5** (test gaps): the .env refusal and a multi-page listing (the apps listing; the run stops there) are now executed in tests. The signal trap stays untested; it only maps HUP, INT and TERM to the tested EXIT rollback. cf_field's Function(...) now carries a comment saying its expression is always a constant from the script.
- **claude-sonnet P4, the seed's stderr**: not adopted. The seed child's stderr stays withheld because a failing seed can echo data; its exit code is reported, and the runbook's recovery for a failed VM step is a reset and rerun.
- **R-13:** smoke@verjson.com sits inside the Access email domain (claude-opus P8, claude-sonnet P6). The runbook says it must never get a mailbox or alias, since a one-time PIN plus a password reset could otherwise reach it
- **R-14:** Review disclosure. Three independent claude-opus-5-5 reviewer passes ran, and three more audited this slate against the code.
- **Pass 1, on the first draft:** found the ordering-test gap, token rollback before the trap, pagination, an any-service-token precheck, hard-coded precedence, the entry-point type coverage question and partial-failure docs. All are fixed before the discovery head.
- **Pass 2:** found the group gap, the people-policy precheck, policy-id validation, the HUP/TERM rollback and a comment. All are fixed.
- **Pass 3, on the discovery-fix delta:** found a weak SHA pin, two incomplete recovery messages, two runbook gaps and a sudo env-passing risk. All are fixed, with a test that runs the remote command.
- **The slate audit:** found the builder image unpinned, two runbook overstatements, a disconnect skipped on error, and wording that overstated the tests. The code and runbook items are fixed at this head (the builder image is required, the pin's limit is stated, each late-failure message is asserted on its own), and the wording is corrected here.
Separately, lk-infisical-put itself (the coordinator's tool, outside this repository) passed the value to jq and the bearer token to curl as arguments, which other local processes could read. Reported to the coordinator, who fixed it: the value now reaches jq on stdin (jq -Rs), the token reaches curl through a process substitution, and the interface is unchanged. The script's pin moves to the fixed file's sha256, d3e227b8f94dc736ff08f4c1bd6e5b73fe232528fe89e371225aa8c31a48bd7d.
- **The second slate audit:** found an unexpected VM result without recovery, loose id checks, a mixed test assertion and runbook wording. All are fixed at this head.
- **The third slate audit:** found three late failures that named no stored keys (a password that cannot be generated, a silent openssl failure and a failed rollback) and a runbook case with no real choice. All are fixed at this head, with a test.

## Ballots

- **arb-tq1036-r1 round 1** (head `7a3470e`, slate `f98044c059f690e0d2b82daf6610b29219dd0aa662c0aa73d3d77e1b5eebd3d5`): claude-opus ACCEPT ×15, REVISE R-3; claude-sonnet ACCEPT ×15, REVISE R-3; deepseek ACCEPT ×13, REVISE M-1, R-3, R-10. Outcome: CHANGES_REQUESTED; every correction adopted (the orphan-policy warning added in code at 7f67197; the R-3, R-10 and R-12 wording changed), so the head moved and the board continued as a chained run.
  - Response SHA-256: claude-opus `674c45b4aa10fe2d2684da20f3aad4d836c7309ca7e547d6c2c8776c4eb1248b`, claude-sonnet `6dc89bdf42dfe00fe31dff1e6cd56fb066fc5454ba3642cfbbb1a3c5e8cb95fe`, deepseek `e5ff42d319c747508953cb416b2c23882f384ca240e506ea457e6553dad4cc43`.
- **arb-tq1036-r2** (head `7f67197`, slate `7fa0eaa1caf916479d1bb6de9ca7ee45eff9c3c813f401353551fec1d182d4ba`): claude-opus ACCEPT ×16; claude-sonnet ACCEPT ×16; deepseek ACCEPT ×16. Outcome: APPROVED.
  - Response SHA-256: claude-opus `eb7edd440456182379ac57d1e462face331bd8aacec0a23d39cd96d60aaeed77`, claude-sonnet `3fd573703eea8f73dafaa0a17b3ab9a588d247ca681dd843095fb4634a40c964`, deepseek `e5586655553b8ed12b755d565d9f0df09f391559bc4c5c6a8338c09c690af6d4`.

- **Dissent:** in `arb-tq1036-r1`, claude-opus and claude-sonnet revised R-3, and deepseek-v4-pro revised M-1, R-3 and R-10. Every correction was `adopted`:
  - the rollback now warns about an orphan Access policy after a lost policy answer, in code, runbook and tests (`7a3470e..7f67197`);
  - R-3 took claude-opus's wording;
  - the seed child's stderr (claude-sonnet P4) moved to R-12 as not adopted, with its reason.
  - Because the head moved, the board continued as the chained run `arb-tq1036-r2`, which approved unanimously.

## Delivery conditions

1. **Before merging:** #1036 merges at `7f67197` only when its exact-head CI has succeeded, the PR is CLEAN, and the citation and receipt are posted.
2. **Before the run:** the first nonprod deploy of the merged main SHA is confirmed. The coordinator then runs the script at that same SHA, before the nonprod DNS record exists. Seeding stays off by default, and the script never targets production.
3. **After the run:** the #1012 authenticated smoke runs through Access with the service token and the smoke user. Its result is recorded on toquorum#1012.

## Process accounting

- 9 substantive calls across 2 runs (3 rounds reserved, one `extend` entry).
- 769,690 input and 209,760 output tokens.
- 1,964 s of call time, with 41 actionable findings.
- Cost was not computed, because no pricing was supplied.

## Files (`/home/aiciv/arb-runs/cto-editor/seed-board/`, private)

These are kept for audit:

- build and ballot scripts, drafts, ledgers, packets, prepare outputs and checks;
- the discovery reports, the audit reports and the `7a3470e..7f67197` delta;
- ballot envelopes;
- each run's `RUN.sqlite`, `r2/validate.json` and `accounting*`;
- `citation-digest.txt`;
- this record.
