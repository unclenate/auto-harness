<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Dependency Log

This log tracks external dependencies that affect delivery.

---

## Active Dependencies

| Dependency | Type | Owner | Status | Impact if Delayed | Notes |
| ---------- | ---- | ----- | ------ | ----------------- | ----- |
| Ruby (>= 3.0) | Infra | @unclenate | Resolved | Ruby-backed validators cannot run | Required by 6 of 8 validators (Ruby-backed: `validate-manifest`, `-module-graph`, `-required-artifacts`, `-agent-pack`, `-companions`, `-doc-references`) and the full test suite. Shell-only validators (`validate-placeholders`, `validate-catalog-counts`) do not invoke Ruby. CI pins 3.3 (matches `CONTRIBUTING.md`, `platform/validators/README.md`, `.github/workflows/harness.yml`) |
| ripgrep (rg) | Infra | @unclenate | Resolved | Placeholder validator skips file scanning | Required by validate-placeholders.sh |
| Bash (>= 4.0) | Infra | @unclenate | Resolved | Validators cannot run | Required by all validator shell scripts |

---

## Resolved Dependencies

| Dependency | Type | Resolved Date | Resolution Notes |
| ---------- | ---- | ------------- | ---------------- |
| ripgrep | Infra | 2026-04-07 | Installed locally; documented as requirement in validator README |

---

## CI / GitHub Actions Version Bumps

Tracks Dependabot-raised version bumps to actions used in `.github/workflows/`. Each row satisfies the `kernel/base` companion rule per ADR-0010 (the lightweight satisfier for routine dep maintenance).

| Date | Action | From → To | Source | Reviewer | Notes |
| ---- | ------ | --------- | ------ | -------- | ----- |
| 2026-05-18 | `actions/checkout` | v4 → v6 | Dependabot PR #17 | @unclenate | Major-version jump skipping v5. Reviewed: (1) v5 changelog — default Node 20→22 (matches our runner's Node version, no concern); (2) v6 changelog — no breaking changes flagged for our usage pattern (we use only `fetch-depth`, no sparse-checkout, no custom tokens, no LFS); (3) all 6 CI jobs (Validators × 2, Self-Tests × 2, Bootstrap Tests × 2) pass on both `ubuntu-latest` and `macos-latest` against the bumped action — verified on PR #17. |
| 2026-07-09 | `actions/checkout` | v6 → v7 | Dependabot PR #136 | @unclenate | Reviewed: (1) v7 changelog — the only behavioral change is hardened fork-PR checkout under `pull_request_target` / `workflow_run`; our `harness.yml` triggers on plain `pull_request` + `push` only (grep-confirmed: no `pull_request_target`/`workflow_run` anywhere), so this does not affect us. Remaining v7 changes are internal (ESM module upgrade, dependency bumps); (2) usage surface unchanged — only `fetch-depth: 0` on the Validators job, bare checkout elsewhere; no sparse-checkout, custom tokens, submodules, or LFS; (3) all 9 CI jobs (Validators × 2, Self-Tests × 2, Bootstrap Tests × 2, Shellcheck, Markdownlint, Sample Project Validation) pass against the bumped action — verified on PR #136. |
| 2026-10-15 | `ruby/setup-ruby` | 1.321.0 → 1.328.0 (cumulative) | Dependabot PRs #219, #223, #226 | @unclenate | **Ledger reconciliation + current bump.** SHA-pinned throughout, each bump keeping the `# v1` pin comment: `a0102e0…` (#219, 1.321→1.324) → `14594264…` (#223, 1.324→1.327) → `e81a8fa391b11a595c1b7ed84177cc0fe02faf83` (#226, 1.327→1.328). Only `.github/workflows/harness.yml` touched; the `ruby-version: 3.3` pin is unchanged (this action only selects the Ruby toolchain, governed by the Ruby row above). **Note:** #219 and #223 were merged via `--admin` without a dependency-log entry (bypassing the `kernel/base` `.github/workflows/` companion rule); this row backfills them and satisfies the rule for the current #226. Verified: immutable 40-char SHA, pin comment preserved, no diff beyond the action version. |
| 2026-11-16 | `ruby/setup-ruby` | 1.328.0 → 1.338.0 | Dependabot PR #231 | @unclenate | Routine toolchain-selector bump. SHA-pinned with the `# v1` pin comment preserved: `e81a8fa391b11a595c1b7ed84177cc0fe02faf83` (#226, 1.328) → `b3aaceaef7e0ee231b499e7b5f49c03fc1d32199` (1.338). Only `.github/workflows/harness.yml` touched (all 4 job occurrences); the `ruby-version: 3.3` pin is unchanged (this action only selects the Ruby toolchain, governed by the Ruby row above). Dependabot's original commit lacked this companion satisfier (the `.github/workflows/` → `kernel/base` rule, ADR-0010), which is why its CI was red; this entry adds it. Verified: immutable 40-char SHA, pin comment preserved, no diff beyond the action version; all CI jobs pass against the bump. |
| 2026-12-02 | `ruby/setup-ruby` | 1.338.0 → 1.345.0 | Dependabot PR #250 | @unclenate | Routine toolchain-selector bump. SHA-pinned with the `# v1` pin comment preserved: `b3aaceaef7e0ee231b499e7b5f49c03fc1d32199` (1.338) → `145243922b4465b78e04dd66294782c7de45901f` (1.345), checked against the upstream `v1.345.0` tag. Only `.github/workflows/harness.yml` touched (all 4 job occurrences); the `ruby-version: 3.3` pin is unchanged. Dependabot's commit lacked this companion satisfier (the `.github/workflows/` → `kernel/base` rule, ADR-0010); this row supplies it. |
| 2026-12-07 | `ruby/setup-ruby` | 1.345.0 → 1.348.0 | Dependabot PR #255 | @unclenate | Routine toolchain-selector bump. SHA-pinned with the `# v1` pin comment preserved: `145243922b4465b78e04dd66294782c7de45901f` (1.345) → `7eaac3fe3108dfb746bef3a3c1a21344d57923c7` (1.348), checked against the upstream `v1.348.0` tag. Only `.github/workflows/harness.yml` touched (all 4 job occurrences); the `ruby-version: 3.3` pin is unchanged. Dependabot's commit lacked this companion satisfier (the `.github/workflows/` → `kernel/base` rule, ADR-0010); this row supplies it. |
| 2026-12-15 | `ruby/setup-ruby` | 1.348.0 → 1.349.0 | Dependabot PR #260 | @unclenate | Routine toolchain-selector bump. SHA-pinned with the `# v1` pin comment preserved: `7eaac3fe3108dfb746bef3a3c1a21344d57923c7` (1.348) → `d04e0ade5751d863a3a446549819cebffb0a6973` (1.349), checked against the upstream `v1.349.0` tag. Only `.github/workflows/harness.yml` touched (all 4 job occurrences); the `ruby-version: 3.3` pin is unchanged. Dependabot's commit lacked this companion satisfier (the `.github/workflows/` → `kernel/base` rule, ADR-0010); this row supplies it. |
| 2026-12-30 | `ruby/setup-ruby` | 1.349.0 → 1.351.0 | Dependabot PR #289 | @unclenate | Routine toolchain-selector bump covering two upstream releases. SHA-pinned with the `# v1` pin comment preserved: `d04e0ade5751d863a3a446549819cebffb0a6973` (1.349) → `c04864c8440636611d91260c6d4f607989d5d39e` (1.351), checked against the upstream `v1.351.0` tag through the GitHub API on 2026-12-30. Upstream release notes, read the same day: 1.350.0 adds Ruby 4.1.0 to the versions the action can install; 1.351.0 updates the CRuby builds for Windows. Neither changes what this repository runs: only `.github/workflows/harness.yml` is touched (all 4 job occurrences), the `ruby-version: "3.3"` pin is unchanged, and no job runs on Windows. Dependabot's commit lacked this companion satisfier (the `.github/workflows/` → `kernel/base` rule, ADR-0010); this row supplies it. |

---

## Reference

| Resource | Path |
| -------- | ---- |
| Milestones | `docs/project/milestones.md` |
| Change log | `docs/project/change-log.md` |
