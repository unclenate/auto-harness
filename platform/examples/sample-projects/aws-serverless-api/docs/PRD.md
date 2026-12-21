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

# PRD — Field-Notes API

**Status:** sample (fictional)

## Problem

Field staff record short notes with photo attachments from a phone and need them
available to the office within a minute.

## Users

Field staff (create notes), office staff (read and search notes).

## Requirements

| ID | Requirement |
|----|-------------|
| R1 | Create a note with up to five attachments |
| R2 | List and read notes for a site |
| R3 | Attachments are stored privately and served by short-lived link |
| R4 | A failed attachment scan does not lose the note |

## Out of scope

Editing notes, user management, offline sync.

## Constraints

Runs in one AWS region. Two accounts: a sandbox and production. An AI assistant may
read sandbox resources to help with diagnosis; it has no access to production.
