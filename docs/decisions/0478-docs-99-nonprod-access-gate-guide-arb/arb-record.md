# ARB chair record — arb-docs99-r2: nonprod access gate guide (verjson-docs#99)

- **Run ID:** `arb-docs99-r2`.
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-docs#99 at `49417f353363e37490d2d2f136d0ae64ad2c814e` (base main `99922ec9c26a86324c4907f51af1ea17f306c3e2`); discovery ran at `3584e61b26336b78b1d6cf096a5c1a8fa7b844ef`.
- **Verdict: APPROVED. verjson-docs#99 may merge at exact head `49417f353363e37490d2d2f136d0ae64ad2c814e`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `dd2d862ceeb8df8f408c3ca439360a225a3ea5d05f133de60602fe8a1664e614` (ledger v3, revision 1, round 1 of 1; chained from arb-docs99-r1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#99":"49417f353363e37490d2d2f136d0ae64ad2c814e"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"dd2d862ceeb8df8f408c3ca439360a225a3ea5d05f133de60602fe8a1664e614","run_id":"arb-docs99-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-docs99-r2`
- **Citation slate digest (SHA-256 of the fence body):** `40898e38826b9fbcaa272f1b1ed743e164d79a9f42ea15a0366744a4629198b0`
- **Ledger slate digest:** `dd2d862ceeb8df8f408c3ca439360a225a3ea5d05f133de60602fe8a1664e614`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-docs#99 (closes #98: `guides/pass-the-cloudflare-zero-trust-gate-on-toquorum-nonprod/`, the guide to how `nonprod.toquorum.com` is protected and used: Cloudflare Access with one-time PIN and the `nonprod-smoke` service token, per-hostname Authenticated Origin Pulls, the Cloudflare-only VPC firewall; getting in as a person or as automation, adding or removing people, rotating the token and the certificates, troubleshooting, ownership and the sources of truth) merge at the exact head above?
- **Authority:** owner request "Document the nonprod access gate in our verjson-docs." (Pouya, 2026-12-17); the decision owner's standing authority (portal, 2026-12-11), verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Sources verified before writing:** toquorum-infra main `125e6ae` (ADRs 0003 to 0005, `docs/nonprod.md`, the operator script, `gcp/index.ts`, the range list), toquorum main `a1b5d26` (`deploy/DEPLOY.md`, `deploy/nginx.gcp-nonprod.conf`, the seed script, `consent-e2e.yml`, `src/lib/cloudflare-access.ts`, `src/proxy.ts`), the records on toquorum#1009, #1012 and #1031, and read-only checks on 2026-12-17 (DNS A and AAAA, the unauthenticated 302 to the team domain with the AUD, the zone SSL setting, the proxied record, the direct-IP timeouts, the `consent-e2e` environment's secrets and branch policy). The Access application's policies could not be read live (the read profile is zone-scoped) and are taken from the operator records and the seed script's constants.
- **Discovery (at 3584e61):** all three verified members returned CHANGES: claude-opus-5-5 D1 and P1–P4, claude-sonnet-5-5 D1–D2 and P1–P7, deepseek-v4-pro D1 and P2–P4 (among them: the curl example put the client secret in argv against the guide's own rule; `/_next/static/` is outside the application's Access check; the write profile was sourced to a guide that does not describe it; the token-rotation order deleted the old token before the CI secret was updated; session revocation and the rotation-gap response were unsourced). The chair verified each against the sources, corrected the guide (6182319), filed toquorum#1044 (DEPLOY.md rotation order) and read Cloudflare's session-management and service-token pages for the two claims that needed a source.
- **Chair checks at the head:** `npm test` and the NEXT base-to-head check pass; `prepare_review.py` reports no blocking check; the citation packet check passes; the `-H @<(printf …)` form runs on this host's curl 8.5.0; no secret value, client ID, token value or password appears in the guide.
- **arb-docs99-r1 round 1 (6182319, slate 5920ee19001c…):** deepseek-v4-pro ACCEPT all 13 candidates; claude-opus-5-5 ACCEPT C-1 and R-1..R-11 and REVISE M-1 (the title's delta range carried a stray character after the 40-hex head); claude-sonnet-5-5 ACCEPT C-1, R-1..R-3 and R-5..R-11 and REVISE R-4 and M-1 (step 3 re-pointed the policy at the new token, so "fall back to the old token" was untrue and the guide did not say what a fallback needs). Both corrections were adopted: the guide at 49417f3 keeps the old token admitted next to the new one until the consent check passes, says what a failed check restores, and removes and deletes the old token last; section 2 names the hidden-prompt read; this run's M-1 names the exact head. The dispositions are recorded in r1's run state.
- **Extension:** one round, recorded in the run accounting, authorized by the decision owner's standing authority (portal, 2026-12-11), quoted above. The corrected head changes the charter's source pins, so the fresh ballots are a new run chained from r1.
- **Process note:** before this run's round state was initialised, one set of three member calls was started by mistake against a draft the round engine had refused; those calls were not recorded, their responses were discarded unread, and they appear in neither the ledger nor the accounting log. The counted ballots below were cast on the initialised slate `dd2d862ceeb8…`.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: a4026e9e3ef15bf1e6b3206ac2958f77e962de0e0eca016832ad3b68b8342411 (resolver-manifest-v1)
- binding_sha256: d6cc55448a69828b05236fbc9a7ef1ed349cf6e1fb85fcbad65e99893589f940 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@595b3ec2f47aa81e5f6c459a1fb0d2405069c66b:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T10:01:32.439835+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T10:01:39.080655+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T10:01:43.150690+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#99 MAY merge at exact head 49417f353363e37490d2d2f136d0ae64ad2c814e. Every discovery finding (claude-opus D1, P1-P4; claude-sonnet D1-D2, P1-P7; deepseek-v4-pro D1, P2-P4), recorded at 3584e61, and claude-opus's and claude-sonnet's round-1 corrections to M-1 and R-4 (made at this head and in this slate) are resolved or dispositioned as C-1 and R-1..R-11 state, and the change 3584e61..49417f3 introduces no new defect
- **C-1:** Facts and hygiene (all three confirmed): every factual claim about the three layers (Access application, one-time PIN, the two policies, the 90-day token and its two stores, the application's token check, the private origin-pull CA with its key discarded, the Origin CA certificate, Full (strict) by configuration rule, the two firewall rules, the static address, the proxied record) matches toquorum-infra main 125e6ae, toquorum main a1b5d26, the operator records on toquorum#1009, #1012 and #1031 and the 2026-12-17 live checks; the guide holds no secret value, client ID, token value or password (the account ID and the 8-character AUD prefix are identifiers); it stays a guide, links the ADRs and records as the sources of truth, and follows the repository's layout, index and NEXT conventions
- **R-1:** Secret in argv (claude-opus D1; claude-sonnet D1): the automation example no longer expands the client secret into curl's arguments; it passes both headers through `-H @<(printf …)`, a process substitution written by the bash builtin, and the text says why the `-H "…: $CF_ACCESS_CLIENT_SECRET"` form exposes the secret through ps and /proc for as long as curl runs
- **R-2:** Scope of the application's Access check (deepseek-v4-pro D1): the Layer 1 bullet says the middleware verifies every request it handles except /api/health, and that only the content-hashed /_next/static/ assets stay outside the middleware and so outside this check, with Access at the edge and the origin-pull certificate as their controls, matching the matcher in tq/src/proxy.ts
- **R-3:** Source of the write profile (claude-sonnet D2; claude-opus P2): the cloudflare-toquorum-edge profile and its Access scope are cited to the seed script's CF_SCOPE and toquorum#1009, who may run it is named as the owner's decision, and the admin-credentials guide is linked only for how verjson-exec works
- **R-4:** Service-token rotation (claude-opus P1; claude-sonnet P1; claude-sonnet round-1 correction): the steps store each value read at a hidden prompt and piped to lk-infisical-put (never typed, echoed or written), say that the update replaces the key's latest version with the previous kept in history, add the new token to the nonprod-smoke policy next to the old one so both are admitted until the last step, update the consent-e2e secrets from standard input and let the consent check pass, state what a failed check falls back to (the old token is still admitted; restore the previous values from each key's history and the environment secrets, remove and delete the new token), remove and delete the old token last, note Cloudflare's own Refresh and Rotate with their consequences for the stores, and toquorum#1044 (filed by the chair) brings DEPLOY.md's order into line
- **R-5:** Removing a person (claude-sonnet P2; claude-opus P4; deepseek-v4-pro P2): the guide states that admission by domain makes offboarding depend on the mailbox, its aliases and forwarding, or on narrowing the policy to named people, and the two session-revocation controls are cited to Cloudflare's session-management documentation read on 2026-12-17 with their paths (application → Edit → Revoke existing tokens; Users → Action → Revoke) and the note that labels may move
- **R-6:** One-time check (claude-opus P3): the guide says the seed run checked once, at seeding, that no application, group or reusable policy admitted any service token, and that nothing checks it today except review of the change
- **R-7:** Edge response during a rotation gap (claude-sonnet P3; deepseek-v4-pro P3): the troubleshooting row says nginx answers 400 to Cloudflare when the VM does not trust the presented client certificate, that what the edge shows the visitor has not been recorded, and asks the operator to redeploy and record the observed response on toquorum#1009
- **R-8:** Expired or wrong token (claude-sonnet P4): a troubleshooting row covers a request that did carry the two headers, citing Cloudflare's documented 401/403 for strict service-token authentication as not yet observed on this application, and points at the token's expiry and the stored values
- **R-9:** The origin address (claude-sonnet P5): the guide keeps 34.145.196.173, which the owner's request named, and says it is public and not a control, that the firewall is, that toquorum-infra's docs leave it out on purpose, and that `pulumi stack output staticIp` stays the authority; the timeout row no longer repeats the address
- **R-10:** Unsourced remark and missing pointer (claude-sonnet P6, P7): the Cloudflare One parenthetical is removed; section 5 says where to read the certificate expiry dates (openssl on the stored certificates in an owner session, or the zone's Origin Server page)
- **R-11:** Ownership wording (deepseek-v4-pro P4): a change to which secrets exist and who may read them is a toquorum-infra pull request, while rotating a secret's value is sections 4 and 5 recorded on toquorum#1009, not a pull request

## Ballots

- arb-docs99-r1 round 1 at 6182319 (slate 5920ee19001c…): deepseek ACCEPT ×13; claude-opus ACCEPT ×12 and REVISE M-1; claude-sonnet ACCEPT ×11 and REVISE M-1 and R-4 (both adopted at 49417f3 and in this slate; recorded response SHA-256: claude-opus `0997584ef510538c16929a6077be1d68aa3efb2df8fb5e5dc17f4dd2b9183f7c`, claude-sonnet `011c0c3d87e9341b8906ee2b8cb7bca83803b3e8545716768952a285e7dcff11`, deepseek `5b343d537ad25b1fc870c3dbb7361bb36b776a9ffe39ce5cdf1d686c5f13ff8b`).
- arb-docs99-r2 round 1 at 49417f3 (slate dd2d862ceeb8…): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13. Recorded response SHA-256: claude-opus `6d48a1c94e790dcf48eaf43f5b76a121cca67063b4e61791edf0a96040a561bf`, claude-sonnet `d5838bec99aca12ed7f488b690e11a4951ec42fc86bbb1fa0639822ce59b5a4e`, deepseek `a6157854bde792a015c0e09102ea298e3b94d8ee5fb9003dd8828010321291c2`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 4,548,974 input and 128,971 output; 1,460 s of accounted call time; 20 actionable findings. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/npgate-docs/arb/r2/`, private)

`providers-claude.json`, `providers-deepseek.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
