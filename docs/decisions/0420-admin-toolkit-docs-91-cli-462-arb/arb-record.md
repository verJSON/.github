# ARB chair record — arb-admin-toolkit-r6: on-demand admin credentials (verjson-docs#91, verjson-cli#462)

- **Run ID:** `arb-admin-toolkit-r6`.
- **Date:** 2026-12-12 (UTC)
- **Subject heads:** verjson-docs#91 at `1c4f311c1bba705b63c7d130a2167fb82bd77497` (base main `04d4f91120e5cb3eaa7b0493667e961023631f68`) and verjson-cli#462 at `65cd79c4fe09d004a1b7a7707d8a22d40bebffb4` (base main `99223a7beeff171b207906a200b406d6dbb530cb`); discovery ran at verjson-docs `506ab8f993e4c897081b754820eeb4f5f0c558b1` and verjson-cli `fdac36543546763ebde1188a9ddc88dbbfc07907`.
- **Verdict: APPROVED. verjson-docs#91 may merge at exact head `1c4f311c1bba705b63c7d130a2167fb82bd77497` and verjson-cli#462 at exact head `65cd79c4fe09d004a1b7a7707d8a22d40bebffb4`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `29f61df24d17a241e1e5aa9d48d36572a738dd3ca90495d4e3e321578b053085` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-cli#462":"65cd79c4fe09d004a1b7a7707d8a22d40bebffb4","verJSON/verjson-docs#91":"1c4f311c1bba705b63c7d130a2167fb82bd77497"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"29f61df24d17a241e1e5aa9d48d36572a738dd3ca90495d4e3e321578b053085","run_id":"arb-admin-toolkit-r6","status":"APPROVED"}
```

- **Citation run id:** `arb-admin-toolkit-r6`
- **Citation slate digest (SHA-256 of the fence body):** `19587c446c553fd5ee7713345c76292da85be3d42aee1cfd1ffc26d5fcc70b49`
- **Ledger slate digest:** `29f61df24d17a241e1e5aa9d48d36572a738dd3ca90495d4e3e321578b053085`

## Charter and process

- **Question:** may verjson-docs#91 and verjson-cli#462 merge at their exact heads under verJSON/.github ADR 0271? #91 adds ecosystem ADR 0035 (admin access is obtained on demand from a broker, never held as standing credentials), its guide with the owner's click-level setup list, and the `credentials` row in ADR 0032's domain table. #462 adds the interim kit (verjson-cli ADR 0056): `install-tools.sh` (pinned, SHA-256-verified, sudo-free installs of gh, glab, hcloud, doctl, gcloud, netbird, bao, pulumi, kubectl and jq), `verjson-exec` (per-call credential injection over the interim Infisical broker, GitHub App and GCP WIF minting, a hash-chained audit log), the `credentials` v1 schemas and tests.
- **Decision owner:** Pouya (pyousefi), who requested the work on 2026-12-12 (portal). The owner's standing authority of 2026-12-11 makes independent adversarial review stand in for the owner's approval and ratification, and covers the escalations below, quoted verbatim where each was recorded: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (verjson-docs `506ab8f`, verjson-cli `fdac365`, before the PRs were opened): all three verified members returned CHANGES_REQUESTED. deepseek-v4-pro's first call returned an empty result after spending its whole 65,536-token output budget on reasoning; it was recorded as a failed call and re-requested with a budget note. Findings, all fixed in the first correction (verjson-docs `d823c3a`, verjson-cli `4b2cf63`):
  - jq's `$` matched before a trailing line break, so the script's profile check disagreed with the schema;
  - minted GitHub tokens stayed live on failure paths, and a stale audit lock could make every call mint without a record;
  - a denylist environment, and configuration redirected for only five tools;
  - no `Content-Type` on the GitHub request, optional GitHub permissions, the Keycloak client authenticator unstated;
  - zip and tar link handling only after extraction, and no installer bash guard;
  - phase-0 overclaims: Infisical audit, rotation and trusted IPs; root keys fetched to the host; tenant and access labels; offboarding; retirement of the old 30-day token; status wording; guide steps.
- **Chain.** Each run below ended at its round limit with every dissent a reproduced defect with a correction. Each time the chair recorded the escalation to the decision owner, chose to extend by one round under the standing authority, and documented the options: (a) a chained run at a corrected head (chosen each time); (b) publish the dissent and stop without merging; (c) merge over the dissent. Reason: (c) would publish a false guarantee and (b) would withhold a fix that was ready. The accounting log records each extension.
  - `arb-admin-toolkit-r1` (slate `0e42c995e7a81bbb07f3c08ac7cfff0b091761604aa49f71721c24781e3e30b9`, docs `88fb9dd` / cli `949c59b`): CHANGES_REQUESTED (round 1 of 2; round 2 not used because the corrected heads changed the charter's pins). every member ACCEPT C-1, R-1, R-4, R-7, R-8; claude-opus REVISE M-1 (stray `.config` file), R-2 (unwritable log file caught after requests; PID-less lock), R-3 (refusal wording), R-5 (dangling links); claude-sonnet REVISE M-1, R-3 (allowlist names at line ends dropped); deepseek-v4-pro REVISE M-1, R-2, R-3 (no invalid-name filter without `env -0`), R-5 (GNU `readlink -f`), R-6 (broker-log claim, 'fresh credentials').
  - `arb-admin-toolkit-r2` (slate `1644278c09ba9ba9241c08f6397a760150be0146820522a871d45e7beac45b09`, docs `1c4f311` / cli `56dbde3`): ESCALATE. claude-sonnet and deepseek-v4-pro ACCEPT all; claude-opus REVISE R-5 and M-1 (`resolve()` left a final `..` unresolved).
  - `arb-admin-toolkit-r3` (slate `dc831f4d5b67955d00484be3a6661ea252a62f856249b1a32b73d05bc2591861`, docs `1c4f311` / cli `7668444`): ESCALATE. claude-sonnet and deepseek-v4-pro ACCEPT all; claude-opus REVISE R-5 and M-1 (links checked at the extraction path; re-entry by the tree's name).
  - `arb-admin-toolkit-r4` (slate `3e9dba8a18f09b2fc2efcb1e0d90afa722e4e57fcd57cf36e357dcefc3d3c074`, docs `1c4f311` / cli `db30a54`): ESCALATE. claude-sonnet and deepseek-v4-pro ACCEPT all; claude-opus REVISE R-5 and M-1 (a newline in a target hid a climb).
  - `arb-admin-toolkit-r5` (slate `c4148c2ed60160daf263c70ae3d4745b9c40360530df7f226a987596aacb6b8b`, docs `1c4f311` / cli `84e2154`): ESCALATE. every member ACCEPT C-1, R-1 to R-4, R-6 to R-8; all three REVISE R-5 and M-1 (owner-name spoofing and `./` aliasing in the tar pre-scan; a second strip cutting a trailing `x`; targets checked for control characters only after extraction).
  - `arb-admin-toolkit-r6` (slate `29f61df24d17a241e1e5aa9d48d36572a738dd3ca90495d4e3e321578b053085`, docs `1c4f311` / cli `65cd79c`): APPROVED; all three members accepted all ten candidates.
- **Corrections after round 1** (verjson-cli only; verjson-docs `1c4f311` merges main, with ADR 0034, and aligns with it):
  - `56dbde3`: stray `.config` removed; audit-log appendability checked before any request; PID-less locks taken over; one-line allowlist with a `python3` fallback where `env` has no `-0`; dangling links resolved with `cd -P`; ADR and guide wording;
  - `7668444`: a final `.` or `..` resolved as a directory;
  - `db30a54`: a `..` that follows a link component refused, so the check does not depend on where the tree sits;
  - `84e2154`: backslashes and control characters refused in names and targets; special files refused; extracted directories made readable before the checks; extraction failures reported;
  - `65cd79c`: numeric-owner listing, canonical name comparison, pre-extraction target checks, and only the marker newline stripped after `readlink`.
  Each fix has a test that the chair saw fail with the fix removed.
- **Chair checks** (trusted runner, Node 26.13.1, shellcheck 0.12.0, at the approved heads). All passed:
  - verjson-cli `tests/admin-credential-kit.test.ts` 21/21;
  - verjson-cli `npm run build`, typecheck, lint, the ADR index check, the changelog contract, and NEXT base-to-head;
  - verjson-docs `npm test` and NEXT base-to-head;
  - all ten real tools installed for linux-x64 from the vendor URLs, and `--check` reported each one ok.
  - At the discovery head, `verjson-exec` fetched a real secret from the live Infisical broker into a child and revoked the broker token; the revoked token then returned 401. This was not re-run, because the later `/admin/<tenant>` path rule excludes the legacy project.
  No minting source (GitHub App, WIF pool) exists yet. Each one's first live use is its acceptance test.
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** not attested by this board. The merge gate's exact-head checks apply separately. Full GitHub CI succeeded at the earlier verjson-cli head `949c59b` and at every verjson-docs head.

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
| claude-opus | Claude Code general-purpose subagent pinned to the model | claude-opus-5-5 (`discover_providers.py` probe 2026-12-12T19:35:38.130317+00:00 served_model from response metadata; each reply states its model ID) | yes |
| claude-sonnet | Claude Code general-purpose subagent pinned to the model | claude-sonnet-5-5 (probe 2026-12-12T19:35:43.120468+00:00; each reply states its model ID) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-12T19:35:31.543592+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#91 MAY merge at exact head 1c4f311c1bba705b63c7d130a2167fb82bd77497 and verJSON/verjson-cli#462 MAY merge at exact head 65cd79c4fe09d004a1b7a7707d8a22d40bebffb4. Every discovery finding (claude-opus D1-D4, P1-P8; claude-sonnet D1-D9, P1-P12; deepseek-v4-pro ARB-001 to ARB-007), recorded at docs 506ab8f and cli fdac365, is resolved or dispositioned as C-1 and R-1..R-8 state, the round-1 ballots' corrections (the stray .config file removed; R-2, R-3, R-5 and R-6 as revised) and the corrections to R-5 from arb-admin-toolkit-r2 to -r5 are made at these heads, and the changes since discovery introduce no new defect
- **C-1:** Design (ADR 0035, implementing the direction given to the owner): standing access is replaced by on-demand access; OpenBao (ADR 0020) is the target broker and Infisical the interim one, with one project and one machine identity per principal and tenant; onboarding grants a verjson-access role mapped to OpenBao identity groups and policies; `verjson exec` lives in verjson-cli (single CLI, ADR 0023 boundary) with broker functions in @verjson/secrets and audit through @verjson/observability; ADR 0032 gains the credentials domain owned by verjson-cli; per-tool choices (GitHub App per organization, client organizations installed by their own owners; GCP WIF without service-account keys; brokered, expiring, rotated tokens where providers cannot mint) with options and risks tabled; bootstrap-identity options; four phases
- **R-1:** Profile check parity (claude-opus D4, claude-sonnet D2): every jq pattern in verjson-exec's PROFILE_CHECK is anchored with \A and \z through one helper, so a trailing or leading line break is refused as the schema refuses it; the parity test runs 35 documents, including trailing line breaks in tenant, principal, sponsor, profile name, variable, secret name, installation and broker URL, and treats only the two documented consumer rules (unique variables, secret paths under /admin/<tenant>) as shell-only refusals
- **R-2:** Minted-token lifecycle (claude-sonnet D1, deepseek ARB-005, claude-opus P2): every minted GitHub token is kept by credential index and revoked on deny, on the EXIT trap and at release, with its outcome recorded on the record; before any request the audit log is locked, checked to be appendable and released, so an unwritable log directory or file, or a live lock, stops the call before any request; a lock whose PID is gone, or that never got a PID, is taken over; a failed issued record becomes a denial that revokes (round 1: claude-opus and deepseek-v4-pro REVISE, fixed)
- **R-3:** Child environment and configuration (claude-opus D3/P1, claude-sonnet D6/P6): the child keeps only an allowlist (PATH, HOME, locale, terminal, CA bundles), keepEnvironment and injected variables, enumerated with env -0, or python3 where env lacks -0, so names bash cannot hold are dropped too, and refused when neither exists; every allowlisted name is kept, including those that ended a line of the allowlist at round 1 (TMPDIR, SSL_CERT_DIR); XDG_CONFIG_HOME, GH_CONFIG_DIR, GLAB_CONFIG_DIR, CLOUDSDK_CONFIG, HCLOUD_CONFIG, DOCKER_CONFIG, KUBECONFIG and NPM_CONFIG_USERCONFIG point into the per-call directory; pulumi, docker, npm, kubectl config and cf logins are refused as well; ADR 0035, the guide and the kit README say what stays readable in HOME, and that login commands are refused only when invoked directly (executable name and first two arguments), as a guard against mistakes, not enforcement; SIGTERM is forwarded, the status returned and the directory removed; tests run the allowlist with env -0 and with the python3 fallback (round 1: all three members REVISE, fixed)
- **R-4:** Provider requests (deepseek ARB-001, ARB-002, ARB-003): the GitHub installation-token request sends Content-Type: application/json and the fake refuses it otherwise; every GitHub source must name permissions (schema and shell), and a read profile may name only read; the guide keeps Keycloak's Client Id and Secret authenticator, which accepts the secret in the form body the kit sends; first live use of each minted source remains its acceptance test (stated in ADR 0035 and ADR 0056)
- **R-5:** Installer safety (deepseek ARB-004, claude-opus P5, claude-sonnet D7, P1-P3): bash 4.4 guard with macOS guidance; one installer per tools home (lock with stale takeover); before extraction a tar is refused, from a listing with numeric owners and names compared in canonical form, for links pointing out of the archive or whose targets hold a backslash or a control character and for any member under a link, and a zip for any symlink; after extraction every link, dangling or not, must resolve inside the tool, resolved with cd -P and plain readlink (no GNU readlink -f), a path naming a directory (including one ending in . or ..) being resolved whole, and a target whose '..' follows a component that is itself a link refused, so the result does not depend on where the tree is checked or installed; member names holding a backslash or a control character are refused before and after extraction and link targets read in full (only the marker newline stripped), as are members that are not files, directories or links, and every extracted directory is made readable before the checks so none can hide a link; --check compares a managed install's recorded digest with the pin; curl -q; tests cover zip trees, archive-root trees, the chained write-through link, a dangling escaping link, links ending in d/.., d/../ and d/../. through d -> ., links re-entering by the tree's name (d/../pkg/bin/x, d/../pkg, and d/../x/bin/x for an archive-root tree), a link hiding a climb after a newline, a backslash name, a FIFO, a link inside a mode-0 directory, an aliased link name (pkg/./d), a spoofed owner name, a backslash target, and legitimate targets ending in x or named ..x, each failing without its fix, and --install-exec; all ten real tools still install (r1: claude-opus and deepseek-v4-pro REVISE; r2 to r4: claude-opus REVISE; r5: all three REVISE; all fixed)
- **R-6:** Phase-0 honesty and guide safety (claude-opus D1/D2/P7/P8, claude-sonnet D3/D4/D5/D8/D9, deepseek ARB-006/ARB-007): ADR 0035 states that the Infisical edition keeps no audit log and rotates nothing, that trusted IPs are unverified for it, that read and write share a tenant project, that minting fetches the App key and OIDC client secret to the host so offboarding rotates them, that tenant and access are declared labels, and that background descendants outlive the call; clients are told of the key exposure; the status says the archived board record ratifies it and that phase 0 does not depend on Proposed ADR 0020; the guide uses one-view Vaultwarden Sends and hidden input, revokes the old 30-day token with a 401 check, makes offboarding a manual rotation step, offers GitHub App manager instead of organization owner, marks the GitLab tier, names verjson-vpn-policy's NetBird variables, and follows accepted ADR 0034 (no second NetBird client on a person's device); the broker's audit device is said to hold only from phase 1, and the guide says each call fetches or mints its credentials (round 1: deepseek-v4-pro REVISE, fixed)
- **R-7:** Hardening adopted from proposals (claude-opus P3/P4, claude-sonnet P4/P5/P7/P8/P9): xtrace and verbose are cleared at start; the profiles file must not be writable by others; a value with a line break is replaced by a marker that http() refuses to send; tokens are checked as one printable word before use; verjson-exec's own failures exit 125; profiles may name a per-tenant broker identity; the issuance schema requires revocation outcomes on release, forbids them on issue, and requires each source's identifying fields; curl's reading of quoted fields is tested with real curl
- **R-8:** Deferred with reasons: scheduled re-verification of every tools.lock artifact, since the chair exercised only linux-x64 (claude-sonnet P11) is verjson-cli#463; the devbox --gh-auth path superseded by ADR 0035 is verjson-cli-cloud#644; descendants keeping their environment and stored secrets readable by a principal with project access are documented phase-0 limits removed by phases 1 to 3, because process-group isolation breaks interactive CLIs and the broker cannot split access before OpenBao; an audit line left unterminated by a crash is reported by --verify-audit rather than repaired

## Ballots

- arb-admin-toolkit-r1: CHANGES_REQUESTED (round 1 of 2; round 2 not used because the corrected heads changed the charter's pins).
- arb-admin-toolkit-r2: ESCALATE.
- arb-admin-toolkit-r3: ESCALATE.
- arb-admin-toolkit-r4: ESCALATE.
- arb-admin-toolkit-r5: ESCALATE.
- arb-admin-toolkit-r6: claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, deepseek ACCEPT ×10. Recorded response SHA-256: claude-opus `63356927b073f68a58259719d9fc8194951d9fc74f86286061a54911cfe783f1`, claude-sonnet `d98dccd85eea3c85448d57594723f5484446f8df853daa5baf08377e1871c184`, deepseek `eb4312dd7bcc53a5ea812cf22a387f44e634b072ed89dadeba9918d567f416ae`.

## Process accounting

21 counted-member substantive calls, 1 retry and 1 failed (deepseek's empty discovery reply); 7 rounds reserved across 6 runs (budget 7 after five one-round extensions); provider-reported tokens for the DeepSeek calls: 342,341 input and 304,151 output (14 Claude subagent calls have no per-call usage); 5990 s of accounted call time; 59 actionable findings. The accounting log was opened after discovery, and the discovery calls were entered then. Cost not computed (no pricing supplied).

## Communication-contract assessment

- **Finding:** the DeepSeek member has no way to cap reasoning, so a large inline prompt can use the whole output budget and return nothing (discovery, first call). A budget note in the prompt was enough afterwards. Proposal for verjson-agents: an optional output or reasoning budget on `deepseek_member.py chat`, recorded in the member's output. This board's schema, votes and decision authority are unchanged by it.
- **Observation:** the Claude seats ran as general-purpose subagents, not as `claude` CLI calls, so per-call `modelUsage` was not available. Identity rests on the run's probe and each reply's stated model ID.

## Files (`/home/aiciv/arb-runs/admin-toolkit/`, private)

`providers-*.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery prompts and envelopes, and `r1/` and `r1/round2` to `r1/round6`: each with `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`, `checks.json`, `prepare-*.json`, `extend.json`, ballot prompts and responses, `submit.json`, `RUN.sqlite`, and for r6 `validate.json`, `citation-digest.txt` and this record.
