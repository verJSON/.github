---
date: 2026-12-16
id: 20261216T212800Z
impact: patch
title: Compare public Docker image acquisition with bounded hosted diagnostics
---

A narrowly scoped hosted diagnostic compares fixed public image digests on one local Docker daemon across default, minimal and empty client configurations. It emits sanitized status categories and configuration-presence booleans to distinguish acquisition hypotheses without disclosing configuration, credentials or Docker error output.

Part of #2281's PR #2462 CI investigation. Main already failed Postgres setup with unchanged provisioning code; verjson-ai#1003 separately failed a public AGE pull. Neither observation establishes a shared cause. The diagnostic runs only on the same-repository `diag/2281-docker-hosted` pull-request branch, with empty permissions, no checkout and no repository secrets; successful observation is not sandbox acceptance or a repaired required check.

Use at most eight explicit pulls, including one reverse-order comparison if outcomes differ. Do not delete images or containers or reconfigure the daemon. Preserve digest/platform identity, runner placement, credential boundaries and all existing required checks. Independently validate the sanitized observations before selecting remediation; leave the affected PRs blocked until their actual hosted suites pass.
