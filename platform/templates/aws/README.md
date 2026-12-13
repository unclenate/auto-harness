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
