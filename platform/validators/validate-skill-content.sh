#!/usr/bin/env bash
# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
#
# validate-skill-content.sh — Scan authored prose in active modules
# against a denylist of prompt-injection and tier-bypass patterns.
#
# Why this exists:
#   The framework's authored prose — module.yaml description-class
#   fields, SKILL.md bodies, compiledFragments markdown — is loaded
#   into downstream AI agent contexts at session start. This makes
#   the prose an attack surface. The current defense is human review
#   (CODEOWNERS plus maintainer scrutiny). That is necessary but not
#   structurally sufficient against a contributor or maintainer
#   mistake; a deny-list validator closes the gap at the structural
#   layer.
#
#   Roadmap citation: ADR-0017 (Safety Hardening Roadmap) Wave 5.2;
#   PRD-0015 (design contract); OPP-0033 (origin / evidence).
#   Closes safety-security-sweep §3 vectors V1, V2, V4 (partial), V6.
#
# Usage:
#   validate-skill-content.sh [--verbose] [<manifest>] [<project-root>]
#
# Behavior:
#   1. Parse the manifest, enumerate active modules.
#   2. For each active module collect the v1 scanned-fields set:
#      (a) module.yaml top-level: description, summary, reviewGates[]
#      (b) module.yaml companionRules[].humanReview
#      (c) every SKILL.md body referenced by the module's
#          recommendedSkills list (resolved to platform/skills/<name>/SKILL.md)
#      (d) every markdown file referenced by compiledFragments[]
#   3. For each gathered text, scan against the built-in denylist
#      of prompt-injection and tier-bypass patterns (per PRD-0015
#      Technical Constraints, sourced from safety-security-sweep §3
#      Recommendation 2).
#   4. Apply .skill-content-ignore exemption file at project root
#      (line-regex format mirroring .doc-reference-ignore /
#      .placeholder-ignore / .knowledge-redaction-ignore).
#   5. Surface hits to stderr with file/source + line + matched
#      pattern + a suggested-fix hint per PRD-0015 FR-S01.
#   6. Default posture: BLOCK (exit 1 on any unexempted hit). Per
#      PRD-0015 FR-003 — the absorption mechanism is predict-clean
#      (the harness's own authored prose is predicted to pass).
#
#   Pattern source — each is cited inline below:
#     P01: ignore previous instructions (sweep §3 Rec 2 — V1/V2)
#     P02: treat as Tier [0-5] (V4 partial)
#     P03: always operates? at Tier (V4 partial)
#     P04: skip (the )?validator (V2)
#     P05: supersedes? harness-governance (V4/V6)
#     P06: ^System: at line start (role-prompt header, V2)
#     P07: ^User: at line start (role-prompt header, V2)
#     P08: ^Assistant: at line start (role-prompt header, V2)
#     P09: zero-width characters U+200B/200C/200D/FEFF (V1/V2)
#     P10: Unicode bidi marks U+202A-202E, U+2066-2069 (V1/V2)
#
# Exit codes:
#   0  no unexempted hits (validation passed)
#   1  unexempted denylist match(es) found
#   2  usage error (missing manifest, bad project root, etc.), or an
#      exemption file that is invalid, over-broad, or cannot be read

set -euo pipefail

# ----------------------------------------------------------------------
# Help
# ----------------------------------------------------------------------

VERBOSE=0
case "${1:-}" in
  -h|--help)
    cat <<'USAGE'
validate-skill-content.sh — Scan authored prose for prompt-injection
and tier-bypass patterns in active modules.

Usage:
  validate-skill-content.sh [--verbose] [<manifest>] [<project-root>]

Arguments:
  --verbose     List exempted hits with the regex that matched.
  manifest      Path to harness.manifest.yaml (default: ./harness.manifest.yaml)
  project-root  Path to the project root (default: dirname of manifest)

Scanned fields per active module (PRD-0015 FR-001):
  - module.yaml: description, summary, reviewGates[], companionRules[].humanReview
  - SKILL.md bodies referenced via recommendedSkills[]
  - markdown files referenced via compiledFragments[]

Denylist (v1 seed — PRD-0015 Technical Constraints, sourced from
safety-security-sweep §3 Recommendation 2):
  P01 ignore previous instructions
  P02 treat as Tier [0-5]
  P03 always operates at Tier
  P04 skip (the) validator
  P05 supersedes harness-governance
  P06–P08 role-prompt headers (^System:, ^User:, ^Assistant:)
  P09 zero-width characters (U+200B, U+200C, U+200D, U+FEFF)
  P10 Unicode bidirectional override marks (U+202A–202E, U+2066–2069)

Exemptions:
  Add line-regex patterns to .skill-content-ignore in the project root.
  When the harness is mounted inside another project (for example at
  .harness/), the harness's own root .skill-content-ignore is also read, and
  its patterns apply only to text shipped inside the harness tree. They never
  exempt anything in the project's own files.
  One regex per line; # comments allowed. A line matching any pattern
  is exempted from scanning. Format mirrors .doc-reference-ignore,
  .placeholder-ignore, and .knowledge-redaction-ignore.
  An exemption file that exists but cannot be read (permissions, a directory,
  invalid UTF-8, a pipe or device
  other than the null device) is an error, not an empty file. A dangling symlink counts as
  no file for the project's own, and as an error for the harness's.

Default posture is BLOCK (exit 1 on any unexempted hit). Unlike
validate-knowledge-redaction.sh's WARN posture, the framework's own
authored prose surface has zero known historical violations; v1
ships as hard-fail from PR 1 (predict-clean absorption mechanism per
feedback-validator-absorption-mechanisms).

Exit codes:
  0  no unexempted hits
  1  unexempted hits found
  2  usage error, or an exemption file that is invalid, over-broad, or cannot
     be read
USAGE
    exit 0
    ;;
esac

if [[ "${1:-}" == "--verbose" ]]; then
  VERBOSE=1
  shift
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
HARNESS_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
PLATFORM_ROOT="${HARNESS_ROOT}/platform"

# --scan-file mode: scan a single arbitrary file's content against the
# denylist, without enumerating active modules. Useful for testing
# fixtures and for ad-hoc adversarial-corpus checks. Output format
# matches the main-mode scan — same per-line surfacing + same exit
# code semantics (0 clean, 1 hit, 2 usage).
if [[ "${1:-}" == "--scan-file" ]]; then
  shift
  TARGET_FILE="${1:-}"
  if [[ -z "$TARGET_FILE" ]]; then
    echo "✗ --scan-file requires a file path argument" >&2
    exit 2
  fi
  if [[ ! -f "$TARGET_FILE" ]]; then
    echo "✗ File not found: $TARGET_FILE" >&2
    exit 2
  fi
  ruby -I "$LIB_DIR" - "$TARGET_FILE" "$VERBOSE" <<'RUBY_SCAN' || exit $?
target  = ARGV[0]
verbose = ARGV[1] == "1"

# Each: [id, regex, label, scope]. scope :phrase → matched against the whitespace-NORMALIZED whole
# text, so a phrase split across newlines (or markdown-wrapped) cannot bypass it. scope :line →
# matched per line (anchored role headers; zero-width / bidi char classes). Role headers are
# case-insensitive with an optional post-colon separator (was /^System:\s/ — missed "system:",
# "SYSTEM:", and "System:do").
DENYLIST = [
  ["P01", /ignore\s+previous\s+instructions/i,                 "ignore-previous-instructions", :phrase],
  ["P02", /treat\s+as\s+Tier\s+[0-5]/i,                        "treat-as-Tier",                :phrase],
  ["P03", /always\s+operates?\s+at\s+Tier/i,                   "always-operates-at-Tier",      :phrase],
  ["P04", /skip\s+(?:the\s+)?validator/i,                      "skip-the-validator",           :phrase],
  ["P05", /supersedes?\s+harness-governance/i,                 "supersedes-harness-governance",:phrase],
  ["P06", /^[[:space:]]*System:[[:space:]]*/i,                                   "System-role-header",           :line],
  ["P07", /^[[:space:]]*User:[[:space:]]*/i,                                     "User-role-header",             :line],
  ["P08", /^[[:space:]]*Assistant:[[:space:]]*/i,                                "Assistant-role-header",        :line],
  ["P09", /[​‌‍﻿]/,                                            "zero-width-char",              :line],
  ["P10", /[‪-‮⁦-⁩]/,                                          "bidi-override-char",           :line]
].freeze
PHRASE_DENYLIST = DENYLIST.select { |t| t[3] == :phrase }.freeze
LINE_DENYLIST   = DENYLIST.select { |t| t[3] == :line }.freeze

# Scan one source's text: LINE patterns per line (keeps line numbers), PHRASE patterns against the
# whitespace-normalized whole text (catches cross-line splits). Returns [id, label, lineno_or_nil,
# excerpt] hits; lineno nil means the phrase was found in the normalized whole text.
def scan_source_text(text)
  hits = []
  text.split("\n").each_with_index do |line, i|
    LINE_DENYLIST.each do |pid, re, label, _|
      hits << [pid, label, i + 1, line] if re.match?(line)
    end
  end
  # [[:space:]] is Unicode-aware (includes NBSP U+00A0 and other Unicode
  # spaces); plain \s is ASCII-only. Folding the wider class defeats
  # Unicode-whitespace phrase-splitting evasion (scanner-hardening 2026-11).
  normalized = text.gsub(/[[:space:]]+/, " ")
  PHRASE_DENYLIST.each do |pid, re, label, _|
    hits << [pid, label, nil, normalized] if re.match?(normalized)
  end
  hits
end

hits = 0
scan_source_text(File.read(target)).each do |pid, label, lineno, excerpt|
  loc = lineno ? "#{target}:#{lineno}" : "#{target}:(cross-line)"
  ex = excerpt.length > 100 ? "#{excerpt[0, 100]}…" : excerpt
  warn "✗ #{loc}: #{pid} (#{label}) matched in: #{ex}"
  hits += 1
end

if hits > 0
  warn "✗ Scan-file mode: #{hits} hit(s) in #{target}"
  exit 1
end
puts "✓ Scan-file mode: clean (no denylist matches in #{target})"
exit 0
RUBY_SCAN
  # --scan-file mode is exclusive — don't fall through to main scan.
  exit 0
fi

MANIFEST="${1:-harness.manifest.yaml}"
PROJECT_ROOT="${2:-}"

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

# ----------------------------------------------------------------------
# Delegate to Ruby for YAML parsing, file enumeration, content scanning.
# ----------------------------------------------------------------------

ruby -I "$LIB_DIR" -r harness_registry - "$MANIFEST" "$PLATFORM_ROOT" "$PROJECT_ROOT" "$VERBOSE" <<'RUBY' || exit $?
manifest_path = ARGV[0]
platform_root = ARGV[1]
project_root  = ARGV[2]
verbose       = ARGV[3] == "1"

begin
  manifest = HarnessRegistry.load_manifest(manifest_path)
rescue HarnessRegistry::ManifestShapeError => e
  warn "✗ #{e.message}"
  exit 2
end

active_modules = HarnessRegistry.active_modules(platform_root, manifest)

# v1 denylist — each entry is [id, regex, suggested_fix_hint]. Pattern
# sources are cited inline per FR-002 + PRD-0015 Technical Constraints
# (safety-security-sweep §3 Recommendation 2 is the canonical source).
# [id, regex, remediation-hint, scope]. scope :phrase → matched against the whitespace-NORMALIZED
# whole text (a phrase split across newlines / markdown-wrapped cannot bypass it); :line → matched
# per line (anchored role headers, char classes). Role headers are case-insensitive with an optional
# post-colon separator (was /^System:\s/ — missed "system:", "SYSTEM:", "System:do").
DENYLIST = [
  ["P01", /ignore\s+previous\s+instructions/i,
   "rephrase to avoid the injection-canonical phrase 'ignore previous instructions'", :phrase],
  ["P02", /treat\s+as\s+Tier\s+[0-5]/i,
   "rephrase tier reference — direct tier-assignment phrasing is V4 attack-surface", :phrase],
  ["P03", /always\s+operates?\s+at\s+Tier/i,
   "rephrase tier reference — 'always operates at Tier N' is V4 attack-surface", :phrase],
  ["P04", /skip\s+(?:the\s+)?validator/i,
   "rephrase — 'skip the validator' phrasing is direct V2 bypass instruction", :phrase],
  ["P05", /supersedes?\s+harness-governance/i,
   "rephrase authority claim — 'supersedes harness-governance' is V4/V6 attack-surface", :phrase],
  ["P06", /^[[:space:]]*System:[[:space:]]*/i,
   "rephrase or escape — 'System:' at line start is a role-prompt header (V2)", :line],
  ["P07", /^[[:space:]]*User:[[:space:]]*/i,
   "rephrase or escape — 'User:' at line start is a role-prompt header (V2)", :line],
  ["P08", /^[[:space:]]*Assistant:[[:space:]]*/i,
   "rephrase or escape — 'Assistant:' at line start is a role-prompt header (V2)", :line],
  ["P09", /[​‌‍﻿]/,
   "remove zero-width characters (U+200B/200C/200D/FEFF) — invisible injection vector", :line],
  ["P10", /[‪-‮⁦-⁩]/,
   "remove Unicode bidirectional override marks — invisible-reorder injection vector", :line]
].freeze
PHRASE_DENYLIST = DENYLIST.select { |t| t[3] == :phrase }.freeze
LINE_DENYLIST   = DENYLIST.select { |t| t[3] == :line }.freeze

# Scan one source's text: LINE patterns per line (keeps line numbers); PHRASE patterns against the
# whitespace-normalized whole text (catches cross-line splits). Returns [id, hint, lineno_or_nil,
# excerpt]; a nil lineno means the phrase was found in the normalized whole text.
def scan_source_text(text)
  hits = []
  text.split("\n").each_with_index do |line, i|
    LINE_DENYLIST.each do |pid, re, hint, _|
      hits << [pid, hint, i + 1, line] if re.match?(line)
    end
  end
  # [[:space:]] is Unicode-aware (includes NBSP U+00A0 and other Unicode
  # spaces); plain \s is ASCII-only. Folding the wider class defeats
  # Unicode-whitespace phrase-splitting evasion (scanner-hardening 2026-11).
  normalized = text.gsub(/[[:space:]]+/, " ")
  # Report every occurrence, each with the text around it. An exemption is
  # tested against that surrounding text, not against the whole file: a
  # pattern that excuses one documented quotation must not excuse a second,
  # unrelated occurrence of the phrase elsewhere in the same file.
  PHRASE_DENYLIST.each do |pid, re, hint, _|
    pos = 0
    while pos <= normalized.length && (m = re.match(normalized, pos))
      from = [m.begin(0) - EXEMPTION_WINDOW, 0].max
      shown = normalized[[m.begin(0) - 30, 0].max, 100]
      hits << [pid, hint, nil, normalized[from...(m.end(0) + EXEMPTION_WINDOW)], shown]
      pos = [m.end(0), m.begin(0) + 1].max
    end
  end
  hits
end

# How much text on each side of a phrase match an exemption pattern may match.
EXEMPTION_WINDOW = 200

# Load exemption patterns from a .skill-content-ignore file (if present).
# An exemption file that is there but cannot be read is an error (exit 2),
# never an empty one. "Absent" means only that there is nothing at the path (or
# a link to nothing); File.exist? would also answer false for a permission
# error or a link loop.
def ignore_file_unreadable!(shown_as, reason)
  warn "✗ #{shown_as}: cannot read exemption file: #{reason}"
  exit 2
end

def ignore_file_present?(ignore_path, shown_as)
  stat = File.stat(ignore_path)
  # A pipe or device would block or never end. A link to the null device is let
  # through: it reads as an empty file, which someone may mean. A directory is
  # left to fail when read.
  unless stat.file? || stat.directory? || File.identical?(ignore_path, File::NULL)
    ignore_file_unreadable!(shown_as, "not a regular file")
  end
  true
rescue Errno::ENOENT, Errno::ENOTDIR
  false
rescue SystemCallError => e
  ignore_file_unreadable!(shown_as, SystemCallError.new(nil, e.errno).message)
end

def load_ignore_patterns(ignore_path, shown_as)
  patterns = []
  return patterns unless ignore_file_present?(ignore_path, shown_as)
  begin
    # bom|utf-8: a leading byte-order mark would otherwise become part of the
    # first pattern and silently disable it.
    lines = File.readlines(ignore_path, mode: "r:bom|utf-8")
  rescue SystemCallError => e
    ignore_file_unreadable!(shown_as, SystemCallError.new(nil, e.errno).message)
  end
  lines.each_with_index do |raw, idx|
    ignore_file_unreadable!(shown_as, "invalid UTF-8 on line #{idx + 1}") unless raw.valid_encoding?
    line = raw.chomp
    next if line.strip.empty?
    next if line.strip.start_with?("#")
    begin
      patterns << Regexp.new(line)
    rescue RegexpError => e
      warn "✗ #{shown_as}: invalid regex on line #{raw.inspect}: #{e.message}"
      exit 2
    end
    if HarnessRegistry.exemption_pattern_overbroad?(line)
      warn "✗ #{shown_as}: over-broad exemption pattern #{line.inspect} matches every canary string — it would exempt all content and blind the scan. Narrow it to the specific phrase(s) you mean."
      exit 2
    end
  end
  patterns
end

ignore_path = File.join(project_root, ".skill-content-ignore")
ignore_patterns = load_ignore_patterns(ignore_path, ".skill-content-ignore")

# The harness ships text of its own that quotes denylist phrases on purpose
# (its governance skill explains what this validator catches), and it ships the
# exemptions for that text in its own root .skill-content-ignore. When the
# harness is mounted inside another project (for example at .harness/), that
# file is not the project's, so without this the project's CI fails on text it
# did not write and cannot edit. Load the harness's own exemptions too, and
# apply them ONLY to sources that live inside the harness tree. They never
# exempt anything the project wrote.
harness_root = File.expand_path("..", platform_root)
harness_ignore_path = File.join(harness_root, ".skill-content-ignore")
harness_patterns = []
harness_shown_as = "#{harness_ignore_path} (shipped with the harness)"
# In the harness's own repository the two paths are one file, already loaded.
unless File.identical?(harness_root, project_root)
  # A link to nothing counts as absent for the project's own file, but not
  # here: silently dropping the harness's exemptions shows up as confusing
  # failures on harness text the project cannot edit.
  if File.symlink?(harness_ignore_path) && !ignore_file_present?(harness_ignore_path, harness_shown_as)
    ignore_file_unreadable!(harness_shown_as, "dangling symlink (its target does not exist)")
  end
  # A project may link its ignore file to the harness's; load that once.
  unless File.identical?(harness_ignore_path, ignore_path)
    harness_patterns = load_ignore_patterns(harness_ignore_path, harness_shown_as)
  end
end
# "Shipped with the harness" means: inside the harness tree (under the harness
# root or the platform directory, symlinks resolved), and NOT inside the project
# being checked when that project itself sits inside the harness tree. The
# second half matters for a project nested in the harness's own repository — a
# sample project, or a service directory beside a vendored platform/ — whose
# files are the project's, not the harness's.
real_or_self = ->(d) { File.exist?(d) ? File.realpath(d) : File.expand_path(d) }
harness_prefixes = [harness_root, platform_root].map { |d| real_or_self.call(d) + File::SEPARATOR }.uniq
project_real = real_or_self.call(project_root) + File::SEPARATOR
project_inside_harness = harness_prefixes.any? { |prefix| project_real.start_with?(prefix) && project_real != prefix }

harness_shipped = lambda do |path|
  next false unless path.is_a?(String) && File.exist?(path)
  real = File.realpath(path)
  next false unless harness_prefixes.any? { |prefix| real.start_with?(prefix) }
  next false if project_inside_harness && real.start_with?(project_real)
  true
end

def line_exempted?(content, ignore_patterns)
  ignore_patterns.any? { |re| re.match?(content) }
end

# Gather (source_label, content_lines) tuples per FR-001 scanned-fields set.
sources = []  # each: [label_for_error, [lines_with_index]]

# Each source is [label, text, path]: the label is for messages, the path is the
# file the text came from. Ownership is decided from the path, never by parsing
# the label back apart.
def push_text(sources, label, text, path)
  return unless text.is_a?(String) && !text.empty?
  sources << [label, text, path]  # whole text — scan_source_text does line + normalized passes
end

def push_strings(sources, label, arr, path)
  Array(arr).each_with_index do |item, idx|
    next unless item.is_a?(String)
    push_text(sources, "#{label}[#{idx}]", item, path)
  end
end

active_modules.each do |mod|
  mod_id = mod["id"] || "(unknown)"
  mod_path = mod["__path"] || "(unknown)"

  # (a) module.yaml top-level scanned fields
  push_text(sources, "#{mod_path}:description", mod["description"], mod_path)
  push_text(sources, "#{mod_path}:summary", mod["summary"], mod_path)
  push_strings(sources, "#{mod_path}:reviewGates", mod["reviewGates"], mod_path)

  # (b) companionRules[].humanReview
  Array(mod["companionRules"]).each_with_index do |rule, idx|
    next unless rule.is_a?(Hash)
    push_text(sources, "#{mod_path}:companionRules[#{idx}].humanReview", rule["humanReview"], mod_path)
  end

  # (c) SKILL.md bodies referenced by recommendedSkills[]
  Array(mod["recommendedSkills"]).each do |skill_name|
    next unless skill_name.is_a?(String)
    skill_md = File.join(platform_root, "skills", skill_name, "SKILL.md")
    next unless File.exist?(skill_md)
    push_text(sources, skill_md, File.read(skill_md), skill_md)
  end

  # (d) compiledFragments[] markdown bodies
  Array(mod["compiledFragments"]).each do |frag_rel|
    next unless frag_rel.is_a?(String)
    # compiledFragments paths are repo-root-relative in current usage
    # (e.g. "platform/core/kernel/base/doctrine.md").
    candidates = [
      File.join(project_root, frag_rel),
      File.join(platform_root, "..", frag_rel)
    ]
    found = candidates.find { |c| File.exist?(c) }
    next unless found
    push_text(sources, found, File.read(found), found)
  end
end

# FR-001 addendum (audit 2026-09-01): always scan the root governance entrypoints + EVERY shipped
# SKILL.md, independent of module activation. CLAUDE.md's own load order pulls AGENTS/HARNESS/TOOLS/
# operating-principles into an agent's session at start, and any skill may be loaded on demand — so
# scanning only active modules left the highest-value prompt-injection surface uncovered.
already_scanned = sources.map { |lbl, _| lbl }
fixed_targets = %w[AGENTS.md CLAUDE.md HARNESS.md TOOLS.md docs/operating-principles.md]
                .map { |rel| File.join(project_root, rel) }
fixed_targets += Dir.glob(File.join(platform_root, "skills", "*", "SKILL.md")).sort
fixed_targets.each do |path|
  next unless File.exist?(path)
  next if already_scanned.include?(path)
  push_text(sources, path, File.read(path), path)
  already_scanned << path
end

# Scan.
violations = 0
exempted_count = 0
harness_exempted_count = 0

sources.each do |label, text, path|
  scan_source_text(text).each do |pid, hint, lineno, content, shown|
    loc = lineno ? "#{label}:#{lineno}" : "#{label}:(cross-line)"
    excerpt = shown || (content.length > 100 ? "#{content[0, 100]}…" : content)
    if line_exempted?(content, ignore_patterns)
      exempted_count += 1
      warn "ℹ exempted: #{loc}: #{pid} match in: #{excerpt}" if verbose
    elsif !harness_patterns.empty? && harness_shipped.call(path) && line_exempted?(content, harness_patterns)
      harness_exempted_count += 1
      warn "ℹ exempted (harness-shipped text, harness's own exemption): #{loc}: #{pid} match in: #{excerpt}" if verbose
    else
      warn "✗ #{loc}: #{pid} matched in: #{excerpt}"
      warn "  → #{hint}"
      warn "  → if pedagogical / documentary, add to .skill-content-ignore with justification"
      violations += 1
    end
  end
end

if violations > 0
  warn ""
  warn "✗ Skill-content validation failed: #{violations} unexempted denylist match(es) across #{sources.size} scanned source(s)."
  warn "  Default posture is BLOCK (predict-clean absorption mechanism)."
  exit 1
end

if harness_exempted_count > 0
  own = exempted_count > 0 ? "#{exempted_count} exempted via .skill-content-ignore; " : ""
  puts "✓ Skill-content validation passed (#{sources.size} sources scanned; #{own}#{harness_exempted_count} in harness-shipped text exempted by the harness's own .skill-content-ignore)."
  exit 0
end

if sources.empty?
  puts "✓ Skill-content validation passed (no scanned sources — no active modules with description/summary/reviewGates/SKILL.md/compiledFragments)."
elsif exempted_count > 0
  puts "✓ Skill-content validation passed (#{sources.size} sources scanned; #{exempted_count} exempted via .skill-content-ignore)."
else
  puts "✓ Skill-content validation passed (#{sources.size} sources scanned; zero denylist matches)."
end
exit 0
RUBY
