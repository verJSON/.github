# Architecture Review Board record for PR #2324

**Run** `arb-dotgithub-2324-delivery-0a8f7f0d-20261130`
**Exact head** `0a8f7f0d8a9d6be26d3d80022f9d503719168bf5`
**Standards and merge baseline** `ce7cbf30c57e7734fb4df3aa410370ab8f917dd5`
**Disposition** Approved with two bounded corrections; D-REN must be resolved before section 2.2 and D-ORD before section 11.
**Ledger slate SHA-256** `6888e97feed89c1c84f28c5e6407c55ffa59c5df885b362befff0a491bc479bd`
**Canonical archive slate SHA-256** `bc931c7b157d8a0c5db3b284cf5ab7769bc52dc3f832f586b1a5959a9ea7cdc1`
**Verified citation packet SHA-256** `759e8a1b83f5313d3430c8db2d8e00599f93a9b6c8beeec28358f28b23dc8136`

## Published chair decision record

The chair published this record unedited on [#2324](https://github.com/verJSON/.github/pull/2324#issuecomment-7295487408). It is reproduced below without its title line.
- **Pinned head:** `0a8f7f0d8a9d6be26d3d80022f9d503719168bf5` (re-read before posting); baseline `main` = `ce7cbf30c57e7734fb4df3aa410370ab8f917dd5` (the prior board's pin).
- **Outcome:** `APPROVED`, full slate, revision 1, round 1 of 3. `validate_ledger.py --state RUN.sqlite` exit 0, `run_state_verified: true`, `board_consensus: true`, 0 errors. Citation packet check `ok` (69 snippets, packet SHA-256 `759e8a1b…dc8136`).
- **Slate digest:** `6888e97feed89c1c84f28c5e6407c55ffa59c5df885b362befff0a491bc479bd` (ledger schema v3, rule `unanimous`, round policy `discover_verify_escalate`). Prior board digest: `911c101f02d112fb0d32cba6e2b3a782bc60d3669fbadd4800314f11574130d0`.
- **The counted board was a single verified model (claude-opus-5-5).** The approval therefore carries no multi-model independence. Three unverified members reviewed and voted as advisers; their dissent is below.
- **Answer:** Yes, with two bounded corrections. The PR faithfully and safely implements Q1-B, Q1-C, Q1-D, Q1-E(a)(c), Q1-F, Q2-A, Q3-A and Q5-A as amended by the owner. Two text defects remain: **D-REN** (the §0 Renovate mechanism differs from the recorded hold) must be resolved before §2.2. **D-ORD** (workspace removal can precede the token revocation that needs it) must be resolved before §11. Fixing both in this PR before merge is preferred. None of the deferred review nits blocks the rehearsal. The diff carries no private identifiers.
- No GitHub or GitLab writes were made other than this comment. GitHub reads were read-only `gh`/`git` fetches.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 9e2c31ed6b8ea92110d3f72170a111376119270d1da45bb57413379b9dff068a (resolver-manifest-v1)
- binding_sha256: 618b9ff751cdb81efe6e8b3e87298eed74506e26344c46222fdc8f4405898fb8 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

## Charter
- **Question:** Does #2324 at the pinned head faithfully and safely implement the prior board's mandatory corrections (Q1-B, Q1-C, Q1-D, Q1-E(a)(b)(c), Q1-F, Q2-A, Q5-A as amended by the owner's acceptance of the existing root token in [7289239804](https://github.com/verJSON/.github/issues/1264#issuecomment-7289239804), Q3-A), so that wave 0 §0–§8, §11 and §12 may proceed? Are any deferred review nits blocking? Is the diff free of private identifiers?
- **Non-goals:** executing any step; the CI leg (§9–§10, blocked); the #2323 sweep-cost question.
- **Decision owner:** repository owner. **Max rounds:** 3. **Authority:** this comment only. The ballots grant no merge, review or execution authority.
- **Inputs given to every member (public material only):** the PR diff, the PR body, the head versions of the plan, ADR and suites, the prior decision record ([7287315130](https://github.com/verJSON/.github/issues/1264#issuecomment-7287315130)), the owner's go-ahead and Renovate-hold comments ([7294869756](https://github.com/verJSON/.github/issues/1264#issuecomment-7294869756)), and the chair's read-only facts. No private identifier or token was sent to any provider.

## Members and identity evidence
| Member | Counted | CLI | Served model | Evidence |
| --- | --- | --- | --- | --- |
| claude-opus | **yes (required)** | claude | claude-opus-5-5 | `discover_providers.py probe` 2026-11-30T23:16:49Z metadata. The review and ballot envelopes' `modelUsage` both report claude-opus-5-5. |
| codex | advisory | codex (requested gpt-6.2-sol) | unverified | The probe succeeded, but it returned no served-model metadata. |
| cursor-agent | advisory | agent | unverified | The probe succeeded, but it returned no served-model metadata. |
| agy | advisory | agy | unverified | The probe succeeded, but it returned no served-model metadata. |
| opencode | unavailable | — | — | probe `provider_error` |

## Chair verification (read-only)
- Hosted run 46504956296 (headSha = pinned head, success) ran the `docs` group: 18 commands, all 10 `gitlab-wave0-*` suites `status=0`.
- Live reads of `agile-ai-manifesto` / `required-reviewers-rehearsal` / `scrm-schema` returned 0 webhooks, Actions secrets, environments and releases, and match the ADR §3 rows (size, files, commits, branches, workflows). All six org package listings were readable, and none links to the three repositories. The plan's `wave0_lfs_free`, run on a full fetch of every branch and tag, exited 0 for all three, and no LFS pointer of any variant exists in their histories. `t5-readme` differs from `main`.
- In all six glab-writing blocks, `operator_token_ok` precedes the first write. The only non-`api` glab command is `glab auth logout`, after revocation.
- Confidentiality: the added lines contain no IPs, ports, token prefixes, keys, workstation paths or real GitLab IDs. Their only hostnames are github.com and documentation links. The fixture IDs are synthetic, and the only username is GitLab's built-in `root`. The GitLab host appears nowhere in the repository at the head.

## Decision (revision 1; counted member ACCEPT on all 14)
| ID | Kind | Finding | Counted | Advisory (codex / cursor / agy) |
| --- | --- | --- | --- | --- |
| A-QB | alignment | Q1-B/Q2-A implemented: the wave 0 set appears in both the ADR and `REPOS` (`gitlab-rehearsal-wave0.md:167`), and `demo-repository` is Not chosen. `video-generation` becomes the alternate only after a secret scan. `WAVE0_CI_REPO` is empty, so §9 stops (`:170`, `:1071`). The receipt records the tag-coverage gap (`:1424`). | ACCEPT | A / A / A |
| A-QC | alignment | Q1-C implemented: the 10 suites are in `docs` (`actions-ci-groups.tsv:301-310`), the registration guard covers them, and the hosted pass ran on the head. **Before pinning:** the hosted `docs` group must pass on the merge SHA, or the merge tree must be shown equal to the tested tree. | ACCEPT | R / A / A |
| A-QD | alignment | Q1-D implemented: §2.2 fails closed on releases, linked packages, unreadable listings and LFS in any reachable history (`:334`, `:488`, `:498`, `:524`, `:536`), and sync re-checks LFS before each push (`:806`). | ACCEPT | R / A / A |
| A-QE | alignment | Q1-E(a)(c) implemented: creates are receipted and use `capture_create_id` against the snapshots. A run identity is attached to the service account (`:648`), and fingerprint and project binding is enforced (`:671`). There is no fallback to user, admin or root keys (`:637`), teardown is limited to this run's account (`:1233`), and the §4 readback covers pages, releases and environments (`:609`). | ACCEPT | R / A / A |
| A-QF | alignment | Q1-F implemented: one `--atomic` push (`:828`). The ref map is written only after success (`:832`), and verify compares both forges with it (`:881-882`). The mirror-kit contract and the exit-condition ratification are owed before wave 1 (ADR `:429`, `:444`). | ACCEPT | A / A / A |
| A-Q5 | alignment | Q5-A as amended implemented: narrowed tokens stay the default from wave 1. The wave 0 root-token deviation is recorded (`:83`, ADR `:534`). The token ID is bound at §2.1 (`:186`, `:445`) and guarded in every write block. The plan revokes last, accepts only HTTP 401 as proof (`:1397-1400`), and adds a receipt line (`:1427`). | ACCEPT | R / A / A |
| A-Q3 | alignment | Q3-A implemented: the private operational record is a §0 entry criterion (`:115`), and the public text carries no identifiers (ADR `:551`). The `unrwly` disposition stays open (ADR `:431`, `:564`). | ACCEPT | A / A / A |
| A-CONF | alignment | No private identifiers in the diff. Residual, accepted disclosure: the public text names posture categories (an all-scope root token and its expiry, a user without 2FA) without identifying the instance. | ACCEPT | R / A / A |
| **D-REN** | defect | §0 (`:130-132`) prescribes removing the repositories from the Renovate App's repository selection. The hold recorded on #1264 is instead the Mend portal's *Dependency Updates off*. This is a fidelity defect, not a safety defect: verify fails closed on any unsynced GitHub change (`:882`). **Correction (preferred, before merge):** require a ref-neutral hold, recorded on #1264 and in place before §2.2 (portal toggle or App-selection removal), with §7 and §11 as the backstop. Otherwise, switch to App-selection removal before §2.2, or record the deviation in the receipt. | ACCEPT | R / A / A |
| **D-ORD** | defect | §11's "Remove the local material" step (`:1324-1326`), which includes `rm -rf <work>`, is gated only on the readback. The revoke block runs after the readback and sources `<work>/env.sh` (`:1389-1395`). Followed in order, the text deletes the workspace before the plan can revoke the root token with HTTP 401 proof. **Correction (preferred, before merge):** remove `<work>` only after the revoke block has run and its result is recorded. Otherwise, record that order on #1264 before the window. | ACCEPT | R / A / A |
| P-TEXT | proposal | Non-blocking wording fixes (fold in if touched): (i) ADR `:271` says t5-readme is "rechecked at preflight", but §8.2 checks it (`:981`). (ii) A §0–§2 stop (`:19`) versus the revoke block "when the rehearsal stopped" (`:1390`): state the revocation path for an early stop. (iii) Record the logout and keyring outcome in the receipt. (iv) State which features §4 disables. (v) Say whether `demo-repository`'s 15 counts registered workflows or files (the repository has 10 files). (vi) PARTIAL also needs a passed teardown readback and a recorded token outcome. | ACCEPT | R / A / A |
| P-HARD | proposal | Non-blocking hardening for the next amendment: an unchecked receipt write in `create_key` (`:681`), legacy LFS pointer prefixes (`:349`), element-shape checks on release and package listings, and §11 group listings that tolerate an empty body (`:1355`). Also bind the §2.1 token ID to an owner-confirmed ID (`:192`). | ACCEPT | R / A / A |
| P-NITS | proposal | None of the seven deferred review items blocks. Items 1–4 harden the structural guard against future edits, and the guard holds at the pinned text. Item 5 belongs to the §9 CI-leg amendment. Items 6–7 are redundant or fail closed. Track them on #1264 for the next amendment. | ACCEPT | A / A / A |
| P-GO | proposal | Verdict: §0–§8, §11 and §12 may proceed once this merges, subject to these preconditions: **D-REN** resolved before §2.2. **D-ORD** resolved before §11. The hosted `docs` group passes on the merge SHA (or the trees are proven equal) before `WAVE0_RUNBOOK_COMMIT` is set. The private Q3-A record confirms the approved token ID, which the operator compares with the one §2.1 recorded. Unknowns in live GitLab behavior are integration constraints that fail closed: atomic push, CE service-account and deploy-key response fields, token self-revocation and glab's 401 text, and keyring logout. §9–§10 stay blocked. | ACCEPT | R / R / A |

A = ACCEPT, R = REVISE. The advisory ballots sit outside the ledger, and their raw SHA-256s are retained privately.

## Advisory dissent (unverified members; not counted). Chair verification in brackets.
1. **Fix before pinning, not later (codex):** the unchecked receipt write (`:681`), legacy LFS pointers, an explicit early-stop revocation path, and a PARTIAL that requires verified teardown and revocation. *[All valid and cheap. For the three repositories, the receipt write fails closed into unresolved cleanup, and the LFS item is moot. **Chair recommendation:** if the PR is touched for D-REN/D-ORD, fold in `|| return 1` at `:681`, P-TEXT (ii) and P-TEXT (vi) in the same commit.]*
2. **A-QC (codex):** tree equality must not substitute for a hosted pass on the merge SHA. *[Defensible and stricter. The ADR (`:515`) says "hosted run on the exact commit pinned for execution", so prefer the hosted re-run.]*
3. **D-REN (codex):** the substitute hold must be shown to stop rebases of existing branches. *[Unverified. The §7 and §11 ref comparisons fail closed if it does not.]*
4. **A-CONF (codex):** the diff names two private GitHub repositories (`required-reviewers-rehearsal` was already public before this PR; `scrm-schema` is new). *[True. Repository names are outside the charter's identifier list.]*
5. **P-GO (cursor):** the verdict should not call Q1-E(b) and Q5-A "faithfully implemented" while D-REN/D-ORD are open, and it should answer the nit and confidentiality questions explicitly. *[Valid wording point. This record's answer line above states it that way.]*

## Retained dissent (counted)
None: the counted member accepted every candidate in round 1, so no disposition was needed.

## Verification boundaries
- Not verified: live GitLab behavior (atomic push; CE service-account and deploy-key response fields; `personal_access_tokens/self` revocation and glab's `(HTTP 401)` text; keyring logout), whether the Mend portal toggle prevents rebases of existing branches, and the existence of the private Q3-A record. All are fail-closed in the plan or are §0 preconditions.
- The verdict covers head `0a8f7f0d` only. Any new commit (including D-REN/D-ORD fixes) needs the hosted `docs` group on the final pinned SHA. The text-only fixes listed here do not require a new board.

## Process metrics
- 1 round, 1 revision, 14 candidates (all introduced in round 1; no `critical_security` late findings).
- Independent reviews: 4 members, 5 calls. The first codex call failed because the prompt forbade the shell reads codex uses to open files; codex was re-run with read-only shell.
- Ballots: 4 calls, all well-formed and digest-bound. The counted ballot was recorded via `review_rounds.py record`.
- Elapsed time ≈ 30 min. Token and cost data: unknown.
- Adviser depth varied. The agy review cited approximate line ranges, but codex and cursor raised verifiable issues the chair then confirmed (`:681`, `:1324`).

## Communication contract assessment
The v3 ledger, packet check and bare-JSON ballots preserved evidence, identity limits and the counted vote. The prior board already reported the same gap: the contract has no field for **advisory (unverified) ballots** when unverified members are not chartered as counted members, so codex's and cursor's REVISE votes live only in this record. That proposal is still open. No change to this board.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"approves the #2324 implementation of the wave 0 mandatory corrections at this head subject to D-REN before section 2.2 and D-ORD before section 11; not a merge ratification for this head; grants no merge authority","base_sha":"ce7cbf30c57e7734fb4df3aa410370ab8f917dd5","board_status":"APPROVED","citation_packet_sha256":"759e8a1b83f5313d3430c8db2d8e00599f93a9b6c8beeec28358f28b23dc8136","decision_rule":"unanimous","head_sha":"0a8f7f0d8a9d6be26d3d80022f9d503719168bf5","ledger_schema_version":3,"ledger_slate_sha256":"6888e97feed89c1c84f28c5e6407c55ffa59c5df885b362befff0a491bc479bd","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337","ce7cbf30c57e7734fb4df3aa410370ab8f917dd5"],"required_members":["claude-opus"],"run_id":"arb-dotgithub-2324-delivery-0a8f7f0d-20261130","target":"verJSON/.github#2324","votes":{"claude-opus":"ACCEPT"}}
```
