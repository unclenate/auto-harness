<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Management Overlay: Privacy by Design

**Depends on:** `kernel/base`.
**Conflicts with:** None.

This overlay installs privacy-by-design as a **default-on cross-cutting
concern** across any harnessed project that handles personal data.
It uses Cavoukian's 7 principles as a jurisdiction-neutral spine and
pairs them with a consumer-declared legal regime (GDPR, CCPA, PIPEDA,
HIPAA, or `none` for regime-exempt projects). Opting out of the overlay
is done by declaring a **`none` exemption** in the privacy profile — this
keeps the overlay active in exempt mode (companion rules fire; review
gates apply) rather than removing it from the manifest.

## What This Overlay Requires

- **Required:** `docs/privacy/privacy-profile.md` — the privacy contract.
  Declares the legal regime, the active Cavoukian principles, and any
  scope exemptions. Template at `platform/templates/privacy/`.
- **Optional:** `docs/privacy/data-inventory.md` — an enumerated map of
  personal-data fields, storage location, retention, and access control.
  Accepted by the data-handling companion rule as an alternative to
  updating the privacy profile on every sensitive-path change.
- **Optional:** `docs/privacy/privacy-impact-assessment.md` — a PIA for
  a specific feature or data-handling change, typically authored before
  shipping a new data collection surface.

## Sensitive Paths and Companion Rules

The overlay registers eight sensitive-path patterns covering the most
common surfaces where personal data enters or exits a system: `pii`,
`personal`, `^src/.*user`, `consent`, `analytics`, `telemetry`,
`tracking`, and `^auth/`. Changes touching these paths trigger the
companion-rule check.

**Rule 1 — Data-handling changes pair a privacy document.**
When a changeset touches paths matching `pii`, `personal`, `consent`,
`analytics`, or `telemetry`, at least one of the following must also
appear in the same PR:

- `docs/privacy/privacy-profile.md`
- `docs/privacy/data-inventory.md`
- An `docs/adr/ADR-*` record

This prevents silent expansion of the data surface without a reviewable
privacy artifact. Reviewers confirm the privacy implications are captured
and the declared regime still holds.

**Rule 2 — Privacy-profile regime or exemption changes pair a change-log
entry or ADR.**
When `docs/privacy/privacy-profile.md` itself changes, at least one of
the following must appear in the same PR:

- `docs/project/change-log.md`
- An `docs/adr/ADR-*` record

Reviewers confirm a regime or exemption change is intentional and not a
drive-by edit.

## Advisory Scan and Project-Declared Log Terms

When the overlay is active, `validate-privacy-by-design.sh` also scans
source files under `src/`, `lib/`, `app/`, `cmd/`, and `pkg/` for four
privacy-risk patterns and prints each hit as a warning. Only files with
these extensions are read: `.rb .py .js .ts .go .java .php .ex .exs .cs
.swift .kt .rs .lua` (so not `.tsx`, `.jsx` or `.mjs`), one line at a time. The scan is
advisory: it exits 0 unless the validator is run with `--block`.

One of the four patterns, `pii-log`, flags a line where a logging keyword
(`log`, `logger`, `logging`, `console`) is followed by one of a fixed list
of terms: `email`, `password`, `phone`, `ssn`, `dob`, `birthdate`,
`address`, `creditcard`. A project can extend that list for itself by
declaring terms in the frontmatter of `docs/privacy/privacy-profile.md`:

```yaml
logSensitiveTerms: [patient, mrn, npi, diagnosis]
```

- Each term must match `^[a-z][a-z0-9_]{1,31}$` (lower case, 2–32
  characters). Any other value fails the profile with exit 1. A term is
  always matched as literal text, never as a regular expression.
- A declared term matches case-insensitively as a whole word or as the
  start of an identifier: `patient` matches `patient`, `patient_id`, and
  `patientName`, but not `impatient`. Because it is a prefix match it
  also matches `patients`, and a short term matches more than you may
  want: `mrn` matches `mrna_sequence`, and `id` would match `idle_time`.
  Declaring a built-in term such as `email` widens it the same way.
- At most 64 terms. A term written twice in the list is counted once; the
  key written twice in the frontmatter is an error.
- What the check misses: a term that is not at the start of an identifier
  (`current_patient`, `getPatient()`); a call split across lines; and any
  logging call that is not one of the four keywords as a whole word, such
  as `error_log(...)`, `print(...)`, `syslog(...)` or `slog.Info(...)`.
  What it flags that is not logging: `Math.log(patient_count)`, or a
  comment that says "log the patient in".
- Changing `docs/privacy/privacy-profile.md` triggers this module's
  companion rule, so adding terms needs a change-log entry or an ADR in the
  same change.
- A hit from a declared term names the term in the warning, for example
  `PII-shaped logging (project-declared term 'patient')`.
- With no terms declared, the scan behaves exactly as it does without
  the key.

This check is a heuristic with false positives and false negatives. It
sees only a logging keyword and a term on the same line. It flags
`logger.info(patient_count)` although a count is not sensitive, and it
misses a value logged under a name that is not on the list, a log call
that spans lines, and a logging function it does not recognise. Treat a
hit as a prompt to look, and treat a clean scan as no evidence that logs
are free of personal data.

## Review Gate

Human review is required for any of the following:

- Broadening data collection (new fields, new signals, new sources).
- Adding third-party data egress (new vendor, new API integration that
  sends personal data outbound).
- Weakening a declared privacy default (e.g., flipping an opt-in to
  opt-out, removing a consent gate, loosening a retention policy).
- Changing the declared legal regime in the privacy profile.
- Logging PII-shaped data (email addresses, device IDs, IP addresses,
  user-content fragments) to observability systems, crash reporters, or
  analytics pipelines.

Agents may not perform any of the above without explicit human approval
and a corresponding privacy artifact update.

## See Also

- Module definition: [`module.yaml`](module.yaml)
- Active modules table: [`HARNESS.md`](../../../../HARNESS.md)
- Templates: `platform/templates/privacy/`
- Origin: [`ADR-0018`](../../../../docs/adr/ADR-0018-privacy-by-default-posture.md), [`PRD-0018`](../../../../docs/requirements/PRD-0018-privacy-by-design.md)
