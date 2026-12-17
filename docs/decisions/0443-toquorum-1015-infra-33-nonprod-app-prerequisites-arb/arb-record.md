# ARB chair record — arb-tq1009-r3: toquorum nonprod app prerequisites (toquorum#1015, toquorum-infra#33)

- **Run ID:** `arb-tq1009-r3`, chained from `arb-tq1009-r1` and `arb-tq1009-r2`.
- **Date:** 2026-12-14 (UTC)
- **Subject heads:**
  - toquorum#1015 at `77a7b63a42387df5349041c42cd40ab2f57b9f91` (base main `f989e6f3cc7c7a82ac5aabd26038ad69dd155a1a`);
  - toquorum-infra#33 at `a37db34d4aef78b457ce4a9ae424c99469a4a6d2` (base main `c9a15786dcb7094e9916a506d324951826e12026`).
  - Discovery ran at toquorum `48403b0dc754fd3bc69c2aa0ff727dc93ca87ac1` and infra `eae799e8d85df86ddd633c2db837b801bd3b17ef`.
- **Verdict: APPROVED.** toquorum#1015 may merge at exact head `77a7b63a42387df5349041c42cd40ab2f57b9f91`, and toquorum-infra#33 at exact head `a37db34d4aef78b457ce4a9ae424c99469a4a6d2`, subject to the delivery conditions below. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `d7d5a7c50f8ffd8dd86db6670b33161a6b3f01e6c48e081d94ec8b1008b28411` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1015":"77a7b63a42387df5349041c42cd40ab2f57b9f91","verJSON/toquorum-infra#33":"a37db34d4aef78b457ce4a9ae424c99469a4a6d2"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12","R-13"],"ledger_slate_sha256":"d7d5a7c50f8ffd8dd86db6670b33161a6b3f01e6c48e081d94ec8b1008b28411","run_id":"arb-tq1009-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1009-r3`
- **Citation slate digest (SHA-256 of the fence body):** `19da4724f7ff8ffdbeedc30e26ecceeda61e6180d9fd7914c4953c2bd14eec20`
- **Ledger slate digest:** `d7d5a7c50f8ffd8dd86db6670b33161a6b3f01e6c48e081d94ec8b1008b28411`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1015 merge at its exact head, and verJSON/toquorum-infra#33 at its exact head? Both serve toquorum#1009: the app-side prerequisites for the nonprod VM at nonprod.toquorum.com in `toquorum-nonprod`, per toquorum-infra ADR 0003.
- **Owner authority** (portal, relayed by the team lead), verbatim:
  - 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
  - 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - D-191 documents every option and the reason for the choice.
- **#1015, the target split.** `deploy-dev.yml` is shared with production (`accordo-498804`, repository-level variables, release via `deploy-on-release.yml`). It gains:
  - a dispatch-only `environment` input, with the job's GitHub environment set to the literal `production` or `nonprod`;
  - a Confirm step before authentication that checks the project, the target and the deployer account;
  - `--project` on every compute call, and one concurrency group per VM;
  - nonprod-only: a Secret Manager renderer, staged builds that check the staging bucket's owner first, and a first-install path in the deploy guard (no container and no data volume);
  - an exact-200 health check.
- **#1015, the nonprod side.**
  - nginx uses an Origin CA certificate, per-hostname origin pulls and `ssl_reject_handshake`, publishes port 80 on loopback only, and returns 404 for `/api/health` through Cloudflare.
  - The app verifies the Cloudflare Access JWT (RS256, issuer, audience, exp and iat) when it is configured. Production sets no Access variables.
  - Docs: D-191, CHANGELOG, UPDATELOG, NEXT, F-051, DEPLOYMENT.md, INFRASTRUCTURE.md and DEPLOY.md.
- **#33.** The VM's service account gets `secretAccessor` on exactly seven `nonprod-*` secrets, one binding each. The certificate containers are created with `retainOnDelete`.
- **Discovery** (toquorum `48403b0` / infra `eae799e`):
  - claude-opus: CHANGES on #1015 (D1: the first nonprod deploy cannot pass the guard; P1-P5), MERGE on #33.
  - claude-sonnet: CHANGES on #1015 (D1; D2: the production environment and `sub` claim were not stated; P1-P8), MERGE on #33.
  - deepseek-v4-pro: CHANGES on #1015 (1: the merge hold; 3: a lost password over an initialised volume; 2, 4-6 proposals), MERGE on #33. Two earlier calls spent all 65,536 output tokens reasoning and returned empty answers; they are recorded as failed calls. A third call with a focused diff-only prompt answered.
- **Chair dispositions:**
  - the gated first-install path;
  - the production-environment and `sub` documentation, plus a post-merge production preflight as a delivery condition;
  - refusing a lost password over a volume, a docker error or a project-name override;
  - openssl validation of the TLS material;
  - `/api/health` 404 and the `x-middleware-subrequest` strip;
  - `inherit_errexit`, grep status, and export/indented lines;
  - the per-hostname origin-pull API calls and the 400 check;
  - rotation and documentation fixes;
  - `retainOnDelete`;
  - three proposals declined with reasons.
- **Rounds:**
  - **arb-tq1009-r1** (2 rounds):
    - round 1: claude-opus REVISE on M-1, R-1, R-12 and R-13; deepseek REVISE on R-6. All five were adopted word for word.
    - round 2: claude-opus REVISE on R-5 (two checks had no fixture). Escalated at the round limit; option (b), add the fixtures, was chosen under the standing authority.
  - **arb-tq1009-r2** (1 round, at `85f00a1`): claude-opus and claude-sonnet REVISE on R-5 (no well-formed expired CA; PKCS#8 asserted only by its exit status) and R-13 (the pass count). Escalated, and option (b) was chosen again.
  - **arb-tq1009-r3** (1 round, at `77a7b63`): unanimous ACCEPT on all 15 candidates.
  - The accounting log records both extensions with the standing authority quoted.
- **Review before push** (toquorum CLAUDE.md): nine independent claude-opus-5-5 passes. Every defect they found is fixed. The amended commits are disclosed in R-13: `acc6cdb` became `85f00a1`, and `0916871` became `77a7b63`.
- **Chair checks at the heads** (Node 26.15.0), all passed with no blocking result from `prepare_review.py`:
  - every `scripts/*.test.mjs` and the four render `--check` scripts;
  - the Access and proxy unit tests, and typecheck;
  - the infra tests and `tsc`;
  - the NEXT base-to-head check.
  - A mutation of every renderer check fails a test, except the grep read-error branch.
- **Not verified:** any deploy, any apply, nginx on a real VM, a live Access token and the hosted actionlint run. Nothing was deployed or applied.
- **Delivery conditions:**
  - #1015 merges only after the #1010 production release is done (it is stopped at its preflight: P3 backup unit, P4 MinIO version), and only when no deploy is queued or running;
  - after merge, a production `preflight_only` run is recorded on #1009;
  - after the first release that contains #1015, production upload, sign-link, webhook and memory checks are recorded on #1009.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T17:08:43.481097+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T17:08:48.656548+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T17:08:50.883995+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1015 MAY merge at exact head 77a7b63a42387df5349041c42cd40ab2f57b9f91 and verJSON/toquorum-infra#33 MAY merge at exact head a37db34d4aef78b457ce4a9ae424c99469a4a6d2. Every discovery finding (claude-opus D1, P1-P5; claude-sonnet D1, D2, P1-P8; deepseek-v4-pro 1-6), recorded at toquorum 48403b0 / infra eae799e, is resolved or dispositioned as C-1 and R-1..R-13 state, with R-1, R-6, R-12 and R-13 as revised in arb-tq1009-r1 revision 2 and R-5 and R-13 as stated here (R-12's post-merge production check is a delivery condition recorded on #1009 and does not gate the merge), and the changes 48403b0..77a7b63 and eae799e..a37db34 introduce no new defect
- **C-1:** Direction (all three members): no traced path makes a nonprod deploy touch production. A release (workflow_call, no inputs) resolves to environment production, group deploy-dev-production and DEPLOY_TARGET production; the Confirm step runs before auth and refuses a target whose GCP_PROJECT, DEPLOY_TARGET or GCP_DEPLOY_SA disagree; every compute call names --project, and a WIF fallback fails the staging-bucket owner check; production builds with its old command. The trust model (VM firewall to Cloudflare ranges, per-hostname origin pulls, the app verifying the Access JWT with RS256, issuer, audience, exp and iat) and the renderer's quoting and atomic writes were judged sound; toquorum-infra#33's one-binding-per-secret grant meets least privilege (MERGE from all three)
- **R-1:** First nonprod deploy (claude-opus D1, claude-sonnet D1): on the empty VM the pre-deploy guard died (no running MinIO, no container to hold, no stack to back up). deploy-guard.sh now skips its hold, object count and backup only when FIRST_INSTALL_ALLOWED=true, which deploy-dev.yml sets from env.DEPLOY_TARGET == 'nonprod' alone, and only when no toquorum-* container (running or not) and neither data volume exists; any container or volume keeps the normal checks, and a docker failure stops before fresh_vm runs. Tests: production with an empty VM is still refused, the nonprod first install passes with no hold or backup, and each single container or volume defeats it; DEPLOY.md documents the first install and the down -v reset after a failed one
- **R-2:** Production now runs in a GitHub environment (claude-sonnet D2; deepseek-v4-pro 2; claude-opus P1): the release and production dispatches run in environment production, which GitHub creates on first use with no rules (no production or nonprod environment exists today, read via the API); the OIDC sub claim becomes repo:verJSON/toquorum:environment:production, and neither the federation condition (repository_id, owner id, event_name, ref, workflow_ref) nor the deployer binding (attribute.repository_id) reads sub. D-191 and DEPLOY.md now state both effects and that protecting production would also hold release deploys. Delivery condition: after merge and before the next release, a production preflight_only dispatch is run and recorded on toquorum#1009
- **R-3:** Merge hold (deepseek-v4-pro 1): #1015 changes the production deploy path, so it merges only after the #1010 production release is done (currently stopped at its preflight: backup unit failing, MinIO newer than pinned) and only when no deploy is queued or running, because the production concurrency group is renamed deploy-dev-production. This is a delivery condition of M-1, not a code defect; toquorum-infra#33 has no hold and changes nothing until a credentialed pulumi up
- **R-4:** Lost password over an initialised volume (deepseek-v4-pro 3): when .env has no real Postgres or MinIO password but that data volume exists, the renderer now stops instead of writing Secret Manager's value; docker volume ls failing stops it too, and a COMPOSE_PROJECT_NAME override is refused because the volume names assume the pinned name toquorum (docker-compose.yml name: toquorum). A differing real value was already refused
- **R-5:** TLS material validated before writing (claude-opus P3, claude-sonnet P2; coverage per arb-tq1009-r1 and -r2 dissent): the renderer checks with openssl that the origin certificate and the origin-pull CA parse and are unexpired, the certificate covers nonprod.toquorum.com, the key is not encrypted and its public key matches the certificate's; ENCRYPTED PRIVATE KEY blocks are refused by the PEM kind. Tests use real openssl-generated material and assert the refusing check's own message where several checks could refuse: a mismatched key, a PKCS#8 encrypted key (PEM-kind message), a traditional PEM-encrypted RSA key (unencrypted-key message), a certificate for another host, an expired but well-formed origin certificate and an expired origin-pull CA certificate with basicConstraints CA:TRUE (each valid only in 2020; expiry messages), a malformed CA, a too-short secret (length message) and a COMPOSE_PROJECT_NAME line (its own message); each leaves .env and the TLS directory untouched. The chair mutated each of the renderer's checks (project, VM project, team domain, AUD, length, charset, PEM kind, key-kind regex, both expiry checks, CA parse, host, encrypted key, key match, password differs, volume refusal, docker error, project-name override, reload marker, seeding off) and each mutation fails the contract test; the only check without a test of its own is the .env grep read-error branch, which a read error in current() reaches first. A notBefore in the future is not checked
- **R-6:** Health route and subrequest header through Cloudflare (claude-sonnet P1, P3): the nonprod 443 server returns 404 for /api/health (the app's Access exemption now only serves the loopback :80 check) and sets x-middleware-subrequest to empty on every proxied request; the contract test pins both
- **R-7:** Renderer robustness (claude-sonnet P4; deepseek-v4-pro 6): shopt -s inherit_errexit; the .env filter treats only grep's exit 1 as expected and dies on a read error; export-style, indented and spaced KEY = value lines are read and replaced like plain ones (quotes are not stripped, so a quoted password reads as different and is refused, the safe direction)
- **R-8:** Per-hostname origin pulls are an API step (claude-opus P4): DEPLOY.md gives the two Cloudflare API calls (upload the client certificate and key to origin_tls_client_auth/hostnames/certificates, then enable it for nonprod.toquorum.com), warns that the zone-level toggle would undo the layer, and gives the check: on the VM without a client certificate nginx answers HTTP 400, so the curl must print 400 (corrected after a code-review pass found the first wording expected a handshake failure)
- **R-9:** Documentation accuracy (claude-sonnet P5, P6): rotation is now exact (Postgres: ALTER ROLE, then the same value in .env and Secret Manager, then deploy, with the downtime window stated; MinIO reads its root credentials from its environment at start, so .env and Secret Manager change together); DEPLOY.md step 1 merges toquorum-infra#33 before the pulumi up; F-051 says the nonprod target is prepared, not yet deployed; the PR body names #33 as the companion PR and #32 as its issue; and, as docs/README.md asks on every deploy or infra change, docs/DEPLOYMENT.md (section 4) and docs/INFRASTRUCTURE.md record both GCP targets (the chair's preparation check found these missing)
- **R-10:** Certificate secrets kept on delete (claude-opus P2, claude-sonnet P8): the three Pulumi-created certificate containers set retainOnDelete, so removing an entry or destroying the stack never deletes the operator's versions; a test pins it and docs/nonprod.md says so
- **R-11:** Declined with reasons (claude-opus P5; deepseek-v4-pro 4, 5): (a) more Confirm-step checks: every remaining fallback already fails closed (a production WIF provider fails the nonprod staging-bucket owner check or cannot impersonate the nonprod account; compute calls name the project); (b) nonprod nginx keeps production's client_max_body_size 12m for parity, while proxyClientMaxBodySize only has to exceed the server-action limit so the proxy never truncates first; (c) the runtime-secret list follows stack-policy's rule that every non-legacy project is isolated: the secrets are looked up in the stack's own project, so another isolated project fails its apply loudly rather than reading toquorum-nonprod's
- **R-12:** Post-merge production behaviour (claude-sonnet P7): the proxy now runs on every production route and buffers bodies up to 26mb (nginx still caps at 12m). These are first exercised by the first production release that contains #1015. After that deploy, the delivery owner checks production upload, sign-link and webhook paths and app memory, and records the result on #1009. Neither #1010's smoke nor the R-2 preflight covers them. This is a delivery condition recorded on #1009; it does not gate the merge
- **R-13:** Review before push (toquorum CLAUDE.md code-reviewer rule): nine independent claude-opus-5-5 passes. Before the first push, passes 1-3 found 7 and 4 defects and then none; pass 4 on the rebase onto #1014 found none; pass 5 on the board-fix delta found the origin-pull check wording; pass 6 on the volume guard found a docker error read as no volume, hard-coded volume names (docker-compose.yml pins name: toquorum, so the names hold) and indented lines; all were fixed; pass 7 found no defects; its two suggestions (refuse COMPOSE_PROJECT_NAME, assert the refused status) were then adopted without a further reviewer pass and are reviewed by this board; pass 8 on the two new test fixtures found that the test did not assert which check refused each one, now asserted (the RSA key generation and non-interactive openssl calls it asked about were confirmed); pass 9 on the arb-tq1009-r2 fixture delta found no defect and noted that the expired origin-pull CA was not a CA certificate (now generated with basicConstraints CA:TRUE and keyCertSign) and that the short-secret case lacked a message assertion (now added); the commit was amended from 0916871 to this head for those two

## Ballots

- **arb-tq1009-r1, round 1** (slate `d00b9d440a7cfb9efbfcfa89d854869b62de74d86003732d1c614f7282b67e28`):
  - claude-sonnet: ACCEPT ×15.
  - deepseek: ACCEPT ×14, REVISE R-6.
  - claude-opus: ACCEPT ×11, REVISE M-1, R-1, R-12 and R-13.
  - The chair adopted all five corrections verbatim.
  - Response SHA-256: claude-opus `2f32a9473812b0bcf60ecc0fbbe836120751ba91cc0a2a3e92298cdd3432e4fb`, claude-sonnet `c0a1a712b5aa3de5df96ce8d10df9c416babb8911d4607cc977acc9e788b4dae`, deepseek `7521e0c86e6ff11e4a139abb162903deb94cf1ececa3be94e1c1abdd4b9665f3`.
- **arb-tq1009-r1, round 2** (slate `fb4615657d8509fc369d02f9b3c35510493bb524eedd2b7cc6e8bde4ec76958b`):
  - claude-sonnet and deepseek: ACCEPT ×15.
  - claude-opus: ACCEPT ×14, REVISE R-5.
  - Escalated at the round limit; option (b) was chosen.
  - Response SHA-256: claude-opus `732c893d898fe0e57f05ac9bbeb72c651e9f6888a7d39ec1034c5744e669c6e4`, claude-sonnet `e2c46a842c8be85197adc475967050793d12bbd6615acd8b0d6f138f12577f90`, deepseek `3b9e2f09e158c14b7d0f203011ae0dd975ed88b5c711461ec6f60bc1d1699ca4`.
- **arb-tq1009-r2** (slate `63cd87073d2cc9acddd2e25ebb1611eb5468a614efdf793d3cdaa89bebc369c8`, head `85f00a1`):
  - deepseek: ACCEPT ×15.
  - claude-opus and claude-sonnet: ACCEPT ×13, REVISE R-5 and R-13.
  - Escalated; option (b) was chosen.
  - Response SHA-256: claude-opus `209241233b139394c66035c960e8bf88ddd5930d3793f9537ef87f93d317e68e`, claude-sonnet `820c392b951d40697f048f13d1296c66199ea40e1c494eec5f3183f3751952c8`, deepseek `7730cdb153695f14d7560d1c80b4bb46b8201c3eb356cae271c9fec98084e1e0`.
- **arb-tq1009-r3** (slate `d7d5a7c50f8ffd8dd86db6670b33161a6b3f01e6c48e081d94ec8b1008b28411`): claude-opus ACCEPT ×15, claude-sonnet ACCEPT ×15, deepseek ACCEPT ×15.
  - Response SHA-256: claude-opus `48b4371d9b1192a62e70566b1a595f7e5a5139681a40625bd49abedaeb409192`, claude-sonnet `f6192714d272fbeb9f1dbcae63b9b188698b46d6ccf57621cda72b3a09cac6f3`, deepseek `687bd35086effd6fc889850e47d89ed95ee1902a0f32b8184402583cfd44e480`.
- **Dissent records:**
  - Every REVISE is recorded in its run's RUN.sqlite: `adopted` in r1 round 1, `escalated` at each round limit.
  - Each escalation names the decision owner, lists options (a)-(c) with the recommendation, and quotes the standing authority verbatim.
  - Correction: the two escalation texts and the extension request say "14 candidates"; the slate has 15. The vote tallies above are counted from the recorded ballots.

## Delivery conditions

1. **toquorum#1015 merges only after two things:**
   - the #1010 production release is done (it is stopped at its preflight: P3, the nightly backup unit; P4, the MinIO version);
   - no deploy is queued or running, because the production concurrency group is renamed `deploy-dev-production`.
2. **After merge, before the next release:** a production `preflight_only` dispatch is run and recorded on toquorum#1009.
3. **After the first production release that contains #1015:** production upload, sign-link and webhook paths, and app memory, are checked and recorded on toquorum#1009.
4. **toquorum-infra#33** takes effect only at a credentialed `pulumi up` of the nonprod stack. The order is in `deploy/DEPLOY.md`.

## Process accounting

The decision's log covers all three runs:
- 15 substantive calls by counted members and 2 retries; 2 calls failed (the two empty DeepSeek discovery answers);
- 6,282,822 input and 357,646 output tokens, as reported by the providers;
- 3,394 s of accounted call time;
- 32 actionable findings;
- two `extend` entries, each quoting the standing authority.

The log does not include the nine independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

One finding.
- **The problem:** DeepSeek's discovery call twice spent its whole 65,536-token output budget reasoning over a ~155 KB and a ~105 KB inline prompt, and returned an empty answer. A ~45 KB diff-only prompt with an explicit reasoning-budget note answered.
- **Proposal** (for a separate change to the board tooling, not adopted here):
  - the DeepSeek member gains a cap on reasoning or output;
  - inline material is kept near 50 KB, with full files left to the members that can read the snapshot.

No other schema change is indicated. Every REVISE carried an exact correction, and the chained runs kept each head change under fresh ballots.

## Files (`/home/aiciv/arb-runs/cto-editor/tq1009-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`, `extend*.json`
- Discovery and reviewer passes: discovery envelopes and `cr*-report.md`
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `ledger-r2.json`, `r2/`, `r3/`, `packet*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts and ballots
- Results: `submit-*.json`, `r3/validate.json`, `RUN.sqlite`, `r2/RUN.sqlite`, `r3/RUN.sqlite`, `citation-digest.txt`
- This record.
