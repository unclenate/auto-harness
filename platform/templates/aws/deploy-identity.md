<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# AWS Deploy Identity

**Owner:** @owner
**Last updated:** YYYY-MM-DD
**Module:** `domains/aws`

This document records how each pipeline obtains AWS credentials and what its role can
reach. It is optional under the `domains/aws` overlay and recommended as soon as the
project has a deploy pipeline.

---

## Federation

| Field | Value |
|-------|-------|
| Identity provider | [[IDENTITY_PROVIDER]] |
| Trust condition (repository, branch, or environment) | [[TRUST_CONDITION]] |
| Who can change the trust policy | [[TRUST_POLICY_OWNER]] |
| Review required before a deploy job runs | [[REQUIRED_REVIEWERS_OR_NONE]] |

A trust condition that names only the repository lets any branch or pull request assume
the role. State the narrowest condition that works.

---

## Pipelines

| Pipeline | Triggers | Account alias | Role | Session limit |
|----------|----------|---------------|------|---------------|
| [[PIPELINE_NAME]] | [[TRIGGERS]] | [[ACCOUNT_ALIAS]] | [[DEPLOY_ROLE_NAME]] | [[SESSION_LIMIT]] |

Use one row for each pipeline and account pair.

---

## What Each Deploy Role Can Reach

| Role | Services it can change | Can create or change IAM roles | Permissions boundary |
|------|------------------------|--------------------------------|----------------------|
| [[DEPLOY_ROLE_NAME]] | [[SERVICE_LIST]] | [[yes / no]] | [[BOUNDARY_OR_NONE]] |

A deploy role that can create IAM roles without a permissions boundary can grant itself
anything. If that is the case here, record it in the risk register.

---

## Stored Credentials

Long-lived access keys in use, if any, and the plan to remove them.

| Where stored | Used by | Created | Removal date |
|--------------|---------|---------|--------------|
| [[STORAGE_LOCATION_OR_NONE]] | [[CONSUMER]] | YYYY-MM-DD | YYYY-MM-DD |
