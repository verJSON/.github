# ARB chair record — arb-cli479-r1: accounts-host mesh ingress (verjson-cli#479)

- **Run ID:** `arb-cli479-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** verjson-cli#479 at `7c71845f618827da8bc8637aa98dfe7721b7fcdc` (base main `9bb6f9c424369f5fcf1f87ea7ab04bb3ddc2d495`). Discovery ran at `c5487d82a9dddf7d2e922eb9becd97e56f1e8f69`.
- **Verdict: APPROVED.** verjson-cli#479 may merge at exact head `7c71845f618827da8bc8637aa98dfe7721b7fcdc`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `f02b8343cf74a5a1cc5c8ff77ed7f7f73600b2fe558f085dd38d849d69049621` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-cli#479":"7c71845f618827da8bc8637aa98dfe7721b7fcdc"},"items":["M-1","C-1","C-2","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10"],"ledger_slate_sha256":"f02b8343cf74a5a1cc5c8ff77ed7f7f73600b2fe558f085dd38d849d69049621","run_id":"arb-cli479-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-cli479-r1`
- **Citation slate digest (SHA-256 of the fence body):** `78a0f8deb961d033611a62697a671f3ad1fc0a46d03387ce834b8c8b4ee3f74d`
- **Ledger slate digest:** `f02b8343cf74a5a1cc5c8ff77ed7f7f73600b2fe558f085dd38d849d69049621`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-cli#479 merge at its exact head?
  - **#479** is the ingress half of verjson-cli#468 (B3 of the accounts-app bootstrap). The accounts-host bundle (ADR 0054, sensitive class) gains `ingress: mesh`:
    - Traefik is published on the host's NetBird address alone (443, no HTTP).
    - The certificate comes from ACME DNS-01 through Cloudflare, with a token that the new `stage-dns-token.sh` stages on the host only.
    - A raw-priority `prerouting` drop stops off-mesh traffic to the published port before Docker's DNAT.
    - `apply.sh` refuses a mesh bundle on a host that `prepare-host.sh` did not prepare for mesh, or without the token.
    - The committed accounts-host options move to mesh.
  - The decision (options A/B/C and the reason) is recorded on #468 and in an ADR 0054 amendment.
- **Decision owner:** Pouya (pyousefi). The standing authority (portal, 2026-12-11) covers the decision and the review, and the blanket go on approval blockers (portal, 2026-12-14) covers the approval.
- **Before discovery:** three independent claude-opus-5-5 code-reviewer passes (verjson-cli CLAUDE.md "review before push").
  - Pass 1 found that Docker's any-interface DNAT let a provider-segment neighbour reach Traefik on the mesh address. Fixed by the `prerouting` drop.
  - Passes 2 and 3 found no defects; their notes were applied.
- **Discovery** (`c5487d8`):
  - claude-opus-5-5: MERGE, with proposals P1-P6:
    - P1: host-preparation guard;
    - P2: NetBird's handling of forwarded traffic;
    - P3: backups;
    - P4: token preflight;
    - P5: egress;
    - P6: script messages.
  - claude-sonnet-5-5: CHANGES. F1 is a defect: the certificate-acquisition options and the token's real reach were under-recorded. F2-F6 are proposals.
  - deepseek-v4-pro: CHANGES, on retry. Its first call spent its whole output budget on reasoning and returned no report, so it is recorded as failed. On retry it claimed ARB-01, a wrong Cloudflare variable name, as a defect, and raised proposals ARB-02 (rollback token) and ARB-03 (preflight).
- **Chair dispositions** (head `7c71845`):
  - **F1:** the ADR now lists the certificate options and states the token's real reach (the whole zone, plus publicly trusted certificates for any name in it), with the trigger for CNAME delegation.
  - **ARB-01: not upheld.** In lego's source, `CF_DNS_API_TOKEN` is the alias of `CLOUDFLARE_DNS_API_TOKEN`, and `GetOrFile` reads `<name>_FILE` for both. The bundle now uses the provider's own name anyway.
  - **Guard (P1, F2, ARB-02):** `apply.sh` checks the loaded rule and the sysctl before the change lock. The rest of the mode-change and rollback directions are verjson-cli#480.
  - **Token preflight (P4, ARB-03):** the token must be a non-empty regular file that is not a symbolic link.
  - **F3:** propagation is checked through public resolvers.
  - **ADR text** covers interim rotation (F4), egress (P5), the enforcement layers and the canary fallback (F5, P2), and backups (P3).
  - **Comments** went to #414 and verjson-vpn-policy#28.
  - **Scripts and tests (P6, F6):** stage-dns-token.sh's messages are corrected, and a signal test and a CLI test were added.
- **Review before push on the fix delta:** pass 4 found one ADR wording defect, the renewal-lapse window. It was fixed.
- **arb-cli479-r1, round 1:** all three members accepted every candidate.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed with no blocking result from `prepare_review.py`:
  - `tests/secrets-access-*.test.ts`, 195 pass;
  - typecheck, eslint and prettier on the changed files;
  - shellcheck 0.12.0 at warning level, excluding SC2034, on every script rendered from the committed options;
  - the NEXT base-to-head check.
- **Not verified:** on-host behaviour, which is the host canary of the bootstrap sitting:
  - `nft -c` and the listing format of the new rule;
  - NetBird's handling of DNAT'd traffic;
  - `ip_nonlocal_bind` with docker.io 26;
  - certificate issuance.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 3750c77f3ec8cf9ca005c5f6d2aecd3b3cec12dd24222669c24f796a91bc8b03 (resolver-manifest-v1)
- binding_sha256: 40a15b911c1ab39e8b1d654a12bf202a2c25c759b671782f88f9bb98f5e4ab13 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@2e790efa8d12ab7aa68b7b92037434aaea186f02:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T21:06:23.546078+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T21:06:27.932991+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T21:06:29.871892+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-cli#479 MAY merge at exact head 7c71845f618827da8bc8637aa98dfe7721b7fcdc. Every discovery finding (claude-opus P1-P6; claude-sonnet F1-F6; deepseek-v4-pro ARB-01-ARB-03), recorded at c5487d8, and the code-reviewer passes' findings are resolved or dispositioned as C-1, C-2 and R-1..R-10 state, and the change c5487d8..7c71845 introduces no new defect
- **C-1:** Decision record (all three checked): the B3 ingress decision on #468 and the ADR 0054 amendment document options A (open), B (mesh-only) and C (allowlist per trip) with arguments for and against, choose B for its fit with verjson-docs ADR 0019's operator allowlist and ADR 0034's mesh boundary rather than speed, state the consequences, and cite the owner's standing authority verbatim
- **C-2:** Contract conformance (all three checked): ingress mesh requires meshAddress (IPv4, not publicAddress; refused with other modes), managementCidrs and identityProviderCidrs; Traefik is published as <meshAddress>:443:443 alone with no web entry point; management-only gates every public router but back-channel logout, which keeps identity-provider-only and logout-rate; the DNS token reaches Traefik alone, read-only, as a _FILE variable from <dataDir>/acme-dns; the input chain admits neither 80 nor 443 and a raw-priority prerouting chain drops TCP 443 to meshAddress off wt0 and lo; prepare-host.sh installs ip_nonlocal_bind before enabling Docker; stage-dns-token.sh reads stdin only, confines both directories, hard-links root 0400 and never replaces; bootstrap and open renders are unchanged but for their README
- **R-1:** Certificate options and the token's real reach (claude-sonnet F1 defect): the amendment now lists the certificate-acquisition options (token on host, chosen; operator-issued certificate; central issuance; CNAME delegation of _acme-challenge, with the trigger to adopt it before a second host or app uses the pattern or at #478's first rotation) and states the token's real reach, every verjson.com record and a publicly trusted certificate for any name in the zone, with why the IP filter and the end date are accepted for now
- **R-2:** Credential variable name (deepseek-v4-pro ARB-01, claimed defect, not upheld): lego's cloudflare provider reads CLOUDFLARE_DNS_API_TOKEN with CF_DNS_API_TOKEN as its alias, and getOneWithFallback calls GetOrFile, which reads <name>_FILE, for both (go-acme/lego platform/config/env/env.go, providers/dns/cloudflare/cloudflare.go), so CF_DNS_API_TOKEN_FILE worked; the bundle now uses the provider's own name CLOUDFLARE_DNS_API_TOKEN_FILE, cited in the ADR, and a test asserts it; reading it on a real host stays a canary item
- **R-3:** Host preparation guard (claude-opus P1, claude-sonnet F2, deepseek-v4-pro ARB-02): apply.sh refuses a mesh bundle, before the change lock and changing nothing, unless the loaded prerouting chain holds the rule dropping TCP 443 to meshAddress off wt0 and net.ipv4.ip_nonlocal_bind is 1, with behavioural tests (no chain, another address, sysctl off); rollbacks and the other directions of a mode change are verjson-cli#480, not blocking the first deployment, which runs prepare-host.sh from the mesh bundle
- **R-4:** Token preflight (claude-opus P4, deepseek-v4-pro ARB-03, claude-sonnet F6): apply.sh requires the token to be a non-empty regular file that is not a symbolic link, with a test for missing, empty and symlinked tokens and that the change lock is not taken
- **R-5:** Propagation resolvers (claude-sonnet F3): Traefik's DNS-01 challenge checks propagation through the public resolvers 1.1.1.1:53 and 8.8.8.8:53, so a mesh DNS answer never decides it; the rendered README says so and a test asserts the resolver list; the container-DNS canary stays
- **R-6:** Rotation and egress (claude-sonnet F4, claude-opus P5): the amendment gives the interim rotation until #478 lands (remove, stage-dns-token.sh, docker restart <stack>-traefik-1, check the certificate) and requires the host to call Cloudflare from 187.4.213.201 with no NetBird exit node, a provider address change meaning a new token; #478 is due before 2027-03-01
- **R-7:** Enforcement layers (claude-sonnet F5, claude-opus P2): the amendment states that peer traffic to meshAddress:443 is DNAT'd and forwarded past NetBird's input-hook ACL, that the boundaries relied on are peer reachability, the prerouting drop and Traefik's allowlist, that verjson-vpn-policy#28's TCP 443 rule is for reachability, not the port gate, and that the canary distinguishes 403 from a timeout with the fallback a route or network-resource rule; the same is commented on verjson-vpn-policy#28
- **R-8:** Backups (claude-opus P3): the amendment requires #414's H2 backups to exclude <dataDir>/acme-dns and a restore to stage a new token; commented on #414
- **R-9:** Script and test gaps (claude-opus P6, claude-sonnet F6): stage-dns-token.sh's failure text now distinguishes a run that failed before the hard link (run it again) from one that staged the token (do not), and its usage and refusal say exactly one line; a signal test covers staging cleanup and a CLI test covers --mesh-address; the fixed wt0 interface name stays, recorded as a consequence
- **R-10:** Review before push (verjson-cli CLAUDE.md): four independent claude-opus-5-5 code-reviewer passes ran before each push; pass 1 found the off-mesh DNAT reachability (fixed by the prerouting drop), passes 2 and 3 found none and their notes were applied, and pass 4 on the board's fix delta found one ADR wording defect (the renewal-lapse window), fixed

## Ballots

- **arb-cli479-r1, round 1** (revision 1, slate `f02b8343cf74a5a1cc5c8ff77ed7f7f73600b2fe558f085dd38d849d69049621`, head `7c71845`): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `cbee32e4ff2a6c3f43a1bc7d62e56a06dc517e9f124416f4a7c599167d2a71fa`, claude-sonnet `4e824afdf8df34e820677605b56a8c619109da9924e65085430901ef2a6f8346`, deepseek `2b4d61d202d830e42d6b95ef82220b207a66c74a84900d5b32a77f8b437ce05e`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls and 1 retry by counted members, 1 of them failed (deepseek-v4-pro's first discovery call returned no report; the retry is the report used);
- 3,153,046 input and 161,069 output tokens, as reported by the providers;
- 1,267 s of accounted call time;
- 15 actionable findings;
- no extension: the run approved in its first of two reserved rounds.

The four independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot, and deepseek-v4-pro read the same material inline. The inline discovery prompt was large, and deepseek-v4-pro's first call spent its whole output budget on reasoning. A one-line budget instruction on the retry produced a report. This is a member-invocation matter, not a contract change. The ballot round carried the lego source excerpts, which let every member check the disputed variable-name claim against source.

## Files (`/home/aiciv/arb-runs/accounts-b3/arb/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes (`review-r1-*`, `review-r1b-deepseek`), `snapshot/_arb_context/code-review-passes.md`, `cr4-report.md`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
