#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
set -euo pipefail

case "${1:-}" in
  -h|--help)
    cat <<'USAGE'
validate-placeholders.sh — Scan a project for unresolved [[PLACEHOLDER]] / YYYY-MM-DD tokens.

Usage:
  validate-placeholders.sh [<project-root>]

Arguments:
  project-root  Path to the consumer project root (optional; default: current working directory)

Behavior:
  Scans every tracked file under <project-root> using ripgrep, honoring path patterns
  in <project-root>/.placeholder-ignore (one glob per line; # for comments).

Legitimate matches:
  The pattern matches the literal text YYYY-MM-DD and any [[TOKEN]] wherever
  they appear, including in code spans and examples. A document that
  legitimately contains them (it describes a date format, or shows a [[TOKEN]]
  example) is not a failure to fix: list it in <project-root>/.placeholder-ignore.
  Each line is a glob relative to <project-root>, for example:

    docs/reference/date-format.md

Example:
  bash platform/validators/validate-placeholders.sh .

Exit codes:
  0  validation passed (no unresolved placeholders found)
  1  validation failed (one or more unresolved placeholders present)
  2  usage error (ripgrep not installed, ripgrep failed unexpectedly)
USAGE
    exit 0
    ;;
esac

PROJECT_ROOT="${1:-$(pwd)}"
IGNORE_FILE="${PROJECT_ROOT}/.placeholder-ignore"
PLACEHOLDER_PATTERN='\[\[[A-Z0-9_]+\]\]|YYYY-MM-DD'

cd "${PROJECT_ROOT}"

EXCLUDES=()
if [[ -f "${IGNORE_FILE}" ]]; then
  while IFS= read -r line; do
    [[ -z "${line}" || "${line}" == \#* ]] && continue
    # Reject an over-broad glob with no literal path segment (only '*' and '/':
    # "*", "**", "**/*", …) — it would exclude every file and blind the scan.
    # A legitimate exclusion carries at least one literal segment ("platform/**",
    # "*.tmp"). The glob dual of the regex over-breadth guard.
    if [[ "${line}" =~ ^[*/]+$ ]]; then
      echo "✗ .placeholder-ignore: over-broad glob '${line}' has no literal path segment — it would exclude every file from the scan. Use a glob that names the path(s) you mean." >&2
      exit 2
    fi
    EXCLUDES+=(--glob "!${line}")
  done < "${IGNORE_FILE}"
fi

if ! command -v rg >/dev/null 2>&1; then
  echo "✗ rg (ripgrep) is required for placeholder validation. Install ripgrep and re-run." >&2
  exit 2
fi

set +e
if [[ ${#EXCLUDES[@]} -gt 0 ]]; then
  FINDINGS=$(rg -n "${PLACEHOLDER_PATTERN}" . "${EXCLUDES[@]}" 2>/dev/null)
else
  FINDINGS=$(rg -n "${PLACEHOLDER_PATTERN}" . 2>/dev/null)
fi
STATUS=$?
set -e

if [[ ${STATUS} -eq 1 ]]; then
  echo "✓ No unresolved placeholders found."
  exit 0
fi

if [[ ${STATUS} -ne 0 ]]; then
  echo "✗ Placeholder validation failed to run cleanly (rg exit ${STATUS})." >&2
  exit 2
fi

echo "✗ Unresolved placeholders found:"
echo "${FINDINGS}"
echo "  If a match is legitimate documentation (a date-format description or a [[TOKEN]] example), list the file in .placeholder-ignore (one glob per line; see --help)."
exit 1
