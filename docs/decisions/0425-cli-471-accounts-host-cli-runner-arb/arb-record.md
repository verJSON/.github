# ARB chair record — arb-cli471-r1: accounts-host lifecycle CLI runner (verjson-cli#471)

- **Run ID:** `arb-cli471-r1`.
- **Date:** 2026-12-13 (UTC)
- **Subject head:** verjson-cli#471 at `3533c074c1bd4c361907392310a5412cfb66ef19` (base main `1edea7addb9b7d392f5b95a76133348b03aebb66`). Discovery ran at `e9c9a9cb0d909621316cb178f5063853f64d63f2`.
- **Verdict: APPROVED.** verjson-cli#471 may merge at exact head `3533c074c1bd4c361907392310a5412cfb66ef19`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `dbaf237a50c87a2e9bf2b2902e80e0682bc10ad6be5c0ef7260db768f8a31244` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-cli#471":"3533c074c1bd4c361907392310a5412cfb66ef19"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9"],"ledger_slate_sha256":"dbaf237a50c87a2e9bf2b2902e80e0682bc10ad6be5c0ef7260db768f8a31244","run_id":"arb-cli471-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-cli471-r1`
- **Citation slate digest (SHA-256 of the fence body):** `af1ce83e54d3e21beb9c63c38838f116a8397952b279989c845e26e62a8be89f`
- **Ledger slate digest:** `dbaf237a50c87a2e9bf2b2902e80e0682bc10ad6be5c0ef7260db768f8a31244`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-cli#471 merge at its exact head?
  - **#471** closes verjson-cli#470. The accounts-host bundle (ADR 0054, sensitive class) renders `run-access.sh`, which runs the pinned verjson-access image's lifecycle CLI commands (plan, join, move, leave, author, approve, review, confirm, apply, verify, status, onboarding-message, verify-audit) against the host's own state directory, so the first onboarding cannot fork the ledger. It runs the image as the server does, gives network access only to the commands that call connectors, keeps named plans in the server's plans directory, stages signatures as files, holds the change lock and exits with the CLI's status. It also bumps the committed image pin to the verjson-access 50dcfd0 candidate (the image half of #468) and records both in an ADR 0054 amendment.
- **Decision owner:** Pouya (pyousefi). The owner's direction was "continue with the accounts onboarding and offboarding app goal" (portal, 2026-12-13). The standing authority (portal, 2026-12-11) covers the review.
- **Before discovery:** three independent claude-opus-5-5 code-reviewer passes (verjson-cli CLAUDE.md "review before push"). Pass 1 found that root's chown of a new plans directory inside the uid-1000 state directory could follow a swapped-in symbolic link, and an ADR wording error; pass 2 found that the replacement, an absolute setpriv mkdir, fails under the root-only data directory; both were fixed; pass 3 found none.
- **Discovery** (`e9c9a9c`):
  - claude-opus-5-5: MERGE, with proposals P1 (a container outliving its docker client releases the change lock), P2 (stale apply.lock) and P3 (#470's first-onboarding acceptance).
  - claude-sonnet-5-5: CHANGES. F1 is a defect: qualified step IDs (an account activation, an owned credential's own ID) were refused, so such a plan could not finish on the host. F2-F5 are proposals (a plans link to a directory, network evidence, on-host verification, credentials as files).
  - deepseek-v4-pro: CHANGES. 001 is a defect: a plans directory that is a link to a directory was not refused. 002 is a proposal on the image index evidence.
- **Chair dispositions** (head `3533c07`):
  - step IDs accept the qualified forms (printable ASCII, leading lowercase letter; the CLI refuses an ID the plan lacks);
  - any symbolic-link or non-directory plans is refused, before and after creating it;
  - the CLI runs in a container named `<stackName>-run-access`, refused while one from an earlier run exists, and stopped by the EXIT trap before the change lock is released when its docker client ended first;
  - the README and ADR amendment state connector credentials as files, the CLI source behind the network split, the stale apply.lock condition and the on-host smoke run;
  - follow-up issues verjson-cli#472 (tested apply.lock recovery) and #473 (on-host smoke run and guide before the first onboarding).
- **Review before push on the fix delta:** pass 4 found two defects in the new EXIT trap (a second signal or a failed standard-error write could skip the container stop); fixed (the trap ignores HUP, INT, TERM and PIPE, stops first and lets every message fail); pass 5 found none.
- **arb-cli471-r1, round 1:** all three members accepted every candidate.
- **Chair checks at the head** (trusted runner, Node 26.13.1), all passed with no blocking result from `prepare_review.py`:
  - `tests/secrets-access-*.test.ts`, 173 pass;
  - typecheck, eslint and prettier on the changed files;
  - shellcheck 0.12.0 at warning level on run-access.sh rendered from the committed accounts-host options;
  - the NEXT base-to-head check.
- **Not verified:** a run as root on a real host (setpriv against the root-only data directory, Docker bridge egress; #473), and the config digest against the registry (taken from the build log; transfer-image.sh fails closed on a mismatch).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T19:33:45.751609+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T19:33:50.161118+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T19:33:41.226523+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-cli#471 MAY merge at exact head 3533c074c1bd4c361907392310a5412cfb66ef19. Every discovery finding (claude-opus P1-P3; claude-sonnet F1-F5; deepseek-v4-pro 001-002), recorded at e9c9a9c, and the code-reviewer passes' findings are resolved or dispositioned as C-1 and R-1..R-9 state, and the change e9c9a9c..3533c07 introduces no new defect
- **C-1:** Contract conformance (all three checked): run-access.sh runs the pinned image by ID with the server's user, --read-only, --tmpfs /tmp, --cap-drop ALL and no-new-privileges, mounts state rw and trust root, credentials directory and stage ro, gets no standard input, gives --network bridge only to plan, join, move, leave, apply and verify (the commands verjson-access 50dcfd0 runs through connectors) and none to the rest, stages policy and signatures 0440 root:1000 under the root-only data directory, names plans under <state>/plans and never replaces one, takes .change.lock and refuses past .escalation before any stage, passes values only as quoted array elements, prints only what the CLI prints and exits with its status
- **R-1:** Qualified step IDs (claude-sonnet F1 defect): a plan's step ID is <person>:<connector>:<action> plus, for an account activation or an owned credential, a qualifier (verjson-access src/plan.ts 286-290; 'account' or the credential's own ID, any non-empty string), which the three-segment pattern refused, so confirm and onboarding-message could not finish such a plan on the host; step IDs are now one line of printable ASCII starting with a lowercase letter (checked in the C locale, so never an option), and the CLI refuses an ID the plan does not list; a test passes two qualified IDs, one with uppercase, dots, an underscore and a slash
- **R-2:** Symbolic-link plans directory (deepseek-v4-pro 001 defect, claude-sonnet F2): a plans that is a link to a directory passed test -d and was never refused, so the container would read or write plans elsewhere than the server lists; any link or non-directory plans is now refused whenever a plan is read or written, before and after the plans directory is created; tests cover a link to a file and a link to a directory
- **R-3:** Container outliving its client (claude-opus P1): the CLI now runs in a container named <stackName>-run-access; a run refuses while one from an earlier run exists, and when the docker client ends while its container still runs the EXIT trap stops that container before the change lock is released; after code-reviewer pass 4 the trap ignores HUP, INT, TERM and PIPE, stops first and lets every message fail; tests cover a leftover container, a client that ends first, an unwritable standard error and the normal case with no stop; the CLI's own apply.lock still prevents a second apply meanwhile
- **R-4:** Stale apply.lock (claude-opus P2): a killed CLI run can leave <state>/apply.lock, which has no liveness check; the rendered README and the ADR amendment state when it is stale (no <stackName>-run-access container and the server not applying) and that it is removed by hand until a tested recovery exists, tracked as verjson-cli#472
- **R-5:** On-host verification and #470's acceptance (claude-opus P3, claude-sonnet F4): the tests use a fake setpriv and Docker, so setpriv as root and bridge egress are unverified on a real host; verjson-cli#473 requires a recorded smoke run on verjson-accounts-1 (verify-audit, a plan that creates the plans directory with 1000:1000 0700, status) and the verjson-docs guide naming run-access.sh before Lightkeeper's first onboarding, and the ADR amendment says so; #471 closes #470 for the script, its first-onboarding acceptance carried by #473
- **R-6:** Network classification evidence (claude-sonnet F3): the ADR amendment cites the verjson-access 50dcfd0 source for the offline commands (engine.ts sign and messageFor from line 1936 touch only journal, ledger and audit; status is statusOf in status.ts, which imports no connector; welcome renders the policy's template; verify-audit reads files) and notes a wrong none fails closed; the tests assert none for each
- **R-7:** Connector credentials as files (claude-sonnet F5): run-access.sh passes no environment, so the README and ADR amendment state that every connector credential in the policy is a { file: /run/secrets/access/<name> } reference staged in <dataDir>/credentials, root-owned and readable by group 1000, as for the server
- **R-8:** Image pin evidence (deepseek-v4-pro 002, all three checked the config digest): the signed candidate manifest of verjson-access run 48892776771 (commit 50dcfd0) gives indexDigest sha256:542dae79... and linux/amd64 manifest sha256:0fe319ed...; that run's build log reports exporting config sha256:197ef2e9... with that manifest; both match the committed options; the manifest is inline in this ballot; the config digest is not read from the registry, and transfer-image.sh fails closed, removing what it loaded, unless the host then holds exactly appImageId; candidate retention ends 2027-03-09
- **R-9:** Review before push (verjson-cli CLAUDE.md): five independent claude-opus-5-5 code-reviewer passes ran before each push; passes 1 and 2 found a root chown a uid-1000 symlink swap could redirect, an ADR wording error and an absolute setpriv mkdir that fails under the root-only data directory, pass 4 found that a second signal or a failed stderr write could skip the container stop; each was fixed and the passes after them found none

## Ballots

- **arb-cli471-r1, round 1** (revision 1, slate `dbaf237a50c87a2e9bf2b2902e80e0682bc10ad6be5c0ef7260db768f8a31244`, head `3533c07`): claude-opus ACCEPT ×11, claude-sonnet ACCEPT ×11, deepseek ACCEPT ×11.
  - Recorded response SHA-256: claude-opus `a9ffe83a3c4f20b76bf9bdadf24aaafb896715e1eb4c0036d89277d1feb56e67`, claude-sonnet `d9273b38125b3abc9ad54be57960cd64070357d4a7a221b0209ca32994e117a6`, deepseek `ebe7c2bb808ce4e8415b196751c04d24d9d02523e01aad820de92354514d3128`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 4,193,524 input and 119,014 output tokens, as reported by the providers;
- 1,086 s of accounted call time;
- 10 actionable findings;
- no extension: the run approved in its first of two reserved rounds.

The five independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline; each found a distinct defect class (claude-sonnet the qualified step IDs against the CLI's plan.ts, deepseek-v4-pro the link to a directory), and the inline candidate manifest let every ballot check the image pin, so the shared evidence was sufficient.

## Files (`/home/aiciv/arb-runs/cli470/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
