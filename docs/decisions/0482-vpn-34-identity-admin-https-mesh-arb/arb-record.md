# ARB chair record — arb-vpn34-r2: identity admin console mesh rule (verjson-vpn-policy#34)

- **Run ID:** `arb-vpn34-r2` (ballot run; discovery ran under `arb-vpn34-r1`, see below).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-vpn-policy#34 at `992a47da7da804cbbca931c8cf1ed146696cc692` (base main `cde221c352bb4d77195a11a445404d8960c94677`). Discovery ran at `4adbc470391eb3e7ba6dfda0c5f683b5769d92c7`.
- **Verdict: APPROVED.** verjson-vpn-policy#34 may merge at exact head `992a47da7da804cbbca931c8cf1ed146696cc692`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `7f1bf4c8a6ab9ae94856c61fa33ac99e0069cc96ce06ceec8974964ee19338aa` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-vpn-policy#34":"992a47da7da804cbbca931c8cf1ed146696cc692"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"7f1bf4c8a6ab9ae94856c61fa33ac99e0069cc96ce06ceec8974964ee19338aa","run_id":"arb-vpn34-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-vpn34-r2`
- **Citation slate digest (SHA-256 of the fence body):** `011de1fdbe20a9a9d10fd8f2a5f3361a80d941fd5a39effff5cba0d308c6befd`
- **Ledger slate digest:** `7f1bf4c8a6ab9ae94856c61fa33ac99e0069cc96ce06ceec8974964ee19338aa`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-vpn-policy#34 merge at its exact head?
  - **#34** adds one managed rule and changes no code: `fleet-admins-verjson-identity-https`, the live `fleet-admins` access group → the peer-addressed resource `verjson-identity-https` (`verjson-identity-server`, `100.119.168.127`), tcp 443, one direction, expiring 2027-03-31; a policy test and a NEXT fragment.
  - It carries the Keycloak admin console's move from a public-address allow-list to the mesh (verjson-identity-server#5; ADR 0009 in verjson-identity-server#6). Renewal or retirement before 2027-03-01 is #33.
  - The ADR 0001 decision 4 and 6 records and the source-group options are in the PR body, settled under the owner's standing authority and marked as not the owner's words.
- **Decision owner:** Pouya (pyousefi). The owner approved the mesh-only admin plan on 2026-12-17; the standing authority (portal, 2026-12-11) and the blanket go on approval blockers (portal, 2026-12-14) cover the review.
- **Before discovery:** two independent claude-opus-5-5 code-reviewer passes found no defects; their notes were applied.
- **Discovery** (run `arb-vpn34-r1`, head `4adbc47`):
  - **claude-opus-5-5:** CHANGES. F1 (defect in the evidence): the live-plan entry in the packet predated the final purpose text. F2–F4 proposals.
  - **claude-sonnet-5-5:** MERGE, with proposals R1–R5.
  - **deepseek-v4-pro:** MERGE, with proposals ARB-1..3.
- **Chair dispositions** (fix deltas `b452d8b`, `992a47d`; independent passes 3 and 4 found no defects):
  - the live plan was regenerated at the head against a fresh read-only export: one ready policy add, peer destination `100.119.168.127`, 768-character description equal to the head rendering, nothing for `fleet-admins`;
  - the purpose and the fragment state the same lapse consequence and recovery; the purpose was shortened (693 characters);
  - the PR body's source-group wording was corrected; the apply record will quote the owner's standing confirmation, state the description read-back and cite #6.
- **Re-charter:** `review_rounds.py` refuses a changed head within a run, and `arb-vpn34-r1` had been initialised on a provisional slate before discovery with no ballot cast. The decision's accounting budget was extended by two rounds with the reasons recorded (`extend-request.json`), and the ballots ran as `arb-vpn34-r2` on the final slate at `992a47d`. Both runs are in the one accounting log.
- **arb-vpn34-r2, round 1** (revision 1): claude-sonnet and deepseek-v4-pro accepted all 8 candidates; claude-opus asked to revise R-3 (the delta dropped several clauses, not one repeated sentence), R-4 (neutral wording for the owner) and R-6 (pass 3's note stated the recovery step). The chair adopted every correction in revision 2.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed with no blocking result from `prepare_review.py`: typecheck, lint and format:check; `npm test` 279 pass; the live plan against a read-only live export (exactly the one ready policy add with the full rendered rule); the NEXT base-to-head check.
- **Not verified:** the live apply, which is a separate ADR 0003 step, and the identity host rollout (verjson-identity-server#5).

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

- **M-1:** Merge verdict: verJSON/verjson-vpn-policy#34 MAY merge at exact head 992a47da7da804cbbca931c8cf1ed146696cc692. Every discovery finding (claude-opus F1-F4; claude-sonnet R1-R5; deepseek-v4-pro ARB-1..3), recorded at 4adbc47, is resolved or dispositioned as C-1 and R-1..R-6 state as corrected in revision 2 (R-3: the clauses the delta dropped and replaced; R-4: neutral wording, the owner's assent to the posted plan; R-6: pass 3's note stated the recovery step), and the change 4adbc47..992a47d (purpose and fragment wording only) introduces no new defect
- **C-1:** Conformance (all three checked): the rule fits ADR 0001 (peer-addressed resource with no destination_group, one access-group source, owner, purpose, expiry; no workload source mixed in) and matches the sibling accounts rule field for field; decision 4 needs no record (fleet-admins is declared and live, not created) and decision 6 does not apply (no group-wide grant); the source-group options (fleet-admins chosen; a dedicated identity-admins group deferred to #33 and verjson-access#76; ai-devs rejected) are recorded in the PR body under the owner's standing authority and marked as not the owner's words; the fixture holds fleet-admins live and the identity peer at 100.119.168.127
- **R-1:** Live-plan evidence at the exact head (claude-opus F1): the packet's live plan had been rendered before the purpose text changed, so its description differed from the head's; the plan was regenerated against a fresh read-only export at 992a47d, is exactly one ready policy add with peer destination 100.119.168.127 and a 768-character description equal to the head's rendering, nothing for fleet-admins, and the trusted chair check vpn-live-plan asserts the full rendered rule at the head
- **R-2:** One lapse consequence (claude-opus F2, claude-sonnet R1, deepseek ARB-1): the purpose and the NEXT fragment now state the same thing: after 2027-03-31 the next apply removes the rule, leaving the console only the NetBird console's break-glass path (ADR 0003 invariant 14) until a renewal PR is applied; the fragment adds that administrative SSH still reaches the host but does not pass Traefik's allowlist, so it is a path to re-render, not to the console; a reviewed PR before 2027-03-01 (#33) is the renewal
- **R-3:** Description length (claude-opus F3, claude-sonnet R4, deepseek ARB-2): the purpose was shortened from 746 to 693 characters (rendered description 768, from 821). The delta drops redundant clauses (the 2026-12-17 hand-edit mention, the Docker DNAT note, the realm's public routes clause that the fragment and PR body carry) and replaces 'the console has no path left' with the break-glass and renewal clause. No bound exists in the schema or the adapter, so the ADR 0003 apply record on #22 states whether the read-back description equalled the written one, and the next plan must show nothing for this key. A mismatch is fixed by shortening the purpose, never by weakening the comparison.
- **R-4:** Owner statement at apply time (claude-opus F4, claude-sonnet R5, deepseek ARB-3): the apply gate asks no confirmation for a peer-addressed rule, so the ADR 0003 apply record on #22 posts a statement that quotes the owner's standing confirmation of 2026-12-11 verbatim, truthfully describes the 2026-12-17 approval as the owner's assent to the posted plan (not the owner's words to quote), and names the rule, peer, port and expiry, as was done for #30.
- **R-5:** Source-group wording and the enforced gate (claude-sonnet R2 and R3): the PR body no longer claims tcp 443 widens nobody's reach; it says the rule adds a new 443 path for the same one-person group that already holds SSH to the host, with Traefik's adminCidrs (one /32 per admitted peer, verjson-identity-server#6 ADR 0009) as the per-person gate, and that #33's membership check is the trigger to revisit a dedicated group if fleet-admins grows; the apply record cites the merged #6 text showing one /32 per peer
- **R-6:** Review before push: independent claude-opus-5-5 code-reviewer passes ran before each push. On 4adbc47, pass 1 and pass 2 found no defects and their notes were applied. On the board's fix deltas, pass 3 (b452d8b) and pass 4 (992a47d) found no defects. Pass 3's note was applied: the purpose now states the recovery step 'until a renewal PR is applied', matching the fragment. Pass 4's notes needed no change.

## Ballots

- **arb-vpn34-r2, round 1** (revision 1, slate `880746b44125658e309d47625eef5f605611879ae16086b9d6a98a57047b20bf`, head `992a47d`):
  - claude-sonnet: ACCEPT ×8. deepseek: ACCEPT ×8.
  - claude-opus: ACCEPT ×5, REVISE on R-3, R-4 and R-6 (record accuracy; corrections adopted verbatim in revision 2).
  - Recorded response SHA-256: claude-opus `4294d395641c6fe8082d8cebe11dfc91801fed4d52403d111593f2d11f3b3ddc`, claude-sonnet `88c23978d80b1c053fb2f897ecbc94836841a3f662b1f7e9b30c07fc23e59544`, deepseek `1d39b4e408756198fe5f455aa485ec6fddf3cb6c04824ff90b8416b3120e114c`.
- **arb-vpn34-r2, round 2** (revision 2, slate `7f1bf4c8a6ab9ae94856c61fa33ac99e0069cc96ce06ceec8974964ee19338aa`, head `992a47d`): claude-opus ACCEPT ×8, claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8.
  - Recorded response SHA-256: claude-opus `640decce16cb070431391b4403c9e736864329afa1549f67d94dbca72b461bca`, claude-sonnet `d75176aeddb1d526a2bbc3162b2e6e808f8785c119afb3a8680fc382eca8dabd`, deepseek `2e3ce2e0003986c4c6297e311410e91393820ade99ad495b4a7a8a67a0beb719`.

## Process accounting

The decision's log covers every run:
- 9 substantive calls by counted members, 0 of them failed, 0 retried;
- 2,568,797 input and 85,848 output tokens, as reported by the providers;
- 947 s of accounted call time;
- 15 actionable findings;
- 4 rounds reserved across 2 runs against a budget of 4 (the extension restored the two ballot rounds the discovery run never used).

The independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot; deepseek-v4-pro read the same material inline with an explicit output budget and reported on its first call.
- The one evidence defect (F1) came from the chair reusing a live plan generated before a wording change; the trusted live-plan check now asserts the full rendered rule at the head, which would have caught it.
- Round 1 dissent was about the record's own accuracy, as on arb-vpn30-r1; quoting the member's correction verbatim in revision 2 closed it in one round.
- Initialising the round engine before discovery forced a re-charter; the next board should run discovery first and `init` on the final slate. It is an invocation practice, not a contract change.

## Files (`/home/aiciv/arb-runs/identity-mesh/arb-vpn/`, private)

- Providers: `../arb-ids/providers-*.json` (shared probe for both boards of this session)
- Run inputs and accounting: `grounding.md`, `resolve.json`, `accounting.jsonl`, `accounting-summary.json`, `extend-request*.json`, `live.json`, `liveplan.json`, `live-plan-entries.json`
- Discovery and reviewer passes: `review-r1-*`, `snapshot/_arb_context/code-review-passes.md`, `snapshot/_arb_context/discovery-reports.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`, `packet-check*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN*.sqlite`, `citation-digest.txt`
- This record.
