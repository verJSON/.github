# 0377 — Repository-local trusted Actions event policy

- **Date:** 2026-12-03

Status: accepted conditional architecture decision under the owner's standing scoped ratification. Deployment and production verification remain pending.

## Context

GitHub's December 2, 2026 public-repository default blocked pull_request_target before jobs in required run46988414837. Source inspection and the official provider annotation support an exact repository-local restoration. General Actions permissions are a different control. Private Access and other repositories receive no setting change.

Work is tracked by [issue2359](https://github.com/verJSON/.github/issues/2359). The [prospective work-start anchor](https://github.com/verJSON/.github/pull/2358#issuecomment-7361954946) grounds this policy review/implementation/archive only; it does not retroactively make earlier investigation independent.

## Decision

Adopt exactly two disjoint active repository policies for gate-rearm.yml and merge-admission-trigger.yml, preserving their declared event unions. They apply to ALL matching repository runs and future trusted-main revisions; they are not limited to PR2358 or a SHA. No wildcard, actor rule, new credential/permission, ruleset/protection change or inherited-deny override is approved.

Ordinary future PR activity can automatically initiate paid review through the existing arm. This restoration is not universal no-spend permission. The lifecycle, label-rearm and postmerge paths are not restored; their actual continued provider-default blocking remains an empirical condition. Draft-to-ready/hold clearing cannot supply absent authorization through the blocked lifecycle path. Contradictory natural evidence stops progression for scoped rollback assessment.

The exact four candidates, all final votes, retained dissent and pending conditions are in [the board record](arb-record.md). No source implementation, older decision, Code37 vote/budget, credential or old source condition is approved by this policy decision.

## Reviewed transaction inputs

Input-artifact SHA-256 values bind the exact reviewed source files; JSON below expresses their semantics.

proposed-policy-gate-rearm.json — `ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60`

```json
{
  "name": "Trusted base event exception: gate-rearm.yml",
  "enforcement": "active",
  "conditions": {
    "workflow_path": {
      "include": [
        ".github/workflows/gate-rearm.yml"
      ],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "restrict_action_events",
      "parameters": {
        "allowed_events": [
          "pull_request_target",
          "workflow_call"
        ]
      }
    }
  ]
}
```

proposed-policy-merge-admission-trigger.json — `517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9`

```json
{
  "name": "Trusted base event exception: merge-admission-trigger.yml",
  "enforcement": "active",
  "conditions": {
    "workflow_path": {
      "include": [
        ".github/workflows/merge-admission-trigger.yml"
      ],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "restrict_action_events",
      "parameters": {
        "allowed_events": [
          "pull_request_target",
          "pull_request_review"
        ]
      }
    }
  ]
}
```

## Conditional staged delivery

Use a separate policy-only branch and draft PR. Before the first archive commit, finish publication formatting and publish source-artifact hashes. Assemble the complete ratified decision-source commit with the initial issue2359 NEXT fragment and generated ADR index, then independently review the exact commit before first push. The source stage has no placeholders or intentionally deferred source fixes; actual deployment IDs/results are explicitly pending, not green.

Fresh exact-head/live-rule/reviewDecision/required-approval checks must permit the single normal readiness transition. Unknown, stale, unreadable or REVIEW_REQUIRED stops. If readiness requires unavailable green GateW, stop before settings. Ready alone supplies no authorization and no guard is weakened.

Only then apply the exact two policies with fresh zero-custom/inherited baseline, source/receipt checks, backup, unchanged General Actions and default-token permissions, returned policy IDs and exact readbacks. Do not blind-retry, adopt by name, overwrite concurrent state or widen scope. Restore only owned returned IDs after identity checks when rollback is appropriate; rollback readiness is not proof of executed rollback.

Preserve this accepted README, the canonical board record and initial NEXT bytes exactly. After the API produces real evidence, create a SECOND NEW issue2359 NEXT readback fragment using its actual UTC creation date. Record only observed nonsecret IDs, hashes, intended/observed semantics, permission comparison and truthful rollback readiness. Independently review the exact new commit before pushing to the legitimately ready policy PR. This real execution artifact supplies synchronize; no empty touch, canary, paid label, rerun or artificial event is authorized.

The final five Markdown paths must satisfy exact literal classification, metadata, regular100644 mode, complete inventory/tree and record/citation checks. Obtain new exact-head review/receipts, native jobs and GateW proof, fast classification without provider/reservation/AI-only checkout execution, assert0true and all live platform approvals before merge. Pending negative evidence is bounded, not universal proof. Failure or abandonment after settings stops for recorded root disposition and identity-checked rollback assessment.

PR2358 remains untouched until this separate policy archive legitimately merges; later genuine new-main integration receives fresh review/receipts/native events and preserves all seven older pending source conditions. Issue2359 stays open until actual readback and positive hosted verification.

## Verification boundary

Claim: the final architecture slate reached source-grounded unanimous consensus under the bounded native protocol. Evidence: untouched native ledger/validation hashes and response bindings in the companion record. Not verified: actual policy mutation/readback/rollback, new source/metadata, readiness, hosted startup/lanes, cross-repository caller matching or merge. Check first: the ready/API/new-receipt sequence and immutable decision bytes, plus each exact workflow_path include list.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 2e91bb9731aeaa36acc24c3af9d01cb6d0aebd81550e5a2e64904addc5eb8462 (resolver-manifest-v1)
- binding_sha256: 773614f4b83ea3336eacb52a4afa8c09437320909df9a672f92e43b20e99031d (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T23:24:28Z
- baseline_observed_at: 2026-12-02T23:18:12Z
- sources:
  - engineering-standards VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
