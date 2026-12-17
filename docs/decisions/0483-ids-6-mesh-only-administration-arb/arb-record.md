# ARB chair record — arb-ids6-r2: mesh-only Keycloak administration (verjson-identity-server#6)

- **Run ID:** `arb-ids6-r2` (ballot run; discovery ran under `arb-ids6-r1`, see below).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-identity-server#6 at `a4f5537575fe49b394ecb7456c065bdd7e225a54` (base main `8a5fcb85f57b8e908c75170789ef67762f112f3a`). Discovery ran at `f1316aadcae6b465ee1f3fe6013ffae83540656d`.
- **Verdict: ESCALATED at the round limit; decided under the owner's standing authority: PROCEED.** In the final round all three verified members accepted M-1 (the merge verdict), C-1, C-2 and R-1..R-8 unanimously; claude-opus alone voted REVISE on R-9, the review-before-push record, because two phrases in its title were not in the record files members received, and supplied the replacement sentence. The chair adopts that sentence here and publishes the dissent verbatim below. The ledger carries the required `escalation` to the decision owner, Pouya (pyousefi), with options (a) proceed to merge with the dissent published, (b) a genuinely new board with its own charter and budget, (c) wait for the owner in person, and the chair's recommendation (a). The decision is taken under the owner's standing authority for escalations (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." Reason for (a): the only unapproved candidate records the review process, not the architecture or the code; no member disputes its substance (the passes ran; the first deepseek-v4-pro call failed and was retried); the dissenting member's own wording is adopted; every architecture, code and runbook candidate was accepted by all three members. (b) would spend a second full board on a wording of the chair's own record; (c) blocks a rollout the owner approved while travelling. verjson-identity-server#6 may therefore merge at exact head `a4f5537575fe49b394ecb7456c065bdd7e225a54`.
- **Ledger slate digest:** `1881f7f35e34b4ea6778e9dea435959726c73fda289878d38958f6474a03eae9` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger-r2.json --state RUN.sqlite` exits 1 with `CHANGES_REQUESTED`, `scope: none`, `next_action: ESCALATE`, `run_state_verified: true`, `board_consensus: false`, dissent exactly `R-9` by claude-opus, and the escalation matching the submitted round; this is the validator's expected report for an escalated final round, not an approval.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-identity-server#6":"a4f5537575fe49b394ecb7456c065bdd7e225a54"},"items":["M-1","C-1","C-2","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9"],"ledger_slate_sha256":"1881f7f35e34b4ea6778e9dea435959726c73fda289878d38958f6474a03eae9","run_id":"arb-ids6-r2","status":"ESCALATED"}
```

- **Citation run id:** `arb-ids6-r2`
- **Citation slate digest (SHA-256 of the fence body):** `b2e11a9fdc293a6840e758fffcf5297cc53a5d9ed21b143d1ac23b2207e5a908`
- **Ledger slate digest:** `1881f7f35e34b4ea6778e9dea435959726c73fda289878d38958f6474a03eae9`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-identity-server#6 merge at its exact head?
  - **#6** (ADR 0009, sensitive class: administrative access control) moves Keycloak administration (`/admin/`, `/realms/master/`) from a public-address allow-list to NetBird mesh peers: an optional renderer input `mesh.network` (inside `100.64.0.0/10`, `/10`–`/24`) under which every `adminCidrs` entry must be a `/32` inside it; any `adminCidrs` entry inside `100.64.0.0/10` requires the declaration; with a mesh a canary `publicCidrs` must cover every admin peer; IPv4-mapped IPv6 ranges and zone IDs are refused in both allow-lists; the bundle is unchanged except the admin `sourceRange`, so the `verjson-cli-identity` bundle contract holds. ADR 0009 records options A–C, the threat model and consequences; `docs/operations.md` gains the rollout, verification and rollback procedure; README and a NEXT fragment.
  - It resolves verjson-identity-server#5, which records the 2026-12-17 hand-edit of the live allow-list that this rollout supersedes. Companion: verjson-vpn-policy#34 (the mesh rule, board `arb-vpn34-r2`, ADR 0482).
- **Decision owner:** Pouya (pyousefi). The owner approved the mesh-only plan on 2026-12-17; the standing authority (portal, 2026-12-11) and the blanket go on approval blockers (portal, 2026-12-14) cover the review and the escalation.
- **Before discovery:** three independent claude-opus-5-5 code-reviewer passes: pass 1 found F1 (the declared network was unchecked) and F2 (dropping `mesh` reopened public addresses); pass 2 found D1 (the registry recursion omitted `mesh`) and N3 (an IPv4-mapped IPv6 bypass of the `/24` floor, pre-existing); all fixed; pass 3 found no defects.
- **Discovery** (run `arb-ids6-r1`, head `f1316aa`):
  - **claude-opus-5-5:** CHANGES. D1 (the runbook said the console is never unreachable between the apply and mesh DNS; it is unreachable by name), D2 (wrong reconstruction sources and baseline), D3 (rollback ignored mesh DNS and the second Keycloak restart); P1–P5.
  - **claude-sonnet-5-5:** CHANGES. D1–D3 as above, D4 (the first commit swept in the review tool's `memories/sessions/*.jsonl` files), D5 (outage wording); P1–P6, including a `publicCidrs` coverage check.
  - **deepseek-v4-pro:** its first call returned no report and is recorded as failed; the retry reported MERGE with F1 (the DNS gap), F2 (the session files) and F3 (the declared network should be the account's actual one).
- **Chair dispositions** (fix deltas `00323aa`, `22f9125`, `a4f5537`; independent passes 4–6 found no defects): by-name gap stated with `curl --resolve` checks before and after the apply, mesh DNS last; reconstruction sources corrected and the comparison made against the approved bytes; rollback ordered (DNS zone first), with exact commands and the second restart; session files removed and `memories/` ignored; `requirePublicCoversAdmins` with tests; ADR consequences (WireGuard per-peer enforcement, address reuse, lockout and recovery, option B as deferred defence in depth, impact level, why `validateBundle` is restated); operations drift check and cross-reference; issue #5 corrected. Not applied: updating `docs/deployment-status.md` (a rollout step) and CLI-side drift detection (a recorded follow-up).
- **Re-charter:** `review_rounds.py` refuses a changed head within a run, and `arb-ids6-r1` had been initialised on a provisional slate before discovery with no ballot cast; the accounting budget was extended by two rounds with the reasons recorded (`extend-request.json`), and the ballots ran as `arb-ids6-r2` on the final slate at `a4f5537`.
- **arb-ids6-r2, round 1** (revision 1): claude-sonnet accepted all 12 candidates; claude-opus asked to revise R-6 (a "neighbouring /24" that is a different /24 in the same /16) and deepseek-v4-pro asked to revise R-9 (its evidence anchor did not evidence the process facts). Both adopted in revision 2; R-9's title then named the record files that evidence the process facts.
- **Round 2** (revision 2): claude-sonnet and deepseek-v4-pro accepted all 12; claude-opus accepted 11 and voted REVISE on R-9 because two phrases ("after exhausting its output budget", "with a tighter prompt") were not in those record files, supplying the replacement sentence. The run was at its limit; the ledger carries the escalation (above). The adopted sentence: "deepseek-v4-pro's first discovery call returned no report and is recorded as failed; its retry reported MERGE with F1-F3". For the record, the first call's usage shows 65,536 completion tokens with an empty result, and the retry prompt dropped duplicated full-file copies and set an explicit output budget; both facts are in the private record files listed below.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed with no blocking result from `prepare_review.py`: `npm run lint`; `npm test` 79 tests, 41 pass, 38 skipped (Bubblewrap user namespaces unavailable on this host); the changelog contract and ADR index checks; the NEXT base-to-head check.
- **Not verified:** the host rollout (verjson-identity-server#5), whether NetBird's own ACL filters Docker-forwarded traffic (not relied on), and the host's NetBird client mode (checked by the rollout).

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T10:59:58.216695+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T11:00:02.559629+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T10:59:56.528770+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-identity-server#6 MAY merge at exact head a4f5537575fe49b394ecb7456c065bdd7e225a54. Every discovery finding (claude-opus D1-D3, P1-P5; claude-sonnet D1-D5, P1-P6; deepseek-v4-pro F1-F3), recorded at f1316aa, and the code-reviewer passes' findings are resolved or dispositioned as C-1, C-2 and R-1..R-9 state as corrected in revision 2 (R-6: a different /24 inside the peer network; R-9: the process facts rest on the record files named in its title), and the change f1316aa..a4f5537 (memories removed, the publicCidrs coverage check with its test, operations and ADR text) introduces no new defect
- **C-1:** Design (all three checked): option C (a declared mesh as a guard on adminCidrs, single entrypoint) is justified over A (a value change records nothing against re-adding a public address) and B (a mesh-bound entrypoint is refused by verjson-cli-identity's bundle contract, needs host changes outside the bundle, and the realm must stay public; it is deferred defence in depth, not dismissed); ADR 0009 states the threat model the board asked for: Docker DNAT keeps the source address and ipAllowList without ipStrategy evaluates the TCP remote address, a spoofed mesh source from the internet cannot complete the handshake (routing, with a host drop rule recorded at rollout), WireGuard delivers only from the peer whose key owns the address, the allow-list identifies a peer not a person, and a deleted peer's address may be reassigned
- **C-2:** Conformance (all three checked): parseMesh accepts only an IPv4 network inside 100.64.0.0/10, /10-/24, zero host bits, no other key; with a mesh every adminCidrs entry is a /32 inside it, without one no entry may lie inside 100.64.0.0/10; the registry hostname check passes mesh through; validateCidrs refuses IPv4-mapped IPv6 ranges (Go's IPNet treats ::ffff:0:0/96 as 0.0.0.0/0) and zone IDs in both allow-lists; with a mesh a canary publicCidrs must contain every admin peer (bases masked); against the public-address render exactly the admin sourceRange differs; the bundle keeps ports 80:80/443:443 and the six or nine files; npm test 79 tests, 41 pass, 38 Bubblewrap-skipped, lint, changelog contract and ADR index pass at the head
- **R-1:** By-name gap and the mesh checks (claude-opus D1, claude-sonnet D1, deepseek-v4-pro F1): the runbook, the ADR and issue #5 no longer say the console is never unreachable in between; they state that between the apply and the mesh DNS zone the console is unreachable by name (the public answer arrives from a public address the new allow-list refuses) but reachable by address, that the reverse order would break it the other way, and they add a pre-apply check from the owner's peer (curl --resolve to the realm discovery, 200 over the mesh with the rule applied) and a post-apply check by address against /admin/master/console/ before the zone is created
- **R-2:** Input reconstruction (claude-opus D2, claude-sonnet D2): the runbook names the true source of every renderer input (hostname from the identity router's Host() rule or KC_HOSTNAME without its scheme, acmeEmail from static.json, registry hostname from the registry router rule and image from compose.json, googleAccounts from the realm's identityProviders, recipient/r2_account/r2_bucket from backup-encrypted.sh) and compares the new bundle against the approved bytes of the active release, not the hand-edited live dynamic.yml
- **R-3:** Rollback (claude-opus D3, claude-sonnet D3): the runbook and the ADR say rollback restores an allow-list of public addresses only, so the mesh DNS zone must be deleted or disabled first, an owner away from the addresses that release admits (on the reference host the hand-edited pair unless the approved bytes were restored) stays locked out until a re-render while administrative SSH still reaches the host, and they give the exact commands (atomic symlink swap, docker compose up from releases/<previous-pin>/compose.json with --wait) and note the second Keycloak recreation
- **R-4:** Repository hygiene (claude-sonnet D4, deepseek-v4-pro F2): the four memories/sessions/*.jsonl files that the review tool wrote and git add -A swept into the first commit are removed from the PR and memories/ is ignored; the PR carries only the renderer, tests, ADR, README, operations and NEXT changes
- **R-5:** Restart and interface wording (claude-sonnet D5, claude-opus P1): logins fail until Keycloak is serving again, typically a minute or more (the CLI's up --wait returns once it is healthy), PostgreSQL has no release-relative mount and is not recreated, the certificates volume persists so no certificate is re-issued; the client-mode check names netstack mode and looks for wt0 carrying the mesh address
- **R-6:** Canary allow-list coupling (claude-sonnet P4; pass-1 note N4): with a declared mesh, publicCidrs, if present, must contain every admin peer, because mesh DNS sends administrators to the realm from their mesh address; the check masks each public entry's base and ignores IPv6 entries; a test covers a disjoint range, a different /24 inside the peer network (100.119.0.0/24), IPv6-only, a covering /24 with host bits set, and the unconstrained case without a mesh
- **R-7:** ADR consequences (claude-opus P2 and P3, claude-sonnet P2, P3 and P5, deepseek-v4-pro F3): address reuse after peer deletion requires a re-render; the console and administrative SSH both depend on the mesh, so recovery when the rule lapses or the client breaks is a re-render over SSH or the NetBird console's break-glass path, there being no public path by design; option B is deferred defence in depth; the NEXT impact stays minor because the operator's render is the only renderer caller and no deployment used the inputs that now fail; the declared network must be the account's actual peer network (100.119.0.0/16), not the whole range the renderer accepts
- **R-8:** Operations (claude-sonnet P1 and P6, claude-opus P4 and P5): the post-apply verification compares the live dynamic.yml with the rendered bundle's bytes so a repeat of the 2026-12-17 hand-edit is caught (having the CLI detect such drift is a recorded follow-up); first-installation step 3 cross-references the mesh procedure; the ADR records why the tests restate rather than run verjson-cli-identity's validateBundle (not published as a package); docs/deployment-status.md is updated at rollout, not in this PR
- **R-9:** Review before push, evidenced by the board's private record files supplied to every member and listed in the chair record (code-review-passes.md for passes 1-6; discovery-reports.md for the deepseek-v4-pro first call that returned no report and its retry), not by the repository; the ledger's evidence anchor is ADR 0009's authority line because evidence must cite a pinned source. Independent claude-opus-5-5 passes ran before each push: before discovery, on f1316aa, pass 1 found F1 (the declared network was unchecked) and F2 (dropping mesh reopened public addresses), fixed; pass 2 found D1 (the registry recursion omitted mesh) and N3 (IPv4-mapped IPv6 bypass), fixed; pass 3 found no defects, two notes applied. On the board's fix deltas: pass 4 (00323aa) no defects, five notes applied; pass 5 (22f9125) no defects; pass 6 (a4f5537, docs only) no defects. deepseek-v4-pro's first discovery call returned no report after exhausting its output budget and is recorded as failed; its retry with a tighter prompt reported MERGE with F1-F3

## Ballots

- **arb-ids6-r2, round 1** (revision 1, slate `3860944f0a669685c0dcb504f3d6c2997d8cd36d3a57f69d6df8a8470fe25909`, head `a4f5537`):
  - claude-sonnet: ACCEPT ×12. claude-opus: ACCEPT ×11, REVISE on R-6. deepseek: ACCEPT ×11, REVISE on R-9. Both corrections adopted in revision 2.
  - Recorded response SHA-256: claude-opus `7d3b185da163e8bb4394498116fae36b06e93f520f30f7720c2af2ff8e7c708a`, claude-sonnet `951b3f36d23ab5cae92dfd519e420506437d4a8180409e136c756d77055257aa`, deepseek `b9e3e0bd87d8f29d2ff231370efc2c74c1f302ee95bd8897bd2ba9ef989a0a5c`.
- **arb-ids6-r2, round 2** (revision 2, slate `1881f7f35e34b4ea6778e9dea435959726c73fda289878d38958f6474a03eae9`, head `a4f5537`): claude-sonnet ACCEPT ×12; deepseek ACCEPT ×12; claude-opus ACCEPT ×11, REVISE on R-9.
  - claude-opus's R-9 reason, verbatim: "The anchor change is fine: ADR 0009 line 7 is the authority line. The pass facts also match code-review-passes.md: pass 1 found F1 and F2; pass 2 found D1 and N3 (IPv4-mapped); pass 3 had no defects and notes N1 and N2; pass 4 had five notes; passes 5 and 6 had no defects. But the title now says its process facts are evidenced by the two record files, and two details are not in them. discovery-reports.md says only 'retry; the first call returned no report'. Neither 'after exhausting its output budget' nor 'with a tighter prompt' appears in code-review-passes.md or discovery-reports.md; they appear only in the chair's slate drafts. Revision 2 therefore claims evidence for wording that the cited files do not contain." Correction: "Replace the last sentence with: \"deepseek-v4-pro's first discovery call returned no report and is recorded as failed; its retry reported MERGE with F1-F3\". Alternatively, add the cause of the failure and the retry prompt to a record file that every member receives, and cite that file." Disposition: escalated at the round limit; the chair adopts the replacement sentence in this record and recommends proceeding.
  - Recorded response SHA-256: claude-opus `5bea5b0782d14f11135d850e1ab2aa72d5bc36cf0935339e2d3cb704b80565dd`, claude-sonnet `7977ae4501a43b0aed8833b7acbe4d7372d8b6865074e1421c4f811126a2d13b`, deepseek `c377c6c19e70c71a53ff3dc8f69d9c76d06bc0989e9a4f6f58e96c8da42d1fcb`.

## Process accounting

The decision's log covers every run:
- 9 substantive calls by counted members, 1 of them failed, 1 retried;
- 3,728,967 input and 181,904 output tokens, as reported by the providers;
- 2,162 s of accounted call time;
- 25 actionable findings;
- 4 rounds reserved across 2 runs against a budget of 4 (the extension restored the two ballot rounds the discovery run never used); one failed call (deepseek-v4-pro's first discovery call) and one retry.

The independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot; deepseek-v4-pro read the material inline.
- deepseek-v4-pro's first discovery call produced no report after 65,536 completion tokens on a 120 KB inline prompt that duplicated full files already in the diff; the retry with the duplicates removed and an explicit output budget reported in 632 s. Inline prompts for that member should carry each file once and state the budget.
- Both dissents in round 2 of the two boards of this session concerned the chair's record of its own process, not the change under review. A process-record candidate should quote only what the record files members receive contain, or those files should be completed before the ballot.
- Initialising the round engine before discovery forced a re-charter; the next board should run discovery first and `init` on the final slate. These are invocation practices, not contract changes.

## Files (`/home/aiciv/arb-runs/identity-mesh/arb-ids/`, private)

- Providers: `../arb-ids/providers-*.json` (shared probe for both boards of this session)
- Run inputs and accounting: `grounding.md`, `resolve.json`, `accounting.jsonl`, `accounting-summary.json`, `extend-request*.json`
- Discovery and reviewer passes: `review-r1-*`, `snapshot/_arb_context/code-review-passes.md`, `snapshot/_arb_context/discovery-reports.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`, `packet-check*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN*.sqlite`, `citation-digest.txt`
- This record.
