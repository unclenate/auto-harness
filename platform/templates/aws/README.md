<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

# AWS Template Family

Templates for projects that run on Amazon Web Services. Used by the `domains/aws` module.

| Template | Purpose | Required by `domains/aws` |
|----------|---------|---------------------------|
| `account-inventory.md` | Accounts by alias and environment class, regions, infrastructure tool and state, deploy and human roles, audit logging | Yes |
| `deploy-identity.md` | How each pipeline obtains AWS credentials, and what each deploy role can reach | Optional |
| `risk-register-aws.md` | AWS-specific risks to carry alongside the main risk register | Optional |

## Assistant access through the AWS MCP Server

Used by the `agents/aws-mcp` module. Everything here is reference material: no
validator checks it yet (PRD-0042 Stage 1).

| Template | Purpose | Required by `agents/aws-mcp` |
|----------|---------|------------------------------|
| `aws-mcp-posture.md` | Accounts, services in scope, the agent role, credential isolation, write path, host, and audit | Yes |
| `risk-register-aws-mcp.md` | Risks specific to assistant access | Optional |
| `aws-mcp-agent-policy.json` | The agent role's policy: action ceiling, deny set, region and account denies, enumerated allow | Reference |
| `aws-mcp-agent-boundary.json` | The agent role's permissions boundary: the enumerated allow alone, so it fits a managed policy | Reference |
| `aws-mcp-agent-trust.json` | The agent role's trust policy | Reference |
| `aws-mcp-human-role-trust.json` | Trust policy for a human-assumed write role: named people, MFA, source identity | Reference |
| `aws-mcp-human-role-exclusions.json` | Denies attached to the human-assumed role: identity, organization, and audit-plane changes | Reference |

Copy the posture to `docs/aws/` and the JSON documents to `iam/aws-mcp/`, dropping the
`aws-mcp-` prefix. Read
[`platform/agents/aws-mcp/README.md`](../../agents/aws-mcp/README.md) before filling
them in: it explains each statement and what has and has not been tested.

## How to Use

1. Add `domains/aws` to your `harness.manifest.yaml`.
2. Copy `account-inventory.md` into your project's `docs/aws/` directory.
3. Fill every `[[PLACEHOLDER_NAME]]` before committing — the placeholder validator
   will catch any you miss.
4. Add the optional templates when the project has a deploy pipeline or a production account.

## Account identifiers

Name accounts by alias. A public repository should not carry twelve-digit AWS account
identifiers, and a private one should decide deliberately whether it does.

## Related

- Module: [`platform/profiles/domains/aws/`](../../profiles/domains/aws/README.md)
- Onboarding: [`platform/skills/harness-onboarding/SKILL.md`](../../skills/harness-onboarding/SKILL.md)
