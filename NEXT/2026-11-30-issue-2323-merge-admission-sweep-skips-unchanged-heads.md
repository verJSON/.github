---
date: 2026-11-30
issue: 2323
impact: minor
title: Record each merge-admission evaluation's input fingerprint on its check
---

Each merge-admission evaluation now digests every input the canonical assertion reads for
its head (pull requests and their file lists, reviews, reviewer permissions, every check
run except the producer's own, commit statuses, workflow runs, the base ref's rules and
each workflows ruleset's version, and the evaluation code itself) after it creates the
superseding in-progress check and before the assertion runs. It records that fingerprint
and its verdict on the bound-App `merge-admission` check: on the success completion, or,
for a gate refusal (exit 3-6), on the check it leaves in progress. A fault or an
unreadable input records nothing. The required check, its fail-closed states, and every
trigger are unchanged (ADR 0260, 2026-11-30 amendment; #2323).
