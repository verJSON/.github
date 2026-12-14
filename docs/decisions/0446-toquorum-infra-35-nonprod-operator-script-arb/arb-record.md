# ARB chair record — arb-infra-opscript-r9: toquorum-infra nonprod operator script (toquorum-infra#35)

- **Run ID:** `arb-infra-opscript-r9`, chained from `arb-infra-opscript-r1` through `-r8`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum-infra#35 at `8718f6338c6c8cee673370b8ca87bfccaba1bd4e` (base main `c9a15786dcb7094e9916a506d324951826e12026`). Discovery ran at `88c732c3e3710e8ecec7c5a88917190a4ccf41b7`.
- **Verdict: APPROVED.** toquorum-infra#35 may merge at exact head `8718f6338c6c8cee673370b8ca87bfccaba1bd4e`, subject to the delivery conditions below. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `cea3ec159029c96acfdbfa91136929e2569eed1db249e0ba5eadecd49a1b66fd` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum-infra#35":"8718f6338c6c8cee673370b8ca87bfccaba1bd4e"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12","R-13","R-14","R-15"],"ledger_slate_sha256":"cea3ec159029c96acfdbfa91136929e2569eed1db249e0ba5eadecd49a1b66fd","run_id":"arb-infra-opscript-r9","status":"APPROVED"}
```

- **Citation run id:** `arb-infra-opscript-r9`
- **Citation slate digest (SHA-256 of the fence body):** `3dd4aa99980033b7eddcfb46244a8b355d1c524f9018c50bbc7e18dfe1b39b60`
- **Ledger slate digest:** `cea3ec159029c96acfdbfa91136929e2569eed1db249e0ba5eadecd49a1b66fd`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum-infra#35 merge at its exact head? #35 (closes #34) adds `scripts/nonprod-apply-and-origin-secrets.sh` and `scripts/nonprod-preview-gate.cjs`. This is the reviewed operator script for toquorum#1009 step 7, which the team lead runs once as pouya@verjson.com, after toquorum#1010 is verified, at toquorum-infra#33's merge SHA. ADR 0004 records the decision.
- **Owner authority** (portal, relayed by the team lead), verbatim:
  - 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
  - 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Option record:** the team lead chose option (1), the reviewed script, over three alternatives:
  - (2) a short-lived `secretVersionAdder` credential;
  - (3) the manual toquorum#1015 DEPLOY.md runbook;
  - (3b) a split.

  ADR 0004 records the reasons and the departures from #1015 (toquorum#1017).
- **Packages token** (R-15): at the direction of the session's CTO agent, one step was added to this PR and board. It stores NPM_TOKEN in `verjson-packages-token`.
  - Owner decision, verbatim: Pouya (2026-12-14): "use NPM_TOKEN".
  - The team lead had advised against it, because NPM_TOKEN carries `admin:org` and `delete:packages`.
  - The options were NPM_TOKEN and a new `read:packages`-only token. The owner chose NPM_TOKEN and accepted the risk.
  - toquorum-infra#36 tracks the replacement.
- **Discovery** at `88c732c`: all three members returned CHANGES.
  - claude-opus: D1 (identity), D2 (option record), P1-P6.
  - claude-sonnet: F1 (identity), F2 (post-apply verification), F3 (option record), F4-F9.
  - deepseek-v4-pro: 001-006.
- **Chair process:**
  - Every finding was fixed or dispositioned (C-1, R-1..R-14).
  - Twenty-two independent claude-opus-5-5 reviewer passes ran, including sentence-by-sentence checks of ADR 0004 and the slate against the code (R-13).
  - Each round's dissent was adopted verbatim, or escalated at the round limit and decided under the standing authority, then re-balloted in a chained run at the new head.
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately; Infrastructure CI passed at every balloted head.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 51c39dade6deb57ae88e82f666e2a82575147c2d3c4564bc2178d3adcf21ad24 (resolver-manifest-v1)
- binding_sha256: 583f6a6c3bf578b50f51d5a12d7e876f044559909d8519fa65d39bfbf87300a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T19:13:31.172762+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T19:13:36.398091+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T19:13:38.654534+00:00; every call's API response `model`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum-infra#35 MAY merge at exact head 8718f6338c6c8cee673370b8ca87bfccaba1bd4e. Every discovery finding (claude-opus D1, D2, P1-P6; claude-sonnet F1-F9; deepseek-v4-pro 001-006), recorded at 88c732c, is resolved or dispositioned as C-1 and R-1..R-14 state, the packages-token step is as R-15 states, with the corrections adopted in arb-infra-opscript-r1 to -r8, and the change 88c732c..8718f63 introduces no new defect
- **C-1:** Direction (all three members): in --dry-run, nothing remote is written except the Pulumi backend lock, and the only local writes are gcp/node_modules, the npm cache, Pulumi's plugin and workspace state under ~/.pulumi, gcloud's logs and credential caches, possibly the checkout's .git/index (refreshed by git status), lk-secret's Infisical access-token cache (never NPM_TOKEN), and the plan's temporary directory (removed on exit), as ADR 0004 lists; the run re-executes in a verified allow-listed environment with an allow-listed gcloud configuration; the Cloudflare token stays inside verjson-exec's child and reaches only api.cloudflare.com; the run's key material stays in variables, pipes and process substitutions and is unset after use (the self-test's throwaway key is function-local); the plan the gate read is the plan applied; the CA is stored before the client pair is uploaded; #35 merging before #33 is correct
- **R-1:** Pulumi's identity bound to the operator (claude-opus D1, claude-sonnet F1, deepseek-v4-pro 002): the ADC token's identity is resolved at Google's tokeninfo endpoint with the token in the request body and must equal gcloud's active account (not a service account); the shared identity is printed, and on a mismatch the stop message names both; a mismatch stops the run before the preview; tests cover the mismatch and, with a sentinel ADC token, assert that the token appears in no recorded argument of any stubbed or wrapped tool (gcloud, pulumi, npm, verjson-exec, curl, node, openssl) and in no output, for a refused run and a full run
- **R-2:** Option record and departures (claude-opus D2, claude-sonnet F3 and F8): ADR 0004 now records (1) the script, chosen; (2) a short-lived secretVersionAdder credential, stated as not standing but adding a credential, sponsor and revocation for one use while the apply still needs the owner; (3) the owner following toquorum#1015's DEPLOY.md by hand, rejected for an ungated, hand-typed apply and key material on disk and in the clipboard; (3b) the script for the apply and the certificates by hand, rejected because key material is still on disk and in the clipboard during the certificate steps (its apply is gated); and the departures from #1015 (CA key discarded rather than kept offline, ECC Origin CA certificate through the API, rotation CA bundle), with toquorum#1017 to point DEPLOY.md at this script once #1015 merges; the PR body lists the same options and departures
- **R-3:** #33's secrets and grants are verified in GCP before any Cloudflare write (claude-sonnet F2): after the apply (or an empty preview), each of the seven nonprod-* secrets must exist and its live IAM policy (gcloud secrets get-iam-policy) must grant toquorum-vm secretAccessor with no condition, otherwise the run stops before an Origin CA certificate is issued; tests cover a missing secret (NOT_FOUND), another read failure (PERMISSION_DENIED), a readable policy without the binding and one with the binding only under a condition, each stopping before any Cloudflare POST; the bindings in the Pulumi state are checked by R-14, while the containers are checked only as live GCP secrets; a policy that cannot be parsed stops the run as unreadable
- **R-4:** PULUMI_EXPERIMENTAL for the preview (deepseek-v4-pro 003): ADR 0004 records that plans are still marked experimental in Pulumi 3.276; the script sets PULUMI_EXPERIMENTAL=true for the preview as well as the apply, so a CLI that requires the flag for --save-plan does not fail the run for lack of it (not covered by a test; the dry run exercises it)
- **R-5:** Key material and printf (deepseek-v4-pro 001): the keys reach pipes through printf, a bash builtin that starts no process and so exposes no argv; the script refuses to run unless printf is the builtin, and refuses any shell function defined when the clean run starts, so no function carried over by accident can replace it (a caller who deliberately shadows declare or type can defeat the check, as ADR 0004 records); ADR 0004 says so. In the tests, the wrapped openssl and node log their argv, and the full run asserts no private key or certificate appears in that trace; the printf check itself has no test
- **R-6:** TLS toolchain in the dry run (claude-opus P1): OpenSSL 3.x is required and an in-memory throwaway key, CA and certificate exercise key generation, CA and leaf signing, chain verification and the host check before any write, in the dry run too
- **R-7:** Cloudflare preflight limits (claude-sonnet F4, claude-opus P4): the dry run checks that verjson-exec passes standard input through; a failing Cloudflare write made through cf_call (the issue, upload and enable calls) names the needed scope whatever the error code, while a failing rollback revoke reports only the manual action; ADR 0004, and the non-permission failure message, say the dry run proves the token's read access only
- **R-8:** Gate tightening (claude-opus P2, claude-sonnet F6, deepseek-v4-pro 004 and 006): an update is allowed only to one of the three runtime-secret-nonprod-origin-* containers, must carry inputs in both its old and new state and keep them identical, must turn retainOnDelete from unset or false to true (any other old value is refused), and must report it and only it (an update reporting nothing is refused); a created resource may carry a key outside its expected inputs only if Pulumi lists it in __defaults and its value is empty (null, empty string, {}, []) or false, so a new container's labels are refused unless they are an empty default, and its replication, if present, must be plain automatic ({auto: {}}); an update must keep all inputs identical, so it cannot change them; tests cover these refusals
- **R-9:** Real-world shapes (claude-opus P3, claude-sonnet F5): the gate was exercised only against hand-made fixtures, and --plan only against a stub (the test checks that up receives the path the preview saved); a shape mismatch refuses in most cases (an update step without inputs is refused too), which is safe, and ends the session; ADR 0004 records that after the dry run and before the real run the operator records its gate output on toquorum#1009, and that a redacted real preview becomes a fixture in a follow-up
- **R-10:** Failure residue (claude-opus P5, claude-sonnet F9): rollback is best effort and prints any call that fails; it destroys rather than disables a rolled-back private-key or packages-token version; for a failure before the certificate work completes it also revokes the issued Origin CA certificate when Cloudflare returned a usable id for it, disables the other versions the run added except a CA kept because Cloudflare may already present its client certificate (R-12), and names any uploaded origin-pull certificate whose id it accepted, while a failure at the packages-token step rolls back only the token; the zone id and both certificate ids are validated whole before any use in a request path, the enable body or rollback, and a response without a usable id, like any failed Cloudflare write, stops the run with instructions to list and remove stray certificates by hand; ADR 0004 lists the two uncovered windows (a Secret Manager or Cloudflare write committed but its response lost) and how to clean up; npm reads no user or global config
- **R-11:** Rotation semantics (claude-opus P6, claude-sonnet F7): a --rotate run switches Cloudflare at once while the VM trusts the new CA only after the next deploy (a short nonprod gap, accepted); a rotation that had added versions and fails before its certificate work completes disables each version it added (best effort; a key version destroyed) except a kept CA, and one that fails at the packages-token step after adding its token version destroys only that version; in those cases, when every rollback call succeeds, the newest version of at least one secret is then unusable, so nonprod deploys stop at the render step until a successful rerun (fails closed); a rotation that fails before adding any version leaves the current versions in use, and one whose token write is refused before a version is added leaves the new certificate versions and any current token in use; a two-phase rotation is not built now because the first run is not a rotation and nonprod tolerates the gap; ADR 0004 records all three
- **R-12:** ca_committed is conservative (deepseek-v4-pro 005): it is set after the client upload and just before the PUT, so a local failure before the request leaves the CA enabled and the rerun uses --rotate, which carries it forward; recorded in ADR 0004
- **R-13:** Review passes before and after the first push: twenty-two independent claude-opus-5-5 reviewer passes. Passes 1-8, before the first push, found defects in ordering, here-strings, quota and identity leaks, gate looseness, partial writes and environment handling, each fixed. Pass 9 on the discovery-fix delta found an unvalidated certificate id (its fix was completed at this head: the id is now validated before rollback can use it), an unreachable origin-pull delete branch, an undocumented Cloudflare window and npm's global config. Pass 10 found two ADR wording gaps, fixed, and two items the tests show are not defects. Pass 11 found no defects. Passes 12 and 13 checked ADR 0004 and the scripts' comments against the code sentence by sentence; their wording mismatches are fixed, as are three code gaps: exported shell functions passing a pre-set re-exec flag and an update step without inputs passing the gate, both now tested, and a bash without compgen passing silently, fixed without a test. Pass 14 found no blocking defects and one comment inaccuracy, corrected. Pass 15 checked this slate against the code, tests and ADR; its findings are reflected in this slate, and two code gaps it found (a rejected certificate id reaching the rollback DELETE, and an unvalidated origin-pull id in the PUT body) are fixed with tests. Pass 16 re-checked the slate and found further wording gaps, reflected here, and three code gaps (an unvalidated zone id, a certificate id validated only up to a newline, and a retainOnDelete rule looser than ADR 0004), fixed with tests. Pass 17 found a certificate response without an id read as the id "undefined", fixed at this head with tests, and four wording gaps, reflected here and in ADR 0004. Pass 18 found no code defects and three wording gaps, one of which (a permission-refused write gave no clean-up hint) was closed in code with a test; all are reflected here and in ADR 0004. Pass 19 on the packages-token step found that a failing version listing let an enabled version pass without --rotate, fixed with a test. Pass 20 found that a certificate rotation would re-store NPM_TOKEN over a later replacement, fixed at this head with a separate --rotate-packages-token and tests, and wording gaps reflected here and in ADR 0004. Pass 21 found the rollback wording did not cover a failure at the packages-token step, and that --rotate-packages-token alone is refused once certificate versions exist; both are now stated in ADR 0004 and here, the latter pinned by a test. Pass 22 audited the slate against the code, tests and ADR and found one wording gap in R-11 (a failure at the packages-token step does not disable each secret it touched), adopted in this slate
- **R-14:** Gate residuals (claude-sonnet F6, raised again in round 1 by deepseek-v4-pro and claude-opus): a certificate binding's secretId may be Pulumi's unknown-value placeholder because #33 takes it from the container created in the same apply, so the gate cannot bound it; after the apply and before any Cloudflare write, the script therefore reads the stack state (pulumi stack export) and requires exactly one vm-reads-<id> SecretIamMember per runtime secret, for toquorum-vm, role secretAccessor, unconditional, resolved to toquorum-nonprod's secret <id>, and no other vm-reads-* SecretIamMember (at preview the gate refuses creating or changing any resource other than the three certificate secret containers and the seven vm-reads-<id> SecretIamMember bindings, so no other grant can be applied), otherwise the run stops before any certificate is issued; a stray grant is then already applied and the operator reviews and removes it before any rerun; tests cover a binding resolved to another project, to another secret in toquorum-nonprod or to another runtime secret, a conditional, duplicate or extra binding and an unreadable state; an update must keep its inputs identical to those in the prior Pulumi state, so it cannot change replication, labels or any other input. ADR 0004 records all of this
- **R-15:** Packages token (owner decision, added to this PR at the direction of the session's CTO agent): Pouya decided on 2026-12-14, verbatim, "use NPM_TOKEN", against the team lead's advice, which was given because NPM_TOKEN carries admin:org and delete:packages. The options were NPM_TOKEN and a new read:packages-only token. ADR 0004 and the PR body record the decision, both options and the accepted risk, and toquorum-infra#36 tracks the replacement. The script pipes lk-secret NPM_TOKEN through tr -d '\r\n' straight into gcloud secrets versions add verjson-packages-token --data-file=-, so the token is in no variable, file or argument and is never printed. Before any write, including in the dry run, the container must exist, its versions must be listable, and lk-secret must return a non-empty value (only its length is taken); with an enabled version the run is refused unless --rotate (which keeps the token, so a certificate rotation cannot undo #36) or --rotate-packages-token (which replaces it; once the certificate secrets hold enabled versions it must be combined with --rotate, which also rotates the certificates, and a test pins this) is passed. The token is written last, after the certificate work completes, so a failed certificate step never touches it. After the write, the stored version and the source are compared by SHA-256 through pipes; an empty or different version stops the run and rollback destroys it. Only the version number is printed. Tests cover the piped store without the newline, the token's absence from every recorded argument and output, a missing container, a failing version listing, an enabled version (refused, kept under --rotate, replaced under --rotate-packages-token), an unreadable or empty token, a read-back mismatch that destroys only the token, a failed certificate step that never writes it, and --rotate-packages-token alone refused once certificate versions exist

## Ballots

- **arb-infra-opscript-r1** (head `7e23176`, slate `b278e4018404ca0df7a9eb9fd5e6e128f23e103cbce6737bdf0dfb910be7b056`): claude-opus ACCEPT ×9, REVISE M-1, C-1, R-1, R-2, R-3, R-7; claude-sonnet ACCEPT ×15; deepseek ACCEPT ×13, REVISE M-1, R-8. Outcome: CHANGES_REQUESTED; corrections adopted, then a chained run.
  - Response SHA-256: claude-opus `6cef6fd509336581e025690a55ea9c240d34f734888c0c9baedc45134baeb3c1`, claude-sonnet `f6aeaa87980abd6a8ab6ae3cf7beb4abba6f7cf82de58680eb02e81b11491a5a`, deepseek `5fe348f4329dbd5d904b25e54335d8090163c560076212a2bce7610c91e8dddb`.
- **arb-infra-opscript-r2** (head `ab0ce4d`, slate `7943fe99a21e5e574c249740c9c3f2aab658d29fcf93514ecee4c04d46d64909`): claude-opus ACCEPT ×14, REVISE M-1, R-14; claude-sonnet ACCEPT ×16; deepseek ACCEPT ×16. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `cee6891e98a1ab014533de6a052f9322dc1d6e3a1de47b8a2bb313c2700fb77c`, claude-sonnet `5fdff06e81e5d406cf0345dde8bce2f4e52424cdc934165643a9b2e6a82169f1`, deepseek `b94f553a4d372a938fe6214236f446204f8156b53747b2163ab047afd21536c5`.
- **arb-infra-opscript-r3** (head `c24bcd3`, slate `0b2eb74e830523e70d9dfb11d7c0540d79103e6b21e9c789ec97dc28a125d4c7`): claude-opus ACCEPT ×15, REVISE M-1; claude-sonnet ACCEPT ×16; deepseek ACCEPT ×15, REVISE M-1. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `13cc62f3610199942a310c64b59a41856498a933890ddb4ab7704a6ec102d2ee`, claude-sonnet `20a75480535837912242022f20194b55f3033334a2ecd8e0e2e37434230f4775`, deepseek `5a08a099db373055d305527ab6c2a5c2b83313691b78ca769d9fabaeb8da887d`.
- **arb-infra-opscript-r4** (head `a1855a8`, slate `463485dc329e01d88c4d83e9a8b4be2c0b3e366069c5ec39ba1c29d702314417`): claude-opus ACCEPT ×15, REVISE M-1; claude-sonnet ACCEPT ×16; deepseek ACCEPT ×16. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `c997958572d5c6631abe771c707cf3f20a338aafb7f23543d4497bea0bb75e40`, claude-sonnet `de2ae62686d49600e958a37654d80ebcf8e035a066193313714a584ab2904546`, deepseek `c5427d7ea60dcaa3d7af3ad30835bbc4a35bd182b0b5f45e8c8494c11eeec4ad`.
- **arb-infra-opscript-r5** (head `0abda48`, slate `b88a9bd09c485edcdfd4fed2c9d10e282697360ebea5e3bc3f6fd9cf4b826c78`): claude-opus ACCEPT ×13, REVISE M-1, R-8, R-13; claude-sonnet ACCEPT ×16; deepseek ACCEPT ×12, REVISE M-1, R-1, R-6, R-9. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `6551d4020dd776d65649a562a74b0f5844ce5dfee75a1619245a9a6f44f705a0`, claude-sonnet `c1cdbd67cd9d64aac121f7b2bfc76e249522bf417d0c78b43461002b21c86a58`, deepseek `65ecb5898c23e01238403364762d4279237e23ad09cf83a665968710aa76e635`.
- **arb-infra-opscript-r6** (head `40fe9d7`, slate `fe9396131a85f071000e255c9b00f2c9f72ed2c1695872e7fb826f3f2969c3e9`): claude-opus ACCEPT ×14, REVISE M-1, R-11, R-13; claude-sonnet ACCEPT ×15, REVISE M-1, R-13; deepseek ACCEPT ×17. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `9a485aa333d4726ae0a47a05a6046ee0c6343535e85daf45462881ddb859518d`, claude-sonnet `10c2d892e631fd51b62d58c27bf643ee87b8664d25824709a00f306418af153c`, deepseek `2fc0ad5934a5d71030b0dc2cea8b2f651500ebc941f56960d7bce01cbfa89b9c`.
- **arb-infra-opscript-r7** (head `48ff0d6`, slate `72aaca6f8f8342952945680360b849c310ccd85942a08a614de4981516b970d4`): claude-opus ACCEPT ×15, REVISE M-1, R-11; claude-sonnet ACCEPT ×17; deepseek ACCEPT ×17. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `e0ee0da0b51d2d55e17e0ba1b27cfe58e3bba91e63a0155fb923f56b2e9d7a82`, claude-sonnet `ae499c9a23e24c1ee626e35071b5bd2a7cdacc8de64f2257cf5d90251bab4e33`, deepseek `48f273b79a82f852e18f6fc1dfb99c4dccd77901f8296bd903cf7b8d0ab9bc85`.
- **arb-infra-opscript-r8** (head `37c5ad7`, slate `0f4c29e8b26931b1a75726b32fc922a4d756a530fe9c78d3feb66de7758a229c`): claude-opus ACCEPT ×17; claude-sonnet ACCEPT ×17; deepseek ACCEPT ×15, REVISE M-1, R-11. Outcome: escalated at the round limit; the correction was adopted under standing authority, then a chained run.
  - Response SHA-256: claude-opus `a3b5585c549ede098280f5b4c0b8fab50ba1d3e0cc51f7f931d68a23e09933a7`, claude-sonnet `4f7a7dd3ba993326728a1e2ecdd595601b44c10383c661e39f05a6d3725b1697`, deepseek `d99f7f442533618528032113259672990eadb3e8484e02b9c6410e4aa759aa5e`.
- **arb-infra-opscript-r9** (head `8718f63`, slate `cea3ec159029c96acfdbfa91136929e2569eed1db249e0ba5eadecd49a1b66fd`): claude-opus ACCEPT ×17; claude-sonnet ACCEPT ×17; deepseek ACCEPT ×17. Outcome: APPROVED.
  - Response SHA-256: claude-opus `4df9f20827254b87ca0d1724771426a1c79a06b127b6a5d63b57b86fba5bf08c`, claude-sonnet `818e9a6b89e64010a720c387bb602eb6f1720a0b94d70bb0533ea3ea9308839d`, deepseek `7b0954f958cbb278ecbf5c9d659490928335bf2439a05f194389b84b651ab9eb`.

- **Failed call:** in arb-infra-opscript-r1, claude-opus's first ballot put prose before the JSON. It is recorded as `malformed_ballot`, and its re-request is a `retry`.
- **Dissent records:**
  - Every REVISE is recorded in its run's RUN.sqlite. In r1 they were `adopted`; from r2 onward they were `escalated` at each round limit.
  - Each escalation names the decision owner, lists the options with the recommendation, and quotes the standing authority verbatim.
- **Discarded states:** the r5 and r6 states were each initialised once before the head they had to pin was final: r5 from a failed slate build, r6 before the packages-token step was added. No ballot was requested or recorded under either. Each was set aside (`RUN.sqlite.discarded`, with a note) and the same reserved round re-initialised.

## Delivery conditions

1. **#35 merges before toquorum-infra#33.** The run's commit, #33's merge, must contain the script. Both change `NEXT.md`, so #33 is rebased after #35 merges and needs a scoped delta round for its new head before its held merge.
2. **toquorum-infra#33 and toquorum#1015 stay held** until STATUS.md records a successful production deploy under "## toquorum#1010 prod release".
3. **The operator runs `--dry-run` first**, at #33's merge SHA, on this host. Before the real run, the gate output is recorded on toquorum#1009 (R-9).
4. **toquorum-infra#36** replaces NPM_TOKEN with a `read:packages`-only token. **toquorum#1017** points DEPLOY.md at the script once #1015 merges.

## Process accounting

The decision's log covers all nine runs:
- 30 substantive calls by counted members, 1 retry and 1 failed call;
- 6,332,873 input and 406,392 output tokens, as reported by the providers;
- 3,377 s of accounted call time;
- 50 actionable findings;
- 10 rounds reserved across 9 runs, with eight `extend` entries, each quoting the standing authority.

The log does not include the independent reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

One finding.
- **The problem:** from r3 onward, every dissent was slate or ADR wording that lagged the code by one sentence. Each one cost a full chained run.
- **What worked:** a sentence-by-sentence audit of the slate and the ADR against the code, tests and ADR before balloting (passes 15-22). It also found five small code gaps.
- **Proposal** (for the board tooling, not adopted here): a pre-ballot accuracy audit becomes a standard step whenever a slate restates code behaviour.

## Files (`/home/aiciv/arb-runs/cto-editor/op-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`, `extend*.json`
- Discovery and reviewer passes: `disc-*`, `cr*-report.md`, `cr*-slate.md`
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `r2/` … `r9/`, `packet*.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts and ballots
- Results: `submit-r1.json`, `r*/submit.json`, `r9/validate.json`, each run's `RUN.sqlite`, `citation-digest.txt`
- This record.
