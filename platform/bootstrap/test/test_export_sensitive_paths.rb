# Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
# SPDX-License-Identifier: MIT OR Apache-2.0
# Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
require "minitest/autorun"
require "open3"
require "json"
require "shellwords"
require "tmpdir"

# ---------------------------------------------------------------------------
# Integration tests for platform/bootstrap/export-sensitive-paths.sh
#
# The tool reads module definitions from the real platform/ tree, so these
# tests write a scratch manifest and assert against modules that ship.
#
# Run: ruby platform/bootstrap/test/test_export_sensitive_paths.rb
# ---------------------------------------------------------------------------
class TestExportSensitivePaths < Minitest::Test
  SCRIPT = File.expand_path("../export-sensitive-paths.sh", __dir__)

  MANIFEST = <<~YAML
    schemaVersion: 1
    project:
      id: t
      name: t
      maturity: prototype
      criticality: low
    modules:
      core:
        - kernel/base
      domains:
        - aws
      agents:
        - base
        - aws-mcp
  YAML

  def run_tool(*args)
    out, err, status = Open3.capture3("bash", SCRIPT, *args)
    [out, err, status.exitstatus]
  end

  def with_manifest(body = MANIFEST)
    Dir.mktmpdir do |tmp|
      path = File.join(tmp, "harness.manifest.yaml")
      File.write(path, body)
      yield path
    end
  end

  def test_text_lists_patterns_from_every_active_module
    with_manifest do |m|
      out, _err, code = run_tool(m)
      assert_equal 0, code
      lines = out.split("\n")
      assert_includes lines, "^HARNESS\\.md$"            # kernel/base
      assert_includes lines, "^iam/"                      # domains/aws
      assert_includes lines, "^iam/aws-mcp/"              # agents/aws-mcp
      assert_equal lines.uniq, lines, "text output must be distinct"
    end
  end

  def test_json_names_the_declaring_module
    with_manifest do |m|
      out, _err, code = run_tool("--format", "json", m)
      assert_equal 0, code
      entries = JSON.parse(out)
      hit = entries.find { |e| e["pattern"] == "^iam/aws-mcp/" }
      assert_equal "aws-mcp", hit["module"]
      refute_empty hit["description"]
    end
  end

  def test_acp_flags_round_trip_to_the_text_list
    with_manifest do |m|
      text, = run_tool(m)
      flags, _err, code = run_tool("--format=acp-flags", m)
      assert_equal 0, code
      parsed = flags.split("\n").map { |l| Shellwords.split(l) }
      assert(parsed.all? { |p| p.first == "--sensitive" && p.length == 2 })
      assert_equal text.split("\n"), parsed.map(&:last)
    end
  end

  def test_inactive_module_patterns_are_absent
    with_manifest(MANIFEST.sub("  domains:\n    - aws\n", "")) do |m|
      out, = run_tool(m)
      refute_includes out.split("\n"), "^cdk/"
    end
  end

  def test_missing_manifest_is_a_usage_error
    _out, err, code = run_tool("/nonexistent/harness.manifest.yaml")
    assert_equal 2, code
    assert_match(/Manifest not found/, err)
  end

  def test_unknown_module_is_a_usage_error
    with_manifest(MANIFEST.sub("- aws-mcp", "- no-such-pack")) do |m|
      _out, err, code = run_tool(m)
      assert_equal 2, code
      assert_match(/Missing module definition/, err)
    end
  end

  def test_unknown_format_is_a_usage_error
    with_manifest do |m|
      _out, err, code = run_tool("--format", "yaml", m)
      assert_equal 2, code
      assert_match(/unknown format/, err)
    end
  end

  def test_help_exits_zero
    out, _err, code = run_tool("--help")
    assert_equal 0, code
    assert_match(/export-sensitive-paths\.sh/, out)
  end
end
