# ARB chair record — arb-docsADR27-r4: ADR 0027 nightly improvement loop (verjson-docs#103)

- **Run ID:** `arb-docsADR27-r4` (the fourth run of a chain, arb-docsADR27-r1 to r4; 1 ballot round used here; 8 rounds reserved across the chain with three recorded extensions).
- **Date:** 2026-12-19 (UTC)
- **Subject head:** verjson-docs#103 at `13ef0be734131c8cf8b8ef2c74109b4c2a0f6b5f` (base main `7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead`). Discovery ran at `3c80294b577f94d4f0b9cdc0a16274faf83cac41`.
- **Verdict: APPROVED.** verjson-docs#103 may merge at exact head `13ef0be734131c8cf8b8ef2c74109b4c2a0f6b5f`. All three verified members unanimously accepted every candidate on the slate. **The merge is held:** under ADR 0027 decision 4b's interim owner-token rule the agent does not merge, approve or post the ADR 0202 receipt with the owner's token. The owner confirms owner decisions 1 to 10 at this head, decides proposed owner decisions 11 to 14, and merges at this exact head.
- **Ledger slate digest:** `69c11e1b4261d2e1221adcfe69b008c9a8beacccbeda17ebb6db7bacd16364c4` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#103":"13ef0be734131c8cf8b8ef2c74109b4c2a0f6b5f"},"items":["M-1","C-1","C-2","C-3","C-4","C-5","C-6","C-7","C-8"],"ledger_slate_sha256":"69c11e1b4261d2e1221adcfe69b008c9a8beacccbeda17ebb6db7bacd16364c4","run_id":"arb-docsADR27-r4","status":"APPROVED"}
```

- **Citation run id:** `arb-docsADR27-r4`
- **Citation slate digest (SHA-256 of the fence body):** `d3663979d2b56c42a48e4896df0d2c39090b9aef60508aab8d3efc7d3309d11f`
- **Ledger slate digest:** `69c11e1b4261d2e1221adcfe69b008c9a8beacccbeda17ebb6db7bacd16364c4`

## Charter and process

- **Question:** under `.github` ADR 0271, is the text of verjson-docs#103 approved as ADR 0027 (a nightly recursive improvement loop: three layers, Tier A/B/C promotion, owner-signed directives, the interim owner-token boundary and a staged rollout), which supersedes in part ADR 0025 decisions 3 and 7 and owner decisions 2, 3 and 4? Sensitive class: it governs how the rules that govern agents change and adds a scheduled runner and new identities.
- **Decision owner:** Pouya (repository owner, GitHub `pyousefi`). The owner directed the drafting on 2026-12-18 and the board on 2026-12-19, relayed by the Lightkeeper primary session. Owner decisions 1 to 10 bind only once the owner confirms them at this head; owner decisions 11 to 14 are proposed for the owner's decision.
- **Material given to every member:** the owner's direction as relayed, the owner-approved spec, the chair's checked facts, the dry-run report (verjson-docs#103 comment 7863553059), ADR 0025 at the base, the PR diff, the deltas since discovery, and the findings, ballots and dispositions of every earlier round.
- **Process:** one discovery round at `3c80294` (run arb-docsADR27-r1; all three members CHANGES, 24 findings), fixed at `a7d71bc`; ballots at `a7d71bc` (r1), `8a34ef7` (r2) and `9d78763` (r3) requested changes, each fixed in the PR; a head change needed a chained run each time, with an accounting extension naming the open question, the new evidence and the authority. Run arb-docsADR27-r4 balloted `13ef0be` and all three members accepted every candidate.
- **Chair checks at the head:** `npm test` (layout, catalog generation check, docs validator) and the NEXT base-to-head check, both exit 0; `prepare_review.py` not blocking; `check_review_packet.py` ok. Documentation CI is green at the head.
- **Not done by this board, by the interim owner-token rule (ADR 0027 decision 4b):** no merge, no approval and no ADR 0202 receipt is posted with the agent's token, which is the owner's account. The owner confirms, posts or authorises the receipt and citation, and merges.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T08:08:13.073990+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T08:08:16.777557+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T08:08:19.098700+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Approval verdict: the text of verJSON/verjson-docs#103 at exact head 13ef0be734131c8cf8b8ef2c74109b4c2a0f6b5f is APPROVED as ADR 0027 (Proposed until the owner confirms). It is NOT merged by the agent: under the interim owner-token rule (decision 4b) the owner confirms owner decisions 1 to 10 at this head, decides proposed owner decisions 11 to 14, and merges with the ADR 0271 citation and ADR 0202 receipt at this exact head. Every discovery finding at 3c80294 (claude-opus F1-F6, P1-P4; claude-sonnet D1-D5, P1-P4; deepseek-v4-pro F1-F5) and every ballot REVISE at a7d71bc (run arb-docsADR27-r1) , 8a34ef7 (run arb-docsADR27-r2) and 9d78763 (run arb-docsADR27-r3) is resolved or dispositioned as dispositions.md records
- **C-1:** Faithful to the owner: every requirement of spec.md and owner-direction.md is present; the owner's interim token text in decision 4b is quoted verbatim as relayed, with the drafter's notes and limits outside the quote and marked as the drafter's; every reading, tightening or replacement of an owner value by the drafter (decision 8's activation exclusions, decision 11's calibration, decision 7's directive-ledger lines) is marked and put to the owner; owner decisions 1 to 10 are dated and binding only at the accepted head; owner decisions 11 to 14 are marked proposed
- **C-2:** ADR 0025 supersession is complete and honest: decisions 3 and 7 and owner decisions 2, 3 and 4 are superseded in part, ADR 0025 is not edited (its decision 8), its Intent and invariants carry over, the waiver of the stub's precondition 2 is recorded, and the application of decision 6 (no self-merge, the registry's counting) is argued under Relation to ADR 0025
- **C-3:** Directive trust: a directive counts only with an SSH signature in namespace verjson-directive-v1 over the exact LF-normalised four-line payload (repo#issue, directive_id, issued_at, target and text) against trusted signers loaded only from main (Tier C, owner-approved), with user.id as a second check; the parser consumes only the verified payload; the ledger is keyed on directive_id and payload hash, stores payload and signature for CI re-verification, and blocks replay; the signing key stays out of any agent-reachable SSH_AUTH_SOCK, forwarding or key file
- **C-4:** Interim owner-token rule and identity: no loop component or directive verification path ever uses pyousefi's token; non-loop work uses it only under the zero-weight carve-out; verjson-access#90 is a mandatory exit gate before Tier A auto-merge or the Tier B digest; the record states that only directives are cryptographically bound and that the dry run's token was on the owner's account (disclosed for the owner's decision)
- **C-5:** Tiers and Tier A path: Tier A covers lesson records only as decision 7 defines them (fragments, provisional keys, the automatic activation, re-verified directive-ledger lines); it is reviewed and merged by the existing autonomous delivery (AI review receipt, merge admission, privileged merge), not by any loop identity or loop-dispatched session; Tier A CI accepts exactly two keys.json mutations; everything executable, agent instructions and the loop are Tier B; all L1 and the permanent list are Tier C
- **C-6:** Activation and thresholds: provisional -> active automatically (2 sessions across 2 UTC days, one at member or owner trust or a verified internal ARB record, never external), by owner approval (Tier B) or by verified directive (Tier B); until verjson-access#90 owner_account evidence and agent-written retro_fragment evidence never count, and owner_account trust is permanent for events recorded before #90; owner_account and retro_fragment events count toward neither activation session; a checkable breach acts at 2 only after activation (with automatic activation, at least four occurrences in all)
- **C-7:** Dry-run evidence is reported exactly as the report measured it ($0.74 keying cost in the record, the report measured $0.7390, against the $10 cap; early exit 2; 97% noise; 5 of 8 single-session keys; 8 of 8 keys meeting the report's trust condition, 7 only through owner trust, without decision 8's two-session condition; the Checks: read coverage gap; no board estimate) and drives decision 8's exclusion, the alias seeding before Tier A, and the calibration wording
- **C-8:** Format: CONTRIBUTING layout (README per directory), metadata.json (proposed, supersedes [25] as ADR 0012 does for a partial supersession), the regenerated index row, and the NEXT fragment with date, issue, impact and title

## Ballots

- **Discovery, run arb-docsADR27-r1 at `3c80294`:** claude-opus CHANGES (F1-F6 defects, P1-P4), claude-sonnet CHANGES (D1-D5, P1-P4), deepseek-v4-pro CHANGES (F1-F5). All fixed or dispositioned at `a7d71bc`.
- **Ballots, run arb-docsADR27-r1 at `a7d71bc`:** CHANGES_REQUESTED. claude-opus REVISE on M-1, C-1 and C-6 (the owner's 4b text not verbatim; the drafter's activation tightening unmarked; owner_account missing from the trust order); claude-sonnet REVISE on M-1 and C-7 (the dry-run cost bullet contradicted decision 11); deepseek REVISE on C-1 and C-7. Fixed at `8a34ef7`.
- **Ballots, run arb-docsADR27-r2 at `8a34ef7`:** CHANGES_REQUESTED. claude-opus REVISE on M-1 and C-1 (the spec's "calibrated from the dry run" replaced without marking); deepseek REVISE on M-1 (the acceptance named only owner decision 11); claude-sonnet accepted all. Fixed at `9d78763` (proposed owner decisions 13 and 14; the drafter's mechanisms listed in the Status).
- **Ballots, run arb-docsADR27-r3 at `9d78763`:** CHANGES_REQUESTED. claude-opus's first response had prose before the JSON and was recorded as a failed call; its one retry accepted all. deepseek REVISE on M-1 (the workflow_dispatch claim unverified); claude-sonnet accepted all. Fixed at `13ef0be` (GitHub's documentation quoted).
- **Ballots, run arb-docsADR27-r4 at `13ef0be`:** APPROVED. claude-opus, claude-sonnet and deepseek each accepted M-1 and C-1 to C-8; no dissent is retained.

## Process accounting

The decision's log covers every run of the chain:
- 15 substantive calls by counted members, 1 of them failed;
- 4,119,553 input and 185,492 output tokens, as reported by the providers;
- 1,959 s of accounted call time;
- 35 actionable findings;
- 1 retry of a malformed response; three extensions, each recorded in the decision log with its unresolved question, new evidence, reason and authority (the Lightkeeper chair under the owner's direction of 2026-12-19 and standing authority of 2026-12-11); 8 rounds reserved across 4 runs, 5 used for ballots or discovery.

No independent code-reviewer pass ran on this text; the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

The shared ledger, slate digest and per-candidate ballots preserved evidence and dissent across five rounds; every REVISE named a concrete correction, and each was applied at a new head rather than argued. Two points for the contract. First, a member's response with prose before the JSON was correctly a failed call; the ballot prompt already says "ONLY one JSON object", so no change is indicated beyond the retry the protocol allows. Second, a head change forced a chained run each round, so a short wording fix cost a full re-charter; that is the protocol's intended price for exact-head binding, and no change is proposed here.

## Files (`/home/aiciv/arb-runs/rsi/arb27r4/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
