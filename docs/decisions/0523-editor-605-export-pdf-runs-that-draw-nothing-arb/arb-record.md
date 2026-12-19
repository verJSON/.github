# ARB chair record — arb-ed605-r1: export-pdf runs that draw nothing pass bounds and overlap checks (verjson-editor#618)

- **Run ID:** `arb-ed605-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-19 (UTC)
- **Subject head:** verjson-editor#618 at `fa88bb67056042f10bc67847560ee218025016fb` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`). Discovery ran at `002d582d4ecf31d4843345d917ed33c0c6ac5247`.
- **Verdict: APPROVED.** verjson-editor#618 may merge at exact head `fa88bb67056042f10bc67847560ee218025016fb`. All three verified members accepted every candidate on the revision-2 slate.
- **Ledger slate digest:** `27b09e12bdc00fb1815cc73906461ac05ccd0e661a4cbe5335f1f7c952e529b1` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#618":"fa88bb67056042f10bc67847560ee218025016fb"},"items":["M-1","C-1","R-1","R-2","R-3"],"ledger_slate_sha256":"27b09e12bdc00fb1815cc73906461ac05ccd0e661a4cbe5335f1f7c952e529b1","run_id":"arb-ed605-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed605-r1`
- **Citation slate digest (SHA-256 of the fence body):** `2defed401a0bf4cc875a1a73725e1bb9172d7aad3df494c34583074ce04dfa99`
- **Ledger slate digest:** `27b09e12bdc00fb1815cc73906461ac05ccd0e661a4cbe5335f1f7c952e529b1`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#618 merge at its exact head?
- **Change** (closes #605, private `@verjson/editor-export-pdf`):
  - tests for the hang strips (items 1-3);
  - two false refusals fixed: a code run of spaces counted as an obstacle, and a hang's second run past the column or cell edge (item 4, allowed because layout produces it and it draws nothing, while it must still sit on its line);
  - hanging spaces drawn as plain spaces with no link or underline, so word breaks stay in the PDF text;
  - `ExportLayoutMismatchError.reason` at every throw site, with `blockId` unchanged (item 5);
  - a shadowing local renamed (item 6) and the #594 test's reason pinned (item 7).
- **Decision owner:** Pouya (pyousefi). The owner's directive (2026-12-17) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval. Under the interim owner-token rule (verjson-access#90) the chair does not merge; the owner runs the pinned merge.
- **Implementation and code review:** a subagent implemented it in a worktree. Four claude-opus-5-5 code-review passes found five defects (linked hanging spaces drew an underline and link; inaccurate reasons; advance wording; a lost word-break space; an untested code-branch space draw), all fixed before discovery.
- **Chair checks at the head** (local, Node 26.15.0): `packages/export-pdf` build, typecheck, vitest 214/214, eslint, changelog contract and `check-pr`; mutation checks for the tests added after discovery (moved-hang run-boundary, TOC geometry, linked code-space underline band).
- **Out of scope, noted:** two standard-font paragraphs at line spacing 0.8 are still refused for overlap, because standard fonts use the advance box.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: a449ad0fbc246129169672ce6fd7a39699b5807d8354af1e918bbffe6fcef6af (resolver-manifest-v1)
- binding_sha256: e179bd1c5459a4c95be1192f16f55c31457b2ac8ee47072fbc31cc9b88c0a6df (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@a2a73e2945633fc559d2123f01bb49de035cd7c3:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T10:36:50.279181+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T10:36:52.924557+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T10:36:55.680603+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#618 at exact head fa88bb6: runs that draw nothing pass the PDF bounds and overlap checks, hanging spaces are drawn as plain spaces, and ExportLayoutMismatchError names the refusing check (closes #605)
- **C-1:** Item 4 decision: a run that draws nothing may lie past the column or cell edge, because layout produces it; it must still sit on its line (run-boundary), and no run with ink is exempt
- **R-1:** Hanging spaces stay in the PDF text as plain spaces (word breaks survive extraction in body, cell and code paragraphs) with no link or underline
- **R-2:** ExportLayoutMismatchError carries a reason (structure, geometry, bounds, overlap, advance, run-boundary, alignment) that names the check at every throw site, with blockId unchanged; the #594 test asserts run-boundary
- **R-3:** Each new test fails without the guard it pins (mutation table in the PR body); the fragment declares impact patch for a private workspace

## Ballots

- **Discovery** (`arb-ed605-r1`, at `002d582`): claude-opus CHANGES (README said hanging spaces are not drawn), claude-sonnet MERGE (five proposals), deepseek CHANGES (TOC reasons; README). All defects and the in-scope proposals adopted at `fa88bb6`.
- **Round 1** (revision 1, slate `469612f38a39e51cc0e1cc67a4caa725738a43baf3c51d57704afc2136f3e125`, head `fa88bb6`): claude-opus ACCEPT x4 and REVISE R-3, claude-sonnet ACCEPT x4 and REVISE R-3 (PR body test count and mutation table stale for the tests added at fa88bb6), deepseek ACCEPT x5. Adopted at revision 2: the chair ran the three missing mutations and refreshed the PR body.
  - Recorded response SHA-256: claude-opus `fa8402d2e556e32899219aab3af78a7dc009b435127fc9fee856c1f1e9745b5a`, claude-sonnet `cfe51f64ea9ede798582311aeb98f37baec226ee593de62997b6a85d5a9eabc2`, deepseek `ab3f3a8025f4285a1b37fe0998e067e2ae82a3e05d71c94b61fe419405cab84d`.
- **Chair error, voided:** the first revision-2 build re-read the moving `verJSON/.github` main into the charter's source pins, so `begin` refused it (the charter cannot change during a run) and the three ballots cast on that digest were never recorded. They are kept in `void-r2/` and accounted as failed calls. The kit now keeps revision 1's pins; revision 2 was rebuilt and balloted again.
- **Round 2** (revision 2, slate `27b09e12bdc00fb1815cc73906461ac05ccd0e661a4cbe5335f1f7c952e529b1`): claude-opus ACCEPT x5, claude-sonnet ACCEPT x5, deepseek ACCEPT x5.
  - Recorded response SHA-256: claude-opus `b6c7566b3f8babdb06e2fa6b99d82e7c59d551d78d227180a55fd5b6cc3b58fb`, claude-sonnet `78755a2294bceffb17b409878a5c20b456d1bc32314417960ce9f704863d44ae`, deepseek `3796dc7e88dbfeb4dfca81a911782b33232674115db34e8f4b6d087010118066`.

## Process accounting

The decision's log covers the run:
- 12 substantive calls by counted members, 3 of them failed;
- 2,490,720 input and 168,089 output tokens, as reported by the providers;
- 1,743 s of accounted call time;
- 13 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no change to a shipped API: `@verjson/editor-export-pdf` is a private workspace; the new `reason` field is additive on its error class (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b605/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
