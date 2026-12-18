# ARB chair record — arb-ed573-r1: verjson-editor keystroke fast paths (verjson-editor#596)

- **Run ID:** `arb-ed573-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#596 at `396c9c10136f683d1e99b341467e0d0b09fa01b1` (base main `d27fa3eaca37d45484cbc75259d1101ea3e8e2f8`). Discovery ran at `60b2b7c594aba8c5a292411750dc2431dbe1b0a9`.
- **Verdict: APPROVED.** verjson-editor#596 may merge at exact head `396c9c10136f683d1e99b341467e0d0b09fa01b1`. All three verified members unanimously accepted every candidate on the revision-2 slate; round 1 had deepseek's REVISE of R-1 and M-1 (a deferred test, now #598).
- **Ledger slate digest:** `4dfaa82cecff7cd8af655c6e4812cf0571985db666f8492027278a783ef307f7` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#596":"396c9c10136f683d1e99b341467e0d0b09fa01b1"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"4dfaa82cecff7cd8af655c6e4812cf0571985db666f8492027278a783ef307f7","run_id":"arb-ed573-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed573-r1`
- **Citation slate digest (SHA-256 of the fence body):** `198b049d8ab034890a241d76134d1094c75582153431170904f3eb31dc5941d0`
- **Ledger slate digest:** `4dfaa82cecff7cd8af655c6e4812cf0571985db666f8492027278a783ef307f7`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#596 merge at its exact head? #596 closes #573 (acceptance amended on the issue: pieces 1 and 2 ship together; piece 3 is #597) toward #540: a document-bound single-top-level-paragraph analysis lets the canvas editor's accessibility mirror and live announcer skip full reconciliation for a text edit inside one paragraph, with full reconciliation otherwise, and the caret lookup stops at its line.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and make the right engineering decisions. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." The runner-class question (#540) is routed to the owner on #539.
- **Measurement (ADR 0059 item 5):** local interleaved A/B, 4 runs per side, load 7–9 on 24 cores: keystroke-to-paint p95 medians prose 13.75 → 10.55 ms, page-references 14.50 → 11.85 ms, every branch run faster; the gain is in the paint phase (mirror and announcer), layout unchanged. Hosted `keystroke-p95` dispatches passed at the discovery head (run 50214677607, Xeon 8370C: 15.3 / 13.4 ms) and at the head (run 50218160073, EPYC 9V74: 11.1 / 10.2 ms).
- **Review before push:** implemented by an agent session; two independent claude-opus-5-5 passes (pass 1: a reorder of unchanged blocks plus an edit earned a proof, fixed; pass 2: no defects).
- **Discovery** (`60b2b7c`): claude-opus MERGE (P1–P4), claude-sonnet CHANGES (F1 guard tests; F4 hosted dispatch; F2, F3, F5–F7), deepseek-v4-pro CHANGES (1 two pieces in one PR; 2 dispatch; 3 impact; 4 key sets). Process items answered (dispatches posted; #573 amended; patch for a private workspace); code items fixed in one agent commit (`396c9c1`): guard tests that fail when each guard is removed, no repeated analyses, a frozen and re-checked analysis, the demo's dirty-block walk delegating to it. An A/B of that commit against the discovery head showed no measurable change.
- **Checks:** the implementer, Node 26.15.0, one job at a time: build, packages/input tests 397, render-canvas 223, dirty-blocks 4, `tsc` (root and demo), lint, changelog contract, `npm test`. Chair light receipts via `prepare_review.py`, no blocking result.
- **Hosted CI at the head:** CI run 50218166652 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50218166527), generated artifacts (50218166868) and AI review authorization arm (50218164304) succeeded at the first attempt, and the `keystroke-p95` dispatch at the head (50218160073) passed; mergeStateStatus CLEAN.
- **Not verified:** a table edit in the property generator (#598); piece 3, the diagnostic replay (#597).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 7c21fc31d48be3d8af20550843adad34672c9507960aa889d0d8cb3afa8781ec (resolver-manifest-v1)
- binding_sha256: 143b82d3ff3e6d4ddc9421b245e7e679cc854b957dc9c3f01eea0a681230b0c4 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@515e73961b44790383a98de44b543c6f2ef447c7:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T03:07:47.146780+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T03:07:51.133309+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T03:07:53.420323+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#596 MAY merge at exact head 396c9c10136f683d1e99b341467e0d0b09fa01b1, once its keystroke-p95 dispatch at that head is green. Every discovery finding (claude-opus P1-P4; claude-sonnet F1-F7; deepseek-v4-pro 1-4), recorded at 60b2b7c, is resolved or dispositioned as C-1 and R-1..R-4 state, and the change 60b2b7c..396c9c1 introduces no new defect
- **C-1:** Direction (all three seats): a document-bound single-top-level-paragraph analysis that lets the accessibility mirror and the announcer skip full reconciliation for a text edit inside one paragraph, with full reconciliation for everything else, plus an early-returning caret lookup, is the right way to restore keystroke headroom for #540 without changing what assistive technology sees or hears; the local interleaved A/B (prose 13.75 -> 10.55, page-references 14.50 -> 11.85 ms medians, every branch run faster) satisfies ADR 0059 item 5, and the hosted keystroke-p95 dispatch must be green at the exact head before merge; impact patch because packages/input is a private workspace
- **R-1:** Guard tests (claude-sonnet F1, claude-opus P3), resolved: the property generator adds italic and link marks, a note, a page field and a second section with a header; targeted tests fail when the references, content, attributes or heading-level guard is removed; the mirror's element-exists guard is unreachable through the API (an analysis is honoured only against the mirror's own previous document, and every top-level paragraph has an element) and is kept as a defence without a test; a table or other non-paragraph block edit in the generator, which would pin the analysis's paragraph-kind check, is deferred with this reason to verjson-editor#598 (round-1 correction by deepseek-v4-pro): the kind check is a one-line guard, and adding it here would move a head that is otherwise approved and measured
- **R-2:** No repeated analyses (claude-opus P1, claude-sonnet F2/F3), adopted: an unchanged document short-circuits; the mirror returns early when document and references are unchanged; consumers accept the host's bound analysis, including one with no single change, so a split, paste or undo is analysed once; read-count tests on the 1,000-paragraph fixture; the NEXT note says the analysis stays linear in top-level blocks; an A/B of this commit against the discovery head shows no measurable change
- **R-3:** Integrity and duplication (claude-sonnet F5/F6, claude-opus P4, deepseek-v4-pro 4), adopted: the analysis, its dirty ids and its change are frozen; the change is re-checked against the documents' blocks at its position; sameExceptChildren compares key sets; demo/dirty-blocks.ts delegates to the analysis
- **R-4:** Process items (deepseek-v4-pro 1/2/3, claude-sonnet F4, claude-opus P2), dispositioned: #573's acceptance is amended on the issue (piece 2 alone measured within noise, so pieces 1 and 2 ship together, attributed by phase; piece 3 is #597); the hosted dispatch passed at the discovery head (run 50214677607, prose 15.3 and page-references 13.4 ms) and is repeated at this head as a merge condition; impact patch is right for a private workspace's export

## Ballots

- **Round 1** (revision 1, slate `bdc4debf90397c51697b76be6d819c67b0783dd887abf29d0d1682fd08905b40`, head `396c9c1`): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6; deepseek ACCEPT ×4 + REVISE R-1 and M-1 (no table or non-paragraph edit in the generator; either add it or defer it with a recorded reason). The chair took the recorded deferral (#598); adopted at revision 2.
  - Recorded response SHA-256: claude-opus `ea3d806098e1d05d84b23884ee9c196503175e40536681ec827b7b911e2d90f2`, claude-sonnet `5e8717bc4604216a76c846f0be0f161268b46303fc63a84d255c37e7fc699107`, deepseek `b62a237ce3c0f36f44a36b4f92992f01425fc48e7410e10a21ea02963b23cf81`.
- **Round 2** (revision 2, slate `4dfaa82cecff7cd8af655c6e4812cf0571985db666f8492027278a783ef307f7`, same head): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6.
  - Recorded response SHA-256: claude-opus `cde976b636dae30c3546f2b05651eae9ab7cf5cdc7e80555ff1f727b7a62e001`, claude-sonnet `18e09d98012cc852a8d3ef611d3b7ced1250923396e2cf51001bf1b4701e3222`, deepseek `0e81a6dc8a917b63d77d2ff0b59fbe2daef3b94d25dbe74f746996fafc445236`.
- **Retained dissent** carried into revision 2: deepseek's round-1 REVISEs with their adopted disposition.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 3,008,315 input and 114,365 output tokens, as reported by the providers;
- 1,494 s of accounted call time;
- 17 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. Seats ran one after another; the Claude seats read a read-only snapshot and DeepSeek the same material inline. Two seats treated the hosted dispatch as blocking although ADR 0059 item 5 allows a local A/B or a dispatch; the chair satisfied both readings with dispatches at both heads rather than arguing the rule. Two rounds were reserved.

## Files (`/home/aiciv/arb-runs/cto-editor/b573/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
