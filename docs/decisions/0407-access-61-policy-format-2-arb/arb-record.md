# ARB chair record — arb-access61-r1: policy format 2 and human-sponsored identities (verjson-access#61)

- **Run ID:** `arb-access61-r1`.
- **Date:** 2026-12-11 (UTC)
- **Subject head:** verjson-access#61 at `40547f787664d39f632801c5e752d48e6dd52c32` (base main `8572e9a376b480d74baea506697011f488adb14a`); discovery ran at `d0a939ec7241f154fa688c4dd60e8c5e940b7061`.
- **Verdict: APPROVED. verjson-access#61 may merge at exact head `40547f787664d39f632801c5e752d48e6dd52c32`.** Both verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `2daa6fe34405b168bbed7379b99ece83c2775439297a209672c67ad2a9194113` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-access#61":"40547f787664d39f632801c5e752d48e6dd52c32"},"items":["M-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"2daa6fe34405b168bbed7379b99ece83c2775439297a209672c67ad2a9194113","run_id":"arb-access61-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-access61-r1`
- **Citation slate digest (SHA-256 of the fence body):** `e11b83c7bc66370e26c916861691219f9aac35211d224ae121b3ec924aad5d38`
- **Ledger slate digest:** `2daa6fe34405b168bbed7379b99ece83c2775439297a209672c67ad2a9194113`

## Charter

- **Question:** may verJSON/verjson-access#61 merge at its exact head under verJSON/.github ADR 0271? #61 implements verjson-access ADR 0017 (policy format 2: required person kind, human sponsors, mail identities, non-human signer refusal, format-2 adoption, sponsor-as-subject separation of duties, a digest-bound `sponsored` plan field, and `schemas/access/v2/policy.schema.json`, `https://verjson.ai/schemas/access/v2/policy.schema.json`, `schemaVersion` 2.0.0).
- **Decision owner:** Pouya (pyousefi). The governing decisions, verjson-docs ADR 0019's amendment of 2026-12-11 and ADR 0032, were approved by `arb-agent46-r2` (verJSON/.github ADR 0406) on the owner's direction of 2026-12-11. The owner's standing authority: independent adversarial reviews and ARB replace the owner's approvals.
- **Decision rule:** `unanimous`, quorum 2, both members required, `discover_verify_escalate`, 2 rounds reserved, 1 used.
- **Source pins:** access-head `40547f7`, supporting access-discovery `d0a939e`, baseline main `8572e9a`, context `verJSON/.github@52a5379`.
- **Preparation:** `prepare_review.py` allowed substantive review with the trusted checks below and the applicable guidance (README, CLAUDE.md, NEXT/README, the decisions index, ADR 0016 and 0017, `schemas/access/README.md`) recorded by digest.
- **Chair checks (trusted runner, at the head):** `npm test` 1243/1243 (schema drift and pinned published bytes included), typecheck, lint, format check, build, ADR index, changelog contract, NEXT base-to-head. All passed.
- **Defect-injection proofs (chair):** each of these fails a test when removed: sponsor-as-subject; the plan sponsor check; the format-2 adoption guard; format monotonicity; the non-human signer refusal; the active-sponsor rule; the all-format sponsor comparison (R-1); the kind check in `assertSigned` (R-2).
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 50681411270d26ae2605e2c174669ec9ca2f167d
- manifest_sha256: 58a9cc2c794859a4c13fd0e2b25409a320daefca6baeb44e4b04dd88edc0ee17 (resolver-manifest-v1)
- binding_sha256: c2439976732f94f39c7cde8ff6e1025b51b504bba4c376d9a2fce39d62767669 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-11T16:56:29.125897+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T16:56:34.504493+00:00; every call's `modelUsage`) | yes |
| deepseek-advisory | `codewhale` 0.10.5, `--provider deepseek --model deepseek-v4-pro` | **unverified**: CodeWhale records the requested route, not the served model | no (advisory) |

Single-provider board: both counted members are Anthropic Claude models. DeepSeek V4 Pro ran discovery and cast an advisory ballot, read-only in a throwaway copy with only its API key in its environment; its votes are not counted.

## Discovery (head `d0a939e`)

- **claude-opus:** CHANGES. D1: a legacy-format (v1) plan skipped the `sponsored` check and dropped the sponsor from audit events. Proposals P1-P8 (published-schema immutability, a misplaced comment, the deferred role-group rule, plan-level vs per-step wording, NEXT impact, `policy-sign` printing a format-1 message, test gaps, a hand-written enum).
- **claude-sonnet:** CHANGES. D1 (as Opus); D2: `assertSigned` had no kind check, so an anchored roster could count a now-labelled agent; D3: "every plan audit event names the sponsor" overclaimed for the server request chain. Proposals P1-P8 (schema immutability, shape-only schema, CLI prompts, empty `sponsored`, the comment, the image, test gaps, NEXT impact).
- **deepseek-advisory:** CHANGES. F1 (as Opus D1); proposals on optional `mailIdentity` and the deferred author's-sponsor rule.
- **Chair verification:** every defect confirmed by reading `assertSponsored`, `sponsoredOf`, `assertSigned`, `assertRosterApproved` and the server request-chain events.

## Fixes (`40547f7`)

- **R-1:** `assertSponsored` compares for every plan format; a legacy plan changing a sponsored identity is refused on sign, apply, verify and status.
- **R-2:** `assertSigned` refuses a non-human.
- **R-3:** ADR 0017, README and NEXT name the engine audit chain, CLI plan output and the server plan page precisely; the deferred items are listed.
- **R-4:** the generator never rewrites a published schema, the published bytes are pinned by SHA-256, and the schema states the per-person kind rules (`if`/`then`).
- **R-5:** the comment, `impact: major`, the `policy-sign` guard, the derived enum, `sponsored` `.min(1)`, articles in messages, and the added tests.
- **R-6 (dispositions):** CLI message prompts print no sponsor line; the image carries no schemas; a format-1 head reads its people as human until upgraded; solo exit or re-entry across a format change relies on format monotonicity.

## Ballots

- **arb-access61-r1** (slate `2daa6fe3…4113`): claude-opus ACCEPT ×7, claude-sonnet ACCEPT ×7, deepseek-advisory ACCEPT ×7 (not counted). Recorded response SHA-256: opus `7e18a8a23ac02c8cd30a578fe93bf6a3fc42292de9ffb2dfd725ede5a22d6af7`, sonnet `415fb048726e7133dc8602f0a3768f43d5d1147f0601ca23410f52a20971cce7`.

## Process accounting

4 counted-member substantive calls, 0 failed, 0 retries; provider-reported tokens: 8,919,977 input and 55,962 output; 507 s of accounted call time; 20 actionable findings; rounds budget 2, 2 reserved, 1 used. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Non-blocking observations

- The deferred items in ADR 0017 (server-mode refusal, server request-chain sponsor naming, the role-group rule and the Workspace group-address connector) follow in their own pull requests under the same review.

## Communication-contract assessment

- **What held up.** All three discovery reviewers independently found the legacy-plan bypass; the chair's mutation proofs bound each fix to a failing test. No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/access61/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes `review-r1-*`, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
