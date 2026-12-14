<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# OPP-0074 — AWS project awareness: instantiate, assess, and onboard AWS-based projects with a `domains/aws` provider overlay

**Status:** accepted
**Owner:** @unclenate
**Created:** 2026-12-04
**Last Updated:** 2026-12-13 *(the `harness-aws` skill, shipped with PRD-0042 Stage 1)*
**Confidence:** medium (the gap is read from the repo on 2026-12-04; the design follows a shape the catalog already has in `domains/supabase`; the detection signals and the tier question are untested against a real AWS project)

---

## Thesis

The harness can govern an AI assistant's access to AWS (OPP-0072, PRD-0042) but it cannot recognize an AWS
project. An assistant running the onboarding assessment against a repository full of CDK stacks, SAM
templates, and IAM policy files today finds "infrastructure as code" if there is a `terraform/` directory and
nothing otherwise. No module says "this project runs on AWS", no composition starts one, and no artifact
records which accounts, regions, and deploy identities a project has.

The maintainer set the requirement on 2026-12-04: AI assistants will call AWS in the first consumer project,
**and** the harness must be able to instantiate, assess, and onboard any AWS-based project. The first half is
PRD-0042. This record proposes the second half: a provider overlay, `domains/aws`, with the onboarding
signals, compositions, and templates that make AWS a recognized kind of project.

The two halves share one fact base. The accounts and regions a project declares for itself are the same ones
the assistant's role is scoped to, so the account inventory proposed here is the upstream of the posture
PRD-0042 defines.

Three words in the requirement, as this record reads them:

- **Assess** means reading a repository and reporting what is there and what is missing. It never touches an
  AWS account.
- **Onboard** means composing a manifest for an existing AWS project and working its gaps down.
- **Instantiate** means starting a new governed repository for an AWS project from a composition. It does not
  mean creating AWS resources. Those are created by the project's own reviewed pipeline, and are Tier 4 or
  Tier 5 actions for any assistant.

## Origin / Evidence

Read from the tracked tree on 2026-12-04:

- **Onboarding signals.** The `harness-onboarding` skill's repository inventory recognizes `terraform/` and
  `*.tf` as infrastructure as code and an S3 SDK import as object storage. It has no signal for CDK,
  CloudFormation, SAM, the Serverless Framework, CodeBuild or CodeDeploy files, Amplify, Copilot, AWS SDK use
  in general, or AWS credential setup in CI.
- **Catalog.** No module is selected by "the project runs on AWS". `delivery/production-saas` treats
  `^terraform/`, `^deploy/`, and `^infra/` as sensitive, for any provider. `architectures/ai-foundry-target`
  names AWS Bedrock AgentCore as one deployment target among several. `data/object-storage` and
  `data/document-store` cover S3 and DynamoDB as data stores.
- **Discovery.** The discovery-to-composition matrix mentions AWS once, as an example answer to "delivery
  target".
- **Compositions and samples.** None of the seventeen compositions or five sample projects mentions AWS.
- **Precedent.** `domains/supabase` is a provider overlay of the shape proposed here: sensitive paths on the
  provider's configuration, a companion rule requiring a security or decision record, and a review gate. It
  has no required artifact and no detection beyond a directory and an import.
- **Related records.** PRD-0042 puts shared material under `platform/templates/aws/` and creates a
  `harness-aws` skill. OPP-0073 proposes recording a project's TLS policies and key specs.

Outside the repo: AWS's own agent toolkit ships skills that teach an assistant CDK, CloudFormation, IAM,
serverless, containers, and more. The harness has no reason to repeat that. What it adds is what those skills
do not carry: which paths are sensitive, what record a change needs, and what an assistant may not do without
a person.

## What is proposed

**1. Module `domains/aws`.** `platform/profiles/domains/aws/` with `module.yaml` and `README.md`, depending on
`kernel/base` only, so it composes with any stack, architecture, data, and delivery choice.

- **Sensitive paths**, covering what `delivery/production-saas` does not: CDK (`cdk.json`, stack sources),
  CloudFormation and SAM templates, `samconfig.toml`, `serverless.yml`, Terraform and its variable files
  wherever they live, `buildspec.yml` and `appspec.yml`, `amplify/`, `copilot/`, and IAM, trust, and
  service-control policy documents.
- **Companion rule.** A change to those paths needs a risk-register entry, an ADR, or an update to the
  account inventory or the environment inventory in the same change.
- **Review gates.** IAM and trust-policy changes get human review. Long-lived access keys are not committed
  or placed in CI configuration; pipelines obtain credentials by federation. An assistant does not apply,
  deploy, or destroy infrastructure; it proposes the change as code.

**2. The account inventory (required artifact).** `docs/aws/account-inventory.md`: each account with its
environment class (sandbox, non-production, production); permitted regions; the infrastructure tool and
where its state lives; how each pipeline obtains its deploy role; who can assume which human role; and where
audit logs go. Accounts are named by alias. The template tells the project to decide whether account
identifiers belong in the repository at all, and a public repository should not carry them.

PRD-0042's posture then refers to this inventory for accounts and regions and does not restate them.

**3. Onboarding: assess and onboard.** Additions to the `harness-onboarding` skill and the discovery matrix:

- An **AWS signals** block in the repository inventory: the infrastructure tool in use, AWS SDK imports by
  language, AWS credential setup in CI workflows and whether it uses federation or stored keys, build and
  deploy specification files, and a committed MCP client configuration naming an AWS server.
- **Findings** the gap analysis reports for an AWS project: no account inventory; stored access keys in CI;
  a committed credentials file or an access-key pattern in the tree; infrastructure paths outside what any
  active module marks sensitive; an AWS MCP server configured with no `agents/aws-mcp` posture.
- **Catalog rows** for `domains/aws` and, once it ships, `agents/aws-mcp`, with what selects each.
- The assessment reads the repository only. Assessing a live account is a separate act that needs AWS access,
  and for an assistant that access is exactly what PRD-0042 governs.

**4. Instantiate: compositions.** Two starter compositions, chosen to cover the common shapes and to be
exercised in the sample-project CI loop:

- a serverless API (a TypeScript API service, a document or object store, `domains/aws`);
- a containerized service with a relational database (Python, `data/relational-sql`, `domains/aws`).

Each selects a delivery module and an agent pack as existing compositions do. A new, empty project still goes
through the discovery baseline first, as the onboarding skill already requires.

**5. Templates.** Under `platform/templates/aws/`, alongside PRD-0042's: the account inventory, a
deploy-identity record (federation setup and the roles it can reach), and an AWS section for the risk
register. PRD-0042 Stage 1 and this record create that directory together, whichever lands first.

**6. Skill.** One `harness-aws` skill with two parts: working in an AWS project (this record), and an
assistant's own access to AWS (PRD-0042). It points to AWS's skills for how to build and holds only the
governance.

### What this deliberately does not do

- It does not scan AWS accounts, evaluate IAM policies, or judge an architecture.
- It does not provision anything in AWS.
- It adds no validator in the first version. Required-artifact and companion-rule checks already run. A shape
  check for the account inventory is a candidate once PRD-0042's validator exists and needs to read it.
- It does not take over `^terraform/`, `^deploy/`, or `^infra/` from `delivery/production-saas`, or Bedrock
  AgentCore from `architectures/ai-foundry-target`.

### Enforcement (operating-principles § 10)

| Claim | Level | Why |
|---|---|---|
| An AWS project has an account inventory | Enforced when the module is active | required-artifact check |
| Changes to AWS infrastructure paths carry a record | Half-enforced | companion rule; depends on the paths matching the project's layout and on consumer CI |
| The inventory is complete and true | Asserted-only | nothing reads the accounts |
| No stored keys; pipelines federate | Asserted-only | a review gate and an onboarding finding; no mechanism |
| Assistants do not deploy | Asserted-only here | becomes Half-enforced through PRD-0042 where that binding is active |
| Onboarding recognizes an AWS project | Asserted-only | skill guidance an assistant follows; not mechanized |

## Why Now

- The maintainer asked for it, with a first AWS project under way.
- PRD-0042 Stage 1 is the next build and creates the template directory and the skill this record shares.
  Designing both together avoids restructuring either.
- The assistant-access binding is of little use to a project the harness cannot first recognize and onboard.

## Risks / Open Questions

1. **The tier rule may lock out small projects.** `validate-trust-tier.sh` infers Tier 5 from infrastructure
   paths such as `^infra/`, and a declared Tier 5 on a consumer-selected module requires
   `project.criticality` of `high` or `critical`. A prototype on AWS could then not activate the module. The
   build must check this first; the answer may be a lower declared tier with the Tier 5 paths left to
   `delivery/production-saas`, or a change to the rule, which is an ADR.
2. **Path patterns will not fit every layout.** CDK stacks and policy documents live wherever a project puts
   them. The module ships common patterns and the README says how a project adds its own.
3. **Overlap with `delivery/production-saas`.** Both would fire on a Terraform change. Two rules asking for
   two records on one change is noise; the build should make either record satisfy both.
4. **A required artifact on a brownfield repo.** Onboarding an existing project makes the inventory a gap
   until it is written. That is the intended pressure, and the lite manifest's disabled validations already
   provide the ramp.
5. **Account identifiers in a public repository.** The inventory uses aliases, and the redaction validator
   does not look for account identifiers today. Whether it should is a separate question.
6. **How many compositions.** Two are proposed. Each one added is another thing to keep green.
7. **Whether this needs its own PRD.** The work is declarative and follows `domains/supabase`. The
   recommendation is to build it directly from this record in two PRs (module, templates, and onboarding;
   then compositions), and to do the first before or together with PRD-0042 Stage 1.
8. **Other clouds.** Nothing here is reusable for another provider except the shape. That is acceptable for a
   first provider overlay and should be revisited when a second is asked for.

## Disposition

**Accepted 2026-12-07** by the maintainer. It is built directly from this record, without a PRD, in two PRs as
open question 7 recommends: the module, the account inventory, the templates, and the onboarding additions;
then the compositions. The first PR starts by settling open question 1, the Tier 5 criticality rule, because
the module cannot be activated by a small project until that is answered.

The maintainer also decided on 2026-12-07 that the assistant's reviewed read set targets the whole AWS
catalog in ranked order (PRD-0042). The onboarding signals in part 3 follow the same ranking where they name
individual services.

**First build PR (2026-12-13).** Shipped: `platform/profiles/domains/aws/` (module and README), the
account inventory, deploy-identity, and AWS risk-register templates under `platform/templates/aws/`, the AWS
signals and findings in the `harness-onboarding` skill, and the catalog, matrix, and count registrations.

Open question 1 is answered. The Tier 5 criticality rule applies only to a module that *declares* Tier 5, and
the validator infers a tier by testing a module's sensitive-path patterns against fixed sample paths. The
module declares Tier 4 (editing infrastructure definitions is environment construction) and leaves `infra/`,
`deploy/`, and `terraform/` with `delivery/production-saas`, so none of its patterns match a Tier 5 sample.
Tested on a throwaway manifest with `criticality: low` and `delivery/prototype`: the manifest, module-graph,
trust-tier, and sensitive-path validators pass, and the required-artifact validator fails until
`docs/aws/account-inventory.md` exists. The cost is that Terraform kept in those three directories by a
project not using `delivery/production-saas` gets no rule from this module; the README says so.

Open question 3 is answered in part: the companion rule accepts the records `delivery/production-saas` asks
for, so one record satisfies both.

Not in the first PR: the two compositions, and the `harness-aws` skill, which ships with PRD-0042 Stage 1
so that one skill carries both halves.

**Second build PR (2026-12-13).** Shipped the two starter compositions, `aws-serverless-api-typescript` and
`aws-container-service-python-postgres`, with their index rows. Each passes the manifest, module-graph,
trust-tier, and sensitive-path validators; CI runs the sensitive-path check over every shipped composition.
Neither has a sample project, so nothing exercises them with filled-in artifacts; a sample project is the
remaining piece of part 4 and is not scheduled. With this PR the work this record proposed is built, apart
from the skill.

**The skill (2026-12-13).** `harness-aws` ships with the first PRD-0042 Stage 1 PR. Part 1 is this record's
half: read the account inventory first, editing infrastructure is not applying it, name accounts by alias.
`domains/aws` now recommends it. That completes what this record proposed.

## Promotion

Built from this record (OPP-direct); no PRD. The assistant-access half is
[PRD-0042](../requirements/PRD-0042-aws-mcp-governance-binding.md).
