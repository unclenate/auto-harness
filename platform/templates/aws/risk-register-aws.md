<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# AWS Risk Register

<!-- Source: platform/profiles/domains/aws -->
<!-- Use alongside the main risk register (templates/risk-register.md). -->
<!-- These rows are starting points. Delete the ones that do not apply and -->
<!-- rewrite the rest for this project. -->

**Owner:** [[RISK_OWNER]]
**Last reviewed:** YYYY-MM-DD
**Accounts in scope:** [[ACCOUNT_ALIASES]] (see `docs/aws/account-inventory.md`)

---

## Open Risks

| ID | Category | Risk | Likelihood | Impact | Mitigation | Owner | Status |
| -- | -------- | ---- | ---------- | ------ | ---------- | ----- | ------ |
| A-001 | Credentials | Long-lived access key stored in the repository or CI | [[L]] | Critical | Federation for pipelines; secret scanning; removal date in the account inventory | [[OWNER]] | Open |
| A-002 | Credentials | Root user used for routine work, or without MFA | [[L]] | Critical | Root custody recorded; MFA on root; no root access keys | [[OWNER]] | Open |
| A-003 | Identity | Deploy role can create IAM roles with no permissions boundary | [[L]] | High | Permissions boundary on roles the pipeline creates; IAM changes reviewed | [[OWNER]] | Open |
| A-004 | Identity | Federation trust condition admits any branch or pull request | [[L]] | High | Trust condition scoped to branch or protected environment | [[OWNER]] | Open |
| A-005 | Identity | Wildcard actions or resources in a role policy | [[L]] | High | Policies reviewed on change; unused access removed | [[OWNER]] | Open |
| A-006 | Exposure | Storage, snapshot, or queue made public by a resource policy | [[L]] | High | Account-level public access blocks; resource policy changes reviewed | [[OWNER]] | Open |
| A-007 | Infrastructure state | State or bootstrap location writable by more identities than can deploy | [[L]] | High | State location access matches deploy roles; recorded in the inventory | [[OWNER]] | Open |
| A-008 | Environment | Change intended for non-production applied to production | [[L]] | High | Separate accounts per environment class; review before production deploys | [[OWNER]] | Open |
| A-009 | Audit | Management events not logged, or logs deletable by the roles they record | [[L]] | High | Trail to a destination the deploy roles cannot change | [[OWNER]] | Open |
| A-010 | Cost | Unbounded spend from a misconfigured or abandoned resource | [[L]] | Med | Budget alerts per account; sandbox accounts cleaned on a schedule | [[OWNER]] | Open |
| A-011 | Agent access | AI assistant reaches AWS with a broader credential than intended | [[L]] | High | Dedicated read-only agent role; agent environment resolves only that role | [[OWNER]] | Open |
| A-012 | Irreversibility | Deletion of a database, bucket, or key that cannot be restored | [[L]] | Critical | Deletion protection; backups tested; destroy commands never run by an agent | [[OWNER]] | Open |

---

## Closed Risks

| ID | Risk | Closed | How |
| -- | ---- | ------ | --- |
