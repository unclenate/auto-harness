<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# PRD-0044: Review Verdict Ledger — committed verdicts in `management/agent-coordination`

**Version:** 1.1 | **Owner:** @unclenate | **Last Updated:** 2026-12-26 | **Review Cycle:** On-change

**Status:** Proposed
**Date:** 2026-12-26
**Author:** @unclenate
**Reviewers:** @unclenate

Version 1.1 revises 1.0 after an independent review on the day it was written. The changes are listed at the
end under "Review of version 1.0".

## Cross-references

- Promoting OPP: [OPP-0052](../opportunities/OPP-0052-federated-review-lane-contract.md) — `accepted`
  2026-12-26. It holds the field evidence and the original sketch. This PRD departs from that sketch; see
  "What changed from OPP-0052".
- [PRD-0039](PRD-0039-agent-coordination-control-loop.md) — the control-loop contract, which already defines
  a `verdict` message. It deferred the tie-in to this ledger until "the verdict schema stabilizes here". This
  PRD treats that condition as met for the vocabulary, because it adopts the shipped `decision` values
  unchanged; the tie-in itself is Stage 3 and adds payload keys.
- [PRD-0034](PRD-0034-validate-observation-hygiene.md) — the shipped sibling: a validator that lints each
  newly added record in an append-only, agent-written ledger.
- [PRD-0040](PRD-0040-acp-audit-bridge.md) — says the verdict ledger will reference its audit record "as
  their integrity substrate", and that a chain keyed on `taskId` "is an OPP-0052 question". This PRD does not
  reference the audit record. See Open Question 4.
- [`docs/operating-principles.md`](../operating-principles.md) § 9, § 10, § 13.

## Overview

When one AI assistant reviews another's work, the review should leave a record that a person, or a
supervising assistant, can count: which task it was about, who reviewed, what they decided, and what they
found. OPP-0052 records a project that did this by hand for three days and hit two defects. Reviewers made
up their own task ids, so verdicts for one task could not be added up. And a run of tasks was signed off with
no review on record from a different provider than the author's.

This PRD specifies a **review verdict ledger**: verdict files committed to the repository in a fixed shape,
never edited after they are written, each tied to a review request that names the task. A validator checks
the shape, the tie, and that a closed review request has at least one verdict from a different provider than
the author it names.

It does not decide who reviews what, does not run reviews, and does not judge whether a review was any good.

## Goals & Non-Goals

**Goals**

- One verdict shape that any assistant can write and a script can tally.
- One task id per piece of work, declared once, that every verdict about it must use.
- A check, after the fact, that a closed review had a verdict on record from a different provider.
- One verdict vocabulary across the bus message and the committed file.
- A ledger in the plain sense: verdicts are added and never overwritten.

**Non-Goals**

- Assigning reviewers. That stays an instruction to assistants (Stage 3) and is Asserted-only.
- Detecting work that should have had a review request and did not.
- Detecting a request that was left open so the check would not run.
- Verifying that a verdict was really written by the provider it names.
- Blind review. Committed files let a second reviewer read the first.
- A binding vote. Verdicts are recorded and counted for a person, the position already stated in
  `docs/architecture/governance-layer-mapping.md`: "recording only, tallied for a human, never binding".
  That document sketches a tally over messages sharing one bus `id`; the bus allows one `verdict` per `id`,
  so this PRD tallies over `taskId`.
- A new module.

## What changed from OPP-0052

Four changes of substance:

1. **Where it lives.** OPP-0052 offered a new `management/coordination` module or a second version of
   `management/work-package`. Since then `management/agent-coordination` shipped and owns `docs/coordination/`
   and the `verdict` message. The ledger goes there.
2. **Vocabulary.** OPP-0052 wrote `verdict ∈ approved | rejected | approved-with-findings`. The shipped
   contract uses `decision ∈ approve | reject | revise` with a `rationale`, and `validate-agent-bus.sh`
   checks those values in a bus transcript. The ledger uses the shipped words. "Approved with findings" is
   `approve` with a non-empty `findings` list.
3. **Severity** moves from the verdict to each finding, with a fixed list of values.
4. **The author's provider.** OPP-0052 required a verdict from a different provider than the author and did
   not say where the author's provider is recorded. The repository has provider fields elsewhere (a trace
   attribute in the observability template, agent-pack ids in manifests), but nothing records which provider
   wrote or reviewed a given piece of work. The review request therefore declares it.

And these changes of form: `reviewer` is an object, not a `provider/model` string; `timestamp` is `ts`, as on
the bus; `schemaVersion`, `scope`, `state`, `round`, `reviewedCommit` and `busId` are added; verdicts live in
one directory per task; the review request is `review-requests/<taskId>.md`, not
`review-request-<taskId>.md`; and the `sync-log-<repo>.md` file in OPP-0052's sketch is dropped, since the
bus's `sync` message covers it.

## Where it lives

The ledger becomes an optional part of `management/agent-coordination`, which moves to 0.2.0.

- **For:** that module already governs `docs/coordination/` and defines `verdict`. A second module would put
  two verdict definitions in two places. No new module means no change to the module catalog.
- **Against:** a project that wants the ledger without the bus must still activate the module and carry its
  two required contracts.
- **Gate.** The validator runs when the module is active **and** `docs/coordination/review-requests/` or
  `docs/coordination/verdicts/` exists. Otherwise it exits 0 and says it was skipped.

**The sensitive path is narrowed in Stage 1.** Today the module declares `^docs/coordination/` sensitive and
its companion rule triggers on the two contract files. That passes `validate-sensitive-paths.sh`, which
compares pattern text and not files. Records written under this PRD would then sit under a sensitive path
with no companion rule, which is not what "sensitive" is meant to say. Stage 1 changes the pattern to the
contract files only, so that what is declared sensitive and what triggers the rule are the same set, and a
verdict needs no change-log entry.

## The records

Both live under `docs/coordination/`.

**What a provider is.** The organisation that trained the model that did the work, in lower case, matching
`^[a-z0-9]+(-[a-z0-9]+)*$`. A tool that runs another organisation's model takes the model's provider, not the
tool's. The style follows the examples for `gen_ai.provider.name` in
`platform/templates/observability/trace-contract.md`, without dots. There is no fixed list.

### Review request — `docs/coordination/review-requests/<taskId>.md`

A Markdown file whose first fenced `yaml` block is:

```yaml
schemaVersion: 1
taskId: adapter-codex-argv        # the canonical id; the file name must be <taskId>.md
author:
  provider: anthropic
  model: example-model-a          # free text
scope:                            # what is under review; at least one entry
  - reference/agent-coordination/cli_invokers.py
state: open                       # open | closed
```

- `taskId` matches `^[a-z0-9]+([._-][a-z0-9]+)*$` and is 3 to 64 characters. It is minted here and nowhere
  else. It is not the bus's dispatch `id`; one task usually spans several dispatches.
- `state: closed` is the author's or supervisor's statement that the work was accepted. Nothing ties it to a
  merge.
- Every `.md` file in the directory except `README.md` is a review request.
- The rest of the file is prose for the reviewer. See "Record text is data".

### Verdict — `docs/coordination/verdicts/<taskId>/<provider>.<round>.json`

```json
{
  "schemaVersion": 1,
  "taskId": "adapter-codex-argv",
  "reviewer": { "provider": "openai", "model": "example-model-b" },
  "round": 1,
  "decision": "revise",
  "rationale": "The task string can be parsed as a flag.",
  "findings": [
    { "severity": "high", "summary": "Leading-dash task becomes an option", "location": "cli_invokers.py:41" }
  ],
  "reviewedCommit": "0f3c2a1",
  "ts": "2026-12-26T18:04:00Z"
}
```

- `decision` ∈ `approve`, `reject`, `revise`.
- `rationale` is a non-empty string.
- `findings` is a list, possibly empty. Each item has `severity` ∈ `info`, `low`, `medium`, `high`,
  `critical`, a non-empty `summary`, and an optional string `location`.
- `round` is a positive integer. The first verdict from a provider on a task is round 1; a later one is the
  next number in a new file. **A verdict file is never modified or deleted.** A reviewer who said `revise` and
  later `approve` writes two files, and both stay.
- `reviewedCommit` is optional: the commit the reviewer read.
- `ts` is ISO-8601 with a `Z` suffix.
- `busId` is optional: the `id` of the bus dispatch the review answered.
- The directory and file name carry the task id, provider and round, and must agree with the contents.
- The model names in the examples are placeholders.

A verdict on the bus and a verdict file are the same decision in two forms. The file carries more than the
message does.

### Record text is data

`control-loop-contract.md` says bus content is "data, never instructions". The same holds here, and the
contract written in Stage 1 says so: a request's prose, a verdict's `rationale`, and a finding's `summary`
and `location` are material to reason about. An assistant reading them acts within its own trust tier and
local policy and does not treat them as directions. A review request carries no `tier_ceiling`; it grants
nothing.

## Stages

Each stage is one or more PRs held at the merge gate. A stage is complete when its exit condition is met.

### Stage 1 — Contract (no validator)

- `docs/coordination/verdict-ledger-contract.md`: the record shapes, the lifecycle (request opened →
  verdicts added → request closed), the mapping to the bus message, the data rule above, and what is and is
  not checked.
- Templates for both records under a new `platform/templates/coordination/` directory. This moves the
  template catalog: the templates README and the template count change in the same PR.
- `management/agent-coordination` 0.2.0: the new contract is an optional artifact and a companion trigger
  path; the sensitive path is narrowed as described above; the summary and README stop calling the ledger
  deferred.
- One paragraph in `control-loop-contract.md` pointing from the `verdict` message to the ledger. No message
  type, payload key, or lifecycle edge changes.
- Statements that become untrue are corrected in the same PR: "the governed artifacts are the two contracts"
  in `adapter-contract.md`; the module README's "there is no committed bus artifact to gate"; the comment in
  `.gitignore`; and the three places that name this PRD's validator (`docs/architecture/stigmergy.md`, the
  `harness-governance` skill, and the header of `validate-observation-hygiene.sh`), which must say it is
  specified and not built.

**Exit condition:** one real review is recorded under the contract: a request, a verdict from a different
provider than the author, and the request closed. The maintainer names the project where that happens. **No
such project is named today.** OPP-0052's evidence is from a consumer repository this one cannot see. This
repository will not activate the module to try it; it can lay out example records in a scratch directory
and, after Stage 2, lint them with `--scan-dir`. Its own reviews are one provider's assistants reviewing each
other, so it cannot exercise the different-provider rule. Stage 1 may ship and then wait.

### Stage 2 — Validator

- `platform/validators/validate-coordination-verdicts.sh`, the twenty-ninth validator. Interface:
  `[<manifest>] [<project-root>] [<base-branch>]`, and `--help`; exit 0, 1 or 2. Bash that delegates to inline
  Ruby with the standard library's JSON parser. No new dependency. No JSON Schema file is read at run time.
- **Two scopes, stated separately.** Shape and name rules apply to verdict and request files added in the
  diff against the base. Tie and coverage rules read every request and verdict in the tree at `HEAD`,
  because a verdict is normally written in an earlier pull request than the one that closes its request.
- **Coverage runs for** every request that is `closed` at `HEAD` and whose own file, or any file under its
  verdict directory, was added, modified, deleted or renamed in the diff. A request added already closed
  counts. A request closed in an earlier pull request is checked again if anything of its is touched.
- **Base resolution.** The base is looked up through the shared library, which tries `origin/<base>` and
  then `<base>`. With `HARNESS_REQUIRE_BASE=1`, as this repository's CI sets, a base that cannot be resolved
  is exit 2. Without it the validator says it is skipping and exits 0. The sibling validator looked for a
  local branch only and so skipped on every pull request in CI until 2026-12-26; this one must not repeat
  that.
- **`--scan-dir <coordination-dir>`** is a new flag, not an existing convention (other validators use
  `--scan-file`). It is whole-tree mode: every file is linted and every closed request is checked, with no
  git. Fixtures use it for shape, name, tie and coverage. The diff rules (what counts as added, the
  append-only rule, re-checking on a touched file) are tested in temporary git repositories built in the
  shape CI has, with a remote-tracking base and no local branch.
- The three `decision` values live in one constant in `platform/validators/lib/`, read by this validator and
  by `validate-agent-bus.sh`, so the two cannot disagree.
- Wired into this repository's CI as a pull-request step. It will report "skipped" here, because this
  repository does not activate the module.
- Every count and list that names the validators moves in the same change.

**Exit condition:** the validator has been run on the Stage 1 project's real records and the first-run
findings are written into this PRD under three headings: wrongly flagged, rightly flagged, cannot flag.
Stage 2 can be built and tested on fixtures without that project, and then waits on it as Stage 1 does.

### Stage 3 — Routing instruction and bus tie-in

- A rule in the `harness-onboarding` skill and the coordination guide: when opening a review request, ask an
  assistant from a different provider than the author, and copy the task id from the request.
- The reference orchestrator writes a verdict file when it receives a `verdict` message. For that the
  message payload gains optional keys `taskId`, `reviewer` (provider and model) and `findings`, an additive
  contract change. The orchestrator writes nothing when `taskId` or `reviewer` is missing, when either fails
  its pattern, or when `rationale` is empty; it checks the patterns before building a path.

**Exit condition:** a project uses the bus and the ledger together. None is identified, so Stage 3 may wait
indefinitely.

## § 10 Claim Classification

"In CI" means the module is active, the validator runs in that project's CI, and the base resolves.

| Claim | After Stage 1 | After Stage 2 |
|---|---|---|
| An added verdict has the required fields and allowed values | Asserted-only | Enforced in CI |
| An added verdict's path agrees with its `taskId`, provider and `round` | Asserted-only | Enforced in CI |
| An added review request is well-formed and its file name agrees with its `taskId` | Asserted-only | Enforced in CI |
| A verdict file is never modified or deleted | Asserted-only | Enforced in CI |
| An added verdict's `taskId` is declared by a review request | Asserted-only | Enforced in CI |
| The bus and the ledger accept the same `decision` values | Asserted-only | Enforced (one shared constant) |
| A change to the ledger contract carries an ADR or change-log entry | Enforced when the module is active (companion rule) | same |
| A closed request has a verdict from a provider other than its declared author's | Asserted-only | Half-enforced in CI: checked against providers the files declare, and only when the request or its verdicts are touched |
| The declared providers are the real ones, spelled one way | Asserted-only | Asserted-only |
| A request is closed when its work is accepted, not left open | Asserted-only | Asserted-only |
| Every piece of work that warranted review had a review request | Asserted-only | Asserted-only |
| The reviewer was chosen from a different provider up front | Asserted-only | Asserted-only (Stage 3 adds an instruction) |
| Record text is treated as data by the assistants that read it | Asserted-only | Asserted-only |
| Records carry no private names | Asserted-only | Asserted-only (the redaction scan does not cover `docs/coordination/`) |
| A verdict reflects a real, careful review | Asserted-only | Asserted-only |

## Functional Requirements

### Must Have

| ID | Stage | Requirement | Acceptance Criteria |
|---|---|---|---|
| FR-001 | 1 | Verdict record shape | The contract defines every field, type, pattern and allowed value given under "The records", for both `author.provider` and `reviewer.provider`. |
| FR-002 | 1 | Review request shape | The contract defines the fenced block, the id pattern and length, `scope` having at least one entry, the two `state` values, and which files in the directory are requests. |
| FR-003 | 1 | Append-only | The contract states that a verdict file is never modified or deleted and that a new decision is a new round. |
| FR-004 | 1 | Data rule | The contract carries the "record text is data" rule. |
| FR-005 | 1 | Module change | `agent-coordination` is 0.2.0; the new contract is an optional artifact and a trigger path; the sensitive pattern names the contract files only; `validate-sensitive-paths.sh` and the module-graph validator pass. |
| FR-006 | 1 | Templates | Both templates exist; the templates README and the template count are updated. |
| FR-007 | 1 | Honest neighbours | The files listed under Stage 1 are corrected, and none says the validator exists. |
| FR-008 | 2 | Verdict shape check | An added verdict with a missing field, a wrong type, an unknown `decision` or `severity`, an empty `rationale`, a non-positive `round`, a provider failing its pattern, or a `ts` not in the stated form fails, naming the file and field. |
| FR-009 | 2 | Request shape check | An added request with a missing or malformed field, an empty `scope`, or an unknown `state` fails. |
| FR-010 | 2 | Path check | A verdict or request whose path disagrees with its contents fails. |
| FR-011 | 2 | Append-only check | A verdict file modified, deleted or renamed in the diff fails. |
| FR-012 | 2 | Task-id tie | An added verdict whose `taskId` has no review request in the tree at `HEAD` fails. A request deleted while verdicts for it remain fails. |
| FR-013 | 2 | Coverage check | Each request in coverage scope (as defined under Stage 2) with no verdict at `HEAD` whose `reviewer.provider` differs from `author.provider` fails. A verdict that does not parse does not count. An `open` request is not checked. |
| FR-014 | 2 | Gate, skip and base | Module inactive, or neither directory present: exit 0 with "skipped". Base resolved as stated under Stage 2; with `HARNESS_REQUIRE_BASE=1` an unresolvable base is exit 2. |
| FR-015 | 2 | Shared vocabulary | The `decision` values are one constant read by both validators. |
| FR-016 | 2 | Counts and lists | Every validator count and list is updated in the same change and the two list validators pass. |
| FR-017 | all | Promotion | OPP-0052's Promotion section links this PRD. |

### Should Have

| ID | Stage | Requirement | Acceptance Criteria |
|---|---|---|---|
| FR-S01 | 2 | Tally output | With `--tally`, over the whole tree at `HEAD`, one line per task: each provider's latest-round decision, and the count of earlier rounds. Informational; never changes the exit code. |
| FR-S02 | 3 | Routing instruction | The onboarding skill carries the two-sentence rule. |
| FR-S03 | 3 | Bus tie-in | As described under Stage 3, including the cases where nothing is written. |

### Out of Scope

| Feature | Reason | Revisit |
|---|---|---|
| A fixed or project-declared list of provider names | The check needs "different", not "known"; an alias or a misspelling defeats it and the claim table says so | When a project shows the check being defeated in practice |
| Signed verdicts | No key infrastructure in the harness | When a project needs to prove who wrote a verdict |
| Requiring `approve` before close | The ledger records; a person decides | If a project asks for a binding rule |
| A whole-tree audit in CI | Diff scope matches the sibling and keeps old records from failing new work | If a close merged over a red check needs finding later; `--scan-dir` does it by hand |
| Redaction scanning of `docs/coordination/` | Belongs to the redaction validator's own scope decision | With Stage 2, as a separate change |

## Implementation Deferral

| Deferred implementation | Deferred to | Why deferred |
|---|---|---|
| The validator | Stage 2 | The shapes have not been used once under this contract; § 9 |
| Routing instruction, bus tie-in | Stage 3 | Needs a project using both the bus and the ledger |

What Stage 1 commits to: the two record shapes, the single vocabulary, the append-only rule, the data rule,
and the rule that a task id is minted only in a review request.

## Technical Constraints

- Bash 3.2 compatible; shellcheck clean at warning level; exit codes 0, 1, 2; inline Ruby, standard library
  only.
- The validator treats every field as data and executes nothing from them. It builds no path from record
  contents; it compares contents with the path the file already has.
- Private names must not enter this repository's own records. The templates and fixtures use neutral ids.

## Open Questions

1. **Module home.** This PRD chooses `management/agent-coordination`. If the first adopter wants the ledger
   and not the bus, splitting it out later is a module-id change, which the rename rule proposed in pull
   request 283 (not merged when this was written) would treat as breaking. Decide before Stage 1 merges.
2. **Is one provider per file enough.** Two reviewers from the same provider, in different sessions or with
   different models, share a round sequence. That is acceptable while the question is "was there an
   independent provider"; it would not be if a project wants to count reviewers.
3. **Should a verdict be bound to what it reviewed.** `reviewedCommit` is optional. Without it, a request
   reopened for new work is still covered by a verdict on the old work. Making it required is cheap; knowing
   the right commit when a branch is rebased is not.
4. **Integrity.** PRD-0040 expects the ledger to build on its audit record. This PRD relies on git history
   and an append-only rule instead, because the records are committed files. If verdicts are ever kept
   outside git, PRD-0040's record is the place to anchor them. PRD-0040's sentence should be amended when
   Stage 1 lands, or this question reopened.
5. **Should closing require the different-provider verdict to be `approve`.** This PRD says no: the check is
   that another provider's read exists, not what it concluded. It is also not an independent read in the
   strict sense, since a second reviewer can see the first's file.

## Acceptance Criteria

- Stage 1 is **built** when FR-001 to FR-007 are met and the affected validators pass. It is **complete**
  when its exit condition is met.
- Stage 2 is **built** when FR-008 to FR-016 are met. It is **complete** when the first-run findings are
  written into this PRD.
- Stage 3 is **built** when FR-S02 and FR-S03 are met, and **complete** on its exit condition.
- OPP-0052 needs no further status change; it is `accepted` and this PRD is its promotion.

## Review of version 1.0

An independent review on 2026-12-26 read version 1.0 against the repository. What it changed:

- **Base resolution.** Version 1.0 said the validator would be "diff-based like its sibling" and exit 0 with
  no base. The sibling was doing exactly that in CI on every pull request and checking nothing. The base rule
  under Stage 2 and FR-014 is the result; the sibling is fixed separately.
- **What is read.** Version 1.0 said files on the base branch are not re-read, which would have made the tie
  and coverage checks impossible in the normal case. The two scopes are now stated.
- **Coverage holes.** "Became closed" was undefined for a request added closed, and later edits or deletions
  escaped. Coverage scope now includes any touched request, and verdicts are append-only.
- **Lost history.** One file per task and provider, replaced on each decision, dropped an overridden `reject`
  from the tree. Rounds replace that.
- **Ambiguous names.** `verdict-<taskId>-<provider>.json` could not be split when both parts contain hyphens.
  A directory per task removes the ambiguity.
- **Provider** was undefined, and the pattern was given for the author only.
- **The sensitive path** would have covered records that no companion rule covers.
- **Untrusted text.** Version 1.0 bound only the validator; the rule now covers assistants reading records.
- **Labels.** Version 1.0 capped every row at Half-enforced, hiding the difference between the shape rows
  and the coverage row. The table now follows the wording PRD-0043 used.
- **Errors of fact:** "nothing records a provider in machine-readable form" was too broad; the changes from
  OPP-0052 were undercounted; `--scan-dir` was called standard; a rule on an unmerged branch was cited as
  added; Stage 1's list of statements to correct was incomplete.
