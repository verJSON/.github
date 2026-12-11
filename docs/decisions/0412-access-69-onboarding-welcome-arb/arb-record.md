# ARB chair record — arb-access69-r2: onboarding welcome message (verjson-access#69)

- **Run ID:** `arb-access69-r2`.
- **Date:** 2026-12-11 (UTC)
- **Subject head:** verjson-access#69 at `17d8bcb9de825500933f54bacfdeabfa688f8517` (base main `d337cc45a9ec268ab2bc3637ac13c97a05260613`); discovery ran at `b713d201d68848b55aabf6b871ec1225baf0b8c6`.
- **Verdict: APPROVED. verjson-access#69 may merge at exact head `17d8bcb9de825500933f54bacfdeabfa688f8517`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `571f757228560b5a494d5b7c5b68fd49e4c275ec630d6a6f01b0bf9d0beb11bb` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-access#69":"17d8bcb9de825500933f54bacfdeabfa688f8517"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"571f757228560b5a494d5b7c5b68fd49e4c275ec630d6a6f01b0bf9d0beb11bb","run_id":"arb-access69-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-access69-r2`
- **Citation slate digest (SHA-256 of the fence body):** `d0b4b19df20994dacb37193e8ff1fbc8df7fdb238006f9d2bbb31430ce1c443d`
- **Ledger slate digest:** `571f757228560b5a494d5b7c5b68fd49e4c275ec630d6a6f01b0bf9d0beb11bb`

## Charter and process

- **Question:** may verJSON/verjson-access#69 merge at its exact head under verJSON/.github ADR 0271?
  - #69 implements verjson-docs ADR 0019's amendment of 2026-12-11, item 10, as verjson-access ADR 0020.
  - An `email-onboarding` connector's `welcome` grant sends a join's welcome. It is rendered with @verjson/email 0.8.0 from signed-policy templates and policy-derived input (`onboarding/v1/template-input` 1.0.0), and read back from the journal.
  - Delivery is manual by default: `onboarding-message`, then a signed confirmation. Provider delivery goes through an injected `EmailProvider`; none is wired, and none is needed for the manual path.
- **Decision owner:** Pouya (pyousefi). Coordinator deliverable 3, under the owner's standing authority.
- **Chain:** `arb-access69-r2` concludes `arb-access69-r1` (slate `b548fa984a7c1216f17d033656dfcc8712c4570507964821ba287c500a5b3a71`; CHANGES_REQUESTED at `5f88352`), whose discovery ran at `b713d20`. Budget: one decision log. r1 reserved 2 rounds and used 1; it was extended by 1 for the corrected head (`r2/extend.json`).
- **Discovery (`b713d20`):** all three verified members returned CHANGES. They found:
  - the welcome planned as access (revoke, surplus, rotation-report, mover detection);
  - welcomes for existing staff;
  - no ordering after the join;
  - an unauthenticated print command;
  - provider settings blocking every command;
  - an unpinned role;
  - ungranted identity providers in sign-in;
  - empty renders and unsafe text accepted.
- **Fixes (`5f88352`):**
  - welcome connectors are excluded from lifecycle planning;
  - welcomes go to joiners only, as the join's last step;
  - `engine.welcome` adds trust, integrity and approval checks;
  - provider delivery falls back to manual;
  - validation pins the role, refuses empty renders and unsafe shown text, and limits sign-in to granted identity providers;
  - read-back matches the exact step ID;
  - the renderer major is checked;
  - ADR 0020 records each finding's disposition.
- **Round 1 (`5f88352`):** claude-sonnet ACCEPT ×8. claude-opus REVISE R-1 and M-1: the all-manual joiner residual. deepseek-v4-pro REVISE R-5 and M-1: U+206A–U+206F.
- **Correction (`17d8bcb`):**
  - The shown-text rule covers U+2060–U+206F, with a regression test.
  - ADR 0020 records the all-manual residual and its rejected alternative, pinned by a test.
- **Round 2 (`17d8bcb`):** all three accepted all eight candidates, each endorsing the conclusion of r1.
- **Chair checks (trusted runner, at `17d8bcb`):** `npm test` 1296/1296, typecheck, lint, format check, build, ADR index, changelog contract and NEXT base-to-head all passed.
- **Mutation proofs:** each of these fails a test:
  - the welcome back in converge or the leave;
  - welcomes for movers;
  - the welcome depending only on revocations;
  - no role pin;
  - every identity provider listed in sign-in;
  - empty renders allowed;
  - unsafe text allowed, or the pattern narrowed back;
  - a prefix match on the read-back;
  - throwing when no provider is set;
  - `engine.welcome` without the approval check or the plan checks.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-11T20:38:51.136337+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T20:38:55.422021+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-11T20:38:57.656180+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-access#69 MAY merge at exact head 17d8bcb9de825500933f54bacfdeabfa688f8517. Every discovery finding (claude-opus D1-D4, P1-P5; claude-sonnet D1-D7, P1-P7; deepseek-v4-pro ARB-69-01..07), recorded at b713d20, is resolved or dispositioned as C-1 and R-1..R-6 state, the arb-access69-r1 dissent on R-1 (all-manual joiner residual) and R-5 (U+206A-U+206F) is resolved at this head, and the change b713d20..17d8bcb introduces no new defect
- **C-1:** Design (ADR 0020 options A/B/C; A chosen): the welcome is an email-onboarding connector's 'welcome' grant planned, approved, journalled, audited and verified like any effect; templates live in the signed policy and render with @verjson/email 1.x (plain text, fail closed); the input is derived from the policy alone and published as https://verjson.ai/schemas/onboarding/v1/template-input.schema.json (1.0.0, generated from zod, pinned, examples, README) with settings at access/v2/email-onboarding-settings; no field can hold a credential; @verjson/email is added to the CI and container allowlists; manual delivery works end to end without any credential and provider delivery is mocked in tests
- **R-1:** Resolved (all three: claude-opus D1/D2, claude-sonnet D1/D2, deepseek-v4-pro ARB-69-01): welcome connectors leave lifecycle planning: they are excluded from mover detection (hasAccount), revocation of extra grants, unobservable surplus and the leaver order (no rotation-report, revoke or deactivate), so a leave or a move plans nothing there and a sent welcome is never revoked; a welcome is drafted only for a joiner (no account at any identity-provider or application connector, no previous profile), so adding the grant to a profile mails no existing staff wherever an identity-provider or application connector can observe accounts, and where none can (all manual) ADR 0020 item 4 records the residual (one approved welcome per existing person, at most once) and its rejected alternative, pinned by a test (claude-opus, arb-access69-r1 ballot); tests: a leave in both delivery modes plans exactly the steps of the same policy without the connector, existing staff get no welcome, a welcomed mover losing the grant gets no welcome step and no revoke; chair mutation proofs: putting welcome connectors back in converge (4 tests) or the leave (1), and drafting welcomes for movers (1), each fail
- **R-2:** Resolved (claude-opus P1, claude-sonnet D4): a welcome is the join's last step: it depends on every other step of the person's join (grants, prerequisites and revocations), so a failed or blocked grant also blocks the welcome that would describe it; test asserts the dependency set; chair mutation proof: depending only on revocations fails it
- **R-3:** Resolved (claude-opus D3, claude-sonnet D5): onboarding-message goes through a new engine.welcome that runs the same checks as verify and status (trust root required, intact plan, made under this accepted policy), refuses a step that is not a manual welcome, and prints only once the plan holds the approvals its apply needs, so nothing unapproved can be sent; tests: refused before approval (PLAN_NOT_APPROVED), for another policy (PLAN_STALE), an edited plan, no trust root (usage), a non-welcome step and an automatic welcome; chair mutation proofs: dropping the approval check or the plan checks each fail
- **R-4:** Resolved (claude-opus D4, claude-sonnet D6): a policy with delivery 'provider' in a deployment with no provider never fails construction (which blocked every command, leaves included); the welcome falls back to a manual step; tested at connector level and by a leave in provider mode; chair mutation proof: throwing on construction fails two tests
- **R-5:** Resolved (claude-sonnet D3, deepseek-v4-pro ARB-69-03/04/06, claude-opus P2, claude-sonnet P2/P5): policy validation pins role application and refuses a welcome that renders an empty subject or text; signIn lists only the identity providers the person's profile grants; shown text (names, issuers, grants, account IDs) refuses control, bidi and invisible format characters, U+2060-U+206F included (deepseek-v4-pro, arb-access69-r1 ballot), as a pattern, so the published schema states it too; the renderer contract is checked to be 1.x at load; tests for each; chair mutation proofs: no role pin, all identity providers, allowing empty renders, and allowing unsafe text each fail a test
- **R-6:** Resolved or dispositioned (deepseek-v4-pro ARB-69-02/05/07, claude-sonnet D7/P1/P3/P4/P7, claude-opus P3/P4): the read-back matches the exact welcome step ID only (no prefix), counting completed or confirmed, never aborted, failed or awaiting; ADR 0020 records the duplicate-send paths (crash, failure after acceptance, abort), the read-back's limits (email change, rehire, connector rename, journal loss), the confirmation binding the step not the text, and the sender as a signed-policy trust assumption; an inactive sponsor is already refused by ADR 0017 validation; the first file name follows verjson-docs ADR 0032 item 4; the UsageError comment is restored; every finding's disposition is tabled in ADR 0020; chair mutation proof: a prefix match fails a test

## Ballots

- arb-access69-r1 (at `5f88352`, slate `b548fa984a7c1216f17d033656dfcc8712c4570507964821ba287c500a5b3a71`): claude-sonnet ACCEPT ×8; claude-opus REVISE R-1 and M-1 (all-manual joiner residual); deepseek-v4-pro REVISE R-5 and M-1 (U+206A-U+206F); corrected at `17d8bcb`.
- arb-access69-r2: claude-opus ACCEPT ×8, claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8. Recorded response SHA-256: claude-opus `0828d4dc3dcb101b017bee13d1e2d68be83ebfbc644cc1eb4ceaa319db1050be`, claude-sonnet `fbd4f82b9ab7951908b8f57e49c9b36d70474dc55407ae8cd34ac8ae4ab52748`, deepseek `b3b4e1edce054ed8ccee815fc4a6117c009db669f4127f9d27faeb810a98b417`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 6,990,720 input and 131,822 output; 1,127 s of accounted call time; 30 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/access69/r2/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
