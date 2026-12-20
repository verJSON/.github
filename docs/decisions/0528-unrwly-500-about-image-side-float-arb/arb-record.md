# ARB chair record — arb-unrwly500-r1: About photos placed left or right of text (unrwly#500)

- **Run ID:** `arb-unrwly500-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** unrwly#500 at `26d5a8ee5e46bc6577bc55d32fef1a101e340af5` (base main `ebaa9401381df2f79ad46933faa74bc180e4c4b7`). Discovery ran at `647dc472820af08e5a7335e3d2a695f08a60eb1b`.
- **Verdict: APPROVED.** unrwly#500 may merge at exact head `26d5a8ee5e46bc6577bc55d32fef1a101e340af5`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `306eb7de3e2775dd6ab66674627d4e28928a5f7c672a004c153be8cbe2d3bf33` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/unrwly#500":"26d5a8ee5e46bc6577bc55d32fef1a101e340af5"},"items":["M-1","R-1","C-1"],"ledger_slate_sha256":"306eb7de3e2775dd6ab66674627d4e28928a5f7c672a004c153be8cbe2d3bf33","run_id":"arb-unrwly500-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-unrwly500-r1`
- **Citation slate digest (SHA-256 of the fence body):** `39b0375de681b7f9864aa9e255c17d5c3705b2c5c34e7722abf11b6b50806f68`
- **Ledger slate digest:** `306eb7de3e2775dd6ab66674627d4e28928a5f7c672a004c153be8cbe2d3bf33`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/unrwly#500 merge at its exact head?
- **Change:** About photos placed "Left of text" or "Right of text" now sit beside the text:
  - the image is capped at its float box;
  - floats are contained only by the outermost About scope, so the next field's text wraps beside a photo that ends a field;
  - the private About preview renders each field in an About scope;
  - the Image placement tooltip states where text wraps.
  - Tests: a real-browser layout check (16 scenarios) plus unit tests. NEXT fragment `impact: patch`.
- **Decision owner:** Pouya (pyousefi). The bug came from the product owner (2026-12-20), and the owner chose option A, standard float behaviour ("A is the way to go"). The team-lead relayed the merge rule: full ARB, an archived record, the ADR 0271 citation and receipt at the exact head, and green checks.
- **Independent review before the board:** the Codex CLI seat (GPT-6, a distinct model family) returned REQUEST_CHANGES on 776b413 (one major: the containment check could pass with broken containment; five minors and nits). Every finding was fixed in place, and round 2 on 89fd145 returned APPROVE.
- **Discovery** at `647dc47`: claude-opus, claude-sonnet and deepseek-v4-pro all returned MERGE, with proposals only. Every proposal taken was fixed in place at `26d5a8e`. The CI browser run is deferred until the GitLab pipeline can run Chromium, and the inter-field gap is accepted under option A.
- **Chair checks at `26d5a8e`** (verjson-dev-1, Node 26.13.1):
  - `npm test`: 1735+1037 passing;
  - eslint and `tsc --noEmit`: clean;
  - `about-image-placement-browser.mjs`: 16 scenarios, 292 assertions;
  - mutations caught: old CSS, outer `flow-root` removed, per-field `flow-root` restored;
  - changelog contract and the NEXT check: passing (prepare).
- **CI:** hosted GitHub Actions is off until 2027-01-01. The merge waits for green exact-head CI, on GitHub or in the GitLab pipeline once the repository moves.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 77650f3ec4190f26013795866c5582222f396e496f8c956282ca4dfd5e74347f (resolver-manifest-v1)
- binding_sha256: 1ceb58c0eda16e0664cd71e2bd2400a80ae7fccf8c0d79fa0b81bac759c9a72f (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@d9d561cb40cfa0d7e49228ba1e592f7f0b18a700:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T13:42:29.389435+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T13:42:33.206880+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T13:42:35.789722+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verJSON/unrwly#500 at exact head 26d5a8e: About photos placed left or right of text are capped at their float box, floats are contained only by the outermost About scope so the next field wraps beside a photo ending a field, the private preview renders each field in an About scope, and the placement tooltip states where text wraps (owner option A)
- **R-1:** The real-browser check proves the fix and catches regressions: no line under a photo, the next field and the text below wrap beside it, floats stay in their outermost scope (tall photo with one short line, standalone field), phones at 640px and below stack the photo, small photos keep their cap
- **C-1:** Known limits are recorded, not fixed here: the editor and the private preview show each field on its own, so a photo ending a field wraps the next field only on the published page; text above a photo stays above it (owner option A); the next field starts one field gap below the photo top (option A); the browser check is manual until the GitLab pipeline can run Chromium

## Ballots

- **Round 1** (revision 1, slate `2d838b3f…`):
  - claude-sonnet accepted all three candidates.
  - claude-opus and deepseek accepted M-1 and R-1 and asked to revise C-1. claude-opus wanted the CI and Chromium limit and the preview limit stated. deepseek wanted the inter-field gap recorded.
  - Adopted: the chair added a "Known limits (not changed here)" section to the PR body, and C-1's title and acceptance were revised. The head is unchanged.
- **Round 2** (revision 2, slate `306eb7de…`): all three members accepted M-1, R-1 and C-1 unanimously.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,413,670 input and 111,907 output tokens, as reported by the providers;
- 1,431 s of accounted call time;
- 11 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change: stylesheet rules, one tooltip string and tests (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/unrwly500/b500/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
