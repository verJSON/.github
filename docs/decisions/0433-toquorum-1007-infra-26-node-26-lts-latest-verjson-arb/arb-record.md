# ARB chair record — arb-tq26-r2: toquorum and toquorum-infra on Node 26 LTS with the latest @verjson releases (toquorum#1007, toquorum-infra#26)

- **Run ID:** `arb-tq26-r2`, chained from `arb-tq26-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject heads:**
  - toquorum#1007 at `66db0836362f433c032a9ce22c2f66333ab0d094` (base main `490e0ec7c43e00c8a909d7a9ff2c3d1c39b76e44`).
  - toquorum-infra#26 at `994ad129a140f58a931f13681ec39c6d1ffffd94` (base main `f09a747ad57949fdb538acb01d981c42a7f1a926`).
  - Discovery ran at toquorum `8107a2ee39216564623b82c9d6a692c5b5d7fc74` / infra `913a935b422102495c80937bc4ac13e4a39b8594`.
- **Verdict: APPROVED.** toquorum#1007 may merge at exact head `66db0836362f433c032a9ce22c2f66333ab0d094`, and toquorum-infra#26 at exact head `994ad129a140f58a931f13681ec39c6d1ffffd94`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `1e004ee836e32fb780fcccbff35f02627d6be02f642d2eec727712c9e77f75f0` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1007":"66db0836362f433c032a9ce22c2f66333ab0d094","verJSON/toquorum-infra#26":"994ad129a140f58a931f13681ec39c6d1ffffd94"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"1e004ee836e32fb780fcccbff35f02627d6be02f642d2eec727712c9e77f75f0","run_id":"arb-tq26-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq26-r2`
- **Citation slate digest (SHA-256 of the fence body):** `5478c47304c0b7db15c2b3f63548aa577d8c5a209964bb857801da9e4957784d`
- **Ledger slate digest:** `1e004ee836e32fb780fcccbff35f02627d6be02f642d2eec727712c9e77f75f0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, two pull requests are up for merge at their exact heads:
  - may verJSON/toquorum#1007 merge?
  - may verJSON/toquorum-infra#26 merge?
- **Owner direction** (2026-12-14), relayed by the team lead, verbatim: "Also make sure the CTO updates all verjson library dependencies to the most recent versions including node to 26 LTS". Node 26 ("Lithium") has been Active LTS since 2026-10-28, per nodejs.org `index.json` and nodejs/Release `schedule.json`. Its latest patch is 26.15.0 (2026-12-07).
- **#1007** (closes toquorum#1005):
  - **Dependencies:**
    - `@verjson/authn` ^4.0.0, which only drops the `pg` peer. toquorum imports only `SecondFactorError` and `TotpSecondFactor` from the root, so `pg` and four related packages leave the install.
    - `@verjson/object-storage` ^3.0.3.
    - Every other direct @verjson dependency was already at its latest release.
    - `@types/node` ^26.6.12.
  - **Node 26.15.0 everywhere:** CI, the guards, e2e and `.nvmrc`.
    - The Dockerfile base is pinned to the `node:26.15.0-alpine` manifest-list digest `sha256:86e5f875d14818ce8131f24a3e8936c20694140045b8f03b645e60534852424e` (amd64 and arm64).
    - The generated release caller and contract test are regenerated at their pin `23bfafdd` with `--node-version 26.15.0`. A regeneration with 26.13.1 was first byte-identical to main.
  - **engines** stays at the `>=26.13.1` floor.
  - **New CI contract test:** `scripts/node-version-contract.test.mjs` keeps every Node pin on one patch.
  - **Records:** D-186 plus doc fragments.
  - **Not in scope:** the 37 pre-existing production audit advisories, unchanged by this PR, are toquorum#1006.
- **#26** (closes toquorum-infra#25):
  - the Pulumi CI caller passes `node-version: '26.15.0'` (the shared default was `'24'`);
  - `.nvmrc`;
  - `engines >=26.13.1`;
  - `@types/node` ^26.6.12;
  - ADR 0002.
  - The repository has no @verjson dependencies.
- **No central change.** The shared `node-ci.yml` and `pulumi-ci.yml` already take `node-version`. The Renovate preset already gates Node engine changes, and `config:recommended` handles node docker tags. `@verjson/observability-adapters`, the only lean companion, covers only `/access`, while toquorum needs `/telemetry` and `/customer-lifecycle`.
- **Decision owner:** Pouya (pyousefi). The standing authority (portal, 2026-12-11) covers the review, the documented choices and the one-round extension.
- **Discovery** (toquorum `8107a2e` / infra `913a935`), all MERGE with proposals only:
  - claude-opus-5-5: P1-P5.
  - claude-sonnet-5-5: F1-F5.
  - deepseek-v4-pro: P1007-1..3 and INFRA-1.
- **Chair dispositions** (toquorum `45e6353` / infra `994ad12`):
  - a CI contract test for the Node pins, plus a DEPLOYMENT.md digest note;
  - wording: direct dependencies, the engines floor as a support floor, and the jose/zod refresh;
  - ADR 0002: where the floor comes from, how the pin moves by hand, and the first credentialed preview as the integration check;
  - verified without change: hosted Infrastructure CI logged `node: v26.15.0`, and the other generated callers regenerate byte-identically and take no Node version.
- **Review before push** (toquorum CLAUDE.md):
  - One independent claude-opus-5-5 code-reviewer pass ran on the first commit. It found one wording defect, fixed before the first push.
  - Four passes ran on the fix deltas. They found contract-test gaps: non-literal and flow-style `node-version`, other `FROM` lines, node containers, `node-version-file`, indented `FROM`, and untagged and registry-prefixed images. Each was fixed and mutation-tested.
  - Two limitations are recorded: `COPY --from=<image>` is not followed, and the test cannot bind a digest to its tag.
- **arb-tq26-r1, round 1** (toquorum `45e6353` / infra `994ad12`, slate `533b5e47cec6cdcc326219aa455fc1ea7817575f5d0b50c56fb85785406dd200`):
  - claude-sonnet and deepseek: ACCEPT ×10.
  - claude-opus: REVISE M-1 and R-1. An untagged `container: node` / `image: node` at end of line escaped the check.
  - The correction was adopted at toquorum `66db083`. That changed the toquorum source pin, so the run was extended by one round under the standing authority and chained.
- **Chair checks at the heads:** `prepare_review.py` (Node 26.15.0) found no blocking issue in either repository. It covered:
  - typecheck and lint;
  - the node-version, required-check, decision-log and fragment-arity contract tests;
  - the changelog contract test and the render `--check` scripts;
  - the mfa and config suites;
  - the NEXT base-to-head check;
  - the infra build and tests.
- **Full local mirror of CI** at the discovery heads, on Node 26.15.0 and on 26.13.1: npm ci, db:generate, lint, typecheck, test:fonts, test:results:check (2588 tests), every `scripts/*.test.mjs`, the render checks, the contract test, check-no-secrets and `next build`.
- **Not verified:**
  - a Docker build of the image (R-2, at the first deploy);
  - Pulumi preview or up (R-5, toquorum-infra#7).
- **arb-tq26-r2:** unanimous ACCEPT on all 10 candidates.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T02:12:36.898783+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T02:12:40.786950+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T02:12:42.993684+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1007 MAY merge at exact head 66db0836362f433c032a9ce22c2f66333ab0d094 and verJSON/toquorum-infra#26 at exact head 994ad129a140f58a931f13681ec39c6d1ffffd94. Every discovery finding (claude-opus P1-P5; claude-sonnet F1-F5; deepseek-v4-pro P1007-1..3, INFRA-1), recorded at toquorum 8107a2e / infra 913a935, is resolved or dispositioned as C-1 and R-1..R-8 state, and the changes 8107a2e..66db083 and 913a935..994ad12 introduce no new defect
- **C-1:** Direction (all three MERGE): every direct @verjson dependency of toquorum is at its latest GitHub Packages release (authn 4.0.0, object-storage 3.0.3; ai 14.0.0, cloud-storage 3.2.0, customer-lifecycle 0.3.0, email 0.8.0, git 0.1.0, observability 3.3.0, payments 2.2.0 already latest); authn 4.0.0 only removes the pg peer and toquorum imports only SecondFactorError and TotpSecondFactor from the package root, so pg and four related packages leave the install; @verjson/observability-adapters covers only /access while toquorum needs /telemetry and /customer-lifecycle, so no lean companion applies; one exact Node patch 26.15.0 (Node 26 Lithium, Active LTS since 2026-10-28) is used for CI, guards, e2e, .nvmrc, the release caller and the container, the Dockerfile base being the node:26.15.0-alpine manifest-list digest (amd64 and arm64); engines stays the >=26.13.1 floor; no shared workflow or Renovate preset change is needed because node-ci and pulumi-ci take node-version and the preset already gates Node engines
- **R-1:** Runtime drift (claude-opus P1, P3, P4; claude-sonnet F2; deepseek-v4-pro P1007-2): Renovate's docker and nvm managers bump the Dockerfile and .nvmrc separately from workflow inputs the preset leaves alone, so scripts/node-version-contract.test.mjs (run in project-contracts) now requires every Dockerfile FROM (an earlier stage or a digest-pinned node image), .nvmrc, every workflow node-version (literal patches only; a workflow container or service from a node image, tagged or untagged, with or without a docker.io, index.docker.io or library/ prefix, and a non-.nvmrc node-version-file fail) and EXPECTED_RELEASE_NODE_VERSION to be one patch at or above engines.node; it does not follow COPY --from=<image> and cannot prove a digest belongs to its tag, which its header and DEPLOYMENT.md state; the infra pin moves by a matching PR alongside a toquorum Node move (ADR 0002), since that repository has no Renovate configuration
- **R-2:** Image build (claude-opus P2): hosted CI does not build the container and the chair host has no Docker, so the node:26.15.0-alpine build (Prisma engine under musl) is unverified; integration constraint: the first image build at deploy, which keeps the old container on failure
- **R-3:** Engines floor (claude-sonnet F3; deepseek-v4-pro P1007-3): >=26.13.1 is the floor @verjson/ai 14, email 0.8 and observability 3.x need (object-storage's own floor is lower); no CI lane runs it, so D-186 calls it a support floor checked locally on 26.13.1, not a tested lane; in toquorum-infra it matches the application and no dependency needs it (ADR 0002)
- **R-4:** Record accuracy (claude-sonnet F4, F5; code-review): the NEXT fragment and UPDATELOG name the jose 6.3.1 and zod 4.6.7 patch releases authn 4.0.0's ranges resolve to, and NEXT, CHANGELOG and D-186 say every direct @verjson dependency; the fragments name both authn imports
- **R-5:** Pulumi runtime (claude-sonnet F1; deepseek-v4-pro INFRA-1): hosted Infrastructure CI at the infra discovery head ran pulumi / validate with setup-node 'Attempting to download 26.15.0' and 'node: v26.15.0', and validate and preview-admission succeeded; pulumi preview and up were not run (no credentials); integration constraint: the first credentialed pulumi preview --stack nonprod on Node 26 (toquorum-infra#7), recorded in ADR 0002
- **R-6:** Other generated callers (deepseek-v4-pro P1007-1): .github/workflows/changelog.yml (generated-artifacts) and scripts/render-next.sh (renderer) regenerate byte-identically at 23bfafdd, and the generator refuses --node-version for both modes, so only release.yml and the contract test carry a Node version
- **R-7:** Security sequencing (claude-opus P5): npm audit --omit=dev is 37 before and after (3 critical incl. a next RCE advisory fixable in range); toquorum#1006 records each advisory and is recommended as the next toquorum work item; it is not this change's scope
- **R-8:** Review before push (toquorum CLAUDE.md code-reviewer rule): an independent claude-opus-5-5 pass on the first commit found one wording defect (fixed before the first push); three passes on the board-fix delta found gaps in the contract test (non-literal and flow-style node-version, other FROM lines, node containers, node-version-file, indented FROM) and two wording issues, each fixed and mutation-tested; a fifth pass on the round-1 fix (untagged node images) found no defect and two pre-existing pattern gaps (flow-mapping and registry-prefixed images), both closed in the same commit; COPY --from images and tag-digest binding are recorded limitations

## Ballots

- **arb-tq26-r1, round 1** (revision 1, slate `533b5e47cec6cdcc326219aa455fc1ea7817575f5d0b50c56fb85785406dd200`, toquorum `45e6353` / infra `994ad12`):
  - claude-sonnet and deepseek: ACCEPT ×10.
  - claude-opus: ACCEPT ×8, and REVISE on M-1 and R-1. The chair adopted the correction at toquorum `66db083`; the disposition is recorded in the r1 RUN.sqlite.
  - Recorded response SHA-256: claude-opus `d4ef798ee8a6a4eaa156c66679cd50f7ce238c7b805c44eaee9cb8fe5f8a21c0`, claude-sonnet `dfa007586aa8a8a2e5e0fc9695eab425c3cf68a1506353018f1bffabdec2afb1`, deepseek `a0b5c34ed63fd9b696e5e7caadb322047497451961cd10e2e2c4df337b9ead8d`.
- **arb-tq26-r2, round 1** (revision 1, slate `1e004ee836e32fb780fcccbff35f02627d6be02f642d2eec727712c9e77f75f0`): claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, deepseek ACCEPT ×10.
  - Recorded response SHA-256: claude-opus `1f86ce63b7b965cc50a74687b759ffd9a4dc13e4e692ea2c976bd5d62700ab8b`, claude-sonnet `4435de143fa0bef34f7ce0e94cef113ed77d6ca22b09bcf523f3066f20dcdd3c`, deepseek `8cf2f87810b465b7be8c248cfbe3c5d341a165519169a382ec65e1805fb33cf6`.

## Process accounting

The decision's log covers both runs:
- 9 substantive calls by counted members, 0 of them failed;
- 2,766,583 input and 95,264 output tokens, as reported by the providers;
- 1,086 s of accounted call time;
- 16 actionable findings;
- one `extend` entry, which cites the owner's standing authority.

The log does not include the five independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot, and DeepSeek received the same material inline. All three discovery reports converged on the same drift, image-build and engines-floor findings. The round-1 dissent was a concrete, checkable test gap with a stated correction, and the chained run bound fresh ballots to the corrected head as the protocol requires.

## Files (`/home/aiciv/arb-runs/cto-editor/tq26/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`, `extend.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `r2/ledger.json`, `packet.json`, `r2/packet.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `r2/submit.json`, `r2/validate.json`, `RUN.sqlite`, `r2/RUN.sqlite`, `citation-digest.txt`
- This record.
