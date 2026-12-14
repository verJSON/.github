# ARB chair record — arb-tq1010-r4: toquorum deploy preflight inside deploy-dev (toquorum#1014)

- **Run ID:** `arb-tq1010-r4`, chained from `arb-tq1010-r1` (ADR 0440), `arb-tq1010-r2` and `arb-tq1010-r3`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1014 at `6d91dfc78f08a11707dfc4787cccf433cb42019c` (base main `7ba1ef35ea4b0ef578aa00369bba04ad5c4028c5`, the squash of #1013).
- **Verdict: APPROVED.**
  - **M-1:** toquorum#1014 may merge at exact head `6d91dfc78f08a11707dfc4787cccf433cb42019c`.
  - **M-2:** release v0.11.0, cut at #1014's squash commit whose parent is `7ba1ef35ea4b0ef578aa00369bba04ad5c4028c5`, may be deployed to production through `release.yml` → `deploy-on-release.yml` → `deploy-dev.yml`. The release must meet arb-tq1010-r1's M-2 conditions, which are otherwise unchanged:
    - a `deploy-dev.yml` `preflight_only` dispatch on main, at that commit, meets P1-P7 of release plan v2.1;
    - the guard passes;
    - any unmet condition, a login failure (including in the preflight) or any failure after migrate stops the work with a report and no re-dispatch;
    - if `main` moves, a delta round is needed.
  - All three verified members unanimously accepted every candidate.
- **Ledger slate digest:** `9c7e4a6bc1fe81c07bae65a1e05000a642e1ce5dc25086370e253b665e278b3a` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1014":"6d91dfc78f08a11707dfc4787cccf433cb42019c"},"items":["M-1","M-2","C-1","R-1","R-2"],"ledger_slate_sha256":"9c7e4a6bc1fe81c07bae65a1e05000a642e1ce5dc25086370e253b665e278b3a","run_id":"arb-tq1010-r4","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1010-r4`
- **Citation slate digest (SHA-256 of the fence body):** `40d662c12e6bb3920cb32714589e53bd124034c36532ea8fdca2d69a4ce42202`
- **Ledger slate digest:** `9c7e4a6bc1fe81c07bae65a1e05000a642e1ce5dc25086370e253b665e278b3a`

## Charter and process

- **Owner approval** (portal, 2026-12-14), relayed by the team lead, verbatim: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006". The 2026-12-11 standing authority, verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Why #1014 exists:**
  - arb-tq1010-r1 approved #1013 (merged `7ba1ef35ea4b0ef578aa00369bba04ad5c4028c5`) and made the release conditional on a read-only preflight.
  - The first preflight dispatch (`deploy-preflight.yml`, run 49325216539) failed keyless login: `unauthorized_client`, "The given credential is rejected by the attribute condition."
  - The workload identity provider's condition (toquorum-infra `gcp/oidc-policy.cjs`, `buildDeploymentCondition`) admits only `deploy-dev.yml` dispatched on `refs/heads/main` and `deploy-on-release.yml` on a release.
  - Nothing was released or deployed.
- **#1014** (refs toquorum#1010):
  - **Preflight mode:** `deploy-dev.yml` gains a `workflow_dispatch`-only boolean, `preflight_only`.
    - Its "Preflight (read-only)" step (`if: success() && inputs.preflight_only`) runs `deploy-guard.sh preflight`. Every query runs in a READ ONLY transaction, and the step uses per-run `/tmp` names that it removes afterwards.
    - Only the SSH-client, checkout, tag, auth and setup-gcloud steps come before it. None of them touches the VM, though the SSH-client step may install openssh-client on the runner.
    - Every later step's own condition is `success() && !inputs.preflight_only`, optionally followed by more `&&` terms, with no `||`.
    - A preflight runs in its own concurrency group.
  - **Removed:** `deploy-preflight.yml`.
  - **Contract test:** it pins each of these except the `/tmp` cleanup. It fails when a skip, or `success()`, is removed or weakened.
  - **Records:** D-190, and CHANGELOG, UPDATELOG and NEXT fragments. The NEXT fragment carries its own `id:`, because the contract allows one fragment per identity.
  - **Options rejected in D-190:** widening the identity condition (an owner-applied identity change, made for a read-only check), and releasing without a preflight.
- **Review before push:** three independent claude-opus-5-5 passes.
  1. The first found a shared concurrency group and a stale comment, and named test gaps. All were fixed.
  2. The second, after the fragment fix, was not separately reviewed: that fix was a rename and front-matter change, checked with `changelog.py check-pr` at the pinned contract.
  3. The third, on the explicit `success()` delta, found no defects.
- **Chair checks at the head** (Node 26.15.0): `prepare_review.py` allowed substantive review, with no blocking finding.
  - Passed: typecheck and lint, every `scripts/*.test.mjs` (the contract test has 7 cases, the guard test 7), the changelog contract test, render checks, shellcheck, the rate-limit test, the NEXT base-to-head check, and `check-pr`.
  - Mutations that make the contract test fail: removing a skip, adding `|| true`, dropping `success()`.
  - Hosted CI and Integration & E2E succeeded, and mergeStateStatus was CLEAN.
- **arb-tq1010-r2** (one round, at `604a99b`):
  - claude-sonnet and deepseek: ACCEPT ×5.
  - claude-opus: REVISE M-1 and C-1. These were wording corrections: preflight mode may install openssh-client on the runner, never on the VM, and the contract test does not pin the `/tmp` cleanup.
  - At the round limit, the chair recorded the escalation with its options, and adopted the corrections verbatim under the standing authority.
  - Recorded response SHA-256: claude-opus `25ef87c40fec1f703ed05223ddcd1e84d0838cafe08021bb9643ce54dd31fe03`, claude-sonnet `3720ea923f0d131519e5673af92bebd0fd7094412a35e13d832a00d78e3b0863`, deepseek `1baafaf3239641766176cbddd63a3f845798b1df30678315294fcb676acf976f`.
- **arb-tq1010-r3** (one round, same head, slate `8ebb96e1d0e85e4764e90a19a6bd5dd61a364751babfe7b565d70eee138879c1`):
  - claude-opus and claude-sonnet: ACCEPT ×5.
  - deepseek: REJECT M-1, C-1 and M-2. It claimed that an explicit step `if` drops GitHub's implicit `success()`.
  - GitHub's documentation says otherwise: "A default status check of `success()` is applied unless you include one of these functions". So behaviour was unchanged.
  - The chair recorded the escalation (options: re-ballot with the evidence; explicit `success()`; stop) and chose explicit `success()` under the standing authority. It makes the intent plain to every reader, and the contract test now requires it.
  - Recorded response SHA-256: claude-opus `576249fe7a4af68b97caa6be4e8cce5ba76a036824a602b66252ca951392f026`, claude-sonnet `4e50d2cdd50179e17431e4a29237cfbe3d05d73536f22a522c7744ee84f33504`, deepseek `d5bea1f28276715093bdf3444d6bd04015230dcac121fa023b73845fffa3f1d2`.
- **arb-tq1010-r4** (at `6d91dfc78f08a11707dfc4787cccf433cb42019c`): unanimous ACCEPT ×5.
- **Process note:** the first `arb-tq1010-r2` state was initialised at head `8bfaaca`. The changelog contract then refused a duplicate fragment identity before any member call. That unused state was discarded and re-initialised at `604a99b`; no ballot was lost.
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 51c39dade6deb57ae88e82f666e2a82575147c2d3c4564bc2178d3adcf21ad24 (resolver-manifest-v1)
- binding_sha256: 583f6a6c3bf578b50f51d5a12d7e876f044559909d8519fa65d39bfbf87300a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T14:38:42.984350+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T14:38:47.326228+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T14:38:49.456898+00:00; every call's API response `model` and `system_fingerprint`) | yes |

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1014 MAY merge at exact head 6d91dfc78f08a11707dfc4787cccf433cb42019c; the change 7ba1ef3..6d91dfc introduces no new defect, the release path (workflow_call) is unchanged, and preflight mode builds nothing and changes nothing on the VM beyond per-run /tmp copies it removes (the shared SSH-client step may install openssh-client on the runner, never on the VM); every gated step writes success() && explicitly, so no step runs after an earlier failure (GitHub applies success() implicitly anyway)
- **M-2:** Release verdict (replaces arb-tq1010-r1 M-2's release commit, conditions unchanged): release v0.11.0, cut at the squash commit of #1014 whose parent is 7ba1ef35ea4b0ef578aa00369bba04ad5c4028c5, MAY be deployed to production through release.yml -> deploy-on-release.yml -> deploy-dev.yml, provided a deploy-dev.yml preflight_only dispatch on main at that commit meets P1-P7 of release plan v2.1 (no failed or unknown migration; pending migrations within the 30 listed and signatures_consent_unmatched 0 or n/a; backup unit oneshot with last Result success; running MinIO dated on or before 2025-07-23; APP_URL and AUTH_SECRET present and billing consistent; at least 5 GB free) and the guard passes; any unmet condition, a login failure (including in the preflight) or any failure after migrate stops the work with a report and no re-dispatch, and a moved main needs a delta round
- **C-1:** Relocation is correct: deploy-dev.yml gains a workflow_dispatch-only boolean preflight_only (absent from workflow_call, so null on the release path); the 'Preflight (read-only)' step runs only when it is set and calls only deploy-guard.sh preflight (READ ONLY queries, per-run /tmp names removed afterwards); only the SSH-client (which may install openssh-client on the runner, never touching the VM), checkout, tag-resolution, auth and setup-gcloud steps precede it, none of which touches the VM; the preflight step's if is success() && inputs.preflight_only and every later step's own if is success() && !inputs.preflight_only (optionally && more terms) with no ||; a preflight runs in its own concurrency group; deploy-preflight.yml is removed and only deploy-dev.yml authenticates to GCP; the contract test pins each of these except the /tmp cleanup, and fails when a skip is removed or weakened with || true
- **R-1:** Options (D-190): widening the identity provider's attribute condition to admit a separate preflight workflow was rejected (an identity change needing a credentialed owner apply, for a read-only check), and releasing without a preflight was rejected (arb-tq1010-r1 M-2 forbids it); the condition in toquorum-infra gcp/oidc-policy.cjs admits deploy-dev.yml dispatched on refs/heads/main, which is how the preflight now runs
- **R-2:** Review before push (toquorum CLAUDE.md): an independent claude-opus-5-5 pass found a shared concurrency group (a preflight could displace a pending release deploy) and a stale comment, and named test gaps (an || escape, steps before the preflight unchecked, a matching if line anywhere in a step, no concurrency check); all fixed

## Ballots (arb-tq1010-r4)

Every member returned ACCEPT on every candidate. Recorded response SHA-256: claude-opus `f9080814304fb9184009999cf435a33dbcd2832422a9b7b2eb578749c03a6056`, claude-sonnet `d77ad817629afed4ed8248a2f79bc67dfb6bf5e9a1e27ea8ffb175612a82f5d7`, deepseek `63f41d186147d4a9ac969a5eb9985ccdfe216a2a74977d85a94c1a79406ee133`.

## Process accounting

The decision log covers arb-tq1010-r1 through r4:
- 18 substantive calls, 0 failed;
- 4,928,090 input and 290,381 output tokens, as reported;
- 3,267 s of accounted call time;
- 29 actionable findings;
- three `extend` entries, each quoting the owner's authority.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. One observation: deepseek-v4-pro's r3 rejection rested on a factual claim about platform semantics. The chair resolved it by making the intent explicit rather than by argument. A future prompt could carry the relevant platform documentation inline whenever a slate's correctness depends on it.
