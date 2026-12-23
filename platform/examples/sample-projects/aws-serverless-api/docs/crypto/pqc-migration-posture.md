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

# Post-Quantum Migration Posture — Field-Notes API (fictional sample)

**Owner:** @sample-owner
**Last reviewed:** 2026-12-22
**Module:** `management/crypto-agility`
**Inventory:** [`cryptographic-inventory.md`](cryptographic-inventory.md)

Invented, like the rest of this sample.

## Declared regime

**Regime:** NIST IR 8547 (final, 2026-10-27), adopted by choice. No contract requires it.

## Dates

| Commitment | Date |
|------------|------|
| Every entry assessed (no `not-assessed` left) | 2027-06-30 |
| Quantum-vulnerable key establishment no longer used | 2030-12-31, for connections this project configures |
| Quantum-vulnerable signatures no longer used | none: every signature in the inventory is made by a provider |
| Hard stop: nothing `classical-accepted-until` later than | 2035-12-31 |

## Transport

**Minimum TLS version:** 1.3

## Hybrid policy

Hybrids are used wherever a post-quantum TLS policy can be selected, following NIST's
allowance for a hybrid with at least one approved component.

## Who decides

The two account administrators choose algorithms and approve changes to states. An AI
assistant may propose and may fill in facts it has verified. It does not choose.

## Review

Reviewed every six months, and whenever `cdk/` changes a listener, a certificate, or a key.
