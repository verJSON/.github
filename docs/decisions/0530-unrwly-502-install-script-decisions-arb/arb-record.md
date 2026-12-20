# ARB chair record — arb-unrwly502-r2: install-script decisions in allowScripts (unrwly#502)

- **Run ID:** `arb-unrwly502-r2` (1 round of 1 reserved, after an accounting extension from arb-unrwly502-r1).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** unrwly#502 at `0edc20e13fc7253b794834a2eea5bfc86fe6fd1e` (base main `ebaa9401381df2f79ad46933faa74bc180e4c4b7`).
- **Verdict: APPROVED.** unrwly#502 may merge at exact head `0edc20e13fc7253b794834a2eea5bfc86fe6fd1e`. All three verified members unanimously accepted every candidate on the slate in this chained run.
- **Ledger slate digest:** `8bf51aa4e3da3416137c3cbd393e70cd943300a35358bbde787a185b41f75fba` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/unrwly#502":"0edc20e13fc7253b794834a2eea5bfc86fe6fd1e"},"items":["M-1","R-1"],"ledger_slate_sha256":"8bf51aa4e3da3416137c3cbd393e70cd943300a35358bbde787a185b41f75fba","run_id":"arb-unrwly502-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-unrwly502-r2`
- **Citation slate digest (SHA-256 of the fence body):** `0fb571bd9c4c7c2bbdea2a297aaf922aac8f5d95acdb82e56107476c2084985c`
- **Ledger slate digest:** `8bf51aa4e3da3416137c3cbd393e70cd943300a35358bbde787a185b41f75fba`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/unrwly#502 merge at its exact head?
- **Change:** `package.json` `allowScripts` approves, by bare name, the five locked packages whose install scripts npm 11.20 already runs: esbuild, fsevents, prisma, unrs-resolver and @prisma/engines. What runs is unchanged, and installs stop warning. `scripts/install-script-decisions.test.mjs` requires that keys are bare names, that every value is a boolean, and that the decided set equals the locked packages with install scripts. NEXT fragment (patch).
- **Decision owner:** Pouya (pyousefi). The team-lead directed it as quick win #1 of the 2026-12-20 unrwly review, under standing authority.
- **Independent review:** the Codex CLI seat (GPT-6) returned REQUEST_CHANGES in round 1. The first version's premise was wrong: npm runs unreviewed scripts, so denying them would have changed behaviour. Version-keyed decisions were also ineffective. Both were fixed. Round 2 returned APPROVE, with one low finding (non-boolean values), which was fixed in the board.
- **Board:** a tight board with no discovery round. `arb-unrwly502-r1` round 1 at `2ad68dc`: claude-opus asked to revise R-1 for that low finding. It was fixed at `0edc20e`, and the chained run `arb-unrwly502-r2` balloted that head after an accounting extension.
- **Chair checks:** run on verjson-dev-1 with Node 26.13.1 and npm 11.20.0.
  - At `2ad68dc`: `npm ci --foreground-scripts` runs the same scripts as main and prints no unreviewed-scripts warning; `npm test` 1733+1037 pass.
  - At `0edc20e`: the new test and every-test-runs pass 7/7, and eslint is clean.
  - The changelog contract and the NEXT check pass (prepare).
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
- manifest_sha256: caa069157cac6606a3a17310d431862b4053af7e967dbcf57080e1486388fa81 (resolver-manifest-v1)
- binding_sha256: bab9863f503534ad8e2d0a82f67074092a5a52a99fe0f83ee70494aa5c11f6b9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@4d05bddb20a6bb03994b3825aa26c5807054efc6:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T14:47:15.336788+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T14:47:19.032110+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T14:47:21.571577+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verJSON/unrwly#502 at exact head 0edc20e: package.json allowScripts approves by bare name the five locked packages whose install scripts npm 11.20 already runs (esbuild, fsevents, prisma, unrs-resolver, @prisma/engines), so installs stop warning and run the same scripts as before
- **R-1:** The test keeps the decisions honest: keys must be bare names (covering every version), every value must be true or false, the decided set must equal the locked packages with install scripts, and a workspace or aliased package with scripts fails until it gets its own rule

## Ballots

- **Run arb-unrwly502-r1** round 1 at `2ad68dc`: claude-opus ACCEPT M-1 and REVISE R-1 (value type unchecked); claude-sonnet and deepseek ACCEPT both. Adopted at `0edc20e`.
- **Run arb-unrwly502-r2** (chained, one extended round) at `0edc20e`: all three members accepted M-1 and R-1 unanimously.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 649,589 input and 41,214 output tokens, as reported by the providers;
- 532 s of accounted call time;
- 0 actionable findings;
- one accounting extension (1 round) for this chained run after arb-unrwly502-r1 round 1.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change: an install-policy field in package.json and a test (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/unrwly502/b502r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
