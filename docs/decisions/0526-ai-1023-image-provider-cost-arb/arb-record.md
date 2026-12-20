# ARB chair record — arb-ai1023-r1: image provider cost on the result (verjson-ai#1023)

- **Run ID:** `arb-ai1023-r1`.
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-ai#1023 at `44a2a3ee6e2088eb2534c3f4b4e8563bb7c62067` (base main `8a7ce3a37f07ecbf9eaba1d6b0b4f04ca34ccb79`). Discovery ran at `6deb9fd101a912d0ece562466b8740defa5be63e` (round 1, all three members: CHANGES); the head adds one fix commit.
- **Verdict: APPROVED.** verjson-ai#1023 may merge at exact head `44a2a3ee6e2088eb2534c3f4b4e8563bb7c62067`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `d5538980c6ce442267709ed45020413d534398d373f1f9389d8197dc128bb453` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1023":"44a2a3ee6e2088eb2534c3f4b4e8563bb7c62067"},"items":["M-1","C-1","C-2"],"ledger_slate_sha256":"d5538980c6ce442267709ed45020413d534398d373f1f9389d8197dc128bb453","run_id":"arb-ai1023-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1023-r1`
- **Citation slate digest (SHA-256 of the fence body):** `5013d65d96bb24a9b1306b423d33289c0b18b05d1c5922a673c2f58480d6cb94`
- **Ledger slate digest:** `d5538980c6ce442267709ed45020413d534398d373f1f9389d8197dc128bb453`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1023 merge at its exact head?
- **Change:** the port-side slice of #1019. The image port reads the endpoint's reported `usage.cost` into a new optional `ImageGenerationUsage.providerCost` (finite, non-negative; `-0` reported as `0`); the GenAI span is unchanged until verjson-observability#318; ADR 0182 records options and decision and ADR 0148 points to it.
- **Discovery (round 1):** all three members returned CHANGES. Defects: two recorded OpenRouter test expectations not updated; a cost-only answer would give the span an empty usage; ADR 0148 left stating the opposite. Proposals adopted: `-0`, large-value test, unit and BYOK wording. The chat-port gap is recorded on #1019.
- **Decision owner:** Pouya (pyousefi), under the 2026-12-17 cleanup request (verjson-ai#1006) and the standing authority (portal, 2026-12-11).
- **Chair checks at the head:** `scripts/changelog-contract.test.sh`; the canonical changelog engine at `d112b30f` (`check-pr`); the NEXT additions check. Chair run: build, typecheck, eslint, the 28 `src/llm` suites (1,095 tests) and the image-generation conformance suite (26 tests).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3754b204f5ec044f21c97d3eaa6d5cbefb16d3a13be3716ebb097a93faee76e9 (resolver-manifest-v1)
- binding_sha256: 5e0174fd388b50c02a8e7514e4ac4a58b19c4bebbdb50a5860bd6a9701dd2fe9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T08:09:56.890438+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T08:10:01.286233+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T08:10:03.863662+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1023 MAY merge at exact head 44a2a3ee6e2088eb2534c3f4b4e8563bb7c62067: it reports the endpoint's own usage.cost on image results as ImageGenerationUsage.providerCost, an additive optional member; the GenAI span still records only inputTokens, outputTokens and totalTokens (an answer with no token count now gives it no usage rather than an empty one); and it records the decision in ADR 0182
- **C-1:** Every discovery defect is resolved at the head: the two recorded OpenRouter answers expect their providerCost; an answer reporting only a cost or a split gives the span no usage instead of an empty one; ADR 0148's stale 'no cost member' consequence carries an 'Amended by ADR 0182' note
- **C-2:** The proposals adopted are correct and no claim overreaches: -0 is reported as 0; a very large finite cost is passed on as reported and tested; providerCost's doc comment and ADR 0182 call it an unverified claim in the endpoint's own billing unit (OpenRouter credits in US dollars, not the whole spend on a bring-your-own-key call), and the NEXT fragment says it is passed on as reported in the endpoint's own unit with the same OpenRouter and BYOK caveats; the chat-port LlmUsage cost gap is tracked on #1019 rather than in a new issue

## Ballots

- **arb-ai1023-r1, round 2** (revision 2, slate `d5538980c6ce442267709ed45020413d534398d373f1f9389d8197dc128bb453`, head `44a2a3e`): claude-opus ACCEPT x3, claude-sonnet ACCEPT x3, deepseek ACCEPT x3.
  - Recorded response SHA-256: claude-opus `9bf551d746c794b52b8246163e9ad1a414d9dd4ee312928eafa275616f6a95c2`, claude-sonnet `9c3219ab9013b3dcf9f44cd5c1bdf7a0275a012ecc431d17df0e37c46630ab45`, deepseek `8da7adf2347322aa9edd77ccde9f78cddb76ceb2e1e3923ad437fa24ef04bfbb`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,355,580 input and 58,257 output tokens, as reported by the providers;
- 650 s of accounted call time;
- 18 actionable findings.

No separate code-review pass ran; the board's discovery round served as the review. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates an additive optional member on a returned public type (`ImageGenerationUsage.providerCost`); no schema or wire change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/vai-p4/b1023/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
