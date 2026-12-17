# ARB chair record — arb-vpn36-r1: fleet-admins SSH to every fleet host as code (verjson-vpn-policy#36)

- **Run ID:** `arb-vpn36-r1` (discovery and both ballot rounds in one run; the round engine was initialised on the final slate after discovery).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-vpn-policy#36 at `aa28ef27dc196882267a626e6ba875d96397548b` (base main `f30f08bfbd716be3a0ffbf01432e402aedf11fd5`). Discovery ran at `ee33893d39aea38ea90546cb56985ee4d9db3ceb`.
- **Verdict: APPROVED.** verjson-vpn-policy#36 may merge at exact head `aa28ef27dc196882267a626e6ba875d96397548b`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `db14869b5a38ecbdfeb136eb40f51834010b04b921091402621c5aa98222bdd7` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-vpn-policy#36":"aa28ef27dc196882267a626e6ba875d96397548b"},"items":["M-1","C-1","C-2","C-3","C-4","R-1"],"ledger_slate_sha256":"db14869b5a38ecbdfeb136eb40f51834010b04b921091402621c5aa98222bdd7","run_id":"arb-vpn36-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-vpn36-r1`
- **Citation slate digest (SHA-256 of the fence body):** `ae69ce90dab988472e170b9c9525b4238f6699d4b9a8325b7118645befe97e19`
- **Ledger slate digest:** `db14869b5a38ecbdfeb136eb40f51834010b04b921091402621c5aa98222bdd7`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-vpn-policy#36 merge at its exact head?
  - **#36** changes no code. It declares the live destination groups `fleet-production` (4 hosts), `fleet-development` (6) and `fleet-infrastructure` (8) with exactly their live peers, and adds five managed rules from `fleet-admins` to tcp 22, one direction, without expiry: three group-addressed rules reproducing the console policies "Admin SSH to fleet-*", which it retires by pinned ID, and two peer-addressed rules for the two omnichan hosts that no fleet group held. It closes #27 and carries verjson-cli#488 (verjson-cli ADR 0057, closing public SSH on every server peer).
  - The expiry and omnichan options, the posture-check decision and the ADR 0001 decision 6 record are in the PR body and a PR comment, settled under the owner's standing authority and marked as not the owner's words. A dated review owned in the repository is #37.
- **Decision owner:** Pouya (pyousefi). The owner asked for mesh-only SSH on all verJSON NetBird peers on 2026-12-17; the standing authority (portal, 2026-12-11) and the blanket go on approval blockers (portal, 2026-12-14) cover the review.
- **Before discovery:** one independent claude-opus-5-5 code-reviewer pass found no defects; its notes were applied.
- **Discovery** (head `ee33893`):
  - **claude-opus-5-5:** MERGE, proposals P1-P4.
  - **claude-sonnet-5-5:** CHANGES. F1 (the decision 6 confirmation and evidence were not on the PR; user auto-groups unchecked) and F2 (the no-expiry reason, the precedent and the alternatives were not recorded); F3-F8 proposals.
  - **deepseek-v4-pro:** MERGE, proposals P1-P2.
- **Chair dispositions** (fix delta `aa28ef2`; PR body, PR comment, issue #37): user, service-user and DNS-zone references read (none reference a fleet group); the decision 6 record posted with the owner's standing go quoted verbatim; both expiry options recorded with the reason and a dated review on #37 cited in every rule purpose; the post-apply mesh SSH check per fleet group and omnichan host made a gate before any public SSH closes; the omnichan, posture-check and offline-peer items recorded; the NEXT fragment rewritten.
- **Round 1** (revision 1): claude-sonnet accepted all 6 candidates; claude-opus asked to revise R-1 (only the post-apply check is a gate), deepseek asked to revise M-1 (name the citation and receipt as the acceptance does). The chair adopted both corrections verbatim in revision 2.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed, with nothing blocking from `prepare_review.py`: typecheck, lint and format:check; `npm test` 280 pass; the live plan against a read-only export (exactly five ready adds and three ready retirements, each add `fleet-admins` to tcp 22 one way without expiry, the pinned retirement IDs); the NEXT base-to-head check.
- **Not verified:** the live apply, which is a separate ADR 0003 step, and any host's public SSH change (verjson-cli#488).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 7b662381528c1294150d829b8110e740a3c8f86203f9ca9f74b25495e8906341 (resolver-manifest-v1)
- binding_sha256: 40616a7c4c28b97ec89487505ade3450a1f557a48a3c6c8dfeb836164897e0a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@536041020783c1967bb196788f2113c006e7764e:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T16:43:48.143058+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T16:43:52.226568+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T16:43:55.479251+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-vpn-policy#36 MAY merge at exact head aa28ef27dc196882267a626e6ba875d96397548b, after its exact-head CI succeeds and with the arb-consensus citation and the independent-review receipt at that head; apply stays a separate ADR 0003 step recorded on #22
- **C-1:** The grant equals the live console grants plus the two omnichan hosts and is no wider: the three fleet groups are declared with exactly their live peers (4, 6, 8), every group peer is a declared tcp 22 resource, each rule is fleet-admins to tcp 22 one way with no posture check, and prod-omnichan and nonprod-omnichan are peer-addressed to their live addresses; the live plan is five ready adds and three ready retirements with no group entry or drift
- **C-2:** Retirement is safe: the three console policies are retired by their pinned live IDs with replaced_by their managed rules; ADR 0003 invariants 6 and 7 add and verify the replacements before removing them, so no policy object is missing and a failed add leaves the console policy; the test pins each ID and replacement
- **C-3:** No expiry, with both options and the reason recorded in the PR body (an expiry would remove the only administrative path to 20 hosts at the next apply after a missed renewal once public SSH is closed; a missed review leaves access unchanged) and a dated review owned in this repository, #37, by 2027-03-31 and on fleet-admins membership or fleet host changes; dev-1-operators keeps its expiry as a narrower per-person grant
- **C-4:** ADR 0001 decision 6 is recorded on the PR: routes, networks, nameserver groups and posture checks 0; no user or service-user auto-group and no DNS zone other than one distributed to fleet-admins references a fleet group; setup keys referencing them all revoked or expired; the owner's standing go of 2026-12-14 is quoted verbatim and marked as not his words about these groups, and the apply still stops for his confirmation of the affected peers and ports (invariant 11), recorded on #22
- **R-1:** Discovery dispositions are complete and correct (dispositions.md): sonnet F1 and F2 (blocking) are resolved by the decision 6 record and the expiry options with #37; sonnet F3 and F4 are recorded in the PR body and on verjson-cli#488: a gate that, after apply and before any host's public SSH closes, the owner opens mesh SSH to one host per fleet group and both omnichan hosts; a second fleet-admins device recommended; break-glass per host listed on #488; sonnet F5-F8, opus P1-P4 and deepseek P1-P2 are applied or answered as listed

## Ballots

- **Round 1** (revision 1, slate `5cb6e1e54eb8b6819ab836e36d7841ad5a581d150652ced465bc5795ad739f71`, head `aa28ef2`):
  - claude-sonnet: ACCEPT x6.
  - claude-opus: ACCEPT x5, REVISE on R-1. deepseek: ACCEPT x5, REVISE on M-1. Both corrections were adopted verbatim in revision 2.
  - Recorded response SHA-256: claude-opus `295dc0aef95afcee354e0240a22be134b98eeabede41d2db4226d3b09d18e570`, claude-sonnet `3a8fdce3881920b83e392585e473bd4b7419bc980c7eeec8e948addd5d3e2400`, deepseek `9e3da95d2dca247f0ff42d683f398482692226207ed0a10134f3459be186887d`.
- **Round 2** (revision 2, slate `db14869b5a38ecbdfeb136eb40f51834010b04b921091402621c5aa98222bdd7`, head `aa28ef2`): claude-opus ACCEPT x6, claude-sonnet ACCEPT x6, deepseek ACCEPT x6.
  - Recorded response SHA-256: claude-opus `af9ede6c63a7d137c0b27e7a51c9301b1f507d97703f62df6f7beb6193dd3ba0`, claude-sonnet `e1e7eb70fe65da9725d0bdb24696de424b52a62b962f4a4dbd3051dfc0276649`, deepseek `1e91c514f24ab10fb1ad95f8f7d3293c564a1359013cbfa0236379eeb18a8ff6`.

## Process accounting

The decision's log covers every run:
- 9 substantive calls by counted members, 0 of them failed, 0 retried;
- 4,716,726 input and 95,591 output tokens, as reported by the providers;
- 785 s of accounted call time;
- 16 actionable findings;
- 2 rounds reserved across 1 runs against a budget of 2.

The independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot; deepseek-v4-pro read the same material inline with an explicit output budget and reported on its first call in each round.
- Discovery's two blocking findings were about the record, not the policy: what was checked for decision 6 and why the rules carry no expiry. Recording both options with the reason, and a dated review in the same repository, closed them without changing the grant.
- Round 1 dissent was about the slate's own wording; adopting each member's correction verbatim closed it in one round.
- Running discovery before initialising the round engine kept the whole board in one run.

## Files (`/home/aiciv/arb-runs/mesh-ssh/arb-vpn/`, private)

- Providers: `~/arb-runs/lk-admin-exception/arb2/providers-*.json` (same-day probe, 2026-12-17T16:43Z)
- Run inputs and accounting: `grounding.md`, `resolve.json`, `accounting.jsonl`, `accounting-summary.json`, `live.json`, `live-plan-entries.json`, `dispositions.md`, `ctx/`
- Discovery and reviewer passes: `review-r1-*`, `snapshot/_arb_context/code-review-passes.md`, `review-r1-*.report.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`, `packet-check*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN*.sqlite`, `citation-digest.txt`
- This record.
