#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
#
# export-sensitive-paths.sh — print the sensitive-path patterns of every
# module a manifest activates, as one list.
#
# The harness's validators resolve this list internally. This tool makes it
# available to anything outside the harness that needs to know which paths a
# project treats as sensitive: a reference proxy, a sandbox policy author, a
# reviewer. It reads module declarations and the manifest. It changes nothing.
#
# The patterns are Ruby regular expressions over repository-relative paths.
# They are not globs and not directory lists; a consumer that needs literal
# paths must match them against a file listing itself.
#
# Exit codes:
#   0  list printed (it may be empty)
#   2  usage error, unreadable or malformed manifest, missing module definition
set -euo pipefail

usage() {
  cat <<'USAGE'
export-sensitive-paths.sh — Print the active modules' sensitive-path patterns as one list.

Usage:
  export-sensitive-paths.sh [--format text|json|acp-flags] [<manifest-path>]

Arguments:
  manifest-path  Path to harness.manifest.yaml (default: ./harness.manifest.yaml)

Formats:
  text       One distinct pattern per line (default).
  json       An array of {"pattern", "module", "description"} objects, one per
             declaration, so a pattern declared by two modules appears twice.
  acp-flags  One "--sensitive <pattern>" pair per line, shell-quoted, for the
             agents/acp reference proxy.

Example:
  bash platform/bootstrap/export-sensitive-paths.sh --format json harness.manifest.yaml

Exit codes:
  0  list printed (it may be empty)
  2  usage error, unreadable or malformed manifest, missing module definition
USAGE
}

FORMAT="text"
MANIFEST=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --format) FORMAT="${2:-}"; shift 2 || { echo "✗ --format needs a value" >&2; exit 2; } ;;
    --format=*) FORMAT="${1#--format=}"; shift ;;
    -*) echo "✗ unknown option: $1" >&2; exit 2 ;;
    *) if [[ -n "$MANIFEST" ]]; then echo "✗ more than one manifest path given" >&2; exit 2; fi
       MANIFEST="$1"; shift ;;
  esac
done

case "$FORMAT" in
  text|json|acp-flags) ;;
  *) echo "✗ unknown format: $FORMAT (use text, json, or acp-flags)" >&2; exit 2 ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLATFORM_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${MANIFEST:-harness.manifest.yaml}"

ruby -I"${PLATFORM_ROOT}/validators/lib" - "${PLATFORM_ROOT}" "${MANIFEST}" "${FORMAT}" <<'RUBY'
require "harness_registry"
require "json"
require "shellwords"

platform_root, manifest_path, format = ARGV

begin
  manifest = HarnessRegistry.load_manifest(manifest_path)
  modules = HarnessRegistry.active_modules(platform_root, manifest)
rescue HarnessRegistry::ManifestShapeError, RuntimeError, SystemCallError => e
  warn "✗ #{e.message}"
  exit 2
end

entries = HarnessRegistry.sensitive_path_entries(modules)

case format
when "json"
  puts JSON.pretty_generate(entries)
when "acp-flags"
  HarnessRegistry.sensitive_path_patterns(modules).each { |p| puts "--sensitive #{Shellwords.escape(p)}" }
else
  HarnessRegistry.sensitive_path_patterns(modules).each { |p| puts p }
end
RUBY
