<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# PRD-0042: AWS MCP Server Governance Binding — `agents/aws-mcp`

**Version:** 1.5 | **Owner:** @unclenate | **Last Updated:** 2026-12-22 | **Review Cycle:** On-change

**Status:** Accepted (2026-12-16)
**Date:** 2026-12-03
**Author:** @unclenate
**Reviewers:** @unclenate

## Cross-references

- Promoting OPP: [OPP-0072](../opportunities/OPP-0072-aws-governance-binding.md) — `accepted` 2026-12-03. That record holds the design, the two account tests, the review findings, and the open list. This PRD does not restate them; it stages the build and fixes what each stage must prove.
- Posture precedent: [PRD-0037](PRD-0037-acp-governance-bridge.md) and [PRD-0038](PRD-0038-acp-governance-proxy-reference.md) — `agents/acp`, a declarative contract with reference material and a conformance test.
- Validator precedent: `platform/validators/validate-foundry-target.sh` — opt-in, gated on a required artifact.
- Related: [OPP-0073](../opportunities/OPP-0073-post-quantum-crypto-agility.md) — records what a project uses for cryptography on AWS. This PRD governs what an agent may call. Neither depends on the other.
- Governed target: the managed AWS MCP Server and its proxy ([user guide](https://docs.aws.amazon.com/agent-toolkit/latest/userguide/), [toolkit](https://github.com/aws/agent-toolkit-for-aws), [proxy](https://github.com/aws/mcp-proxy-for-aws)).

## Overview

An agent connected to the AWS MCP Server runs AWS API calls by submitting a Python script to one tool,
`aws___run_script`. The agent host sees the script text and cannot tell which operations it will run, so
per-operation control at the host is not possible. The only place the calls can be limited is IAM.

OPP-0072 proposes that the harness ship a binding for this: a declared posture, a dedicated agent role whose
limits are explicit denies, no write role within the agent's reach, a host binding that tiers the tools flatly
and records scripts, and a validator that generates the policy from reviewed inputs and compares it with what
is committed and deployed. The harness does not vendor or run the toolkit.

The design is in its third revision and mostly untested: one of nine parts has been exercised, by hand, in a
sandbox account. This PRD therefore builds it in four stages, each of which must be used by the first consumer
(an AWS project now under way) before the next begins. Operating-principles § 9 requires that order: ship the
contract, see it adopted, then build enforcement on it.

**Correction, 2026-12-20.** There is no first consumer. The maintainer clarified that the AWS work prepares
for future AWS projects and apps; no AWS project is under way. Earlier statements here and in OPP-0072 that
one exists came from a misreading of "we are working on an AWS project", which meant this work. Consequences:

- Stage 1's harness side is shipped (module, templates, skill, deny set, wave 1 of the read set). Its exit
  condition, a filled-in posture and a deployed role in a real project, is **not met and cannot be met yet**.
- **Stages 2, 3, and 4 are paused.** Each was gated on real use of the stage before it, and operating-principles
  § 9 is the reason for that gate. Building the generator and validator now would be building enforcement on a
  contract nobody has used.
- The answer recorded on 2026-12-04, that assistants will call AWS in the first consumer project, should be
  read as the intended use when a project exists.
- A fictional sample project can exercise the templates and find mistakes in them. It is not adoption and
  does not meet an exit condition.

## Goals & Non-Goals

**Goals:**

- Ship `platform/agents/aws-mcp/` as an opt-in agent module, not active on this repo's manifest.
- Ship the posture contract and reference policy material first, with no validator, and have the first
  consumer fill it in.
- Ship a policy generator and the repo-mode validator second, with the test corpus OPP-0072 specifies.
- Ship a reference host binding for Claude Code third.
- Ship the live-mode check and attestation last.
- State, at every stage, which claims are checked and which are only asserted.

**Non-Goals:**

- **An approval step for agent-driven writes.** OPP-0072 found no channel in this repo that an agent cannot
  also reach, and decided against building one. Writes go through the consumer's reviewed pipeline.
- **The OAuth connection paths.** Only the SigV4 proxy path is supported.
- **Other AWS-managed MCP servers** (the EKS and ECS previews). One module, one server, in this PRD.
- **Interpreting IAM policy.** The validator generates and compares. It never decides what an arbitrary policy
  permits.
- **Activating the module on the harness itself.** This repo has no AWS surface.
- **A service control policy.** Offered as an optional template; not required and not tested here.

## Stages

Each stage is one or more PRs, each held at the merge gate. A stage is complete when its exit condition is
met, and the next does not start before that.

### Stage 1 — Contract and reference material (no validator)

- The module: `module.yaml` and `README.md`, with a low declared tier and an equal low ceiling, the
  sensitive paths and companion rule from OPP-0072 part 8, and review gates stating the role model.
- Templates under `platform/templates/aws/`: the posture, the agent deny set, wave 1 of the reviewed read set, a
  hand-written reference agent policy and trust policy, a risk register, and an AWS entry for the
  consumer-facing tools template.
- A `harness-aws` skill carrying the tool tiers, the role model, the untrusted-input rules, and what the audit
  plane does and does not record.
- Registration across the catalog surfaces (see Technical Constraints).

**Exit condition:** the first consumer has a filled-in posture and a deployed agent role built from the
templates, and the problems found doing so are recorded in OPP-0072 or a follow-up. Everything in this stage
is Asserted-only, and the module's README says so.

### Stage 2 — Generator and repo-mode validator

- A reference generator that produces the agent policy and trust documents from the posture, the reviewed read
  set, and the deny set. Python, standard library only, following the reference tools already in this repo.
- `validate-aws-mcp-posture.sh` in repo mode: posture shape; regenerate and fail on any difference; snapshot
  and read-set hashes; every reviewed action exists in the snapshot and none is in the deny set; a manifest
  declaring a `production` account has `project.criticality` of `high` or `critical`.
- The tests OPP-0072 lists: the canary corpus, shape rejection, default deny with a failing snapshot bump, and
  failure on malformed or missing documents.
- The generated policy must be shown to fit the measured limits (6,144 characters managed, 10,240 inline) for
  a project declaring a handful of wave 1 services, and the generator must fall back to the service ceiling, and say so, when it does not.

**Exit condition:** the first consumer's committed policy is the generated one and passes repo mode in its own
CI; and one account test, run with the maintainer's explicit go-ahead, confirms a generated policy behaves as
the hand-written one did in the second account test.

### Stage 3 — Host binding (Claude Code)

- Permission rules for the server's eight tools and a pre-call hook that records each submitted script before
  it is sent.
- Repo-mode checks that committed client configuration names one AWS server, the agent's profile, and a proxy
  version at or above the module's floor, and that the binding is present.
- `aws___run_script` stays at Tier 5 unless isolation is declared, a live attestation is current, and the host
  records scripts. Until Stage 4 ships there is no attestation, so it stays at Tier 5.
- The proxy's `aws_profile` parameter: the binding refuses any call that carries it, and repo mode fails a
  client configuration that enables more than one profile.

**Exit condition:** the first consumer runs with the binding committed; a test shows a script is recorded
before it is sent and that a call carrying `aws_profile` is refused.

### Stage 4 — Live mode and attestation

- Live mode compares the deployed role's policies, boundary, and trust policy with the committed documents;
  fails on extra attachments; lists the credentials the agent's environment resolves and fails on any but the
  agent role; reports resource policies granting to the agent role where AWS's tools find them.
- A dated attestation, void when its inputs change, and expiring.
- Never run in this repo's CI.

**Exit condition:** an operator of the first consumer has run it, the attestation is committed there, and an
account test with explicit go-ahead has shown it fails on an added attachment and on a second resolvable
credential.

## The reviewed read set

The maintainer decided on 2026-12-07 that the read set targets the entire catalog of AWS services, ranked from
most to least used, with the work prioritized in that order.

**Library and policy are different things.** The library is the harness's reviewed list of read actions for
every service it has reached. A project's agent policy is generated from the library for only the services
that project's posture declares. The policy size limits (6,144 characters managed, 10,240 inline) bind the
policy, not the library; a project that declares more services than the action ceiling can hold uses the
service ceiling, as OPP-0072 describes.

**The catalog.** AWS's Service Authorization Reference listed 473 services on 2026-12-07, up from 458 on
2026-11-17. The catalog grows by several services a month, so "the entire catalog" is a standing queue and
not a task that finishes.

**The ranking.** AWS publishes no usage ranking. The proxy used here is public and reproducible: downloads of
each service's JavaScript SDK client package (`@aws-sdk/client-*`) from the npm registry over 30 days
(2026-11-07 to 2026-12-06), for the 457 client packages in the SDK's repository. Its known biases:

- It measures one language's SDK. Services used mostly from the console, the CLI, or infrastructure code rank
  lower than their real use.
- Four packages (`sso`, `sts`, `sso-oidc`, `cognito-identity`) are installed with the SDK's credential
  providers, so their counts are inflated.
- A package is not always one IAM service. Mapping each client to its IAM service prefix is part of each
  wave's work, and catalog services with no client package are placed in the last wave.

A second, independent proxy would make the order more trustworthy and none has been taken. The ranking sets
the order of review only; it admits nothing.

**The waves.**

| Wave | Ranks | Cumulative share of downloads | Ships with |
|---|---|---|---|
| 1 | 1–25 | 77.2% | Stage 1 |
| 2 | 26–50 | 89.5% | after Stage 2, so the validator checks it |
| 3 | 51–100 | 96.2% | as reviewed |
| 4 | 101–200 | 98.9% | as reviewed |
| 5 | 201–457, then catalog services with no client package | 100% | as reviewed |

**What a wave is.** For each service: map it to its IAM prefix; take AWS's List-level and Read-level actions
as candidates; remove anything in the deny set; have a person review what remains and admit or refuse each
action; record the snapshot hash. An assistant may prepare the candidates and the mapping. It does not admit
an action.

**How the review is done** (maintainer direction, 2026-12-16: the most efficient way). Anything outside the
read set is denied already, so a refusal needs no decision. An assistant nominates a short list with reasons,
after scanning each action's response fields in AWS's published API models; a person admits, strikes, or
rejects, by service or for the whole wave. Candidates not nominated stay denied and undecided. This replaces
a person's ruling on every candidate; it does not change who admits. Wave 1 nominated 157 of 1,385, and the
maintainer admitted all 157 on 2026-12-16.

**Expect high-ranked services to admit little.** Several of the top ten exist to hand out credentials,
secrets, or model output (`sts`, `sso`, `secrets-manager`, `kms`, `bedrock-runtime`, `cognito-identity`), and
most of their actions are in the deny set. Their rank puts them first in the queue because they are the ones
an assistant is most likely to reach for and most needs a recorded answer on.

**Cost, stated plainly.** The 2026-11-17 snapshot held 9,838 List and Read actions. Reviewing all of them is
months of a person's attention at a few services a sitting, and the queue keeps growing. Wave 1 covers about
three quarters of measured use; whether to continue past wave 3 is a decision to take when wave 3 is done.

## § 10 Claim Classification

| Claim | After Stage 1 | After Stage 2 | After Stage 3 | After Stage 4 |
|---|---|---|---|---|
| The committed agent policy is the one generated from reviewed inputs | Asserted-only | Half-enforced (repo mode; the consumer's CI must run it) | same | same |
| The deployed role matches the committed policy | Asserted-only | Asserted-only | Asserted-only | Half-enforced (a committed attestation the harness cannot verify was run honestly) |
| No write role is reachable by the agent | Asserted-only | Asserted-only | Half-enforced for committed client configuration | Half-enforced at the moment live mode runs |
| The agent's environment resolves only the agent role | Asserted-only | Asserted-only | Asserted-only | Half-enforced at the moment live mode runs; Asserted-only between runs |
| Tools are tiered and scripts recorded at the host | Asserted-only | Asserted-only | Half-enforced on a host with the committed binding | same |
| Changes to the off-switches carry a record | Half-enforced (companion rule, repo paths only) | same | same | same |
| User-level configuration outside the repo is clean | Asserted-only | Asserted-only | Asserted-only | Checked only when live mode runs |
| Writes go through a reviewed pipeline with a second person | Asserted-only | Asserted-only | Asserted-only | Asserted-only |

IAM is the enforcement point throughout. The harness contributes the declared posture, the generated policy,
and the comparisons.

## Functional Requirements

### Must Have

| ID | Stage | Requirement | Acceptance Criteria |
|---|---|---|---|
| FR-001 | 1 | Module ships | `platform/agents/aws-mcp/module.yaml` and `README.md` pass `validate-agent-pack`, `validate-module-graph`, `validate-manifest`, `validate-trust-tier`, and `validate-sensitive-paths` (the module's sensitive paths are covered by its own trigger paths). |
| FR-002 | 1 | Posture template | Frontmatter carries every field OPP-0072 part 2 lists. Isolation accepts `none`, and the README states that `none` keeps `aws___run_script` at Tier 5. |
| FR-003 | 1 | Deny set and reviewed read set | The deny set is seeded from OPP-0072's appendix. The reviewed read set is a library that targets the whole AWS catalog, reviewed in ranked waves (see "The reviewed read set"). Stage 1 ships the ranking, the wave plan, and wave 1. Each admitted action is reviewed by a person and recorded with the snapshot hash it was reviewed against. A service reviewed with nothing admitted is recorded as reviewed. |
| FR-004 | 1 | Reference policies | A hand-written agent policy with the action ceiling, the deny set, the enumerated allow, and the region and account denies; a trust policy; and the human-assumed role's trust policy with its write-path exclusions. Each uses only documented condition forms. |
| FR-005 | 1 | Skill | `harness-aws` passes `validate-skill-content` and states the § 10 level of each part as of the stage shipped. |
| FR-006 | 1 | Registration | Every list and count surface is updated in the same PR and the full chain is green. |
| FR-007 | 2 | Generator | Deterministic output; no wildcard allow; no `NotAction` allow; no conditional or resource-scoped deny in the ceiling or deny set; reports which ceiling form it used and the character count. |
| FR-008 | 2 | Repo mode | As listed under Stage 2, with a `--scan-file` mode for fixtures. |
| FR-009 | 2 | Test corpus | Canary, shape-rejection, default-deny, snapshot-bump, and malformed-input tests run in CI. |
| FR-010 | 3 | Host binding | As listed under Stage 3. |
| FR-011 | 4 | Live mode and attestation | As listed under Stage 4. |
| FR-012 | all | Promotion | OPP-0072's Promotion section links this PRD. |

### Should Have

| ID | Stage | Requirement |
|---|---|---|
| FR-S01 | 1 | An optional service control policy template that denies writes made through the server, using `Bool` on `aws:ViaAWSMCPService` or `StringEquals` on `aws:CalledViaAWSMCP`, never `BoolIfExists`. |
| FR-S02 | 2 | A snapshot refresh procedure: how to re-fetch, how to triage added actions, who signs. |
| FR-S03 | 4 | An optional IAM Access Analyzer check that the deployed policy grants no canary action. |

### Out of Scope

| Feature | Reason | Revisit |
|---|---|---|
| OAuth connection paths | no proxy, no `--read-only` flag, a client-credentials flow that needs no browser | when a consumer needs it |
| EKS and ECS MCP servers | preview, separate IAM actions | after Stage 4 |
| Bindings for hosts other than Claude Code | one reference first | per consumer demand |
| Agent-driven write approval | no channel the agent cannot reach | if such a channel is built |

## Open Questions

Resolved here:

- **Order of work** → contract, then validator, then host binding, then live mode, each gated on use by the
  first consumer.
- **Generator language** → Python standard library, invoked by a shell validator, as the other reference
  tools are.
- **Reviewed read set scope** → the whole AWS catalog, ranked from most to least used and reviewed in that
  order (maintainer decision, 2026-12-07; this replaces the earlier limit of five services). The harness
  maintainer owns the library; a snapshot bump that adds actions in a reviewed service fails CI until
  triaged.
- **The proxy's multi-profile parameter** → refused by the binding and by repo mode (Stage 3).

Still open, carried from OPP-0072 and owed an answer by the stage named:

- Which reads the account-scope deny breaks, such as public machine images and AWS-managed policies (Stage 2
  account test).
- Whether a presigned URL obtained by the agent role fails when used through the tool itself (Stage 3).
- Whether read-only tool calls are recorded anywhere in CloudTrail (Stage 4).
- The exact tier values for the module's baseline and ceiling (Stage 1, against `validate-trust-tier.sh`).
  **Answered 2026-12-13:** declared Tier 1 with an equal ceiling of 1. Reads and analysis are Tier 1 in the
  kernel's model, and the module's sensitive paths match none of the validator's Tier 4 or Tier 5 samples.

Two design gaps the sample project found were answered on 2026-12-22 with the maintainer's agreement, as
intended design and with nothing built. **How the agent role is obtained:** a launcher outside the assistant's
environment assumes the role and passes in only short-lived session credentials; the launcher's identity is
the trust policy's principal and is never inside the environment. **What the read-set hash covers:** the
sorted admitted actions for the services a posture declares, so that changes elsewhere in the library do not
alter it; Stage 2's generator computes it. Both are untested and Stage 2 remains paused.

Stage 1 is being built in more than one PR. The first carries the module, the posture, the reference
policies, the deny set, and the skill. It ships wave 1 of the read set as candidates only: 1,385 actions
awaiting a person's review, none admitted at that point (157 were admitted on 2026-12-16). The reference agent policy therefore carries a placeholder where
its allowed actions go. The proxy floor is set at 1.8.0. The optional service control policy template
(FR-S01) is not in the first PR. The deny set and the read-set library live with the module under
`platform/agents/aws-mcp/`, not under `platform/templates/aws/` as the Stage 1 list above says, because the
harness maintains them and a project does not copy them.

Answered 2026-12-04 by the maintainer: AI assistants will call AWS in the first consumer project, so all four
stages apply. The account inventory proposed in
[OPP-0074](../opportunities/OPP-0074-aws-project-awareness.md) is the intended source for the posture's
accounts and regions.

## Technical Constraints

- **Facts about AWS carry a date.** Read on 2026-12-03: the server's tool list (eight tools, unchanged from
  OPP-0072); the presence of `aws:ViaAWSMCPService`, `aws:CalledViaAWSMCP`, and `aws:IsMcpServiceAction` in
  the IAM condition-key reference; proxy multi-profile support from 1.6.0. (This line first gave 1.6.3 as the
  current proxy version. That was wrong: read from the package index and the changelog on 2026-12-13, 1.6.3
  dates from 2026-06-26, and the current release is 2.0.1, a new major version not yet exercised here.) Not re-read: the
  two AWS Security Blog posts OPP-0072 cites (the pages could not be fetched), the CloudTrail event shape, and
  the action snapshot counts. Each stage re-reads what it depends on.
- **The managed server cannot be pinned.** The posture records the tool listing it was last checked against.
- **Account tests need explicit go-ahead each time.** Creating a role, a policy, or any resource in an AWS
  account is a Tier 4 or Tier 5 action. Tests run in a sandbox account, never as the root user, and are torn
  down and verified clean.
- **No account identifier, user name, profile name, or address** from any test appears in the repo.
- **Registration surfaces.** A new agent module, validator, skill, and template directory touch: `SUMMARY.md`;
  the root `README.md`; `platform/README.md`; `platform/templates/README.md`; the validators' README;
  `.github/workflows/harness.yml`; the `harness-onboarding` skill; and the count assertions in
  `validate-catalog-counts.sh` (29 assertions today). Several of these are governance entrypoints, so the PR
  that changes them carries an operating-principles entry or an ADR. Each PR finds the full set by running
  `validate-list-completeness.sh` and `validate-catalog-counts.sh`, not from this list.
- **A workflow change needs a dependency-log entry** (ADR-0010) if it adds an action.

## CI/CD Gates

- The full validator chain green on every PR, with the diff-mode validators run against `main` locally first.
- Stage 2 onward: the Python reference tests include the generator and its corpus.
- Live mode is excluded from this repo's CI by construction; a test asserts the workflow never invokes it.

## Versioning Implications

Additive. A new experimental agent module, a validator, a skill, and a template directory. No change to the
kernel or to existing modules. Counts rise by one each for agent modules, validators, skills, and template
directories, across Stages 1 and 2.

## Acceptance Criteria

Each stage is accepted when its exit condition is met and recorded. The PRD is complete when Stage 4's exit
condition is met, or when the maintainer closes it early with the remaining stages named as deferred and the
§ 10 table left at the level actually reached.

## Appendix — service ranking, waves 1 and 2

npm registry downloads of `@aws-sdk/client-*` packages, 2026-11-07 to 2026-12-06, read on 2026-12-07. Total
across 457 packages: 2,059,273,693. The full ranked file and the script that regenerates it ship with Stage 1.

| Rank | SDK client | Downloads, 30 days | Cumulative share | Note |
|---|---|---|---|---|
| 1 | `s3` | 319,027,482 | 15.5% |  |
| 2 | `sso` | 122,057,314 | 21.4% | installed with the credential providers |
| 3 | `sts` | 120,310,729 | 27.3% | installed with the credential providers |
| 4 | `bedrock-runtime` | 101,675,078 | 32.2% |  |
| 5 | `secrets-manager` | 91,262,508 | 36.6% |  |
| 6 | `sqs` | 88,933,837 | 40.9% |  |
| 7 | `lambda` | 78,984,631 | 44.8% |  |
| 8 | `dynamodb` | 78,791,624 | 48.6% |  |
| 9 | `cognito-identity` | 61,551,806 | 51.6% | installed with the credential providers |
| 10 | `ssm` | 58,076,948 | 54.4% |  |
| 11 | `kms` | 53,152,021 | 57.0% |  |
| 12 | `sesv2` | 43,486,418 | 59.1% |  |
| 13 | `cloudwatch-logs` | 39,681,856 | 61.0% |  |
| 14 | `cloudwatch` | 34,709,005 | 62.7% |  |
| 15 | `cloudfront` | 33,986,101 | 64.4% |  |
| 16 | `sns` | 33,640,619 | 66.0% |  |
| 17 | `ecs` | 32,505,195 | 67.6% |  |
| 18 | `sso-oidc` | 28,524,053 | 69.0% | installed with the credential providers |
| 19 | `cognito-identity-provider` | 26,539,932 | 70.3% |  |
| 20 | `iam` | 26,393,627 | 71.5% |  |
| 21 | `ec2` | 25,104,023 | 72.8% |  |
| 22 | `ses` | 24,921,248 | 74.0% |  |
| 23 | `firehose` | 22,834,865 | 75.1% |  |
| 24 | `ecr` | 21,749,707 | 76.1% |  |
| 25 | `eventbridge` | 21,663,008 | 77.2% |  |
| 26 | `cloudformation` | 20,386,612 | 78.2% |  |
| 27 | `sfn` | 19,406,019 | 79.1% |  |
| 28 | `kinesis` | 17,583,692 | 80.0% |  |
| 29 | `rds` | 16,068,817 | 80.8% |  |
| 30 | `bedrock-agent-runtime` | 15,768,583 | 81.5% |  |
| 31 | `route-53` | 13,900,029 | 82.2% |  |
| 32 | `bedrock` | 11,499,041 | 82.8% |  |
| 33 | `personalize-events` | 11,302,725 | 83.3% |  |
| 34 | `scheduler` | 11,279,923 | 83.9% |  |
| 35 | `athena` | 10,265,038 | 84.4% |  |
| 36 | `elastic-load-balancing-v2` | 9,751,180 | 84.8% |  |
| 37 | `api-gateway` | 9,231,575 | 85.3% |  |
| 38 | `textract` | 9,226,230 | 85.7% |  |
| 39 | `rds-data` | 7,667,944 | 86.1% |  |
| 40 | `sagemaker-runtime` | 7,591,373 | 86.5% |  |
| 41 | `cost-explorer` | 7,437,581 | 86.8% |  |
| 42 | `acm` | 7,088,190 | 87.2% |  |
| 43 | `bedrock-agentcore` | 6,828,684 | 87.5% |  |
| 44 | `eks` | 6,797,021 | 87.8% |  |
| 45 | `codebuild` | 6,340,371 | 88.1% |  |
| 46 | `kendra` | 6,127,004 | 88.4% |  |
| 47 | `cloudtrail` | 5,736,224 | 88.7% |  |
| 48 | `rekognition` | 5,702,955 | 89.0% |  |
| 49 | `service-quotas` | 5,045,145 | 89.2% |  |
| 50 | `codecommit` | 4,861,241 | 89.5% |  |
