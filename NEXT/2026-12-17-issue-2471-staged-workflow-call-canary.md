---
date: 2026-12-17
issue: 2471
impact: patch
title: Stage diagnostic calls for both generic service image modes
---

Stage two actual reusable workflow calls against the reviewed PR2475 diagnostic pin, using the existing zero-dependency root fixture and a pinned public PostgreSQL image. The candidate command requires a reachable loopback service and absent token variables.

Part of #2471. STAGED DIAGNOSTIC ONLY: keep this PR draft and held from creation; never ready, merge or adopt this unmerged source pin as production configuration. Native helper-staging and workflow-sha resolution remain unverified until real hosted evidence is captured.

Pass the automatically supplied GITHUB_TOKEN through the caller secrets context; github.token is unavailable at caller-job evaluation time. Run 49983255837 stopped at the acquisition guard before helper staging; the corrected diagnostic remains unverified until a new held run.
