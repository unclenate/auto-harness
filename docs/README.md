<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# `docs/` — auto-harness Governance Records Index

This directory holds the **project's own self-governance records** —
ADRs, PRDs, OPPs, knowledge captures, operating principles, threat
model, audits, and the project-level change log. These are
contributor- and maintainer-targeted; **first-time users should start
at the [repository README](../README.md)**, not here.

The auto-harness project applies its own harness machinery to itself:
this is the artifact tree the kernel and management modules govern.

> **New here?** Read [`../README.md`](../README.md) first for the value
> proposition. The records in this tree are for understanding why
> decisions were made, what's planned, and how the project audits
> itself — not for evaluating whether to adopt the harness.

---

## Quick navigation

- [Architecture Decision Records](#architecture-decision-records-adrs) — what we decided and why
- [Product Requirements Documents](#product-requirements-documents-prds) — specifications for substantive new capabilities
- [Opportunity Records](#opportunity-records-opps) — pre-PRD candidates with promotion contract
- [Knowledge surfaces](#knowledge-surfaces) — observations, distilled learnings, operating principles
- [Project tracking](#project-tracking) — change log, milestones, scope plan, dependency log, revision tracker
- [Product framing](#product-framing) — problem statement, requirements, release intent, personas
- [Security & quality](#security--quality) — threat model, quality audits
- [Roadmap](roadmap.md) — what's released, what's planned, what's toward v1.0

---

## Architecture Decision Records (ADRs)

Decisions that shape how the harness works. ADRs are immutable once
Accepted; supersession is recorded by status flip + a new ADR.

| # | Title | Status |
|---|-------|--------|
| [0001](adr/ADR-0001-modular-governance.md) | Modular Governance | Accepted |
| [0002](adr/ADR-0002-knowledge-capture-structured-observations.md) | Knowledge Capture — Structured Observations | Accepted |
| [0003](adr/ADR-0003-submodule-integration.md) | Submodule Integration | Accepted |
| [0004](adr/ADR-0004-opportunity-capture-record-structure.md) | Opportunity Capture — Record Structure | Accepted |
| [0005](adr/ADR-0005-open-source-cut.md) | Open-Source Cut | Accepted |
| [0006](adr/ADR-0006-interview-driven-management.md) | Interview-Driven Management | Accepted |
| [0007](adr/ADR-0007-agentic-interface-awareness.md) | Agentic Interface Awareness | Accepted |
| [0008](adr/ADR-0008-mcp-awareness.md) | MCP Awareness | Accepted |
| [0009](adr/ADR-0009-ci-hardening.md) | CI Hardening | Accepted |
| [0010](adr/ADR-0010-cheap-satisfiers-for-routine-governance.md) | Cheap Satisfiers for Routine Governance | Accepted |
| [0011](adr/ADR-0011-markdownlint-policy.md) | Markdownlint Policy | Accepted |
| [0012](adr/ADR-0012-opportunity-capture-index-split.md) | Opportunity Capture — Index Split | Accepted |
| [0013](adr/ADR-0013-documentation-information-architecture.md) | Documentation Information Architecture | Accepted (Phases 3–4 superseded by ADR-0016) |
| [0014](adr/ADR-0014-sunset-distilled-learnings.md) | Sunset `distilled-learnings.md` | Accepted |
| [0015](adr/ADR-0015-managed-fleet-delivery-posture.md) | Add `delivery/managed-fleet` Posture | Accepted |
| [0016](adr/ADR-0016-documentation-ia-phase-3-4-target-structure.md) | Documentation IA — Phase 3–4 Target Structure | Accepted |
| [0017](adr/ADR-0017-safety-hardening-roadmap.md) | Safety Hardening Roadmap | Accepted |
| [0018](adr/ADR-0018-privacy-by-default-posture.md) | Privacy-by-Default Posture | Accepted |
| [0019](adr/ADR-0019-digital-twin-scenario-runtime-overlay.md) | Adopt Digital Twin / Scenario Runtime as a Management Overlay | Accepted |
| [0020](adr/ADR-0020-agent-maxtier-ceiling-semantics.md) | Agent `maxTier` is an Upper Ceiling (Caps, Never Grants) | Accepted |
| [0021](adr/ADR-0021-merge-gate-posture.md) | The Merge Gate on `main` Is CI, Not Code-Owner Review | Accepted |

---

## Product Requirements Documents (PRDs)

Specifications for substantive new capabilities, paired with their
originating opportunity records.

| # | Title | Status | OPP |
|---|-------|--------|-----|
| [0001](requirements/PRD-0001-restore-prd-support.md) | Restore PRD Support | Accepted | — |
| [0002](requirements/PRD-0002-extend-prd-template-execution-sections.md) | Extend PRD Template Execution Sections | Accepted | — |
| [0003](requirements/PRD-0003-opportunity-capture-module.md) | Opportunity Capture Module | Accepted | — |
| [0004](requirements/PRD-0004-distillation-triggers.md) | Distillation Triggers | Accepted | [OPP-0004](opportunities/OPP-0004-distillation-triggers.md) |
| [0005](requirements/PRD-0005-consumer-header-hygiene.md) | Consumer Header Hygiene | Accepted | [OPP-0005](opportunities/OPP-0005-consumer-header-hygiene.md) |
| [0006](requirements/PRD-0006-trust-tier-enforcement.md) | Trust-Tier Enforcement | Accepted | [OPP-0006](opportunities/OPP-0006-trust-tier-enforcement.md) |
| [0007](requirements/PRD-0007-canonical-position-artifact.md) | Canonical-Position Artifact | Accepted | [OPP-0007](opportunities/OPP-0007-canonical-position-artifact.md) |
| [0008](requirements/PRD-0008-agent-skill-pack-architecture.md) | Agent Skill-Pack Architecture | Accepted | [OPP-0018](opportunities/OPP-0018-architecture-eval-gated-skill-pack.md) |
| [0009](requirements/PRD-0009-eval-gated-testing-module.md) | Eval-Gated Testing Module | Accepted | [OPP-0019](opportunities/OPP-0019-eval-gated-testing-posture.md) |
| [0010](requirements/PRD-0010-self-hosted-oss-delivery.md) | Self-Hosted OSS Delivery | Accepted | [OPP-0021](opportunities/OPP-0021-delivery-self-hosted-oss.md) |
| [0011](requirements/PRD-0011-distilled-learnings-disposition.md) | Sunset `distilled-learnings.md` | Accepted | [OPP-0026](opportunities/OPP-0026-distilled-learnings-disposition.md) |
| [0012](requirements/PRD-0012-doc-references-consumer-aware.md) | `validate-doc-references` Consumer-Aware Scan | Accepted | [OPP-0023](opportunities/OPP-0023-doc-references-consumer-scan.md) |
| [0013](requirements/PRD-0013-session-cycle-orchestration.md) | Session-Cycle Orchestration and Review-Trigger Taxonomy | Accepted | [OPP-0032](opportunities/OPP-0032-session-cycle-orchestration.md) |
| [0014](requirements/PRD-0014-agent-observability.md) | Agent Observability with OpenTelemetry Semantic Conventions | Accepted | [OPP-0029](opportunities/OPP-0029-agent-observability.md) |
| [0015](requirements/PRD-0015-validate-skill-content.md) | Skill Content Safety Validator (`validate-skill-content.sh`) | Accepted | [OPP-0033](opportunities/OPP-0033-validate-skill-content.md) |
| [0016](requirements/PRD-0016-security-static-analysis-module.md) | Security Static Analysis Module (`management/security-static-analysis`) | Accepted | [OPP-0035](opportunities/OPP-0035-security-static-analysis.md) |
| [0017](requirements/PRD-0017-healthcare-fhir-smart-wedge.md) | Healthcare FHIR + SMART-on-FHIR Wedge | Accepted | [OPP-0013](opportunities/OPP-0013-domain-family-healthcare-decomposed.md) |
| [0018](requirements/PRD-0018-privacy-by-design.md) | Privacy-by-Design Module (`management/privacy-by-design`) | Accepted | — |
| [0019](requirements/PRD-0019-aec-iso19650-openbim-wedge.md) | AEC ISO 19650 + openBIM Wedge | Accepted | [OPP-0039](opportunities/OPP-0039-domain-family-aec-decomposed.md) |
| [0020](requirements/PRD-0020-bootstrap-hardening-guards-and-preflight.md) | Bootstrap Hardening — Instantiation-Boundary Guards + Dependency Preflight | Accepted | [OPP-0041](opportunities/OPP-0041-onboarding-containment-safety.md), [OPP-0040](opportunities/OPP-0040-cross-platform-install-prerequisites.md) |
| [0021](requirements/PRD-0021-greenfield-onboarding-conservatism.md) | Greenfield Onboarding Conservatism — Route Contextless Greenfield to Discovery | Accepted | [OPP-0042](opportunities/OPP-0042-greenfield-onboarding-conservatism.md) |
| [0022](requirements/PRD-0022-cybersec-osint-maltego-wedge.md) | Cybersecurity OSINT / Maltego Wedge | Proposed | [OPP-0043](opportunities/OPP-0043-domain-family-cybersecurity-decomposed.md) |
| [0023](requirements/PRD-0023-digital-twin-scenario-runtime-overlay.md) | Digital Twin / Scenario Runtime Overlay | Accepted | [OPP-0044](opportunities/OPP-0044-digital-twin-scenario-runtime.md) |
| [0024](requirements/PRD-0024-geospatial-gis-wedge.md) | Geospatial / GIS Wedge (CRS + OGC exchange + BIM↔GIS georeferencing) | Accepted | [OPP-0045](opportunities/OPP-0045-domain-family-geospatial-decomposed.md) |
| [0025](requirements/PRD-0025-work-package-lane-contract.md) | Work-Package Lane Contract (`management/work-package`) | Accepted | [OPP-0046](opportunities/OPP-0046-parallel-multi-agent-work-package-lane-contract.md) |
| [0026](requirements/PRD-0026-publication-boundary-marker.md) | Publication-Boundary Marker (`validate-publication-boundary.sh`) | Accepted | [OPP-0048](opportunities/OPP-0048-redaction-scope-and-publication-boundary-hardening.md) |
| [0027](requirements/PRD-0027-module-stability-tiers.md) | Module Stability Tiers (`validate-module-stability.sh`) | Accepted | [OPP-0050](opportunities/OPP-0050-module-stability-tiers-parity.md) |
| [0028](requirements/PRD-0028-ai-foundry-target.md) | Enterprise AI Foundry Target Awareness (`architectures/ai-foundry-target`) | Accepted | [OPP-0028](opportunities/OPP-0028-ai-foundry-target.md) |
| [0029](requirements/PRD-0029-intelligent-model-routing.md) | Intelligent Model Routing (`architectures/intelligent-model-routing`) | Accepted | [OPP-0030](opportunities/OPP-0030-intelligent-model-routing.md) |
| [0030](requirements/PRD-0030-agent-defense-in-depth.md) | Agent Defense-in-Depth (`architectures/agent-defense-in-depth`) | Accepted | [OPP-0031](opportunities/OPP-0031-agent-defense-in-depth.md) |
| [0031](requirements/PRD-0031-validate-trace-contract.md) | Trace-Contract Content Validator (`validate-trace-contract.sh`) | Accepted | [OPP-0051](opportunities/OPP-0051-frontier-agent-cluster-v2-enforcement.md) |
| [0032](requirements/PRD-0032-cluster-content-validators.md) | Cluster Content Validators — Phases 2–4 (foundry-target / model-routing / defense-in-depth) | Accepted | [OPP-0051](opportunities/OPP-0051-frontier-agent-cluster-v2-enforcement.md) |
| [0033](requirements/PRD-0033-relational-sql-engine-generalization.md) | Relational Data Module Generalization (`data/relational-postgres` → `data/relational-sql`, engine-in-artifact) | Accepted (design-only) | [OPP-0012](opportunities/OPP-0012-data-module-relational-sql-engine-generalization.md) |
| [0034](requirements/PRD-0034-validate-observation-hygiene.md) | Observation-Hygiene Content Validator (`validate-observation-hygiene.sh`) | Accepted (design-only) | [OPP-0053](opportunities/OPP-0053-observation-ledger-hygiene.md) |
| [0035](requirements/PRD-0035-ambient-auto-capture.md) | Ambient Auto-Capture — schema-shaped stub upgrade to the distillation Stop hook | Accepted (design-only) | [OPP-0053](opportunities/OPP-0053-observation-ledger-hygiene.md) |
| [0036](requirements/PRD-0036-status-parity-validator.md) | Status-Parity Validator (`validate-status-parity.sh`) — OPP record status vs. derived index surfaces | Accepted (design-only) | [OPP-0054](opportunities/OPP-0054-status-parity-validator.md) |
| [0037](requirements/PRD-0037-acp-governance-bridge.md) | Agent Client Protocol Governance Bridge (`agents/acp`) — trust-tier → permission-policy mapping | Accepted | [OPP-0056](opportunities/OPP-0056-agent-client-protocol-governance-bridge.md) |
| [0038](requirements/PRD-0038-acp-governance-proxy-reference.md) | ACP Governance Proxy — Reference Implementation (`agents/acp/reference-proxy`) | Accepted | [OPP-0056](opportunities/OPP-0056-agent-client-protocol-governance-bridge.md) |
| [0039](requirements/PRD-0039-agent-coordination-control-loop.md) | Inter-Agent Control-Loop & Cross-Vendor Bus (`management/agent-coordination`) | Accepted | [OPP-0059](opportunities/OPP-0059-inter-agent-control-loop-cross-vendor-bus.md) |
| [0040](requirements/PRD-0040-acp-audit-bridge.md) | ACP Audit → Knowledge-Capture Bridge, with a Tamper-Evident Audit Record (`agents/acp` follow-on) | Accepted | [OPP-0057](opportunities/OPP-0057-acp-audit-knowledge-capture-bridge.md) |
| [0041](requirements/PRD-0041-out-of-band-memory-consolidation-dreaming.md) | Out-of-Band Memory Consolidation ("Dreaming") (`management/memory-consolidation`) | Accepted | [OPP-0058](opportunities/OPP-0058-out-of-band-memory-consolidation-dreaming.md) |
| [0042](requirements/PRD-0042-aws-mcp-governance-binding.md) | AWS MCP Server Governance Binding (`agents/aws-mcp`) | Accepted | [OPP-0072](opportunities/OPP-0072-aws-governance-binding.md) |
| [0043](requirements/PRD-0043-crypto-agility-overlay.md) | Crypto-Agility Overlay (`management/crypto-agility`) | Accepted | [OPP-0073](opportunities/OPP-0073-post-quantum-crypto-agility.md) |
| [0044](requirements/PRD-0044-review-verdict-ledger.md) | Review Verdict Ledger (committed verdicts in `management/agent-coordination`) | Proposed | [OPP-0052](opportunities/OPP-0052-federated-review-lane-contract.md) |

---

## Opportunity Records (OPPs)

Forward-looking pre-PRD candidates managed by the
`opportunity-capture` module. See
[`opportunities/candidates.md`](opportunities/candidates.md) for the
clustered backlog with framing.

| # | Title | Status |
|---|-------|--------|
| [0001](opportunities/OPP-0001-exportable-governance-contract-for-runtime-harnesses.md) | Exportable Governance Contract for Runtime Harnesses | exploring |
| [0002](opportunities/OPP-0002-agentic-interface-awareness.md) | Agentic Interface Awareness | accepted |
| [0003](opportunities/OPP-0003-mcp-producer-and-exportable-governance-via-mcp.md) | MCP Producer and Exportable Governance via MCP | accepted |
| [0004](opportunities/OPP-0004-distillation-triggers.md) | Distillation Triggers | accepted |
| [0005](opportunities/OPP-0005-consumer-header-hygiene.md) | Consumer Header Hygiene | accepted |
| [0006](opportunities/OPP-0006-trust-tier-enforcement.md) | Trust-Tier Enforcement | accepted |
| [0007](opportunities/OPP-0007-canonical-position-artifact.md) | Canonical-Position Artifact | accepted |
| [0008](opportunities/OPP-0008-stack-module-node-javascript-and-coffeescript.md) | Stack Module — Node-JavaScript + CoffeeScript | accepted |
| [0009](opportunities/OPP-0009-data-module-embedded-key-value.md) | Data Module — Embedded Key-Value | accepted |
| [0010](opportunities/OPP-0010-domain-module-cryptographic-identity.md) | Domain Module — Cryptographic Identity | accepted |
| [0011](opportunities/OPP-0011-stack-module-php.md) | Stack Module — PHP — deferred 2026-12-26: the onboarding that motivated it is paused; waits on a real PHP project | deferred |
| [0012](opportunities/OPP-0012-data-module-relational-sql-engine-generalization.md) | Data Module — Relational SQL Engine Generalization | accepted |
| [0013](opportunities/OPP-0013-domain-family-healthcare-decomposed.md) | Domain Family — Healthcare Decomposed | accepted (partial promotion) |
| [0014](opportunities/OPP-0014-polyglot-companion-services.md) | Polyglot Companion Services — disposed 2026-12-26: its only evidence, OpenEMR's Node companion service, was retired upstream in October 2026 and no second instance appeared | rejected |
| [0015](opportunities/OPP-0015-regulated-compliance-test-kits.md) | Regulated Compliance + External Test Kits — deferred 2026-12-26: waits on a regulated project onboarding and a non-healthcare second instance | deferred |
| [0016](opportunities/OPP-0016-specialist-healthcare-review-skills.md) | Specialist Healthcare Review Skills | proposed |
| [0017](opportunities/OPP-0017-legacy-coexistence-template-family.md) | Legacy Coexistence Template Family | proposed |
| [0018](opportunities/OPP-0018-architecture-eval-gated-skill-pack.md) | Authored Eval-Gated Agent Skill-Pack (Tula) | accepted |
| [0019](opportunities/OPP-0019-eval-gated-testing-posture.md) | Binary-Eval Testing Posture (Tula) | accepted |
| [0020](opportunities/OPP-0020-evaluation-tooling-in-harness-toolchain.md) | Evaluation & Safety Tooling in Toolchain (Tula) | proposed |
| [0021](opportunities/OPP-0021-delivery-self-hosted-oss.md) | Delivery — Self-Hosted OSS (Tula) | accepted |
| [0022](opportunities/OPP-0022-patient-facing-health-agent-safety.md) | Patient-Facing Health-Agent Safety (Tula) — deferred 2026-12-26: waits on a non-US evidence project | deferred |
| [0023](opportunities/OPP-0023-doc-references-consumer-scan.md) | `validate-doc-references` Consumer-Aware Scan | accepted |
| [0025](opportunities/OPP-0025-consumer-integration-smoke-test.md) | Consumer-Side Integration Smoke Test | accepted |
| [0026](opportunities/OPP-0026-distilled-learnings-disposition.md) | `distilled-learnings.md` Disposition (Sunset/Revive/Clarify) | accepted |
| [0027](opportunities/OPP-0027-frontier-agent-posture.md) | Frontier-Agent Posture (Management Overlay; Cluster Anchor) | accepted |
| [0028](opportunities/OPP-0028-ai-foundry-target.md) | Enterprise AI Foundry Target Awareness | accepted |
| [0029](opportunities/OPP-0029-agent-observability.md) | Agent Observability with OpenTelemetry Semantic Conventions | accepted |
| [0030](opportunities/OPP-0030-intelligent-model-routing.md) | Intelligent Model Routing as Architectural Primitive | accepted |
| [0031](opportunities/OPP-0031-agent-defense-in-depth.md) | Agent Defense-in-Depth (Microsoft's Four Patterns) | accepted |
| [0032](opportunities/OPP-0032-session-cycle-orchestration.md) | Session-Cycle Orchestration and Review-Trigger Taxonomy | accepted |
| [0033](opportunities/OPP-0033-validate-skill-content.md) | Content-Safety Validator (`validate-skill-content.sh`) | accepted |
| [0034](opportunities/OPP-0034-validate-sensitive-paths.md) | Sensitive-Paths Overlap Validator (`validate-sensitive-paths.sh`) | accepted |
| [0035](opportunities/OPP-0035-security-static-analysis.md) | Security Static Analysis Module (`management/security-static-analysis`) | accepted |
| [0036](opportunities/OPP-0036-validate-knowledge-redaction.md) | Knowledge-Redaction Validator + CODEOWNERS | accepted |
| [0037](opportunities/OPP-0037-classify-before-enforcing-as-operating-principle.md) | Classify-Before-Enforcing as Operating Principle | accepted |
| [0038](opportunities/OPP-0038-adopter-artifact-attribution-boundary.md) | Adopter Artifact Attribution: Signing Governance Without Asserting Rights | proposed |
| [0039](opportunities/OPP-0039-domain-family-aec-decomposed.md) | AEC Domain Family (decomposed) | accepted (partial promotion) |
| [0040](opportunities/OPP-0040-cross-platform-install-prerequisites.md) | Cross-Platform Install Prerequisites: Surface and Preflight Them at First Contact | accepted |
| [0041](opportunities/OPP-0041-onboarding-containment-safety.md) | Onboarding Containment Safety: Never Instantiate or Commit a Consumer Inside the Platform Repo | accepted |
| [0042](opportunities/OPP-0042-greenfield-onboarding-conservatism.md) | Greenfield Onboarding Conservatism: Route Contextless Greenfield to Discovery | accepted |
| [0043](opportunities/OPP-0043-domain-family-cybersecurity-decomposed.md) | Cybersecurity Domain Family (decomposed) | accepted (partial promotion) |
| [0044](opportunities/OPP-0044-digital-twin-scenario-runtime.md) | Digital Twin / Scenario Runtime Governance Overlay | accepted |
| [0045](opportunities/OPP-0045-domain-family-geospatial-decomposed.md) | Geospatial / GIS Domain Family (decomposed) | accepted |
| [0046](opportunities/OPP-0046-parallel-multi-agent-work-package-lane-contract.md) | Parallel Multi-Agent Work-Package Lane Contract | accepted (partial promotion) |
| [0047](opportunities/OPP-0047-delivery-cost-unit-economics-governance.md) | Delivery-Cost & Unit-Economics Governance | proposed |
| [0048](opportunities/OPP-0048-redaction-scope-and-publication-boundary-hardening.md) | Redaction-Scope & Publication-Boundary Hardening | accepted |
| [0049](opportunities/OPP-0049-deep-governance-vertical-harvest.md) | Deep Governance Vertical: Authoring-Pattern Harvest | accepted |
| [0050](opportunities/OPP-0050-module-stability-tiers-parity.md) | Module Stability Tiers & Parity Normalization | accepted |
| [0051](opportunities/OPP-0051-frontier-agent-cluster-v2-enforcement.md) | Frontier-Agent Cluster v2 Enforcement: Artifact-Content Validators | accepted |
| [0052](opportunities/OPP-0052-federated-review-lane-contract.md) | Federated Review-Lane Contract (verdict schema + coordination substrate) — accepted 2026-12-26; promotes to PRD-0044, which places the ledger in `management/agent-coordination` and adopts its verdict vocabulary | accepted |
| [0053](opportunities/OPP-0053-observation-ledger-hygiene.md) | Observation-Ledger Hygiene Gate (structured-agent-ledger validator + ambient auto-capture) | accepted |
| [0054](opportunities/OPP-0054-status-parity-validator.md) | Status-Parity Validator (OPP record status vs. derived index surfaces) | accepted |
| [0055](opportunities/OPP-0055-summary-nav-list-completeness.md) | SUMMARY Nav-List Completeness (gate ADR/PRD/OPP record presence in the SUMMARY nav) | accepted |
| [0056](opportunities/OPP-0056-agent-client-protocol-governance-bridge.md) | Agent Client Protocol (ACP) Governance Bridge (`agents/acp`) — trust-tier → permission-policy mapping | accepted |
| [0057](opportunities/OPP-0057-acp-audit-knowledge-capture-bridge.md) | ACP Audit → Knowledge-Capture Bridge (`agents/acp` follow-on) — session-boundary distillation of the runtime audit into ADR-0002 observations | accepted |
| [0058](opportunities/OPP-0058-out-of-band-memory-consolidation-dreaming.md) | Out-of-Band Memory Consolidation ("Dreaming") — governed propose-only batch consolidation of cross-session transcripts into an evidence-backed proposed knowledge-tree diff; out-of-band complement to in-band PRD-0004 distillation | accepted |
| [0059](opportunities/OPP-0059-inter-agent-control-loop-cross-vendor-bus.md) | Live Inter-Agent Control-Loop & Cross-Vendor Bus — vendor-neutral control semantics split from a file inbox/outbox transport seam; un-defers OPP-0046's cross-agent bus | accepted |
| [0060](opportunities/OPP-0060-cli-transport-adapter.md) | Non-Native (Local-CLI) Transport Adapter — a headless CLI (Codex/Copilot/Grok) participates in the bus over the frozen store/contracts; per-dispatch runner + `build_argv` second gate; fills PRD-0039's deferred non-native-adapter slot; shipped #198/#201 | accepted |
| [0061](opportunities/OPP-0061-validate-agent-bus-linter.md) | `validate-agent-bus.sh` Contract-Conformance Linter — a `--scan-file` checker over a bus-transcript JSONL (envelope/lifecycle/`tier_ceiling`/`sync` caps), operator-run + CI-fixture-tested; moves the schema/lifecycle checks §10 Asserted-only → Half-enforced and sets the deferred `sync` caps | accepted |
| [0062](opportunities/OPP-0062-a2a-agent-card-descriptor-layer.md) | A2A Agent-Card Descriptor Layer + `tier_ceiling` Extension — describe each bus participant with an A2A Agent Card and model `tier_ceiling` as a card extension, with no wire change. Deferred 2026-11-19: the repository has no per-agent descriptors to align, the record's card field list matches an older schema, and the specification allows custom protocol bindings, so "network transports only" was wrong as worded. Waits on a stdio binding accepted upstream or a consumer that reads cards | deferred |
| [0063](opportunities/OPP-0063-consumer-upgrade-safety.md) | Consumer-Upgrade Safety: Compat Affordances + Layout-Agnostic Validators — one root cause (the harness assumes its dogfooded root `platform/`/`SUMMARY.md`/`docs/` layout is the consumer's; a breaking rename shipped with no affordance); F2 (defect) `relational-postgres`→`relational-sql` hard cutover crashes 9/14 validators → deprecation alias + BREAKING note; F1 root-hardcoded `SUMMARY.md` rejects GitBook-from-`docs/`; F3 catalog-counts misreads a `.harness/` mount as drift; F4 `YYYY-MM-DD` placeholder over-match; F5 augment the existing upgrade runbook; field-reported + re-derived on disk | accepted |
| [0064](opportunities/OPP-0064-antigravity-headless-adapter.md) | AntiGravity Headless (`agy`) CLI — Correct the Stale "No Headless CLI" Claim + Non-Native Adapter — the agent-coordination docs cite AntiGravity as the canonical "no headless CLI / IDE-only" example in ≥5 places, now factually false (`agy -p` is a documented headless mode); F1 correct the claim (§10-inward), F2 add a prompt-collapsing permission archetype, F3 judge on output not exit code (issue #408/#318), F4 an `agy` adapter deferred — the peer's `--print=` argv is contradicted by the vendor docs, resolve against a live run; field-reported + web-verified against AntiGravity's own docs | accepted |
| [0065](opportunities/OPP-0065-govern-ruflo-runtime.md) | Govern the ruvnet/claude-flow (`ruflo`) Runtime as a Non-Native Adapter + Positioning Artifact — `ruflo` is `claude-flow` rebranded, a runtime agent meta-harness (LangGraph/CrewAI genre; MIT); its trust/audit are algorithmic, not human-ratified, so it's a governed TARGET not a competitor/dependency. Move 1: govern it via the existing non-native CLI adapter + ACP bridge under trust tiers (near-zero new primitives); Move 2: a positioning artifact (OPP-0056 analog). Out of scope: don't vendor it (inverts the dependency-free posture) or adopt its ADR/metaharness plugins (weaker duplication) — deferred 2026-12-26: no adopter, and the runtime now documents approval levels, so the thesis needs re-deriving | deferred |
| [0066](opportunities/OPP-0066-accessibility-standard-overlay.md) | `management/accessibility-standard` Overlay (WCAG Conformance Gate) — accessibility is absent from the harness as a governed concern; add an opt-in overlay modeled on `security-static-analysis` (sibling of `testing-standard`) for web-app/agentic-ui consumers. Tool-neutral: harness validates the consumer's `docs/quality/accessibility.md` declaration (target WCAG level, audit tool from axe/Lighthouse/pa11y/WAVE, scope, last-audited), audit runs in consumer CI (§10 Half-enforced like SAST); `validate-accessibility.sh` mirrors `validate-sast-coverage.sh`. Harness-native capture of issue #93; design-only | deferred |
| [0067](opportunities/OPP-0067-module-enumeration-parity.md) | Module-Enumeration Parity Validator (gate the catalog mirror the propagation reflex can't enforce) — the selectable-module set on disk is mirrored into five catalog surfaces by the `CLAUDE.md` reflex, but only `SUMMARY.md` is machine-reconciled (`validate-list-completeness`); the other four (`HARNESS.md`, README Module System table, `harness-onboarding/SKILL.md`, `discovery-to-composition.md` Step 6) drift silently. PR #232 proved it — the onboarding catalog (which forbids selecting unlisted modules) listed 46/54, making eight shipped modules unselectable. The "mechanize the mirror" arm of operating-principles §3; sibling of `validate-status-parity` (OPP-0054) / `validate-list-completeness` (OPP-0055). Accepted OPP-direct — shipped as checks 8–9 of `validate-list-completeness` (SKILL.md + discovery-matrix, full-slug-anchored); README table + HARNESS.md deferred follow-on | accepted |
| [0068](opportunities/OPP-0068-complete-catalog-mirror.md) | Complete the Module-Catalog Mirror (README table + HARNESS.md active-module parity) — closes the two surfaces OPP-0067 deferred, completing the five-surface mirror. Check 10 reconciles the README Module System table (modules by leaf name in category rows — backtick-bounded leaf anchor, table-scoped, absent-block skip); check 11 reconciles `HARNESS.md` Active Modules, which is manifest-RELATIVE (every module active in `harness.manifest.yaml` must appear in `HARNESS.md`) — the one catalog check consumer-valuable too. Accepted OPP-direct — shipped as checks 10–11 of `validate-list-completeness` | accepted |
| [0069](opportunities/OPP-0069-harness-reverse-parity.md) | Tighten check 11 — flag a stale HARNESS.md Active Modules row (listed ⇒ active) — the micro-tightening OPP-0068 named: check 11 gates `active ⇒ listed`; this adds the reverse `listed ⇒ active` so a module deactivated in the manifest but left in the HARNESS.md table can't drift (bidirectional set-equality). Low-frequency drift (deactivation is deliberate); accepted OPP-direct — shipped as check 12 of `validate-list-completeness` (column-2 backtick-filtered extraction), making HARNESS.md ⇄ manifest a bidirectional set-equality | accepted |
| [0070](opportunities/OPP-0070-promote-mirror-mechanization.md) | Promote the module-catalog-mirror mechanization into operating-principles § 3 — § 3's "mechanize the reconciliation" law (line 70) now has a completed instance it doesn't point at: OPP-0067/0068/0069 mechanized the module-catalog mirror (checks 8–12, bidirectional), yet § 3 line 63 still reads the five-surface propagation as a manual same-pass rule (understating its own enforcement — inverse of #232's overclaim) and line 70 cites only `validate-status-parity`. Promotes the crystallized refinements (per-surface anchor+authorship, add-rot-vs-remove-rot asymmetry, govern-not-format severity) into § 3. Accepted OPP-direct — § 3 line 63 reconciled + mirror-drift law extended with the module-catalog second instance, in the same PR | accepted |
| [0071](opportunities/OPP-0071-anchor-catalog-checks.md) | Anchor the module-catalog-mirror checks (8/9/11) to the enumeration — close the prose-masking false-negative — checks 8/9/11 match with `assert_contains`'s unanchored whole-file `grep -qF`, so each passes whenever the module slug (8/9) or bare name (11) appears anywhere, including prose, not when the capability-bearing catalog/active row is present — re-creating the OPP-0055 prose-masking false-negative the anchored checks (1–3) and backtick-table-scoped check 10 avoid. Mutation-test-verified: deleting the `management/privacy-by-design` onboarding-catalog row (making it unselectable — the capability regression check 8 prevents) passes 635/635 because prose mentions survive; same for the `HARNESS.md` `base`/`kernel/base` active rows under check 11. 27/54 modules recur in prose. Two coupled § 3 doc-honesty gaps live since #238 (refinement (a)'s "unique to the enumeration per OPP-0055" is false on disk; refinement (c) ranks this surface highest while check 8 is weakest). Accepted OPP-direct — a new `assert_cell_listed` helper anchors checks 8/9 on the slug as a backtick-bounded table cell (not a whole-file substring); check 11 reuses check 12's column extraction for an exact bidirectional set-equality (so `base` no longer masks via `kernel/base`); one `agentic-ui` discovery entry normalized to a structural plus-separated listing; three prose-resistance tests plus a positive control added; § 3 refinement (a) reconciled true-on-disk and refinement (d) added. All four mutation attacks now caught; 282 runs / 0 failures; stays 27 validators | accepted |
| [0072](opportunities/OPP-0072-aws-governance-binding.md) | Govern agent access to AWS through the AWS MCP Server: an IAM-anchored `agents/aws-mcp` binding — AWS's official `agent-toolkit-for-aws` centers on the managed AWS MCP Server. Its only API-executing tool, `aws___run_script`, takes one free-form Python string, so an agent host sees opaque code and cannot classify operations; AWS offers no per-call human approval and points consumers to client-side hooks. AWS's MCP condition keys mark only requests made through the server (not CLI, SDK or shell use of the same credentials), so they are a backstop, not the anchor. Proposes a binding in the reference-tool posture of `agents/acp`, anchored in a dedicated agent role rather than at the host (third revision, 2026-11-17): an agents-family module `platform/agents/aws-mcp/`; a declared posture artifact (accounts with environment class, regions, services in scope, credential isolation, write path); a generated agent-role policy with an explicit-deny action ceiling, an explicit agent deny set, and an enumerated allow of reviewed read actions only (AWS's access-level label proposes candidates and admits nothing); no write role connected to the agent (writes go through a reviewed pipeline or a specified human-assumed role); an agent environment that can resolve only the agent role; flat tool tiering with a reference host binding (`aws___run_script` is Tier 5 by default, lowered only with declared isolation, a current live-check attestation and host script capture, never on script content); a conformance validator that compares committed and deployed policy with the generated one and never interprets IAM semantics; governed off-switches; and governance of the hooks, telemetry, rules files and runtime-fetched skills the toolkit installs. Enforcement is labeled per part: Asserted-only until the validator and its tests exist, Half-enforced after for the committed policy and host binding, Asserted-only for credential isolation and user-level configuration between live checks. The first draft (a `domains/aws` per-operation tier-policy built on a `call_aws` tool AWS has since removed) was overturned by an adversarial review before merge, and the second (allow-list from AWS's access levels, human-assumed write role) by a second review after an account test. Accepted 2026-12-03 with an AWS project as first consumer; design-only and largely untested; promotes to a PRD with staged implementation PRs | accepted |
| [0073](opportunities/OPP-0073-post-quantum-crypto-agility.md) | Govern the post-quantum migration: a `management/crypto-agility` overlay with a cryptographic inventory as its forcing artifact — post-quantum cryptography has final standards and dated deadlines (NIST IR 8547 final, 2026-10-27), and nothing in the catalog asks where a project relies on public-key cryptography, who controls each use, and what the plan is. Proposes an opt-in cross-cutting overlay: a cryptographic inventory and a consumer-declared migration posture as required artifacts, a shape-and-enum validator, companion rules on cryptographic surfaces, Tier 4 handling of keys and TLS policy, and AWS-first provider reference material. The harness does not implement, select, or evaluate cryptography. Design-only; most external facts were read below primary level and are marked | accepted |
| [0074](opportunities/OPP-0074-aws-project-awareness.md) | AWS project awareness: instantiate, assess, and onboard AWS-based projects with a `domains/aws` provider overlay — the harness can govern an assistant's access to AWS (OPP-0072, PRD-0042) but cannot recognize an AWS project: onboarding has no signal for CDK, CloudFormation, SAM, or AWS credential setup in CI, no module is selected by running on AWS, and no composition starts one. Proposes a `domains/aws` provider overlay (sensitive paths, a companion rule, review gates), an account inventory as its required artifact and the upstream of the PRD-0042 posture, AWS signals and findings in the onboarding assessment, two starter compositions, and shared templates and skill. Assessment reads the repository and never an account; instantiating means a governed repository, not AWS resources. Design-only; open question on the Tier 5 criticality rule | accepted |
| [0075](opportunities/OPP-0075-openshell-sandbox-binding.md) | Bind harness policy to a sandbox that enforces it: an `agents/openshell` binding — most of what the harness says an assistant may do is advice; OpenShell is an open-source sandbox that enforces a policy file in the kernel and a network proxy, and ships an offline checker that compares a project's policy with a boundary. Proposes an opt-in `agents/openshell` module: a posture, tier-shaped boundary templates, a CI check using that checker, and an export of the manifest's sensitive paths. Does not translate sensitive-path patterns into filesystem rules, which the sandbox cannot express. NOCA is deferred; SkillSpector was tried on the nine skills and found nothing to fix | accepted |
| [0076](opportunities/OPP-0076-name-the-source-of-outside-facts-as-operating-principle.md) | Name the source of every outside fact: an operating principle — eight times since September a record's fact about something outside the repository (a vendor's tool list, a package version, what a standard says) was wrong or stale when a design leaned on it, each time because the record gave the fact and a date but not where it was read. Proposes a new § 13 in the operating principles: write the source and date beside each outside fact, prefer the publisher's own registry or specification, re-read on the day a decision rests on it, and treat a dated fact with no source as unverified. Design only; the section is a separate change; no validator | accepted |

---

## Knowledge surfaces

- [`knowledge/shared-observations.md`](knowledge/shared-observations.md) —
  append-only severity-tagged observations from project participants
- [`knowledge/distilled-learnings.md`](knowledge/distilled-learnings.md) —
  curated longitudinal synthesis (heavyweight; review-required)
- [`operating-principles.md`](operating-principles.md) — durable how-this-
  project-works truths derived from observations

---

## Project tracking

- [`project/change-log.md`](project/change-log.md) — per-decision audit
  log (different from the externally-visible `CHANGELOG.md` at repo
  root, which covers releases)
- [`project/milestones.md`](project/milestones.md)
- [`project/scope-plan.md`](project/scope-plan.md)
- [`project/dependency-log.md`](project/dependency-log.md)
- [`project/revision-tracker.md`](project/revision-tracker.md)
- [`project/implementation-log-submodule.md`](project/implementation-log-submodule.md)

---

## Product framing

- [`product/problem-statement.md`](product/problem-statement.md)
- [`product/requirements.md`](product/requirements.md)
- [`product/release-intent.md`](product/release-intent.md)

---

## Security & quality

- [`../SECURITY.md`](../SECURITY.md) — disclosure process and supported versions
- [`threat-model.md`](threat-model.md) — adversary models, attack surfaces, mitigations
- [`QUALITY-AUDIT-2026-05-18.md`](QUALITY-AUDIT-2026-05-18.md) — quality-audit 5-lane pass (Wave 1 onboarding readiness)
- [`QUALITY-AUDIT-2026-05-24-documentation.md`](QUALITY-AUDIT-2026-05-24-documentation.md) — documentation-IA audit + 5-phase improvement plan (drives ADR-0013)
- [`QUALITY-AUDIT-2026-05-25-documentation-refresh.md`](QUALITY-AUDIT-2026-05-25-documentation-refresh.md) — Refresh #1: confirms Phase 0+1 closed; merges still-open 2026-05-18 findings; surfaces list-completeness drift class (M-j)
- [`standards/kpi-dictionary.md`](standards/kpi-dictionary.md) — review cadence and quality metrics

---

## How the records cross-reference each other

Most ADRs cite their originating PRD (when one exists). Most PRDs cite
their originating OPP. Most OPPs cite the observations that motivated
them. Reading order for understanding *why* a feature exists:

```text
Observation (insight, severity-tagged)
     │
     ▼
OPP (gap captured, options enumerated, status proposed)
     │  Disposition flipped — exploring
     ▼
PRD (specification, FRs, scope decisions, acceptance criteria)
     │  Status flipped — Accepted
     ▼
ADR (decision recorded, alternatives explained, consequences known)
     │
     ▼
Implementation (the actual code/doc change)
```

See [Diagram 4 — Opportunity → PRD → ADR Lifecycle](architecture/diagrams.md#4-opportunity--prd--adr-lifecycle), [Diagram 8 — OPP → PRD Design-Pressure Cascade](architecture/diagrams.md#8-opp--prd-design-pressure-cascade), and [Stigmergy](architecture/stigmergy.md) for the visual and conceptual references.

---

## When to add a new record

- **Observation** when you notice something worth keeping (severity:
  architectural / process / informational / security)
- **OPP** when an observation has crystallized into a candidate
  capability worth scoping
- **PRD** when an OPP has been promoted to `exploring` and the design
  space is ready to commit
- **ADR** when a substantive decision has been made (typically as part
  of PRD acceptance, sometimes standalone)

See [`platform/workflow/extending-the-harness.md`](../platform/workflow/extending-the-harness.md) § Submitting Your Contribution for the OPP→PRD→ADR cadence the project follows.
