# ARB chair record — arb-unrwly507-r2: pre-launch plan archive (unrwly#507)

- **Run ID:** `arb-unrwly507-r2` (1 round of 1 reserved, after an accounting extension from arb-unrwly507-r1).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** unrwly#507 at `355f5837b0ac89323b100a9c47d32f42015fb0de` (base main `ebaa9401381df2f79ad46933faa74bc180e4c4b7`).
- **Verdict: APPROVED.** unrwly#507 may merge at exact head `355f5837b0ac89323b100a9c47d32f42015fb0de`. All three verified members unanimously accepted every candidate on the slate in this chained run.
- **Ledger slate digest:** `e0bc73782ceb148ef38b8e85879b92d4d81db5fab6f2ed25b582b6e4bdd3f22b` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/unrwly#507":"355f5837b0ac89323b100a9c47d32f42015fb0de"},"items":["M-1"],"ledger_slate_sha256":"e0bc73782ceb148ef38b8e85879b92d4d81db5fab6f2ed25b582b6e4bdd3f22b","run_id":"arb-unrwly507-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-unrwly507-r2`
- **Citation slate digest (SHA-256 of the fence body):** `5445e2c7c650df051b4382775669951c93911c266e8e1a90327f852002a906d1`
- **Ledger slate digest:** `e0bc73782ceb148ef38b8e85879b92d4d81db5fab6f2ed25b582b6e4bdd3f22b`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/unrwly#507 merge at its exact head?
- **Change:** moves the stale pre-launch `PLAN.md` to `docs/archive/PLAN-2026-11.md`, with an archive note. The root `PLAN.md` becomes a short list of open items that links `CHANGELOG.md`, including rotating the nonprod smoke token before 2027-03-20. It cites #501 for the Access runbook. A NEXT fragment is included.
- **Decision owner:** Pouya (pyousefi). The team-lead directed it as a backlog quick win (2026-12-20), under standing authority.
- **Independent review:** the Codex CLI seat (GPT-6) returned APPROVE.
- **Board:** in `arb-unrwly507-r1` round 1, claude-opus rejected M-1 because `PLAN.md` cited a runbook that is not yet on main. This was fixed, and the chained run `arb-unrwly507-r2` balloted the corrected head after an accounting extension.
- **Chair checks:** the changelog contract was clean, and `npm test` passed 1731+1037.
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
- manifest_sha256: 366c49948ba84fb72bd3d02b23d0ca4110680ab92909407d97e5edd6d5b8fccc (resolver-manifest-v1)
- binding_sha256: 5d0f0a4ab6416806647f43a78d9300be824ef435175bea191e06816bd7fe4909 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@80304fabc9d47054652c80288dc3255409db0a58:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T15:43:36.363453+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T15:43:39.591454+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T15:43:42.419248+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verJSON/unrwly#507 at its exact head: the stale plan is archived under docs/archive with a dated note, and the root PLAN.md lists only open items, including rotating the nonprod smoke token before 2027-03-20, and it cites #501 for the Access runbook instead of claiming main has it

## Ballots

- **Run arb-unrwly507-r1** round 1 at `096d049`: claude-opus REJECT M-1 (a runbook citation not yet on main); claude-sonnet and deepseek ACCEPT. Adopted at `355f583`.
- **Run arb-unrwly507-r2** (chained, one extended round) at `355f583`: all three members accepted M-1 unanimously.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 905,487 input and 18,135 output tokens, as reported by the providers;
- 231 s of accounted call time;
- 0 actionable findings;
- one accounting extension (1 round) for this chained run after arb-unrwly507-r1 round 1.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/unrwly507/b507r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
