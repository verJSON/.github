# PR #456 — ADR 0054 findings delta: exact-head consensus

[PR #456](https://github.com/verJSON/verjson-cli/pull/456), issue [#414](https://github.com/verJSON/verjson-cli/issues/414). Run `arb-cli-adr0054-delta2` reviewed head `7d8dad2bfb8df7b48060bba552f89a68127540c4` and was concluded by an exact-head delta at `441ec8b1fb6129d672593988f45479903b0ee651`. Prior delta run `arb-cli-adr0054-delta` (head `36d3c2d`) found four of ten findings unmet. Its ballots are not carried.

## Decision

**APPROVED.** `board_consensus=true`, `run_state_verified=true`, and the state-bound validator reports the ledger valid. The decision rule is `verified_supermajority`: claude is the verified, required member, and codex, agy and cursor-agent are advisory, with identity unverified. Every one of the ten findings' recorded final acceptance criteria holds at `7d8dad2bfb8df7b48060bba552f89a68127540c4`. Balloted slate revision 2 is `8e8489f9fbdc981d79543855f110fa624e0c370b902407ec53b5417fc548a66a`. No dissent is retained.

The owner decided I-RECOVER-LOCK-HEALTH on 2026-12-09, choosing option (a), and ratified ADR 0054 on the same day ([record](https://github.com/verJSON/verjson-cli/pull/456#issuecomment-7553202521)). This record grants no live-host, DNS, deployment, release or credential action; each deploy step needs the owner's separate confirmation.

## Votes

| Member | Identity | Round 1 (rev 1) | Round 2 (rev 2) |
| --- | --- | --- | --- |
| claude | verified: claude-opus-5-5 (noncryptographic) | 10 ACCEPT | 10 ACCEPT; dismissed codex's round-1 dissent |
| codex | unverified (requested gpt-6-luna) | 9 ACCEPT, 1 REVISE (I-MGMT-IPV6) | 10 ACCEPT |
| agy | unverified (requested gemini-4-neon-xhigh) | 10 ACCEPT | 10 ACCEPT |
| cursor-agent | unverified (default model) | 10 ACCEPT | 10 ACCEPT |

- **codex's round-1 REVISE:** the packet did not cite the command help.
- **Chair disposition:** adopted as an evidence gap. Revision 2 cites `src/secrets/access/command.ts:47`, which already stated IPv4 /32 only.
- **Round 2:** the verified member dismissed the dissent, citing its raw-response digest.
- Every prompt stated that ACCEPT means the finding is fixed.
- **Budget:** two of the three reserved rounds were used, and none of the eight substantive calls failed.

## Exact-head delta

After approval, one documentation-only commit moved the head to `441ec8b1fb6129d672593988f45479903b0ee651`: ADR 0054's status became Accepted, and the NEXT fragment notes it.
- `change_impact.py assess` classified it `mechanical` with no touches, and an independent code reviewer adjudicated that class. Architecture approval was retained.
- All four members then accepted. Each one named the corrected head and endorsed `arb-cli-adr0054-delta2` with slate `8e8489f9fbdc981d79543855f110fa624e0c370b902407ec53b5417fc548a66a` in its own recorded words. `change_impact.py conclude` reports `original_decision_concluded=true`.

## Integration constraints

These are not code defects:
- **I-FORWARD-OVERLAY:** reachability of the bridge addresses and of unpublished ports 8080/8082 from a NetBird peer is evidenced only by the live canary under #414.
- **verjson-access ADR 0015 item 4** needs the same canary.

## Verification

- **Preparation:** allowed at `7d8dad2bfb8df7b48060bba552f89a68127540c4`. The changelog, diff-check, ADR index and access-test checks passed, and the citation packets were checked against git in both rounds.
- **Tests:** the full suite passed 2271/2271, plus 48/48.
- **Independent code review:** three passes covered `36d3c2d..441ec8b1fb6129d672593988f45479903b0ee651`, with findings fixed or adjudicated. They were grounded without a work-start anchor, so they make no methodological-independence claim.

## Communication-contract assessment

Verified adjudication counted only through a later verified ballot that named the dissent's raw digest, which kept unverified dissent visible. The one gap was on the chair's side: the evidence for an earlier dismissal was not carried forward. No schema change is indicated.

## Publication companion

```canonical-slate-json
{"actual_models_observed_noncryptographic":{"claude":"claude-opus-5-5"},"advisory_members":["codex","agy","cursor-agent"],"balloted_head":"7d8dad2bfb8df7b48060bba552f89a68127540c4","balloted_slate_sha256":"8e8489f9fbdc981d79543855f110fa624e0c370b902407ec53b5417fc548a66a","baseline_main":"ef3808e24ee626202bc5d9b908f8055dc0a0e033","board_consensus":true,"candidates":["I-ROLLBACK-PARTIAL-MET","I-DEAD-END-RECOVERY-MET","I-INIT-CONFINEMENT-MET","I-MGMT-IPV6-MET","I-COMPOSE-PROJECT-MET","I-TRAP-DISARM-MET","I-RECOVER-LOCK-HEALTH-MET","I-OPERATOR-ORDER-MET","I-FORWARD-OVERLAY-MET","I-HYGIENE-MET"],"decision_rule":"verified_supermajority","delivery_conditions_clear":true,"dissent_retained":[],"exact_head_delta":{"architecture_approval":"retained","change_class":"mechanical","endorsement_response_sha256":{"agy":"0bc0a1fd47e03cb164b36890089e38f622d3aa38f869f16b0fea68f9ecf75062","claude":"e62418f902e688dc3fe536b89302f57a4a929600d3e2703a0b9990f55a9f39a6","codex":"3a860f5959c5006738ef0e8ef26e27ee84c775483fd352eca000e5f60fb6ea03","cursor-agent":"ed54fc03a162bc4f8cd0d93996503e900e0ef834255f82d4edfd95b98194325c"},"members_endorsing":["agy","claude","codex","cursor-agent"],"original_decision_concluded":true,"touches":[]},"head":"441ec8b1fb6129d672593988f45479903b0ee651","human_ratification":"ADR 0054 ratified by the owner 2026-12-09 (PR #456 comment 7553202521)","identity_unverified":["codex","agy","cursor-agent"],"integration_constraints":[{"remediation_track":"Live canary on the accounts host under verjson-cli#414; if reachable, the forward rule lands first","scope":"I-FORWARD-OVERLAY NetBird overlay forward path","vulnerability":"Reachability of container bridge addresses and unpublished ports from a NetBird peer is unobserved"},{"remediation_track":"Same live canary; owner acceptance on verjson-access#6","scope":"verjson-access ADR 0015 residual-risk item 4","vulnerability":"Client-abort handling across targets, ingress and egress is unobserved"}],"issue":414,"live_host_clearance":false,"official_validator_status":"APPROVED","pr":"verJSON/verjson-cli#456","prior_delta_head":"36d3c2ddbe7e829a9c8de39b75d967f4a6635ab5","raw_round2_ballot_sha256":{"agy":"5e09a75686a37ffd119359584ea54a1fd132a7f35ee6c99d041b6af66a9c5628","claude":"94cdcd8b35a5557b9cc10366f7d7d5f6a75476efd7d33dc7c9d14bf72e733cc5","codex":"1fdf37c754895b6efb46e275f3b7d0a0cca9441e05e6c59f34c918cd773fa225","cursor-agent":"54f5609f4a75ea7a19b98d7dd3c2206adb79db44f3f7f5a3fa16a691ea75e6e6"},"release_deploy_credential_issuance_clearance":false,"repository":"verJSON/verjson-cli","required_members":["claude"],"round1_dissent":{"candidate":"I-MGMT-IPV6-MET","disposition":"adopted as evidence gap in revision 2; dismissed by verified member in round 2","member":"codex"},"rounds":{"reserved":3,"used":2},"run_id":"arb-cli-adr0054-delta2","run_state_verified":true,"slate_revision":2,"status":"APPROVED","votes_round2":{"agy":"ACCEPT x10","claude":"ACCEPT x10","codex":"ACCEPT x10","cursor-agent":"ACCEPT x10"}}
```

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: a6153f47a5205792e7ad77848f9b05b0dd8cb658
- manifest_sha256: b56dd00c66a96e911c4b0ab5ff8c85bb23e26e270ab83a35e40cee6331032d68 (resolver-manifest-v1)
- binding_sha256: e66a395011896e2ba3c9a5a4105280748708fee929344da0449560c253582cfe (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@64c743c045bdb54b7f201e8d697b3a5e499e96c5:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@64c743c045bdb54b7f201e8d697b3a5e499e96c5:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@64c743c045bdb54b7f201e8d697b3a5e499e96c5:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@a087edcde237ad16e65938a103ceb96f9c1799e6:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@64c743c045bdb54b7f201e8d697b3a5e499e96c5:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@64c743c045bdb54b7f201e8d697b3a5e499e96c5:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@a6153f47a5205792e7ad77848f9b05b0dd8cb658:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none
