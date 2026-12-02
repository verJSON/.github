# npm 11.21.3 consumer qualification

Architecture Review Board run arb-ci-363-37a64d3 reviewed [verJSON/verjson-ci PR #363](https://github.com/verJSON/verjson-ci/pull/363) at 37a64d3c2e7cfb5cc88994c3eb76e3670e956c49 against e771dd47f47409252c6526b73c6e1081ec676ddb. The original Renovate commit was 8405559a9fc66a6ad1880e9d70836b2aaeb7257b. The follow-up commit adds the patch fragment.

## Decision

All three voters accepted the implementation on revision 1. Ledger v3 returned APPROVED with board consensus, verified run state and zero dissent. Delivery conditions clear: false.

```canonical-slate-json
{"balloted_slate_sha256":"d3377bc45c1b3f1b8373bf9286352dcffe8e7af6af5fc6540772f8f6ea0d87b3","base":"e771dd47f47409252c6526b73c6e1081ec676ddb","delta_sha256":"1aaf0ad09e5207992885f8d6d7cfd78c8bbe1175c8e74a15cd1aa3088c88cbd8","head":"37a64d3c2e7cfb5cc88994c3eb76e3670e956c49","ledger_sha256":"b5bd9e1fe9fc5d47ac46e14d89a95df1714e3484fd027b609b3d587f976aef83","packet_sha256":"7c2a281760af139eb2291efe528d4f61acb5a3a387059b1a38cd93360e76150b","pr":"VerJSON/verjson-ci#363","run_id":"arb-ci-363-37a64d3","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"APPROVED_WITH_CONSTRAINTS"}}
```

## Qualification

The full source delta changes the root package-manager declaration from npm 11.21.2 to 11.21.3 and adds a dated fragment. On Node 24.22.2, qualification exercised both frozen installs, 2,590 root tests, 13 parity tests, 99 gateway tests and the gateway build. The original bot head failed the canonical missing-fragment check; the reviewed head passed both base-aware changelog commands. [Toolchain declaration](https://github.com/verJSON/verjson-ci/blob/37a64d3c2e7cfb5cc88994c3eb76e3670e956c49/package.json#L7) · [Fragment](https://github.com/verJSON/verjson-ci/blob/37a64d3c2e7cfb5cc88994c3eb76e3670e956c49/NEXT/2026-12-02-issue-8405559a9f-npm-11-21-3.md#L8)

The initial root run missed a child PID file in a timing-sensitive fixture. The complete rerun used eight-CPU affinity; focused runs passed with both npm versions. A 077 umask masked the deliberately broad permissions in a gateway fixture; under 022, the gateway suite passed with both npm versions. The controlled passes establish compatibility in those conditions. Hosted behavior, a standalone Docker OCI smoke, publication and deployment were outside the exercise. No lockfile, test expectation, workflow, permission, or retention policy changed.

## Votes

- gpt-6.2-astra — ACCEPT. The npm pin and patch fragment match the local Node 24.22.2 evidence: clean installs, root and parity checks under bounded affinity, gateway tests under umask 022, gateway build, and changelog validation. The launcher fixture that failed in the initial root run passed in isolation under both npm versions. No full-suite comparison with 11.21.2 was made.
- claude-opus-5-5 — ACCEPT. The complete diff matches the scope. It changes only packageManager (npm@11.21.2 to npm@11.21.3, identical to the bot commit) and adds one patch NEXT fragment. The fragment's claims are supported by local Node 24.22.2 evidence: frozen root and subscriber installs, a full root check with 2590 tests and 13 parity tests passing under bounded affinity, 99 subscriber tests passing under both npm versions with umask 022, and a passing subscriber build. The changelog negative control fails on the bot head and the positive check passes on the review head. Two local failures are disclosed. The subscriber failure was explained by umask 077 and controlled. The default-affinity root failure was in an unchanged launcher fixture that passed in isolation under both npm versions and in the full bounded run. That makes it environmental, but it is not proven to be pre-existing at full-suite scale, because no npm 11.21.2 full run was performed. This residual risk does not block a declaration-only patch, but the change cannot be delivered on local evidence alone.
- grok-4.7-build — APPROVED_WITH_CONSTRAINTS. The unchanged head 37a64d3c2e7cfb5cc88994c3eb76e3670e956c49 against base e771dd47 is only the packageManager pin npm@11.21.2 to npm@11.21.3 plus the issue-less NEXT fragment. Local Node 24.22.2 qualification is adequate for that delta: frozen installs, subscriber 99/99 under both npm binaries after the disclosed umask control, the named launcher fixture passing in isolation on npm 11.21.2 and 11.21.3, and the full root check (2590 plus 13 parity) passing only on the disclosed bounded-affinity retry. Changelog negative control and exact-head validation passed. That record does not show npm 11.21.2 reproducing the default-affinity full-suite failure, does not prove packageManager selects this npm in every hosted job, and only the local qualified process verified the exact npm binary. C1 does not implement or ratify hosted execution, receipt binding, merge, or release.

The same checked packet, charter and ballot revision were circulated to all three members. Each counted model identity was verified from structured upstream response metadata at probe, independent assessment and ballot. This evidence is noncryptographic. Native discovery independently verified the Claude CLI and served model; the charter counted each frontier model once.

## Verification and authority

The final PR head and base matched the reviewed pair after publication of the commit. The checkout and index were clean; the post-verdict fix delta was empty. The board advises on the implementation. Maintainers retain protected delivery and ratification.

The adopted ledger v3 digest is e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75. Source pins, raw ballot hashes and the common packet were retained. The shared-account work-start anchor establishes timing without per-agent identity attestation. [Standards anchor](https://github.com/verJSON/verjson-ci/pull/363#issuecomment-7334556232)

## Delivery conditions

VerJSON CI maintainers own exact-head hosted qualification before protected delivery. The draft skips heavy CI. Hosted results must be verified on the same head. The enrolled package manager in a workflow is a separate fact from the version declared in package.json.

- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "gpt-6.2-astra", "remediation_track": "Before protected delivery, require the applicable hosted checks to pass and confirm the review and receipt cover that exact head. Credit a hosted job with npm 11.21.3 only if its run evidence identifies that binary. These are existing platform conditions, not new C1 policy or merge or release authorization.", "scope": "Protected delivery of PR #363 at unchanged head 37a64d3c2e7cfb5cc88994c3eb76e3670e956c49.", "status": "pending", "vulnerability": "Local qualification does not establish hosted check results or which npm binary a hosted job ran."}
- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "claude-opus-5-5", "remediation_track": "Existing platform gates: once the PR leaves draft, all applicable hosted checks, including the secretless root check plan and the subscriber test and build plan, must pass on this exact head. A hosted failure of the same fixture must be diagnosed and compared against npm 11.21.2 before delivery, not retried until green. C1 adds no new policy.", "scope": "Hosted checks for PR #363 at the unchanged head 37a64d3c2e7cfb5cc88994c3eb76e3670e956c49 against base e771dd47f47409252c6526b73c6e1081ec676ddb.", "status": "pending", "vulnerability": "The first local default-affinity `npm run check` failed on the producer launcher fixture, because the detached-descendant child PID file could not be read. The green result came from a bounded-affinity retry. Nothing establishes that this failure predates the change at full-suite scale or that it cannot recur on hosted runners."}
- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "claude-opus-5-5", "remediation_track": "Under the existing exact-head review-receipt rule, the receipt must bind to 37a64d3c2e7cfb5cc88994c3eb76e3670e956c49. Any further push invalidates this ballot and requires a new review.", "scope": "Review and merge-admission receipt.", "status": "pending", "vulnerability": "A receipt or review attached to an earlier or later head would not cover the evaluated delta."}
- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "claude-opus-5-5", "remediation_track": "Do not credit any hosted npm 11.21.3 result without hosted-version evidence. The fragment and any delivery notes must stay limited to the local qualification, as they currently are.", "scope": "Claims about the hosted npm binary.", "status": "pending", "vulnerability": "The packageManager declaration and the hosted Node 24.22.2 pin do not prove which npm binary the hosted lane executes. Only the local process verified npm 11.21.3."}
- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "grok-4.7", "remediation_track": "Before protected delivery, existing platform gates must clear applicable hosted checks and the review/receipt must bind this same head with no post-review source change. No new repository policy; C1 grants no merge or release authority.", "scope": "Protected delivery of draft PR #363 at unchanged head 37a64d3c2e7cfb5cc88994c3eb76e3670e956c49", "status": "pending", "vulnerability": "Applicable hosted checks and an exact-head review/receipt are still outstanding external platform gates. Passing them against any other head, or treating this local ballot as delivery authority, would admit an unverified pin."}
- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "grok-4.7", "remediation_track": "Keep local Node 24.22.2 plus the verified npm 11.21.3 binary as the adoption evidence. Do not credit a hosted npm 11.21.3 result unless that job shows the exact binary. Obtaining that evidence is an external delivery condition, not a C1 source change.", "scope": "Hosted npm binary identity versus the declared packageManager toolchain", "status": "pending", "vulnerability": "Node 24.22.2 workflow inputs and packageManager npm@11.21.3 do not establish that every hosted job, including the reusable npm lane and the mirror job's npm ci, installed npm 11.21.3. Crediting a hosted 11.21.3 result without the actual binary would overclaim the qualification."}
- {"candidate_id": "C1", "kind": "environmental_constraint", "member_id": "grok-4.7", "remediation_track": "Retain the disclosed harness limits in the qualification record and do not claim an npm 11.21.2 full-suite reproduction. No further source fix or repository policy is indicated; the compared focused and affinity-bounded evidence already passed.", "scope": "Attribution of the default-affinity root-check launcher failure", "status": "pending", "vulnerability": "root-check.log failed the producer-launcher fixture; the same fixture passed focused runs on both npm versions and inside the bounded-affinity full run on 11.21.3. Absence of a prior-npm full-suite run means version-independence of that suite failure is not established and must not be inferred."}

One malformed Grok ballot was recorded as a failed call and excluded. The same verified member was asked for a schema-valid response on the identical slate; only its valid response counted.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 9426efccc5127003ff7ddd870d8ec9580d86f75bb18eaaa2849c468e2767fa43 (resolver-manifest-v1)
- binding_sha256: 3680820ddb55de76d1c3e9283f726dc3a9869b44c362dfe2c2d54857db92e956 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T04:06:05Z
- baseline_observed_at: 2026-12-02T04:05:22Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@5cb4fb327b18514a47aa1fc072b9c6d5affe058b:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
