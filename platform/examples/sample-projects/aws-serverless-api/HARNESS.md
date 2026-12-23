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

# HARNESS.md

This sample project demonstrates a harness-governed project that **runs on AWS**
and lets an **AI assistant read from AWS** through the managed AWS MCP Server. It
models a fictional "field-notes" API: an HTTP API in front of Lambda functions, a
DynamoDB table, an S3 bucket for attachments, and an SQS queue.

**Everything here is invented.** There is no such service, account, or role. The
account identifier in the policy documents is AWS's published example value. No
policy in this sample has been deployed or run in an AWS account.

The project uses the manifest at `harness.manifest.yaml` and composes:

- `kernel/base` — governance floor
- `stacks/node-typescript` — TypeScript implementation
- `architectures/api-service` — HTTP API
- `delivery/prototype` — early-validation delivery posture
- `management/interview-driven` — single PRD and plan
- `management/crypto-agility` — cryptographic inventory and posture (the second trial of that format)
- `domains/aws` — AWS project overlay (the account inventory)
- `agents/base`, `agents/claude-code` — assistant packs
- `agents/aws-mcp` — assistant access to AWS (the posture and the agent role)

The AWS artifacts:

- `docs/aws/account-inventory.md` — accounts, deploy roles, human roles, logging
- `docs/aws/deploy-identity.md` — how the pipeline gets credentials
- `docs/aws/aws-mcp-posture.md` — how the assistant reaches AWS and what limits it
- `docs/aws/aws-mcp-risk-register.md` — risks of assistant access
- `iam/aws-mcp/` — the agent role's policy, boundary, and trust documents, and the
  human role's trust and exclusions
- `.mcp.json` and `.claude/settings.json` — the client configuration
- `docs/crypto/` — the cryptographic inventory and migration posture

What building this sample found is recorded in
[`docs/aws/template-findings.md`](docs/aws/template-findings.md).

See:

- [`platform/profiles/domains/aws/README.md`](../../../profiles/domains/aws/README.md)
- [`platform/agents/aws-mcp/README.md`](../../../agents/aws-mcp/README.md)
- [`platform/skills/harness-aws/SKILL.md`](../../../skills/harness-aws/SKILL.md)
