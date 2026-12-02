# 0356 — Archive the npm toolchain qualification board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [CI #363 chair record](https://github.com/verJSON/verjson-ci/pull/363#issuecomment-7334776915), published unedited at 2026-12-02T04:18:38Z.

The board approved the implementation at
`37a64d3c2e7cfb5cc88994c3eb76e3670e956c49` with external delivery conditions.
Actual npm 11.21.3 was qualified locally on Node 24.22.2. The initial root launcher
timing failure and subscriber umask fixture failures remain disclosed; the
comparison did not establish a prior-npm full-suite reproduction.

The passing root run used eight-CPU affinity. The gateway tests passed with
both compared npm binaries under umask 022 after the initial umask 077 failure.

Protected delivery still requires passing root and subscriber checks and the
review receipt on that exact head. A hosted npm 11.21.3 claim requires evidence
of that binary from the hosted job. The archive adds no decision, merge, release,
or deployment authority, and does not declare those conditions satisfied.

The [chair record](arb-record.md) has whole-file SHA-256
`87b9945f06d0dd674bfc89912b1d2c7505977a2b93957dbd9b2ae1b75fe36c18`.
