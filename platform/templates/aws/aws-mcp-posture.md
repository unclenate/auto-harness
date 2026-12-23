---
posture_version: 1
accounts:
  - alias: "[[ACCOUNT_ALIAS]]"
    environment_class: "[[ENVIRONMENT_CLASS]]"   # sandbox | non-production | production
    regions:
      - "[[REGION]]"
    agent_role: "[[AGENT_ROLE_NAME]]"
services_in_scope:
  - "[[IAM_SERVICE_PREFIX]]"
policy_documents:
  agent_policy: iam/aws-mcp/agent-policy.json
  agent_boundary: iam/aws-mcp/agent-boundary.json
  agent_trust: iam/aws-mcp/agent-trust.json
  ceiling_form: "[[CEILING_FORM]]"               # action | service
inputs:
  snapshot_date: "[[SNAPSHOT_DATE]]"
  snapshot_sha256: "[[SNAPSHOT_SHA256]]"
  read_set_sha256: "[[READ_SET_SHA256]]"
  deny_set_sha256: "[[DENY_SET_SHA256]]"
connection:
  path: sigv4-proxy
  proxy_version: "[[PROXY_VERSION]]"
credentials:
  isolation: "[[ISOLATION]]"                     # none | os-user | container | remote-sandbox
  obtained_by: "[[LAUNCHER_OR_NONE]]"
  resolvable:
    - "[[RESOLVABLE_CREDENTIAL]]"
write_path:
  default: "[[WRITE_PIPELINE]]"
  human_role: "[[HUMAN_ROLE_NAME_OR_NONE]]"
host:
  name: "[[AGENT_HOST]]"
  records_scripts: "[[RECORDS_SCRIPTS]]"         # true | false
toolkit:
  plugins:
    - "[[TOOLKIT_PLUGIN_OR_NONE]]"
  tool_listing_checked: "[[TOOL_LISTING_DATE]]"
audit:
  management_trail: "[[TRAIL_NAME_OR_NONE]]"
  data_events: "[[DATA_EVENT_SCOPE_OR_NONE]]"
attestation: "[[ATTESTATION_PATH_OR_NONE]]"
---

<!--
Copyright [[YEAR]] [[OWNER_NAME]] <[[OWNER_EMAIL]]>
SPDX-License-Identifier: [[SPDX_LICENSE]]
-->

<!-- The frontmatter above is the declared posture. The prose below explains each
choice. Keep the two in step. Until PRD-0042 Stage 2 ships, nothing checks this file
beyond its presence. -->

# AWS MCP Posture — [[PROJECT_NAME]]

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
| [[ACCOUNT_ALIAS]] | [[ENVIRONMENT_CLASS]] | [[REGION]] | [[AGENT_ROLE_NAME]] |

List only accounts where an assistant has a role. An account with no assistant access
belongs in the account inventory, marked as none, and not here.

A project that declares a `production` account should have `project.criticality` of
`high` or `critical` in its manifest.

Requests to global services (IAM, STS's global endpoint, CloudFront, Route 53) are
evaluated as `us-east-1`. If the read set includes such a service, `us-east-1` must be
a declared region or those reads are refused.

## Services in scope

The agent role is denied every service not listed. List IAM service prefixes (`s3`,
`sqs`, `lambda`), not product names.

- [[IAM_SERVICE_PREFIX]]

## The agent role and its documents

| Document | Path | Built from |
|----------|------|------------|
| Agent policy | `iam/aws-mcp/agent-policy.json` | `platform/templates/aws/aws-mcp-agent-policy.json` |
| Agent trust policy | `iam/aws-mcp/agent-trust.json` | `platform/templates/aws/aws-mcp-agent-trust.json` |

**Ceiling form:** [[CEILING_FORM]]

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
| Service Authorization Reference snapshot, date read | [[SNAPSHOT_DATE]] |
| Snapshot SHA-256 | [[SNAPSHOT_SHA256]] |
| Reviewed read set SHA-256 (see note) | [[READ_SET_SHA256]] |
| Deny set SHA-256 | [[DENY_SET_SHA256]] |

**What the read-set hash covers.** Intended: the sorted list of admitted actions for the
services this posture declares, and nothing else, so that a change to a service the
project does not use leaves the hash alone. Until a generator computes it that way
(PRD-0042 Stage 2), record the hash of the library file used and say so here.

Every allowed action must come from the harness's reviewed read set or from an addition
this project reviewed and recorded under `iam/aws-mcp/`. AWS's List and Read labels
propose candidates; they do not admit an action.

## Connection

- **Path:** the SigV4 proxy. The OAuth paths are not supported by this binding.
- **Proxy version:** [[PROXY_VERSION]] — pinned, and at or above the floor in the
  module README.
- The MCP client configuration names one AWS server and the agent's profile only. The
  proxy's multi-profile option is not enabled.

## Credential isolation

**Isolation:** [[ISOLATION]]

| Value | Meaning |
|-------|---------|
| `none` | The assistant runs as the developer, who may hold broader AWS credentials. `aws___run_script` stays at Tier 5. |
| `os-user` | The assistant runs as a separate operating-system user whose AWS configuration holds only the agent role. |
| `container` | The assistant runs in a container whose AWS configuration holds only the agent role. |
| `remote-sandbox` | The assistant runs on a remote machine whose AWS configuration holds only the agent role. |

Every credential the assistant's environment can resolve (profiles, environment
variables, instance or container roles, SSO sessions):

- [[RESOLVABLE_CREDENTIAL]]

If this list holds anything but the agent role, isolation is `none`.

**How the role is obtained:** [[LAUNCHER_OR_NONE]]

Name what assumes the agent role and hands its session credentials to the environment.
It runs outside the environment, and its own identity is not reachable from inside. If
the environment holds a credential that can assume the role itself, isolation is `none`.

## Write path

- **Default:** [[WRITE_PIPELINE]] — the assistant proposes a change as infrastructure
  code, a person other than the author reviews it, and the pipeline's own role applies
  it. The pipeline's role is never configured on the assistant's machine.
- **Human-assumed role, for work the pipeline cannot do:** [[HUMAN_ROLE_NAME_OR_NONE]]
  — trust and exclusions built from `aws-mcp-human-role-trust.json` and
  `aws-mcp-human-role-exclusions.json`. Maximum session one hour. Tier 5 work done this
  way needs a recorded second sign-off.

Neither role appears in any MCP client configuration.

## Agent host

- **Host:** [[AGENT_HOST]]
- **Records each submitted script before it is sent:** [[RECORDS_SCRIPTS]]

AWS does not record the script text. If the host does not record it, nothing does, and
`aws___run_script` stays at Tier 5.

## Toolkit installs

Plugins, rules files, and skills installed from the AWS agent toolkit, with versions:

- [[TOOLKIT_PLUGIN_OR_NONE]]

**Tool listing last checked:** [[TOOL_LISTING_DATE]] — the managed server cannot be
pinned, so record the date the eight-tool listing was last compared with the module
README.

## Audit

- **Management-event trail:** [[TRAIL_NAME_OR_NONE]]
- **Data-event logging:** [[DATA_EVENT_SCOPE_OR_NONE]]

CloudTrail is relied on for which identity called `aws___run_script` and which
management-plane APIs ran with what result. It is not relied on for the script text,
for sessions that never run a script, or for data-plane outcomes without data-event
logging.

## Live-check attestation

**Path:** [[ATTESTATION_PATH_OR_NONE]]

Live checking ships with PRD-0042 Stage 4. Until a current attestation exists,
`aws___run_script` stays at Tier 5.
