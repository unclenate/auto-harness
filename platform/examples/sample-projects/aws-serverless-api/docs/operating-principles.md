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

# Operating Principles

Small-team operating principles for a prototype that runs on AWS.

- **The account inventory is the map.** If it is wrong, fix it before anything else.
- **Infrastructure changes are code.** Nobody edits the sandbox or production account by hand, and the assistant never applies anything.
- **The assistant reads; the pipeline writes.** The agent role allows a short list of read actions. The deploy role belongs to the pipeline and is not on any developer machine.
- **Production is a separate account.** The assistant has no role in it.
- **Say what is checked.** The posture declares limits that no tool verifies yet; the documents say so.
- **PRD is the source of truth.** If the PRD does not say it, it does not ship.
- **Plan stays decision-complete.** `docs/full-plan.md` reflects every PRD change.
