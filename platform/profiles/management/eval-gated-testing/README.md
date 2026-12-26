<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Management Overlay: Eval-Gated Testing

**Depends on:** `kernel/base`.
**Conflicts with:** None.

## What this module adds

This overlay governs projects whose **primary quality gate is binary-graded
evaluation of model or agent outputs** rather than line/branch coverage. It
is the sibling of `management/testing-standard` (which is percentage-coverage
shaped). A project may activate either, or both — coverage for deterministic
code, eval gates for model/agent behavior.

It turns the eval discipline into a reviewable contract:

- **An eval strategy** (`docs/testing/eval-strategy.md`) naming the runner,
  the grader set, the pass thresholds, the task taxonomy, and the flake
  policy.
- **A grader-threshold companion rule** — lowering a threshold or removing an
  anti-trigger case requires a change-log entry, ADR, or PRD.
- **Review gates** that reject trivially-passable graders and non-synthetic
  fixtures.

## When to activate

Activate `management/eval-gated-testing` when:

- Quality is gated on whether a model/agent output *does the right thing*
  (task adherence, format, safety) — graded Pass/Fail — rather than on code
  coverage.
- You run an eval suite in CI as a merge gate (Microsoft Waza, GAIA, UK-AISI
  Inspect, or a bespoke harness).
- Your test corpus is task fixtures with expected outcomes and graders, not
  unit assertions.

Pair it with `architectures/agent-skill-pack` when the thing being evaluated
is an authored skill pack: that module's companion rule asks each skill change
to be paired with a matching eval (or an authoring-conventions / ADR update);
this module governs what those evals must establish.

## What it requires

- **Required:** `docs/testing/eval-strategy.md` — the eval contract. Template
  at `platform/templates/testing/eval-strategy.md`.
- **Optional:** `docs/testing/grader-thresholds.md` — a split-out threshold
  table when the strategy doc grows large.
- **Companion rule:** changes to the eval strategy or grader thresholds
  require a change-log entry, an ADR, or a PRD.

## What the validator checks

`validate-eval-strategy.sh` runs as part of the harness validator chain. When
this module is **not** active in the manifest, it exits 0 with a "skipped"
message. When this module **is** active, it reads
`docs/testing/eval-strategy.md` and checks the declaration — the YAML
frontmatter between `---` fences at the top of the file:

| Field | Rule |
|-------|------|
| `runner` | A non-empty string, not an unfilled `[[TOKEN]]` placeholder. Any runner name is accepted |
| `runnerVersion` | A pinned version, written in quotes (`"1.4.2"`, `"v1.4.2"`, a commit SHA, a `sha256:` digest). Rejected: an unquoted value, since YAML rewrites `1.10` to `1.1` before it can be checked; a value with no digit; a floating name anywhere in the value (`latest`, `stable`, `main`, `nightly`, `snapshot` and similar), so `runner:latest` fails; wildcard segments (`x`, `+`, `*`); ranges and anything with spaces or `^ ~ < > ! \| ,`. A check of form only. |
| `ciWorkflow` | A repository-relative path to the CI workflow file that runs the evals. Absolute paths, URLs, and any `..` segment are rejected. The file must exist under the project root |
| `gatesOn` | A non-empty list drawn from `pull-request`, `merge`, `scheduled` |
| `thresholdsFile` | Optional. A repository-relative path under the same rules; if present, the file must exist |

Each failure names the field. Exit codes: 0 pass, 1 violation, 2 usage error.

**A declaration that is present but wrong fails. A declaration that is absent
only warns.** Projects that activated this module before the declaration
existed have an `eval-strategy.md` without one; for them the validator prints
a warning on stderr and exits 0, so upgrading the harness does not turn their
CI red. "Absent" means no `---` fenced block in the file has any of the five
fields: no frontmatter, empty or unrelated frontmatter, or a file that merely
opens with a Markdown rule. A declaration block that exists but is not at the
top of the file (below a comment, for example) is reported as misplaced and
fails. Pass `--block` to make an absent declaration fail:

```bash
bash platform/validators/validate-eval-strategy.sh --block harness.manifest.yaml .
```

Run the validator in your own CI. Until a project passes `--block`, the
declaration is optional in practice.

### What is checked, and at what level

| Claim | Level |
|-------|-------|
| The eval strategy exists | Enforced when the module is active (required artifact) |
| A declaration, when present, is complete, well-shaped, and names a pinned runner version | Half-enforced: the validator checks it, when the consumer's CI runs the validator |
| A declaration is present | Advisory by default; half-enforced with `--block` |
| The declared workflow and thresholds files exist | Half-enforced (existence only; the files are never opened) |
| The declared workflow invokes the declared runner at the declared version | Asserted-only |
| The eval gate runs on the declared events, and blocks merge when it fails | Asserted-only |
| The evals pass | Asserted-only |
| The graders are meaningful and the fixtures synthetic | Asserted-only (review gates) |

The validator **executes nothing**. It never runs the eval runner, never reads
the contents of the workflow or thresholds file, and makes no network calls.
It confirms that an eval gate is *declared* and pinned — not that it runs,
passes, or is meaningful. A project can declare a workflow that never calls
the runner and still pass; `runnerVersion` is checked for its form, not
against what CI installs.

## The task taxonomy this module expects

The strategy should classify eval tasks so reviewers can see what is and is
not covered:

| Class | Purpose |
|-------|---------|
| `basic-usage` | The skill/agent does the expected thing on the common input |
| `edge-case` | Boundary inputs, partial data, ambiguous requests |
| `should-not-trigger` | Anti-trigger: the skill/agent must *decline* or stay silent |
| domain-override | Domain-specific safety gates that must fire (e.g. a triage redirect that pre-empts normal output) |

The `should-not-trigger` and override classes are the ones that distinguish
an eval gate from a demo: they assert the system knows when *not* to act.

## What it does not do

- It does not replace `management/testing-standard`. Where deterministic code
  exists, coverage discipline still applies; this module governs the *eval*
  surface alongside it.
- It does not run the evals. The strategy names the runner and the project's
  own CI runs it. No harness validator executes a project's eval runner;
  `validate-eval-strategy.sh` only reads the declaration.
- It does not read CI workflow content. Whether the declared workflow calls
  the declared runner is for reviewers; parsing each CI vendor's format is
  out of scope.
- It does not mandate a specific eval framework. The strategy declares which
  runner is in use; the module is tool-neutral.

---

## See Also

- Module definition: [`module.yaml`](module.yaml)
- Validator: [`validate-eval-strategy.sh`](../../../validators/validate-eval-strategy.sh)
- Active modules table: [`HARNESS.md`](../../../../HARNESS.md)
- Related module: [`management/testing-standard`](../testing-standard/README.md)
- Spec: [`docs/requirements/PRD-0009-eval-gated-testing-module.md`](../../../../docs/requirements/PRD-0009-eval-gated-testing-module.md)
