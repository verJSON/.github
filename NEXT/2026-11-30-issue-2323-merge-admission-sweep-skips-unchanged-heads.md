---
date: 2026-11-30
issue: 2323
impact: minor
title: Skip unchanged heads in the scheduled merge-admission sweep
---

The 15-minute merge-admission sweep no longer starts a hosted evaluation for a head whose
last evaluation still answers for it. Each evaluation now digests every input the
canonical assertion reads for its head (pull requests and their file lists, reviews,
reviewer permissions, every check run except the producer's own in-progress, successful,
or stale `merge-admission` checks (the set the assertion sets aside), commit statuses,
workflow runs, the base ref's rules and each workflows ruleset's version, and the
evaluation code itself) before the assertion runs and again after its verdict, and, when
both reads agree (a change still in place at the second read leaves no record), records
that fingerprint with the verdict on the bound-App
`merge-admission` check: on the success completion, or, for a gate refusal (exit 3-6), on
the check it leaves in progress. Event-driven evaluations take and record it too.

Skipping is off by default: it applies only where the repository variable
`MERGE_ADMISSION_SWEEP_SKIP` is exactly `true` (compared case-sensitively in shell; any other
value, or none, keeps today's full sweep), and setting it to `false` rolls it back at any
pinned contract that contains the switch. With it on, on a scheduled run only, the plan job
drops a head when its current inputs digest to the
recorded fingerprint, its newest `merge-admission` check is that bound-App record in the
state the record claims, and the evaluation is not within 45 minutes of its six-hour
ceiling. Any other case, any unreadable input, or a filter that fails evaluates the head
as before. Event-driven runs and manual dispatches never skip a head, and the required
check, its fail-closed states, and every trigger are unchanged. A sweep that verifies
every head unchanged counts as the outage monitor's heartbeat. Where skipping is on, a sweep
with N unchanged open heads runs one plan job instead of N + 3 jobs; billed savings are
claimed only after the 7-day billing comparison on #2323 (ADR 0260, 2026-11-30 amendment).
