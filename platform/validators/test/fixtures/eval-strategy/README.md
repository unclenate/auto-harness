<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Eval strategy fixtures

These fixtures exercise `validate-eval-strategy.sh --scan-file <path>`.
In `--scan-file` mode `ciWorkflow` and `thresholdsFile` are checked for
shape only; the exists-on-disk checks are tested against temporary
projects built in `test_validators_integration.rb`.

| Fixture | Expected exit | Why |
|---------|---------------|-----|
| `valid.md` | 0 | All four required fields, pinned version |
| `valid-with-thresholds.md` | 0 | Adds a well-shaped `thresholdsFile:` |
| `valid-unquoted-version.md` | 1 | `runnerVersion: 1.4` unquoted is read by YAML as a number before it can be checked (`1.10` would become `1.1`), so the value must be quoted. The file keeps its name from when this passed |
| `no-declaration.md` | 0 (1 with `--block`) | No frontmatter — the pre-declaration template shape |
| `unrelated-frontmatter.md` | 0 (1 with `--block`) | Frontmatter with none of the five fields |
| `empty-frontmatter.md` | 0 (1 with `--block`) | Empty frontmatter |
| `missing-runner.md` | 1 | Omits `runner:` |
| `placeholder-runner.md` | 1 | `runner:` is an unfilled quoted template token |
| `unquoted-placeholder-runner.md` | 1 | The same token unquoted, which YAML reads as a nested list |
| `missing-runner-version.md` | 1 | Omits `runnerVersion:` |
| `empty-runner-version.md` | 1 | `runnerVersion: ""` |
| `latest-runner-version.md` | 1 | `runnerVersion: latest` |
| `latest-caps-runner-version.md` | 1 | `runnerVersion: LATEST` |
| `wildcard-runner-version.md` | 1 | `runnerVersion: "*"` |
| `range-runner-version.md` | 1 | `runnerVersion: "^1.2.0"` |
| `missing-ci-workflow.md` | 1 | Omits `ciWorkflow:` |
| `absolute-ci-workflow.md` | 1 | `ciWorkflow:` is an absolute path |
| `dotdot-ci-workflow.md` | 1 | `ciWorkflow:` contains a `..` segment |
| `missing-gates-on.md` | 1 | Omits `gatesOn:` |
| `empty-gates-on.md` | 1 | `gatesOn: []` |
| `scalar-gates-on.md` | 1 | `gatesOn:` is a string, not a list |
| `unknown-gates-on.md` | 1 | `gatesOn:` has a value outside the three events |
| `absolute-thresholds-file.md` | 1 | `thresholdsFile:` is an absolute path |
| `dotdot-thresholds-file.md` | 1 | `thresholdsFile:` contains a `..` segment |
| `partial-declaration.md` | 1 | One field makes the declaration present; the other three are errors |
| `unclosed-frontmatter.md` | 1 | No closing `---` fence |
| `bad-yaml.md` | 1 | Frontmatter is not valid YAML |

**Discipline:** when a validation rule is added, add a fixture showing the
failure in the same change, and a row here.
