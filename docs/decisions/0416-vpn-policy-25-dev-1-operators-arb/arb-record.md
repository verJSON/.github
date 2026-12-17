# ARB chair record — arb-vpn25-r1: verjson-vpn-policy #25 dev-1-operators SSH (verjson-vpn-policy#25)

- **Run ID:** `arb-vpn25-r1`.
- **Date:** 2026-12-12 (UTC)
- **Subject head:** verjson-vpn-policy#25 at `13abf3abd411652a787766ac3eb02ac78c67cdeb` (base main `7576d9d7115c82fa58cb8be3379428e441fd5047`); discovery ran at `80f6975997b0c78a07470955c071d948840de1d6`.
- **Verdict: APPROVED. verjson-vpn-policy#25 may merge at exact head `13abf3abd411652a787766ac3eb02ac78c67cdeb`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `e4dc45cda22476322864db320079e710d41df35cc62be2b1097143ef98f9bea8` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-vpn-policy#25":"13abf3abd411652a787766ac3eb02ac78c67cdeb"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"e4dc45cda22476322864db320079e710d41df35cc62be2b1097143ef98f9bea8","run_id":"arb-vpn25-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-vpn25-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b29ca2f8a27129e1a8934615e1c50be4e6199e2820fa34e41b5873ffb5c623f9`
- **Ledger slate digest:** `e4dc45cda22476322864db320079e710d41df35cc62be2b1097143ef98f9bea8`

## Charter and process

- **Question:** may verJSON/verjson-vpn-policy#25 merge at its exact head under verJSON/.github ADR 0271? #25 is step 2 of verjson-docs#87. It declares a new, initially empty access group `dev-1-operators` (membership owned by the accounts lifecycle), a destination group `verjson-dev-1-server` holding only `verjson-dev-1` (100.119.171.208) and the managed rule `dev-1-operators-verjson-dev-1`: tcp 22 only, one direction, expiring 2027-02-10.
- **Decision owner:** Pouya (pyousefi). The owner directed the change on verjson-docs#87. The ADR 0001 decision 4 and 6 records for this PR are settled under the owner's standing escalation authority (portal, 2026-12-11), quoted verbatim in the PR's standing-authority comment, with the options documented. They are not presented as the owner's words.
- **Discovery (`80f6975`):**
  - claude-opus-5-5 returned MERGE with proposals P1-P6.
  - claude-sonnet-5-5 returned MERGE with proposals F1-F5.
  - deepseek-v4-pro returned CHANGES with F1-F4.
- **Chair dispositions:**
  - Adopted:
    - authority wording (the rule purpose is now "owner-directed", with the dedicated group and the expiry under standing authority; the attribution of #87's corrections to the session; the accounts-lifecycle capacity; that the ARB gives no owner confirmation);
    - membership and revocation conditions (a user's auto-assigned group reaches every peer the user owns; fleet-admins still reaches the host);
    - the renewal dependency once public SSH is removed;
    - two test pins.
  - Deferred to verjson-vpn-policy#14: posture checks.
  - Not upheld: deepseek F2 (expiry not enforced). `plan.ts` drops an expired rule and plans its removal, and a unit test covers it.
- **Fix (`13abf3a`):** the rule purpose, the NEXT fragment and two test assertions. Two PR amendment comments and a verjson-docs#87 clarification were also posted.
- **Round 1 (`13abf3a`, revision 1):**
  - claude-sonnet and deepseek accepted all candidates.
  - claude-opus asked to revise M-1, R-2 (the full membership record from peer ownership data) and R-4 (do not prescribe how ADR 0003 invariant 11 is met).
  - The chair adopted both corrections.
- **Round 2 (`13abf3a`, revision 2):** all three members accepted all six candidates.
- **Chair checks (trusted runner, Node 26, at `13abf3a`):** all passed:
  - `npm test` 255/255;
  - typecheck, lint, `format:check` and the changelog contract test;
  - the NEXT base-to-head check.

  GitHub CI at the head succeeded. A plan against a read-only live export has exactly three entries: two ready group adds and the policy, blocked-on-input.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-12T18:18:22.980991+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-12T18:18:27.344524+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-12T18:18:19.926365+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-vpn-policy#25 MAY merge at exact head 13abf3abd411652a787766ac3eb02ac78c67cdeb. Every discovery finding (claude-opus P1-P6, claude-sonnet F1-F5, deepseek-v4-pro F1-F4), recorded at 80f6975, is resolved or dispositioned as C-1 and R-1..R-4 (revision 2, with claude-opus's arb-vpn25-r1 corrections to R-2 and R-4 adopted) state, and the change 80f6975..13abf3a (rule purpose, NEXT text, two test assertions) introduces no new defect
- **C-1:** Scope (all three members): the grant is tcp 22 only, bidirectional false, from the new access group dev-1-operators (created empty, no declared members) to the destination group verjson-dev-1-server, which declares only verjson-dev-1 100.119.171.208 (live peer dc7emv07gikc73e60prg, ssh_enabled false, so tcp 22 is the host's OpenSSH); against a read-only live export the plan has exactly three entries (two ready group adds, the policy blocked-on-input until the destination group exists), so two applies are needed; the console policy 'Admin SSH to fleet-development' is unmanaged and unchanged; dev-1's ai-devs membership only makes it a source and grants nothing here
- **R-1:** Authority wording (claude-opus P2/P3, claude-sonnet F5, deepseek F1/F4): the rule purpose now says the rule is owner-directed on verjson-docs#87 and that the dedicated group and the expiry were chosen under the owner's standing authority (2026-12-11), not 'owner-authorized'; the PR amendment comment (issuecomment-7657366974) states that #87's 'Corrections and ordering' are the session's correction adopted under standing authority, that the standing-authority grantor is also the accounts-lifecycle owner in the owner-approved solo-operator mode (verjson-docs#77, verjson-access ADR 0016), which is the capacity of the decision 4 record, and that the ARB reviews the evidence and does not give the owner's confirmation
- **R-2:** Membership and revocation (claude-opus P1, claude-sonnet F1/F3/F4; arb-vpn25-r1 claude-opus REVISE adopted): the NEXT fragment says a user's auto-assigned group reaches every peer the user owns, so each membership record lists those peers and a peer that is not a personal workstation gets per-peer membership instead, and that revoking someone's SSH to the host means checking fleet-admins too; the second PR amendment (issuecomment-7657456916) and verjson-docs#87 (issuecomment-7657457255) require each dev-1-operators membership change to be recorded on #87 before it takes effect, naming who made the edit and when, the group, the NetBird user, and every peer that user owns by name and ID taken from the management API's peer user_id field; read-only on 2026-12-12 the SSO user pouya@verjson.com owns exactly verjson-windows-workstation (dcbbro87gikc73e9qovg) and verjson-wsl-workstation (dcbbem87gikc73e9qa90), and the lightkeeper agent peer (dcdi7ig7gikc73996ugg) has no owning user (setup key) and is ruled out; no peer ID is declared in the policy
- **R-3:** Expiry (deepseek F2 not upheld; claude-opus P5, claude-sonnet F2 adopted): plan.ts drops a rule whose expires date is before today from the rendered policy and plans its live managed policy as a ready removal with reasonCode expired (unit test at tests/providers/netbird/plan.test.ts 'rule expired on 2026-12-05'), so 'the first apply after that date removes it' is accurate; 2027-02-10 is 60 days, the same window as purebrain-verjson-netcup; the NEXT fragment now says that once verjson-docs#87 step 4 removes public SSH the rule needs a reviewed renewal before 2027-02-10 or the provider console remains the only other way in
- **R-4:** Deferred and out of scope (deepseek F3, claude-opus P4/P6; arb-vpn25-r1 claude-opus REVISE adopted): posture checks on this rule are the follow-up verjson-vpn-policy#14 (requirements commented there from verjson-docs#87), deferred under the owner's standing authority and named in NEXT; the ADR 0003 invariant 11 confirmation is not part of this merge: on apply log #22 it must meet invariant 11 as written, quoting the evidence digest, naming OpenSSH on tcp 22 at 100.119.171.208 and stating that dev-1-operators may reach it, and whether the owner's verbatim standing confirmation for blocked NetBird applies qualifies is judged and recorded at that apply, not by this board (second amendment; #87 clarified in issuecomment-7657457255); the plan test also pins the policy's enabled flag and empty source_posture_checks

## Ballots

- arb-vpn25-r1 round 1 (revision 1, slate `afedb659367fe55a64f6b0d71de911db191264dfe76585db4eef990e0affd26b`): claude-sonnet and deepseek ACCEPT ×6; claude-opus ACCEPT C-1, R-1, R-3 and REVISE M-1, R-2, R-4 (adopted by the chair into revision 2).
- arb-vpn25-r1: claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6. Recorded response SHA-256: claude-opus `c146f551ceafd0e97dd68026ff1d8e2bb43d26d0414fbf8f5e6627d68ce34a07`, claude-sonnet `d423f9eaf41761f0cddaa08cb3572b4dc5d9df886422d56065d1a7473529f9e5`, deepseek `0f0c64afd251f103c671e0a9b023bab37d986a35e790fe2b7c1d496df95a31cc`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 1,831,976 input and 97,865 output; 886 s of accounted call time; 15 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/anywhere/vpn25/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
