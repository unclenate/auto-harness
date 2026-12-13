<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# AWS Account Inventory

**Owner:** @owner
**Last updated:** YYYY-MM-DD
**Module:** `domains/aws`

This document is the authoritative record of the AWS accounts this project uses, what each
one is for, and who and what can change them. It is required by the `domains/aws` overlay
and must be updated when an account, a region, a deploy role, or a human role is added,
removed, or changed.

Accounts are named by **alias**. Do not write twelve-digit account identifiers here if this
repository is public.

---

## Accounts

| Alias | Environment class | Purpose | Regions | Organization unit |
|-------|-------------------|---------|---------|-------------------|
| [[ACCOUNT_ALIAS]] | [[sandbox / non-production / production]] | [[ACCOUNT_PURPOSE]] | [[REGION_LIST]] | [[ORG_UNIT_OR_NONE]] |

**Environment classes:**

- **sandbox** — disposable; holds no data anyone needs to keep.
- **non-production** — shared test or staging; may hold copies of real configuration.
- **production** — serves users or holds data that must be kept.

---

## Infrastructure Definition

| Field | Value |
|-------|-------|
| Tool | [[CDK / CloudFormation / SAM / Serverless Framework / Terraform / other]] |
| Where definitions live | `[[IAC_PATH]]` |
| State or bootstrap location | [[STATE_LOCATION]] |
| Who can change the state location | [[STATE_OWNER]] |

---

## Deploy Roles

How changes reach each account. See `docs/aws/deploy-identity.md` for the federation setup.

| Account alias | Role name | Assumed by | How credentials are obtained | Can change IAM? |
|---------------|-----------|------------|------------------------------|-----------------|
| [[ACCOUNT_ALIAS]] | [[DEPLOY_ROLE_NAME]] | [[PIPELINE_NAME]] | [[federation / other]] | [[yes / no]] |

No long-lived access keys are stored in the repository or in CI configuration. If one
exists, list it here with the date it will be removed: [[STORED_KEY_EXCEPTIONS_OR_NONE]]

---

## Human Roles

| Account alias | Role name | Who may assume it | MFA required | Session limit |
|---------------|-----------|-------------------|--------------|---------------|
| [[ACCOUNT_ALIAS]] | [[HUMAN_ROLE_NAME]] | [[PEOPLE_OR_GROUP]] | [[yes / no]] | [[SESSION_LIMIT]] |

The root user of each account is not used for routine work. Who holds root credentials and
how they are protected: [[ROOT_CUSTODY]]

---

## Agent Access

Whether an AI assistant can call AWS in any of these accounts.

| Account alias | Agent access | Role | Posture document |
|---------------|--------------|------|------------------|
| [[ACCOUNT_ALIAS]] | [[none / read-only role]] | [[AGENT_ROLE_NAME_OR_NONE]] | [[POSTURE_PATH_OR_NONE]] |

An agent does not apply, deploy, or destroy infrastructure in any account. It proposes
changes as code.

---

## Audit Logging

| Account alias | Management events logged to | Data events logged | Retention |
|---------------|-----------------------------|--------------------|-----------|
| [[ACCOUNT_ALIAS]] | [[TRAIL_DESTINATION]] | [[none / LIST]] | [[RETENTION_PERIOD]] |

---

## Cost Guardrails

| Account alias | Budget or alert | Who is notified |
|---------------|-----------------|-----------------|
| [[ACCOUNT_ALIAS]] | [[BUDGET_OR_ALERT]] | [[NOTIFIED_PARTY]] |

---

## Change Log

| Date | Change | By |
|------|--------|----|
| YYYY-MM-DD | Initial inventory | @owner |
