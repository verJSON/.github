# ARB chair record — arb-cli489-r1: mesh-only SSH for the fleet (ADR 0057) (verjson-cli#489)

- **Run ID:** `arb-cli489-r1` (discovery and both ballot rounds in one run; the round engine was initialised on the final slate after discovery).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-cli#489 at `e34b089a3ae20f7f4905b64408f6a7836329394d` (base main `75bf47542ce709ffc73f81d957beac6d55d906e8`). Discovery ran at `815291e4db00d70f266aff276b2de607f18b62cc`.
- **Verdict: APPROVED.** verjson-cli#489 may merge at exact head `e34b089a3ae20f7f4905b64408f6a7836329394d`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `4124bd8f06824293901a3bc4a619936c917e285ebd017499ad863774c0be0358` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-cli#489":"e34b089a3ae20f7f4905b64408f6a7836329394d"},"items":["M-1","C-1","C-2","C-3","C-4","R-1"],"ledger_slate_sha256":"4124bd8f06824293901a3bc4a619936c917e285ebd017499ad863774c0be0358","run_id":"arb-cli489-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-cli489-r1`
- **Citation slate digest (SHA-256 of the fence body):** `16a2a73a3d89693517b8f292de405510d89854228806b352c3be2bab08f626f7`
- **Ledger slate digest:** `4124bd8f06824293901a3bc4a619936c917e285ebd017499ad863774c0be0358`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-cli#489 merge at its exact head?
  - **#489** (sensitive class: host access) adds ADR 0057 (close public tcp 22 on every NetBird server peer; the owner's rule that no host closes before every automated SSH path to it has moved to the mesh and been proven; alternatives considered; lockout-safe rollout; break-glass), the runbook `docs/operations/mesh-only-ssh.md`, the tested script `scripts/mesh-only-ssh/ssh-guard.sh`, and the accounts host bundle option `sshIngress` with `prepare-host.sh` guards and a dead-man timer, an ADR 0054 amendment and a NEXT fragment. It changes no host; each host's rollout is a step on verjson-cli#488.
- **Decision owner:** Pouya (pyousefi). The owner asked for mesh-only SSH on all verJSON NetBird peers on 2026-12-17 and named CI deploys as the concern; the standing authority (portal, 2026-12-11) covers the review.
- **Before push:** two independent claude-opus-5-5 code-reviewer passes; pass 1 found R1-R12 and pass 2 found N1 with notes N2-N4, all fixed.
- **Discovery** (head `815291e`), all three CHANGES:
  - **claude-opus-5-5:** F1, the table closed tcp 22 on private interfaces too, beyond the owner's public scope; F2-F8 proposals.
  - **claude-sonnet-5-5:** F1, the default `prepare-host.sh` had gained a blank line; F2, README wording; F3, alternatives and reasons missing; F4, the fleet-wide coordination-server risk; P1-P9.
  - **deepseek-v4-pro:** ARB-001, an accept in this base chain would bypass later input chains; ARB-002, no real-nft test.
- **Chair dispositions** (fix delta `e34b089`): the drop scoped to public destination addresses; byte identity restored and compared with the base's rendering in all three ingress modes; the README reworded; alternatives, the CI option order's reasons and the coordination-server risk recorded; a refusal for redirects or local DNATs to tcp 22; the accounts procedure's extra checks. ARB-001 was not adopted, because an accept in one nftables base chain is not final; a kernel test asserting that, and the drop scope, was added (it runs where unprivileged namespaces and nft exist).
- **Round 1** (revision 1): claude-sonnet and deepseek-v4-pro accepted all 6 candidates; claude-opus asked to revise M-1 and C-4, because on a GCP VM public traffic arrives on its internal address, so the runbook's host-table alternative for GCP would close nothing (it fails safe). The chair adopted both corrections verbatim in revision 2 and recorded on verjson-cli#488 that GCP uses the VPC-rule path only until a follow-up PR removes or corrects that alternative.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed, with nothing blocking from `prepare_review.py`: tsc and eslint; the access and guard suites (227 tests, 224 pass, 3 privileged namespace tests skipped on this host); the changelog contract; the NEXT base-to-head check.
- **Not verified:** any host change, and the kernel test on this host.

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

- **M-1:** Merge verdict: verJSON/verjson-cli#489 MAY merge at exact head e34b089a3ae20f7f4905b64408f6a7836329394d, after its exact-head CI succeeds and with the arb-consensus citation and the independent-review receipt at that head; no host changes until its own step on verjson-cli#488; before procedure G runs on verjson-dot-com, a follow-up PR either removes the 'host table with IAP admitted' alternative from ADR 0057 decision 2, runbook procedure G and #488, or changes it so that it works, because the GCP VM receives public traffic on its internal 10.x address, which ssh-guard.sh always accepts
- **C-1:** ADR 0057 matches the owner direction: only tcp 22 to a host's public addresses changes, every other port and table stays; a client-facing Git-over-SSH port gets its own decision per host; no host closes before every automated SSH path to it has moved to the mesh and a real run proves it, with options (a) mesh-peer runner in ci-deployers, (b) ephemeral GitHub job peer in an auto-expiring ci-ephemeral group, (c) pull-based deploy, (d) a temporary allowlist of specific static runner addresses, never GitHub's ranges, and the reason for that order; a canary window, a rollback and the provider console per host; alternatives considered with reasons
- **C-2:** ssh-guard.sh is lockout-safe and only touches tcp 22 to public addresses: every refusal changes nothing (public session, missing SSH_CONNECTION without --console, no wt0, other sshd port, sshd not on 22, nftables.service enabled, a redirect or local DNAT to 22, a bad or too wide --allow, a bad delay, not root, nft rejecting the table); otherwise it disables a kept unit, arms a ten-minute dead-man timer before loading, removes a mismatched table, and keep, rollback and status complete it; the base chain's accept is not final, so other tables keep their verdicts
- **C-3:** The accounts bundle's sshIngress is safe and backward compatible: unset or public renders byte-identical files to the base in every ingress mode; mesh renders iifname wt0 tcp dport 22 accept, and prepare-host.sh refuses without wt0, from a session not on wt0, or without SSH_CONNECTION unless --console, arms a re-runnable dead-man before loading and checks for the mesh rule; its all-interface effect on that host is recorded in ADR 0057 and the ADR 0054 amendment
- **C-4:** The runbook gives each procedure (P Hetzner Cloud, H host table, B accounts bundle, G GCP) with gates, a preflight (mesh session, console or rescue proven, sshd on 22, wt0, no redirect to 22, a 30-day login tally, peer login expiry), checks from off the mesh, and a rollback; break-glass rules are removed the same day; claims not verified here are marked; the fleet-wide dependency on verjson-access-1 is an accepted risk with a rehearsal before production hosts close; procedure G's alternative of the host table with IAP admitted is ineffective on GCP, where public traffic reaches the VM on its internal 10.x address that ssh-guard.sh accepts, and is removed or corrected in ADR 0057 decision 2, the runbook and #488 before procedure G runs, with the VPC-rule path as the only G mechanism until then
- **R-1:** Discovery dispositions are complete and correct (dispositions.md): opus F1 resolved by scoping the drop to public destination addresses; sonnet F1 to F4 resolved (byte identity restored and compared with the base, README reworded, alternatives and reasons added, the coordination-server risk recorded); deepseek ARB-001 not adopted, because an accept in one nftables base chain is not final and later base chains on the same hook still see the packet, which the ADR now states and a kernel test asserts; the remaining proposals applied or answered as listed

## Ballots

- **Round 1** (revision 1, slate `7086002c1aa4a1aaad09e7460ef6a2513d9bbbf5eab1b6c43cda6ff9ed0655fd`, head `e34b089`):
  - claude-sonnet: ACCEPT x6. deepseek: ACCEPT x6.
  - claude-opus: ACCEPT x4, REVISE on M-1 and C-4 (the GCP host-table alternative); both corrections adopted verbatim in revision 2.
  - Recorded response SHA-256: claude-opus `75348d961bd0f810528308094b2ceff82f32588f1a99d552bfc6726c6e961be9`, claude-sonnet `56a21149d26d5a69d8063729d8babdc00a87a710318c18fe7b40546f654c6cad`, deepseek `0fdf7ade3251a7f7b0347a29d7ac1c80f42fd2d59ceac28708e5f659f1bb2a48`.
- **Round 2** (revision 2, slate `4124bd8f06824293901a3bc4a619936c917e285ebd017499ad863774c0be0358`, head `e34b089`): claude-opus ACCEPT x6, claude-sonnet ACCEPT x6, deepseek ACCEPT x6.
  - Recorded response SHA-256: claude-opus `11d479102cf73d904f2fe9e64e99b18479cef1e5386f2e559af9a5a4d383cc29`, claude-sonnet `feaec5c7385db2d07a175b40f11b46185dc0234ff324d2a95cba743c7975656e`, deepseek `2583eaa0c471471d4925f1d06e3beda1eee69b8dcd5042beee0e546a4e2b2439`.

## Process accounting

The decision's log covers every run:
- 9 substantive calls by counted members, 0 of them failed, 0 retried;
- 6,954,520 input and 154,701 output tokens, as reported by the providers;
- 1,312 s of accounted call time;
- 25 actionable findings;
- 2 rounds reserved across 1 runs against a budget of 2.

The independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot; deepseek-v4-pro read the ADR, the script, the dispositions and the source delta inline with an explicit output budget and reported on its first call in each round.
- One discovery finding (deepseek ARB-001) rested on a misreading of nftables verdict semantics; the chair declined it with the reason and added a kernel test that would show it either way, and no member pressed it in the ballots.
- The round 1 dissent was a real defect in a documented alternative, found by reading the fix delta against provider networking; because it fails safe and is documentation only, the member's own correction made it a recorded follow-up rather than a re-charter.

## Files (`/home/aiciv/arb-runs/mesh-ssh/arb-cli/`, private)

- Providers: `~/arb-runs/lk-admin-exception/arb2/providers-*.json` (same-day probe, 2026-12-17T16:43Z)
- Run inputs and accounting: `grounding.md`, `resolve.json`, `accounting.jsonl`, `accounting-summary.json`, `ctx/`, `advance.json`
- Discovery and reviewer passes: `review-r1-*`, `snapshot/_arb_context/code-review-passes.md`, `review-r1-*.report.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`, `packet-check*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN*.sqlite`, `citation-digest.txt`
- This record.
