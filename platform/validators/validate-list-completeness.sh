#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
#
# validate-list-completeness.sh — Assert every governance / catalog entity on
# disk has a corresponding row in its canonical index file.
#
# Why this exists:
#   Hand-maintained lists drift: a new ADR is filed but the docs/README.md ADR
#   table is not updated; a new composition lands but its row in
#   compositions/README.md is forgotten. Each occurrence is the same defect
#   class — "an entity exists on disk but no list-of-entities surface knows
#   about it" — and the audit of 2026-05-27 (refresh #2) recorded the class
#   reproducing within 48 hours of a sibling fix.
#
#   This validator closes that defect class by asserting, for each entity
#   directory, that every member is referenced by the right index surface.
#   When a new ADR is filed without a README row, CI fails immediately with a
#   concrete "missing row for ADR-NNNN" message — turning honor-code list
#   maintenance into code-checked list maintenance.
#
#   Roadmap citation: documentation-audit-2026-05-27/execution-roadmap.md §4
#   ("Wave 1 — The unblock"). Closes refresh-2.md finding M-j and prevents
#   the recurring N1-class drift.
#
# Usage:
#   validate-list-completeness.sh [<project-root>]
#
# Behavior:
#   For each check (see CHECKS below), the validator discovers a set of
#   entities on disk and asserts each entity is referenced in its canonical
#   index file(s). When an index file is absent (e.g., a consumer project has
#   no docs/adr/ tree), the corresponding entity discovery yields zero
#   matches and the check is a no-op — naturally consumer-safe.
#
# Checks:
#   1. ADRs            docs/adr/ADR-NNNN-*.md           → docs/README.md
#                                                        + SUMMARY.md (nav)
#   2. PRDs            docs/requirements/PRD-NNNN-*.md  → docs/README.md
#                                                        + SUMMARY.md (nav)
#   3. OPPs            docs/opportunities/OPP-NNNN-*.md → docs/README.md
#                                                        + docs/opportunities/candidates.md
#                                                        + SUMMARY.md (nav)
#   4. Compositions    platform/compositions/*.yaml     → platform/compositions/README.md
#                                                        + README.md (root)
#   5. Template dirs   platform/templates/<subdir>/     → platform/templates/README.md
#   6. Profile modules platform/profiles/**/module.yaml → SUMMARY.md
#   7. Agent modules   platform/agents/*/module.yaml    → SUMMARY.md
#   8. Module catalog  platform/profiles/**/module.yaml → platform/skills/harness-onboarding/SKILL.md
#   9. Discovery matrix platform/profiles/**/module.yaml → platform/workflow/discovery-to-composition.md
#  10. README table    platform/profiles/**/module.yaml → README.md Module System table (leaf)
#  11. Active modules   harness.manifest.yaml modules:   → HARNESS.md Active Modules (active⇒listed)
#  12. Active modules   HARNESS.md Active Modules table  → harness.manifest.yaml (listed⇒active)
#  13. Skills           platform/skills/<name>/SKILL.md  → SUMMARY.md + README.md (link target)
#                                                        + AGENTS.md + CLAUDE.md (list item)
#                                                        + platform/workflow/skills-and-agents.md (table row)
#                                                        + platform/README.md (tree comment)
#  14. Agent modules    platform/agents/*/module.yaml    → README.md Module System table (Agents row)
#                                                        + platform/skills/harness-onboarding/SKILL.md (catalog cell)
#  15. Validators       platform/validators/validate-*.sh → README.md + platform/validators/README.md (table row)
#                                                        + SUMMARY.md (link)
#  16. Run chains       .github/workflows/harness.yml    ⇄ AGENTS.md "Build and Test" block
#                       platform/templates/ci/github-actions.yml ⇄ platform/templates/ci/gitlab-ci.yml
#                       (both directions, order ignored: the first pair by the set run
#                       against the repository, the second by count per validator)
#
# ADR/PRD/OPP → SUMMARY.md nav is anchored on the record's link-target PATH
# (docs/<dir>/<filename>), NOT the bare record id: SUMMARY module descriptions
# cite records in prose (e.g. "(PRD-0014)"), so a bare-id grep would match a
# prose mention and pass with the nav row deleted. The relative path appears
# only in the nav row's link target — one occurrence per record. Per OPP-0055.
#
# Checks 8–12 (OPP-0067 / 0068 / 0069) reconcile the module-catalog mirror the
# CLAUDE.md propagation reflex names across five surfaces. Each anchors on the
# token UNIQUE TO THE ENUMERATION (never a whole-file substring — OPP-0055 /
# OPP-0071): a prose sentence or an in-row cross-reference ("composes with
# `slug`") must not stand in for the capability-bearing catalog row.
#   8–9 (OPP-0067, hardened by OPP-0071): the "<category>/<name>" slug must
#   appear as the first backtick-bounded token of a table CELL — preceded by a
#   cell boundary `|` or a `+` multi-module separator — in the onboarding
#   catalog (which forbids selecting an unlisted module) and the
#   discovery→composition matrix (the two surfaces PR #232 hand-fixed an
#   8-module lag in). Cell-anchored, not row-leading, because the discovery
#   rubric lists modules in the answer column (sometimes `+`-joined).
#   10 (OPP-0068): the README Module System table lists modules by LEAF name in
#   category rows — backtick-bounded leaf anchor, leaves disk-verified unique,
#   scoped to the family-row block, skipped if that block is absent.
#   11–12 (OPP-0068 / 0069, hardened by OPP-0071): HARNESS.md Active Modules is
#   manifest-RELATIVE (a subset), reconciled as a BIDIRECTIONAL set-equality
#   over ONE extracted set — the module-column cells of the Active Modules
#   table (field 3 under -F'|', backtick-filtered). Check 11 asserts every
#   manifest-active module is a table cell (active⇒listed) by EXACT value
#   match — so `base` no longer masks via `kernel/base` or a path mention;
#   check 12 asserts every table cell is manifest-active (listed⇒active,
#   catching a stale row for a deactivated module). If no module-column cell
#   parses (a differently-shaped consumer HARNESS.md), 11–12 skip rather than
#   false-fail. Checks 8–10 are platform-only (consumer no-op); checks 11–12
#   run for consumers too (they have a manifest + a HARNESS.md).
#
# Exit codes:
#   0  every discovered entity is referenced in its canonical index file(s),
#      and each pair of run chains agrees
#   1  one or more entities are unreferenced, or a run-chain pair differs
#   2  usage error (bad project-root, etc.)

set -euo pipefail

# ----------------------------------------------------------------------
# Help
# ----------------------------------------------------------------------

case "${1:-}" in
  -h|--help)
    cat <<'USAGE'
validate-list-completeness.sh — Assert every catalog entity has its index row.

Usage:
  validate-list-completeness.sh [<project-root>]

Arguments:
  project-root  Path to scan (optional; default: current working directory).
                Must be the auto-harness repo or a checkout with the same
                docs/ + platform/ + SUMMARY.md layout. When run against a
                consumer project that omits a given entity directory (e.g.,
                no docs/adr/), the corresponding check is a no-op.

Behavior:
  For each of sixteen checks (ADRs, PRDs, OPPs, compositions, template
  subdirectories, profile modules, agent modules, module catalog, discovery
  matrix, README table, HARNESS.md active-module parity in both directions,
  the skill lists, the agent-module lists, the validator lists, and run-chain
  parity), discovers the entity set and asserts each entity is referenced
  in its canonical index file(s). Run-chain parity instead compares two lists
  of invoked validators with each other, in both directions, ignoring order.

  Index file definitions:
    ADRs   → docs/README.md + SUMMARY.md (nav)
    PRDs   → docs/README.md + SUMMARY.md (nav)
    OPPs   → docs/README.md + docs/opportunities/candidates.md + SUMMARY.md (nav)
    Compositions → platform/compositions/README.md + README.md
    Templates    → platform/templates/README.md
    Profile modules → SUMMARY.md
    Agent modules   → SUMMARY.md
    Module catalog  → platform/skills/harness-onboarding/SKILL.md (slug)
    Discovery matrix → platform/workflow/discovery-to-composition.md (slug)
    README table    → README.md Module System table (leaf, table-scoped)
    Active modules  → HARNESS.md ⇄ manifest (bidirectional set-equality)
    Run chains      → two pairs. A validator counts only when a line runs it
                      with bash; a comment or a prose mention does not.
      - .github/workflows/harness.yml ⇄ AGENTS.md "Build and Test" block: the
        same set of validators run against the repository (first argument
        absent, `.`, or harness.manifest.yaml; loops over samples and
        compositions do not count). Checked only in the auto-harness
        repository (project id development-harness-framework), where a missing
        file, heading, or block fails.
      - the two templates under platform/templates/ci/: each validator run the
        same number of times. A template that runs none fails.

  For the ADR/PRD/OPP nav rows only: when there is no SUMMARY.md at the
  project root and docs/SUMMARY.md exists, that file is read instead, and the
  link targets are expected relative to docs/ (adr/<filename>). The match is
  a fixed-string search for that relative path, so ./adr/<filename> and
  docs/adr/<filename> also satisfy it. A root SUMMARY.md always takes
  precedence.

  The ADR/PRD/OPP → SUMMARY.md nav assertion is anchored on the record's
  link-target path (docs/<dir>/<filename>), which appears only in the nav
  row — never on the bare record id, which SUMMARY descriptions also cite in
  prose (a bare-id grep would pass with the nav row deleted). Per OPP-0055.

Exit codes:
  0  every entity has its canonical index row and the run-chain pairs match
  1  one or more entities are unreferenced, or a run-chain pair differs (drift)
  2  usage error
USAGE
    exit 0
    ;;
esac

PROJECT_ROOT="${1:-$(pwd)}"

if [[ ! -d "$PROJECT_ROOT" ]]; then
  echo "✗ Project root not a directory: $PROJECT_ROOT" >&2
  exit 2
fi

cd "$PROJECT_ROOT"

# ----------------------------------------------------------------------
# Assert helper
# ----------------------------------------------------------------------

violations=0
checks_run=0

# Where the record navigation lives (OPP-0063 F1). A project that publishes its
# docs from docs/ keeps its table of contents at docs/SUMMARY.md, with links
# written relative to docs/. Read the root SUMMARY.md when it exists; fall back
# to docs/SUMMARY.md only when the root one is absent. In the fallback the
# link-target anchor drops its leading "docs/". Only checks 1-3 (ADR/PRD/OPP
# navigation) use this; the module, skill and validator checks describe the
# harness's own root SUMMARY.md and are unchanged.
NAV_FILE="SUMMARY.md"
NAV_STRIP=""
if [[ ! -f SUMMARY.md && -f docs/SUMMARY.md ]]; then
  NAV_FILE="docs/SUMMARY.md"
  NAV_STRIP="docs/"
fi
bt='`'   # a literal backtick, for grep -E patterns (avoids backtick-in-"" command substitution)

# assert_contains FILE TOKEN HUMAN_ID LABEL
#   Greps FILE for the fixed-string TOKEN. On miss, increments `violations`
#   and prints a structured stderr line. When FILE itself does not exist,
#   prints a single index-missing error per call site.
assert_contains() {
  local file="$1" token="$2" human_id="$3" label="$4"
  if [[ ! -f "$file" ]]; then
    echo "✗ $label: index file missing: $file" >&2
    violations=$((violations + 1))
    return
  fi
  if ! grep -qF -- "$token" "$file"; then
    echo "✗ $file: missing $label row for $human_id" >&2
    violations=$((violations + 1))
  fi
}

# assert_cell_listed FILE SLUG LABEL
#   Passes when SLUG appears as the first backtick-bounded token of a table
#   cell — preceded by a cell boundary `|` or a `+` multi-module separator,
#   then optional whitespace, then `` `SLUG` ``. This anchors on the
#   ENUMERATION (a structured table listing), never a prose sentence or an
#   in-cell cross-reference ("composes with `SLUG`"), closing the
#   OPP-0055 / OPP-0071 prose-masking false-negative that an unanchored
#   whole-file grep (assert_contains) allows: the capability-bearing catalog
#   row must be present, not merely the slug somewhere in the file. SLUG is a
#   `<category>/<name>` path (only `[a-z0-9-/]`, no regex metacharacters), so
#   it is injected into the ERE pattern verbatim. Used by checks 8 and 9.
assert_cell_listed() {
  local file="$1" slug="$2" label="$3"
  if [[ ! -f "$file" ]]; then
    echo "✗ $label: index file missing: $file" >&2
    violations=$((violations + 1))
    return
  fi
  if ! grep -qE "(\||\+)[[:space:]]*${bt}${slug}${bt}" "$file"; then
    echo "✗ $file: missing $label row for $slug (slug must be a table-cell listing, not a prose mention)" >&2
    violations=$((violations + 1))
  fi
}

# ----------------------------------------------------------------------
# Check 1 — ADRs → docs/README.md
# ----------------------------------------------------------------------

if [[ -d docs/adr ]]; then
  for adr in docs/adr/ADR-*.md; do
    [[ -e "$adr" ]] || continue
    base="$(basename "$adr" .md)"
    # Token: "ADR-NNNN" prefix (first 8 chars of the basename). Robust because
    # the README table either links to the file (link target contains the
    # token) or names the ADR by number — either form satisfies.
    id="${base:0:8}"
    checks_run=$((checks_run + 1))
    assert_contains "docs/README.md" "$id" "$id" "ADR"
    # SUMMARY nav row — anchored on the link-target path (unique to the nav row).
    checks_run=$((checks_run + 1))
    assert_contains "$NAV_FILE" "${adr#"$NAV_STRIP"}" "$id" "ADR nav"
  done
fi

# ----------------------------------------------------------------------
# Check 2 — PRDs → docs/README.md
# ----------------------------------------------------------------------

if [[ -d docs/requirements ]]; then
  for prd in docs/requirements/PRD-*.md; do
    [[ -e "$prd" ]] || continue
    base="$(basename "$prd" .md)"
    id="${base:0:8}"
    checks_run=$((checks_run + 1))
    assert_contains "docs/README.md" "$id" "$id" "PRD"
    # SUMMARY nav row — anchored on the link-target path (unique to the nav row).
    checks_run=$((checks_run + 1))
    assert_contains "$NAV_FILE" "${prd#"$NAV_STRIP"}" "$id" "PRD nav"
  done
fi

# ----------------------------------------------------------------------
# Check 3 — OPPs → docs/README.md + docs/opportunities/candidates.md
# ----------------------------------------------------------------------

if [[ -d docs/opportunities ]]; then
  for opp in docs/opportunities/OPP-*.md; do
    [[ -e "$opp" ]] || continue
    base="$(basename "$opp" .md)"
    id="${base:0:8}"
    checks_run=$((checks_run + 1))
    assert_contains "docs/README.md" "$id" "$id" "OPP table"
    # candidates.md may reference the OPP in a cluster row OR a "retired"
    # footnote — either form contains the OPP-NNNN token, so a fixed-string
    # grep satisfies both shapes.
    checks_run=$((checks_run + 1))
    assert_contains "docs/opportunities/candidates.md" "$id" "$id" "OPP candidates"
    # SUMMARY nav row — anchored on the link-target path (unique to the nav row).
    checks_run=$((checks_run + 1))
    assert_contains "$NAV_FILE" "${opp#"$NAV_STRIP"}" "$id" "OPP nav"
  done
fi

# ----------------------------------------------------------------------
# Check 4 — Compositions → compositions/README.md + root README.md
# ----------------------------------------------------------------------

if [[ -d platform/compositions ]]; then
  for comp in platform/compositions/*.yaml; do
    [[ -e "$comp" ]] || continue
    name="$(basename "$comp")"
    checks_run=$((checks_run + 1))
    assert_contains "platform/compositions/README.md" "$name" "$name" "composition (compositions/README)"
    checks_run=$((checks_run + 1))
    assert_contains "README.md" "$name" "$name" "composition (root README)"
  done
fi

# ----------------------------------------------------------------------
# Check 5 — Template subdirectories → platform/templates/README.md
# ----------------------------------------------------------------------

if [[ -d platform/templates ]]; then
  for sub in platform/templates/*/; do
    [[ -d "$sub" ]] || continue
    # Token: "templates/<subdir>/" — matches the path form used in the
    # directory-map tables (e.g., `templates/discovery/intake-questionnaire.md`).
    name="$(basename "$sub")"
    token="templates/$name/"
    checks_run=$((checks_run + 1))
    assert_contains "platform/templates/README.md" "$token" "$name/" "template subdirectory"
  done
fi

# ----------------------------------------------------------------------
# Check 6 — Profile modules → SUMMARY.md
# ----------------------------------------------------------------------

if [[ -d platform/profiles ]]; then
  while IFS= read -r mod; do
    # Strip leading "platform/" + trailing "/module.yaml" to get
    # "profiles/<family>/<slug>/" — the fragment that appears in
    # SUMMARY.md's module-library link targets.
    rel="${mod#platform/}"
    dir="${rel%/module.yaml}/"
    family_slug="$dir"
    checks_run=$((checks_run + 1))
    # Anchor on the README link target: a bare path also appears in OPP prose.
    assert_contains "SUMMARY.md" "](platform/${dir}README.md)" "$family_slug" "profile module"
  done < <(find platform/profiles -name module.yaml | sort)
fi

# ----------------------------------------------------------------------
# Check 7 — Agent modules → SUMMARY.md
# ----------------------------------------------------------------------

if [[ -d platform/agents ]]; then
  while IFS= read -r mod; do
    rel="${mod#platform/}"
    dir="${rel%/module.yaml}/"
    checks_run=$((checks_run + 1))
    # Anchor on the README link target: a bare path also appears in OPP prose.
    assert_contains "SUMMARY.md" "](platform/${dir}README.md)" "$dir" "agent module"
  done < <(find platform/agents -mindepth 2 -maxdepth 2 -name module.yaml | sort)
fi

# ----------------------------------------------------------------------
# Check 8 — Profile modules → harness-onboarding catalog (OPP-0067)
# ----------------------------------------------------------------------
# The onboarding skill's module catalog forbids an onboarding agent from
# selecting a module not listed in it, so a missing row makes a shipped
# module unselectable (capability-suppressing, not cosmetic). Anchor on the
# "<category>/<name>" slug as the first backtick-bounded cell of a catalog
# table ROW (every module is listed as a row-leading cell), not a whole-file
# substring — so a prose mention or an in-row cross-reference
# ("composes with `slug`") can't mask a deleted catalog row (OPP-0071).
# Platform-only file → guarded on existence (consumer no-op).
onboarding_catalog="platform/skills/harness-onboarding/SKILL.md"
if [[ -d platform/profiles && -f "$onboarding_catalog" ]]; then
  while IFS= read -r mod; do
    rel="${mod#platform/}"            # profiles/<category>/<name>/module.yaml
    slug="${rel#profiles/}"           # <category>/<name>/module.yaml
    slug="${slug%/module.yaml}"       # <category>/<name>
    checks_run=$((checks_run + 1))
    assert_cell_listed "$onboarding_catalog" "$slug" "module catalog"
  done < <(find platform/profiles -name module.yaml | sort)
fi

# ----------------------------------------------------------------------
# Check 9 — Profile modules → discovery→composition matrix (OPP-0067)
# ----------------------------------------------------------------------
# Same cell-listing anchor as check 8: the discovery rubric lists each module
# as a backtick-bounded token in the "pick this" answer column (first in the
# cell, or after a `+` multi-module separator). Anchoring on the cell boundary
# rejects an in-cell cross-reference ("(composes with `slug`)") that an
# unanchored grep would accept (OPP-0071).
discovery_matrix="platform/workflow/discovery-to-composition.md"
if [[ -d platform/profiles && -f "$discovery_matrix" ]]; then
  while IFS= read -r mod; do
    rel="${mod#platform/}"
    slug="${rel#profiles/}"
    slug="${slug%/module.yaml}"
    checks_run=$((checks_run + 1))
    assert_cell_listed "$discovery_matrix" "$slug" "discovery matrix"
  done < <(find platform/profiles -name module.yaml | sort)
fi

# ----------------------------------------------------------------------
# Check 10 — Profile modules → README Module System table (OPP-0068)
# ----------------------------------------------------------------------
# The README table lists modules by LEAF name inside category-grouped rows
# (`| **Family** | purpose | `leaf`, `leaf`, ... |`). Anchor on the
# backtick-bounded leaf (leaf names are unique across the 54 profile modules,
# and the backticks prevent substring/prose false-matches). The search is
# scoped to the family-row block, not the whole README; if that block is
# absent (a copy-mode consumer whose README has a different shape), the check
# degrades to a skip rather than false-failing every module — consistent with
# the "absent index → no-op" contract.
if [[ -d platform/profiles && -f README.md ]]; then
  module_table_block="$(grep -E '^\| \*\*(Core|Stacks|Architectures|Data|Delivery|Management|Domains|Agents)\*\*' README.md || true)"
  if [[ -n "$module_table_block" ]]; then
    while IFS= read -r mod; do
      rel="${mod#platform/}"
      slug="${rel#profiles/}"; slug="${slug%/module.yaml}"   # <category>/<name>
      leaf="${slug##*/}"
      checks_run=$((checks_run + 1))
      if ! grep -qF -- "\`$leaf\`" <<<"$module_table_block"; then
        echo "✗ README.md: missing Module System table entry for $slug (leaf \`$leaf\`)" >&2
        violations=$((violations + 1))
      fi
    done < <(find platform/profiles -name module.yaml | sort)
  fi
fi

# ----------------------------------------------------------------------
# Check 11 — Manifest-active modules → HARNESS.md Active Modules (OPP-0068)
# ----------------------------------------------------------------------
# Manifest-relative parity (the inverse of checks 8-10): every module declared
# active in harness.manifest.yaml's `modules:` block must be reflected in
# HARNESS.md's active-module source-of-truth doc. Unlike the platform-only
# catalog checks, this runs for consumers too (they have a manifest + a
# HARNESS.md). Dependency-free manifest extraction (the `modules:` block is a
# flat `family: [- name]` structure). Guarded on the `## Active Modules`
# section being present (skip if absent → consumer-safe).
manifest_file="harness.manifest.yaml"
if [[ -f "$manifest_file" && -f HARNESS.md ]] && grep -qE '^#+[[:space:]]+Active Modules' HARNESS.md; then
  # Active set, extracted once from the flat `modules:` block.
  manifest_active="$(awk '
      /^modules:/            { inblk=1; next }
      inblk && /^[A-Za-z]/   { inblk=0 }
      inblk && /^[[:space:]]*-[[:space:]]/ {
          sub(/^[[:space:]]*-[[:space:]]*/, "");
          sub(/[[:space:]]*#.*$/, "");
          sub(/[[:space:]]+$/, "");
          print
      }
    ' "$manifest_file" | sort -u)"

  # Modules LISTED in the HARNESS.md Active Modules table — extracted ONCE from
  # the module COLUMN (field 3 under `-F'|'`, since the leading pipe makes
  # field 1 empty), filtered to rows whose module column contains a backtick,
  # which skips the header and separator rows and ignores the purpose column's
  # incidental backticks (e.g. `docs/knowledge/`). The section runs from the
  # `Active Modules` heading to the next heading or horizontal rule. Shared by
  # checks 11 and 12 so the pair is a set-equality over ONE extracted set.
  harness_listed="$(awk '
      /^#+[[:space:]]+Active Modules/                       { inblk=1; next }
      inblk && (/^#+[[:space:]]/ || /^---[[:space:]]*$/)    { inblk=0 }
      inblk && /^\|/                                        { print }
    ' HARNESS.md | awk -F'|' '$3 ~ /`/ { col=$3; gsub(/[` ]/, "", col); print col }' | sort -u)"

  # Consumer-safety / shape-robustness: if the Active Modules section exists but
  # no module-column cell was extracted (a consumer whose HARNESS.md uses a
  # different table shape), degrade to a skip rather than false-failing every
  # active module — consistent with check 10's absent-block skip. The harness's
  # own HARNESS.md parses, so its CI runs both directions live.
  if [[ -n "$harness_listed" ]]; then
    # Check 11 (forward, active ⇒ listed): every manifest-active module is a row
    # in the HARNESS.md table — EXACT whole-value match against the extracted
    # module column, never a substring of the whole doc. This closes the
    # OPP-0071 mask where `base` matched inside `kernel/base` or a
    # `platform/core/kernel/base/` path mention (unanchored assert_contains).
    while IFS= read -r active_mod; do
      [[ -n "$active_mod" ]] || continue
      checks_run=$((checks_run + 1))
      if ! grep -qxF -- "$active_mod" <<<"$harness_listed"; then
        echo "✗ HARNESS.md: active module \`$active_mod\` (in $manifest_file) is not listed in the Active Modules table (active ⇒ listed)" >&2
        violations=$((violations + 1))
      fi
    done <<<"$manifest_active"

    # Check 12 (reverse, listed ⇒ active, OPP-0069): every module LISTED in the
    # HARNESS.md Active Modules table must be active in the manifest — the other
    # half of the set-equality, so a module deactivated in the manifest but left
    # in the doc can't silently overstate active governance.
    while IFS= read -r listed_mod; do
      [[ -n "$listed_mod" ]] || continue
      checks_run=$((checks_run + 1))
      if ! grep -qxF -- "$listed_mod" <<<"$manifest_active"; then
        echo "✗ HARNESS.md: Active Modules lists \`$listed_mod\` but it is not active in $manifest_file (stale row / listed ⇒ active)" >&2
        violations=$((violations + 1))
      fi
    done <<<"$harness_listed"
  fi
fi

# ----------------------------------------------------------------------
# Check 13 — Skills → the six files that list them
# ----------------------------------------------------------------------
#
# A skill an agent is never told about is a skill that never loads, and each of
# these files is read by a different audience: AGENTS.md and CLAUDE.md by
# assistants, the README and SUMMARY by people, the workflow guide by both.
# Found 2026-12-22 by deleting a skill's row from each file in turn: no
# validator noticed any of the six.
#
# Each surface is anchored on the row's own shape, not a bare name, so a
# mention in prose or as part of a longer skill name does not satisfy it.
# Platform-only: a consumer project has no platform/skills/ at its root, and
# each surface is skipped when its file is absent.

assert_skill_row() {
  local file="$1" pattern="$2" skill="$3" shape="$4"
  [[ -f "$file" ]] || return 0
  checks_run=$((checks_run + 1))
  if ! grep -qE -- "$pattern" "$file"; then
    echo "✗ $file: missing skill row for $skill (expected $shape)" >&2
    violations=$((violations + 1))
  fi
}

if [[ -d platform/skills ]]; then
  while IFS= read -r skill_md; do
    skill="$(basename "$(dirname "$skill_md")")"
    # Skill names are lowercase letters, digits, and hyphens. Escape a dot
    # anyway, so a name can never act as a wildcard in the patterns below.
    s="${skill//./\\.}"
    assert_skill_row "SUMMARY.md" "\\]\\(platform/skills/${s}/SKILL\\.md\\)" "$skill" "a link to its SKILL.md"
    assert_skill_row "README.md" "\\]\\(platform/skills/${s}/SKILL\\.md\\)" "$skill" "a link to its SKILL.md"
    assert_skill_row "AGENTS.md" "^- \`${s}\`" "$skill" "a list item starting with the backticked name"
    assert_skill_row "CLAUDE.md" "^- \\*\\*\`${s}\`\\*\\*" "$skill" "a list item starting with the bold backticked name"
    assert_skill_row "platform/workflow/skills-and-agents.md" "^\\| \`${s}\` \\|" "$skill" "a table row starting with the backticked name"
    assert_skill_row "platform/README.md" "Agent Skills:.*[ ,:]${s}(,|\$)" "$skill" "the name in the skills tree comment"
  done < <(find platform/skills -mindepth 2 -maxdepth 2 -name SKILL.md | sort)
fi

# ----------------------------------------------------------------------
# Check 14 — Agent modules → README Module System table + onboarding catalog
# ----------------------------------------------------------------------
#
# Checks 8 and 10 cover profile modules only. An agent module missing from the
# onboarding catalog is one an onboarding assistant may never select, and one
# missing from the README table is one a reader does not know exists. Found
# 2026-12-22 by deleting an agent module's entry from each: nothing failed.
#
# README: the module's id must be backticked in the **Agents** row itself, so
# the same word in another family's row does not count. Skipped when the README
# has no family-row block at all (a consumer's README), as check 10 is.

if [[ -d platform/agents ]]; then
  agents_row=""
  family_block=""
  if [[ -f README.md ]]; then
    family_block="$(grep -E '^\| \*\*(Core|Stacks|Architectures|Data|Delivery|Management|Domains|Agents)\*\*' README.md || true)"
    agents_row="$(grep -E '^\| \*\*Agents\*\*' README.md || true)"
  fi
  while IFS= read -r mod; do
    agent="$(basename "$(dirname "$mod")")"
    if [[ -n "$family_block" ]]; then
      checks_run=$((checks_run + 1))
      if ! grep -qF -- "\`$agent\`" <<<"$agents_row"; then
        echo "✗ README.md: missing Module System table entry for agents/$agent (expected \`$agent\` in the Agents row)" >&2
        violations=$((violations + 1))
      fi
    fi
    if [[ -f "$onboarding_catalog" ]]; then
      checks_run=$((checks_run + 1))
      assert_cell_listed "$onboarding_catalog" "agents/$agent" "module catalog"
    fi
  done < <(find platform/agents -mindepth 2 -maxdepth 2 -name module.yaml | sort)
fi

# ----------------------------------------------------------------------
# Check 15 — Validators → the three files that list them
# ----------------------------------------------------------------------
#
# A validator nobody can find is a validator nobody runs. Found 2026-12-22:
# one validator had been missing from the root README's table for months.
# Each surface is anchored on a row or link for that exact script name.
# Whether CI runs a validator is deliberately NOT checked: some are exercised
# only through fixtures because this repository does not activate their module.

assert_validator_row() {
  local file="$1" pattern="$2" script="$3" shape="$4"
  [[ -f "$file" ]] || return 0
  checks_run=$((checks_run + 1))
  if ! grep -qE -- "$pattern" "$file"; then
    echo "✗ $file: missing validator row for $script (expected $shape)" >&2
    violations=$((violations + 1))
  fi
}

if [[ -d platform/validators ]]; then
  while IFS= read -r script_path; do
    script="$(basename "$script_path")"
    s="${script//./\\.}"
    assert_validator_row "README.md" "^\\| \`${s}\` \\|" "$script" "a table row starting with the backticked name"
    assert_validator_row "platform/validators/README.md" "^\\| \`${s}\` \\|" "$script" "a table row starting with the backticked name"
    assert_validator_row "SUMMARY.md" "\\]\\(platform/validators/${s}\\)" "$script" "a link to the script"
  done < <(find platform/validators -maxdepth 1 -name 'validate-*.sh' | sort)
fi

# ----------------------------------------------------------------------
# Check 16 — Run chains that are meant to name the same validators
# ----------------------------------------------------------------------
#
# Two pairs are meant to run the same validators: this repository's CI workflow
# and the AGENTS.md "Build and Test" block, and the two consumer CI templates.
# Each drifted while nothing compared them (corrected by hand on 2026-12-30).
# Other run-chain lists are deliberately partial and are not checked. Order is
# never compared.
#
# INVOCATION: a line that, from its start, reads: optional YAML `- `, optional
# `run: `, optional `if ` and `! `, then `bash <path>validate-<name>.sh`, with
# the name ending there (quote, space, `;|&>`, or end of line). Lines continued
# with a trailing `\` are joined first.
#
# REPOSITORY-LEVEL INVOCATION (pair a): an invocation whose first argument,
# after any `--flag`, is absent, `.`, or `harness.manifest.yaml`. The workflow
# also runs some validators over each sample project and composition, passing
# a variable ("$sample/harness.manifest.yaml", "$c"). Those lines must not
# stand in for the run against the repository itself. A validator counts for
# pair (a) if it has at least one repository-level invocation.
#
# Pair (b) compares how many times each template invokes each name, with any
# argument, so a second job that runs a validator cannot cover for the first.
#
# LIMITS. Not counted: comments, prose, a `[ -f ... ]` file test, a script run
# after `&&`, behind a VAR=value prefix or without `bash`, and (pair a) a
# repository run written with any other first argument, such as "$MANIFEST".
# An uncounted line shows up as a difference only when the other side counts
# the same validator. If one side uses an uncounted form and the other omits
# the validator, nothing is reported. So a validator whose repository run takes
# another first argument is outside pair (a) altogether.
#
# The check reads command lines. It does not know whether CI executes them or
# honors their exit status. A counted line may never run or be unable to fail
# the job: a step or job under `if: false`, `continue-on-error: true`, a line
# ending `|| true`, a `--help` flag, an earlier `exit 0`, a line inside a
# heredoc body, a workflow whose trigger never fires. A second "Build and Test"
# heading placed earlier in AGENTS.md is the one that is read.
#
# THIS REPOSITORY is recognized by the project id in harness.manifest.yaml (the
# same id install.sh uses). It does not depend on any file being compared, and
# a consumer has its own id, including one that copied platform/ to its root
# and copied a CI template. Here a missing file, heading, or block is a
# failure; elsewhere pair (a) is skipped.

# invocations — reads a file on stdin; prints one line per invocation: the
# script name followed by the rest of its command line. LC_ALL=C so a stray
# invalid byte cannot abort sed.
invocations() {
  local q="\"'" re
  re="^[[:space:]]*(-[[:space:]]+)?(run:[[:space:]]+)?(if[[:space:]]+)?(![[:space:]]+)?"
  re+="bash[[:space:]]+[$q]?([^[:space:]$q;|&#]*/)?(validate-[A-Za-z0-9_-]+\\.sh)"
  re+="[$q]?([[:space:];|&>].*)?$"
  LC_ALL=C awk '
      /^[[:space:]]*#/ && buf == "" { next }
      /\\$/ { sub(/\\$/, ""); buf = buf $0; next }
      { print buf $0; buf = "" }
      END { if (buf != "") print buf }
    ' | LC_ALL=C sed -nE "s,${re},\\6\\7,p"
}

# repository_runs — the sorted unique names with a repository-level invocation.
repository_runs() {
  local q="\"'" re
  re="^[^[:space:];|&>]+([[:space:]]+--[^[:space:]]+)*"
  re+="([[:space:]]*$|[[:space:]]*[;|&>#]|[[:space:]]+[0-9]>"
  re+="|[[:space:]]+[$q]?(harness\\.manifest\\.yaml|\\.)[$q]?([[:space:];|&>]|$))"
  invocations | { LC_ALL=C grep -E -- "$re" || true; } | LC_ALL=C sed -E 's/[[:space:];|&>].*//' | LC_ALL=C sort -u
}

# all_runs — every invoked name, one line per invocation.
all_runs() {
  invocations | LC_ALL=C sed -E 's/[[:space:];|&>].*//' | LC_ALL=C sort
}

run_chain_failure() {
  checks_run=$((checks_run + 1))
  violations=$((violations + 1))
  echo "✗ $1" >&2
}

# assert_same_runs LABEL_A RUNS_A LABEL_B RUNS_B
#   One assertion per name in either list: both must have it the same number
#   of times. Pass de-duplicated lists to compare sets.
assert_same_runs() {
  local label_a="$1" runs_a="$2" label_b="$3" runs_b="$4" script n_a n_b
  while IFS= read -r script; do
    [[ -n "$script" ]] || continue
    checks_run=$((checks_run + 1))
    n_a="$(grep -cxF -- "$script" <<<"$runs_a" || true)"
    n_b="$(grep -cxF -- "$script" <<<"$runs_b" || true)"
    if [[ "$n_a" -eq 0 ]]; then
      echo "✗ $label_a: does not run $script, which $label_b runs" >&2
      violations=$((violations + 1))
    elif [[ "$n_b" -eq 0 ]]; then
      echo "✗ $label_b: does not run $script, which $label_a runs" >&2
      violations=$((violations + 1))
    elif [[ "$n_a" -ne "$n_b" ]]; then
      echo "✗ $label_a: runs $script $n_a time(s), but $label_b runs it $n_b time(s)" >&2
      violations=$((violations + 1))
    fi
  done < <(printf '%s\n%s\n' "$runs_a" "$runs_b" | LC_ALL=C sort -u)
}

# The id may be quoted and may carry a trailing comment: both are the same YAML
# value, and a signal that one of them switched off would be the silent
# disabling this check exists to catch. A manifest that exists but cannot be
# read is a failure, not "some other project".
harness_repo=0
if [[ -f harness.manifest.yaml ]]; then
  if [[ ! -r harness.manifest.yaml ]]; then
    echo "✗ harness.manifest.yaml: cannot be read, so run-chain parity cannot tell whose repository this is" >&2
    violations=$((violations + 1))
  elif LC_ALL=C grep -Eq "^[[:space:]]+id:[[:space:]]*[\"']?development-harness-framework[\"']?[[:space:]]*(#.*)?\$" harness.manifest.yaml; then
    harness_repo=1
  fi
fi

# (a) This repository's CI ⇄ AGENTS.md. A consumer's AGENTS.md and workflow are
# its own business.
ci_workflow=".github/workflows/harness.yml"
gh_template="platform/templates/ci/github-actions.yml"
gl_template="platform/templates/ci/gitlab-ci.yml"
if [[ "$harness_repo" -eq 1 ]]; then
  for chain_file in "$ci_workflow" AGENTS.md "$gh_template" "$gl_template"; do
    [[ -f "$chain_file" ]] || run_chain_failure "$chain_file: expected to exist for run-chain parity"
  done
fi

if [[ "$harness_repo" -eq 1 && -f "$ci_workflow" && -f AGENTS.md ]]; then
  # The first fenced block under the "## Build and Test" heading, and nothing
  # else in the file. The first output line says what was found.
  agents_section="$(LC_ALL=C awk '
      /^## Build and Test[[:space:]]*$/ && !heading { heading=1; section=1; next }
      section && fence && /^```/        { exit }
      section && fence                  { body = body $0 "\n"; next }
      section && /^##?[[:space:]]/      { section=0 }
      section && /^```/                 { fence=1 }
      END {
        print (fence ? "fence" : (heading ? "heading" : "none"))
        printf "%s", body
      }
    ' AGENTS.md)"
  case "${agents_section%%$'\n'*}" in
    none)
      run_chain_failure 'AGENTS.md: expected a "## Build and Test" heading' ;;
    heading)
      run_chain_failure 'AGENTS.md: expected a ``` fenced block under "## Build and Test", before the next heading' ;;
    fence)
      agents_runs="$(repository_runs <<<"${agents_section#fence}")"
      if [[ -z "$agents_runs" ]]; then
        run_chain_failure 'AGENTS.md: the "Build and Test" block runs no validator (expected bash platform/validators/validate-*.sh lines)'
      else
        assert_same_runs 'AGENTS.md ("Build and Test" block)' "$agents_runs" \
          "$ci_workflow" "$(repository_runs < "$ci_workflow")"
      fi ;;
  esac
fi

# (b) The two consumer CI templates. A template that runs nothing is a failure,
# so two emptied templates cannot agree with each other.
for chain_file in "$gh_template" "$gl_template"; do
  if [[ -f "$chain_file" && -z "$(all_runs < "$chain_file")" ]]; then
    run_chain_failure "$chain_file: runs no validator (expected bash …/validate-*.sh lines)"
  fi
done
if [[ -f "$gh_template" && -f "$gl_template" ]]; then
  assert_same_runs "$gh_template" "$(all_runs < "$gh_template")" \
    "$gl_template" "$(all_runs < "$gl_template")"
fi

# ----------------------------------------------------------------------
# Result
# ----------------------------------------------------------------------

if [[ "$violations" -gt 0 ]]; then
  echo "" >&2
  echo "✗ List-completeness drift detected: $violations of $checks_run assertions failed." >&2
  echo "  Add the missing index row(s) or run line(s) — see the failed assertions above." >&2
  exit 1
fi

echo "✓ All $checks_run list-completeness assertions match canonical entities."
exit 0
