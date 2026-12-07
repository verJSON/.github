---
date: 2026-12-07
id: 20261207T030000Z
refs: 2359
impact: patch
title: Record ADR 0386 application evidence for both public repositories
---

ADR 0386's three repository Actions policies are applied and verified in both public repositories under the required merge gate. This fragment is the application evidence record that ADR 0386 requires.

All three payloads are identical in both repositories. Full SHA-256 of the payload bytes:
- C `eb289d933983891149599e4eff907dfcf4712b95f0d73ddbb8e528802b393379`
- G `ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60`
- M `517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9`

**`verJSON/.github`**
- Policies: C `25180`, G `25181`, M `25182`, created at 02:00:06Z on 2026-12-07.
- Window: 02:00Z to 02:05Z, approved in https://github.com/verJSON/.github/issues/2359#issuecomment-7469385753. Evidence: https://github.com/verJSON/.github/issues/2359#issuecomment-7469469763.
- Positive: the required `gate-rearm` run 47732729947 succeeded, and merge-admission run 47732806971 got past Gate W on #2369.
- Negative: run 47733027499 of `ai-review-lifecycle-rearm` ended `startup_failure` with 0 jobs and the configured-policy denial.
- The run inventory was taken at 02:04:35Z, before the 02:05Z window end.

**`verJSON/verjson-git-runners`**
- Policies: C `25216`, G `25217`, M `25218`, created at 02:20:07Z.
- Window: 02:20Z to 04:20Z, approved in https://github.com/verJSON/.github/issues/2359#issuecomment-7469651754. Evidence: https://github.com/verJSON/.github/issues/2359#issuecomment-7469901770.
- The verification event follows ADR 0386 literally: a `synchronize` on queued Renovate PR #277.
- Positive: the cross-repository required `gate-rearm` run 47735291694 (`required_workflows/334613996`) succeeded, and merge-admission run 47735930277 got past Gate W.
- Negative: run 47736086579 ended `startup_failure` with 0 jobs.
- The run inventory was taken at 02:31Z.

**Records deferred by the ARB** (`arb-0386-r1` and `arb-0386-r2`, archived as ADR 0387 and ADR 0388):
- **Chronology.** `arb-0386-r1` reached consensus at `c13ed35`, and both repositories' policies were applied after that. #2368's head then moved by a base-only merge to `938769c`. `arb-0386-r2` re-bound the unchanged decision to that head before #2368 merged. ADR 0386's Status line describes the intended order, consensus at the merge head and then application. In the order that actually happened, application came before the re-binding.
- **Verification vehicle.** In `verJSON/.github`, the verifying event was the `opened` event of a new PR, #2369, not a factual update of a PR that was already queued. Decision 4 accepts `opened` as a verifying event.
