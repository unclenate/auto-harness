<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# `management/crypto-agility` — know where you use cryptography before the dates arrive

**Stability:** experimental. **Stage:** 1 of 3 ([PRD-0043](../../../../docs/requirements/PRD-0043-crypto-agility-overlay.md)).
**Design:** [OPP-0073](../../../../docs/opportunities/OPP-0073-post-quantum-crypto-agility.md).

Standards bodies have set dates after which today's public-key algorithms may not be
used: NIST deprecates RSA, ECDSA, EdDSA, and the Diffie-Hellman family after 2030 and
disallows them after 2035. Meeting any such date starts with knowing where a project
uses cryptography and who decides each use.

This overlay governs that knowledge. It asks for an inventory and a declared posture, and
for a record when a certificate, key, or signing configuration changes. It ships no
cryptography, recommends no library, and scans nothing.

## What is checked today

| Claim | Level at Stage 1 |
|-------|------------------|
| The inventory and the posture exist | Enforced when the module is active (required artifacts) |
| A change to a certificate, key, keystore, or signing file carries a record | Half-enforced (the default paths below only; consumer CI must run the check) |
| A change to the declared regime carries a record | Half-enforced (same) |
| Entries are well-formed | Asserted-only until the Stage 2 validator |
| The inventory is complete | Asserted-only. Nothing here discovers cryptographic use |
| Entries are true | Asserted-only |
| An assistant does not choose algorithms or handle keys | Asserted-only |

## When to activate

Opt-in. Activate it when the project is under a regime with dates, sells to someone who
is, or holds data that must stay confidential for many years. A prototype with no such
pressure gains little from it.

## The two artifacts

- **`docs/crypto/cryptographic-inventory.md`** — one entry per use. Each records where it
  is, its purpose, the algorithm, who controls it, the runtime that decides it, the
  exposure, its state, and when it was last reviewed.
- **`docs/crypto/pqc-migration-posture.md`** — the regime the project declares, the dates
  it commits to, its minimum TLS version, and its hybrid policy.

Templates: [`platform/templates/crypto/`](../../../templates/crypto/README.md).

### Three things the first real inventory taught

This repository wrote [its own inventory](../../../../docs/crypto/cryptographic-inventory.md)
first, and the format changed as a result:

1. **Most entries are decided by someone else.** Four of five were controlled by a
   platform. The inventory is largely a list of dependencies on other parties' timelines.
2. **`unknown` is an answer.** The TLS key-exchange group could not be read with ordinary
   tools. A format that forced a value would have recorded a guess.
3. **"Nothing to move to yet" is its own state.** `no-migration-target` is distinct from a
   decision to wait.

A [second trial](../../../examples/sample-projects/aws-serverless-api/docs/crypto/cryptographic-inventory.md)
on a fictional AWS service added two purposes for symmetric uses, and showed that
"configured" and "verified in use" need to be told apart in every TLS entry.

## Sensitive paths

The default set is deliberately narrow and is true in most repositories:

| Pattern | What it covers |
|---------|----------------|
| `.pem`, `.crt`, `.cer`, `.der`, `.p12`, `.pfx`, `.jks`, `.keystore` files | Certificates, keys, keystores |
| `cert/`, `certs/`, `pki/` directories | Where such files conventionally live |
| `allowed_signers`, `cosign.pub`, `cosign.key`, `.sigstore/` | Signing configuration |

**What it does not cover.** A TLS policy set in infrastructure code, a cryptographic
library version in a dependency manifest, or an algorithm chosen in source code. Those
differ too much between projects for a default, and the harness has no per-project
override for these paths. Where `delivery/production-saas` or `domains/aws` is active,
their paths cover infrastructure code. Record the remaining gap in the risk register.

A private key should not be in a repository at all. A match on a key file is as likely to
be a mistake to remove as a change to record.

## Tier

The overlay declares Tier 4: changing what a system trusts is a change a person
authorizes. Generating, rotating, importing, or deleting a key in a live system is Tier 5
and is not done by an assistant.

## Review gates

- An assistant proposes an algorithm; a person chooses; the choice is recorded.
- An assistant does not write or modify a cryptographic primitive.
- An entry may say `unknown`. It may not state what nobody verified.
- "Provider-managed, verified" needs evidence of what was negotiated, not of what the
  provider supports.

## Related

- Proposal and its sources: [OPP-0073](../../../../docs/opportunities/OPP-0073-post-quantum-crypto-agility.md)
- Identity-specific cryptography: [`domains/cryptographic-identity`](../../domains/cryptographic-identity/README.md)
- Privacy overlay, which this follows in letting the project declare its regime: [`management/privacy-by-design`](../privacy-by-design/README.md)
