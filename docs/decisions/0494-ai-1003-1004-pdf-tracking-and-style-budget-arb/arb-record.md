# ARB chair record — arb-ai1003-1004-r1: native PDF tracking and style-budget fixes (verjson-ai#1003 and #1004)

- **Run ID:** `arb-ai1003-1004-r1` (discovery and both ballot rounds in one run; the round engine was initialised on the final slate after discovery).
- **Date:** 2026-12-17 (UTC)
- **Subject heads:** verjson-ai#1003 at `6f84cfc1d4d412b1b716efaeeff7bab720b17488` and verjson-ai#1004 at `103da74eaf0860cdf792a458620f3ccbd9b24898` (base main `ab5bd9eaa6e5cae562551452a9ffa9d95da8c0ef`). Discovery ran at the same heads.
- **Verdict: APPROVED.** verjson-ai#1003 may merge at exact head `6f84cfc1d4d412b1b716efaeeff7bab720b17488`, then verjson-ai#1004 at exact head `103da74eaf0860cdf792a458620f3ccbd9b24898`, with no release between the two merges. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `5aba354585342723928a6e0a020daeac04df9f2a99b8e4248ce613e55a409ceb` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1003":"6f84cfc1d4d412b1b716efaeeff7bab720b17488","verJSON/verjson-ai#1004":"103da74eaf0860cdf792a458620f3ccbd9b24898"},"items":["M-1","M-2","C-1","C-2","C-3"],"ledger_slate_sha256":"5aba354585342723928a6e0a020daeac04df9f2a99b8e4248ce613e55a409ceb","run_id":"arb-ai1003-1004-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1003-1004-r1`
- **Citation slate digest (SHA-256 of the fence body):** `2a617d1b8d5d68dee63d7d71cc239535d7509856be317bf447849b3c55cc6b65`
- **Ledger slate digest:** `5aba354585342723928a6e0a020daeac04df9f2a99b8e4248ce613e55a409ceb`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1003 and then verjson-ai#1004 merge at their exact heads?
  - **#1003** (part of #973 and #1000): the native PDF letter-spacing walk keeps explicit `Tc` tracking across adjacent text shows, scalar colour setters and a recognised `constructPath` fill, accounts PDF.js's `Tc` advance on empty `TJ` flushes without adding kerning to reported tracking, bumps the PDF native style transform version from 4 to 5, and records the correction in ADR 0178.
  - **#1004** (part of #973): the native style worker omits only a page that cannot fit the remaining aggregate budget and keeps considering later pages, instead of omitting every later page.
- **Decision owner:** Pouya (pyousefi). The owner asked on 2026-12-17 to go through the branches and fix and merge the open PRs (verjson-ai#1006); the standing authority (portal, 2026-12-11) lets independent adversarial review replace the owner's approval.
- **Discovery** (heads `aba95b7` and `c2270fa`):
  - **claude-opus-5-5:** MERGE on both, conditional on shipping together; F1 cache identity, F2-F5 proposals.
  - **claude-sonnet-5-5:** #1004 MERGE, #1003 CHANGES (F1: ADR 0178 said any intervening operator ends a sequence); F2-F7 proposals.
  - **deepseek-v4-pro:** CHANGES on both: cache identity, and two #1003 defects (TJ and gray/CMYK operators) that the chair refuted from the PDF.js 6.5.438 source (`showSpacedText` and the gray/CMYK setters are rewritten before the operator list) and the passing real-PDF tests.
- **Chair dispositions** (fix heads #1003 `6f84cfc`, #1004 `103da74`): ADR 0178 names the transparent and boundary operator sets; a code comment records the PDF.js normalisation; real-PDF cases pin mid-array `TJ` adjustments at nonzero `Tc` (a mutation fails 3 tests); a stale PDF sidecar version claim is removed; the budget regression asserts no deadline omission; #1004's NEXT fragment records the cost of omitted pages and the dependency on #1003's version 5. Cache identity: released v15.0.0 uses `local-native-evidence-3` and `-4` is unreleased, so merging #1003 then #1004 before any release needs no second bump. Renaming #1003's paint fragment to issue 1000 was tried and reverted, because the changelog contract requires unique identities.
- **Round 1** (revision 1): claude-opus and claude-sonnet accepted all 5 candidates; deepseek asked to revise M-2's evidence lines (the first match was the per-page branch, not the changed aggregate branch). The chair adopted the correction verbatim in revision 2.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Chair checks at both heads** (trusted runner, Node 26.13.1), all passed with nothing blocking from `prepare_review.py`: build, typecheck and `eslint src`; focused Jest suites; `scripts/changelog-contract.test.sh`; the NEXT base-to-head check.
- **Not verified:** the full Jest suite and live graph integration locally (hosted CI at each exact head is the merge gate), and any release.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 7b662381528c1294150d829b8110e740a3c8f86203f9ca9f74b25495e8906341 (resolver-manifest-v1)
- binding_sha256: 40616a7c4c28b97ec89487505ade3450a1f557a48a3c6c8dfeb836164897e0a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T16:43:48.143058+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T16:43:52.226568+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T16:43:55.479251+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1003 MAY merge at exact head 6f84cfc1d4d412b1b716efaeeff7bab720b17488, before #1004, after its exact-head CI succeeds and with the ADR 0271 citation and ADR 0202 receipt at that head
- **M-2:** Merge verdict: verJSON/verjson-ai#1004 MAY merge at exact head 103da74eaf0860cdf792a458620f3ccbd9b24898, after #1003 has merged and before any release, after its exact-head CI succeeds and with the ADR 0271 citation and ADR 0202 receipt at that head
- **C-1:** Cache identity: no second transform version bump. The released v15.0.0 uses local-native-evidence-3 for PDF styles and -4 is unreleased, so #1003's -5 becomes the first released identity for both changes provided both merge before the next release; #1004's NEXT fragment records this dependency and that omitted pages still cost their text read
- **C-2:** DeepSeek's discovery defects ARB-1003-1 (TJ emitted as showSpacedText) and ARB-1003-2 (gray/CMYK setters not allowlisted) are not defects: PDF.js 6.5.438's evaluator rewrites showSpacedText to showText and gray/CMYK setters to the RGB setters before the operator list (_arb_context/pdfjs-operator-normalisation.txt), the real-PDF TJ, gray and CMYK cases pass, and the normalisation is now recorded in a code comment and ADR 0178
- **C-3:** ADR 0178's correction now names the operators that keep a tracking sequence open (text shows, scalar colour setters, a constructPath fill with the PDF.js wrapper/bounds shape) and every boundary, including non-finite fill bounds; mid-array TJ adjustments at nonzero Tc are pinned by real-PDF tests; the stale PDF sidecar version claim is gone; the real-PDF budget test reports a deadline omission explicitly

## Ballots

- **Round 1** (revision 1, slate `2e866eead6cc1c5c9a8a2f3dd6da7fb8238d7120bd425f455843790d2da31708`): claude-opus ACCEPT x5, claude-sonnet ACCEPT x5, deepseek ACCEPT x4 and REVISE on M-2 (evidence lines), adopted verbatim in revision 2.
  - Recorded response SHA-256: claude-opus `d830294b4de5a48b036b3b6d1f531c63be82d4d700020f5569a7a3175fdac06d`, claude-sonnet `9141637d9af4f44614178720945f873be9bb45fdcd0345c3a6f84ad186f00493`, deepseek `ebe4e98ec75e1e95711985de033fd62e2db62cb55b2e75aa02e564de60c9c0d8`.
- **Round 2** (revision 2, slate `5aba354585342723928a6e0a020daeac04df9f2a99b8e4248ce613e55a409ceb`): claude-opus ACCEPT x5, claude-sonnet ACCEPT x5, deepseek ACCEPT x5.
  - Recorded response SHA-256: claude-opus `8c7d3e85cc6e3c022d6f57e3a50ed9f9d1283cc985958fa2045179486a089e00`, claude-sonnet `863944ff147f024b4ad3f6e85a289cc3783505860d16515adfa49c846be1fb99`, deepseek `12e9021d91ac6afd67dcc31f040fe8073bbe089a622a73539ef11b7438feb72c`.

## Process accounting

The decision's log covers every run:
- 9 substantive calls by counted members, 0 of them failed, 0 retried;
- 4,179,564 input and 113,980 output tokens, as reported by the providers;
- 943 s of accounted call time;
- 16 actionable findings;
- 2 rounds reserved across 1 runs against a budget of 2.

No separate code-reviewer pass ran outside the board. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot; deepseek-v4-pro read the same material inline with an explicit output budget and reported on its first call in each round.
- Two of DeepSeek's three discovery defects rested on PDF.js behaviour it could not inspect inline; putting the exact evaluator lines in front of the board resolved them, and the round-1 ballot accepted the refutation.
- One board for two related PRs kept the shared cache-identity question in one decision and fixed the merge order.

## Files (`/home/aiciv/arb-runs/vai-cleanup/arb/`, private)

- Providers: `~/arb-runs/lk-admin-exception/arb2/providers-*.json` (same-day probe, 2026-12-17T16:43Z)
- Run inputs and accounting: `grounding.md`, `resolve.json`, `accounting.jsonl`, `accounting-summary.json`, `board.json`, `ctx/` (dispositions, PDF.js excerpt, CI runs)
- Discovery: `review-r1-*`, `review-r1-*.report.md`, `ctx/dispositions.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`, `packet-check*.json`
- Checks and prompts: `checks-*.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN*.sqlite`, `citation-digest.txt`
- This record.
