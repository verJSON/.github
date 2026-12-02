# PR #447 — F1/F2 source-delta consensus with all delivery conditions pending

[PR #447](https://github.com/verJSON/verjson-cli/pull/447), issue [#429](https://github.com/verJSON/verjson-cli/issues/429), parent [#417](https://github.com/verJSON/verjson-cli/issues/417). Run `arb-verjson-cli-447-792d514-20261202` reviewed exact source `792d514acab2bdbe2b707f8c60bfa90e00ed7743` against the actual v3 ledger baseline `996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c` (the prior terminal implementation). This is the reviewed delta baseline, not a claim about the current PR merge-base.

## Decision and unfulfilled gates

The official adopted-v3 report is **APPROVED**, `board_consensus=true`, `run_state_verified=true`; every first formal ballot says **APPROVED_WITH_CONSTRAINTS** and accepts F1/F2. Official record (all three), submit, and state-backed validator exit **0**. This is advisory source-fix consensus with constraints, not unconditional source or delivery clearance.

**All 12 delivery conditions below remain pending. `delivery_conditions_clear=false`; `next_action=RUN_VERIFICATION`.** No condition has been deduplicated, collapsed, retargeted or marked verified. The original compatibility conditions have no `target_stage` field: its absence is preserved; each exact timing requirement remains in `remediation_track`.

This record does not clear live backup, host behavior, physical persistence/power loss, native verifier/OpenBao/Docker behavior, actual restore/recovery, independent custody, release, deployment, credential issuance, account enrollment or access/network expansion. Custody remains **NOT_READY**. The source fixes and advisory consensus do not close #429/#417 or authorize production activity. Existing review, owner, ruleset, evidence and runtime gates remain. Any code-only promotion interpretation belongs to the authenticated parent and must preserve every actual condition below; this record grants no broader clearance.

## Exact reviewed scope and evidence boundaries

F1 synchronizes the held retry directory after storage qualification and before SSH when sending retained framed ciphertext; failures retain pending bytes and make no SSH attempt. See [upload ordering](https://github.com/verJSON/verjson-cli/blob/792d514acab2bdbe2b707f8c60bfa90e00ed7743/src/secrets/openbao-snapshot-upload.ts#L208) and [failure regression](https://github.com/verJSON/verjson-cli/blob/792d514acab2bdbe2b707f8c60bfa90e00ed7743/tests/secrets-openbao-snapshot.test.ts#L815).

F2 bounds request delivery, proof output, EOF and child exit under the existing monotonic deadline; holds verifier identity non-reapingly, retires its owned group before reap, and accepts only an exact successful reply plus successful bounded cleanup. It reserves cleanup within the original deadline and refuses unavailable identity without signaling an unverified numeric group. See [proof executor](https://github.com/verJSON/verjson-cli/blob/792d514acab2bdbe2b707f8c60bfa90e00ed7743/src/secrets/openbao-snapshot-drill-adapter.ts#L321), [identity and signal ordering](https://github.com/verJSON/verjson-cli/blob/792d514acab2bdbe2b707f8c60bfa90e00ed7743/src/secrets/openbao-snapshot-drill-adapter.ts#L374), and [cleanup regression controls](https://github.com/verJSON/verjson-cli/blob/792d514acab2bdbe2b707f8c60bfa90e00ed7743/tests/secrets-openbao-drill.test.ts#L909). The contract is a trusted pinned verifier with helpers remaining in its owned group; no general hostile-process/session-escape sandbox claim is made.

The common explicit formal-ballot prompt was **59,796 bytes**, identical for all three first formal calls, with a fail-fast 60,000-byte bound. It carried the complete material charter/slate and bounded immutable source packet. Source snippets and all changed runtime/test new-side hunks were checked against immutable Git bytes; the official packet checker returned exit0. Prior local fixtures and separate independent cleanup evidence establish only their modeled/isolated behavior, never live/provider/custody qualification. The final board ran no new live or recovery tests.

## Formal member ballots and identity limits

| Structured served model observed | F1-FIX | F2-FIX | Raw vote status |
|---|---|---|---|
| gpt-6.2-astra | ACCEPT | ACCEPT | APPROVED_WITH_CONSTRAINTS |
| claude-opus-5-5 | ACCEPT | ACCEPT | APPROVED_WITH_CONSTRAINTS |
| gemini-4-neon | ACCEPT | ACCEPT | APPROVED_WITH_CONSTRAINTS |

Actual model names and complete finish metadata were observed through the qualified adapter. These are noncryptographic structured upstream/source observations, not provider attestation, requested-alias inference, human approval, or per-agent GitHub identity. Each bare-JSON formal raw ballot echoes the exact revision/slate, passed the official recorder unchanged, and retains all condition fields exactly. No initial opinion counted as a formal vote; no ballot was repaired, fence-stripped or recalled.

## Pending delivery conditions — all 12, verbatim

These are copied in their original order from the validated formal conditions. `scope`, `vulnerability` and `remediation_track` strings are verbatim. Status is pending for every entry. No target stage has been invented.

### 1. openai / F1-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Retry and receiver storage, transport and recipient custody

**vulnerability:** The modeled sync failures establish ordering, not persistence across power loss, durable receiver publication or recovery after a lost ACK.

**remediation_track:** Keep live publication gated on qualified backing at both ends, independent destination and recipient custody, and representative reboot, power-loss and ACK-loss drills.

### 2. openai / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Verifier enrollment and native restore evidence

**vulnerability:** The gateway checks the reply protocol, not the truth of the proof. Group cleanup covers a trusted pinned verifier and its same-group helpers, not a hostile process sandbox.

**remediation_track:** Qualify actual grants, pinned providers and independent restore-completion evidence against the exact OpenBao image and isolated target.

### 3. openai / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Physical recovery, custody and operational authorization

**vulnerability:** Fixture evidence does not establish all-writer fences, recovered-realm custody, transfer and expansion bounds, or SSH, container, tmpfs and scratch cleanup on real infrastructure.

**remediation_track:** Keep custody keys NOT_READY. Require qualified exports and fences, the scoped custody ceremony, and isolated both-source recovery, replay and cleanup drills. This ballot grants no live backup, restore, initialization, cutover, release, deployment, access expansion or credential issuance.

### 4. anthropic / F1-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Retry-directory durability on real backing storage

**vulnerability:** The fsync ordering is shown only by fixture-injected failures. Real persistence of pending.upload across reboot or power loss on the qualified retry filesystem is unproved, and no durable-backing or provider qualification is inferred.

**remediation_track:** Integration qualification on the enrolled retry storage with crash and power-loss evidence before any live backup clearance (remaining_constraints: storage persistence).

### 5. anthropic / F1-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Off-host publication, ACK loss and receiver custody

**vulnerability:** The SSH destination, receiver backing, recipient custody, ACK-loss recovery and fixed 300s transfer bounds have no real integration evidence. Custody keys are NOT_READY.

**remediation_track:** Separate live qualification and custody ceremony. This vote grants no init, cutover, release, deploy or production credential clearance.

### 6. anthropic / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Real verifier process-group retirement

**vulnerability:** Retirement of a pipe-closed helper with real SIGKILL is shown by default only through mocks. Real-process evidence for the helper depends on the opt-in VERJSON_TEST_ISOLATED_PROOF bwrap path. The independent review created no real processes and sent no signals.

**remediation_track:** Before qualification, run the opt-in isolated real-process proof cases in a recorded CI or operator receipt bound to the exact head.

### 7. anthropic / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Session-escaping or hostile verifier helpers

**vulnerability:** killpg covers only the owned same-session group. A helper that calls setsid or setpgid can outlive the proof. This is not claimed as a general process sandbox.

**remediation_track:** Rely on the pinned, root-owned, digest-checked verifier enrollment. Any hostile-process containment needs a separate ADR. It is not part of this fix.

### 8. anthropic / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Native restore completion and custody

**vulnerability:** The exact OpenBao image, the native restore-completion verifier, the scoped recovered-realm ceremony, the source grants and verifiers, the all-writer exports and fences, and the isolated retrieve, restore, auto-unseal, replay and cleanup drills are all unqualified. Custody keys are NOT_READY.

**remediation_track:** Separate live and custody qualification under ADR 0053. #429 and #417 remain open. This vote authorizes no backup, restore, migration cutover, access expansion, release or deploy.

### 9. google / F1-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Retry directory and off-host receiver storage durability

**vulnerability:** Fixture-level os.fsync mocking does not prove real filesystem durability across reboot or power loss, nor durable destination/receiver backing and ACK-loss behavior under representative workloads and compressed expansion/300s transfer bounds.

**remediation_track:** Complete real integration and host-level persistence, ACK-loss, and transfer-bound qualification against target storage and receiver backing under #429/#417 before enabling live snapshot publication.

### 10. google / F1-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Custody, source grants, and production authorization

**vulnerability:** Custody keys remain NOT_READY and actual source grants, destination/receiver/recipient custody, and live backup/cutover gates are unqualified.

**remediation_track:** Keep live backup, initialization, cutover, release, and deployment blocked until separate custody readiness, source grant enrollment, and live qualification gates are satisfied under #429/#417.

### 11. google / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Independent native verifier, host process/signal behavior, and Docker/tmpfs cleanup

**vulnerability:** Mocked Popen/waitid/killpg and fixture drills do not qualify an exact OpenBao image, real Docker/tmpfs/scratch cleanup, independently qualified native restore-completion verifiers, or live host process/signal teardown; defensive cleanup covers only trusted pinned verifiers' same-group helpers, not hostile session escape.

**remediation_track:** Qualify pinned verifier programs, exact OpenBao image behavior, independently verified native restore completion evidence, and isolated host/Docker retrieval, restore, auto-unseal, replay, and cleanup drills for both sources under #429/#417.

### 12. google / F2-FIX — pending

**status:** `pending` · **target_stage:** ABSENT (not supplied; none assigned)

**scope:** Recovery custody, revocation exports, and cutover authorization

**vulnerability:** Custody keys remain NOT_READY; scoped recovered-realm ceremony, qualified pinned-provider profiles, and all-writer/verjson-access revocation exports and fences remain unqualified.

**remediation_track:** Maintain hard blocks on main initialization, recovery cutover, credential issuance, release, and production deployment until separate custody, scoped ceremony, and live recovery qualification gates close under #429/#417.

## Budget, failed initial style checks and stage adjudication

The original three reserved rounds, the stopped first additional round and this final reserved round remain counted: **5/5 total; 0 remaining**. The current-source phase used **10 model calls: 3 probes, 4 initial-assessment calls, 3 first formal ballots**. There was one unnecessary, explicitly parent-authorized same-prompt assessment re-request; no automatic retry or formal-ballot retry.

Both local strict bare-JSON style checks on complete fenced Anthropic initial source assessments remain **FAILED** and preserved. The chair incorrectly applied that local initial-feedback expectation as if it were the governing ballot contract, causing the unnecessary re-request. The parent read the actual charter and installed protocol and adjudicated that strict bare JSON governs **formal ballots**, not initial source-feedback markup. The initial feedback was read only as advisory as returned: neither body was repaired or canonicalized into a response file, no assessment was converted to a ballot, no assessment opinion counted as a vote, and both raw byte digests remain intact.

Before the first formal ballot, the exact SQLite and frozen manifest were checkpointed read-only. The same still-open round1/MAX1 state then resumed for its first formal ballots: **no reset, rename, new state, reinitialization, new round, source/membership/slate change or budget reset**. All three formal raw ballots were strict and passed official record; legitimate submit and state-backed validation completed the same round. Historical stopped/style-check artifacts remain rather than being rewritten. The adopted v3 ballot contract and platform safeguards were unmodified; this was stage correction, not a bypass of an automatic approval rejection.

## Publication companion and immutable provenance

The publication companion below is separate from the balloted v3 ledger. Its digest is SHA-256 of its exact single UTF-8 JSON line without terminating newline: `fbebb814717db391686776f41d07ad49429ba951c9cf9384ca52a2378a1fef88`. The approved v3 **balloted slate** digest remains `ca5890c4ba0d84c31790a89aac6e0e1f3c58d7c2002e93559619f3f884856f4f`. The companion binds the untouched ledger, checker-reported packet identity, raw citation/source packet bytes, complete reviewed base-to-head diff, final SQLite, budget chain, validator and formal raw responses. Archival introduces no new decision, condition, human identity claim or live clearance.

```canonical-slate-json
{"actual_models_observed_noncryptographic":{"anthropic":"claude-opus-5-5","google":"gemini-4-neon","openai":"gpt-6.2-astra"},"ballot_schema_version":3,"balloted_slate_sha256":"ca5890c4ba0d84c31790a89aac6e0e1f3c58d7c2002e93559619f3f884856f4f","base":"996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c","base_role":"actual v3 ledger baseline: prior terminal implementation; not a claim about current PR merge-base","before_first_ballot_state_sha256":"452803eccd83724f70bf8d0f0d0d3b65a4bbbdf148e4bfe80adbfab1a02b5a13","board_consensus":true,"budget_chain_sha256":"2ab6623ed7fa6523cb47bb25ad4d5378b17a6f63f001c8555274578a22c0facd","budget_sha256":"c91a3bec0ca35127318df22615f5a37bd33e1f4f62e558e53798c4e953cd952e","citation_packet_raw_sha256":"daa31439af4099454d75e8c49ddb2050d99d2698b5bfef734811fdf08902b052","current_source_phase_model_calls":10,"custody":"NOT_READY","delivery_conditions":[{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"openai","remediation_track":"Keep live publication gated on qualified backing at both ends, independent destination and recipient custody, and representative reboot, power-loss and ACK-loss drills.","scope":"Retry and receiver storage, transport and recipient custody","status":"pending","vulnerability":"The modeled sync failures establish ordering, not persistence across power loss, durable receiver publication or recovery after a lost ACK."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"openai","remediation_track":"Qualify actual grants, pinned providers and independent restore-completion evidence against the exact OpenBao image and isolated target.","scope":"Verifier enrollment and native restore evidence","status":"pending","vulnerability":"The gateway checks the reply protocol, not the truth of the proof. Group cleanup covers a trusted pinned verifier and its same-group helpers, not a hostile process sandbox."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"openai","remediation_track":"Keep custody keys NOT_READY. Require qualified exports and fences, the scoped custody ceremony, and isolated both-source recovery, replay and cleanup drills. This ballot grants no live backup, restore, initialization, cutover, release, deployment, access expansion or credential issuance.","scope":"Physical recovery, custody and operational authorization","status":"pending","vulnerability":"Fixture evidence does not establish all-writer fences, recovered-realm custody, transfer and expansion bounds, or SSH, container, tmpfs and scratch cleanup on real infrastructure."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Integration qualification on the enrolled retry storage with crash and power-loss evidence before any live backup clearance (remaining_constraints: storage persistence).","scope":"Retry-directory durability on real backing storage","status":"pending","vulnerability":"The fsync ordering is shown only by fixture-injected failures. Real persistence of pending.upload across reboot or power loss on the qualified retry filesystem is unproved, and no durable-backing or provider qualification is inferred."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Separate live qualification and custody ceremony. This vote grants no init, cutover, release, deploy or production credential clearance.","scope":"Off-host publication, ACK loss and receiver custody","status":"pending","vulnerability":"The SSH destination, receiver backing, recipient custody, ACK-loss recovery and fixed 300s transfer bounds have no real integration evidence. Custody keys are NOT_READY."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Before qualification, run the opt-in isolated real-process proof cases in a recorded CI or operator receipt bound to the exact head.","scope":"Real verifier process-group retirement","status":"pending","vulnerability":"Retirement of a pipe-closed helper with real SIGKILL is shown by default only through mocks. Real-process evidence for the helper depends on the opt-in VERJSON_TEST_ISOLATED_PROOF bwrap path. The independent review created no real processes and sent no signals."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Rely on the pinned, root-owned, digest-checked verifier enrollment. Any hostile-process containment needs a separate ADR. It is not part of this fix.","scope":"Session-escaping or hostile verifier helpers","status":"pending","vulnerability":"killpg covers only the owned same-session group. A helper that calls setsid or setpgid can outlive the proof. This is not claimed as a general process sandbox."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Separate live and custody qualification under ADR 0053. #429 and #417 remain open. This vote authorizes no backup, restore, migration cutover, access expansion, release or deploy.","scope":"Native restore completion and custody","status":"pending","vulnerability":"The exact OpenBao image, the native restore-completion verifier, the scoped recovered-realm ceremony, the source grants and verifiers, the all-writer exports and fences, and the isolated retrieve, restore, auto-unseal, replay and cleanup drills are all unqualified. Custody keys are NOT_READY."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Complete real integration and host-level persistence, ACK-loss, and transfer-bound qualification against target storage and receiver backing under #429/#417 before enabling live snapshot publication.","scope":"Retry directory and off-host receiver storage durability","status":"pending","vulnerability":"Fixture-level os.fsync mocking does not prove real filesystem durability across reboot or power loss, nor durable destination/receiver backing and ACK-loss behavior under representative workloads and compressed expansion/300s transfer bounds."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Keep live backup, initialization, cutover, release, and deployment blocked until separate custody readiness, source grant enrollment, and live qualification gates are satisfied under #429/#417.","scope":"Custody, source grants, and production authorization","status":"pending","vulnerability":"Custody keys remain NOT_READY and actual source grants, destination/receiver/recipient custody, and live backup/cutover gates are unqualified."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Qualify pinned verifier programs, exact OpenBao image behavior, independently verified native restore completion evidence, and isolated host/Docker retrieval, restore, auto-unseal, replay, and cleanup drills for both sources under #429/#417.","scope":"Independent native verifier, host process/signal behavior, and Docker/tmpfs cleanup","status":"pending","vulnerability":"Mocked Popen/waitid/killpg and fixture drills do not qualify an exact OpenBao image, real Docker/tmpfs/scratch cleanup, independently qualified native restore-completion verifiers, or live host process/signal teardown; defensive cleanup covers only trusted pinned verifiers' same-group helpers, not hostile session escape."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Maintain hard blocks on main initialization, recovery cutover, credential issuance, release, and production deployment until separate custody, scoped ceremony, and live recovery qualification gates close under #429/#417.","scope":"Recovery custody, revocation exports, and cutover authorization","status":"pending","vulnerability":"Custody keys remain NOT_READY; scoped recovered-realm ceremony, qualified pinned-provider profiles, and all-writer/verjson-access revocation exports and fences remain unqualified."}],"delivery_conditions_clear":false,"delta_sha256":"9c38c33f95c240cad83662b3a0c8e81c78a7c236d0b2a207817298d4f0992488","final_round_manifest_sha256":"ef6cff954d4f314e5e7df3de17f5d5a6ba302adc43f400bc7f04f2a7bb02a7e9","first_additional_rounds_reserved":1,"formal_ballot_calls":3,"formal_ballot_retries":0,"formal_ballot_statuses":{"anthropic":{"F1-FIX":"APPROVED_WITH_CONSTRAINTS","F2-FIX":"APPROVED_WITH_CONSTRAINTS"},"google":{"F1-FIX":"APPROVED_WITH_CONSTRAINTS","F2-FIX":"APPROVED_WITH_CONSTRAINTS"},"openai":{"F1-FIX":"APPROVED_WITH_CONSTRAINTS","F2-FIX":"APPROVED_WITH_CONSTRAINTS"}},"head":"792d514acab2bdbe2b707f8c60bfa90e00ed7743","host_persistence_native_verifier_recovery_clearance":false,"human_ratification":"not asserted by this model-consensus record","initial_assessment_calls":4,"issue":429,"ledger_sha256":"e883d4740a9c938277c4a62fba4938f9bc2d85bd49874813c600626e0899dcc9","live_backup_clearance":false,"next_action":"RUN_VERIFICATION","official_validator_status":"APPROVED","original_rounds_reserved":3,"packet_sha256":"daa31439af4099454d75e8c49ddb2050d99d2698b5bfef734811fdf08902b052","parent_issue":417,"pr":"verJSON/verjson-cli#447","probes":3,"production_qualification":false,"publication_companion_is_not_balloted_ledger":true,"raw_formal_ballot_sha256":{"anthropic":"a4602ee42357184d717c529b608d2d7f78720b29db2824c73f0537a6bece503b","google":"4b9efafbcd01da88167e5cfc7f4e60de2aabcd2b5afb1dc39d2e2d327d38f022","openai":"706532261a543955364d0819a72d56e93c75b756476ebb063e68a170cde60d54"},"release_deploy_credential_issuance_clearance":false,"remaining_rounds":0,"repository":"verJSON/verjson-cli","review_kind":"F1/F2 exact-source implementation delta plus owned verifier cleanup correction","root_stage_adjudication_sha256":"7350f03b038140a68bf64bdd529e66ee5ebd097554b03debbfde8dff29a0cf35","run_id":"arb-verjson-cli-447-792d514-20261202","run_state_verified":true,"source_packet_sha256":"fb11fd1eac6e10220149c858240e2e32c11392c6626ab8e46043b37980a94357","state_sha256":"6c41b56f18a0829ca40bd38235cd8cd4267da60583fc023a2da308e1e1d3d2d0","status":"APPROVED_WITH_CONSTRAINTS","target_stage_presence":"ABSENT in all12 original compatibility constraints; no target_stage invented","this_final_rounds_reserved":1,"total_reserved_rounds":5,"total_round_cap":5,"validation_sha256":"efbe1062d0019a91a52ddcecedfe4b47c622b2f5b098dea533809ec66a7afa5f","votes":{"anthropic":"ACCEPT","google":"ACCEPT","openai":"ACCEPT"}}
```

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 18d4eb225a91c6ce5b0cfac7f49262952ce051c8a162c836020ca4c99b9cb8f8 (resolver-manifest-v1)
- binding_sha256: 8d32d8b41e45e94143fb196f598ac22535056df260c56efdafe426ce79b54665 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T12:08:28Z
- baseline_observed_at: 2026-12-02T12:07:42Z
- note: Prospective final corrected-source792d review only; shared-account timestamps do not attest individual agent identity.
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
