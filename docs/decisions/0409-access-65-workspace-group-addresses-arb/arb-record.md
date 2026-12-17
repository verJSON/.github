# ARB chair record — arb-access65-r2: Workspace group-address connector (verjson-access#65)

- **Run ID:** `arb-access65-r2`.
- **Date:** 2026-12-11 (UTC)
- **Subject head:** verjson-access#65 at `638c133d83e8eb7b11b791a0461876baca2ddadd` (base main `5cd347af23dbbae6ef6e20b508b781ef66988d95`); discovery ran at `80d100d2068aa8134076fc3534b903a23ca5cd86`.
- **Verdict: APPROVED. verjson-access#65 may merge at exact head `638c133d83e8eb7b11b791a0461876baca2ddadd`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `5f0fde73a88395871bf08d231ce4823aa8a9e1c94e347d517a64ca0443fd50b5` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-access#65":"638c133d83e8eb7b11b791a0461876baca2ddadd"},"items":["M-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"5f0fde73a88395871bf08d231ce4823aa8a9e1c94e347d517a64ca0443fd50b5","run_id":"arb-access65-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-access65-r2`
- **Citation slate digest (SHA-256 of the fence body):** `5faa7b0cbda3ba92457dcb5011ce7ff9b108ec7ca66b4863212ca9deedc1c3e3`
- **Ledger slate digest:** `5f0fde73a88395871bf08d231ce4823aa8a9e1c94e347d517a64ca0443fd50b5`

## Charter and process

- **Question:** may verJSON/verjson-access#65 merge at its exact head under verJSON/.github ADR 0271? #65 adds the `google-workspace-group-addresses` connector (verjson-access ADR 0018): a free Google Group address for a sponsored agent or system principal whose only member is its sponsor, implementing verjson-docs ADR 0019's amendment of 2026-12-11, item 7. Mocked I/O only; no live Workspace write.
- **Decision owner:** Pouya (pyousefi); governing decisions approved by `arb-agent46-r2` (verJSON/.github ADR 0406) under the owner's standing authority.
- **Chain:** `arb-access65-r2` concludes `arb-access65-r1` (slate `09eaecac1de50266d3a1d42e59a2584d1ab5ac8ff4e86a562710de51b3d2a41b`; CHANGES_REQUESTED at `f157153`), whose discovery ran at `80d100d`. Budget: one decision log; r1 reserved 2 rounds and used 1; extended by 1 round (`r2/extend.json`) because the corrected head changes the charter's source pins.
- **Discovery (`80d100d`):** all three verified members returned CHANGES: whole-policy plans aborted on people the connector does not serve; a partial create orphaned the group; partial or drifted retirements could not be resumed; a 404 on the parent lookup passed the nesting check; the credential's customer was never checked; settings and schema gaps; role-group address collisions.
- **Fixes (`f157153`):** per-person read-back with no request for unserved people and validation of the `address` grant; a failure after creation names the group ID; convergent invite and resumable convergent retirement under a signed enrollment only; strict 404s; a customer check per session; more pinned settings, patched; member removal by ID; `reservedAddresses`; the schema's domain pattern.
- **Round 1 (`f157153`):** claude-sonnet ACCEPT ×9; claude-opus REVISE R-6 and REJECT M-1; deepseek-v4-pro REJECT R-6 and M-1: `converge` re-inserted a kept sponsor when a group held the sponsor and a stray member.
- **Correction (`638c133`):** `converge` adds the sponsor only when no conforming sponsor membership was kept, with a test asserting no second insert; ADR 0018 item 7 states the order.
- **Chair checks (trusted runner, at `638c133`):** `npm test` 1264/1264, typecheck, lint, format check, build, ADR index, changelog contract, NEXT base-to-head. All passed. Mutation proofs at the fixes: throwing for unserved people, dropping the group ID from a partial-create error, refusing a half-retired state, reading a parents 404 as none, removing the customer check, removing the reserved-address check and always inserting the sponsor each fail a test.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-11T17:47:44.604812+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T17:47:48.703158+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-11T17:47:50.653330+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-access#65 MAY merge at exact head 638c133d83e8eb7b11b791a0461876baca2ddadd. Every discovery defect (claude-opus F1-F4, claude-sonnet D1-D7, deepseek-v4-pro VJA65-01..04), recorded at 80d100d, is resolved or dispositioned as R-1..R-8 state, the round-1 dissent on R-6 (converge re-inserting a kept sponsor) is fixed at this head, and the fixes introduce no new defect
- **R-1:** Resolved (Opus F1/P5, Sonnet D1/D4): a person the connector does not serve (human, format-1, mailIdentity user, no sponsor) reads as no address with no request, and revocation/deactivation for them does nothing; policy validation refuses the address grant to anyone ineligible or for an address the settings refuse; drift, nesting, half-finished creates or retirements, an enrolled group at another address and an unenrolled group at the address read as present without the grant, so they affect only that person's steps; tests plan the whole policy with humans and a human leave with the connector configured; chair mutation proof: throwing for unserved people fails two tests
- **R-2:** Resolved (Opus F2, Sonnet D2, DeepSeek VJA65-01): any failure after the group is created names the group ID and the exact enrollment entry, and an enrolled group in any intermediate state is completed by the next (convergent) invite; the remaining crash-between-create-and-error gap is documented in ADR 0018 item 6 with operator recovery (verify the description, then enroll), never automatic adoption; tests inject failures at the settings PATCH and the member POST and complete the group in a fresh run; chair mutation proof: dropping the ID from the error fails a test
- **R-3:** Resolved (Opus F3, Sonnet D3, DeepSeek VJA65-02/03): retirement of an enrolled group converges from any state (retired settings first, then every member removed by member ID), resumes after an interruption, writes nothing for an already-retired group, and is authorized only by a signed enrollment, never by an in-run creation; tests cover active, stray member, both half-retired states, an interrupted retirement and the no-write case; chair mutation proof: refusing a half state fails a test
- **R-4:** Resolved (Opus F4, Sonnet D5): a 404 is an answer only on a group's first lookup (by ID or address); a 404 on members, settings or the parent lookup refuses; member removal treats 404 as already gone; tests inject a 404 on each; chair mutation proof: reading a parents 404 as none fails a test
- **R-5:** Resolved (Sonnet D6, Opus P3/P6): every session reads the credential's own customer (customers/my_customer) and refuses another than customerId before any other request; ADR 0018, README and NEXT state that members are read by the enrolled ID and settings and parents by the address the Directory returns for it; the test fake keys Groups Settings and parents by address only and members by ID only; chair mutation proof: removing the customer check fails a test
- **R-6:** Resolved (Sonnet D7, Opus P1, Sonnet P4, DeepSeek VJA65-05 in part; arb-access65-r1 dissent by claude-opus and deepseek-v4-pro): an enrolled invite converges the group from any non-nested state in this order: it removes every member other than a conforming sponsor membership (MEMBER, USER), patches the active settings, and adds the sponsor only when no conforming sponsor membership was kept (never a duplicate insert); in a sponsor change it removes the old sponsor before the new one is added, never both; a re-grant reactivates a retired address; the in-run creation map is used only for read-back; a nested group is refused at invite; ADR 0018 item 7 states the order; tests cover drift with a stray only, [sponsor, stray] with no second insert, re-grant, sponsor change ordering and nesting; chair mutation proof: always inserting the sponsor fails the new test
- **R-7:** Resolved (Opus P2/P4, Sonnet P1/P2/P3, DeepSeek VJA65-04): settings are patched (never replaced) and the pinned set adds discovery, contact, member moderation, leave, web posting and collaborative inbox; members are removed by member ID; the settings schema states the comma-separated domain pattern; reservedAddresses refuses exact addresses before any request; validation and connector refuse the same addresses
- **R-8:** Dispositioned: role groups are mapped by immutable group ID and this connector only creates new groups, so a created address never takes a mapped group's ID (DeepSeek VJA65-04, with reservedAddresses as the operator control); an email change for a group-mode identity is an operator step stated in ADR 0018 (DeepSeek VJA65-05); per-person handling uses read-back grants rather than an engine change to observation errors; no live Workspace write is made, and production use waits for a disposable-account canary that qualifies customers/my_customer, a group address as userKey, PATCH semantics, the settings values and the credential's reach

## Ballots

- arb-access65-r1 (slate `09eaecac…a41b`): claude-sonnet ACCEPT ×9; claude-opus REVISE R-6, REJECT M-1; deepseek REJECT R-6, M-1 (converge re-inserted a kept sponsor).
- arb-access65-r2: claude-opus ACCEPT ×9, claude-sonnet ACCEPT ×9, deepseek ACCEPT ×9. Recorded response SHA-256: claude-opus `dff768d20b7caf2c6fba2341f3090a634d04ea2763822eb57cebe56524c8ef0d`, claude-sonnet `da008c3f825ea61def5f43574cf47f6dd9fc1ae9cda6b620eec2a390995caad9`, deepseek `2d66c1d37127e7c8f3bea9b8a0c0de0bb477b40435f5954d9a0d26d866da1966`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 4,606,447 input and 111,823 output; 1,052 s of accounted call time; 28 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/access65/r2/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
