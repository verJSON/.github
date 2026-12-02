# 0355 — Archive the selected receipt read fault board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/.github/pull/2338#issuecomment-7334366628), published unedited at 2026-12-02T03:54:54Z.

The board approved the selected-review transport-fault correction at `7c403a6feca0c665493817ed0f121cdd42c6e992`. Failed reads block admission as evaluation faults and leave the head eligible for retry; observed invalid receipts remain refusals. Hosted behavior and the other correctness residuals remain open under [#2325](https://github.com/verJSON/.github/issues/2325).

This archive adds no decision, deployment, credential, or canary authority.

The [chair record](arb-record.md) has whole-file SHA-256
`a50f14ffe29db9c714b828889d7ec5af3f789476eeb9f10bcda2b6f95f0e1332`.
