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

# AWS Deploy Identity

**Owner:** @sample-owner
**Last updated:** 2026-12-20
**Module:** `domains/aws`

This document records how each pipeline obtains AWS credentials and what its role can
reach. It is optional under the `domains/aws` overlay and recommended as soon as the
project has a deploy pipeline.

---

## Federation

| Field | Value |
|-------|-------|
| Identity provider | the code host's OpenID Connect provider |
| Trust condition (repository, branch, or environment) | this repository, and the `sandbox` or `production` deployment environment |
| Who can change the trust policy | the two account administrators, through the operator role |
| Review required before a deploy job runs | one reviewer for sandbox, two for production |

A trust condition that names only the repository lets any branch or pull request assume
the role. State the narrowest condition that works.

---

## Pipelines

| Pipeline | Triggers | Account alias | Role | Session limit |
|----------|----------|---------------|------|---------------|
| deploy-sandbox, deploy-prod | merge to main, then environment approval | notes-sandbox, notes-prod | notes-deploy | 1 hour |

---

## What Each Deploy Role Can Reach

| Role | Services it can change | Can create or change IAM roles | Permissions boundary |
|------|------------------------|--------------------------------|----------------------|
| notes-deploy | CloudFormation, Lambda, API Gateway, DynamoDB, S3, SQS, CloudWatch | no | a permissions boundary on any role the stack creates |

A deploy role that can create IAM roles without a permissions boundary can grant itself
anything. If that is the case here, record it in the risk register.

---

## Stored Credentials

Long-lived access keys in use, if any, and the plan to remove them.

| Where stored | Used by | Created | Removal date |
|--------------|---------|---------|--------------|
| none | none | 2026-12-20 | 2026-12-20 |
