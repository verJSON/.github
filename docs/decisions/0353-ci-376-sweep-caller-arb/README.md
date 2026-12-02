# 0353 — Archive the CI merge admission caller board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [verjson-ci#376 chair record](https://github.com/verJSON/verjson-ci/pull/376#issuecomment-7333267612), published unedited at 2026-12-02T02:51:21Z.

The board approved the generated caller at
`839593bef8f81125a5a765427caceffd717634f0`. The plan job reads Actions
runs, checks, and statuses within the existing caller permissions. Evaluation can
record an eligible fingerprint after matching reads while sweep skipping is off.
Only a scheduled run with the skip variable set to exactly `true` can skip a head.

Before activation, the organization canary must demonstrate a late 180-second
filter timeout within the five-minute plan budget and an alert on a failed plan.
Expanded canaries and a seven-day before/after billing comparison remain open
under [#2323](https://github.com/verJSON/.github/issues/2323). Savings remain
unmeasured. Maintainers retain protected delivery authority.

The [chair record](arb-record.md) has whole-file SHA-256
`5fa4f886833f8af66f241cc97ed59c3c25a818f9e3e53462f72536d09e9b9277`.
