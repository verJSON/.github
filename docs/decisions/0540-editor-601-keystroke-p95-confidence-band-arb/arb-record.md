# ARB chair record — arb-ed601-r2: keystroke gate reports a p95 confidence band, reporting only (ADR 0064) (verjson-editor#616)

- **Run ID:** `arb-ed601-r2` (1 round of 1 reserved, after an accounting extension from arb-ed601-r1).
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-editor#616 at `7e25b5a12a450e68e9f2310a188489ff38f2fd7c` (base main `1ff85d2cb54c8569ac7c3a6a4cac8900fa269bf4`). Discovery ran at `6dd2ad841eb64dea1993a9d1f079e311d18e3345`.
- **Verdict: APPROVED.** verjson-editor#616 may merge at exact head `7e25b5a12a450e68e9f2310a188489ff38f2fd7c`. All three verified members unanimously accepted every candidate on the slate in this chained run.
- **Ledger slate digest:** `b91434e14790f12ac6a89c5b92165c890f9398378392a47a1705235909307655` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#616":"7e25b5a12a450e68e9f2310a188489ff38f2fd7c"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"b91434e14790f12ac6a89c5b92165c890f9398378392a47a1705235909307655","run_id":"arb-ed601-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-ed601-r2`
- **Citation slate digest (SHA-256 of the fence body):** `ed50233b6150fd2e8b880858879a2fc36ab1412063afa767e981c6e4204a60bf`
- **Ledger slate digest:** `b91434e14790f12ac6a89c5b92165c890f9398378392a47a1705235909307655`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-editor#616 merge at its exact head?
- **Change** (refs #601, option 3, reporting only): `percentileInterval` (exact equal-tailed binomial order-statistic interval, no seed) and `budgetBand` in `benchmarks/keystroke/statistics.mjs`; the keystroke spec reports the 95% p95 interval and whether it straddles 16 ms in its JSON, log and failure message, and reports an unbounded interval as unavailable. Editor ADR 0064 records options 1 to 6, decides reporting only, leaves ADR 0059 item 6 unchanged (ADR 0059 gets a dated note), and records the deferred amendment (option 3a) with its prerequisites, also posted on #601. The gate, its verdict and the response to a red run are unchanged.
- **Why reporting only:** the board's discovery found the first revision's item-6 amendment unsupported: no hosted band exists until raw samples are kept on hosted CI (#600), the dominant red mode is a slow CPU class (20.4 ms, with no band measured), the proposed parent/push A/B had no measured null spread and little power, and serial dependence can flip the band.
- **Decision owner:** Pouya (pyousefi). The owner's directive (2026-12-17) and the standing authority (portal, 2026-12-11) let independent adversarial review replace the owner's approval. The coordinator asked for option 3 first; the board narrowed it to reporting. The team-lead merges after green exact-head CI.
- **Code review** (claude-opus-5-5): pass 1 found four defects (exemption scope, A/B rule, evidence figures, coverage test threshold), pass 2 one (unbalanced A/B order); all fixed before discovery. The A/B text was later withdrawn with the amendment.
- **Independent distinct-family review** (Codex CLI, GPT-6, read-only): CHANGES at `6dd2ad8`, after arb-ed601-r1 had approved it (ADR 0519). It found four problems:
  - ADR 0064 called the band-less hosted 20.4 ms run clear of the budget;
  - the JSDoc claimed an exact binomial interval under ties;
  - the verdict line printed 15.99 ms as 16.0;
  - the failure message dropped the corpus and verdict.

  All four are fixed at `d1922ac`. The follow-up review returned MERGE with one nit, a three-digit rounding edge, fixed at `7e25b5a`.
- **Chair checks at `7e25b5a`** (verjson-ci-dev, Node 26.13.1, the CI script plan): npm ci, build, typecheck, full `npm test` (statistics 13/13), lint, and the Playwright browser project (238).
  - The `keystroke-p95` project prints the new verdict line for both corpora. It is red on that host at the head (18.9 and 21.9 ms) and at main `1ff85d2` (18.5 and 21.6 ms), because the host is slower than the CI runner class (#601).
  - Earlier, at `6dd2ad8` on the PureBrain container, the project passed at 11.1 / 14.1 ms.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-20T16:11:51.365299+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-20T16:11:59.351051+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-20T16:12:01.603384+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verjson-editor#616 at exact head 7e25b5a: the keystroke gate reports a 95% p95 confidence band beside its unchanged verdict (ADR 0064, reporting only; refs #601)
- **C-1:** ADR 0059 item 6 is unchanged: a red run on main stays a regression of that push; the straddle amendment (option 3a) is deferred, with its prerequisites recorded in ADR 0064 and on #601
- **R-1:** percentileInterval is the exact equal-tailed binomial order-statistic interval; tests pin its ranks, coverage, the nearest rank inside it, ties and refusals
- **R-2:** The spec reports the interval and band without being able to stop the verdict: an unbounded interval reports unavailable
- **R-3:** ADR 0064 claims only what its evidence supports: two local runs, interval widths 1.6 to 7.0 ms, same-code intervals that do not overlap, and the block-bootstrap discrepancy; the fragment declares impact patch
- **R-4:** The Codex seat findings at 6dd2ad8 are fixed: ADR 0064 no longer calls the band-less hosted 20.4 ms run clear of the budget, the interval JSDoc states it is conservative under ties, the verdict line never prints a value on the wrong side of the budget, and the failure message carries the whole verdict line

## Ballots

- **Run arb-ed601-r1** (discovery at `386aa92`, rounds 1 and 2 at `6dd2ad8`): APPROVED unanimously at revision 2 and archived as ADR 0519. Then the Codex seat asked for changes (four findings), which were fixed at `d1922ac`.
- **Run arb-ed601-r2** (chained, one round, at `7e25b5a`, slate `b91434e14790f12ac6a89c5b92165c890f9398378392a47a1705235909307655`): claude-opus ACCEPT x6, claude-sonnet ACCEPT x6, deepseek ACCEPT x6. The accounting extension was requested at `d1922ac`. The Codex follow-up nit was fixed at `7e25b5a` before any ballot.
  - Recorded response SHA-256: claude-opus `4f2bc53696a1419dd4dd4898486acdf11daa5a22e1f634cff531b71940249515`, claude-sonnet `063c2f5ae1649a92d0095ed7389d7afc5d745b05e27407f1266d8a3c8cbe068a`, deepseek `f36c3c4badd0435c250b578ed032b3e7880dd82b40f795181136556f39ad3c7b`.

## Process accounting

The decision's log covers the run:
- 12 substantive calls by counted members, 0 of them failed;
- 1,629,255 input and 140,592 output tokens, as reported by the providers;
- 1,518 s of accounted call time;
- 15 actionable findings;
- one accounting extension (1 round) for this chained run after arb-ed601-r1, whose approval the head change voided.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema or public API change: the change is test and CI tooling plus editor ADRs, and nothing `@verjson/editor` ships changes (patch). The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/cto-editor/b601c/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
