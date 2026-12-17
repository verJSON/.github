# ARB chair record — arb-solo59-r2: solo-operator mode (verjson-docs#83 and verjson-access#59)

- **Run ID:** `arb-solo59-r2`. Chained to `arb-solo59-r1` (slate `1945eb877e0dc80bc5762c0f1776d7bc99c735ca11c17114f136fb606ae6171b`; CHANGES_REQUESTED at docs `52302ac`, access `48fee62`), whose discovery ran at the original heads docs `ee13a97` and access `089882e`.
- **Date:** 2026-12-11 (UTC)
- **Subject heads:** verjson-docs#83 at `4c5485bdf7430c27cd02a097f08a1712e15e0095` (base main `063257692723d63d7e4ac6d877781c6b57ba55ae`) and verjson-access#59 at `48fee62fdce58069a120040e4fdaba8c7eac3442` (base main `070361af665d3e36f3428b44883b89ec99d4c926`). Both PR heads were re-read after ballots and are unchanged.
- **Verdict: APPROVED. verjson-docs#83 may merge at exact head `4c5485bdf7430c27cd02a097f08a1712e15e0095`, and then verjson-access#59 may merge at exact head `48fee62fdce58069a120040e4fdaba8c7eac3442`.** Both verified members unanimously accepted every candidate. There are no delivery conditions.
- **Ledger slate digest:** `776b986ae81a08f8c54d5231c678bc968281b50404ddbb2dc9d97cf3d59eb587` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py r2/ledger.json --state r2/RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.
- **change_impact:** `assess` invalidated the r1 binding because the item 7 correction is decision-class (touches scope) and the slate changed; it required fresh review, which this round is. `conclude` returned `delta_accepted: true` and `original_decision_concluded: true`: both members' recorded words endorse concluding `arb-solo59-r1` at the corrected heads.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**. One archive serves both pull requests: the fence names each PR's exact head and the merge order.

```canonical-slate-json
{"heads":{"verJSON/verjson-access#59":"48fee62fdce58069a120040e4fdaba8c7eac3442","verJSON/verjson-docs#83":"4c5485bdf7430c27cd02a097f08a1712e15e0095"},"items":["M-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"776b986ae81a08f8c54d5231c678bc968281b50404ddbb2dc9d97cf3d59eb587","merge_order":["verJSON/verjson-docs#83","verJSON/verjson-access#59"],"run_id":"arb-solo59-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-solo59-r2`
- **Citation slate digest (SHA-256 of the fence body):** `72a2fa79fc66a1bc363e85833dab3089a11e33ba64acd80b11353d12be2b40a1`
- **Ledger slate digest:** `776b986ae81a08f8c54d5231c678bc968281b50404ddbb2dc9d97cf3d59eb587`

## Charter

- **Question:** may verJSON/verjson-docs#83 merge at its exact head and then verJSON/verjson-access#59 at its exact head, under verJSON/.github ADR 0271? #59 implements verjson-access ADR 0016: one active signer holding `admin` may declare `soloOperator { principal, reason }`, and then alone satisfies approval, review, confirmation and policy change, with every event the mode authorizes marked. #83 amends verjson-docs ADR 0019 with the same rules. Acceptance: every candidate accepted by every required member. Non-goals: whether solo mode should exist (the owner decided), deployment, unrelated verjson-access code, posting receipts or merging.
- **Decision owner:** Pouya (pyousefi). Ratification of the mode: "Approve solo-operator mode." (2026-12-11), recorded at https://github.com/verJSON/verjson-docs/issues/77#issuecomment-7623890471. The owner's standing authority (same session): independent adversarial reviews or ARB replace the owner's approvals and ratifications; after all issues are fixed, reviewed and CI is green, the agent may merge. The chair did not independently verify these words beyond the relaying session.
- **Decision rule:** `unanimous`, quorum 2, both members required, `discover_verify_escalate`. Budget: one decision log; `arb-solo59-r1` reserved 2 rounds and used 1; the log was extended by 1 round (`r2/extend.json`) for this run. All 3 budgeted rounds are now reserved.
- **Source pins:** access-head `48fee62`, docs-head `4c5485b`, supporting docs-r1 `52302ac`, access-discovery `089882e`, docs-discovery `ee13a97`, baselines access main `070361a` and docs main `0632576`, context `verJSON/.github@119934a`.
- **Preparation:** `prepare_review.py` allowed substantive review for both repositories at the r2 heads, with the trusted checks below and all applicable guidance (README, NEXT/README, decisions index, the changed ADRs, CLAUDE.md/CONTRIBUTING.md) recorded as read.
- **Chair checks (trusted runner, at the heads):** verjson-access `npm test` 1213/1213, typecheck, lint, format check, ADR index, changelog contract, NEXT base-to-head; verjson-docs `npm test`, NEXT base-to-head. All passed.
- **Defect-injection proofs (chair):** the old re-entry-only re-anchor predicate fails 6 roster tests; unmarked step/finish events fail the all-events marking test; a digest over the mark's presence only fails the digest test; disabling the solo exemption fails the new CLI and web confirm/review tests.
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 063257692723d63d7e4ac6d877781c6b57ba55ae
- manifest_sha256: fbc8ab3cba6640ea6d0d2d8046625c0a0ffa8e7542ea8ec387426fe59fad08f1 (resolver-manifest-v1)
- binding_sha256: 95c4f75cd0ad89d1a9b9a92b69d235abb03d1417bff9800ec11b97090eb902b9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@119934a5721561f831f3173ff7f245a531417b3b:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@063257692723d63d7e4ac6d877781c6b57ba55ae:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` 2.1.286 | claude-opus-5-5 (probe 2026-12-11T14:39:52Z; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T14:39:56Z; every call's `modelUsage`) | yes |
| deepseek-advisory | `codewhale` 0.10.5, `--provider deepseek --model deepseek-v4-pro` | **unverified**: CodeWhale's `--json` echoes the requested model, not a served model from response metadata | no (advisory) |

Single-provider board: both counted members are Anthropic Claude models. DeepSeek V4 Pro widened the review as an advisory adversarial reviewer: it ran discovery and cast advisory ballots in both rounds, read-only in a throwaway copy of the snapshot with no other secret in its environment. Its votes are not counted, and no probe evidence was claimed for it.

## Discovery (original heads access `089882e`, docs `ee13a97`)

- **claude-opus:** MERGE-READY with 7 proposals: P1 re-entry skips non-admin approvers' consent; P2 ADR 0019 omits thresholds and the initial-version mark; P3 the agents sentence overclaims; P4 the Context names the wrong cause; P5 CLI/web confirm and review and post-exit acceptance untested; P6 a hand-over to a new principal wedges roster-changing applies; P7 stale PR body and merge order.
- **claude-sonnet:** CHANGES_REQUESTED: D1 step/finish/verify events unmarked although "every event" is claimed; D2 ADR 0019 omits admission rules; D3 re-entry overrides non-admin approvers' veto; D4 status and PR-body inconsistencies; D5 superseded ADR 0006 citation and unenforced agents claim; D6 test gaps (confirm/review marks, web confirm, digest over the reason itself). Proposals P1-P5 (re-entry mark asymmetry, audit append order, reason control characters, unamended-body pointers, duplicated predicate).
- **deepseek-advisory:** CHANGES_REQUESTED: SOLO-1 a solo key rotation deadlocks every roster-changing apply because `assertRosterApproved` verifies signatures against the anchored (old) key, and ADR 0016 claimed key changes were handled; SOLO-2 stale PR body; SOLO-3 `policy.signature` unmarked; SOLO-4 CLI/web confirm coverage.
- **Chair verification:** SOLO-1 and Opus P6 confirmed by reading `rosterOf` (keys included), `anchoredRosterOf` (re-entry-only) and `underAnchor` (anchored signers); D1 confirmed (`record()` call sites); the docs findings confirmed against both texts and ADR 0006's own status line. No separation-of-duties bypass was found by any reviewer or the chair.

## Fixes (verjson-access `48fee62`, verjson-docs `52302ac` and `4c5485b`)

- **R-1:** accepting a version re-anchors the roster when the replaced head declares solo mode or when it re-enters solo (one `reanchors` helper).
- **R-2:** every audit event of a solo plan is marked through `record()`. `policy.signature` is marked by its head. `policy.accepted` precedes the informational `roster.anchored`.
- **R-3:** ADR 0019 amendment items 1, 4, 5 and 7, the Context, the agents sentence and the body pointers. The r1 R-3 dissent (item 7's `roster.anchored` marking) was fixed at `4c5485b`.
- **R-4:** tests for CLI confirm and review, web confirmation, the confirmation mark, every solo plan event, the digest over the reason itself, and post-exit acceptance.
- **R-5:** reason refused above 500 characters or with control, format or line-separator characters.
- **R-6:** PR #59 description rewritten; ADR 0016 stays Accepted on the owner's ratification; merge order docs#83 first.
- **Dispositions, not code changes:** Sonnet D3 / Opus P1 is documented in ADR 0016 and ADR 0019 rather than enforced. Sonnet P1 (a re-entry's `roster.anchored` is marked while its `policy.accepted` is not) is kept as #58 specifies.

## Ballots

- **arb-solo59-r1** (slate `1945eb87…171b`): claude-sonnet ACCEPT ×7. claude-opus ACCEPT on R-1, R-2, R-4, R-5, R-6; REVISE on R-3 and M-1 (item 7 omitted the marking of an acceptance's `roster.anchored`). deepseek-advisory ACCEPT ×7 (not counted). Recorded response SHA-256: opus `2416bfc3…f317`, sonnet `da5f6e42…5755`.
- **arb-solo59-r2** (slate `776b986a…b587`): claude-opus ACCEPT ×7, claude-sonnet ACCEPT ×7, each M-1 reason opening with the endorsement sentence. deepseek-advisory ACCEPT ×7 (not counted). Recorded response SHA-256: opus `ec565b69687287bc4ecce28dc560f0d9ecc83cbc5d6e8d9319cc9f23992ca0f5`, sonnet `ac0353caeabdba76629a7ececf0275c0d62bf49061a928a7b5ab60c50c344d7c`.

## Process accounting (one decision log, two runs)

9 substantive calls, 0 failed, 0 retries; provider-reported tokens: 9,090,539 input and 163,333 output (all calls reported usage); 1,578 s of accounted call time; 23 actionable findings; rounds budget 3 (2 + 1 extension), all reserved. Cost not computed (no pricing supplied).

## Non-blocking observations

- The audit chain is still local and tamper-evident only; an off-host anchor (verjson-access#16, verjson-cli ADR 0054 H2) remains outside this decision, as both ADRs state.
- "Agents never count as the second person" is a policy-authoring rule; verjson-access has no person kind to enforce it.

## Communication-contract assessment

- **What held up.** Discovery-then-ballot with a chair-verified slate surfaced a real liveness defect (SOLO-1) that neither counted member found, and the docs-only REVISE in r1 was resolved by a verbatim correction bound to a new head through `change_impact`.
- **Observation.** A third model family added real coverage, but CodeWhale exposes no served-model metadata, so it could only be advisory. A `codewhale` adapter in `discover_providers.py` that reads the provider's response `model` field would let a future board count it. No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/solo59/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes `review-r1-*`, `r1/` (slate, draft, ledger, packet, prompts, ballots, submit, validate, `RUN.sqlite`), `r2/` (the same, plus `extend.json`, `correction.json`, `delta.json`, `change-impact-*.json`, `citation-digest.txt`, this record).
