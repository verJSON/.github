# ARB chair record — arb-unrwly503-r1: nonprod requires Cloudflare Access (unrwly#503)

- **Run ID:** `arb-unrwly503-r1` (1 round of 2 reserved, no extension).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** unrwly#503 at `a14cb6936a971001d2b42496bd71bdf6c1781307` (base main `f6971589de8aa2bc93b1de5874b454fd3b4221dc`).
- **Verdict: APPROVED.** unrwly#503 may merge at exact head `a14cb6936a971001d2b42496bd71bdf6c1781307`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `c02a699022b67ec4d1c48b7d29c8162622e5f28142a8f15ae09b9f4e27430432` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/unrwly#503":"a14cb6936a971001d2b42496bd71bdf6c1781307"},"items":["M-1","C-1"],"ledger_slate_sha256":"c02a699022b67ec4d1c48b7d29c8162622e5f28142a8f15ae09b9f4e27430432","run_id":"arb-unrwly503-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-unrwly503-r1`
- **Citation slate digest (SHA-256 of the fence body):** `aa30c145fe456e6a7c5bb2a2dd9b33ad4206dc69780b465a0cbc771026d4ea5c`
- **Ledger slate digest:** `c02a699022b67ec4d1c48b7d29c8162622e5f28142a8f15ae09b9f4e27430432`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/unrwly#503 merge at its exact head?
- **Change:** nonprod web sets `CF_ACCESS_REQUIRED=true` in `docker-compose.nonprod.yml`, outside the secrets render. It also adds a compose contract test (only nonprod requires Access), the runbook step 6 wording and a NEXT fragment. It stacks on #501 at `f697158` and deploys with or after #501.
- **Decision owner:** Pouya (pyousefi). The owner's go came on the portal on 2026-12-20 ("go" and "Go for nonprod cf gate"). The live Access gate was applied and verified the same day, and the two Access variables are set in UNRWLY Staging.
- **Independent review:** the Codex CLI seat (GPT-6) approved, with one low finding about wording, which was fixed.
- **Chair checks:** `shared-host-compose.test.py` passed; `deploy-broker.test.py` passed, so the broker's validator accepts the new entry; the changelog contract and NEXT check passed.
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
- manifest_sha256: 6c02898494eae2d6af407de4370af959aec871c372b8492f13b6c916eb5d91db (resolver-manifest-v1)
- binding_sha256: 975fd7d2afa129cca3d75cc651bc416894debb269eea7a7ec6df6309bc4b156d (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@26e9607d3ca9eae79babbe4d36a3e9e805b041c2:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T15:09:44.273981+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T15:09:46.910940+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T15:09:49.223412+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verJSON/unrwly#503 at its exact head: nonprod web sets CF_ACCESS_REQUIRED=true in docker-compose.nonprod.yml, so with #501 deployed a lost secrets render refuses every request; production never sets it
- **C-1:** Release order is stated: nonprod is released with this flag only while CF_ACCESS_TEAM_DOMAIN and CF_ACCESS_AUD are present in UNRWLY Staging, otherwise every request is refused

## Ballots

- **Round 1** (revision 1): all three members accepted M-1 and C-1 unanimously.

## Process accounting

The decision's log covers the run:
- 3 substantive calls by counted members, 0 of them failed;
- 326,506 input and 6,977 output tokens, as reported by the providers;
- 100 s of accounted call time;
- 0 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/unrwly503/b503/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
