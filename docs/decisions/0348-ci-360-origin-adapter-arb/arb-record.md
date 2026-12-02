# Registration adapter origin rejection for verJSON/verjson-ci PR 360

Run `arb-ci-360-f156e42-20261202-r1` reviewed `f156e420c2a0068df45d9765cf507b1d63676ad1` against merge base `20a9bc8724bce617539e61a8b4712abac2497180`; current main was `68facb416c6751408061ff15701f895fd6cd79a6`. This is the explicitly requested multi-model board for a bounded implementation fix, not a new enterprise standard. PR 360 is Part of #323 and closes no issue.

## Decision

All three verified members ACCEPT A-1 (early foreign-origin rejection) and A-2 (concrete-client authority, public/legacy compatibility, and accurate deferral). The adopted v3 validator returned `APPROVED`, `board_consensus=true`, `run_state_verified=true`, `delivery_conditions_clear=true`, no errors, and no dissent on revision 1. The last field reports the ledger's declared conditions only; required hosted CI, protected review and exact-head merge admission remain independent gates. This recommendation grants no ready, merge, deployment, credential issuance, canary or enterprise-registration authority. Decision owner: pyousefi; enterprise-standard ratification remains outside this implementation review.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"e85614f88ca4471d5b30e0fd8108bf711f8a64a8c50ef96858bdd2fa1bae2649","base":"20a9bc8724bce617539e61a8b4712abac2497180","board_consensus":true,"candidate_id":"CI-360","current_main":"68facb416c6751408061ff15701f895fd6cd79a6","decisions":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"},"delta_sha256":"2218fdc8e6f9a925d283fe0053a2db304d434d2a838288ec6e5ef971d08b3ab6","head":"f156e420c2a0068df45d9765cf507b1d63676ad1","issue":323,"ledger_sha256":"fd6f267b64924fb0638d743fa75cf701ceeb82b2610cda8e412d479ae6fd12fd","pull_request":360,"repository":"verJSON/verjson-ci","revision":1,"run_id":"arb-ci-360-f156e42-20261202-r1","run_state_verified":true,"source_delta":"empty","validator_status":"APPROVED"}
```

Gate R canonical fence-content SHA-256 `937c4389e3ceccd7cc71f81c26b3b481572f0c6fccee653319f495a68848811f` hashes the exact single-line JSON bytes, without a trailing newline or Markdown delimiters. Balloted charter/slate SHA-256 `e85614f88ca4471d5b30e0fd8108bf711f8a64a8c50ef96858bdd2fa1bae2649` identifies the actual revision circulated to all members; these are distinct digests.

## Technical evidence

At `packages/ci/provisioning/src/github.mjs:254`, a concrete client's private normalized origin remains authoritative; otherwise the guard checks the adapter's declared origin. Any explicit value unequal to the canonical public API origin fails with `host-origin-mismatch`. The call at `github.mjs:1051` precedes the trusted verifier, callback-state claim, manifest conversion and credential sink. The declaration at `packages/ci/provisioning/src/github.d.ts:116` represents the optional adapter-origin field. The regression at `packages/ci/provisioning/test/github.test.mjs:3358` verifies the specific rejection, pending state and zero verifier/conversion/sink calls. Restoring the previous guard through an in-memory Node module loader makes that regression fail because the result is ambiguous conversion/reconciliation instead of early origin mismatch; the unmodified candidate passes.

The exact canonical public string is required for structural adapters; noncanonical declarations fail closed. Legacy adapters may omit the origin. Supplemental private, source-unchanged runtime probes confirmed that an adapter explicitly declaring the public origin completes registration and that a foreign concrete subclass cannot spoof its private origin with a public getter. These two passing probes are execution evidence, not committed regression coverage. The optional coverage/documentation suggestions received no blocking vote; the existing release note at `NEXT/2026-11-19-issue-20261119T052203Z-registration-adapter-origin.md:10` accurately states the partial boundary, so no additional source or ADR edit is required for this slice.

## Independent votes

- **claude-opus-5-5** (anthropic): ACCEPT on A-1 and A-2. Raw ballot SHA-256 `0440bfc220bb232f4e3a224f895339e4999df592853b1c893048f906098b3ecd`.
- **gpt-6.2-astra** (openai): ACCEPT on A-1 and A-2. Raw ballot SHA-256 `1d2ce146848bb40a8d8e9579547edbe7b74badccbad05d2fc1cb67106375a273`.
- **grok-4.7-build** (xai): ACCEPT on A-1 and A-2. Raw ballot SHA-256 `7b586d8c316b4c7b2858a81b7b08d8e31e86f1c13155b0f6a177f3312e3922e7`.

Each member independently reviewed the same bounded charter, immutable source pins, source packet and hydrated organization standards before seeing peer findings. The ballot stage circulated the same slate digest, checked expanded citation packet (including constant/normalizer excerpts), all independent findings, and chair dispositions. Each member returned its named model in successful probe, independent-review and ballot response metadata through the enrolled source-qualified proxy adapter. Identity evidence is noncryptographic provider metadata; the chair is not another independent model vote. Default CLI discovery was also run fresh; unverified default CLI aliases were not counted as these frontier members.

## Constraints and scope

- This check rejects a known declared mismatch; an omitted, changing or dishonest adapter declaration does not prove actual transport. Keep trusted transport, host-bound conversion, replay/recovery and enterprise qualification under #323 and its existing #319 prerequisite. ADR 0067 remains Proposed. No provider, credential or production-canary evidence is claimed.
- Fresh native metadata confirms #323 remains OPEN, blocked by verJSON/verjson-ci#319, and blocking verJSON/verjson-cli#281; PR 360 has no closing issue references. The partial early-refusal fix does not implement or bypass that enterprise prerequisite. Explicit holds remain untouched.
- Local mocked tests establish local behavior. Required heavy CI and exact-head platform merge-admission receipts must succeed through the owner's protected delivery workflow. `delivery_conditions_clear=true` does not prove those independent gates or authorize activation.

## Verification and post-verdict delta

**Claim:** The frozen partial fix rejects foreign declared adapter origins before authorization/state claim and preserves the scoped compatibility behavior.

**Evidence:** After the verdict, `node --test --test-reporter=tap packages/ci/provisioning/test/github*.test.mjs` passed 258 tests, zero failed; `bash scripts/changelog-contract.test.sh` passed; `git diff --check` passed. Focused old-guard RED and candidate GREEN, plus both supplemental runtime probes, passed their expected assertions. The post-verdict delta at `2026-12-02T01:59:33.867343+00:00` confirmed unchanged local/index/worktree/live PR head `f156e420c2a0068df45d9765cf507b1d63676ad1`, source tree `ba421d2e0c59eec0060792d42f4058a61f203483`, no issue-closing references and unchanged native prerequisite. No new ballot was cast for the empty delta. Delta receipt SHA-256 `2218fdc8e6f9a925d283fe0053a2db304d434d2a838288ec6e5ef971d08b3ab6`.

**Not verified:** Actual adapter transport, enterprise/live provider behavior, credential issuance, hosted heavy CI, and platform admission. No source edits, commits, pushes, ready/merge actions or archive-repository edits occurred in this board leg.

**Check this first:** `packages/ci/provisioning/src/github.mjs:254` and its ordering at `:1051`.

## Review provenance and communication assessment

Adopted ledger v3 contract manifest `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`, ratified 2026-11-25 at https://github.com/verJSON/verjson-agents/pull/558#issuecomment-7163523808. Unanimous three-model/three-provider rule; maximum three rounds, one reserved/submitted round. Source citations checked against pinned Git bytes. Packet SHA-256 `38302075189670db91a66ceef3abb3e1fdd80ce6703335f91b7221c4100aa21d`; validation report SHA-256 `8ead92c484ccb6aa35714408e943cf44e18d1faa4ccab57bbf9bd7cf61a02c3d`; ledger SHA-256 `fd6f267b64924fb0638d743fa75cf701ceeb82b2610cda8e412d479ae6fd12fd`. Raw responses and SQLite run state remain private.

One Claude independent response was truncated and re-requested; its original bytes were retained. One Claude ballot failed the validator because `concerns` contained strings rather than contract objects; it was retained as a failed call and re-requested on the unchanged slate. The chair never repaired either response or counted it as a vote. The fresh valid response was recorded before counting. There were no dissenting valid ballots. This is adapter/output-format friction, not evidence for changing the adopted schema; no communication-contract change is indicated. Clarifying derived-instance behavior used the supplemental subclass probe and was shared with every ballot member. Native relationships and all stated uncertainty remain visible.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 572de391a4b937fb30255b2e4cca84c2f09a9428e9b2f5c03b566fa276f704cc (resolver-manifest-v1)
- binding_sha256: 49b9c809a821cd9dfa5ed5de1cceb8e2977fc6564cd739980f2c36df00b6fdb1 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T01:34:38Z
- baseline_observed_at: 2026-12-02T01:33:11Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none


The unedited work-start anchor is https://github.com/verJSON/verjson-ci/pull/360#issuecomment-7331864923, expected author pyousefi, created/updated 2026-12-02T01:34:38Z. Verification reported `baseline_eligible=true` against the frozen installed-origin baseline observed at 2026-12-02T01:33:11Z, with no gaps. This shared-account anchor attests publication timing, not per-agent identity. The subsequent standards hydration matched that exact anchored binding. This baseline supports this review run; it does not retroactively establish work-start grounding for the original implementation.
