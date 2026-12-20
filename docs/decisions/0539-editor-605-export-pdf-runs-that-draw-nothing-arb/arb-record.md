# ARB chair record — arb-ed605-r3: export-pdf runs that draw nothing pass bounds and overlap checks (verjson-editor#618)

- **Run ID:** `arb-ed605-r3` (1 round of 1 reserved, after accounting extensions from arb-ed605-r1 and arb-ed605-r2).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-editor#618 at `bfaf639f36aad8275ed85181e18bfe4e92794f9d` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`). Discovery ran at `fa88bb67056042f10bc67847560ee218025016fb`.
- **Verdict: APPROVED.** verjson-editor#618 may merge at exact head `bfaf639f36aad8275ed85181e18bfe4e92794f9d`. All three verified members unanimously accepted every candidate on the slate in this chained run.
- **Ledger slate digest:** `d713e38c5de6b6496608444625763dcbc2c65c64188d3bb43c539353fb465a35` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#618":"bfaf639f36aad8275ed85181e18bfe4e92794f9d"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"d713e38c5de6b6496608444625763dcbc2c65c64188d3bb43c539353fb465a35","run_id":"arb-ed605-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-ed605-r3`
- **Citation slate digest (SHA-256 of the fence body):** `7cbc77dff1c2bd7cf41abd1c2f45112c761ed5f54900f97508be71200b2abb2c`
- **Ledger slate digest:** `d713e38c5de6b6496608444625763dcbc2c65c64188d3bb43c539353fb465a35`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#618 merge at its exact head?
- **Change** (closes #605, private `@verjson/editor-export-pdf`):
  - tests for the hang strips (items 1-3);
  - two false refusals fixed: a code run of spaces counted as an obstacle, and a hang's second run past the column or cell edge (item 4, allowed because layout produces it and it draws nothing, while it must still sit on its line);
  - hanging spaces drawn as plain spaces with no link or underline, so word breaks stay in the PDF text;
  - `ExportLayoutMismatchError.reason` at every throw site, with `blockId` unchanged (item 5);
  - a shadowing local renamed (item 6) and the #594 test's reason pinned (item 7).
- **Decision owner:** Pouya (pyousefi). The owner's directive (2026-12-17) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval. The team-lead merges after green exact-head CI.
- **Implementation and code review:** a subagent implemented it in a worktree. Four claude-opus-5-5 code-review passes found five defects (linked hanging spaces drew an underline and link; inaccurate reasons; advance wording; a lost word-break space; an untested code-branch space draw), all fixed before discovery.
- **Independent distinct-family review** (Codex CLI, GPT-6, read-only, diff on stdin): CHANGES at `fa88bb6`, after arb-ed605-r1 had approved it (ADR 0523). The findings were TOC labels checked against raw paragraph boxes, an unbounded underline on a linked code run, soft-break tests that did not pin Span marked content, and an undocumented required constructor reason. All are fixed at `098903f` and `bfaf639`. The follow-up review at `bfaf639` returned MERGE with two nits, both addressed in the PR body.
- **Chair checks at `bfaf639`** (verjson-ci-dev, Node 26.13.1, the CI script plan): npm ci, build, typecheck, full `npm test` (export-pdf 217/217), lint, and the Playwright browser project (238). Mutation checks cover the new TOC label-hang test, the underline bounds refusal, and the corrected linked code-spaces row.
- **Filed:** #623. Body paragraphs draw no marked content, so their text is not in the structure tree. This was found while pinning Span membership and is out of scope here.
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T16:14:58.414734+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T16:15:01.840144+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T16:15:04.058627+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#618 at exact head bfaf639: runs that draw nothing pass the PDF bounds and overlap checks, hanging spaces are drawn as plain spaces, and ExportLayoutMismatchError names the refusing check (closes #605)
- **C-1:** Item 4 decision: a run that draws nothing may lie past the column or cell edge, because layout produces it; it must still sit on its line (run-boundary), and no run with ink is exempt
- **R-1:** Hanging spaces stay in the PDF text as plain spaces (word breaks survive extraction in body, cell and code paragraphs) with no link or underline
- **R-2:** ExportLayoutMismatchError carries a reason (structure, geometry, bounds, overlap, advance, run-boundary, alignment) that names the check at every throw site, with blockId unchanged; the #594 test asserts run-boundary
- **R-3:** Each new test fails without the guard it pins (mutation table in the PR body); the fragment declares impact patch for a private workspace
- **R-4:** The Codex seat findings at fa88bb6 are fixed: a TOC label meets a paragraph by its drawn extent, a linked code run underline stays in its cell and column, the soft-break tests read cell and code text inside Span marked content only (a body paragraph has none; #623), and the required constructor reason is documented

## Ballots

- **Run arb-ed605-r1** (discovery at `002d582`, rounds 1 and 2 at `fa88bb6`): APPROVED unanimously at revision 2 and archived as ADR 0523. Then the Codex seat asked for changes (three should-fix and one nit), which were fixed at `098903f` and `bfaf639`.
- **Run arb-ed605-r2** (chained, one round, at `bfaf639`, slate `d22bb1e7b9fcb53150e4e3129dae822b32eba12854d5525e601de55b674bd5c0`): claude-sonnet and deepseek ACCEPT x6. claude-opus ACCEPT x5 and REVISE R-3, because a mutation-table row was stale and the two new tests had no rows. The round limit was reached, so the correction was adopted in arb-ed605-r3, the PR body was fixed, and the chair re-ran the mutation.
  - Recorded response SHA-256: claude-opus `b72cd8d348ccf182cd215343d846b61500473969df6bf429bb9db5d25fdb1527`, claude-sonnet `61cd39ad4d918ed7259c8214b9f7ac7de4a32ef86b1fa880ab45c85b883c8c0d`, deepseek `59bc77348ea8d7753a08943b6ae307fda035a48e05c093c0587ff32b4f47f56c`.
- **Run arb-ed605-r3** (chained, one round, at `bfaf639`, slate `d713e38c5de6b6496608444625763dcbc2c65c64188d3bb43c539353fb465a35`): claude-opus ACCEPT x6, claude-sonnet ACCEPT x6, deepseek ACCEPT x6.
  - Recorded response SHA-256: claude-opus `ee52cdca631144ed7b88ae89eef7b35e51337c3daf7cebbd6f95dd04b0cbef43`, claude-sonnet `174f1bcb3bcd9c44739789d44e01b002da2f358db522da0399b8b70ae9d71553`, deepseek `3ea1294416c73f76362b5dc8b2fa4f972b5649e3c0040022f65f598e45b72231`.

## Process accounting

The decision's log covers the run:
- 18 substantive calls by counted members, 3 of them failed;
- 3,436,778 input and 241,888 output tokens, as reported by the providers;
- 2,586 s of accounted call time;
- 14 actionable findings;
- two accounting extensions (1 round each): arb-ed605-r2 after the head change voided arb-ed605-r1, and this run after arb-ed605-r2 reached its round limit with one REVISE.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no change to a shipped API: `@verjson/editor-export-pdf` is a private workspace that `@verjson/editor` does not ship. `ExportLayoutMismatchError` gains a `reason`, which its constructor now requires; every throw site passes one, and the NEXT fragment says so (patch). The two Claude members read the snapshot, and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b605d/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
