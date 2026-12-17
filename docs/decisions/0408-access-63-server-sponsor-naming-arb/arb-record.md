# ARB chair record — arb-access63-r1: server humans-only admission and sponsor naming (verjson-access#63)

- **Run ID:** `arb-access63-r1`.
- **Date:** 2026-12-11 (UTC)
- **Subject head:** verjson-access#63 at `231c18823c12031c11a7c19da0794306e4e76a44` (base main `d7f3169cb18e2dc475c9a7ba2b4430c99f736f15`); discovery ran at `87a3c7919a6b62e539d4767969084bd0b4e3827f`.
- **Verdict: APPROVED. verjson-access#63 may merge at exact head `231c18823c12031c11a7c19da0794306e4e76a44`.** Both verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `16b71d08a1297125f712eae8326d2333f05f130025ce00e807ad99918c0f6ff6` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-access#63":"231c18823c12031c11a7c19da0794306e4e76a44"},"items":["M-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"16b71d08a1297125f712eae8326d2333f05f130025ce00e807ad99918c0f6ff6","run_id":"arb-access63-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-access63-r1`
- **Citation slate digest (SHA-256 of the fence body):** `9081c13b9ad0fa406529a9b4fefe6418ac1cc44503a783a9204d1e3ec712cc7c`
- **Ledger slate digest:** `16b71d08a1297125f712eae8326d2333f05f130025ce00e807ad99918c0f6ff6`

## Charter and process

- **Question:** may verJSON/verjson-access#63 merge at its exact head under verJSON/.github ADR 0271? #63 records in an ADR 0017 amendment and the README that server mode admits only humans (non-human persons refused at sign-in and every request; ID tokens with an `act` claim refused wherever the server accepts one), shipped in verjson-access#61's reviewed head and noted in its chair correction (https://github.com/verJSON/verjson-access/pull/61#issuecomment-7628686467); and names sponsors on the server's effect events and the plans list (HTML and JSON).
- **Decision owner:** Pouya (pyousefi); the governing decisions were approved by `arb-agent46-r2` (verJSON/.github ADR 0406) and `arb-access61-r1` (ADR 0407) under the owner's standing authority.
- **Discovery (`87a3c79`):** claude-opus CHANGES (untested naming on refused and aborted events; a misplaced README sentence; an overstated per-request `act` claim; proposals); claude-sonnet CHANGES (the same, plus a wider-than-code naming claim and untested `act` values); advisory DeepSeek MERGE with proposals. No reviewer found an admission bypass.
- **Fixes (`231c188`):** tests for naming on refused and aborted events and for `act` of any value at sign-in and action callbacks; the JSON plans list carries sponsored pairs; the documentation is corrected and scoped.
- **Chair checks (trusted runner, at the head):** `npm test` 1248/1248, typecheck, lint, format check, build, ADR index, changelog contract, NEXT base-to-head. All passed. Mutation proofs: removing either `sponsoredFor` spread fails a test; admitting `act: null` fails two.

- **Decision rule:** `unanimous`, quorum 2, both members required, `discover_verify_escalate`, 2 rounds reserved, 1 used.
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 50681411270d26ae2605e2c174669ec9ca2f167d
- manifest_sha256: 58a9cc2c794859a4c13fd0e2b25409a320daefca6baeb44e4b04dd88edc0ee17 (resolver-manifest-v1)
- binding_sha256: c2439976732f94f39c7cde8ff6e1025b51b504bba4c376d9a2fce39d62767669 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-11T17:23:44.667831+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T17:23:50.890309+00:00; every call's `modelUsage`) | yes |
| deepseek-advisory | `codewhale` 0.10.5, `--provider deepseek --model deepseek-v4-pro` | **unverified**: CodeWhale records the requested route, not the served model | no (advisory) |

Single-provider board: both counted members are Anthropic Claude models. DeepSeek V4 Pro ran discovery and cast an advisory ballot, read-only in a throwaway copy with only its API key in its environment; its votes are not counted.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-access#63 MAY merge at exact head 231c18823c12031c11a7c19da0794306e4e76a44. Server admission from #61 (non-human persons and act-delegated ID tokens refused) holds with no bypass found by any reviewer; every discovery defect (claude-opus D1-D3, claude-sonnet D1-D3) and the advisory reviewer's proposals, recorded at 87a3c79, are resolved or dispositioned as R-1..R-4 state; the fixes introduce no new defect
- **R-1:** Resolved (Opus D1, Sonnet D3, DeepSeek F1/F4): tests assert sponsored pairs on server.action-effect-refused and server.action-aborted for an agent's plan, act claims of any value ({...}, {}, null) refused at sign-in and at an action callback before any engine; chair mutation proofs: removing either sponsoredFor spread fails a test, and admitting act: null fails two
- **R-2:** Resolved (Opus D2/D3/P1/P3/P4, Sonnet D1/D2/P2/P3, DeepSeek F2/F3/F5): the README legacy-plan sentence is back under Accountability; docs say kinds are checked at sign-in and every request and act on every ID token the server accepts (sign-in, action and qualification callbacks), only where a policy declares kinds; request-chain naming is scoped to the three effect events, with server.action-authorized and server.request named as not carrying sponsored pairs; the author-sponsor rule cites signer validation and the author-signature requirement; the deferred list points at the amendment
- **R-3:** Resolved (Opus P2, Sonnet P1): the JSON plans list carries sponsored pairs for a plan that changes a sponsored non-human, absent otherwise, tested alongside the HTML column
- **R-4:** Dispositioned: a dedicated test of a human relabelled non-human mid-apply (Sonnet D3) is not added because a valid policy cannot relabel a signer, and the operator of a server apply is always a signer; stillAdmitted's kind check is tested on the next request; sponsor pairs on server.action-authorized and server.request stay out of scope, as ADR 0017 item 10 states; sponsoredFor reads the plan, whose sponsored pairs assertSponsored has already checked against the policy (Sonnet P4)

## Ballots

- claude-opus ACCEPT ×5, claude-sonnet ACCEPT ×5, deepseek-advisory ACCEPT (not counted). Recorded response SHA-256: opus `0ace6f403bbab124a93d69e331aac2457ce2eff95764d9098af2e0b618c59428`, sonnet `7146a796d7e19a8b37bf51c5158fb77e423c228893db5e20886b6d06a1a95736`.

## Process accounting

4 counted-member substantive calls, 0 failed; provider-reported tokens: 5,396,803 input and 30,387 output; 319 s of accounted call time; 15 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/access63/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
