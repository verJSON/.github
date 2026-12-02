# Mirror and subscriber gateway lockfile qualification

Architecture Review Board `verjson-ci-367-bbb8541-20261202` reviewed [PR #367](https://github.com/verJSON/verjson-ci/pull/367) at `bbb8541f74cd59a5791c6e1565fd09a331424081` against `e771dd47f47409252c6526b73c6e1081ec676ddb`. The original Renovate parent `02cdc78fd4edfa55b0b3e73eca27ad39721ea823` is preserved.

## Citation export metadata correction

This new publication corrects only the exported identifier format. In its canonical fence, `run_id` is the citation-compatible publication identifier `arb-verjson-ci-367-bbb8541-20261202`. The `review_run_id` field preserves the original operational review label `verjson-ci-367-bbb8541-20261202` used in the original review materials. Neither label is a structural field of the frozen ledger or charter. The SQLite round engine stores the fixed charter and slate digest, not an assigned textual run ID; it is not claimed to have used the publication identifier.

The original unedited publication remains at https://github.com/verJSON/verjson-ci/pull/367#issuecomment-7335321525 with whole-file SHA-256 `8d50ba63e1442e1925ecd61cc6f203e43e88ea4a161e4e9bca6efb969db8f9f4`. Its source head, charter, validated ledger, balloted slate, members, raw ballots, decision and every condition remain unchanged. The publication mapping changes the outer fence digest and this export's whole-file digest; it does not reuse the original gate digest. No model call, review round, approval or ratification was added. Exactly one of the original three rounds was reserved; two remain, without a new state file or budget reset. The canonical fence records the unchanged ledger and charter digests and the original private SQLite state digest.

## Decision

All three independently verified frontier models accepted alignment C1 on common revision 1. The adopted ledger v3 validator exited 0 with board_consensus true, run_state_verified true and no dissent. Delivery conditions remain open: delivery_conditions_clear is false and next_action is RUN_VERIFICATION. This is implementation approval with pending delivery constraints, not a merge or deployment receipt.

```canonical-slate-json
{"balloted_slate_sha256":"eb7e38499fe0dae46956fdce7630cef039d7a97cd48de14bd81c2afaf66769cf","base":"e771dd47f47409252c6526b73c6e1081ec676ddb","delta_sha256":"9063d8fc88b65b6997496e8c659c073d0abef7be5876b924ae41a9975ae292d6","head":"bbb8541f74cd59a5791c6e1565fd09a331424081","ledger_sha256":"d3f508e6b746b0732329f4ae6fcd2fba74956d5a6d595c649b62d3d65a9e08e8","original_chair_record_sha256":"8d50ba63e1442e1925ecd61cc6f203e43e88ea4a161e4e9bca6efb969db8f9f4","original_chair_record_url":"https://github.com/verJSON/verjson-ci/pull/367#issuecomment-7335321525","packet_sha256":"4d809743fa2393e33cc00783d877352cf368e9454e1cfd1aa95bc926617dc3a9","pr":"VerJSON/verjson-ci#367","review_charter_sha256":"64540453042a5c90b526916245c980b8dc5021c4c3d3f06dfa8234420566394e","review_run_id":"verjson-ci-367-bbb8541-20261202","review_run_id_kind":"original operational review label, not an engine-assigned ID","review_state_sha256":"9eb2e88bddf27ead8a8a4ce94bab67d7d399da0471918133bb3840f23e9d086e","run_id":"arb-verjson-ci-367-bbb8541-20261202","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gemini-4-neon":"ACCEPT","gpt-6.2-astra":"ACCEPT"}}
```

## Scope and evidence

The complete diff changes two consumer lockfiles and their own patch fragment. [The mirror lock](https://github.com/verJSON/verjson-ci/blob/bbb8541f74cd59a5791c6e1565fd09a331424081/pulumi/gitlab-mirror/package-lock.json#L858) moves cross-spawn 7.0.6 to 7.1.1, above the patched floor of 7.1.0 for critical GHSA-ghv9-86vm-4v8m. Public registry metadata independently matches the SRI of all nine updated pins. Existing private pins and held PR #372 remain unchanged. No source, manifest, workflow, permissions, retention or release-age setting changes.

Independent exact-tree credentialless frozen offline installs passed on actual Node 24.22.2/npm 11.21.3. The mirror build and 10 tests passed; the gateway build and 99 tests passed. The developer separately recorded 2,590 root tests, 13 parity tests and canonical changelog checks. Restored stale checkout modules were excluded from new-lock verification. Private-cache installation is distinct from the separately observed authenticated registry availability. No Windows exploit replay, live host, publication or deployment was exercised.

## Counted votes

- gpt-6.2-astra — ACCEPT; independent probe, assessment and ballot metadata matched.
- claude-opus-5-5 — ACCEPT; independent probe, assessment and ballot metadata matched.
- gemini-4-neon — ACCEPT; independent probe, assessment and ballot metadata matched.

GPT-6.2-astra, Claude Opus 5.5 and Gemini 4 Neon received the same bounded source/evidence and digest-bound ballot packet. Identity is noncryptographic structured upstream evidence, not self-identification or requested aliases. Native Gemini modelVersion preservation was source-qualified against the observed deployed fork 52532d8f. No previous votes were transferred or providers silently substituted.

## Chair adjudication and delivery conditions

Claude identified nonblocking evidence-label and toolchain notes. The stale-installed field is now explicitly labelled as restored checkout data, not the tested trees. Independent registry time-map evidence distinguishes pinned cross-spawn 7.1.1 publication from latest 8.0.0. The issue-less hex fragment ID follows the configured changelog contract; the fragment does not claim independent root-suite reruns. Source remained unchanged; the final exact-head delta recheck was empty.

Renovate stability remains an independent Pending gate despite public publication timestamps. The earlier build-test SUCCESS was a zero-verification placeholder while deferred-ci failed. Real exact-head heavy hosted CI and applicable changelog checks must pass under the actual hosted toolchain; the branch predates the separate main npm upgrade. Exact-head archive, receipt, approvals/ruleset refresh and merge-head assertion remain mandatory. This board waives none of them.

## Communication contract and authority

The current adopted ledger v3 contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`. Raw response hashes, source packet checks and run state are retained privately. The unchanged contract preserved exact model evidence, separate independent assessments, uncertainty and immutable raw ballots; no schema/adoption change is indicated. Maintainers retain protected delivery authority. Validated board consensus is recorded under the owner standing delegation and does not remove platform gates.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 8ca41835c08f78e96101f5029c7311e5ee1deb122e8c7b8593a48cd5bfc147a9 (resolver-manifest-v1)
- binding_sha256: da338cbb1ab39398a097842d87b24a63a80c7904561270fe33581e2caab927b9 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T04:37:43Z
- baseline_observed_at: 2026-12-02T04:37:32Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@bca699f5770d4bf41270295edbe76ef8b50a2331:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
