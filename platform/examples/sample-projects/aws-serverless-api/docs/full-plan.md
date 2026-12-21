<!--
NOTE: This is an auto-harness sample-project file (reference implementation).
If you copy this file into your own project, replace the SPDX/copyright
header below with your own — running
`bash platform/bootstrap/set-consumer-headers.sh` from your project root
after the copy will do this for you.
-->

<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Full Plan — Field-Notes API

**Status:** sample (fictional)

| Step | Work | Done when |
|------|------|-----------|
| 1 | CDK stack: HTTP API, two Lambda functions, notes table, attachments bucket, scan queue | Synthesizes cleanly |
| 2 | Pipeline with a reviewed deploy job per account | A change reaches the sandbox only after review |
| 3 | Create and list endpoints (R1, R2) | Contract tests pass in the sandbox |
| 4 | Attachment links (R3) and scan queue with a dead-letter queue (R4) | A failed scan leaves the note readable |
| 5 | Assistant read access to the sandbox | Posture filled in; agent role created by a person |

Decisions: one region (`us-west-2`); DynamoDB over a relational database because
access is by site and time only; the assistant never reaches production.
