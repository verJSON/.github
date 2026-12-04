---
date: 2026-12-02
issue: 2359
impact: patch
title: Trusted event policy archive
---

Record the ratified repository-local two-path Actions event-policy decision and guarded staged delivery. Actual deployment, rollback execution and hosted restoration remain pending; preserve this entry and add a separate factual readback fragment after execution.

Observed 2026-12-04T18:02:08.513164+00:00: repository-local active Actions policies 23296 (gate-rearm.yml) and 23297 (merge-admission-trigger.yml) were created with HTTP 201 and read back by returned ID. Each has its single reviewed exact workflow path, an empty exclusion list and no actor rule. The event unions are pull_request_target/workflow_call and pull_request_target/pull_request_review respectively.

Policy 23296: intended payload SHA-256 ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60; complete observed readback SHA-256 fe2227af56fceaed2057e9e0215f7bfd179e81bcbee1a8d2593076a55e3ecbcf.

Policy 23297: intended payload SHA-256 517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9; complete observed readback SHA-256 9dc42bbedb61f9094841cdc3c2cc0d7d364deea145e0f3b3e553d4b4f72a57b3.

The parent-inclusive inventory contains exactly those two owned policies. General Actions permissions, default workflow permissions (read, pull-request approval disabled) and applicable protected rules match their preimages. Returned IDs and current identities support bounded rollback readiness; rollback was not executed. Hosted startup, exact required-pin acceptance and omitted-path runtime enforcement remain unverified at this observation.
