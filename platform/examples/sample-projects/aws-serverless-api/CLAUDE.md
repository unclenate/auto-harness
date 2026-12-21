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

# CLAUDE.md

Claude Code must read:

1. `HARNESS.md`
2. `AGENTS.md`
3. this file
4. `docs/PRD.md`
5. `docs/full-plan.md`
6. `docs/aws/account-inventory.md`
7. `docs/aws/aws-mcp-posture.md`

Load the `harness-aws` skill for any AWS work. Load `harness-governance` for tier
and lifecycle questions.

When changing infrastructure:

- Edit the definitions under `cdk/` and open the change for review. The pipeline
  applies it; you do not.
- Say in the pull request which account and region the change reaches and whether
  it widens any role.

When reading from AWS:

- Follow the tool tiers in `AGENTS.md`. The script tool is Tier 5 here.
