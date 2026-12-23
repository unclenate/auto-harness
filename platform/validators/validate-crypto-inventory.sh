#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
#
# validate-crypto-inventory.sh — Check the shape of a project's cryptographic
# inventory for projects activating management/crypto-agility.
#
# Why this exists:
#   PRD-0043 Stage 1 shipped the inventory as a contract nothing read. This
#   is Stage 2: entries must be well-formed, use the listed values, carry
#   dates that are consistent with the project's own posture, and be backed
#   by a review log.
#
# What it does NOT do:
#   It never judges whether an algorithm is strong, never checks that an
#   entry is true, and never discovers cryptographic use. "unknown" and
#   "not-assessed" are valid for as long as they are honest. The first
#   review of this repository's own inventory changed three of five
#   entries; no shape check could have found that.
#
#   Opt-in / module-gated: when management/crypto-agility is not active,
#   exits 0 with a "skipping" message.
set -euo pipefail

case "${1:-}" in
  -h|--help)
    cat <<'USAGE'
validate-crypto-inventory.sh — Check the shape of the cryptographic inventory
for projects activating management/crypto-agility.

Usage:
  validate-crypto-inventory.sh [<manifest>] [<project-root>]
  validate-crypto-inventory.sh --scan-file <inventory> [--posture <posture>]

Arguments:
  manifest      Path to harness.manifest.yaml (default: ./harness.manifest.yaml)
  project-root  Path to the project root (default: dirname of manifest)
  --scan-file   Direct-content-test mode: validate one inventory file
                (fixture tests). Add --posture to check dates against a
                posture file.

Environment:
  HARNESS_TODAY  A YYYY-MM-DD date to use as "today" (for tests). Default:
                 the current date.

Behavior (main mode):
  1. If management/crypto-agility is not active: exit 0, "skipping".
  2. Read docs/crypto/cryptographic-inventory.md and
     docs/crypto/pqc-migration-posture.md, and assert:
       - at least one entry (a "### <n>. <name>" heading);
       - every entry has all eight fields;
       - Purpose, Control, and State use only the listed values;
       - each State carries what it must: a date and reason for
         classical-accepted-until; a reason and a look-again date for
         no-migration-target; a reason for not-applicable; evidence for
         provider-managed-verified;
       - no such date is in the past, and no classical-accepted-until
         date is later than the posture's hard stop;
       - once the posture's assess-by date has passed, no entry is still
         not-assessed;
       - there is a review log with at least one dated entry, and no
         entry's "Last reviewed" date is later than the newest of them.

  "unknown" is always a valid algorithm. Nothing here checks that an entry
  is true.

Exit codes:
  0  validation passed (or the module is not active)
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

INVENTORY=""
POSTURE=""

if [[ "${1:-}" == "--scan-file" ]]; then
  shift
  INVENTORY="${1:-}"
  if [[ -z "$INVENTORY" ]]; then
    echo "✗ --scan-file requires a file path argument" >&2
    exit 2
  fi
  shift
  if [[ "${1:-}" == "--posture" ]]; then
    POSTURE="${2:-}"
    if [[ -z "$POSTURE" ]]; then
      echo "✗ --posture requires a file path argument" >&2
      exit 2
    fi
  elif [[ -n "${1:-}" ]]; then
    echo "✗ unknown argument: $1" >&2
    exit 2
  fi
  if [[ ! -f "$INVENTORY" ]]; then
    echo "✗ File not found: $INVENTORY" >&2
    exit 2
  fi
  if [[ -n "$POSTURE" && ! -f "$POSTURE" ]]; then
    echo "✗ File not found: $POSTURE" >&2
    exit 2
  fi
else
  MANIFEST="${1:-harness.manifest.yaml}"
  PROJECT_ROOT="${2:-$(dirname "$MANIFEST")}"
  if [[ ! -f "$MANIFEST" ]]; then
    echo "✗ Manifest not found: $MANIFEST" >&2
    exit 2
  fi
  ACTIVE="$(ruby -I"$LIB_DIR" - "$PLATFORM_ROOT" "$MANIFEST" <<'RUBY_ACTIVE'
require "harness_registry"
begin
  manifest = HarnessRegistry.load_manifest(ARGV[1])
  if HarnessRegistry.disabled_validation?(manifest, "crypto-inventory")
    puts "disabled"
    exit 0
  end
  mods = HarnessRegistry.active_modules(ARGV[0], manifest)
rescue HarnessRegistry::ManifestShapeError, RuntimeError => e
  warn "✗ #{e.message}"
  exit 2
end
puts(mods.any? { |m| m["id"] == "crypto-agility" } ? "active" : "inactive")
RUBY_ACTIVE
)" || exit $?
  case "$ACTIVE" in
    disabled)
      echo "✓ Crypto-inventory validation disabled by manifest override"
      exit 0 ;;
    inactive)
      echo "✓ Crypto-inventory validation skipped (management/crypto-agility is not active)"
      exit 0 ;;
  esac
  INVENTORY="$PROJECT_ROOT/docs/crypto/cryptographic-inventory.md"
  POSTURE="$PROJECT_ROOT/docs/crypto/pqc-migration-posture.md"
  if [[ ! -f "$INVENTORY" ]]; then
    echo "✗ $INVENTORY: missing (required by management/crypto-agility)" >&2
    exit 1
  fi
  if [[ ! -f "$POSTURE" ]]; then
    echo "✗ $POSTURE: missing (required by management/crypto-agility)" >&2
    exit 1
  fi
fi

ruby - "$INVENTORY" "$POSTURE" "${HARNESS_TODAY:-}" <<'RUBY_CHECK'
require "date"

inventory_path, posture_path, today_arg = ARGV

PURPOSES = %w[key-establishment signature certificate code-signing token-signing
              key-wrapping integrity-hash symmetric-encryption message-authentication].freeze
CONTROLS = %w[project-code dependency platform-default provider-managed].freeze
STATES = %w[not-assessed classical-accepted-until no-migration-target hybrid post-quantum
            provider-managed-verified not-applicable].freeze
FIELDS = ["Where", "Purpose", "Algorithm and parameters", "Control",
          "Runtime that decides it", "Exposure", "State", "Last reviewed"].freeze
DATE_RX = /\b(\d{4}-\d{2}-\d{2})\b/

def parse_date(text)
  m = DATE_RX.match(text.to_s)
  return nil unless m
  Date.strptime(m[1], "%Y-%m-%d")
rescue ArgumentError
  nil
end

begin
  today = today_arg.to_s.empty? ? Date.today : Date.strptime(today_arg, "%Y-%m-%d")
rescue ArgumentError
  warn "✗ HARNESS_TODAY must be YYYY-MM-DD (got #{today_arg.inspect})"
  exit 2
end

errors = []
text = File.read(inventory_path)

# --- split into entries: "### <n>. <name>" headings, up to the next heading of level 2 or 3
entries = []
current = nil
section = nil
review_dates = []
text.each_line do |line|
  if line =~ /^##\s+(.*\S)\s*$/
    section = Regexp.last_match(1)
    current = nil
    next
  end
  if line =~ /^###\s+(.*\S)\s*$/
    heading = Regexp.last_match(1)
    if section.to_s.downcase.start_with?("review log")
      d = parse_date(heading)
      review_dates << d if d
      current = nil
    elsif heading =~ /^\d+\.\s+\S/
      current = { "name" => heading, "lines" => [] }
      entries << current
    else
      current = nil
    end
    next
  end
  current["lines"] << line if current
end

errors << "no entries found (expected at least one '### <n>. <name>' heading)" if entries.empty?

# --- posture dates
hard_stop = nil
assess_by = nil
if posture_path && !posture_path.empty?
  File.read(posture_path).each_line do |line|
    next unless line.start_with?("|")
    cells = line.split("|").map(&:strip)
    label = cells[1].to_s.downcase
    value = cells[2].to_s
    hard_stop = parse_date(value) if label.start_with?("hard stop")
    assess_by = parse_date(value) if label.start_with?("every entry assessed")
  end
end

entries.each do |entry|
  name = entry["name"]
  fields = {}
  key = nil
  entry["lines"].each do |line|
    if line =~ /^- \*\*([^*]+):\*\*\s*(.*)$/
      key = Regexp.last_match(1).strip
      fields[key] = Regexp.last_match(2).strip
    elsif key && line =~ /^\s{2,}\S/
      fields[key] = "#{fields[key]} #{line.strip}"
    elsif line.strip.empty?
      key = nil
    end
  end

  FIELDS.each do |f|
    errors << "entry '#{name}': missing field '#{f}'" unless fields.key?(f)
    errors << "entry '#{name}': field '#{f}' is empty" if fields.key?(f) && fields[f].empty?
  end

  { "Purpose" => PURPOSES, "Control" => CONTROLS }.each do |field, allowed|
    next unless fields[field] && !fields[field].empty?
    tokens = fields[field].scan(/`([^`]+)`/).flatten
    if tokens.empty?
      errors << "entry '#{name}': #{field} names no value in backticks (allowed: #{allowed.join(', ')})"
    else
      (tokens - allowed).each do |t|
        errors << "entry '#{name}': #{field} value `#{t}` is not one of: #{allowed.join(', ')}"
      end
    end
  end

  state_text = fields["State"].to_s
  state = state_text[/`([^`]+)`/, 1]
  if !state_text.empty?
    if state.nil?
      errors << "entry '#{name}': State names no value in backticks (allowed: #{STATES.join(', ')})"
    elsif !STATES.include?(state)
      errors << "entry '#{name}': State value `#{state}` is not one of: #{STATES.join(', ')}"
    else
      rest = state_text.sub(/`[^`]+`/, "")
      date = parse_date(rest)
      has_reason = rest =~ /\breason\b/i
      case state
      when "classical-accepted-until"
        errors << "entry '#{name}': classical-accepted-until needs a date (YYYY-MM-DD)" unless date
        errors << "entry '#{name}': classical-accepted-until needs a reason" unless has_reason
        errors << "entry '#{name}': classical-accepted-until date #{date} is in the past" if date && date < today
        if date && hard_stop && date > hard_stop
          errors << "entry '#{name}': classical-accepted-until date #{date} is later than the posture's hard stop #{hard_stop}"
        end
      when "no-migration-target"
        errors << "entry '#{name}': no-migration-target needs a reason" unless has_reason
        errors << "entry '#{name}': no-migration-target needs a date to look again (YYYY-MM-DD)" unless date
        errors << "entry '#{name}': no-migration-target look-again date #{date} is in the past" if date && date < today
      when "not-applicable"
        errors << "entry '#{name}': not-applicable needs a reason" unless has_reason
      when "provider-managed-verified"
        errors << "entry '#{name}': provider-managed-verified needs its evidence" unless rest =~ /\bevidence\b/i
      when "not-assessed"
        if assess_by && today > assess_by
          errors << "entry '#{name}': still not-assessed after the posture's assess-by date #{assess_by}"
        end
      end
    end
  end

  if fields["Last reviewed"] && !fields["Last reviewed"].empty?
    reviewed = parse_date(fields["Last reviewed"])
    if reviewed.nil?
      errors << "entry '#{name}': Last reviewed is not a date (YYYY-MM-DD)"
    else
      errors << "entry '#{name}': Last reviewed #{reviewed} is in the future" if reviewed > today
      newest = review_dates.max
      if newest && reviewed > newest
        errors << "entry '#{name}': Last reviewed #{reviewed} is later than the newest review-log entry #{newest} (a date changed with no recorded review)"
      end
    end
  end
end

if review_dates.empty?
  errors << "no review log (expected a '## Review log' section with at least one '### YYYY-MM-DD ...' entry saying what was checked)"
elsif review_dates.max > today
  errors << "review log has an entry dated in the future (#{review_dates.max})"
end

if errors.empty?
  puts "✓ Crypto-inventory validation passed (#{entries.length} entries; newest review #{review_dates.max})"
  exit 0
end

errors.each { |e| warn "✗ #{inventory_path}: #{e}" }
warn ""
warn "✗ Crypto-inventory validation failed: #{errors.length} problem(s). Nothing here checks that an entry is true."
exit 1
RUBY_CHECK
