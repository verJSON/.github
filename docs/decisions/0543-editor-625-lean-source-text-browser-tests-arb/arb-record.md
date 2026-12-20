# ARB chair record — arb-ed625-r1: source-text browser tests folded where unit tests pin them (verjson-editor#625)

- **Run ID:** `arb-ed625-r1` (1 round of 2 reserved, no extension).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-editor#625 at `a8513c14d24890e5e82b61193951607f8b085eac` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`).
- **Verdict: APPROVED.** verjson-editor#625 may merge at exact head `a8513c14d24890e5e82b61193951607f8b085eac`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `d91e0b81120ba81aa1f3f7c3fa338656cb6aa83c32304843a473c4465e16ef1b` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#625":"a8513c14d24890e5e82b61193951607f8b085eac"},"items":["M-1","R-1","R-2"],"ledger_slate_sha256":"d91e0b81120ba81aa1f3f7c3fa338656cb6aa83c32304843a473c4465e16ef1b","run_id":"arb-ed625-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed625-r1`
- **Citation slate digest (SHA-256 of the fence body):** `01cf8830ba9b5a319de9f14c0054fef13c54aa3ac8b4e10f6a1d3c4ed8524253`
- **Ledger slate digest:** `d91e0b81120ba81aa1f3f7c3fa338656cb6aa83c32304843a473c4465e16ef1b`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#625 merge at its exact head?
- **Change** (test-only, owner lean-tests directive 2026-12-20): source-text browser cases that unit tests now pin are folded, and the source/default pairs are merged with their controls. Browser tests go from 30 to 25, and two unit tests are added. Nothing shipped changes.
- **Decision owner:** Pouya (pyousefi), under the standing authority (portal, 2026-12-11). The team-lead merges after green exact-head CI.
- **Independent distinct-family review** (Codex CLI, GPT-6): CHANGES twice, about lost formatting and selection assertions, the HTML on the drop fixture, and the file paste. All were addressed. MERGE at `a8513c1`.
- **Chair checks at `a8513c1`** (verjson-ci-dev): full CI script plan, with browser at 233. The two mutations each fail a new unit test. The test-second and wall-time deltas were measured and are small; the PR body reports them as such.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 30853f270b76dec1bf045404c3ab005cd1026a3a41d82adbc8fa03b82b0a1524 (resolver-manifest-v1)
- binding_sha256: 93388529258e1e6814119bc769e4ef10199b17768edd2a32ca8e9a15a295ab9a (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@6e1dbe8aca7bf84c23ae1517e285ef382fae3803:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T19:25:59.270619+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T19:26:01.897513+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T19:26:03.694423+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#625 at exact head a8513c1: source-text browser cases that unit tests pin are folded and mode pairs merged with their controls (30 to 25 browser tests, +2 unit tests); test-only
- **R-1:** Every behaviour a removed or merged browser test asserted is still asserted: line splitting, plain text over HTML, exact spaces, no marks and a kept selection in unit tests; the rich paste, HTML-only and textless drops, file paste, real clipboard, file import and every Suggesting refusal in the browser
- **R-2:** The PR body states the test delta as measured: 30 to 25 browser tests, +2 unit tests, a small test-second gain and no clear wall-time change

## Ballots

- **Round 1** (revision 1, slate `d91e0b81120ba81aa1f3f7c3fa338656cb6aa83c32304843a473c4465e16ef1b`, head `a8513c1`): claude-opus ACCEPT x3, claude-sonnet ACCEPT x3, deepseek ACCEPT x3.
  - Recorded response SHA-256: claude-opus `d2ea12a570d131a305de17c0f74863ac7fa39183ffc01d947f2bbae5a89c7d12`, claude-sonnet `b83cfece23a86b891f343a26775512c648e56584184d297dcabb4f5952e142c6`, deepseek `ce4039c4efb628d0406a8ea9944f707855846bee0833efe543a3fe3ed670868b`.
- **Prepare checks:** `ed-contract` passed. `ed-next` reported "no NEXT change", as expected: `NEXT/README.md` asks for a fragment only for changes that affect behaviour, pins, docs or config, and this PR changes tests only. `changelog.py check-pr` passes.

## Process accounting

The decision's log covers the run:
- 3 substantive calls by counted members, 0 of them failed;
- 274,147 input and 13,487 output tokens, as reported by the providers;
- 136 s of accounted call time;
- 0 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change: tests only, nothing `@verjson/editor` ships changes. No NEXT fragment is required (the changelog contract passes). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b625/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
