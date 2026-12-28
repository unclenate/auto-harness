---
runner: "[[EVAL_RUNNER]]"
runnerVersion: "[[EVAL_RUNNER_VERSION]]"
ciWorkflow: "[[EVAL_CI_WORKFLOW]]"
gatesOn:
  - "[[EVAL_GATE_EVENT]]"
# thresholdsFile: docs/testing/grader-thresholds.md
---

<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# Eval Strategy — [[PROJECT_NAME]]

> Template for `docs/testing/eval-strategy.md` (required artifact of
> `management/eval-gated-testing`). The eval contract for this project. Fill
> every `[[…]]` token.

**Owner:** [[OWNER]] | **Last Updated:** [[DATE]] | **Runner:** [[EVAL_RUNNER]]

---

## Eval-Gate Declaration

The block at the very top of this file, between the `---` lines, is the
declaration `validate-eval-strategy.sh` reads. Keep it as the first thing in
the file and keep the values quoted.

| Field | What to write |
|-------|---------------|
| `runner` | The eval runner in use — the same name as [[EVAL_RUNNER]] above |
| `runnerVersion` | The exact version CI installs, in quotes. Floating names (`latest`, `main`, `runner:latest`), wildcards (`1.x`, `*`) and ranges (`^1.2`, `>=1.0`) are rejected: an unpinned runner can change the gate without a change to this repository |
| `ciWorkflow` | Repository-relative path to the CI workflow file that runs the evals (for example `.github/workflows/evals.yml`). The file must exist |
| `gatesOn` | One or more of `pull-request`, `merge`, `scheduled` |
| `thresholdsFile` | Optional. Repository-relative path to the thresholds file, if thresholds are kept outside this document. Remove the leading `#` to use it; the file must exist |

The validator executes nothing. It checks that this declaration is present,
complete, and pinned, and that the named files exist. It does not check that
the workflow runs the runner, that the evals pass, or that the graders below
are meaningful — those stay with this document's reviewers.

## What We Evaluate

The units under evaluation (skills, prompts, agents, end-to-end flows) and
why evals — not coverage — are the primary gate for them. [[EVAL_SCOPE]]

## Runner & CI Gate

The eval runner ([[EVAL_RUNNER]] — e.g. Microsoft Waza, GAIA, UK-AISI
Inspect, bespoke), how it is invoked, and where it gates (PR / merge /
scheduled). [[RUNNER_AND_CI]]

## Graders

Each grader, what it asserts, and why it is meaningful (not trivially
passable). [[GRADERS]]

| Grader | Asserts | Pass condition |
|--------|---------|----------------|
| [[GRADER_NAME]] | [[GRADER_ASSERTION]] | [[GRADER_PASS]] |

## Thresholds

The pass thresholds that gate merge (e.g. `task_completion ≥ 0.8`). Changes
here are quality commitments — they require a change-log entry, ADR, or PRD.
[[THRESHOLDS]]

## Task Taxonomy

Coverage across task classes. Every evaluated unit should have at least a
`basic-usage` and a `should-not-trigger` case.

| Class | Purpose | Present? |
|-------|---------|----------|
| `basic-usage` | Expected behavior on common input | [[BASIC_COVERAGE]] |
| `edge-case` | Boundary / partial / ambiguous input | [[EDGE_COVERAGE]] |
| `should-not-trigger` | Anti-trigger: must decline or stay silent | [[ANTI_COVERAGE]] |
| [[DOMAIN_OVERRIDE_CLASS]] | Domain safety gate that must fire | [[OVERRIDE_COVERAGE]] |

## Fixtures: Synthetic Only

How fixtures are kept synthetic — no real user data, PHI, credentials, or
production records under version control. State the redaction/synthesis
process. [[FIXTURE_POLICY]]

## Flake Policy

How non-determinism is handled so a green gate is reliable (pass-rate over N
runs, temperature pinning, retries). [[FLAKE_POLICY]]
