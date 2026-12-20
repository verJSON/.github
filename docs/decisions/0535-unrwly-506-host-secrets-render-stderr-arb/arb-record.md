# ARB chair record — arb-unrwly506-r1: host secrets render keeps its exit status without stderr (unrwly#506)

- **Run ID:** `arb-unrwly506-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** unrwly#506 at `bcdb52caae89c66a07ccad7713162b8b47dbb527` (base main `ebaa9401381df2f79ad46933faa74bc180e4c4b7`).
- **Verdict: APPROVED.** unrwly#506 may merge at exact head `bcdb52caae89c66a07ccad7713162b8b47dbb527`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `e2404b26d68cbd22d0548d4d89780c09ea1c2eedd839d5b480b8d67746b45014` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/unrwly#506":"bcdb52caae89c66a07ccad7713162b8b47dbb527"},"items":["M-1","C-1"],"ledger_slate_sha256":"e2404b26d68cbd22d0548d4d89780c09ea1c2eedd839d5b480b8d67746b45014","run_id":"arb-unrwly506-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-unrwly506-r1`
- **Citation slate digest (SHA-256 of the fence body):** `72754aa69da6b54574eb32d47907ad4787859b6feb46aab0888d4a1599cc18e5`
- **Ledger slate digest:** `e2404b26d68cbd22d0548d4d89780c09ea1c2eedd839d5b480b8d67746b45014`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/unrwly#506 merge at its exact head?
- **Change** (closes #469): every `host-secrets-render.sh` diagnostic now goes through `write_diagnostic`, which is defined first, and the dry run's CLI stderr goes through `tee -p`. A disabled run (exit 0), a refused run (exit 2) and a dry run therefore keep their own exit status when the stderr reader has gone away. Five regression tests were added, and four of them fail on the old script. A NEXT fragment is included. #469's TRUNC and DOCS items were already resolved on main, by #470 and by section 1a respectively. The PR body carries the owner's reinstall runbook.
- **Decision owner:** Pouya (pyousefi). The team-lead directed it as the first backlog quick win (2026-12-20), under standing authority.
- **Independent review:** the Codex CLI seat (GPT-6) ran two rounds. Round 1 returned REQUEST_CHANGES: a high finding (the runbook used a relative path inside a root-only directory), a medium finding (the dry-run CLI was still exposed to SIGPIPE) and a low one (wording). All three were fixed. Round 2 returned APPROVE, with one low finding (`install && tar` escaped `set -e`), which the board resolved.
- **Chair checks** (verjson-dev-1): `host-secrets-render.test.sh` passed in full, including the C read-fault fixture; the old script fails four of the new cases; shellcheck and the changelog contract were clean.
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T15:36:51.153917+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T15:36:54.367148+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T15:36:56.655465+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verJSON/unrwly#506 at its exact head: every host-secrets-render.sh diagnostic and the dry run's CLI stderr survive a stderr reader that went away, so disabled (0), refused (2) and dry runs keep their own exit status; closes #469 (TRUNC and DOCS already resolved on main)
- **C-1:** The change reaches the VPS only when the owner reinstalls the brokers from the merged commit, following the PR body runbook (absolute paths, both environments, checksum compare)

## Ballots

- **Round 1** (revision 1): claude-sonnet and deepseek accepted M-1 and C-1. claude-opus accepted M-1 and asked to revise C-1 (the runbook let `install && tar` escape `set -e`). Adopted through a PR-body edit; the head is unchanged.
- **Round 2** (revision 2): all three members accepted M-1 and C-1 unanimously.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,037,860 input and 53,167 output tokens, as reported by the providers;
- 688 s of accounted call time;
- 0 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/unrwly506/b506/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
