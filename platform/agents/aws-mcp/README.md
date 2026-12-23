<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# `agents/aws-mcp` — AI assistant access to AWS through the AWS MCP Server

**Stability:** experimental. **Stage:** 1 of 4 ([PRD-0042](../../../docs/requirements/PRD-0042-aws-mcp-governance-binding.md)).
**Design:** [OPP-0072](../../../docs/opportunities/OPP-0072-aws-governance-binding.md).

An AI assistant connected to the managed AWS MCP Server runs AWS API calls by sending a
Python script to one tool, `aws___run_script`. The assistant's host sees script text
and cannot tell which operations it will run. The only place those calls can be
limited is IAM.

This module is the contract for doing that: a declared posture, a dedicated read-only
agent role whose limits are explicit denies, a rule that no write role is within the
assistant's reach, and a tier for each of the server's tools. The harness does not
vendor or run AWS's toolkit.

## What is checked today

**Nothing in this module is checked by a tool yet, except that the posture file
exists and that changes to the off-switch paths carry a record.**

| Claim | Level at Stage 1 |
|-------|------------------|
| The committed agent policy contains only reviewed actions | Asserted-only |
| The deployed role matches the committed policy | Asserted-only |
| No write role is reachable by the assistant | Asserted-only |
| The assistant's environment resolves only the agent role | Asserted-only |
| Tools are tiered and scripts recorded at the host | Asserted-only |
| Changes to the off-switch paths carry a risk or decision record | Half-enforced (companion rule, repository paths only) |

A policy generator and a repository check are planned for Stage 2, a Claude Code host
binding for Stage 3, and a live check with an attestation for Stage 4. Each stage waits
for the previous one to be used by a real project.

**Stages 2 to 4 are paused.** No real project uses this module yet. The one filled-in
example is fictional and was never deployed. Treat everything here as a design that has
been written down carefully and tried on paper, not as something proven in use. If you
adopt it, what you find is the evidence the later stages are waiting for.

## When to activate

Activate it when AI assistants in the project will call AWS through the AWS MCP
Server. A project that only deploys to AWS, with no assistant calling AWS, needs
[`domains/aws`](../../profiles/domains/aws/README.md) and not this module. The two are
independent; a project whose assistants call AWS usually wants both, and the account
inventory from `domains/aws` is the source for this module's accounts and regions.

## The server's tools and their tiers

Tool listing read 2026-12-03. The managed server cannot be pinned and has removed a
tool before, so the posture records when the listing was last checked.

| Tool | Tier | Notes |
|------|------|-------|
| `aws___run_script` | 5 by default | Drops to Tier 1 only when all three hold: the posture declares credential isolation other than `none`; a live-check attestation is current; the host records each script before sending it. No attestation can exist before Stage 4, so today it is Tier 5 everywhere. It is never lowered because of what a script appears to do. |
| `aws___get_presigned_url` | Denied | A data-movement path. Treated as a write. |
| `aws___get_tasks` | 0 | |
| `aws___search_documentation` | 0 | |
| `aws___read_documentation` | 0 | |
| `aws___retrieve_skill` | 0 | Fetches instructions AWS can change at any time. |
| `aws___list_regions` | 0 | |
| `aws___get_regional_availability` | 0 | |

Output from every tool is untrusted input. It cannot change a tier, add a credential,
or authorize an action.

Tier 5 under the kernel means explicit human direction and a second person's sign-off
for each action. On a host with no binding these tiers are advice to the assistant.

## The role model

1. **One agent role per environment, read-only.** Its policy is described below.
2. **No write role is ever connected to the assistant.** Not in an MCP client
   configuration, and not in any profile, environment variable, or session the
   assistant's environment can resolve.
3. **Writes go through the project's reviewed delivery pipeline.** The assistant
   proposes a change as infrastructure code, someone other than the author reviews it,
   and the pipeline's own role applies it.
4. **A human-assumed role covers what the pipeline cannot do.** Named people, MFA, a
   source identity, a one-hour session, and denies on identity, organization, and
   audit-plane changes.
5. **Any other credential is outside the binding.** If the server is connected under
   anything but the agent role, `aws___run_script` is Tier 5.

No approval step for assistant-driven writes is provided. OPP-0072 looked for a channel
a person could approve over that the assistant could not also reach, found none in this
repository, and decided against building one.

## The agent policy, statement by statement

Template: [`platform/templates/aws/aws-mcp-agent-policy.json`](../../templates/aws/aws-mcp-agent-policy.json).
Attach it as the role's inline policy. For the role's permissions boundary, use
[`aws-mcp-agent-boundary.json`](../../templates/aws/aws-mcp-agent-boundary.json), which
holds only the `ReviewedReads` statement with the same allow list.

| Statement | What it does | Why it is written this way |
|-----------|--------------|----------------------------|
| `ActionCeiling` | Denies every action not in the allow list (`Deny` with `NotAction`) | An explicit deny holds against a grant made from the resource side, and an action AWS adds later is denied without anyone editing the policy. |
| `AgentDenySet` | Denies 149 named actions | These are refused whatever AWS labels them: credential minting, secret and content reads, remote execution, permission changes, audit-plane changes. Under the action ceiling this is a second layer; under the service ceiling it is the only explicit deny inside a declared service. |
| `RegionDeny` | Denies any request outside the declared regions | Requests to global services count as `us-east-1`. That includes the global STS endpoint, so with one declared region `sts:GetCallerIdentity` works only against the regional endpoint. Untested. |
| `AccountDeny` | Denies any resource outside the role's own account | Expected to block reads of AWS-owned and shared resources, such as public machine images and AWS-managed policies. Which reads it breaks is not yet known. An action that sends no resource account is also denied, because `StringNotEquals` matches when the key is absent. |
| `ReviewedReads` | Allows each reviewed action by full name | No wildcards and no `NotAction`. The list in `ActionCeiling` and this list are the same list. |

**Why the boundary is a separate, smaller document.** A boundary must be a managed
policy, and a managed policy is limited to 6,144 characters. The full document fits that
limit only up to about 30 allowed actions. An earlier version of this page said to use
the full document for both, which was wrong for anything larger. The boundary caps what
the role's identity policies can allow, so a policy attached later cannot widen it. The
explicit denies live only in the inline policy: if that policy is removed, a resource
policy naming the role's session is no longer refused. This split has not been tested in
an account; the 2026-11-19 test used one document for both. A project whose full document
fits 6,144 characters can still use it for both, but few will: the sample project's policy
for seven services is 7,031.

**Size.** IAM does not count whitespace. With the full deny set and the two environment
denies the policy is about 4,500 characters before any action is allowed. The inline
limit for a role is 10,240, and each allowed action appears twice, so the action
ceiling has room for roughly 100 actions. A project that needs more uses the
**service ceiling**: `NotAction` lists a `service:*` entry per declared service. That
form leaves a gap, which a test confirmed: inside a declared service, an action that is
neither allowed nor in the deny set is denied only implicitly, and a same-account
resource policy that names the role's session can grant it.

**The allow list is a placeholder to fill.** Use the admitted actions for the services
the posture declares, and no others. All 157 do not fit one policy under the action
ceiling, and no project should need them all.

### What has been tested

In a sandbox account on 2026-11-19, with a hand-written policy of this shape for four
services and seven allowed reads, called with the AWS CLI and not through the server:
allowed reads worked; undeclared services, another region, and deny-set actions granted
by resource policies were all refused by explicit deny; the action ceiling closed the
service ceiling's gap; the size limits are as stated.

Not tested: this template as written, a policy on the server's path, a realistic number
of allowed actions, the account deny against AWS-owned resources, the region deny with
`us-east-1` undeclared, credential isolation, either trust policy, and the write path.

## How the assistant obtains the agent role

Assuming a role needs a starting credential, and a starting credential inside the
assistant's environment would be a second thing it can resolve. The intended design,
recorded on 2026-12-22 and not yet tested:

- A **launcher** runs outside the assistant's environment, under a person's or a
  machine's own identity. It assumes the agent role and passes only the resulting
  short-lived session credentials into the environment when it starts.
- The launcher's identity is the principal in the agent role's trust policy. It is never
  configured inside the environment.
- When the session expires, the launcher starts a new one. The assistant cannot renew it.

The posture lists the session credentials as the one resolvable credential and names the
launcher. A setup in which the environment itself holds a credential that can assume the
agent role does not meet "only the agent role is resolvable", and its isolation is `none`.

## The trust policies

- [`aws-mcp-agent-trust.json`](../../templates/aws/aws-mcp-agent-trust.json) — names
  one principal that may assume the agent role: the launcher's identity (see above),
  never the account and never an identity present inside the assistant's environment.
- [`aws-mcp-human-role-trust.json`](../../templates/aws/aws-mcp-human-role-trust.json)
  — names one person, requires MFA, and requires that person's own source identity so
  the session is attributable. Copy the statement once per person; listing several
  people in one statement lets any of them claim another's identity. Set the role's maximum session duration to one hour.
  `aws:MultiFactorAuthPresent` is not present on sessions that come from federated
  sign-in; for those, require MFA at the identity provider and remove the condition
  deliberately, with a risk-register entry.
- [`aws-mcp-human-role-exclusions.json`](../../templates/aws/aws-mcp-human-role-exclusions.json)
  — attach to the human-assumed role. It denies IAM, IAM Identity Center, identity
  store, Organizations, and account actions outright, and the audit-plane changes from
  the deny set.

## The deny set and the reviewed read set

- [`deny-set.txt`](deny-set.txt) — 149 actions: 141 from OPP-0072's appendix, checked
  against AWS's Service Authorization Reference on 2026-11-17, and eight added on
  2026-12-20 whose responses AWS's API models show to contain a credential, token,
  secret, or pre-shared key. It is a seed and will grow as the read set is
  reviewed.
- [`read-set/`](read-set/README.md) — the library of reviewed read actions. It targets
  the whole AWS catalog in ranked waves. **Wave 1 is reviewed:** the
  maintainer [admitted 157](read-set/wave-1-nominations.md) of 1,385 List and Read
  candidates on 2026-12-16, and the rest stay denied. An assistant may nominate; it does
  not admit an action.

Wave 1 leaves real gaps. API Gateway is not in it, and listing Lambda functions, reading
an ECS service, and listing CloudFront distributions were left out because their
responses can carry secrets. An assistant in a serverless project can read a function's
policy or concurrency only when told its name.

A project builds its agent policy from the library for only the services its posture
declares. Until the library has admitted actions for a service, a project that needs
that service reviews the actions itself and records the review under `iam/aws-mcp/`.

## The proxy

Only the SigV4 proxy path is supported. Pin the proxy to an exact version, using the
`mcp-proxy-for-aws-cli` package, which also freezes its dependencies.

**Floor: 1.8.0.** Read from the proxy's changelog on 2026-12-13:

- 1.6.4 began enforcing read-only mode on direct tool calls and stopped following
  redirects.
- 1.8.0 enforces HTTPS on the signed transport and updates dependencies for three
  published vulnerabilities. It is the version the first account test ran.
- 2.0.0 (2026-11-18) and 2.0.1 (2026-12-08) move to a new MCP SDK major version. They
  are above the floor and have not been exercised with this binding.

Do not enable the proxy's multi-profile option, which can be switched on by listing more
than one profile after `--profile` or by setting `AWS_MCP_PROXY_PROFILES`. The Stage 3 host binding will refuse
any call that carries an `aws_profile` parameter.

## Sensitive paths

Changes to these need a risk-register entry or an ADR in the same change:

| Path | Why |
|------|-----|
| `docs/aws/aws-mcp-posture.md` | The declared limits |
| `docs/aws/aws-mcp-attestation*` | The record that the deployed role was checked |
| `iam/aws-mcp/` | The policy and trust documents and any project read-set additions |
| `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json` | Could add a second AWS server, change the profile, or unpin the proxy |
| `.claude/settings*.json`, `.claude/hooks/aws-mcp-*` | Could remove the tool rules or stop scripts being recorded |

Configuration written at user level, outside the repository, is invisible to these
rules.

**Overlapping rules.** Some of these paths are also governed by other modules, and each
rule wants its own record:

- A change under `iam/aws-mcp/` also fires the `domains/aws` rule when that module is
  active. Updating the account inventory satisfies `domains/aws` and not this module.
- A change to `.claude/settings.json` also fires the `agents/claude-code` rule, which
  wants `AGENTS.md`, an ADR, or a PRD; and editing `AGENTS.md` fires the kernel's rule.
  An ADR is the one record that satisfies all of them.

## Getting started

1. Add `agents/aws-mcp` to `harness.manifest.yaml`.
2. Copy `platform/templates/aws/aws-mcp-posture.md` to `docs/aws/` and fill it in.
   Declare isolation honestly; `none` is a valid answer and keeps `aws___run_script`
   at Tier 5.
3. Copy the five JSON templates to `iam/aws-mcp/` and fill them in.
4. Have a person create the agent role from those documents. Creating a role is a
   Tier 5 action; an assistant does not do it.
5. Record what did not work. Stage 1 exists to find those problems.

## Related

- Skill: [`harness-aws`](../../skills/harness-aws/SKILL.md)
- A filled-in example, and what filling it in found:
  [`aws-serverless-api`](../../examples/sample-projects/aws-serverless-api/HARNESS.md)
- Templates: [`platform/templates/aws/`](../../templates/aws/README.md)
- AWS project overlay: [`domains/aws`](../../profiles/domains/aws/README.md)
- The reference-tool posture this follows: [`agents/acp`](../acp/README.md)
