<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# PRD-0044: Review Verdict Ledger — committed verdicts in `management/agent-coordination`

**Version:** 1.0 | **Owner:** @unclenate | **Last Updated:** 2026-12-26 | **Review Cycle:** On-change

**Status:** Proposed
**Date:** 2026-12-26
**Author:** @unclenate
**Reviewers:** @unclenate

## Cross-references

- Promoting OPP: [OPP-0052](../opportunities/OPP-0052-federated-review-lane-contract.md) — `accepted`
  2026-12-26. It holds the field evidence and the original sketch. This PRD changes that sketch in four
  places, listed under "What changed from OPP-0052".
- [PRD-0039](PRD-0039-agent-coordination-control-loop.md) — the control-loop contract, which already defines
  a `verdict` message. It deferred the tie-in to this ledger until "the verdict schema stabilizes here".
- [PRD-0034](PRD-0034-validate-observation-hygiene.md) — the shipped sibling: a validator that lints each
  newly added record in an agent-written ledger. This PRD follows its shape.
- [PRD-0040](PRD-0040-acp-audit-bridge.md) — names `taskId` as the cross-session thread and says a
  cross-session chain keyed on it "is an OPP-0052 question". Answered under Open Questions.
- [`docs/operating-principles.md`](../operating-principles.md) § 9 (split design from enforcement; name the
  adopter), § 10 (label each claim), § 13 (name the source of outside facts).

## Overview

When one AI assistant reviews another's work, the review should leave a record that a person, or a
supervising assistant, can count: which task it was about, who reviewed, what they decided, and what they
found. OPP-0052 records a project that did this by hand for three days and hit two defects. Reviewers made
up their own task ids, so verdicts for one task could not be added up. And a run of tasks was signed off with
no review on record from a different provider than the author's.

This PRD specifies a **review verdict ledger**: one JSON file per verdict, committed to the repository, in a
fixed shape, tied to a review request that names the task. A validator checks the shape, the tie, and that a
closed review request has at least one verdict from a different provider than the author it names.

It does not decide who reviews what, does not run reviews, and does not judge whether a review was any good.

## Goals & Non-Goals

**Goals**

- One verdict shape that any assistant can write and a script can tally.
- One task id per piece of work, declared once, that every verdict about it must use.
- A check, after the fact, that a closed review had an independent-provider verdict on record.
- One verdict vocabulary across the bus message and the committed file.

**Non-Goals**

- Assigning reviewers. That stays an instruction to assistants (Stage 3) and is Asserted-only.
- Detecting work that should have had a review request and did not. Nothing in a repository marks that.
- Verifying that a verdict was really written by the provider it names. The file says so; nothing proves it.
- A binding vote. Verdicts are recorded and counted for a person. This matches the position already stated
  in `docs/architecture/governance-layer-mapping.md`: "recording only, tallied for a human, never binding".
- A new module. See "Where it lives".

## What changed from OPP-0052

1. **Where it lives.** OPP-0052 left open a new `management/coordination` module or a second version of
   `management/work-package`. Since then `management/agent-coordination` shipped and owns `docs/coordination/`
   (its sensitive path) and the `verdict` message. This PRD puts the ledger there. See the next section.
2. **Vocabulary.** OPP-0052 wrote `verdict ∈ approved | rejected | approved-with-findings`. The shipped
   contract and `validate-agent-bus.sh` use `decision ∈ approve | reject | revise` with a `rationale`. The
   ledger uses the shipped words. "Approved with findings" is `approve` with a non-empty `findings` list.
3. **Severity.** OPP-0052 had one `severity` per verdict and gave no values. Here severity belongs to each
   finding, with a fixed list.
4. **The author's provider.** OPP-0052 required a verdict from a different provider than the author and did
   not say where the author's provider is recorded. Nothing in this repository records a provider in
   machine-readable form today (agent ids on the bus are free text; commit trailers are free text). The review
   request therefore declares it.

## Where it lives

The ledger becomes an optional part of `management/agent-coordination`, which moves to 0.2.0.

- **For:** that module already governs `docs/coordination/` and defines `verdict`. A second module would put
  two verdict definitions in two places, which is the conflict this PRD exists to remove. No new module means
  no change to the module catalog or its five index surfaces.
- **Against:** a project that wants the ledger without the bus must still activate the module and carry its
  two required contracts. That is two documents it may not use.
- **Gate.** The validator runs when the module is active **and** `docs/coordination/review-requests/` or
  `docs/coordination/verdicts/` exists. Otherwise it exits 0 and says it was skipped. A project using only the
  bus is unaffected.

The alternative, a separate small module, is kept as Open Question 1.

## The records

Both live under `docs/coordination/`, which the module already marks sensitive.

### Review request — `docs/coordination/review-requests/<taskId>.md`

A Markdown file whose first fenced `yaml` block is:

```yaml
schemaVersion: 1
taskId: adapter-codex-argv        # the canonical id; the file name must match it
author:
  provider: anthropic             # lower-case, [a-z0-9-]+
  model: example-model-a          # free text
scope:                            # what is under review; at least one entry
  - reference/agent-coordination/cli_invokers.py
state: open                       # open | closed
```

- `taskId` matches `^[a-z0-9][a-z0-9._-]{2,63}$`. It is minted here and nowhere else.
- `state: closed` means the work was accepted and merged. Closing is what the coverage check keys on.
- The rest of the file is free prose for the reviewer.

### Verdict — `docs/coordination/verdicts/verdict-<taskId>-<provider>.json`

```json
{
  "schemaVersion": 1,
  "taskId": "adapter-codex-argv",
  "reviewer": { "provider": "openai", "model": "example-model-b" },
  "decision": "revise",
  "rationale": "The task string can be parsed as a flag.",
  "findings": [
    { "severity": "high", "summary": "Leading-dash task becomes an option", "location": "cli_invokers.py:41" }
  ],
  "ts": "2026-12-26T18:04:00Z"
}
```

- `decision` ∈ `approve`, `reject`, `revise` — the same three values as the bus `verdict` message.
- `rationale` is a non-empty string.
- `findings` is a list, possibly empty. Each item has `severity` ∈ `info`, `low`, `medium`, `high`,
  `critical`, a non-empty `summary`, and an optional `location`.
- `ts` is ISO-8601 in UTC.
- An optional `busId` carries the `id` of the bus dispatch the review answered, when there was one.
- One file per task and provider. A later verdict from the same provider replaces the file; history is in git.
- The model names in the examples are placeholders.

A verdict sent on the bus and a verdict file are the same decision in two forms: the message is the live
signal, the file is the record. The file is a superset of the message's payload.

## Stages

Each stage is one or more PRs held at the merge gate. A stage is complete when its exit condition is met.

### Stage 1 — Contract (no validator)

- `docs/coordination/verdict-ledger-contract.md`: the two record shapes above, the lifecycle (request opened →
  verdicts written → request closed), the mapping to the bus message, and what is and is not checked.
- Templates for both records under `platform/templates/coordination/`, listed in
  `platform/templates/README.md`.
- `management/agent-coordination` 0.2.0: the contract as an optional artifact; the companion rule's trigger
  paths gain the new contract; the README's "deferred" list is corrected.
- One paragraph in `control-loop-contract.md` pointing from the `verdict` message to the ledger. No message
  type, payload key, or lifecycle edge changes.
- `docs/architecture/stigmergy.md` and the `harness-governance` skill say the ledger is specified and its
  validator is not yet built.

**Exit condition:** one real review is recorded under the contract: a review request, at least one verdict
written by an assistant from a different provider than the author, and the request closed. The maintainer
names the project where that happens. **No such project is named today.** OPP-0052's evidence is from a
consumer repository this one cannot see. This repository can exercise the shapes and the task-id tie on its
own reviews, but its reviews are written by one provider's assistants, so it cannot by itself exercise the
different-provider rule. Stage 1 may ship and then wait.

### Stage 2 — Validator

- `platform/validators/validate-coordination-verdicts.sh`, the twenty-ninth validator, with the standard
  interface: `[<manifest>] [<project-root>] [<base-branch>]`, `--scan-dir <coordination-dir>` for fixtures,
  `--help`; exit 0, 1 or 2. Bash that delegates to inline Ruby with the standard library's JSON parser. No new
  dependency, and no JSON Schema file read at run time (none of the existing validators does that).
- Diff-based like its sibling: it lints verdict and review-request files added or changed against the base
  branch, and runs the coverage check on requests whose `state` became `closed` in the diff. Files already on
  the base branch are not re-read. Outside a git tree, or with no base, it exits 0 and says so.
- Fixtures and integration tests for every rule in the table below, including the pass case.
- Wired into this repository's CI as a pull-request step. It will report "skipped" here, because this
  repository does not activate the module.
- Every count and list that names the validators moves in the same change (operating principles § 3;
  `validate-list-completeness.sh` check 15 and `validate-catalog-counts.sh` enforce it).

**Exit condition:** the validator has been run on the Stage 1 project's real records, and the first-run
findings are written into this PRD under three headings: wrongly flagged, rightly flagged, cannot flag.

### Stage 3 — Routing instruction and bus tie-in

- A rule in the `harness-onboarding` skill and the coordination guide: when opening a review request, ask an
  assistant from a different provider than the author, and copy the task id from the request.
- The reference orchestrator writes a verdict file when it receives a `verdict` message that carries a task
  id. This needs an optional `taskId` key on the message payload, which is an additive contract change.

**Exit condition:** a project uses the bus and the ledger together. None is identified, so Stage 3 may wait
indefinitely.

## § 10 Claim Classification

"When active" means the module is active and the validator runs in that project's CI. A consumer's CI is its
own, so the strongest level any row reaches is Half-enforced.

| Claim | After Stage 1 | After Stage 2 |
|---|---|---|
| A verdict file has the required fields and allowed values | Asserted-only | Half-enforced when active |
| A verdict's file name agrees with its `taskId` and `reviewer.provider` | Asserted-only | Half-enforced when active |
| A verdict's `taskId` is one declared by a review request | Asserted-only | Half-enforced when active |
| A review request is well-formed and its file name agrees with its `taskId` | Asserted-only | Half-enforced when active |
| A closed review request has a verdict from a provider other than its declared author's | Asserted-only | Half-enforced when active, against providers the files declare |
| The declared providers are the real ones | Asserted-only | Asserted-only |
| Every piece of work that warranted review had a review request | Asserted-only | Asserted-only |
| The reviewer was chosen from a different provider up front | Asserted-only | Asserted-only (Stage 3 adds an instruction, not a check) |
| A verdict reflects a real, careful review | Asserted-only | Asserted-only |

## Functional Requirements

### Must Have

| ID | Stage | Requirement | Acceptance Criteria |
|---|---|---|---|
| FR-001 | 1 | Verdict record shape | The contract defines every field, type and allowed value given under "The records". |
| FR-002 | 1 | Review request shape | The contract defines the fenced block, the id pattern, and the meaning of `closed`. |
| FR-003 | 1 | One vocabulary | The ledger's `decision` values are exactly those `validate-agent-bus.sh` accepts for a `verdict` message. A test in Stage 2 fails if the two lists differ. |
| FR-004 | 1 | Module change | `agent-coordination` is 0.2.0; the new contract is an optional artifact and a companion trigger path; the module's own sensitive path is covered by its trigger paths. |
| FR-005 | 1 | Templates | Both templates exist and are listed in the templates README. |
| FR-006 | 1 | Honest neighbours | No shipped file says the validator exists before Stage 2 merges. |
| FR-007 | 2 | Shape check | A verdict with a missing field, a wrong type, an unknown `decision` or `severity`, an empty `rationale`, or a malformed `ts` fails, naming the file and the field. |
| FR-008 | 2 | Name check | A verdict or request whose file name disagrees with its contents fails. |
| FR-009 | 2 | Task-id tie | A verdict whose `taskId` has no review request in the same tree fails. |
| FR-010 | 2 | Coverage check | A request that became `closed` in the diff, with no verdict whose `reviewer.provider` differs from `author.provider`, fails. A request still `open` is not checked. |
| FR-011 | 2 | Gate and skip | Module inactive, or neither directory present, exits 0 with a "skipped" line. No git tree or no base exits 0 with a note. |
| FR-012 | 2 | Grandfathering | Files unchanged from the base branch are not linted. |
| FR-013 | 2 | Counts and lists | Every validator count and list is updated in the same change and the two list validators pass. |
| FR-014 | all | Promotion | OPP-0052's Promotion section links this PRD. |

### Should Have

| ID | Stage | Requirement | Acceptance Criteria |
|---|---|---|---|
| FR-S01 | 2 | Tally output | With `--tally`, the validator prints one line per task: counts of each decision and the providers seen. Informational; never changes the exit code. |
| FR-S02 | 3 | Routing instruction | The onboarding skill carries the two-sentence rule. |
| FR-S03 | 3 | Bus tie-in | The reference orchestrator writes a conforming file for a `verdict` message that carries a `taskId`. |

### Out of Scope

| Feature | Reason | Revisit |
|---|---|---|
| A fixed list of provider names | Vendors change; the check needs only "different", not "known" | If misspellings defeat the coverage check in practice |
| Signed verdicts | No key infrastructure in the harness; PRD-0040 covers tamper-evidence for a different record | When a project needs to prove who wrote a verdict |
| Requiring `approve` before close | The ledger records; a person decides | If a project asks for a binding rule |
| Linting verdicts on the live bus | `validate-agent-bus.sh` already does, for transcripts | — |

## Implementation Deferral

| Deferred implementation | Deferred to | Why deferred |
|---|---|---|
| The validator | Stage 2 | The shapes have not been used once under this contract; § 9 |
| Routing instruction, bus tie-in | Stage 3 | Needs a project using both the bus and the ledger |

What Stage 1 commits to: the two record shapes, the single vocabulary, and the rule that a task id is minted
only in a review request.

## Technical Constraints

- Bash 3.2 compatible; shellcheck clean at warning level; exit codes 0, 1, 2; inline Ruby, standard library
  only.
- Committed verdict files are text and may carry anything a reviewer writes. The validator treats every field
  as data and executes nothing from them.
- `docs/coordination/` is a sensitive path for this module. Verdict and request files fall under it. The
  companion rule's trigger paths cover the contracts, not each record: writing a verdict must not require a
  change-log entry.
- Private names must not enter this repository's own records. The templates and fixtures use neutral ids.

## Open Questions

1. **Module home.** This PRD chooses `management/agent-coordination`. If the first adopter wants the ledger
   and not the bus, splitting it into its own small module later is a rename-class change and would follow
   the rule added to the release guide on 2026-12-26. Decide before Stage 1 merges.
2. **One verdict per provider per task, or many.** Replacing the file keeps the tally simple and leaves
   history in git. A project that wants several rounds visible side by side would need a sequence number in
   the name.
3. **Is `revise` a decision or a state.** The bus treats it as a terminal decision. A reviewer who says
   "revise" and later "approve" writes the file twice. Acceptable for now.
4. **A chain keyed on `taskId`** (PRD-0040's question). Not in this PRD. The ledger is committed files; git
   history is the integrity record. Revisit if verdicts are ever kept outside git.
5. **Should closing require the different-provider verdict to be `approve`.** This PRD says no: any decision
   from a different provider satisfies the check, because the check is about an independent read existing,
   not about its outcome.

## Acceptance Criteria

- Stage 1: FR-001 to FR-006 met; the module graph, sensitive-path, companion and list validators pass.
- Stage 2: FR-007 to FR-013 met; the first-run findings are written into this PRD.
- OPP-0052 → no further status change is needed; it is `accepted` and this PRD is its promotion.
