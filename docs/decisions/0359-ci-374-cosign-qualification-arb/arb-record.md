# Cosign 3.1.6 downstream release qualification

Architecture Review Board `verjson-ci-374-3b26786-20261202` reviewed [PR #374](https://github.com/verJSON/verjson-ci/pull/374) at `3b2678626ea6f52501803c8f9a2014b691081f9c` against `fa4e051c3bf0de61a77e963e03d79415a45ac6d5`. The original Renovate parent `cc684f6fa451365500896c200df309921de41cba` is preserved.

## Citation export metadata correction

This new publication corrects only the exported identifier format. In its canonical fence, `run_id` is the citation-compatible publication identifier `arb-verjson-ci-374-3b26786-20261202`. The `review_run_id` field preserves the original operational review label `verjson-ci-374-3b26786-20261202` used in the original review materials. Neither label is a structural field of the frozen ledger or charter. The SQLite round engine stores the fixed charter and slate digest, not an assigned textual run ID; it is not claimed to have used the publication identifier.

The original unedited publication remains at https://github.com/verJSON/verjson-ci/pull/374#issuecomment-7335648748 with whole-file SHA-256 `45dab1ebeb6185c58e0161464a5071b6b1c44e4fb5c6c6e2156ca2da5ccb8c8b`. Its source head, charter, validated ledger, balloted slate, members, raw ballots, decision and every condition remain unchanged. The publication mapping changes the outer fence digest and this export's whole-file digest; it does not reuse the original gate digest. No model call, review round, approval or ratification was added. Exactly one of the original three rounds was reserved; two remain, without a new state file or budget reset. The canonical fence records the unchanged ledger and charter digests and the original private SQLite state digest.

## Decision

All three independently verified frontier models accepted alignment C1 on common revision 1. The adopted ledger v3 validator exited 0 with board_consensus true, run_state_verified true and zero dissent. Delivery conditions remain pending: delivery_conditions_clear is false, next_action RUN_VERIFICATION. Approval concerns the prepared implementation; it does not lift a release hold or authorize publication.

```canonical-slate-json
{"balloted_slate_sha256":"7f4b2d0d9ae1fc824ddb730a0ed71e54007ffc3826bf4adf16aca946b69b6567","base":"fa4e051c3bf0de61a77e963e03d79415a45ac6d5","delta_sha256":"4c134187a332cf7add3e5b3700ed33294e21897159d412a170d8a69e30b6eda3","head":"3b2678626ea6f52501803c8f9a2014b691081f9c","ledger_sha256":"71d91e5e77509a74a380bcaf4b47d0092e03c9b806d21637b807258e4d304617","original_chair_record_sha256":"45dab1ebeb6185c58e0161464a5071b6b1c44e4fb5c6c6e2156ca2da5ccb8c8b","original_chair_record_url":"https://github.com/verJSON/verjson-ci/pull/374#issuecomment-7335648748","packet_sha256":"4cc69dcc39e1e07a23102c32ad428e954dd097b8bd471fb5629aec91d8a650dd","pr":"VerJSON/verjson-ci#374","review_charter_sha256":"6bfd58e4cdfd27b58e31c70828b6c6bb256a9386b9dd64b47f4ba066065af1a0","review_run_id":"verjson-ci-374-3b26786-20261202","review_run_id_kind":"original operational review label, not an engine-assigned ID","review_state_sha256":"6e1439fcf790ab9734f425c1be026ec0c779ea5b6f936842c6d176b9bc5e102b","run_id":"arb-verjson-ci-374-3b26786-20261202","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gemini-4-neon":"ACCEPT","gpt-6.2-astra":"ACCEPT"}}
```

## Scope and canonical boundary

The diff changes only the two Cosign install-version values in [unified-release.yml](https://github.com/verJSON/verjson-ci/blob/3b2678626ea6f52501803c8f9a2014b691081f9c/.github/workflows/unified-release.yml#L95), from v3.1.4 to v3.1.6, plus its own patch fragment. Installer action SHA, permissions, environments, keyless signing and exact issuer/identity verification, retention and entrypoint release refusal remain unchanged.

The boundary rests on accepted [ADR 0001](https://github.com/verJSON/verjson-ci/blob/3b2678626ea6f52501803c8f9a2014b691081f9c/docs/decisions/0001-canonical-snapshots-and-unified-publication/README.md#L26), not merely a filename outside the generator: canonical snapshots precede the separately dispatched signed multi-endpoint protocol. The actual snapshot CLI calls the model that verifies the existing annotated tag, exact commit and committed notes. Current canonical .github@bca699f5 and adopter verjson-ai@10a8e016 files were independently refetched and hash-compared. The generated library caller stays intact. Later ADR 0062 keeps the quarantined entrypoint publication path held; this patch grants no exception.

## Verification

The executed Linux AMD64 binary SHA-256 318a99ade4156a0c4113aa983b46c0a0830fa7896a096c63121ee47b610a94c6 matched the official release asset and published checksum. Binary v3.1.6 and build commit matched the annotated upstream tag. With networking isolated, the actual binary accepted both signed upstream assets using default policy, the upstream email identity and Google issuer. Wrong identity and altered bytes each failed for the expected reason.

A separate temporary synthetic-key fixture generated a valid v0.3 bundle and verified its digest/signature; that is not production keyless issuance or a team key. The reviewer independently reran 31 Node24.22.2 contract tests and actionlint/ShellCheck. Those contracts use doubles for production argv and policy; actual native verification is separately established by the upstream controls. Canonical changelog negative/positive and disposable release-commit/tag/tree checks were developer-run and inspected. No actual release or live host changed.

## Counted members and adjudication

- gpt-6.2-astra — ACCEPT; structured upstream metadata matched at fresh probe, independent assessment and ballot.
- claude-opus-5-5 — ACCEPT; structured upstream metadata matched at fresh probe, independent assessment and ballot.
- gemini-4-neon — ACCEPT; structured upstream metadata matched at fresh probe, independent assessment and ballot.

The same charter, checked source and digest-bound ballot packet reached every member. Gemini identity derives from preserved native modelVersion qualified against deployed fork52532d8f; all transport identity evidence is noncryptographic. No old vote, alias-only claim, echo or persona counted. The chair supplied the unchanged snapshot dispatcher to close an evidence gap before the first ballot and sharpened private pinpoint citations. NEXT already identifies offline verification and a temporary fixture key; no source wording change was required. Final reviewed-head delta was empty.

## Conditions and authority

Before merge, maintainers must verify the new exact-head hosted checks, required approvals, archive, receipt and merge-head assertion. Stability SUCCESS on the bot parent does not transfer. This board neither grants an admin bypass nor changes review or retention rules.

Before any separately authorized post-hold live activation, verify the pinned installer action download/self-verification and production GitHub OIDC sign/verify under the exact unified-workflow-on-main identity and issuer. Offline upstream Google/email verification does not prove that environment. If incompatible, stop publication for a reviewed rollback or fix. The ADR 0062 hold remains active; no dispatch, production OIDC issuance or external publication is authorized by this record.

The current adopted ledger v3 contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`. Private raw responses, ballot hashes, packet checks and round state preserve identity evidence, uncertainty and dissent; no communication-schema/adoption change is indicated. The owner standing delegation treats validated consensus as ratification within scope while protected delivery remains mandatory.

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
- work_started_at: 2026-12-02T04:54:54Z
- baseline_observed_at: 2026-12-02T04:53:41Z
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
