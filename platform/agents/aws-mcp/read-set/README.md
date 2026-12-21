<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Reviewed read set

**Wave 1 is reviewed: 157 actions admitted by the maintainer on 2026-12-16.** Later waves have not started.
Everything not marked `admit` stays denied.

Wave 1 covers the 25 most-used AWS SDK clients, which map to 24 IAM
service prefixes.

| File | What it is |
| --- | --- |
| `../deny-set.txt` | 149 actions, one per line: 141 from OPP-0072's appendix and eight added on 2026-12-20. Every one is refused. Lives one level up, with the module. |
| `build_candidates.py` | Fetches each wave 1 service from AWS's Service Authorization Reference and lists the actions AWS labels List or Read. Usage: `python3 -I build_candidates.py services.json ../deny-set.txt out.json`, where `services.json` is the index at `https://servicereference.us-east-1.amazonaws.com/`. |
| `wave-1-candidates.tsv` | 1,410 List and Read actions, read on 2026-12-13. 157 are admitted, 33 are refused by the deny set, and 1,220 are undecided. |
| `wave-1-snapshot.tsv` | Every action of the 23 wave 1 services that have List or Read actions, with its level, read on 2026-12-16. SHA-256 `20e377b942f565ba4f18bf19f2c1beab96ae37893001a9b71c645f53492c2b36`. |

`name_flag` marks an action whose name suggests it may return content, a secret, a policy, or a
credential. It is a prompt for the reviewer and decides nothing.

Read on 2026-12-13: the index listed 476 services; wave 1 holds 3,455 actions in total.

`decision` is one of: blank (undecided, so denied), `refuse` (in the deny set), `nominated` (an assistant
proposes it, still denied), or `admit` (a person admitted it, named in `reviewed_by`). The 157 admitted
actions and the reasons are in [wave-1-nominations.md](wave-1-nominations.md).
