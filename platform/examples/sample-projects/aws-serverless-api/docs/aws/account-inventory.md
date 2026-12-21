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

# AWS Account Inventory

**Owner:** @sample-owner
**Last updated:** 2026-12-20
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
| notes-sandbox | sandbox | Development and assistant-assisted diagnosis | us-west-2 | none |
| notes-prod | production | Serves field and office staff | us-west-2 | none |

**Environment classes:**

- **sandbox** — disposable; holds no data anyone needs to keep.
- **non-production** — shared test or staging; may hold copies of real configuration.
- **production** — serves users or holds data that must be kept.

---

## Infrastructure Definition

| Field | Value |
|-------|-------|
| Tool | CDK |
| Where definitions live | `cdk/` |
| State or bootstrap location | CDK bootstrap stack and its assets bucket, one per account |
| Who can change the state location | the deploy role and the two account administrators |

---

## Deploy Roles

How changes reach each account. See `docs/aws/deploy-identity.md` for the federation setup.

| Account alias | Role name | Assumed by | How credentials are obtained | Can change IAM? |
|---------------|-----------|------------|------------------------------|-----------------|
| notes-sandbox | notes-deploy | deploy-sandbox job | federation | no |
| notes-prod | notes-deploy | deploy-prod job, after review | federation | no |

No long-lived access keys are stored in the repository or in CI configuration. If one
exists, list it here with the date it will be removed: none

---

## Human Roles

| Account alias | Role name | Who may assume it | MFA required | Session limit |
|---------------|-----------|-------------------|--------------|---------------|
| notes-sandbox | notes-operator | the two account administrators | yes | 1 hour |
| notes-prod | notes-operator | the two account administrators | yes | 1 hour |

The root user of each account is not used for routine work. Who holds root credentials and
how they are protected: the two account administrators, hardware MFA, no root access keys

---

## Agent Access

Whether an AI assistant can call AWS in any of these accounts.

| Account alias | Agent access | Role | Posture document |
|---------------|--------------|------|------------------|
| notes-sandbox | read-only role | notes-agent-read | `docs/aws/aws-mcp-posture.md` |
| notes-prod | none | none | none |

An agent does not apply, deploy, or destroy infrastructure in any account. It proposes
changes as code.

---

## Audit Logging

| Account alias | Management events logged to | Data events logged | Retention |
|---------------|-----------------------------|--------------------|-----------|
| notes-sandbox | a trail delivering to a log bucket in the same account | none | 90 days |
| notes-prod | a trail delivering to a log bucket in the same account | S3 object events on the attachments bucket | 1 year |

---

## Cost Guardrails

| Account alias | Budget or alert | Who is notified |
|---------------|-----------------|-----------------|
| notes-sandbox | monthly budget alert | the two account administrators |
| notes-prod | monthly budget alert | the two account administrators |

---

## Change Log

| Date | Change | By |
|------|--------|----|
| 2026-12-20 | Initial inventory | @sample-owner |
