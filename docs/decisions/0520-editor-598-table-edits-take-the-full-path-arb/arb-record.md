# ARB chair record — arb-ed598-r1: a table edit earns no single-paragraph analysis (verjson-editor#617)

- **Run ID:** `arb-ed598-r1` (1 round of 2 reserved, no extension).
- **Date:** 2026-12-19 (UTC)
- **Subject head:** verjson-editor#617 at `36eff6f225b8c3cfed82adc5395f90db56aa4b2b` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`). Discovery ran at `bd343992bc57d050fc5bbb49b870f5ecf837e45c`.
- **Verdict: APPROVED.** verjson-editor#617 may merge at exact head `36eff6f225b8c3cfed82adc5395f90db56aa4b2b`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `a092f4b5ebd475fcc7bfd4e4cc2113c95c5cb7feddfb71ce17372c4039c0bcae` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#617":"36eff6f225b8c3cfed82adc5395f90db56aa4b2b"},"items":["M-1","R-1","R-2"],"ledger_slate_sha256":"a092f4b5ebd475fcc7bfd4e4cc2113c95c5cb7feddfb71ce17372c4039c0bcae","run_id":"arb-ed598-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed598-r1`
- **Citation slate digest (SHA-256 of the fence body):** `30c9c66929bbf4d620c1231808d02100686a0e6ed1a1e2dbb5a46074dcbae816`
- **Ledger slate digest:** `a092f4b5ebd475fcc7bfd4e4cc2113c95c5cb7feddfb71ce17372c4039c0bcae`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#617 merge at its exact head?
- **Change** (closes #598, test only): a property test in `packages/input/test/single-paragraph-change.test.ts` puts a table between paragraphs and changes one top-level block in place per case: text, deletion or bold in a cell; a table replaced by a paragraph keeping its id; a paragraph replaced by a table or a divider keeping its id. Each case gives `singleParagraphChange` null, a dirty set of exactly the changed block, and the accessibility mirror outline and announcement of full reconciliation.
- **Decision owner:** Pouya (pyousefi). The owner's directive (2026-12-17) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval. Under the interim owner-token rule (verjson-access#90) the chair does not merge; the owner runs the pinned merge.
- **Chair checks** (local, Node 26.15.0): `npm ci`, `build:packages`, `packages/input` typecheck and vitest (398/398 at `bd34399`; the file 13/13 at the head), eslint, changelog contract and `check-pr`. Mutation: removing both halves of the paragraph-kind check, or either half alone, fails the new test (re-run at the head).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: d0c4b75de621254b2fe5702699147350435f69630bda0fec65762518ffd86d36 (resolver-manifest-v1)
- binding_sha256: 46d12562a5d568ea53ab4ad014355ded5826f87167bd70bed80c249f6201a9ec (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@b7f42cc62c98f9cc6509cd24f84febf5315f879f:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T09:27:27.594741+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T09:27:30.174939+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T09:27:32.455355+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#617 at exact head 36eff6f: a property test pins that a table edit or a block replaced across kinds earns no single-paragraph analysis (closes #598)
- **R-1:** The test isolates the paragraph-kind check: each case changes one top-level block in place with its id and index, and removing either half of the check fails it
- **R-2:** The acceptance of #598 is met (cell edit and table replacement give null and the same mirror outline and announcement as full reconciliation); the fragment declares impact patch for a test-only change

## Ballots

- **Discovery** (`arb-ed598-r1`, at `bd34399`): claude-opus MERGE, claude-sonnet MERGE, deepseek MERGE; no defects. Adopted at `36eff6f`: exact dirty set, a divider replacement arm, a comment on the single-section fixture.
- **Round 1** (revision 1, slate `a092f4b5ebd475fcc7bfd4e4cc2113c95c5cb7feddfb71ce17372c4039c0bcae`, head `36eff6f`): claude-opus ACCEPT x3, claude-sonnet ACCEPT x3, deepseek ACCEPT x3.
  - Recorded response SHA-256: claude-opus `db478f9dce0d5aa6dc94918342362bd6503de96558a33213664d5c09aeba001d`, claude-sonnet `f3a9a0d417269478630d1cc0b15c231a29e17fd056f74def9476c9885d2041fb`, deepseek `96f99b0141ab27e4537727426c0687c4cbb00cb21e1b7aa00e4c6d91311a8ce4`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,498,631 input and 62,183 output tokens, as reported by the providers;
- 683 s of accounted call time;
- 6 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or API change: test only, fragment impact patch. The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b598/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
