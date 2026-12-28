<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Documentation Watch Log

Tracks the cadence of audit-roadmap waves shipped against the 2026-05-27
documentation audit (`documentation-audit-2026-05-27/`). Each entry records
which wave closed, what it shipped, and what remains.

The weekly doc-watch (Monday 7am PT, when scheduled) reads this file to know
where the project is in the roadmap and which drift checks should now be in
force.

## 2026-12-11 — doc-watch — ALL CLEAR (no doc-relevant changes)

**Window:** 2026-12-10 → 2026-12-11. **0 commits** on `main`; HEAD `5eed8fe`
level with `origin/main` (post-fetch). Working tree unchanged: this log
uncommitted plus the same 3 untracked `docs/superpowers/plans/` files. Checks
skipped per no-change rule. Carry-overs (D2 `acp` routing gap, a11y H1 SVG
`<title>`, `candidates.md:806` cosmetic) not re-tested; still open as of 2026-12-09.

## 2026-12-10 — doc-watch — ALL CLEAR (no doc-relevant changes)

**Window:** 2026-12-09 → 2026-12-10. **0 commits** on `main`; HEAD `5eed8fe`
level with `origin/main` (post-fetch). Working tree unchanged: this log
uncommitted plus the same 3 untracked `docs/superpowers/plans/` files. Checks
skipped per no-change rule. Carry-overs (D2 `acp` routing gap, a11y H1 SVG
`<title>`, `candidates.md:806` cosmetic) not re-tested; still open as of 2026-12-09.

## 2026-12-09 — doc-watch — MINOR DRIFT (2-day window; all gates green, OPP-0074 landed fully indexed, same carried item open)

**Window:** 2026-12-07 → 2026-12-09. **1 commit** on `main`, doc-relevant
(7 paths): `5eed8fe` OPP-0074 AWS project awareness (`domains/aws` overlay,
design-only) (#254). Checked-out branch **`main`**, level with `origin/main`.
Working tree: this log uncommitted (unlanded entries back to 2026-11-17) plus
the same 3 untracked `docs/superpowers/plans/` files.

**What landed:** OPP-0074 (proposed) plus index rows, change-log entry, a
`shared-observations.md` note, and a 10-line forward reference in PRD-0042
naming OPP-0074 as the posture source. No new `module.yaml`, validator,
composition, ADR, or PRD.

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
templates 98 · ADRs 21 · PRDs 42 · OPPs **73** (+1).

**Drift checks:**

- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-catalog-counts.sh` → ✓ 29/29.
- `validate-list-completeness.sh` → ✓ 651/651 (was 648).
- `validate-status-parity.sh` → ✓ 73 OPP records, 141 checks, 0 drift.
- Index completeness (by hand): 73 OPP files on disk = 73 distinct OPP ids in
  `docs/README.md` and in `SUMMARY.md`. OPP-0074 rows at `docs/README.md:202`,
  `SUMMARY.md:705`, `docs/opportunities/candidates.md:808`; change-log at
  `docs/project/change-log.md:14`; back-ref `PRD-0042-aws-mcp-governance-binding.md:200`.
- Stated counts: no watched file states an OPP total. `platform/reference/how-to-read.md:10`
  and Mermaid label `docs/architecture/diagrams.md:364` (`(27 validators)`) still match.
- `markdownlint-cli2 "**/*.md"` → 28 errors, all in gitignored
  `project-status-2026-08-04/`; 0 in tracked content.

**Carry-overs re-verified:**

- **Still open — D2.** `platform/workflow/discovery-to-composition.md` has zero
  `acp` matches. Now more pressing: OPP-0074 adds a `domains/aws` overlay
  alongside the queued `agents/aws-mcp`, so this routing table is about to be
  short by up to three bindings.
- **Still open — a11y H1.** The three SVGs still lack `<title>`.
- **Still open — cosmetic.** `docs/opportunities/candidates.md:806` still says
  OPP-0072 "promotes to a PRD" without naming PRD-0042.
- **Audit spot-check** (`QUALITY-AUDIT-2026-05-25-documentation-refresh.md`): H3,
  H4, H6 unchanged (H6: `platform/examples/README.md` still sections only one
  sample project). Nothing newly resolved.

**Verdict: MINOR DRIFT.** No new drift; carried D2 is the only live item. No
re-audit warranted.

## 2026-12-07 — doc-watch — ALL CLEAR (no doc-relevant changes)

No commits since the 2026-12-06 entry: branch `main` still at `e114e6a`, level
with remote `main` (`git ls-remote`). Checks not re-run. Carry-overs D2
(`platform/workflow/discovery-to-composition.md` has no `agents/acp` routing
row) and a11y H1 remain open as recorded below. Working tree unchanged (this
log uncommitted + 3 untracked `docs/superpowers/plans/` files).

## 2026-12-06 — doc-watch — MINOR DRIFT (2-day window; all gates green, PRD-0042 landed fully indexed, same carried item open)

**Window:** 2026-12-04 → 2026-12-06. **1 commit** on `main`, doc-relevant
(6 paths): `e114e6a` PRD-0042 AWS MCP Server governance binding (#253).
Checked-out branch **`main`**, level with `origin/main`. Working tree: this log
modified but uncommitted (~400 lines of unlanded entries going back to
2026-11-17) plus the same 3 untracked `docs/superpowers/plans/` files.

**What landed (doc-relevant):** PRD-0042 (proposed) promotes the accepted
OPP-0072 and stages the `agents/aws-mcp` build in four stages. Design-only: no
new `module.yaml`, validator, composition, ADR, or OPP.

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
templates 98 (104 on disk minus 6 READMEs) · ADRs 21 · PRDs **42** (+1) ·
OPPs 72.

**Drift checks:**

- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-catalog-counts.sh` → ✓ 29/29.
- `validate-list-completeness.sh` → ✓ 648/648 (was 646).
- `validate-status-parity.sh` → ✓ 72 OPP records, 139 checks, 0 drift.
- Index completeness (checked by hand): 42 PRD files on disk, 42 distinct PRD
  ids in `docs/README.md` and in `SUMMARY.md`. PRD-0042 rows at
  `docs/README.md:117` and `SUMMARY.md:625`; change-log entry at
  `docs/project/change-log.md:14`; back-reference from the promoting record at
  `OPP-0072-aws-governance-binding.md:271`.
- Stated counts — no watched file states a PRD total, so the +1 creates no
  count drift. `platform/reference/how-to-read.md:10` (54 modules, 98
  templates, 27 validators, 8 skills) and the unwatched Mermaid label
  `docs/architecture/diagrams.md:364` (`(27 validators)`) both still match.
- `markdownlint-cli2 "**/*.md"` → 28 errors in 2 files, all under the
  gitignored `project-status-2026-08-04/`; 0 errors in tracked content.

**New, cosmetic (not counted as drift):**
`docs/opportunities/candidates.md:806` still reads "promotes to a PRD" for
OPP-0072 without naming PRD-0042, now that the PRD exists. Status itself is
correct and parity-checked.

**Carry-over findings re-verified:**

- **Still open — D2.** `platform/workflow/discovery-to-composition.md` still
  has no `agents/acp` routing row (zero `acp` matches). Open since 2026-08-30.
  Worth closing before `agents/aws-mcp` ships, or the same table will be
  missing two agent bindings.
- **Still open — a11y H1.** `docs/_assets/cover-front.svg`, `cover-back.svg`,
  and `proposed-visuals/hero-before-after.svg` still lack `<title>`/`<desc>`.
- **Audit spot-check (`QUALITY-AUDIT-2026-05-25-documentation-refresh.md`)** —
  H3 still open (bare `$PLATFORM` uses remain); H4 still open (the `harness-*`
  SKILL.md files use "Agent Skills" without defining it; only `glossary.md`
  does); H6 still open (`platform/examples/README.md` sections 1 of 5 sample
  projects). Nothing newly resolved.

**Verdict: MINOR DRIFT.** Nothing new drifted. The only live drift is the
carried D2 row. No re-audit warranted.

## 2026-12-04 — doc-watch — MINOR DRIFT (1-day window; all gates green, OPP-0072 acceptance + OPP-0073 landed clean on `main`, same carried item open)

**Window:** 2026-12-03 → 2026-12-04. **3 commits** on `main`, 2 doc-relevant
(6 paths each) plus a dependency bump: `b2c74ee` OPP-0073 post-quantum
crypto-agility (#251 — the merge of the branch commit inspected yesterday),
`05034d3` OPP-0072 accepted (#252), `7d4e0f6` `ruby/setup-ruby` bump (#250,
touches `docs/project/dependency-log.md` only). Checked-out branch **`main`**,
0 ahead / 0 behind `origin/main`. Working tree: this log modified but
uncommitted (~345 lines of unlanded entries going back to 2026-11-17) plus the
same 3 untracked `docs/superpowers/plans/` files.

**What landed (doc-relevant):** OPP-0073 is now on `main` (proposed). OPP-0072
moved proposed → **accepted** ("promotes to a PRD"); no PRD-0042 on `main` yet
(a local/remote `prd-0042-aws-mcp-binding` branch exists). No new `module.yaml`,
validator, composition, ADR, or PRD.

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
templates 98 (104 on disk minus 6 READMEs) · ADRs 21 · PRDs 41 · OPPs 72.
All unchanged from 2026-12-03.

**Drift checks:**

- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-catalog-counts.sh` → ✓ 29/29.
- `validate-list-completeness.sh` → ✓ 646/646.
- `validate-status-parity.sh` → ✓ 72 OPP records, 139 checks, 0 drift.
- Index completeness (checked by hand): `docs/README.md` carries 72 OPP rows
  for 72 files on disk; OPP-0072/0073 rows at `docs/README.md:199-200`,
  `SUMMARY.md:702-703`, `docs/opportunities/candidates.md:806-807`.
- OPP-0072 status change propagated: record `**Status:** accepted`
  (`OPP-0072-aws-governance-binding.md:9`), `candidates.md:806`
  ("accepted 2026-12-03"), `docs/project/change-log.md:14`.
- Stated counts — `platform/reference/how-to-read.md:10` (54 modules, 98
  templates, 27 validators, 8 skills) and the unwatched Mermaid label
  `docs/architecture/diagrams.md:364` (`(27 validators)`) both match.
- `markdownlint-cli2 "**/*.md"` → 28 errors in 2 files, all under the
  gitignored `project-status-2026-08-04/`; 0 errors in tracked content.

**Carry-over findings re-verified:**

- **Still open — D2.** `platform/workflow/discovery-to-composition.md` still
  has no `agents/acp` routing row (zero `acp` matches). Open since 2026-08-30.
- **Still open — a11y H1.** `docs/_assets/cover-front.svg`, `cover-back.svg`,
  and `proposed-visuals/hero-before-after.svg` still lack `<title>`/`<desc>`.
- **Audit spot-check (`QUALITY-AUDIT-2026-05-25-documentation-refresh.md`)** —
  H3 still open (55 bare `$PLATFORM` uses); H4 still open (the three
  `harness-*` SKILL.md files never define "Agent Skill"; only
  `glossary.md:104` does); H6 still open (`platform/examples/README.md`
  sections 1 of 5 sample projects). Nothing newly resolved.

**Verdict: MINOR DRIFT.** Nothing new drifted. The only live drift is the
carried D2 row. No re-audit warranted.

## 2026-12-03 — doc-watch — MINOR DRIFT (1-day window; all gates green, new OPP-0073 fully indexed, same carried item open)

**Window:** 2026-12-02 → 2026-12-03. **2 commits**, both doc-relevant (6 paths
each): `ac348e2` OPP-0072 second account test (#248, now on `main`) and
`93fcaba` OPP-0073 post-quantum crypto-agility (design-only). Inspected the
checked-out branch **`opp-0073-post-quantum-crypto-agility`** — 1 commit ahead
of `origin/main`, 0 behind, so OPP-0073 is not on `main` yet. Working tree: this
log modified but uncommitted (now ~330 lines of unlanded entries going back to
2026-11-17) plus the same 3 untracked `docs/superpowers/plans/` files. The 7
files staged at the last run have since been committed.

**What landed (doc-relevant):** OPP-0073 (proposed) — a `management/crypto-agility`
overlay with a cryptographic inventory as its forcing artifact. No new
`module.yaml`, validator, composition, ADR, or PRD.

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
templates 98 (104 on disk minus 6 READMEs) · ADRs 21 · PRDs 41 ·
OPPs 72 (was 71).

**Drift checks:**

- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-catalog-counts.sh` → ✓ 29/29.
- `validate-list-completeness.sh` → ✓ 646/646 (was 643).
- `validate-status-parity.sh` → ✓ 72 OPP records, 139 checks, 0 drift.
- Index completeness (checked by hand, not inferred from the validators):
  OPP-0073 has its row in `docs/README.md:200`, `SUMMARY.md:703`, and
  `docs/opportunities/candidates.md:807`; `docs/README.md` carries 72 OPP rows
  for 72 files on disk; `docs/project/change-log.md:14` records the filing.
- Stated counts — `platform/reference/how-to-read.md:10` (54 modules, 98
  templates, 27 validators, 8 skills) and the unwatched Mermaid label
  `docs/architecture/diagrams.md:364` (`(27 validators)`) both match.
- `markdownlint-cli2 "**/*.md"` → 28 errors in 2 files, all under the
  gitignored `project-status-2026-08-04/`; 0 errors in tracked content,
  including every file changed this window.

**Carry-over findings re-verified:**

- **Still open — D2.** `platform/workflow/discovery-to-composition.md` still
  has no `agents/acp` routing row (zero `acp` matches in the file). Open since
  2026-08-30; invisible to check 9, which enumerates profile modules only.
- **Still open — a11y H1.** `docs/_assets/cover-front.svg`, `cover-back.svg`,
  and `proposed-visuals/hero-before-after.svg` still lack `<title>`/`<desc>`.
- **Audit spot-check (`QUALITY-AUDIT-2026-05-25-documentation-refresh.md`)** —
  H3 still open (55 bare `$PLATFORM` uses vs `$PLATFORM_ROOT` in 3 files);
  H4 still open ("Agent Skill" undefined in `harness-agentic-interfaces`,
  `harness-mcp`, `harness-tools` SKILL.md); H6 still open
  (`platform/examples/README.md` sections only `node-web-saas-postgres`).
  Nothing newly resolved.

**Verdict: MINOR DRIFT.** Nothing new drifted — OPP-0073 landed clean on every
index surface. The only live drift is the carried D2 row. No re-audit
warranted for a one-OPP day.

## 2026-12-02 — doc-watch — MINOR DRIFT (93-day catch-up window; all gates green, 1 carried item still open)

**Window:** 2026-08-31 → 2026-12-02 (93 days — the cadence lapsed again after
the 2026-08-31 entry). **46 commits** in window, 60 doc-relevant paths touched.
Inspected the checked-out branch **`dep-250`** (dependabot ruby/setup-ruby
1.345.0; 1 commit ahead of and 1 behind `main` — `main`'s #248, OPP-0072 second
account test, is not in this tree). Working tree **not clean**: 7 staged files
(`SUMMARY.md`, `docs/README.md`, `docs/knowledge/shared-observations.md`,
OPP-0072, `candidates.md`, `docs/project/change-log.md`, `dependency-log.md`)
plus 3 untracked `docs/superpowers/plans/` files. Checks ran against the
working tree as found.

**What landed (doc-relevant):**

- New profile module `management/memory-consolidation` + composition
  `memory-consolidation.yaml` (PRD-0041, #200). Profile modules 52 → 54.
- New validator `validate-agent-bus.sh` (OPP-0061, #204). Validators 26 → 27.
- `validate-list-completeness.sh` grew checks 8–12 — module-catalog mirror
  parity (OPP-0067/0068/0069/0071); mechanization promoted to
  `docs/operating-principles.md` § 3 (OPP-0070).
- ADR-0020 (agent `maxTier` ceiling semantics) and ADR-0021 (merge gate is CI).
- 3 new PRDs (0039–0041), 13 new OPPs (0060–0072).
- Security/honesty audit wave (#206–#216, #230, #244) and a documentation
  hardening pass (#232, 2026-11-10).

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
workflows 24 · templates 98 (104 on disk minus 6 READMEs) · ADRs 21 ·
PRDs 41 · OPPs 71.

**Drift checks:**

- `validate-catalog-counts.sh` → ✓ 29/29 assertions match.
- `validate-list-completeness.sh` → ✓ 643/643.
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-status-parity.sh` → ✓ 71 OPP records, 137 checks, 0 drift.
- Stated counts — `platform/reference/how-to-read.md:10` and `:103`,
  `docs/README.md:198`, `HARNESS.md:19` ("eighteen Mermaid diagrams") all match
  live counts. Unwatched Mermaid node label `docs/architecture/diagrams.md:364`
  reads `(27 validators)` — correct.
- `markdownlint-cli2 "**/*.md"` (v0.24.2) → 28 errors in 2 files, **all in
  `project-status-2026-08-04/`, which is now gitignored**; 0 errors in tracked
  content. CI gate unaffected.

**Carry-over findings re-verified:**

- **Resolved — D1.** OPP-0058 is committed and indexed in `docs/README.md`,
  `candidates.md`, and `SUMMARY.md`; list-completeness passes.
- **Still open — D2.** `platform/workflow/discovery-to-composition.md:219-220`
  — the module-selection table still has no routing row for `agents/acp` (the
  file contains no `acp` reference at all). Open since 2026-08-30. Structural
  note: check 9 of `validate-list-completeness.sh` enumerates
  `platform/profiles/**/module.yaml` only, so agent modules missing from the
  discovery matrix are invisible to the gate — this will not self-surface.
- **Partly resolved — a11y H1 / Wave 0 item 3.7.**
  `docs/_assets/proposed-visuals/trust-tier-ladder.svg` now has
  `<title>`/`<desc>`; `cover-front.svg`, `cover-back.svg`, and
  `proposed-visuals/hero-before-after.svg` still lack both.
- **Still unverifiable** — L3-04 GitHub repo hardening (needs maintainer
  `gh api`).

**Audit spot-check (`QUALITY-AUDIT-2026-05-25-documentation-refresh.md`):**

- H2 (`trust-model.md` a 26-line spec) — **resolved**;
  `platform/core/kernel/base/trust-model.md` is now 224 lines.
- H3 (`$PLATFORM` / `$PLATFORM_ROOT` inconsistency) — **still open**; 55 bare
  `$PLATFORM` uses remain (e.g. `platform/workflow/agentic-interface-integration.md:79`)
  alongside `$PLATFORM_ROOT` in 3 files (`bootstrap-quickstart.md:78`,
  `ci-integration.md:48`).
- H4 ("Agent Skill" undefined in SKILL.md files) — **still open** for
  `harness-agentic-interfaces`, `harness-mcp`, `harness-tools`.
- H6 (examples index covers 1 of 5 samples) — **appears still open**;
  `platform/examples/README.md` has a dedicated section only for
  `node-web-saas-postgres`.

**Verdict: MINOR DRIFT.** Every count, index, link, and status surface is
green; the only live drift is the carried D2 row. Re-audit criteria are
technically met (3 new PRDs, 93-day window), but #232 already ran an
audit-grade hardening pass on 2026-11-10 — a scoped read of post-11-10 content
(OPP-0072 AWS binding, ADR-0021) is the proportionate follow-up.

## 2026-12-01 — doc-watch — ALL CLEAR (no doc-relevant changes)

No commits since the 2026-11-30 entries: branch `opp-0072-second-account-test`
still at `ec9ba9e`, remote `main` still at `c12cae5` (`git ls-remote`). Checks
not re-run. Carry-overs D2 and a11y H1 remain open as recorded below. Working
tree unchanged (this log uncommitted + 3 untracked plan files).

## 2026-11-30 — doc-watch (second run, 2026-12-01 00:14 UTC) — ALL CLEAR (no doc-relevant changes)

No commits since the earlier 2026-11-30 entry: branch
`opp-0072-second-account-test` still at `ec9ba9e`, remote `main` still at
`c12cae5` (`git ls-remote`); the branch is now also present on the remote.
Checks not re-run. Carry-overs D2 and a11y H1 remain open as recorded below.
Working tree unchanged (this log uncommitted + 3 untracked plan files).

## 2026-11-30 — doc-watch — MINOR DRIFT (11-day window; committed tree green, same 2 carry-overs open)

**Window:** 2026-11-19 → 2026-11-30 (reviewed as commit range
`9cc3b28..HEAD`, which also covers the remote commits the 2026-11-19 run could
not see). Branch `opp-0072-second-account-test` at `ec9ba9e` — 1 commit ahead
of `origin/main` (`c12cae5`), local-only (no matching remote branch).
**5 commits** (#244–#247 on `main` + the unmerged OPP-0072 revision), all dated
2026-11-18/19; nothing has landed since. Working tree: this log modified but
uncommitted (entries 2026-11-17 onward have never been committed) plus the same
3 untracked plan files under `docs/superpowers/plans/`.

**What landed (doc-relevant):** ADR-0021 accepted (#245 — the merge gate on
`main` is CI, not code-owner review); OPP-0062 and OPP-0066 moved to `deferred`
after hold reviews (#247); OPP-0072 revised twice (#246 write-path / starter
read set; `ec9ba9e` second-account test, action-level ceiling — unmerged);
`validate-knowledge-redaction.sh` gained a cloud-identifier BLOCK class with
matching edits to `platform/validators/README.md` and
`platform/skills/harness-governance/SKILL.md` (#244). No new `module.yaml`,
validator, PRD, or OPP.

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
workflows 24 · templates 98 (104 on disk − 6 READMEs) · ADRs 21 (was 20;
+ADR-0021) · PRDs 41 · OPPs 71.

**Drift checks:**

- `validate-catalog-counts.sh` → ✓ 29/29.
- `validate-list-completeness.sh` → ✓ 643/643 (was 641).
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-status-parity.sh` → ✓ 71 OPPs × 137 checks, 0 drift (the two
  `deferred` flips reconciled across index surfaces).
- `markdownlint-cli2 "**/*.md"` → 28 errors across 475 files, all in the
  gitignored `project-status-2026-08-04/`; 0 in any committable file.
- Index completeness: ADR-0021 present at `docs/README.md:65` and
  `SUMMARY.md:578`; 21 ADR rows / 21 files; 71 OPPs in both surfaces.
- Stated counts: `platform/reference/how-to-read.md:10` and the Mermaid node
  label `docs/architecture/diagrams.md:364` ("27 validators") match. No
  hard-coded ADR count found in the watched files.

**Carry-over re-verification:**

- **D2 (`agents/acp` missing from discovery routing) — STILL OPEN.**
  `platform/workflow/discovery-to-composition.md:219-220` still routes only to
  `agents/claude-code` and `agents/generic-llm`.
- **a11y H1 / Wave 0 item 3.7 — STILL OPEN.** `docs/_assets/cover-front.svg`,
  `cover-back.svg`, and `proposed-visuals/hero-before-after.svg` still lack
  `<title>` and `<desc>`.
- **L3-04 GitHub repo hardening** — partly superseded: ADR-0021 records the
  branch-protection posture as read from the GitHub API on 2026-11-18; the
  watch itself still cannot verify it.
- Newest audit on disk is still
  `QUALITY-AUDIT-2026-05-25-documentation-refresh.md`.

**Verdict: MINOR DRIFT.** Nothing new introduced this window; both open items
are carried. Full multi-agent re-audit **not** triggered (0 new modules, 0 new
PRDs, drift in 2 places, lint green on the committed tree).

## 2026-11-19 — doc-watch — ALL CLEAR locally (1-day window; no local commits — checkout is behind the remote)

**Window:** 2026-11-18 → 2026-11-19. Branch `main` at `9cc3b28`, level with
the local `origin/main` ref; **0 local commits**, so no doc-relevant changes
and no checks re-run. **Caveat:** `git ls-remote origin` reports remote `main`
at `3f53adc`, so the checkout is stale and unfetched — the remote commits were
NOT reviewed (the watch is read-only and did not fetch; GitHub API access is
not enabled for this run). Pull before the next run so they get covered. Working tree unchanged: this
log modified but uncommitted (the 2026-11-17 and 2026-11-18 entries are still
uncommitted) plus the same 3 untracked plan files under `docs/superpowers/plans/`. Carry-overs from
2026-11-18 (D2 `agents/acp` discovery routing; a11y H1 SVG `<title>`/`<desc>`)
not re-verified — no commit could have changed them.

## 2026-11-18 — doc-watch — MINOR DRIFT (1-day window; committed tree green, same carry-overs open)

**Window:** 2026-11-17 → 2026-11-18. Branch `main`, level with `origin/main`
(`9cc3b28`). **4 commits not covered by the previous entry** (#240–#243; the
previous run was on the unmerged `opp-0071-anchor-catalog-checks` branch).
Working tree: this log modified but uncommitted (the 2026-11-17 entry was never
committed), plus the same 3 untracked plan files under `docs/superpowers/plans/`.

**What landed (doc-relevant):** OPP-0071 accepted OPP-direct and merged (#240 —
checks 8/9/11 of `validate-list-completeness.sh` anchored to the enumeration;
touched `docs/operating-principles.md`, `platform/workflow/discovery-to-composition.md`,
`platform/skills/harness-governance/SKILL.md`); OPP-0072 filed and revised
twice (#241–#243 — IAM-anchored `agents/aws-mcp` binding, design-only,
`proposed`). No new `module.yaml`, validator, PRD, or ADR.

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
workflows 24 · templates 98 (104 on disk − 6 READMEs) · ADRs 20 · PRDs 41 ·
OPPs 71 (was 70; +OPP-0072).

**Drift checks:**

- `validate-catalog-counts.sh` → ✓ 29/29.
- `validate-list-completeness.sh` → ✓ 641/641 (was 638).
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-status-parity.sh` → ✓ 71 OPPs × 137 checks, 0 drift.
- `markdownlint-cli2 "**/*.md"` → 28 errors across 474 files, all in the
  gitignored `project-status-2026-08-04/`; 0 in any committable file.
- Index completeness: OPP-0072 present in `docs/README.md:198`,
  `SUMMARY.md:701`, `docs/opportunities/candidates.md:806`.
- Stated counts: `platform/reference/how-to-read.md:10,103` and the Mermaid
  node label `docs/architecture/diagrams.md:364` ("27 validators") match.

**Carry-over re-verification:**

- **D2 (`agents/acp` missing from discovery routing) — STILL OPEN.**
  `platform/workflow/discovery-to-composition.md:220` still routes only to
  `agents/generic-llm`; no `acp` mention in the file. #240 edited this file
  (1 line) and anchored checks 8/9/11, and the validator still passes — so the
  anchored checks confirm the scope gap: agent modules are not covered in the
  discovery routing table. OPP-0072 now proposes a second reference-tool agent
  module (`agents/aws-mcp`) that would land in the same blind spot.
- **a11y H1 / Wave 0 item 3.7 — STILL OPEN (unchanged).** `cover-front.svg`,
  `cover-back.svg`, and `proposed-visuals/hero-before-after.svg` under
  `docs/_assets/` still lack `<title>` and `<desc>`.
- **L3-04 GitHub repo hardening** — still unverifiable from the watch
  environment.
- Newest audit on disk is still
  `QUALITY-AUDIT-2026-05-25-documentation-refresh.md`.

**Note (not drift):** the OPP-0072 index rows are ~2,500 characters each in
`docs/README.md` and `SUMMARY.md` — the full abstract is mirrored into the
table cell and the GitBook nav line. Parity checks pass, but the nav surface is
carrying design prose.

**Verdict: MINOR DRIFT.** Nothing new introduced this window; both open items
are carried. Full multi-agent re-audit **not** triggered (0 new modules, 0 new
PRDs, drift in 2 places, lint green on the committed tree).

## 2026-11-17 — doc-watch — MINOR DRIFT (78-day catch-up window; committed tree green, 1 carry-over open)

**Window:** 2026-08-31 → 2026-11-17 (78 days — cadence lapsed again after the
2026-08-31 entry). Checked out on branch `opp-0071-anchor-catalog-checks`
(1 commit ahead of `main`: OPP-0071, unmerged). **41 commits** in window
(40 on `main`). Working tree: 3 untracked plan files under
`docs/superpowers/plans/` (dreaming ×2, agent-coordination control loop) —
the work they plan has shipped (#200, #198–#202); candidates to commit or drop.

**What landed (doc-relevant):** new profile module
`management/memory-consolidation` + composition + PRD-0041 (dreaming, #199/#200);
new validator `validate-agent-bus.sh` (OPP-0061, #204); ADR-0020 (agent
maxTier = ceiling); 13 OPPs (0058, 0060–0071); `validate-list-completeness.sh`
grew module-catalog-mirror checks 8–12 (OPP-0067/68/69, #233/#234/#236) and the
mechanization was promoted to operating-principles §3 (OPP-0070); adversarial
documentation-hardening pass (#232); security/redaction and scanner-hardening
PRs (#206–#216, #230).

**Live counts (canonical recipes):** profile modules 54 · agent modules 9 ·
validators 27 · skills 8 · compositions 17 · architecture diagrams 18 ·
workflows 24 · templates 98 (104 on disk − 6 READMEs) · ADRs 20 · PRDs 41 ·
OPPs 70.

**Drift checks:**

- `validate-catalog-counts.sh` → ✓ 29/29 assertions match.
- `validate-list-completeness.sh` → ✓ 638/638 (was 3 failing on 2026-08-30).
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-status-parity.sh` → ✓ 70 OPPs × 135 checks, 0 drift.
- `markdownlint-cli2 "**/*.md"` → 28 errors, **all in
  `project-status-2026-08-04/`, which is now gitignored**; 0 errors in any
  file git would commit. CI gate risk from 2026-08-30 is gone.
- Stated counts spot-checked: `platform/reference/how-to-read.md:10,103`
  (54/98/27/8/24) and the Mermaid node label
  `docs/architecture/diagrams.md:364` ("27 validators") all match live counts.

**Carry-over re-verification:**

- **D1 (OPP-0058 unindexed) — RESOLVED.** Committed in #197 and indexed in all
  three surfaces.
- **D2 (`agents/acp` missing from discovery routing) — STILL OPEN.**
  `platform/workflow/discovery-to-composition.md:220` — the routing table still
  has only `Other LLM tool? → agents/generic-llm`; the file contains no `acp`
  mention at all. Notably #232 added eight omitted *profile* modules to this
  file, and the new checks 8–12 pass, so the catalog-mirror validator evidently
  does not cover agent modules in the discovery routing table — a validator
  scope gap worth folding into OPP-0071 or a sibling OPP.
- **a11y H1 / Wave 0 item 3.7 — PARTIALLY RESOLVED.**
  `docs/_assets/proposed-visuals/trust-tier-ladder.svg` now has `<title>` +
  `<desc>`; `cover-front.svg`, `cover-back.svg`, and
  `proposed-visuals/hero-before-after.svg` still lack both.
- **L3-04 GitHub repo hardening** — still unverifiable from the watch
  environment (needs maintainer `gh api`). #212 pinned the CI supply chain and
  least-privileged the token, which covers part of the intent.
- Newest documentation audit on disk is still
  `QUALITY-AUDIT-2026-05-25-documentation-refresh.md`; #232 remediated a newer
  adversarial audit whose report is not committed.

**Verdict: MINOR DRIFT.** Committed tree is green on every count, index, link,
status, and lint surface. One mechanical carry-over (D2, one table row) and
three SVGs. Full multi-agent re-audit **not** triggered by the routine's
criteria (1 new module, 1 PRD, drift in <5 places, lint green), and #232
already ran an adversarial doc audit on 2026-11-10.

## 2026-08-31 — doc-watch — external source added to the watch

**New external source to monitor.** Added **arXiv 2606.31498** — Kang & Diponegoro,
"Governance Gaps in Agent Interoperability Protocols: What MCP, A2A, and ACP Cannot Express"
(Jun 2026) — to the doc-watch. It supplies the G1–G6 governance taxonomy the harness now
scores against (see `docs/knowledge/shared-observations.md`, the Layer-4 observation).
**Watch trigger:** A2A governance-extension activity (the OPP-0001 window) — if a governance
extension appears in the A2A extensions process, the harness's exportable-governance work
(OPP-0001) either shaped it or must adapt. Acronym note for future readers: the paper's "ACP"
is IBM's Agent *Communication* Protocol, **not** the harness's `agents/acp` (Agent *Client*
Protocol).

## 2026-08-30 — doc-watch — MINOR DRIFT (52-day catch-up window; committed tree clean, 2 open items)

**Window:** 2026-07-09 → 2026-08-30 (52 days — the watch cadence lapsed after
the 2026-07-09 entry; this run is a catch-up covering seven skipped weeks).
Branch `main`. **24 commits** in window (excluding the two already logged on
2026-07-09). Working tree **not clean** — 5 untracked paths (see below).

**What landed (doc-relevant):**

- New agent module `agents/acp` (`stability: experimental`) + PRD-0037 —
  Agent Client Protocol governance bridge (#186), plus the ACP governance
  proxy reference implementation under PRD-0038 (#187).
- Two new validators: `validate-observation-hygiene.sh` (PRD-0034, #173) and
  `validate-status-parity.sh` (PRD-0036, #181). Validator count 24 → 26.
- `validate-list-completeness.sh` extended to gate `SUMMARY.md` record-nav
  (OPP-0055, #182).
- Mirrored-field-drift law promoted to `docs/operating-principles.md` §3
  (#179); three validator-count mirrors repaired that the 25 → 26 bump missed
  (#183).
- 6 new PRDs (0033–0038), 8 new OPPs (0052–0059), 2 knowledge-observation
  captures (#167, #190).

**Live counts (canonical recipes):** profile modules 52 · agent modules 9 ·
validators 26 · skills 8 · compositions 15 · architecture diagrams 16 ·
workflows 24 · templates 98 (104 on disk minus 6 READMEs) · ADRs 19 ·
PRDs 38 · OPPs 58 on disk (57 committed + 1 untracked).

**Drift checks:**

- `validate-catalog-counts.sh` → ✓ 29/29 assertions match.
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-status-parity.sh` → ✓ 58 records × 109 checks, 0 drift.
- `validate-list-completeness.sh` → ✗ **3 of 407 failed** (all one root cause,
  see D1).
- `markdownlint-cli2 "**/*.md"` → 28 errors, **all in untracked
  `project-status-2026-08-04/`**; 0 errors in tracked content. CI gate is
  green today and would go red the moment that folder is committed as-is.

**D1 — untracked OPP-0058 breaks list-completeness.**
`docs/opportunities/OPP-0058-out-of-band-memory-consolidation-dreaming.md`
exists on disk but is uncommitted and unindexed. Missing rows:

- `docs/README.md` — OPP table row for OPP-0058
- `docs/opportunities/candidates.md` — OPP candidates row for OPP-0058
- `SUMMARY.md` — OPP nav row for OPP-0058

This is working-tree-only drift; the committed tree passes 407/407. Note
OPP-0059 (#191) landed *after* OPP-0058 was drafted and was indexed correctly,
so the number is allocated but the record never shipped.

**D2 — `agents/acp` missing from the discovery routing table.**
`platform/workflow/discovery-to-composition.md:219` — the module-selection
table has no routing row for `agents/acp`. The existing `Other LLM tool? →
agents/generic-llm` row does not cover it (ACP is a protocol seam, not an LLM
tool). `CLAUDE.md`'s companion-rule reflex requires every new catalog module to
propagate to this file in the same pass. The other four required surfaces are
correct: `README.md:269` and `:567`, `SUMMARY.md`, and
`platform/skills/harness-onboarding/SKILL.md:606` (which already carries the
equivalent routing question). Fix is one table row.

**Carry-over findings re-verified:**

- **Still open** — a11y H1 / Wave 0 item 3.7: all four repo SVGs
  (`docs/_assets/cover-front.svg`, `cover-back.svg`,
  `docs/_assets/proposed-visuals/hero-before-after.svg`,
  `trust-tier-ladder.svg`) still lack `<title>`/`<desc>`. Unchanged since May.
- **Still unverifiable** — L3-04 GitHub repo hardening (branch protection,
  secret scanning, push protection). Requires maintainer `gh api` runs; cannot
  be checked from the watch environment.
- **Roadmap waves 3, 4, 6** remain open — no movement this window.

**Verdict: MINOR DRIFT.** Committed tree is clean on every count, index, link,
and status surface. Both open items are small and mechanical. A full
multi-agent re-audit **is** recommended, not for drift volume but for window
size and surface novelty: seven skipped weeks, a new agent-governance seam
(ACP) with a reference implementation, and 6 new PRDs have accumulated without
an audit-grade read.

## 2026-07-09 — doc-watch — ALL CLEAR (dependency bump landed; zero doc drift)

**Window:** 2026-07-08 → 2026-07-09. Branch `main`. Two commits landed: `e0fde45` (#165 — upstream-harvesting workflow #24 + stigmergy concept, already recorded in the 2026-07-08 entry) and `948ebbe` (#136 — Dependabot `actions/checkout` v6 → v7, carrying a `docs/project/dependency-log.md` satisfier row). Neither changes any catalog count. Drift checks green: `validate-catalog-counts.sh` 26/26 assertions match; `validate-doc-references.sh` all links resolve. Untracked stray `docs/superpowers/specs/2026-06-09-digital-twin-seed-brief.md` (never committed) is unchanged and already noted in prior entries — no action. No re-audit warranted.

## 2026-07-08 — doc-watch — ALL CLEAR (documentation pass & upstream harvesting workflow; zero new drift)

**Window:** 2026-07-02 → 2026-07-08.

- Added `platform/workflow/upstream-harvesting.md` (Workflow #24).
- Added `docs/architecture/stigmergy.md` to concepts.
- Fixed the diagram list in `HARNESS.md` to include Diagram #16 (`Work-Package Lane Contract`).
- Updated workflow count 23 → 24 in `SUMMARY.md`, `platform/reference/how-to-read.md`, `docs/architecture/diagrams.md`, and `docs/_assets/cover-back.svg`.
- Hardened `platform/validators/test/test_validators_integration.rb` against global GPG/SSH signing.

**Live counts (verified):** profile modules 52 · agent modules 8 · validators 24 · skills 8 · compositions 15 · architecture diagrams 16 · templates 98 · ADRs 19 · PRDs 32 · OPPs 51 · workflows 24.

**Drift checks — all green:**

- `validate-catalog-counts.sh` → ✓ 26/26 assertions.
- `validate-doc-references.sh` → ✓ all targets resolve.
- `validate-list-completeness.sh` → ✓ all indexes, compositions, and templates complete.
- `markdownlint-cli2 "**/*.md"` → ✓ 0 errors.

**Verdict: ALL CLEAR.**

---

## 2026-07-02 — Weekly doc-watch — ALL CLEAR (single self-referential doc-watch fix; zero new drift)

**Window:** 2026-06-30 → 2026-07-02. **1 commit** in the window, docs-only:

- `2e912d9` (#162) — `docs(doc-watch): accept two scheduled watch entries +
  correct their template counts`. Touched only `docs/doc-watch-log.md` and
  `docs/project/change-log.md`. It corrected the two prior auto-entries'
  non-canonical `templates 104` figure down to the canonical **98**
  (`*.md` excluding `README.md`) and logged a maintainer root-cause flag: the
  external scheduled doc-watch recipe was systematically counting README files.

**Recipe alignment applied this run.** Per that flag (and standing memory), all
counts below were computed with canonical recipes — templates via
`find platform/templates -name '*.md' ! -name 'README.md'`. Result **98**,
matching canonical. No recurrence of the 104 drift.

**Live counts (all verified against canonical validator recipes):** profile
modules 52 · agent modules 8 · validators 24 · skills 8 · compositions 15 ·
architecture diagrams 16 · templates 98 (canonical; 104 incl. README) · ADRs 19
· PRDs 32 · OPPs 51.

**Validators:**

- `validate-catalog-counts.sh .` → **PASS** (26/26 assertions match).
- `validate-doc-references.sh .` → **PASS** (all link targets resolve).
- `validate-list-completeness.sh .` → **PASS** (269/269 assertions; ADR / PRD /
  OPP / composition / template-subdir / module index rows all complete).

**markdownlint CI gate:** `markdownlint-cli2` ran clean — **0 errors** across
428 linted files (README + both changed files + repo-wide glob).

**Open-findings re-verify:** structural drift classes from the 2026-05-25
refresh audit remain closed — the three list-completeness gaps that motivated
Wave 1 stay green under `validate-list-completeness.sh`, and no canonical count
in `README.md`, `HARNESS.md`, `SUMMARY.md`, or `platform/**` mismatches disk.

**Working tree note (informational):** one untracked file present —
`docs/superpowers/specs/2026-06-09-digital-twin-seed-brief.md` — under a
markdownlint-excluded path; not committed, not a canonical-doc drift concern.

---

## 2026-06-30 — Weekly doc-watch — ALL CLEAR (backlog-hygiene commit; zero new drift)

**Window:** 2026-06-29 → 2026-06-30. **2 commits** in the window, both
docs-only and both dated 2026-06-30:

- `c00bbcb` (#160) — `feat(ci): ship consumer-side integration smoke test
  (OPP-0025)`. This is the **merge-landed** form of the OPP-0025 work already
  analyzed in the 2026-06-29 entry (pre-merge hash `1082867`); no new analysis
  needed — re-verified clean.
- `ca8bb37` (#161) — `docs(opportunities): backlog hygiene — close OPP-0027,
  cross-link OPP-0047`. Touched 5 files: `docs/README.md`,
  `docs/knowledge/shared-observations.md`, the two OPP files, and
  `docs/project/change-log.md`. No new `module.yaml`, validator, skill,
  composition, or PRD.

**No catalog count moved.** Live counts identical to last watch: modules 52,
agent-modules 8, validators 24, skills 8, compositions 15, diagrams 16,
templates 98, ADRs 19, PRDs 32, OPPs 50. OPP-0027 and OPP-0047 both correctly
rowed in `docs/README.md` (lines 143, 163).

> **Correction (manual, 2026-06-30):** the automation again emitted the template
> count as **104** (counting `README.md` files); canonical is **98** (see the
> 2026-06-29 entry's correction note). Corrected inline. This is the **second
> consecutive** auto-entry with the same non-canonical count — the scheduled
> doc-watch routine's template-count recipe needs aligning with
> `validate-catalog-counts.sh` at the source, or every future auto-entry will
> reintroduce it.

**Drift checks — all green:**

- `validate-catalog-counts.sh` → ✓ 26/26 assertions.
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-list-completeness.sh` → ✓ 269/269 (ADR/PRD/OPP indexes,
  compositions, template subdirs, modules all complete).
- `markdownlint-cli2 "**/*.md"` → ✓ 0 errors across all `.md` files.

**Status-convention note (not drift):** #161's message says "close OPP-0027"
but its `docs/README.md` index status reads `accepted`. Consistent with the
established convention (the OPP index tracks *acceptance*, not implementation
status) — same pattern flagged for OPP-0025 last watch. No change warranted.

**Re-verified open finding:** the lone carried-over item — `HARNESS.md` line 19
says "sixteen Mermaid diagrams" (count correct; live count is 16) but the inline
enumeration names only fifteen (omits #16, Work-Package Lane Contract).
**Still open, still correctly deferred** — count is accurate, and the fix trips
the governance-entrypoint companion rule (ADR / operating-principles change in
the same commit), disproportionate ceremony for a one-item list fix.

**Working-tree note:** the 2026-06-29 entry below remains uncommitted (`M
docs/doc-watch-log.md`); an untracked `docs/superpowers/specs/2026-06-09-digital-twin-seed-brief.md`
is also present. Neither affects this watch (read-only analysis); flagged so a
maintainer can commit the pending log entries.

**Verdict: ALL CLEAR.** No new drift; no full re-audit warranted (window was
backlog hygiene plus one merge-landed OPP, not structural growth).

---

## 2026-06-29 — Weekly doc-watch (Monday) — ALL CLEAR (one OPP-0025 commit since last watch; zero new drift)

**Window:** 2026-06-28 → 2026-06-29. The #150–#158 frontier-agent cluster was
already audited and reconciled in the 2026-06-28 entry (its fix landed in #159,
`64df074`). The only genuinely new work since that watch ran is **one commit**:
`1082867` — `feat(ci): ship consumer-side integration smoke test (OPP-0025)`.

**OPP-0025 landed clean.** Touched 8 files (`docs/README.md`,
`docs/opportunities/OPP-0025-…`, `docs/project/change-log.md`,
`platform/templates/ci/README.md` + two `.yml` templates,
`platform/workflow/submodule-integration.md`,
`docs/knowledge/shared-observations.md`). No new `module.yaml`, validator,
skill, or PRD — so no catalog count moved (modules 52, validators 24, skills 8,
compositions 15, diagrams 16, templates 98, ADRs 19, PRDs 32, OPPs 50, all
unchanged from last watch). New `gitlab-ci.yml` / `github-actions.yml` are
`.yml`, not `.md`, so the template count is untouched; both are correctly rowed
in `platform/templates/ci/README.md`. OPP-0025 index row present at
`docs/README.md:141`.

> **Correction (manual, 2026-06-30):** this entry was emitted by the scheduled
> Monday doc-watch automation, which reported the template count as **104** — a
> non-canonical figure that counts every `.md` under `platform/templates/`
> *including* the per-subdir `README.md` files. The canonical recipe (the one
> `validate-catalog-counts.sh` enforces) is
> `find platform/templates -type f -name '*.md' ! -name 'README.md'` = **98**.
> Corrected inline above. The automation's count recipe should be aligned with
> the canonical one so future auto-entries don't reintroduce this drift — fittingly,
> the doc-watch log caught drift in its own auto-generated entry. All other figures
> in this entry were verified correct against disk.

**Drift checks — all green:**

- `validate-catalog-counts.sh` → ✓ 26/26 assertions.
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-list-completeness.sh` → ✓ 269/269 (ADR/PRD/OPP indexes,
  compositions, template subdirs, modules all complete).
- `markdownlint-cli2 "**/*.md"` → ✓ 0 errors across 428 files.

**Status-convention note (not drift):** OPP-0025's index status reads
`accepted` even though it shipped — but the OPP index tracks *acceptance*, not
implementation (distribution is 38 `accepted` / 12 `proposed`; shipped OPPs like
0031 and 0051 also remain `accepted`). Consistent with convention, so no change.

**Re-verified open finding:** the lone carried-over item — `HARNESS.md` line 19
says "sixteen Mermaid diagrams" (count correct) but the inline enumeration names
only fifteen (omits #16, Work-Package Lane Contract). **Still open, still
correctly deferred:** count is accurate, and the fix trips the
governance-entrypoint companion rule (ADR / operating-principles change required
in the same commit) — disproportionate ceremony for a one-item list fix, left
for a maintainer pass per the established deferral pattern.

**Verdict: ALL CLEAR.** No new drift; no full re-audit warranted (window was a
single small OPP implementation, not structural growth).

---

## 2026-06-28 — doc-watch — DRIFT FOUND + FIXED (frontier-agent cluster wave #150–#158; counts + nav + a real coverage gap)

**Window:** 2026-06-27 → 2026-06-28 (since last watch). **9 PRs (#150–#158)** — the
frontier-agent cluster built end-to-end (four `architectures/*` satellites) plus its
v2 artifact-content enforcement (four content validators), taking validators 20 → 24
and profile modules 49 → 52. Three parallel agents audited the front-door
(SUMMARY+README / roadmap+operating-principles+HARNESS / validator-catalog surfaces);
every finding was verified against disk before acting.

**The validator-guarded surfaces were clean** — `validate-catalog-counts` and
`validate-list-completeness` kept the asserted count sites and the `docs/README.md`
ADR/PRD/OPP indexes correct throughout the wave. The drift was all in the
**unguarded** prose the validators don't assert:

- **Stale "18/20" validator counts** (left behind across several waves, never guarded):
  `platform/validators/README.md` ("eighteen" scripts → twenty-four; "54 … × 18
  validators" → 72 … × 24); `docs/architecture/diagrams.md` flow box "(18 validators)" →
  24; `docs/roadmap.md` "validators 8 → 20" → 8 → 24.
- **Stale narrative:** `docs/roadmap.md` still framed the cluster's v2 enforcement as a
  "future OPP" — corrected to record it shipped (OPP-0051; four content validators),
  with only the code-cross-reference half deferred.
- **SUMMARY.md nav lists** (the GitBook TOC — its PRD/OPP enumeration is *not* the
  `docs/README.md` index that list-completeness guards, so it drifted): added 7 missing
  PRD rows (0026–0032) and 4 missing OPP rows (0048–0051).
- **A REAL coverage gap, not just prose:** `test/test_validators_integration.rb`'s
  `VALIDATOR_SCRIPTS` list (which auto-generates the uniform `--help`/`-h` coverage
  tests) had only 20 entries — the four new validators were never added, so they ran
  *no* uniform `--help` test. Added all four (20 → 24); the dynamic test count is now
  72 (24 × 3), all green. This is the highest-value find of the sweep: a validator the
  count-validators cannot see, surfaced only because the doc-watch cross-checked the
  prose claim ("× 18 validators") against the actual list.

**Found but DEFERRED (logged, not fixed):** `HARNESS.md` (lines 19–26) says "sixteen
Mermaid diagrams" (count correct) but the inline enumeration names only fifteen
(omits #16, Work-Package Lane Contract). Pre-existing (predates this wave), and editing
`HARNESS.md` trips the governance-entrypoint companion rule (requires an ADR or
operating-principles change in the same commit) — disproportionate ceremony for a
one-item list fix, so deferred to a maintainer pass per the companion-rule-on-a-
governance-neutral-edit deferral pattern.

**Lesson reinforced:** the doc-watch's value is the prose the validators *can't* see —
and cross-checking a prose count against its underlying list (not just against the
canonical total) is what turned a cosmetic "× 18" fix into catching a live test-coverage
gap. Re-read the SUMMARY nav lists, the roadmap narrative, and any "N validators"
prose after every ≥ 2-validator wave.

## 2026-06-27 — doc-watch — DRIFT FOUND + FIXED (governance-machinery wave #135–#148; GitBook front-door stale)

**Window:** 2026-06-22 → 2026-06-27 (since last watch). ~14 PRs (#135–#148). This
was a heavy development run, and — unlike every prior "ALL CLEAR" entry — the watch
found **real drift in the non-validator-enforced prose surfaces** and fixed it in
the same pass. Three parallel agents audited the GitBook docs (TOC completeness /
front-door freshness / render-hygiene + cadence); findings were verified against
disk before acting (two agents disagreed on the SUMMARY validator section; the
disk was authoritative).

**What landed in the window:** OPP-0049 §12 harvest (playbook); OPP-0048 →
`validate-publication-boundary.sh` (#139); OPP-0050 → `validate-module-stability.sh`
with a 57-module backfill (#145); canonical-position implemented (#142);
agent-observability implemented (#147); PRD-0028 ai-foundry-target designed (#148).
Validators 18 → 20;
two new modules; operating-principle § 10 gained a module-stability bullet.

**Drift found (validator-blind prose) — all fixed in this PR:**

- `SUMMARY.md` validator section read "**eighteen** validator scripts" and listed
  only **17** — missing `validate-lane-integrity`, `validate-publication-boundary`,
  `validate-module-stability`. (Not in the catalog-counts assertion table, so it
  drifted silently.) → corrected to twenty + the three added.
- `docs/roadmap.md` was **severely stale** (Updated 2026-05-25): it listed
  canonical-position (shipped #142) and trust-tier (shipped Wave 5.1) as "PRD
  Proposed; ready to pick up," and treated the entire post-v0.5.0 governance +
  deep-domain wave as "Planned." → status lines corrected, a **Shipped since v0.5.0**
  record added; release-version re-tagging explicitly flagged as a maintainer task.
- Two nav gaps in the TOC: the canonical `docs/operating-principles.md` (the
  platform's own §§ 1–12 doctrine) and `platform/workflow/work-package-worktree-runbook.md`
  were not reachable from `SUMMARY.md`. → both added.

**Verified clean (no action):** `validate-doc-references.sh` → 0 (no GitBook-fragile
links); `docs/README.md` indexes current through PRD-0028 / OPP-0050 / ADR-0019;
`docs/architecture/diagrams.md` captions current; the three dated `QUALITY-AUDIT-*`
pages correctly excluded from the TOC (historical snapshots); catalog counts in
`how-to-read.md` correct.

**Live counts:** profiles 49 · modules-all 58 · agents 8 · validators 20 · skills 8 ·
compositions 15 · arch diagrams 16 · templates 94 · ADRs 19 · PRDs 28 · OPPs 50
(through OPP-0050).

**Escalation assessment:** This window **crossed the re-audit threshold** (2 new
modules + 2 new validators + new doctrine surface) — hence the 3-agent audit was run.
The lesson for the cadence: validator-enforced surfaces (index rows, numeric counts)
stayed green throughout, but the *enumerated-prose* surfaces (the SUMMARY validator
list, the roadmap narrative) drifted because they sit in no assertion table — exactly
the class the periodic doc-watch exists to catch. Going forward, a doc-watch after a
≥ 2-validator wave should explicitly re-read the SUMMARY validator list and the
roadmap against reality.

---

## 2026-06-22 — Weekly doc-watch (Monday) — ALL CLEAR (new work-package module + PRD-0025 + 4 OPPs, zero drift)

**Window:** 2026-06-15 14:28 → 2026-06-22 (since last watch commit `22daf24`).
Branch `feat/op-principle-12-deep-governance`. Working tree dirty (one
untracked file `docs/superpowers/specs/2026-06-09-digital-twin-seed-brief.md`;
analysis was read-only). 11 doc-relevant commits in window (#125–#134).

**What landed:**

- New module **`management/work-package`** (#132 / PRD-0025) — parallel
  multi-agent work-package lane contract. Ships `module.yaml` + sibling
  `README.md` + `platform/templates/work-package/lane.md` template subdir +
  validator fixtures + `work-package-worktree-runbook.md`.
- **PRD-0013** session-cycle orchestration implemented (#133) — adds
  `session-shape.md` workflow + review-trigger taxonomy.
- **Operating-principle § 12** (#134) — deep-governance-vertical authoring
  pattern; OPP-0049 harvest filed.
- New design-only OPPs: **0046, 0047, 0048, 0049**. GitBook front-door /
  SUMMARY TOC resynced (#129); OPP/PRD index↔source status drift reconciled
  twice (#127, #131).

**Live counts:** profiles 47 · agents 8 · validators 18 · skills 8 ·
compositions 15 · arch diagrams 16 · templates 95 · ADRs 19 · PRDs 25 · OPPs 48.

**Drift checks — all green:**

- `validate-catalog-counts.sh` → ✓ 26/26 assertions match.
- `validate-doc-references.sh` → ✓ all link targets resolve.
- `validate-list-completeness.sh` → ✓ 249/249 assertions match.
- Index completeness: new entities (OPP-0046–0049, PRD-0025, work-package
  module, work-package template subdir) all indexed in `docs/README.md`,
  `SUMMARY.md`, and `platform/templates/README.md`. Module has sibling README.
- `markdownlint-cli2` → ✓ 0 errors across 404 files.

**Escalation assessment:** Structural growth was real (1 new module, 1 new
implemented PRD lane, op-principle §12, 4 new OPPs) but does NOT cross the
re-audit threshold: only 1 new module (<3), no new architecture family, 1
genuinely-new PRD this window, and zero drift in zero places. The Wave 1
list-completeness validator continues to catch index drift at CI time — every
new entity this week landed with its canonical index row already present. No
full multi-agent re-audit recommended.

---

## 2026-06-15 — Weekly doc-watch — ALL CLEAR (full deep-domain expansion + consumer tooling, zero drift)

**Window:** 2026-06-09 → 2026-06-15. Branch `main`. Doc-relevant merges: the
digital-twin overlay (#111–#113), privacy + sensitive-paths fixes (#114–#116),
the greenfield clone-ordering fix (#118), the agent-catalog interoperability pass
(`95a9a09`), the geospatial / GIS vertical (#119–#120), and the consumer upgrade
runbook + `upgrade.sh` (#123). Working tree carries one untracked, intentionally
parked spec (`docs/superpowers/specs/2026-06-09-digital-twin-seed-brief.md` —
markdownlint-ignored, do-not-publish).

**Large structural change this window** (well past the re-audit threshold):

- **Second cross-cutting overlay shipped:** `management/digital-twin`
  (OPP-0044 / ADR-0019 / PRD-0023) — module + 10 templates + 2 Half-enforced WARN
  validators (`validate-twin-profile`, `validate-scenario-manifest`) + the
  `harness-digital-twin` skill + diagram #14.
- **Fourth deep-domain vertical shipped:** `domains/geospatial-*`
  (OPP-0045 / PRD-0024) — `geospatial-foundation` + `geospatial-exchange` +
  `geospatial-bim-georeference` (the catalog's first cross-family dependency) +
  4 templates + diagram #15 + the first 4-way `geospatial-bim-twin` composition.
- **Third deep-domain vertical (design-only):** cybersec OSINT wedge
  (OPP-0043 / PRD-0022, #110).
- **Consumer tooling:** the consolidated `consumer-upgrade-runbook.md` +
  `platform/bootstrap/upgrade.sh` (#123).
- **Net catalog:** 46 profile modules / 55 total / 17 validators / 8 skills /
  88 templates / 15 diagrams / 14 compositions / 20 workflows.

**Drift checks — all green despite the growth:**

- `validate-catalog-counts.sh`: ✓ 26/26 assertions.
- `validate-doc-references.sh`: ✓ all link targets resolve.
- `validate-list-completeness.sh`: ✓ 236/236 (every ADR / PRD / OPP / module /
  template-subdir / composition index complete — no missing rows).
- `validate-companions.sh` / `validate-knowledge-redaction.sh` (PR-diff mode):
  ✓ on every merge this window.
- markdownlint-cli2 (`**/*.md`): ✓ 0 errors.
- Narrative counts verified live: `how-to-read.md:10` "46 modules, 88 templates,
  17 validators, 8 skills, 20 workflows" — all match; a stale-integer scan across
  README / HARNESS / SUMMARY / diagrams found none.
- All new modules carry a sibling `README.md` citing their OPP / PRD origin.

**Non-validator coherence checks (this window's specific risk surfaces):**

- **Upgrade-doc cluster (new this week).** The upgrade sequence now spans four
  workflow docs. Verified **bidirectional** linkage: the three sources
  (`submodule-integration`, `release-and-versioning`, `maintenance-operations`)
  all point to the new `consumer-upgrade-runbook.md`, and the runbook links back
  to all three. No contradiction — tag-pinning is the recommended production path
  in the runbook + release-and-versioning, with `--remote` branch-tracking
  correctly scoped to experimental adoption; the runbook's pinning table
  disambiguates. **Coherent.**
- **Geospatial family narrative.** Three module READMEs present, each citing
  OPP-0045 / PRD-0024; diagram #15 prose places the family correctly (healthcare
  #12 → AEC #13 → geospatial, fourth). Spot-checked **clean**.

**Verdict: All clear** on drift — the list-completeness + catalog-counts gates
again held the line through a very large window (a full cross-cutting overlay, a
full domain vertical, and a tooling addition) with not one hand-maintained index
falling out of sync.

**Standing recommendation (carried from 2026-06-08):** accumulated structural
growth — now four deep-domain verticals + two cross-cutting overlays — continues
to outpace the last full content audit (2026-05-25/27). A full multi-agent
re-audit remains advisable, not to fix drift (there is none) but to give the
newer surfaces (digital-twin, geospatial, the consumer-upgrade cluster) a first
content + IA review at audit depth.

**Forward-looking:** open issues #121 (machine-readable WP lane contracts)
and #122 (inter-agent variance in parallel execution) propose a new governance
surface for parallel multi-agent work-packages; if accepted they add
docs/validators that future doc-watch windows should track.

## 2026-06-08 — Weekly doc-watch (Monday) — ALL CLEAR (large structural growth, zero drift)

**Window:** 2026-05-28 → 2026-06-08. Branch `main`, 23 commits, working tree
has 2 untracked AEC superpowers files (`docs/superpowers/plans/` +
`specs/`, both markdownlint-ignored). Doc-relevant commits: all 23.

**Large structural change this week** (meets re-audit threshold on all three
counts — 3+ modules, new domain family, multiple new PRDs):

- **+6 profile modules** (42 total): `domains/aec-iso19650-im`,
  `domains/aec-iso19650-5-security`, `domains/aec-openbim-exchange`,
  `domains/healthcare-fhir`, `domains/healthcare-smart-on-fhir`,
  `management/privacy-by-design`.
- **2 new deep-domain verticals** — healthcare wedge (PRD-0017) and AEC /
  ISO 19650 + openBIM wedge (PRD-0019).
- **+4 PRDs** (19 total): PRD-0016 SAST module, PRD-0017 healthcare,
  PRD-0018 privacy-by-design, PRD-0019 AEC.
- **+4 validators** since the 2026-05-25 audit (15 total):
  `validate-sast-coverage.sh`, `validate-skill-content.sh`,
  `validate-knowledge-redaction.sh`, `validate-sensitive-paths.sh`.
- New OPPs (OPP-0035/0037/0038/0039 + OPP-0013 promotion; 38 total),
  ADR-0018, and template families (AEC ×5, healthcare ×3, privacy ×3,
  security ×1).

**Drift checks — all green despite the growth:**

- `validate-catalog-counts.sh`: ✓ 24/24 assertions.
- `validate-doc-references.sh`: ✓ all link targets resolve.
- `validate-list-completeness.sh`: ✓ 200/200 (ADR/PRD/OPP/composition/
  template-subdir/module indexes all complete — no missing rows).
- markdownlint-cli2 (`**/*.md`, repo `.markdownlint-cli2.jsonc`): ✓ 0 errors
  across 361 linted files.
- Narrative counts verified live: `how-to-read.md:10` "42 modules, 74
  templates, 15 validators, 7 skills, 18 workflows" — all match;
  `diagrams.md:359` "15 validators" — matches. No stale integers found in
  README/HARNESS/SUMMARY/platform-README/glossary.
- All 6 new modules have sibling `README.md`.

**No drift in any location.** The Wave 1 list-completeness validator did
exactly its job: the catalog grew by 6 modules + 2 domain families and not
one hand-maintained index fell out of sync — the historical catalog-drift
failure mode did not recur.

**Re-verify of 2026-05-25 Refresh #1 open High findings — newly resolved:**

- H-a (trust-model.md was a 26-line stub) → now 215 lines. **Resolved.**
- H-b (`PLATFORM=path/to` placeholder in bootstrap-quickstart) → placeholder
  gone. **Resolved.**
- H-c / H-d / M-f / M-h / M-j (index + count drift) → structurally enforced
  by list-completeness (200✓) + catalog-counts (24✓). **Resolved.**
- M-b (module-README inconsistency) → Wave 4.2 standardization (#87). **Resolved.**
- L-a (governance banners) → Wave 4.5 added adr/ + requirements/; opportunities
  still deferred. **Partial.**

**Verdict: All clear** on drift. Because the window brought large structural
change (6 modules, 2 new domain families, 4 PRDs) since the last full audit
(2026-05-25, two weeks old), a **full multi-agent re-audit is recommended** —
not to fix drift (there is none) but to give the two new deep-domain verticals
and the four new safety/privacy modules a first-pass content + IA review at
audit depth.

---

## 2026-05-28 — Wave 4.5 governance-doc banners (partial — opportunities deferred)

**Partially closes Refresh #1 L-a.** Two of three governance-record
directories (`docs/adr/`, `docs/requirements/`) gained newly authored
`README.md` files opening with a contributor-surface banner directing
first-time users to the repository README. Banner shape matches the
existing `> **New here?**` convention in `HARNESS.md` / `docs/README.md`.

`docs/opportunities/README.md` banner was deferred — the
`management/opportunity-capture` companion-rule treats any edit to that
file as a structural-policy change requiring a paired ADR. A
visitor-orientation banner is neither structural nor candidates.md-eligible,
which is an over-broad-rule signal the maintainer needs to resolve
(banner-carve-out ADR, regex tightening, or both). Captured as a
rule-design-tension follow-up in the change-log.

**Roadmap §7 progress:** 4 fully closed (4.3 / 4.4 / 4.8 / 4.10) + 4.5
partial. Remaining: opp-side 4.5 follow-up, plus 4.1 / 4.2 / 4.6 (larger
items) and 4.7 / 4.9 / 4.11 (need Refresh #1 source text).

---

## 2026-05-28 — Wave 4 content polish batch 1 (4.4 + 4.8 + 4.10)

**First active-mode work after Wave 5 sprint closure.** Three roadmap §7 sub-PRs
bundled as a single companion-rule cycle.

**What landed:**

- 4.4 `bootstrap-quickstart` *Bootstrap Complete* criteria — extended from 4
  validators to all 14, matching the `AGENTS.md` Build-and-Test run-order.
- 4.8 Agent-pack Status lines — four stable packs (`base`, `claude-code`,
  `generic-llm`, `openclaw`) now carry explicit `Status: stable as of v0.5.0`
  declarations parallel to the four R&D packs.
- 4.10 `link-skills.sh --help` no longer prints the SPDX header; pattern-based
  filter (not line-position) so future SPDX changes don't reintroduce the issue.

**Roadmap §7 progress:** 3 of 11 sub-PRs closed (4.3 was complete pre-sprint;
this PR closes 4.4 + 4.8 + 4.10).

**Deferred (need Refresh #1 finding-text or are larger):** 4.1 / 4.2 / 4.5 / 4.6
/ 4.7 / 4.9 / 4.11. Refresh #1 source doc not in tree — items 4.7 / 4.9 / 4.11
will need either source recovery or independent reasoning before the next batch.

---

## 2026-05-28 — Wave 5.4 implementation shipped (`management/security-static-analysis`)

**Wave 5.4 — `management/security-static-analysis` module +
`validate-sast-coverage.sh`.** Shipped the 14th validator and the
first new module of the Wave 5 sprint. Module is opt-in: the harness
itself does not activate it; the validator's no-op-pass path is what
the harness's CI exercises. When a consumer activates the module,
the validator asserts `docs/security/sast-coverage.md` is well-formed
(recommended-set tool / scanPaths / severityThreshold).

**Wave 5 sprint complete.** Six Asserted-only safety items closed
across Waves 5.1–5.5: claims 10/11 (Wave 5.1), 12 (Wave 5.3),
§8+§9 (Wave 5.5), §3 V1/V2/V4-partial/V6 (Wave 5.2), §11
half-enforced (Wave 5.4). Remaining items: §3 V3 + V5 (genuine
residual gaps; out-of-genre); claims 13/15/18 (by-design
honor-code).

**First Half-enforced classification shipped end-to-end.** PRD-0016
§10 C-SAST-S1 was the first explicit Half-enforced PRD claim
(PR #83); the Wave 5.4 implementation makes good on the
classification by shipping a contract validator that the harness
controls and a tool-runner contract that the consumer CI controls.
Neither half alone is sufficient.

**Fourth consecutive predict-clean Wave.** A new variant of
predict-clean surfaced: the harness's CI exercises the validator's
opt-in-gating no-op-pass path, not a dogfood scan. The validator's
substantive work only fires when a consumer manifest activates the
module. Distinct mechanism shape from Waves 5.3 / 5.5 / 5.2 — added
to `feedback-validator-absorption-mechanisms` as a fourth variant.

**Catalog count bumps:** validators 13 → 14 (8 documented sites);
profile modules 35 → 36; templates 62 → 63 (new `templates/security/`
subdir); `harness-onboarding/SKILL.md` Management catalog and
`discovery-to-composition.md` Step 6 rubric both gained rows.

**Roadmap delta:** Wave 5 closes. The 2026-05-27 audit roadmap's
remaining open lanes are Wave 3 (visual program — 8 sub-PRs) and
Wave 4 (content polish — 11 sub-PRs). Both are parallel-safe; both
benefit from the patterns established by Waves 1 + 2 + 5.

---

## 2026-05-28 — Wave 5.4 PRD-0016 shipped (design-only)

**Wave 5.4 — PRD-0016 Security Static Analysis Module (design pass).**
Filed PRD-0016 as the design pass for OPP-0035 — the
`management/security-static-analysis` opt-in overlay. Design-only PR
per operating principle §9; the implementing PR (Wave 5.4 impl) ships
the module scaffolding + required-artifact template +
`validate-sast-coverage.sh` + standard catalog propagation.

**Second PRD authored under §10.** §10 Claim Classification block
included per the PR #81 precedent — and PRD-0016 is the first PRD to
ship an explicitly **Half-enforced** claim categorization (C-SAST-S1:
opt-in module + consumer-CI cooperation for end-to-end enforcement).
The §10 vocabulary lets the PRD declare partial coverage honestly
rather than overclaim or silently elide it.

**OPP-0035 status flipped `proposed` → `exploring`** in the same
commit per OPP-0037 / §10 precedent. The OPP gains an explicit
"Promotion candidate" line citing PRD-0016.

**Predict-clean absorption mechanism stated** at design pass — fourth
predict-clean Wave in a row (Wave 5.3 strict BLOCK, Wave 5.5 WARN,
Wave 5.2 strict BLOCK, Wave 5.4 stated). The harness's own CI run is
the validator's module-inactive path (no active
`management/security-static-analysis` overlay equals no-op pass).

**Test-seam pattern adopted at design time** per
`feedback-validator-test-seam-pattern` (Should-Have FR-S03). First
PRD to adopt the test-seam pattern proactively at design pass time
rather than discovering it during implementation. Confirms the
memory's "watch the next PRD for proactive adoption" hypothesis.

**Roadmap delta:** Wave 5.4 design pass closes; the implementing PR
is next. Sixth Asserted-only safety item (sweep §11) gains a Half-
enforced closure path after Wave 5.4 impl ships. Remaining genuine
residual gaps after the sprint: §3 V3 (supply-chain) + §3 V5
(consumer-runtime tampering). Three other remaining items (claim 13,
15, 18) are out-of-genre or by-design honor-code.

---

## 2026-05-28 — Wave 5.2 shipped (validate-skill-content.sh)

**Wave 5.2 — PRD-0015 Skill Content Safety Validator.** Shipped the
13th validator (`validate-skill-content.sh`) per PRD-0015 spec.
Closes safety-security-sweep §3 red-team vectors V1/V2/V4-partial/V6.

**BLOCK posture from PR 1.** Predict-clean absorption mechanism per
PRD-0015 FR-003. **51 sources scanned, zero hits on first run** —
the prediction held verbatim. Third predict-clean validator in a row
(Wave 5.3, Wave 5.5 via WARN posture, Wave 5.2 via strict BLOCK).
Convergence trajectory: Wave 1 → 6 fix-ups, Wave 5.1 → 4, Wave 5.3
→ 0, Wave 5.5 → 0, Wave 5.2 impl → 0.

**Implementation Reconciliation: --scan-file mode addition.** The
implementation added a small `--scan-file <path>` test-seam mode
that wasn't in PRD-0015's Must-Have FRs. Per the new shared-
observations entry `[[test-seams-are-not-section-10-deviations]]`,
test seams are additive ergonomic features, not contract changes —
the §10 Claim Classification block in PRD-0015 still holds verbatim,
and the seven Must-Have FRs all hold. Future structural-enforcer
PRDs should consider adding `--scan-file` as a Must-Have FR up
front; the pattern is now thrice-evidenced.

**Drift checks now in force:** any new module added to the active
catalog must declare authored-prose fields that pass the v1 denylist
scan, or add a justified `.skill-content-ignore` entry. The next
Wave 5 candidate is **Wave 5.4** (`management/security-static-analysis`
module per OPP-0035 / ADR-0017) — largest remaining safety item;
likely 1–2 weeks and needs PRD pass.

**Wave 5 status:** 5.1 ✅ (PR #76), 5.3 ✅ (PR #77), 5.5 ✅ (PR #78),
5.2 ✅ (PR #82 — this PR's implementation), 5.4 pending. Five of
seven Asserted-only safety items now closed (claims 10/11 via 5.1;
claim 12 via 5.3; §8+§9 via 5.5; V1/V2/V4-partial/V6 via 5.2).

---

## 2026-05-28 — Wave 5.2 PRD filed (PRD-0015, design-only)

**PRD-0015 — Skill Content Safety Validator.** Filed to specify the
v1 design contract for `validate-skill-content.sh` (the Wave 5.2
validator under ADR-0017). Promotes OPP-0033 from `proposed` →
`exploring`.

**First PRD authored under §10.** PRD-0015's body includes a dedicated
`## §10 Claim Classification` block naming each load-bearing claim
being converted (C-V1, C-V2, C-V4, C-V6) plus claims explicitly NOT
converted plus Half-enforced fallback. This is the design-time
analog of §10's prior audit-time applications — first instance.

**Drift checks now in force:** the implementing PR for PRD-0015
must (a) ship the validator + adversarial-corpus fixtures + exemption
file format per FRs, (b) bump catalog count 12 → 13 at the 7
documented sites, (c) wire into all standard surfaces (CI, AGENTS.md
run-order, harness-governance SKILL.md, validators/README.md, root
README), (d) confirm the predict-clean absorption mechanism holds
(harness's own authored prose passes the v1 denylist scan from PR 1),
(e) include an "Implementation Reconciliation" section per the
Wave 5.1 precedent for any §10 classification deviations.

**Follow-up named:** update `platform/templates/product/prd.md` to
add an optional `## §10 Claim Classification` section so future
structural-enforcer PRDs inherit the discipline.

---

## 2026-05-28 — §10 shipped (operating-principles promotion)

**§10 "Classify Claims Before Enforcing Them" added to
`docs/operating-principles.md`.** Implements OPP-0037 — promotes the
[[claim-vs-enforcement-classification]] meta-pattern from
shared-observations to durable doctrine. Four cited instances
mirror §9's "First applied" structure.

**OPP-0037 status flipped `proposed` → `exploring` in same commit
per OPP's Risk 6 bias.** Disposition + Promotion populated.

**Drift checks now in force:** ADRs, PRDs, OPPs, and new
operating-principle entries authored after this point should
explicitly classify their load-bearing claims (Enforced /
Half-enforced / Asserted-only) during design. Wave 5.2 and 5.4 PRDs
should cite §10 explicitly and use its vocabulary. Refresh-3 (or
the next periodic doctrine audit) should run the §10 classification
across the framework's current claim surface and refresh the
Asserted-only follow-up queue.

**No new validator.** §10 is honor-code doctrine; the classification
is a reading-and-cataloguing discipline that fires during audit /
PRD-drafting work, not at CI time. No `validate-classification.sh`
shipped or planned — mechanizing the classification would surface
the §9 bundling anti-pattern the framework already warns against.

---

## 2026-05-28 — OPP-0037 filed (design-only)

**OPP-0037 — Classify-Before-Enforcing as Operating Principle.** Filed
to promote the [[claim-vs-enforcement-classification]] meta-pattern to
a new §10 operating principle. Four documented instances exceed the §9
three-instance bar by one.

**Design-only per §9.** The OPP captures the design contract; the
implementation (the §10 edit in `docs/operating-principles.md`) ships
in a follow-up PR. First exercise of §9 against a doctrine
*promotion*, not a new doctrine surface.

**Drift checks now in force:** the §10 promotion implementation PR
should land before Wave 5.2 or 5.4 begin, so those PRDs can cite §10
explicitly and use its classify-before-enforcing vocabulary. If
Wave 5.2/5.4 ship before §10 lands, expect re-articulation drift in
their distillation observations (the meta-pattern will be cited under
its observation slug instead of its principle number).

---

## 2026-05-28 — Wave 5.5 closed

**Wave 5.5 — OPP-0036 Knowledge-Redaction + CODEOWNERS.** Shipped the
12th validator (`validate-knowledge-redaction.sh`) plus CODEOWNERS
entries for `/docs/knowledge/` and `/docs/operating-principles.md`.
Closes safety-security-sweep §8 cross-pollination + §9 upstream-
propagation pathways (the four reverse-direction propagation paths
the cycle-end-distillation rule creates by design).

**WARN posture** is the v1 default — surfaces consumer-name hits in
new diff lines without failing CI. Reviewers eyeball in CI logs.
`--block` flag escalates to hard fail (v2 posture). The design
intentionally defers the corpus-stabilization decision: once
"legitimate citations" are well-understood, flip to default-block.

**Two consecutive waves shipped without a fixing commit.** Wave 5.3
established the no-fixing-commit precedent through OPP-0034 risk
prediction; Wave 5.5 extends it through WARN-posture design that
sidesteps existing-state break. Different mechanism, same outcome.
The convergence-signal trajectory now reads 6 → 4 → 0 → 0 fix-up
items per wave.

**Mid-sprint pattern crystallizing.** The `feedback-opp-to-
implementation-no-prd` workflow established in Wave 5.3 and repeated
in Wave 5.5 is now a documented project pattern: half-day-scoped OPPs
ship directly under the OPP design contract; PRD pass is skipped with
explicit rationale in the change-log.

**4 of 7 Asserted-only items now closed.** Wave 5.1 closed claims
10+11; Wave 5.3 closed claim 12; Wave 5.5 closes the §8+§9
cross-pollination cluster (adjacent to claim 13 but distinct). Three
remain in the original cluster: claim 13 (kernel-doctrine override),
15 (second-human Harness Ready), 16 (design-vs-implementation
split — has its own §9 codification path), 18 (module text in stripped
contexts — by-design honor-code).

**Next wave per ADR-0017 Wave 5 sequencing (5.1 → 5.3 → 5.5 → 5.2 →
5.4):** Wave 5.2 — `validate-skill-content.sh` (OPP-0033). Needs
adversarial-corpus test fixtures per OPP-0033 description. Larger
scope than 5.3/5.5 — likely 1–2 day implementation requiring PRD pass.
After 5.2: Wave 5.4 (SAST module, largest remaining Wave 5 item, 1–2
weeks).

Alternatively: pivot to Wave 3 / Wave 4 / Wave 6.1 for parallel-safe
work.

---

## 2026-05-28 — Wave 5.3 closed

**Wave 5.3 — OPP-0034 Sensitive-Paths Coverage.** Shipped the 11th
validator (`validate-sensitive-paths.sh`). Closes safety-security-sweep
§2 claim 12 (Asserted-only → Enforced). The framework's
`sensitivePaths` field — previously documentary metadata read by zero
validators — is now structurally enforced: every declared pattern must
be overlapped by at least one companion-rule `triggerPaths` regex on
some active module.

**No fixing commit needed** (first Wave 5 implementation to ship without
one). OPP-0034 Risk 3 predicted the harness's own state would pass on
first run; the prediction held. All 11 active sensitive-path patterns
are covered. This is its own signal that the framework's structural
enforcement is converging — the gap-naming work of Wave 1 + 2a + 2b +
5.1 created the conditions for Wave 5.3 to be a pure
asserted-to-enforced conversion without remediation work.

Drive-by alignment: Wave 5.1's `validate-trust-tier.sh` was missing
from the root README validators table. Added in this PR alongside the
new `validate-sensitive-paths.sh` row.

**Two of seven Asserted-only items now closed** — claims 10 + 11
(Wave 5.1) + claim 12 (Wave 5.3). Five remain: 13 (kernel-doctrine
override), 15 (second-human Harness Ready), 16 (design-vs-implementation
split), 18 (module text in stripped contexts; by-design honor-code).
Of those, claim 16 has its own §9 codification path (the Wave 2a + 2b +
5.1 distillation observations already document promotion candidacy).

**Next wave per ADR-0017 Wave 5 sequencing (5.1 → 5.3 → 5.5 → 5.2 →
5.4):** Wave 5.5 — `validate-knowledge-redaction.sh` + CODEOWNERS on
`docs/knowledge/` (OPP-0036). Small scope; pairs with the §8/§9 cross-
pollination + reverse-leakage findings. Then 5.2 (content-safety
scanner; needs adversarial corpus) and 5.4 (SAST module; 1–2 weeks,
largest remaining Wave 5 item).

Alternatively: pivot to Wave 3 / Wave 4 / Wave 6.1 for parallel-safe
work.

---

## 2026-05-27 — Wave 5.1 closed

**Wave 5.1 — PRD-0006 Trust-Tier Enforcement.** Implemented per
PRD-0006 and ADR-0017. Closes safety-security-sweep §2 Asserted-only claims 10–11
(no self-elevation; tier-ceiling fixed) — the framework's centerpiece
safety contract now converts honor-code to PR-boundary code-check.

**What shipped:** 10th validator (`validate-trust-tier.sh`); additive
`tier` + `maxTier` schema fields on `module.yaml`; explicit tier
declarations on all 9 active modules (dogfood); CI wiring (harness +
consumer templates); `harness-governance` SKILL.md updates;
trust-model.md "Partial Machine Enforcement (v1)" section rewrite;
threat-model A5 mitigation update.

**Implementation reconciliation:** PRD-0006 FR-003 (strict
"declared >= inferred") conflicted with FR-005 ("kernel/base — Tier 0")
because kernel's `sensitivePaths` infer tier 5 per the FR-002 table.
Maintainer direction (in-session AskUserQuestion): adopt strict
interpretation, reinterpret FR-005's "Tier 0" as describing the
doctrine surface while declared tier reflects the governance surface.
Cascading deviations from FR-005: kernel declared 5 + rationale;
agents bumped maxTier 3/4 → 5; criticality check relaxed for
`maturity: platform` projects. All captured as a substantive
distillation observation building on the Wave 2a + 2b observation
chain (third [[claim-vs-enforcement-classification]] instance —
empirical, not transcribed — fitting the §9 three-instance
generalizability bar).

**Next wave per roadmap §8 (Wave 5 sequencing per ADR-0017):**
Wave 5.3 — `validate-sensitive-paths.sh` (OPP-0034, half-day work,
smallest of the remaining Wave 5 items). Then 5.5 (knowledge-redaction),
5.2 (content-safety), 5.4 (SAST module).

Alternatively: Wave 3 / Wave 4 / Wave 6.1 are all parallel-safe with
Wave 5 progression.

---

## 2026-05-27 — Wave 2b closed

**Wave 2b — ADR-0017 (Safety Hardening Roadmap) + 4 new OPPs.** Authored
the safety-roadmap decision record adopting the five-priority order from
`safety-security-sweep.md` §16. Filed 4 new OPPs (0033 content-safety,
0034 sensitive-paths overlap, 0035 SAST module, 0036 knowledge-redaction)
as the §16 "OPP queue." Sequenced Wave 5 implementation 5.1 → 5.3 → 5.5
→ 5.2 → 5.4 for amortized risk per ADR-0017's architectural commitments.

Second ADR-level application of operating principle §9 (Split Design
from Implementation), following ADR-0016. The pattern is now codified
across two ADRs in one sprint: the multi-PR ADR records the design
contract (priority order + OPP queue), individual Wave-5/6 PRs ship the
enforcement.

Catalog propagation per Wave 1 validator: ADR-0017 row + 4 OPP rows in
`docs/README.md` (enforced); 4 entries in `candidates.md` under new
"Safety hardening" cluster (validator-enforced). Manual SUMMARY.md
drift close (continuing the Wave 2a interim pattern until Wave 6's
validator extension): ADR-0017 + 4 OPPs added to SUMMARY.md ADR + OPP
sections.

**Together Wave 2a + Wave 2b unblock the multi-PR Waves 5 and 6.**
Both ADRs are now in place as companion-rule shelter. Wave 5 (safety
hardening, 2–3 weeks, cited under ADR-0017) and Wave 6 (IA migration,
3–4 weeks, cited under ADR-0016) are parallel-safe and can proceed
independently.

**Next wave per roadmap §6:** Wave 3 (visual program) or Wave 4 (content
polish) — both parallel-safe with Wave 0 (which still has CI-config
items gated on direct human action). Both are smaller, multi-sub-PR
content tracks. Alternatively, begin Wave 5.1 (PRD-0006 trust-tier
enforcement, already drafted) as the first Wave 5 implementation PR.

---

## 2026-05-27 — Wave 2a closed

**Wave 2a — ADR-0016 (Documentation IA Phase 3–4 Target Structure).** Authored
the structural-IA decision record: adopt the 9-section target tree from
`ia-restructure-proposal.md`, supersede Phases 3–4 of ADR-0013, give Wave 6
the multi-PR companion-rule shelter ADR-0013 gave Phases 0–2. Uses operating
principle § 9 (Split Design from Implementation) — design at v1, five
implementation items explicitly deferred to Wave 6.

Drift handled in passing: PR #73 surfaced that `SUMMARY.md` is a canonical
list-completeness surface for ADRs (and the other entity types), but the
Wave 1 validator only checks `SUMMARY.md` for modules. ADR-0015 was missing.
Per the maintainer decision documented in `feedback_maintainer_parallel_prs.md`
memory, the validator extension itself is deferred to Wave 6 (which reshapes
`SUMMARY.md`'s structure wholesale); ADR-0015 + ADR-0016 manually added to
`SUMMARY.md` ADR section in this PR. Wave 1 validator continues to enforce
the `docs/README.md` ADR row automatically (caught + satisfied).

**Next wave per roadmap §5:** Wave 2b — ADR-0017 (Safety Hardening Roadmap).
Parallel-safe with this Wave 2a; the two ADRs do not block each other.
Together they unlock the multi-PR Waves 5 (safety hardening, cited under
ADR-0017) and 6 (IA migration, cited under ADR-0016).

---

## 2026-05-27 — Wave 1 closed

**Wave 1 — The unblock.** Shipped `validate-list-completeness.sh` (six checks
covering ADRs, PRDs, OPPs, compositions, template subdirectories, and profile
modules). Wired into CI validators job; bumped validator count 8→9 across all
asserted documentation sites; added `VALIDATOR_SCRIPTS` --help coverage for the
new script. Land-green fixing commit repaired three pre-existing index gaps
the validator surfaced on first run:

- ADR-0015 row added to `docs/README.md` (closes refresh-2 N1)
- 2 composition rows (`agentic-ui-saas.yaml`, `mcp-server-typescript.yaml`)
  added to `platform/compositions/README.md` (closes refresh-2 M-h)
- 3 template-subdir sections (`agentic-interface`, `ci`, `mcp`) added to
  `platform/templates/README.md` directory map (drift class caught for the
  first time — these subdirectories were never indexed; M-f's targeted scan
  did not enumerate by directory)

Closes refresh-2 finding M-j. The cross-cutting structural-enforcement gap
is now closed: future ADRs/PRDs/OPPs/compositions/templates/modules cannot
land on disk without their canonical index row, because CI will block.

**Next wave per roadmap §5:** Wave 2a (ADR-0016 — Documentation IA Phase 3-4
Target Structure) and Wave 2b (ADR-0017 — Safety Hardening Roadmap),
parallel-safe. Wave 1 is the prerequisite that gates Waves 5 and 6 (which
both cite the Wave 2 ADRs).
