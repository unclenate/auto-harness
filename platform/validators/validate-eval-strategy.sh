#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
#
# validate-eval-strategy.sh — Check that a project's eval strategy DECLARES
# a pinned eval gate, for projects activating management/eval-gated-testing.
#
# Why this exists:
#   The management/eval-gated-testing module requires
#   docs/testing/eval-strategy.md, and until now nothing read it beyond
#   checking that it exists. This validator reads a small declaration block
#   (YAML frontmatter) at the top of that file: which eval runner the project
#   uses, the version it is pinned to, which CI workflow file runs it, and
#   which events it gates on.
#
#   It is the declaration-checking half of a half-enforced contract, in the
#   same shape as validate-sast-coverage.sh (PRD-0016): the harness checks
#   the declaration; the consumer's own CI runs the tool and gates on it.
#
# What it does NOT do:
#   It executes nothing. It never runs the project's eval runner, never
#   reads the contents of the declared workflow file or thresholds file
#   (it only checks that each exists), and makes no network calls. It
#   confirms that an eval gate is DECLARED and pinned. It does not confirm
#   that the gate runs, that it passes, or that its graders mean anything.
#   A project can declare a workflow that never invokes the runner and
#   still pass.
#
# Usage:
#   validate-eval-strategy.sh [--block] [<manifest>] [<project-root>]
#   validate-eval-strategy.sh --scan-file <path-to-eval-strategy-file> [--block]
#
# Behavior:
#   Main mode:
#     1. Parse the manifest, enumerate active modules.
#     2. If management/eval-gated-testing is NOT active: exit 0 with a
#        "skipped" message.
#     3. If active: read docs/testing/eval-strategy.md and check the
#        declaration (fields below). ciWorkflow and thresholdsFile must
#        exist as files under the project root.
#
#   --scan-file mode:
#     Bypass active-module gating. Read the given path as an
#     eval-strategy.md artifact and check the same declaration. There is
#     no project root in this mode, so ciWorkflow and thresholdsFile are
#     checked for shape only, not for existence. Used for fixture tests
#     (the test-seam pattern shared with validate-sast-coverage.sh).
#
# Declaration fields (YAML frontmatter between --- fences at line 1):
#   runner          non-empty string; not an unfilled [[TOKEN]] placeholder
#   runnerVersion   a pinned version; not empty, not a floating value
#                   (latest, *, stable, main, ... or a range such as ^1.2)
#   ciWorkflow      repository-relative path to the CI workflow file that
#                   runs the evals; not absolute, no ".." segment
#   gatesOn         non-empty list drawn from: pull-request, merge, scheduled
#   thresholdsFile  optional; repository-relative path, same rules
#
# Posture:
#   A declaration that is PRESENT but malformed fails (exit 1).
#   A declaration that is ABSENT is advisory: a warning on stderr, exit 0.
#   Projects that adopted this module before the declaration existed have
#   an eval-strategy.md without one, and must not start failing on upgrade.
#   Pass --block to make an absent declaration fail (exit 1).
#
# Exit codes:
#   0  validation passed, module inactive, or declaration absent without --block
#   1  validation failed (missing artifact, malformed declaration, or
#      declaration absent with --block)
#   2  usage error

set -euo pipefail

# ----------------------------------------------------------------------
# Help
# ----------------------------------------------------------------------

case "${1:-}" in
  -h|--help)
    cat <<'USAGE'
validate-eval-strategy.sh — Check that the eval strategy DECLARES a pinned
eval gate, for projects activating management/eval-gated-testing.

Usage:
  validate-eval-strategy.sh [--block] [<manifest>] [<project-root>]
  validate-eval-strategy.sh --scan-file <path-to-eval-strategy-file> [--block]

Arguments:
  manifest      Path to harness.manifest.yaml (default: ./harness.manifest.yaml)
  project-root  Path to the project root (default: dirname of manifest)
  --block       Make a MISSING declaration fail (exit 1). Default: a missing
                declaration is a warning only (exit 0).
  --scan-file   Direct-content-test mode: check one eval-strategy-shaped
                file, bypassing active-module gating. Paths are checked
                for shape only, not for existence.

Behavior (main mode):
  1. Parse the manifest, enumerate active modules.
  2. If management/eval-gated-testing is NOT active: exit 0 with a
     "skipped" message.
  3. If active: read docs/testing/eval-strategy.md and check the
     declaration, the YAML frontmatter between --- fences at line 1:
       - runner: a non-empty string, not an unfilled [[TOKEN]] placeholder
       - runnerVersion: a pinned version. Rejected: empty, "latest", "*",
         other floating names (stable, main, master, head, nightly, next,
         edge, current), any value containing "*", and ranges that start
         with ^ ~ > or <
       - ciWorkflow: a repository-relative path to the CI workflow file
         that runs the evals. Rejected: absolute paths, URLs, any ".."
         segment. The file must exist under the project root.
       - gatesOn: a non-empty list drawn from pull-request, merge, scheduled
       - thresholdsFile (optional): a repository-relative path, same
         rules as ciWorkflow; if present the file must exist.

Which case fails and which only warns:
  Declaration PRESENT but malformed   exit 1, always. "Present" means the
                                      frontmatter has at least one of the
                                      five fields above.
  Declaration ABSENT                  warning on stderr, exit 0. With
                                      --block: exit 1. "Absent" means no
                                      frontmatter, empty frontmatter, or
                                      frontmatter with none of the five
                                      fields.
  Frontmatter that is not valid YAML  exit 1, always.
  docs/testing/eval-strategy.md gone  exit 1, always.

What this does NOT check:
  It executes nothing: it never runs the eval runner, never reads the
  contents of the workflow or thresholds file, and makes no network calls.
  It confirms an eval gate is DECLARED and pinned, not that it runs,
  passes, or is meaningful.

Exit codes:
  0  validation passed, module inactive, or declaration absent without --block
  1  validation failed
  2  usage error
USAGE
    exit 0
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
HARNESS_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PLATFORM_ROOT="${HARNESS_ROOT}/platform"

# ----------------------------------------------------------------------
# Arguments
# ----------------------------------------------------------------------

BLOCK=0
MODE="main"
TARGET_FILE=""
POSITIONAL=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --block)
      BLOCK=1
      shift
      ;;
    --scan-file)
      MODE="scan"
      shift
      TARGET_FILE="${1:-}"
      if [[ -z "$TARGET_FILE" || "$TARGET_FILE" == --* ]]; then
        echo "✗ --scan-file requires a file path argument" >&2
        exit 2
      fi
      shift
      ;;
    --*)
      echo "✗ unknown argument: $1" >&2
      exit 2
      ;;
    *)
      POSITIONAL+=("$1")
      shift
      ;;
  esac
done

MANIFEST=""
PROJECT_ROOT=""

if [[ "$MODE" == "scan" ]]; then
  if [[ ${#POSITIONAL[@]} -gt 0 ]]; then
    echo "✗ unknown argument: ${POSITIONAL[0]}" >&2
    exit 2
  fi
  if [[ ! -f "$TARGET_FILE" ]]; then
    echo "✗ File not found: $TARGET_FILE" >&2
    exit 2
  fi
else
  if [[ ${#POSITIONAL[@]} -gt 2 ]]; then
    echo "✗ unknown argument: ${POSITIONAL[2]}" >&2
    exit 2
  fi
  MANIFEST="harness.manifest.yaml"
  if [[ ${#POSITIONAL[@]} -ge 1 ]]; then
    MANIFEST="${POSITIONAL[0]}"
  fi
  if [[ ${#POSITIONAL[@]} -ge 2 ]]; then
    PROJECT_ROOT="${POSITIONAL[1]}"
  fi

  if [[ ! -f "$MANIFEST" ]]; then
    echo "✗ Manifest not found: $MANIFEST" >&2
    exit 2
  fi

  if [[ -z "$PROJECT_ROOT" ]]; then
    PROJECT_ROOT="$(cd "$(dirname "$MANIFEST")" && pwd)"
  fi

  if [[ ! -d "$PROJECT_ROOT" ]]; then
    echo "✗ Project root not a directory: $PROJECT_ROOT" >&2
    exit 2
  fi
fi

ruby -I "$LIB_DIR" -r harness_registry - \
  "$MODE" "$BLOCK" "$PLATFORM_ROOT" "$MANIFEST" "$PROJECT_ROOT" "$TARGET_FILE" <<'RUBY' || exit $?
require "yaml"
require "date"

mode          = ARGV[0]
block_mode    = ARGV[1] == "1"
platform_root = ARGV[2]
manifest_path = ARGV[3]
project_root  = ARGV[4]
target_file   = ARGV[5]

MODULE_ID      = "management/eval-gated-testing".freeze
ARTIFACT_REL   = "docs/testing/eval-strategy.md".freeze
TEMPLATE_REL   = "platform/templates/testing/eval-strategy.md".freeze
DECL_FIELDS    = %w[runner runnerVersion ciWorkflow gatesOn thresholdsFile].freeze
GATE_EVENTS    = %w[pull-request merge scheduled].freeze
FLOATING_NAMES = %w[latest stable main master head nightly next edge current].freeze

# ----------------------------------------------------------------------
# Main mode — manifest-driven active-module gating
# ----------------------------------------------------------------------

if mode == "main"
  begin
    manifest = HarnessRegistry.load_manifest(manifest_path)
  rescue HarnessRegistry::ManifestShapeError => e
    warn "✗ #{e.message}"
    exit 2
  end

  if HarnessRegistry.disabled_validation?(manifest, "eval-strategy")
    puts "✓ Eval strategy validation disabled by manifest override"
    exit 0
  end

  active_modules = HarnessRegistry.active_modules(platform_root, manifest)

  # Opt-in. This repository does not activate the module, so its own CI
  # run of this validator is a no-op pass.
  unless active_modules.any? { |m| m["id"] == "eval-gated-testing" && m["type"] == "management" }
    puts "✓ Eval strategy validation skipped (#{MODULE_ID} not active)"
    exit 0
  end

  artifact_path = File.join(project_root, ARTIFACT_REL)
  label = ARTIFACT_REL
  unless File.file?(artifact_path)
    warn "✗ Required artifact missing: #{ARTIFACT_REL}"
    warn "  → the #{MODULE_ID} module is active but its required artifact is not present"
    warn "  → see #{TEMPLATE_REL} for the template"
    exit 1
  end
else
  artifact_path = target_file
  label = target_file
end

# ----------------------------------------------------------------------
# Locate the declaration
# ----------------------------------------------------------------------

def declaration_absent(label, why, block_mode)
  mark = block_mode ? "✗" : "⚠"
  warn "#{mark} #{label}: no eval-gate declaration (#{why})"
  warn "  → add the YAML frontmatter block from #{TEMPLATE_REL}: runner, runnerVersion, ciWorkflow, gatesOn"
  if block_mode
    warn ""
    warn "✗ Eval strategy validation failed: declaration missing in #{label} (--block enabled)"
    exit 1
  end
  warn "ℹ Eval strategy validation: declaration missing (advisory; not failing CI). Pass --block to escalate to a hard fail."
  exit 0
end

raw = File.read(artifact_path)
unless raw.start_with?("---\n") || raw.start_with?("---\r\n")
  declaration_absent(label, "no YAML frontmatter; expected a '---' fence at line 1", block_mode)
end

parts = raw.split(/^---\s*$/, 3)
if parts.length < 3
  warn "✗ #{label}: malformed YAML frontmatter (could not locate closing '---' fence)"
  exit 1
end

begin
  # Date and Time are permitted so that an unquoted date in unrelated
  # frontmatter (or a date-shaped runnerVersion) is data, not a crash.
  fm = YAML.safe_load(parts[1], permitted_classes: [Date, Time])
rescue Psych::Exception => e
  warn "✗ #{label}: YAML frontmatter parse error: #{e.message}"
  exit 1
end

declaration_absent(label, "the YAML frontmatter is empty", block_mode) if fm.nil?

unless fm.is_a?(Hash)
  warn "✗ #{label}: YAML frontmatter must be a mapping (got #{fm.class.name})"
  exit 1
end

if (fm.keys.map(&:to_s) & DECL_FIELDS).empty?
  declaration_absent(label, "the YAML frontmatter has none of: #{DECL_FIELDS.join(', ')}", block_mode)
end

# ----------------------------------------------------------------------
# The declaration is present — every problem from here on is exit 1
# ----------------------------------------------------------------------

# An unfilled template token. Quoted, "[[EVAL_RUNNER]]" is a string; unquoted,
# YAML reads [[EVAL_RUNNER]] as a list inside a list.
def placeholder?(value)
  return true if value.is_a?(String) && value.match?(/\[\[[^\]]*\]\]/)
  value.is_a?(Array) && value.length == 1 && value[0].is_a?(Array) &&
    value[0].length == 1 && value[0][0].is_a?(String) && value[0][0].match?(/\A[A-Z0-9_]+\z/)
end

violations = 0
fail_field = lambda do |message, *hints|
  warn "✗ #{label}: #{message}"
  hints.each { |h| warn "  → #{h}" }
  violations += 1
end

# --- runner -----------------------------------------------------------
runner = fm["runner"]
if runner.nil? || (runner.is_a?(String) && runner.strip.empty?)
  fail_field.call("missing required field 'runner:' in frontmatter")
elsif placeholder?(runner)
  fail_field.call("'runner:' is an unfilled placeholder (#{runner.inspect})",
                  "name the eval runner this project uses")
elsif !runner.is_a?(String)
  fail_field.call("'runner:' must be a string (got #{runner.class.name})")
end

# --- runnerVersion ----------------------------------------------------
version_raw = fm["runnerVersion"]
version = nil
if version_raw.nil? || (version_raw.is_a?(String) && version_raw.strip.empty?)
  fail_field.call("missing required field 'runnerVersion:' in frontmatter",
                  "pin the eval runner to an exact version")
elsif placeholder?(version_raw)
  fail_field.call("'runnerVersion:' is an unfilled placeholder (#{version_raw.inspect})",
                  "pin the eval runner to an exact version")
elsif !(version_raw.is_a?(String) || version_raw.is_a?(Numeric) || version_raw.is_a?(Date) || version_raw.is_a?(Time))
  fail_field.call("'runnerVersion:' must be a string (got #{version_raw.class.name})")
else
  version = version_raw.to_s.strip
  # The pin check: a version that floats is not a pin.
  if FLOATING_NAMES.include?(version.downcase) || version.include?("*") || version.match?(/\A[\^~<>]/)
    fail_field.call("'runnerVersion: #{version}' is not a pinned version",
                    "use an exact version (for example 1.4.2), not a floating name or a range",
                    "rejected: #{FLOATING_NAMES.join(', ')}, any value containing '*', and ranges starting with ^ ~ > <")
    version = nil
  end
end

# --- path fields ------------------------------------------------------
# Shape first (both modes); existence only in main mode, where there is a
# project root to resolve against. Nothing here opens the file.
check_path = lambda do |field, value, required|
  if value.nil? || (value.is_a?(String) && value.strip.empty?)
    if required
      fail_field.call("missing required field '#{field}:' in frontmatter")
    elsif !value.nil?
      fail_field.call("'#{field}:' is present but empty (remove it or name a file)")
    end
    next nil
  end
  if placeholder?(value)
    fail_field.call("'#{field}:' is an unfilled placeholder (#{value.inspect})")
    next nil
  end
  unless value.is_a?(String)
    fail_field.call("'#{field}:' must be a string (got #{value.class.name})")
    next nil
  end

  path = value.strip
  # The path-escape check: the declared file must be inside the repository.
  if path.start_with?("/", "\\", "~") || path.match?(/\A[A-Za-z]:/) || path.include?("://")
    fail_field.call("'#{field}: #{path}' must be a repository-relative path (absolute paths and URLs are rejected)")
    next nil
  end
  if path.split(%r{[/\\]}).include?("..")
    fail_field.call("'#{field}: #{path}' must not contain a '..' segment (the path must stay inside the repository)")
    next nil
  end

  if mode == "main"
    full = File.join(project_root, path)
    unless File.file?(full)
      fail_field.call("'#{field}: #{path}' does not exist under the project root",
                      "the declared file must be present in the repository")
      next nil
    end
    # A symlink can leave the repository without a '..' in sight.
    root_real = File.realpath(project_root)
    unless File.realpath(full).start_with?(root_real + File::SEPARATOR)
      fail_field.call("'#{field}: #{path}' resolves outside the project root (the path must stay inside the repository)")
      next nil
    end
  end
  path
end

ci_workflow     = check_path.call("ciWorkflow", fm["ciWorkflow"], true)
thresholds_file = fm.key?("thresholdsFile") ? check_path.call("thresholdsFile", fm["thresholdsFile"], false) : nil

# --- gatesOn ----------------------------------------------------------
gates_on = fm["gatesOn"]
if gates_on.nil?
  fail_field.call("missing required field 'gatesOn:' in frontmatter")
elsif placeholder?(gates_on) || (gates_on.is_a?(Array) && gates_on.any? { |g| placeholder?(g) })
  fail_field.call("'gatesOn:' is an unfilled placeholder (#{gates_on.inspect})",
                  "pick from: #{GATE_EVENTS.join(', ')}")
elsif !gates_on.is_a?(Array)
  fail_field.call("'gatesOn:' must be a list (got #{gates_on.class.name})",
                  "pick from: #{GATE_EVENTS.join(', ')}")
elsif gates_on.empty?
  fail_field.call("'gatesOn:' must have at least one entry",
                  "pick from: #{GATE_EVENTS.join(', ')}")
else
  gates_on.each_with_index do |gate, idx|
    # The enum check: only the listed events are gate events.
    next if gate.is_a?(String) && GATE_EVENTS.include?(gate)
    fail_field.call("'gatesOn[#{idx}]: #{gate.is_a?(String) ? gate : gate.inspect}' is not a known gate event",
                    "pick from: #{GATE_EVENTS.join(', ')}")
  end
end

if violations > 0
  warn ""
  warn "✗ Eval strategy validation failed: #{violations} field error(s) in #{label}"
  exit 1
end

summary = "runner=#{runner}, runnerVersion=#{version}, ciWorkflow=#{ci_workflow}, gatesOn=#{gates_on.join('+')}"
summary += ", thresholdsFile=#{thresholds_file}" if thresholds_file
puts "✓ Eval strategy validation passed (#{label}: #{summary}) — declaration only; nothing was run"
exit 0
RUBY
