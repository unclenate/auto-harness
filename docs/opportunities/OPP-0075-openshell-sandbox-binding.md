<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# OPP-0075 — Bind harness policy to a sandbox that enforces it: an `agents/openshell` binding

**Status:** accepted
**Owner:** @unclenate
**Created:** 2026-12-20
**Last Updated:** 2026-12-22 *(first run: the offline checker tested; no sandbox could start)*
**Confidence:** low (design only; OpenShell was read from its repository and documentation on one day and never run; the mapping from harness paths and tiers to sandbox policy is untested)

---

## Thesis

Most of what the harness says about what an AI assistant may do is advice the assistant is asked to follow.
OpenShell is an open-source sandbox that runs an assistant under a policy file and enforces that policy in
the kernel and in a network proxy. It also ships an offline checker that compares a project's sandbox policy
against a boundary policy. A binding would let the harness supply the boundary, the project commit its
sandbox policy, and the project's CI prove the second stays inside the first. That moves several claims from
asserted to checked without the harness running anything.

## Origin / Evidence

The maintainer asked on 2026-12-20 for the fastest value from integrating with OpenShell and NOCA, and with
other projects from the same ecosystem if the findings supported it. Four research agents profiled the two
projects, surveyed adjacent ones, and mapped this repository's existing seams. The claims this record rests on
were then re-read from the sources.

**How each fact was read.** *Primary* means read from the repository or its documentation on 2026-12-20.
*Agent* means reported by a research agent from the repository and not re-read.

| Fact | Read |
| --- | --- |
| `github.com/NVIDIA/OpenShell` resolves to `ai-openshell/openshell` (same repository id); the README says development moved there under the CNCF | Primary |
| Apache-2.0; latest release v0.1.13 on 2026-12-16; weekly releases | Primary |
| Policy is YAML, `version: 1`, with `filesystem_policy`, `landlock`, `process`, `network_policies`, `network_middlewares` | Primary (`docs/how-it-works/policies/schema.mdx`) |
| Filesystem rules are lists of absolute paths, `read_only` and `read_write`, at most 256; anything unlisted is inaccessible | Primary |
| `openshell-prover check candidate.yaml --boundary boundary.yaml` runs offline; exit 0 within, 1 exceeds, 2 error, 3 unsupported or inconclusive | Primary (`crates/openshell-prover-cli/README.md`) |
| The prover compares filesystem access path by path; a candidate path nested inside a boundary path returns `unsupported` | Primary (`docs/how-it-works/policies/prover.mdx`) |
| A network endpoint's `enforcement` defaults to `audit`, which logs and allows; the prover returns `unsupported` for an audit-mode rule | Agent for the default; primary for the prover behavior |
| Five security advisories since 2026-11-24, two critical on 2026-12-16; all list a patched version, the latest 0.1.13 | Primary (repository advisories) |
| Provider profiles ship for Claude Code, Codex, Copilot, and Cursor; credentials are injected by the supervisor and the assistant sees placeholders | Agent |
| Audit output is OCSF JSON lines, described by the project as best-effort | Agent |
| A gateway interceptor example applies a signed policy to every new sandbox and rejects weakening | Agent (the example directory exists: primary) |
| NOCA is an experimental computer-use research toolkit, first release v0.0.1 on 2026-12-16, pinned to OpenShell v0.1.4, with per-machine configuration and an embedded sandbox policy | Agent; existence, creation date, and the open audit-export request (#73) primary |

**From this repository.** Nothing here mentions OpenShell today. Two modules already govern an external tool
without running it: `agents/acp` and `agents/aws-mcp`. OPP-0072 records the lesson that a policy file nothing
reads is Asserted-only. OPP-0065 sets the anti-goals: do not vendor a runtime, and do not import its
governance features. No helper returns a manifest's active sensitive paths as one list; the flattening lives
inside `validate-sensitive-paths.sh`.

## What is proposed

**1. Module `agents/openshell`**, experimental and opt-in, shaped like `agents/aws-mcp`: a required posture
artifact, sensitive paths on the committed sandbox policy and boundary, a companion rule, and review gates.
The harness does not install, run, or vendor OpenShell.

**2. A posture artifact**, `docs/sandbox/openshell-posture.md`, declaring: the OpenShell version pin and a
floor; which assistants run in the sandbox; the paths of the committed sandbox policy and boundary; Landlock
set to `hard_requirement`; which providers are attached; where audit output goes; and what runs outside the
sandbox and is therefore not covered.

**3. Boundary templates by trust tier.** A small set of boundary policies a project copies and narrows:

- *No network writes.* Read-only access to the code host's API and package registries, nothing else. This is
  the sandbox form of "Tier 3 and above need a person": pushing, installing, and deploying all need the
  network.
- *No cloud control plane.* No cloud provider endpoints at all, which is Tier 5 expressed as a network rule.
- *Process identity* non-root, and Landlock as a hard requirement.

Every network rule in a boundary uses `enforcement: enforce`.

**4. A reference check for the consumer's CI**: run `openshell-prover check` on the committed policy against
the committed boundary, and treat exit codes 1, 2, and 3 all as failure. An `unsupported` result is not a
pass.

**5. An export of the manifest's active sensitive paths** as one list, from `HarnessRegistry`. It is needed
here and by the `agents/acp` reference proxy, which takes the paths as hand-typed flags today.

**6. A pairing with `agents/aws-mcp`.** That module's posture asks how the assistant's credentials are
isolated and accepts `container`. A sandbox that injects credentials and exposes only placeholders is one way
to meet it. The two postures would cross-reference; neither would require the other.

### What this deliberately does not do

- **It does not translate sensitive-path patterns into filesystem rules.** The harness's patterns are
  regular expressions over repository paths, such as one file inside `docs/`. OpenShell's rules are a list of
  allowed directories with no exceptions inside a writable one, and the prover cannot compare nested paths.
  Making a governance file read-only means not granting the working directory as a whole and listing writable
  directories one by one. A project can do that for a few top-level directories; the harness will not
  generate it.
- **It does not cover NOCA.** See below.
- **It does not adopt Cedar policies, the gateway interceptor, or Agent Policy Fabric.** Each is experimental
  or alpha. They are noted as follow-ons.

### Enforcement (operating-principles § 10)

| Claim | Level | Why |
| --- | --- | --- |
| The committed sandbox policy stays within the committed boundary | Half-enforced | The prover checks it, in the consumer's CI, for the features its model covers |
| The assistant actually runs inside a sandbox using that policy | Asserted-only | Nothing in a repository can show how a person launched the assistant |
| The boundary matches the project's trust-tier intent | Asserted-only | A person chooses and narrows the template |
| Changes to the policy, the boundary, or the posture carry a record | Half-enforced | Companion rule, repository paths only |
| Governance files cannot be edited from inside the sandbox | Asserted-only | Not expressible in general; see above |

The prover's own documentation says a passing check "does not attest that a running sandbox installed its
restrictions". The table keeps that distinction.

## The other projects

**NOCA: wait.** It is four days past its first release, its sandbox policy is embedded in the tool, and its
settings are per machine, so there is nothing a repository commits for a validator to read. Its maintainers
have an open request for a stable audit export; if that ships, an evidence-record binding becomes possible.
It governs computer-use agents, which the harness does not yet address at all.

**SkillSpector: tried, modest result.** This is NVIDIA's scanner for assistant skills. Version 2.14.0 was
run on 2026-12-20 over this repository's nine skills in static mode, with no model calls. It reported 16
findings, four of them high. All four high findings are the skills warning against the thing detected: a
sentence quoting an injection phrase in order to describe the denylist, "no chained `curl | sh`", "never
auto-execute Tier 5 actions". The rest are cross-references between skills and two unpinned `npx` test
commands. Nothing needs fixing. The scanner's use to this harness is therefore not for its own skills, which
are prose it wrote, but for a project vetting a third-party skill before installing it. That would be a
small addition to the skills workflow guide, with a reasoned-suppression baseline, and is left as a
follow-on.

**Agent Policy Fabric: watch.** It compiles one signed policy into OpenShell sandbox policy and publishes
JSON Schemas, which suits a file-only integration. Its contracts are `v1alpha1` and the repository is two
months old.

**NeMo Guardrails, garak: later.** Each gives value only when a project runs it against a live model.

## Why Now

The AWS work (PRD-0042) leaves its script tool at Tier 5 wherever credentials are not isolated, and names no
concrete way to isolate them. OpenShell is one. It is also the first external enforcement point found that
ships an offline, exit-code checker, which is the form a harness validator can consume. There is no deadline.

## Risks / Open Questions

- **Nothing here has been run.** The first step after acceptance is to run one assistant in a sandbox under
  a template boundary and record what breaks.
- **The project is young and moving.** Version 0.1.x, weekly releases, two critical policy-bypass advisories
  in the week this was written. The posture pins a version and sets a floor; the floor will need regular
  attention.
- **The prover's model is partial.** It covers filesystem, process, Landlock, TCP, and REST. A policy using
  GraphQL or MCP inspection returns `unsupported`, so a strict check forbids those features. Whether that is
  tolerable for a real project is unknown.
- **Whether tier-shaped network boundaries are usable.** An assistant with no package registry access may
  not be able to do ordinary work. The templates need a real project to tune them.
- **Coupling to one runtime.** This repository's records say not to integrate tightly with a single runtime.
  The binding stays a posture, templates, and a check, and the sensitive-path export is runtime-neutral.
- **Governance moved from NVIDIA to the CNCF** partway through 2026. Some project infrastructure is still on
  NVIDIA's side. Who answers a security report is worth confirming before relying on it.
- **Telemetry is on by default** in OpenShell, according to the research report. The posture should require
  it be turned off or declared.

## Disposition

**Accepted 2026-12-21** by the maintainer.

**What acceptance covers.** The direction: bind harness policy to an external enforcement point through its
offline checker, with OpenShell first. It does not cover the untested claims. OpenShell has still not been
run, and the tier-to-network mapping is still a guess.

**Shipped with the acceptance (part 5).** `platform/bootstrap/export-sensitive-paths.sh` prints the
sensitive-path patterns of every module a manifest activates, as text, JSON with the declaring module, or
flags for the `agents/acp` reference proxy. `HarnessRegistry` gained the helper it uses, and
`validate-sensitive-paths.sh` now calls the same helper, so the exported list and the validated list cannot
differ. It is runtime-neutral and makes no reference to OpenShell.

**Not built.** The module, the posture, the boundary templates, and the CI check (parts 1 to 4 and 6). They
wait for the step named under Promotion.

### First run, 2026-12-22

With the maintainer's go-ahead, on a Mac with OpenShell 0.1.13 installed from Homebrew and Docker running.

**No sandbox could be started.** The gateway service had been failing since it was installed. Version 0.1.13
moved its Docker, Podman, and VM drivers to a separate repository that has published no release, and the
Homebrew package ships none, so the gateway finds no driver and exits. The project tracks this as an open
bug (its issue 6705). Releases up to 0.1.12 shipped the driver, and lack the fixes for the two critical
advisories of 2026-12-16. Nothing was downgraded or built from source. So parts 1 and 2, and whether a
tier-shaped boundary leaves an assistant able to work, are **still untested**.

**The offline checker was tested**, since it needs no gateway. A boundary was written for "no network
writes": read-only access to one code host and one package registry, a non-root identity, and Landlock as a
hard requirement. Seventeen candidate policies were checked against it with `openshell-prover` 0.1.13.

| Candidate change | Exit | Result |
| --- | --- | --- |
| identical; an endpoint removed; network removed; a writable path made read-only | 0 | within boundary |
| adds a cloud provider endpoint | 1 | exceeds |
| read-only access raised to read-write | 1 | exceeds |
| drops the protocol, so any method is allowed | 1 | exceeds |
| adds a binary allowed to use an endpoint | 1 | exceeds |
| Landlock lowered to best effort; identity changed to root | 1 | exceeds |
| inspection set to audit, or the setting omitted | 3 | unsupported |
| a writable path nested in a boundary path; a new writable path; the working directory included | 3 | unsupported |
| a GraphQL endpoint; a wildcard host | 3 | unsupported |

What this establishes:

- **The tier-to-network mapping is checkable.** Every way of widening network reach that was tried is
  caught, as exceeding or as unsupported. Narrowing passes.
- **Exit 3 must fail, and the reason is now concrete.** A policy in audit mode, which logs and allows,
  returns unsupported, while `openshell policy lint` calls the same file valid. A check that passed on
  unsupported, or that relied on lint, would accept a policy that blocks nothing. Omitting the setting has
  the same effect, since audit is the default.
- **A new writable path is reported as unsupported, not as exceeding.** The checker compares only paths
  that match exactly. A project's policy must therefore list the same paths as its boundary, character for
  character, which makes the boundary templates closer to the policy itself than to a loose ceiling.
- **Wildcard hosts are not modeled** when they overlap an exact host. Boundaries should name hosts.
- **JSON output carries a schema version and a reason code**, which is what a validator should read.

One limit found in the documentation, not by test: **the checker sees only the file it is given.** Access
that an attached provider adds, such as the model API an assistant needs, is in the sandbox's effective
policy and not in the committed file. A check of the committed file in CI therefore covers the base policy
only. Checking the effective policy needs a running gateway, which a repository's CI does not have. This
lowers the claim in the enforcement table: "the committed sandbox policy stays within the committed
boundary" holds for the base policy alone.

## Promotion

The sensitive-path export shipped directly from this record on 2026-12-21.

The first run on 2026-12-22 tested the offline checker and could not start a sandbox (see Disposition). The
sandbox half waits for a release that ships a driver for the installed platform.

The module, templates, and reference check need a short PRD, and before that PRD one real run: an assistant
in an OpenShell sandbox under a draft boundary, with what breaks written down. That run installs and starts
software on a machine, so it needs the maintainer's go-ahead. The lesson of PRD-0042, where four stages were
planned around a consumer that did not exist, applies: name who will use the binding before staging it.
