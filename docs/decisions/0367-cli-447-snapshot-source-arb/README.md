# 0367 — Archive the CLI snapshot source-fix board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/verjson-cli/pull/447#issuecomment-7348186072), published unedited by `pyousefi` at 2026-12-02T14:13:18Z.

This archive preserves the completed board's conditional source-fix consensus for [CLI #447](https://github.com/verJSON/verjson-cli/pull/447) at `792d514acab2bdbe2b707f8c60bfa90e00ed7743`, compared with prior terminal implementation `996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c`. That comparison is the actual ledger delta baseline, not a claim about the current PR merge-base. The reviewed fixes synchronize the retained retry directory before SSH and bound trusted pinned verifier execution and owned-group retirement within the original deadline.

Three observed actual models accepted both candidates with `APPROVED_WITH_CONSTRAINTS`; the adopted v3 state-bound validator reports consensus. All twelve original delivery conditions remain verbatim and pending, with `delivery_conditions_clear=false` and `next_action=RUN_VERIFICATION`. The compatibility conditions supplied no `target_stage`; none is assigned here. Five rounds remained reserved against the then-authorized ceiling of five, with zero remaining. This record applies only to its original head; it carries no vote forward to a later head.

The record retains both failed initial-feedback style checks and the unnecessary explicitly authorized assessment re-request. Initial complete fenced feedback remains advisory as returned, was never repaired or converted into a formal ballot, and contributed no formal vote. The original still-open round resumed for its three first formal ballots without reinitialization, renaming or budget reset. Formal raw ballots were strict JSON and officially recorded unchanged.

The record's structured model identity evidence is noncryptographic. The publication companion and balloted v3 ledger have distinct digests. Publication and archival supply no new decision or human ratification, no unconditional source or delivery clearance, and no live backup, physical durability, native verifier/OpenBao/Docker, restore/recovery, initialization, cutover, release, deployment, credential issuance, account enrollment, access or network authority. Custody remains `NOT_READY`; CLI #429 and #417 remain open. Trusted pinned verifier same-group cleanup is not a general hostile-process or session-escape sandbox. All independent review, citation, receipt, readiness, platform review, current-head CI and merge gates remain required.

The [chair record](arb-record.md) has whole-file SHA-256
`bba089904298f9dccc380a9f904f04313b500e21eec8332a3a7ed7e31434e0d4`.

Its run id is `arb-verjson-cli-447-792d514-20261202`. The publication-fence digest is `fbebb814717db391686776f41d07ad49429ba951c9cf9384ca52a2378a1fef88`; the original balloted-slate digest is `ca5890c4ba0d84c31790a89aac6e0e1f3c58d7c2002e93559619f3f884856f4f`.
