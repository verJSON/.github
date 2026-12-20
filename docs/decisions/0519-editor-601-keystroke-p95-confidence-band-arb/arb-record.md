# ARB chair record — arb-ed601-r1: keystroke gate reports a p95 confidence band, reporting only (ADR 0064) (verjson-editor#616)

- **Run ID:** `arb-ed601-r1` (2 rounds of 2 reserved, no extension).
- **Date:** 2026-12-19 (UTC)
- **Subject head:** verjson-editor#616 at `6dd2ad841eb64dea1993a9d1f079e311d18e3345` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`). Discovery ran at `386aa928b0014bbef8b61d688e8b31b64b18ad1d`.
- **Verdict: APPROVED.** verjson-editor#616 may merge at exact head `6dd2ad841eb64dea1993a9d1f079e311d18e3345`. All three verified members accepted every candidate on the revision-2 slate.
- **Ledger slate digest:** `540296bcaa595f1cdbc5552ed6796bbdd4a04b8b7ca150b154a603fc35c24595` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#616":"6dd2ad841eb64dea1993a9d1f079e311d18e3345"},"items":["M-1","C-1","R-1","R-2","R-3"],"ledger_slate_sha256":"540296bcaa595f1cdbc5552ed6796bbdd4a04b8b7ca150b154a603fc35c24595","run_id":"arb-ed601-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed601-r1`
- **Citation slate digest (SHA-256 of the fence body):** `3cf7283be2d0c0b83a18adbe4e0a3cb5ec1d739e602dd4df4935d054748786b5`
- **Ledger slate digest:** `540296bcaa595f1cdbc5552ed6796bbdd4a04b8b7ca150b154a603fc35c24595`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#616 merge at its exact head?
- **Change** (refs #601, option 3, reporting only): `percentileInterval` (exact equal-tailed binomial order-statistic interval, no seed) and `budgetBand` in `benchmarks/keystroke/statistics.mjs`; the keystroke spec reports the 95% p95 interval and whether it straddles 16 ms in its JSON, log and failure message, and reports an unbounded interval as unavailable. Editor ADR 0064 records options 1 to 6, decides reporting only, leaves ADR 0059 item 6 unchanged (ADR 0059 gets a dated note), and records the deferred amendment (option 3a) with its prerequisites, also posted on #601. The gate, its verdict and the response to a red run are unchanged.
- **Why reporting only:** the board's discovery found the first revision's item-6 amendment unsupported: no hosted band exists until raw samples are kept on hosted CI (#600), the dominant red mode is clear of the budget, the proposed parent/push A/B had no measured null spread and little power, and serial dependence can flip the band.
- **Decision owner:** Pouya (pyousefi). The owner's directive (2026-12-17) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval. The coordinator asked for option 3 first; the board narrowed it to reporting. Under the interim owner-token rule (verjson-access#90) the chair does not merge; the owner runs the pinned merge.
- **Code review** (claude-opus-5-5): pass 1 found four defects (exemption scope, A/B rule, evidence figures, coverage test threshold), pass 2 one (unbalanced A/B order); all fixed before discovery. The A/B text was later withdrawn with the amendment.
- **Chair checks** (local, Node 26.15.0): full `npm test` at `ef73490`; at the head, statistics tests 12/12, typecheck, eslint, `gen-adr-index.sh --check`, changelog `check-pr`, and the `keystroke-p95` project (passed, 11.1 / 14.1 ms).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 2e83800edf1071372192c364e0b2d7ada40dbabfe7a95728348e241fd4baf9a3 (resolver-manifest-v1)
- binding_sha256: 66b750318b8f13226e741557233808f7c62c5cfe08bbdf86c95263d444f1a29e (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@0b9ade2ade23606b29f035d0ea3c89dc3e146d0a:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T09:00:18.257385+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T09:00:21.730511+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T09:00:24.622328+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#616 at exact head 6dd2ad8: the keystroke gate reports a 95% p95 confidence band beside its unchanged verdict (ADR 0064, reporting only; refs #601)
- **C-1:** ADR 0059 item 6 is unchanged: a red run on main stays a regression of that push; the straddle amendment (option 3a) is deferred, with its prerequisites recorded in ADR 0064 and on #601
- **R-1:** percentileInterval is the exact equal-tailed binomial order-statistic interval; tests pin its ranks, coverage, the nearest rank inside it, ties and refusals
- **R-2:** The spec reports the interval and band without being able to stop the verdict: an unbounded interval reports unavailable
- **R-3:** ADR 0064 claims only what its evidence supports: two local runs, interval widths 1.6 to 7.0 ms, same-code intervals that do not overlap, and the block-bootstrap discrepancy; the fragment declares impact patch

## Ballots

- **Discovery** (`arb-ed601-r1`, at `386aa92`, which also amended ADR 0059 item 6): claude-opus MERGE with proposals; claude-sonnet CHANGES (the amendment is unsupported without hosted bands; merge the reporting only); deepseek CHANGES (unbalanced A/B; clear-red branch). Chair adopted sonnet's option (a) at `6dd2ad8`: reporting only, ADR 0059 item 6 unchanged, the deferred amendment's prerequisites recorded in ADR 0064 and on #601; the spec reports an unavailable interval instead of failing before the verdict; two tests added.
- **Round 1** (revision 1, slate `120d482932dd49084d7db0b53fbb48157b0a7602b1fffcd2171e73f104b41dcf`, head `6dd2ad8`): claude-opus ACCEPT x4 and REVISE R-3, claude-sonnet ACCEPT x4 and REVISE R-3 (the PR body's within-run ranges did not cover its table's branch rows), deepseek ACCEPT x5. Adopted at revision 2 (PR body corrected; head unchanged).
  - Recorded response SHA-256: claude-opus `d9d5c65c5593d1694017c465cb144f5ce1745858801e977b11c23b5d1a0c5051`, claude-sonnet `2cee4f460f7f9281848ca89f1b14ac585524d99df8379af91c6c87862f3b20fb`, deepseek `a482eeb0712ce653fa59b0f127c6908247bee00022d7da5263883b8480e7eb77`.
- **Round 2** (revision 2, slate `540296bcaa595f1cdbc5552ed6796bbdd4a04b8b7ca150b154a603fc35c24595`): claude-opus ACCEPT x5, claude-sonnet ACCEPT x5, deepseek ACCEPT x5.
  - Recorded response SHA-256: claude-opus `468767a221e09f53c5fddf5bb5e921e445bbada15b65a22fbac20809917db445`, claude-sonnet `dd64c6be35872cde403f9734759b9b3da7290015f88da813d2d080aaf3bb4871`, deepseek `312711951bb15893746c2e16e47e12c188131da693bd0ca93aaab9ba1b7782e1`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 1,298,976 input and 95,516 output tokens, as reported by the providers;
- 1,052 s of accounted call time;
- 15 actionable findings;
- no extension.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or public API change: the change is test and CI tooling plus editor ADRs, and nothing `@verjson/editor` ships changes (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b601/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
