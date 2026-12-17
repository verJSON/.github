# ARB chair record — arb-ed579-r2: verjson-editor Suggesting-mode drag feedback (verjson-editor#585)

- **Run ID:** `arb-ed579-r2` (a scoped single-round delta run after `arb-ed579-r1`; one round reserved under a logged one-round extension of the decision's two-round budget).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#585 at `579f3ea6012357fd5637c6d537d6f213b3fa2f0b` (base main `d5086041b883eea4a7ac22c16d5cfbf34f7b846b`). Discovery ran at `7dc6f2f71a5b7cf65686ded3922bec902d2a25cf`.
- **Verdict: APPROVED.** verjson-editor#585 may merge at exact head `579f3ea6012357fd5637c6d537d6f213b3fa2f0b`. All three verified members unanimously accepted every candidate on this run's slate in its single round, after `arb-ed579-r1` round 1 at `a776df5` ended CHANGES_REQUESTED on one adopted documentation correction.
- **Ledger slate digest:** `76f2086785aaf4ff898f147bd93f36b8270986aed3b45f2402839c25390a67ae` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#585":"579f3ea6012357fd5637c6d537d6f213b3fa2f0b"},"items":["M-1","C-1","R-1","R-2","R-3"],"ledger_slate_sha256":"76f2086785aaf4ff898f147bd93f36b8270986aed3b45f2402839c25390a67ae","run_id":"arb-ed579-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-ed579-r2`
- **Citation slate digest (SHA-256 of the fence body):** `bb52e7102fa783254f5977e7a8f365f33337109cdd3bdfeda2fb578d30818e08`
- **Ledger slate digest:** `76f2086785aaf4ff898f147bd93f36b8270986aed3b45f2402839c25390a67ae`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#585 merge at its exact head? #585 closes #579, the follow-ups the #578 board (`arb-ed577-r1`) filed: in Suggesting mode `DocumentEditor`'s capture listener now cancels `dragenter` and `dragover` over the draft with `dropEffect` "none" (no drop caret, a no-drop cursor, no drop delivered; the capture `drop` refusal stays as a backstop) and shows the refusal notice when a drag enters; tests drop on the child element, do real mouse drags into and out of the draft in both editors, refuse a File drag, and no longer treat `defaultPrevented` as evidence; README and NEXT fragment (patch).
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and fix and merge PRs through the normal process. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Review before push:** implemented by an agent session; two independent claude-opus-5-5 passes. Pass 1 found that the first commit did not cancel `dragenter`/`dragover`, so over an editable element the browser still chose a copy effect and delivered the drop (fixed in `7170fd4`, proven with a real drag); pass 2 no defects.
- **Discovery** (`7dc6f2f`, seats one after another): claude-opus MERGE (P1 no notice on a real drag-in; P2 Chromium dependence unstated; P3 host ancestors lose drag events; P4 test gaps), claude-sonnet MERGE (P1 document the hard boundary; P2 Chromium; P3 prevented flags cannot discriminate; P4 drop kinds on the root), deepseek-v4-pro MERGE (P1 Chromium; P2 no file drag test). All adopted in one agent commit (`a776df5`) except opus P4's nested-inline-target test (a capture listener on the draft precedes any descendant target).
- **arb-ed579-r1** and **arb-ed579-r2**: see Ballots.
- **Checks:** the implementer, Node 26.15.0 with one worker: `tsc` (`tsconfig.json` and `tsconfig.browser.json`), lint, render-next, changelog contract, touched specs 41, full functional browser project 205; each new test fails with its fix removed. Chair light receipts via `prepare_review.py` at the head (changelog contract, render-next, `git diff --check`, NEXT base-to-head), no blocking result.
- **Hosted CI at the head:** CI run 50181649210 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50181648816), generated artifacts (50181649498) and AI review authorization arm (50181641448) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:** the no-drop cursor itself is inferred from the spec and the `dragend` `dropEffect` "none" result, not seen on screen; browsers other than Chromium.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: b70cd466addd10c2ce6605796bfe59690d10b6f1da13956ffbf45617e17dffbc (resolver-manifest-v1)
- binding_sha256: f10f7145c3c993e209afec2323bf1fc936e76a82fe37f14ba90a73db95c22fe1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@9ece5c8ecf45f997d67120744d10ca0a24705991:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T22:57:33.744803+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T22:57:37.442772+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T22:57:39.647274+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#585 MAY merge at exact head 579f3ea6012357fd5637c6d537d6f213b3fa2f0b. Every discovery finding (claude-opus P1-P4; claude-sonnet P1-P4; deepseek-v4-pro P1-P2), recorded at 7dc6f2f, is resolved or dispositioned as C-1 and R-1..R-3 state, and the change 7dc6f2f..579f3ea introduces no new defect
- **C-1:** Direction (all three seats): in Suggesting mode cancelling dragenter and dragover in the capture phase on the draft (preventDefault, stopImmediatePropagation, dataTransfer.dropEffect none) is the right way to refuse drops: no drop caret, a no-drop cursor and no drop delivered, with the capture drop refusal kept as a backstop; the handler returns early outside Suggesting mode so Editing and Viewing are unchanged; listeners are added and removed symmetrically; impact patch is right; hosts get it with the next patch release
- **R-1:** Notice on drag-in (claude-opus P1), adopted: the refusal notice is shown on the first Suggesting-mode dragenter of a pass over the draft and not on every dragover; a capture dragleave whose relatedTarget is outside the draft ends the pass and is removed in the same cleanup; the real drag-in test asserts the notice and fails without it
- **R-2:** Test honesty and coverage (claude-opus P2/P4, claude-sonnet P2/P3/P4, deepseek-v4-pro P1/P2), adopted: the real-drag helpers and tests say they rely on Chromium's native drag-and-drop emulation (the suite runs Chromium only); the synthetic Suggesting test says the prevented flags hold with ProseMirror alone and that dropEffect none and zero carets carry the proof; every drop kind is dispatched on the child paragraph (one commented root-target drop kept); a File drag in Suggesting mode is refused (dropEffect none, no caret, draft unchanged, 0 pending changes); opus P4's nested-inline-target test is not added because a capture listener on view.dom precedes any descendant target
- **R-3:** Host boundary (claude-opus P3, claude-sonnet P1; wording corrected in round 1 per deepseek-v4-pro R-3), documented: in Suggesting mode the draft is a hard drop boundary; dragenter, dragover and drop over it do not reach bubble-phase listeners on its ancestors or later listeners on the draft itself, while capture-phase listeners on any ancestor (a wrapper element, document or window) still see them; the refusal needs the stop, and #578 already stopped drop

## Ballots

- **arb-ed579-r1, round 1** (revision 1, slate `370f370a339f904e1f79fa7fa131eb7be95fd58ba0867293420fff3b54310cb2`, head `a776df5`): claude-opus ACCEPT ×5, claude-sonnet ACCEPT ×5, deepseek ACCEPT ×3 + REVISE R-3 and M-1 (the README said drag events over the draft do not reach host listeners on its ancestors, but capture-phase ancestor listeners run first). Adopted by the chair (dispositions recorded in that run's state); the correction is the docs commit `579f3ea`, which moved the head, so the run could not continue (`review_rounds.py` refuses a changed charter).
  - Recorded response SHA-256: claude-opus `9919ea40f13ecd8f7f8abdd76f2f59f745ccb22a13e5eb9b198d57d01121a415`, claude-sonnet `004d28d414c74d09e34d3e9acf0f333d6b3d64a4d8679921084ea0a24359b65f`, deepseek `26a4f6f5305345349b590e1e4eee448296b6cd9f739d7b2f68f0ce14235c2c60`.
- **arb-ed579-r2, round 1** (scoped delta run, revision 1, slate `76f2086785aaf4ff898f147bd93f36b8270986aed3b45f2402839c25390a67ae`, head `579f3ea`): claude-opus ACCEPT ×5, claude-sonnet ACCEPT ×5, deepseek ACCEPT ×5.
  - Recorded response SHA-256: claude-opus `b464ad999c4be07979503f41bb8873c5b4da984477ee0e3c9f76b168dd154838`, claude-sonnet `41d061d3982b059f805187538e8235a55eb1040de7ee9d6ae234d907fd8cb52f`, deepseek `7aa841532b6ee20ac4eef37398a538618300ad0f41ed0d35d46331e2691ae5c7`.
- No retained dissent in this run; the round-1 REVISE of `arb-ed579-r1` was adopted and is shown above.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 1,136,898 input and 83,400 output tokens, as reported by the providers;
- 720 s of accounted call time;
- 12 actionable findings;
- one logged extension of one round (the decision budget of two rounds was reserved by `arb-ed579-r1`, which used one), authorized by the chair under the owner's standing authority because the adopted correction moved the head and ADR 0271 binds consensus to the exact head.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The seats ran one after another; the Claude seats read a read-only snapshot and DeepSeek the same material inline. All three discovery reports were MERGE with overlapping proposals, which the chair adopted in one commit. In round 1 deepseek-v4-pro alone caught an overstatement in the adopted README text (capture-phase ancestor listeners), which shows the value of the third, independent seat; the correction moved the head, so the board continued as a scoped delta run with a logged extension rather than editing the charter mid-run. Every member echoed the revision and digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b579r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
