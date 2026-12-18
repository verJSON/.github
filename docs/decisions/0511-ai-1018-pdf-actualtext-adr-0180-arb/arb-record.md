# ARB chair record — arb-ai1018-r1: ADR 0180 PDF ActualText decision (verjson-ai#1018)

- **Run ID:** `arb-ai1018-r1`.
- **Date:** 2026-12-18 (UTC)
- **Subject head:** verjson-ai#1018 at `0ee7061b70376feca905d6c98e5453d313831079` (base main `bf4a89b365d2851678877e2f15354bb87939fc92`). No separate discovery round ran; four independent code-review passes (claude-opus-5-5) preceded the board, and every finding is resolved at the head.
- **Verdict: APPROVED.** verjson-ai#1018 may merge at exact head `0ee7061b70376feca905d6c98e5453d313831079`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `0d7267be6094b23acad8f9b4d8dff1aa1e14b6a744d0fe84421f72518e85e889` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1018":"0ee7061b70376feca905d6c98e5453d313831079"},"items":["M-1","C-1","C-2","C-3","R-1"],"ledger_slate_sha256":"0d7267be6094b23acad8f9b4d8dff1aa1e14b6a744d0fe84421f72518e85e889","run_id":"arb-ai1018-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1018-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b0c47c6101968a51f3087059dd53270572d2f23fd463a3447fa4941aa4085714`
- **Ledger slate digest:** `0d7267be6094b23acad8f9b4d8dff1aa1e14b6a744d0fe84421f72518e85e889`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1018 merge at its exact head?
- **Change** (refs #1000): adds ADR 0180. **D first:** the native PDF style scan reports a named `/ActualText` limitation, page numbers in the code string, through its own bounded content-stream scan with its own limits and a security review; it never makes the optional `pdf-lib` peer a requirement (without it, or with a host-supplied PDF reader, it reports that detection did not run); other PDF reads (for example `createLocalDocumentParser` and `parsePdf`) are out of scope and tracked on #1000. **B next:** one bounded marked-content interpreter for canonical text and native styles, gated on a design note, a security review and an ADR. **C** optional; **A** rejected for ADR 0178's shared offsets. It also applies the `arb-ai1016-r1` follow-up: a `%PDF-` header must start at byte 0 to 1,019 (two JSDoc lines, two test titles, the docs table, #1016's pending NEXT fragment). No behaviour change.
- **Decision owner:** Pouya (pyousefi). The owner's 2026-12-17 request (verjson-ai#1006) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval.
- **Code review** (claude-opus-5-5): pass 1 found five points (D's mechanism and caps, `pdf-lib` optionality, scope, page-number encoding, wording); pass 2 three (scope by factory name, two stale lines); pass 3 two and a note (scope by the native style scan, `parsePdf`, host reader). All adopted. Pass 4: no defects, three preferences left as stated.
- **Chair checks at the head** (trusted runner, Node 26.13.1): build, typecheck and `eslint src`; Jest `src/document-evidence`; `scripts/changelog-contract.test.sh`; `scripts/gen-adr-index.sh --check`; a NEXT base-to-head check that allows the correction of a fragment still pending at base with unchanged front matter (`NEXT/README.md`'s factual-correction rule).
- **Round 1** (revision 1): all three members accepted every candidate.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3da074a4165a2efe0082f33ac8eb15ff98d57f8e5be1153e3a95113054e33078 (resolver-manifest-v1)
- binding_sha256: cf195a6b8a0f3bf7b6c77d1581a7aeafed3f853d234d301d8137a5e65d1a1416 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@05e74061fec7d1d26ba0bff20bb63b625d09e99c:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T07:04:07.129634+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T07:04:11.498083+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T07:04:13.723259+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1018 MAY merge at exact head 0ee7061b70376feca905d6c98e5453d313831079. ADR 0180 records an accurate, buildable decision for PDF /ActualText (D first, B next, C optional, A rejected), the arb-ai1016-r1 header-window wording follow-up is applied, nothing changes behaviour, and every code-review finding is resolved as R-1 states
- **C-1:** ADR 0180's facts match the tree and its decision is consistent and buildable: D belongs to the native PDF style scan (wherever native styles are requested; a host-supplied PDF reader skips it and D reports that detection did not run), uses its own bounded content-stream scan with its own limits and a security review rather than the style worker's caps, keeps pdf-lib an optional peer, encodes page numbers in the limitation code string without a schema change, and names other PDF reads (for example createLocalDocumentParser and parsePdf) as out of scope and tracked on #1000; B is gated on a design note, security review and ADR; A is rejected for ADR 0178's shared offsets
- **C-2:** The header-window wording (hasPdfHeader and assertPdfPaintInput JSDoc, the two edge-test titles, the docs table and #1016's NEXT fragment) now states that the whole %PDF- header must lie in the first 1,024 bytes, so it starts at byte 0 to 1,019, matching lastStart = min(1024, length) - 5; the change has no behaviour effect
- **C-3:** The NEXT changes are valid: the new fragment (id: 20261218T041830Z, refs: 1000, impact: patch) follows NEXT/README.md, and editing #1016's pending fragment is a factual correction the README allows and the arb-ai1016-r1 board asked for; the ADR index row is what scripts/gen-adr-index.sh generates
- **R-1:** Every code-review finding (pass 1 findings 1-5 and note 6, pass 2 findings 1-3 and note 4, pass 3 findings 1-2 and note 3) is resolved at the head as _arb_context/dispositions.md states, and pass 4 found no defects; its three preferences are left as stated there

## Ballots

- **Ballot format note:** claude-opus prefixed its JSON ballot with one sentence ("I checked the slate against the head (0ee7061) and found no defects, so I'm voting ACCEPT on all five candidates. The ballot follows."). The chair recorded the JSON object from that reply byte for byte, unaltered; the full reply is kept in `ballot-claude-opus.envelope.json`.
- **arb-ai1018-r1, round 1** (revision 1, slate `0d7267be6094b23acad8f9b4d8dff1aa1e14b6a744d0fe84421f72518e85e889`, head `0ee7061`): claude-opus ACCEPT x5, claude-sonnet ACCEPT x5, deepseek ACCEPT x5.
  - Recorded response SHA-256: claude-opus `cd2996f54f85b8da58c842d09ccbd073ab0737d3f05a01db3f8469c445caf33d`, claude-sonnet `26d09073f397a4dc023e94f10822535b23d154411e388a37a84880377d4cfd14`, deepseek `3e8e2c393955838e9a8c0046bc1b4d0e3504249b24743a093dc4558a4f6bdfd4`.

## Process accounting

The decision's log covers the run:
- 3 substantive calls by counted members, 0 of them failed;
- 994,276 input and 32,240 output tokens, as reported by the providers;
- 453 s of accounted call time;
- 0 actionable findings.

The four independent code-review passes before the board are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline, with an explicit output budget beside the inline material.

## Files (`/home/aiciv/arb-runs/vai-p3/b1018/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
