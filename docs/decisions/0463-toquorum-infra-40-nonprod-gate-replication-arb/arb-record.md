# ARB chair record — arb-infra-repldef-r1: toquorum-infra nonprod preview gate replication fix (toquorum-infra#40)

- **Run ID:** `arb-infra-repldef-r1`
- **Date:** 2026-12-16 (UTC)
- **Subject head:** toquorum-infra#40 at `7eb938e2633c6252b4124cec94c5e8bad191d9a5` (base main `80f093a470cf1053a3013fc8d5ed310a1da0450d`). Discovery ran at `6fa2f0a2942c5c71b2d0e7c2899d78f9c5cbf3e0`.
- **Verdict: APPROVED.** toquorum-infra#40 may merge at exact head `7eb938e2633c6252b4124cec94c5e8bad191d9a5`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `c206993ca0d52c1846f854edfb94a6631ef8102822f947f20708249de3f9e5d0` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum-infra#40":"7eb938e2633c6252b4124cec94c5e8bad191d9a5"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"c206993ca0d52c1846f854edfb94a6631ef8102822f947f20708249de3f9e5d0","run_id":"arb-infra-repldef-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-infra-repldef-r1`
- **Citation slate digest (SHA-256 of the fence body):** `4828f0b631a687f66e3f2f36cad610af2ad30693590ce3925b110150c2f1828a`
- **Ledger slate digest:** `c206993ca0d52c1846f854edfb94a6631ef8102822f947f20708249de3f9e5d0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum-infra#40 merge at its exact head? It closes toquorum-infra#39. The operator's real nonprod preview at `80f093a` (toquorum#1009 step 7, run read-only) writes each certificate container's `replication: { auto: {} }` as `{"__defaults":[],"auto":{"__defaults":[]}}`. `scripts/nonprod-preview-gate.cjs` (from #35, ADR 0446) compared that literally and refused all three containers as not automatic. Nothing else in that preview was refused, and its non-`same` steps were exactly #33's 3 Secret creates and 7 `vm-reads-*` bindings.
- **Scope:** narrow, this change only. The rest of the gate and the operator script was adjudicated by `arb-infra-opscript-r9` (ADR 0446) and `arb-infra-npmrc-r1` (ADR 0462).
- **Direction:** the team lead instructed a minimal, safe fix that keeps the gate fail-closed. It was decided under the standing authorities, quoted verbatim:
  - Pouya, portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Pouya, portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **Options** (C-1):
  1. Drop only empty-array `__defaults`, at any depth, in the replication value (chosen).
  2. Strip every `__defaults` whatever its value (rejected: it hides defaulted fields).
  3. Normalise all inputs (rejected: wider than the defect).
  4. Accept any replication with `auto` (rejected: it admits customer-managed encryption).
- **Other comparisons** (R-2): the string comparisons and `secretIdMatches` are unaffected. `extraKeys` and the update branch can only refuse on markers, never allow, and ADR 0004 records both.
- **Discovery** at `6fa2f0a`: claude-opus-5-5, claude-sonnet-5-5 and deepseek-v4-pro all returned MERGE. An independent claude-opus-5-5 code review found no code defect. The proposals were adopted at `7eb938e`:
  - `__proto__` and empty-marker negatives;
  - top-level markers;
  - the refusal reason asserted;
  - ADR 0004 wording.

  The real-preview fixture was dispositioned with no change (R-3).
- **Chair checks at the head** (`prepare_review.py`, Node 26.15.0), with no blocking result: the gcp build and all 52 infra tests.
- **Local verification:** the old gate and five mutants each fail the new test.
- **Not verified:** nothing touched the operator script, pulumi, GCP or Cloudflare. The operator reruns `--dry-run` at the merge SHA.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 9d04f5131e9fdb407047861363549471f349f519250c0826ccaa81846e07f070 (resolver-manifest-v1)
- binding_sha256: 8863959921d4f74d290f257b8da8cdad1a3bc33b41c9a02b6a9a52d926eb34f9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ddcd39fc1f08c8dcedf0e9351704ce6ceac7631f:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-16T15:29:13.419829+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-16T15:29:17.570447+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-16T15:29:12.127081+00:00; every call's API response `model`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum-infra#40 MAY merge at exact head 7eb938e2633c6252b4124cec94c5e8bad191d9a5. It closes toquorum-infra#39 as C-1 states, its tests are as R-1 states, the other comparisons are as R-2 states, every discovery finding recorded at 6fa2f0a is resolved or dispositioned as R-3 states, the change 6fa2f0a..7eb938e (tests and ADR/NEXT wording only) introduces no new defect, and the verification boundary is as R-4 states
- **C-1:** Fix: withoutEmptyDefaults removes a __defaults key only when its value is an array of length 0, recursing into objects and arrays and returning null and primitives unchanged; it is applied only to inputs.replication before sameJson(..., { auto: {} }). A non-empty or non-array __defaults, auto.customerManagedEncryption, userManaged, a missing auto, a JSON-parsed __proto__ key or any other key survives and is refused, so the gate stays fail-closed. Options: (1) drop only empty-array __defaults at any depth in the replication value, chosen; (2) strip every __defaults whatever its value, rejected because a non-empty marker would hide defaulted fields and widen the accepted set; (3) normalise all inputs globally, rejected as wider than the defect; (4) accept any replication with auto present, rejected because it would admit customer-managed encryption
- **R-1:** Regression tests: the exact real shape (JSON.parse of {"__defaults":[],"auto":{"__defaults":[]}}) for all three containers, with top-level empty markers, alongside the seven bindings is allowed with 10 changes; 21 negatives are refused and each refusal is asserted to come from the replication check (CMEK bare, with markers, empty, and defaulted-null; non-empty, non-list and nested-list __defaults; userManaged alone and beside auto; three __proto__ cases; {__defaults: []}, {}, null, a string, an array). With the old gate the test fails; five mutants (strip any __defaults; top level only; strip a non-array __defaults; drop empty nodes other than auto; build the result by assignment so __proto__ vanishes) each fail it. 52/52 pass on Node 26.15.0 and tsc passes
- **R-2:** Other comparisons, checked against the real shape: container secretId/project, binding role/member/project and secretIdMatches are string comparisons and unaffected; extraKeys reads only top-level keys and a defaulted top-level key whose value is {"__defaults":[]} counts as non-empty and is refused; the retainOnDelete update branch compares old and new inputs with their markers as they are, so asymmetric markers refuse. Both are false refusals only (fail-closed), neither occurred in the real preview (only replication was refused, and it had no updates), and ADR 0004 records both; no code change
- **R-3:** Discovery dispositions: ADR 0004 wording that split the container/binding input list (claude-opus finding 1, claude-sonnet 4, code review 1) is fixed and says non-empty or non-list; the __proto__ test gap (opus 4, sonnet 2, deepseek 2) and the empty-marker CMEK negative (sonnet 2) are added; top-level empty markers in the whole-preview test (sonnet 3) are added; asserting the refusal reason (code review note) is added; the update-branch and extraKeys false-refusal notes (opus 2 and 3, sonnet 1, deepseek 4) are recorded in ADR 0004 with no code change, as R-2 states; committing a redacted real preview fixture (opus 5) is dispositioned no change, because the real preview is not in the repository and this change does not touch the binding path; NEXT.md citing issue #39 rather than PR #40 (sonnet 5) follows the repository's NEXT convention, no change. The independent claude-opus-5-5 code review found no code defect
- **R-4:** Verification boundary: the chair ran the infra tests, tsc and the mutants locally; the operator script, pulumi, GCP and Cloudflare were not touched; the evidence for the real preview shape and its 3+7 steps is the operator's read-only preview at 80f093a as reported on toquorum-infra#39; the operator reruns --dry-run at the merge SHA in the open owner session

## Ballots

- **Round 1** (revision 1, slate `c206993ca0d52c1846f854edfb94a6631ef8102822f947f20708249de3f9e5d0`): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6.
  - Recorded response SHA-256: claude-opus `48068036997b79832da25bb6f444f57faac2de30534aecc3f7c27bc90197d1df`, claude-sonnet `5658c462d4d27125e944ce66d0402130a94ab1b2adfbbcb7378377f1e7cccfdd`, deepseek `bc3379d8fa85ca3679a72e6f4d77e61447e3ba8a77ff1d2096d2e5df9cfb8a3d`.
- **Retained dissent:** none.

## Delivery conditions

1. **The operator reruns `--dry-run`** at #40's merge SHA in the owner session, and records on toquorum#1009 that the gate allows exactly #33's 10 changes (R-4).

## Process accounting

The decision's log covers this run:
- 6 substantive calls by counted members (three discovery, three ballots), 0 failed;
- 427,341 input and 49,454 output tokens, as reported by the providers;
- 565 s of accounted call time;
- 12 actionable findings;
- 2 rounds reserved, 1 used.

The independent code review and the provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The charter stated the narrow scope, listed the options, and asked explicitly about the other comparisons. All three members answered that question the same way (no false allow; two fail-closed false refusals), and the board converged in one round. The defect came from tests that built preview inputs by hand without Pulumi's `__defaults` markers. The new test uses the observed shape. That points at test fidelity to real provider output, not at the board's contract.

## Files (`/home/aiciv/arb-runs/tqi-repl-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and review: `PROMPT.md`, `CR-PROMPT.md`, `disc-*`, `cr1.*`
- Ledgers and packets: `draft0.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare-plan.json`, `prepare.json`, `BALLOT.md`, ballots in `r1/`
- Results: `submit-r1.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
