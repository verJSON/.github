# Native merge-admission consumer adoption — CLI-cloud #628

[PR #628](https://github.com/verJSON/verjson-cli-cloud/pull/628). Run `arb-cloud-628-4d268c3-20261202` reviewed `4d268c340bab40e9e1edc0a2442c3d57cdf58f61` against merge base `46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5` and current main `6599c53a1514f903e4ee081e24086cb494bb3aa0`. The complete three-dot source diff is five workflow, formatter and NEXT files; no runtime or live-host change.

## Decision

All three fresh, verified foundational models accepted C1 in round 1 of a maximum of 3. The adopted v3 ledger validator exited 0 with APPROVED, board_consensus true and run_state_verified true. No dissent remains. Its empty architectural delivery_conditions array does not clear the normal protected delivery gates or qualify post-landing operation.

```canonical-slate-json
{"balloted_slate_sha256":"d1d28c8565214616d0250b1c43818b43fc59895864e8703e48566275de21502c","base":"46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5","current_main":"6599c53a1514f903e4ee081e24086cb494bb3aa0","delta_sha256":"347d1b1ecb4cfd35e88b6f2bcf2b71033ed8799eb32eed89965e1e70c962a272","head":"4d268c340bab40e9e1edc0a2442c3d57cdf58f61","ledger_sha256":"8c3ee9b41c468edd5ac1fc5d332c4e6c313c1e1f643fc9c0ac9c154760698a7c","packet_sha256":"6455821f9d2f507de3155b8292acb6572df9f8891619ffa210224b6598894bcf","pr":"VerJSON/verjson-cli-cloud#628","run_id":"arb-cloud-628-4d268c3-20261202","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gemini-4-neon":"ACCEPT","gpt-6.2-astra":"ACCEPT"}}
```

## Exact implementation and source evidence

Both generated workflows are byte-equal to the native generator at organization commit `85cdfd2a0aa92b29485593cc25a8e8120b359309`. The trigger is unchanged by the pin refresh; the caller pins the current canonical producer. The generator bytes match its earlier revision. The eight completion names cover seven local PR/review workflows plus the required injected authorization arm. The formatter exclusion names only the generated caller. Both running-log entries have unique canonical IDs and describe their own commits.

[Pinned caller](https://github.com/verJSON/verjson-cli-cloud/blob/4d268c340bab40e9e1edc0a2442c3d57cdf58f61/.github/workflows/merge-admission-caller.yml#L33) · [Keyless trigger](https://github.com/verJSON/verjson-cli-cloud/blob/4d268c340bab40e9e1edc0a2442c3d57cdf58f61/.github/workflows/merge-admission-trigger.yml#L18) · [Canonical generator](https://github.com/verJSON/.github/blob/85cdfd2a0aa92b29485593cc25a8e8120b359309/scripts/gen-merge-admission-caller.sh) · [Canonical producer](https://github.com/verJSON/.github/blob/85cdfd2a0aa92b29485593cc25a8e8120b359309/.github/workflows/merge-admission.yml) · [CI376 adopter](https://github.com/verJSON/verjson-ci/blob/e771dd47f47409252c6526b73c6e1081ec676ddb/.github/workflows/merge-admission-caller.yml)

The trigger has empty permissions, no checkout and only a literal signal. The producer uses the executing immutable organization workflow revision and read-only caller grants; its App token is scoped to target-repository checks. Workflow_run and schedule use the default branch. An operator can manually dispatch planning on a non-main ref; the observed main-only App environment denies key-bearing evaluation there. No caller-level default-ref rejection is claimed.

Independent native generation, completion inventory, actionlint and changelog-contract checks passed. The parent formatter/check-pr/validate and strict pinned-engine release rehearsal were inspected: an arbitrary incompatible version was refused, then an exact v2.2.1 disposable rehearsal consumed exactly the two selected fragments and produced the annotated tag, release commit and expected tree. Nothing was published, and source and published tags remained unchanged. Full app tests are outside these workflow/formatter/changelog changes.

## Adversarial findings and chair verification

The independent findings were retained and sent to every member before ballots. Chair verification found no remaining implementation defect:

- A manual off-main dispatch can plan, but cannot reach the observed main-only key-bearing evaluation. The record keeps that precise boundary.
- The isolation concern assumed a persistent untrusted selector. Accepted ADR 0235 defines that family as ephemeral and withdraws persistent rollback. Read-only current metadata confirmed a hosted organization selector, no repository override, and the existing main-only App environment with required key metadata. Secret values were not read. These observations do not qualify a later configuration change.
- The exact planner helper emits an explicit warning and returns an empty plan on a listing failure under accepted ADR 0260 precondition (a). This is not successful re-evaluation or immediate revocation of a prior result; the accepted stale-SUCCESS limitation remains.
- The proposed deterministic pull_request_target/base-SHA failure confused execution GITHUB_SHA with workflow_run.head_sha. Actual already-adopted CI trigger-run metadata reports the associated PR head, distinct from the base. [Observed run 46814656122](https://github.com/verJSON/verjson-ci/actions/runs/46814656122) and [observed run 46812089694](https://github.com/verJSON/verjson-ci/actions/runs/46812089694) supplied the counterevidence. Future activation remains unqualified.
- Changelog consolidation was a preference rather than a canonical contract defect. Per-commit running-log requirements, unique IDs, truthful wording and the strict release exercise support retaining the two entries.

No canonical contract was changed to accommodate this consumer. No issue was opened because no remaining defect was established. All members retained their original findings and independently cast the final votes.

## Members and identity boundaries

- OpenAI: `gpt-6.2-astra` — ACCEPT.
- Anthropic: `claude-opus-5-5` — ACCEPT.
- Google/Antigravity: `gemini-4-neon` (requested xhigh route) — ACCEPT.

Fresh native discovery/roster verified Claude; the existing source-qualified proxy adapter separately verified each counted model in successful structured response metadata at probe, assessment and ballot. Claude was counted once. Metadata and the local run-state ledger are not cryptographic identity attestations. No profile/account/key enrollment or service configuration changed.

One Claude response had an invalid conditional-ballot status/constraint shape. The round engine recorded FAILED_CALL; its untouched response was excluded and retained privately. The same verified member received only a schema clarification on the identical source/slate and supplied a valid ballot. No vote was edited, no missing vote counted, and the run/round budget was not reset.

## Delivery and integration boundaries

This record approves source alignment only. Exact-head hosted heavy CI, protected approvals, the landed ADR 0309 archive, citation review, ADR 0202 receipt posted last, readiness, a fresh-main assert-mergeable-head exit 0 printing true, and SHA-matched squash delivery remain required. It authorizes no repository merge on its own.

Post-landing producer execution, App-token minting and an observed bound-App merge-admission SUCCESS are not qualified here and must precede any separate enforcement enrollment. Repository properties/rulesets, credentials and network access were not changed. Installing the normal 15-minute workflow is distinct from activating MERGE_ADMISSION_SWEEP_SKIP; the optimization and cost savings remain unqualified and were not enabled.

## Communication and standards grounding

The v3 contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`, adopted through [agents #558](https://github.com/verJSON/verjson-agents/pull/558#issuecomment-7163523808). The common source packet was checked against immutable Git objects, complete primary artifacts were supplied, and raw ballots were bound to the ledger/run state. The schema-only retry shows that future adapters should include the exact conditional-vote union in the initial prompt; no schema or adoption change is indicated. The validator authenticates consistency, not GitHub/provider identity or write authority.

[Frozen work-start anchor](https://github.com/verJSON/verjson-cli-cloud/pull/628#issuecomment-7336012335) independently verified eligible with zero gaps. It covers the current pin refresh/review timing, not the earlier original workflow implementation. Six selected standard sources were hydrated through the resolver and their bytes checked against the frozen baseline. Shared-account publication proves timing without separate per-agent identity attestation.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: ca0b80c9fef70cd740e60f36a11f545b349e41c54697a77551ed13b7c8b8e7b4 (resolver-manifest-v1)
- binding_sha256: ea5a7593a900cd8c5e5dbd17e0e9d94986aad3b7869df2bf26bf2a8f143dce8b (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T05:30:52Z
- baseline_observed_at: 2026-12-02T05:27:19Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@85cdfd2a0aa92b29485593cc25a8e8120b359309:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
