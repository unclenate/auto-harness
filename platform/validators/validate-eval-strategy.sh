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
#   runnerVersion   a pinned version, written in quotes; must contain a
#                   digit and must not be a floating name, a wildcard, or
#                   a range (a check of form only)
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
       - runnerVersion: a pinned version, written in quotes. Accepted
         forms include "1.4.2", "v1.4.2", "1.0.0-rc.1", a commit SHA, and
         a sha256: digest. Rejected: an unquoted value (YAML rewrites
         1.10 to 1.1 before it can be checked); a value with no digit; a
         floating name anywhere in the value (latest, stable, main,
         master, head, nightly, next, edge, current, develop, trunk, tip,
         lts, snapshot, ...), so "runner:latest" and "main-2024" fail;
         wildcard segments (x, +, *); and ranges or anything containing
         spaces or ^ ~ < > ! | ,
         This is a check of form. It cannot tell that a value which
         passes is the version the workflow installs.
       - ciWorkflow: a repository-relative path to the CI workflow file
         that runs the evals. Rejected: absolute paths, URLs, any ".."
         segment. The file must exist under the project root.
       - gatesOn: a non-empty list drawn from pull-request, merge, scheduled
       - thresholdsFile (optional): a repository-relative path, same
         rules as ciWorkflow; if present the file must exist.

Which case fails and which only warns:
  Declaration PRESENT but malformed   exit 1, always. "Present" means a
                                      '---' fenced block in the file has
                                      at least one of the five fields at
                                      the start of a line. That includes
                                      a block that is not at the top of
                                      the file (below a comment, say): it
                                      is reported as misplaced, exit 1.
                                      A field written twice is exit 1.
  Declaration ABSENT                  warning on stderr, exit 0. With
                                      --block: exit 1. "Absent" means no
                                      fenced block has any of the five
                                      fields: no frontmatter, empty or
                                      unrelated frontmatter, or a file
                                      that merely opens with a Markdown
                                      rule. A byte-order mark or blank
                                      lines before the first '---' are
                                      ignored.
  Frontmatter with a declared field   exit 1, always.
  that is not valid YAML, or is
  larger than 16 KB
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
FLOATING_NAMES = %w[latest stable main master head nightly next edge current
                    develop trunk tip lts snapshot newest any].freeze
FILLER_VALUES  = %w[tbd todo none unknown unpinned n/a na x].freeze
# Front matter larger than this is not read as a declaration. A real one is a
# few hundred bytes; the cap bounds what the YAML parser is handed.
MAX_FRONTMATTER_BYTES = 16 * 1024
# A declaration field at the start of a line, and a fenced block that holds one.
DECL_KEY_LINE     = /^(?:runner|runnerVersion|ciWorkflow|gatesOn|thresholdsFile)[ \t]*:/.freeze
FENCED_DECL_BLOCK = /^---[ \t]*\n(?:(?!---[ \t]*$).*\n)*?(?:runner|runnerVersion|ciWorkflow|gatesOn|thresholdsFile)[ \t]*:/.freeze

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

# Read as bytes and repair the encoding: a stray non-UTF-8 byte anywhere in
# the file must not crash the validator.
begin
  raw = File.binread(artifact_path)
rescue SystemCallError => e
  warn "✗ #{label}: cannot read the file (#{e.class.name.split('::').last})"
  exit 1
end
text = raw.force_encoding("UTF-8").scrub("?")
text = text.sub(/\A\uFEFF/, "").gsub("\r\n", "\n").tr("\r", "\n")
text = text.sub(/\A(?:[ \t]*\n)+/, "")

# The rule for "absent" versus "present": a declaration is present when a
# fenced block contains at least one of the five fields. If such a block
# exists, every problem is exit 1 — including the block not being at the top
# of the file, where this validator reads it. If no such block exists the
# declaration is absent, whatever else the file starts with (a Markdown
# horizontal rule on line 1, unrelated front matter, front matter that is not
# valid YAML). Absent is advisory unless --block.
declared_somewhere = text.match?(FENCED_DECL_BLOCK)

unless text.match?(/\A---[ \t]*\n/)
  if declared_somewhere
    warn "✗ #{label}: an eval-gate declaration was found, but not at the top of the file"
    warn "  → the YAML frontmatter must start on line 1 (nothing before the first '---', not even a comment)"
    exit 1
  end
  declaration_absent(label, "no YAML frontmatter; expected a '---' fence at line 1", block_mode)
end

body = text.sub(/\A---[ \t]*\n/, "")
close_at = body =~ /^---[ \t]*$/
if close_at.nil?
  if body.match?(DECL_KEY_LINE)
    warn "✗ #{label}: malformed YAML frontmatter (could not locate closing '---' fence)"
    exit 1
  end
  declaration_absent(label, "line 1 is '---' but no closing fence follows, so there is no frontmatter", block_mode)
end
fm_text = body[0, close_at]
fm_declares = fm_text.match?(DECL_KEY_LINE)

if !fm_declares && body[close_at..].to_s.match?(FENCED_DECL_BLOCK)
  warn "✗ #{label}: an eval-gate declaration was found, but not in the frontmatter at the top of the file"
  warn "  → put runner, runnerVersion, ciWorkflow and gatesOn in the first '---' block"
  exit 1
end

if fm_text.bytesize > MAX_FRONTMATTER_BYTES
  if fm_declares
    warn "✗ #{label}: YAML frontmatter is larger than #{MAX_FRONTMATTER_BYTES / 1024} KB; a declaration is a few lines"
    exit 1
  end
  declaration_absent(label, "the block at the top of the file is too large to be an eval-gate declaration", block_mode)
end

# A field written twice: YAML keeps the last value silently, so a reader can
# see one value while the validator checks another.
DECL_FIELDS.each do |f|
  next unless fm_text.scan(/^#{f}[ \t]*:/).length > 1
  warn "✗ #{label}: '#{f}:' is declared more than once in the frontmatter"
  exit 1
end

begin
  # Date and Time are permitted so that an unquoted date in unrelated
  # frontmatter is data, not a crash. Aliases stay off (the default).
  fm = YAML.safe_load(fm_text, permitted_classes: [Date, Time])
rescue Psych::Exception, SystemStackError, ArgumentError => e
  if fm_declares
    detail = e.is_a?(SystemStackError) ? "nesting too deep" : e.message.to_s.gsub(/[^[:print:]]/, "?")[0, 200]
    warn "✗ #{label}: YAML frontmatter parse error: #{detail}"
    exit 1
  end
  declaration_absent(label, "the block at the top of the file is not YAML frontmatter", block_mode)
end

declaration_absent(label, "the YAML frontmatter is empty", block_mode) if fm.nil?

unless fm.is_a?(Hash)
  if fm_declares
    warn "✗ #{label}: YAML frontmatter must be a mapping (got #{fm.class.name})"
    exit 1
  end
  declaration_absent(label, "the block at the top of the file is not a YAML mapping", block_mode)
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
  # Values from the file are echoed in messages. Never let one start a new
  # log line or carry a terminal escape.
  message = message.gsub(/[^[:print:]]/, "?")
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
elsif runner.match?(/[[:cntrl:]]/)
  fail_field.call("'runner:' contains a control character")
elsif FILLER_VALUES.include?(runner.strip.downcase)
  fail_field.call("'runner: #{runner.strip}' is not a runner name",
                  "name the eval runner this project uses")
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
elsif !version_raw.is_a?(String)
  # An unquoted version is rewritten by YAML before anything can check it:
  # 1.10 becomes 1.1, 010 becomes 8, 1:30 becomes 5400.
  fail_field.call("'runnerVersion:' must be a quoted string (got #{version_raw.class.name}: #{version_raw.inspect})",
                  "write it in quotes, for example runnerVersion: \"1.4.2\"")
else
  version = version_raw.strip
  tokens = version.downcase.split(%r{[-/:@._+]})
  # The pin check: a version that floats is not a pin. This is a check of
  # form. It rejects the shapes below; it cannot know that a value which
  # passes is the version the workflow installs.
  floating =
    !version.match?(/\A[A-Za-z0-9._:@+\-=\/]+\z/) ||          # whitespace, ranges with | , ^ ~ < > ! *, non-ASCII
    !version.match?(/[0-9]/) ||                              # a name with no number in it
    tokens.any? { |t| FLOATING_NAMES.include?(t) || FILLER_VALUES.include?(t) } ||
    version.match?(/(?:\A|[.\-])[xX+](?:[.\-]|\z)/)          # 1.x, 1.+
  if floating
    fail_field.call("'runnerVersion: #{version}' is not a pinned version",
                    "use an exact version in quotes (for example \"1.4.2\", \"v1.4.2\", a commit SHA, or a sha256: digest)",
                    "rejected: values with no digit; floating names anywhere in the value (#{FLOATING_NAMES.first(6).join(', ')}, ...); wildcard segments (x, +, *); ranges and anything with spaces or ^ ~ < > ! | ,")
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
  if path.match?(/[[:cntrl:]]/)
    fail_field.call("'#{field}:' contains a control character")
    next nil
  end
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
puts "✓ Eval strategy validation passed (#{label}: #{summary.gsub(/[^[:print:]]/, "?")}) — declaration only; nothing was run"
exit 0
RUBY
