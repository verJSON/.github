---
date: 2026-12-07
id: 20261207T030500Z
refs: 2359
impact: patch
title: Record ADR 0386 application evidence for verjson-git-runners
---

ADR 0386's three repository Actions policies are applied and verified in `verJSON/verjson-git-runners`. This fragment is the evidence record ADR 0386 requires for this application. The `verJSON/.github` application has its own fragment on a separate pull request.

**Window.** The window was approved in https://github.com/verJSON/.github/issues/2359#issuecomment-7469651754 and ran from 02:20Z to 04:20Z on 2026-12-07. The work ran from 02:20Z to 02:31Z. Evidence: https://github.com/verJSON/.github/issues/2359#issuecomment-7469901770.

**Policies.** The create requests went out at 02:20:07Z, and the API records the policies as created between 02:20:10Z and 02:20:12Z. Each payload is byte-identical to the one applied in `verJSON/.github`:
- C `25216`: `eb289d933983891149599e4eff907dfcf4712b95f0d73ddbb8e528802b393379`
- G `25217`: `ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60`
- M `25218`: `517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9`

**Verification vehicle: a deviation from line 87.** ADR 0386 line 87 names a Renovate update of an already-queued PR. No Renovate push happened during the verification period (02:20Z to 02:31Z), so the operator produced both `synchronize` events on queued Renovate PR #277:
- `50974eb`: an update from `main` at 02:20:49Z.
- `47870bb`: the operator's own commit at 02:23:31Z. It added the NEXT fragment that the required changelog check needs.

The trigger and the event type match what line 87 intends, but the actor does not.

**Positive results** at `47870bb`:
- Required `gate-rearm` run 47735291694 succeeded. It comes from `required_workflows/334613996`, sourced cross-repository from `verJSON/.github` at ruleset pin `24db445f`. This settles the cross-repository question that decision 2 left unproven.
- `merge-admission-trigger` run 47735291713 succeeded.
- Merge-admission run 47735930277 evaluated Gates A, W, B and C, and stopped only at Gate R.

**Negative witness.** A body edit on #277 started `ai-review-lifecycle-rearm`. Run 47736086579 ended `startup_failure` with 0 jobs and the configured-policy denial.

**Run inventory.** Cutoff 02:31Z, inside the window. No run on an omitted path executed a job.

**Chronology.** These policies were created at 02:20Z. At that point #2368's head had already moved to `938769c` (02:14:37Z), and `arb-0386-r2` had not yet re-bound consensus to that head (02:31:37Z). So this application took place while the merge head had no bound consensus. The decision itself was unchanged, as ADR 0388 records.
