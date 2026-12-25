<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# OPP-0076 — Name the source of every outside fact: an operating principle

**Status:** accepted
**Owner:** @unclenate
**Created:** 2026-12-23
**Last Updated:** 2026-12-25 *(accepted by the maintainer; § 13 added to the operating principles; status proposed → exploring. Prior: 2026-12-23 filed; design only)*
**Confidence:** medium-high (eight recorded instances over three months; the wording below is a first draft and no record has yet been written under it)

---

## Thesis

Records in this repository state facts about things outside it: a vendor's tool list, a package's current
version, what a standard says, a service's limits. Eight times since September one of those facts was wrong
or out of date when a design leaned on it. Each time the cause was the same. The record gave the fact, and
often a date, but not where the fact was read. A later reader could not tell a fact read from the publisher's
own page from one carried over from a summary.

This proposes a new section in `docs/operating-principles.md`. Provisional wording:

> **Name the source of every outside fact.** When a record states a fact about something outside this
> repository, write beside it where it was read and on what date. Prefer the publisher's own registry,
> reference, or specification to a guide or summary that mentions it. Before a decision rests on the fact,
> read the source again on that day and say which facts were re-read and which were not. A dated fact with
> no named source is unverified.

This OPP is the design half only. The section itself is a second, separate change, made if this is accepted.
That split follows § 9 and the recipe OPP-0037 used for § 10.

## Origin / Evidence

Eight observations in `docs/knowledge/shared-observations.md` record the pattern. They are listed by date and
by the opening words of their headings, since line numbers move as the file grows.

1. **2026-09-16, OPP-0064** ("A peer's report of an external tool's behavior splits cleanly…"). A peer
   session reported a new headless command-line mode in a vendor's tool. The vendor's documentation confirmed
   that the mode exists and contradicted the reported argument form. The code that depended on the argument
   form was deferred.
2. **2026-09-30, OPP-0062** ("A design record's own external-spec citations need primary-source
   verification…"). The record's facts about an external protocol came from a secondary research pass. The
   specification confirmed four and refuted one.
3. **2026-11-17, OPP-0072** ("When an external tool's only execution path takes opaque code…"). The first
   draft was designed around a tool the vendor had removed about ten weeks earlier. The research had used a
   six-month-old launch announcement and not the current tool listing. The draft was rewritten before merge.
4. **2026-11-19, OPP-0062 and OPP-0066** ("A record's own 'confirmed against primary sources' note ages like
   any other claim…"). The note saying OPP-0062's facts were confirmed was itself wrong: the field list
   matched an older version of the schema, and a cited paper did not say what it was cited for.
5. **2026-12-03, OPP-0072** ("Accepting a proposal accepts its direction, not its untested claims…"). On the
   day of acceptance one source was re-read and three were not. The record listed the unread ones so that
   their earlier dates would not be taken as current.
6. **2026-12-03, OPP-0073** ("When a technology arrives as a migration…"). Research came back at three
   levels: the publisher's page, a third party's account, and a search summary. One search summary gave two
   different numbers for the same executive order. Each fact was marked with its level.
7. **2026-12-13, OPP-0072 and PRD-0042** ("A dated external fact is only as good as the source it was read
   from…"). Both records said, with a date, that version 1.6.3 of a vendor's proxy was current. On that date
   the current release was 2.0.0. The package index showed this in one request. A version floor set from the
   wrong figure would have sat below a release that added an enforcement fix.
8. **2026-12-21, OPP-0073** ("Re-reading a proposal's sources is cheap…"). Fourteen marked claims were
   re-read from the publishers' own documents. Thirteen held. The one that failed was a claim an inventory
   state depended on. One of the research agents also reported that a document did not mention something it
   does mention.

Three things recur across them.

- **The error was found by reading the publisher's own source, and that took little effort.** A package
  index, a specification, a tool listing, a register's API. In no case was the correct fact hard to get.
- **A date without a source made a fact look checked.** Instances 4 and 7 are the clearest: the record said
  when, and a reader took that as proof.
- **The wrong fact was usually one the design depended on.** Instances 3, 7 and 8 would each have changed
  what was built.

A related observation is not counted. On 2026-12-22 an installed OpenShell release turned out to be unable to
start a sandbox ("When the planned test cannot run…"). That is "installed is not the same as working", which
is about a local state and not about a fact read from outside.

The bar in § 9 for promoting a pattern is three instances. This has eight.

## Why Now

- **The practice already exists and is re-derived each time.** OPP-0073 and OPP-0075 mark each outside fact by
  how it was read. OPP-0072 gave a date without a source for the version in instance 7. A principle gives
  new records one place to take the practice from.
- **Three records are waiting on outside events.** The OpenShell module, PRD-0042 Stages 2 to 4, and PRD-0043
  Stage 3 will each resume weeks or months after their facts were last read. Those facts will be stale by
  then, and the principle says what to do on the day work resumes.
- **The count was wrong from memory.** The session that proposed this said the pattern had been seen three
  times in December. A search of the observations file found eight since September. The longer it stays
  uncollected, the less of it anyone remembers.

## Risks / Open Questions

1. **New section or an addition to an existing one.** Bias: **a new section, § 13.** § 10 is about claims the
   framework makes about itself and whether a check reads them. This is about claims the framework's records
   make about other people's systems, where no check in this repository can read the truth. It is a different
   subject and would be lost as a bullet under § 10.
2. **What counts as an outside fact.** Bias: a version, a count, a limit, a date, a name of a tool or field,
   or a statement of what a specification or regulation says, where the thing described is not in this
   repository. General background ("TLS uses certificates") is out of scope. The section should give this
   list, because without it the rule reads as "cite everything".
3. **How much to write per fact.** Bias: the source and the date, in the sentence or in a table column. For a
   proposal built on research, also the level at which it was read (publisher, third party, search summary),
   as OPP-0073 does. No footnote apparatus and no separate bibliography file.
4. **Whether to check it mechanically.** Bias: **not yet; the section says it is Asserted-only in § 10's
   terms.** A validator could require a "read from" column in tables that have a date column, but it could
   not tell a real source from a plausible one, and the two records that follow the practice do it in two
   different shapes. Look again after three more records have been written under the section.
5. **Existing records.** Bias: do not go back over them. The principle applies to new records and to an old
   record on the day a decision is taken from it, which is when instance 5 says the re-read belongs.
6. **Facts gathered by a research agent.** Bias: the section says an agent's report is a lead at whatever
   level the agent read it, and that a report resting on an absence ("the document does not say") is checked
   by searching the text directly. Instance 8 is the evidence.
7. **Status on acceptance.** Bias: this stays `proposed` until the change that adds the section. That change
   moves it to `exploring` in the same commit, and the section edit is what satisfies the distillation rule
   there. No PRD: the whole design is in this record and the section is under a day's work.

## Disposition

Proposed 2026-12-23.

**2026-12-25 (proposed → exploring):** § 13 "Name the Source of Every Outside Fact" was added to
[operating-principles.md](../operating-principles.md) in the change that made this status move, as open
question 7 planned. The seven open questions were settled as their stated biases: a new section; a stated
scope for "outside fact"; source and date inline, with the read level for research-built proposals; no
validator, labelled Asserted-only; no revision of existing records; agent reports treated as leads; no PRD.
The section groups the eight instances under the four records they belong to. 
**2026-12-25 (exploring → accepted):** Accepted by @unclenate after § 13 merged. The principle is in force
for new records and for an old record on the day a decision is taken from it. It remains unchecked by any
validator; open question 4 says to look at that again after three more records have been written under it.

If accepted, the follow-up change adds § 13 to `docs/operating-principles.md` in the shape § 9 and § 10 use:
the principle, a few explanatory points, a "First applied" paragraph naming the eight instances, and a
closing prompt for someone drafting a record. It updates that file's header line and this record's status and
index rows in the same commit.

## Promotion

No PRD. The promotion is § 13 of [operating-principles.md](../operating-principles.md), described in the
change-log entry dated 2026-12-25.
