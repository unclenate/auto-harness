#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
set -euo pipefail

case "${1:-}" in
  -h|--help)
    cat <<'USAGE'
validate-companions.sh — Assert PR-diff edits satisfy every active companion rule and trip no forbiddenPatterns.

Usage:
  validate-companions.sh [<manifest-path>] [<project-root>] [<base-branch>]

Arguments:
  manifest-path  Path to harness.manifest.yaml (optional; default: <repo-root>/harness.manifest.yaml)
  project-root   Path to the consumer project root (optional; default: current working directory)
  base-branch    Branch or revision to diff against (optional; default: main).
                 origin/<base-branch> is used when it shares history with HEAD,
                 else local <base-branch>, else the first that resolves. A
                 revision expression (containing ~ ^ : or @{, or exactly @) is
                 used as given and never prefixed. The ref used is printed.

Example:
  bash platform/validators/validate-companions.sh harness.manifest.yaml . main

Exit codes:
  0  validation passed (or no changed files relative to base-branch, or disabled via overrides)
  1  validation failed (forbiddenPatterns hit, or required companion change missing)
  2  usage error (missing/unreadable/malformed manifest, missing module definition,
     rejected base-branch),
     or HARNESS_REQUIRE_BASE=1 and there is nothing to compare with (see below)

Environment:
  HARNESS_REQUIRE_BASE=1  Fail (exit 2) instead of passing when there is nothing
                          to compare with: the base cannot be resolved (this
                          includes running outside a git work tree); it shares
                          no history with HEAD (a shallow clone); HEAD is
                          already contained in it (the base is HEAD, or ahead of
                          it); or git diff fails. Without it, each of these
                          yields no changed files and exit 0.
                          Set it in CI on pull request events: on a push to the
                          base branch itself, HEAD is contained in the base.

A base-branch that can name nothing is rejected with exit 2, with or without the
variable: it is empty, starts with '-' or '^', holds a line break, or is neither
resolvable nor a well-formed ref name.
USAGE
    exit 0
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HARNESS_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PLATFORM_ROOT="${HARNESS_ROOT}/platform"
MANIFEST_PATH="${1:-${HARNESS_ROOT}/harness.manifest.yaml}"
PROJECT_ROOT="${2:-$(pwd)}"
BASE_BRANCH="${3:-main}"

ruby -I"${SCRIPT_DIR}/lib" - "${PLATFORM_ROOT}" "${MANIFEST_PATH}" "${PROJECT_ROOT}" "${BASE_BRANCH}" <<'RUBY'
require "harness_registry"

platform_root = ARGV[0]
manifest_path = ARGV[1]
project_root = ARGV[2]
base_branch = ARGV[3]

begin
  manifest = HarnessRegistry.load_manifest(manifest_path)
rescue HarnessRegistry::ManifestShapeError => e
  warn "✗ #{e.message}"
  exit 2
end

if HarnessRegistry.disabled_validation?(manifest, "companions")
  puts "✓ Companion validation disabled by manifest override"
  exit 0
end

begin
  modules = HarnessRegistry.active_modules(platform_root, manifest)
rescue RuntimeError => e
  warn "✗ #{e.message}"
  exit 2
end

# A base argument that can name nothing is a usage error either way.
if (rejection = HarnessRegistry.base_rejection(project_root, base_branch))
  warn "✗ Base argument \"#{base_branch.gsub(/[\r\n]/, ' ')}\" rejected: it #{rejection}."
  exit 2
end

# With HARNESS_REQUIRE_BASE=1 (set in CI), having nothing to compare with is a
# failure. Without it, that yields no changed files and the "skipping" message
# below, which a check list shows as a pass.
required = ENV["HARNESS_REQUIRE_BASE"] == "1"

# One ref, chosen once, for both the checks and the diff.
ref = HarnessRegistry.comparison_ref(project_root, base_branch)
if required && ref.nil?
  warn "✗ Base ref #{base_branch} could not be resolved (tried #{HarnessRegistry.base_candidates(base_branch).join(' and ')}) and HARNESS_REQUIRE_BASE=1: refusing to skip companion validation."
  warn "  → the checkout needs the base branch (for example fetch-depth: 0)"
  exit 2
end

if required
  unless HarnessRegistry.shares_history_with_head?(project_root, ref)
    warn "✗ Base ref #{base_branch} resolves but shares no history with HEAD in this checkout, so there is nothing to compare, and HARNESS_REQUIRE_BASE=1: refusing to skip companion validation."
    warn "  → the checkout is shallow; fetch full history (for example fetch-depth: 0)"
    exit 2
  end
  if HarnessRegistry.head_contained_in?(project_root, ref)
    warn "✗ Base ref #{base_branch} (compared as #{ref}): HEAD is already contained in the base, so there is nothing to compare, and HARNESS_REQUIRE_BASE=1: refusing to skip companion validation."
    warn "  → the base argument may name the branch being checked, or that branch is already merged into the base"
    exit 2
  end
end

if ref && HarnessRegistry.shares_history_with_head?(project_root, ref)
  puts HarnessRegistry.base_notes(project_root, base_branch, ref)
end

changed_files = HarnessRegistry.changed_files(project_root, base_branch, ref: ref)
if changed_files.nil?
  if required
    warn "✗ git diff against #{ref} failed, so there is nothing to compare, and HARNESS_REQUIRE_BASE=1: refusing to skip companion validation."
    exit 2
  end
  changed_files = []
end

if changed_files.empty?
  puts "No changed files detected relative to #{base_branch}. Skipping companion validation."
  exit 0
end

failures = []
forbidden_hits = []

# Forbidden-paths check runs FIRST. A forbidden match is a hard fail regardless
# of any requiredAny satisfaction — a forbidden path satisfying its own
# requiredAny would produce confusing output if the forbidden check ran second.
modules.each do |mod|
  Array(mod["companionRules"]).each do |rule|
    forbidden = Array(rule["forbiddenPatterns"])
    next if forbidden.empty?

    changed_files.each do |path|
      match = HarnessRegistry.first_forbidden_match(forbidden, path)
      next unless match

      forbidden_hits << {
        "module" => mod["id"],
        "description" => rule["description"],
        "pattern" => match[0],
        "path" => match[1]
      }
    end
  end
end

modules.each do |mod|
  Array(mod["companionRules"]).each do |rule|
    triggered = changed_files.any? { |path| HarnessRegistry.patterns_match?(rule["triggerPaths"], path) }
    next unless triggered

    satisfied = changed_files.any? { |path| HarnessRegistry.patterns_match?(rule["requiredAny"], path) }
    next if satisfied

    failures << {
      "module" => mod["id"],
      "description" => rule["description"],
      "required" => Array(rule["requiredAny"]),
      "review" => rule["humanReview"]
    }
  end
end

if forbidden_hits.empty? && failures.empty?
  puts "✓ Companion validation passed."
  exit 0
end

if !forbidden_hits.empty?
  warn "✗ Companion validation failed (forbidden paths):"
  forbidden_hits.each do |hit|
    warn "  ERROR: forbidden path #{hit['path']} matched pattern #{hit['pattern']} (rule: #{hit['description']})"
  end
end

if !failures.empty?
  warn "✗ Companion validation failed:" if forbidden_hits.empty?
  warn "✗ Companion validation also failed (missing required companions):" unless forbidden_hits.empty?
  failures.each do |failure|
    warn "  - #{failure['module']}: #{failure['description']}"
    failure["required"].each { |pattern| warn "    required change matching #{pattern}" }
    unless failure["review"].to_s.empty?
      warn "    human review: #{failure['review']}"
    end
  end
end

exit 1
RUBY
