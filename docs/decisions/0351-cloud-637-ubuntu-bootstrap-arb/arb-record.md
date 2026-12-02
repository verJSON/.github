# Ubuntu host bootstrap on verjson-cli-cloud PR 637

Run `arb-cloud-637-1000915-20261202-r1` reviewed source head `100091508d82d29d2273361eae0256251df91df5` against main `46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5`. PR 637 closes cloud issue 636, which blocks verJSON/verjson-observability#311.

## Decision

The validated version 3 ledger returned `APPROVED` on the CLOUD-637 candidate with three ACCEPT votes, board consensus and verified round state. The validator reports `delivery_conditions_clear=false`. Repository delivery and operation of the host remain subject to the existing controls.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"b5c888c66b3ee0a613e7d3181904ac4fe2c20591e721c36c383c3b0954dd6e8e","base":"46fe3aba4f54d4f8ec6d1dad392bc210a5ef2be5","board_consensus":true,"candidate_id":"CLOUD-637","decisions":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"},"delta_sha256":"de47d872c643c5f8ba2d0456d4828b56844b02ba2c0171e44c1b53b06c1bcabe","head":"100091508d82d29d2273361eae0256251df91df5","ledger_sha256":"131503672b032b00f7496b7688ef53795296a62d9b4915b0d627d0d36d654c07","pull_request":637,"repository":"VerJSON/verjson-cli-cloud","revision":1,"run_id":"arb-cloud-637-1000915-20261202-r1","run_state_verified":true,"validator_status":"APPROVED"}
```

The SHA-256 of the single canonical content line, excluding its delimiters and newline, is `22d415bcb8bd757e932f1e82d47d6bd3cafdfbd9d615cd5f3a8c691997d1d779`. The balloted ledger slate digest is `b5c888c66b3ee0a613e7d3181904ac4fe2c20591e721c36c383c3b0954dd6e8e`. The immutable source packet passed citation verification at `8e0b4fb283b4dadd41a00b40d2951a991df0bd369f84608c0f7259dc92d97943`.

## Implementation and evidence

All three privileged scripts now accept the exact Ubuntu release identities `24.04` or `26.04`. The existing CLI still requires a confirmed target, verifies its enrollment key before contacting the host, connects with strict host key checking, uses the configured distribution apt sources, and checks sudo and root recovery through fresh connections. NetBird and firewall configuration remain operator responsibilities. The board's review covers the additional release identity and the inherited controls that bound it. [Shared guard and apt flow](https://github.com/verJSON/verjson-cli-cloud/blob/100091508d82d29d2273361eae0256251df91df5/src/host/bootstrap.ts#L63) · [SSH transport](https://github.com/verJSON/verjson-cli-cloud/blob/100091508d82d29d2273361eae0256251df91df5/src/host/bootstrap.ts#L184) · [Recovery checks](https://github.com/verJSON/verjson-cli-cloud/blob/100091508d82d29d2273361eae0256251df91df5/src/host/bootstrap.ts#L249)

The chair independently ran all 28 focused host bootstrap tests and compared the actual baseline and candidate shell guards against supported and unsupported release IDs. Ubuntu 26.04 changed from rejection to acceptance. Ubuntu 24.04 stayed accepted, and wrong distributions and literal point-release VERSION_ID values remained rejected. [Guard regression](https://github.com/verJSON/verjson-cli-cloud/blob/100091508d82d29d2273361eae0256251df91df5/tests/host-bootstrap.test.ts#L35)

The PR author reported a historical successful Ubuntu 26.04.1 bootstrap, fresh ops sudo and Docker/Compose checks, fresh root-key login and active NetBird. The available private proxy-installation and Pulumi deployment receipts do not attest that host transaction. During challenge the chair also replayed unset ID, unset VERSION_ID, mixed-case ID and literal patch-release inputs with the original set -eu behavior. Both revisions refused every case. Additional permanent fixtures are a nonblocking follow-up. No board member reran a live bootstrap. Remote package availability, current host access and networking state were not independently qualified. The technical vote grants no host-operation permission and does not qualify the entire observability deployment.

## Independent ballots

**gpt-6.2-astra** — ACCEPT. At 100091508d82d29d2273361eae0256251df91df5, all three privileged scripts accept only ubuntu:24.04 and ubuntu:26.04. Six fixtures exercise each generated guard. The amendment leaves SSH trust, privilege checks, recovery order and hardening unchanged. This approves the source only; it neither satisfies protected PR gates nor verifies or authorizes a live host run.

- Package availability depends on the host's configured signed Ubuntu repositories and apt policy. Owner: Host operator. Follow-up: Confirm trusted candidates for sudo, docker.io and docker-compose-v2 under the target's package policy. (Host qualification; pending).

- The non-root administrator path requires noninteractive sudo preserving SSH_CONNECTION; ops requires root-equivalent NOPASSWD sudo. Historical testimony is not a verified host transaction. Owner: Host operator. Follow-up: Require host-specific evidence for the applicable sudo flows before declaring compatibility. (Host qualification; pending).

- A later failure can leave installed packages, privileged keys or SSH settings in place; phase-local rollback is not transaction-wide. Owner: Host operator. Follow-up: Plan independent recovery access and reconciliation of completed phases before any separately authorized bootstrap. (Operational readiness; pending).

- NetBird and firewall policy are operator-managed and were not verified by this review. Owner: Host network operator. Follow-up: Assess reachability and exposure under the separate network change process. (Host qualification; pending).

**grok-4.7-build** — ACCEPT. Exact-head allowlist accepts only ubuntu:24.04 and ubuntu:26.04 in every privileged header. Committed fixtures run all three guards on supported and rejected pairs. Trust, signed apt invocation, identity and proof order, root recovery, and operator-managed network controls are unchanged. Source approval only; not live-host qualification or permission to execute bootstrap.

- 26.04 install still depends on the host signed repository and policy. Existing sudo -n preserve-env and NOPASSWD behavior has no separate verified receipt. Owner: host operator. Follow-up: Qualify apt and noninteractive sudo on the target 26.04 host before any live bootstrap. (host_qualification; pending).

- A later phase can leave earlier package, account, or SSH changes; rollback limits predate this guard. NetBird and firewall stay operator-managed. Owner: VerJSON/verjson-cli-cloud maintainers. Follow-up: Retain recovery access. This ballot does not authorize a host run. (operations; pending).

- Committed fixtures omit unset ID or VERSION_ID, mixed case, and patch ids such as 26.04.1. Those inputs are refused, but unbound set -eu may exit before the explicit error. Owner: VerJSON/verjson-cli-cloud maintainers. Follow-up: Optional permanent fixtures; not a blocker for this allowlist. (test_follow_up; pending).

**claude-opus-5-5** — ACCEPT. Exact-head diff only replaces the 24.04 test with an exact-literal case allowing ubuntu:24.04|ubuntu:26.04. The unsupported branch still exits before apt or privileged changes. Trust, the signed apt flow, proof ordering, root recovery and hardening are unchanged. Tests run the guard from all three scripts. Unset, mixed-case and patch-release inputs remain refused under set -eu. Host qualification is a separate question.

- Add permanent fixtures for mixed-case ID, literal patch-release VERSION_ID such as 26.04.1, and unset ID/VERSION_ID. Under set -eu these may stop before the explicit error. Owner: VerJSON/verjson-cli-cloud maintainers. Follow-up: Add nonblocking regression cases asserting refusal, by nonzero status, for each input (follow-up PR; pending).

- On Ubuntu 26.04, sudo, docker.io and docker-compose-v2 from the configured signed repository and host policy are unverified. So are noninteractive sudo --preserve-env=SSH_CONNECTION and NOPASSWD behavior. Current evidence is author testimony only. Partial phase effects can persist on later failure. Owner: Operator / host qualification owner. Follow-up: Run independent host qualification under separate host-operation authority and record a transaction receipt (operational qualification; pending).

- NetBird and firewall policy remain operator-managed and were not verified by this board. This ballot does not authorize any live command, host run or protected PR gate. Owner: Operator / verJSON repository owner. Follow-up: Confirm network controls and complete the protected merge gates through their own authorities (deployment; pending).

## Post-verdict delta and provenance

The live PR head and base matched the ballot pins after validation, and the matching worktree was clean. The fence binds the empty source-delta record. A change to either pin requires renewed evaluation.

Each counted reviewer returned verified response-model metadata during fresh provider discovery, independent review, and the digest-bound ballot. Those identities are noncryptographic. The adopted v3 communication contract `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75` bound the original response bytes to one circulated slate in private SQLite state. The communication assessment found each ballot expressed its operational or nonblocking follow-up using the supported concerns field. The chair preserved source findings and delivery conditions separately; a model vote does not establish independent live-host evidence.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 9257a36e0bf0559986ccb663696fedc32f19bbe7ccc4d05ba76142608e6dbd7b (resolver-manifest-v1)
- binding_sha256: f22db4de677210357781973ef5b2f07ee13bc5d0e4d351e33b1d7d1691a78293 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-01T17:46:28Z
- baseline_observed_at: 2026-12-01T17:44:16Z
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The shared-account [work-start comment](https://github.com/verJSON/verjson-observability/issues/311#issuecomment-7319827886) was unedited and predates both reviewed commits. Cloud issue 636 names that anchor. It attests publication time, without separate human identity attestation.
