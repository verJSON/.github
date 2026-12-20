# ARB chair record — arb-ai1025-r3: PDF form-field limitation (verjson-ai#1025)

- **Run ID:** `arb-ai1025-r3`.
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-ai#1025 at `2c1428d47c3060e97fbde7f28672adda25d0c3be` (base main `8a7ce3a37f07ecbf9eaba1d6b0b4f04ca34ccb79`). No separate board discovery round ran: a distinct-family Codex review (five rounds, CLEAN at `bbd43dc`) served as discovery. This run chains from arb-ai1025-r1 (round 1 at `bbd43dc`, two REVISE votes applied at this head) and arb-ai1025-r2 (round 1 at this head, one shared REVISE to M-1's acceptance wording).
- **Verdict: APPROVED.** verjson-ai#1025 may merge at exact head `2c1428d47c3060e97fbde7f28672adda25d0c3be`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `7723487d95df3320caba18c744ee0c27d6a5cf03180d06c8545bb122bebefd95` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1025":"2c1428d47c3060e97fbde7f28672adda25d0c3be"},"items":["M-1","C-1","C-2"],"ledger_slate_sha256":"7723487d95df3320caba18c744ee0c27d6a5cf03180d06c8545bb122bebefd95","run_id":"arb-ai1025-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1025-r3`
- **Citation slate digest (SHA-256 of the fence body):** `e029a424921386fd07d7adf7fa97909558ad70efd9a739e3a10a2d71fef8c116`
- **Ledger slate digest:** `7723487d95df3320caba18c744ee0c27d6a5cf03180d06c8545bb122bebefd95`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1025 merge at its exact head?
- **Change:** #1000 item 6, report only. After its page pass the native PDF style pass reads `getFieldObjects()` once within the style deadline and names inspected pages that show a filled text or choice value as `native-form-field-text-unread:<pages>`, or reports `native-form-field-detection-unavailable`; neither makes style coverage partial; canonical text unchanged; PDF style sidecars move to `local-native-evidence-6`.
- **Review:** Codex CLI (GPT-6, gpt-6.3-astra seat), five rounds: per-page `getAnnotations` cost and choice display values; zero-budget start, uncapped scan, combo fallback; option lists vs checkpoints and `undefined`; malformed groups; CLEAN.
- **Decision owner:** Pouya (pyousefi), under the owner's option A of 2026-12-20 and the standing authority (portal, 2026-12-11).
- **Chained run:** arb-ai1025-r1 round 1 at `bbd43dc`: claude-opus REVISE on C-2 (the NEXT fragment did not state the uncancellable field read) and deepseek REVISE on C-1/M-1 (a list-box option with empty display text but a non-blank export value went uncounted). Both are fixed in place at this head. arb-ai1025-r2 at this head accepted C-1 and C-2 unanimously; its one REVISE (all three members) corrected M-1's acceptance to name this head, applied in this run.
- **Chair checks at the head:** `scripts/changelog-contract.test.sh`; the canonical changelog engine at `d112b30f` (`check-pr`); the NEXT additions check. Chair run on verjson-dev-1: build, typecheck, eslint, full jest (7,293 tests).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3754b204f5ec044f21c97d3eaa6d5cbefb16d3a13be3716ebb097a93faee76e9 (resolver-manifest-v1)
- binding_sha256: 5e0174fd388b50c02a8e7514e4ac4a58b19c4bebbdb50a5860bd6a9701dd2fe9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T08:09:56.890438+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T08:10:01.286233+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T08:10:03.863662+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1025 MAY merge at exact head 2c1428d47c3060e97fbde7f28672adda25d0c3be: it adds report-only native style limitations naming the inspected PDF pages whose filled form-field values no reader extracts, leaves canonical text unchanged, and moves PDF style sidecars to local-native-evidence-6
- **C-1:** The detection is correct against PDF.js 6.5's getFieldObjects shape: a Map of name to widget arrays with a 0-based page; text fields count on a non-blank value unless password; combo boxes on displayValue || value of the selected option; list boxes on any option whose display text, or failing that export value, is non-blank; hidden or no-view widgets, buttons and signatures never; the codes do not make style coverage partial
- **C-2:** The read is bounded and fails toward detection-unavailable, never toward a clean answer: not started once the style deadline has passed; withDeadline on the remaining time; at most 50,000 widgets and choice options; deadline checked every 256 entries and at the end; null alone means no fields; a non-array field group withholds the answer. The residual limits (stored value not appearance, PDF.js dropping unparseable widgets, widgets outside the field tree, an uncancellable PDF.js traversal) are stated in the docs and the NEXT fragment, the uncancellable traversal also in the parsers.ts comment

## Ballots

- **arb-ai1025-r3, round 1** (revision 1, slate `7723487d95df3320caba18c744ee0c27d6a5cf03180d06c8545bb122bebefd95`, head `2c1428d`): claude-opus ACCEPT x3, claude-sonnet ACCEPT x3, deepseek ACCEPT x3.
  - Recorded response SHA-256: claude-opus `a507f869906614ebb43243d1a871fb582e56e1edcbe5c6e570855e0bb7c691a1`, claude-sonnet `844d415ced1c4e616384b493ce9c4b713ba3665d74675859e8db1a6e562f62dc`, deepseek `0e4598c6165575c6967f2932a9625711c56e09635f247c944a439543d48bedec`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,020,107 input and 90,622 output tokens, as reported by the providers;
- 966 s of accounted call time;
- 6 actionable findings.

The distinct-family Codex review served as the code review; its five rounds are inline to members. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates two new limitation codes in native PDF style evidence and a transform version bump; no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/vai-p4/b1025r3/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
