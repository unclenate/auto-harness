<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# Cryptographic Inventory — [[PROJECT_NAME]]

**Owner:** @owner
**Last reviewed:** YYYY-MM-DD
**Module:** `management/crypto-agility`
**Posture:** `docs/crypto/pqc-migration-posture.md`

Where this project uses cryptography, who decides each use, and where each stands. One
entry for each use of public-key cryptography, and for each use of a hash or symmetric
algorithm that standards also retire (SHA-1, 112-bit symmetric).

Start with who controls each use. Most entries in most projects are decided by a
platform, a runtime, or a provider, and recording that is the point.

A scanner's cryptographic bill of materials is a good input. It cannot say how long data
must stay confidential or what the project decided, so it does not replace this file.

## Entries

### 1. [[ENTRY_NAME]]

- **Where:** [[PATH_RESOURCE_OR_SERVICE]]
- **Purpose:** [[PURPOSE]]
- **Algorithm and parameters:** [[ALGORITHM_OR_UNKNOWN]]
- **Control:** [[CONTROL]]
- **Runtime that decides it:** [[RUNTIME_OR_NOT_APPLICABLE]]
- **Exposure:** [[CONFIDENTIALITY_LIFETIME_OR_AUTHENTICITY_ONLY]]
- **State:** [[STATE_WITH_DATE_REASON_OR_EVIDENCE]]
- **Last reviewed:** YYYY-MM-DD

For TLS, give the protocol version and the exact key-exchange group. Say whether a value
is what the project configured or what was observed in use; they are different facts.
Where a project chooses a key and a provider uses it, give both under **Control**. For **Exposure**,
say whether traffic recorded today and decrypted later would matter, or whether only
authenticity at the time of use does.

## Allowed values

**Purpose:** `key-establishment`, `signature`, `certificate`, `code-signing`, `token-signing`,
`key-wrapping`, `integrity-hash`, `symmetric-encryption`, `message-authentication`.

The last three are not public-key uses. List them when the algorithm is one that standards
retire (SHA-1, 112-bit symmetric), or to record plainly that a use is not affected.

**Control:** `project-code`, `dependency`, `platform-default`, `provider-managed`.

**State:**

| Value | Meaning | Must also give |
|-------|---------|----------------|
| `not-assessed` | Nobody has looked yet | nothing |
| `classical-accepted-until` | A decision to keep the current algorithm for now | a date and a reason |
| `no-migration-target` | Nothing to move to exists yet for this use | a reason and a date to look again |
| `hybrid` | A classical and a post-quantum algorithm are combined | which |
| `post-quantum` | A post-quantum algorithm alone | which |
| `provider-managed-verified` | A provider decides, and what it negotiated was observed | the evidence |
| `not-applicable` | The transition does not retire this algorithm | a reason |

`unknown` is a valid algorithm, and `not-assessed` a valid state, for as long as they are
true. Do not replace either with a guess.

In **Purpose**, **Control**, and **State**, backticks are reserved for the values above.
Write other names, such as a tool or a file, without them.

## What is not here

[[SCOPE_EXCLUSIONS]]

## Review log

A review re-checks each fact against the thing itself: the commits, a live connection,
the configuration that is actually deployed. Record how each entry was checked and what
was found. Changing a "Last reviewed" date without an entry here is not a review, and
the validator rejects it.

### YYYY-MM-DD — [[REVIEW_NAME]]

| Entry | Checked how | Result |
|-------|-------------|--------|
| [[ENTRY_NUMBER]] | [[HOW_CHECKED]] | [[RESULT]] |
