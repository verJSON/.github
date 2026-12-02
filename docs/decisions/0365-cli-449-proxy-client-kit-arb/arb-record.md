# PR449 — team-coding proxy client kit

Run `arb-verjson-cli-449-d99ce4bb-20261202` reviewed [PR449](https://github.com/verJSON/verjson-cli/pull/449) at `d99ce4bb1e4f8b3cda81083bdbfe4e1002c466ad` versus `b270b7a6965e3259095fbbc882f315366365fbd1` for [issue448](https://github.com/verJSON/verjson-cli/issues/448). Actual GPT6.2Astra, Claude Opus5.5 and Gemini4Neon unanimously ACCEPT C1. Adopted v3 submit and validator --state exited0 with APPROVED, board_consensus=true and run_state_verified=true. User standing delegation supplies scoped ratification; protected delivery and activation receipts remain separate. delivery_conditions_clear=false / RUN_VERIFICATION preserves two member concerns below.

```canonical-slate-json
{"balloted_slate_sha256":"c78e4d9a6bbda4c472bb0d7fd08a77337360b7caf40c3a328dcd80f547813425","base":"b270b7a6965e3259095fbbc882f315366365fbd1","delta_sha256":"be8057f94abf4cd279bcb522a1a256bf0e1a282ecd3045484763688e6925ce30","head":"d99ce4bb1e4f8b3cda81083bdbfe4e1002c466ad","ledger_sha256":"9db0252b2e5ecfbfdda1092134cc45cab4d7c888dc83d4057a47268f17de21ed","packet_sha256":"a10c7ed284ca28aa0c440a4a3ecda64926a9634a87edafe6309578ffeba66972","pr":"VerJSON/verjson-cli#449","run_id":"arb-verjson-cli-449-d99ce4bb-20261202","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gemini-4-neon":"ACCEPT","gpt-6.2-astra":"ACCEPT"}}
```

The source validates installer root/ancestors/destinations, ordered descriptor locks, no-overwrite publication and inode-checked created-file rollback; credential reads enforce final-component no-follow and descriptor ownership/mode/regular-file checks. The runbook archive/extraction/install chain fails closed and distinguishes Ctrl-C rollback from rerun-to-complete after other termination. Existing local account, tools/PATH, native clients and local forward are trusted. This is versioned owner-local distribution, not new account enrollment, credential issuance or network expansion.

Source-bound execution evidence is attributed:21 offline Python cases;2039 repository+48 schema tests/package smoke; lint/typecheck and source/changelog checks; two isolated immutable installs and byte matching; actual stock-client streaming default/explicit-model loopback fixtures. No new tests or live new-kit installation were performed by this board. December1 live streaming/MCP/complete-visible-history rebind evidence belongs to prior deployed launchers; it does not qualify this kit for real upstream outage, opaque/compacted history, arbitrary editing tools or one-request-per-turn semantics. Source runbook retains actual Claude multiple-request behavior despite zero retry controls.

The original cap3 consumed one round on each of7c09503,c4c89cc,d99ce4bb. Prior two three-member REVISE decisions and corrections remain preserved. No votes carried, no new round initialized or membership changed. Four failed OpenAI calls remain; one authorized same-prompt recovery after cooldown changed only output budget10000→4096, then current raw ballots all completed with actual identity/full finish and official records. Cause of old failures remains unproven. No source rejection was converted into provider acceptance or debt.

## Member conditions (verbatim)

Condition 1 — environmental_constraint; stage delivery; status pending; owner verJSON/verjson-cli maintainers.

Description: Qualification of the new kit is offline and loopback only, using exact-source tests and stock-client fixtures. No live kit install or production qualification has been done. Real upstream outages, opaque or compacted history, arbitrary editing tools and one-request-per-turn behavior for Claude are outside qualification. The trusted local account, PATH, native client versions, Linux, Python 3.9+ and the local forward are assumed.

Follow-up (verbatim): Keep these limits stated in the runbook and the ADR. Separately authorize and record any live install or rollout through normal delivery gates.

Condition 2 — adoption_risk; stage future_change; status pending; owner verJSON/verjson-cli maintainers.

Description: Optional improvement: the publish step opens the staging file and creates the link by path name rather than relative to the validated directory descriptor. This is safe under the enforced ancestor ownership and sticky-bit rules, but descriptor-relative publication and rollback of empty directories the installer created would narrow residual assumptions further.

Follow-up (verbatim): Consider descriptor-relative staging and linking (dir_fd) and reporting created directories in a future change. This does not block this decision.

## Authority and remaining work

User already authorized local codex-proxy/claude-proxy defaults, wrapper/profile sharing and scoped live-host changes with rollback, verification and receipts. Root separately stages and verifies rollback/activation after reviewed merge. No new owner hold is created and no installation is claimed complete. Account enrollment, team-key issuance and network broadening remain prohibited. Keep source qualification limits visible; normal exact-head CI/review/archive and actual activation/rollback receipts remain. The optional future_change proposal explicitly does not block this decision and creates no required new issue.

The initial implementation was unanchored; correction/final-review anchor7336936591 verifies only that phase's timing under shared pyousefi, not individual agent identity or initial-work independence. Owner-adopted v3 communication contract is unchanged; no schema revision indicated. Raw transcripts remain private. Canonical-fence, balloted-slate, ledger and whole-file digests are distinct. Root handles canonical publication, delivery and authorized activation.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 0e27d6560eb3d70897c59e33d40b855bcc31af381a123238bd077b7de9753dd5 (resolver-manifest-v1)
- binding_sha256: a7f2f3644035c345b5ff09283bad7174db2c2410d1513670922db234c6209c4f (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T06:22:12Z
- baseline_observed_at: 2026-12-02T06:22:08Z
- note: Correction and final review only, shared account pyousefi; original implementation unanchored.
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@58b4c4eb56812fb4b1f5f98cf8d56ab5910f2ce8:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
