# CLI450 Nexus bootstrap jq boundary correction — issue438

[PR #450](https://github.com/verJSON/verjson-cli/pull/450). Run `arb-verjson-cli-450-de6e705-20261202` reviewed exact head `de6e70592fc7048facbc93608a13b8561faf276e` against published main `b270b7a6965e3259095fbbc882f315366365fbd1`. Candidate CLI450-A1 is a bounded architecture alignment recommendation ratified through the user's standing delegation upon validated consensus; it grants no merge or deployment approval.

## Decision

Three fresh verified models unanimously ACCEPT. Owner-adopted v3 validator exited0 with APPROVED, board_consensus=true and run_state_verified=true. A pending delivery condition remains: confirm full suite and hosted CI green on the exact head; the user's standing delegation supplies scoped owner ratification. delivery_conditions_clear=false and next_action=RUN_VERIFICATION are preserved. No normal protected delivery gate is waived.

```canonical-slate-json
{"balloted_slate_sha256":"2d8012ee2afd003fcb5dc402a150d440bc100a737935d42333ee83d97ea48b9d","base":"b270b7a6965e3259095fbbc882f315366365fbd1","delta_sha256":"2a5f2140ea6f4a7d1d584f6ec0270c58e859ba8c46e109fdd67d85cd00fab372","head":"de6e70592fc7048facbc93608a13b8561faf276e","ledger_sha256":"e75b6eb6550bf8f80866dfd4fa51687f8a91ed3936c523f79fa9305ebc648b19","packet_sha256":"70f666b01c4319b9f21e48cb6a564fcc1e21e9cc4e457b3aa20ad67c6dfbb49e","pr":"verJSON/verjson-cli#450","run_id":"arb-verjson-cli-450-de6e705-20261202","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gemini-4-neon":"ACCEPT","gpt-6.2-astra":"ACCEPT"}}
```

## Source and evidence

At [nexus-bootstrap.ts:20](https://github.com/verJSON/verjson-cli/blob/de6e70592fc7048facbc93608a13b8561faf276e/src/stack/nexus-bootstrap.ts#L20), jq must succeed and return exactly one Boolean; validation requires true. At [:53](https://github.com/verJSON/verjson-cli/blob/de6e70592fc7048facbc93608a13b8561faf276e/src/stack/nexus-bootstrap.ts#L53), valid false retains its existing realm PUT decision and invalid output stops before the write. Eleven changed process-output boundaries preserve existing predicates, HTTP/auth policy, EULA and mutation order. This is not universal API/schema/UTF8 validation.

The corrected head restores accepted ADR0021 exactly to baseline bytes and keeps implementation rationale in [NEXT438:13](https://github.com/verJSON/verjson-cli/blob/de6e70592fc7048facbc93608a13b8561faf276e/NEXT/2026-12-02-issue-438-validate-nexus-bootstrap-responses.md#L13). Independent delta review and chair Git/blob comparisons prove all four runtime/test/fixture/golden blobs unchanged from the previously tested parent. Prior evidence is 61 focused tests, 110 caller/status and6 real jq1.6 checks, 11 guard reversions and3 independent defect probes, plus20 corrected registration checks. The prior compiled-render proof localizes changes to bootstrap.sh; three golden expectations across two tests were refreshed. No fresh board test execution, final global-suite success, hosted compatibility success, live Nexus, jq1.7 or deployment is claimed.

Original source-run reserved1 of maximum3 rounds and identified the accepted-ADR immutability conflict. It is preserved unsubmitted without ballots. The same PR correction resolved that finding; the linked corrected-source run had maximum2 and approved in round1. Total consumed reservations2/3; no borrowed votes, missing members, fourth model, debt disposition, dissent suppression or budget reset. All fresh probes/assessments/ballots completed with verified structured model identities and full stop/end_turn. Members: gpt-6.2-astra, claude-opus-5-5, gemini-4-neon.

## Pending delivery condition

Claims rest on offline mocked-Nexus and jq1.6 evidence tied to unchanged blobs. jq1.7 execution, live Nexus behavior, a final full-suite rerun and hosted CI are not demonstrated.

Owner: verJSON/verjson-cli maintainers. Follow-up: Confirm full suite and hosted CI green on de6e705 before delivery; owner ratification remains pending. Stage: delivery; status: pending. This is a preserved member ballot condition; the chair has not replaced it with an assertion of CI or delivery success. Exact-head CI/review receipts remain separate. The explicit standing owner delegation supplies scoped ratification at validated consensus; the raw ballot's pending-owner phrase is preserved as ballot-time wording and creates no new hold.

## Authority and hashes

The owner-adopted v3 executable contract is e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75. The fence's balloted_slate_sha256 binds the actual charter/slate; ledger_sha256 hashes the final ledger; packet_sha256 hashes the checked ballot citation packet; delta_sha256 hashes the full base-to-final Git diff. The canonical fence digest, chair-record hash and whole-file hash are distinct. Raw transcripts remain private. No communication-contract change is proposed. Standing archive authority and actual canonical publication remain the root/user path.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: d538f30d003d171fea28c22963f0b86681fc6463df789748f5d5d2bd42243b02 (resolver-manifest-v1)
- binding_sha256: d828aa25c0f215e6fdf9fddbce87003975beada955f8a0416fe1144b4074a008 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T08:54:59Z
- baseline_observed_at: 2026-12-02T08:54:56Z
- note: Shared account pyousefi verifies publication timing, not individual agent identity.
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@16d3114d4d8d3a08f19ee11e540c5d6c190b89e1:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

Post-ballot ratification receipt: standing-ratification.json records the existing explicit delegation and changes only the four governance fields excluded from the ballot digest. Original final-ledger.json, raw ballots and round state remain preserved. ratified-ledger.json revalidated against the same state with exit0 and unchanged balloted slate; only full-suite/hosted delivery verification remains pending.

Delivery update, separate from the frozen ballots/ledger: the root-owned exact-head full npm test suite completed exit0 at 2026-12-02T09:55:26.500944+00:00. full-suite-partial-discharge.json binds the result and log hashes. This discharges only the full-suite portion of the preserved concern; hosted ready-tier CI remains pending. Earlier paragraphs describe the evidence boundary at ballot/validation time. No live Nexus, jq1.7, UTF8 or hosted success is inferred.
