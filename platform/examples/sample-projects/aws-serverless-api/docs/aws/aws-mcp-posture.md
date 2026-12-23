---
posture_version: 1
accounts:
  - alias: "notes-sandbox"
    environment_class: "sandbox"
    regions:
      - "us-west-2"
    agent_role: "notes-agent-read"
services_in_scope:
  - "cloudwatch"
  - "dynamodb"
  - "lambda"
  - "logs"
  - "s3"
  - "sqs"
  - "sts"
policy_documents:
  agent_policy: iam/aws-mcp/agent-policy.json
  agent_boundary: iam/aws-mcp/agent-boundary.json
  agent_trust: iam/aws-mcp/agent-trust.json
  ceiling_form: "action"
inputs:
  snapshot_date: "2026-12-16"
  snapshot_sha256: "20e377b942f565ba4f18bf19f2c1beab96ae37893001a9b71c645f53492c2b36"
  read_set_sha256: "c8ce14806a9eeec82997e485b4ffab7f7cda4355ce6f85818b4d8b911d8c0e67"
  deny_set_sha256: "af6a14623a7f50c4f156fceed4a03b41efe8f8eea78012ebd3eda7b428ba8d76"
connection:
  path: sigv4-proxy
  proxy_version: "1.8.0"
credentials:
  isolation: "container"
  obtained_by: "notes-agent-launcher, run by the operator outside the container"
  resolvable:
    - "session credentials for notes-agent-read, injected at container start"
write_path:
  default: "deploy-sandbox and deploy-prod pipeline jobs"
  human_role: "notes-operator"
host:
  name: "Claude Code"
  records_scripts: "false"
toolkit:
  plugins:
    - "none"
  tool_listing_checked: "2026-12-03"
audit:
  management_trail: "notes-sandbox-trail"
  data_events: "none"
attestation: "none"
---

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

<!-- The frontmatter above is the declared posture. The prose below explains each
choice. Keep the two in step. Until PRD-0042 Stage 2 ships, nothing checks this file
beyond its presence. -->

# AWS MCP Posture — Field-Notes API (fictional sample)

How AI assistants in this project reach AWS through the managed AWS MCP Server, and
what limits them. Required by the `agents/aws-mcp` module.

**Status of the claims in this file:** declared by the project, checked by no tool.
IAM enforces the agent role's policy only if that policy is deployed as committed.

## Accounts and regions

Name each account by alias, as in `docs/aws/account-inventory.md`. Do not write the
twelve-digit account identifier here unless the repository is private and the project
has decided to.

| Alias | Environment class | Regions | Agent role |
|-------|-------------------|---------|------------|
| notes-sandbox | sandbox | us-west-2 | notes-agent-read |

A project that declares a `production` account should have `project.criticality` of
`high` or `critical` in its manifest.

Requests to global services (IAM, STS's global endpoint, CloudFront, Route 53) are
evaluated as `us-east-1`. If the read set includes such a service, `us-east-1` must be
a declared region or those reads are refused.

## Services in scope

The agent role is denied every service not listed. List IAM service prefixes (`s3`,
`sqs`, `lambda`), not product names.

- `cloudwatch`
- `dynamodb`
- `lambda`
- `logs`
- `s3`
- `sqs`
- `sts`

## The agent role and its documents

| Document | Path | Built from |
|----------|------|------------|
| Agent policy | `iam/aws-mcp/agent-policy.json` | `platform/templates/aws/aws-mcp-agent-policy.json` |
| Agent trust policy | `iam/aws-mcp/agent-trust.json` | `platform/templates/aws/aws-mcp-agent-trust.json` |

**Ceiling form:** action — 47 allowed actions, 7,031 characters as an inline policy

- `action` — the ceiling denies every action not in the allow list. Use this when the
  whole policy fits 10,240 characters as an inline role policy.
- `service` — the ceiling denies every service not in scope. Use this only when the
  action form does not fit, and record the residual in the risk register: inside a
  declared service, an action that is neither allowed nor in the deny set is denied
  only implicitly, and a same-account resource policy naming the role's session can
  grant it.

The role's permissions boundary is `iam/aws-mcp/agent-boundary.json`: the allow statement
alone, with the same list. A boundary must be a managed policy, limited to 6,144
characters, so the full document usually does not fit.

## Inputs the policy was built from

| Input | Value |
|-------|-------|
| Service Authorization Reference snapshot, date read | 2026-12-16 |
| Snapshot SHA-256 | `20e377b9…2b36` (full value in the frontmatter) |
| Reviewed read set SHA-256 | `c8ce1480…0e67` |
| Deny set SHA-256 | `af6a1462…8d76` |

**What the read-set hash covers.** Here it is the hash of the whole library file
`wave-1-candidates.tsv`, not of this project's seven services, because no generator
computes the narrower hash yet.

Every allowed action must come from the harness's reviewed read set or from an addition
this project reviewed and recorded under `iam/aws-mcp/`. AWS's List and Read labels
propose candidates; they do not admit an action.

## Connection

- **Path:** the SigV4 proxy. The OAuth paths are not supported by this binding.
- **Proxy version:** 1.8.0 (`mcp-proxy-for-aws-cli`) — pinned, and at or above the floor in the
  module README.
- The MCP client configuration names one AWS server and the agent's profile only. The
  proxy's multi-profile option is not enabled.

## Credential isolation

**Isolation:** container

| Value | Meaning |
|-------|---------|
| `none` | The assistant runs as the developer, who may hold broader AWS credentials. `aws___run_script` stays at Tier 5. |
| `os-user` | The assistant runs as a separate operating-system user whose AWS configuration holds only the agent role. |
| `container` | The assistant runs in a container whose AWS configuration holds only the agent role. |
| `remote-sandbox` | The assistant runs on a remote machine whose AWS configuration holds only the agent role. |

Every credential the assistant's environment can resolve (profiles, environment
variables, instance or container roles, SSO sessions):

- Session credentials for `notes-agent-read`, injected when the container starts by a launcher the operator runs outside it. The launcher's own identity is not present in the container.

If this list holds anything but the agent role, isolation is `none`.

**How the role is obtained:** `notes-agent-launcher`, a role the operator uses outside the
container. It assumes `notes-agent-read` and passes the session credentials in at start.
The launcher's identity is not present in the container.

## Write path

- **Default:** The `deploy-sandbox` and `deploy-prod` pipeline jobs — the assistant proposes a change as infrastructure
  code, a person other than the author reviews it, and the pipeline's own role applies
  it. The pipeline's role is never configured on the assistant's machine.
- **Human-assumed role, for work the pipeline cannot do:** `notes-operator`
  — trust and exclusions built from `aws-mcp-human-role-trust.json` and
  `aws-mcp-human-role-exclusions.json`. Maximum session one hour. Tier 5 work done this
  way needs a recorded second sign-off.

Neither role appears in any MCP client configuration.

## Agent host

- **Host:** Claude Code
- **Records each submitted script before it is sent:** false — no recording hook exists yet (PRD-0042 Stage 3)

AWS does not record the script text. If the host does not record it, nothing does, and
`aws___run_script` stays at Tier 5.

## Toolkit installs

Plugins, rules files, and skills installed from the AWS agent toolkit, with versions:

- none installed

**Tool listing last checked:** 2026-12-03 — the managed server cannot be
pinned, so record the date the eight-tool listing was last compared with the module
README.

## Audit

- **Management-event trail:** `notes-sandbox-trail`
- **Data-event logging:** none in the sandbox

CloudTrail is relied on for which identity called `aws___run_script` and which
management-plane APIs ran with what result. It is not relied on for the script text,
for sessions that never run a script, or for data-plane outcomes without data-event
logging.

## Live-check attestation

**Path:** none

**Resulting tier for `aws___run_script`: 5.** Isolation is declared, but the host does not
record scripts and no attestation exists.

Live checking ships with PRD-0042 Stage 4. Until a current attestation exists,
`aws___run_script` stays at Tier 5.
