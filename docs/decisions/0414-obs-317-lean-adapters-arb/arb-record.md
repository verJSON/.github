# ARB chair record — arb-obs317-r1: lean observability adapters (verjson-observability#317)

- **Run ID:** `arb-obs317-r1`.
- **Date:** 2026-12-11 (UTC)
- **Subject head:** verjson-observability#317 at `a061524fefd0a271f6b408d44b47b94336a03a5e` (base main `44b4cfe65cbcd2b43b0bbbaf3636df4f0223dbc5`); discovery ran at `735f8b0d84e836f256fee747ebda3116d0f88c5d`.
- **Verdict: APPROVED. verjson-observability#317 may merge at exact head `a061524fefd0a271f6b408d44b47b94336a03a5e`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `4d04f304d492293d8333cb76f4a9fdf02d841ddfbb1d76ea76769bc81851d458` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-observability#317":"a061524fefd0a271f6b408d44b47b94336a03a5e"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5"],"ledger_slate_sha256":"4d04f304d492293d8333cb76f4a9fdf02d841ddfbb1d76ea76769bc81851d458","run_id":"arb-obs317-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-obs317-r1`
- **Citation slate digest (SHA-256 of the fence body):** `103c9b51f9f8bc3d1f4587a789ed7f37caf13806937893579a4550ea90e711f9`
- **Ledger slate digest:** `4d04f304d492293d8333cb76f4a9fdf02d841ddfbb1d76ea76769bc81851d458`

## Charter and process

- **Question:** may verJSON/verjson-observability#317 merge at its exact head under verJSON/.github ADR 0271? #317 adds `@verjson/observability-adapters` (verjson-observability ADR 0025, option C1). It is an SDK-free companion package. Its only dependency is the `@opentelemetry/api` peer, it is compiled from the same `src/` as `./access`, it is released in lockstep through the organization release contract's `--package-dir`, and `scripts/adapters-closure.test.sh` guards its install closure.
- **Root cause (chair-verified):** GitHub Packages drops `peerDependenciesMeta` from the packument. A registry install of `@verjson/observability@3.2.0` therefore installs every optional SDK peer. For verjson-access, `npm audit --omit=dev` went from 0 to 6, one of them critical.
- **Decision owner:** Pouya (pyousefi). Option C of the agent46 checkpoint, under the owner's standing authority.
- **Discovery (`735f8b0`):**
  - claude-opus-5-5 voted MERGE, with proposals P1–P6.
  - claude-sonnet-5-5 voted MERGE, with F1–F12.
  - deepseek-v4-pro voted CHANGES. REL-1 was a defect: `tsc` not found by the release's per-package build. CLOSURE-1, RUNTIME-1, RELEASE-2 and DOCS-1 were proposals.
- **Chair verification of REL-1:** it does not reproduce. With no `tsc` on `PATH`, run from `/`, `npm --prefix …/packages/observability-adapters run build` exits 0, because npm adds every ancestor `node_modules/.bin`. The closure test now builds the package exactly this way.
- **Fixes (`a061524`):**
  - The closure guard now builds the way the release does, and checks that the output is byte-identical to the root build.
  - It scans `.mjs` and `.cjs` files, type references and computed imports, and checks `typesVersions`.
  - It loads every subpath, records through a second physical API copy, and type-checks a consumer.
  - One deployment recipe, with the single-API-copy rule.
  - Corrections to the README and NEXT.
  - ADR 0025 dispositions.
- **Round 1 (`a061524`):** all three members accepted all seven candidates.
- **Chair checks (trusted runner, Node 26, npm 11.21.3, at `a061524`):** all passed.
  - `npm test`: jest 1008/1008 plus every script contract, including `adapters-closure`.
  - Build, lint and typecheck.
  - NEXT base-to-head.
  - GitHub CI at the head is green.
- **Mutation proofs:** each of these fails `adapters-closure`:
  - a `pino` dependency;
  - `import 'pino'`;
  - `/// <reference types="node" />`;
  - a computed `import(m)`;
  - a wrong `exports` types path;
  - `removeComments` in the companion tsconfig.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 50681411270d26ae2605e2c174669ec9ca2f167d
- manifest_sha256: 58a9cc2c794859a4c13fd0e2b25409a320daefca6baeb44e4b04dd88edc0ee17 (resolver-manifest-v1)
- binding_sha256: c2439976732f94f39c7cde8ff6e1025b51b504bba4c376d9a2fce39d62767669 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-11T21:50:50.441065+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T21:50:54.792013+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-11T21:50:48.759661+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-observability#317 MAY merge at exact head a061524fefd0a271f6b408d44b47b94336a03a5e. Every discovery finding (claude-opus P1-P6; claude-sonnet F1-F12; deepseek-v4-pro REL-1, CLOSURE-1, RUNTIME-1, RELEASE-2, DOCS-1), recorded at 735f8b0, is resolved or dispositioned as C-1 and R-1..R-5 state, and the change 735f8b0..a061524 introduces no new defect
- **C-1:** Design (ADR 0025, option C1 over A, B, C2, C3 and D): the root cause is verified (the 3.2.0 packument has peerDependencies but no peerDependenciesMeta; a local-tarball control leaves an optional peer out), so the fix belongs upstream; @verjson/observability-adapters has exactly one peer (@opentelemetry/api, the root's range) and no dependencies, its ./access is compiled from the same src/ as @verjson/observability/access, which stays for compatibility; reuse search recorded; README, docs/access.md, STABILITY (3.3), package README and NEXT (minor) describe it; #316 tracks ADR 0003
- **R-1:** Release path (deepseek REL-1 and RELEASE-2, claude-opus P2, claude-sonnet F3/F4): release.yml and changelog-contract.test.sh are the generator's exact output at b8c37ac with --package-dir packages/observability-adapters; REL-1 does not reproduce (npm puts every ancestor node_modules/.bin on a script's PATH: with no tsc on PATH, from /, npm --prefix .../packages/observability-adapters run build exits 0), and the closure test now builds exactly that way so a regression fails CI; per-package publish is idempotent (node-release proves an identical existing version and continues), so re-dispatching the same version completes a partial publish; ADR 0025 records lockstep's major-bump cost
- **R-2:** Closure guard (claude-opus P4, claude-sonnet F5-F8, deepseek CLOSURE-1): the scan covers .js/.mjs/.cjs and their declarations, triple-slash type references, refuses computed imports and unscanned code files, and checks exports and typesVersions targets; every exports subpath is loaded; a consumer type-checks against the shipped declarations under NodeNext with types []; the install closure must be exactly the package and its peer; AST analysis is declined because the scan is one of four layers; the registry dependency fails closed; chair injections each fail: a pino dependency, import 'pino', a node type reference, a computed import, a wrong exports types path
- **R-3:** One source, one surface (claude-opus P6, claude-sonnet F10): every .js and .d.ts the companion ships is byte-compared with the root package's build of the same source; a tsconfig divergence (chair injection: removeComments) fails the test
- **R-4:** Runtime model (claude-opus P1, claude-sonnet F11, deepseek RUNTIME-1): the smoke test registers the MeterProvider through a second physical @opentelemetry/api copy, as a preloaded SDK in its own tree would, and the adapter records through it; ADR 0025 decision 5 and docs/access.md 'Exporting metrics' state the single-copy / same-major, at-least-minor rule with npm ls; a runtime warning is declined because the adapter cannot tell no SDK by design from an SDK on another copy
- **R-5:** Docs (claude-opus P3/P5, claude-sonnet F1/F2/F12, deepseek DOCS-1): one preload recipe (exporter, endpoint, service name) in docs/access.md linked from both READMEs; the README logger-only claim now says only the API is loaded and points to #316; the registry note names identity-contracts; NEXT names @verjson/observability; ADR 0025 records the reuse search, the measurement sources, the lockstep cost and every finding's disposition; Accepted in the implementing PR follows this repository's practice (ADR 0024)

## Ballots

- arb-obs317-r1: claude-opus ACCEPT ×7, claude-sonnet ACCEPT ×7, deepseek ACCEPT ×7. Recorded response SHA-256: claude-opus `0b3851e4dea0d5f0671bcb34a9576cec26245d08d0576743228740dce61cbbc9`, claude-sonnet `96fba0ae342a1ef5b4bfbf3488f3614d695dddf62caf0bf19350a400eaa36cf9`, deepseek `ff1ccd431d2cd7a3354a4a1783769776fa4c937c06c007ce4e5d2f1dd18d9404`.

## Process accounting

6 counted-member substantive calls, 0 failed; provider-reported tokens: 4,327,674 input and 108,125 output; 888 s of accounted call time; 20 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/obs317/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
