<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Reviewed read set — work in progress

**Nothing in this directory has been reviewed by a person. No action here is admitted.**

This is preparation for PRD-0042 Stage 1, wave 1: the 25 most-used AWS SDK clients, which map to 24 IAM
service prefixes.

| File | What it is |
| --- | --- |
| `../deny-set.txt` | The 141 actions from OPP-0072's appendix, one per line. Every one is refused. Lives one level up, with the module. |
| `build_candidates.py` | Fetches each wave 1 service from AWS's Service Authorization Reference and lists the actions AWS labels List or Read. Usage: `python3 -I build_candidates.py services.json ../deny-set.txt out.json`, where `services.json` is the index at `https://servicereference.us-east-1.amazonaws.com/`. |
| `wave-1-candidates.tsv` | 1,410 List and Read actions, read on 2026-12-13. `decision` is blank except for the 25 that are in the deny set. |

`name_flag` marks an action whose name suggests it may return content, a secret, a policy, or a
credential. It is a prompt for the reviewer and decides nothing.

Read on 2026-12-13: the index listed 476 services; wave 1 holds 3,455 actions in total.

`decision` is one of: blank (undecided, so denied), `refuse` (in the deny set), `nominated` (an assistant
proposes it, still denied), or `admit` (a person admitted it, named in `reviewed_by`). The 157 nominations
and the reasons are in [wave-1-nominations.md](wave-1-nominations.md).
