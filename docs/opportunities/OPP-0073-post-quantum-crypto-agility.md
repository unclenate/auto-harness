<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# OPP-0073 — Govern the post-quantum migration: a `management/crypto-agility` overlay with a cryptographic inventory as its forcing artifact

**Status:** proposed
**Owner:** @unclenate
**Created:** 2026-12-03
**Last Updated:** 2026-12-03
**Confidence:** low-medium (the gap in the repo is a checkable fact; the external dates and vendor facts below were gathered in one sitting on 2026-12-03 and are marked by how each was read; the design is untested and no consumer has used it)

---

## Thesis

Post-quantum cryptography (PQC) is now a dated migration with published standards and deadlines, and the harness
has no way to govern it. A consumer project today can activate `domains/cryptographic-identity`, which covers
wallets, DIDs, and key custody, but nothing in the catalog asks the broader question every networked project
faces: **where does this project rely on public-key cryptography, who controls each use, and what is the plan
for each one?**

That question is a governance question before it is an engineering one. The algorithms are chosen by standards
bodies and implemented by libraries and cloud providers; what a project owns is the **inventory**, the
**decisions**, and the **evidence** that the decisions took effect. Those are the three things the harness
already knows how to hold: a required artifact, human-ratified choices, and a validator that checks the
artifact's shape.

This record proposes a cross-cutting, opt-in overlay, `management/crypto-agility`, whose forcing artifact is a
cryptographic inventory. PQC is the first migration it governs. The overlay is named for the durable property
(the ability to change algorithms on purpose) because the PQC standards are still moving and this will not be
the last migration.

The harness does **not** implement, select, or evaluate cryptography. It makes a project write down what it
uses and what it decided, and it flags changes to cryptographic surfaces that arrive without that record.

## Origin / Evidence

### What the repo has today

- `domains/cryptographic-identity` (OPP-0010) governs identity primitives. Its review gates recommend an ADR
  for signature-scheme migrations and OPP-0010 names post-quantum primitives as a future migration. It has no
  inventory, no migration states, and no coverage of transport encryption, certificates, managed keys, or code
  signing.
- OPP-0072 (proposed) governs agent access to AWS. Its agent deny set covers key-management actions, and it
  says nothing about which algorithms or TLS policies a project's AWS resources use.
- `management/privacy-by-design` is the precedent for the shape proposed here: a cross-cutting overlay with a
  consumer-declared regime and a posture artifact.
- A search of the tracked tree on 2026-12-03 for post-quantum terms found only the two OPP-0010 mentions.

### The trigger

The maintainer asked on 2026-12-03 for post-quantum cryptography to be added as a technology to assess, while
an AWS project is under way. That project is the first candidate consumer and the reason the AWS binding in
part 7 is written first.

### External facts, and how each was read

Read on 2026-12-03. "Primary" means the publisher's own page was fetched; "secondary" means a third party's
account of it; "search" means a search-result summary only. Anything below primary must be re-read before a
build depends on it.

| Fact | Level |
|---|---|
| NIST approved FIPS 203 (ML-KEM), FIPS 204 (ML-DSA), and FIPS 205 (SLH-DSA) on 2024-08-13. | search, consistent across results |
| NIST published the final IR 8547, *Transition to Post-Quantum Cryptography Standards*, on 2026-10-27. | primary (NIST publication page) |
| The final IR 8547 deprecates RSA, ECDSA, EdDSA, and Diffie-Hellman-family key establishment after 2030 and disallows them after 2035, at every approved strength; it treats decrypting old ciphertext and verifying old signatures as separate "legacy use"; it allows hybrid key establishment where at least one input is approved; it recommends ML-KEM-768 as the default parameter set. | secondary (the PDF itself was not read) |
| FN-DSA (expected as FIPS 206) and the HQC standard are still in development; NIST's PQC news page, updated 2026-12-02, lists neither as published. | primary for the absence; secondary for "in development" |
| A United States executive order of 2026-06-22, *Securing the Nation Against Advanced Cryptographic Attacks*, sets 2030-12-31 for key establishment and 2031-12-31 for signatures on high-value federal systems and directs a contractor rule. The Federal Register lists it as EO 14412; much coverage calls it EO 14409. | search (the order was not read) |
| CNSA 2.0, the UK NCSC timeline (2028 / 2031 / 2035), and the EU coordinated roadmap (high-risk systems by end of 2030, the rest by 2035) set comparable dates. | search; sources disagree on some dates |
| RFC 10024 (August 2026, Standards Track) defines the hybrid TLS 1.3 groups, including X25519MLKEM768. | search (RFC Editor page appeared in results; not read) |
| CycloneDX carries a cryptographic bill of materials (CBOM) since v1.6; v1.7 is current and is published as ECMA-424 2nd edition. | search |
| AWS deploys ML-KEM hybrid key exchange on its own public service endpoints and publishes a per-service readiness table. Customers must update their clients to negotiate it. | primary (AWS PQC pages) |
| For customer-configured AWS resources (Application and Network Load Balancer listeners, API Gateway, Transfer Family) the customer must select a post-quantum TLS policy; CloudFront client-to-edge is on by default; Classic Load Balancer has no PQC plan. | primary |
| AWS advises setting the TLS policy explicitly in infrastructure-as-code because defaults "may cause regressions to older policies", and restricting policy choice with IAM condition keys. | primary |
| AWS KMS, CloudHSM, and Private CA support ML-DSA; IAM Roles Anywhere accepts ML-DSA trust anchors. | primary |
| AWS names CloudTrail `tlsDetails`, load balancer logs, and CloudFront headers as ways to verify the negotiated key exchange. | primary |
| Per-SDK defaults and minimum versions for post-quantum TLS. | not established; the AWS SDK reference page was not read |

## What is proposed

Eight parts. Each is small; together they are larger than a half day, so acceptance should promote this to a
PRD.

**1. Module.** `platform/profiles/management/crypto-agility/` with `module.yaml` and `README.md`: an opt-in,
cross-cutting overlay depending on `kernel/base`. It composes with `domains/cryptographic-identity`,
`domains/web3`, `management/privacy-by-design`, and the OPP-0072 binding without requiring any of them.

**2. The inventory (required artifact).** `docs/crypto/cryptographic-inventory.md`, one entry per use of
public-key cryptography. Each entry records:

- **where** it is used (a path, a resource type, or a named external service);
- **purpose**, from a fixed list: key establishment, signature, certificate, code or artifact signing, token
  signing, key wrapping;
- **algorithm and parameters** as currently deployed, or `unknown`;
- **control**: project code, a dependency, a platform default, or provider-managed;
- **exposure**: how long the protected data must stay confidential, and whether recorded traffic decrypted
  later would matter (the "harvest now, decrypt later" case), or whether only authenticity at the time of use
  matters;
- **state**, from a fixed list: `not-assessed`, `classical-accepted-until` with a date and a reason, `hybrid`,
  `post-quantum`, `provider-managed-verified` with the evidence, `not-applicable` with a reason;
- **last reviewed** date.

A CycloneDX CBOM produced by a scanner is an accepted **input** to the inventory, not a replacement for it. A
scanner finds algorithms in code; it does not know the data's lifetime or what the project decided.

**3. The posture (required artifact).** `docs/crypto/pqc-migration-posture.md`: the regime the project
declares itself under (for example NIST IR 8547, CNSA 2.0, a national roadmap, a contract clause, or none),
the dates it commits to, its minimum TLS version, and its hybrid policy. The project declares its regime; the
harness does not assign one. This follows the privacy overlay.

**4. Validator.** `validate-crypto-inventory.sh`, with a `--scan-file` mode for fixtures. It checks shape and
enum membership; it checks that every entry whose algorithm is on a short quantum-vulnerable list (RSA,
ECDSA, EdDSA, ECDH, finite-field DH) has a state other than `not-assessed` once the posture's own assessment
date has passed; it checks that no `classical-accepted-until` date is in the past or later than the declared
regime's disallow date; and it checks that every `provider-managed-verified` entry names its evidence. It
never judges whether an algorithm is strong and never checks that an entry is true.

**5. Companion rules.** A change to a cryptographic surface requires an inventory update or an ADR in the same
change. The trigger paths are declared per project because they differ: dependency manifests for
cryptographic libraries, TLS and listener configuration in infrastructure-as-code, key and certificate
definitions, signing configuration. A rule on whole dependency manifests, as `domains/cryptographic-identity` has, fires on
every dependency change whether or not it touches cryptography; part of the PRD is deciding whether to narrow
it.

**6. Tiering and review gates.** Generating, rotating, importing, or deleting keys; changing a production TLS
policy; and changing a certificate authority or trust anchor are Tier 4 or higher. An agent does not write or
modify a cryptographic primitive, and does not choose an algorithm: it proposes, a human ratifies, and the
choice lands in the inventory or an ADR.

**7. Provider binding, AWS first.** Reference material under the module, not enforced code. For AWS it says:
set the TLS policy explicitly on every customer-configured listener and endpoint, and record it in the
inventory; restrict policy choice with the IAM condition keys AWS provides; record the key spec of every
asymmetric KMS key; treat AWS service endpoints as `provider-managed-verified` only with evidence from
CloudTrail `tlsDetails` or load balancer logs showing the negotiated key exchange, since the endpoint
supporting ML-KEM does not mean the project's client negotiated it; and list resource types with no
post-quantum path (Classic Load Balancer) as findings. Where OPP-0072's posture document exists, the two
cross-reference; neither depends on the other.

**8. Templates and skill.** Templates for the inventory, the posture, and a signature-migration ADR under
`platform/templates/crypto/`; a `harness-crypto-agility` skill that carries the inventory method, the regime
table with the date each row was read, and the rule in part 6.

### What this deliberately does not do

- It does not ship, wrap, or recommend a cryptographic library.
- It does not scan code for algorithms. Scanners exist; their output is an input.
- It does not carry a table of deadlines as enforced data. The regime table lives in the skill as dated
  reference; the dates a project is held to are the ones in its own posture.
- It does not cover symmetric algorithms or hashes in the first version. The secondary account of IR 8547
  did not show a transition requirement for them, and the PDF was not read.

### Enforcement, part by part (operating-principles § 10)

| Part | Level | Why |
|---|---|---|
| Inventory and posture exist and are well-formed | Enforced when the module is active and the validator runs in CI | shape and enum checks |
| Inventory is complete | Asserted-only | nothing in the harness discovers cryptographic use |
| Inventory entries are true | Asserted-only | the validator does not inspect deployed systems |
| Dates are consistent with the declared regime | Half-enforced | checked against the project's own declaration, which the project can set loosely |
| Surface changes carry a record | Half-enforced | depends on the project declaring its trigger paths and on consumer CI |
| Agents do not choose algorithms or handle keys | Asserted-only | a rule for agents and reviewers; no mechanism |
| Provider evidence | Asserted-only | the project runs the check and records the result |

## Why Now

- The transition plan is final. NIST's IR 8547 was published five weeks before this record, and it sets 2030
  and 2035 for the algorithms nearly every project uses.
- The first deadlines in several regimes fall in 2027 to 2031, which is inside the life of systems being
  designed now.
- Recorded traffic is the part that cannot wait for a deadline: data sent today under classical key exchange
  is exposed if it is still sensitive when the algorithms fall.
- The cloud side has moved. On AWS much of the change is a configuration choice the project must make and can
  get wrong silently, which is the kind of thing a companion rule and an inventory catch.
- An AWS project is under way, so the binding in part 7 would have a first user.

## Risks / Open Questions

1. **Name and placement.** `management/crypto-agility` is the recommendation. The alternatives are a module
   named for PQC, which ages with this one migration, or extending `domains/cryptographic-identity`, which is
   scoped to identity and would not be activated by an ordinary web service.
2. **Opt-in or default-on.** Recommended opt-in. Privacy is default-on because nearly every project handles
   personal data; an inventory requirement on a prototype is overhead with little return.
3. **Inventory format.** Markdown with structured entries is proposed, matching other posture artifacts. A
   project that already produces a CBOM may prefer to validate that directly; the first version does not.
4. **An inventory nobody maintains.** The artifact can be filled once and left. The review date and the
   companion rule are the only pressure against that, and both are weak.
5. **The standards are unfinished.** FN-DSA and HQC are not published; hybrid signature guidance is thin. The
   state list must not assume the current three standards are the final set.
6. **Dates move.** The final IR 8547 tightened the draft. Any date written into reference material needs the
   date it was read beside it.
7. **Evidence quality.** Most of the external table above is below primary. The PDF of IR 8547, the executive
   order, the national timelines, RFC 10024, and the AWS SDK reference must be read before a PRD cites them.
8. **Whether the harness activates it for itself.** The harness uses SSH-signed commits and SHA-pinned
   actions and has little else; a short inventory would be an honest dogfood and a cheap first test.
9. **Overlap with OPP-0072.** Both touch key management on AWS. OPP-0072 governs what the agent may call; this
   record governs what the project records about algorithms. The PRD should keep that line explicit.

## Disposition

## Promotion
