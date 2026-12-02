# 0352 — Archive the OpenBao snapshot and isolated recovery design board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [verjson-cli#429 chair record](https://github.com/verJSON/verjson-cli/issues/429#issuecomment-7332917137), published unedited at 2026-12-02T02:31:17Z.

The board approved the design for online snapshots and isolated recovery against
CLI revision `0bc015ee39f01e45af3015049d7c40b1a4f608a8`. Its vote was
design-only (`implementation_reviewed: false`). Future implementation review,
owner ratification, and deployment authorization remain separate decisions.
Both [#429](https://github.com/verJSON/verjson-cli/issues/429) and
[#417](https://github.com/verJSON/verjson-cli/issues/417) remain open.

Live use still requires independent storage and retrieval evidence, key and
verifier enrollment, qualified exports and a fenced handoff, approval of the
recovered-realm authorization ceremony, and isolated recovery drills with
measured cleanup. The published record retains the full conditions on migration,
host changes and destructive restore.

The [chair record](arb-record.md) has whole-file SHA-256
`bffe4a4106bed65fd0a215b6c8707d91354703683528b5851a060c74b10a04a2`.
