<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Examples

Working examples that demonstrate how harnessed projects look in practice. These are
illustrative — they show real content, not placeholder tokens — but they are not
canonical governance. For authoritative definitions, see the kernel and module READMEs.

---

## Composed Entrypoints

Sample `HARNESS.md`, `AGENTS.md`, and `CLAUDE.md` files showing how a project's root
agent adapter files reference the harness governance contract.

- [HARNESS.md](composed-entrypoints/HARNESS.md)
- [AGENTS.md](composed-entrypoints/AGENTS.md)
- [CLAUDE.md](composed-entrypoints/CLAUDE.md)

## Node Web SaaS Postgres

A complete sample project with all governance artifacts filled in. Demonstrates a
Node/TypeScript web app with PostgreSQL, using the `node-web-saas-postgres` composition.

**Root files:**

- [HARNESS.md](sample-projects/node-web-saas-postgres/HARNESS.md)
- [AGENTS.md](sample-projects/node-web-saas-postgres/AGENTS.md)
- [CLAUDE.md](sample-projects/node-web-saas-postgres/CLAUDE.md)
- [harness.manifest.yaml](sample-projects/node-web-saas-postgres/harness.manifest.yaml)

**Governance artifacts:**

- Discovery: [Intake Questionnaire](sample-projects/node-web-saas-postgres/docs/discovery/intake-questionnaire.md), [MVP Scope](sample-projects/node-web-saas-postgres/docs/discovery/mvp-scope.md)
- Product: [Problem Statement](sample-projects/node-web-saas-postgres/docs/product/problem-statement.md), [Personas](sample-projects/node-web-saas-postgres/docs/product/personas.md), [Requirements](sample-projects/node-web-saas-postgres/docs/product/requirements.md), [Release Intent](sample-projects/node-web-saas-postgres/docs/product/release-intent.md)
- Architecture: [Overview](sample-projects/node-web-saas-postgres/docs/architecture/overview.md)
- Database: [Migration Readiness](sample-projects/node-web-saas-postgres/docs/database/migration-readiness.md)
- Security: [Risk Register](sample-projects/node-web-saas-postgres/docs/security/risk-register.md)
- Operations: [Environment Inventory](sample-projects/node-web-saas-postgres/docs/ops/environment-inventory.md), [Release Checklist](sample-projects/node-web-saas-postgres/docs/ops/release-checklist.md), [Rollback Checklist](sample-projects/node-web-saas-postgres/docs/ops/rollback-checklist.md)
- Project: [Scope Plan](sample-projects/node-web-saas-postgres/docs/project/scope-plan.md), [Milestones](sample-projects/node-web-saas-postgres/docs/project/milestones.md), [Change Log](sample-projects/node-web-saas-postgres/docs/project/change-log.md), [Dependency Log](sample-projects/node-web-saas-postgres/docs/project/dependency-log.md)
- Governance: [Operating Principles](sample-projects/node-web-saas-postgres/docs/operating-principles.md)

## AWS Serverless API

A fictional project that runs on AWS and lets an AI assistant read from it. It fills in the
`domains/aws` and `agents/aws-mcp` templates with invented values, including an agent policy
built from the admitted read actions for seven services. Nothing in it has been deployed.

- [HARNESS.md](sample-projects/aws-serverless-api/HARNESS.md)
- [harness.manifest.yaml](sample-projects/aws-serverless-api/harness.manifest.yaml)
- AWS: [Account Inventory](sample-projects/aws-serverless-api/docs/aws/account-inventory.md), [Deploy Identity](sample-projects/aws-serverless-api/docs/aws/deploy-identity.md), [Assistant Access Posture](sample-projects/aws-serverless-api/docs/aws/aws-mcp-posture.md), [Risk Register](sample-projects/aws-serverless-api/docs/aws/aws-mcp-risk-register.md)
- [What building this sample found](sample-projects/aws-serverless-api/docs/aws/template-findings.md)

## Interview-Driven Hackathon

A project governed with the `management/interview-driven` overlay: one product requirements
document and one plan in place of the multi-file product and project set.

- [HARNESS.md](sample-projects/interview-driven-hackathon/HARNESS.md)
- [harness.manifest.yaml](sample-projects/interview-driven-hackathon/harness.manifest.yaml)

## Agentic UI Starter

A SaaS web app that ships an in-product agentic interface: a copilot sidebar and a small
generative-UI surface, governed with `domains/agentic-interfaces`.

- [HARNESS.md](sample-projects/agentic-ui-starter/HARNESS.md)
- [harness.manifest.yaml](sample-projects/agentic-ui-starter/harness.manifest.yaml)

## MCP Server Starter

A project that produces an MCP server, with three example tools at different trust tiers,
governed with `architectures/mcp-server`.

- [HARNESS.md](sample-projects/mcp-server-starter/HARNESS.md)
- [harness.manifest.yaml](sample-projects/mcp-server-starter/harness.manifest.yaml)

## Submodule Consumer

What a consumer repository looks like after it adds auto-harness as a git submodule. A
static demonstration, not something to clone and run.

- [README.md](sample-projects/submodule-consumer/README.md)
- [HARNESS.md](sample-projects/submodule-consumer/HARNESS.md)
- [harness.manifest.yaml](sample-projects/submodule-consumer/harness.manifest.yaml)
