# ARB chair record — arb-ed517-r3: verjson-editor DOCX fidelity path budget (verjson-editor#589)

- **Run ID:** `arb-ed517-r3` (the third run of this decision, after `arb-ed517-r1` and `arb-ed517-r2`; two rounds reserved under a logged extension, one used).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#589 at `0820d43373a267f3fad30b96f1a4f7cc6e0aa99c` (base main `e09c54b041686b7a7ff4840fc047a563eb19a2c0`). Discovery ran at `f991fd3c8240e29c7b6f02fffaade6281c6564ae`.
- **Verdict: APPROVED.** verjson-editor#589 may merge at exact head `0820d43373a267f3fad30b96f1a4f7cc6e0aa99c`. All three verified members unanimously accepted every candidate on this run's slate in round 1, after two earlier runs ended on documentation corrections that the chair adopted.
- **Ledger slate digest:** `014cd23f5db161dd5eb99941f441d1b8d3145aa5965ccd1e22581f78d432e9a3` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#589":"0820d43373a267f3fad30b96f1a4f7cc6e0aa99c"},"items":["M-1","C-1","R-1","R-2"],"ledger_slate_sha256":"014cd23f5db161dd5eb99941f441d1b8d3145aa5965ccd1e22581f78d432e9a3","run_id":"arb-ed517-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-ed517-r3`
- **Citation slate digest (SHA-256 of the fence body):** `17d2558aa1256656fb9b76a70efe87cb820617033a166655c5fd566983262ab9`
- **Ledger slate digest:** `014cd23f5db161dd5eb99941f441d1b8d3145aa5965ccd1e22581f78d432e9a3`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#589 merge at its exact head? #589 closes #517: the DOCX import's fidelity location-path budget rises from 5 MiB to 24 MiB, still charged in UTF-8 bytes per recorded path, sized from the archive's 250,000-element limit at about 100 bytes a path, so large ordinary documents import (the largest corpus file uses 8.3%, was 39.9%) and hostile paths are still refused as `invalid-input`. Rejected: distinct-once charging (saves nothing), a shared-prefix encoding (deferred to #476); deferred: a per-path cap. A design note in the package README; `@verjson/editor-import-docx` is private.
- **Decision owner:** Pouya (pyousefi). Owner directive (2026-12-17): work the verjson-editor issues oldest to newest and make the right engineering decisions. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Review before push:** implemented by an agent session; one independent claude-opus-5-5 pass found two documentation defects, fixed by the chair in `f991fd3`.
- **Discovery** (`f991fd3`): claude-opus MERGE (P1-P5), claude-sonnet MERGE (F1-F6), deepseek-v4-pro MERGE (F1-F3); adopted in one agent commit (`0f7d69e`): the real memory bound documented, a charged-bytes hook so the corpus test asserts charged = retained, a stronger package-part test, the per-path cap recorded as deferred.
- **Runs:** see Ballots. Two documentation corrections raised at ballot time (claude-opus in r1, deepseek-v4-pro in r2) were each adopted by a chair docs commit, which moved the head and required a new run.
- **Checks:** the implementer, Node 26.15.0, one job at a time: `build:packages`, import-docx typecheck, import-docx tests 132/132, `test:fidelity-corpus` 28/28, lint, root `tsc`, changelog contract; the synthetic and package-part tests fail on `main`. Chair light receipts via `prepare_review.py` at the head; the chair's two later commits are comment, README and fragment only (eslint on the comment).
- **Hosted CI at the head:** CI run 50188436127 (`ci / build-test` including the functional browser project, `ci-node-floor`), changelog contract (50188436000), generated artifacts (50188436232) and AI review authorization arm (50188428786) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:** a per-path cap (deferred); the 8 corpus files refused for ignored cell merges (#480).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`. Seats ran one after another.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: a8cd8811cd0270959e7ef780499d5767b89bed08e611ef7c8a0f6b7afcd2d8f2 (resolver-manifest-v1)
- binding_sha256: 0e3860cb0508f4a7cdd90edc22c07bc49fa0d079865df82f0db722eba5073ee7 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@62fc8b19517a7648d2ef0dfc2b241491583af576:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T23:43:37.660113+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T23:43:41.541410+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T23:43:44.618893+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#589 MAY merge at exact head 0820d43373a267f3fad30b96f1a4f7cc6e0aa99c. Every discovery finding (claude-opus P1-P5; claude-sonnet F1-F6; deepseek-v4-pro F1-F3), recorded at f991fd3, is resolved or dispositioned as C-1, R-1 and R-2 state, and the change f991fd3..0820d43 introduces no new defect
- **C-1:** Decision (all three seats): sizing the DOCX import fidelity path budget to the archive's element limit, 24 MiB, still charged in UTF-8 bytes per recorded path, is the right fix for #517: it lets large ordinary documents import (the largest corpus file uses 8.3%) while still bounding memory against hostile input with the same invalid-input refusal; charging distinct paths once saves nothing, a shared-prefix encoding would stop bounding memory once expanded to the public string[] and belongs with #476, and a per-path cap is deferred for lack of evidence on the longest legitimate path; a README design note (not an ADR) is proportionate because the shape and the budget's meaning are unchanged in a private workspace; impact patch
- **R-1:** Memory-bound and sizing documentation (claude-opus P1/P2, claude-sonnet F1/F2/F3, deepseek-v4-pro F1/F2), adopted: the budget counts UTF-8 bytes per recorded occurrence (at least the retained text; two classifications or two parses charge twice); V8 can retain up to about 2x as two-byte strings plus an uncharged 50-90 B per path; the element cap bounds element locations while package-part paths are bounded by this budget and the 10,000-record limit (each package part is its own record), not by the element limit; 24 MiB is about the element cap at 100 B a path and about 12x the largest corpus file, 16 MiB would refuse ordinary documents with about 170,000 recorded locations and 32 MiB adds memory nothing ordinary needs; ordinary documents usually, not always, stop at the element limit first; the NEXT fragment says the same and no longer calls the charged bytes the memory the sidecar keeps
- **R-2:** Test strength (claude-opus P3/P4, claude-sonnet F4, deepseek-v4-pro F3), adopted: an internal chargedPathBytes accessor, surfaced only on the internal core result (public importDocx unchanged), lets the corpus test assert charged === retained for every importable corpus file; the exact 2,090,087 pin stays with a comment that a corpus or path-format change must re-baseline it; the package-part test uses 300 parts and asserts the 24 MiB aggregate fidelity path message

## Ballots

- **arb-ed517-r1, round 1** (slate `160b7b22428323632532b5ba3a7ad8bcff6a4274d2b2f1b3c880feb20aecea71`, head `0f7d69e`): claude-sonnet and deepseek ACCEPT ×4; claude-opus ACCEPT ×2 + REVISE M-1, R-1 (the NEXT fragment still called the charged bytes the memory the sidecar keeps). Adopted in `13365b0`; the head moved, so the run ended.
  - Recorded response SHA-256: claude-opus `d7d6491d77d41c93c939230bd10cea88013ec6bf9c1809aabd3ff1e8c8cf963a`, claude-sonnet `7ec1ba0d3771d2dd8bf9da27dd7ca6e71563f1b0fa2ebad3dcd1e6470dfbca62`, deepseek `f1ff00419d30e214a106f65a9d26ed7a0c3ddffc48c9cac3fcf7fca61a620d43`.
- **arb-ed517-r2, round 1 of 1** (slate `510d770ff94db97f609edfef374885d4cbf6e0fdf3601a96137eb486d5b96ab4`, head `13365b0`): claude-opus and claude-sonnet ACCEPT ×4; deepseek ACCEPT ×2 + REVISE M-1, R-1 (package-part paths are also bounded by the 10,000-record limit, verified in `#preservePackagePart`). At the round limit the escalation to the decision owner is recorded in that run's ledger; the chair adopted the correction in `0820d43`.
  - Recorded response SHA-256: claude-opus `6fe59153f273f48a3be0b25c6f1c5979f4120860f8cebf605ffc12e0909a2410`, claude-sonnet `7001be8d17c9b4751481ce08b856a3e7f68124b0ba2241a12b50938fe3e07bcf`, deepseek `45fa76e6ff36e9389e4cd6775205199836a0742225769394ccde9484cebddd10`.
- **arb-ed517-r3, round 1** (slate `014cd23f5db161dd5eb99941f441d1b8d3145aa5965ccd1e22581f78d432e9a3`, head `0820d43`): claude-opus ACCEPT ×4, claude-sonnet ACCEPT ×4 (second request; its first response was recorded as a failed call), deepseek ACCEPT ×4.
  - Recorded response SHA-256: claude-opus `94397f0f83ef6c152af728c41641bc095caf99350a0ce3cc3a0301dad4046373`, claude-sonnet `10323b65ef8e82e907a4894e4c886cf1dd489e96aaa8d89045af3cbac72458d3`, deepseek `9c702fc5e9a18059b803e847fb088681691460d8de795e5ab9d259bd7a9d43ef`.

## Process accounting

The decision's log covers the run:
- 12 substantive calls by counted members, 1 of them failed;
- 2,260,592 input and 105,599 output tokens, as reported by the providers;
- 910 s of accounted call time;
- 18 actionable findings;
- two logged extensions: one round for `arb-ed517-r2` and two rounds for `arb-ed517-r3`, each because an adopted documentation correction moved the head (ADR 0271 binds consensus to the exact head), authorized by the chair under the owner's standing authority; one failed call (claude-sonnet's first `arb-ed517-r3` ballot put a `correction` on ACCEPT votes, which the round engine rejects) was re-requested once and is counted as a failed call plus a retry.

The independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

Two findings for the board process. First, single-round delta runs cannot absorb a further wording correction (arb-ed517-r2 had to escalate); the chair now reserves two rounds per run. Second, a member put a `correction` field on ACCEPT votes, which the round engine correctly rejected as an invalid ballot; the ballot instructions could say explicitly that ACCEPT carries no correction. No schema change is proposed. Seats ran one after another; every member echoed the revision and digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b517r3/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `cfg.json`, `slate.py`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: `disc-*`, `cr*`
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
