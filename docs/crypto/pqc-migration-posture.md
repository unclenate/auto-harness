<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Post-Quantum Migration Posture — auto-harness

**Owner:** @unclenate
**Last reviewed:** 2026-12-23
**Module:** `management/crypto-agility`
**Inventory:** [`cryptographic-inventory.md`](cryptographic-inventory.md)

## Declared regime

**Regime:** none.

No regime binds this project. It ships documents and validators, runs no service, and
holds no confidential data. NIST IR 8547 (final, 2026-10-27) is used as the reference for
dates: the public-key algorithms in the inventory are deprecated after 2030 and
disallowed after 2035.

## Dates

| Commitment | Date |
|------------|------|
| Every entry assessed (no `not-assessed` left) | 2027-06-30 |
| Quantum-vulnerable key establishment no longer used | none: decided by the code host and its clients |
| Quantum-vulnerable signatures no longer used | none: no post-quantum option exists for commit signing, and the commits on `main` are signed by the code host |
| Hard stop: nothing `classical-accepted-until` later than | 2035-12-31 |

Two of the four are `none` because this project does not control them. That is recorded
as it is, not as a plan.

## Transport

**Minimum TLS version:** 1.3 where this project's tools choose. The code host and the CI
runner image decide the rest.

## Hybrid policy

Allowed, not required. The project configures no key exchange itself.

## Who decides

The maintainer chooses algorithms and approves changes to the inventory's states. An AI
assistant may propose and may fill in facts it has verified. It does not choose.

## Review

Reviewed every six months, and whenever a signing key, the code host, or the CI runner
image changes.
