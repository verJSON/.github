# ARB chair record — arb-docs97-r2: Accounts app owner-bootstrap guide (verjson-docs#97)

- **Run ID:** `arb-docs97-r2`.
- **Date:** 2026-12-13 (UTC)
- **Subject head:** verjson-docs#97 at `ea17609f8ff70f3605a6a6cab2f2768c85d2ae9c` (base main `6603a62063703c3d862d15bb9f17ad40605208cb`); discovery ran at `1d2d336f6bbb4b8be07728bd6f45ba93b3ea840b`.
- **Verdict: APPROVED. verjson-docs#97 may merge at exact head `ea17609f8ff70f3605a6a6cab2f2768c85d2ae9c`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `f77956f4f235961284ced315f7235d509abed69c108e6801edb04e838fc3d751` (ledger v3, revision 1, round 1 of 1; chained from arb-docs97-r1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#97":"ea17609f8ff70f3605a6a6cab2f2768c85d2ae9c"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"f77956f4f235961284ced315f7235d509abed69c108e6801edb04e838fc3d751","run_id":"arb-docs97-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-docs97-r2`
- **Citation slate digest (SHA-256 of the fence body):** `a22d9f0734a16cb58baadac28f613e88bf2fb03cbd2fd8b7d82c24088412d995`
- **Ledger slate digest:** `f77956f4f235961284ced315f7235d509abed69c108e6801edb04e838fc3d751`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-docs#97 (closes #96: `guides/bootstrap-the-accounts-app/`, the owner's one-time bootstrap so that verjson-access at `accounts.verjson.com` creates every later identity through a signed plan) merge at the exact head above?
- **Authority:** owner direction "continue with the accounts onboarding and offboarding app goal" (portal, 2026-12-13); the decision owner's standing authority (portal, 2026-12-11) quoted verbatim in the extension below.
- **Discovery (run arb-docs97-r1, at 1d2d336):** all three verified members returned CHANGES: claude-opus-5-5 D1–D5 and P1–P7, claude-sonnet-5-5 D1–D7 and P1–P4, deepseek-v4-pro D1–D7 (among them: deployment order, an unverified trust root, `ssh-ed25519`-only signer keys, one state directory and the missing host-side CLI runner, an unverified logout-token profile, Workspace token handling). The chair verified each against the sources, rewrote the guide (af3b7a6) and filed verjson-cli#470 (host-side CLI runner).
- **arb-docs97-r1 round 1 (af3b7a6, slate 642276867c53…):** claude-sonnet-5-5 and deepseek-v4-pro ACCEPT all 12 candidates; claude-opus-5-5 REVISE M-1, R-2 (deployed trust root and policy not tied to the owner's checked copies), R-6 (token block left the assertion on disk when pasted, changed the shell, could empty the host token; uncited paths) and R-11 (reconciler untracked). All four corrections were adopted at ea17609, and verjson-access#76 was filed.
- **Extension:** one round, recorded in the run accounting, authorized by the decision owner's standing authority (portal, 2026-12-11), verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Gap issues filed with options and recommendations:** verjson-access#74 (Keycloak service clients for sponsored agents), #75 (Workspace token source without keys), #76 (account-data reconciler); verjson-cli#468 (ingress while the owner travels; format-2 image pin), #469 (agent host access without per-host users), #470 (host-side CLI runner).
- **Chair checks at the head:** `npm test` and the NEXT base-to-head check pass; the citation packet check passes; the policy template validates against verjson-access policy format 2 and the verjson-access CLI at 50dcfd0 signs, accepts and plans it; the B6 block passes `bash -n` and its host-side write was simulated. Console labels, Google `sign-jwt` delegation and Keycloak's logout-token profile are unverified and labelled so in the guide.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 6603a62063703c3d862d15bb9f17ad40605208cb
- manifest_sha256: 6deab73bce64928d6280de3009472552ddda1c58f1e5b273ed175deb6f3b9b5d (resolver-manifest-v1)
- binding_sha256: b93d2147da6918f017a352675c5934201d13d3743d998103de9d4cbef2aa7852 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@4c618cccfe5188ca037f71cb1a76d39885ddecd5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@6603a62063703c3d862d15bb9f17ad40605208cb:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T18:42:25.680963+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T18:42:29.528278+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T18:42:22.487968+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#97 MAY merge at exact head ea17609f8ff70f3605a6a6cab2f2768c85d2ae9c. Every discovery finding (claude-opus D1-D5, P1-P7; claude-sonnet D1-D7, P1-P4; deepseek-v4-pro D1-D7), recorded at 1d2d336, and claude-opus's round 1 corrections to M-1, R-2, R-6 and R-11 (made at this head), are resolved or dispositioned as C-1 and R-1..R-11 state, and the change 1d2d336..ea17609 introduces no new defect
- **C-1:** Direction and conformance (all three confirmed): the guide lists only owner steps the app cannot do for itself; provider administration stays human and no standing admin credential is created (ADR 0035): the Workspace service account has no key and its token is minted per apply from the owner's login; the host holds no registry credential (verjson-cli ADR 0054 decision 5); agents get no host access (#469 option B); the first-policy template, with placeholders filled by test values, validates against verjson-access schemas/access/v2/policy.schema.json and the verjson-access CLI at 50dcfd0 signs, accepts it (solo-operator marking) and plans join p-0100 up to the connector credential read
- **R-1:** Order (claude-opus D1, D2; claude-sonnet D1; deepseek-v4-pro D3, D7): the ingress decision is B3, before anything is deployed, and each choice is a reviewed verjson-cli change merged before B8; B8 runs the rendered first-deployment steps 3, 4, 5, 6, 7 and 8 in order, with step 1 (DNS) in B3 and step 2 (identity provider) in B4, the image-ID read is a prerequisite, and the old 1-then-3 numbering is gone
- **R-2:** Trust root (claude-sonnet D2; deepseek-v4-pro D2; claude-opus P4): B2 names the producer (Lightkeeper drafts trust.json from the B1 public key), shows its content, and has the owner check on their own machine that jq -r '.fingerprints[]' prints exactly their ssh-keygen -lf fingerprint and required is 1 before B7 and B8 use it, and B8 deploys exactly the checked trust.json and the signed policy.json: the owner puts their own B2-checked trust.json, reviewed policy.json and policy.sig into the bundle and, before copying, repeats the B2 jq check on the bundle's trust.json and re-runs policy-sign on the bundle's policy.json, which must print the digest they signed (claude-opus round 1 correction)
- **R-3:** Key type (deepseek-v4-pro D1): policy format 2's signers.publicKey pattern and verjson-access's key decoder accept only ssh-ed25519, so B1 asks for a dedicated ed25519 key with a passphrase and says a hardware-backed sk-ssh-ed25519 key cannot sign yet
- **R-4:** One state directory (claude-opus D3, D4; claude-sonnet D3): every lifecycle command runs on verjson-accounts-1 against its one state directory, so the server shows every action and no record forks; because the bundle has no network-capable CLI runner, the first onboarding waits for verjson-cli#470 (filed with its contract); the owner runs host commands and Lightkeeper only prepares them; the CLI-before-server claim is removed; the commands are join p-0999 / join p-0100, the verified CLI form
- **R-5:** Logout-token profile (claude-sonnet D5; deepseek-v4-pro D5): the first policy omits server.oidc.logoutTokenProfile, whose values come from the ADR 0007 canary on the running server; the guide states the consequence (503 on back-channel logout, sessions can outlive a Keycloak logout until expiry) and that a later signed version adds it
- **R-6:** Workspace token handling (claude-sonnet D7; deepseek-v4-pro D6; claude-opus P2): B5 enables the IAM Service Account Credentials API; B6 runs in its own bash -euo pipefail heredoc (so no setting persists in the owner's shell and the EXIT trap removes the claims and signed assertion when the block ends, on success or failure) with umask 077 in a mktemp directory, keeps the signed assertion off the command line, pipes the token straight to the accounts host where the remote side refuses an empty token before an atomic write as root:1000 0440 in the credentials directory (host /srv/verjson-access/credentials, container /run/secrets/access, cited to verjson-cli src/secrets/access/contract.ts and the rendered README; the path the policy names), removed after the apply, and never sent to an agent's host (claude-opus round 1 correction)
- **R-7:** Honest scope (claude-sonnet D4; claude-opus P6): the onboarding section says it creates the Workspace group address only, that Lightkeeper has no Keycloak client until verjson-access#74 and none is created by hand meanwhile, and the disposable-identity canary is numbered step 1 before join p-0100
- **R-8:** Ingress choices are complete (deepseek-v4-pro D4; claude-sonnet P2): B3 lists, for mesh-only, the bundle change it needs (ACME DNS challenge, a scoped Cloudflare DNS token or operator-issued certificate, NetBird DNS, Keycloak's back-channel route) and, for open, setting ingress open with its accepted-risk end date; the DNS gate applies to public-address choices
- **R-9:** Keycloak steps and the client secret (claude-sonnet D6, P3; claude-opus P1, P5): the dedicated scope is reached through the client's Client scopes tab; the owner's user must have the verified email pouya@verjson.com; the secret is regenerated at deployment and read at a hidden prompt into initialize.sh over the mesh (no sudo-without-tty, no file), and the old copy on verjson-secret-1 is deleted, since ADR 0054 decision 1 keeps the accounts host sharing no credential with the secrets host
- **R-10:** Delegation power (claude-opus P3): B5 states that Token Creator lets its holder mint a token as any domain user within the scopes, that as the super administrator the group scope can change any group, that Token Creator stays on the owner alone, and that the delegation entry is removed if unused
- **R-11:** References and mechanics (claude-opus D5, P4, P5, P7; claude-sonnet P3, P4): the #46 row says the reconciler is outside this app as verjson-access#46 states and links the tracking issue filed for it, verjson-access#76 (claude-opus round 1 correction); the mesh address 100.119.30.128 is cited to #414 and OpenSSH over the mesh is marked interim (NetBird SSH with SSO is disabled on this host; #469's target); B7 gives the exact sign command (message after 'sign: ', no trailing newline) and B8 copies the bundle root-owned 0700; the guides index has no blank line before the new entry. Not adopted: claude-sonnet P1 (CLI-only path) is moot after R-4; the commit trailer follows the runtime-supplied identity

## Ballots

- arb-docs97-r1 round 1 at af3b7a6 (slate 642276867c53…): claude-sonnet ACCEPT ×12, deepseek ACCEPT ×12, claude-opus ACCEPT ×8 and REVISE M-1, R-2, R-6, R-11 (adopted at ea17609).
- arb-docs97-r2: claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13. Recorded response SHA-256: claude-opus `7a6dd1be39e47385023c41267aec67088156cb59b06c416d05b24e2e8fd51821`, claude-sonnet `f2188b63b69ecd7dfb1d8c64c39cf30fcc2b30cdec30e742550f590d7f4a70fe`, deepseek `8027fb60fd2ca5980b52116a242d5071d41c7daad187fcfd731a4b7af810d272`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 1,872,107 input and 120,355 output; 1,033 s of accounted call time; 33 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/accounts-app/r2/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
