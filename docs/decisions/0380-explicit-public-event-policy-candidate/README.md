# 0380 — Explicit public event policy candidate

- **Date:** 2026-12-04

Status: **Proposed successor**, archiving conditional architecture acceptance only. Part of [#2359](https://github.com/verJSON/.github/issues/2359); prepared on draft [PR #2362](https://github.com/verJSON/.github/pull/2362). This proposal does not adopt candidate B, authorize an experiment, clear platform protections or establish hosted enforcement.

## Context and preserved history

The two-policy application recorded under [ADR 0377](../0377-github-public-trusted-event-policy/README.md) and [ADR 0379](../0379-github-public-trusted-event-policy-delta/README.md) did not preserve the intended omitted-path restriction. Lifecycle run [47394046983](https://github.com/verJSON/.github/actions/runs/47394046983) executed its event-policy job even though privileged jobs skipped. That execution satisfied the accepted STOP condition; it does not prove paid execution. Recovery deleted only owned policy IDs 23297 and 23296 with HTTP 204 and restored the recorded empty parent-inclusive inventory and unchanged permissions/rules. These are historical observations, not the current preflight.

Both predecessor ADR pairs and the existing issue2359 NEXT receipt remain byte-identical to head `3611f3fc4bc5d7179952cf10fcb0080958b42522`. Their ballots, dissent and conditions retain their original bindings. The companion records their hashes. No historical vote is rewritten as approval of changed source.

## Proposed replacement and conditional result

Candidate B retains the exact gate-rearm (G) and merge-admission-trigger (M) payloads and adds an explicit complement (C): include `~ALL`, exclude both exact workflow paths, and permit the 35 currently documented events other than `pull_request_target`. The reviewed payload SHA-256 values are G `ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60`, M `517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9`, and C `d70489272bd08f1a51683b31eddc37dd45ab07d9ea0f6d38096b377e8de7baa3`.

If separately adopted, this successor would supersede only the earlier two-policy/no-wildcard construction and reliance on the implicit default to restrict omitted paths. Original protection, custody, ownership, rollback, truthful evidence, readiness and exact-head review obligations remain. Source checks establish a logical path/event partition; provider policy composition, caller-versus-callee identity, required-workflow matching and future event enumeration remain unqualified.

Native local round1 (cumulative round6 of the authorized seven) returned APPROVED with constraints: three ballots, nine candidate votes, no current dissent, and delivery_conditions_clear=false. Six cumulative rounds were actually invoked, but accounting reserves all seven authorized rounds and reports zero available. The approved native run is terminal; its unused reservation is not transferable or authority for another call. This archive makes no further model calls. Served-model labels are response metadata, not cryptographic provider attestation. The native slate is `43e73fe0204a725702bafc57a5f0d1dc49907137a73ccbd7effafad3323b1d63`. The unchanged earlier archives retain twenty original, fourteen linked-round1 and twenty-two linked-round2 condition records; this result adds twenty-one. These 77 provenance records are not 77 independent execution gates. Valid scoped historical evidence may be reused without modifying their historical statuses or pretending it proves new runtime behavior.

## Proposed source scope

The proposed complete PR shape is **nine regular Markdown paths**: the two unchanged predecessor ADR pairs, the unchanged historical NEXT receipt, this new ADR pair, one unique UTC-ID NEXT fragment with `refs: 2359`, and the regenerated decision index. The new fragment records successor-archive work; it is not a fabricated transaction receipt or a second `issue: 2359` fragment. The companion lists every path.

ADR0379's six-path and same-fragment receipt requirements remain visible historical terms. This nine-path archive is an explicit proposed procedural change, not a claim that the earlier six-path check still passes. Any later adoption or experiment disposition must resolve the prospective source/receipt procedure explicitly, publish the final hashes, and satisfy independent exact-head review and current platform gates. Merging an archive alone cannot approve settings or prove restoration. Keep #2359 open until its actual acceptance criteria are evidenced.

## Separately reviewed operational proposal

The post-ballot operational proposal is a bounded hypothesis test: C → G → M, recovery M → G → C, at most 30 minutes, default terminal disposition rollback (including an inconclusive result). This avoids intentionally recreating the observed G+M-without-C gap; complement-only, intermediate and full-set semantics are still unknown. Separate concrete trial authorization must accept that uncertainty and bind a reviewed candidate source head, immutable payloads, one exclusive operator, observer/recovery owner, UTC window, fresh preflight, genuine event procedure and recovery authority. No such authorization is supplied by this ADR. Full runtime proof is an outcome of a properly authorized trial, not a circular prerequisite to measuring it.

The plan-only runner cannot POST or DELETE. Its complete intent/outcome journal must bind payload keys to owned returned IDs, prohibit forward creation once rollback starts, and suppress all deletion suggestions for unresolved requests. Before any live step, obtain fresh parent-inclusive inventory, exact owned details, permissions/rules, source, credentials and platform approvals. No name-based adoption, blind retry, credential creation or deletion of changed/concurrent-owned objects is allowed. Ambiguity preserves C while an exception may exist; a deadline does not override that safeguard. The residual GET/write race requires exclusive coordination and remains a disclosed limitation.

A necessary ready transition before policies supplies baseline evidence only. The proposed denied-path stimulus is a separately authorized, necessary factual PR-body update after confirmed application, emitting a real lifecycle `edited` event at the reviewed source head. A genuine factual receipt commit, independently reviewed before its single push, supplies the positive `synchronize` event. No empty touch, replay, artificial label or draft toggle is authorized. The proposed receipt location is the body of `NEXT/2026-12-04-issue-20261204T193545Z-explicit-event-policy-candidate.md`, retaining its metadata and the nine-path shape. Preserve the historical issue2359 NEXT receipt and all three ADR pairs. Separate owner trial authorization must explicitly approve prospective supersession of ADR0379's old receipt-location and six-path procedure; this proposed procedure is not adopted by the archive.

Saved public HTML and matching REST metadata for historical run [47395223226](https://github.com/verJSON/.github/actions/runs/47395223226) demonstrate capture of GitHub's explicit default public `pull_request_target` denial at rollback head `3611f3fc4bc5d7179952cf10fcb0080958b42522`. That receipt qualifies the capture mechanism and the historical default denial only. Candidate B needs its own exact run/head/path/event/attempt, policy timeline and provider diagnostic; a missing run, generic startup_failure, skipped jobs or the old default message is not custom-policy enforcement proof.

Stop on first omitted-caller execution even if privileged jobs skip, unexpected provider/reservation/AI-only checkout or spend, non-fast classification, drift, ambiguity or loss of the observer/exclusivity. Planned paid calls are zero, but monitoring is not a hard repository-wide spend cap and cannot undo charges or privilege already exercised. A positive observation must bind exact source/path/required pin, jobs, Gate W and trusted fast classification. Partial observations remain partial; rollback restores settings, not universal runtime proof.

## Publication binding

[The native conditional record](arb-record.md) has whole-file SHA-256 `c84e5acb06ee590a561f471c5f79788ed76a5b7497537bfd618048675ceeb669` and canonical publication-fence SHA-256 `1d98157c556ea6f242f6196fde50d61e8a42eaa0e66e04dea82b265e35f18054`. Those identify the publication artifact; neither is the native slate digest. The record includes exact native candidates, ballots, pending candidate conditions, source pins, raw-response hashes and validation bindings. Independent operational review and source checks are separate evidence, never substitute ballots.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: d898d1fe83628ba5672b79cf6d0e1d6de42a30ef
- manifest_sha256: 4220d82877591ada5a0de42d65c7c04b60cc754c459551ee112ed7ec69a29014 (resolver-manifest-v1)
- binding_sha256: 6bca6d098171308da4e7df2fc66bd16ce8cd3b0a0f693564b4e6365675583e08 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-04T19:31:06Z
- baseline_observed_at: 2026-12-04T19:29:41Z
- sources:
  - engineering-standards VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@32a243e1a9985e4c0be730ef6981aa6a0a427cff:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@c2f7f76d59a767ebb45cbb31c4bf18f0eb3278c7:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@d898d1fe83628ba5672b79cf6d0e1d6de42a30ef:governance/technical-design-authority.md [git_commit, available]
- gaps: none
