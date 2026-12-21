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

# Architecture Overview

**Status:** sample (fictional)

A client calls an HTTP API. The API invokes one of two Lambda functions. `notes`
reads and writes the `field-notes` DynamoDB table. `attachments` issues short-lived
links to the attachments bucket and puts a message on the scan queue; a failed scan
goes to a dead-letter queue.

| Component | AWS service | IAM prefix |
|-----------|-------------|------------|
| HTTP API | API Gateway | `apigateway` |
| Functions | Lambda | `lambda` |
| Notes table | DynamoDB | `dynamodb` |
| Attachments | S3 | `s3` |
| Scan queue | SQS | `sqs` |
| Logs and alarms | CloudWatch | `logs`, `cloudwatch` |

Infrastructure is defined with the AWS CDK under `cdk/` and applied only by the
pipeline. Accounts, roles, and logging are in `docs/aws/account-inventory.md`.
