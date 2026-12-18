# ARB chair record — arb-ed592-r1: verjson-editor toolbar context menu during a drag (verjson-editor#602)

- **Run ID:** `arb-ed592-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#602 at `f2782e325d92e5fba64b85b4196550b1a713dcee` (base main `edd5311fa35a7cccad09b9daf8fab6c43f736908`).
- **Verdict: APPROVED.** verjson-editor#602 may merge at exact head `f2782e325d92e5fba64b85b4196550b1a713dcee`. All three verified members unanimously accepted every candidate on the revision-2 slate; round 1's REVISEs corrected the chair's evidence lines and two wordings.
- **Ledger slate digest:** `006884d43acee2f4f1b1a96988192c17b35b95438e10401cdec487e779a66362` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#602":"f2782e325d92e5fba64b85b4196550b1a713dcee"},"items":["M-1","C-1","R-1"],"ledger_slate_sha256":"006884d43acee2f4f1b1a96988192c17b35b95438e10401cdec487e779a66362","run_id":"arb-ed592-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed592-r1`
- **Citation slate digest (SHA-256 of the fence body):** `4af5e675c6a523f59ce7d0595dcccdfba49feab1e9c9988922ca143e78aa2998`
- **Ledger slate digest:** `006884d43acee2f4f1b1a96988192c17b35b95438e10401cdec487e779a66362`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#602 merge at its exact head? #602 closes #592 (raised by deepseek-v4-pro in the #590 board): the selection toolbar's capture contextmenu handler keeps the selection drag going only for a secondary press on the drag pointer while the primary button is held; a primary-button context menu (macOS Ctrl+click) or one from another pointer still ends it.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Tight board:** no separate discovery round (a one-condition fix with tests); two rounds reserved (precedent: verJSON/.github ADR 0490).
- **Review before push:** implemented by an agent session; one independent claude-opus-5-5 pass found the primary-button case (fixed, with a test that fails on the first version).
- **Checks:** the implementer, Node 26.15.0, one job at a time with one worker: toolbar spec 48, full functional browser project 238, `tsc`, lint, changelog contract. Chair light receipts via `prepare_review.py`, no blocking result.
- **Hosted CI at the head:** CI run 50225713305 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50225713075), generated artifacts (50225713329) and AI review authorization arm (50225712953) succeeded at the first attempt; mergeStateStatus CLEAN at finalization.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: c116e6947c543d2dfc70533bb319000450f10c2879984ad48e807a4d09d12075 (resolver-manifest-v1)
- binding_sha256: 8ed929b08a8bde2dd065a4c0ca488f45c70e7d116f4ab082d2918e4ee8be49e8 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@327a45ab1b9511c0c917c56d75bba20e66a40636:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T04:35:07.135439+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T04:35:11.051371+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T04:35:12.973475+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#602 MAY merge at exact head f2782e325d92e5fba64b85b4196550b1a713dcee; the change introduces no defect
- **C-1:** Fix: the capture contextmenu handler returns without ending the selection drag only when the event comes from the drag pointer (a MouseEvent without pointerId is taken to be the mouse), is not a primary-button press (button !== 0) and the primary button is still held (buttons & 1); every other context menu, including a primary-button one such as a macOS Ctrl+click whose release the native menu swallows and one from another pointer, still ends the drag, so no drag can stick; keyboard context menus are already ended by the non-modifier keydown; impact patch
- **R-1:** Tests: real PointerEvent and MouseEvent context menus built in the page (Playwright's dispatchEvent would make a plain Event); a secondary press with buttons 3 during a held primary drag keeps the toolbar hidden and the attribute absent until the primary release (fails on main, where every context menu ended the drag); a primary-button context menu with ctrlKey and no release still ends the drag (fails on the PR's first version 8217a44); a pen's context menu ends a mouse drag (a regression guard that passes on main too, pinning that other pointers keep ending it)

## Ballots

- **Round 1** (revision 1, slate `74c1478708fddc8f0ee884a4b4a955c45b13c0d01c8ef6d5a762644dd152d539`, head `f2782e3`): claude-sonnet ACCEPT ×3; claude-opus REVISE ×3 and deepseek REVISE ×3, all on evidence lines (the chair's slate cited the pre-existing onPointerDown condition and an unchanged older test) plus two wording points (C-1: a MouseEvent without pointerId is taken to be the mouse; R-1: not every new test fails without the fix). All adopted at revision 2.
  - Recorded response SHA-256: claude-opus `48dc9f0eb137284662549370193df0c5eb66919ec65976071144dd9912a3e384`, claude-sonnet `d05778659c1c34da919960c8935a7d5e8918502620adfcca46df081bab68bc9f`, deepseek `23b98eaf18432e271dc82dd95e23a1b221198d3e5f39b96fe7fc3356f304afb2`.
- **Round 2** (revision 2, slate `006884d43acee2f4f1b1a96988192c17b35b95438e10401cdec487e779a66362`, same head): claude-opus ACCEPT ×3, claude-sonnet ACCEPT ×3, deepseek ACCEPT ×3.
  - Recorded response SHA-256: claude-opus `9dcb615942841140cf7897dd809e8f9be55f69dce007b3f65a1288a2e5aa748c`, claude-sonnet `393e3c2b852e13d234ffae2ac170d54e14d5b16c994b62f4b5931da15e19f416`, deepseek `5b5f8610f047997e57ee9d2495b5d0ce7f8fc591406f475cd8d18dc5b2b9484c`.
- **Retained dissent** carried into revision 2: the six round-1 REVISEs with their adopted dispositions.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 601,315 input and 61,116 output tokens, as reported by the providers;
- 657 s of accounted call time;
- 0 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

One finding for the chair's tooling: evidence lines located by the first match of a short pattern landed on pre-existing code in round 1; the chair now cites unique patterns. No schema change is indicated. A tight board with two rounds reserved absorbed the corrections without a new run.

## Files (`/home/aiciv/arb-runs/cto-editor/b592/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
