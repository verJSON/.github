# 0384 — Archive PR #42 partial-session evidence review

- **Date:** 2026-12-04
- **Status:** Recorded. This is an archive-only copy of the validated ARB result; it introduces no architecture decision.
- **Source:** [verjson-access PR #42](https://github.com/verJSON/verjson-access/pull/42), issue [#6](https://github.com/verJSON/verjson-access/issues/6), base `9ee05b6d482d3aa842ae5a8dbac73b6087216993`, head `f54939e71a3bbd13041831c044a5d7585bc8d959`.
- **ARB:** run `arb-access42-20261205`, unanimous `3/3 ACCEPT`, native slate SHA-256 `2e3db90bf8fe9c69f25f3a26956cfbeff989b567fc837cc65664071b05c999e6`.
- **ARB record:** [arb-record.md](./arb-record.md), copied from the private chair artifact and state-backed validation.
- **Whole record file:** 38986 bytes; SHA-256 `848e0b3b6ff383b4b62045f868f1a9c6e5e10c58211043538daf87fc7ad32c91`.
- **Canonical publication fence SHA-256:** `efb7532782ee146c0a64226a3f34ce01818ac3c5b8fb81afcab2c11464dca23a`; distinct from the native slate digest above.

## Decision boundary

The board approves the exact PR #42 head for merge adjudication under VerJSON/.github ADR 0271. The recorded validation status is `APPROVED`, but all eight delivery conditions remain pending. This approval does not establish deployment readiness; the conditions and ballots remain in the canonical record.

This archive does not approve a major release, production deployment, live-provider operation, Workspace provisioning, web actions, credential changes, or OpenBao cutover. Later OpenBao and live-provider checks remain separate. The limitations tracked in issues #13 and #14, and the residual-token window, remain unresolved.

## Archive provenance

This directory archives the existing board result and does not create a new decision. The whole-file hash checks consistency but does not prove identity. Before posting the exact-head citation and receipt, the receipt reviewer must obtain either the chair artifact or its whole-file hash from a channel independent of this archive PR. The reviewer must compare the archived record byte for byte with the artifact, or compare its hash with the independently obtained hash, then identify the run, fence digest, and disposition.

The source board's work-start standards baseline is bound to issue #6 comment `7428345597`. During archive preparation, the installed canonical context was resolved at the pins below with no gaps. This archive makes no new methodological-independence claim.

## Standards grounding

- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 10311c5e032784309b0dbd718f1e1abb74bc8f28
- manifest_sha256: d0b7bfa6f23a31e1d81da46da001e1c264b3ed66d2a02de44b3a6dc067f56486 (resolver-manifest-v1)
- binding_sha256: 39cd604b05fdac980d5de12bdebafb4888a9fd1a4582e1214cbdfc6f131e4e37 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@4174023d00be81831f04722ed964a9029514f382:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@10311c5e032784309b0dbd718f1e1abb74bc8f28:governance/technical-design-authority.md [git_commit, available]
- gaps: none

## Communication contract assessment

The Version 3 ledger preserves each invalid initial response as a failed call and binds the final ballots. The original ballot prompt omitted required fields for the `concerns` objects, so each model needed one formatting retry. Future ballot prompts should include the complete `concerns` schema and allowed status values. This archive records that prompt improvement; it does not change the communication contract or authorize a follow-up issue.
