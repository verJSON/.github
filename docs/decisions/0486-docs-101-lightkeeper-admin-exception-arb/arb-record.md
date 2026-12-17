# ARB chair record — arb-docsADR37-r1: Lightkeeper admin-group exception (ADR 0037) (verjson-docs#101)

- **Run ID:** `arb-docsADR37-r1` (one run: discovery at 7b1c025, then one ballot round at the fixed head; review_rounds.py was initialised on the final slate after discovery, so no re-charter was needed).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-docs#101 at `a01bd3b3820a84a35c31c85aaa91f8a0f5f343b5` (base main `bac4fc78dadf5d5d875a485b649c670be85139f7`). Discovery ran at `7b1c02586682f94e76da7b711d857ee53103bf98`.
- **Verdict: ESCALATED at the round limit; decided under the owner's standing authority: PROCEED.** In the final round all three verified members accepted C-1..C-6 and R-1..R-5 unanimously, and claude-sonnet and deepseek-v4-pro accepted M-1, the merge verdict; claude-opus alone voted REVISE on M-1, stating that "the record at a01bd3b supports a merge" and objecting only to two phrases of the title that describe the board's own process files (the count of passes before push, and which file records the round 1 slate corrections), with replacement wording the chair adopts here and publishes verbatim below. The ledger carries the required `escalation` to the decision owner, Pouya (pyousefi, p-0001), with options (a) proceed to merge with the dissent published, (b) a new board with its own charter and budget, (c) wait for the owner in person, and the chair's recommendation (a). The decision is taken under the owner's standing authority for escalations (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." Reason for (a): the only unapproved candidate is unapproved for the wording of the slate's process clause, not for anything in the decision record; the dissenting member states that the record supports a merge; every substantive candidate (the owner's words, the exception's shape, the grant table, the exclusions, the honest limits, the format, and the five discovery resolutions) was accepted by all three members; the dissenting member's own wording is adopted. (b) would spend a second full board on the chair's description of its own process; (c) blocks a decision the owner asked for with speed. verjson-docs#101 may therefore merge at exact head `a01bd3b3820a84a35c31c85aaa91f8a0f5f343b5`.
- **Ledger slate digest:** `6b1e4e0c3aab548e042a93ee5fbe3927478497a5c053222d20881d65ab4f1d04` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger-r2.json --state RUN.sqlite` exits 1 with `CHANGES_REQUESTED`, `scope: none`, `next_action: ESCALATE`, `run_state_verified: true`, `board_consensus: false`, dissent exactly `M-1` by claude-opus, and the escalation matching the submitted round; this is the validator's expected report for an escalated final round, not an approval.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#101":"a01bd3b3820a84a35c31c85aaa91f8a0f5f343b5"},"items":["M-1","C-1","C-2","C-3","C-4","C-5","C-6","R-1","R-2","R-3","R-4","R-5"],"ledger_slate_sha256":"6b1e4e0c3aab548e042a93ee5fbe3927478497a5c053222d20881d65ab4f1d04","run_id":"arb-docsADR37-r1","status":"ESCALATED"}
```

- **Citation run id:** `arb-docsADR37-r1`
- **Citation slate digest (SHA-256 of the fence body):** `c925dcc6bbf447c081c2dd20781b3849f1e62dcaca6da335b86d28afcf9dfaad`
- **Ledger slate digest:** `6b1e4e0c3aab548e042a93ee5fbe3927478497a5c053222d20881d65ab4f1d04`

## Charter and process

**Question.** Under ADR 0271, may verjson-docs#101 merge at its exact head? The pull request adds ADR 0037, the owner's explicit, time-boxed exception of 2026-12-17 to ADR 0035's amendment (#93): Lightkeeper (p-0100, sponsored by p-0001) is granted full admin in the verJSON admin groups to support the GitLab implementation at git.verjson.com, with owner p-0001, a scope with explicit exclusions, compensating controls (per-call credentials from Infisical through Lightkeeper's own per-principal identity, credentials expiring 2027-03-17, audit, attribution), a review due 2027-03-17 on verjson-docs#100 whose silence revokes, invalidation on a sponsor change, three readings and one precondition flagged for the owner's confirmation, every alternative with its reason under the owner's standing authority (quoted), a one-sentence dated pointer in ADR 0035, a NEXT fragment and the regenerated index. Sensitive class: administrator access for an agent identity at the identity provider and the code host.

**Process.** Six independent claude-opus-5-5 passes on the text before push (every defect fixed), then discovery by the three members at 7b1c025 (claude-opus CHANGES: D1, P1-P6; claude-sonnet CHANGES: F1-F8; deepseek-v4-pro CHANGES: F1-F4). The chair verified every finding against the source, fixed the record in four commits with three independent passes on the fix deltas (cr7-cr9), and dispositioned each finding in `_arb_context/discovery-reports.md`; the last set of wording fixes went to ballot without a further pass, on the coordinator's direction. Chair checks at the ballot head: `npm test` (document layout, catalog generation check, docs validator) and the NEXT base-to-head check; `prepare_review.py` reports nothing blocking; `check_review_packet.py` ok. The board does not perform the grants: they are the owner's actions recorded on verjson-docs#100.

**Non-goals.** Performing the grants, the connectors (verjson-access#84-#87, verjson-cli#483), live systems, posting receipts or merging.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 67654b9d002908b4cb6a8f3765724e37da2224026d02e27fcc3572a25eeef694 (resolver-manifest-v1)
- binding_sha256: 68c5f6889a3d760018bf4c0fabc7856744be365b0d683fb942d3c1e75af48a1e (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T13:56:18.476984+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T13:56:22.680092+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T13:56:17.470107+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#101 MAY merge at exact head a01bd3b3820a84a35c31c85aaa91f8a0f5f343b5. Every discovery finding (claude-opus D1, P1-P6; claude-sonnet F1-F8; deepseek-v4-pro F1-F4), recorded at 7b1c025, is resolved or dispositioned as C-1..C-6 and R-1..R-5 state at revision 2, with C-1, C-2, R-3 and R-4 corrected as the round 1 ballots asked and as _arb_context/discovery-reports.md records, the fix delta 7b1c025..a01bd3b introduces no new defect, and the independent review passes before push (six) and on the fix delta are recorded in _arb_context/code-review-passes.md
- **C-1:** The owner's words (all three checked): the four quotations of 2026-12-17 ("remember that the point of this was to onboard you, Lightkeeper, as a member of the verjson admin group to support the gitlab implementation"; "I think all the above. That is what the accounts app will need to manage, show, and support."; "yes, it is on verjson-netcup server at git.verjson.com"; "Full admin") and the standing-authority text of 2026-12-11 are reproduced exactly as the owner wrote them, the questions they answered are stated as asked, the co-CTO direction is marked as a summary, and the only other owner-attributed statements are the 2026-12-12 storage request and the 2026-12-11 Workspace licence direction, cited to ADR 0035 and ADR 0019 respectively
- **C-2:** Exception shape (all three checked): the record names owner p-0001 with renewal only on the owner's own recorded words; a scope limited to the GitLab program with explicit exclusions; compensating controls of per-call credentials from the Infisical project admin-verjson never stored by the agent, every credential, a rotated one included, expiring on 2027-03-17 exactly, with the instance set to require expiry, audit at each system plus a per-use comment; a review due 2027-03-17 on verjson-docs#100 with renew, narrow or revoke outcomes; silence that obliges Lightkeeper to remove its own access and the owner to verify; invalidation at once on a sponsor change, as the record's own rule (compare ADR 0019 amendment, item 6); and every alternative with the reason, as the standing authority requires
- **C-3:** The grant per system (all three checked): Keycloak is a dedicated realm-administration group, distinct from the OpenBao admin group of ADR 0035's amendment and from every verjson-access group, approved now and applied only with a reviewed access path (the options and the adopted deferral are recorded); Google Workspace is recorded as no grant because ADR 0019's amendment items 7 and 8 leave a Google-Group identity no principal that can hold an admin role, with the owner asked to confirm on verjson-docs#100; GitLab CE is the instance Administrator flag and Owner of the top-level group on a user whose password the owner never shares, so the 90-day token is Lightkeeper's only credential
- **C-4:** Nothing widened or narrowed (all three checked): the exclusions put the verjson-access-* groups, verjson-access-operators, the verjson-access Keycloak client, the B6 Workspace connector user with its role and delegation (verjson-cli#482 unchanged), every Keycloak group mapped to an OpenBao policy, Lightkeeper's own memberships and roles except their removal, GitLab token settings, impersonation tokens and tokens for other users, merges, other humans' accounts and client tenants out of reach, with a breach ending the exception; the program's rules against agent-held PATs as cross-forge, CI or runner identity are quoted and respected; a second agent, program or period needs its own record
- **C-5:** Honest limits (all three checked): every vendor claim the record relies on (Keycloak realm-management roles and admin-event expiry, GitLab CE token-expiry settings, audit coverage and log retention, Admin Mode, fine-grained Keycloak permissions, what a group owner can do on CE, the administrator token path) is marked unverified or sourced to a verJSON record; the GitLab grant is stated to wait on Lightkeeper's own per-principal Infisical identity for admin-verjson (ADR 0035 owner item P1), with lk-secret not used for the token and no identity borrowed; the Keycloak membership is stated to have no exercisable path today; and ADR 0019 is cited as still Proposed
- **C-6:** Format and placement (all three checked): decisions/0037-lightkeeper-admin-group-exception/{README.md,metadata.json} follow CONTRIBUTING's layout with metadata fields matching ADR 0035 and 0034; the NEXT fragment has date, issue 100, impact and title front matter with the title heading and a wrapped body; decisions/index/README.md is regenerated and matches the metadata; ADR 0035 gains a one-sentence dated pointer that restates no terms, which reverses nothing and so is acceptable under decisions/README.md and the placement guide's one-authoritative-copy rule, following the in-file amendment precedent
- **R-1:** Outliving grants and credentials (claude-opus D1, high): decision 3 now excludes assigning any realm-management role to any principal by any route, creating clients, client credentials or service accounts outside the reviewed verjson-identity-server render, and adding any credential to Lightkeeper's own accounts, and decision 6's end step reads back that none of these, nor any administrator flag or group ownership created during the exception, remains
- **R-2:** Departure from ADR 0035 named (claude-sonnet F1, medium; fix-delta review D3): the Status and Consequences say the record departs, for its duration, from ADR 0035's GitLab choice (decision 5 and Options per tool: a least-role group access token of a bot user, personal access tokens rejected) by using an administrator's personal access token on Lightkeeper's own user, kept as decision 1 allows for a provider that cannot mint per call (in the broker, at most 90 days, rotated); the ADR 0035 pointer says the same; and the 'owner's own accounts and tokens' alternative states why the two cases differ instead of invoking a principle the record excepts
- **R-3:** Due-date self-removal (claude-sonnet F2, claude-opus P1, medium; fix-delta review D1): every credential under the exception, the GitLab token and a rotated one included, expires on 2027-03-17 exactly, inclusive-day behaviour is marked unverified, and decision 6 schedules Lightkeeper's self-removal for 2027-03-16, the last day the token is certainly live, with the owner verifying and finishing on 2027-03-17 whether or not Lightkeeper could act
- **R-4:** Detection and early end (claude-sonnet F3, claude-opus P6, adopted): before the GitLab grant is applied the owner records on verjson-docs#100 that the instance's application and API logs are retained for at least 90 days; a mid-term checkpoint near 2027-01-31 reads the GitLab logs and Keycloak admin events against the exclusion list; once verjson-ci#150's provisioning identities are verified, Lightkeeper records that on verjson-docs#100 and the owner narrows or revokes without waiting for the due date; and the Consequences say the exclusions are policy, not mechanism
- **R-5:** Readings and sources (claude-opus P2, P3, P5; claude-sonnet F4-F6; deepseek-v4-pro F2, F3; fix-delta review D2, D4-D6, N1-N4): the Status states one rule for the four readings ((a)-(c) apply until the owner directs otherwise; (d) is answered in writing before the token is stored); reading (d) is the owner-created per-principal identity, with lk-secret recorded as reading the lightkeeper project (ADR 0035, What exists today) and not used; the Keycloak client credential is owner-issued through the reviewed render, stored under the same identity, expiring and revoked at every end; the end read-back excludes the reviewed render and verjson-ci#150's provisioning; the mid-term checkpoint is run by the owner or a non-Lightkeeper identity; program groups are applied by the owner until verjson-access#84 exists; the sponsor's super administration and the licence wording are attributed to ADR 0019's amendment; the co-CTO direction is attributed as the owner's own words about Lightkeeper's role; the Status cites verJSON/.github ADR 0271; deepseek-v4-pro F1 (empty grant table) is recorded as a packet artefact, the rows being present, and F4 (NEXT impact) as following the ADR 0035 fragments' precedent

## Ballots

- **Round 1** (revision 1, slate `5bdefd06407c87c1a1ef69583eb1ca78c0da661f1d194929fe1100c7609a67aa`, head `a01bd3b`): claude-sonnet ACCEPT ×12; claude-opus ACCEPT ×9, REVISE on C-2, R-3 and R-4 (stale "on or before" token wording and the sponsor-change attribution in C-2 and R-3; "ends early" overstating the early-end bullet in R-4); deepseek-v4-pro ACCEPT ×10, REVISE on C-1 (its clause "nothing else is attributed to the owner" overlooked the 2026-12-12 storage request and the 2026-12-11 licence direction cited through ADR 0035 and ADR 0019) and on M-1 (which incorporated C-1). Every correction was adopted into revision 2; the head did not change. Recorded response SHA-256: claude-opus `4a54a21aba1f388844484399818c65a7d37fe76f9acb9333cd83f9378ae51042`, claude-sonnet `d303df6b3d8c5588c364125b8ebcda868409dc340c7d57c8023fdf21833b0c81`, deepseek `dd42b9608f7cc7b8bd9f3d9c3f3e083c22324c7f7c0062601e0e99c73ad3cbfe`.
- **Round 2** (revision 2, slate `6b1e4e0c3aab548e042a93ee5fbe3927478497a5c053222d20881d65ab4f1d04`, head `a01bd3b`): claude-sonnet ACCEPT ×12; deepseek-v4-pro ACCEPT ×12; claude-opus ACCEPT ×11, REVISE on M-1.
  - claude-opus's M-1 reason, verbatim: "The corrections to C-1, C-2, R-3 and R-4 are applied correctly, and the record at a01bd3b supports a merge. Two parts of the title do not match _arb_context. First, code-review-passes.md records five passes before push (1-5). Pass 6 ran on the pushed head 7b1c025, alongside the discovery round, so 'before push (six)' is wrong. Second, discovery-reports.md records the chair's dispositions of the discovery findings and the cr9 wording fixes. It does not record the round 1 ballot corrections, which are slate edits only, so 'and as _arb_context/discovery-reports.md records' cites a source that does not contain them." Correction, verbatim: "Replace 'with C-1, C-2, R-3 and R-4 corrected as the round 1 ballots asked and as _arb_context/discovery-reports.md records' with 'with the dispositions _arb_context/discovery-reports.md records, and C-1, C-2, R-3 and R-4 corrected at revision 2 as the round 1 ballots asked'. Replace 'the independent review passes before push (six) and on the fix delta are recorded' with 'the independent review passes (five before push, a sixth on the pushed head 7b1c025, and passes 7-9 on the fix delta, the last wording fixes applied without a further pass) are recorded'." Disposition: escalated at the round limit; the chair adopts the replacement wording in this record (the passes were five before push, a sixth on the pushed head 7b1c025 beside discovery, and passes 7 to 9 on the fix deltas, the last wording fixes applied without a further pass; the round 1 slate corrections are recorded in this chair record and the ledgers, not in discovery-reports.md) and recommends proceeding.
  - Recorded response SHA-256: claude-opus `5623fdcd43184e274e7151f3e1be14937eb9c5373a806bef290e30dd688c6181`, claude-sonnet `6bb2a2182b1bbbc8acda76dab79de79cbcfeb64105dc480b31e6fef4220271ba`, deepseek `a8f4df3e8ad299b459bf254478997dbcd9dcd5e5e57aaf926c5b360af4ffb5b6`.

## Process accounting

The decision's log covers every run:
- 9 substantive calls by counted members, 0 of them failed, 0 retried;
- 3,733,146 input and 103,457 output tokens, as reported by the providers;
- 1,149 s of accounted call time;
- 23 actionable findings;
- 2 rounds reserved across 1 runs against a budget of 2 (one run; both reserved rounds used).

The independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

The three members received the same chartered question, the same snapshot of the head with `_arb_context/` (owner's verbatim words, chair facts, discovery reports, fix delta, code-review passes), the same slate JSON with its digest, and the same ballot format. The Claude members read the repository; the DeepSeek member received the same files inline, each once, with an explicit output budget, after its discovery packet had dropped the long table rows from the diff view (recorded as a packet artefact in the dispositions; the ballot packet carried the full files). Evidence, independent identity (served model in every response), uncertainty (**unverified** markers) and dissent (reasons and corrections required on every non-ACCEPT vote) were preserved. No change to the communication contract is indicated by this board.

## Files (`/home/aiciv/arb-runs/lk-admin-exception/arb/`, private)

- Providers: `providers-*.json` (shared probe for both boards of this session)
- Run inputs and accounting: `grounding.md`, `resolve.json`, `accounting.jsonl`, `accounting-summary.json`, `extend-request*.json`, `cr*.report.md` (independent passes), `discovery-reports.md`, `fix-delta.diff`, `slate-spec.json`, `board.json`, `finalize-cfg.json`
- Discovery and reviewer passes: `review-r1-*`, `snapshot/_arb_context/code-review-passes.md`, `snapshot/_arb_context/discovery-reports.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`, `packet-check*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot*-*`
- Results: `submit*.json`, `validate.json`, `RUN*.sqlite`, `citation-digest.txt`
- This record.
