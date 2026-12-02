# Selected review read failure in merge admission

Architecture Review Board run arb-2338-7c403a6 reviewed the four-file change at 7c403a6feca0c665493817ed0f121cdd42c6e992 against 32f1875b831e5751fb8f9664d2b837ea5ce0a531 in [PR #2338](https://github.com/verJSON/.github/pull/2338). VerJSON maintainers retain authority over protected delivery.

## Decision

C1 received three ACCEPT votes on revision 1. Ledger v3 validation returned APPROVED with board consensus, verified run state, clear delivery conditions for this change, and zero dissent.

```canonical-slate-json
{"balloted_slate_sha256":"573dac938d864b941771d126fbe93a19fc5680767715bfb0419ae4dc9fdead1d","base":"32f1875b831e5751fb8f9664d2b837ea5ce0a531","delta_sha256":"3da3268a251edd7cfef1b3a591fc3d81181c5c6d1565c7c0e384860605f5ed3f","head":"7c403a6feca0c665493817ed0f121cdd42c6e992","ledger_sha256":"93d39d71a9256d66dfc65249de7dae1852885d84e7b8b3a6e6eb9722efdc4c28","packet_sha256":"d80677d3a740fac2a174bb51e32a2593954ff92fc51907b99175f211709f51af","pr":"VerJSON/.github#2338","run_id":"arb-2338-7c403a6","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"}}
```

## Reviewed behavior

An unsuccessful API re-fetch of the selected review leaves the receipt unanswered. The helper returns 3 and Gate R reports an evaluation fault (1). An observed edited, withdrawn or mismatched receipt still returns refusal (Gate R 6). Both paths prevent admission. The terminal workflow blocks on a failed verifier, and the producer leaves a fault in progress without recording a reusable refusal. [Helper and readback](https://github.com/verJSON/.github/blob/7c403a6feca0c665493817ed0f121cdd42c6e992/scripts/ci-gate/independent-review-receipt.sh#L100) · [Gate R](https://github.com/verJSON/.github/blob/7c403a6feca0c665493817ed0f121cdd42c6e992/scripts/assert-mergeable-head.sh#L1092) · [Producer](https://github.com/verJSON/.github/blob/7c403a6feca0c665493817ed0f121cdd42c6e992/scripts/ci-gate/merge-admission.sh#L94)

## Votes

- gpt-6.2-astra — ACCEPT. A failed selected-review re-fetch now exits 3, which Gate R maps to exit 1. The producer withholds admission without recording a reusable refusal, and the terminal stops before authorization. A successful read showing an invalid receipt still yields Gate R exit 6. The targeted 502 regression confirms the distinction.
- claude-opus-5-5 — ACCEPT. The full diff changes exactly one runtime line: independent-review-receipt.sh:101 now exits 3 instead of 1 when gh api cannot re-fetch the selected review. The other changes are comments, a test stub, a regression case, an ADR correction and a NEXT fragment. Both execution consumers still fail closed. In assert-mergeable-head.sh:1100, status 3 maps to fault 1 and unknown statuses also map to fault 1, so the change cannot turn a fault into a pass or a refusal. In ai-privileged-merge.yml:525-531 the verifier runs under set -euo pipefail, so any nonzero status fails the step before authorized=true is written. In merge-admission.sh:94 only assertion exits 3/4/5/6 write a refusal record; exit 1 exits 0 with no record, so a failed read leaves no reusable refusal. Observed refusals are unchanged: a readable review that fails the jq check (edited, dismissed, wrong head, wrong login or marker) still exits 1 and becomes Gate R 6 (lines 111-113). A superseding later verdict also still exits 1, and listing and permission failures keep their existing status 3. The base comment's rationale, that a deleted review answers the read like a server error, does not need refusal semantics. A deleted or vanished review drops out of the next listing, so a retried sweep reselects and either refuses or admits on observed state rather than looping. The RED excerpt shows the new case failing with rc=6 and the exact re-fetch diagnostic before the fix, and the HARDEN report shows it passing afterwards. The fixture injects HTTP 502 only for id 82, and reset_env clears the new switch, so no other case is contaminated. The runtime scan shows no other execution consumer that interprets exit 1 versus 3: the fingerprint script hashes the verifier and arb-consensus-citation only documents the shared exit codes. The new verifier comment, the ADR 0257 correction and the docs runbook ('Gate R read/evaluation failures exit 1') agree. No new admission authority or refusal allowlist is introduced. Hosted qualification and the zero-exit-but-invalid-payload classification are correctly scoped out to #2325 and are not claimed here. No blocking defect, and no outstanding evidence is required for this implementation before delivery.
- grok-4.7-build — ACCEPT. The only behavioral edit changes a failed selected-review re-fetch from verifier exit 1 to exit 3. Existing Gate R mapping sends 3 to assertion 1 and a successful read of an edited, withdrawn, or mismatched receipt to assertion 6; the producer records refusals only for 3|4|5|6, so fault 1 stays unrecorded and nonadmitting; terminal set -e blocks either status. The new 502 fixture and prior RED rc=6 match that split. Persistent 404 and zero-exit content failures stay separate under #2325.

Each counted model supplied a successful structured served-model response at probe, independent assessment, and ballot. These provider claims are noncryptographic. The same checked source packet and revision were supplied to all voters. The local native discovery roster had no verified responders.

## Verification and scope

The checked packet binds excerpts to immutable Git revisions. An independent hardening run reported 75 Gate R, 71 terminal, 44 producer, 59 fingerprint and 23 workflow cases passing. These are local source and fixture results. Hosted behavior remains unverified. Other citation, rule-reading, pagination and digest work remains open under [#2325](https://github.com/verJSON/.github/issues/2325). The final fix-head comparison found an empty delta at 7c403a6feca0c665493817ed0f121cdd42c6e992. No authorization, allowlist or rollout change was adjudicated.

The adopted ledger v3 manifest is e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75. Source identities, common revision, conditions and all ballot hashes were preserved. The verified shared-account work-start anchor establishes publication timing, without per-agent identity attestation. [Work-start anchor](https://github.com/verJSON/.github/issues/2325#issuecomment-7333875095)

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: e37c5325772a4a54807dc5f61d218b6901b3337ca39ca603a9ae19afdf311579 (resolver-manifest-v1)
- binding_sha256: 21fb718e90218d7bdfc68f2eed88a8026afe7d5fbcd4f6048f1699fa43c718dd (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T03:26:03Z
- baseline_observed_at: 2026-12-02T03:25:54Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@32f1875b831e5751fb8f9664d2b837ea5ce0a531:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
