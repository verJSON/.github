# ARB chair record — arb-tq1015-delta-r4: toquorum#1015 post-rebase delta onto v0.11.0

- **Run ID:** `arb-tq1015-delta-r4`, chained from `arb-tq1015-delta-r1` through `-r3`. It is a scoped delta decision following `arb-tq1009-r3` (archive .github ADR 0443), which approved #1015 at `77a7b63a42387df5349041c42cd40ab2f57b9f91`.
- **Date:** 2026-12-15 (UTC)
- **Subject head:** toquorum#1015 at `09acf4fe97ae68cfac0b24fffc64ce3c274c5e22`. Its base is main `9329f1e3871360f547ccdc5f7b65ea731bec2f94`, v0.11.0.
- **Verdict: APPROVED.** toquorum#1015 may merge at exact head `09acf4fe97ae68cfac0b24fffc64ce3c274c5e22`, subject to the delivery conditions below. All three verified members accepted every candidate unanimously.
- **Ledger slate digest:** `5a817a37f5a6913459f1cb4fba4d50675a39acaa115a9637a08a8dd44b5e7e1f` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1015":"09acf4fe97ae68cfac0b24fffc64ce3c274c5e22"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7"],"ledger_slate_sha256":"5a817a37f5a6913459f1cb4fba4d50675a39acaa115a9637a08a8dd44b5e7e1f","run_id":"arb-tq1015-delta-r4","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1015-delta-r4`
- **Citation slate digest (SHA-256 of the fence body):** `fa9dce695399097de20a1a4c50caef34c5b8ae1257d4e2a847238511e00dc4ea`
- **Ledger slate digest:** `5a817a37f5a6913459f1cb4fba4d50675a39acaa115a9637a08a8dd44b5e7e1f`

## Charter and process

- **Question:** Scoped delta adjudication under verJSON/.github ADR 0271: may verJSON/toquorum#1015 merge at exact head 09acf4fe97ae68cfac0b24fffc64ce3c274c5e22 (base main 9329f1e3871360f547ccdc5f7b65ea731bec2f94, v0.11.0)? arb-tq1009-r3 approved #1015 at 77a7b63 on base f989e6f (archive .github ADR 0443), with the merge held until the toquorum#1010 production release. That release is done: v0.11.0 (9329f1e) is in production through deploy-dev run 49435145313, and the hold was lifted under the owner's blanket go. Main had moved through #1016, #1018, #1020, #1021, #1026 and #1028. These added the repair_backup and build_minio dispatch modes, a MinIO image pinned by digest in the registry named by IMAGE_REPO, a reviewed backup.sh shipped with the guard, and a deploy-in-progress marker. #1015 was squashed and rebased; conflicts in deploy-dev.yml, deploy-guard.sh and the deploy tests were resolved. Its decision was renumbered D-191 to D-197, because main took D-191. D-197 records a new choice: nonprod pulls production's pinned MinIO digest from its own registry, after a one-time owner crane copy. Non-goals: re-reviewing #1015's approved content beyond the delta, and running anything.
- **The hold lift:**
  - toquorum#1010 is complete: v0.11.0 (`9329f1e`) is in production through deploy-dev run 49435145313, a workflow_dispatch on main that succeeded.
  - The hold was lifted under the owner's blanket go (portal, 2026-12-14), verbatim: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006". This is recorded on [toquorum#1015](https://github.com/verJSON/toquorum/pull/1015#issuecomment-7720389338).
  - The standing authority (portal, 2026-12-11), verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Chair checks at the head** (`prepare_review.py`, re-run for each chained run, Node 26.15.0):
  - every `scripts/*.test.mjs` passes (215), along with the four documentation renders;
  - vitest passes (268 files, 2647 tests);
  - `tsc` passes;
  - the NEXT base-to-head check passes;
  - the secret scan `scripts/check-no-secrets.sh range` of main..head passes.
  - Hosted CI at the head is green, and the PR is CLEAN.
- **Reviewer passes:** two independent claude-opus-5-5 passes ran on the rebase. Their findings and resolutions are stated in R-7.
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

- **M-1:** Merge verdict: verJSON/toquorum#1015 MAY merge at exact head 09acf4fe97ae68cfac0b24fffc64ce3c274c5e22. Its content was approved by arb-tq1009-r3 at 77a7b63. The delta to this head is the rebase onto v0.11.0 and the changes C-1 and R-1 to R-7 state, as corrected in arb-tq1015-delta-r1 to -r3, and it introduces no new defect
- **C-1:** The approved #1015 content is kept. The rebased branch is two commits:
- 2b33d68 squashes the six approved commits, resolves the conflicts with main, and adds the R-2, R-3 and R-5 changes;
- 09acf4f adds the first-install deploy marker and its test (R-4), adds the marker clause to D-197, and rewords the concurrency comment to say the mode inputs are null and the environment input defaults to production.
Apart from these, the content is the approved content. The evidence is a range-diff of f989e6f..77a7b63 against 9329f1e..09acf4f that shows both rebased commits, and a diff of the two net patches, (git diff f989e6f 77a7b63) against (git diff 9329f1e 09acf4f). Every hunk in it maps to a main-side change, a conflict resolution, or R-2 to R-5
- **R-1:** Production equivalence. A release deploy (workflow_call, no mode inputs, environment defaulting to production), and a production dispatch in every mode, do what main does. The differences that reach production are those approved in arb-tq1009-r3, plus three that are new in this delta: the per-VM suffix extended to main's new mode groups, --project on main's repair-backup scp and ssh calls (R-2), and the build_minio nonprod refusal, a no-op for production. The Confirm step also now applies to main's new modes, since it runs in every mode (deploy-safety-contract.test.mjs):
- the job runs in GitHub environment production, so the OIDC sub becomes environment:production; the federation condition and binding do not read it;
- the 'Confirm the deploy target' step, including the GCP_DEPLOY_SA-in-project check, which production's toquorum-deployer@accordo-498804 satisfies;
- --project on every compute call;
- the health check requires an exact HTTP 200 and "status":"ok" in the body;
- the copy step also ships docker-compose.gcp-nonprod.yml and nginx.gcp-nonprod.conf to the VM, but production's compose and reload comparison use only the gcp-dev files;
- the guard receives FIRST_INSTALL_ALLOWED=false;
- a per-VM suffix on every concurrency group, so a release queues as deploy-dev-production;
- the build_minio nonprod refusal in the mode check, a no-op for production;
- the Target row in the step summary.
Production's Cloud Build submit is unchanged apart from set -euo pipefail and passing the project and the tag through env; polling is nonprod-only. The guard keeps main's MinIO release check, held image, object count, reviewed backup.sh install and deploy marker. The first-install path cannot run for production
- **R-2:** Mode gating after the rebase. Main's new modes would otherwise reach nonprod-only or unscoped steps. Three changes close that:
- the nonprod secrets render now runs only when MODE is deploy (it was !inputs.preflight_only, which a repair_backup or build_minio run would pass);
- the repair-backup scp and ssh calls name --project, which the every-compute-call test enforces;
- the pull block resolves images with the nonprod overlay for the nonprod target.
Tests cover each, and a chair mutation that reverts either of the first two fails a test
- **R-3:** Nonprod MinIO (D-197, new). The GCP overlay pins MinIO as ${IMAGE_REPO}/minio@sha256:…, and IMAGE_REPO names the target project's registry. So nonprod pulls production's exact digest from its own registry, after the owner copies it once with crane copy. crane copies the manifest unchanged, so the digest stays the same, and deploy/DEPLOY.md gives the commands and a digest check.
- Until the copy exists, a nonprod deploy stops at 'Check the pinned MinIO image is in the registry'. A nonprod preflight stops at the same script, which is the first command of the Preflight (read-only) step. Either way it stops before anything on the VM changes.
- build_minio is refused for nonprod, because a build there would get a digest nothing pins. The refusal compares MODE with build-minio, which is the value the job's MODE expression assigns to build_minio. That expression is pinned by main's deploy-safety contract test.
- Rejected alternatives: building in nonprod and pinning that digest in the nonprod overlay (a second pin to keep in step, and not production's bits); and letting the nonprod VM read production's registry (breaks ADR 0003's isolation).
- **R-4:** First-install marker. Main's guard now writes a deploy-in-progress marker at the end of pre-deploy, and a backup repair refuses to run while it is set. The approved first-install path returned before that point and so set no marker. It now sets the marker too, so a backup repair waits for verify-storage on the first nonprod deploy as well. A test covers this. It was found by the chair's first reviewer pass on the rebase
- **R-5:** Decision number: main took D-191 (the MinIO build), so #1015's decision is renumbered D-197 in its fragment and in every reference: NEXT, DEPLOY.md, DEPLOYMENT.md, INFRASTRUCTURE.md, F-051 and the changelog fragment. Main's own D-191 references (the MinIO pin) are unchanged. The decisionlog guard and contract tests pass, and the D-197 row adds the MinIO choice and the rebase changes
- **R-6:** The hold lift and merge conditions. toquorum#1010 is done: v0.11.0 (9329f1e) is in production through deploy-dev run 49435145313, which was a workflow_dispatch on main and succeeded. The hold was lifted under the owner's blanket go (portal, 2026-12-14, verbatim: \"standing authority for you to go on every blocker that needs my approval to proceed: go 1006\"). The options, (a) merge 77a7b63 unchanged, which is impossible because main moved, and (b) rebase plus this delta round, are recorded on #1015 (issuecomment-7720389338).
The merge happens only when all of these hold:
- CI is green;
- the PR is CLEAN;
- no deploy-dev run is queued or running.
After the merge, a production preflight_only dispatch runs and its result is recorded on toquorum#1009
- **R-7:** Chair checks at the head, under Node 26.15.0:
- every scripts/*.test.mjs passes (215);
- the full vitest suite passes (268 files, 2647 tests), including the Access and proxy tests;
- tsc --noEmit passes;
- the four documentation renders pass with --check;
- the NEXT base-to-head check passes;
- the secret scan of main..head (scripts/check-no-secrets.sh range) passes, cited in the chair record.
Reviewer pass 1 saw only the pasted diffs, not a checkout. It found the first-install marker gap (R-4, fixed). It also raised four items that were checked and are not defects:
- the guard's compose overlay;
- the workflow_call environment input comment and the concurrency comment: the concurrency comment was reworded; the input comment is unchanged and holds because deploy-on-release.yml passes no environment, which nonprod-deploy-contract.test.mjs pins (not a runtime defect, because the only release caller omits the nonprod input);
- the MODE value build-minio;
- the nonprod overlay not overriding the minio image.
Pass 2 checked production equivalence on the full files and confirmed no defect where nonprod settings reach production. It raised two possible production breakages it could not rule out from the material: the OIDC sub change and the GCP_DEPLOY_SA project match. Both are closed by chair-verified context: the federation condition does not read sub, and GCP_DEPLOY_SA is toquorum-deployer@accordo-498804. It also noted three differences:
- the health-body check, recorded in D-197;
- the nonprod files copied to the production VM, approved content now listed in R-1;
- the guard's verify-storage compose without the nonprod overlay, harmless because that overlay does not touch minio or minio-init

## Ballots

- **arb-tq1015-delta-r1 round 1** (head `09acf4f`, slate `8817e2ce76cf9643d56f1dd9974ca6c96c454f932d3a459e05e065ac782bf270`): claude-opus ACCEPT ×6, REVISE C-1, R-1, R-7; claude-sonnet ACCEPT ×5, REVISE C-1, R-1, R-3, R-7; deepseek ACCEPT ×6, REVISE M-1, R-1, R-7. Outcome: CHANGES_REQUESTED; corrections adopted verbatim as slate wording (revision 2), same head.
  - Response SHA-256: claude-opus `3516ac399298077a80f354e1b2561340c3c9e622ebc98803483b9e1037ba7c01`, claude-sonnet `11ada7e79407a5107b5ffbf38b38d443dbbafe1c9fa63d2b35f2a8edd870d8fb`, deepseek `3b1c6ef80d76dbb45949f2bd33b93e8a77cb8aafc878294b16ab9938952bbd1c`.
- **arb-tq1015-delta-r1 round 2** (head `09acf4f`, slate `a13efe3c31ae5a2ce14eaa7ca6767a7d6355c9b3858247e7f563e65665e90615`): claude-opus ACCEPT ×9; claude-sonnet ACCEPT ×7, REVISE R-1, R-7; deepseek ACCEPT ×7, REVISE M-1, R-7. Outcome: escalated at the round limit; corrections adopted verbatim as slate wording under standing authority, same head, then a chained run.
  - Response SHA-256: claude-opus `6231aa9573ff6758fe57ca790002ccecffdbf83abf31f1e27df9928b2c100710`, claude-sonnet `73dcbd7bc817c08119ca5997a490b5d344b4e79745a22cc93b6e4287ba9aa59e`, deepseek `b95bf309642e82e586c381df770996aff384b16227e65d2e0fcd81f9c2442580`.
- **arb-tq1015-delta-r2** (head `09acf4f`, slate `6179e54c55e8cf8fcfc142c1b506db9e8f6af5f713d7f8c1393f81605b740490`): claude-opus ACCEPT ×8, REVISE R-1; claude-sonnet ACCEPT ×8, REVISE R-1; deepseek ACCEPT ×9. Outcome: escalated at the round limit; corrections adopted verbatim as slate wording under standing authority, same head, then a chained run.
  - Response SHA-256: claude-opus `08b20179d60c1be09ac81699ef87cbdc8c9d9b0e0aeb7d541b68a872aecd3c04`, claude-sonnet `8482d1dc14978079afe25834f1a037bcc291b2d196d211a51911807c8c42b2bf`, deepseek `56e30bc3e4db29933d93862d1b9cb1f6bb7e0b5da147cbb0904149f93fa7c207`.
- **arb-tq1015-delta-r3** (head `09acf4f`, slate `93feffdf459da913beecd1369afd9535f7f6cbb12fa398f68632ea211d0cc93a`): claude-opus ACCEPT ×8, REVISE R-1; claude-sonnet ACCEPT ×9; deepseek ACCEPT ×9. Outcome: escalated at the round limit; corrections adopted verbatim as slate wording under standing authority, same head, then a chained run.
  - Response SHA-256: claude-opus `f1071e78e95f03466e2b2ef90b75102c3dda485bd520017f4ae9264a4782a393`, claude-sonnet `bc032fb2756002e6f1af52dcfd388a76287dd991b2054f59e89fad0770b551a8`, deepseek `ea95518e14ef2c5ee4ebaf989db239a1744acadbb0037f6a5dcfacdf38b64d1d`.
- **arb-tq1015-delta-r4** (head `09acf4f`, slate `5a817a37f5a6913459f1cb4fba4d50675a39acaa115a9637a08a8dd44b5e7e1f`): claude-opus ACCEPT ×9; claude-sonnet ACCEPT ×9; deepseek ACCEPT ×9. Outcome: APPROVED.
  - Response SHA-256: claude-opus `9904c893cfeb69d599ed465a183859f1c0e43cf149eef5eecf78f49c8c9c2ad9`, claude-sonnet `c21f2e321eb40f44b34840b5059848996c9b8057d6e4e183649c7a7b06da531d`, deepseek `afc3c5409316e29d217816325f760900febd15af61410a5e5550884d3dbdc0b0`.

- **Dissent:** every REVISE was a wording or evidence correction, and no member found a code defect.
  - In r1 round 1, the corrections were `adopted` and became the revision 2 wording.
  - At each later round limit they were `escalated`, decided under the standing authority, and adopted verbatim at the unchanged head before the next chained run.

## Delivery conditions

1. **Before merging:** #1015 merges at `09acf4f` only when its exact-head CI has succeeded, the PR is CLEAN, no deploy-dev run is queued or running, and the citation and receipt are posted.
2. **After the merge:** a production `preflight_only` dispatch runs. It must authenticate successfully, and its result is recorded on toquorum#1009.
3. **Before the first nonprod deploy:** the owner copies production's pinned MinIO image into the nonprod registry (deploy/DEPLOY.md, D-197), and the toquorum-infra operator script stores the nonprod secrets.
4. **After the first production release that contains #1015:** the upload, sign-link, webhook and memory checks are run and recorded on toquorum#1009, as arb-tq1009-r3 set out.

## Process accounting

- 15 substantive calls across 4 runs (5 rounds reserved, three `extend` entries).
- 1,787,725 input and 234,092 output tokens.
- 2,470 s of call time, with 17 actionable findings.
- Cost was not computed, because no pricing was supplied.

## Files (`/home/aiciv/arb-runs/cto-editor/tq1009-board/r5/`, private)

These are kept for audit:

- build and ballot scripts, drafts, ledgers, the packet, prepare outputs and checks;
- range-diffs and the net-patch diff;
- reviewer reports;
- ballot envelopes;
- each run's `RUN.sqlite`, `r4/validate.json` and `accounting*`;
- `citation-digest.txt`;
- this record.
