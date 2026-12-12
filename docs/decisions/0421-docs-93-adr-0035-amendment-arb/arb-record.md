# ARB chair record — arb-docs93-r2: ADR 0035 amendment, agents through verjson-agent-identity and humans through SSO on OpenBao (verjson-docs#93)

- **Run ID:** `arb-docs93-r2`.
- **Date:** 2026-12-12 (UTC)
- **Subject head:** verjson-docs#93 at `53dae3c94a223be333436f73c8511d0d067bfe25` (base main `47cbcc8723eafb4dcaf22ae68813ee5043de482c`); discovery ran at `3fbbb74c5c048b3d5f2ec7bd538c3c6e114ee540`.
- **Verdict: APPROVED. verjson-docs#93 may merge at exact head `53dae3c94a223be333436f73c8511d0d067bfe25`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `a54e94bbd02ee0e463e598fe7de554bb144b57eae83010a304de5aa0191d9f8b` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#93":"53dae3c94a223be333436f73c8511d0d067bfe25"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9"],"ledger_slate_sha256":"a54e94bbd02ee0e463e598fe7de554bb144b57eae83010a304de5aa0191d9f8b","run_id":"arb-docs93-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-docs93-r2`
- **Citation slate digest (SHA-256 of the fence body):** `41c30d8d0bf6798a700d45ca044c92ff2984f348a489a5cbe480d57bf4f30361`
- **Ledger slate digest:** `a54e94bbd02ee0e463e598fe7de554bb144b57eae83010a304de5aa0191d9f8b`

## Charter and process

- **Question:** may verjson-docs#93 merge at its exact head under verJSON/.github ADR 0271? #93 amends accepted ADR 0035 on the owner's correction and directive of 2026-12-12. Agents' credentials come from verjson-agent-identity, with `verjson exec` as its client and no parallel broker. Humans reach OpenBao only through Keycloak SSO ("Use SSO on OpenBao.", ADR 0020 decision 2). Each tool maps to an agent-identity adapter, the gateway, or OpenBao custody. Residual gaps are filed as issues: verjson-agent-identity #76, #91, #92 and #97–#102, and verjson-access#73. The guide adds the SSO path and the Keycloak client for OpenBao.
- **Decision owner:** Pouya (pyousefi). The direction is the owner's correction and directive relayed on 2026-12-12. The standing authority of 2026-12-11 makes independent adversarial review stand in for the owner's ratification, and covers the extension below, quoted verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery (`3fbbb74`):** all three verified members returned CHANGES_REQUESTED. They found:
  - agents promised administrator credentials, which verjson-agent-identity ADR 0003 refuses;
  - the interim source named `lk-secret`'s identity, which is being retired;
  - a plain `bao login` that caches `~/.vault-token`, and a token TTL that had not been reconciled;
  - an incomplete precedence statement;
  - unsupported accuracy claims: the issuance-audit port, ADR 0006's gates, and provider capabilities;
  - incomplete dependencies, among them ADR 0001's three-administrator roster versus solo-operator mode (filed as verjson-agent-identity#102);
  - Keycloak client steps with no passkey, PKCE or expiry mechanism.
  deepseek-v4-pro's claim that disabling an entity does not block its tokens was kept as written. The verjson-access connector's own design contradicts it (R-8).
- **Fixes (`5756eb6`).** **Chain:** `arb-docs93-r1` (slate `3f6be866d10da5ca0f73b9d6adfe635f6953181f5dd9dddc6aa69a2317c34119`, at `5756eb6`) returned CHANGES_REQUESTED. claude-sonnet-5-5 and deepseek-v4-pro accepted every candidate. claude-opus-5-5 asked to revise M-1 and three candidates:
  - R-1: the guide's `kcadm` row still described a service-account admin client;
  - R-4: `src/github-app-mint-simulator.js` was cited but was not in the material;
  - R-5: an unsupported claim about expiry granularity.
  The correction is `53dae3c`. The decision continued in this chained run, extended by one round. The options were: (a) continue at the corrected head (chosen); (b) stop and publish the dissent; (c) merge over it. The reason: each dissent was a precise wording or citation correction.
- **Chair checks (at `53dae3c`):**
  - `npm test` and NEXT base-to-head pass; GitHub Documentation CI succeeded;
  - the OpenBao 2.7.3 CLI help confirms that `-token-only` means `-field=token -no-store`, and that the CLI callback listens on port 8250;
  - OpenBao's JWT/OIDC page gives the UI callback form `https://{host:port}/ui/vault/auth/{path}/oidc/callback`.
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 04d4f91120e5cb3eaa7b0493667e961023631f68
- manifest_sha256: db0e403edf3762438e52d9cd317e184f77e081fc020754b7e8d7e0aee7c01d75 (resolver-manifest-v1)
- binding_sha256: bbe770040daedb8d1aa48f6e0502249e433a067e68058f4f30f046bcbf9001e7 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@8e3781316d2d1589d7cc1033844be444595715aa:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@04d4f91120e5cb3eaa7b0493667e961023631f68:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model | Counted |
| --- | --- | --- | --- |
| claude-opus | Claude Code general-purpose subagent pinned to the model | claude-opus-5-5 (`discover_providers.py` probe 2026-12-12T22:00:04.478423+00:00, served_model from response metadata) | yes |
| claude-sonnet | Claude Code general-purpose subagent pinned to the model | claude-sonnet-5-5 (probe 2026-12-12T22:00:08.480118+00:00) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-12T21:59:58.635468+00:00; each call's API response `model` and `system_fingerprint`) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#93 MAY merge at exact head 53dae3c94a223be333436f73c8511d0d067bfe25. Every discovery finding (claude-opus D1-D10, P1-P10; claude-sonnet F1-F9; deepseek-v4-pro 1-9), recorded at 3fbbb74, is resolved or dispositioned as C-1 and R-1..R-9 state, arb-docs93-r1's corrections (R-1, R-4, R-5) are made at this head, and the change 3fbbb74..53dae3c introduces no new defect
- **C-1:** Design, as the owner directed: agents' working credentials come from verjson-agent-identity per run (workload and run proofs, plan and permissions digests, approvals including arb-consensus, ceilings, audit) with verjson exec as its client and no parallel broker; humans reach OpenBao only through Keycloak SSO under ADR 0020 decision 2; machines never use human SSO; one verjson exec interface across interim, human and agent sources; ADR 0020 acceptance listed as a dependency
- **R-1:** Administrator permissions (claude-opus D1, claude-sonnet F1): agents never receive review, approval, bypass or administrator permissions (agent-identity ADR 0003); Keycloak, Google Workspace and GitHub organization administration stay with humans through SSO and time-boxed admin groups, stated in the context corrections, decision 1, the tool table, the phases and the guide, whose kcadm row now names the admin console with SSO and a passkey (r1: claude-opus REVISE, fixed)
- **R-2:** Interim source (claude-opus D2, claude-sonnet F2): the interim source is the kit's own per-principal, per-tenant Infisical identities (guide P1); lk-secret and its project-wide identity stay retired; only the call-site interface carries over; per principal and tenant wherever the bootstrap is named
- **R-3:** Human tokens (claude-opus D3, D4, P5, P6; claude-sonnet F3): CLI login always `bao login -method=oidc -token-only` (a plain login caches ~/.vault-token) or verjson exec; 15-minute renewable tokens up to ADR 0020's 8 h / 1 h caps, no periodic tokens, token_explicit_max_ttl set; root token only through ADR 0020's generate-root ceremony; verjson exec keeps the token in memory or the OS keyring bounded by its TTL, distinguished from the rejected standing-keychain alternative, headless hosts sign in per call, and a bao profile injects the OpenBao token itself
- **R-4:** Accuracy and dependencies (claude-opus D6, D7; claude-sonnet F6, F8; deepseek-v4-pro 2, 4, 5, 6): the issuance-audit port is described as a pruning acknowledgement answered by verjson-audit-archive; ADR 0006's row names all three gates; the run approval's ES256 and identity_run_approval are cited to src/run-approval.js; the gateway claim is limited to agents and quoted from the README; no adapter is called verified (GCP is a canary profile with every capability unknown; GitHub a canary profile whose one supported capability rests on a packaging receipt from a stand-in, quoted from src/github-app-mint-simulator.js, now in the material; r1: claude-opus REVISE, fixed); dependencies list ADR 0002's acceptance and issuers, ADR 0004's gates and ARB M-1, the admission service, isolated brokers for client tenants, and ADR 0001's three-administrator roster versus solo-operator mode (agent-identity#102)
- **R-5:** Tool mapping (claude-opus D5, D8; claude-sonnet F7; deepseek-v4-pro 3): the table is labelled as the phase 3 target; humans' GitHub App JWTs are signed by a non-exportable OpenBao Transit key and personal GitHub login is never for client organizations; the gateway rationale for hcloud, doctl, NetBird, glab and Cloudflare is that none offers a per-run mint without a long-lived parent credential (Hetzner tokens never expire; the others are created with a parent token), each provider's scope and expiry capabilities marked unverified until agent-identity#100 (r1: claude-opus REVISE on an expiry-granularity claim, fixed); humans' KV-fetched tokens can be copied, as item 10 states; npm and Pulumi rows added
- **R-6:** Precedence and item 8 (claude-sonnet F4; claude-opus D9): the amendment governs the whole record where it differs, naming items 1, 2, 3, 5, 8, 9, 10, the reuse inventory's Grants row, the Options per tool 'Chosen for agents' verdicts and Consequences; item 8 withdraws only the Keycloak private_key_jwt sub-options and keeps the agent-identity workload-proof path; the guide's stale 'identity option 2' reference is replaced
- **R-7:** Keycloak client for OpenBao (claude-opus D10, P1, P3, P7, P8; claude-sonnet F5; deepseek-v4-pro 7, 9): P1b sets PKCE S256, a passkey browser-flow override, realm-unique group names with full path off, the redirect URIs checked against OpenBao's JWT/OIDC page and the 2.7.3 CLI, removal of the temporary-hostname URI after ADR 0020's rollback window, the OpenBao role's allowed_redirect_uris, bound_audiences and groups_claim noted as render-time settings, a device grant only for headless sign-in, admin end dates removed by hand since Keycloak memberships do not expire, and a check that the initial root token was revoked; ADR 0020's unverified alias marker is carried
- **R-8:** Disposition of deepseek-v4-pro finding 1 (entity disable): kept, because verjson-access's OpenBao connector documents that disabling the entity blocks its tokens without revoking them (src/connectors/openbao.ts), while ADR 0020's caveat concerns a group removed from an active member; the amendment now attributes the claim to the connector's design and keeps mover revocation as verjson-access#73
- **R-9:** Adopted proposals (claude-opus P2, P4, P9, P10; claude-sonnet F9; deepseek-v4-pro 8): issue links are repository-qualified (verjson-docs#92 versus verjson-agent-identity#92) and were checked against the issues' titles; AppRole bound CIDRs cite ADR 0020's forwarded-address conditions; item 2's internal-group grants are said to be replaced for humans; agents' phase 1-2 AppRole bootstrap is in the guide; the phase table names the AppRole and Transit steps

## Ballots

- arb-docs93-r1 (at `5756eb6`): claude-opus REVISE M-1, R-1, R-4, R-5, ACCEPT the rest; claude-sonnet ACCEPT ×11; deepseek ACCEPT ×11 (CHANGES_REQUESTED).
- arb-docs93-r2: claude-opus ACCEPT ×11, claude-sonnet ACCEPT ×11, deepseek ACCEPT ×11. Recorded response SHA-256: claude-opus `381ae22c558f620c41534e3dce8ba2aa73647e6ec2c0d902d99a11841185276d`, claude-sonnet `36111ced588b99374af86a83b366d5f2321e54f99437beb039c3ac63cc070331`, deepseek `fef4eaceabb362ad89714462ea86699ca493a620faed1e716e017b2d861fb18e`.

## Process accounting

There were 9 counted-member substantive calls and 0 failed calls. The runs reserved 3 rounds across 2 runs, with a budget of 3 after one extension. DeepSeek's calls used 94,477 input and 55,691 output tokens as the provider reported them. The Claude subagent calls report no per-call usage. Accounted call time was 1278 s, with 41 actionable findings. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

No schema change is indicated for this board. DeepSeek returned answers in every call, with budget notes in its prompts.

## Files (`/home/aiciv/arb-runs/admin-toolkit/amend/`, private)

These files are kept: `providers-*.json`, the discovery prompts and replies, `accounting.jsonl`, and `accounting-summary.json`. `r1/` and `r2/` each hold `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`, `checks.json`, `prepare*.json`, the ballots, `submit.json` and `RUN.sqlite`. `r2/` also holds `extend.json`, `validate.json`, `citation-digest.txt` and this record.
