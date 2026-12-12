# ARB chair record — arb-vpn26-r1: verjson-vpn-policy #26 null group peers (verjson-vpn-policy#26)

- **Run ID:** `arb-vpn26-r1`.
- **Date:** 2026-12-12 (UTC)
- **Subject head:** verjson-vpn-policy#26 at `694a16662c01ef704d414c5615c7897b502f7ba0` (base main `ac7f688478260e387fd0413a39da87da8eeb51f7`); discovery ran at `6ee338d94024f7eb96ae6bf7acf31ab2dee82e25`.
- **Verdict: APPROVED. verjson-vpn-policy#26 may merge at exact head `694a16662c01ef704d414c5615c7897b502f7ba0`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `91f2d0191395dece26743e126a0c98aa067ff0645a5b388588851ba82dc05dbb` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-vpn-policy#26":"694a16662c01ef704d414c5615c7897b502f7ba0"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"91f2d0191395dece26743e126a0c98aa067ff0645a5b388588851ba82dc05dbb","run_id":"arb-vpn26-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-vpn26-r1`
- **Citation slate digest (SHA-256 of the fence body):** `cb3f929ef0e313f17320af8d9432e3a98b30bec5038af83bffc2b3431525cdea`
- **Ledger slate digest:** `91f2d0191395dece26743e126a0c98aa067ff0645a5b388588851ba82dc05dbb`

## Charter and process

- **Question:** may verJSON/verjson-vpn-policy#26 merge at its exact head under verJSON/.github ADR 0271? #26 fixes the stop recorded on apply log #22 on 2026-12-12. The live NetBird API returns `peers: null` for the empty access group `dev-1-operators`, which the #25 apply had just created, and the export schema required an array, so every plan and apply failed to parse. `GroupSchema.peers` now reads null as `[]` only when `peers_count` is 0. A null with a non-zero count and a missing field are still refused.
- **Decision owner:** Pouya (pyousefi). Under the owner's standing direction (portal, 2026-12-11), an independent ARB review stands in for the owner's approval.
- **Chair's live check before the board** (read-only GET): the only nulls in the API are groups' `peers` (only `dev-1-operators`), groups' `resources` (not read) and policies' `source_posture_checks` (already handled). At the base, the export fails at `groups.13.peers`. At the head, the plan has exactly `policy add dev-1-operators-verjson-dev-1 ready`.
- **Discovery (`6ee338d`):** all three members returned MERGE.
  - claude-opus-5-5: F1 (verified fail-closed) and proposals P1-P4.
  - claude-sonnet-5-5: F1-F4.
  - deepseek-v4-pro: F1-F2.
- **Chair dispositions:**
  - Adopted:
    - tests at the failure point, asked for by all three: an apply-engine test of the post-write re-read with `peers: null`, and a plan test. Both fail against the base schema.
    - narrower comment and NEXT claims (claude-sonnet F1/F4).
  - Not adopted, with reasons:
    - requiring `peers.length === peers_count`: out of scope, since existing fixtures and NetBird's own peer lookup can legitimately differ;
    - loosening other list fields: none is null live, they have no count to guard on, and they feed the evidence references.
  - Recorded as operational: the next apply needs a fresh, digest-bound invariant 11 confirmation.
- **Fix (`694a166`):** two tests, a code comment and the NEXT text. No schema logic changed.
- **Round 1 (`694a166`, revision 1):** all three members accepted all six candidates.
- **Chair checks (trusted runner, Node 26, at `694a166`):** all passed:
  - `npm test` 260/260;
  - typecheck, lint, `format:check` and the changelog contract test;
  - the NEXT base-to-head check.

  GitHub CI at the head succeeded.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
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
| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-12T19:11:41.040335+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-12T19:11:45.566576+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-12T19:11:29.417832+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-vpn-policy#26 MAY merge at exact head 694a16662c01ef704d414c5615c7897b502f7ba0. Every discovery finding (claude-opus F1, P1-P4; claude-sonnet F1-F4; deepseek-v4-pro F1-F2), recorded at 6ee338d, is resolved or dispositioned as C-1 and R-1..R-4 state, and the change 6ee338d..694a166 (two tests, a comment and the NEXT text) introduces no new defect
- **C-1:** Fail-closed analysis (all three members): every live read this change affects parses through NetbirdExportSchema (the plan, apply's first read and its post-write re-read at src/apply.ts), so consumers see an array, never null; a declared destination group read as [] produces 'declared but not live' drift and a block, never a pass; the access group dev-1-operators is never compared (ADR 0001); inUseReasons uses peers_count; the group-exists check before an add (groupsNamed) filters the raw list by name and is unaffected; peers: null with a non-zero peers_count and a missing peers field are still refused. Against a read-only live export the base fails to parse at groups.13.peers and the head plans exactly policy add dev-1-operators-verjson-dev-1 ready
- **R-1:** Tests at the failure point (claude-opus P1, claude-sonnet F2, deepseek F1, adopted): tests/apply.test.ts now runs runApply through a group add whose post-write re-read returns the created access group as peers: null, peers_count: 0, resources: null and asserts outcome applied with group:platform-admins digested, and a plan test parses that shape and plans only the policy add; both fail against the base schema (verified by restoring main's export.ts: 2 failures), and the schema tests cover the guard, the transform and the missing field
- **R-2:** Claim narrowed (claude-sonnet F1/F4, adopted): the comment and the NEXT fragment now claim only what the guard does (a null list with a non-zero count is refused; an array is taken as given) and say the field is always present and null when empty; requiring peers.length to equal peers_count is out of scope because existing fixtures and NetBird's own lookup (a deleted peer shortens the list) can legitimately differ, and an array is the pre-existing behaviour
- **R-3:** Other list fields stay strict (claude-opus P2, claude-sonnet F3, deepseek F2): users' and setup keys' auto_groups, route and network-resource groups remain non-nullable; live GET shows no null in users (8), setup keys (25), policies' rule sources and destinations, routes (0) or networks (0), groups' resources is null but not read, and these fields carry no count to guard on and feed ADR 0003 evidence references, so loosening them would risk failing open; any future live null gets its own reviewed PR. The NEXT fragment records this
- **R-4:** Out of scope and operational (claude-opus P3/P4): the PR body's 'first apply for #25' and the apply log's run numbering both describe the same 2026-12-12 run; the next apply is expected to compute a fresh evidence digest now that verjson-dev-1-server holds its peer, and needs its own ADR 0003 invariant 11 confirmation bound to that digest on apply log #22; this board does not decide or give that confirmation

## Ballots

- arb-vpn26-r1: claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6. Recorded response SHA-256: claude-opus `bae6d5091c15e4263e87be1b4b24f5cfe6f2ee6cf71cae9316d0ccf0d98f54a7`, claude-sonnet `afea201fb0743068fc2aa5e6090cbb43e05d355c5f7ce26f99e3197b48bbc507`, deepseek `48307c5349181b0255b3513088f5f5eca2181424d86587cacc45fd4d569c72fc`.

## Process accounting

6 counted-member substantive calls, 0 failed; provider-reported tokens: 1,426,991 input and 52,882 output; 500 s of accounted call time; 5 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/anywhere/vpn26/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
