<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# Crypto-Agility Template Family

Templates for the `management/crypto-agility` overlay.

| Template | Purpose | Required by `management/crypto-agility` |
|----------|---------|------------------------------------------|
| `cryptographic-inventory.md` | Each use of cryptography: where, who controls it, the algorithm, and its state | Yes |
| `pqc-migration-posture.md` | The regime the project declares, its dates, minimum TLS version, and hybrid policy | Yes |
| `adr-signature-migration.md` | A decision record for moving a signature use to a new algorithm | Optional |

## How to Use

1. Add `management/crypto-agility` to your `harness.manifest.yaml`.
2. Copy the inventory and the posture into `docs/crypto/`.
3. List what you know. Write `unknown` and `not-assessed` where that is the truth.
4. Declare a regime in the posture, or `none`.

Nothing validates the inventory's contents yet. The module's README says what is and is
not checked.

## Related

- Module: [`platform/profiles/management/crypto-agility/`](../../profiles/management/crypto-agility/README.md)
- A filled-in example: [`docs/crypto/cryptographic-inventory.md`](../../../docs/crypto/cryptographic-inventory.md)
