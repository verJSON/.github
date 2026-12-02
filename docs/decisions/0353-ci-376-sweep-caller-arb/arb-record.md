# Merge admission caller alignment review

VerJSON/verjson-ci PR #376. Run arb-ci-376-839593b. The board reviewed head 839593bef8f81125a5a765427caceffd717634f0 against base 413b1b2ea320e5555e3846365eb1d62cc8d0438e and canonical VerJSON/.github revision dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b.

## Decision

C1 received three ACCEPT ballots in round one of three. The adopted v3 validator returned APPROVED with board consensus, SQLite run-state verification and clear delivery conditions for the consumer pin. The review applies only to this implementation. VerJSON maintainers retain protected delivery authority.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"44d8d6e6d2e903db26f20f6efa8e1934dcf37810c4f754c733baa59f87669831","base":"413b1b2ea320e5555e3846365eb1d62cc8d0438e","contract_sha":"dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b","delta_sha256":"e5ad09f2dd6610bc09f18330b9dca41bc12aa17c6d9554a871c28f7002891cdc","head":"839593bef8f81125a5a765427caceffd717634f0","ledger_sha256":"f52e006d10094228f7b391609a4b65c33003259a60ecb296f151715baa9ef5ba","packet_sha256":"27a92d8b2fc9903ce49f98258f455ce971bd2debc498fd4837a3416492c5e052","pr":"VerJSON/verjson-ci#376","run_id":"arb-ci-376-839593b","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"}}
```

Balloted charter and slate SHA-256 44d8d6e6d2e903db26f20f6efa8e1934dcf37810c4f754c733baa59f87669831. Gate R canonical fence SHA-256 82b9a097d116e83cba8650fc8e4f7a3dbb7cef0409b72969a61d717e0c8656ca. The whole-file SHA-256 is recorded separately by the source publication and archive receipts.

## Verified scope

The generator reproduced both caller and trigger byte-for-byte. The nine named completion workflows resolve; the read-only plan permissions fit the established caller ceiling. Evaluation can write an eligible fingerprint with matching reads while the skip variable is absent. Skipping applies only to scheduled runs with an exact true opt-in. The archive-only admission exception is confined to VerJSON/.github. [Consumer caller](https://github.com/VerJSON/verjson-ci/blob/839593bef8f81125a5a765427caceffd717634f0/.github/workflows/merge-admission-caller.yml#L33) · [Canonical producer](https://github.com/VerJSON/.github/blob/dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b/.github/workflows/merge-admission.yml#L90)

## Members and votes

gpt-6.2-astra — ACCEPT. The generated caller pins the canonical revision and preserves all nine completion triggers, the caller permission ceiling, and admission authority. Neither the repository nor its inherited organization variables supplies the skip opt-in, so eligible evaluations can record fingerprints without filtering scheduled plans. Timeout and canary qualification apply to later activation, not delivery of this pin.

claude-opus-5-5 — ACCEPT. The caller diff changes only the regenerate comment and the line-33 pin, moving dc3008626f4b7da78bdf5e88da9c46fe2510f500 to the immutable dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b. It keeps the nine workflow_run names (each resolves to the inventory), the cron, the concurrency group, cancel-in-progress false, ai_review_environment and the admit-job ceiling. That ceiling is actions, checks, contents, pull-requests and statuses, all read. It already covers the canonical plan job's widened grants, so the reusable workflow gains no write scope beyond the evaluate job's existing App-token checks:write. Skipping stays disabled here. The plan job runs the 180s filter only when the event is schedule and MERGE_ADMISSION_SWEEP_SKIP is exactly the string true. The repository variable list is empty, the paginated organization-variable reads show no inherited match, and the plan job declares no environment, so no environment-scoped value can reach it. The filter path, its late-timeout fallback and the five-minute-job risk therefore do not run in this implementation and stay with #2323. merge-admission.sh:68-82 reads the fingerprint before the assertion and again after the verdict, each bounded at 120s and inside the 15-minute evaluate job. It records only on agreement, for admitted results or gate refusals 3-6, so recording applies to eligible results whatever the opt-in and never relaxes admission. Admission authority is unchanged: the App token is still withheld from the assertion, and a refusal stays in progress. The archive-only lane at arb-consensus-citation.sh:298 is limited to verjson/.github and cannot exempt verjson-ci. The fragment is accurate for this repository, where the variable is unset at both levels. Its phrase 'unless the repository enables' omits organization inheritance, but ADR 0260 forbids an organization value before canaries, so this is not a blocking defect. The extra fingerprint API reads and hosted rate-limit behavior are unmeasured; they are a rollout monitoring item, not a delivery blocker. Residual classification and change-and-revert risks remain with #2325.

grok-4.7-build — ACCEPT. Generated caller pins dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b, keeps the nine completion names and read-only ceiling, and does not enable MERGE_ADMISSION_SWEEP_SKIP. Repo and organization variable listings have no matching name, so sweeps stay full while eligible fingerprints are still recorded; archive exemption remains limited to verjson/.github. Late-filter timing, canaries, rate-limit measurement, and opt-in stay with #2323/#2325 and are not defects in this delivery.

Independent reviews preceded the shared synthesis and ballots. Structured upstream model metadata matched at discovery, independent review and ballot across the OpenAI, Anthropic and xAI proxy routes. This evidence is noncryptographic. Native CLI discovery verified Claude, returned unverified identities for Codex, Cursor and Antigravity, and reported an OpenCode provider error without a reset. These native probes add no votes. Quorum required all three frontier models.

## Outstanding rollout evidence

The plan falls back to its full original list when a failed or timed-out filter returns control to the plan step. The five-minute job deadline can preempt that fallback after a slow planner. The .github canary must demonstrate the late 180-second timeout inside the remaining budget and a failed-plan alert before activation. Expanded canaries and a seven-day before/after billing comparison remain with #2323. Fault-versus-refusal classification and other correctness residuals remain with #2325. After independent review, the chair verified all pages of repository and inherited organization variable names. Neither listing contained the opt-in variable. The source PR links the activation gates. The suggested optional fragment wording would add no new gate. Additional fingerprint reads can increase rate-limit pressure before activation; the board has no hosted measurement of that load. The shared account anchor verifies publication timing without per-agent attestation. No hosted fault, savings, or rollout outcome was established here. [Activation gates](https://github.com/VerJSON/.github/issues/2323) · [Correctness residuals](https://github.com/VerJSON/.github/issues/2325)

## Verification and communication

The source comparison checked 15 immutable artifacts. Diff and changelog validation passed. The final check observed the frozen PR head and base and an empty index/worktree delta, with no fix commit following the ballots. Delta SHA-256 e5ad09f2dd6610bc09f18330b9dca41bc12aa17c6d9554a871c28f7002891cdc.

The adopted ledger v3 contract e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75 preserved provider identity, ballot membership, scope, and the separate rollout constraints. No unresolved dissent or schema change. [Contract adoption](https://github.com/verJSON/verjson-agents/pull/558#issuecomment-7163523808)

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 7729c9de2fcb101491eeed9fdfaa903e52781700ad95033c3433ab2c74012405 (resolver-manifest-v1)
- binding_sha256: 1ad1057c6c5a8c9f4fcf25f503e0d963168a1a7b1600bce0b17d01a8c9b8df80 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T02:30:04Z
- baseline_observed_at: 2026-12-02T02:29:45Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
