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

# Cryptographic Inventory — Field-Notes API (fictional sample)

**Owner:** @sample-owner
**Last reviewed:** 2026-12-22
**Module:** `management/crypto-agility`
**Posture:** [`pqc-migration-posture.md`](pqc-migration-posture.md)

**Everything here is invented.** No such service exists and nothing was observed. This
is the second trial of the inventory format, written to exercise the fields the harness's
own inventory could not: TLS a project configures, keys it manages, and tokens it relies
on. What the trial found is at the end.

## Entries

### 1. Client to API: TLS at the custom domain

- **Where:** the API's custom domain, defined in `cdk/`
- **Purpose:** `key-establishment`
- **Algorithm and parameters:** TLS 1.3; the stack selects a post-quantum TLS security
  policy by name. Which group a given client negotiates: `unknown`.
- **Control:** `project-code` for the policy; each client decides what it offers
- **Runtime that decides it:** the API service's edge, and the browser or phone client
- **Exposure:** note contents and attachment links cross this connection. Notes are
  internal records kept for seven years, so traffic recorded now and decrypted later
  would matter.
- **State:** `hybrid`, as configured. Not verified: no access log has been checked for the
  negotiated group.
- **Last reviewed:** 2026-12-22

### 2. Certificate for the custom domain

- **Where:** the certificate attached to the custom domain, defined in `cdk/`
- **Purpose:** `certificate`
- **Algorithm and parameters:** `unknown`. The stack requests a certificate and does not
  set the key algorithm, so the provider's default applies.
- **Control:** `platform-default`
- **Runtime that decides it:** the certificate service
- **Exposure:** authenticity at the time of use; renewed automatically
- **State:** `not-assessed`
- **Last reviewed:** 2026-12-22

### 3. Functions to AWS service endpoints

- **Where:** both Lambda functions, calling DynamoDB, S3, and SQS through the AWS SDK
- **Purpose:** `key-establishment`
- **Algorithm and parameters:** TLS 1.3; group `unknown`
- **Control:** `dependency`
- **Runtime that decides it:** the Node.js version of the function runtime, not the SDK
  version. The stack pins a runtime; whether that version offers a hybrid group has not
  been checked.
- **Exposure:** the same note contents as entry 1
- **State:** `not-assessed`. It would become `provider-managed-verified` only with a
  logged record of the negotiated key exchange, not because the endpoints support one.
- **Last reviewed:** 2026-12-22

### 4. Deploy pipeline identity tokens

- **Where:** the deploy jobs, which obtain AWS credentials by presenting the code host's
  identity token; see `docs/aws/deploy-identity.md`
- **Purpose:** `token-signing`
- **Algorithm and parameters:** `unknown`. The code host signs the token and the identity
  provider configuration in the account verifies it.
- **Control:** `provider-managed`
- **Runtime that decides it:** the code host's token service
- **Exposure:** authenticity at the time of use. A forged token could assume the deploy
  role; tokens live for minutes.
- **State:** `no-migration-target`. Reason: the project can select no algorithm here. Look
  again by 2027-12-31.
- **Last reviewed:** 2026-12-22

### 5. Data at rest: notes table and attachments bucket

- **Where:** the DynamoDB table and the S3 bucket, encrypted with a customer-managed key
  defined in `cdk/`
- **Purpose:** `symmetric-encryption`
- **Algorithm and parameters:** AES-256, a symmetric key held by the key service
- **Control:** `project-code` chooses the key; `provider-managed` performs the encryption
- **Runtime that decides it:** the key service
- **Exposure:** seven-year confidentiality
- **State:** `not-applicable`. Reason: 256-bit symmetric encryption is not retired by the
  transition.
- **Last reviewed:** 2026-12-22

### 6. Attachment links

- **Where:** the `attachments` function, which issues short-lived links to objects
- **Purpose:** `message-authentication`
- **Algorithm and parameters:** HMAC-SHA-256 request signing
- **Control:** `dependency` (the AWS SDK)
- **Runtime that decides it:** the SDK
- **Exposure:** a link is valid for minutes
- **State:** `not-applicable`. Reason: a keyed hash with a 256-bit output is not retired.
- **Last reviewed:** 2026-12-22

### 7. Audit log integrity

- **Where:** the management-event trail in each account, with log file validation on
- **Purpose:** `signature`
- **Algorithm and parameters:** `unknown`; the provider signs the digest files
- **Control:** `provider-managed`
- **Runtime that decides it:** the audit service
- **Exposure:** long-lived authenticity. A digest signed today must still prove, years
  later, that a log file was not altered.
- **State:** `not-assessed`
- **Last reviewed:** 2026-12-22

## What is not here

- The assistant's read-only access to the sandbox account. Its policy documents are under
  `iam/aws-mcp/` and hold no keys.
- Developers' machines and commit signing.
- The production account's separate copies of the same resources, which would each need
  their own entries in a real project.

## What this second trial found

1. **Two purposes were missing.** Encryption at rest and request signing are symmetric
   uses with no public key involved. The format gained `symmetric-encryption` and
   `message-authentication` so they can be recorded and marked not applicable, which is
   more useful than leaving them out.
2. **Control is often split.** Entry 5's key is chosen by the project and used by the
   provider. One value does not describe it; the entry gives both.
3. **Configured is not verified.** Entry 1 selects a hybrid policy. Whether any client
   negotiated it is a different fact, and `hybrid` alone does not say which is meant.
   Entries should say "as configured" or cite the observation.
4. **A fictional project cannot reach `provider-managed-verified`.** That state needs
   evidence from a running system. Three entries stop at `not-assessed` for that reason,
   which is also where a real project starts.
5. **Per-environment duplication is coming.** Two accounts double most entries. The
   format has no way to say "the same in each environment".
6. **Seven entries for a small service** took one sitting. Five came from reading the
   architecture overview; the token and audit-log entries came only from asking "what
   else is signed?".

## Review log

### 2026-12-22 — written

Invented in one sitting from the sample's architecture overview. Nothing was checked
against a system, because there is none. A real project's first entry here would say how
each fact was verified.
