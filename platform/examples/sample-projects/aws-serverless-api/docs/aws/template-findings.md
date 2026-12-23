<!--
NOTE: This is an auto-harness sample-project file (reference implementation).
If you copy this file into your own project, replace the SPDX/copyright
header below with your own — running
`bash platform/bootstrap/set-consumer-headers.sh` from your project root
after the copy will do this for you.
-->

<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# What building this sample found

This sample was built on 2026-12-20 by filling in the `domains/aws` and
`agents/aws-mcp` templates with invented values. It is the first time anyone has
filled them in. Nothing here was deployed or run in an AWS account, so these are
findings about the templates and the design, not about AWS's behavior.

A fictional project is not adoption. It does not meet any PRD-0042 exit condition.

## What worked

- The manifest, module graph, required artifacts, agent pack, trust tier, and
  sensitive-path validators pass with `domains/aws` and `agents/aws-mcp` active on a
  low-criticality prototype.
- Every placeholder in the five filled templates could be filled.
- In a throwaway repository, changing `.mcp.json`, the posture, or the agent policy
  with no record failed the companion check, and adding a risk-register entry
  passed it.
- The agent policy for seven services (47 admitted actions) is 7,031 characters with the current deny set (6,742 when first built),
  inside the 10,240 inline limit. The boundary document is 1,383.

## Findings

| # | Finding | Where it bites |
|---|---------|----------------|
| 1 | **The full policy does not fit a boundary even for a small project.** More than 6,700 characters against the 6,144 managed-policy limit, for seven services. The separate boundary document is needed by nearly everyone, not only large projects. | `agents/aws-mcp` README |
| 2 | **"Only the agent role is resolvable" has no answer for how the role is obtained.** Assuming a role needs a starting credential, which is itself resolvable. This sample injects session credentials from a launcher outside the container; the templates do not describe that, and the trust template gives no guidance on who the principal should be. | posture template; trust template |
| 3 | **The human trust template does not bind a person to their own source identity.** With one statement listing several people, any of them can set any listed identity. This sample uses one statement per person. | `aws-mcp-human-role-trust.json` |
| 4 | **The posture cannot say which read set was hashed.** `read_set_sha256` here is the hash of the whole candidates file, which changes whenever any action is nominated, even in a service this project does not use. A per-service or admitted-only digest is needed before a validator can compare it. | posture template; PRD-0042 Stage 2 |
| 5 | **A serverless project cannot see its own API or list its functions.** API Gateway is not in wave 1, and listing Lambda functions was left out because it returns environment variables. The assistant can read a function's policy or concurrency only if told its name. | read set |
| 6 | **The posture has no place for an account with no assistant access.** The production account appears in the inventory and not in the posture, so the rule "a production account requires high criticality" does not see it. That is the right outcome here, but it is by omission. | posture template |
| 7 | **The proxy should be pinned by its CLI package.** The project publishes `mcp-proxy-for-aws-cli`, which freezes its dependencies; the README names only a version. | `agents/aws-mcp` README |
| 8 | **Multi-profile can be switched on by an environment variable.** `AWS_MCP_PROXY_PROFILES` overrides the `--profile` flag. In `.mcp.json` it is under a sensitive path; in a shell profile it is not. | `agents/aws-mcp` README; Stage 3 |
| 9 | **A region deny with one declared region refuses the global STS endpoint.** `sts:GetCallerIdentity` works only against the regional endpoint. Untested. | policy template notes |
| 10 | **One edit to `.claude/settings.json` fires three companion rules** with different satisfiers: `agents/aws-mcp` wants a risk-register entry, `agents/claude-code` wants `AGENTS.md`, an ADR, or a PRD, and touching `AGENTS.md` then fires the kernel's own rule. Only an ADR satisfies all three at once. | `agents/aws-mcp` module |
| 11 | **A change under `iam/aws-mcp/` fires both AWS modules' rules.** Updating the account inventory satisfies `domains/aws` and not `agents/aws-mcp`. Intended, but worth saying in the README. | both module READMEs |
| 12 | **`deploy-identity.md` assumes one pipeline and one account per row.** Two accounts had to share cells. | `deploy-identity.md` template |

## Status of each finding

| # | Status on 2026-12-20 |
|---|----------------------|
| 1, 7, 8, 9, 10, 11 | Stated in the `agents/aws-mcp` README |
| 3 | Fixed in the template: one person per statement |
| 5 | Stated in the README; API Gateway waits for wave 2 |
| 6, 12 | Stated in the posture and deploy-identity templates |
| 2 | Design recorded 2026-12-22, untested: a launcher outside the environment assumes the role and passes in session credentials. In the README and the posture template |
| 4 | Design recorded 2026-12-22, not built: the hash covers admitted actions for the declared services only. In the posture template; computing it is PRD-0042 Stage 2 |

## Not tested here

Any policy against AWS. The Claude Code permission rules in `.claude/settings.json`
are illustrative: the tool names follow the host's naming for MCP tools and were
not exercised against a connected server.
