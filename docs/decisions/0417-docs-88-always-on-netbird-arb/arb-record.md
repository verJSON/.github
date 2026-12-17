# ARB chair record — arb-docs88-r2: verjson-docs #88 always-on NetBird (verjson-docs#88)

- **Run ID:** `arb-docs88-r2`.
- **Date:** 2026-12-12 (UTC)
- **Subject head:** verjson-docs#88 at `9167da3d52d4be50b3ce884605b91a31c2326bcf` (base main `50681411270d26ae2605e2c174669ec9ca2f167d`); discovery ran at `67fc4c4b829e8b0014aa7eb9c1bc9de5b16f4d39`.
- **Verdict: APPROVED. verjson-docs#88 may merge at exact head `9167da3d52d4be50b3ce884605b91a31c2326bcf`.** All verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `3e1204fb4dc248f6336512ef43b4b8b1eefe512c369ab121a3004353cb1e9c36` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#88":"9167da3d52d4be50b3ce884605b91a31c2326bcf"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"3e1204fb4dc248f6336512ef43b4b8b1eefe512c369ab121a3004353cb1e9c36","run_id":"arb-docs88-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-docs88-r2`
- **Citation slate digest (SHA-256 of the fence body):** `4fc26c30322614c009cbd191ea692574af2110406efae7c40241509a693e4b40`
- **Ledger slate digest:** `3e1204fb4dc248f6336512ef43b4b8b1eefe512c369ab121a3004353cb1e9c36`

## Charter and process

- **Question:** merge adjudication under verJSON/.github ADR 0271 for verjson-docs#88, which adds ADR 0034 (one always-on NetBird client per workforce device), the guide "Connect to the mesh from Windows and WSL" with its Windows scheduled-task check and WSL profile check, tests, `.gitattributes` and an OmniRoute guide update, for the owner's requirement on verjson-docs#87.
- **Discovery** at `67fc4c4`: claude-opus-5-5 (D1-D8, P1-P6), claude-sonnet-5-5 (D1-D7, P1-P9) and deepseek-v4-pro (ARB-88-01..06), all CHANGES. The chair verified each finding against the head, the NetBird v0.85.0 source and Microsoft's Task Scheduler schema. Among them: an unprompted Idle client, a profile check that could stall or corrupt shells, unlock-trigger children out of schema order, a machine-global task name, the default execution policy, and ADR dependencies on proposed records. Fixed at `718ffcc`.
- **arb-docs88-r1** (slate `2885f0f082b1b7711581d3d5a209f90beae46fb5691fbab894dd58baadaa1302`, round 1 at `718ffcc`): CHANGES_REQUESTED. claude-opus asked to revise C-1, R-2, R-5, R-6 and M-1, and deepseek-v4-pro R-3 and M-1; claude-sonnet accepted all. The corrections (stdin from `/dev/null`, a single quoted launch string, the acceptance scope naming ADR 0029, ADR 0019 and ADR 0030 decision 5, and colleagues' installation gated on the first Windows run) are at `9167da3`.
- **This run, arb-docs88-r2:** a scoped delta round chained to r1 (budget extended by one round under the owner's standing authority, recorded in the accounting log). Unanimous ACCEPT.
- **Dispositioned, not fixed:** no review host can run Windows. ADR 0034 and the guide disclose it, and only the owner installs the startup checks until the first Windows run passes and is recorded on verjson-docs#87.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-12T18:18:14.817640+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-12T18:18:19.385909+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-12T18:18:10.994258+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Two providers among counted members: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-docs#88 MAY merge at exact head 9167da3d52d4be50b3ce884605b91a31c2326bcf. Every discovery finding (claude-opus D1-D8, P1-P6; claude-sonnet D1-D7, P1-P9; deepseek-v4-pro ARB-88-01..06), recorded at 67fc4c4, is resolved or dispositioned as C-1 and R-1..R-6 state, the arb-docs88-r1 dissent (claude-opus on C-1, R-2, R-5 and R-6; deepseek-v4-pro on R-3) is fixed at this head, and the change 67fc4c4..9167da3 introduces no new defect
- **C-1:** Design (ADR 0034): one NetBird client per workforce device, on the host OS (Windows MSI service, Automatic), never inside WSL; SSO-only sign-in with no script signing in and no setup key or other NetBird secret on the device (the client's own session state is expected); a user-installed, per-user startup check (logon, unlock, resume, Modern Standby exit) and an interactive-shell WSL check that tell the person to run netbird up; admission posture checks only once proposed ADR 0029 is accepted (at least minimum client and OS version, the floor following ADR 0028's pin with 14 days' notice), checked from the peer export until then; mesh first for server SSH with the provider console as break-glass; membership and group moves are ADR 0019 grants; ADR 0032 does not apply; the acceptance scope names its three proposed dependencies (ADR 0029 for enforcement, ADR 0019 for grants and leavers, ADR 0030 decision 5 for the hand-set auto_groups interim) with what happens if one changes, and says the scripts have not yet run on Windows and only the owner installs them until that first run passes
- **R-1:** Status classification (claude-opus D1, claude-sonnet P1/P2/P8): both checks read `netbird status --json` and classify by daemonStatus (present since NetBird 0.70): NeedsLogin/LoginFailed/SessionExpired -> login needed (10); nonzero exit or 'failed to connect to daemon' -> service down (11); Idle -> disconnected (16), which now offers netbird up; Connected with management and signal connected -> connected (0); anything else -> not connected (13). The Windows check parses only stdout as JSON so stderr log lines cannot spoil it; the WSL check cuts off a hung netbird.exe after 5 s and treats exit 126/127 as not runnable (12). Shared fixtures run both scripts on every case
- **R-2:** Shell safety (claude-opus D3, claude-sonnet D1/D2, deepseek ARB-88-02/06): the WSL check never waits by default (--wait opts in), stops waiting for netbird.exe after 5 s, runs it with stdin from /dev/null so an interop process in timeout's background process group cannot be stopped by the terminal (claude-opus, arb-docs88-r1), and writes only to stderr; the guide's snippet runs only in interactive shells (case $- in *i*), ends in || true so set -e cannot end the shell, and exports NETBIRD_CHECK_PROBE; .gitattributes keeps *.sh LF; a test sources the snippet from the guide itself under set -e in non-interactive and interactive bash
- **R-3:** Scheduled task (claude-opus D2/D8/P2, claude-sonnet D7/P4/P5/P9, deepseek ARB-88-01): each trigger's children follow the Task Scheduler schema sequence (SessionStateChangeTrigger now UserId, Delay, StateChange), checked by a test against the sequences from Microsoft's schema; each person registers their own task, \verJSON\NetBird check <SID>, with the SID as UserId in the principal and triggers (local, domain and Entra accounts); registration runs with -ExecutionPolicy Bypass for that run; the dialog has a topmost owner; Yes opens a console that stays open running netbird up, launched with one argument string in which the path is single-quoted inside a double-quoted -Command, because Windows PowerShell 5.1 does not quote -ArgumentList elements (deepseek-v4-pro, arb-docs88-r1), with a test of the command line for a path with a space and an apostrophe; the log keeps 200 lines
- **R-4:** WSL detection (claude-opus P5/P6, claude-sonnet P3/P9): WSL is recognised by WSL_DISTRO_NAME or the WSLInterop / WSLInterop-late registration (so sudo -i works); a duplicate client counts only as a Linux netbird binary or a wt0 that is a tun or WireGuard device, never an interface merely named wt0 as mirrored mode might show; the probe failure names both causes (group membership, WSL networking); the interval stamp lives in XDG_RUNTIME_DIR or ~/.cache, not /tmp
- **R-5:** ADR and guide accuracy (claude-opus D4/D5/D7/P1/P4, claude-sonnet D3/D4/D5/P6/P7/P9, deepseek ARB-88-03/04): ADR 0034's acceptance scope names its three proposed dependencies and what happens if one is rejected or changed (claude-opus, arb-docs88-r1); it makes enforcement conditional on ADR 0029's acceptance and defers further gates to it, cites proposed ADR 0019 for membership, group moves and leavers (made by the owner for the lifecycle and recorded until 0019 is accepted), and proposed ADR 0030 decision 5 for the hand-set auto_groups interim, gives 14 days' notice before the version floor rises, words the credential rule around the client's own session state, records the ADR 0028 inventory change without amending ADR 0028, and cites where the standing direction is recorded; the guide verifies WSL reachability (with the WSL client stopped) before any removal, records group moves as grants, marks dev-1-operators as pending verjson-vpn-policy#25 with its expiry, hedges the networking and DNS claims, and states it is not yet verified on Windows; the OmniRoute guide sends Windows users to the new guide and puts groups on the user
- **R-6:** Tests, CI and the Windows run (claude-opus D6/D8/P3, claude-sonnet D6/D7, deepseek ARB-88-05): CI runs the shell check's 21 non-tool tests against a stand-in netbird.exe; the PowerShell, dialog-branch (AssumeYes/AssumeNo) and shellcheck cases run where pwsh and shellcheck exist, and REQUIRE_NETBIRD_TOOLS=1 makes them fail instead of skip (the chair's run: 31/31 with PowerShell 7.5.4 and shellcheck 0.11.0, PSScriptAnalyzer 0 findings, six mutations each caught); the daemon-down fixture writes to stderr. Dispositioned, not fixed: no review host can run Windows, so the ADR's acceptance scope and the guide's Status both say the scripts have not yet run on Windows and that only the owner installs the startup checks until their first run passes and is recorded on verjson-docs#87; the guide lists what that run covers (registration as a standard user with Export-ScheduledTask, each trigger in the task history, both dialogs with Yes opening netbird up under Windows PowerShell 5.1, and the WSL check in a real interactive shell for a connected and an expired client), and a problem it finds is fixed before colleagues are asked (claude-opus, arb-docs88-r1); installing pwsh on the self-hosted docs runner is left to a CI change outside this PR

## Ballots

- arb-docs88-r1 (slate `2885f0f082b1b7711581d3d5a209f90beae46fb5691fbab894dd58baadaa1302`, at `718ffcc`): CHANGES_REQUESTED. claude-opus REVISE M-1, C-1, R-2, R-5, R-6 and ACCEPT R-1, R-3, R-4; claude-sonnet ACCEPT ×8; deepseek-v4-pro REVISE M-1, R-3 and ACCEPT the rest.
- arb-docs88-r2: claude-opus ACCEPT ×8, claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8. Recorded response SHA-256: claude-opus `b722c8d2ecfede2b856e8aa6db42d34ad71b0e11df2b07fbc6a33a85a1238129`, claude-sonnet `15d6510c9a79eaf9c89998f5cd2f9f12cad044f2588bf3e8fe6241892f2484f6`, deepseek `88d786c6071ecef869b7fe0d85f59412096cac04e01351430912305599df55ca`.

## Process accounting

9 counted-member substantive calls, 0 failed; provider-reported tokens: 6,507,185 input and 212,465 output; 1,928 s of accounted call time; 41 actionable findings. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Communication-contract assessment

No schema change is indicated for this board.

## Files (`/home/aiciv/arb-runs/anywhere/docs88/b2/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes, `slate.json`, `draft.json`, `ledger.json`, `packet.json`, `checks.json`, `prepare*.json`, prompts, ballots, `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`, this record.
