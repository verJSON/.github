# GitLab fleet prerequisite documentation

VerJSON/verjson-cli-cloud [PR #627](https://github.com/verJSON/verjson-cli-cloud/pull/627). Run arb-cloud-627-f3a4538 reviewed head f3a4538a6008fe496a555011ccd2385614c70212, reported PR base 46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5, and current main e47f868ae33254d0969cf5f7b5db4ef3f5a751d6. The full three-dot comparison with main contains only the operator document and its patch fragment.

## Decision

All three charter members accepted C1 on revision 1. The ledger v3 validator reports APPROVED, board consensus and verified run state. Delivery conditions clear: true.

```canonical-slate-json
{"balloted_slate_sha256":"0776fd897a4e34351319d6252416c7562149fb3a524041697d277a9190e20bb3","base":"46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5","current_main":"e47f868ae33254d0969cf5f7b5db4ef3f5a751d6","delta_sha256":"47a35d9802359f9c80bc98386867c51ef651f2a668a14fe00e8ef4bd316a1d6b","head":"f3a4538a6008fe496a555011ccd2385614c70212","ledger_sha256":"8d369d915b964322690bdd7b0b65068da8dd252e2abb6df76280403c90533512","packet_sha256":"8ee69ad85d1bc6f6d8eaf0cde2fd1789c5baaca7113f6f472479622b14d01cf8","pr":"VerJSON/verjson-cli-cloud#627","run_id":"arb-cloud-627-f3a4538","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"}}
```

## Source and verification

The version 2.2.0 release asset declares Node >=26.13.1 and a range for the unbundled @verjson/infra dependency. The production job image and the release installed on target hosts have separate identities. The released fleet code reads the GitHub runner inventory, takes a host-side SSH lock and reads the capacity signal. Both legacy job paths need qualified credentials and host-key verification. [Operator documentation](https://github.com/verJSON/verjson-cli-cloud/blob/f3a4538a6008fe496a555011ccd2385614c70212/docs/operations/fleet-gitlab-ci-contract.md#L46) · [Release](https://github.com/verJSON/verjson-cli-cloud/releases/tag/v2.2.0)

The independently checked release asset SHA-256 is 56d41d2365891db8a552c9a8f62f0a6c77f39d6398e1e9b674a86fe9f5d6d2ba. Formatting, 20 local contract tests, the as-released changelog render and changelog contract fixture passed. The chair checked the current source paths and release archive. A historical document transfer had matching bytes; the current head received a fresh review.

No clean dependency installation, resolved dependency closure, executable fleet image, GitLab job, host or network reachability, enrollment, permission grant, activation, rollout or deployment was qualified. Both jobs remain inactive pending operational qualification. Maintainers retain protected delivery authority.

## Member identities and votes

- gpt-6.2-astra — ACCEPT. The v2.2.0 package and code support the documented runtime, dependency and SSH prerequisites. Line 46 requires authorized GitHub inventory reads for both paths and keeps both jobs inactive until runtime and access are qualified. Line 48 limits registration changes and maintenance targets; it neither waives those reads nor establishes a DO-only operating mode. No correction is needed before documentation publication.
- claude-opus-5-5 — ACCEPT. The two-file change matches the supplied v2.2.0 release evidence. Line 20 is correct: the release declares engines.node >=26.13.1, and pinning the job image separately from VERJSON_RUNNER_RELEASE_MANIFEST fixes the base conflation. Line 31 is correct: @verjson/infra is an unbundled range dependency (bundled_infra false, no bundleDependencies), and the line requires the resolved closure, its integrity and a CLI invocation before the image is accepted. Line 46 is correct: dist/cloud/digitalocean.js:5622-5628 reads orgs/<org>/actions/runners for every target, before any mode-specific branch. Lines 5830-5835 show the SSH fleet lock and capacity-signal read under capacityReconcile. Moving both SSH secrets to Both and validating host keys (assertStrictDigitalOceanKnownHost) matches the code. The jobs stay inactive until runtime and access are qualified. On unchanged line 48, I evaluated it on its merits rather than its age. It is not blocking. It scopes when the registration App applies to mutation and when maintenance targets may be designated. It neither waives the inventory read that line 46 requires for both paths nor asserts a working DO-only mode. The release code fails closed: lines 5635-5639 throw if any DigitalOcean name lacks exactly one GitHub runner record, and lines 5686-5688 require exactly one non-default runner group. So no unsafe or ungated operation follows from the wording. Non-blocking follow-up: append to line 48 that, for v2.2.0, a 'DO-only' scope still requires the line 46 inventory read and that every selected host must resolve to exactly one GitHub runner record in a non-default runner group. Also note that the CLI additionally reads orgs/<org>/actions/runner-groups (release line 5649), which line 46's 'runner inventory' covers only implicitly. The unresolved credential variable name, registry access custody and the non-exhaustive NEXT summary are reviewer suggestions, not documentation defects. Qualified access and approved custody remain operational prerequisites, outside this scope. The supplied results (20/20 tests, Prettier, changelog render and contract, diff check) and the verified review-start binding support publishing the documentation only. This vote grants no activation, credentials, permissions, deployment or merge.
- grok-4.7-build — ACCEPT. No blocking documentation defect. Line 46 requires authorized GitHub inventory reads and SSH custody for both legacy paths and keeps both jobs inactive until runtime and access are qualified. Unchanged line 48 only limits GitHub registration-app use and mutating registration; read with that paragraph it neither authorizes skipping inventory reads nor establishes a DO-only operating mode. Release selection still requires a matching GitHub runner and DigitalOcean host. Credential naming, unbundled registry closure, and the non-exhaustive NEXT summary are non-blocking; qualified access and approved custody remain required and are not granted by publication.

Each member received the same checked source packet and slate revision and had structured served-model metadata checked at probe, assessment and ballot. The metadata is noncryptographic. Native discovery also returned the verified Claude CLI; that model counted once. The final source delta was empty.

## Communication and grounding

The ledger follows the adopted v3 contract e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75. Source identities, ballots and revision were retained and the common packet checked. [Review-start anchor](https://github.com/verJSON/verjson-cli-cloud/pull/627#issuecomment-7335141695)

The verified timing baseline is for this review. The original implementation predates it. Shared-account publication establishes timing without per-agent identity attestation.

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
- work_started_at: 2026-12-02T04:40:13Z
- baseline_observed_at: 2026-12-02T04:38:29Z
- note: Review-start anchor only; original implementation predates this anchor.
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
