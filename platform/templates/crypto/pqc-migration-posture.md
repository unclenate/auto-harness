<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# Post-Quantum Migration Posture — [[PROJECT_NAME]]

**Owner:** @owner
**Last reviewed:** YYYY-MM-DD
**Module:** `management/crypto-agility`
**Inventory:** `docs/crypto/cryptographic-inventory.md`

The rules this project holds itself to. The project declares them. Nothing here is
assigned by the harness.

## Declared regime

**Regime:** [[REGIME_OR_NONE]]

Name the document and its date: for example NIST IR 8547 (2026-10-27), CNSA 2.0, a
national roadmap, or a contract clause. `none` is a valid answer; then say which document
is used as a reference for dates, if any.

Regimes disagree, notably on hybrids. Following two at once means meeting the stricter
on each point; say which that is.

## Dates

| Commitment | Date |
|------------|------|
| Every entry assessed (no `not-assessed` left) | [[ASSESS_BY_DATE_OR_NONE]] |
| Quantum-vulnerable key establishment no longer used | [[KEY_ESTABLISHMENT_DATE_OR_NONE]] |
| Quantum-vulnerable signatures no longer used | [[SIGNATURE_DATE_OR_NONE]] |
| Hard stop: nothing `classical-accepted-until` later than | [[DISALLOW_DATE_OR_NONE]] |

A date here is a commitment a reviewer will hold the project to. Leave `none` where the
project has not decided.

## Transport

**Minimum TLS version:** [[MIN_TLS_VERSION]]

## Hybrid policy

[[HYBRID_POLICY]]

Say whether hybrids are required, allowed, or not used, and under which regime's rules.

## Who decides

[[DECISION_OWNER]] chooses algorithms and approves changes to the inventory's states. An
AI assistant may propose and may fill in facts it has verified. It does not choose.

## Review

Reviewed every [[REVIEW_INTERVAL]], and whenever a cryptographic surface changes.
