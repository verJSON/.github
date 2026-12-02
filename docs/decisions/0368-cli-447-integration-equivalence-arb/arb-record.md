# PR #447 — exact-head integration/equivalence consensus, delivery conditions pending

[PR #447](https://github.com/verJSON/verjson-cli/pull/447), issue [#429](https://github.com/verJSON/verjson-cli/issues/429), parent [#417](https://github.com/verJSON/verjson-cli/issues/417). Run `arb-verjson-cli-447-31c15db-20261202` reviews head `31c15db694531753cc1a9a796f7a53adfe789471`, tree `3e83951f6918dd5d29b76eda35abb7cfced99d6c`. This is a fresh review of the merge of previously conditional head `792d514acab2bdbe2b707f8c60bfa90e00ed7743` and admitted main `9f0e7d7603d115645ca550679d3c2f24fdce87cb`. Prior votes are not carried to this head.

## Decision and unfulfilled gates

The adopted-v3 official report is **APPROVED**, `board_consensus=true`, `run_state_verified=true`. Every first formal ballot accepts F1/F2 with **APPROVED_WITH_CONSTRAINTS**. Official record (3/3), submit and state-backed validator exit **0**. This is source integration/equivalence consensus; it does not clear delivery.

**All 12 inherited runtime conditions remain pending verbatim. Two additional exact-head admission conditions are also pending, for 14 total. `delivery_conditions_clear=false`; `next_action=RUN_VERIFICATION`.** No condition was dropped, deduplicated, collapsed, marked verified or retargeted. None supplies `target_stage`; no stage was invented. Exact timing remains in each original `remediation_track`.

This child record grants no live backup, physical persistence/power-loss, native verifier/OpenBao/Docker, restore/recovery, independent custody, initialization, cutover, release, deployment, credential issuance, account enrollment, access or network clearance. Custody remains **NOT_READY**; #429/#417 remain open. The parent retains every archive, attestation, citation, receipt, readiness, platform-review and merge gate. Any code-only promotion interpretation must preserve the conditions below, including both exact-head admission conditions.

## Exact integration scope and source evidence

The source merge has parents `792d514acab2bdbe2b707f8c60bfa90e00ed7743` and `9f0e7d7603d115645ca550679d3c2f24fdce87cb`. The independent normalization review classified all 390 tracked paths: 42 snapshot-owned paths match the prior head, 18 incoming-only paths match admitted main, 328 unaffected paths match their common base, one shared generated ADR index is the exact row union, and one new normalization log is accurate. The 18 separately recorded snapshot runtime/test/ADR byte hashes were independently rechecked against immutable Git objects for this board. The integration introduces no new snapshot behavior.

The prior fixes remain the same: F1 synchronizes the held retry directory after storage qualification and before SSH, preserving pending bytes on sync failure ([source](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/src/secrets/openbao-snapshot-upload.ts#L208), [regression](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/tests/secrets-openbao-snapshot.test.ts#L815)). F2 retains bounded request/output/EOF/exit handling in one original deadline, non-reaping identity checks, owned-group retirement before reap and fail-closed unavailable identity ([executor](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/src/secrets/openbao-snapshot-drill-adapter.ts#L321), [identity/cleanup](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/src/secrets/openbao-snapshot-drill-adapter.ts#L374), [tests](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/tests/secrets-openbao-drill.test.ts#L909)). It is a trusted pinned verifier same-group contract, not general hostile-process containment.

Integration-owned content is the generator-owned [ADR index](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/docs/decisions/README.md#L15) retaining ADR 0053 and admitted-main ADR 0051, plus the accurate [normalization log](https://github.com/verJSON/verjson-cli/blob/31c15db694531753cc1a9a796f7a53adfe789471/NEXT/2026-12-02-issue-20261202T132600Z-normalize-snapshot-main-context.md#L8). The prior conditional decision remains tied to its original head; this new review does not rewrite it.

The charter retains ledger `base` `996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c` as a prior-terminal implementation delta baseline, **not** the current PR merge-base. The actual current PR merge-base is admitted main `9f0e7d7603d115645ca550679d3c2f24fdce87cb`. The publication companion's `base` `792d514acab2bdbe2b707f8c60bfa90e00ed7743` explicitly means the integration-parent comparison. All three distinct diff roles and hashes are preserved below.

The identical formal-ballot prompt was **57,570 bytes**, below a fail-fast 60,000-byte limit. It carried the full charter/slate, 18 bounded source snippets, exact source pins, selected pinned standards excerpts, immutable evidence hashes and all 12 inherited conditions. The official citation-packet check passed. No model executed tools or independently reran the suites. Saved normalization logs were independently hash-matched: 2117/2117 and 48/48 tests, zero failed/skipped; build/lint/typecheck/repo/index/changelog checks passed as recorded. Those are preserved test receipts, not new execution by this board. Two earlier isolated exact-image fixtures exited before HTTP; their cause remains unproved, they were removed, and no image/server/transport qualification is claimed.

## Membership, votes and budget

| Actual observed model | F1-FIX | F2-FIX | Formal status |
| --- | --- | --- | --- |
| gpt-6.2-astra | ACCEPT | ACCEPT | APPROVED_WITH_CONSTRAINTS |
| claude-opus-5-5 | ACCEPT | ACCEPT | APPROVED_WITH_CONSTRAINTS |
| gemini-4-neon | ACCEPT | ACCEPT | APPROVED_WITH_CONSTRAINTS |

Fresh native `discover_providers.py probe` and `roster` ran; the existing parent-qualified private CLI adapter also freshly probed all three chartered providers. Counted actual identities came from successful structured native upstream model, finish, usage and response metadata, never requested aliases. This evidence is noncryptographic. The common standards anchor is [the unedited work-start comment](https://github.com/verJSON/verjson-cli/pull/447#issuecomment-7347807556); it independently verifies baseline eligibility with no gaps, subject to the shared GitHub account timing caveat.

Owner call07f79749 authorized at most two additional scoped rounds after five preserved reservations: total ceiling seven. This run reserved and completed one round, so **6/7 total are reserved and one authorized round is unused**. There was no budget reset, ballot repair, automatic retry or reuse of old votes. Three initial assessments independently accepted both candidates with no implementation finding; all three first formal ballots were then recorded unchanged.

## Pending conditions — exact original wording

### 1. openai / F1-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Retry and receiver storage, transport and recipient custody

**vulnerability:** The modeled sync failures establish ordering, not persistence across power loss, durable receiver publication or recovery after a lost ACK.

**remediation_track:** Keep live publication gated on qualified backing at both ends, independent destination and recipient custody, and representative reboot, power-loss and ACK-loss drills.

### 2. openai / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Verifier enrollment and native restore evidence

**vulnerability:** The gateway checks the reply protocol, not the truth of the proof. Group cleanup covers a trusted pinned verifier and its same-group helpers, not a hostile process sandbox.

**remediation_track:** Qualify actual grants, pinned providers and independent restore-completion evidence against the exact OpenBao image and isolated target.

### 3. openai / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Physical recovery, custody and operational authorization

**vulnerability:** Fixture evidence does not establish all-writer fences, recovered-realm custody, transfer and expansion bounds, or SSH, container, tmpfs and scratch cleanup on real infrastructure.

**remediation_track:** Keep custody keys NOT_READY. Require qualified exports and fences, the scoped custody ceremony, and isolated both-source recovery, replay and cleanup drills. This ballot grants no live backup, restore, initialization, cutover, release, deployment, access expansion or credential issuance.

### 4. anthropic / F1-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Retry-directory durability on real backing storage

**vulnerability:** The fsync ordering is shown only by fixture-injected failures. Real persistence of pending.upload across reboot or power loss on the qualified retry filesystem is unproved, and no durable-backing or provider qualification is inferred.

**remediation_track:** Integration qualification on the enrolled retry storage with crash and power-loss evidence before any live backup clearance (remaining_constraints: storage persistence).

### 5. anthropic / F1-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Off-host publication, ACK loss and receiver custody

**vulnerability:** The SSH destination, receiver backing, recipient custody, ACK-loss recovery and fixed 300s transfer bounds have no real integration evidence. Custody keys are NOT_READY.

**remediation_track:** Separate live qualification and custody ceremony. This vote grants no init, cutover, release, deploy or production credential clearance.

### 6. anthropic / F1-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Exact-head integration equivalence binding

**vulnerability:** Equivalence of the snapshot implementation, test and ADR bytes to 792d, and of admitted main files to 9f0e7d, rests on the supplied independent receipt and saved logs. This member did not recompute them, and the suites were not rerun for this board. Any further commit, rebase or regeneration invalidates this approval.

**remediation_track:** Merge admission must bind to head 31c15db694531753cc1a9a796f7a53adfe789471 and tree 3e83951f6918dd5d29b76eda35abb7cfced99d6c with a valid exact-head independent-review receipt per merge-admission ADR 0257. Any head change requires a fresh delta review, and the generated ADR index must pass the repository index check at the merged head.

### 7. anthropic / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Real verifier process-group retirement

**vulnerability:** Retirement of a pipe-closed helper with real SIGKILL is shown by default only through mocks. Real-process evidence for the helper depends on the opt-in VERJSON_TEST_ISOLATED_PROOF bwrap path. The independent review created no real processes and sent no signals.

**remediation_track:** Before qualification, run the opt-in isolated real-process proof cases in a recorded CI or operator receipt bound to the exact head.

### 8. anthropic / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Session-escaping or hostile verifier helpers

**vulnerability:** killpg covers only the owned same-session group. A helper that calls setsid or setpgid can outlive the proof. This is not claimed as a general process sandbox.

**remediation_track:** Rely on the pinned, root-owned, digest-checked verifier enrollment. Any hostile-process containment needs a separate ADR. It is not part of this fix.

### 9. anthropic / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Native restore completion and custody

**vulnerability:** The exact OpenBao image, the native restore-completion verifier, the scoped recovered-realm ceremony, the source grants and verifiers, the all-writer exports and fences, and the isolated retrieve, restore, auto-unseal, replay and cleanup drills are all unqualified. Custody keys are NOT_READY.

**remediation_track:** Separate live and custody qualification under ADR 0053. #429 and #417 remain open. This vote authorizes no backup, restore, migration cutover, access expansion, release or deploy.

### 10. anthropic / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Exact-head integration equivalence binding

**vulnerability:** Equivalence of the drill adapter, drill tests and the ADR 0053 body (number normalization only) to 792d and the authorized core rests on the supplied independent receipt and saved logs. This member did not recompute them, and the suites were not rerun for this board. Any further commit, rebase or regeneration invalidates this approval.

**remediation_track:** Merge admission must bind to head 31c15db694531753cc1a9a796f7a53adfe789471 and tree 3e83951f6918dd5d29b76eda35abb7cfced99d6c with a valid exact-head independent-review receipt per merge-admission ADR 0257. Any head change requires a fresh delta review.

### 11. google / F1-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Retry directory and off-host receiver storage durability

**vulnerability:** Fixture-level os.fsync mocking does not prove real filesystem durability across reboot or power loss, nor durable destination/receiver backing and ACK-loss behavior under representative workloads and compressed expansion/300s transfer bounds.

**remediation_track:** Complete real integration and host-level persistence, ACK-loss, and transfer-bound qualification against target storage and receiver backing under #429/#417 before enabling live snapshot publication.

### 12. google / F1-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Custody, source grants, and production authorization

**vulnerability:** Custody keys remain NOT_READY and actual source grants, destination/receiver/recipient custody, and live backup/cutover gates are unqualified.

**remediation_track:** Keep live backup, initialization, cutover, release, and deployment blocked until separate custody readiness, source grant enrollment, and live qualification gates are satisfied under #429/#417.

### 13. google / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Independent native verifier, host process/signal behavior, and Docker/tmpfs cleanup

**vulnerability:** Mocked Popen/waitid/killpg and fixture drills do not qualify an exact OpenBao image, real Docker/tmpfs/scratch cleanup, independently qualified native restore-completion verifiers, or live host process/signal teardown; defensive cleanup covers only trusted pinned verifiers' same-group helpers, not hostile session escape.

**remediation_track:** Qualify pinned verifier programs, exact OpenBao image behavior, independently verified native restore completion evidence, and isolated host/Docker retrieval, restore, auto-unseal, replay, and cleanup drills for both sources under #429/#417.

### 14. google / F2-FIX — pending

**status:** `pending`; **target_stage:** ABSENT (none supplied or assigned).

**scope:** Recovery custody, revocation exports, and cutover authorization

**vulnerability:** Custody keys remain NOT_READY; scoped recovered-realm ceremony, qualified pinned-provider profiles, and all-writer/verjson-access revocation exports and fences remain unqualified.

**remediation_track:** Maintain hard blocks on main initialization, recovery cutover, credential issuance, release, and production deployment until separate custody, scoped ceremony, and live recovery qualification gates close under #429/#417.

## Communication-contract assessment and preparation limits

The adopted ledger-v3 executable contract and protections were unchanged. The initial Anthropic feedback was complete fenced JSON; it was read as advisory feedback only, preserved unchanged and never converted into a ballot or retried for style. Every first formal ballot was strict bare JSON and passed official recording. All 12 inherited conditions were copied without edits and two additional explicit conditions were retained. No communication-contract/schema change is indicated.

Several local preparation/schema assumptions failed loudly before source assessment: the wrong adoption source path, stale engineering-standard excerpt bytes and descriptive source roles outside the allowed schema. These setup failures were preserved and corrected using the actual installed ledger-adoption contract, fresh hydrated policy bytes and schema-allowed roles. They are not product rejection evidence, independent findings, passing checks or extra model votes. The first successful official init was the sole new reservation.

## Publication companion and immutable provenance

This publication companion is separate from the balloted v3 ledger. Its digest is SHA-256 of its exact single UTF-8 JSON line without terminating newline: `ce05d2bd391a735bab4e97d3668b27571e7576baa9722a9eb264a477d602693a`. The balloted slate digest remains `863ad6649b0723f31d2cbdde536e5bf21544215154afd6fad6da272a3686d831`. It binds the untouched formal ledger, checker packet identity, raw source/citation bytes, three explicitly named comparison diffs, SQLite state, budget chain, validator, raw ballots and condition audit. Archival cannot add a decision, retire conditions or grant live authority.

```canonical-slate-json
{"actual_models_observed_noncryptographic":{"anthropic":"claude-opus-5-5","google":"gemini-4-neon","openai":"gpt-6.2-astra"},"actual_pr_merge_base":"9f0e7d7603d115645ca550679d3c2f24fdce87cb","adapter_probes":3,"additional_exact_head_admission_conditions":2,"admitted_main":"9f0e7d7603d115645ca550679d3c2f24fdce87cb","ballot_schema_version":3,"balloted_slate_sha256":"863ad6649b0723f31d2cbdde536e5bf21544215154afd6fad6da272a3686d831","base":"792d514acab2bdbe2b707f8c60bfa90e00ed7743","base_role":"integration-parent baseline for unchanged snapshot implementation; separate from ledger delta baseline and PR merge-base","board_consensus":true,"budget_chain_sha256":"0041f4b66119b70de0b3e49c73f35031a8ad4f786c5545e10b852dbd5defb861","budget_sha256":"652ad6f59bc0370df35479b1f408c7e89c5060351013359664ece6c571ea0f96","citation_packet_raw_sha256":"e543548f123c9ff318bc4c9a877056018fd709b34429a4c78edc2057f70a2c0b","condition_preservation_sha256":"fdd5afffb6cca6d8466cb99a1268c86b61fb130fe82cd73c754271f932e9c58c","custody":"NOT_READY","delivery_conditions":[{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"openai","remediation_track":"Keep live publication gated on qualified backing at both ends, independent destination and recipient custody, and representative reboot, power-loss and ACK-loss drills.","scope":"Retry and receiver storage, transport and recipient custody","status":"pending","vulnerability":"The modeled sync failures establish ordering, not persistence across power loss, durable receiver publication or recovery after a lost ACK."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"openai","remediation_track":"Qualify actual grants, pinned providers and independent restore-completion evidence against the exact OpenBao image and isolated target.","scope":"Verifier enrollment and native restore evidence","status":"pending","vulnerability":"The gateway checks the reply protocol, not the truth of the proof. Group cleanup covers a trusted pinned verifier and its same-group helpers, not a hostile process sandbox."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"openai","remediation_track":"Keep custody keys NOT_READY. Require qualified exports and fences, the scoped custody ceremony, and isolated both-source recovery, replay and cleanup drills. This ballot grants no live backup, restore, initialization, cutover, release, deployment, access expansion or credential issuance.","scope":"Physical recovery, custody and operational authorization","status":"pending","vulnerability":"Fixture evidence does not establish all-writer fences, recovered-realm custody, transfer and expansion bounds, or SSH, container, tmpfs and scratch cleanup on real infrastructure."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Integration qualification on the enrolled retry storage with crash and power-loss evidence before any live backup clearance (remaining_constraints: storage persistence).","scope":"Retry-directory durability on real backing storage","status":"pending","vulnerability":"The fsync ordering is shown only by fixture-injected failures. Real persistence of pending.upload across reboot or power loss on the qualified retry filesystem is unproved, and no durable-backing or provider qualification is inferred."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Separate live qualification and custody ceremony. This vote grants no init, cutover, release, deploy or production credential clearance.","scope":"Off-host publication, ACK loss and receiver custody","status":"pending","vulnerability":"The SSH destination, receiver backing, recipient custody, ACK-loss recovery and fixed 300s transfer bounds have no real integration evidence. Custody keys are NOT_READY."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Merge admission must bind to head 31c15db694531753cc1a9a796f7a53adfe789471 and tree 3e83951f6918dd5d29b76eda35abb7cfced99d6c with a valid exact-head independent-review receipt per merge-admission ADR 0257. Any head change requires a fresh delta review, and the generated ADR index must pass the repository index check at the merged head.","scope":"Exact-head integration equivalence binding","status":"pending","vulnerability":"Equivalence of the snapshot implementation, test and ADR bytes to 792d, and of admitted main files to 9f0e7d, rests on the supplied independent receipt and saved logs. This member did not recompute them, and the suites were not rerun for this board. Any further commit, rebase or regeneration invalidates this approval."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Before qualification, run the opt-in isolated real-process proof cases in a recorded CI or operator receipt bound to the exact head.","scope":"Real verifier process-group retirement","status":"pending","vulnerability":"Retirement of a pipe-closed helper with real SIGKILL is shown by default only through mocks. Real-process evidence for the helper depends on the opt-in VERJSON_TEST_ISOLATED_PROOF bwrap path. The independent review created no real processes and sent no signals."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Rely on the pinned, root-owned, digest-checked verifier enrollment. Any hostile-process containment needs a separate ADR. It is not part of this fix.","scope":"Session-escaping or hostile verifier helpers","status":"pending","vulnerability":"killpg covers only the owned same-session group. A helper that calls setsid or setpgid can outlive the proof. This is not claimed as a general process sandbox."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Separate live and custody qualification under ADR 0053. #429 and #417 remain open. This vote authorizes no backup, restore, migration cutover, access expansion, release or deploy.","scope":"Native restore completion and custody","status":"pending","vulnerability":"The exact OpenBao image, the native restore-completion verifier, the scoped recovered-realm ceremony, the source grants and verifiers, the all-writer exports and fences, and the isolated retrieve, restore, auto-unseal, replay and cleanup drills are all unqualified. Custody keys are NOT_READY."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Merge admission must bind to head 31c15db694531753cc1a9a796f7a53adfe789471 and tree 3e83951f6918dd5d29b76eda35abb7cfced99d6c with a valid exact-head independent-review receipt per merge-admission ADR 0257. Any head change requires a fresh delta review.","scope":"Exact-head integration equivalence binding","status":"pending","vulnerability":"Equivalence of the drill adapter, drill tests and the ADR 0053 body (number normalization only) to 792d and the authorized core rests on the supplied independent receipt and saved logs. This member did not recompute them, and the suites were not rerun for this board. Any further commit, rebase or regeneration invalidates this approval."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Complete real integration and host-level persistence, ACK-loss, and transfer-bound qualification against target storage and receiver backing under #429/#417 before enabling live snapshot publication.","scope":"Retry directory and off-host receiver storage durability","status":"pending","vulnerability":"Fixture-level os.fsync mocking does not prove real filesystem durability across reboot or power loss, nor durable destination/receiver backing and ACK-loss behavior under representative workloads and compressed expansion/300s transfer bounds."},{"candidate_id":"F1-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Keep live backup, initialization, cutover, release, and deployment blocked until separate custody readiness, source grant enrollment, and live qualification gates are satisfied under #429/#417.","scope":"Custody, source grants, and production authorization","status":"pending","vulnerability":"Custody keys remain NOT_READY and actual source grants, destination/receiver/recipient custody, and live backup/cutover gates are unqualified."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Qualify pinned verifier programs, exact OpenBao image behavior, independently verified native restore completion evidence, and isolated host/Docker retrieval, restore, auto-unseal, replay, and cleanup drills for both sources under #429/#417.","scope":"Independent native verifier, host process/signal behavior, and Docker/tmpfs cleanup","status":"pending","vulnerability":"Mocked Popen/waitid/killpg and fixture drills do not qualify an exact OpenBao image, real Docker/tmpfs/scratch cleanup, independently qualified native restore-completion verifiers, or live host process/signal teardown; defensive cleanup covers only trusted pinned verifiers' same-group helpers, not hostile session escape."},{"candidate_id":"F2-FIX","kind":"environmental_constraint","member_id":"google","remediation_track":"Maintain hard blocks on main initialization, recovery cutover, credential issuance, release, and production deployment until separate custody, scoped ceremony, and live recovery qualification gates close under #429/#417.","scope":"Recovery custody, revocation exports, and cutover authorization","status":"pending","vulnerability":"Custody keys remain NOT_READY; scoped recovered-realm ceremony, qualified pinned-provider profiles, and all-writer/verjson-access revocation exports and fences remain unqualified."}],"delivery_conditions_clear":false,"final_round_manifest_sha256":"dcbd7f1618b684e7b00fbbd1a5cf6ac987061cf6983b203b832bd9579fc728c4","formal_ballot_calls":3,"formal_ballot_retries":0,"formal_ballot_statuses":{"anthropic":{"F1-FIX":"APPROVED_WITH_CONSTRAINTS","F2-FIX":"APPROVED_WITH_CONSTRAINTS"},"google":{"F1-FIX":"APPROVED_WITH_CONSTRAINTS","F2-FIX":"APPROVED_WITH_CONSTRAINTS"},"openai":{"F1-FIX":"APPROVED_WITH_CONSTRAINTS","F2-FIX":"APPROVED_WITH_CONSTRAINTS"}},"head":"31c15db694531753cc1a9a796f7a53adfe789471","human_ratification":"not asserted by this child model-consensus record","inherited_conditions_preserved_verbatim":12,"initial_assessment_calls":3,"issue":429,"ledger_delta_baseline":"996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c","ledger_sha256":"8aff18260468bf8d4e8dfc26b8fbef46be07313d8c613a7df69e7f3dbff834b4","native_discovery_probes":1,"next_action":"RUN_VERIFICATION","official_validator_status":"APPROVED","packet_sha256":"e543548f123c9ff318bc4c9a877056018fd709b34429a4c78edc2057f70a2c0b","parent_issue":417,"pr":"verJSON/verjson-cli#447","prior_rounds_reserved":5,"production_qualification":false,"publication_companion_is_not_balloted_ledger":true,"raw_formal_ballot_sha256":{"anthropic":"cfd72638132c9b82feebed86fcb197d3ec47d8bd291f8b8e6b4af99af4e84bfe","google":"c978417e8924490c177c8fbc557c69c6a01bc20590fcd5d2acfdc56cfcd426a2","openai":"1037f60ff68f9137828a0a8d0a8f8231e4b525d646272e7d9931ce16e42a5e3f"},"release_deploy_credential_issuance_clearance":false,"repository":"verJSON/verjson-cli","review_kind":"Exact-head integration/equivalence delta only; prior conditional implementation retained","reviewed_diff_hashes":{"admitted-main-to-head":{"base":"9f0e7d7603d115645ca550679d3c2f24fdce87cb","head":"31c15db694531753cc1a9a796f7a53adfe789471","sha256":"bec30f009a21905f4fe7e7fe51d37f664667f9a86f59e82eb567ad553f1fe15d"},"integration-parent-to-head":{"base":"792d514acab2bdbe2b707f8c60bfa90e00ed7743","head":"31c15db694531753cc1a9a796f7a53adfe789471","sha256":"ce9a65743c90aacb4c37de82f467123fbef3a4a45f23d0c26e0dbda2a6fc45c9"},"prior-terminal-ledger-base-to-head":{"base":"996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c","head":"31c15db694531753cc1a9a796f7a53adfe789471","sha256":"f8e90b461499d11b250105aacacb5c2500112491a6f3d4ffe720879814e38875"}},"run_id":"arb-verjson-cli-447-31c15db-20261202","run_state_verified":true,"source_packet_sha256":"58d6e2dea8c23aa0043ee65e098eaece44b029a21661d81a4720afa67cd28dc0","state_sha256":"324b204827c1845b5864451a613af8281c39ef724e3b68dfea991178ef01abc8","status":"APPROVED_WITH_CONSTRAINTS","target_stage_presence":"ABSENT in all14 original compatibility constraints; none invented","this_run_rounds_reserved":1,"total_reserved_rounds":6,"total_round_cap":7,"tree":"3e83951f6918dd5d29b76eda35abb7cfced99d6c","unused_authorized_rounds":1,"validation_sha256":"cf8953b2cd24b71a3e0d421bdf0746b80f30997e01bbffa9a7b8149aa9e28e0a","votes":{"anthropic":"ACCEPT","google":"ACCEPT","openai":"ACCEPT"}}
```

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: f2b41e3ee6a05ee8064e927c44c8eb5a10f767dd279fe59e328aa898d2498c21 (resolver-manifest-v1)
- binding_sha256: b185de306ae5c28b7191885340bb62d8f68bcf194b50788cb9dbfd8ba0a74997 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T13:59:43Z
- baseline_observed_at: 2026-12-02T13:59:18Z
- sources:
  - engineering-standards VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ce68242b69ad2988b056501026d5ac99f72229ce:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
