# ARB chair record — arb-unrwly501-r2: nonprod Cloudflare Access gate (unrwly#501)

- **Run ID:** `arb-unrwly501-r2` (1 round of 1 reserved, after an accounting extension from arb-unrwly501-r1).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** unrwly#501 at `f6971589de8aa2bc93b1de5874b454fd3b4221dc` (base main `ebaa9401381df2f79ad46933faa74bc180e4c4b7`). Discovery ran at `dc120fd4e13e2b22a6e0bbafc3ddfe5420a4dd54`.
- **Verdict: APPROVED.** unrwly#501 may merge at exact head `f6971589de8aa2bc93b1de5874b454fd3b4221dc`. All three verified members unanimously accepted every candidate on the slate in this chained run.
- **Ledger slate digest:** `9b08a766522bc987118ae76e8f4f0ee78b55432b5868e2e0bb678470bceadc8b` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/unrwly#501":"f6971589de8aa2bc93b1de5874b454fd3b4221dc"},"items":["M-1","M-2","C-1","R-1"],"ledger_slate_sha256":"9b08a766522bc987118ae76e8f4f0ee78b55432b5868e2e0bb678470bceadc8b","run_id":"arb-unrwly501-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-unrwly501-r2`
- **Citation slate digest (SHA-256 of the fence body):** `1ae95baba4b05380b7f7de293c28cf4b7d0f28930efcc756621a3cd360da9ec3`
- **Ledger slate digest:** `9b08a766522bc987118ae76e8f4f0ee78b55432b5868e2e0bb678470bceadc8b`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/unrwly#501 merge at its exact head?
- **Change:** nonprod Cloudflare Access gate, sensitive class: access control.
  - The app verifies the Access JWT (signature, issuer, AUD, `exp` and `iat`) in `src/proxy.ts`. It is inert until `CF_ACCESS_TEAM_DOMAIN` and `CF_ACCESS_AUD` are set, and a no-op in production. It fails closed when the configuration is half set, or required but unset.
  - Exemptions are exact paths:
    - the two public webhooks;
    - three in-host paths;
    - the stored-page render, as a GET carrying the per-process token.
  - The edge answers 404 for `/api/health` on nonprod.
  - `deploy/edge/cloudflare-access.nonprod.json` holds the Access spec: the owner's allowlist, one-time PIN, 12h sessions, the smoke service token, and exact public webhook paths.
  - `scripts/nonprod-access.mjs` adds check, plan and apply. `apply` is create-only and owner-gated.
  - `jose` becomes a direct dependency. The runbook gains a section, and a NEXT fragment (minor) is added.
  - Merging applies nothing on Cloudflare.
- **Decision owner:** Pouya (pyousefi), who set the allowlist on 2026-12-20: @verjson.com, @unrwly.com and unrwly@gmail.com. The team-lead relayed the direction: open the code PR, keep it inert until configured, and make no Cloudflare change until the owner's go.
- **Independent review:** the Codex CLI seat (GPT-6.3 Astra, a distinct model family) ran five rounds.
  - Round 1: two blockers (a path-scoped bypass app covered subpaths; drift ignored overrides and overlaps) and three majors. Fixed, with the matcher exclusions accepted for a stated reason.
  - Round 2: further drift gaps. Fixed.
  - Round 3: APPROVE, with one low finding. Fixed.
  - Round 4, on the board-discovery delta: the required flag had to live outside secrets, and the render exemption needed scoping. Fixed.
  - Round 5: APPROVE.
- **Board:**
  - `arb-unrwly501-r1` discovery at `dc120fd`: opus and sonnet CHANGES, deepseek MERGE. Defects fixed at `d786e62` and `291cb9e`:
    - in-host calls and the stored-page render were refused;
    - a duplicate policy name could hide an extra policy;
    - app and policy security fields were unchecked;
    - the required flag in Compose contradicted "inert until configured".
  - Round 1 at `291cb9e`: REVISE on M-1 and R-1, for inaccurate statements and an unstated residual. Fixed at `f697158`, in comments and docs only.
  - Chained run `arb-unrwly501-r2`, after an accounting extension, at `f697158`.
- **Chair checks:**
  - at `291cb9e`, on verjson-dev-1 with Node 26.13.1: `npm test` 1760+1038 passing; `tsc` and eslint clean; `shared-host-compose` 20 OK; live read-only `check` reports MISSING and BLOCKED only, with no drift;
  - at `f697158`: `cloudflareAccess` tests 17/17, `shared-host-compose` OK;
  - changelog contract and NEXT check passing (prepare).
- **CI:** hosted GitHub Actions is off until 2027-01-01. The merge waits for green exact-head CI.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T14:13:36.159549+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T14:13:38.821309+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T14:13:41.224140+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verJSON/unrwly#501 at exact head f697158: nonprod verifies the Cloudflare Access JWT (signature, issuer, AUD, exp, iat) on every request the proxy handles, inert until CF_ACCESS_TEAM_DOMAIN and CF_ACCESS_AUD are set and a no-op in production; half-set or required-but-unset configuration refuses every request; exemptions are exact: the two public webhooks, three in-host paths (the loopback /api/health probe with no token of its own, and two internal routes that check their own tokens), and the stored-page render as a GET with the per-process token
- **M-2:** The Access configuration is code: deploy/edge/cloudflare-access.nonprod.json admits exactly the owner-set people (@verjson.com, @unrwly.com, unrwly@gmail.com) by one-time PIN with a 12h session, the smoke service token by a Service Auth policy, and makes exactly /api/webhooks/stripe and /api/webhooks/printify public as exact path overrides; scripts/nonprod-access.mjs check reports drift, plan lists creates, and apply only creates and refuses while anything differs
- **C-1:** Every Cloudflare and secrets step stays owner-gated and runs after the merge in the runbook order: apply, the owner creates the smoke token and stores it, apply and check, the two Staging variables, a nonprod release and the curl checks (including a stored-page HIT), then a follow-up PR sets CF_ACCESS_REQUIRED=true in docker-compose.nonprod.yml
- **R-1:** Known residuals are recorded: the proxy matcher (ADR 0031) skips static assets, _next/image, public media by extension, /api/homepage-feed and /api/runtime-provider-config, which serve public data and stay gated by Access at the edge and the origin-pull certificate only; until step 6 a lost secrets render switches the app check off (the edge still gates); the organization service-token refusal status (401 or 403) is verified by curl, not by check

## Ballots

- **Run arb-unrwly501-r1:**
  - Discovery at `dc120fd`: claude-opus CHANGES, claude-sonnet CHANGES, deepseek MERGE.
  - Round 1 at `291cb9e`: all three REVISE M-1, opus and sonnet REVISE R-1. M-2 and C-1 were accepted by all, and R-1 by deepseek. Adopted at `f697158`.
- **Run arb-unrwly501-r2** (chained, one extended round) at `f697158`: all three members accepted M-1, M-2, C-1 and R-1 unanimously.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,997,074 input and 116,007 output tokens, as reported by the providers;
- 1,434 s of accounted call time;
- 15 actionable findings;
- one accounting extension (1 round) for this chained run after arb-unrwly501-r1 round 1.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no public API or schema change; it adds nonprod-only runtime settings (CF_ACCESS_TEAM_DOMAIN, CF_ACCESS_AUD, CF_ACCESS_REQUIRED) and an operator script (minor). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/unrwly501/b501r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
