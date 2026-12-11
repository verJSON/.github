# ARB chair record — arb-email87c-r2: plain-text template renderer (verjson-email#87)

- **Run ID:** `arb-email87c-r2`.
- **Date:** 2026-12-11 (UTC)
- **Subject head:** verjson-email#87 at `9f1fe2918b30c59d82b4275512c155bc50487130` (base main `cea8d6a423b93c2cf1b2590f4c24385415660c57`); discovery ran at `509b42ee6813eb3d7c1e483ca704098734a13ccb`.
- **Verdict: APPROVED. verjson-email#87 may merge at exact head `9f1fe2918b30c59d82b4275512c155bc50487130`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `011c78974dabae905d5629b3fde11d7a70a7b2f1c1aaf2694e77fdf64b8f78ac` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-email#87":"9f1fe2918b30c59d82b4275512c155bc50487130"},"items":["M-1","D-1","C-1","R-1","R-2","R-3","R-4","R-5"],"ledger_slate_sha256":"011c78974dabae905d5629b3fde11d7a70a7b2f1c1aaf2694e77fdf64b8f78ac","run_id":"arb-email87c-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-email87c-r2`
- **Citation slate digest (SHA-256 of the fence body):** `8568f3842f49b5477fdbcda9ca426f0fd6bbea41252bf49884630f755c6e0f58`
- **Ledger slate digest:** `011c78974dabae905d5629b3fde11d7a70a7b2f1c1aaf2694e77fdf64b8f78ac`

## Charter and process

- **Question:** may verJSON/verjson-email#87 merge at its exact head under verJSON/.github ADR 0271? #87 adds a provider-neutral, fail-closed template renderer (verjson-email ADR 0011) so verjson-access can render its onboarding message from a signed-policy template and send it over any adapter, implementing verjson-docs ADR 0019's amendment of 2026-12-11 (onboarding message via @verjson/email).
- **Decision owner:** Pouya (pyousefi). This board's scope (ADR 0011 option C) was chosen under the owner's standing authority (portal, 2026-12-11), verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **History (earlier decision on the same PR):**
  - Boards arb-email87-r1 (`6e448d2`), arb-email87-r2 (`c96f633`) and arb-email87-r3 (`c9bf28d`, the round the owner authorized verbatim: "A (recommended): allow one more review round, limited to the fix at c9bf28d") each accepted the renderer core unanimously.
  - Each rejected HTML rendering for a new divergence between a hand-written HTML context scanner and a browser's tokenizer.
  - r2 and r3 escalated at the round limit. The r3 escalation was resolved as option C, recorded as dispositions in its run state and on #87, with the options, their risks and the reason in ADR 0011's Decision history.
  - HTML moved to verjson-email#88, which requires a structural design.
- **This decision:** fresh accounting (`template-rendering, plain text (ADR 0011 option C)`).
  - **Discovery at `509b42e`:** all three verified members said MERGE with no blocking defect. deepseek-v4-pro's first call returned an empty report after exhausting its output budget; it was recorded as a failed call and retried once.
  - **Proposals settled at `de4ba66`:**
    - unknown template parts refused;
    - subject also refuses C1, bidi and invisible format characters;
    - quoted error text clipped and control characters escaped;
    - `html` typed `never`;
    - ADR wording on plain text, renderer versus package versioning, empty output, and the adapter split (verjson-email#89).
  - **arb-email87c-r1 at `de4ba66`:** claude-sonnet and deepseek-v4-pro accepted all eight candidates. claude-opus asked to REVISE R-4 and M-1 because the public `renderTemplate` TSDoc was stale.
  - **Correction at `9f1fe29`:** TSDoc and subject error messages match.
  - **Budget:** r1 reserved 2 rounds and used 1; extended by 1 for the corrected head (`r2/extend.json`).
- **Chair checks (trusted runner, at `9f1fe29`):** `npm test` (vitest 181 passed, plus package-surface, TSDoc, README-example, changelog and release contracts), typecheck, lint, ADR index and NEXT base-to-head all passed.
- **Mutation proofs:** each of these fails a test:
  - removing the html refusal;
  - removing the unknown-part check;
  - removing the clip's truncation or escaping;
  - dropping any of the C1, bidi-embedding, ALM, zero-width, isolate or BOM ranges from the subject rule.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-11T19:24:34.510056+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T19:24:38.621294+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-11T19:24:40.821041+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-email#87 MAY merge at exact head 9f1fe2918b30c59d82b4275512c155bc50487130 (ADR 0011 option C). Discovery at 509b42e found no blocking defect; every proposal is settled as D-1, C-1 and R-1..R-5 state, the arb-email87c-r1 dissent on R-4 (stale renderTemplate TSDoc) is fixed at this head, and the change 509b42e..9f1fe29 introduces no new defect
- **D-1:** Decision (ADR 0011 option C, under the owner's standing authority): renderer TEMPLATE_RENDERER_VERSION 1.0.0 renders subject and plain text only; a template with an html part is refused with UnsupportedTemplatePartError (a TemplateRenderError, code template_part_unsupported, carrying part and rendererVersion) before any part is parsed or any input read, never silently dropped; EmailTemplate.html is typed never in 1.x and RenderedTemplate.html? stays, so HTML can return as renderer 1.1.0 in a package minor version without breaking a 1.0 caller; the hand-written HTML scanner and HTML escaping are removed entirely; options A, B and C, their risks and the reason for C are recorded in ADR 0011's Decision history with the owner's words verbatim; HTML moves to verjson-email#88, which requires a structural design (typed template AST or a spec-compliant parser with a strict allow-list) and carries all three rounds' findings as its corpus; chair mutation proof: removing the refusal fails a test
- **C-1:** Unchanged core (accepted unanimously in arb-email87-r1 and r2 as R-1, R-2, R-4..R-8): indexOf tokenizer, linear parsing; {{path}}/{{.}}/{{@root.path}} in the current scope only, own properties, no fall-through; {{#each}} up to depth 4, not in the subject; fail closed on malformed or unknown tags, missing, inherited, non-finite or non-scalar values, non-list blocks, non-string parts, templates over 200,000 characters, and rendering beyond 100,000 steps or 1,000,000 characters per part; parse every part before rendering any; only the HTML-specific reserved-character check was removed with the scanner
- **R-1:** Resolved (claude-opus P1, claude-sonnet F3): a template key other than subject, text and html is refused with TemplateRenderError ('unknown part'), never ignored, so a misspelt part (HTML, htmlBody, amp) cannot vanish from a message; tested; chair mutation proof: removing the check fails a test
- **R-2:** Resolved (all three members): the subject is refused, as written and as rendered, for C0 controls except tab, DEL and C1 controls (incl. NEL), U+2028/2029, bidi controls (U+061C, U+200E/F, U+202A-202E, U+2066-2069) and invisible format characters (U+200B-200D, U+2060-2065, U+FEFF); tests cover 17 characters both ways and keep tab; chair mutation proofs: dropping C1, bidi embeddings, ALM, zero-width, isolates or BOM each fail a test
- **R-3:** Resolved (claude-opus P4, deepseek-v4-pro P3): template text quoted in an error is clipped to 64 characters and its control characters are escaped as \\uXXXX, so an error never carries a line break or terminal control into a log; tested for long paths, malformed and unknown tags and CR/LF; chair mutation proofs: removing the clip or the escaping fails a test
- **R-4:** Resolved (claude-opus P2/P3/P5/P6, claude-sonnet F1/F2/F4/F5, deepseek-v4-pro P2): ADR 0011 says plain text has no markup or script context and that what a value may contain is the caller's input schema's job, states that TEMPLATE_RENDERER_VERSION is a contract version independent of the package (HTML would be renderer 1.1.0 in a package minor), that an empty rendered subject or text fails at send time with InvalidMessageError, and that header encoding and folding, subject length, line length, dot-stuffing and CRLF are the adapter's, tracked with the header guard in assertValidMessage and SES raw 8bit encoding in verjson-email#89; the public renderTemplate TSDoc and the subject error messages state the full subject rule and the unknown-part refusal (claude-opus's arb-email87c-r1 ballot); a table records every proposal's disposition; README and NEXT match
- **R-5:** Dispositioned (claude-sonnet F6, deepseek-v4-pro P4): the linear-time test keeps wall-clock measurement with its margin raised from 500 ms to 2 s at 100,000 characters; a super-linear (cubic) parser takes hours at that size, so the test still separates them while tolerating a slow runner

## Ballots

- arb-email87c-r1 (at `de4ba66`, slate `cfee9cc85aa04e7833e31be226aade434e8b97bc2ea5d212d1050118e227bdd0`): claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8, claude-opus REVISE R-4 and M-1 (stale renderTemplate TSDoc), corrected at `9f1fe29`.
- arb-email87c-r2: claude-opus ACCEPT ×8, claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8. Recorded response SHA-256: claude-opus `6ed93ebe9d10f8c19665aeaae09be4447bd7384fb47a849a042abf072fa7117b`, claude-sonnet `a26d50751dd13a716e2de304b8ef7b526b6961a85800ac812096a974ebf7d79d`, deepseek `7fa4c3e5f02c467c7551fb73650cabc08654c21e0bbb88d161ce036791198dfd`.

## Process accounting

10 counted-member substantive calls, 1 failed; provider-reported tokens: 3,204,641 input and 156,675 output; 1,300 s of accounted call time; 1 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/email87c/r2/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
