# Controlled Pulumi preview for verjson-cli-cloud PR 638

Run `arb-cloud-638-5f4cabc-20261202-r1` examined head `5f4cabc09cb8345bd7b33491db45a87fbc78f50b` against main `46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5`. The decision applies to this three-file change and its Pulumi 3.276.0 producer contract. The PR is part of verJSON/verjson-observability#311.

## Decision

The validated version 3 ledger returned `APPROVED` for CLOUD-638, with three ACCEPT votes, verified run state, board consensus, and `delivery_conditions_clear=false`. The outstanding item targets a future Pulumi pin review. The repository owner retains delivery authority under the existing controls.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"fbf9c24d4215e78abc07048afdd7df7e4b09c0c3711671989ab5de7ae809a2f2","base":"46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5","board_consensus":true,"candidate_id":"CLOUD-638","decisions":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"},"delta_sha256":"2615cfc6e424f4d447033e332ad5da02d06ba2c32054104e267710cf1b2e0a3c","head":"5f4cabc09cb8345bd7b33491db45a87fbc78f50b","ledger_sha256":"8940b6cff960b69c9122bc4eba8738074af48bc3542e9bfe0b85b3d02c5eba57","pull_request":638,"repository":"VerJSON/verjson-cli-cloud","revision":1,"run_id":"arb-cloud-638-5f4cabc-20261202-r1","run_state_verified":true,"validator_status":"APPROVED"}
```

The SHA-256 of the single canonical JSON content line, excluding delimiters and newline, is `a106e52ad950b44a078b0bc48d24b6d3b7f908883984f940fa6829f9410c0045`. The balloted ledger slate digest is `fbf9c24d4215e78abc07048afdd7df7e4b09c0c3711671989ab5de7ae809a2f2`. The source packet verified against the primary and baseline commits with digest `62b0c149dc41bc901212f26e43febeb6a1be839050ce83c8fcedc7107783de02`.

## Technical evidence and limits

The child process for controlled preview forces Pulumi's documented streaming JSON setting after inheriting the backend-specific environment. Stack listing retains its prior environment. Deployment revalidation calls the same preview entry point and binds the reviewed receipt before `pulumi up`, which retains its independent backend environment and timeout. On the reviewed head, the four focused preview/deploy unit and CLI suites passed all 48 tests, including inherited `false`, failure classification and diagnostic redaction. [Preview environment](https://github.com/verJSON/verjson-cli-cloud/blob/5f4cabc09cb8345bd7b33491db45a87fbc78f50b/src/pulumi/external-preview.ts#L365) · [Receipt revalidation](https://github.com/verJSON/verjson-cli-cloud/blob/5f4cabc09cb8345bd7b33491db45a87fbc78f50b/src/pulumi/external-deploy.ts#L501) · [Pulumi 3.276.0 declaration](https://github.com/pulumi/pulumi/blob/a4fcfbebd8f7232544eac62176503c6923d931fd/sdk/go/common/env/env.go#L185)

The chair also exercised the installed Pulumi 3.276.0 binary against a throwaway file-backend YAML stack with identical preview arguments. With the flag false it returned one JSON document. With the flag true it emitted six event lines including a create count of one. This directly qualifies the producer format for that binary and fixture. The managed command checks its exact tool version, while a caller injecting a different executable assumes its compatibility.

The author reported a controlled live preview and receipt-gated host deployment, followed by a no-change preview with the caller flag set to false. The chair did not independently rerun that deployment. Merge, deployment authority, arbitrary future Pulumi compatibility and closure of observability#311 remain outside this decision.

## Independent ballots

**gpt-6.2-astra** — ACCEPT. The managed CLI enforces Pulumi 3.276.0. The native preview emitted summaryEvent.resourceChanges with streaming enabled; the regression verifies that only preview overrides an inherited false setting. The change preserves backend selection, suppression flags, diagnostics, inventory and apply environments, and receipt revalidation before apply. Acceptance covers only this head and version; it does not authorize merge or deployment.

**grok-4.7-build** — ACCEPT. Exact-head preview sets the streaming flag after backend env construction, so true wins while stack listing retains the inherited env and apply keeps a separate backend env and timeout. Parser, suppression flags, and receipt revalidation are unchanged. The 3.265.0 fixture is only a stub; registry exact-pin 3.276.0 and the live producer run match summaryEvent.resourceChanges.

- A later Pulumi release can change preview JSON and needs a separate exact-head qualification. Caller-supplied executables still bypass ensurePulumi, as on base, and are outside this review. Owner: VerJSON/verjson-cli-cloud maintainers. Follow-up: Requalify summary-event output before changing the pinned 3.276.0 CLI. (next version-pin review; pending).

**claude-opus-5-5** — ACCEPT. The preview env sets the streaming flag to true after spreading backend env, so it overrides an inherited false. Stack ls and apply keep their own environments, and parser, receipt binding and apply gates are unchanged. ensurePulumi enforces exact 3.276.0. Chair's native run showed a document with false and a summaryEvent stream with true. The 3.265.0 mock is only a fixture, not a version gate.

- A caller-supplied pulumi executable bypasses the ensurePulumi exact-version check, as on base. Pulumi versions other than 3.276.0 are not qualified for the streaming preview format. Owner: VerJSON/verjson-cli-cloud maintainers. Follow-up: Re-qualify the streaming summaryEvent format with a native run whenever the Pulumi pin changes or a version-gated override path is added. (next Pulumi pin bump; pending).

## Post-verdict delta and review provenance

The live head and base matched the balloted commits after validation. The checked-out head matched GitHub and the worktree was clean. The empty delta record is bound by the digest in the fence. A source or base change needs renewed evaluation.

All three counted models were freshly probed and returned matching noncryptographic response-model metadata in independent review and ballot calls. Each member received the same pinned evidence and then the digest-bound challenge. The adopted v3 communication contract `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75` bound raw ballot bytes, source citations, and the private SQLite run. One accepted raw ballot used the additional key `conditions` for its future pin-bump advice. The v3 validator retained the ballot and reported the equivalent standard `concerns` entry from another member. Both members’ advice is reproduced above. Future ballot prompts should use the standard `concerns` key; no communication schema changed in this run.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 9257a36e0bf0559986ccb663696fedc32f19bbe7ccc4d05ba76142608e6dbd7b (resolver-manifest-v1)
- binding_sha256: f22db4de677210357781973ef5b2f07ee13bc5d0e4d351e33b1d7d1691a78293 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-01T17:46:28Z
- baseline_observed_at: 2026-12-01T17:44:16Z
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The unedited [work-start anchor on observability issue 311](https://github.com/verJSON/verjson-observability/issues/311#issuecomment-7319827886) establishes publication time under the shared account. It does not attest separate human identities.
