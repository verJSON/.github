# ARB chair record — arb-infra-npmrc-r1: toquorum-infra nonprod operator script npm config fix (toquorum-infra#38)

- **Run ID:** `arb-infra-npmrc-r1`
- **Date:** 2026-12-16 (UTC)
- **Subject head:** toquorum-infra#38 at `1b110edc81e1582cbc7b70300e091bb672be0740` (base main `e9e95ef264d3323ded278bba76104f143aeee16e`). Discovery ran at `1663c656ba7aa2cab62929291d8a3de35a040778`.
- **Verdict: APPROVED.** toquorum-infra#38 may merge at exact head `1b110edc81e1582cbc7b70300e091bb672be0740`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `c08a59fd4b245ddd8bc4bc4d20920026782577d36c0177e7cdc03dcdb634cfda` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum-infra#38":"1b110edc81e1582cbc7b70300e091bb672be0740"},"items":["M-1","C-1","R-1","R-2","R-3"],"ledger_slate_sha256":"c08a59fd4b245ddd8bc4bc4d20920026782577d36c0177e7cdc03dcdb634cfda","run_id":"arb-infra-npmrc-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-infra-npmrc-r1`
- **Citation slate digest (SHA-256 of the fence body):** `c46c6bce82e159cd3a0d26e7d3d628077c9a7f45fdf9aa569812255c2f86b9c5`
- **Ledger slate digest:** `c08a59fd4b245ddd8bc4bc4d20920026782577d36c0177e7cdc03dcdb634cfda`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum-infra#38 merge at its exact head? It closes toquorum-infra#37. The nonprod operator script from #35 (ADR 0446) passed `/dev/null` as both npm `--userconfig` and `--globalconfig`. npm 10.8.2 and 11.21.3 refuse that, so the operator's `--dry-run` (toquorum#1009 step 7) stopped before the preview.
- **Scope:** narrow, this change only. Everything else in the script was adjudicated by `arb-infra-opscript-r9`.
- **Direction:** the team lead instructed a minimal fix. It was decided under the standing authorities, quoted verbatim:
  - Pouya, portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Pouya, portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **Options** (C-1):
  1. two distinct empty files in the run's temporary directory (chosen);
  2. `--userconfig /dev/null` alone (rejected: the global npmrc would be read);
  3. `NPM_CONFIG_*` variables (rejected: the allow-listed environment refuses them, and two files would still be needed).
- **Discovery** at `1663c65`: claude-opus-5-5, claude-sonnet-5-5 and deepseek-v4-pro all returned MERGE.
  - claude-opus raised OPUS-NPMRC-1 to -4 and claude-sonnet ARB-S55-1 to -3, all alignment checks or proposals. deepseek-v4-pro had no findings.
  - An independent claude-opus-5-5 code review reported NO DEFECTS.
  - The proposals were adopted at `1b110ed`: a stricter npm stub, the comment naming npm 10 and 11, and ADR 0004 wording on project-level and builtin npmrc. OPUS-NPMRC-4 was dispositioned with no change (R-2).
- **Chair checks at the head** (`prepare_review.py`, Node 26.15.0), with no blocking result: the gcp build, all 51 infra tests, `bash -n` and shellcheck `-S warning`.
- **Local verification:**
  - npm 10.8.2 and 11.21.3 both reproduce the refusal. With two distinct empty files and a sentinel `~/.npmrc`, only the `cli` config source is loaded.
  - With the old script and the new stub, 14 script tests fail. Three mutants (no `--globalconfig`, the `--userconfig=` spelling, one file for both) each fail the same 14.
- **Not verified:** the script itself was not run, and nothing touched GCP or Cloudflare. The operator reruns `--dry-run` at the merge SHA.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 3912a36040fa40df92c982fcf3de4007005b989b363b67e4e0cce215e5a85f53 (resolver-manifest-v1)
- binding_sha256: 110ea525076fde095ec21f80e91ea7bcaa519fdc6a6517725a0b70e2015b9deb (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@56a5d23b580cd9033cf2dec5fea73f8f98ea86b1:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-16T15:02:07.039422+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-16T15:02:10.871953+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-16T15:02:05.349925+00:00; every call's API response `model`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum-infra#38 MAY merge at exact head 1b110edc81e1582cbc7b70300e091bb672be0740. It closes toquorum-infra#37 as C-1 states, its tests are as R-1 states, every discovery finding recorded at 1663c65 is resolved or dispositioned as R-2 states, the change 1663c65..1b110ed (stub strictness, comment and ADR wording) introduces no new defect, and the verification boundary is as R-3 states
- **C-1:** Fix: the script creates workdir=$(mktemp -d) and its EXIT trap before npm ci (nothing earlier uses workdir; the script cd's to the repo root first), creates two distinct empty files $workdir/npmrc.user and $workdir/npmrc.global under umask 077, and passes them as --userconfig and --globalconfig; the later rollback trap still removes the directory; no environment variable is added, so the allow-listed environment is unchanged. Options: (1) two distinct empty files, chosen; (2) --userconfig /dev/null alone, rejected because the global npmrc would be read; (3) NPM_CONFIG_* variables, rejected because the allow-listed environment refuses extra variables and two files would still be needed
- **R-1:** Regression tests: the npm stub refuses one file as both configs (npm's double-loading error), a config path that is not an empty regular file (so /dev/null), npm ci without both files, and the --flag=value spelling; the dry-run test requires both files in the run's temporary directory and an empty TMPDIR afterwards. With the old script 14 script tests fail; three mutants (no --globalconfig, --userconfig=, one file for both) each fail the same 14; with the fix 51/51 pass on Node 26.15.0, tsc passes, bash -n passes and shellcheck 0.10.0 -S warning is clean (four pre-existing info notes, unchanged)
- **R-2:** Discovery dispositions: claude-opus OPUS-NPMRC-1 and claude-sonnet ARB-S55-1 (a project-level gcp/.npmrc) are resolved: .gitignore does not ignore .npmrc and the clean-tree check (git status --porcelain --untracked-files=normal) refuses an untracked one, as ADR 0004 now states; ARB-S55-2 (npm's builtin npmrc) is resolved by ADR 0004 saying it is still read if present and neither host install ships one; OPUS-NPMRC-2 (comment named npm 10 only) is fixed; OPUS-NPMRC-3 and ARB-S55-3 (stub strictness) are fixed as R-1 states; OPUS-NPMRC-4 (a TMPDIR containing a space breaks the test regex) is dispositioned as not applicable to the Linux CI and test TMPDIR, no change; deepseek-v4-pro had no findings. Independent claude-opus-5-5 code review at the discovery head: NO DEFECTS; its notes (harness returns tmp; #37 is the issue; a relative TMPDIR resolves against the repo root the script cd's to; comment wording, fixed) need no further change
- **R-3:** Verification boundary: the chair reproduced the refusal with /dev/null twice on npm 10.8.2 and 11.21.3, and with two distinct empty files and a sentinel ~/.npmrc saw npm config list show only the cli source and config get registry return the default registry; the script itself was not run and nothing touched GCP or Cloudflare; the operator reruns --dry-run at the merge SHA in the open owner session; NEXT.md records the change

## Ballots

- **Round 1** (revision 1, slate `c08a59fd4b245ddd8bc4bc4d20920026782577d36c0177e7cdc03dcdb634cfda`): claude-opus ACCEPT ×5, claude-sonnet ACCEPT ×5, deepseek ACCEPT ×5.
  - Recorded response SHA-256: claude-opus `640ceeedcf83e2df5a5bd9d753e32df7767fd2aa629a0c982558ef44b60b89d4`, claude-sonnet `17767ff89999d70da95bb1085ad38923b3e9a213201962dbaf068469368838de`, deepseek `bc17fa81335452df20b6c89748b85d4c5f909d0e66cf7f66eb2f603c790d2c4f`.
- **Retained dissent:** none.

## Delivery conditions

1. **The operator reruns `--dry-run`** at #38's merge SHA in the owner session, and records on toquorum#1009 that `npm ci` passes and the preview is reached (R-3).

## Process accounting

The decision's log covers this run:
- 6 substantive calls by counted members (three discovery, three ballots), 0 failed;
- 317,192 input and 62,460 output tokens, as reported by the providers;
- 751 s of accounted call time;
- 7 actionable findings;
- 2 rounds reserved, 1 used.

The independent code review and the provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. A charter that stated the narrow scope and named the out-of-scope adjudication (ADR 0446) kept every finding on the change, and the board converged in one round. The defect itself came from a test stub that accepted any npm arguments; the stub now refuses what npm refuses. That points at test fidelity, not at the board's contract.

## Files (`/home/aiciv/arb-runs/npmrc-fix/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and review: `PROMPT.md`, `CR-PROMPT.md`, `disc-*`, `cr1.*`
- Ledgers and packets: `draft0.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare-plan.json`, `prepare.json`, `BALLOT.md`, ballots in `r1/`
- Results: `submit-r1.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
