# ARB chair record — arb-docs90-r2: verjson-docs #90 mesh paths corrections (verjson-docs#90)

- **Run ID:** `arb-docs90-r2`.
- **Date:** 2026-12-12 (UTC)
- **Subject head:** verjson-docs#90 at `f0dd5fada75a15b4c5e78dce0d1bf462dceca4d7` (base main `04d4f91120e5cb3eaa7b0493667e961023631f68`); discovery ran at `52224e04bb119639feaf2032beae1c0be4cef346`.
- **Verdict: APPROVED. verjson-docs#90 may merge at exact head `f0dd5fada75a15b4c5e78dce0d1bf462dceca4d7`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `6a04015b71bc52651c26068538c5e7ac21ee1e8d19a346728497026e447a30b4` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#90":"f0dd5fada75a15b4c5e78dce0d1bf462dceca4d7"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"6a04015b71bc52651c26068538c5e7ac21ee1e8d19a346728497026e447a30b4","run_id":"arb-docs90-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-docs90-r2`
- **Citation slate digest (SHA-256 of the fence body):** `8de93c940f6267bf3e5d740bf9ce58177a37f50836644b4f642bb9ccef8f5111`
- **Ledger slate digest:** `6a04015b71bc52651c26068538c5e7ac21ee1e8d19a346728497026e447a30b4`

## Charter and process

- **Question:** may verJSON/verjson-docs#90 merge at its exact head under verJSON/.github ADR 0271? #90 corrects the accepted ADR 0034 and its guide "Connect to the mesh from Windows and WSL" (#88) to the facts of 2026-12-12:
  - two SSH paths to verjson-dev-1: `fleet-admins` through the dashboard policy "Admin SSH to fleet-development", which verjson-vpn-policy#27 brings under code, and `dev-1-operators`, empty, for dev-1-only non-admins;
  - how group membership moves on a device change;
  - verjson-dev-1 is mesh-only, as reported on verjson-docs#87.

  The facts go in a dated Amendments section that changes none of the ADR's decisions.
- **Decision owner:** Pouya (pyousefi). Under the owner's standing direction (portal, 2026-12-11), an independent ARB review stands in for the owner's approval.
- **Chair's live checks** (read-only GET):
  - at 19:44Z: groups, policies, peers and issues;
  - at 19:56Z: users (both of the owner's NetBird users have no auto-assigned groups) and the Windows peer's owner and groups.

  The chair has no Hetzner access. The firewall's 0 inbound rules are the team lead's record on #87, and the documents say so.
- **Discovery** at `52224e0`: all three members returned CHANGES.
  - claude-opus-5-5: D1 and P1-P6.
  - claude-sonnet-5-5: F1-F5.
  - deepseek-v4-pro: ARB-90-01 and ARB-90-02.
- **Discovery dispositions:** all adopted at `77a89b3`:
  - the device-bound wording replaced by the two NetBird grant mechanisms;
  - the firewall fact attributed and cited;
  - later facts moved into a dated Amendments section, with decision 6 kept and given a marked amendment;
  - `devbox.sh` remediation;
  - a duplicate paragraph removed;
  - "#643 reports" wording.
- **arb-docs90-r1** (slate `d1b5ca85bff1668b4f1c7db31cb1060092dd04f62635477d135f3e6a60cba1b5`, round 1 at `77a89b3`): CHANGES_REQUESTED.
  - claude-opus REVISE M-1, C-1 and R-1: guide step 1 prescribed peer-level `fleet-admins` grants against decision 2, and the auto-groups fact was uncited and missing from `live-facts.txt`.
  - claude-sonnet REVISE C-1.
  - deepseek-v4-pro ACCEPT on every candidate.
  - The dissent was recorded as adopted in r1's state. The corrections are at `f0dd5fa`.
- **This run, arb-docs90-r2:** a scoped delta run chained to r1, because the corrected head changes the charter's source pins. The options and the standing authority are in `chain.json`. The budget was extended by one round and recorded in the accounting log. Unanimous ACCEPT.
- **Chair checks at `f0dd5fa`** (trusted runner): `npm test` exits 0, and the NEXT base-to-head check passes. GitHub CI succeeded at the head.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-12T19:44:42.532911+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-12T19:44:46.613408+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-12T19:44:39.268449+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#90 MAY merge at exact head f0dd5fada75a15b4c5e78dce0d1bf462dceca4d7. Every discovery finding (claude-opus D1, P1-P6; claude-sonnet F1-F5; deepseek-v4-pro ARB-90-01, ARB-90-02), recorded at 52224e0, and every round-1 correction (claude-opus on M-1, C-1 and R-1; claude-sonnet on C-1, recorded at 77a89b3) is resolved as C-1 and R-1..R-4 state. The change 52224e0..f0dd5fa introduces no new defect. npm test exits 0 and GitHub CI succeeded at the head
- **C-1:** Facts match the live read-only NetBird state. Verified by all three members against live-facts.txt (2026-12-12T19:44Z): fleet-admins holds only verjson-windows-workstation and no WSL peer is enrolled; 'Admin SSH to fleet-development' (dc7ejgg7gikc73e60oi0) is tcp 22 from fleet-admins to fleet-development, which holds verjson-dev-1 among 6 hosts; dev-1-operators has 0 peers; policy dceq63o7gikc739kfv7g grants tcp 22 from dev-1-operators to verjson-dev-1-server (only verjson-dev-1); verjson-vpn-policy#27 and verjson-cli-cloud#643 exist and are open; no public fallback alias or 'pending #25' text remains. From the chair's read-only GET /api/users and /api/peers (19:56Z), now added to live-facts.txt for members to check: both of the owner's NetBird users have no auto-assigned groups, and the Windows peer, owned by the owner's SSO user, is in fleet-admins, so that membership is held on the peer
- **R-1:** Membership wording (claude-opus D1, claude-sonnet F1; round-1 corrections from claude-opus adopted): 'membership belongs to the device' is replaced by the two NetBird mechanisms, in ADR 0034's Amendments and guide section 3. A group on the user's auto-assigned groups follows the person to every peer (decision 3 unchanged). A group on a peer stays with that device and is moved and recorded on a device change. Deleting a peer does not revoke a user-level grant. Guide section 3 says only that the owner's fleet-admins membership is held on a peer today, not that admin groups are granted that way. Guide section 5 step 1 follows decision 2 (grants on the user's auto-assigned groups where possible, recorded on #87) and prescribes no peer-only rule. The ADR amendment cites the read-only users and peers read. Section 5 links section 3 instead of repeating it (claude-opus P6)
- **R-2:** Unverified firewall fact (claude-opus P1, claude-sonnet F2, deepseek ARB-90-01, adopted): the 0 inbound rules on verjson-dev-1-fw is stated as recorded by the team lead on verjson-docs#87 with links to both comments (7658234421, 7658357567), and the ADR says the board had no provider access and did not verify it; the owner's mesh SSH verification before removal is cited (7657603310); devbox.sh behaviour is attributed to verjson-cli-cloud#643 'reports' (deepseek ARB-90-02)
- **R-3:** Accepted record kept intact (claude-sonnet F3/F4, claude-opus P2/P3/P5, adopted): ADR 0034's Context bullets are restored to on-the-date wording that points to Amendments; later facts live only in a new dated 'Amendments / 2026-12-12, verjson-docs#90' section, announced in Status, which says it changes none of decisions 1 to 6; decision 6 keeps its original text ('a dedicated access group per purpose ... dev-1-operators') with a marked 'Amended 2026-12-12' note naming both paths as one group per purpose and citing the owner's decision on #87; no state line sits in the Decision section; the Alternatives line says administration is its own purpose served by fleet-admins; 'removed' is now 'deleted' and lines are wrapped
- **R-4:** Mesh-only remediation (claude-opus P4, claude-sonnet F5, adopted): the guide says not to run devbox.sh create against verjson-dev-1 until verjson-cli-cloud#643 lands, and that if inbound rules reappear on verjson-dev-1-fw an administrator removes them and records it on verjson-docs#87; nothing in the text widens access, invites admins to join dev-1-operators or suggests re-opening public SSH

## Ballots

- arb-docs90-r1 (at 77a89b3): CHANGES_REQUESTED; claude-opus REVISE M-1, C-1, R-1; claude-sonnet REVISE C-1; deepseek ACCEPT ×6. Dissent adopted at f0dd5fa.
- arb-docs90-r2: claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6. Recorded response SHA-256: claude-opus `4c1d696b5f05be5582988042c468eb56c92da8ae3b1074a19c28a4f0a723df50`, claude-sonnet `60794fef0a5c2a48c031cdfacf167ff981653493853e95039c12cb7cc7cbf889`, deepseek `bc6a3059fa1a4e69bcb3a19ea7e9b25ae86c25df9fd1e29d35ea325edce6f25f`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 1,174,272 input and 82,839 output; 731 s of accounted call time; 18 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/anywhere/docs90/r2/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
