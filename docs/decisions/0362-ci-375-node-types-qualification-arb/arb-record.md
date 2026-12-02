# GitLab mirror Node declaration qualification — CI #375

[PR #375](https://github.com/verJSON/verjson-ci/pull/375). Run `arb-verjson-ci-375-2958f05-20261202` reviewed exact head `2958f05b54e316a98b16845aedb2f80d319dd7a2` against current main `7ec72c89d7b6e83d5b5ce604a6d34fcd9196870e`, with fresh Renovate parent `7519257f278f385d93117836d018070e53b1d35b`. The complete three-file delta changes only the isolated GitLab mirror declaration pin/lock entry and its own patch fragment.

## Decision

All three fresh, verified frontier models independently accepted C1 in original round 1 of a maximum of 3. The adopted v3 validator exited 0 with APPROVED, board_consensus true and run_state_verified true. There is no dissent, no unverified vote, no fallback, and no additional architectural delivery condition. An empty validator conditions array does not satisfy or waive the normal protected delivery gates.

```canonical-slate-json
{"balloted_slate_sha256":"f200260c784062b5b64b573e53c0380384bffb6caafd5c7e726c4118b91152fa","base":"7ec72c89d7b6e83d5b5ce604a6d34fcd9196870e","delta_sha256":"4db18926360c4c37c71723b9d97a2338e26642dfd809aafc087f312c18904b42","head":"2958f05b54e316a98b16845aedb2f80d319dd7a2","ledger_sha256":"5a7a614b16a93998717814d0fe887f873746aa5ce56c634eb2efe55d857bc724","packet_sha256":"9de1d6c58911ff2a9caf9c7784124f2dcb002effb16fce5ffddb6d75ed28e5a6","pr":"VerJSON/verjson-ci#375","run_id":"arb-verjson-ci-375-2958f05-20261202","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gemini-4-neon":"ACCEPT","gpt-6.2-astra":"ACCEPT"}}
```

## Source alignment and verification

The [manifest](https://github.com/verJSON/verjson-ci/blob/2958f05b54e316a98b16845aedb2f80d319dd7a2/pulumi/gitlab-mirror/package.json#L15) and [lock entry](https://github.com/verJSON/verjson-ci/blob/2958f05b54e316a98b16845aedb2f80d319dd7a2/pulumi/gitlab-mirror/package-lock.json#L729) pin @types/node 24.19.4 instead of 24.19.2. Structural comparison confirms only the root pin plus that entry's version, public npm tarball URL and SHA-512 integrity change. Runtime/provider/compiler dependencies, transitive resolutions and the undici-types range are unchanged. The public registry receipt matches version/URL/integrity; this is integrity consistency, not independent publisher-signature authentication.

The actual candidate's isolated cached install acquired 128 packages without downloads and verified installed @types/node 24.19.4. Node 24.22.2 / npm 11.21.3 ran the unchanged [strict TypeScript configuration](https://github.com/verJSON/verjson-ci/blob/2958f05b54e316a98b16845aedb2f80d319dd7a2/pulumi/gitlab-mirror/tsconfig.json#L6) and all 10 Pulumi mock tests in a private network namespace: 10 passed, 0 failed, 0 skipped. No consumer adapter or new mirror test was needed. The retained ignored working install had older declarations and was not used as candidate evidence. Independent install disabled lifecycle scripts; the author's separate public clean-install receipt and unchanged protobufjs postinstall advisory were kept separate.

The [patch fragment](https://github.com/verJSON/verjson-ci/blob/2958f05b54e316a98b16845aedb2f80d319dd7a2/NEXT/2026-12-02-issue-7519257f27-node-types-for-gitlab-mirror.md#L8) truthfully names that toolchain, build and mocked coverage. Pinned changelog engine 8dc790bd5adcf61a6e290fbd24b67111ca79e214 (SHA-256 3608007e6f8f3cf002ab7f2e0752da4013c750c5e16ebce117aa173708085225) refused the fragmentless bot head, then accepted candidate check-pr/validate. Generated contracts and whitespace checks passed. A second, independently executed disposable remoteless release reproduced tree`e61adc9f3c47bdb6e8d4b51d9b5784c140ccfc26`, its release commit and annotated v3.0.1 tag. Only the selected snapshot and aggregate changed and the selected fragment was consumed. The fixture was discarded; no source tag or public release was created.

## Chair verification and boundaries

All independent assessments found alignment, without an implementation defect or testable compiler hypothesis. Chair verification checked exact source lines, structural lock scope and direct execution receipts before circulating the same peer findings and synthesis. The [branch-protection/deploy-key dependency](https://github.com/verJSON/verjson-ci/blob/2958f05b54e316a98b16845aedb2f80d319dd7a2/pulumi/gitlab-mirror/src/mirror.ts#L137) and [mock assertion](https://github.com/verJSON/verjson-ci/blob/2958f05b54e316a98b16845aedb2f80d319dd7a2/pulumi/gitlab-mirror/test/pulumi-mirror.test.mjs#L108) support the unchanged ordering claim. Provider configuration, wildcard protected refs, token exclusion and fail-closed outputs remain mocked local evidence.

The complete critical source delta and bounded consumer files, immutable pins/hashes, six small relevant policy excerpts and actual verification receipts were common to all members before peer findings. The unchanged ref-policy implementation was not printed; it was compiled by the unchanged strict project and exercised by five supplied ref-policy tests. No omitted changed code, new live runtime path or real GitLab enforcement was claimed. No speculative follow-up issue or canonical policy change was warranted.

## Members and communication contract

- OpenAI: `gpt-6.2-astra` — ACCEPT.
- Anthropic: `claude-opus-5-5` — ACCEPT.
- Google/Antigravity: `gemini-4-neon` (requested explicit xhigh route) — ACCEPT.

Fresh native discovery/roster verified Claude. The existing source-qualified explicit proxy adapter separately verified each counted actual model through successful structured metadata at discovery probe, assessment and ballot. Requested aliases alone were not counted as identity; metadata and the consistency ledger are not cryptographic provider or per-agent attestations. The existing pinned fork 52532d8f service, explicit routes and three-provider team-coding pool were unchanged. No account, key or credential was enrolled or issued.

The canonical ratified v3 communication contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`, adopted through [agents #558](https://github.com/verJSON/verjson-agents/pull/558#issuecomment-7163523808). It matched the immutable canonical adoption registry at agents 68fb7d7. All assessment and ballot calls succeeded with matching model metadata; all original raw ballots were recorded and bound before submission. No ballot was edited, repaired, retried or substituted; no charter mutation, round-budget reset or new run occurred. Only one of the original three rounds was used. No schema/adoption change is indicated by this run.

## Delivery authority and remaining gates

This approval concerns source alignment only. Fresh exact-head hosted heavy CI and release-age admission, refreshed native prerequisites, the landed ADR 0309 archive, preceding citation review, exact-head ADR 0202 receipt posted last, readiness, applicable protected approvals, a fresh-main assert-mergeable-head exit 0 printing true, and SHA-matched squash remain required. Bot-head results do not transfer. Failure-only monitoring is not a green expectation or hosted qualification.

The board does not merge or clear any hold. It authorizes no real GitLab/Pulumi operation, provisioning, public release, workflow/policy change, credential issuance, account enrollment, network or access change. Root app tests and live provider behavior were not executed or qualified here. The pre-push review and frontiers assessed source; shared-account publication proves timing, not distinct per-agent identity.

## Standards grounding

The [frozen work-start anchor](https://github.com/verJSON/verjson-ci/pull/375#issuecomment-7336843068) was independently refetched and verified eligible with zero gaps. Catalog `bb94a8c83eb48c4e84b46d4910a6394f598f2337`; all 22 source pins and the original manifest are bound to the charter. Six selected sources were hydrated with the installed resolver and checked byte-for-byte against their immutable work-start pins and full content hashes; unrelated later catalog-manifest observations did not replace the frozen source context.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 3a68a6e3bbab45f03ad35dd8989e1d687966f32c8967ed244ed8ae7e53c0ba18 (resolver-manifest-v1)
- binding_sha256: 6c49af4fe0e1bf74ce7f69ced1e62e83a9d3c8e9b7d346cb4d0801862d75c0c5 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T06:17:13Z
- baseline_observed_at: 2026-12-02T06:17:02Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@b708b4f3ef2bcce97dd227b0fc2be307b7129bb9:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
