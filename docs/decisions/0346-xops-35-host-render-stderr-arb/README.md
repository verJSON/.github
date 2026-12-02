# 0346 — Archive the xops host-render stderr board

- **Date:** 2026-12-02
- **Status:** Accepted; exact-head technical approval, subject to existing delivery controls
- **Related:** [extreme-operations-dot-ai#34](https://github.com/verJSON/extreme-operations-dot-ai/issues/34)
- **PR reviewed:** [extreme-operations-dot-ai#35 at 374c326](https://github.com/verJSON/extreme-operations-dot-ai/pull/35/commits/374c326fb2d5e4a68a2f68ac5acbc94b527b8f95)
- **Archive run:** `arb-xops-34-374c326-20261202-r1`
- **Engine run:** `xops-34-374c326-20261202-r1`
- **Chair artifact SHA-256:** `0efcb5ccff12bae231ef644ce3122b77ba9eedc36f5fcbd61a34d89fe542a93a`
- **Canonical archive slate SHA-256:** `1c0d722e8e50d1bf9eb563a09897f68e89977e0a9006e4d75c950f9263519f18`
- **Balloted ledger slate SHA-256:** `ddb650aa9532ef0a1bc3d6a9a20ebaab97e79b0445e77c6bec94c9d99b03c41e`
- **Independent source channel:** [Chair outcome on xops#35](https://github.com/verJSON/extreme-operations-dot-ai/pull/35#issuecomment-7330762741), published before this archive's first commit
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md))

The [chair record](arb-record.md) reproduces the frozen source artifact byte for byte. GPT-6.2-astra, Claude Opus 5.5 and Grok 4.7 Build each accepted the same pinned slate. The post-verdict delta found no source change. The archive identifier adds the gate-required `arb-` prefix; the engine run, ballots and ledger remain unchanged, as the record explains.

This README archives that decision and makes no new decision. Approval covers the scoped stderr-disconnect fix at the pinned head. Protected merge admission, heavy CI and operator deployment verification remain required; archiving does not claim those controls have passed or that the wrapper is deployed.
