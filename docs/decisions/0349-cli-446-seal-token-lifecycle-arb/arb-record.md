# OpenBao C4 lifecycle and D1 final-head review

Run `arb-cli-446-c4-0bc015e-r2` reviewed VerJSON/verjson-cli PR 446 at `0bc015ee39f01e45af3015049d7c40b1a4f608a8` against `b54e1fe54d1eaac6b420bcf846737b35ae196efd`. The admitted scope is the CLI implementation and its delegated seal-policy decision.

## Decision

The v3 validator returned `APPROVED`, `board_consensus=true`, `run_state_verified=true`, and `delivery_conditions_clear=false`. All three verified members accepted C4 and D1. No dissent is present in the final ballots.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"ac7f8bf7922032cb5028f56acb1498155127445ce7f8af3715555d1698f60b8f","base":"b54e1fe54d1eaac6b420bcf846737b35ae196efd","board_consensus":true,"delta_sha256":"6ea8f778dcdba9cfbd939c24dcc63966c61f3f573261660368c61f83c743f5e0","earlier_ballot_sha256":"5103f0df9abdb0998106447b16a6246dde1e1e0d3463344acfbbf23d1023ee2b","earlier_ratification_head":"4f099ab96c93ceca5dbfb2c94613408566403d85","earlier_ratification_run":"arb-cli-446-c4-4f099ab-r1","head":"0bc015ee39f01e45af3015049d7c40b1a4f608a8","ledger_sha256":"69734517c3104ef2fd334d2e8a3f74c3289f629d89e952919c75a9adb2b8d332","pull_request":446,"repository":"VerJSON/verjson-cli","run_id":"arb-cli-446-c4-0bc015e-r2","run_state_verified":true,"status":"APPROVED","votes":{"claude-opus-5-5":{"C4":"ACCEPT","D1":"ACCEPT"},"gpt-6.2-astra":{"C4":"ACCEPT","D1":"ACCEPT"},"grok-4.7-build":{"C4":"ACCEPT","D1":"ACCEPT"}}}
```

Gate R canonical fence SHA-256 `be35e93d2f07b18c248ac32edecb1654a6f078ad3a7a4da2b86d0e17cb7b5f53`. Final balloted charter and slate SHA-256 `ac7f8bf7922032cb5028f56acb1498155127445ce7f8af3715555d1698f60b8f`. Published source and archive receipts use the full Markdown file for the separate whole-file SHA-256.

## Scope and ratification

C4 covers durable issuance fencing, binding a token to its accessor before cleanup is enabled, recovering ambiguous results and finalizing only after the operator confirms replacement cutover. The pinned native OpenBao 2.7.3 qualification confirms semantic local lookup-self denial after Bash strips trailing newlines. It does not establish raw byte equality or production-container behavior.

D1 keeps update on the configured transit key’s encrypt and decrypt routes and on the holder’s own renew-self operation. The periodic orphan has a 768-hour renewal-gap tolerance and explicit_max_ttl=0. An unrevoked holder may renew indefinitely. Accessor revocation is required to contain compromise. Monitoring alone cannot contain continuing renewal.

At `4f099ab96c93ceca5dbfb2c94613408566403d85`, the owner’s delegated ratification rule was met independently for C4 and D1 in `arb-cli-446-c4-4f099ab-r1` (balloted digest `5103f0df9abdb0998106447b16a6246dde1e1e0d3463344acfbbf23d1023ee2b`). The final-head branch then changed exactly four documentation paths. The generated README wording now qualifies the normalized denial; ADR 0050 records the delegated decision. Runtime lifecycle source and the entire tests tree have the same Git objects across those two heads. [Earlier source outcome](https://github.com/verJSON/verjson-cli/pull/446#issuecomment-7332031864) · [Owner delegation](https://github.com/verJSON/verjson-docs/issues/52#issuecomment-7289951251)

## Independent ballots and delivery conditions

**gpt-6.2-astra** · Private raw ballot SHA-256 `8964b38a5aaf14ff5c341442fed876e4ebefa1bd330b7ddc96a87c95b154f1fb`.

- C4 · ACCEPT. At 0bc015e, the documentation delta preserves issuance fencing, token-to-accessor binding and fail-closed recovery; all 168 current render tests passed. The denial evidence covers native OpenBao 2.7.3 CLI framing after Bash strips trailing newlines, not production-container behavior. Acceptance is for protected delivery of this head only. Hosted gates and exact-head review requirements still apply.

- D1 · ACCEPT. For auto-unseal availability, I accept the ADR 0020 variance: update only on the configured key’s transit encrypt/decrypt paths and the token’s own auth/token/renew-self. For this periodic orphan, 768h is the tolerated gap without renewal, not a lifetime cap. With explicit_max_ttl=0, even a compromised holder can renew indefinitely while unrevoked. Containment requires accessor revocation; alerts or waiting for expiry cannot stop ongoing renewal. Custodian PGP verification, host ownership checks, initialization, restore testing, expiry alerting, recovery rehearsal and secrets-host auto-unseal remain production gates. Infisical stays authoritative until verified cutover; neither vote authorizes deployment, production credential issuance or live access.

**claude-opus-5-5** · Private raw ballot SHA-256 `a259a0fd4bccf98e6065ab20a0dcdc21d02213985323e21cd7e369974aea932d`.

- C4 · ACCEPT. Continuity shows the 4f099ab..0bc015e delta is limited to NEXT, ADR 0045, ADR 0050 and the rendered README text in readme.ts. Lifecycle code and the test tree are unchanged, and current render tests pass 168/168. At 0bc015e: the no-clobber, flushed issuance marker precedes create. Cleanup revocation is armed only after plaintext-to-accessor binding and exact inventory. Publication is a no-replace rename followed by a flush before root revocation. Finalization needs an explicit accessor-bound cutover confirmation, a durable two-accessor record, and authoritative absence before promotion. Root revocation is confirmed by one lookup against the exact native 2.7.3 lookup-self 403 framing. The new ADR and README text correctly says this comparison follows Bash trailing-newline removal, is not byte-exact, and does not qualify production-container behavior. Tokens are read with tracing and auto-export off and travel only on stdin. Doc statements of a still-pending fix-head review are historical as of commit. They do not claim earlier ballots cover this head. This vote covers only head 0bc015ee39f01e45af3015049d7c40b1a4f608a8.

  - delivery. A board vote on one head could be read as approving later commits. Merge admission requires an exact-head review receipt for 0bc015e and passing hosted gates. Any later commit needs a fresh delta review.

  - production qualification. The denial classifier was qualified only against the native CLI on a loopback dev server, and host refusals were exercised with stubs. Before sealing production data, rehearse on the target host in the production container: root-ownership refusals without stubs, init with verified custodian PGP keys, backup/restore, secrets-host auto-unseal, and replacement after expiry.

  - cutover authority. Code acceptance could be mistaken for authority to operate. Infisical stays authoritative until a verified cutover. This vote grants no deployment, credential issuance or live access.

- D1 · ACCEPT. The scope is exact. The stored policy is verified to grant only update on the configured transit encrypt/<key> and decrypt/<key> paths and on auth/token/renew-self. The token is issued with -no-default-policy, and capabilities-accessor must show deny on key, engine, policy and token-create paths. Token checks require: periodic orphan service token, period 2764800s (768h), explicit_max_ttl=0, num_uses=0, renewable. Traefik exposes only POST/PUT on those three paths plus GET sys/health. I accept the trade-off explicitly. 768h is only the tolerated gap without renewal, not a lifetime bound. With explicit_max_ttl=0, any holder, including a compromised one or one off the secrets host, can renew indefinitely while unrevoked. Expiry alerts and waiting cannot contain that. Only accessor revocation, which needs a generate-root quorum, does. ADR 0050 states this faithfully as the scoped variance from verjson-docs ADR 0020, and ADR 0045 now points to that ratification. Ratification rests on the prior validated board under owner delegation. This vote confirms that the final-head text preserves it; it does not widen it.

  - compromise detection. Renew-self is reachable by any network client holding the token, and ADR 0020's expiry alerts cannot see an attacker who keeps renewing. Before production, add unsealer audit alerting on renew-self, encrypt and decrypt from any client other than the secrets host. Restricting unsealer ingress to the secrets host's source address is recommended.

  - containment runbook. The only containment is accessor revocation, which needs a 2-of-3 generate-root quorum, so response time is set by custodian availability. Rehearse a compromise revocation, followed by replacement and secrets-host auto-unseal, with on-call routing and custodian response time recorded.

  - expiry monitoring. An outage longer than 768h expires the token and blocks auto-unseal until a quorum issues a new one. Verify the time-left and renewal-failure alerts against the 768h period, with routing, during the recovery rehearsal.

**grok-4.7-build** · Private raw ballot SHA-256 `ac6eb9eeb70db63515bdd37694f52579f95f97be2417f296c52dfaa13bab369d`.

- C4 · ACCEPT. Final head 0bc015ee is a docs-only delta over ratified 4f099ab: lifecycle and source-test tree unchanged. ADR 0050 and the readme correctly limit native denial to normalized OpenBao 2.7.3 CLI framing after Bash trailing-newline removal, not raw stderr or production containers. Fence, binding, fail-closed recovery, and nonexported bearer handling stay intact. This accepts protected delivery of that code head only; PGP, host, restore, alert, auto-unseal, cutover, and credential gates stay open and Infisical stays authoritative.

- D1 · ACCEPT. I judge the preserved variance exactly: update only on the configured transit encrypt/decrypt paths and own auth/token/renew-self; periodic orphan; period 768h; explicit_max_ttl=0. 768h is solely the tolerated gap without renewal, not a maximum lifetime. With no explicit max TTL, any unrevoked holder, including a compromised holder, can renew indefinitely. Monitoring or waiting for expiry cannot contain that renewal; containment requires accessor revocation. This availability tradeoff against ADR 0020 is unchanged and is not production qualification.

## Verification limits

The source test evidence was 2,038 passing main tests and 48 passing schema tests, without skips. The earlier chair independently ran 275 focused tests. The final chair reran 168 render tests successfully with zero skips and verified all four delta-path bytes, clean worktree/index and live PR head and base after the ballot. The native evidence used an isolated loopback OpenBao dev server. Parent-reported independent hardening resolved six findings before the starting board.

The post-verdict delta was empty at 2026-12-02T02:05:26.668241+00:00. Delta receipt SHA-256 `6ea8f778dcdba9cfbd939c24dcc63966c61f3f573261660368c61f83c743f5e0`; checked common citation packet SHA-256 `2fff11d409e4a584582b81718e40d9fd3e1d5df196636bf6b98cdc5ff3a321a1`; validation report SHA-256 `1106e5e46adc6d051aff185a2cff1aad2c3b7a0a9652207d7b6e21831bd38a88`.

Production custodian PGP verification, host and ownership rehearsal, initialization, backup and restore, auto-unseal, renewal/expiry monitoring, source/rate audit alerts, quorum incident response and recovery remain operational gates. This approval does not commission production, authorize production agent credentials, or transfer authority away from Infisical. Hosted CI and applicable platform admission remain separate.

## Board continuity

The original budget was three rounds. One round was consumed on the earlier exact head. The replacement run reserved one of the two remaining rounds to review this new head. Therefore two of three original rounds were consumed. The board used adopted v3 contract manifest `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`. Returned upstream model identities were checked for live probes, independent source reviews and ballots. Identities are noncryptographic. Prompt/response logs and SQLite state are private. All peers received the same full lifecycle and ADR plus scoped secondary excerpts; the source-qualified adapter copy changes only its input bound. The ledger preserved both candidate decisions, scope and conditions. No contract change is indicated.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 3e104311bd942ff2bc0faf50cf92aa64e6f57aba00cc469d2bfcde859ce15d03 (resolver-manifest-v1)
- binding_sha256: 7806f114ec77f2737cde6ae44e8795dca4144c7c162272c2df407fde9ed09a54 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T00:03:59Z
- baseline_observed_at: 2026-12-02T00:00:55Z
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The unedited standards work-start anchor is CLI issue 431 comment 7330098937, published on the shared account pyousefi. It establishes publication time without per-agent identity attestation. The earlier variance pointer in verjson-docs issue 52 remained traceable at https://github.com/verJSON/verjson-docs/issues/52#issuecomment-7332127909 .
