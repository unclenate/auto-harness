<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# ADR-[[NUMBER]]: Migrate [[SIGNATURE_USE]] to [[TARGET_ALGORITHM]]

**Status:** Proposed
**Date:** YYYY-MM-DD
**Deciders:** [[DECIDERS]]
**Inventory entry:** `docs/crypto/cryptographic-inventory.md`, entry [[ENTRY_NUMBER]]

## Context

What is signed, who verifies it, and for how long a signature must remain verifiable.
Signatures differ from key establishment: nothing recorded today is exposed later, but
everything signed before the change must still verify after it.

- **Current algorithm:** [[CURRENT_ALGORITHM]]
- **Verifiers:** [[WHO_VERIFIES]]
- **Lifetime of a signature:** [[SIGNATURE_LIFETIME]]
- **Regime and date:** [[REGIME_AND_DATE]]

## Decision

[[DECISION]]

## Old signatures

How signatures made with the current algorithm are handled after the change: still
accepted until a date, re-signed, or counter-signed. [[OLD_SIGNATURE_HANDLING]]

## Verifier readiness

Which verifiers accept the target algorithm today, and which do not.
[[VERIFIER_READINESS]]

## Rollback

[[ROLLBACK_PLAN]]

## Consequences

[[CONSEQUENCES]]
