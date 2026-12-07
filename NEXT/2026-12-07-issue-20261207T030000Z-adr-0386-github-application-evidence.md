---
date: 2026-12-07
id: 20261207T030000Z
refs: 2359
impact: patch
title: Record ADR 0386 application evidence for verJSON/.github
---

ADR 0386's three repository Actions policies are applied and verified in `verJSON/.github`. ADR 0386 requires an evidence record for each application, and this is the one for this repository. `verjson-git-runners` gets its own fragment on a separate pull request.

**Window.** The window ran from 02:00Z to 04:00Z on 2026-12-07 and was approved in https://github.com/verJSON/.github/issues/2359#issuecomment-7469385753. The work ran from 02:00Z to 02:05Z. Evidence: https://github.com/verJSON/.github/issues/2359#issuecomment-7469469763.

**Policies.** The creates were issued at 02:00:06Z. The API records the policies as created between 02:00:07Z and 02:00:09Z. Full SHA-256 of each payload:
- C `25180`: `eb289d933983891149599e4eff907dfcf4712b95f0d73ddbb8e528802b393379`
- G `25181`: `ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60`
- M `25182`: `517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9`

**Positive results on #2369.**
- The required `gate-rearm` run 47732729947 succeeded. Its workflow is `required_workflows/332376738`, the required workflow sourced from `verJSON/.github` itself.
- `merge-admission-trigger` run 47732729959 succeeded.
- Merge-admission run 47732806971 got past Gate W.

**Negative witness.** Run 47733027499 of `ai-review-lifecycle-rearm` ended `startup_failure` with 0 jobs and the configured-policy denial.

**Run inventory.** The inventory cutoff was 02:04:35Z, inside the window. No run on an omitted path executed a job.

**Records deferred by the ARB** (`arb-0386-r1` and `arb-0386-r2`, archived as ADR 0387 and ADR 0388):
- **Chronology**, all times UTC on 2026-12-07:
  - 01:59:23Z: the `arb-0386-r1` approval was reported on #2368.
  - 02:00:07Z: the policies in this repository were created.
  - 02:10:24Z: the r1 consensus citation was posted at `c13ed35`.
  - 02:14:37Z: a base-only merge moved #2368's head to `938769c`.
  - 02:31:37Z: `arb-0386-r2` re-bound the unchanged decision to `938769c`.
  - 02:49:22Z: #2368 merged.

  ADR 0386's Status line describes the intended order: consensus at the merge head, then application. In fact, application here came before the r1 citation was posted and before the re-binding.
- **Verification vehicle.** The verifying event was the `opened` event of a new PR, #2369, not a factual update of an already-queued PR. Decision 4 accepts `opened`.
