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

# AWS MCP Risk Register

<!-- Source: platform/agents/aws-mcp -->
<!-- Use alongside the main risk register (templates/risk-register.md). -->
<!-- These rows are starting points. Delete the ones that do not apply and -->
<!-- rewrite the rest for this project. -->

**Owner:** @sample-owner
**Last reviewed:** 2026-12-20
**Posture:** `docs/aws/aws-mcp-posture.md`

---

## Open Risks

| ID | Category | Risk | Likelihood | Impact | Mitigation | Owner | Status |
| -- | -------- | ---- | ---------- | ------ | ---------- | ----- | ------ |
| M-001 | Credentials | The assistant's environment can resolve a credential broader than the agent role | Low | Critical | Isolation declared in the posture; `aws___run_script` held at Tier 5 while isolation is `none` | @sample-owner | Open |
| M-002 | Credentials | A write role is configured in an MCP client or a profile the assistant can use | Low | Critical | One AWS server and the agent's profile only; client configuration is a sensitive path | @sample-owner | Open |
| M-003 | Policy | The deployed agent role differs from the committed policy, or carries an extra attachment | Medium | High | Deploy from the committed documents; compare by hand until live checking ships | @sample-owner | Open |
| M-004 | Policy | An allowed read returns a secret, a credential, or stored content | Low | High | Only reviewed actions are allowed; the deny set is explicit; new actions are denied until reviewed | @sample-owner | Open |
| M-005 | Policy | Service-ceiling form in use: a resource policy naming the role's session grants an unreviewed action inside a declared service | Low | High | Prefer the action ceiling; if not possible, review resource policies in declared services | @sample-owner | Open |
| M-006 | Policy | The region or account deny blocks a read the project needs (global services, AWS-owned or shared resources) | Medium | Low | Declare `us-east-1` when global services are in scope; record each exception found | @sample-owner | Open |
| M-007 | Audit | The script the assistant submitted is not recorded anywhere | High | High | Host records each script before it is sent; without that the tool stays at Tier 5 | @sample-owner | Open |
| M-008 | Audit | Read-only tool calls and data-plane outcomes leave no CloudTrail record | Medium | Medium | Data-event logging declared where needed; the gap stated in the posture | @sample-owner | Open |
| M-009 | Untrusted input | Content AWS returns (tags, log lines, documentation, retrieved skills) steers the assistant | Medium | High | Read-only role limits what a steered assistant can do; it does not stop disclosure of what the role can read | @sample-owner | Open |
| M-010 | Supply chain | A toolkit plugin, rules file, or globally installed skill changes assistant behavior | Low | Medium | Installs declared in the posture and reviewed on change; none may alter tier posture | @sample-owner | Open |
| M-011 | Supply chain | The proxy is unpinned or below the floor; the managed server changes underneath | Low | Medium | Proxy pinned at or above the floor; tool listing re-checked and dated in the posture | @sample-owner | Open |
| M-012 | Data movement | A presigned URL moves data outside the server's path | Low | High | `aws___get_presigned_url` denied by the host binding; the agent role holds no object actions | @sample-owner | Open |
| M-013 | Write path | The reviewer and the author of a pipeline change are the same person | Medium | High | Second reviewer where one exists; otherwise recorded as accepted | @sample-owner | Open |

## Accepted Risks

| ID | Risk | Accepted by | Date | Review by |
| -- | ---- | ----------- | ---- | --------- |
| M-007 | Scripts are not recorded; accepted for the sandbox while `aws___run_script` stays at Tier 5 | @sample-owner | 2026-12-20 | 2027-03-20 |
