# ARB chair record — arb-ai1010-r1: NEXT duplicate identity hotfix (verjson-ai#1010)

- **Run ID:** `arb-ai1010-r1`.
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-ai#1010 at `bb8c9764b7f2ceec2e76f7eb95d6c2f18542abc8` (base main `40a80da785dd87310d0cf36d76e333b71e2fc6c1`). No separate discovery round ran; one independent code-review pass (claude-opus-5-5) preceded the board and found no defects.
- **Verdict: APPROVED.** verjson-ai#1010 may merge at exact head `bb8c9764b7f2ceec2e76f7eb95d6c2f18542abc8`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `f85fc0fa67bb9e708880d5dcc5250eb961bd0b1f070f5fbc8bf7195592816a1b` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1010":"bb8c9764b7f2ceec2e76f7eb95d6c2f18542abc8"},"items":["M-1","C-1","C-2"],"ledger_slate_sha256":"f85fc0fa67bb9e708880d5dcc5250eb961bd0b1f070f5fbc8bf7195592816a1b","run_id":"arb-ai1010-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1010-r1`
- **Citation slate digest (SHA-256 of the fence body):** `609c65e6d7ae526cc68639f88a40701e33d5e5e5bbd6aaf223e824b8ec0cbadc`
- **Ledger slate digest:** `f85fc0fa67bb9e708880d5dcc5250eb961bd0b1f070f5fbc8bf7195592816a1b`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1010 merge at its exact head?
- **Change:** #1003 and #1004 each added a NEXT fragment with `issue: 973`. Each passed alone; merged together (phase 1 of the #1006 cleanup) they make the pinned changelog engine reject main with `duplicate identity issue:973`, failing changelog contract, generated artifacts and CI on every new pull request (#1009). #1010 re-keys the #1004 fragment to `issue: 1004` with `refs: 973` and renames the file to match; the release-note text is unchanged.
- **Decision owner:** Pouya (pyousefi). The owner asked on 2026-12-17 to go through the branches and fix and merge the open PRs (verjson-ai#1006); the standing authority (portal, 2026-12-11) lets independent adversarial review replace the owner's approval.
- **Chair checks at the head** (trusted runner, Node 26.13.1): `scripts/changelog-contract.test.sh` fails on main and passes at the head; the pinned engine's `changelog.py validate` for base..head exits 0. The NEXT additions-only check does not apply, because the change renames an existing fragment.
- **Round 1** (revision 1): all three members accepted every candidate.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 67654b9d002908b4cb6a8f3765724e37da2224026d02e27fcc3572a25eeef694 (resolver-manifest-v1)
- binding_sha256: 68c5f6889a3d760018bf4c0fabc7856744be365b0d683fb942d3c1e75af48a1e (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T22:38:45.677092+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T22:38:49.865478+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T22:38:51.913545+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1010 MAY merge at exact head bb8c9764b7f2ceec2e76f7eb95d6c2f18542abc8: it removes the duplicate `issue: 973` identity that makes main fail the changelog contract, without changing any release-note text
- **C-1:** The renamed fragment satisfies the NEXT/README.md identity grammar: the filename identity 1004 matches `issue: 1004`, the date 2026-12-17 matches `date:`, `refs: 973` names an issue in this repository and does not repeat the fragment's own issue, and `issue:` may name a pull request in this repository (#1004 added the fragment)
- **C-2:** After the change every NEXT/ fragment has a unique identity (issues 1000, 1001, 1003, 973, 999, 1004 and id 20261216T081927Z), and nothing in the tree references the old filename

## Ballots

- **arb-ai1010-r1, round 1** (revision 1, slate `f85fc0fa67bb9e708880d5dcc5250eb961bd0b1f070f5fbc8bf7195592816a1b`, head `bb8c976`): claude-opus ACCEPT x3, claude-sonnet ACCEPT x3, deepseek ACCEPT x3.
  - Recorded response SHA-256: claude-opus `eddeea90f34d1f33f1b8cd88f38f5597a55b61a51940ee87a5783bbab31cf659`, claude-sonnet `7d726042284d8a9afc1d0201537389bf464f8f535bc744d7be4ef123b19f98a3`, deepseek `9633783bd1d919a823d907362a417a1f39ca4c2cf283cf3b42eb0ced85d12030`.

## Process accounting

The decision's log covers the run:
- 3 substantive calls by counted members, 0 of them failed;
- 647,754 input and 13,195 output tokens, as reported by the providers;
- 113 s of accounted call time;
- 0 actionable findings.

The independent code-review passes before the board are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline. A one-file hotfix needed no separate discovery round; the ballot prompt asked each member to check every claim against the head independently. Lesson for the chair: when two PRs that each add a NEXT fragment are adjudicated together, run the changelog contract on their combined tree before merging the second.

## Files (`/home/aiciv/arb-runs/vai-p2/b1010/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
