<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# PRD-0043: Crypto-Agility Overlay — `management/crypto-agility`

**Version:** 1.3 | **Owner:** @unclenate | **Last Updated:** 2026-12-23 | **Review Cycle:** On-change

**Status:** Accepted (2026-12-22)
**Date:** 2026-12-22
**Author:** @unclenate
**Reviewers:** @unclenate

## Cross-references

- Promoting OPP: [OPP-0073](../opportunities/OPP-0073-post-quantum-crypto-agility.md) — `accepted` 2026-12-22. It holds the design, the external facts with how each was read, and the trial's findings. This PRD does not restate them.
- The trial: [`docs/crypto/cryptographic-inventory.md`](../crypto/cryptographic-inventory.md), this repository's own inventory.
- Staging precedent and its lesson: [PRD-0042](PRD-0042-aws-mcp-governance-binding.md), which was staged around a consumer that did not exist.
- Validator precedent: `platform/validators/validate-foundry-target.sh` — opt-in, gated on a required artifact, with a `--scan-file` mode.
- Overlay precedent: `management/privacy-by-design` — the project declares its own regime.

## Overview

Standards bodies have set dates after which today's public-key algorithms may not be used. A project that
wants to meet them first has to know where it uses cryptography and who decides each use. OPP-0073 proposes
that the harness govern that knowledge: an inventory, a declared posture, and a rule that changes to
cryptographic surfaces update the inventory. The harness ships no cryptography and recommends no library.

This PRD builds the overlay in three stages. Its first user is named and exists: this repository, which
wrote a trial inventory on the day OPP-0073 was accepted.

## Goals & Non-Goals

**Goals:**

- Ship `platform/profiles/management/crypto-agility/` as an opt-in overlay.
- Ship the inventory and posture templates with the three format changes the trial found.
- Activate the overlay on this repository and keep its inventory true.
- Ship a validator for shape, enums, and date consistency, after the contract has been used.
- State at every stage which claims are checked and which are asserted.

**Non-Goals:**

- **Discovering cryptographic use.** No scanning of code, dependencies, or deployed systems. A scanner's
  bill of materials is an accepted input.
- **Judging an algorithm.** The validator never decides whether a choice is strong or correct.
- **Assigning a regime.** The project declares the regime and dates it is held to.
- **Carrying deadlines as enforced data.** Regime dates live in dated reference material.
- **Default-on.** Unlike the privacy overlay, this one is opt-in.

## What the trial settled

These are taken as decided, on the evidence of the trial and the re-read sources:

1. **Format.** Markdown, one `###` heading per entry, one `- **Field:** value` line per field, as the trial
   inventory is written. A machine-readable bill of materials is an input and not the artifact.
2. **Scope includes hashes and symmetric algorithms that also end in 2030.** This reverses the line in
   OPP-0073 that left them out; the standard was read and it does set dates for them.
3. **Purpose gains `integrity-hash`**, and after the second trial `symmetric-encryption` and
   `message-authentication`.
4. **State gains `no-migration-target`**, carrying a reason and a date to look again. It is distinct from
   `classical-accepted-until`, which records a decision to wait.
5. **`unknown` and `not-assessed` are valid permanently.** The validator never fails an entry for being
   unknown. It may fail an entry for having no review date.
6. **Control is usually someone else's.** The template leads with control and the runtime that decides the
   algorithm, because four of the trial's five entries were platform-decided.

## Stages

Each stage is one or more PRs held at the merge gate. A stage is complete when its exit condition is met.

### Stage 1 — Contract (no validator)

- The module: `module.yaml` and `README.md`. Required artifacts: the inventory and the posture. A companion
  rule and review gates as below.
- Templates under `platform/templates/crypto/`: the inventory, the posture, and a signature-migration ADR.
- This repository's inventory moved to the final format, a posture written for it, and the module activated
  on this repository's manifest.
- Registration across the catalog surfaces.

**Exit condition:** the overlay is active on this repository with both artifacts present, and the inventory
has been reviewed once after the day it was written, with the review recorded in it. Everything in this
stage is Asserted-only except artifact presence and the companion rule.

**Met 2026-12-23.** The overlay was activated on 2026-12-22 and the inventory was reviewed the next day; the
review is recorded in the inventory's review log. The review found the inventory wrong about what signs the
history on `main`, which is direct evidence for the table below: "entries are true" is Asserted-only, and an
author's care did not make it otherwise.

### Stage 2 — Validator

- `validate-crypto-inventory.sh` with a `--scan-file` mode. It checks: every entry has every field; purpose,
  control, and state are from their lists; every entry has a review date; a `classical-accepted-until` or
  `no-migration-target` date is not in the past; a `classical-accepted-until` date is not later than the
  posture's declared disallow date; `provider-managed-verified` names its evidence.
- Fixtures for each failure and for a clean inventory, run in CI.

**Exit condition:** the validator has run in this repository's CI across at least one change to the
inventory, and what it wrongly flagged or missed is recorded. It starts with this repository's inventory
passing, which is the "predict-clean" path.

**Shipped 2026-12-23**, and the exit condition is met by the PR that shipped it, which changes the inventory
and runs the validator in CI. What the first runs showed:

- *Wrongly flagged:* two package-tool names written in backticks inside a Purpose field were read as values
  outside the list. The rule was kept and stated in the template: in Purpose, Control, and State, backticks
  are reserved for the listed values. The inventory's wording was changed, not the validator.
- *Rightly flagged:* the fictional AWS sample's inventory had no review log.
- *Missed, and will always miss:* whether an entry is true. The validator passes this repository's inventory
  both as first written and as corrected by the first review.
- *Not exercised:* the assess-by and hard-stop checks have never fired on a real inventory, only on fixtures.

### Stage 3 — Skill and provider reference

- A `harness-crypto-agility` skill: the inventory method, the rule that an assistant proposes and a person
  chooses, and the regime table with the date each row was read.
- AWS reference material under the module, as OPP-0073 part 7 describes.

**Exit condition:** used once on a project with real cryptographic surface: TLS it configures, keys it
manages, or tokens it signs. This repository has none of those. **No such project is identified today, so
Stage 3 may wait indefinitely**, and that is stated here so it is not planned around.

A second trial against the fictional AWS sample project may be run at any stage to exercise the fields this
repository does not. It is not adoption and meets no exit condition. *Run 2026-12-22:* seven entries, in
`platform/examples/sample-projects/aws-serverless-api/docs/crypto/`. It added two purposes and found that a
TLS entry must say whether its value was configured or observed, that control is often split between a
project and a provider, and that per-environment duplication has no shorthand. The last two are left for
Stage 2 to weigh against what a validator can parse.

## The companion rule

A change to a cryptographic surface should update the inventory or carry an ADR. Which paths are
cryptographic surfaces differs by project, and the harness has no per-project override for trigger paths.

Stage 1 therefore ships a narrow default that is true in most repositories: certificate and key files by
extension, directories conventionally holding them, and code-signing configuration. It is stated in the
README as partial. A project whose TLS policy lives in infrastructure code is covered for that only where
another module (`delivery/production-saas`, `domains/aws`) already makes those paths sensitive.

The rule on whole dependency manifests that `domains/cryptographic-identity` uses is **not** copied. It
fires on every dependency change.

## § 10 Claim Classification

| Claim | After Stage 1 | After Stage 2 |
|---|---|---|
| The inventory and posture exist | Enforced when the module is active (required artifacts) | same |
| Entries are well-formed, with valid purpose, control, and state | Asserted-only | Enforced when the validator runs in the consumer's CI |
| Dates are consistent with the declared regime | Asserted-only | Half-enforced (checked against the project's own declaration, which it can set loosely) |
| Entries are reviewed | Asserted-only | Half-enforced (a review date must exist; nothing checks a review happened) |
| The inventory is complete | Asserted-only | Asserted-only |
| Entries are true | Asserted-only | Asserted-only |
| Surface changes carry a record | Half-enforced (default trigger paths only) | same |
| An assistant does not choose an algorithm or handle keys | Asserted-only | Asserted-only |

## Functional Requirements

### Must Have

| ID | Stage | Requirement | Acceptance Criteria |
|---|---|---|---|
| FR-001 | 1 | Module ships | `module.yaml` and `README.md` pass `validate-module-graph`, `validate-manifest`, `validate-trust-tier`, and `validate-sensitive-paths`. |
| FR-002 | 1 | Inventory template | Carries every field in OPP-0073 part 2 plus the three trial changes; `unknown` is offered wherever a value may not be knowable. |
| FR-003 | 1 | Posture template | Declared regime (or none), the dates committed to, minimum TLS version, hybrid policy, and the date entries must be assessed by. |
| FR-004 | 1 | Self-activation | The overlay is active on this repository's manifest; `HARNESS.md` lists it; both artifacts exist. |
| FR-005 | 1 | Registration | Every list and count surface updated in the same PR; the full chain is green. |
| FR-006 | 2 | Validator | As listed under Stage 2; exits 0 when the module is inactive. |
| FR-007 | 2 | Fixtures | One per failure class and one clean, run in CI. |
| FR-008 | 3 | Skill | Passes `validate-skill-content` and states the § 10 level of each part. |
| FR-009 | all | Promotion | OPP-0073's Promotion section links this PRD. |

### Out of Scope

| Feature | Reason | Revisit |
|---|---|---|
| Validating a CycloneDX bill of materials directly | the artifact is the inventory; a scanner cannot know data lifetime or decisions | when a consumer produces one |
| Provider bindings other than AWS | one reference first | per consumer demand |
| Checking negotiated TLS parameters | needs a live system | never in this repository's CI |

## Open Questions

- **The module's tier.** *Answered in Stage 1:* declared Tier 4. The default paths match none of the
  validator's Tier 5 samples, so a low-criticality project can activate the overlay. The original question:
  decide in Stage 1 against `validate-trust-tier.sh`, as PRD-0042 did. Key and
  certificate paths may match the validator's Tier 5 samples; the declared tier follows from what the default
  trigger paths honestly are, and a low-criticality project must still be able to activate the overlay.
- **How the validator reads Markdown entries.** *Answered in Stage 2:* headings and bullets, as the
  inventories are written. An entry is a `### <n>. <name>` heading; a field is a `- **Name:** value` line
  with indented continuation lines. It held for both inventories without a frontmatter block. Its one cost is
  the backtick rule above. The original question: heading-and-bullet parsing is fragile; decide between that
  and a small frontmatter block per entry.
- **What "reviewed" should require.** A date alone invites a bump with no review. Stage 1's exit condition
  is where this gets its first evidence. *Evidence, 2026-12-23:* the first review changed three of five
  entries and added two. It recorded, per entry, how the fact was checked and what was found. Stage 2 should
  require a review-log entry of that shape, and should not accept a changed date alone.
- **Whether the posture belongs in the inventory file.** Two required files for a five-entry inventory may
  be one too many. *Kept as two in Stage 2:* the validator reads two table rows from the posture, which is
  not enough reason to merge them, and a change of regime has its own companion rule.
- **Split control and per-environment duplication** (from the second trial). Not addressed in Stage 2. The
  validator accepts more than one Control value in an entry, which covers split control; duplication across
  environments still has no shorthand.

## Technical Constraints

- **Facts carry a date and a source.** Regime dates in reference material name the document and the day it
  was read.
- **Counts.** Stage 1 adds one profile module and a template directory; Stage 2 adds one validator; Stage 3
  adds one skill. Each PR finds the full set of surfaces by running `validate-list-completeness.sh` and
  `validate-catalog-counts.sh`.
- **Governance entrypoints.** Activating a module on this repository edits `HARNESS.md`, which needs an
  operating-principles entry or an ADR in the same change.

## Acceptance Criteria

Each stage is accepted when its exit condition is met and recorded. The PRD is complete when Stage 2's exit
condition is met and Stage 3 is either met or recorded as waiting for a project.
