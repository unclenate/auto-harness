<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Domain Overlay: AWS

**Depends on:** `kernel/base`.
**Conflicts with:** None.
**Stability:** experimental.

This overlay marks a project as one that runs on Amazon Web Services. It makes the project keep an
account inventory, treats AWS infrastructure and policy files as sensitive, and asks for a record when
they change.

**Spec source:** [OPP-0074](../../../../docs/opportunities/OPP-0074-aws-project-awareness.md)

It governs what a project **records and reviews**. It does not scan AWS accounts, evaluate IAM policy,
judge an architecture, or provision anything.

---

## When to activate this module

Activate it when the repository shows any of:

- AWS infrastructure definitions: `cdk.json`, CloudFormation or SAM templates, `samconfig.toml`,
  `serverless.yml`, or Terraform using the AWS provider
- AWS build or deploy files: `buildspec.yml`, `appspec.yml`, `amplify/`, `copilot/`
- AWS credential setup in CI, such as a workflow step that configures AWS credentials
- AWS SDK use that reaches beyond a single data store (`@aws-sdk/*`, `boto3`, the AWS SDK for Go, and
  so on)

A project that only reads or writes one S3 bucket or one DynamoDB table and deploys elsewhere is covered
by `data/object-storage` or `data/document-store` and does not need this overlay.

---

## What this overlay governs

### The account inventory (required)

`docs/aws/account-inventory.md` is the one required artifact. It lists each account by alias with its
environment class, the regions in use, the infrastructure tool and where its state lives, how each
pipeline obtains its deploy role, which human roles exist and who may assume them, and where audit logs
go. Start from
[`platform/templates/aws/account-inventory.md`](../../../templates/aws/account-inventory.md).

**Account identifiers.** Name accounts by alias. Decide deliberately whether twelve-digit account
identifiers belong in the repository at all; a public repository should not carry them.

### Sensitive paths

| Group | Paths |
| --- | --- |
| Infrastructure definitions | `cdk.json`, `cdk.context.json`, `cdk/`, `cloudformation/`, `cfn/`, `template.yaml` / `template.json`, `*.template.yaml` / `*.template.json`, `samconfig.toml`, `serverless.yml`, `*.tfvars` |
| Build and deploy specs | `buildspec*.yml`, `appspec.yml`, `amplify/`, `copilot/` |
| Policy documents | `iam/`, `policies/`, and JSON files named like `*iam-policy*.json`, `*trust-policy*.json`, `*scp-policy*.json`, `*boundary-policy*.json` |

A change to any of these needs one of the following in the same change:

- an update to `docs/security/risk-register.md`
- a new or updated ADR
- an update to `docs/aws/account-inventory.md` or `docs/aws/deploy-identity.md`
- an update to `docs/ops/environment-inventory.md`, `docs/ops/release-checklist.md`, or
  `docs/ops/rollback-checklist.md`

The last group is there so that a record written for `delivery/production-saas` also satisfies this
overlay. One change should not need two records.

### What these paths do not cover

- **`infra/`, `deploy/`, and `terraform/`.** `delivery/production-saas` already owns them, for any
  provider. This overlay leaves them there. A project that keeps Terraform in those directories and
  does not use `delivery/production-saas` has no rule on them from this overlay. Record that gap in the
  risk register.
- **CDK stack sources and policy files in other locations.** Projects put these wherever they like. The
  patterns above are the common places. If yours differ, add them.
- **Bedrock AgentCore as a deployment target.** That belongs to `architectures/ai-foundry-target`.

---

## Trust tier

The overlay declares **Tier 4**: editing these files is environment construction.

**Applying** them to an account is Tier 5. An agent does not run `cdk deploy`, `sam deploy`,
`terraform apply`, `aws cloudformation deploy`, or their destroy counterparts. It proposes the change as
code, a person reviews it, and the project's pipeline applies it.

Because the overlay declares Tier 4 and not Tier 5, a prototype or low-criticality project can activate
it. The kernel's rule that Tier 5 work requires high criticality still applies through
`delivery/production-saas` for projects that have production deploy paths.

---

## Review gates

- IAM, trust-policy, and service-control-policy changes get human review.
- No long-lived access keys in the repository or in CI configuration. Pipelines obtain credentials by
  federation, and `docs/aws/deploy-identity.md` records how.
- Agents propose infrastructure changes; they do not apply them.
- Accounts are named by alias.

---

## Enforcement (operating-principles § 10)

| Claim | Level | Why |
| --- | --- | --- |
| An AWS project has an account inventory | Enforced when the module is active | `validate-required-artifacts` |
| Changes to the listed paths carry a record | Half-enforced | `validate-companions`; depends on the paths matching the project's layout and on the consumer's CI running it |
| The inventory is complete and true | Asserted-only | nothing reads the accounts |
| No stored keys; pipelines federate | Asserted-only | a review gate and an onboarding finding |
| Agents do not deploy | Asserted-only | a review gate; see below for where a mechanism is planned |

---

## Starter compositions

| Composition | Shape |
| --- | --- |
| [`aws-serverless-api-typescript.yaml`](../../../compositions/aws-serverless-api-typescript.yaml) | TypeScript API service and event-driven functions, document and object storage |
| [`aws-container-service-python-postgres.yaml`](../../../compositions/aws-container-service-python-postgres.yaml) | Python API service in containers with a relational database |

Both select `delivery/production-saas` and declare medium criticality. For a prototype, start from one
of them and change the delivery module to `delivery/prototype`. A new, empty project goes through the
discovery baseline first, as the onboarding skill describes.

---

## Related modules

| Module | Relationship |
| --- | --- |
| `delivery/production-saas` | Owns `infra/`, `deploy/`, `terraform/`, and CI workflow paths. Usually active alongside this overlay in production projects. |
| `data/object-storage`, `data/document-store`, `data/relational-sql` | Cover S3, DynamoDB, and RDS as data stores. |
| `architectures/event-driven`, `architectures/api-service` | Common architecture choices for AWS serverless and container services. |
| `architectures/ai-foundry-target` | Covers Bedrock AgentCore as a deployment target. |

Two related pieces are designed and not yet built:

- An `agents/aws-mcp` binding that governs an AI assistant's own access to AWS, taking its accounts and
  regions from this inventory
  ([PRD-0042](../../../../docs/requirements/PRD-0042-aws-mcp-governance-binding.md)).
- A cryptographic inventory covering TLS policies and key specs
  ([OPP-0073](../../../../docs/opportunities/OPP-0073-post-quantum-crypto-agility.md)).

## Related

- [OPP-0074](../../../../docs/opportunities/OPP-0074-aws-project-awareness.md) — originating record
- [`platform/templates/aws/`](../../../templates/aws/README.md) — templates
- [`harness-onboarding`](../../../skills/harness-onboarding/SKILL.md) — AWS signals and findings in the
  repository assessment
