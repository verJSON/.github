# ARB chair record — arb-ed591-r4: selection toolbar reachable in modal dialogs, closed while the draft is unreachable (verjson-editor#624)

- **Run ID:** `arb-ed591-r4` (1 round of 2 reserved, after accounting extensions from arb-ed591-r1, -r2 and -r3).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-editor#624 at `d2c3e7c1e8064840d2e37174c1bf9d501030c6c1` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`). Discovery ran at `1cb7a35b229c4f979a52231cc7553c7cad04d704`.
- **Verdict: APPROVED.** verjson-editor#624 may merge at exact head `d2c3e7c1e8064840d2e37174c1bf9d501030c6c1`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `66e23add861fba4b5122c15225ea2e43f907ada1bd7b026f682cc1d71a943e6d` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#624":"d2c3e7c1e8064840d2e37174c1bf9d501030c6c1"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"66e23add861fba4b5122c15225ea2e43f907ada1bd7b026f682cc1d71a943e6d","run_id":"arb-ed591-r4","status":"APPROVED"}
```

- **Citation run id:** `arb-ed591-r4`
- **Citation slate digest (SHA-256 of the fence body):** `8ac67faf91a00ec7824b71703b211079859c8c4c73088d10de6bde117737455b`
- **Ledger slate digest:** `66e23add861fba4b5122c15225ea2e43f907ada1bd7b026f682cc1d71a943e6d`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#624 merge at its exact head?
- **Change** (refs #591 item 1, `@verjson/editor`):
  - The selection formatting toolbar is portalled into the draft's `<dialog>` or `role="dialog"`/`"alertdialog"` host instead of `<body>`, and it follows a draft moved to another host once that draft next syncs.
  - In a transformed host it is clamped to the host's padding box on each axis that clips.
  - While the draft is unreachable, it stays closed and Alt+F10 is not advertised. The draft counts as unreachable under `aria-hidden`, under an `inert` inside its modal host, or while covered by another modal: the host is topmost only while the focused element's nearest modal is the host, and with nothing focused the draft counts as unreachable.
  - Popover hosts, overflow containers and sticky headers are out of scope (#591 items 2 and 3).
- **Decision owner:** Pouya (pyousefi). The owner's directive (2026-12-17) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval. The team-lead merges after green exact-head CI.
- **Independent distinct-family review** (Codex CLI, GPT-6, read-only, diff on stdin): six passes.
  - Before discovery: stacked modals, the inert escape, the scale claim, test gaps, then a nested covering dialog.
  - After it: clipping only where overflow is not visible, the moved-draft claim, the removal test, then per-axis clipping.
  - The final pass at `d2c3e7c` returned MERGE with no findings.
- **Chair checks at `d2c3e7c`** (verjson-ci-dev, Node 26.13.1, the CI script plan): npm ci, build, typecheck, full `npm test`, lint, and the Playwright browser project, 255 passed in the Playwright 1.66.0 image. The 18 dialog-related toolbar tests passed four more times, and seven mutations each fail their test.
- **Not changed, and recorded:** shadow DOM, host CSS reaching the toolbar, and the per-sync `querySelectorAll` cost.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 1dbd6a88aba2524b9fbb0895dcf709f0c9ca3ee9f2f38573ba28434baf6ec76a (resolver-manifest-v1)
- binding_sha256: 662d7453e2bf0ef689807478b8e1322385d974787afa5d64524aa166785c8dd6 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@7139108820cddc1e7f6b5a5ae487f574e7d0e346:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T16:46:17.890504+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T16:46:21.373452+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T16:46:23.546786+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#624 at exact head d2c3e7c: the selection toolbar is placed in the draft's dialog host and stays closed, without advertising Alt+F10, while the draft is unreachable (refs #591 item 1)
- **C-1:** Scope: <dialog> and role=dialog/alertdialog hosts only; popover hosts are not handled and the README says so; overflow containers and sticky headers stay #591 items 2 and 3
- **R-1:** Reachability: closed and not advertised under aria-hidden, under an inert inside the modal host (or any inert without one), or while another modal covers the draft; the host counts as topmost only while the focused element's nearest modal dialog is the host, and with nothing (or <body>) focused the draft counts as unreachable while another modal is open outside its host
- **R-2:** A transformed host is the toolbar's containing block: the toolbar is clamped to that host's padding box inside the viewport on each axis whose overflow is not visible; the offset correction holds for a translation only, as the README states
- **R-3:** A draft moved into or out of a dialog after mount takes its toolbar along once it next has focus or a selection change, and a covering modal that is a direct child of <body> and is removed without close() is noticed through a childList observer on <body>; a role=dialog host keeps the toolbar inside a focus trap's aria-hidden sweep
- **R-4:** The PR body states the checks and mutations that were run, and the fragment declares impact patch

## Ballots

- **Discovery** (`arb-ed591-r1`, at `afcd247`): CHANGES from all three members.
  - claude-opus: D1, clipping in a transformed host, plus P1 to P5.
  - claude-sonnet: F1, clipping; F2, untested hosts and wording; F3 and F4 as proposals.
  - deepseek: a stale container, and popover reachability and open state.
  - Adopted at `63587bf`..`d441095`. The run was then closed without ballots, because a whitespace fix moved the head to `e5ef383`.
- **Run arb-ed591-r2** round 1 at `e5ef383`, slate `4a9f225c376423858e0f4f43cd2285308974aa2812ec4e8dc828afd2d14ccf1f`: CHANGES_REQUESTED.
  - claude-opus: REVISE on R-1, R-2 and R-3.
  - claude-sonnet: REVISE on R-2.
  - deepseek: REVISE on M-1, R-1 and R-2.
  - Adopted at `1cb7a35`.
  - Recorded response SHA-256: claude-opus `eb802ba1ee87fd7bbde08a91bf97e3803fd4266902684978f3765dbb1df517d5`, claude-sonnet `18b3b42acfc5c8e255e6d03f383a2381697f74b10a1acabd4d951aa55e9cf7c7`, deepseek `40508f8a914ea0245a9339d56f20c3094af6c66438d75c4372b0b1465e6439b9`.
- **Run arb-ed591-r3** round 1 at `1cb7a35`, slate `ef250b914e2264d0bfa0ab21a542b9a67e570ce2c229335c005447a253fecf68`: APPROVED unanimously, ACCEPT x6 from every member. A Codex review of the post-discovery delta then led to fixes at `f4f9c26` and `d2c3e7c`.
  - Recorded response SHA-256: claude-opus `a443b0bc01998c015dbe34d33a2b2e65ad0f48a35f862ba9163573040f357315`, claude-sonnet `275afdebdbe77f65b26edb497270745c584ed1fbb5187beb0396b5f45cde7057`, deepseek `bcfee43f503f160004b7ae332717bc1a973b8b6f45dec3f1960c2d4d394bd131`.
- **Run arb-ed591-r4** round 1 at `d2c3e7c`, slate `66e23add861fba4b5122c15225ea2e43f907ada1bd7b026f682cc1d71a943e6d`: claude-opus, claude-sonnet and deepseek each ACCEPT x6.
  - Recorded response SHA-256: claude-opus `978334ee9d5356ab56869ff65ee5aa69f6bf2d0b140538281b6b3320897743ea`, claude-sonnet `6ef81545e12897275249c724d95253f43116540edaea47c4236fbf2c361ba211`, deepseek `800d166c1a30e760d3506081f4122080fe878f6dcb5da73731f41d66ef0c3a64`.

## Process accounting

The decision's log covers the run:
- 12 substantive calls by counted members, 0 of them failed;
- 2,016,570 input and 209,282 output tokens, as reported by the providers;
- 2,172 s of accounted call time;
- 20 actionable findings;
- three accounting extensions (2 rounds each). The first followed arb-ed591-r1, closed without ballots after a whitespace fix. The second followed arb-ed591-r2 round 1, whose corrections changed the head. The third followed arb-ed591-r3, which approved `1cb7a35` unanimously before a Codex review of the post-discovery delta led to fixes at `f4f9c26` and `d2c3e7c`.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or public API change. The toolbar's DOM placement changes inside modal hosts, and `aria-keyshortcuts` is withheld while the draft is unreachable. Both are behaviour fixes in `@verjson/editor` (patch). The two Claude members read the snapshot, and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b624d/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
