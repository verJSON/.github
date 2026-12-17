# ARB chair record — arb-vpn30-r1: accounts-app mesh access rules (verjson-vpn-policy#30)

- **Run ID:** `arb-vpn30-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** verjson-vpn-policy#30 at `abdefa0cfea0fb51fd04e61b5077bcf013a0bbf5` (base main `43c3b8a20682ee83165b91a59c4d39e02384885f`). Discovery ran at `a51a694fd25930e1a2211c42dad2b765358a7fcf`.
- **Verdict: APPROVED.** verjson-vpn-policy#30 may merge at exact head `abdefa0cfea0fb51fd04e61b5077bcf013a0bbf5`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `4bf1aed67f4d3ed845af19f53a312a7fcc32e727f0c5d08a79760c7e3f2db622` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-vpn-policy#30":"abdefa0cfea0fb51fd04e61b5077bcf013a0bbf5"},"items":["M-1","C-1","C-2","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"4bf1aed67f4d3ed845af19f53a312a7fcc32e727f0c5d08a79760c7e3f2db622","run_id":"arb-vpn30-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-vpn30-r1`
- **Citation slate digest (SHA-256 of the fence body):** `77edcdf85f2d7a365df94ee648e26dce66075371b0ae7700c48b22db0fe64431`
- **Ledger slate digest:** `4bf1aed67f4d3ed845af19f53a312a7fcc32e727f0c5d08a79760c7e3f2db622`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-vpn-policy#30 merge at its exact head?
  - **#30** closes verjson-vpn-policy#28. The VPN policy model (ADR 0001, sensitive class: network access control) gains a third group kind, `workload`:
    - server peers declared here like a destination group;
    - created with its peers, and drift-checked;
    - a rule source only, never mixed with access sources.
  - It is recorded in an ADR 0001 amendment with options A–D and the reason.
  - The policy declares:
    - the live `fleet-admins` access group;
    - the workload group `verjson-identity-backchannel` (`verjson-identity-server`, `100.119.168.127`);
    - two non-bidirectional tcp 443 rules to the peer-addressed resource `verjson-accounts-https` (`verjson-accounts-1`, `100.119.30.128`), expiring 2027-03-31.
  - The accounts app's mesh-only ingress requires these rules (verjson-cli#468).
- **Decision owner:** Pouya (pyousefi). The standing authority (portal, 2026-12-11) and the blanket go on approval blockers (portal, 2026-12-14) cover the review. The owner records for ADR 0001 decisions 4 and 6 are on #30 (issuecomment-7715225469) and say they are not the owner's words.
- **Before discovery:** two independent claude-opus-5-5 code-reviewer passes found no defects, and the notes from pass 1 were applied.
- **Discovery** (`a51a694`):
  - **claude-opus-5-5:** MERGE, with proposals P1–P5.
  - **claude-sonnet-5-5:** MERGE, with proposals P1–P7.
  - **deepseek-v4-pro:** CHANGES. Its one defect, F1, is that a new declared-peer group was planned `ready` even when its declared address was enrolled under another host name. Proposals 2 and 3.
- **Chair dispositions** (head `abdefa0`):
  - **F1 fixed:** the add is `blocked-on-input` unless every live peer at each declared address carries the declared host name.
  - **Tests:** apply-engine, CLI, schema and plan tests for the workload path.
  - **ADR:**
    - the body now points to the amendment;
    - the drift-halt guarantee, the creation-time host check, the first live peer-addressed apply, the enforcement layer, the `fleet-admins`/`managementCidrs` coupling and the expiry rationale;
    - rule purposes name the enforcement layer and the expiry.
  - **Follow-up:** #31, a reviewed PR before 2027-03-01 to renew or retire the rules.
- **Review before push on the fix delta** (claude-opus-5-5):
  - pass 1 found that a stale peer sharing the address could pass the host check; fixed;
  - pass 2 found none;
  - pass 3 found a vacuous retired-group test; fixed;
  - pass 4 found none.
- **arb-vpn30-r1, round 1** (revision 1):
  - claude-sonnet accepted all 11 candidates.
  - claude-opus and deepseek-v4-pro asked to revise M-1, R-4 (#31's deadline was ambiguous) and R-8 (the code-reviewer record omitted pass 3).
  - The chair adopted every correction in revision 2.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed with no blocking result from `prepare_review.py`:
  - typecheck, lint and format:check;
  - `npm test`: 278 pass;
  - the plan against a read-only live NetBird export: exactly the workload group add (peers `["100.119.168.127"]`) and the two policy adds, all `ready`, with nothing for `fleet-admins`;
  - the NEXT base-to-head check.
- **Not verified:** the live apply, which is a separate ADR 0003 step. It is the repository's first peer-addressed rule applied live.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 1cd44f324c7542abe2d65086dee63a1b013bf9d494777986cea0c5ba433ec0b4 (resolver-manifest-v1)
- binding_sha256: 53e7c10c04663fddf70f0f38a33854f4ac2217ef0825c36d47e4d4acdf559891 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@87f158f61a03a7a983565d6290f631a0fbe4bf8b:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T21:57:37.911603+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T21:57:41.715160+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T21:57:43.808667+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-vpn-policy#30 MAY merge at exact head abdefa0cfea0fb51fd04e61b5077bcf013a0bbf5. Every discovery finding (claude-opus P1-P5; claude-sonnet P1-P7; deepseek-v4-pro F1, 2-3), recorded at a51a694, and the code-reviewer passes' findings are resolved or dispositioned as C-1, C-2 and R-1..R-8 state as corrected in revision 2 (R-4: #31's 2027-03-01 PR deadline ahead of the 2027-03-31 expiry; R-8: the full code-reviewer record, including the fix-delta pass 3 vacuous-test defect, fixed), and the change a51a694..abdefa0 introduces no new defect
- **C-1:** Decision record (all three checked): the ADR 0001 amendment documents options A (an access group holding a server peer), B (destination groups as sources), C (a provider source-resource per peer) and D (a workload group kind, chosen) with reasons, keeps decision 2's ownership split (access membership owned by the accounts lifecycle; destination and workload membership declared here and drift-checked), now points to the amendment from decisions 1, 2 and 7, and cites the owner's standing authority verbatim
- **C-2:** Conformance (all three checked): a workload group needs at least one peer and no duplicate address, is created with its peers and fails plan on drift like a destination group, may only be a rule source, is refused as a resource's destination group and never mixed with access sources; access-group behaviour is unchanged; the policy declares fleet-admins (live, declared not created), the workload group verjson-identity-backchannel and two non-bidirectional tcp 443 rules to the peer-addressed resource verjson-accounts-https expiring 2027-03-31; against a read-only live export the plan is exactly the workload group add and the two policy adds, all ready, nothing for fleet-admins; the owner records for decisions 4 and 6 are settled under standing authority and say they are not the owner's words
- **R-1:** Creation-time host binding (deepseek-v4-pro F1 defect; code-reviewer pass on the fix delta): a declared-peer group (destination or workload) add was planned ready when its declared address was enrolled under another host name, since the host name was compared only once the group existed; now the add is blocked-on-input unless every live peer at each declared address carries the declared host name (case-insensitive), so a stale peer sharing the address cannot be written either; tests cover a renamed address for both kinds, a duplicate address and a case-only difference, and the ADR records it
- **R-2:** Coverage of the workload path (claude-opus P1 and P4, claude-sonnet P6): an apply-engine test creates a declared-peer group with its resolved peer IDs before the policy it sources; a CLI test exits 3 with the declared-group wording on workload drift; schema tests accept several workload sources and refuse only the destination source when mixed with a workload source; a plan test keeps removing a retired workload group still in use at needs-coordination
- **R-3:** Retirement readiness and evidence (claude-opus P3, claude-sonnet P6, deepseek-v4-pro 2): retirementReadiness checks drift only on a replacement's destination group and evidence records sources by name; the ADR now states that ADR 0003 invariant 3, which halts the whole apply on any declared-group drift, is what keeps a retirement with a drifted workload-sourced replacement from proceeding; no group-addressed workload rule or workload-sourced replacement exists, so extending either is left until one does
- **R-4:** Expiry rationale and renewal (claude-opus P2, claude-sonnet P4): both rule purposes and the ADR now give the expiry's reason (the accounts host's first DNS token ends 2027-03-31, verjson-cli#478, and its image candidate's retention ends 2027-03-09, both forcing a reviewed re-render) and the identity rule's consequence if it lapses; #31 (inline in the ballot) requires a reviewed PR before 2027-03-01 that renews or retires both rules ahead of their 2027-03-31 expiry, and checks fleet-admins peer membership against the accounts host's managementCidrs in the same review
- **R-5:** Enforcement layer and membership coupling (claude-sonnet P2, claude-opus P5): both rule purposes and the ADR say the NetBird rules give mesh reachability and are not relied on as the port gate until the host's canary shows whether NetBird filters Docker's forwarded traffic, the app's managementCidrs and identityProviderCidrs being the enforced gate; the ADR notes that a fleet-admins member added by the accounts lifecycle gains tcp 443 here but is refused by managementCidrs until added there, so the two lists are kept in step
- **R-6:** First live peer-addressed apply and its confirmation (claude-sonnet P3 and P5): the ADR states these are the repository's first live peer-addressed rules, covered by tests but not yet a live run, that a refusal would show as a partial apply (group written, policies not) recorded on #22, and that although peer-addressed rules carry no invariant 10 group evidence a confirmation quoting the owner's standing confirmation is still posted on the apply log; the apply run records the outcome
- **R-7:** Wording (claude-sonnet P7, deepseek-v4-pro 3): stale destination-only comments in plan.ts and apply.ts now name destination or workload groups; read.ts and evidence.ts comments stay, because they concern destination-group (group-addressed) evidence only
- **R-8:** Review before push: independent claude-opus-5-5 code-reviewer passes ran before each push. On a51a694, pass 1 found no defect (its notes on drift wording, mixed sources, test pins and the ADR were applied; its retirementReadiness and evidence notes were not applied there and are dispositioned in R-3) and pass 2 found none. On the board's fix delta, pass 1 found the duplicate-address defect (fixed, R-1), pass 2 found none, pass 3 found a vacuous retired-group test (fixed with a sourcing live policy and a reason assertion), and pass 4 found none

## Ballots

- **arb-vpn30-r1, round 1** (revision 1, slate `cfdbb36167c9dd1fb0a6b887ba6c67c6d92b641a1ee13225965de857ac5b5089`, head `abdefa0`):
  - claude-sonnet: ACCEPT ×11.
  - claude-opus and deepseek: ACCEPT ×8, REVISE on M-1, R-4 and R-8. The corrections were that #31's deadline was ambiguous and that R-8 omitted fix-delta pass 3's vacuous-test defect.
  - The chair adopted all six corrections (recorded dispositions, revision 2).
  - Recorded response SHA-256: claude-opus `6658a0faeed5c5824e317027ba2d7535544d591e640b5dd1bd69ea4ec3bfcb08`, claude-sonnet `391f758177ab6db876d20a6b36c97357dd7cdd8be4bc5d22b89b7a0abc7fecfc`, deepseek `aa7700188ead5396286077559da0ae19ff5629731283261a6c7b2d271520de5a`.
- **arb-vpn30-r1, round 2** (revision 2, slate `4bf1aed67f4d3ed845af19f53a312a7fcc32e727f0c5d08a79760c7e3f2db622`, head `abdefa0`): claude-opus ACCEPT ×11, claude-sonnet ACCEPT ×11, deepseek ACCEPT ×11.
  - Recorded response SHA-256: claude-opus `a50448cf14ea16956b6fb37d7d00e5fe30f58ae77670d14f2144cb3f88cb7f9b`, claude-sonnet `362ffca57ca28c869f8cc2ccfe9e41412acbb743fdd8499d6d09d39ac02634e5`, deepseek `9c8086a055eaa852e27a8f182a91bbeada051d5649d7f23353dd42db329118ca`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 4,527,184 input and 90,230 output tokens, as reported by the providers;
- 719 s of accounted call time;
- 21 actionable findings;
- no extension: the run approved in the second of its two reserved rounds.

The six independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot, and deepseek-v4-pro read the same material inline, with the one-line budget note learned on arb-cli479-r1; it reported on its first call.
- The round 1 dissent was about the record's own accuracy: a deadline and a reviewer-pass history.
- Carrying #31's text inline in round 2 let every member check the corrected claim against its source.
- This suggests ballots should inline any issue a candidate's acceptance names. It is an invocation practice, not a contract change.

## Files (`/home/aiciv/arb-runs/accounts-b3/arb-vpn30/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `live.json`
- Discovery and reviewer passes: discovery envelopes (`review-r1-*`), `snapshot/_arb_context/code-review-passes.md`, `cr-reports.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots (`r1/`, `ballot2-*`)
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
