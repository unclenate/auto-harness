# auto-harness — Shared Observations

**Structure:** Structured Template (see README.md § Observation Structure; locked by ADR-0002)
**Write Policy:** heartbeat-only (see README.md § Write Policy; adjustable)
**Last Updated:** 2026-08-15 *(GROK CLIENT-PACK ANALYSIS: first Grok Build TUI session on auto-harness; three observations — native-AGENTS.md client-pack gap (Grok is a client pack, not a model-routing row), vendor-compat dual-authority (Grok also loads Claude/Cursor surfaces), compact-ahead capture belongs in the harness ledger not tool-local memory. Audit-trail companion: docs/project/change-log.md. Next artifact is an OPP for agents/grok-cli (not a GROK.md, not a skill). Prior: 2026-06-30 *(OPP-0027/0047 BACKLOG-HYGIENE RECONCILIATION: the 3-lens triage surfaced two stale-status loose ends from the cluster wave; reconciled both. OPP-0027 (frontier-agent posture anchor) flipped `proposed`→`accepted` — its four satellites all shipped (OPP-0028/0029/0030/0031 + v2 enforcement OPP-0051), and the `management/frontier-agent-posture` umbrella overlay it also proposed was deliberately NOT built (per the OPP's own OQ1 bias toward incremental à-la-carte adoption; an umbrella would add a forcing dep with no new capability). OPP-0047 (delivery-cost) stays `proposed` (wedge unbuilt) but its Disposition now cross-links PRD-0025, which adopted it as a deferred v2 phase of `management/work-package`. NEW OBSERVATION (anchor-OPP disposition): a cluster-anchor OPP is "accepted" when its satellites ship even if a standalone umbrella it also proposed is dropped-as-redundant — "accepted" requires value delivered + every sub-proposal explicitly dispositioned (built / dropped / split), never silent residue; anchors drift worst because their value arrives distributed across satellites so no single merge flips them. Satisfies the PRD-0004 distillation rule fired by the two modified OPPs. Prior: 2026-06-28 OPP-0025 IMPLEMENTATION (consumer-side integration smoke test): after the frontier-agent cluster thread closed, a 3-lens backlog triage (value / readiness / staleness, 3 parallel agents) converged on OPP-0025 as the highest value×readiness item with no maintainer-strategic gate; shipped it directly per the half-day-fully-biased-OPP discipline (no PRD). Added a `submodule-smoke-test` job to both consumer CI templates (github-actions.yml + gitlab-ci.yml) — clean-checkout separate job that asserts `.harness/` materialized + smoke-runs one validator — plus a CI-README § and a present-tense recipe in submodule-integration.md §6. Additive (no validator/module/§10/count change). Flipped OPP-0025 proposed→accepted. NEW OBSERVATION (cross-repo enforcement topology): some failure modes are structurally invisible to the PRODUCER's own CI (the harness IS the upstream, so it has no consumer-side clone) — the only mechanical check is one the producer SHIPS INTO the consumer's CI as a templated primitive; the producer authors+distributes the enforcement rather than running it (npm-pack/cold-pull/clean-VM-tap shape, but the shipped artifact is the test itself). The intra-repo sibling gap is already closed producer-side by validate-list-completeness; the cross-repo one fundamentally can't be. Triage also surfaced 2 hygiene loose ends (OPP-0027 anchor = closeable now its 4 satellites shipped; OPP-0047 needs a PRD-0025 cross-link) — noted for a maintainer pass, not bundled here. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0025. Prior: 2026-06-28 PRD-0032 IMPLEMENTATION (cluster content validators phases 2-4, OPP-0051): shipped the THREE remaining artifact-content validators in ONE PR — validate-foundry-target.sh (foundries enum + live/roadmap status), validate-model-routing.sh (≥1 task→model route, providers free-form), validate-agent-defense-in-depth.sh (all four pattern keys) — each a near-exact copy of the validate-trace-contract.sh skeleton with artifact + invariants swapped, + machine-checkable frontmatter added to its template (self-validating). 16 new fixture tests (203 total, 0 fail), shellcheck-clean, predict-clean. Validator count 21→24; full propagation across ~8 surfaces ×3. **The cluster's artifact-content v2 enforcement is now COMPLETE across all four satellites** (trace-contract + foundry-target + model-routing + defense-in-depth); only the code-cross-reference half remains deferred. NEW OBSERVATION (validator-family cost is propagation, not logic): the per-instance logic is ~30 trivial lines but propagation is O(N×surfaces) — bundling the family in one PR touches each surface ONCE (one README-table edit for 3 rows, one count bump 21→24) instead of 3×8 surface visits + 3 count reconciliations across 3 PRs; the design-time one-change-class→one-PRD call pays off at impl as propagation amortization. Satisfies the PRD-0004 distillation rule fired by the modified kernel/base module.yaml + OPP-0051. Prior: 2026-06-28 PRD-0032 (cluster content validators, phases 2-4 of OPP-0051, design-only): ratified the THREE remaining artifact-content validators in ONE family PRD — validate-foundry-target.sh (foundries enum + live/roadmap status), validate-model-routing.sh (≥1 task→model route; providers free-form, no enum), validate-agent-defense-in-depth.sh (all four pattern keys present). Each mirrors the shipped validate-trace-contract.sh skeleton EXACTLY (requirement-set gate, Bash 3.2 + Ruby YAML.safe_load, 3-state, --scan-file, predict-clean) + adds machine-checkable frontmatter to its template. Impl may be one PR or staged; validator count 21→24. Code-cross-reference half + companion rules stay deferred for all three. NEW OBSERVATION (one change-class = one PRD even for N instances): the three differ only in artifact + invariants — the skeleton is identical — so per §7 they are ONE change-class (the artifact-content-shape pattern), folded into one PRD with a per-instance invariant table rather than three near-copies; the design-doc analog of factoring a shared function. Design-only per §9 (counts unchanged this PR). Satisfies the PRD-0004 distillation rule fired by the modified OPP-0051. Prior: 2026-06-28 PRD-0031 IMPLEMENTATION (`validate-trace-contract.sh`, OPP-0051 first deliverable): shipped the frontier-agent cluster's FIRST v2-enforcement validator — the artifact-content/shape check for `docs/observability/trace-contract.md`, mirroring validate-sast-coverage (Bash 3.2 + inline Ruby YAML.safe_load, 3-state exit, --scan-file fixture seam). Asserts 3 invariants: semconv_version pinned, ≥1 conventional GenAI span (chat/invoke_agent/execute_tool/create_agent/embeddings/invoke_workflow), content_capture ∈ {opt-in,none}. Added the machine-checkable YAML frontmatter to the trace-contract TEMPLATE (line-1, before the copyright comment, real example values so it self-validates — exactly how sast-coverage.md does it). 7 fixture tests (TestValidateTraceContract), shellcheck-clean, predict-clean on the harness. Full propagation: harness.yml CI step, AGENTS.md, harness-governance SKILL chain+bullet, validators/README table+run+test lists, kernel/base validators catalog, README table+mermaid+word-forms, SUMMARY list+count; validator count 20→21 across all catalog-count sites. Flipped OPP-0051 exploring→accepted. NEW OBSERVATION (gate on the artifact's requirement-set, not a module id): unlike sast-coverage (single-owner artifact → gate on module id), trace-contract.md is a SHARED artifact (agent-observability owns it, ai-foundry-target reuses it via deferred-dependency), so the gate must be "any active module requiring the artifact" — keying off requiredArtifacts membership keeps it correct as more modules share the artifact, with no validator edit. Two module-gated variants: single-owner vs shared-artifact. Code-cross-reference half + companion rule stay deferred. Satisfies the PRD-0004 distillation rule fired by the new validator + the modified kernel/base module.yaml + OPP-0051. Prior: 2026-06-28 PRD-0031 (trace-contract content validator, OPP-0051 first deliverable, design-only): ratified `validate-trace-contract.sh` — the artifact-content half's anchor validator, module-gated/predict-clean, mirroring the shipped validate-sast-coverage (parse a small YAML frontmatter block on the artifact, assert presence+shape via Ruby YAML.safe_load, Bash 3.2, 3-state exit, --scan-file fixture seam). Asserts THREE load-bearing invariants: semconv_version pinned, ≥1 span in a conventional GenAI operation shape (chat/invoke_agent/execute_tool/create_agent/embeddings/invoke_workflow), content_capture ∈ {opt-in,none}. CLUSTER-AWARE GATE: activates when ANY active module requires docs/observability/trace-contract.md (agent-observability OR ai-foundry-target, since the latter reuses the artifact via deferred-dependency) — not a single module name. Impl adds a frontmatter block to the trace-contract template (machine-checkable mirror of the prose) + bumps validator count 20→21. NEW OBSERVATION (§10 sub-axis decomposition): split PRD-0014's one Half-enforced claim into C-TRACE-1 (artifact-shape → now Enforced, buildable today) + C-TRACE-2 (runtime-conformance → stays Asserted, needs consumer code path); a §10 claim isn't one dial at the midpoint, it's multiple axes averaged — classify per-axis, and the §10 table becomes the design tool that locates the next buildable validator. Code-cross-ref half + companion rule stay deferred. OPP-0051 proposed→exploring (flips accepted at this validator's impl-merge); other 3 content validators = follow-on phases reusing the skeleton. Design-only per §9 (counts unchanged this PR). Satisfies the PRD-0004 distillation rule fired by the modified OPP-0051. Prior: 2026-06-28 OPP-0051 (frontier-agent cluster v2 enforcement, design-only): opened the deferred v2-enforcement thread the four cluster PRDs each named. KEY MOVE: "v2 enforcement" is NOT a monolith — split it into (1) artifact-content/shape conformance (is the declared artifact internally well-formed? — fixture-testable TODAY, no consumer code, like the shipped validate-sast-coverage) and (2) code-cross-reference (does the declaration match running code? — still needs a fixed consumer code path, STAYS deferred). The original v1 deferral blocked (2) not (1); ship (1). Anchor on validate-trace-contract.sh (OTel trace conformance = the cross-foundry anchor the other three lean on), module-gated/predict-clean; the other three content validators reuse its shape-assertion skeleton as follow-on phases. Asserts load-bearing invariants only (presence+shape), never exhaustive correctness, mirroring validate-module-stability. NEW OBSERVATION (deferral-is-not-a-monolith): harvesting a "deferred to vN" item means re-deriving the SPECIFIC blocker that caused the deferral and testing each sub-capability against it — often a fixture-testable sub-part became buildable while the rest stays blocked; split on that predicate. Proposed (not yet PRD/built). Satisfies the PRD-0004 distillation rule fired by the new OPP-0051. Prior: 2026-06-28 PRD-0030 IMPLEMENTATION (`architectures/agent-defense-in-depth`, OPP-0031): shipped the defense-in-depth v1 — a new opt-in architecture module + TWO templates (`templates/security/agent-defense-in-depth.md` single artifact w/ four named sections one-per-Microsoft-pattern + `append-only-action-log.md`) declaring how a project realizes scope-containment / least-permissions / human-in-the-loop / agent-identity; declarative v1, NO companion rule/validator (v2). **COMPLETES the frontier-agent cluster — all four OPP-0027 satellites (observability/foundry-target/model-routing/defense-in-depth) now built.** Fourth back-to-back cluster module; both templates joined the EXISTING `templates/security/` subdir (no new list-completeness row). Propagation + counts (modules_profiles 51→52, modules_all 60→61, templates 96→98); flipped OPP-0031 exploring→accepted; roadmap now records the cluster fully built. NEW OBSERVATION (conditional-requirement → reviewGate): the action-log is required ONLY WHEN the project declares autonomous actions — a condition module.yaml's two levers (requiredArtifacts always / optionalArtifacts never) can't express and the harness can't observe; encoded it as optionalArtifacts + a reviewGate stating the conditional (schema-permissive, human-enforced), the §10 Half-enforced-by-design shape for any requirement contingent on unobservable consumer behavior. Satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/architectures/agent-defense-in-depth/module.yaml` + modified OPP-0031. Prior: 2026-06-28 PRD-0029 IMPLEMENTATION (`architectures/intelligent-model-routing`, OPP-0030): shipped the model-routing v1 — a new opt-in architecture module + `templates/architecture/model-routing.md` declaring a project's task→model routing table (structured task·model·rationale·constraints), routing criteria (capability/cost/privacy/regulatory/deployment-context), a FREE-FORM provider list (enum rejected — landscape moves), and foundry-routing seams; `model-routing-rationale.md` optional; declarative v1, NO companion rule/validator (v2). Third back-to-back cluster module (after foundry-target) = lowest-drift mirror again; template joined the EXISTING `templates/architecture/` subdir (no new list-completeness row). Propagation + counts (modules_profiles 50→51, modules_all 59→60, templates 95→96); flipped OPP-0030 exploring→accepted; roadmap records it as the third shipped satellite. NEW OBSERVATION (loop-closure-is-also-deferred): this module OWNS the model-routing.md that ai-foundry-target lists OPTIONAL, but shipping the owner did NOT flip foundry-target's optional→required — that would be a BREAKING change for existing foundry-target consumers; hardening optional→required is its own opt-in change-class (§7) gated behind its own version bump, not a silent side effect of a sibling landing. A cluster tightens internal coupling monotonically + deliberately. Satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/architectures/intelligent-model-routing/module.yaml` + modified OPP-0030. Prior: 2026-06-27 PRD-0029 + PRD-0030 DESIGN PASS (frontier-agent cluster completion, OPP-0030 + OPP-0031): authored the two remaining satellite design contracts in one pass — PRD-0029 `architectures/intelligent-model-routing` (task→model routing table, free-form provider list, rationale doc optional) and PRD-0030 `architectures/agent-defense-in-depth` (Microsoft's four patterns as one artifact w/ four sections + optional-but-review-gated append-only-action-log). Both declarative-v1 mirroring the shipped siblings; both reuse EXISTING template subdirs (`templates/architecture/`, `templates/security/`) so no new list-completeness rows; both flip their OPP proposed→exploring (accepted at impl-merge). KEY RATIFICATION JUDGMENT: each OPP PROPOSED a companion rule, but the PRD pass DEFERRED both to v2 — (1) the two shipped siblings are declarative-v1 (enforcing v1 would break cluster consistency) and (2) a declarative architecture overlay has no fixed consumer code path to anchor triggerPaths on, so the proposed rule isn't even well-formed at v1. NEW OBSERVATION: an OPP's proposed enforcement mechanism is a HYPOTHESIS the PRD ratifies against shipped precedent + schema-well-formedness, not a spec to transcribe verbatim — the design-time analog of declare-first-enforce-later. PRD-0029 also closes the deferred-dependency loop (owns the model-routing.md that ai-foundry-target lists optional). Design-only per §9 — modules/templates ship in later impl PRs (counts unchanged this PR). Satisfies the PRD-0004 distillation rule fired by the modified OPP-0030 + OPP-0031. Prior: 2026-06-27 PRD-0028 IMPLEMENTATION (`architectures/ai-foundry-target`, OPP-0028): shipped the foundry-target v1 — a new opt-in architecture module + `templates/architecture/foundry-targets.md` declaring which enterprise AI foundries a project targets (web-verified enum azure-ai-foundry/nvidia-ai-foundry/palantir-aip/aws-bedrock-agentcore/google-vertex-agent-engine/custom, in the artifact not module.yaml) + the three portable evidence axes (OTel trace conformance, portable evals, open-protocol routing/MCP/A2A); declarative v1, NO companion rule/validator (deferred to v2); requires foundry-targets.md + trace-contract.md (reused from shipped OPP-0029), model-routing.md OPTIONAL via optionalArtifacts until OPP-0030 ships. Built back-to-back with its agent-observability sibling = copy-exact, lowest-drift mirror; template subdir `templates/architecture/` mirrors the artifact's docs/ destination dir (new list-completeness row). Propagation + counts (modules_profiles 49→50, modules_all 58→59, templates 94→95); flipped OPP-0028 exploring→accepted. NEW OBSERVATION: the second cluster module built right after a fresh sibling is the lowest-drift build there is — conventions resolved one PR earlier are inherited from an on-disk exemplar, so sequence cluster siblings back-to-back; the deferred-dependency wiring carries zero enforcement cost on the harness's own CI (module-graph checks only dependsOn, required-artifacts is predict-clean). Satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/architectures/ai-foundry-target/module.yaml` + the modified OPP-0028. Prior: 2026-06-27 PRD-0028 (AI foundry target awareness, OPP-0028, design-only): continued the frontier-agent cluster — filed PRD-0028 for an opt-in `architectures/ai-foundry-target` module declaring which enterprise AI foundries a project targets + portable evidence per foundry, mirroring the just-shipped agent-observability sibling (declarative v1, no companion rule/validator). Two agents groundworked; web research reliable (Microsoft rebranded Azure AI Foundry→"Microsoft Foundry"; AWS Bedrock AgentCore GA 2025-10 most-portable, Palantir AIP least; `create_agent`/`invoke_agent` OTel spans = cross-foundry conformance anchor), build-map agent's counts again garbled (claimed 100/101, real is 94→95) — verified, used the real numbers. KEY DESIGN OBSERVATION (the DEFERRED-DEPENDENCY model): a satellite module in a cluster can require artifacts owned by SIBLING modules at different build stages — ai-foundry-target wants trace-contract.md (OPP-0029, SHIPPED) + model-routing.md (OPP-0030, NOT built). Resolution: require the SHIPPED sibling's artifact, make the UNBUILT sibling's artifact OPTIONAL (becomes required-by-convention when its owner ships). This lets a mutually-reinforcing cluster build INCREMENTALLY without a strict dependency chain or blocking each module on all its siblings — the inverse failure of over-coupling. Also: the `foundries` enum lives IN the artifact (frontmatter), NOT module.yaml (the schema rejects arbitrary fields — would've failed validate-manifest). v1 enum web-verified: azure-ai-foundry/nvidia-ai-foundry/palantir-aip/aws-bedrock-agentcore/google-vertex-agent-engine/custom. OPP-0028 promoted proposed→exploring (flips accepted at impl-merge). Satisfies the PRD-0004 distillation rule fired by the modified OPP-0028. Prior: 2026-06-27 PRD-0014 IMPLEMENTATION (`architectures/agent-observability`, OPP-0029): shipped the agent-observability v1 — a new opt-in architecture module declaring a project's OpenTelemetry multi-agent TRACE CONTRACT via two required-artifact templates (`docs/observability/{trace-contract.md,exporters.md}`), NO v1 enforcement (companion rule + validate-trace-contract.sh deferred to v2). Used TWO agents for groundwork: one WEB-VERIFIED the current OTel GenAI semconv (still Development/Experimental, now in the dedicated `semantic-conventions-genai` repo, semconv v1.42.0; live churn `gen_ai.system`→`gen_ai.provider.name`, `gen_ai.prompt`→`gen_ai.input.messages`; content attrs opt-in/privacy-sensitive), one mapped the build. TWO META-OBSERVATIONS: (1) web-grounding a fast-moving external standard AT IMPLEMENTATION beats copying a months-old draft's example pin — the May-drafted PRD's `2026-05-15` pin example was already stale; the template now pins the verified-current version + flags the churn + ties content-capture to privacy-by-design. (2) AGENT OUTPUT MUST BE VERIFIED AGAINST THE SOURCE OF TRUTH: the build-map agent invented module details that CONTRADICTED the PRD — it added companion rules the PRD explicitly defers to v2, the wrong required artifacts, and THREE differently-named templates vs the PRD's TWO. Followed the PRD over the agent; the OTel research + propagation/count map were the reliable agent outputs, the invented module.yaml was not. Propagation + counts (modules_profiles 48→49, modules_all 57→58, templates 92→94); flipped OPP-0029 exploring→accepted. Satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/architectures/agent-observability/module.yaml`. Prior: 2026-06-27 PRD-0014 FINALIZED + ACCEPTED (agent observability, v1.1): picked OPP-0029 as the next thread; reviewed its month-old drafted PRD (2026-05-26) against `main`. LESS drift than PRD-0007 (the ADR-0013 ref is correct — it really is the visual-program ADR; catalog counts were relative not hardcoded), but three real corrections: `type: architectures`→`architecture` (family dir is plural, type value singular — same convention trap as canonical-position), validator count 8→20, and the deferred rationale-expansion operating-principle promotion retargeted §9→§13 (§9 now "Split Design from Implementation"). KEY NEW OBSERVATION: a freshly-shipped always-on structural validator immediately constrains the NEXT module's design — PRD-0014 (drafted 2026-05-26) couldn't have known about `stability` (shipped 2026-06-26 via PRD-0027), but the finalization HAD to add a `stability: beta` requirement to the new module because `validate-module-stability.sh` now blocks any module without it. The catalog's own governance is a moving floor: each always-on validator added becomes a constraint every subsequent module/PRD must satisfy, so finalizing a stale PRD means reconciling against not just renamed conventions but NEWLY-REQUIRED fields that postdate the draft. Core design unchanged (opt-in `architectures/agent-observability` module + trace-contract/exporters templates, no v1 enforcement, OTel version-pin re-verified at impl). OPP-0029 stays exploring (flips at impl-merge). Satisfies the PRD-0004 distillation rule fired by the modified OPP-0029. Prior: 2026-06-26 PRD-0027 IMPLEMENTATION (`validate-module-stability.sh` + 57-module backfill, OPP-0050): shipped module stability tiers end-to-end — an always-on structural validator asserting every module.yaml declares `stability: {experimental|beta|stable}` (presence+enum only), and backfilled all 57 modules against the rubric: 10 STABLE (the harness-dogfooded core — kernel/base, agents base/generic-llm/openclaw/claude-code, delivery/internal-platform, management project-standard/product-lite/knowledge-capture/opportunity-capture), 2 EXPERIMENTAL (stacks/coffeescript, domains/agentic-interfaces), 45 BETA. Wired always-on (kernel/base, harness.yml, AGENTS.md, harness-governance chain, READMEs; validator count 19→20); rubric in extending-the-harness.md + --help; onboarding surfaces stability + an honest stack-parity note; §10 gains a bullet (stability = §10 classify-before-enforcing at the MODULE level). OPP-0050 COMPLETE. Appended the observation that the honest backfill distribution for an alpha platform skews heavily BETA — only 10/57 earned `stable` (those the harness itself dogfoods via its own manifest, the strongest battle-testing signal available), and resisting the temptation to inflate `stable` is the whole point: a module-readiness signal is only worth shipping if it's conservative, so "dogfooded-by-the-harness-manifest OR foundational" was the bright-line test for stable, everything-shipped-but-unproven defaulted to beta, and only genuine scaffolds got experimental. Satisfies the PRD-0004 distillation rule fired by the 57 modified module.yaml files (+ the §10 edit). Prior: 2026-06-26 PRD-0027 (module stability tiers, OPP-0050 wedge): ratified the v1 — a per-module `stability: {experimental|beta|stable}` field + an ALWAYS-ON structural `validate-module-stability.sh` enumerating every module.yaml and blocking any that omits `stability` or is out-of-enum. Because it is always-on (a catalog check like list-completeness, NOT predict-clean), it forces its OWN backfill: the implementing PR must populate all 57 harness modules against a coarse 3-tier rubric (stable=shipped+enforced+dogfooded/founded; beta=shipped/thin-enforcement-or-no-consumer; experimental=scaffold/niche) or the harness's own CI fails. The validator checks presence+enum ONLY, never correctness of the judgment — honesty is an authoring act, as §10 classification is. Stability is a THIRD axis independent of trust tier (risk) and §10 (per-claim enforcement). Flipped OPP-0050 proposed→accepted. Appended the observation that an ALWAYS-ON structural validator is self-forcing: unlike a predict-clean module-gated validator (which no-ops on the harness because the harness doesn't activate the module), a structural catalog check runs against the harness's own catalog, so you CANNOT ship the field-requirement without simultaneously satisfying it everywhere — the validator and the backfill are inseparable in one PR. Deferred (separate change-classes per §7): behavior-gating on experimental, a `deprecated` value + lifecycle policy, stack build-out. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0050. Prior: 2026-06-26 OPP-0050 (module stability tiers & parity normalization): evaluated an external (ChatGPT-lane) leadership platform-review against the actual repo and filed the one structural gap that survived. KEY: the review was a generic outside-in template that pattern-matched "growing platform → under-normalized/sprawling" without seeing the controls — but a field audit showed ~70% already-built (required metadata uniform 6-fields-in-57/57; compatibility via dependsOn+conflictsWith; composition governed by §12 + validate-module-graph; new-module-justification = the §12 inclusion test). The surviving 10%: the catalog has NO module-readiness signal — `stability`/`maturity` in 0/57 modules. Filed OPP-0050 proposing a per-module `stability: {experimental|beta|stable}` field — a THIRD axis INDEPENDENT of trust tier (=risk/autonomy) and §10 (=per-claim enforcement strength); a module can be high-tier+experimental or low-tier+stable. Named `stability` not `maturity` (collision: manifest has `maturity: platform`, digital-twin has consumer twin-maturity). Appended the observation that an outside-in review must be evaluated against the controls that ALREADY EXIST before acting — most "normalize the framework" recommendations were already met by §12/§10/companion-rules/uniform-metadata, and treating them as undone would generate the taxonomy-museum the review itself warned against; the discipline is to distill the surviving signal, not execute the template. Deferred (separate change-classes per §7): behavior-gating on stability, module deprecation/lifecycle policy, stack-parity build-out (stacks/ is 3/4 JS-family — OPP-0011/0012 territory). Satisfies the PRD-0004 distillation rule fired by the new OPP-0050. Prior: 2026-06-26 PRD-0007 IMPLEMENTATION (`management/canonical-position` overlay, OPP-0007): shipped the canonical-position v1 — a new opt-in management overlay (`dependsOn: [kernel/base, project-standard]`) giving a project a single ratified strategic north-star (`docs/canonical-position.md`) every strategy-shaped artifact must cite, revised only via a paired review-artifact (the ratification companion rule); two templates (`templates/canonical-position/{canonical-position.md,review.md}`); propagation + counts (modules_profiles 47→48, modules_all 56→57, templates 90→92); flipped OPP-0007 exploring→accepted. Predict-clean: the harness does NOT activate the module so its citation/ratification rules never fire on the harness's own PRs (the citation rule's `^docs/opportunities/OPP-` trigger would otherwise fire on every OPP edit). TWO PRD-vs-reality reconciliations worth recording: (1) module ids are BARE (`canonical-position`, not `management/canonical-position`) and `dependsOn` references the bare id — the PRD's `management/` prefix was wrong on both; (2) there is NO type-grouped `templates/management/` subdir in the catalog — every template subdir is concern-named — so the templates live under `templates/canonical-position/`, not the PRD's `templates/management/`. Both are the kind of detail a finalized-but-not-against-disk PRD still gets wrong; the implementation pass is where module-convention drift surfaces (mirrors the design-artifact-staleness candidate stub). Satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/management/canonical-position/module.yaml`. Prior: 2026-06-26 PRD-0007 FINALIZED + ACCEPTED (canonical-position artifact, v1.1): picked OPP-0007 as the next backlog thread; reviewing its month-old drafted PRD (2026-05-24) against current `main` surfaced substantial drift — "8 validators" (now 19), stale catalog counts (modules_profiles 26→27 / templates 56→58 vs real 47 / 90), an anticipated "Diagram 10" + "ADR-0013" both since REASSIGNED, and obsolete v0.6.0/v0.7.0 sequencing. Reconciled all of it and accepted PRD-0007 as the v1 design contract; SPLIT FR-006 out (the 3 orthogonal reconciliation-load patterns / Observation E → a follow-up §13) because §9 is now taken by "Split Design from Implementation" and bundling an unrelated operating-principle promotion into the module PR violates §7 (Align File Boundaries with Change-Class Boundaries). Appended the observation that a drafted-but-unaccepted PRD is a DRIFT LIABILITY: catalog counts, section numbers, ADR/diagram reservations, and version plans all rot while it waits, so "finalize-before-accept" must be a real reconciliation pass (re-derive counts vs main, re-check every reserved number, re-test bundled scope against operating-principles added since) — not a rubber-stamp; the same finalize-stale-plan discipline the cybersec-renumber rebase needed. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0007. Prior: 2026-06-25 PRD-0026 IMPLEMENTATION (`validate-publication-boundary.sh`, OPP-0048 mechanism 1): shipped the always-on kernel-level publication-boundary gate — enumerates git-tracked / staged / explicit-path files and exits 1 if any declares a `do-not-publish` marker (frontmatter key or `<!-- do-not-publish: true -->` sentinel, line-start only); `.publication-boundary-ignore` exempts the files that discuss the marker; the parked seed brief now carries the marker locally and stays untracked (CI passes; staging it fails). Wired always-on into kernel/base + harness.yml + AGENTS.md + harness-governance chain + READMEs; validator count 18→19, template count 89→90 (new `templates/governance/` subdir). Appended the observation that the always-on-vs-predict-clean choice is determined by WHO is protected: a module-gated (predict-clean) validator no-ops when its module is inactive, which is correct for opt-in capability overlays (privacy/twin/work-package) but WRONG for a safety floor — a leak gate that only fires when a module is active would miss the very repos that never activate it, so a publication boundary must be always-on like validate-placeholders. Operating-principle §5 (Self-Governance) now names it (the harness turning its own declare-then-enforce contract on itself), which satisfies the AGENTS.md entrypoint companion AND the kernel/base module distillation in one substantive edit. Satisfies the PRD-0004 distillation rule fired by the modified `platform/core/kernel/base/module.yaml`. Prior: 2026-06-24 PRD-0026 (publication-boundary marker, OPP-0048 wedge): backlog triage (3 independent ranking passes over 19 open OPPs) converged on OPP-0048 as highest risk×readiness; filed PRD-0026 ratifying mechanism 1 — an always-on kernel-level `validate-publication-boundary.sh` that fails CI/pre-commit if any GIT-TRACKED file declares a `do-not-publish` marker (no name corpus needed; invisible while the file stays untracked); flipped OPP-0048 proposed→accepted; staged mechanism 2 (configurable content-denylist scan-scope) as a named phase-2 follow-up. Appended the observation that a publish-time gate is the INVERSE of `requiredArtifacts` (a must-NOT-be-tracked assertion), and that on-disk reality disproved the simpler directory-glob design — `docs/superpowers/specs/` holds TEN already-tracked published specs beside the ONE untracked unpublishable brief, so publication intent is a per-FILE property, not a per-directory one. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0048. Prior: 2026-06-24 OPP-0049 Phase 3 (deep-governance-vertical authoring playbook): shipped `platform/workflow/deep-governance-vertical-authoring.md` — the step-by-step playbook §12 references (Step 0 inclusion-test gate, six build steps one-per-ingredient, a worked-examples matrix, the composition-shape + dual-spine decisions, a catalog-wide propagation checklist, a definition of done); flipped OPP-0049 Phase 3 → done; propagated the workflow count 22→23 across four prose sites + the SUMMARY row. The same pass corrected operating-principle §12's "built six" to the accurate **five built + one designed (cybersec, PRD-0022)** — authoring an accurate playbook surfaced that cybersec is designed-not-built on disk (no `domains/cybersec-*` module, no `validate-engagement-charter.sh`), a non-validator PROSE drift the catalog-count and list-completeness validators cannot see because cybersec was never counted as a module. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0049. Prior: 2026-06-20 OPP-0049 (deep-governance-vertical authoring-pattern harvest): filed the design-only OPP that harvests the six-times-proven authoring skeleton (jurisdiction-neutral core + forcing artifact + default-deny bias guardrail + single-concern decomposition + one of three composition shapes + predict-clean module-gated validator) into a §12 operating principle (Phase 2) and an authoring playbook (Phase 3); meta-template deferred (Phase 4). Appended the observation that the skeleton generalizes across BOTH subject-matter domain families and cross-cutting discipline overlays — the inclusion test is neutral-core + forcing-artifact + standards-anchor, which is exactly what separates a deep governance vertical (healthcare/AEC/cybersec/geospatial/privacy/digital-twin) from a thin management overlay (work-package, the negative case, reuses only the predict-clean validator); overlays additionally carry a dual-spine anchor (interoperability standard + values framework) where domains carry one. Satisfies the PRD-0004 distillation rule fired by the new OPP-0049. Prior: 2026-06-19 PRD-0013 IMPLEMENTATION (session-shape workflow doc, origin OPP-0032): shipped `platform/workflow/session-shape.md` — the session-boundary checkpoint taxonomy + the six-class trigger taxonomy + the audit of declared-but-unfired reviews; flipped OPP-0032 → accepted and PRD-0013 → Accepted; appended the observation that all five currently-FIRED declared reviews are PR-boundary (companion rules) while every declared-but-UNFIRED review wants one of the other five trigger-classes the harness has on paper but never built. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0032. Prior: 2026-06-19 PRD-0025 IMPLEMENTATION (Phase 2): shipped the `management/work-package` module + `validate-lane-integrity.sh` (validator chain 17→18) + lane template + idempotent worktree runbook + sample composition + diagram #16, catalog-only / predict-clean (the harness does not activate the module, so the new validator no-ops on the harness's own CI); appended the observation that a diff-checking validator stays cheaply fixture-testable by separating the diff-SOURCE (git, in main mode) from the diff-CHECKER (a pure function over an explicit changed-path list) — `--scan-file <spec> [path...]` exercises the exact lane-vs-diff logic CI runs without standing up a live branch. Satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/management/work-package/module.yaml`. Prior: 2026-06-17 OPP-0048 (redaction-scope & publication-boundary hardening): filed the OPP-0036 follow-up after the 2026-06-17 GitBook / documentation pass re-confirmed a live gap — a public repo parks **untracked** private design material under `docs/superpowers/specs/` (excluded from both the placeholder validator and markdownlint) with zero publish-time gate, guarded today only by agent memory and manual `git add` discipline; appended the observation that the redaction primitive needs a file-level `do-not-publish` **blocking** marker (which requires no name corpus) plus a configurable wider-scope content scan, because per-file git-add discipline does not scale across a shared-identity multi-agent workspace. Satisfies the PRD-0004 distillation rule fired by the new OPP-0048. Prior: 2026-06-15 PRD-0025 promotes OPP-0046's lane wedge as `management/work-package` (design-only); flipped OPP-0046 → accepted (partial promotion) in the same PR; appended the observation that two tightly-coupled OPPs promote best as one module with staged phases — combine the home, sequence the depth — not two modules or two PRDs. Satisfies the PRD-0004 distillation rule fired by the modified OPP-0046. Prior: 2026-06-15 OPP backlog hygiene reconciliation: flipped six OPPs (0006/0033/0034/0036/0037/0045) + PRD-0006/0015 from proposed/exploring to accepted to match shipped reality; appended the observation that OPP/PRD status is un-validated prose that drifts after every implementation wave, the flip belongs in the implementing-PR checklist, and this is the live evidence for a backlog-review cadence (OPP-0032). Satisfies the PRD-0004 distillation rule fired by the six modified OPP files. Prior: 2026-06-15 OPP-0047 (delivery-cost & unit-economics governance): appended the observation that delivery cost is a new governance axis (economics) attaching to the same work-package unit OPP-0046 defines — lane = scope contract, cost record = economic contract — and follows the govern-the-contract-not-the-extraction boundary. Satisfies the PRD-0004 distillation rule fired by the new OPP-0047. Prior: 2026-06-15 OPP-0046 triage (#121 + #122 → parallel multi-agent work-package lane contract): appended the observation that the WP lane is the multi-agent analog of the module declare-then-enforce contract, and that shared-observations.md is already an emergent cross-agent memory bus. Satisfies the PRD-0004 distillation rule fired by the new OPP-0046. Prior: 2026-06-14 Geospatial / GIS wedge IMPLEMENTATION (Phase 2, PRD-0024): shipped three modules + four templates + diagram #15 + the 4-way geospatial-bim-twin composition catalog-only / predict-clean; appended the observation that the first cross-family dependsOn resolved with zero validator changes (a bridge module is a pure composition of existing primitives). Satisfies the PRD-0004 distillation rule fired by the three new module manifests. Prior: 2026-06-13 Geospatial / GIS deep-domain wedge design (OPP-0045 + PRD-0024): appended the observation that a deep-domain vertical can govern a seam between two domains via a cross-family module dependency — generalizing the harness composition model into a three-shape taxonomy (intra-family / domain×overlay / cross-family bridge) — and that the CRS forcing artifact adds a temporal axis to the jurisdiction-profile primitive. Satisfies the PRD-0004 distillation rule fired by the new OPP-0045. Prior: 2026-06-10 Issue #88 sensitivePaths catalog audit: folded every uncovered sensitivePath across seven modules into its own companion triggerPaths (self-coverage, generalizing PR #114), added the disabledValidations escape hatch to validate-sensitive-paths.sh, and gated the class by running the validator over shipped compositions in CI; appended the catalog-wide self-coverage observation. Satisfies the PRD-0004 distillation rule fired by the seven modified module.yaml files. Prior: 2026-06-10 privacy-by-design self-coverage fix: added `^auth/`, `^src/.*user`, and `tracking` to the module's own `companionRules.triggerPaths` so its WARN-layer `sensitivePaths` are self-enforced at the VALIDATE layer rather than relying on another active module to cross-cover them (which `validate-sensitive-paths` overlap-checking silently permitted); appended the observation naming the ambient-cross-coverage masking failure mode and the self-coverage principle. Satisfies the PRD-0004 distillation rule fired by the modified `platform/profiles/management/privacy-by-design/module.yaml`. Prior: 2026-06-10 Digital Twin overlay Phase 2: PRD-0023 implementation — module + 10 templates + 2 Half-enforced WARN validators + skill + composition + discoverability + count propagation shipped catalog-only/predict-clean; the two module-gated validators no-op on the harness's own CI; the dual-spine anchor is now concrete in templates. Prior: 2026-06-10 Digital Twin overlay Phase 1: OPP-0044 + ADR-0019 + PRD-0023 design contract; appended the observation that the deep-domain primitives generalize to a SECOND cross-cutting discipline overlay (after privacy-by-design), and that a twin-governance overlay needs a dual-spine anchor — interoperability/digital-thread standards plus a governance-values framework — to make planning→operational transformation a governed conformance question. Satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0044-digital-twin-scenario-runtime.md` and `docs/adr/ADR-0019-digital-twin-scenario-runtime-overlay.md`. Prior: 2026-06-09 cybersec wedge (OPP-0043 + PRD-0022); 2026-06-07 greenfield conservatism (PRD-0021); 2026-06-06 bootstrap hardening (PRD-0020); 2026-06-05 onboarding safety + install prerequisites; 2026-06-04 AEC wedge Phase 2; the OPP-0038 attribution-boundary observation; and consumer-adoption observations from the fork-held-consumer pin-bump session.)*

Append-only structured observations from project participants (agents
and humans). Read this file on each heartbeat. Observations accumulate
here until distillation.

---

## Observations

### A cluster-anchor OPP is "accepted" when its satellites ship — even if the standalone umbrella it also proposed is deliberately dropped as redundant

- **Context:** OPP-0027 (frontier-agent posture) anchored a four-satellite cluster AND
  proposed a `management/frontier-agent-posture` umbrella overlay that would bundle them.
  The four satellites all shipped (OPP-0028/0029/0030/0031 + the OPP-0051 v2 enforcement);
  the umbrella overlay was never built. After the cluster closed, OPP-0027 sat stale at
  `proposed` — misleading, since its core value was fully delivered.
- **Observation:** An anchor OPP has two parts that resolve *independently*: the satellite
  cluster (the value) and any standalone bundling deliverable (often redundant once the
  satellites compose à la carte). Here the OPP's own Open Question 1 had already biased
  toward incremental adoption over a forced umbrella — so the umbrella was *consciously
  dropped*, not forgotten. The correct disposition is **`accepted`, with a Disposition that
  records the satellites as the realization AND states the umbrella was deliberately not
  built and why** (it adds a forcing dependency with no capability the satellites lack).
  "Accepted" does not require every proposed artifact to ship; it requires the OPP's value
  to be delivered and its remaining sub-proposals to be explicitly dispositioned (built,
  dropped-as-redundant, or split to a fresh OPP) — never left as silent residue.
- **Implication:** When a cluster anchor's satellites all land, close the anchor in the
  same hygiene pass — don't leave it `proposed`. Write the Disposition to distinguish what
  shipped from what was dropped, so a future reader doesn't mistake the dropped umbrella for
  unfinished work (and so a genuine future need for it becomes a clean new OPP, not residue
  on this one). This extends the earlier "OPP status is un-validated prose that drifts after
  every wave" lesson: anchors drift the worst, because their value arrives distributed across
  satellites and no single merge flips them.
- **Severity:** Low — a backlog-disposition lesson; leaving the anchor `proposed` reads as
  "the posture is unbuilt" when it is fully shipped.
- **Contributed-by:** Claude (OPP-0027/0047 hygiene reconciliation, 2026-06-30)

### Some failure modes are structurally invisible to the producer's own CI — the only enforcement is a check the producer ships *into the consumer's* environment

- **Context:** OPP-0025 (consumer-side integration smoke test). When a consumer adopts the
  harness via the git-submodule path, two failures are silent on the first developer's
  machine and only surface for the *second* developer or in *their* CI: a clone without
  `--recurse-submodules` leaves `.harness/` empty, and a pinned submodule SHA can become
  unreachable upstream. The auto-harness CI **cannot see either by construction** — the
  harness *is* the upstream the consumer pins to, so it has no consumer-side clone to test.
- **Observation:** This is a distinct enforcement topology from everything else in the
  catalog. Every other validator runs in the producer's (harness's) own CI against the
  harness's own tree. But a *cross-repo integration contract* has failure modes that live
  entirely in the consumer's environment — invisible to the producer no matter how many
  validators it runs on itself. The only mechanical check is one the producer **ships into
  the consumer's CI** as a copy-pasteable primitive (here, the `submodule-smoke-test` job
  in the consumer CI templates) that then runs on the consumer's every PR. The producer
  can't run the check; it can only *author and distribute* it. This is the same shape as
  `npm pack` smoke tests, container cold-pull verification, and Homebrew clean-VM taps —
  "consume your own artifact in a clean environment" — but the artifact you ship is the
  *test itself*, not a fix.
- **Implication:** When a harness (or any producer of a consumed artifact) has a contract
  whose failure surface is on the *consumer* side, don't reach for another producer-side
  validator — it structurally can't observe the failure. Ship the check as a templated
  primitive into the consumer's CI, with clean-checkout semantics (a separate job, not a
  step that inherits hidden local state) and an actionable failure message. The producer's
  job shifts from *running* the enforcement to *authoring and distributing* it. The
  intra-repo sibling of this gap (catalog-index declarations without inbound checks) was
  closeable producer-side and is already handled by `validate-list-completeness.sh`; the
  cross-repo instance fundamentally is not.
- **Severity:** Low — an enforcement-topology lesson; reaching for a producer-side
  validator here would have built something that can never fire on the real failure.
- **Contributed-by:** Claude (OPP-0025 implementation, 2026-06-28)

### For a validator family, the per-instance logic is trivial but propagation is O(N × surfaces) — bundle the family in one PR so each surface is touched once, not N times

- **Context:** Implementing PRD-0032 shipped three sibling validators
  (`validate-foundry-target.sh` / `validate-model-routing.sh` /
  `validate-agent-defense-in-depth.sh`) in **one** PR. The three scripts are
  near-identical copies of the `validate-trace-contract.sh` skeleton — each differs only
  in its artifact path and a small invariant block (≈ 30 lines of real logic per script).
- **Observation:** The validator *logic* was the cheap part. The dominant cost was
  **propagation**: every new validator must be wired into ~8 surfaces (CI workflow,
  AGENTS.md, the harness-governance SKILL chain + a bullet, `validators/README` table +
  run-list + test-list, `kernel/base` catalog, root README table + mermaid + word-form
  counts, SUMMARY list + count) and bump the validator count everywhere
  `validate-catalog-counts` asserts it. Done as three separate PRs, that is *3 × 8*
  surface visits — re-opening the same README table, the same CI file, the same count
  sites three times, with three count bumps (21→22→23→24) each needing its own
  reconciliation. Bundled in one PR, each surface is edited **once** (add three rows to
  the README table in a single edit; one count bump 21→24), and the propagation is thought
  through holistically instead of re-derived three times.
- **Implication:** The bundling decision the design PRD made (one change-class → one PRD)
  pays off concretely at *implementation* in **propagation amortization**, not just design
  tidiness. When a family of near-identical artifacts/validators/modules is in flight,
  bundle the implementation too — the marginal cost of "one more instance" is almost
  entirely wiring, and wiring amortizes when the surfaces are open once. (The boundary:
  bundle only when the instances are genuinely a family that touches the *same* surfaces;
  unrelated work in one PR just inflates the diff without amortizing anything.) The
  per-instance logic being trivial is *why* the propagation dominates — and is the signal
  that a single bundled PR is the right unit.
- **Severity:** Low — a PR-batching / cost-model lesson; three separate PRs would have
  triplicated the propagation work and the count-bump reconciliation for ~90 lines of
  shared-skeleton logic.
- **Contributed-by:** Claude (PRD-0032 implementation, 2026-06-28)

### When N artifacts share a validator shape, the change-class is the shape, not the artifact — collapse to one PRD + one skeleton + a per-instance invariant table

- **Context:** After shipping `validate-trace-contract.sh` (PRD-0031), three more cluster
  artifacts (`foundry-targets.md`, `model-routing.md`, `agent-defense-in-depth.md`) each
  need a content validator. The reflexive move is three PRDs mirroring PRD-0031 — but they
  differ only in *which artifact* and *which invariants*; the skeleton (Bash 3.2 + Ruby
  `YAML.safe_load`, 3-state exit, `--scan-file`, the requirement-set gate, predict-clean)
  is byte-for-byte identical.
- **Observation:** Three near-identical PRDs would be ~90% duplicated boilerplate, and
  § 7 (Align File Boundaries with Change-Class Boundaries) says the boundary should follow
  the *change-class*. Here the change-class is **the artifact-content-shape validator
  pattern**, not any one artifact — so the three are *one* change-class with three
  instances. The design collapses to **one PRD (PRD-0032) that references the skeleton
  precedent once and carries a per-instance invariant table** (validator → artifact →
  gate → the 1–3 shape assertions). Implementation can likewise be one PR (three small
  validators from the shared skeleton) or staged, but the *design* is singular.
- **Implication:** The unit of a PRD is a change-class, and a *pattern instantiated N
  times is one change-class*, not N. When you catch yourself about to write the second
  near-copy of a design doc, stop and fold it into a family PRD with a per-instance table —
  the skeleton is stated once, the differences are tabulated, and the reader sees the
  family as a family. This is the design-doc analog of factoring a shared function instead
  of copy-pasting it three times. (Inverse caution: only fold when the skeleton is truly
  identical — if instances diverge in mechanism, they are genuinely separate classes and
  deserve separate PRDs. Here the only per-instance variation is a small invariant set, so
  folding is correct.)
- **Severity:** Low — a PRD-granularity / change-class lesson; three separate PRDs would
  have triplicated the skeleton and obscured that this is one pattern, three instances.
- **Contributed-by:** Claude (PRD-0032 design, 2026-06-28)

### Gate a content validator on the artifact's requirement-set, not a single module id — so it stays correct as more modules come to share the artifact

- **Context:** `validate-trace-contract.sh` (PRD-0031 implementation) is the artifact-content
  validator for `docs/observability/trace-contract.md`. The obvious mirror of
  `validate-sast-coverage.sh` would gate it on one module id (`agent-observability`, which
  owns the artifact). But the cluster's deferred-dependency wiring means a *second* module,
  `ai-foundry-target`, also lists the same artifact in its `requiredArtifacts`.
- **Observation:** Gating on a single module id would silently skip the check for a consumer
  who activates `ai-foundry-target` but not `agent-observability` — yet that consumer still
  has a required `trace-contract.md` that should be well-formed. The correct gate is
  **"activate when *any* active module declares the artifact in `requiredArtifacts`"**
  (`active_modules.select { |m| Array(m["requiredArtifacts"]).include?(ARTIFACT_REL) }`),
  not a hardcoded module name. This keys the validator off the *artifact's requirement-set*
  — the same set `validate-required-artifacts` already computes — so it stays correct
  automatically as more modules come to require the same artifact, with no edit to the
  validator. `validate-sast-coverage` could hardcode its module id only because its artifact
  has exactly one owner; a *shared* artifact needs the set-based gate.
- **Implication:** When a content validator targets an artifact that more than one module
  can require (the norm inside a cluster wired by the deferred-dependency model), derive the
  activation predicate from `requiredArtifacts` membership, not a module id. The module-gated
  pattern has two variants: **single-owner** (gate on the id, like sast-coverage) and
  **shared-artifact** (gate on the requirement-set, like trace-contract). Pick by whether the
  artifact has one owner or many requirers. The set-based gate is strictly more general and
  is the safer default for any cluster artifact.
- **Severity:** Low — a validator-gating-design lesson; the single-id gate would have left a
  real activation path (foundry-target-only consumers) silently unchecked.
- **Contributed-by:** Claude (PRD-0031 implementation, 2026-06-28)

### A § 10 claim decomposes into sub-axes with independent enforcement states — classify per-axis, not per-claim, and the classification table is where you draw the buildable/deferred line

- **Context:** PRD-0031 (the trace-contract content validator) is the first v2-enforcement
  PRD for the frontier-agent cluster. Its § 10 table splits what PRD-0014 carried as one
  Half-enforced claim ("the trace contract is honored") into **two rows**: C-TRACE-1 (the
  contract is internally well-formed — pins a version, declares a conventional span) and
  C-TRACE-2 (the declared spans match the emitted telemetry).
- **Observation:** The two sub-axes have **different enforcement states and different
  readiness**. C-TRACE-1 (artifact-shape) goes to **Enforced** — a content validator can
  assert it today with no consumer code, like `validate-sast-coverage`. C-TRACE-2
  (runtime-conformance) stays **Asserted-only** — it needs a fixed consumer code path that
  a declarative overlay lacks. The original "Half-enforced" wasn't a single dial at the
  midpoint; it was *two dials* — one at "enforceable now," one at "deferred" — averaged
  into one label. Decomposing the claim in the § 10 table is what makes the buildable line
  visible and turns "Half-enforced" from a vague midpoint into a precise statement of which
  axis is covered.
- **Implication:** When a § 10 claim reads "Half-enforced," ask *which axis*. A claim about
  a declared artifact almost always has at least a **shape axis** (is the declaration
  well-formed? — usually enforceable with a content validator) and a **conformance axis**
  (does reality match the declaration? — usually needs the thing being described, often
  deferred). Classify and enforce per-axis. The § 10 table is not just documentation — it
  is the **design tool** that locates the next buildable validator (the highest sub-axis
  currently sitting at Asserted-but-enforceable). This is the per-claim sibling of the
  "deferred-to-v2 is not a monolith" backlog lesson below: there, split the deferral; here,
  split the claim.
- **Severity:** Low — a § 10-classification-discipline refinement; conflating the sub-axes
  is what made the v2 work look monolithic and un-startable.
- **Contributed-by:** Claude (PRD-0031 design, 2026-06-28)

### "Deferred to v2" is not a monolith — harvesting a deferral means re-checking which part now clears the bar that caused the deferral, and splitting on that line

- **Context:** All four frontier-agent-cluster satellites deferred "enforcement" to a v2
  OPP. Opening that thread (OPP-0051), the lazy move is to file "build the four
  validators + companion rules." But the reason v1 deferred was **well-formedness** (a
  declarative architecture overlay has no fixed consumer code path to anchor a companion
  rule on — see the OPP-as-hypothesis observation below), and that reason applies
  **unevenly** across what "enforcement" means.
- **Observation:** "Enforcement" of these artifacts splits cleanly into two halves with
  *different* readiness: (1) **artifact-content / shape conformance** — is the declared
  artifact internally well-formed (pins a version, declares a span in the conventional
  shape)? — which needs **no consumer code** and is **fixture-testable today**, exactly
  like the shipped `validate-sast-coverage` validates `sast-coverage.md` frontmatter; and
  (2) **code-cross-reference** — does the declaration match the running code? — which
  still needs a consumer's fixed code path and stays deferred. The original deferral
  blocked (2), not (1). Treating "v2" as one lump either re-defers buildable work or
  commits to unbuildable work; the right move is to **split on the exact predicate that
  caused the deferral** and ship the half that now clears it.
- **Implication:** When harvesting any "deferred to vN" item, don't re-litigate the whole
  deferral — re-derive the *specific* blocker (here: "no fixed code path") and test each
  sub-capability against it. Often a deferral that read as monolithic at defer-time has a
  fixture-testable sub-part that became (or always was) buildable. The shipped precedent
  to copy is the closest existing validator of the same shape (`validate-sast-coverage`
  for an artifact-content check), not a from-scratch design. This is the harvest-time
  analog of § 9/§ 10: split the buildable contract from the unbuildable one and ship the
  buildable half predict-clean.
- **Severity:** Low — a backlog-harvest-discipline lesson; the lump reading would have
  over-scoped the OPP to four validators + four companion rules, half of them still
  unbuildable.
- **Contributed-by:** Claude (OPP-0051 design, 2026-06-28)

### A conditional artifact requirement the schema can't express belongs in a reviewGate + optionalArtifacts — schema-permissive, human-enforced — not forced into required or dropped

- **Context:** `architectures/agent-defense-in-depth` (PRD-0030 implementation) needed
  its second artifact, `append-only-action-log.md`, to be **required *only when* the
  project declares any autonomous (non-draft) action** — the audit-substantiation of
  pattern #4. A `module.yaml` has exactly two levers: `requiredArtifacts` (always
  required when the module is active) and `optionalArtifacts` (never required). Neither
  expresses "required *if* the project has property X," and the harness cannot see
  property X (whether a consumer's agent acts autonomously) from the manifest.
- **Observation:** The right encoding is **`optionalArtifacts` (so the schema never
  over-requires the artifact for a draft-only product) + a `reviewGates` entry that
  states the conditional** ("when the project declares any autonomous action, the action
  log is required-by-convention; a non-autonomous product may mark it not-applicable").
  This keeps the mechanical validator honest (it only checks what is unconditionally
  true — the module is active, so the *primary* artifact must exist) while the
  conditional, judgment-dependent requirement lives where a human enforces it. Forcing it
  into `requiredArtifacts` would break every draft-only adopter; dropping it to plain
  optional would let an autonomous product silently skip its audit log.
- **Implication:** This is the § 10 classification discipline applied to *artifact
  requirements*: a claim that depends on a project property the harness can't observe is
  **Half-enforced by design** — the schema enforces the unconditional part, a review gate
  carries the conditional part. The same shape recurs whenever a requirement is
  contingent on consumer behavior (autonomous-vs-draft, handles-PHI-or-not,
  is-production-or-not). Reach for a reviewGate before contorting the schema or
  abandoning the requirement.
- **Severity:** Low — an artifact-modeling lesson; both naive encodings (force-required
  or plain-optional) are wrong in opposite directions.
- **Contributed-by:** Claude (PRD-0030 implementation, 2026-06-28)

### Closing a deferred-dependency loop is itself deferred — shipping the owner module does not retroactively tighten the consumer's optional→required artifact

- **Context:** `architectures/intelligent-model-routing` (PRD-0029 implementation) ships
  the module that **owns** `docs/architecture/model-routing.md` — the very artifact the
  earlier-shipped `architectures/ai-foundry-target` lists as **optional** under the
  deferred-dependency model (require the shipped sibling's artifact, make the unbuilt
  sibling's artifact optional). The intuitive move on shipping the owner is to "close
  the loop" by flipping foundry-target's `model-routing.md` from optional to required.
- **Observation:** That tightening was **deliberately not done** in this PR, and
  shouldn't be. Flipping an existing module's `optionalArtifacts` → `requiredArtifacts`
  is a **breaking change for every consumer that already activates foundry-target** —
  their previously-valid project would suddenly fail `validate-required-artifacts`.
  PRD-0028 already named this correctly: the artifact "moves from optional to expected"
  as a **v2 / companion-rule concern for foundry-target**, not a side effect of shipping
  its sibling. So the loop closes in *capability* (the artifact now has an owning module
  and a template) without closing in *enforcement* (foundry-target still treats it
  optional until a deliberate, separately-versioned change).
- **Implication:** The deferred-dependency model has a symmetric exit as well as a
  symmetric entry. Entry: don't couple to unbuilt work (make the sibling's artifact
  optional). Exit: when the sibling ships, don't retroactively harden the coupling in the
  same PR — that converts an additive release into a breaking one. Hardening optional→
  required is its own opt-in change-class (§ 7), gated behind its own version bump and
  ideally a companion rule that only fires for projects that opt into both overlays. A
  cluster tightens its internal coupling **monotonically and deliberately**, never as a
  silent consequence of a sibling landing.
- **Severity:** Low — a release-discipline lesson; the wrong move would have shipped a
  breaking change disguised as an additive one.
- **Contributed-by:** Claude (PRD-0029 implementation, 2026-06-28)

### An OPP's proposed enforcement mechanism is a hypothesis the PRD ratifies against shipped precedent and well-formedness — not a spec to transcribe verbatim

- **Context:** The design pass for the last two frontier-agent-cluster satellites
  (PRD-0029 model-routing / OPP-0030, PRD-0030 defense-in-depth / OPP-0031). Both OPPs,
  written months earlier, **proposed a companion rule** ("edits to routing-decision /
  action-execution code require a matching artifact update"). Taken verbatim, each PRD
  would have specified an *enforcing* v1.
- **Observation:** Two things made "defer the companion rule to v2" the correct
  ratification, and both are only visible at design time against current `main`:
  (1) **shipped precedent** — the two already-built siblings (`agent-observability`,
  `ai-foundry-target`) both shipped declarative-v1 with no companion rule, so an
  enforcing v1 here would make the cluster internally inconsistent; and
  (2) **well-formedness** — a declarative *architecture overlay* has **no fixed consumer
  code path** to anchor a companion rule's `triggerPaths` regex on (unlike a management
  overlay governing known doc paths). The OPP-proposed rule literally cannot be authored
  as a well-formed companion rule at v1. The OPP's mechanism was a *direction*, not a
  buildable spec.
- **Implication:** Treat the "Companion rule:" / "validator:" lines in a proposed OPP as
  **hypotheses to test at PRD time**, the same way agent-synthesized designs are drafts
  to check against the source of truth (see the build-map lesson below). The PRD pass
  reconciles the proposal against (a) what sibling modules actually shipped and (b)
  whether the mechanism is even expressible in the schema — and records the deferral
  explicitly in Non-Goals with the reasoning, so the v2 OPP inherits a clear contract.
  This is the design-time analog of "declare first, enforce later": the OPP declares the
  *intent* to enforce; the PRD decides *whether v1 can*.
- **Severity:** Low — a PRD-authoring-discipline lesson; following the OPPs verbatim
  would have shipped two modules inconsistent with their own cluster.
- **Contributed-by:** Claude (PRD-0029 + PRD-0030 design, 2026-06-27)

### The second module in a cluster, built back-to-back with a fresh sibling, is the lowest-drift build there is — copy-exact from a sibling-on-disk that resolved every convention one PR earlier

- **Context:** `architectures/ai-foundry-target` (PRD-0028 implementation) shipped
  immediately after its sibling `architectures/agent-observability` (PRD-0014,
  merged the same day). The PRD explicitly framed it as "mirrors `agent-observability`
  exactly," and the build bore that out: same id form (bare `ai-foundry-target`), same
  `type: architecture` / `stability: beta` / `dependsOn: [kernel/base]` shape, same
  `validators: [validate-required-artifacts, validate-companions]`, same declarative-v1
  (no companion rule / no validator), same propagation surface set.
- **Observation:** Building a second cluster module *right after* the first is the
  inverse of finalizing a month-old PRD. The high-drift case (canonical-position,
  agent-observability finalization) is a stale spec reconciled against a moved catalog —
  the convention traps (`type: architectures`→`architecture`, bare-id vs prefixed,
  newly-required `stability`, concern-named-not-type-named template subdir) all surface
  at implementation. Here those questions were **already answered on disk one PR
  earlier**, so the second build is a near-mechanical mirror with effectively zero
  convention drift. The only genuinely new decision was template placement, and even
  that followed the established rule: a concern template subdir **mirrors the
  artifact's `docs/` destination directory** (`docs/architecture/foundry-targets.md`
  → `templates/architecture/foundry-targets.md`, a new subdir + its
  list-completeness row), exactly as `docs/observability/` → `templates/observability/`.
- **Implication:** When a cluster has multiple modules to build, **sequence the
  siblings back-to-back** rather than interleaving unrelated work. The first build pays
  the convention-resolution cost; each subsequent sibling inherits the resolved
  conventions from a fresh on-disk exemplar, minimizing per-module drift and review
  load. The deferred-dependency wiring (requiring the shipped sibling's
  `trace-contract.md`, making the unbuilt `model-routing.md` `optional`) also carries
  **zero enforcement cost on the harness's own CI** — `validate-module-graph` checks
  only `dependsOn` resolution (kernel/base), and `validate-required-artifacts` is
  predict-clean because the harness never activates the module, so the cross-artifact
  coupling is invisible until a consumer opts in.
- **Severity:** Low — a build-sequencing and convention-inheritance lesson, applied
  cleanly with a green-first-push expectation.
- **Contributed-by:** Claude (PRD-0028 implementation, 2026-06-27)

### A cluster of mutually-reinforcing modules builds incrementally via the deferred-dependency model — require the shipped sibling's artifact, make the unbuilt one optional

- **Context:** The frontier-agent cluster (OPP-0027 anchor + observability /
  foundry-target / model-routing / defense-in-depth satellites) is *mutually
  reinforcing* — each satellite's value compounds with the others. PRD-0028
  (foundry-target) wants evidence artifacts owned by two siblings at different build
  stages: `trace-contract.md` (OPP-0029, **shipped**) and `model-routing.md`
  (OPP-0030, **not built**).
- **Observation:** The naive design — require all sibling artifacts — would block
  each satellite on *all* the others, forcing a strict build order or a flag day.
  The resolution is the **deferred-dependency model**: a satellite **requires the
  artifact of any sibling that has shipped** and **lists the artifact of any unbuilt
  sibling as `optional`** (it becomes required-by-convention, or a companion-rule
  check, once that sibling ships). So foundry-target requires `foundry-targets.md` +
  `trace-contract.md` and makes `model-routing.md` optional — buildable today,
  tightening automatically as the cluster fills in.
- **Implication:** This is the composition analog of the predict-clean /
  declarative-v1 patterns: don't couple a module to work that doesn't exist yet.
  Mutual reinforcement is expressed through *optional* cross-artifact references that
  harden over time, not a rigid dependency chain. A cluster designed this way can be
  built in *any* order, each piece shippable on its own, with the connective tissue
  (cross-references, later companion rules) added as siblings land. The opposite
  failure — over-coupling — would have made the whole cluster un-shippable until the
  last module existed.
- **Severity:** Low — a composition-design lesson, applied cleanly at PRD-time.
- **Contributed-by:** Claude (PRD-0028 design, 2026-06-27)

### Agents are reliable for research and mapping, unreliable for invention — verify their output against the source of truth, not the other way round

- **Context:** Building the agent-observability module, two subagents ran in
  parallel: one web-verified the current OpenTelemetry GenAI semantic conventions,
  one produced a "convention-correct build map" by reading sibling architecture
  modules.
- **Observation:** The split in reliability was sharp and instructive. The **web
  research was excellent and load-bearing** — it caught that the conventions moved
  to a dedicated repo, are still Development/Experimental, and underwent attribute
  renames that made the PRD's months-old example version pin stale; grounding the
  template at *implementation* time (not draft time) is what kept it accurate. The
  **build-map agent's *factual reads* were accurate** (line numbers, count sites,
  the propagation surfaces) — but its ***invented* module.yaml contradicted the
  PRD**: it added companion rules the PRD explicitly defers to v2, the wrong
  required artifacts, and three differently-named templates against the PRD's two.
  An agent asked to "produce a build map" will helpfully *fill in* a plausible
  design — which is exactly where it diverges from the authoritative spec.
- **Implication:** Use agents for what they're good at — **fan-out research** (web,
  multi-source) and **mechanical mapping/auditing** (find the sites, read the
  conventions, check disk) — and treat their *synthesized designs* as drafts to
  check against the source of truth (the PRD, the sibling on disk), never as the
  spec. The rule "verify agent output against disk/PRD before acting" earned its
  keep twice this session (the PRD-backlog review's mis-statements, and this build
  map). The reliable division of labor: agents gather and map; the controller
  decides and authors against the contract.
- **Severity:** Medium — following the invented build map verbatim would have
  shipped a module contradicting its own accepted PRD.
- **Contributed-by:** Claude (PRD-0014 implementation, 2026-06-27)

### Each always-on structural validator becomes a constraint every later module must satisfy — the governance floor rises under drafted PRDs

- **Context:** Finalizing PRD-0014 (agent observability, drafted 2026-05-26) for
  acceptance. It is a month-old design artifact, so the usual finalize-before-accept
  drift check applied. But one correction was not "drift" in the
  rename/recount sense — it was a *brand-new requirement that did not exist when the
  PRD was written.*
- **Observation:** PRD-0014's new module must now declare `stability: beta` —
  because `validate-module-stability.sh` (always-on, shipped 2026-06-26 via PRD-0027,
  *one day* before this finalization) blocks any `module.yaml` lacking the field.
  The draft could not have anticipated it. So finalize-before-accept has to
  reconcile against three classes now: (1) renamed/recounted **drift** (validator
  count 8→20, `type: architectures`→`architecture`), (2) reassigned **reservations**
  (the deferred §9 promotion → §13), and crucially (3) **newly-required fields** that
  *postdate* the draft. The catalog's own governance floor rises over time: every
  always-on structural validator added (publication-boundary, module-stability)
  becomes a gate every subsequent module and PRD must pass.
- **Implication:** A drafted PRD ages against a *moving* contract, not a static one.
  The reconciliation pass must re-check the design against the validators and
  required fields that exist *now*, not only against the counts and reservations the
  draft named. The longer a PRD waits, the more the floor will have risen beneath it —
  which is another argument for short draft→accept latency (the design-artifact-
  staleness candidate stub), and a reason the implementation should always mirror a
  *current* sibling module rather than the PRD's prose.
- **Severity:** Low — caught at finalization; the fix is one added field.
- **Contributed-by:** Claude (PRD-0014 finalization, 2026-06-27)

### An always-on structural validator forces its own backfill — the requirement and its satisfaction are inseparable in one PR

- **Context:** Module stability (PRD-0027) shipped as an *always-on* validator
  (`validate-module-stability.sh`) — a catalog check like
  `validate-list-completeness`, run against the harness's own modules — rather than
  a *predict-clean* module-gated validator (which no-ops on the harness because the
  harness doesn't activate the gated module).
- **Observation:** The two postures have opposite implementation shapes. A
  predict-clean validator (privacy / twin / work-package) ships **green on an empty
  harness** — the field it requires need not exist anywhere yet, because the
  harness never activates the module. An always-on structural validator ships
  **red until every entity complies** — the moment it lands, the harness's own 57
  modules must *all* declare the field or CI fails. So the validator and the
  full backfill are **one inseparable PR**: you cannot land the requirement and
  populate it separately. (Publication-boundary was the same shape — always-on,
  and it had to mark the one live brief in the same PR.)
- **Implication:** Choose the posture deliberately. *Always-on* is right for a
  property *every* module/file must have (a readiness tier, a leak gate) — and it
  buys you completeness for free (the validator guarantees no module is ever added
  without the field). *Predict-clean* is right for an *opt-in capability* property.
  And the honest backfill matters: of 57 modules only **10** earned `stable` — the
  ones the harness dogfoods via its own manifest, the strongest battle-testing
  evidence available — with everything-shipped-but-unproven defaulting to `beta`.
  A module-readiness signal is only worth shipping if it resists the pull to
  inflate `stable`; the bright line ("dogfooded-by-manifest OR foundational") is
  what keeps it honest.
- **Severity:** Low — a design-shape lesson, caught and applied cleanly.
- **Contributed-by:** Claude (PRD-0027 implementation, 2026-06-26)

### Evaluate an outside-in review against the controls that already exist — then distill the surviving signal, don't execute the template

- **Context:** An external (ChatGPT-lane) leadership review framed `auto-harness` as
  a "growing platform drifting toward a catalog monster without enough
  normalization, parity, and ergonomic control," and asked for a nine-section
  program: module maturity tiers, required metadata, compatibility declarations,
  composition rules, naming discipline, deprecation policy, etc.
- **Observation:** Checked each recommendation against the actual files. Most were
  **already built**: required metadata is uniform (`version`/`summary`/
  `conflictsWith`/`validators`/`companionRules`/`reviewGates` in 57/57 modules);
  compatibility declarations exist (`dependsOn` + `conflictsWith`, enforced by
  `validate-module-graph`); composition is governed (§ 12's three shapes +
  `compositions/`); "when is a new module justified" is the § 12 inclusion test;
  enforcement-to-policy parity is § 10 (Enforced / Half-enforced / Asserted-only).
  The review was an outside-in template that pattern-matched growth → sprawl
  *without seeing the controls* — it hedged with "appears to / may be" throughout.
  Only ~10% survived: there is genuinely **no module-readiness signal**
  (`stability` in 0/57), and `stacks/` is 3/4 JS-family. Filed that as OPP-0050.
- **Implication:** A growing platform attracts "you must be under-normalized"
  reviews; the discipline is to **verify each claim against the machinery that
  already exists** before acting. Executing the template wholesale would have
  rebuilt things we have and generated the exact taxonomy-museum the review warned
  against. The value of an external review is the *narrow gap it surfaces that you
  were blind to* — distill that, record the verdict on the rest honestly, and let
  the already-built parts stand. Module **stability** is a clean addition because it
  is a *third independent axis* (trust tier = risk; § 10 = per-claim enforcement;
  stability = battle-testedness) — it fills a real hole rather than duplicating one.
- **Severity:** Medium — the failure mode (dutifully executing a generic review) is
  expensive motion, not a defect.
- **Contributed-by:** Claude (OPP-0050 filing / external-review evaluation, 2026-06-26)

### Even a freshly-finalized PRD gets module conventions wrong — the implementation pass is where they surface

- **Context:** PRD-0007 was finalized against `main` one step before implementation
  (counts re-derived, stale numbers fixed, scope reconciled). Yet building the
  module from it still hit two convention mismatches the finalization hadn't caught,
  because they require reading sibling *modules*, not the catalog *counts*.
- **Observation:** (1) The PRD specified `id: management/canonical-position` and
  `dependsOn: [management/project-standard]`, but every module id in the catalog is
  **bare** (`canonical-position`, `project-standard`) and `dependsOn` references the
  bare id — the `management/` prefix is the *directory/type*, not part of the id.
  (2) The PRD specified `templates/management/…`, but there is **no type-grouped
  `templates/management/` subdir** — every template subdir is *concern-named*
  (`templates/program/`, `templates/knowledge/`, `templates/work-package/`), so the
  templates belong under `templates/canonical-position/`. Both are invisible to a
  finalization that only re-derives counts; they only surface when you mirror an
  actual sibling module on disk.
- **Implication:** Finalize-before-accept reconciles *catalog-level* drift (counts,
  reserved numbers, section references); a separate class of *convention* drift
  (id/dependsOn form, subdir-naming, field shapes) only surfaces at implementation,
  by copying the nearest real sibling rather than the PRD's prose. Build modules by
  mirroring an existing module of the same type, treating the PRD as the *what* and
  the sibling as the *how*. This is the implementation-time companion to the
  design-artifact-staleness candidate stub.
- **Severity:** Low — caught immediately by reading siblings; predict-clean meant
  no CI fallout. Worth recording so the next module build mirrors-a-sibling first.
- **Contributed-by:** Claude (PRD-0007 implementation, 2026-06-26)

### A drafted-but-unaccepted PRD is a drift liability — "finalize" must mean reconcile, not rubber-stamp

- **Context:** OPP-0007's PRD was drafted 2026-05-24 and sat at `Proposed` for a
  month while the catalog moved underneath it (5 validators → 19; templates 56 → 90;
  operating-principles §§ 9–12 added; ADR/diagram numbers reserved then reassigned).
  Finalizing it for acceptance required deciding whether "finalize" means flip the
  status or actually reconcile the body.
- **Observation:** Every forward-looking number and reservation in the draft had
  rotted: it cited "8 validators," catalog bumps `26→27` / `56→58` (vs. the real
  47 / 90), an anticipated "Diagram 10" and "ADR-0013" that were both since
  reassigned to other work, a stale v0.6.0/v0.7.0 release sequence (both shipped),
  and an FR (FR-006) that bundled an operating-principle promotion to a "§ 9" slot
  now occupied by a different principle. None of this is caught by a validator —
  PRDs aren't on any count or list-completeness surface — so a rubber-stamp
  acceptance would have carried all of it into the implementation PR as a spec the
  builder would dutifully (and wrongly) follow.
- **Implication:** Treat finalize-before-accept as a real reconciliation pass:
  re-derive counts against `main`, re-check every reserved ADR/diagram/section
  number, and re-test any *bundled* scope against principles added since the draft
  (here § 7 "Align File Boundaries" retroactively condemned FR-006's change-class
  mixing, so it was split out). This is the same discipline a stale copy-exact plan
  needs before execution (the cybersec-renumber rebase) — applied to a PRD instead
  of a plan. The longer a design artifact waits between draft and acceptance, the
  more reconciliation it needs, not less.
- **Severity:** Medium — silent spec-rot that a builder would faithfully propagate.
- **Contributed-by:** Claude (OPP-0007 / PRD-0007 finalization, 2026-06-26)

### Always-on vs predict-clean is a who-is-protected decision, not a stylistic one

- **Context:** Implementing PRD-0026's publication-boundary validator raised the
  wiring question every new validator faces here: is it **module-gated /
  predict-clean** (exits 0 when its module is inactive, like
  `validate-privacy-by-design` / `validate-twin-profile` / `validate-lane-integrity`)
  or **always-on** (runs for every harnessed project, like `validate-placeholders`)?
  The catalog's recent validators were all predict-clean, so the default pull was
  to make this one predict-clean too.
- **Observation:** That would be a latent hole. A predict-clean validator no-ops
  for any project that does not activate its module — which is correct for an
  **opt-in capability** (privacy, digital-twin, work-package: you only pay for what
  you turn on). But a **safety floor** must protect the projects that never opt in,
  precisely because those are the ones most likely to leak. A publication gate that
  only fired when a `publication-boundary` module was active would be absent from
  the repos that most need it. So the posture is dictated by *who the control
  protects*: opt-in capability → predict-clean; universal safety floor → always-on,
  wired into `kernel/base` and run unconditionally in CI.
- **Implication:** When adding a validator, ask "does this protect a consumer who
  opted into a feature, or every consumer regardless?" before copying the
  predict-clean template. The predict-clean pattern is the catalog's recent
  default, but it is the wrong default for safety controls.
- **Severity:** Medium — a mis-classified safety validator looks green while
  protecting nobody.
- **Contributed-by:** Claude (PRD-0026 implementation, 2026-06-25)

### A publish-time gate is the inverse of a required artifact — and publication intent is a per-file property, not a per-directory one

- **Context:** OPP-0048's thin wedge (PRD-0026) needed a machine check that the
  parked, untracked Digital-Twin seed brief under `docs/superpowers/specs/` can
  never be accidentally committed to this public repo. The intuitive first design
  was a directory "never-track" glob (`docs/superpowers/specs/**`).
- **Observation:** That design is wrong on contact with disk. `git ls-files
  docs/superpowers/specs/` returns **ten already-tracked, legitimately-published**
  design specs (healthcare, AEC, privacy, cybersec, digital-twin, geospatial, …)
  sharing the directory with the **one** untracked unpublishable brief. A directory
  rule false-positives on all ten. Publication intent is therefore a **per-file**
  property, and the correct primitive is a per-file `do-not-publish` marker matched
  against `git ls-files` — which also needs no corpus of private names (the OPP's
  stated goal) and stays invisible while the file is untracked (its steady state).
- **Implication:** The check is the **inverse of `requiredArtifacts`** — a
  "must-NOT-exist-in-the-tracked-tree" assertion rather than a "must-exist" one,
  and it belongs as an **always-on kernel safety validator** (like
  `validate-placeholders`), not a predict-clean module-gated overlay: a leak gate
  that only fires when a module is active would miss the very repos that never
  activate it. The same shape generalizes — declare an intent on the artifact,
  enforce it by tree membership.
- **Severity:** Medium — the live risk it closes is high (irreversible public leak
  in a shared-identity multi-agent workspace), but the wedge is small.
- **Contributed-by:** Claude (OPP-0048 / PRD-0026 session, 2026-06-24)

### Authoring an accurate playbook is itself an audit — it surfaced merged-doctrine prose drift no validator can see

- **Context:** OPP-0049 Phase 3 ships the deep-governance-vertical authoring
  playbook, whose value depends on a *worked-examples matrix* citing each
  vertical's real on-disk artifacts (module dirs, forcing-artifact paths,
  validators). Building that matrix from disk — not from the PRD index — forced a
  per-vertical existence check.
- **Observation:** The check found that operating-principle § 12 (merged one
  cycle earlier in #135) claimed the harness had **"built six"** verticals and
  listed `domains/cybersec-*` among "four subject-matter domain families." But
  cybersec is **designed, not built**: PRD-0022 is `Proposed`, and there is no
  `domains/cybersec-*` module, no templates, and no `validate-engagement-charter.sh`
  anywhere on disk. The honest count is **five built + one designed**. Every
  validator passed throughout — `validate-catalog-counts` and
  `validate-list-completeness` are self-consistent precisely *because* cybersec
  was never counted as a module; the overstatement lived only in narrative prose,
  which no regex guards.
- **Implication:** A "worked example must cite a real artifact" constraint is a
  cheap, high-yield audit of the doctrine it elaborates — write the elaboration
  *from disk* and divergences from the abstract claim fall out. This is the
  non-validator cross-doc-consistency class (Copilot + holistic review catch it;
  validators do not); fold the correction into the same PR that surfaced it so
  doctrine and elaboration ship consistent. The fix preserved § 12's argument
  (five built still clears the § 9 three-instance bar) and *strengthened* it: a
  vertical designed cleanly against the skeleton before any module exists is
  evidence the skeleton generalizes at design time.
- **Severity:** Medium — corrected in-PR; the lesson (elaborate from disk to
  audit the abstraction) is the durable takeaway.
- **Contributed-by:** Claude (OPP-0049 Phase 3 session, 2026-06-24)

### The deep-governance-vertical skeleton is one pattern across domains and overlays; the inclusion test is what separates it from a thin overlay

- **Context:** Filing OPP-0049 required deciding what the "deep-domain pattern"
  actually *is* after six built instances — four subject-matter domain families
  (healthcare, AEC, cybersec, geospatial) and two cross-cutting discipline
  overlays (privacy, digital-twin). The naïve framing ("how to build a domain
  vertical") under-claims: `operating-principles.md` § 11 already calls privacy
  "the first cross-vertical reuse of the deep-domain pattern," so the pattern had
  visibly jumped off domains two overlays ago.
- **Observation:** The six instances share one skeleton — jurisdiction-neutral
  core, a single forcing artifact, a default-deny bias guardrail, decomposition
  into single-concern sub-modules, one of three composition shapes, and a
  predict-clean module-gated validator. Domains and overlays differ in exactly
  one documented place: overlays carry a **dual-spine** standards anchor (an
  interoperability/technical spine *and* a governance-values spine), where domains
  carry one. The skeleton is therefore best named for the superclass — a **deep
  governance vertical** — not for domains alone. Crucially, the pattern has a
  sharp **inclusion test**: neutral-core + forcing-artifact + standards-anchor.
  The work-package lane (`management/work-package`) is the negative case — it has
  none of those and reuses only the predict-clean-validator ingredient, so it is a
  thin management overlay, not a deep vertical.
- **Implication:** A codified pattern needs its boundary as much as its body. The
  §12 doctrine this OPP promotes must state the inclusion test so the skeleton is
  not over-applied to every new module; the negative case (work-package) is the
  cheapest way to teach the boundary. This also reframes the harvest target: the
  playbook is "how to author a deep governance vertical (domain or overlay)," and
  the one branch in it is single- vs dual-spine. Naming the superclass now avoids
  a future overlay author failing to find a domains-only playbook.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-06-20

### The harness built one of six trigger-classes; every dormant review wants one of the other five

- **Context:** PRD-0013 (origin OPP-0032) shipped `session-shape.md`, whose FR-004
  audit catalogs every *declared review process* in the codebase and classifies
  each as fired (some automation triggers it) or unfired (declared in prose,
  nothing fires it). The audit was exhaustive — grep across module READMEs,
  workflow docs, skills, and operating-principles.
- **Observation:** The fired and unfired sets split cleanly by **trigger-class**.
  All five currently-fired declared reviews (cycle-end distillation + four
  audit-trail/ADR rules) are **PR-boundary** — they hang off a companion rule
  checked by `validate-companions` on a PR diff. PR-boundary is the *only* one of
  the six trigger-classes the harness has actually built. Every declared-but-
  unfired review — the operating-principles promotion scan, the second-pass
  brownfield onboarding, the knowledge-tree back-pressure audit, the periodic §10
  doctrine audit — wants one of the **other five** classes (session-, time-,
  count-, audit-, or external-event-boundary), which exist only on paper. A review
  is not dormant because the harness "lacks primitives" in the abstract; it is
  dormant because the *specific* trigger-class it needs was never implemented.
- **Implication:** The follow-up work the taxonomy points at is not "write more
  companion rules" — companion rules are the one solved class. It is to build the
  missing trigger-class primitives (a session-end hook, a scheduled-CI cadence, a
  count-threshold check) and hang the dormant reviews off them. The cheapest wins
  are the reviews that can borrow the session-boundary or audit-boundary class via
  an agent-skill prompt (no new infra), which is why the advisory sequencing in
  `session-shape.md` front-loads the onboarding-prompt and promotion-scan reviews.
  This also explains *why* the `distilled-learnings` surface died (ADR-0014): it
  depended on a time-boundary cadence that was never built, and the harness had no
  time-boundary class to hang it on.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-06-19

### A diff-checking validator stays fixture-testable by splitting the diff-source from the diff-checker

- **Context:** `validate-lane-integrity.sh` (PRD-0025, `management/work-package`)
  enforces that a dispatched agent's changed files stay within its declared
  lane (`allowedFiles` / `readOnlyFiles`). The natural implementation reads the
  branch diff via `git diff --name-only <base>...HEAD` — which sounds like it
  requires standing up a live branch with real commits to test, making fixtures
  expensive and the out-of-lane path under-covered.
- **Observation:** The validator avoids that by separating the **diff-source**
  from the **diff-checker**. The checker is a pure function over `(lane spec,
  explicit changed-path list)`; main mode's only extra job is to *produce* that
  list from git. The `--scan-file <spec> [changed-path...]` seam feeds the list
  directly, so cheap fixtures exercise the identical lane-vs-diff logic CI runs
  — in-lane → pass, out-of-lane → fail, readOnly-touched → fail — with no git
  repository at all. This generalizes the established validator test-seam
  pattern (a `--scan-file` mode that bypasses manifest enumeration) to a
  *stateful* validator whose state is a git diff: make the stateful input an
  explicit argument, and the same code path serves both the real run and the
  fixture.
- **Implication:** Any future validator that checks a project against a
  computed-from-environment input (a diff, a dependency tree, a build manifest)
  should take that input as an explicit argument in a test mode, not read it
  only from the live environment. The environment read becomes a thin adapter
  over a pure, fixture-testable core. The lane validator is also the first
  *Enforced* (not WARN) module-gated validator whose enforcement is a function
  of the diff rather than the presence/shape of a single artifact.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-06-19

### Brownfield onboarding is the harness's highest-leverage catalog-gap discovery mechanism

- **Context:** The first non-trivial *external* brownfield consumer to be
  put through the `harness-onboarding` skill (YouBase — a 2016-era Node +
  CoffeeScript cryptographic identity store, abandoned by its original
  company, ~600 LoC across 13 `.coffee` files, fork held by the
  auto-harness maintainer) produced a clean 5-section assessment but
  immediately surfaced *three* structural catalog gaps in a single pass:
  no stack module fit (the catalog has `node-typescript` and `python`
  only — neither matches plain Node-JavaScript or CoffeeScript); no
  data module fit (the catalog has relational/document/object-store —
  none matches LevelDB-class embedded key-value); no domain module fit
  (the catalog's `domains/web3` is Ethereum-specific — does not cover
  Bitcoin-style HD-wallet identity, DID/SSI primitives, or personal
  data stores). All three holes were caught by the skill's "Evidence
  only" + Conservative-module-selection rules behaving correctly —
  refusing to claim coverage that doesn't exist — which is exactly
  the right behavior, but it told the consumer "we don't have a
  category for you" three times in one assessment.
- **Observation:** Brownfield consumers exercise dimensions of the
  catalog that the self-dogfood cannot. Auto-harness's self-dogfood is
  a Ruby + Bash + Markdown project that never activates any stack,
  data, or domain module — so the self-dogfood validates the kernel +
  management + agents catalog but says *nothing* about whether the
  stacks/data/domains catalog covers reality. The first real external
  consumer immediately produced three concrete catalog additions
  (filed as OPP-0008, OPP-0009, OPP-0010) that no amount of
  self-dogfood could have surfaced.
- **Implication:** Brownfield-onboarding-as-discovery is structurally
  load-bearing for catalog completeness. Three near-term consequences:
  (1) the harness should treat every brownfield onboarding pass as a
  potential catalog-gap discovery event, not only as a consumer-
  service event; (2) the `harness-onboarding` skill's output (the
  Section 5 Risks and Open Questions block) already names catalog
  gaps explicitly — that surface should be promoted into a recurring
  *intake* for new OPPs rather than living only in the consumer's
  assessment document; (3) the dimensions the self-dogfood does not
  exercise (stacks, data, domains, architectures) deserve targeted
  *synthetic-brownfield* test passes — run the skill against several
  hypothetical-but-realistic consumer shapes (a Rust HTTP service, a
  Go monorepo, a Python ML pipeline, a Swift mobile app, an Electron
  app) and harvest the catalog gaps before real consumers hit them.
- **Confidence:** medium-high — the pattern is supported by one strong
  instance (YouBase produced three independent catalog hits in one
  pass) and one supporting analog (`municipal-brain` produced
  the canonical-position OPP and five sibling observations from its
  reconciliation handoff — also a not-self-dogfood discovery event).
  Generalization to "every brownfield pass yields ≥1 catalog gap"
  is untested but the underlying mechanism (consumer exercises catalog
  dimensions the maintainer doesn't) is structurally sound.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-24

### Knowledge-capture module itself is an observation-worthy design

- **Context:** Designing the `management/knowledge-capture` module
  dogfooded in auto-harness itself. The choice of write policy,
  observation structure, and cadences was deliberately made adjustable
  at the project level (rather than hardcoded by the harness).
- **Observation:** Moving configuration out of the manifest schema and
  into the project's own `docs/knowledge/README.md` produced a cleaner
  design than extending the manifest. The policy lives where the data
  lives; git history is the durable configuration trail; no schema
  extension was needed.
- **Implication:** Future harness features that need per-project
  configuration should consider this pattern (config-in-artifact)
  before extending `harness.manifest.yaml`. Not every tunable belongs
  in the manifest.
- **Confidence:** medium — the pattern works for knowledge-capture but
  generalization to other cases is untested
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-04-16

### Two harness genres exist in the AI-coding ecosystem; auto-harness is unambiguously the governance-harness genre

- **Context:** Reviewing adenhq/hive (YC-backed multi-agent runtime harness) to determine whether auto-harness should integrate with, absorb, or remain separate from it. Hive is a runtime-harness (DAG execution, state recovery, MCP tools, dashboard for agents doing business work). auto-harness is a governance-harness (trust tiers, lifecycle gates, PRD/ADR templates governing AI-assisted human coding work).
- **Observation:** The word "harness" is doing double duty in this space: runtime-harness (Hive, LangGraph, CrewAI) is not the same as governance-harness (auto-harness). Both genres exist; both call themselves "harness." Hive's "evolve graph on failure" loop is exactly the kind of self-modifying agent behavior that benefits from human-approval gates and audit trails — the governance primitives auto-harness already encodes (trust tiers, lifecycle stages, companion rules, validators).
- **Implication:** auto-harness should not absorb Hive (different layer, scope bloat, license/cadence coupling) and should not integrate tightly (couples to one runtime's product direction). The latent product opportunity is to define an exportable governance contract — a consumable schema, skill, or protocol that any runtime harness (Hive, LangGraph, CrewAI, custom) can adopt to gate state transitions and self-modifications on human approval, with audit trails compatible with auto-harness's lifecycle artifacts. This keeps auto-harness composable with the runtime ecosystem rather than betting on one runtime. Filed as OPP-0001.
- **Confidence:** medium — the genre distinction is high-confidence; the "exportable contract" opportunity is medium-confidence and warrants validation by reading Hive's actual state-machine and self-modification entry points before committing.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-12

### Companion-rule precision is best enforced by file boundaries, not regex sophistication

- **Context:** Issue #28 surfaced a class of companion-rule false-positive: the
  `management/opportunity-capture` README rule fired on any
  `docs/opportunities/README.md` edit, even pure organizational
  (cluster-heading / `OPP-NNNN` line-item) changes. Three upstream
  resolutions were considered: (a) section-aware triggers (heading-scoped
  regex inside the file), (b) `acceptedAlternative` field for project-local
  ratifying ADRs, (c) file split — move the candidate index to a sibling
  `docs/opportunities/candidates.md` and scope the rule to README only.
- **Observation:** Option (c) won by aligning the file boundary with the
  change-class boundary the rule wanted. The other options either added
  regex complexity that generalizes nowhere (a) or codified perpetual
  exemption as a first-class governance primitive (b). After the split, no
  validator-engine change was needed — the regex layer continued to work
  as designed because the artifact it gated now only contains the change
  class it cares about.
- **Implication:** When a companion rule needs more precision, prefer
  reshaping artifacts so file boundaries match change-class boundaries
  over teaching the validator about substructure. The companion-rule
  machinery's value is the simplicity of regex-over-paths; preserving that
  simplicity scales better than per-rule renderer-aware diff parsing. If a
  regex can't separate two change classes within one file, that's a signal
  the artifact is doing too much, not that the validator needs more brains.
- **Confidence:** medium — one decision, but the rejected alternatives
  were both seriously considered and the file-split rationale generalizes
  to similar precision problems
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-20

### Consumer-driven feedback has displaced the scheduled-review cadence as the active quality mechanism

- **Context:** Two consumer-filed issues in three days followed an identical
  shape: #24 (stale validator CLI signatures in `harness-governance` skill,
  surfaced in `municipal-brain` after PRs #15/#22 changed validator
  surface) and #28 (companion-rule false-positive on README index edits,
  also surfaced in `municipal-brain`). Both issues were filed with
  precise reproduction steps, a local workaround already in place, and 2–3
  proposed upstream resolutions with explicit tradeoffs. Both were
  merged within hours. Meanwhile, the scheduled-review cadence declared
  in `docs/knowledge/distilled-learnings.md` (set 2026-04-16, target
  2026-04-30) never fired — five weeks past, no team review held; the
  honest staleness sits in the file as governance debt.
- **Observation:** The dogfooding loop — consumer hits friction → files
  issue with proposed fix → upstream tightens module + docs within hours —
  is producing higher-signal learning than the scheduled-review pattern
  the knowledge-capture module assumes. Consumer-discovered issues are
  about *live friction* with real user models; scheduled-review distillation
  is about *latent drift*. For a solo-maintained framework with active
  consumers, the consumer loop appears to be the dominant quality engine.
- **Implication:** Two possible directions worth weighing: (a) retire the
  scheduled-review cadence in favor of an event-driven distillation
  pattern (e.g., distill after every consumer-issue closure once a
  threshold of N is reached); (b) keep the cadence but hold the review
  even when the docket feels thin — the discipline of distilling is more
  valuable than the size of any particular batch. Either is a deliberate
  choice; the current state (declared cadence quietly going untriggered)
  is the worst option because it makes the docs lie about how this
  project actually learns.
- **Confidence:** medium — two consumer-issue data points fit the
  pattern, but generalization to N>1 consumers is untested. The cadence-
  vs-event-driven choice is genuinely open.
- **Severity:** process
- **Contributed by:** @unclenate via Claude Code, 2026-05-20

### Companion-rule machinery was already most of the gap-closer for distillation

- **Context:** Designing PRD-0004's v1 mechanism for cycle-end
  distillation triggers. OPP-0004 enumerated three candidate shapes
  (passive validator, active agent-tool hook, hybrid). When sketching
  the passive piece, mapped its pseudocode against the existing
  `validate-companions.sh` machinery to see what new validator code
  would be needed.
- **Observation:** No new validator code was needed. The companion-rule
  machinery — framed in module docs as enforcing "audit trail on
  destination edits" — cleanly handles "distillation trail on source
  triggers" by reversing trigger/satisfier semantics inside the existing
  regex-over-paths model. The harness's existing primitives were more
  powerful than the docs claimed they were. Three of OPP-0004's three
  design shapes turned out to be expressible in current primitives;
  what was missing was a *missing artifact* (a rule entry, a workflow
  doc, a hook config), not *missing machinery*.
- **Implication:** When designing a new harness capability, audit the
  existing primitives first by writing the new contract in pseudocode
  and trying to map it to existing fields. The harness's primitives
  (modules, validators, companion rules, hooks, skills, workflows) are
  highly composable but their reach is undersold in current docs.
  Building new machinery should be the last resort, not the first move.
  This argues for periodic "what can the existing primitives already do
  that we haven't tried?" passes alongside the gap-discovery work.
- **Confidence:** high — verified during the PRD-0004 draft by writing
  the rule in pseudocode and seeing it map directly to existing
  `companionRules` fields with no engine change
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22

### Maintainer "I thought that was already happening" is the highest-signal gap-discovery pattern

- **Context:** Conversation immediately post-PR-#30 merge (the docs pass
  capturing two observations + operating-principles § 7). The maintainer
  flagged distillation triggers as a gap with: *"I was assuming that my
  harness projects were doing this already and it's a core function."*
  That single statement promoted what would have been a low-priority
  backlog item to OPP-filed-and-PRD-drafted-the-same-day priority.
- **Observation:** *Assumed-features-as-gaps* are qualitatively
  different from the other gap classes this project has produced (audit-
  discovered drift, missing-tests, refactoring opportunities,
  consumer-issue-filed friction). They represent the gap between (a)
  the project's mental model of itself and (b) what the project actually
  does. They are nearly invisible until pointed at because both reader
  and writer assume the feature exists. When discovered, they are
  usually load-bearing precisely because the assumption that they exist
  has been actively relied on — by the maintainer in design decisions,
  and downstream by any consumer reading the same docs.
- **Implication:** Treat *"I thought X was already working"* as P0
  signal in this project. The assumption itself is the evidence: if a
  load-bearing function is assumed-to-exist by its own maintainer,
  downstream consumers will silently rely on it too. Gap-mining
  technique: periodically scan recent conversation logs and module
  README prose for phrasings like *"the harness ensures..."*, *"agents
  read X on each heartbeat..."*, *"distillation happens at..."*, and
  audit whether the named mechanism actually exists as machinery vs.
  documentation-as-aspiration. (The "heartbeat with Knowledge
  Contribution step" prose was a textbook case before PRD-0004
  formalized it.)
- **Confidence:** medium — one strong data point in this session;
  pattern needs more instances to confirm generalization, but the
  signal-quality argument is structural and the cost of treating
  false-positives as P0 is small relative to the cost of missing real
  load-bearing assumptions.
- **Severity:** process
- **Contributed by:** @unclenate via Claude Code, 2026-05-22

### Distillation triggers can land without bootstrap exception when the introducing PR carries genuine learning

- **Context:** PRD-0004 § Risks anticipated that the implementation PR
  landing the new cycle-end distillation companion rule on
  `management/knowledge-capture` would need the
  `overrides.disabledValidations` escape hatch for one merge — since the
  new rule's trigger set includes `^platform/profiles/.+/module\.yaml$`,
  and the PR landing the rule itself modifies a module.yaml. The plan
  was: disable for one merge, enforce thereafter.
- **Observation:** The escape hatch was not needed. The PR landing the
  rule naturally included multiple genuine distillations — the
  pre-merge manual-distillation pass on PR #32 carried two architectural
  /process observations, the workflow doc itself surfaced
  heartbeat-prose-formalization as a captured decision, and the
  implementation produced this entry as its own meta-observation about
  self-stabilization. The PR satisfied its own new rule by construction
  rather than by exception. The pattern: when a new companion rule is
  itself substantial enough to warrant distillation, the
  trigger-rule-firing-on-itself problem resolves without exception
  machinery.
- **Implication:** Bootstrap-exception machinery (`overrides.
  disabledValidations`) is a safety net for *routine* rule introductions
  (e.g., adding a triggerPath to an existing rule, tightening a regex)
  — not the default mode. Valuable governance machinery is structurally
  harder to bootstrap *because* it's valuable: the rule's own
  introduction is itself the kind of work the rule wants distilled, so
  the satisfier is naturally available. Treat the override as the rare
  case; expect new rules with genuine architectural weight to satisfy
  themselves.
- **Confidence:** medium — one instance; pattern needs more
  rule-introduction cycles to confirm. But the logic chain (valuable
  rule → real architectural learning → naturally available distillation
  in the same diff) is structurally sound and worth treating as a
  default assumption.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (implementation pass)

### Paired-mechanism implementation is a free correctness check on the governance side of the pair

- **Context:** Implementing PRD-0004 FR-006/FR-007 — the Claude
  Code Stop-hook adapter (`distillation-prompt.sh`) intended to remind
  agents in-session of cycle-end distillation. The hook's trigger-detection
  logic was written to mirror the companion rule's `triggerPaths` regex,
  so the in-session reminder and the PR-boundary floor would fire on the
  same change classes. To do this faithfully, the hook script ran the
  rule's exact pattern against `git diff --name-only main...HEAD` and
  inspected the matched paths.
- **Observation:** Writing the second mirror of the pattern immediately
  surfaced a scope bug in the first. The companion rule shipped in PR
  #33 with `^platform/profiles/.+/module\.yaml$` — which covered only
  modules under `platform/profiles/` and silently missed the 8
  agent-pack modules under `platform/agents/*` and the kernel module at
  `platform/core/kernel/base/module.yaml`. The bug was invisible while
  the rule existed alone; it became obvious the moment a *second* piece
  of machinery was written to exercise the same pattern and the author
  had to enumerate which modules the hook should fire on. Fix was a
  one-character broadening to `^platform/.+/module\.yaml$`, applied in
  four places (rule, hook regex + comment, workflow doc table, skill
  table).
- **Implication:** Paired mechanisms (validator + hook, lint + fixer,
  schema + migration) are not just convenience or DRY artifacts — the
  act of writing the second mirror is a structural correctness check on
  the first. When designing governance machinery, consider building the
  in-session adapter early *even if* the validator could ship alone,
  precisely because the adapter forces a different code path through
  the same predicate. The bug class this catches — silently-narrow
  triggers — is exactly the failure mode regex-over-paths is most prone
  to (passes its own tests because they were written against the same
  narrow assumption). A sibling pattern to property-based testing,
  applied to governance regex.
- **Confidence:** medium — one strong data point in this session, but
  the discovery dynamic (forced enumeration during adapter
  implementation surfaces narrow patterns) is structurally sound and
  generalizes to any pair where the second member must independently
  re-derive what the first matches.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (hook adapter pass)

### Harness primitives that don't compose toward the consumer-side surface are silent governance gaps

- **Context:** Diagnosing the maintainer-flagged template-header
  inheritance problem (filed as OPP-0005). Auto-harness has two
  pre-existing primitives that *together* would close the gap entirely:
  `platform/bootstrap/add-license-headers.sh` (inserts SPDX/copyright
  headers, idempotent) and `platform/validators/validate-placeholders.sh`
  (fails CI on unfilled `[[…]]` patterns). The header script is
  scoped to auto-harness's own tree; the validator already enforces
  token-fill discipline on consumer projects.
- **Observation:** Neither primitive was composed with the templates
  or with the consumer's bootstrap flow, so a real governance gap (61
  template files shipping with wrong attribution; consumers inheriting
  UncleNate's headers into their own ADRs/PRDs) persists despite the
  capability to close it existing in the repo. The harness's existing
  primitives are individually correct but unconnected at the
  consumer-side boundary. This is a different shape from "missing
  machinery" — it's *available machinery that nobody pointed at each
  other*. The OPP-0004 lesson ("audit existing primitives before
  building new") applies in reverse here: existing primitives can also
  fail by not being *composed*, not only by not being *reached for*.
- **Implication:** When scanning for governance gaps in this project,
  ask both questions: "is there machinery for this?" *and* "is the
  machinery composed with the consumer-side surface where the gap shows
  up?" The second question is easier to miss because reading the
  validator code and reading the template code in isolation each look
  fine. The bug lives in the *negative space between them*. Suggests
  a periodic audit pass: enumerate primitives × consumer-touchpoints
  and check each cell for composition. The same pattern almost
  certainly recurs elsewhere — e.g., do the agent-pack adapters compose
  with the kernel's trust-tier prompts on consumer projects, or is each
  side individually correct in isolation? Worth a follow-up audit.
- **Confidence:** medium — one instance in this diagnosis, but the
  *shape* (primitive A + primitive B both exist; consumer-side surface
  C needs A∘B; nothing composes them) is structural and likely to
  recur. The discovery technique (look for capabilities-that-exist-but-
  don't-meet) generalizes beyond headers.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (OPP-0005 filing)

### PRD drafts surface questions the originating OPP successfully elided — the OPP→PRD pipeline is a discipline, not a redundancy

- **Context:** Drafting PRD-0005 (consumer header hygiene) immediately
  after OPP-0005 was filed. OPP-0005 enumerated four design options
  (A/B/C/D), expressed initial bias toward A+B, and listed six open
  questions for the PRD pass — appearing thorough.
- **Observation:** Writing the PRD forced commitments on questions the
  OPP had successfully elided. The OPP asked "should SPDX be tokenized
  too?" without answering. The OPP asked "config file vs. per-prompt?"
  without answering. The OPP framed module placement as a multiple-
  choice question. Each only resolved when the PRD had to specify
  concrete machinery — at which point the answer was forced by the
  shape of what was being specified. Tokenizing SPDX *only became
  obvious* once we wrote out the example header block and saw that
  leaving SPDX literal means consumers default to MIT/Apache when their
  license intent might differ. Config-file-vs-prompt *only became
  obvious* when we wrote the bootstrap flow and saw that per-prompt
  forces re-asking on every template-copy. These weren't decisions the
  OPP could have made cheaply; they required the PRD's design pressure.
- **Implication:** The OPP→PRD pipeline isn't a paperwork chain — each
  document type applies a different kind of design pressure. OPPs ask
  "is this a real gap and what's the design space?" PRDs ask "what
  specific machinery resolves the gap?" Questions that look settled
  at OPP-time turn out to be open at PRD-time, and the gap-resolution
  *requires* both passes. This is consistent with the PRD-0004
  observation that *"writing the second mirror of a regex pattern forces
  re-derivation that catches silent narrowness in the first"* — but
  generalized from validator pairs to document pairs. Sibling pattern:
  paired *documents* are a free correctness check the same way paired
  *mechanisms* are. Suggests resisting the temptation to skip the PRD
  for "obvious" cases — the document's job is precisely to surface
  what's not obvious.
- **Confidence:** medium — one instance in this session (PRD-0005), but
  pattern is consistent with PRD-0004's experience (PRD took positions
  on all six OPP-0004 open questions, several of which only had
  defensible answers once the implementation surface was specified).
  Two consistent data points in two cycles.
- **Severity:** process
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (PRD-0005 draft pass)

### Header-token classes split cleanly along project-wide vs. per-record axis

- **Context:** Shipping PRD-0005 v1 (consumer header hygiene). The
  initial scope assumed all `[[…]]` tokens in templates were
  symmetric — fill once and you're done. The bootstrap helper design
  forced a question: should `set-consumer-headers.sh` fill *every*
  uppercase token it finds, or only a subset?
- **Observation:** Two distinct token classes emerged, splitting along
  a clean axis: *project-wide* tokens (`YEAR`, `OWNER_NAME`,
  `OWNER_EMAIL`, `SPDX_LICENSE`, `PROJECT_NAME` — using the bracketed
  `[[…]]` form in templates) appear in every template's SPDX/copyright
  header block and have the same answer for every artifact in the
  project; *per-record* tokens (`OWNER`, `OPP_TITLE`, `ADR_TITLE`,
  `RISK_DESCRIPTION`, and others) appear in template bodies and have a
  *different* answer for each instance.
  Filling per-record tokens at bootstrap time would be actively wrong
  (every ADR would name the same owner; every risk would have the same
  description). The bootstrap helper's scope must respect the axis: fill
  exactly the project-wide set and leave everything else for the
  per-artifact author. The `validate-placeholders` regex (`[A-Z0-9_]+`)
  treats both classes identically, so the distinction has to be enforced
  by the *substituter*, not the *validator*.
- **Implication:** When introducing a token-based system across multiple
  artifact types, two questions matter from day one: (1) what's the
  axis along which tokens divide? (2) which tool fills which class?
  Both answers need to live in the documentation alongside the token
  list, otherwise consumers will reach for the bootstrap helper and
  expect it to fill everything. Captured in `platform/templates/README.md`
  as the "two classes of token" callout. Generalizes: any future
  tokenized surface (e.g., agent-pack metadata, MCP server-spec
  templates) should declare its token classes up front and name which
  tool owns each class.
- **Confidence:** medium — one design instance (PRD-0005 v1), but the
  pattern (token sets need a class taxonomy or the substituter
  misbehaves) is structurally sound and likely recurs anywhere
  templates carry both universal and per-instance fields.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (PRD-0005 implementation pass)

### Each new artifact asserting a catalog count is a new place that fact can drift

- **Context:** Building the documentation visualization pass — six
  Mermaid diagrams in `docs/architecture/diagrams.md` plus front/back
  SVG covers. The diagrams cite `35 modules · 7 validators · 7 skills ·
  56 templates · 14 workflows`; the back-cover SVG cites the same
  numbers; the diagram's "Modules" node has `35 total in-tree` baked
  into its label; `platform/reference/how-to-read.md` already cited the
  numbers in prose AND in an ASCII-art authority-stack illustration.
- **Observation:** Before this PR, the catalog counts lived in
  *exactly one* mostly-correct place (`how-to-read.md` line 10) plus a
  drifted copy two pages down (the same file's ASCII art said `55
  templates · 13 workflows` while the prose said `55 / not-mentioned`,
  and the actual counts were 56 / 14). After this PR, the counts also
  live in (a) the back cover SVG, (b) the diagram-1 module-count
  annotation, and (c) the diagrams.md "Editing These Diagrams"
  guidance. We *added three new copies* of facts that drift.
  Visualizations are powerful precisely because they re-state the same
  data in a more digestible form — but the re-statement is replication,
  and replication has a maintenance cost. The documented count
  recipe at the top of `how-to-read.md` (HTML comment with `find …
  | wc -l` invocations) saved us once today; nothing similar exists for
  the back-cover counts or the diagram annotations.
- **Implication:** When introducing a new artifact that asserts a fact
  asserted elsewhere, *write down where the canonical copy is and how
  to recompute it*. Better, encode the recipe inline so any future
  reader can verify. Even better, build CI assertion that the counts
  match (e.g., a `validate-catalog-counts.sh` validator that diffs
  documented claims against `find | wc -l`). Until such a validator
  exists, the human discipline is: when bumping a count anywhere,
  grep for the old value across the repo and bump every occurrence in
  the same PR. Treat catalog claims like API contracts — each call
  site is a coupling that must be maintained. Worth elevating to
  operating-principles if the drift recurs in a future audit.
- **Confidence:** medium — the drift dynamic is structurally sound
  (replication → drift) but the specific recommendation (count
  validator) hasn't been built, so its effectiveness is speculative.
  The discipline part (grep on bump) is high-confidence and immediately
  actionable.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (visualization + QA pass)

### Governance machinery that asserts against state-including-itself creates a free first-run self-test

- **Context:** Shipping `validate-catalog-counts.sh`. Adding the
  validator script bumps the `validators` canonical count from 7 to
  8. The validator's first run reads its own filesystem state (which
  now includes itself), computes the new canonical count (8), and
  compares to documented claims (which still say 7 across four call
  sites until this PR updates them). The validator catches the drift
  it just caused. Identical structural dynamic to PRD-0004's Stop-hook
  catching the companion rule's regex-scope bug (PR #34) and to
  PRD-0005's templates dogfooding `validate-placeholders.sh` against
  the harness's own tree (PR #38).
- **Observation:** When a new piece of governance machinery is
  introduced and the machinery happens to assert against state that
  *includes the machinery itself*, the act of introducing it produces
  a free first-run self-test — because the machinery, before any docs
  are updated, is checking documented claims that haven't caught up to
  reality. This is a distinct dynamic from "paired mechanisms catch
  each other's bugs" (PR #34's observation): there, two separate
  artifacts cross-validated each other on introduction. Here, *one*
  artifact validates a system-including-itself. Three instances now
  (hook + rule, validator + templates, validator + own count) suggest
  this is a reliable structural property: machinery whose contract
  references repo-wide facts is self-stabilizing because the
  introducing diff necessarily exercises the new contract.
- **Implication:** When designing governance primitives, prefer the
  shape *"validator/check that asserts against entire-repo state"*
  over *"validator that asserts against a fixed-scoped subset that
  excludes itself."* The former gets a first-run self-test for free;
  the latter needs separate test infrastructure to verify it works.
  Applied dimensions: count assertions across all docs (catalog
  validator), regex coverage over all paths (placeholder validator),
  doc-reference resolution across all markdown (doc-references
  validator). Generalizes to: any check whose scope is *"the whole
  repo"* will, by construction, be exercised by its own introducing PR.
- **Confidence:** medium → high — three independent data points across
  three different mechanism types (hook adapter, template tokenization,
  validator-asserting-its-own-count) in this session alone. Pattern is
  structurally sound and the cost of the design choice is essentially
  zero (just *not* artificially scoping the check away from the new
  artifact's neighborhood).
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-23 (catalog-counts validator)

### Doctrine in prose without enforcement in code is a recurring harness gap pattern

- **Context:** Detailed quality + capability audit (this session,
  2026-05-23). Two parallel exploration agents enumerated documentation
  gaps and missing capabilities. Synthesizing the findings revealed a
  shape that recurs across multiple distinct gaps.
- **Observation:** The harness has shipped strong machinery for some of
  its claims — companion rules turning trigger paths into CI gates,
  catalog-counts validator turning prose claims into asserted facts,
  cycle-end distillation hook turning aspirational "heartbeat" prose
  into actionable triggers — but a parallel set of *equally
  load-bearing claims* remains pure documentation. The audit named at
  least four:
  - **Trust tier model** (kernel/base/trust-model.md) — six tiers of
    agent autonomy with explicit auth-required-or-not rules. PR template
    has manual checkboxes. Zero machine-checked enforcement; no module
    schema field declares tier; no validator catches escalation.
  - **Versioning** — CHANGELOG.md is "Unreleased" forever; no git tags
    exist; maintenance docs reference hypothetical `v0.2.0`. Consumers
    pin to commit hashes, defeating semver entirely.
  - **Knowledge curation** — distillation *triggers* are machinery (PR
    #34), but *promotion to distilled-learnings* and curation-vs-
    accretion of operating-principles remain workflow prose only. No
    sample project demonstrates the end-to-end curation cycle.
  - **Consumer module operations** — adding / removing / changing
    modules in an active manifest is governed by zero machinery; the
    only operational doc is "pulling upstream changes."

  The shape across all four: the harness has *named* the discipline but
  not *built* the contract. Where the harness has built the contract,
  drift is structurally bounded; where it hasn't, drift accumulates as
  honor-code violation.
- **Implication:** When auditing the harness for completeness, the
  highest-yield prompt is *"name a discipline this project claims; is
  there machinery that asserts the claim?"* The audit produced four
  Wave-3 candidates this way (versioning, trust-tier enforcement,
  knowledge curation, module operations) — each one is the same gap
  shape applied to a different surface. Worth elevating the technique to
  operating-principles as a recurring audit discipline if a future audit
  produces additional candidates. For shipping decisions, the pattern
  argues for prioritizing machinery-of-claim over additional prose
  documentation when both are options for closing a gap; prose is
  cheaper to produce but the gap stays open.
- **Confidence:** medium — four data points in one audit, but the
  *shape* (claim made, machinery absent) generalizes cleanly. The
  technique is structurally sound; effectiveness depends on whether the
  enumeration of "claims the harness makes" is comprehensive enough.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-23 (audit synthesis)

### Inference-with-declaration-override is the right shape for opt-in governance enforcement

- **Context:** Drafting PRD-0006 (trust-tier enforcement). OPP-0006
  enumerated five design options (A: optional schema only; B:
  required schema + migration; C: inferred with override; D:
  companion-rule level; E: hybrid of A + sensitivePaths inference).
  The PRD-design pressure forced commitment to one.
- **Observation:** When mechanizing existing-but-unenforced governance
  doctrine, the *opt-in additive schema + inference fallback* pattern
  (Option E) wins consistently over the alternatives. The reasoning
  chain:
  - Required schema breaks every existing module — high-friction
    migration cost for marginal additional safety
  - Optional schema alone leaves legacy modules permanently outside
    enforcement — silent coverage gap that grows over time
  - Inference alone is opaque (users don't know why their module
    flagged as high-tier) — surprising and brittle
  - Inference-with-declaration-override gives all parties the right
    affordance: legacy modules covered by inference; new modules can
    declare; declaration always wins when present (no surprise); the
    inference rules are public contract (no opacity)

  The general shape: *opt-in machinery for the migration path,
  inference for the legacy coverage, declaration-wins for the
  ergonomic surface*. This pattern recurred in PR #41
  (validate-catalog-counts) where the inference was implicit recipes
  and the declaration was the documented numeric claim, and in PR #38
  (consumer header hygiene) where the declaration was the
  `.harness-headers.yaml` config and the inference was *which tokens to
  fill* (header-only, not per-record).
- **Implication:** When mechanizing the remaining doctrine-without-
  enforcement gaps identified by the 2026-05-23 audit (knowledge
  curation workflow, consumer module operations, release versioning),
  apply the same shape: inference-with-declaration-override. For
  knowledge curation specifically: infer promotion candidates from
  observation severity + repeat-count patterns; allow explicit
  curator declarations to override. For consumer module operations:
  infer required follow-up artifacts from module dependencies;
  allow explicit overrides for cases where the inference is wrong.
  The pattern generalizes; the audit's findings can be addressed
  with a coherent design vocabulary rather than ad-hoc solutions per
  gap.
- **Confidence:** medium — three instances now (catalog-counts,
  header hygiene, this PRD's bias toward Option E). The pattern is
  structurally sound but the trust-tier implementation hasn't shipped
  yet — Option E's effectiveness for *this* gap remains
  hypothetical until v0.6.0 lands.
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-23 (OPP-0006 + PRD-0006 drafting)

### Validator opt-out has no staleness pressure

- **Context:** `municipal-brain`'s `harness.manifest.yaml` carried
  `disabledValidations: [required-artifacts]` and `requiredArtifacts: []`
  set 2026-05-13 "for the discovery phase." That opt-out persisted
  silently for 9+ days across multiple workflow cycles (firm-name sweep,
  intake docx pipeline, Phase 0 build-readiness skeletons, OS partnership
  v2.0 rework, intake re-pre-fill passes). The project moved through
  Phase 0 build-readiness without any harness mechanism nudging that
  the opt-out had outlived its rationale. Only an explicit
  human-driven materials-alignment review (MB-REV-002 § 4) caught it.
  See `municipal-brain` at commit `redacted`:
  `docs/reviews/2026-05-22-materials-alignment-review.md`, the
  pre-repair `harness.manifest.yaml`, and the repair commit `redacted`.
- **Observation:** Validator opt-out (`overrides.disabledValidations`,
  empty `requiredArtifacts`) has no built-in staleness pressure. The
  harness honors the override correctly but provides no signal when
  the override has outlived its original rationale. The override is
  bound to *the original reason* (e.g., "discovery phase"), not to the
  project's *current state*. As the project matures, the opt-out
  becomes silent drift; nothing surfaces it. The failure class is
  recoverable but only by an out-of-band human audit — which is exactly
  the kind of work the harness exists to make unnecessary.
- **Implication:** Treat validator opt-outs as time-bound: require a
  short rationale (or a citation to the canonical-position section, per
  OPP-0007) at the time the override is set, and emit a low-priority
  warning on every validator run that names the override age and
  rationale. Stronger version: a companion rule that fires when an
  override has persisted N days beyond the project's last maturity
  flip, asking for an explicit reconfirmation or revocation. Even
  stronger: tie the override's basis to the canonical-position artifact
  so it auto-invalidates when that artifact materially changes. The
  goal is to make "set-and-forget overrides" structurally hard to do.
- **Confidence:** high — the failure played end-to-end in a real
  consumer project; the mechanism gap is structural and unambiguous,
  and the same opt-out shape is available to every harness consumer
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (municipal-brain reconciliation handoff)

### Opportunity-capture has no backlog-reconciliation trigger when the canonical direction changes

- **Context:** `municipal-brain` filed OPP-0001 through OPP-0024
  between 2026-05-13 and 2026-05-18. The canonical direction then
  changed substantially via the CANON-000 ratification on 2026-05-22.
  After ratification, OPP-0020 was manually flagged superseded; OPPs
  0001..0018 (the bulk of the backlog) remained at `proposed` status
  with their original framing intact, but most of them no longer
  reference live concepts — the v4 platform thesis, the cycle-time
  wedge, and the Microsoft-first stack they presumed are all archived.
  The harness fired no rule on this state; the backlog drift sits as
  silent inconsistency. See `municipal-brain` at commit
  `redacted`: `docs/opportunities/OPP-00{01..18}-*.md` (framing predates
  CANON-000) vs. `docs/CANON-000-canonical-position.md` (the new
  canonical reference).
- **Observation:** The opportunity-capture module ships a per-record
  floor rule (audit-trail entry on each OPP edit) and a same-commit
  PRD promotion contract for accepted candidates, but has no mechanism
  that fires when a *global* canonical direction changes. Each OPP is
  treated as independent; the backlog has no concept of "the basis on
  which we filed these candidates has shifted." After a canonical
  reset, the backlog increasingly disagrees with itself, requiring a
  separate manual audit pass to triage which candidates remain viable,
  which are superseded, and which need re-framing.
- **Implication:** Opportunity-capture should carry a
  "canonical-direction-change → backlog re-audit" discipline. Most
  cleanly composes with OPP-0007 (canonical-position artifact): when
  the canonical-position artifact is materially revised, a companion
  rule fires demanding either a re-audit log entry in the change-log
  (lightweight satisfier — *"the backlog was walked; N candidates
  reconfirmed, M superseded, K re-framed"*) or, more strictly, an
  explicit status review on every existing OPP. The re-audit itself
  could be a checklist artifact (similar to the proposed review /
  reconciliation type — Observation C below). Without this, the
  backlog asymptotically becomes a museum of retired thinking.
- **Confidence:** high — 24 OPPs of which roughly 18 are now framing-
  stale; the failure is quantitative and the mechanism gap is structural
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (municipal-brain reconciliation handoff)

### No formal review / reconciliation artifact type — and the ad-hoc one proved high-value

- **Context:** The `municipal-brain` reconciliation produced four
  review artifacts in four days (MB-REV-001 plan-vs-call-record
  reconciliation; MB-REV-002 planning improvement review, four-lens;
  MB-REV-003 project alignment audit, four-lens; MB-REV-004 materials
  alignment review). They landed in an ad-hoc `docs/reviews/` folder
  with no harness template, no naming convention beyond a date-prefix,
  topic slug, and an `MB-REV-NNN` ID, and no companion rules.
  Despite the ad-hoc structure, MB-REV-001/002/003 directly drove the
  CANON-000 canonical position ratification, and MB-REV-004 produced
  the four remediation actions (M-1..M-4) that closed out the materials
  drift. They were the highest-value documents produced in the
  reconciliation window after CANON-000 itself. See `municipal-brain`
  at commit `redacted`:
  `docs/reviews/2026-05-22-project-alignment-audit.md` (one example).
- **Observation:** The harness has ADR / PRD / OPP / change-log /
  knowledge — five durable artifact types — but no formal *review*
  artifact. ADRs document decisions; reviews document the *audit that
  produces* a decision. They are different artifact classes: an ADR
  commits to a course of action; a review surfaces gaps, scores
  artifacts against criteria, and proposes remediations. Without a
  formal review type, projects either (a) skip the audit step and let
  drift accumulate (the failure mode `municipal-brain` hit
  *before* MB-REV-001..004), or (b) invent the artifact ad-hoc (the
  failure mode it hit *after* — the reviews work but their place in
  the lifecycle is unowned).
- **Implication:** Formalize a review artifact type, likely as an
  addition to `management/project-standard` or as a new lightweight
  overlay (`management/review-cadence`?). Template needs: ID convention
  (per-project prefix similar to `MB-REV-NNN`), lens / dimension
  structure (the four-lens shape proved valuable), verdict-per-
  artifact table, remediation actions with `M-NNN` identifiers, and a
  Companion field linking to the canonical-position artifact
  (OPP-0007). Cadence may be event-driven (file when drift suspected)
  and/or scheduled. The natural pair: the canonical-position artifact
  is revised *by* a review proposing the revision; the two artifact
  types compose into a coherent strategic-direction lifecycle.
  `program-template/governance-cadence.md` (if it exists) may be the
  scheduling home for the cadence side.
- **Confidence:** high — four reviews in four days produced load-
  bearing outputs; the gap in the harness's artifact catalog is
  structural and reproducible across long-running projects
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (municipal-brain reconciliation handoff)

### Discovery-intake treats the intake as one-shot; canonical-direction-changed → intake-stale path is missing

- **Context:** `municipal-brain`'s intake questionnaire was
  pre-filled three times in nine days. The 2026-05-13 first pre-fill
  was against the v4 stack + OPP-0001..0018. The 2026-05-21 second
  pre-fill wove in OPP-0019..0024 (filed since the first pre-fill). The
  2026-05-22 third pre-fill was a full re-pre-fill required because the
  second pass still carried v4 framing that the canonical position
  (CANON-000) had retired. Three pre-fill passes; the first two were
  architecturally trapped because when the canonical direction
  changed, the existing pre-fill became stale silently and the only
  way to recover was to re-do the work. See `municipal-brain` at
  commit `redacted`: `docs/discovery/intake-questionnaire.md` (current
  third-pass state) + the three corresponding 2026-05-22 / 2026-05-21
  / 2026-05-13 change-log entries documenting each pass.
- **Observation:** The `discovery-intake` module treats the intake-
  questionnaire as a one-shot artifact: pre-filled, OPEN markers
  resolved, downstream artifacts produced. There is no harness-level
  model of *"the canonical direction changed → this intake's framing
  is now stale."* The intake does not declare *which canonical
  position it was filled against*; there is no companion rule that
  fires when the canonical position changes and the intake hasn't been
  re-pre-filled since. Each pre-fill pass is a one-shot human-triggered
  event with no harness continuity.
- **Implication:** Tie the intake to the canonical-position artifact
  (OPP-0007). Concretely: add a required header field to the intake
  template — *"Filled against: `<canonical-position-artifact-path>`
  @commit `<SHA>`"* — captured at pre-fill time. Add a companion rule:
  when the canonical-position artifact's content (not just metadata)
  changes after the intake's recorded SHA, the intake's Status header
  should flip to `stale-canonical-direction-changed` (or similar),
  surfacing the need to re-pre-fill. This composes with the review
  artifact type (Observation C): a review can propose a canonical-
  position revision, which automatically flags the intake stale,
  which triggers re-pre-fill — all visible to the harness instead of
  requiring out-of-band human triggers.
- **Confidence:** high — three pre-fill passes in nine days is a
  quantitative measure of the gap; the mechanism gap is structural and
  identical for every long-running planning project
- **Severity:** architectural
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (municipal-brain reconciliation handoff)

### Three positive patterns from a heavy-load reconciliation worth promoting to harness conventions

- **Context:** The `municipal-brain` reconciliation ran roughly
  11 commits in 4 days across two repos, multiple Cowork ↔ Claude Code
  handoffs, and a four-lens audit. Three patterns held up under load
  and are worth promoting from project-local habit to harness
  convention, before they fade. See `municipal-brain` at commit
  `redacted`: `docs/project/change-log.md` (entire 2026-05-22 cluster),
  `docs/archive/ARCHIVE-INDEX.md`, and the post-reconciliation manifest
  state.
- **Observation:** Three patterns:
  1. **The change-log as commit-grouping spec.** The Cowork → Claude
     Code session handoff used "one commit per change-log entry" as
     the literal commit-boundary instruction. The change-log isn't
     just a record — it became an active coordination contract
     between authors and committers, with each entry's
     `What changed` directly becoming the commit's body. This worked
     cleanly across 6 dependency-ordered commits.
  2. **Companion-rules discipline held under heavy load and caught
     real misses.** The kernel/base rule fired on a new `scripts/`
     addition demanding a change-log entry; the opportunity-capture
     README rule had previously caught cluster-update edits that
     warranted ratification — both were *real* governance signals,
     not noise. The discipline never had to be bypassed across the
     entire reconciliation.
  3. **Salvage-before-archive + ARCHIVE-INDEX.** Before archiving the
     pre-v4 planning iterations, valuable content was extracted into
     the live corpus (MB-RES-CC-005 absorbed the v2 traceability
     matrix; the OS working-session-invitation template absorbed the
     v3.1 outreach memo). An `ARCHIVE-INDEX.md` records what each
     archived document was and what superseded it. Both decisions —
     salvage-before-archive *and* maintain an index — proved high-
     value during and after the reconciliation: nothing was lost; the
     archive remained navigable.
- **Implication:** Promote the three patterns to harness conventions:
  1. The change-log format already exists in `project-standard`. Add
     an explicit note (in `platform/profiles/management/project-
     standard/README.md` or a new `platform/workflow/change-log-as-
     commit-spec.md`) that entries should be commit-grouping-ready,
     and codify the "one entry = one logical commit" pattern as the
     supported handoff format for multi-session work.
  2. Companion-rules discipline is structurally encoded already; the
     observation is positive — preserve the regex-over-paths
     simplicity (per the file-boundary-as-precision discipline of
     ADR-0012) and resist adding sophistication that would make
     compliance harder. This is a "do not regress" observation, not
     a new feature.
  3. Add an `archive-discipline.md` workflow doc (or extend
     `docs/operating-principles.md`): when retiring artifacts,
     salvage valuable content into the live corpus first; then move;
     then maintain `ARCHIVE-INDEX.md` in any archive directory.
     Optionally promote `docs/archive/ARCHIVE-INDEX.md` to a
     recognized optional artifact for `kernel/base` or
     `project-standard`. The index is the natural place for the
     supersession chain a future reader needs to reconstruct project
     history without spelunking git log.
- **Confidence:** high for patterns 1 and 3 (observed under load with
  load-bearing outcomes); medium for the broader generalization to
  other projects, but the patterns are structurally sound and worth
  the cheap experiment of promoting them
- **Severity:** process
- **Contributed by:** @unclenate via Claude Code, 2026-05-22 (municipal-brain reconciliation handoff)

### Anchor-OPP-and-satellite-observations is a stronger filing shape than disconnected OPPs

- **Context:** Drafting PRD-0007 (canonical-position artifact)
  surfaced that OPP-0007 was originally filed not in isolation but
  as the *anchor* for four sibling observations (A, B, C, D in
  `shared-observations.md` 2026-05-22, plus a process-pattern
  observation E). Each sibling's proposed resolution explicitly
  depends on OPP-0007's canonical-position primitive existing first.
  This structure made PRD-0007's scoping materially easier than
  prior PRDs: the OPP's design space was framed by *which siblings
  to bundle into v1 vs. defer*, not by *what to even propose*.
- **Observation:** Filing observations as a *constellation around an
  anchor OPP* — the anchor proposes the central primitive; each
  satellite observation names a dependent gap that the primitive
  unlocks — produces better PRD scoping than filing each gap as an
  independent OPP. Three structural advantages:
  - **Composition discipline at PRD-time.** The PRD must explicitly
    decide which satellites bundle into v1 vs. defer. Forced
    composition decisions surface the right v1 scope (PRD-0007:
    bundle Observation C's review-artifact because ratification
    depends on it; bundle Observation E's patterns as cheap
    operating-principle additions; defer A, B, D — each has its
    own substantive scope and prerequisite).
  - **Backlog coherence.** Independent OPPs that turn out to be
    related get filed without the relationship being explicit; the
    backlog reads as parallel gaps. Anchor-satellite makes the
    dependency tree legible.
  - **Deferred follow-ups inherit context.** When Observations A,
    B, D become their own OPPs (post-PRD-0007 acceptance), they
    cite OPP-0007 as prerequisite and carry the prior framing.
- **Implication:** When filing observations from a heavy
  reconciliation pass (or any work surfacing multiple related
  gaps), explicitly identify the anchor gap and file it as an OPP
  with satellite observations naming the dependents. Resist filing
  each gap as its own OPP — that loses the structural relationship
  that makes the PRD pass tractable. Worth elevating to
  operating-principles if a second instance confirms the shape
  (PRD-0004's distillation-triggers work had some of this shape —
  heartbeat-formalization + cycle-end + audit-trail rules — but
  wasn't filed as a constellation; could have been).
- **Confidence:** medium — one strong instance (this PRD-0007
  drafting pass) but structural argument is sound. The technique
  requires filing-time discipline (recognize the anchor; name the
  satellites) that may not be available when observations are
  written rapid-fire. PRD-0007's case worked because the
  maintainer authored the OPP + five observations together.
- **Severity:** process
- **Contributed by:** @unclenate via Claude Code, 2026-05-24 (PRD-0007 drafting pass)

### Two consumer projects converged on the stack-catalog breadth gap within 24 hours

- **Context:** OpenEMR brownfield onboarding session 2026-05-24
  produced a gap analysis at the consumer's
  `docs/knowledge/harness-coverage-gap-analysis.md`. § G1 identifies
  no `stacks/php` module as a blocker for substantive canonization
  work. Independently, PR #49 (merged 2026-05-24, from a YouBase
  brownfield onboarding by the maintainer) authored OPP-0008
  identifying no `stacks/node-javascript` module as the same blocker.
- **Observation:** Two independent consumer projects, two different
  languages (PHP and Node-JS-without-TS), hit the *same structural
  pattern* within the same 24-hour window: the harness-onboarding
  skill's "Evidence only" rule correctly refuses to activate
  `stacks/node-typescript` for non-TS Node projects (or `python` for
  non-Python projects), leaving the proposed composition's `stacks/*`
  section empty. The composition still validates, but a significant
  fact about the consumer (it has a primary stack) is unrepresented.
- **Implication:** The harness's stack catalog breadth — not its
  catalog mechanics — is the load-bearing brownfield-onboarding
  issue. Two consumer onboardings hitting the same gap from
  different language angles is strong signal that *every*
  brownfield onboarding outside the two pre-built stacks will hit
  it. OPP-0008 (Node-JS, YouBase) and OPP-0011 (PHP, OpenEMR)
  together justify a coordinated "fix the stack catalog breadth"
  PRD pass rather than two parallel ones. Filing convergent OPPs
  with explicit cross-reference is the constellation-filing
  technique from the municipal-brain handoff (see prior
  observation), applied across consumer projects rather than within
  one.
- **Confidence:** high — two independent instances with identical
  structural shape
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-24 (OpenEMR canonization)

### Module sizing's hidden axis is consumer-audience granularity

- **Context:** OpenEMR canonization 2026-05-24. Initial gap-analysis
  draft proposed a single `domains/healthcare-ehr` module to cover
  OpenEMR's healthcare surface. Deeper subsystem inspection
  re-shaped the proposal into a decomposed 12-sub-module family
  (`domains/healthcare-fhir`, `-hl7v2`, `-smart-on-fhir`, `-ccda`,
  `-eprescribing`, `-cdr`, `-cqm`, `-phi-encryption`, `-audit-log`,
  `-direct-messaging`, `-ehi-export`, `-patient-portal`) plus an
  optional convenience composition for projects that implement the
  full stack.
- **Observation:** The coarseness gap surfaced as soon as the
  hypothetical downstream consumer was named: a project building a
  FHIR-only client does not need ePrescribing artifacts; a project
  building HL7 v2 integration does not need patient portal
  artifacts. A single `healthcare-ehr` module would have forced
  every consumer to inherit *every* other consumer's required-
  artifact debt. The granularity decision is not "how big a unit
  governs cleanly?" — it is "what subset of artifacts does a
  typical consumer actually need activated?" The latter forces
  per-concern decomposition; the former tolerates bundling.
- **Implication:** The harness's module sizing principle should
  explicitly account for consumer-audience granularity as the
  primary axis. Bundling artifacts a typical consumer does not
  need is module-debt that downstream projects pay forever; the
  cost is invisible at module-design time and compounds with each
  consumer onboard. Worth elevating to operating-principles if a
  second instance confirms (the OPP-0013 healthcare-family
  decomposition is one instance; a similar decomposition pressure
  may surface on the in-flight OPP-0010 cryptographic-identity
  domain from YouBase, which faces analogous "is this one module
  or a family?" tension).
- **Confidence:** medium-high — strong single instance with a
  clear structural argument; a second instance would lift to high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-24 (OpenEMR canonization)

### Second instance confirms: brownfield-as-catalog-gap-discovery; standardizing the gap-analysis output is the next move

- **Context:** Observation at top of this file (*"Brownfield
  onboarding is the harness's highest-leverage catalog-gap discovery
  mechanism"*, YouBase, 2026-05-24) named the pattern from one strong
  instance with confidence medium-high. The OpenEMR canonization
  pass earlier the same day is the second instance: a clean
  brownfield onboarding that surfaced 20 catalog gaps in a single
  pass (gap analysis at the consumer's
  `docs/knowledge/harness-coverage-gap-analysis.md`; OPPs 0011–0017
  filed against it the same day).
- **Observation:** Both consumer onboardings — YouBase and OpenEMR,
  filed within the same UTC day — produced gap analyses *as
  byproducts of the onboarding work*. The agent could not complete
  the assessment task without surfacing the gaps, because the
  catalog's "Evidence only" + Conservative-module-selection rules
  forced explicit "no module fits" declarations every time the
  consumer's reality exceeded catalog coverage. The shape of the
  output (Section 5 Risks and Open Questions; numbered gap items;
  direct mapping from gap → potential OPP) is repeatable across
  both sessions. The cost to the harness is near-zero — the
  onboarding session was going to run anyway; the gap analysis
  came along for free.
- **Implication:** Confirms the YouBase observation's confidence
  toward "high" — two independent instances with identical
  productive yield is the bar that distinguishes pattern from
  anecdote. The YouBase observation's named near-term consequence
  #2 (promote the Section 5 surface into a recurring OPP intake)
  becomes the actionable next step. The OpenEMR session's gap
  analysis was sized for direct upstream extraction precisely
  because the agent treated it as that recurring intake even
  before the skill formalizes it. The `harness-onboarding` skill
  should ship that surface as a *standard* output artifact
  alongside the lite manifest and the assessment — the OpenEMR
  session is structural evidence for what that artifact looks
  like (`harness-coverage-gap-analysis.md` is the proof-of-concept).
- **Confidence:** high (lifted from YouBase's medium-high after this
  second instance)
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-24 (OpenEMR canonization)

### Third brownfield instance surfaces a *second* gap class: delivery-topology breadth for agent-native products

- **Context:** YouBase and OpenEMR (both 2026-05-24) converged on
  **stack/data catalog breadth** — a Node-not-TypeScript stack, a PHP
  stack, embedded key-value, relational-SQL generalization. The third
  external brownfield pass the same day — Tula (`github.com/unclenate/tula`
  fork), an OpenClaw personal-health-agent skill pack — is plain
  Node/TypeScript, which the catalog already handles. Yet it produced five
  new OPPs (0018..0022) plus an augmentation of the OpenEMR healthcare
  family. The gaps were not about *language* or *storage*; they were about
  how the product is **built, gated, and shipped**: the unit of product is
  an authored, eval-gated skill pack deployed to an agent runtime
  (OPP-0018), gated by binary LLM evals rather than percentage coverage
  (OPP-0019), shipped as single-user self-hosted OSS (OPP-0021). The
  catalog's conventional layers (node-typescript, web-app, product-lite,
  the dev-agent packs) described Tula's *surface* perfectly; the miss was
  concentrated entirely in its *delivery topology*.
- **Observation:** Catalog-gap discovery has (at least) two distinct axes,
  and they are surfaced by different consumer kinds. *Legacy / polyglot*
  brownfields (YouBase, OpenEMR) exercise **stack/data breadth**.
  *Agent-native* products (Tula) exercise **delivery-topology breadth** —
  the catalog has rich coverage of apps and services but thin coverage of
  the agent-native production model (authored skill pack, eval gate,
  self-hosted runtime). A corollary surfaced in the same session: the
  harness's enforcement surface is entirely *structural* (markdown/YAML/Bash
  validators) and has no *behavioral* gate — it cannot check whether an
  agent skill does what it claims or does so safely. The maintainer named
  the inbound move directly: make evaluation/safety tooling (Waza, the GAIA
  benchmark, the UK AI Safety Institute's Inspect) *components* of the
  harness toolchain, not merely things it is aware of (OPP-0020), as the
  inbound complement to OPP-0001's outbound governance export.
- **Implication:** (1) The next catalog-breadth investment after the
  YouBase/OpenEMR stack work is **agent-native delivery**, not more language
  stacks — and the harness's own `recommendedSkills` blocks already assume a
  skill-pack ecosystem the catalog does not yet govern producing. (2) The
  `harness-onboarding` skill's module catalog should grow an
  `architectures/agent-skill-pack` family once OPP-0018 is shaped, since
  agent-native consumers will recur. (3) Behavioral gating (OPP-0020) is the
  harness's most-cited absent capability and is now evidence-backed by a
  working consumer CI (`.waza.yaml` + eval-status workflow) — it is a
  generalize-the-wiring problem, not a greenfield one. (4) Synthetic-
  brownfield test passes (proposed in the YouBase observation) should add an
  *agent-native* shape (a skill pack, an MCP server, a self-hosted agent
  runtime) to the language/framework shapes already suggested, so this axis
  is exercised before the next real consumer hits it.
- **Confidence:** medium-high — one strong instance for the *agent-native*
  axis (Tula), but the axis is reinforced by the harness's own dependence on
  a skill ecosystem it does not govern, and by an explicit maintainer
  priority signal on the behavioral-gating corollary.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-24 (Tula onboarding)

### Healthcare catalog evidence is US-centric — guard against baking US health-system assumptions into module shapes

- **Context:** The harness's healthcare coverage (OPP-0013 family, OPP-0015
  regulated-compliance, OPP-0016 specialist skills, and now OPP-0022
  patient-agent safety) is grounded in exactly two consumers, both American:
  OpenEMR (ONC certification, HITECH, HIPAA, US Core, Inferno G10) and Tula
  (Epic MyChart, HIPAA §164.526 amendment law, US Core, US patient-access /
  Cures Act framing). The maintainer flagged this directly during the Tula
  pass: there is a real risk of baking the cultural and economic assumptions
  of the **US** health system — its payer model, its certification regime,
  its consent and amendment law, MyChart as the canonical patient portal,
  US Core as the canonical profile — into module shapes as if they were
  universal, and an intent to seek healthcare consumers from Europe, the
  Near East, and the Far East to correct it.
- **Observation:** The bias is structural, not incidental. FHIR *core* is an
  international HL7 standard, but the artifacts a US-grounded onboarding
  naturally reaches for (US Core profiles, ONC G10 conformance, HIPAA
  citations, MyChart UX assumptions) are US-realm-specific. A healthcare
  module family frozen on US-only evidence would encode US regulatory and
  economic structure into its required artifacts, forcing every
  international consumer to either misrepresent their context or carry
  irrelevant US artifact debt — the same "forced bundling" failure mode
  OPP-0013's module-sizing observation already names, but along a
  *jurisdictional* axis rather than a capability axis.
- **Implication:** (1) Healthcare module artifacts must be designed around
  *concepts* that hold cross-jurisdiction (red-flag triage, draft-not-send,
  patient-as-resource-owner, audit/breakglass, encryption-at-rest), with
  realm-specific law carried as *fill-in references* (HIPAA, GDPR/EHDS
  rectification rights, etc.), never hard-coded. (2) The non-diagnostic
  stance must not encode a single jurisdiction's medical-device or liability
  framing. (3) `harness-onc-certification`-style skills are inherently
  US-specific and should be named as such, with international analogues
  (EU EHDS conformance, national certification regimes) as distinct skills,
  not the same one renamed. (4) **Required before freezing any healthcare
  artifact:** at least one non-US healthcare second-evidence consumer
  (OpenMRS is a strong LMIC-deployed candidate; EHDS-aligned EU software is
  another). This gate is recorded as a Risk in OPP-0013, OPP-0016, and
  OPP-0022.
- **Confidence:** high — the bias is directly observable in the evidence set
  (two US consumers, zero non-US) and was independently flagged by the
  maintainer.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-24 (Tula onboarding)

### Bundling truth-fixes with catalog growth produces a higher-confidence shipping unit

- **Context:** The 2026-05-25 "this-week bundle" PR (Phase 0 factual
  fixes from the documentation audit + YouBase v0.5.1 catalog patch +
  ADR-0013 governance umbrella + docs/README.md ADR/PRD/OPP index)
  bundled four independently-shippable pieces of work into one PR.
  The bundling came out of a prioritization examination that
  recommended each piece separately; combining them was pragmatic
  ("they're all cheap and orthogonal").
- **Observation:** Bundling truth-repair (validator count drift,
  diagram count drift, ADR-0004 stale status, dangling
  `docs/architecture/overview.md`, `$PLATFORM` standardization) with
  catalog growth (5 new modules from OPP-0008/0009/0010) produces a
  higher-confidence shipping unit than either piece in isolation. The
  truth-repair changes harden documentation trust *for the same
  reviewers who will then assess the new modules*; the catalog growth
  gives the truth-repair PR substantive content that justifies the
  review effort. Either piece alone is a "small patch" (truth-repair
  is mechanical; catalog growth is module-copy). Together they're a
  coherent v0.5.1 unit with internal logic — *the newcomer experience
  (Phase 0 fixes) and the active-consumer experience (new modules) are
  both served by the same PR*. This is distinct from cargo-cult
  bundling (combining unrelated work for review economy); here the
  bundling rationale is structural — Phase 0's count fixes touch the
  documentation that the new modules' READMEs cross-reference, and
  ADR-0013 is the governance umbrella under which both halves sit.
- **Implication:** When prioritization analyses surface independent
  pieces of work that share a *governance umbrella* (here: ADR-0013's
  Phase 0 + the catalog-growth opportunity acceptance), look for
  bundling that preserves substantive coherence rather than just
  review economy. The signal that bundling is right: each piece's
  change-log entry would naturally cite the other pieces. The signal
  that bundling is wrong: the pieces' rationale paragraphs read as
  independent — that's two PRs masquerading as one. Worth testing
  against the next multi-piece prioritization decision to see if the
  shape recurs.
- **Confidence:** medium — one instance where the bundling felt
  coherent. Structurally sound but bundling decisions are easy to
  rationalize after the fact. Watch for whether the next examination
  surfaces similar bundling opportunities or whether this was a
  one-off.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (this-week bundle PR)

### A guardrail filed in one pass correctly partitioned the very next pass's build scope

- **Context:** The Tula onboarding filed five OPPs and a US-healthcare-bias
  guardrail (#53, 2026-05-24). The immediately-following pass (2026-05-25)
  fleshed three of those OPPs into shipped v1 modules (the v0.5.2 agent-native
  delivery batch: `architectures/agent-skill-pack`,
  `management/eval-gated-testing`, `delivery/self-hosted-oss` via
  PRD-0008/0009/0010). The decision of *which* OPPs to build was made by the
  guardrail the previous pass had just filed: the bias guardrail says
  "international second-evidence required before freezing any healthcare
  artifact," so the three healthcare/safety-adjacent items (OPP-0022
  patient-agent safety, OPP-0020 eval/safety tooling, and the OPP-0013
  healthcare-fhir/smart sub-modules) were held, and only the three
  bias-unblocked agent-native items shipped.
- **Observation:** The guardrail was not a passive note — it actively
  constrained the next build step, and building the deferred items would have
  *violated the guardrail on the first move after filing it*. The
  agent-native delivery OPPs carried no equivalent constraint, so they were
  the correct things to build first. The brownfield-discovery → OPP → PRD →
  shipped-module loop closed in under 48 hours for the unblocked subset, while
  the bias-gated subset waits on evidence the harness does not yet have.
- **Implication:** (1) Guardrail-style risks recorded in OPPs are
  load-bearing for sequencing, not just for the eventual PRD — a "freeze-later"
  marker should be read as "do-not-build-yet" by the next pass. (2) A single
  brownfield consumer can both *expand* the catalog (three new modules) and
  *block* part of it (three deferred), and that asymmetry is healthy: it
  prevents the catalog from ossifying around one jurisdiction's evidence while
  still capturing the vendor-neutral gaps immediately. (3) The agent-native
  delivery family (skill-pack topology + eval-gate posture + self-hosted-oss)
  is now activatable, so the next agent-native brownfield consumer — and
  Tula's own second-pass intake — profiles against real modules rather than
  "no module fits."
- **Confidence:** high — directly observed across the #53 → v0.5.2 sequence in
  this session.
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (Tula OPP fleshing / v0.5.2 batch)

### Documentation reorder costs almost nothing and unblocks the audience the docs were already serving

- **Context:** Phase 1 of ADR-0013's documentation IA work — the
  README rebuild. The 2026-05-24 audit's headline finding was
  "The hook exists. It is just buried under the navigation." Phase 1
  exercises that diagnosis literally: rewrite zero prose, surface the
  existing hook, embed the existing diagram, and demote the existing
  5-way fork.
- **Observation:** The README rebuild was almost entirely *reorder*,
  not *rewrite*. Every piece of substance — the value framing, the
  "Who This Is For," the "What It Does," the adoption paths — already
  existed and was already good. The only new content was the H1
  wordmark fix (`Development Harness` → `auto-harness`), the hero SVG
  reference (the file already existed in `_assets/proposed-visuals/`
  from PR #56), and the Mermaid Diagram 1 embed in "How It Works"
  (the diagram already existed at `diagrams.md` § 1). Net new prose:
  roughly two sentences. Net structural change: top section reordered,
  TOC collapsed under `<details>`, and the 5-way fork demoted from
  above the value to below it. The high-impact change is the *visual
  order* of what readers encounter first, not what's actually written.
- **Implication:** When an audit identifies a "buried value" or "hook
  too deep" pattern, suspect the fix is reorder, not rewrite. The
  tell: the audit's recommendations name *which content to promote*
  rather than *what new content to write*. This was the shape of
  ADR-0013's Phase 1, and the Phase 1 PR did virtually zero new
  authorship — just rearrangement. The discipline this argues for is:
  before drafting new prose to fix a comprehension gap, *audit
  whether the comprehension content already exists somewhere*; if it
  does, the cheaper fix is to surface it. Worth elevating to
  operating-principles after the rest of ADR-0013's phases land — if
  Phases 2-4 also turn out to be mostly reorder/surface work, the
  pattern is robust enough to codify.
- **Confidence:** medium-high — one strong instance (this Phase 1
  PR). The "reorder, not rewrite" diagnosis matched the audit's
  framing and the actual implementation experience. Phases 2-4 of
  ADR-0013 will surface whether this generalizes.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (Phase 1 README rebuild)

### A validator that hard-requires the harness's own repo layout is a consumer-onboarding stumbling block

- **Context:** Wiring the harness validator chain into CI for the first
  submodule consumer (Tula, 2026-05-25) surfaced that
  `validate-doc-references.sh` exits `2` ("`<root>/platform` does not exist")
  for any consumer whose platform lives at `.harness/platform/` rather than
  `./platform/`. The consumer CI template includes the step; the
  `ci-integration.md` minimal workflow omits it. Filed as OPP-0023.
- **Observation:** This is the *inverse* of the brownfield-catalog-breadth
  pattern. Catalog gaps surface when a consumer's *reality exceeds the
  catalog*; this is a *tooling* gap — a validator written for the harness's own
  dogfood (which always has `platform/`) silently bakes in that layout and so
  fails for the recommended submodule consumption mode. The template-vs-guide
  disagreement is the visible symptom; the root cause is that the dogfood never
  exercises the no-`platform/` path. It is the same class as the YouBase
  observation that the self-dogfood "says nothing about the dimensions it
  doesn't exercise" — here the unexercised dimension is the *consumer runner
  environment*, not the catalog.
- **Implication:** (1) Every validator in the consumer chain should be run, in
  a self-test, against a no-`platform/` consumer fixture — the dogfood's own
  `platform/` masks layout assumptions. (2) The consumer CI template and the
  `ci-integration.md` minimal workflow are two assertions of the same validator
  set and should be kept in sync by construction; they drifted. (3) "Nothing to
  scan" should be a clean exit `0` across the chain — a consumer with no
  matching files is a valid state, not misuse.
- **Confidence:** high — directly observed (one validator confirmed failing,
  one template/guide mismatch confirmed) during the Tula CI wiring.
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (Tula CI wiring)

### Cross-repo declarations have the same silent-drift failure mode as intra-repo doctrine-without-enforcement, and the harness's own CI cannot see them

- **Context:** A fresh `repo → harness → Website Design plan` initialization
  session by the maintainer surfaced an integration-time observation: `.harness/`
  is a gitlink (submodule), not a copy; cloning the consumer repo without
  `--recurse-submodules` leaves the directory empty, and the pinned SHA must
  remain reachable in the upstream remote. Both are silent failures at the
  first-developer's machine — no error during clone, no error during commit;
  the failure only manifests when a second developer joins, when CI clones
  fresh, or when a contributor lands and the validators can't find their own
  scripts. The auto-harness CI itself cannot see this failure mode by
  construction: the harness *is* the upstream the consumer pins to, so it has
  no consumer-side execution path to test.
- **Observation:** This is the *cross-repo* version of a pattern the project
  has already named in this file: *"doctrine in prose without enforcement in
  code is a recurring harness gap."* The intra-repo version is a documented
  catalog count that no validator asserts; the cross-repo version is a
  documented integration step (submodule SHA pin, dependency reference,
  manifest-cited external module) that no consumer-side check asserts. Both
  share the same shape — a declaration with no mechanical check against its
  referent — and both share the same failure dynamic: the declaration is
  written when the referent is correct, then drifts silently as the referent
  changes. PR #58 (in flight as of 2026-05-25) addresses one slice of this by
  recording an explicit tracking branch (`-b main` on `git submodule add`),
  which clarifies *intent* but does not provide a *check*: the SHA at that
  branch can still be force-pushed away, the branch can be deleted, and the
  remote can become auth-gated. Three observed-or-plausible instances of the
  same class so far: (a) catalog-count drift in unwatched files — the M-j
  finding from the 2026-05-25 audit refresh, surfaced as a list-completeness
  validation gap; (b) submodule SHA-unreachability — the trigger for this
  observation; (c) the broader space of cross-repo references the harness
  hasn't catalogued yet — manifest-cited module URLs in lite-mode consumers,
  reference URLs in module READMEs, external skill registries cited in
  `harness-tools`. The unifying lesson: **every cross-repo declaration the
  harness records on a consumer's behalf needs either a mechanical consumer-side
  smoke test or a hand-discipline workaround documented prominently; the
  harness should prefer the former because the failure mode is silent.**
- **Implication:** Two concrete moves follow. First (filed as
  [OPP-0025](../opportunities/OPP-0025-consumer-integration-smoke-test.md)):
  the consumer-side integration smoke test — a tiny CI template + a recipe
  documented in `submodule-integration.md` — closes the most common instance
  (submodule SHA reachability). Second (the M-j list-completeness OPP
  candidate, not yet filed): extending `validate-catalog-counts.sh` to assert
  index completeness closes the intra-repo version. The two compose naturally
  as anchor + satellite — same root cause, two different surface
  manifestations, one durable design conclusion: when the harness declares
  something on a consumer's behalf, ship the validator alongside the
  declaration or accept that the declaration will rot.
- **Confidence:** medium-high — one direct instance (this observation's
  trigger) plus the structural argument paralleling the already-confirmed
  intra-repo pattern (catalog-count drift). A second instance in the
  cross-repo space — e.g., a manifest-cited module URL that 404'd, or a
  skill-registry pointer that broke — would lift to high.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (initialization-session
  insight relayed by maintainer, paired with OPP-0025 filing)

### Declared knowledge surfaces without an inbound-flow trigger silently die; operating-principles ate distilled-learnings' lunch

- **Context:** Investigating *"when does the process trigger to generate
  distilled learnings happen? distilled-learnings.md seems way behind and it
  doesn't seem to be triggered by anything? Does it get read by anything?"*
  raised by the maintainer mid-bundle on 2026-05-25. The investigation traced
  the distillation flow end-to-end against the v1.1.0 `knowledge-capture`
  module: PRD-0004's cycle-end trigger rule fires on ADR/OPP/module.yaml/
  manifest changes (fresh and well-fed); shared-observations.md is the
  default destination and grew to ~1,218 lines as expected;
  operating-principles.md acquired §§ 7 and 8 this session via curation;
  *distilled-learnings.md has been a 64-line shell since 2026-04-16, the day
  the knowledge-capture module was first added — zero content entries in 40
  days.* This was already flagged in the 2026-05-24 documentation audit
  (finding M8: "review cadence ~7 months stale") but treated as a status-drift
  cosmetic. The investigation revealed the gap is structural, not cosmetic.
- **Observation:** This is the *intra-repo* sibling of the cross-repo
  silent-declaration pattern recorded one entry above — same shape, different
  surface. The `knowledge-capture` module *declares* three knowledge
  destinations (shared-observations, operating-principles, distilled-learnings)
  as `requiredArtifacts`, and the cycle-end rule accepts any of the three as
  satisfiers. Two have inbound flow: shared-observations is the default
  destination and absorbs the bulk of cycle-end traffic; operating-principles
  receives promotions when patterns crystallize. **distilled-learnings has no
  inbound-flow trigger by design** — the workflow doc explicitly tells
  authors *not* to write to it opportunistically (*"Promote observations to
  learnings during dedicated review, not opportunistically"*) and instead
  reserves it for "dedicated review sessions." Nothing schedules those review
  sessions. The audit-trail rule on distilled-learnings.md fires only if it
  is edited, but nothing edits it. operating-principles.md has *de facto*
  absorbed distilled-learnings' charter: §§ 7 and 8 are exactly the
  cross-observation synthesis distilled-learnings was supposed to host.
  Three instances of the same class are now visible: (a) the consumer-side
  smoke test (one entry up, filed as OPP-0025); (b) catalog-count list-
  completeness (M-j from the audit refresh, candidate OPP); (c) this — a
  declared knowledge destination with no production path. The unifying lesson
  extends the cross-repo one: **every declared surface — file, validator,
  index, workflow — needs an inbound-flow trigger or an explicit dormancy
  label. Declared-without-trigger is the slow-failure mode that survives
  long enough to mislead future readers about what the project actually
  practices.**
- **Implication:** The narrow move (filed as [OPP-0026](
  ../opportunities/OPP-0026-distilled-learnings-disposition.md)) is to
  decide distilled-learnings.md's disposition — sunset (drop it from
  `requiredArtifacts` + cycle-end satisfier list; consolidate curation in
  operating-principles), revive (add a time-or-count-based trigger that
  forces a curation session), or clarify (label it dormant pending an
  established curation cadence). The broader move is the *deeper* concern
  this surfaces, captured as a candidate in `candidates.md`: **the harness
  has powerful automations (companion rules, distillation triggers,
  Stop-event hooks) but no defined "optimal session shape" with review
  checkpoints that systematically fire them.** A session might add ten
  shared-observations, ship a PRD, and merge — but never run the curation
  review that distilled-learnings was designed to receive, never check
  whether operating-principles needs a new section, never audit the
  back-pressure between observation accumulation and synthesis. The
  automations exist; the *cadence that consumes their output* is
  underspecified. This is bigger than distilled-learnings.md alone and
  warrants its own examination — it is the trigger-side counterpart to
  the audit-driven pattern the project has already named ("audits surface
  what continuous discipline missed"). The candidate-stub in
  candidates.md preserves the framing until a second instance accumulates.
- **Confidence:** high on the narrow distilled-learnings claim (40 days of
  zero inbound flow; audit-confirmed staleness); medium on the broader
  session-cycle claim (one strong articulation by the maintainer this
  session; the structural argument is sound but lacks a second concrete
  instance of "review we wish had fired but didn't").
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (investigation
  triggered by maintainer mid-bundle; paired with OPP-0026 and session-cycle
  candidate stub)

### Sunsetting a declared-but-unused mechanism must rule out replicating the failure mode at the surviving destination

- **Context:** Drafting PRD-0011 (sunset `distilled-learnings.md`,
  promotion of OPP-0026 → exploring, 2026-05-25). The Option-A
  disposition was straightforward on its evidence — 40 days of zero
  inbound flow, `operating-principles.md` had absorbed the charter,
  operating-principle § 7 explicitly argues against keeping two
  destinations whose change-classes have collapsed. The non-obvious
  part of the PRD was the rejection of Option B (revive with a
  forcing trigger). The reason was not "forcing triggers are bad" —
  PRD-0004 demonstrably ships a successful forcing trigger (the
  cycle-end-distillation rule). The reason was that a forcing trigger
  added *now* against operating-principles.md would either fire on
  the same change-class operating-principles already serves (creating
  a routing problem) or fire on a synthetic schedule the team would
  resent or game — which is the *exact failure mode the PRD is
  removing from distilled-learnings*.
- **Observation:** When sunsetting a declared-but-unused mechanism,
  the v1 must rule out replicating that mechanism's failure mode at
  the surviving destination — or the sunset will recur there. The
  failure mode that kills a declared destination is *declared triggers
  nobody adopts*: distilled-learnings died because its "dedicated
  review sessions" trigger had no forcing pressure upstream. The naive
  Option-B response is to add upstream pressure to operating-principles
  ("quarterly review", "every N observations triggers a check") — but
  that pressure would be just as synthetic as the one that failed at
  distilled-learnings, and operating-principles' current "promote when
  the pattern crystallizes" cadence is healthy *because the promotion
  is driven by real evidence accumulating in shared-observations.md*,
  not by clock or count. The structural insight: the failure of
  declared-without-trigger is not solved by adding *any* trigger — it
  is solved by ensuring the trigger that exists is *driven by
  accumulating evidence in another tracked surface*, not by clock or
  count. This generalizes: every sunset PRD should explicitly enumerate
  the failure mode that killed the original mechanism, and check that
  the surviving destination's mechanism is structurally protected from
  the same mode.
- **Implication:** Add this as an explicit check item to the OPP→PRD
  promotion workflow: *"If this PRD sunsets a declared mechanism, the
  Rejected Alternatives section must enumerate the failure mode that
  killed the original and show why the surviving destination is
  structurally immune."* This is not yet operating-principle-grade
  (one instance), but lift to that surface if a second sunset PRD
  exercises the same discipline successfully. Possible candidate for
  a future operating-principles § 9 if so. There is also a meta-point
  worth noting: this observation exists because the cycle-end
  distillation rule fired on the PR that drafted PRD-0011 and *forced*
  the distillation to be written before merge — exactly the rule's
  designed PR-boundary behavior. The PR author had initially claimed
  the rule was not triggered (the OPP edit was framed as a status flip,
  not new substantive work); CI rejected that framing and required a
  real distillation entry. The rule worked: it caught the over-narrow
  "this is just a status flip" framing and forced the distillation a
  reader would benefit from.
- **Confidence:** medium-high — one direct instance with explicit
  reasoning (PRD-0011's Option B rejection rationale), structurally
  sound argument. Second instance would lift to high.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (PRD-0011 drafting; satisfies the cycle-end distillation rule that fired on the OPP-0026 status flip and the PRD-0011 file creation, which CI caught — the rule's PR-boundary enforcement working as designed)

### The distilled-learnings sunset shipped — the sunset-PRD discipline carried through to implementation

- **Context:** PRD-0011 implementation, 2026-05-25. The PRD specified 13
  must-have FRs covering the module.yaml edits, the dormancy stub, the
  workflow-doc updates, ADR-0014, and the destination-side claim in
  operating-principles.md. The previously-recorded observation
  *"Sunsetting a declared-but-unused mechanism must rule out replicating
  the failure mode at the surviving destination"* (2026-05-25, one entry
  up) had named the discipline; the implementation was the test of
  whether that discipline would actually carry through under execution
  pressure, where the cheap move would have been to bolt a quarterly-
  review trigger onto operating-principles to "preserve cadence."
- **Observation:** The discipline held. Operating-principles.md gained
  an explicit claim of the curated-longitudinal-knowledge role
  (paragraph two of the file's header), but no synthetic trigger — no
  time-based companion rule, no count-based threshold, no audit cadence
  attached. The cycle-end distillation rule continues to fire on the
  same ADR/OPP/module.yaml/manifest trigger set; the satisfier set
  shrank from three destinations to two; the rule's *behavior* is
  unchanged, only the satisfier surface area is smaller. The discipline
  named in the prior observation — *"the failure of declared-without-
  trigger is solved by ensuring the trigger that exists is driven by
  accumulating evidence in another tracked surface, not by clock or
  count"* — was exercised concretely: operating-principles is now
  explicitly named as the curated destination *and* its promotion
  cadence is evidence-driven by accumulation in shared-observations,
  not by a synthetic clock. The OPP-0026 acceptance criterion *"PR
  includes a paired observation confirming the sunset happened"* is
  satisfied by this entry; the rule worked end-to-end on the
  implementation PR exactly as it worked on the design PR (#61).
- **Implication:** Two observations now connect (declared-without-flow +
  sunset-discipline) and operate as a tested pair: the first names the
  failure mode, the second names the discipline that prevents
  recurrence, and the implementation exercised both. If a third sunset
  PRD lands in the future with the same discipline visible in its
  rejected-alternatives section, that's the lift to high-confidence
  evidence and the candidate for operating-principles § 9. Until then,
  the pair stands as observed-twice, applied-once. The implementation
  also confirmed by absence: no consumer projects required migration
  steps; the module-version bump (1.1.0 → 1.2.0) is a softening of the
  contract, never a tightening, exactly as PRD-0011 specified.
- **Confidence:** high — direct, observed end-to-end execution of the
  discipline with concrete evidence (operating-principles' explicit
  destination claim was added; a synthetic trigger was *not* added; the
  satisfier set shrank exactly as designed).
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (PRD-0011 implementation; satisfies the cycle-end distillation rule fired by the implementation PR's ADR-0014 + module.yaml + OPP-0026 acceptance edits; also satisfies the PRD-0011 acceptance criterion requiring a paired observation confirming the sunset)

### Brownfield catalog gaps surface in layers — the first profile pass catches product-shape gaps; a second pass catches platform-layer gaps

- **Context:** Tula second-pass profiling against the
  [Tula README](https://github.com/unclenate/tula/blob/main/README.md)
  on 2026-05-25, after the catalog had digested the first-pass
  filings (OPP-0018..0022 + augmentations to OPP-0013/0016). The
  first pass produced five OPPs covering *product shape* — eval-gated
  skill-pack architecture, binary-eval testing posture, self-hosted-
  OSS delivery, evaluation tooling in toolchain, patient-facing
  health-agent safety — and the operator-vs-patient-side
  augmentation of the healthcare family. The second pass produced
  five *new* OPPs (the OPP-0027 anchor + four satellites OPP-0028..0031)
  covering *enterprise-AI-platform layering* — foundry targeting,
  agent observability, intelligent model routing, defense-in-depth
  for autonomous agents — plus three augmentations (OPP-0015 with
  BAA-LLM-gateway and AI Act, OPP-0019 with three-stage eval
  lifecycle, OPP-0021 with optional `OPEN_CORE.md`). The two passes
  surfaced *disjoint* gap sets — the first pass did not see the
  second-pass cluster because the first pass was answering "what
  product shape is this?", not "what enterprise-AI-platform
  infrastructure does this commit to?"
- **Observation:** Brownfield catalog-gap discovery is *layered*,
  not flat. A single onboarding pass surfaces the gap class the pass
  is *looking for*; gap classes orthogonal to that framing remain
  invisible until a deliberate second pass against a different
  framing question. The first Tula pass framing was "what's the
  product shape and what safety constraints apply?" — that framing
  caught the delivery-topology gap (OPP-0021) and the healthcare-
  safety gap (OPP-0022) but did not catch the foundry-target gap
  (OPP-0028) or the observability gap (OPP-0029) because those
  weren't in the first frame. The second pass framing was "what
  enterprise-AI-platform infrastructure is this project built to
  participate in?" — that framing caught the cluster the first pass
  missed. This generalizes: each onboarding pass should declare its
  *framing question* explicitly; subsequent passes against the same
  project should pick a *different* framing question to surface
  orthogonal gaps. The discipline: don't assume one pass exhausts a
  brownfield project's catalog-implications; budget multiple passes
  with deliberately-different framings.
- **Implication:** Two operational moves follow. (1) `harness-
  onboarding` SKILL should explicitly prompt for the *framing
  question* the pass is answering, capture it in the gap analysis,
  and recommend at least one orthogonal-framing second pass for
  non-trivial consumers — especially agent-native ones, which span
  product-shape, regulated-AI-deployment, and enterprise-AI-platform
  dimensions simultaneously. (2) Future brownfield onboardings
  should be scheduled as *two-pass* by default: first pass on
  product/delivery/safety shapes, second pass on platform/observability/
  routing/defense-in-depth shapes. The first pass produces fast
  catalog growth (zero-required-artifact OPPs); the second pass
  produces deeper architecture-aware modules. PRD-pass for any
  future onboarding-skill enhancement should explicitly bake in the
  two-pass cadence. This is also a strong second instance for the
  *session-cycle orchestration candidate* in
  `docs/opportunities/candidates.md` — the missing review there is
  *"second-pass onboarding against a different framing question"*.
- **Confidence:** medium-high — one strong instance (this Tula
  second-pass directly produced five new OPPs and three substantial
  augmentations the first pass missed). The structural argument is
  sound, but a second instance against a different consumer project
  would lift to high. The pattern's specific prediction: any
  brownfield agent-native project will surface enterprise-AI-platform-
  layer gaps on a second pass that the first pass misses.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (Tula second-pass profiling against the project README, after the catalog had digested OPP-0018..0022; paired with OPP-0027 anchor and satellites OPP-0028..0031, plus augmentations to OPP-0015, OPP-0019, OPP-0021)

### The candidate-stub-to-OPP promotion gate worked end-to-end on first firing

- **Context:** OPP-0032 filing, 2026-05-25. The session-cycle
  orchestration candidate had been held as a stub in `candidates.md`
  with an explicit promotion-criterion declared in the stub itself:
  *"Promoted from candidate-stub to OPP when a second concrete instance
  of 'declared review without a trigger' surfaces independently — same
  evidence-pattern that lifted brownfield-onboarding-as-discovery from
  observation to OPP cluster."* Two instances accumulated within hours
  of one another in the same session (distilled-learnings dormancy via
  OPP-0026; Tula two-pass discovery via OPP-0027..0031 and the
  layered-brownfield observation). The promotion gate fired exactly as
  declared.
- **Observation:** This is the first observed instance of the
  *candidate-stub-with-explicit-promotion-criterion* pattern firing
  end-to-end in this project. The discipline pattern is: (1) when a
  concern surfaces but the evidence is single-instance, capture it as
  a *candidate-stub* in `candidates.md` (the organizational index, no
  full OPP file); (2) declare an *explicit promotion criterion* in
  the stub itself (e.g., "promoted when a second concrete instance
  surfaces independently"); (3) when the criterion fires, *promote*
  the stub to a full OPP file with the accumulated evidence cited.
  The discipline avoids the two failure modes that plague candidate
  capture: *premature OPP filing* (one instance gets a full OPP, then
  no second instance ever validates the concern) and *forgotten
  insights* (single-instance concerns never recorded, lost to
  session memory). The promotion-criterion is the load-bearing part —
  without it, a candidate-stub is just an undated note; with it, the
  stub becomes a self-firing record that activates when its own
  evidence-bar clears. The pattern is structurally similar to the
  *cycle-end-distillation rule fires on triggers, requires satisfiers*
  pattern, but at a slower cadence — candidate-stubs gate on
  *cross-session evidence accumulation*, while cycle-end rules gate
  on *per-PR trigger paths*.
- **Implication:** The candidate-stub-with-explicit-promotion-criterion
  pattern is worth elevating as a documented technique in
  `platform/templates/opportunity/candidates.md` (the template, not the
  in-tree index). A new section in the template could codify: *"For
  insights single-instance enough to record but not yet substantial
  enough to file as a full OPP, capture as a candidate-stub with an
  explicit promotion criterion. Suggested criteria: 'second concrete
  instance surfaces independently' (cross-session evidence), 'audit
  surfaces the same gap class' (audit-driven evidence), 'consumer
  project hits this' (field evidence)."* This is a possible
  operating-principles candidate after a second observed
  promotion-gate firing — same gate-promotion discipline applied to
  operating-principles itself.
  - **Update 2026-05-26:** Documented as a technique in the
    discipline-codification PR — but in the opportunity **README
    template** (`platform/templates/opportunity/README.md`), not the
    candidates.md template this implication originally named. The
    correction: the technique is *how-to-capture* guidance (policy),
    and the candidates.md charter (ADR-0012, operating-principle § 7)
    reserves that file for *organizational* index content while policy
    lives in `README.md`. The stub itself is an index line (lives in
    candidates.md); the *technique* documenting it is policy (lives in
    the README). Operating-principle promotion remains correctly gated
    on a **second** promotion-gate firing — it was *not* promoted now,
    preserving the very candidate-stub discipline it describes.
- **Confidence:** medium — one direct instance of the promotion-gate
  firing correctly, with concrete evidence (the OPP-0032 file now
  exists with the two cited instances). Second instance would lift to
  high; the candidate-stub pattern's *staying power* across sessions
  is the unobserved-yet dimension.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (OPP-0032 filing; satisfies the cycle-end distillation rule fired by the OPP-0032 file creation, with substantive connection — the observation is *about the promotion-gate that produced the OPP*, not cargo-cult padding)

### A validator's self-tests inherit the dogfood's structural assumptions — test the consumer layout explicitly

- **Context:** Implementing OPP-0023 (PRD-0012) to make `validate-doc-references`
  consumer-aware. The fix was a **single guard removal** — the Ruby was already
  consumer-safe (Pass 1 no-ops via an empty `platform/**/*.md` glob; Pass 2
  scans the project root regardless). The only reason submodule consumers failed
  was the `<root>/platform`-must-exist bash guard, and the only reason the test
  suite never caught it was that every existing doc-references fixture — and the
  dogfood — *has* a `platform/` tree. The pre-existing `test_missing_platform_dir_aborts`
  actively asserted the buggy contract (missing `platform/` → exit 2).
- **Observation:** A validator's self-tests inherit the dogfood's structural
  assumptions. `validate-doc-references` had thorough tests, but every one ran
  against a `platform/`-bearing fixture, so the consumer layout (no top-level
  `platform/`) was untested and the guard's over-strictness was invisible — the
  behavior was "correct" against the only shape the tests exercised. This is the
  *test-fixture* analog of the catalog observation that "the self-dogfood says
  nothing about the dimensions it doesn't exercise": here the unexercised
  dimension is the **consumer's directory layout**, and a test even encoded the
  wrong behavior as correct.
- **Implication:** (1) Every validator in the *consumer* chain should carry a
  consumer-shaped self-test fixture (no `platform/`), not only harness-shaped
  ones; PRD-0012 adds `consumer-no-platform-{valid,broken}`. (2) Audit the other
  consumer-chain validators for the same dogfood-only-fixture blind spot. (3)
  Pairs with OPP-0025 (consumer-side integration smoke test) — the same
  "test the consumer layout, not just the dogfood" theme at two levels: unit
  fixture (here) and fresh-clone (OPP-0025). (4) A test that encodes current
  behavior can lock in a bug; when a fix changes a contract, expect to *replace*
  a test, and treat "why did this test assert that?" as a smell worth chasing.
- **Confidence:** high — directly observed; the one-line fix plus the
  bug-asserting test it replaced are the evidence.
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (OPP-0023 / PRD-0012 implementation)

### Deferring rule implementations from the taxonomy PRD preserves the per-rule OPP→PRD discipline

- **Context:** PRD-0013 drafting, 2026-05-25. The natural shape of a
  "session-cycle orchestration and review-trigger taxonomy" PRD is to
  *include implementations of the new rules the taxonomy names*. The
  audit section identifies multiple declared-but-unfired reviews
  (operating-principles promotion-candidate scan, second-pass
  brownfield onboarding, knowledge-tree back-pressure audit,
  candidate-stub-with-promotion-criterion gate, etc.); each could be
  drafted as a new companion rule in the same PRD. The cheap move is
  to ship "taxonomy + four new rules" in one PR.
- **Observation:** PRD-0013 explicitly rejects the cheap move. Each
  new companion rule warrants its own OPP→PRD cycle because the *design
  work* of deciding "which review wants which trigger primitive" is a
  different change class than the *implementation work* of writing a
  rule's regex, satisfier set, and humanReview text. Operating-principle
  § 7 (*Align File Boundaries with Change-Class Boundaries*) is the
  load-bearing argument. The session has now exercised this discipline
  twice in one window: PRD-0011 explicitly rejected Option B (add a
  forcing trigger to operating-principles) to preserve the
  evidence-driven cadence; PRD-0013 explicitly defers per-rule
  machinery to preserve the OPP→PRD-per-rule cadence. Different domains,
  same discipline. The pattern: **when a PRD's natural scope would
  bundle design work with implementation work, split it.** v1 ships
  *what the system should do and why* (design); follow-up PRDs ship
  *how each component does its part* (implementation). The cost is one
  extra PR per implementation; the benefit is each implementation gets
  full design-pressure review on its own terms.
- **Implication:** The pattern *PRD-with-deferred-implementations* is
  now observed twice (PRD-0011 sunset rejecting Option B; PRD-0013
  taxonomy deferring per-rule machinery). A third instance in a future
  session would lift this to high-confidence evidence and make it a
  strong candidate for operating-principles § 9 — possibly co-located
  with the candidate-stub-with-promotion-criterion technique under a
  unifying heading like *"Split design from implementation; bundle by
  change-class, not by topical adjacency."* The PRD template
  (`platform/templates/product/prd.md`) could eventually surface this
  explicitly with a "Implementation Deferral" section that prompts the
  author to enumerate which implementations are deferred and why —
  defer that template change until the third instance accumulates.
  - **Update 2026-05-26:** The third instance arrived (PRD-0014) and
    both the § 9 promotion and the PRD-template "Implementation
    Deferral" section landed the same day. The § 9 heading shipped as
    *"Split Design from Implementation"* (not co-located with the
    candidate-stub technique — that pattern is at one firing and got
    lighter-weight template documentation instead). See the
    third-instance observation below for the landing detail.
- **Confidence:** medium-high — two direct instances in one session
  with explicit reasoning in each PRD's Non-Goals section. Third
  instance from a future session would be the lift to high.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (PRD-0013 drafting; satisfies the cycle-end distillation rule fired by the OPP-0032 status flip and the PRD-0013 file creation; substantive connection — the observation captures the *design discipline that produced the PRD's scope shape*, not a tangential note)

### Doctrine documents expanded with rationale prose — *why six*, *why this boundary*, *why these stages* — without changing any rule

- **Context:** Phase 2 of ADR-0013 implementation, 2026-05-25. The
  documentation audit (M-d) had flagged the kernel doctrine docs
  (`doctrine.md`, `audit-model.md`, `enforcement-model.md`,
  `lifecycle-controls.md`) and the trust-model spec (H-a) as bare bullet
  lists — *rules without rationale*. The Phase 2 PR expanded each from
  ~25 lines to a substantive doc covering not just *what the rule is*
  but *why it exists*, *what failure mode it prevents*, and *what
  alternative was rejected*. Critically: **no rule was changed.** The
  trust-model still has six tiers; the doctrine still names the same
  six principles; the enforcement model still distinguishes the same
  five categories. The expansion was *purely additive* — the original
  rules sit at the top of each section, with the rationale below.
- **Observation:** Adding rationale prose to load-bearing kernel docs
  is a substantively different change class than changing the rules
  themselves. The audit findings M-d and H-a are *audience-fit* concerns
  ("readers can't tell why this rule matters") rather than
  *correctness* concerns ("this rule is wrong"). Recognizing the
  distinction lets Phase 2 land as a single coherent PR (six files,
  ~700 net new lines of prose, zero rule changes) without triggering
  any of the heavier governance machinery that would fire if rules
  *were* changing (no ADR for a rule change; no companion-rule update;
  no module.yaml edit). This is the **documentation-as-audience-fit-work**
  pattern: when the audit identifies an audience-fit gap, the fix is
  expansion-without-modification, and the change class is *narrative
  documentation*, not *governance contract change*. The trust-model
  document is a particularly clean instance: 26 lines of spec became
  ~150 lines of spec + rationale + enforcement-today honesty, all
  while preserving the six-tier table and the kernel rules verbatim.
- **Implication:** This is a generalizable technique for the remaining
  ADR-0013 phases (3 and 4) and for any future audit-driven doc work:
  *if the finding is audience-fit, the fix is rationale-expansion-without-
  rule-change*; *if the finding is correctness, the fix is a rule
  change with the heavier machinery that demands*. The distinction is
  worth surfacing in the audit template itself — adding a "Finding
  class: audience-fit / correctness / drift" line to each finding would
  let future audits be explicit about which change-mode they're
  pointing at. The session has now exercised this discipline three
  times: Phase 1 (README rebuild — reorder, not rewrite, per the prior
  "Documentation reorder costs almost nothing" observation), and
  Phase 2 (this work — rationale, not rule change). The reorder /
  rationale-add / rule-change taxonomy is the audit-finding-class
  taxonomy worth codifying.
- **Confidence:** medium-high — three instances this session
  (README rebuild = reorder; Phase 2 doctrine = rationale; the OPP-0026
  / PRD-0011 disposition = rule change with full ADR machinery). The
  three-way split is sound and the technique has worked at scale (the
  largest doctrine doc expanded was lifecycle-controls.md, from 30
  lines to ~130, in one coherent pass).
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-25 (Phase 2 of ADR-0013 — vocabulary + trust-model + doctrine rationale; satisfies the cycle-end distillation rule fired by the touched modules and ADR-referencing changes)

### Third instance of deferred-implementations discipline confirms the pattern is generalizable

- **Context:** PRD-0014 (Agent Observability with OpenTelemetry Semantic
  Conventions) drafting, 2026-05-26. The PRD explicitly defers the
  trace-contract-update companion rule to a v2 follow-up OPP/PRD pair,
  citing PRD-0013's paired observation as the discipline-source: *"v1
  establishes the contract; v2 enforces it."* This is the **third
  observed instance** of the deferred-implementations pattern this
  session.
- **Observation:** The pattern *PRD-with-deferred-implementations* has
  now fired three times: (1) PRD-0011 sunset rejecting Option B (no
  synthetic trigger added to operating-principles); (2) PRD-0013
  taxonomy deferring per-rule machinery; (3) PRD-0014 deferring the
  trace-contract-update companion rule to v2. Three instances in one
  session is the established bar for lifting from medium-high to high
  confidence and from observation to operating-principle candidate.
  The pattern as a candidate § 9 for `docs/operating-principles.md`:
  *"Split design from implementation. When a PRD's natural scope
  would bundle design work (deciding what should happen) with
  implementation work (writing the rule that enforces it), prefer
  shipping the design at v1 and deferring the implementation to a
  follow-up OPP/PRD pair. The cost is one extra PR per implementation;
  the benefit is each implementation gets full design-pressure review
  on its own terms — and the v1 contract is validated against real
  consumer adoption before machinery locks it in."*
- **Implication:** Two concrete next moves: (1) **promote to
  operating-principles § 9** in a dedicated PR (the discipline-
  codification PR named in the deferred-implementations observation
  itself); the PR is small (one section addition) and the discipline
  is now well-supported with three instances. (2) **update the PRD
  template** (`platform/templates/product/prd.md`) with an
  "Implementation Deferral" section that prompts the author to
  enumerate which implementations are deferred and why — also
  deferred from PRD-0013 (which suggested the template change but
  deferred to the third instance). The third instance is here; both
  moves are now ripe. Filing both as follow-up OPPs (likely the same
  OPP given the topical adjacency, with the operating-principle
  promotion as the v1 deliverable and the template change as v2)
  is the natural next discipline-codification work.
  - **Update 2026-05-26:** Both moves landed in a single
    discipline-codification PR (not filed as a follow-up OPP — the
    work was small, self-contained, and directly supported by the
    three documented instances, so it shipped as a direct codification
    of an already-evidenced discipline). `docs/operating-principles.md`
    § 9 *Split Design from Implementation* now codifies the discipline
    with all three instances cited; `platform/templates/product/prd.md`
    gained an *Implementation Deferral* section. The candidate-stub
    technique (one firing) was documented as guidance in the
    opportunity README *template* rather than promoted to an
    operating-principle — see that observation's own update note.
- **Confidence:** high — three direct instances in one session with
  explicit citation chain (PRD-0011 → PRD-0013 → PRD-0014). The
  pattern's generalizability is proven across three distinct domains
  (sunset disposition; taxonomy doc; new module declaration). The
  candidate-stub-with-promotion-criterion technique (named in a
  separate observation) is the second pattern this session has now
  observed firing three times across three different topical
  domains; both are operating-principle candidates worth promoting
  in the same follow-up PR.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-26 (PRD-0014 drafting; satisfies the cycle-end distillation rule fired by the OPP-0029 status flip and the PRD-0014 file creation; substantive connection — the observation captures the third firing of the *deferred-implementations* discipline this PR exercises, lifting it to operating-principle candidate)

### Structural enforcement is itself layered — shipping a structural enforcer requires a canonical-surface audit

- **Context:** Wave 1 of the 2026-05-27 audit roadmap shipped
  `validate-list-completeness.sh` (PR #72, merged 2026-05-27 21:06
  US/Pacific), closing the "list-completeness drift" defect class
  refresh-2 §4 named as the single highest-leverage outstanding item.
  The validator's six checks were scoped against the contract spelled
  out in execution-roadmap §4 — which named `docs/README.md`,
  `candidates.md`, `compositions/README.md`, root `README.md`,
  `templates/README.md`, and (for modules only) `SUMMARY.md` as the
  canonical index surfaces. Within ~30 minutes of merge, maintainer
  PR #73 added `mcp-server-typescript-oss` composition and explicitly
  cited the new validator in its body — but added a `SUMMARY.md` row
  for the composition that the validator did not check for. The
  maintainer was *manually compensating* for a coverage gap I had not
  realized existed. Tracing the gap: `SUMMARY.md` has dedicated
  canonical sections for *all six* entity types the validator covers
  (ADRs, PRDs, OPPs, compositions, template subdirectories, modules)
  — not just modules. And `SUMMARY.md`'s ADR section was already
  missing ADR-0015 at that point, reproducing the exact defect Wave 1
  was supposed to close, in a sibling surface, within 24 hours of
  Wave 1's land. Refresh-2's "48-hour reproduction cadence" empirically
  demonstrated *again*, now against the structural fix itself.
- **Observation:** The original "structural enforcement is the missing
  layer" thesis (refresh-2 + safety sweep + IA proposal cross-cutting
  insight) is correct but incomplete. When you ship a structural
  enforcer, the next-order question is: *which canonical surfaces does
  this enforcer cover, and are there any canonical surfaces it doesn't?*
  Uncovered canonical surfaces become the next drift opportunity, with
  the same recurrence cadence as before — except now harder to notice,
  because the closed defect class creates a false sense of completion.
  The validator scoping I shipped followed the audit's contract literally;
  it did not audit whether the contract enumerated all canonical surfaces
  that exist in practice. PR #73 surfaced that gap in hours, not weeks,
  via maintainer parallel work — which is itself part of the discipline.
- **Implication:** Three concrete near-term moves; each generalizable
  beyond this one validator. **First**, when shipping a structural
  enforcer in future, the design step needs an explicit "canonical
  surface inventory" — enumerate every index surface for the entity
  class on disk, then audit the validator's check table against that
  inventory. The roadmap contract is a *minimum* surface set, not the
  complete one. **Second**, the §9 *Split Design from Implementation*
  pattern is the right response when a canonical-surface gap is
  discovered after design ship: ADR-0016 records the validator-extension
  decision and defers the implementation to Wave 6 (which reshapes
  `SUMMARY.md` wholesale). The pattern proves general beyond PRDs —
  ADR-0016 is the first ADR-level use of §9. **Third**, treat
  maintainer parallel-PR work as a structural canary for validator
  scope. If the maintainer is manually adding rows the validator
  doesn't check, the validator's contract is incomplete; this is more
  reliable signal than waiting for a future audit cycle to surface
  the gap.
- **Confidence:** medium-high — one strong instance (Wave 1 →
  PR #73 → ADR-0016) with explicit empirical drift (ADR-0015 missing
  from `SUMMARY.md`) and a clean architectural framing that generalizes
  to "every future structural enforcer." Second instance pending —
  Wave 6's IA migration will produce the validator extension; if the
  extension surfaces *another* uncovered canonical surface, the pattern
  is confirmed as recurring. The Wave 1 → Wave 2a cycle alone is one
  data point; promotion to operating-principle candidate would benefit
  from the Wave 6 follow-through to count as the §9-style "three
  instances" generalization.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-27 (ADR-0016 drafting; satisfies the cycle-end distillation rule fired by the ADR-0016 file creation + ADR-0013 status update; substantive connection — the observation captures the architectural learning that *prompted* ADR-0016's §9 deferral entry for the validator extension, rather than an unrelated observation appended to satisfy the rule)

### Claim-vs-enforcement classification is a generalizable framework-audit mechanism — the classification *is* the next-phase roadmap

- **Context:** Wave 2b of the 2026-05-27 audit roadmap (this PR)
  shipped ADR-0017 (Safety Hardening Roadmap) plus four OPPs (0033
  content-safety, 0034 sensitive-paths, 0035 SAST module, 0036
  knowledge-redaction) anchoring the framework's safety-debt pay-down
  schedule. Authoring the ADR forced a close reading of the safety
  sweep's Part-I §2 ("Formal Verification — Claim-vs-Enforcement
  Map"), which enumerated **19 load-bearing claims the framework
  makes about agent behavior or governance contract integrity** and
  classified each as **Enforced**, **Half-enforced**, or
  **Asserted-only**. Result: 9 Enforced, 3 Half-enforced, 7
  Asserted-only — with six of seven Asserted-only items being exactly
  the surface that matters most (claims 10–13, 15, 16:
  no-self-elevation, tier-ceiling-fixed, sensitive-paths,
  kernel-doctrine override, second-human-Harness-Ready,
  design-vs-implementation split). The sweep's recommendation
  structure flowed directly from the table — each Asserted-only item
  mapped to a specific closure path (a PRD, an OPP, or a §16-priority
  validator). ADR-0017 transcribed that table's structure into
  Wave 5's priority order without re-deriving it.
- **Observation:** The claim-vs-enforcement classification is a
  **generalizable framework-audit mechanism**, not a one-time
  analytical frame specific to auto-harness's 2026-05-27 audit. Any
  framework that exists to enforce something — governance harnesses,
  policy engines, contract checkers, compliance scaffolding — can run
  the same procedure: enumerate load-bearing claims (from doctrine,
  README marketing, operating-principles, public docs), classify each
  as Enforced (a validator catches it), Half-enforced (partially
  structurally checked), or Asserted-only (claimed in prose, not
  checked anywhere in code). **The output of that classification IS
  the next-phase roadmap.** The Asserted-only cluster is the safety
  debt. The Half-enforced cluster is the upgrade-path candidate set.
  The Enforced cluster is what the framework can currently defend.
  This is the **second flavor** of the structural-only-enforcement
  observation chain. The Wave 2a observation
  [[structural-enforcement-is-layered]] named that *within a single
  validator's scope, canonical surfaces can be uncovered* (Wave 1's
  validator covered six surfaces but missed `SUMMARY.md` for 5 of 6
  entity types). This Wave 2b observation names that *across the
  framework's overall enforcement surface, claims can be uncovered*
  (the seven Asserted-only items). Two flavors of the same meta-
  pattern at different scales — both with the same remedy: enumerate
  canonical surfaces, convert Asserted to Enforced via targeted
  validators, accept that the enumeration is itself the enforcement
  work.
- **Implication:** Three concrete moves; each generalizable beyond
  this PR. **First**, run the claim-vs-enforcement classification as
  a periodic re-evaluation — safety-security-sweep §13 #3 names this
  as "Doctrine-vs-enforcement re-evaluation — on-change, capped at
  quarterly," triggered by any ADR touching doctrine. The
  classification IS the audit; running it routinely catches new
  Asserted-only claims as they accumulate (every new
  ADR/PRD/operating-principle is a potential new claim).
  **Second**, adopt the documentation convention safety-security-
  sweep §7 Recommendation 2 names: "any guardrail claim that is
  honor-code carries an inline marker like `(asserted; not
  machine-enforced — see PRD-NNNN)` until enforcement lands." This
  makes the gap visible at the point of claim, not buried in an
  audit. The marker is itself forward-citation discipline — every
  honor-code claim names its closure OPP/PRD. **Third**, generalize
  beyond this framework: the audit mechanism is reusable by any
  consumer building their own enforcement layer. Auto-harness ships
  the governance contract; consumers can use the same audit shape
  against their own enforcement surfaces. This is the
  auto-harness-as-meta-framework story made operational.
- **Confidence:** medium-high. One strong instance (the safety
  sweep's table directly generated Wave 5's priority order,
  demonstrating actionability) plus prior partial instances (refresh-
  2's list-completeness audit was a claim-vs-enforcement
  classification at narrower scope; the catalog-counts validator was
  authored from exactly this kind of audit observation; the Wave 2a
  observation [[structural-enforcement-is-layered]] is the within-
  validator flavor). Three or more instances total across the
  project's history fits the §9 "three-instance generalizability"
  bar. **Promotion candidate to operating principle** — provisional
  working title: *"Classify-before-enforcing: every load-bearing
  claim is Enforced, Half-enforced, or Asserted-only; ship the
  classification before shipping the validators; the classification
  is the next-phase roadmap."* Recommend filing as a follow-up OPP
  when a fourth instance surfaces, per the §9 codification pattern
  (the deferred-implementations operating-principle promotion
  required three instances + a fourth instance witness in PRD-0014).
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-27 (ADR-0017 drafting + 4 new OPPs; satisfies the cycle-end distillation rule fired by the ADR-0017 file creation + 4 new OPP creations; substantive connection — the observation captures the audit-mechanism learning that *grounds* ADR-0017's entire priority-setting frame; the prior Wave 2a observation [[structural-enforcement-is-layered]] is the explicit antecedent this observation builds on)

### Mechanizing doctrine surfaces PRD-internal inconsistencies that the design pass elided — third [[claim-vs-enforcement-classification]] instance (empirical, not transcribed)

- **Context:** Wave 5.1 (PRD-0006 implementation) shipped
  `validate-trust-tier.sh` — the 10th validator, closing the framework's
  centerpiece safety claims (no self-elevation; tier-ceiling fixed) per
  ADR-0017. The implementation pass surfaced an inconsistency between
  two FRs of the same PRD that the design pass had not anticipated.
  PRD-0006 FR-003 specifies strict "declared >= inferred" enforcement.
  PRD-0006 FR-002 specifies an inference table where `^.github/workflows/`
  → tier 4 and `^platform/core/kernel/` → tier 5. PRD-0006 FR-005
  specifies dogfood declarations including "kernel/base — Tier 0 (read-
  only doctrine)." The kernel's `sensitivePaths` declare `^.github/
  workflows/` (and `^scripts/`), which under the FR-002 inference table
  yield inferred tier 5. Under FR-003's strict rule, declared 0 < inferred
  5 fails. The PRD is internally inconsistent for the kernel module.
  The implementation pass surfaced two further cascading inconsistencies:
  if kernel declared tier 5 to satisfy strict, then per FR-003 step 2
  (agent-pack maxTier ≥ active floor) every active agent must have
  maxTier ≥ 5 — but FR-005 specified agents at maxTier 3/4. And the
  cross-cutting "tier 5 requires criticality high/critical" check from
  FR-003 step 3 fails on the harness's own manifest (criticality medium,
  maturity platform). The PRD's FR-005 declarations form a self-
  consistent set under a *permissive* reading of FR-003 ("inference is
  advisory floor; under-declaration warns"); under the *strict* reading
  the cascade requires three deviations (kernel = 5, agents maxTier
  bumped to 5, criticality check relaxed for maturity = platform). The
  maintainer chose strict via in-session AskUserQuestion, accepting the
  cascade.
- **Observation:** Mechanizing doctrine — converting an Asserted-only
  claim to an Enforced one — **surfaces PRD-internal inconsistencies
  that the design pass elided.** PRD-0006 was drafted carefully: 7 FRs,
  acceptance criteria, risk section, open questions resolved. The design
  pass nevertheless missed that FR-002 + FR-003 + FR-005 cannot
  simultaneously hold for the kernel module under either strict or
  permissive reading of FR-003 without modification. The inconsistency
  only becomes visible during implementation — when the validator
  actually runs against the harness's own state and produces violations.
  Honor-code prose can carry inconsistency indefinitely because no code
  ever checks it; mechanization is the first time the inconsistency is
  forced to resolve. **This is the third empirical confirmation of the
  [[claim-vs-enforcement-classification]] meta-pattern** — but unlike
  the prior two instances (refresh-2's list-completeness audit, the
  safety sweep's claim-vs-enforcement table), this one wasn't an audit
  *transcribing* an Asserted-only state; it was an *implementation*
  forcing resolution of an Asserted-only contradiction. Two flavors of
  the same meta-pattern: audit-driven discovery (the sweep) vs
  implementation-driven discovery (this PR). Both are valid; the
  implementation-driven mode is sharper because the contradiction is no
  longer optional to resolve.
- **Implication:** Three concrete moves; one already actionable, two
  prospective. **First**, the §9 "Split Design from Implementation"
  operating principle should be amended (or its companion practice
  noted): the implementation pass IS itself an audit pass for the
  preceding design. Each implementation PR should include an
  "Implementation Reconciliation" section in the change-log entry
  enumerating any deviations from the PRD it implements, with rationale.
  Wave 5.1's change-log entry establishes the format. **Second**, the
  [[claim-vs-enforcement-classification]] observation now has three
  documented instances: refresh-2 (audit), Wave 2b safety sweep (audit),
  Wave 5.1 (implementation-driven). The pattern is ripe for
  operating-principle promotion per the §9 three-instance bar. Filing a
  new OPP for "Classify-before-enforcing as an operating principle" is
  the natural next codification step. **Third**, every future PRD that
  ships before its implementation (which is most PRDs, per the
  §9 design-then-implementation pattern) should explicitly note in its
  Open Questions section: "Inconsistencies between FRs may surface
  during mechanization — the implementing PR carries the resolution
  authority." This is a small documentation discipline change that
  pre-clears the friction the Wave 5.1 reconciliation exercised.
- **Confidence:** high. Three confirmed instances of
  [[claim-vs-enforcement-classification]] now exist (two audit-driven,
  one implementation-driven). The implementation-driven mode is the
  most rigorous instance — it forced actual code-checked resolution,
  not just an analytical classification. Promotion to operating
  principle is justified by the §9 three-instance bar. The provisional
  title from the Wave 2b observation ("Classify-before-enforcing: every
  load-bearing claim is Enforced, Half-enforced, or Asserted-only; ship
  the classification before shipping the validators; the classification
  is the next-phase roadmap") stands; promotion via follow-up OPP is
  warranted.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-27 (Wave 5.1 PRD-0006 implementation; satisfies the cycle-end distillation rule fired by the validate-trust-tier.sh creation + 8 module.yaml edits + kernel.base sensitive-paths edit; substantive connection — the observation captures the *implementation-driven* discovery of the PRD-internal inconsistency that the Wave 5.1 reconciliation resolved, and which prior audit-driven [[claim-vs-enforcement-classification]] instances did not reach; the prior [[claim-vs-enforcement-classification]] observation from Wave 2b is the explicit antecedent — this is its third instance and the most rigorous confirmation)

### Successive structural-enforcement waves produce diminishing fix-up size — convergence signal

- **Context:** Wave 5.3 (this PR) shipped `validate-sensitive-paths.sh`
  — the 11th validator, closing safety-security-sweep §2 claim 12
  (sensitivePaths Asserted-only → Enforced) per OPP-0034 and ADR-0017.
  OPP-0034 Risk 3 explicitly predicted: *"The kernel's existing
  declarations all pass. v1 should ship with the harness's own tree as
  the dogfood test ... No fixing commit is needed (unlike Wave 1, which
  surfaced 6 pre-existing drift items)."* The prediction held. All 11
  active sensitive-path patterns are covered by some active module's
  companion-rule triggerPaths on first run. Wave 5.3 is the **first
  Wave 5 implementation that ships without a fixing commit.** Tracing
  the trajectory across the sprint: Wave 1 (list-completeness) surfaced
  6 fixing items (ADR-0015 missing plus 2 compositions plus 3 templates);
  Wave 5.1 (trust-tier) surfaced 4 cascading PRD-internal
  inconsistencies (kernel tier 5 reinterpretation, agent maxTier 3/4→5,
  criticality check relaxation, declared-vs-inferred semantic
  ambiguity); Wave 5.3 (sensitive-paths) surfaced 0 drift items.
- **Observation:** Successive structural-enforcement waves on the same
  framework produce **diminishing fix-up size** — a convergence signal.
  When a framework's first structural validator lands (Wave 1), it
  surfaces N drift items (the accumulated gap-set). When subsequent
  validators land against a framework that has already absorbed earlier
  validators' enforcement (Waves 5.1, 5.3), they surface fewer pre-
  existing drift items — because the prior validators have either
  already caught the drift (catalog rows) or set the discipline
  conditions that prevent its accumulation (claim-vs-enforcement
  audit-driven backfill). This is the **inverse** of the standard
  "complexity grows with feature count" intuition: when the features
  ARE enforcement layers, additional features REDUCE the rough-edge
  surface area, because each layer constrains the design space of the
  next. The trajectory is empirically observable across the sprint:
  6 → 4 → 0 fix-up-items per wave, with the §9 distillation chain
  (Wave 2a → 2b → 5.1 → 5.3 observations) tracking the pattern's
  generalization.
- **Implication:** Three concrete moves; two prospective. **First**,
  the pattern is a **diagnostic for framework enforcement maturity**.
  Run the [[claim-vs-enforcement-classification]] mechanism (per the
  earlier observation from this chain) periodically; track the
  Asserted-only count over time as an objective enforcement-maturity
  metric. A framework whose Asserted-only count is *decreasing* is
  converging; one whose count is *stable or growing* is accumulating
  enforcement debt faster than it is paying it down. This metric is
  trivially computable and surfaces strategic state. **Second**, the
  pattern suggests **sequencing matters** — the order in which
  structural validators land affects total fix-up cost. Wave 1 came
  first by design (the unblock); had Wave 5.1 or Wave 5.3 come first,
  they would likely have surfaced larger fix-up sets because the
  supporting enforcement layer (list-completeness) would not yet
  exist to constrain new ADR/PRD/OPP additions. The roadmap's Wave-1-
  first sequencing was inadvertently right for reasons beyond the
  "single highest-leverage item" framing — it was also the *first
  enforcement layer*, which makes every subsequent layer cheaper.
  **Third**, this is the **second confirmation that the §9 design-
  then-implementation pattern converges**: design (the OPP) makes a
  prediction; implementation tests the prediction; outcome refines
  the framework's self-model. Wave 5.1 disconfirmed FR-005's literal
  reading (PRD-internal inconsistency); Wave 5.3 confirmed OPP-0034
  Risk 3 (no fix-up needed). Both outcomes are valuable; neither
  would have been visible without the implementation pass.
- **Confidence:** medium. The trajectory is one sprint long (6 → 4 →
  0 across three waves). The pattern's generalizability would
  strengthen with Wave 5.5 (knowledge-redaction; small scope) and
  Wave 5.4 (SAST module; large scope) as additional data points. If
  Wave 5.5 also lands with ≤1 fix-up items and Wave 5.4 lands with
  ≤2 (despite its larger surface area), the convergence claim is
  well supported. Open question: at what point does fix-up cost
  stabilize rather than continue to decrease? Hypothesis: at the
  point where the Asserted-only set is approximately closed, fix-up
  cost approaches the *new-feature-friction* baseline (small,
  constant) rather than the *enforcement-debt* mode (larger,
  decreasing).
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (Wave 5.3 OPP-0034 implementation; satisfies the cycle-end distillation rule fired by the kernel/base/module.yaml validators-list edit; substantive connection — the observation captures the *convergence-signal* trajectory across the Wave 1 → 5.1 → 5.3 sequence which the prior [[claim-vs-enforcement-classification]] observations did not yet have enough data to articulate; the Wave 5.1 [[mechanizing-doctrine-surfaces-inconsistencies]] observation is the explicit antecedent — together the two observations form a complementary pair: implementation-driven discovery in 5.1 and prediction-confirmation in 5.3, both flavors of the §9 design-then-test pattern)

### Posture design is a third enforcement-absorption mechanism — fix-on-impl vs predict-clean vs warn-defer

- **Context:** Wave 5.5 (this PR) shipped
  `validate-knowledge-redaction.sh` — the 12th validator, closing
  safety-security-sweep §8 cross-pollination + §9 upstream-propagation
  pathways per OPP-0036 and ADR-0017. Unlike Waves 1 and 5.1 (which
  fixed pre-existing drift) and Wave 5.3 (which had no pre-existing
  drift to fix), Wave 5.5 ships against a knowledge surface with
  **50+ pre-existing consumer-name citations** in
  `shared-observations.md` alone. Naively, the validator would flag
  all 50+ on first run, breaking the framework's own state. But
  OPP-0036's design anticipated this: WARN posture (default exit 0;
  hits surface on stderr; `--block` flag for v2) lets the discipline
  absorb gradually without breaking existing state. The validator's
  diff-based scan (new-lines-only) means historical citations are
  invisible until they are re-touched. CI passes; reviewers eyeball
  warnings; the corpus stabilizes over time; eventually `--block`
  flips to default.
- **Observation:** Structural enforcement that lands against a
  framework with **pre-existing state has three design-time options**
  for handling the absorption tension. Each is a distinct mechanism;
  picking the right one depends on the cost of fixing existing state
  vs the cost of letting accumulation continue. **Mechanism 1: fix-on-
  implementation.** Wave 1 (list-completeness) and Wave 5.1 (trust-
  tier) both required fixing items as part of the implementing PR.
  Cost: time to find + fix; risk of scope creep. Benefit: clean state
  on day one. **Mechanism 2: predict-clean.** Wave 5.3 (sensitive-
  paths) shipped against state predicted (by OPP-0034 Risk 3) to be
  already-coherent; the prediction held. Cost: requires accurate
  upstream prediction. Benefit: zero fix-up; cleanest possible
  implementation. **Mechanism 3: posture-defer-via-warn.** Wave 5.5
  (knowledge-redaction) ships warning-only by default; existing state
  is technically out-of-policy but doesn't break; corpus stabilizes
  over time; a future v2 PR flips to default-block once "legitimate
  citations" are well-understood. Cost: enforcement debt persists
  longer; requires v2 follow-up commitment. Benefit: absorbs
  discipline without breaking existing state; reviewer-friendly
  during transition. The choice between mechanisms is **a first-class
  design decision** for any structural-enforcement OPP, not an
  implementation detail. OPP authors should explicitly call out which
  mechanism the implementation will use, with rationale.
- **Implication:** Three concrete moves; two prospective. **First**,
  the **[[claim-vs-enforcement-classification]] meta-pattern now has
  four documented instances** (refresh-2 audit, Wave 2b safety sweep,
  Wave 5.1 implementation-driven discovery, Wave 5.5 posture-design
  reflection). **The §9 three-instance bar is now exceeded;
  promotion to operating principle is overdue.** Recommend filing a
  new OPP (working title: "Classify-before-enforcing as operating
  principle") with the four instances cited and the provisional
  principle wording from the Wave 2b observation. This is the
  fourth-instance witness PRD-0014 needed for §9's own promotion —
  the pattern is empirically generalizable. **Second**, the **three
  absorption mechanisms** named above (fix-on-impl, predict-clean,
  warn-defer) are themselves a contribution to the OPP-authoring
  template. Future structural-enforcement OPPs should include an
  "Absorption mechanism" field naming which of the three the v1
  implementation will use, with rationale. Add to the OPP template
  in `platform/templates/opportunity/opp-template.md` as a follow-up.
  **Third**, the **warn-then-block evolution path** (Wave 5.5's v1 →
  v2) is itself a reusable discipline: any enforcement layer can
  ship in warn posture, gather field data on legitimate
  exceptions / corpus shape, then flip to block once the exception
  set stabilizes. This is a *runtime-design analog* of the §9
  design-vs-implementation pattern. Could be codified as a §9
  satellite.
- **Confidence:** medium-high. Four instances of the meta-pattern;
  three distinct absorption mechanisms observed; one sprint's worth
  of trajectory data. The promotion-to-operating-principle move is
  overdue (the §9 three-instance bar has been exceeded for at least
  one full session). The "three absorption mechanisms" framing is
  novel — it generalizes the convergence-signal observation by
  adding a third category (posture-defer) that the prior observation
  hadn't yet articulated. Open question: are there *other* absorption
  mechanisms beyond the three named? Hypothesis: yes — at least
  "incremental scope reduction" (validator covers a subset of the
  full surface in v1; expands per-release) is a fourth mechanism
  observed in `validate-doc-references.sh` v1→v2 evolution. Worth
  watching for additional instances during Waves 5.2 and 5.4.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (Wave 5.5 OPP-0036 implementation; satisfies the cycle-end distillation rule fired by the kernel/base/module.yaml validators-list edit; substantive connection — the observation captures the *posture-design-as-third-mechanism* insight that emerged from authoring the WARN-posture validator, which the prior [[successive-enforcement-waves-diminishing-fix-up-size]] observation didn't yet have data to articulate; together with the Wave 5.1 and 5.3 observations this completes a three-mechanism framing for the enforcement-absorption tension; meanwhile the [[claim-vs-enforcement-classification]] meta-pattern's fourth-instance count makes operating-principle promotion overdue per §9 three-instance bar)

### Promotion OPPs are the §9 codification path's empirical resolution — filing OPP-0037 ratifies the §9 three-instance bar as load-bearing project discipline, not transcribed lore

- **Context:** OPP-0037 was filed against `docs/opportunities/` on
  2026-05-28 to promote the [[claim-vs-enforcement-classification]]
  meta-pattern to a new §10 operating principle. The OPP cites four
  documented instances (refresh-2 audit, Wave 2b safety sweep, Wave
  5.1 mechanizing-doctrine, Wave 5.5 posture-design) — exceeding the
  §9 three-instance bar by one. The OPP itself ships **design-only**
  per §9: the contract (which mechanism, which sections, which
  cadence claim) lives in the OPP; the implementation (the actual
  `operating-principles.md` edit adding §10) ships in a follow-up PR.
  This is the first time the §9 codification path has been exercised
  for a *promotion* (not a new doctrine surface) — and the first time
  §9 has been applied to its own codification cousin.
- **Observation:** **The §9 three-instance bar is now load-bearing
  project discipline, not transcribed lore.** §9 was itself codified
  after three instances (PRD-0011, PRD-0013, PRD-0014). When the
  next promotion candidate ([[claim-vs-enforcement-classification]])
  surfaced its third instance during Wave 5.1, the
  three-instance-bar rule fired — but the project deliberately waited
  for a fourth instance (Wave 5.5) before promoting. The wait was a
  signal: the bar isn't just *minimum* three instances, it's "three
  instances PLUS a beat to verify the pattern hasn't decayed." OPP-0037
  filed at the fourth-instance count, not the third, is the
  empirical confirmation that the discipline is being practiced as
  written, not just cited as written. **The §9 codification path is
  now self-validating** — its own three-instance bar generated the
  cadence that gated its first downstream codification.
- **Implication:** Three concrete moves; one already actionable, two
  prospective. **First**, OPP-0037's design-only posture (per §9)
  combined with `feedback-opp-to-implementation-no-prd`'s
  half-day-direct-implementation pattern (per Wave 5.3 + 5.5)
  produces a clean shape: OPP captures the design contract; the
  follow-up PR adds the operating-principles section + updates the
  TOC + the change-log entry; no PRD intermediate. This is the
  codification-via-promotion workflow shape for future operating-
  principle promotions; document it once in the implementing PR's
  change-log entry rather than re-deriving for each future
  promotion. **Second**, future distillation observations that cite a
  meta-pattern at *three* documented instances should mention that
  promotion is *eligible*, not *overdue* — and at *four* documented
  instances should mention that promotion is *overdue*. The Wave 5.1
  observation used "ripe"; the Wave 5.5 observation used "overdue";
  this calibration is now empirical. The OPP-template's "Why Now"
  field could carry a "promotion eligibility at instance N" rubric
  for §9-style codification OPPs specifically. **Third**, the
  operating-principles §10 edit (in the follow-up PR) should include
  a *"First applied"* paragraph mirroring §9's structure — citing
  the four documented instances by name, just as §9 cites
  PRD-0011/0013/0014. This makes the principle self-witnessing in
  the same shape §9 already established.
- **Confidence:** medium-high. One strong instance (this OPP filing,
  with the four-instance evidence already documented). The
  generalizability claim (that this shape codifies the
  operating-principle promotion workflow) rests on §9's own precedent
  — one prior codification, with the present OPP being the second.
  Two instances of "operating-principle codification via promotion
  OPP" don't yet meet the three-instance bar for *that* meta-
  meta-pattern, but the structural shape is consistent enough that
  documenting it as the working shape is justified. Open question:
  will the next operating-principle codification candidate (whatever
  it is) reuse the same shape, or will the shape pressure-test under
  a different content? Worth watching during the OPP-0037
  implementation PR and the next promotion cycle.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (OPP-0037 filing; satisfies the cycle-end distillation rule fired by the OPP-0037 creation in `docs/opportunities/`; substantive connection — the observation captures the *promotion-workflow shape* that emerges from combining §9's design-only-OPP discipline with the half-day-direct-implementation pattern, neither of which prior observations addressed in combination; the Wave 5.5 [[posture-design-as-third-mechanism]] observation is the explicit antecedent — its closing implication recommended filing this promotion OPP; this observation is that filing's documented self-witness)

### §10 PRD Claim Classification block is a load-bearing PRD structural addition — PRD-0015 demonstrates the discipline at design-pass time, not just at audit-pass time

- **Context:** PRD-0015 (Skill Content Safety Validator) was filed on
  2026-05-28 to specify Wave 5.2 of ADR-0017 (the
  `validate-skill-content.sh` validator). It is the FIRST PRD
  authored after §10 ("Classify Claims Before Enforcing Them") was
  codified to operating-principles. The PRD's body includes a
  **dedicated `## §10 Claim Classification` block** between Non-Goals
  and Target Audience, naming each load-bearing claim being converted
  from Asserted-only to Enforced (C-V1, C-V2, C-V4, C-V6) plus the
  claims explicitly NOT converted (V3, V5, V7–V10) plus the
  Half-enforced fall-back (C-V4 partial).
- **Observation:** §10's classification mechanism, originally framed
  as an *audit-time* discipline (Wave 2b safety sweep enumerated 19
  claims and triaged them; the framework's Wave 5 roadmap was the
  output), generalizes cleanly to *design-time*: every new structural
  enforcer's PRD can include a §10 Claim Classification block that
  forces the PRD author to enumerate exactly which Asserted-only
  claims this enforcer converts, which it leaves unconverted, and
  which it half-converts. **The classification block IS the PRD's
  contract with the safety-debt ledger.** A PRD that doesn't enumerate
  its claim-conversions allows scope creep: the implementing PR can
  silently expand or contract what was supposedly "specified" without
  visible deviation. The §10 block makes that contract explicit and
  reviewable.
- **Implication:** Three concrete moves; one already actionable. **First**,
  the **PRD template at `platform/templates/product/prd.md` should
  gain an optional `## §10 Claim Classification` section** with
  guidance: "When this PRD ships a structural enforcer (validator,
  schema rule, lint check), enumerate each load-bearing claim being
  converted from Asserted-only to Enforced. Use the three-bucket
  framing per §10. Claims explicitly NOT converted are themselves
  load-bearing — name them so the next PRD knows what's still
  Asserted-only." Filed as follow-up; not in PRD-0015's same-PR
  scope. **Second**, **future PRD reviews should check** that the
  §10 block's claim list matches the PRD's FRs — every claim
  converted should map to at least one FR, every FR should map back
  to at least one claim. This is a self-consistency invariant the
  reviewer can mechanically check. **Third**, the
  Implementation Reconciliation pattern from Wave 5.1 should explicitly
  flag *§10 classification deviations* — if the implementing PR finds
  it converted a claim the PRD didn't name (or failed to convert one
  the PRD claimed), that's a §10 reconciliation, not a routine
  reconciliation. Promote that distinction in the implementing PR's
  change-log.
- **Confidence:** medium. One strong instance (PRD-0015's §10 block
  is concrete, traceable to four named claims, and forced explicit
  Non-Goal enumeration that the OPP-0033 evidence section did not).
  Generalizability to all structural-enforcer PRDs rests on §10's own
  generalizability — already validated across four instances of the
  meta-pattern. But the *design-time* application (vs §10's prior
  audit-time applications) is novel; needs at least one more PRD to
  confirm the block doesn't degenerate into a perfunctory checklist
  field. Watch the next Wave 5.4 PRD (or whatever PRD comes next) for
  whether the §10 block stays substantive or becomes ceremonial.
  Open question: should the §10 block also appear in ADRs that
  decide enforcement-roadmap priority order (like ADR-0017 itself)?
  ADR-0017 implicitly classifies via its Wave order; making it
  explicit via a §10 block might be redundant or might add reviewer
  signal — unclear.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (PRD-0015 filing + OPP-0033 status flip; satisfies the cycle-end distillation rule fired by both the PRD creation in `docs/requirements/` and the OPP edit in `docs/opportunities/`; substantive connection — the observation captures the *design-time application* of §10 that PRD-0015 demonstrates; the prior [[claim-vs-enforcement-classification]] meta-pattern observations all addressed audit-time applications; PRD-0015's §10 block is the first instance of design-time application, completing the principle's generalization from audit to design)

### Test-seam API additions are a class of implementation-time additions that should NOT count as §10 design-vs-implementation deviations — they don't change which claims are enforced, only how enforcement can be tested

- **Context:** Wave 5.2 implementation (`validate-skill-content.sh`)
  was authored from PRD-0015's seven Must-Have FRs. During
  implementation, the FR-005 acceptance criterion ("the test suite
  iterates fixtures, scans each with `validate-skill-content.sh`, and
  asserts exit 1") collided with a known architectural constraint:
  the validator computes `PLATFORM_ROOT` from its own script location,
  making synthetic-module fixture tests require a platform-root-
  override that's out of v1 scope (the same constraint Wave 5.1 and
  Wave 5.3 hit). The implementation pass resolved this by adding a
  small `--scan-file <path>` mode to the validator — a direct content
  scanner that bypasses the active-module gating. The PRD did not
  anticipate this surface; the implementation added it.
- **Observation:** The `--scan-file` addition is **not** a §10
  design-vs-implementation deviation in the Wave 5.1 sense (where
  PRD-0006's FR-002/003/005 had latent contradictions that
  mechanization forced to resolve). It is a **test seam** — an
  additive ergonomic feature that doesn't change which load-bearing
  claims the validator enforces. The §10 Claim Classification block
  in PRD-0015 still holds verbatim (C-V1 / C-V2 / C-V4 partial / C-V6
  all converted to Enforced; Half-enforced fallback for C-V4
  unchanged; Out-of-scope set unchanged). The seven Must-Have FRs all
  hold. Only the implementation surface gained a small additional
  command-line mode that simplifies fixture testing and ad-hoc
  adversarial-corpus exercise. **Test seams are a recognized
  programming-discipline category, not a contract change.** Naming
  this distinction up front prevents future "did the implementation
  deviate from the PRD?" reviews from flagging additive ergonomics as
  drift.
- **Implication:** Three concrete moves; one already actionable.
  **First**, the Implementation Reconciliation pattern from Wave 5.1
  should explicitly carve out a **"Test seams and ergonomic additions
  are not deviations"** clause. Implementing PRs may add such
  features without triggering a §10 reconciliation; the change-log
  entry should still name the addition for audit purposes (which this
  PR does), but the addition does not count against PRD-implementation
  congruence. **Second**, future PRDs for structural enforcers should
  consider adding a `--scan-file` (or equivalent direct-content-test)
  mode as a Must-Have FR up front, since (a) every prior wave hit the
  same platform-root constraint, and (b) the test seam is small and
  useful. The pattern is now thrice-evidenced (trust-tier, sensitive-
  paths, skill-content all had the constraint; skill-content is the
  first to solve it with a direct mode). **Third**, the predict-clean
  absorption mechanism (per `feedback-validator-absorption-mechanisms`)
  is now thrice-confirmed across distinct posture choices: Wave 5.3
  (predict-clean strict via OPP-0034), Wave 5.5 (predict-clean via
  WARN-posture-as-graceful-coverage per OPP-0036), Wave 5.2
  (predict-clean strict via BLOCK-posture per PRD-0015). 51 sources
  scanned with zero hits on first run = the prediction held.
- **Confidence:** medium-high. One strong instance (this PR's
  `--scan-file` addition is concrete and traceable). The
  generalizability rests on the same constraint having surfaced
  three times — the platform-root-fixed validator pattern is now
  well-evidenced, and a test seam is the natural resolution. The
  Implementation Reconciliation carve-out is a small documentation
  discipline change; needs at least one more PR's worth of evidence
  before promotion to operating-principle status. Open question: is
  there a *category* of design-time additions that, like test seams,
  are additive-and-ergonomic-only and don't count as §10 deviations?
  Hypothesis: yes — at least `--verbose`/`--quiet` mode additions and
  `--help`-text expansions also fit this category. Watch the next
  Wave 5 implementation PR for additional instances.
- **Severity:** programming-discipline
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (Wave 5.2 implementation; satisfies the cycle-end distillation rule fired by the kernel/base/module.yaml validators-list edit; substantive connection — the observation names a new programming-discipline distinction (test seams as additive non-deviations) that the prior [[§10-prd-claim-classification-block]] observation did not address; together they form a pair: the prior observation formalizes the design-time classification surface, this observation carves out what additions don't disturb that surface)

### Half-enforced is a load-bearing third state of the §10 vocabulary — PRD-0016 ships the first explicit Half-enforced claim, not as an Asserted-only-with-handwave

- **Observation:** PRD-0016 (Wave 5.4 design pass for `management/security-static-analysis`) is the **first PRD to explicitly classify a load-bearing claim as Half-enforced** in its §10 Claim Classification block. C-SAST-S1 ("the harness has machinery for consumers to structurally adopt SAST coverage as a quality gate") is Asserted-only today and becomes Half-enforced after v1 — because the harness provides the opt-in scaffolding, but **enforcement of the actual SAST tool run happens in consumer CI**, which the harness alone cannot guarantee. PRD-0015 (the first PRD authored under §10) shipped only Enforced and Asserted-only classifications. PRD-0016 ships an explicit Half-enforced one, exercising the third leg of the §10 vocabulary for the first time at design pass time.
- **Why it matters:** §10 codified three states (Enforced / Half-enforced / Asserted-only) but the Half-enforced state had only been demonstrated in the operating-principle prose, not in concrete PRD-time application. PRD-0016 demonstrates that the Half-enforced category is not a hedge or a transitional state on the way to Enforced — it is sometimes the **honestly-correct end state** for a load-bearing claim. Opt-in posture modules categorically cannot be fully Enforced by the framework alone; they require consumer-CI cooperation. Without the Half-enforced vocabulary, a PRD author would either (a) overclaim by labeling C-SAST-S1 as Enforced and silently relying on consumer goodwill, or (b) underclaim by labeling it Asserted-only and obscuring the real machinery being added. Half-enforced names the actual epistemic state.
- **Implications:** future PRDs introducing **opt-in management overlay** modules (the eval-gated-testing precedent, this PRD, and any future opt-in posture module) should expect Half-enforced classifications. The §10 PRD template addition recommended in [[§10-prd-claim-classification-block]] should explicitly note that Half-enforced is appropriate for opt-in surfaces where the framework cannot guarantee consumer-side enforcement. Reviewers should not push back on Half-enforced classifications as "incomplete" — they may be the most honest available state.
- **Confidence:** medium-high. One concrete instance (this PRD). Generalizability rests on the structural argument: any opt-in posture surface that depends on consumer-CI cooperation is categorically un-fully-Enforceable by the framework alone, and that pattern recurs across all `management/*` overlay modules. Two prior management overlays exist (`testing-standard`, `eval-gated-testing`) but predate §10 and were never §10-classified; if either were retroactively classified now, both would also yield Half-enforced claims, which would corroborate the pattern.
- **Severity:** programming-discipline
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (Wave 5.4 PRD-0016 design pass; satisfies the cycle-end distillation rule fired by the PRD-0016 addition + the OPP-0035 status-flip edit per PRD-0004; substantive connection — exercises the third leg of the §10 vocabulary that prior [[§10-prd-claim-classification-block]] formalized but that PRD-0015 itself did not exemplify, demonstrating that the Half-enforced category is a load-bearing distinct state, not a hedge)

### Opt-in-module-activation gating is a fourth variant of the predict-clean absorption mechanism — distinct from dogfood-predict-clean

- **Observation:** Wave 5.4 (`validate-sast-coverage.sh` per PRD-0016) introduces a **fourth structural variant** of the predict-clean absorption mechanism documented in [[posture-design-as-third-mechanism]] and [[feedback-validator-absorption-mechanisms]]. Prior predict-clean instances (Wave 5.3 `validate-sensitive-paths.sh`, Wave 5.5 `validate-knowledge-redaction.sh`, Wave 5.2 `validate-skill-content.sh`) all worked by **scanning the harness's own active-module surface and predicting zero hits** — the "predict-clean dogfood scan" shape. Wave 5.4's mechanism is different: the validator's substantive work is **gated on whether the consumer's manifest activates `management/security-static-analysis`**. The harness does not activate the module; the validator's no-op-pass path is what the harness's CI exercises. There is **no dogfood scan** because there is no harness-side artifact to scan. The harness CI is clean by structural gating, not by scan-and-predict.
- **Why it matters:** The taxonomy in [[feedback-validator-absorption-mechanisms]] documented three mechanism families (fix-on-impl, predict-clean, warn-defer-via-posture) and the prior observation [[posture-design-as-third-mechanism]] called out posture as a separate design axis. Wave 5.4 surfaces that **within predict-clean itself there are at least two distinct mechanisms**: (a) **dogfood-predict-clean** — the harness has the active surface, the validator scans it, the prediction is "zero hits" (Waves 5.2/5.3/5.5 shape); (b) **gated-predict-clean** — the harness does NOT have the active surface, the validator detects module-inactivity and short-circuits to exit 0 (Wave 5.4 shape). Both reach "harness CI is clean from day one" but via structurally different machinery. The distinction matters because: (i) gated-predict-clean validators have no historical-state risk at all — there cannot be pre-existing violations because there is no surface to violate; (ii) they don't need an exemption file (`.skill-content-ignore` etc.) because there are no exemptions to grant; (iii) they ship with a categorically simpler test surface (the dogfood test asserts only the inactive-path exit message, not a content scan); (iv) the validator's `--scan-file` test-seam carries the actual content-validation contract, not the manifest path.
- **Implications:** Future opt-in management overlays should expect gated-predict-clean as the default mechanism. The recommendation pattern for module-yaml-bearing PRDs is now: **(1) name the absorption mechanism (likely gated-predict-clean for opt-in overlays); (2) name the §10 disposition (likely Half-enforced for opt-in surfaces per [[half-enforced-is-a-load-bearing-third-state-of-the-section-10-vocabulary]]); (3) adopt `--scan-file` test-seam from day one because the dogfood test alone is structurally insufficient — the substantive content-validation contract lives in test-seam mode**. The three observations form a cluster covering the design contract surface for opt-in posture modules.
- **Confidence:** medium. One concrete instance (Wave 5.4) but a strong structural argument that the pattern recurs. Two prior management overlays exist (`testing-standard`, `eval-gated-testing`) that, if retroactively classified, would both fit the gated-predict-clean shape because they too rely on `validate-required-artifacts` + `validate-companions` and contribute no harness-side content. The `management/eval-gated-testing` PRD-0009 didn't ship a custom validator; Wave 5.4 demonstrates the mechanism even when a custom validator *is* present. The distinction is robust to validator presence/absence.
- **Severity:** programming-discipline
- **Contributed by:** Claude Code (claude-opus-4-7), 2026-05-28 (Wave 5.4 implementation; satisfies the cycle-end distillation rule fired by the kernel `validators:` list edit + the OPP-0035 status flip + the new module.yaml addition per PRD-0004; substantive connection — refines the predict-clean mechanism taxonomy from [[posture-design-as-third-mechanism]] by surfacing a fourth variant; together with [[half-enforced-is-a-load-bearing-third-state-of-the-section-10-vocabulary]] and [[§10-prd-claim-classification-block]] this forms a three-observation cluster covering the design-contract surface for opt-in posture modules)

### Promoting the cross-consumer sub-modules first is the highest-value wedge when partially accepting a multi-sub-module domain OPP

- **Context:** OPP-0013 decomposed healthcare into twelve `domains/healthcare-*` sub-modules, derived subsystem-by-subsystem from OpenEMR (a provider/server-side EHR). A second consumer — Tula, a patient-authorized client — exercised only two of those twelve (`healthcare-fhir` and `healthcare-smart-on-fhir`), and from a *different trust role* (patient-access, `patient/*.read`, patient-as-resource-owner) than OpenEMR's provider-launch role. When OPP-0013 was partially accepted (2026-06-01, PRD-0017), the promoted wedge was exactly those two cross-consumer sub-modules — not the largest subset, not the most "foundational" EHR subset.
- **Observation:** When a multi-sub-module domain OPP is *partially* accepted, the highest-value wedge is the subset exercised by **multiple consumers across distinct roles**, not the biggest or the most upstream subset. The cross-consumer slice is precisely where the generalizable framework questions concentrate — jurisdiction-neutrality (FHIR is international; US Core / IPS / UK / AU are profiles on top) and trust-role modeling (one technology, two trust roles, modeled as a documented axis rather than duplicate modules). Building that slice first ships value to the most consumers AND pressure-tests the reusable pattern on real divergent usage before it is generalized.
- **Implication:** Deep-domain families (healthcare now; finance, logistics, manufacturing, security later) should be promoted wedge-first along the cross-consumer axis. Two reusable primitives surfaced from this wedge and are the first harvest candidates: (1) the **jurisdiction-profile forcing artifact** (a required doc that makes the consumer declare region/profile, with a bias guardrail so no jurisdiction — including the author's own — is the default); (2) **trust-role-as-documented-axis** (model multiple roles of one technology inside one module's required artifact, not as sibling modules). These should be harvested into an operating-principle only after the wedge proves them across a second vertical, per the concrete-first sequencing this initiative adopted.
- **Confidence:** low-medium. One concrete instance (OPP-0013 → PRD-0017). The structural argument generalizes: any deep regulated vertical decomposes into many technology-bounded sub-modules, but only a few are exercised by multiple consumer roles, and those few are where cross-cutting framework decisions must be validated. Corroboration awaits the second vertical (finance or logistics) instantiating the same wedge-first pattern.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-01 (healthcare wedge Phase 1; satisfies the cycle-end distillation rule fired by the OPP-0013 status-flip edit per PRD-0004; substantive connection — captures the discovery technique behind the OPP-0013 partial-promotion decision: promote the cross-consumer / role-spanning subset first, and names the two reusable primitives the wedge surfaces, rather than restating the OPP's content)

### Off-enum status values pass the validator suite but fail documented-vocabulary consistency — normalize to the enum, carry nuance in prose

- **Context:** OPP-0013 was first recorded (PR #90) with `**Status:** partially-accepted` to express that only two of its twelve proposed sub-modules were promoted. All 14 validators passed — **no validator enforces the OPP status enum** (`proposed | exploring | accepted | declined | superseded`, documented in `docs/opportunities/README.md`). The off-enum value was caught only by Copilot's PR review, after merge.
- **Observation:** The validator suite enforces structural and companion rules but **not controlled-vocabulary membership** for metadata fields like `Status`. An invented status value therefore sails through CI green while silently breaking the state-machine vocabulary that humans and any future tooling depend on. The enum lives in the ADR-gated opportunity-capture README; extending it is a governance decision, not an authoring convenience.
- **Implication:** When a record's real state is not cleanly one enum value (e.g., a multi-sub-module OPP only partly promoted), use the nearest documented enum value — here `accepted`, which also satisfies the promotion contract via the referenced PRD-0017 — and express the nuance ("partial promotion: two of twelve sub-modules; the remainder stay proposed within this OPP") in the **Disposition prose**. PRD-0007 already sanctions "partially accepted" as Disposition vocabulary, distinct from the Status enum. Minting a new status value requires an ADR to extend the enum. A lightweight status-enum-membership check would close the gap that let this reach post-merge review.
- **Confidence:** medium. One instance, but the underlying gap (no enum enforcement) is directly verifiable and general to every controlled-vocabulary metadata field in the harness.
- **Severity:** programming-discipline
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-02 (Copilot review remediation on PR #90; satisfies the PRD-0004 distillation rule fired by the OPP-0013 re-edit; substantive connection — generalizes the specific Copilot finding into a reusable lesson about the validator-vs-vocabulary gap, names the within-enum-plus-prose resolution and the ADR path for a genuine enum extension, and pairs with the preceding cross-consumer-wedge observation from the same initiative)

### The adopter-artifact / host-IP attribution boundary is computable from git first-authorship

- **Context:** During a brownfield second-pass onboarding of a fork-held external consumer (a fork held by the harness maintainer, instrumented to explore whether the resulting governance would interest the upstream owner), the intake-authored governance artifacts had been stamped `Owner: @adopter (HostOrg)` — badging the adopter with the *host project's* company identity. HostOrg is the original owner and trademark holder, not the adopter. No validator caught it; the human maintainer did.
- **Observation:** The boundary between "artifacts the adopter created" (theirs to author) and "the host project's original IP" (never to re-attribute) is not a judgment call — it is directly computable from `git log --diff-filter=A` (first-add authorship). In the incident the partition fell *exactly* on first-authorship: every mis-stamped file was first-added by the adopter at intake; every file carrying legitimate host-org references (the original README / OPEN_CORE / TRADEMARK / articles, which state the owner's actual trademark rights correctly) was first-added by the original maintainer.
- **Implication:** Because the boundary is computable, the attribution discipline is a candidate for *tooling*, not merely guidance — a `validate-attribution`-style check could flag adopter-authored files that assert the host org's identity or trademarks, given manifest-declared host-owner / adopter identities. More broadly, brownfield adopters are very often *not* the host project's legal owner (forks, outside contractors, internal platform teams), so "how does an adopter sign artifacts without asserting rights" is a recurring, harness-general question. Filed as OPP-0038 (design deferred pending more adoptions).
- **Confidence:** medium-high on computability (directly verified in one incident; `git` first-authorship is deterministic). Medium on the eventual convention's generalizability — which is why the OPP defers design.
- **Severity:** governance-relevant
- **Contributed by:** @unclenate via Claude Code, 2026-06-02 (consumer-adoption distillation; satisfies the PRD-0004 distillation rule fired by adding [[OPP-0038]]; substantive connection — this observation is the de-identified evidence OPP-0038 cites, and names the computable-from-git-first-authorship mechanism that makes the OPP's proposed `validate-attribution` check feasible)

### Jurisdiction-neutral-core is the correct default design for international-standard domain overlays — not a regional default with a carve-out

- **Context:** `domains/healthcare-fhir` (PRD-0017, Tasks 3–4) governs HL7 FHIR, which is an international standard. When designing the overlay, the question arose: should the module default to US Core (the author's jurisdiction) and treat other profiles as opt-in deviations? Or should it start jurisdiction-agnostic and *force* the consumer to declare theirs via a required artifact?
- **Observation:** The jurisdiction-neutral-core design is categorically correct for any overlay governing an international standard. Defaulting to the author's jurisdiction embeds a regional assumption into a cross-regional standard — every non-US consumer inherits a mismatch silently. The neutral design instead surfaces the jurisdiction question as a *required* consumer decision (a forcing artifact: `docs/healthcare/jurisdiction-profile.md`), ensuring the bias is never invisible. The same logic applies symmetrically to any future overlay for an international standard (DICOM, HL7v2, SNOMED CT, ICD-10, ISO 27001 controls, etc.).
- **Implication:** When authoring overlays for international standards, the default template should be: (1) jurisdiction-neutral core; (2) required `jurisdiction-profile.md` artifact with a bias guardrail in the template; (3) `sensitivePaths` tuned to the standard's PHI/PII surface, not to any jurisdiction's additional requirements. Jurisdiction-specific profiles (US Core, IPS, UK Core, AU Base) belong in optional artifacts or consumer-side extensions, not in the base overlay. Reviewers should push back on domain overlays for international standards that bake in a regional default without an ADR justifying the narrowing.
- **Confidence:** medium. One concrete instance (`healthcare-fhir`). The structural argument extends to any overlay for a published international standard; HL7 FHIR is a clear exemplar because the gap between the standard and its regional profiles is well-documented and the bias risk is high (HIPAA is not GDPR is not UK DSP Toolkit).
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-sonnet-4-6), 2026-06-02 (healthcare wedge Tasks 3–4; satisfies the PRD-0004 distillation rule fired by the new platform/profiles/domains/healthcare-fhir/module.yaml addition; substantive connection — captures the jurisdiction-design decision that distinguishes this overlay from a naive US-Core default, and generalizes it to future international-standard overlays)

### A submodule pin bump silently widens the gap between the harness's recommended CI template and the consumer's adopted validator chain

- **Context:** A fork-held external consumer (a Node/TypeScript agent-skill-pack project) carries the harness as a `.harness` git submodule and wires a fixed list of validator invocations into its own `.github/workflows/`. During a routine pin bump (advancing the submodule pointer by ~28 upstream commits), the upstream range had added six new validators and extended the recommended CI template (`platform/templates/ci/github-actions.yml`) with five new steps (trust-tier, sensitive-paths, skill-content, knowledge-redaction, sast-coverage). The consumer's workflow was unchanged by the bump — it kept invoking only the original six-validator chain.
- **Observation:** A pin bump moves the *trusted commit* but never moves the *invocation list*. After the bump the consumer runs the new harness **code** against its old **call set**, so it silently consumes none of the newly-recommended gates. The drift is invisible at bump time: every validator the consumer *does* call still passes, CI is green, and nothing signals that the recommended template has moved ahead. The bump is correctly classified as routine — a bare gitlink change trips no companion rule and is exactly the "version bump" the distillation trigger set deliberately excludes — yet "routine" masks a real and growing capability gap.
- **Implication:** There is an unclosed drift class between "what the harness recommends" (the CI template) and "what a consumer enforces" (its workflow), and pin bumps *widen* it monotonically. Candidate harness responses: (a) an onboarding/runbook step that diffs the consumer's workflow against `platform/templates/ci/github-actions.yml` after any pin bump and reports newly-recommended-but-unadopted steps; (b) a `validate-ci-currency`-style advisory validator (WARN posture) that a consumer can opt into; (c) a CHANGELOG/release-note convention upstream that flags "new consumer-CI step recommended" so bumps carry an adoption signal. This is design-shaped, not yet specced — an OPP candidate, not a built thing.
- **Confidence:** medium-high. One concrete instance, but the mechanism is structural: any submodule-consuming project pins a commit and hard-codes its own invocation list, so the two surfaces can only be kept in sync by an explicit reconciliation step that does not exist today. The gap is guaranteed to recur on every bump that adds validators.
- **Severity:** governance-relevant
- **Contributed by:** @unclenate via Claude Code, 2026-06-01 (consumer-adoption distillation, not harness-self work; surfaced while bumping an external consumer's `.harness` pin. Logged as an observation rather than forced into the consumer's own docs because the insight is about the *harness's* recommend-vs-adopt seam, not the consumer — and per the cycle-end-distillation anti-pattern guidance, the consumer-side bump was routine and did not itself warrant a consumer observation)

### Forked consumers hit a wrong-base default when opening adoption PRs with `gh pr create`

- **Context:** The same fork-held consumer opens governance PRs (intake, CI wiring, pin bumps) against its own `main`. `gh pr create` with no explicit repo flags repeatedly failed with `GraphQL: No commits between main and <branch>` / `Head sha can't be blank`, despite `git ls-remote` confirming the branch and `main` differed by exactly one real commit.
- **Observation:** Because the consumer repo is a GitHub *fork*, `gh` defaults the PR base to the **upstream parent** repository and compares the parent's `main` against the head branch — a comparison with no shared commits — producing a misleading "no commits between" error that reads like a local-state problem but is actually a base-targeting problem. The fix is to pin both sides explicitly: `gh pr create --repo <owner>/<fork> --base main --head <owner>:<branch>`.
- **Implication:** Brownfield consumers are very often *forks* (the maintainer explores governance on a fork before proposing it upstream — the recurring pattern across the fork-held consumers in this catalog). The harness-onboarding guidance should carry an explicit note: when the consumer repo is a fork, PR-creation tooling needs explicit base/head repo qualification, or contributors will burn time diagnosing a phantom "empty diff." Cheap to document, high-friction to rediscover.
- **Confidence:** high. Reproduced deterministically; root cause is well-understood `gh` fork-default behavior, not project-specific.
- **Severity:** informational
- **Contributed by:** @unclenate via Claude Code, 2026-06-01 (consumer-adoption distillation; tooling-friction note relevant to any fork-held brownfield consumer onboarding the harness)

### The deep-domain primitives (neutral-core + forcing-artifact + bias-guardrail) generalize beyond domains to cross-cutting concerns — privacy-by-design is the first reuse

- **Context:** The deep-industry-domain framework (healthcare wedge) produced three reusable primitives: a **jurisdiction-neutral core**, a **forcing artifact** (`jurisdiction-profile.md` — the consumer must declare their jurisdiction), and a **bias guardrail** (no jurisdiction is the default). `management/privacy-by-design` (Phase 2) reuses all three for a **cross-cutting concern, not a vertical domain**: Cavoukian's 7 principles are the jurisdiction-neutral spine; `privacy-profile.md` is the forcing artifact (the consumer declares their legal regime — GDPR / CCPA / LGPD / …); the bias guardrail is "no legal regime is the default."
- **Observation:** The structural pattern — **a universal/neutral floor + a consumer-declared variant + a guardrail against assuming a default variant** — is not domain-specific. It recurs whenever a concern has an international/neutral core and jurisdictional/contextual variance. Three instances now share it: healthcare (FHIR + jurisdictional profiles), privacy (principles + legal regimes), and — per the construction research brief — AEC (ISO 19650 + national annexes). Privacy is the first instance that is a *cross-cutting management overlay* rather than a `domains/*` vertical, which is the evidence that the primitives are a **general governance pattern**, not a domain convenience.
- **Implication:** When the deep-domain framework is harvested into an operating-principle, scope it as a **general primitive** ("neutral-core + forcing-artifact + bias-guardrail for any concern with a neutral core and contextual variance"), not a domains-only one. The harvest case now rests on 1 built domain (healthcare) + 1 cross-cutting reuse (privacy); the construction vertical will be the confirming 2nd domain. The privacy module also reuses the established opt-in-management-overlay mechanics (module-gated WARN-posture validator, dogfood-deferred so the harness's own CI stays green) — see [[feedback-validator-absorption-mechanisms]].
- **Confidence:** medium. Two implemented instances sharing the structural pattern (healthcare domain + privacy cross-cutting), plus a third designed (construction). The cross-cutting reuse is the load-bearing new evidence.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-03 (privacy-by-design Phase 2 module addition; satisfies the PRD-0004 distillation rule fired by `platform/profiles/management/privacy-by-design/module.yaml`; substantive connection — names the cross-vertical reuse the module embodies and its consequence for scoping the eventual framework harvest as a general governance primitive rather than a domains-only one)

### A deep-domain vertical can be grounded in a standard + research brief alone — the evidence pattern shifts from "observed subsystem boundaries" to "standard-defined concern boundaries"

- **Context:** OPP-0039 designates AEC/construction as the second built deep-domain vertical and promotes a three-module ISO 19650 + openBIM wedge (PRD-0019). Unlike healthcare (OPP-0013), which was grounded in two real consumer codebases — OpenEMR (provider role) and Tula (patient role), each sub-module anchored to an observed code path — AEC has **no brownfield consumer codebase** in hand. The wedge boundary was instead lifted from the structure of the standards themselves (a committed research brief on ISO 19650 parts 1–6, openBIM IFC/BCF/IDS, and ISO 19650-5).
- **Observation:** A deep-domain OPP does not require a consumer codebase to be well-grounded. When a domain is governed by mature, well-partitioned international standards, the standard's own concern boundaries supply the decomposition evidence: ISO 19650 *information management* (CDE/containers/actors), openBIM *exchange* (IFC/IDS/roles), and ISO 19650-5 *security* are distinct, standard-defined concerns that map one-to-one onto modules — exactly as OpenEMR's `src/FHIR/`, `src/FHIR/SMART/`, and `src/Encryption/` did, but derived from the spec rather than the repo. The evidence pattern shifts from "observed subsystem boundaries in a codebase" to "concern boundaries defined by the standard," and the bias risk shifts correspondingly (for AEC, over-documentation of the UK BS EN + Uniclass path rather than US-healthcare assumptions).
- **Implication:** For standards-rich domains where no single consumer codebase exercises the whole surface (AEC, but also likely finance/ISO 20022, logistics/GS1, manufacturing/ISA-95), ground the OPP in the standard's partition and flag the absence of a consumer codebase explicitly as a Risk (refine sensitive-path regexes against a real repo when one onboards). Reviewers should accept standard-derived decomposition as first-class evidence, not a weaker substitute for code-path grounding — but should require the standard-partition rationale to be as concrete as a code-path anchor would be.
- **Confidence:** medium. One instance (AEC/OPP-0039), but it contrasts cleanly with the code-grounded healthcare precedent and the partition logic generalizes to any standard-partitioned domain.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-04 (AEC wedge Phase 1; satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0039-domain-family-aec-decomposed.md`; substantive connection — captures the standard-vs-codebase grounding distinction behind OPP-0039's decomposition and generalizes it to the next standards-rich verticals, rather than restating the OPP's content)

### The AEC wedge is the second domain instance of the deep-domain primitives — it adds a compound forcing artifact and the catalog's first domain × cross-cutting composition

- **Context:** The AEC wedge implementation (PRD-0019, Phase 2) shipped three `domains/aec-*` modules (`aec-iso19650-im` + `aec-openbim-exchange` + `aec-iso19650-5-security`), five `platform/templates/aec/` artifacts, and the `aec-bim-project.yaml` composition. It is the second *built* domain instance of the deep-domain primitives (neutral-core + forcing-artifact + bias-guardrail + trust-role) after healthcare, and the first to compose a domain family with a cross-cutting concern.
- **Observation:** AEC surfaces two enrichments a single domain (healthcare) could not. First, a **compound** forcing artifact: the `jurisdiction-profile.md` is `{National Annex} × {AHJ + code edition} × {classification}` — three axes — versus healthcare's single jurisdiction axis, demonstrating the forcing-artifact primitive scales from one axis to N without changing the bias-guardrail mechanism (default-deny the over-documented path; force an explicit declaration). Second, the catalog's first **domain × cross-cutting composition**: `aec-iso19650-5-security` composes with `management/privacy-by-design` — built-asset sensitivity versus occupant personal-data privacy — documented (in the security README and the `sensitivity-assessment.md` template's reference to the privacy regime) so the two concerns neither overlap nor leave a gap.
- **Implication:** With two shipped domains (healthcare, AEC) plus the privacy cross-cutting, the deep-domain primitives now have three independent reuse instances — the evidence bar the design spec set for promoting them to an operating-principle in the harvest pass. The compound forcing artifact and the documented domain × cross-cutting composition boundary are the two patterns the harvest should generalize beyond their AEC-specific wording; future standards-rich verticals with multi-axis jurisdictions or asset-versus-personal-data tension can copy them directly.
- **Confidence:** medium. Two domain instances plus one cross-cutting instance; the compound-artifact and composition-boundary patterns are concrete and copyable, but their generality is asserted against analog verticals not yet built.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-04 (AEC wedge Phase 2; satisfies the PRD-0004 distillation rule fired by the three new `platform/profiles/domains/aec-*/module.yaml` additions; substantive connection — names the two enrichments the second built domain surfaces over the first, advancing the harvest evidence captured by the preceding standard-vs-codebase observation rather than restating it)

### A declared prerequisite that lives only in reference docs and is preflighted asymmetrically is, in effect, undeclared at the moment it matters

- **Context:** An operator adopting the harness on macOS hit two hard install prerequisites (Bash 3.2 → 4+, and Ruby) only *mid-install*, not at first contact. Investigating, the prerequisites (Bash 4+, Ruby 3.0+, ripgrep, Git `core.symlinks=true`) turned out to be documented — but only in three reference sections an adopter reaches *after* the quickstart, never in the README "Getting Started" flow or at the top of the install path. `install.sh` hard-preflights Bash (clean exit) but surfaces a missing Ruby only as a *late* post-validator follow-up and never preflights ripgrep or git-symlinks at all. And the docs disagree with themselves: the README declares ripgrep a runtime requirement and cross-references it to `submodule-integration.md#prerequisites`, a section that does not list ripgrep.
- **Observation:** A requirement that is technically documented but (a) not surfaced at the point of first contact, (b) preflighted asymmetrically (some deps hard-checked up front, others discovered late or never), and (c) inconsistently cross-referenced is, from the adopter's perspective, *undeclared at the moment it matters*. The failure is platform-independent in shape — the macOS Bash edge is the well-covered case, but the same "discover it when you trip over it" pattern almost certainly applies to the thinner Windows/Linux paths (LTS distros shipping Ruby < 3.0, no ripgrep in base, no WSL stance). This is the install-time instance of the catalog's recurring "declaration without first-contact surfacing / without enforcement" motif.
- **Implication:** Prerequisites should be (1) consolidated into a single cross-platform matrix surfaced at first contact (not only in reference sections), and (2) preflighted *symmetrically and up front* — one `install.sh --preflight`/doctor pass that checks Bash version, Ruby presence *and* version, ripgrep, and git-symlinks, emitting a single actionable report rather than failing piecemeal. Filed as OPP-0040. The internal doc inconsistency (README → a section that omits ripgrep) means this is a correctness defect, not only ergonomics, and a `validate-doc-references`-style check on cross-referenced requirement lists could close the drift class. Composes with the instantiation-boundary preconditions in the onboarding-safety observation (containment + greenfield evidence-gate).
- **Confidence:** high for the specific finding (reproduced by an operator; the doc inconsistency and the asymmetric preflight are concrete and verifiable). Medium for the cross-platform generalization (the macOS case is evidenced; Windows/Linux is inferred from the same doc/preflight structure, not yet operator-confirmed).
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-05 (satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0040-cross-platform-install-prerequisites.md`; substantive connection — generalizes OPP-0040's evidence into the "documented-but-not-at-first-contact = undeclared" pattern rather than restating the record)

### Onboarding validates a consumer's file *content* but never its *location / repository identity* — the highest-consequence install failures are silent and location-dependent

- **Context:** A contextless greenfield consumer (`unclenate.com`, described to the agent only as "a portfolio site for me") was bootstrapped while the working directory was *inside the auto-harness platform repo itself*. The flow produced a valid-looking result that was wrong in two independent ways at once. (1) **Containment:** the consumer became a plain subdirectory with no `.git` of its own, its scaffold was committed into auto-harness's *own* history (two `install.sh`-stock commits), `.gitmodules` gained a `unclenate.com/.harness` entry, and that gitlink pointed at auto-harness's own HEAD — the platform mounted inside itself. (2) **Greenfield over-assertion:** from a one-line description the manifest asserted `node-typescript` + `web-app` as active modules, authored a full `docs/` tree, and re-enabled `required-artifacts` — before any code existed, while its own comments admitted it was inferring ("enforcement deferred until package.json exists"). Every validator passed. The conflation surfaced only when a routine "commit this" was about to push the operator's private website up into the public platform repo; a human caught it.
- **Observation:** The harness's enforcement surface checks the *content and structure* of files a consumer produces (placeholders, required artifacts, companion rules, doc references) but has no check on the two *preconditions* that make onboarding safe: **(a) where am I being run** — is the consumer its own git root, distinct from and not contained by the platform repo? — and **(b) how much do I actually know** — is there evidence (code, `package.json`, an affirmed framework) to justify asserting a stack/architecture module and turning enforcement on, or is this an inference from a sentence? The "conservative module selection" rule that should have caught (b) is *brownfield-shaped*: its notion of evidence is "files present in the repo," which is empty for greenfield, so it fails open rather than routing to discovery. Both failures are silent (content validators pass), location/context-dependent (the same commands are correct one directory up, or with a `package.json` present), and were caught only by an attentive human at a high-consequence moment.
- **Implication:** Onboarding needs a class of guard distinct from the post-hoc content validators — **preconditions checked at the instantiation boundary, before anything is written**: a containment/identity check (refuse to scaffold a consumer inside the platform repo or any unrelated git repo; detection is local and unambiguous — the enclosing root owns `platform/core/kernel/` + a `project.id: development-harness-framework` manifest) and an evidence-gate that makes contextless greenfield *default to discovery* (`new-product-discovery` / `interview-driven`) rather than a guessed enforcement-on composition, keeping intent-only modules out of the active set and `required-artifacts` disabled until evidence lands. This is the same "declaration/inference without enforcement, surfaced only by a human" motif the catalog keeps hitting (cf. OPP-0025 silent submodule failures; OPP-0040 late-surfaced prerequisites; OPP-0038 attribution badging) — but applied to the *act of instantiation* rather than to artifacts after the fact. Filed as OPP-0041 (containment safety, general) and OPP-0042 (greenfield conservatism, specific); both compose with OPP-0040's proposed up-front preflight.
- **Confidence:** high for the containment failure (reproduced; detection signal is concrete and local; consequence is a private-into-public exposure, not cosmetic). Medium for the generalization that *every* contextless greenfield over-asserts — one strong instance, but the brownfield-shaped-evidence mechanism behind it is structural, not incidental.
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-05 (satisfies the PRD-0004 distillation rule fired by the two new OPPs `docs/opportunities/OPP-0041-onboarding-containment-safety.md` and `OPP-0042-greenfield-onboarding-conservatism.md`; substantive connection — generalizes the two OPPs into one learning, that onboarding lacks instantiation-boundary preconditions distinct from its content validators, rather than restating either record)

### Friction-vs-safety is mostly a false tradeoff for boundary guards — the cost lives in happy-path checks and environment-altering actions, not in preconditions that fire only on the mistake path

- **Context:** Implementing PRD-0020 (OPP-0040 + OPP-0041 bootstrap hardening), the maintainer framed the work as "balance friction against safety and security — we don't want adoption friction." Three new safety behaviors were added to `install.sh`: two instantiation-boundary guards (refuse to bootstrap inside the platform repo / nested in another git repo) and a dependency preflight, plus an opt-in dependency auto-installer.
- **Observation:** The three behaviors do not carry equal friction, and the difference is structural. (1) **Boundary guards fire only on the mistake path** — a real adopter is never inside the platform repo and rarely nested, so a hard-fail-by-default guard with a narrow escape hatch (`--inside-platform` / `--allow-nested`) costs the happy path *nothing*; the friction lands only on the rare intentional case, which is exactly where a deliberate flag belongs. (2) **A preflight that fires on every run** has real but small friction, minimized by reporting all gaps at once with copy-paste fixes rather than failing piecemeal. (3) **Environment-altering actions (auto-installing system packages) are the genuine tradeoff** — Tier 4 by the kernel's own model, with real hazards (sudo, wrong package manager, CI, and the fact that a system Ruby shadows a package-manager Ruby so the "fix" is unreliable) — so they must be opt-in, never the silent default. The reflexive "any new check adds adoption friction" intuition conflates these three classes.
- **Implication:** When hardening onboarding (or any entry point), classify each proposed safeguard before choosing its default: **boundary precondition → hard-fail by default + explicit escape hatch** (near-zero happy-path cost); **happy-path check → keep, but consolidate and make output actionable**; **environment-altering action → opt-in, never default, and decline the parts that can't be done reliably** (here: guide to a version manager for Ruby rather than auto-installing it). This classification is the concrete tool for "balance friction vs safety" — friction is not a single dial. The dogfood machine reproduced the consumer problem (Ruby 2.6.10, no `rg`), confirming the preflight earns its keep.
- **Confidence:** medium-high. One implementation, but the three-class distinction is concrete, was applied per-behavior in PRD-0020, and generalizes to any guard-vs-check-vs-action decision.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-06 (satisfies the PRD-0004 distillation rule fired by the OPP-0040/OPP-0041 `accepted` status flips and PRD-0020; substantive connection — extracts the friction-classification principle the implementation embodies, advancing the preceding instantiation-boundary observation rather than restating it)

### An evidence-based rule needs an evidence model that fits the lifecycle stage — "conservative selection" was brownfield-shaped and so failed open on greenfield

- **Context:** Implementing PRD-0021 (OPP-0042). The `harness-onboarding` skill already had strong-sounding guardrails — "Evidence only," "UNKNOWN when uncertain," "Conservative module selection (omit when ambiguous)." Yet from a one-line greenfield prompt ("a portfolio site for me") it asserted `node-typescript` + `web-app` as active modules and re-enabled `required-artifacts`. The guardrails did not fire.
- **Observation:** The rules were sound but their *evidence model* was implicitly brownfield: "evidence" meant "files present in the repo." On a greenfield repo there are no files, so "omit when evidence is ambiguous" had nothing to act on — and the only available signal, the operator's verbal description of intent, got silently promoted to evidence. A conservative rule keyed on the wrong evidence model doesn't just weaken; it **fails open** in the lifecycle stage it wasn't shaped for. The fix is not a stricter rule but a stage-aware one: name greenfield as a distinct mode, declare that a description is *intent, not evidence*, and invert the default (assert almost nothing until code lands). This rhymes with the OPP-0040 "documented-but-not-at-first-contact = undeclared" finding — both are cases where a control was technically present but mis-scoped to the situation it needed to cover.
- **Implication:** When a governance rule depends on "evidence," state explicitly *what counts as evidence and at which lifecycle stage*. Audit existing evidence-based rules for stages they silently don't cover (greenfield, pre-code, doc-only, archived). A rule that is correct for the common stage but fails open elsewhere is more dangerous than a visibly absent rule, because it reads as covered. Prefer asking 2–3 scoping questions over inferring from a description when evidence is structurally unavailable.
- **Confidence:** medium-high. One concrete instance (the greenfield over-assertion), but the failure mode (evidence-based rule + wrong evidence model = fails open) is general and already has a sibling (OPP-0040).
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-07 (satisfies the PRD-0004 distillation rule fired by the OPP-0042 `accepted` status flip and PRD-0021; substantive connection — generalizes why the skill's existing conservative-selection rule failed on greenfield into a reusable "evidence model must fit the lifecycle stage" principle, rather than restating the OPP)

### A deep-domain vertical can be anchored on a real operator tool — producing a single family-wide forcing artifact and a tool-entry / catalog-module dogfood split

- **Context:** OPP-0043 designates Cybersecurity as the third built deep-domain vertical and promotes a single-module OSINT wedge (`domains/cybersec-osint`, PRD-0022). Healthcare (OPP-0013) was grounded in two consumer codebases; AEC (OPP-0039) in a standard + research brief. Cybersecurity is grounded differently again — in a standard-shaped discipline (MITRE ATT&CK + PTES) **anchored on a real tool the maintainer operates** (Maltego, which has an MCP server and a skill).
- **Observation:** A real operator tool can be the concrete anchor for a deep-domain vertical, and doing so surfaces two patterns the first two domains could not. First, a **single family-wide forcing artifact**: `engagement-charter.md` (PTES pre-engagement — authorization, scope/RoE, lawful basis, dual-use posture, intelligence handling) is shared across `cybersec-osint` and the not-yet-built `cybersec-red`/`cybersec-blue` siblings, versus healthcare/AEC where each module carried its own artifact — the forcing-artifact primitive scales from per-module to per-family without changing the bias-guardrail mechanism (here, default-deny un-authorized activity / scope creep). Second, a **tool-entry / catalog-module dogfood split**: the Maltego `TOOLS.md` entry is dogfooded (live usage, with a default-deny stop-condition), while the `cybersec-osint` module stays catalog-only (predict-clean) — the tool half is real, the module half is composable-but-unactivated.
- **Implication:** With healthcare and AEC already meeting the harvest precondition, Cybersecurity adds two generalizable patterns for the eventual operating-principle: (1) a forcing artifact can be scoped per-family (not just per-module) when sibling modules share an authorization/scope spine, and (2) a vertical anchored on an operator tool naturally splits into a dogfooded tool surface plus a catalog module, which keeps the harness's own CI predict-clean while still exercising the tool in practice. Future tool-anchored verticals (e.g., other investigation/observability platforms) can copy both. The harvest remains a separate, maintainer-gated cycle. See [[project-deep-industry-domains]] and [[project-maltego-osint]].
- **Confidence:** medium. One instance (Cybersecurity/OPP-0043), but it contrasts cleanly with both prior grounding patterns (code-grounded healthcare, standard-grounded AEC) and the family-wide-artifact + dogfood-split patterns are concrete and copyable.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-05 (Cybersecurity wedge Phase 1; satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0043-domain-family-cybersecurity-decomposed.md`; substantive connection — names the tool-anchored grounding pattern and the per-family forcing artifact the third domain surfaces over the first two, advancing the harvest evidence rather than restating the OPP)

### A twin-governance overlay generalizes the deep-domain primitives to a second cross-cutting discipline, and needs a dual-spine (interoperability + values) anchor to govern model→operational transformation

- **Context:** OPP-0044 / ADR-0019 / PRD-0023 establish `management/digital-twin` as a default-off cross-cutting overlay for projects that model real-world systems and run scenarios. It follows `privacy-by-design` as the second *discipline* overlay (not an industry vertical) built on the neutral-core + forcing-artifact + bias-guardrail primitives proven in healthcare, AEC, and cybersec.
- **Observation:** Two patterns surface that the industry verticals could not. First, the primitives generalize to a **second cross-cutting concern**: the forcing artifact (`twin-profile.md`) makes the consumer declare a maturity level the way `privacy-profile` declares a regime, and the bias guardrail (default-deny overclaiming) mirrors the no-US-default guardrail — evidence that the deep-domain primitives are not domain-specific. Second, a credible twin overlay needs a **dual-spine anchor**: an interoperability / digital-thread spine (ISO 23247, ISO 10303 STEP/AP242, QIF, Asset Administration Shell, DTDL, W3C WoT) that makes a planning model *transformable* into an operational twin, AND a governance-values spine (the Gemini Principles) that governs publication and trust — and the two interlock (Gemini "Federation" requires the standard connected environment the interoperability spine provides). The placement question also exposed a latent **epistemic-discipline** category (governing the model↔reality gap) shared with `eval-gated-testing`, staged in ADR-0019 rather than minted (concrete-first).
- **Implication:** The harvest now has a second cross-cutting data point: the operating-principle generalization should read "neutral-core + forcing-artifact + bias-guardrail works for industry domains (×3) AND discipline overlays (×2)." Future tool/standards-anchored overlays can copy the dual-spine pattern (a technical-conformance spine + a values spine that interlock). The epistemic-discipline category is a deferred taxonomy-harvest triggered by a third instance. See [[project-deep-industry-domains]] and [[project-digital-twin-overlay]].
- **Confidence:** medium. One overlay instance (digital-twin), but it contrasts cleanly with the privacy overlay and the three industry verticals, and the dual-spine + maturity-gated patterns are concrete and copyable.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-10 (Digital Twin overlay Phase 1; satisfies the PRD-0004 distillation rule fired by the new OPP-0044 and ADR-0019; substantive connection — names the second-cross-cutting-overlay generalization and the dual-spine anchor the digital-twin overlay surfaces over the prior four, advancing the harvest evidence rather than restating the OPP)

### A maturity-gated management overlay can ship catalog-only/predict-clean with module-gated WARN validators, and the dual-spine anchor is now concrete in templates

- **Context:** PRD-0023 Phase 2 implements the `management/digital-twin` overlay — module, 10 templates, two Half-enforced WARN validators (`validate-twin-profile.sh`, `validate-scenario-manifest.sh`), skill, sample composition, discoverability, and count propagation — as a single catalog-only PR on the harness itself.
- **Observation:** Three Phase-2 patterns confirm and extend the Phase-1 design. First, the **catalog-only/predict-clean ship path** works: the overlay is not in `harness.manifest.yaml`, so the two new validators are module-gated and no-op on the harness's own CI — the same predict-clean posture used by `privacy-by-design` and `security-static-analysis`. Second, the **dual-spine anchor is now concrete in templates**: `twin-profile.md` requires the consumer to list interoperability standards (ISO 23247, ISO/IEC 30173, Asset Administration Shell, DTDL, W3C WoT, ISO 10303 STEP/AP242, QIF) at a declared status (published vs emerging), and to state which Gemini Principles apply — the dual-spine is not an abstraction but a structured declaration consumers fill in. Third, the **maturity-gated artifact model** is enforced at the template + validator layer (the validator checks profile presence and conformance; depth-by-maturity is Asserted-only in v1, governed by the bias-guardrail in `overview.md`), matching the PRD-0023 §10 claim classification.
- **Implication:** Future discipline overlays can follow the same three-phase pattern: design (OPP + ADR + PRD), catalog-only implementation (module + templates + validators + skill, no manifest entry, predict-clean), activation (opt-in by consumers). The predict-clean gate keeps the harness's own CI green while making the overlay immediately composable. The dual-spine pattern (technical-conformance spine + values spine) is now reproducible: other overlays that govern model↔reality gaps, publication trust, or federated data can adopt the same template structure.
- **Confidence:** medium-high. One complete implementation cycle (design + catalog-only impl), but the predict-clean + module-gated WARN posture is directly evidenced by CI passing with both new validators installed, and the dual-spine concreteness is evidenced by the 10 templates on disk.
- **Severity:** architecture
- **Contributed by:** Claude Code (claude-sonnet-4-6), 2026-06-10 (Digital Twin overlay Phase 2; satisfies the PRD-0004 distillation rule fired by the new `platform/profiles/management/digital-twin/module.yaml`; substantive connection — captures the catalog-only/predict-clean ship path, the dual-spine concreteness, and the maturity-gated validator posture as reproducible patterns for future discipline overlays, advancing the Phase-1 observation rather than restating it)

### A module's WARN sensitivePaths must be self-covered by its own VALIDATE triggerPaths, not by another active module's ambient cross-coverage

- **Context:** `privacy-by-design` declared `^auth/`, `^src/.*user`, and `tracking` in `sensitivePaths` (the advisory WARN layer) but omitted them from its own `companionRules.triggerPaths` (the enforced VALIDATE layer). `validate-sensitive-paths.sh` (OPP-0034 / ADR-0017, Wave 5.3) asserts every sensitivePath is overlapped by *some active module's* triggerPath — so the module passed only when another co-active module happened to cross-cover those paths, and a project activating `privacy-by-design` in isolation failed the validator with exit 1 on all three patterns.
- **Observation:** A module that declares a sensitive path but does not enforce it in its own companion rule has a **silent cross-module dependency**: its correctness depends on the ambient set of co-active modules, not on itself. Because the overlap validator is satisfied by *any* covering triggerPath, the gap is masked whenever a sibling module (a node/auth/data module) incidentally covers the same path — and only surfaces for the single-module consumer. This is the module-level analogue of the count-drift class: a guarantee that *reads* as present (the path is listed under sensitivePaths) but is only *enforced* where some other check happens to reach it. The dogfood manifest, with many modules co-active, is exactly the configuration that hides it. The fix co-locates declaration and enforcement — a module that owns a concern enforces its own sensitivePaths through its own triggerPaths, so it is self-sufficient regardless of what else is active (sibling `healthcare-smart-on-fhir` already self-enforces `^auth/`).
- **Implication:** When a module declares `sensitivePaths`, audit that each pattern is overlapped by *that same module's* `companionRules.triggerPaths`, not merely by some other active module — treat overlap-by-another-module as a latent failure (green in the multi-module dogfood, red for the isolated consumer). A regression fixture asserting `privacy-by-design` is self-covered when activated alone would prevent re-divergence of this class. This generalizes to any "declared in layer A, enforced in layer B" split: the two layers must be internally consistent within the unit that owns them, never made whole by ambient context.
- **Confidence:** medium. One instance (privacy-by-design), but the failure mode (overlap satisfied by ambient modules masks a module's own enforcement gap) is general to the overlap-based sensitive-paths validator and has a clean sibling counter-example (`healthcare-smart-on-fhir` self-enforces `^auth/`).
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-10 (satisfies the PRD-0004 distillation rule fired by the modified `platform/profiles/management/privacy-by-design/module.yaml`; substantive connection — extracts the self-coverage principle from the triggerPath fix rather than restating it, and names the ambient-cross-coverage masking failure mode for any future module that declares sensitivePaths)

### A catalog-wide `sensitivePaths` audit generalizes the PR #114 self-coverage fix — every module must enforce its own declared sensitive surface

- **Context:** Issue #88. `validate-sensitive-paths` (OPP-0034/ADR-0017) requires every active `sensitivePath` to overlap an active companion `triggerPath`. Eight of 13 shipped compositions failed across seven modules (digital-twin, node-typescript, testing-standard, web3, self-hosted-oss, healthcare-fhir, healthcare-smart-on-fhir) — each declared sensitive paths it never enforced. This is the catalog-wide form of the single-module gap PR #114 fixed for privacy-by-design.
- **Observation:** `sensitivePaths` was being used for two superficially-similar purposes — path-prefix markers (`^tsconfig\.`, `^data/`) that genuinely warrant companion-backed review, and unanchored content-keyword markers (`patient`, `oauth`) that read as "flag files mentioning this term." The overlap invariant is coherent only for the former. The fix that preserves the validator's doctrine without a schema or validator change is **self-coverage**: fold each orphan into its own module's companion rule. The content-keyword cases resolve the same way because the modules that declared them (healthcare, SMART-on-FHIR) are opt-in domains whose purpose IS heightened PHI/auth governance — so "touching a PHI/auth surface requires a risk-register/ADR" is the intended contract, not over-enforcement. One genuinely-miscategorized marker (`^CHANGELOG`) was removed rather than enforced (the changelog is itself the audit record).
- **Implication:** When auditing a cross-cutting structural validator, the failure set is a map of where a declared-but-unenforced policy accreted. Resolve by making the declaring unit self-sufficient (declare-layer ⊆ enforce-layer within the module), not by relaxing the validator — relaxation reopens the gap the validator exists to close. Gate the class by running the validator over the project's own example compositions in CI, so the examples can't silently re-accrete the gap.
- **Confidence:** medium-high. Seven modules across four module types (stack, management, domain, delivery) resolved by one mechanism; the validator's dogfood run and the per-composition run are the evidence.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-10 (satisfies the PRD-0004 distillation rule fired by the seven modified `platform/profiles/**/module.yaml`; substantive connection — generalizes the PR #114 single-module self-coverage observation into a catalog-wide audit principle and the "gate-examples-in-CI" prevention, rather than restating the issue)

### A deep-domain vertical can govern a *seam between two other domains* via a cross-family module dependency — composition has three shapes, not one

- **Context:** OPP-0045 / PRD-0024 (geospatial wedge, the fourth deep-domain vertical). Every prior catalog composition was either an intra-family dependency (substrate → access layer, e.g. `smart-on-fhir → fhir`, `openbim-exchange → iso19650-im`) or a domain × cross-cutting overlay (compose-with, e.g. AEC × privacy, cybersec × privacy). The geospatial `geospatial-bim-georeference` module instead declares `dependsOn` a module in a *different domain family* (`aec-openbim-exchange`) to govern the BIM↔GIS georeferencing seam — the catalog's first cross-family dependency.
- **Observation:** The seam between two mature domains is itself governable, and the harness already has the mechanism — a plain cross-family `dependsOn` edge — with no new primitive. The bridge's required artifact (`georeference-map.md`) is meaningful only because both sides exist, so the dependency makes that precondition *structural* (module-graph-enforced) rather than documentary. This is categorically distinct from compose-with (the AEC security ↔ privacy boundary): a bridge module is *incoherent* without its dependency, so a hard edge is correct; sensitivity is genuinely optional, so it stays compose-with. The decision rule between them is necessity, not convention.
- **Implication:** The deep-domain framework harvest must generalize composition into a **three-shape taxonomy**, not a single "modules compose" story: (a) intra-family dependency, (b) domain × cross-cutting overlay (optional, compose-with), and (c) cross-family bridge dependency (mandatory, governs a seam). A second, orthogonal enrichment from the same wedge: the geospatial forcing artifact (a CRS) is the first jurisdiction-profile instance bound to *time* (datum epoch / dynamic reference frames) as well as place — the harvest's generalized forcing-artifact pattern needs a temporal axis that legal-regime and national-annex instances never exercised.
- **Confidence:** medium-high. The cross-family edge is a concrete new structural case that `validate-module-graph` must resolve; the three-shape taxonomy is grounded in four shipped/designed verticals (healthcare, AEC, cybersec, geospatial) plus two cross-cutting overlays.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-13 (satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0045-domain-family-geospatial-decomposed.md`; substantive connection — generalizes the harness composition model into a three-shape taxonomy and surfaces the temporal forcing-artifact axis, both direct harvest inputs, rather than restating the OPP)

### The first cross-family `dependsOn` shipped with zero validator changes — a "bridge module" is a pure composition of existing primitives

- **Context:** PRD-0024 implementation (geospatial wedge Phase 2). `geospatial-bim-georeference` is the catalog's first module to `dependsOn` a module in a *different* domain family (`aec-openbim-exchange`). The design PR predicted this would need no new primitive; this is the implementation-level confirmation.
- **Observation:** The cross-family edge resolved cleanly in `validate-module-graph` with no validator change, no schema change, and no new module type — the harness's `dependsOn` mechanism was already family-agnostic (it resolves by module id, not by family). The transitive closure (`geospatial-bim-georeference → aec-openbim-exchange → aec-iso19650-im → kernel/base`) and the 4-way composition validated on the first correct build. A "bridge module" is therefore not a new kind of thing — it is an ordinary domain module whose required artifact (`georeference-map.md`) is meaningful only because both dependency sides exist.
- **Implication:** The deep-domain framework can treat seam-governance as a near-zero-cost composition: any future seam between two shipped domains (health-data × geospatial for epidemiology, finance × geospatial for property risk) is a single new bridge module with a hard cross-family `dependsOn` and no harness change. Secondary process note: the copy-exact plan referenced a non-existent validator (`validate-header-hygiene.sh`); the implementer caught it by *running* the gate, reaffirming that for copy-exact governance builds the residual failure mode is a stale plan reference caught by the validator-as-test, not a content error caught by per-task review.
- **Confidence:** high. The build shipped catalog-only / predict-clean with all 17 validators green; the cross-family edge is on disk and resolved.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-14 (satisfies the PRD-0004 distillation rule fired by the three new `platform/profiles/domains/geospatial-*/module.yaml` manifests; substantive connection — the implementation-level confirmation that cross-family composition needs no new primitive, plus the copy-exact plan-defect failure-mode note, rather than restating the modules)

### The work-package lane is the multi-agent analog of the module declare-then-enforce contract; the shared-observations ledger is already an emergent cross-agent memory bus

- **Context:** OPP-0046 triages two field reports (#121 from Codex, #122 a multi-agent observation) from live parallel cycles — Claude planning, Codex + Gemini executing in isolated git worktrees (a multi-agent planning project, `a municipal-web project`). The recurring failure was reconciling a *prose* work-package boundary against acceptance criteria, named symbol locations, worktree setup, and per-tool defaults.
- **Observation:** Two harness primitives already cover the conceptual ground, which is why this is "harden an emergent pattern," not "invent a framework." (1) The proposed WP lane contract (`allowedFiles` + `requiredChecks` + lint-the-diff) is structurally identical to the module contract (`sensitivePaths` + `companionRules` + `validate-companions`): declare a boundary, then mechanically check work against it; the conflict protocol ("a symbol outside `allowedFiles` → stop and report") is a trust-tier stop-and-report on scope. (2) Issue #122 is direct field evidence that `shared-observations.md` (ADR-0002) already functions as a cross-agent memory bus — one agent logged a constraint, the next dispatch injected it as a hard prompt constraint. The ask is not to build the bus but to make it machine-checkable at the WP boundary and auto-injected into the planner's context.
- **Implication:** When a multi-agent-execution gap surfaces, first map it onto the harness's existing declare-then-enforce + structured-observations primitives before proposing new machinery — the new surface is usually a *re-targeting* of an existing contract (here, from "module ⊆ catalog" to "agent ⊆ work-package lane"). The follow-on wedge should harvest the lane schema from real lane specs (concrete-first), and the platform must ship the *mechanism* (lane schema, lint, memory-bus load) — never a specific project's learning (e.g. the symlink-`node_modules` rule belongs in the consumer's ledger, not the catalog).
- **Confidence:** medium-high. Two independent, high-confidence-marked field reports with concrete failures; the memory-bus primitive is already proven end-to-end.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-15 (satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0046-parallel-multi-agent-work-package-lane-contract.md`; substantive connection — maps the multi-agent coordination gap onto the existing declare-then-enforce + shared-observations primitives and the concrete-first wedge discipline, rather than restating the issues)

### Delivery cost is a new governance *axis* (economics), and it attaches to the same unit OPP-0046 defines — lane = scope contract, cost record = economic contract

- **Context:** OPP-0047 captures the token-cost-of-delivery as governance evidence for build-vs-buy, raised 2026-06-15. The harness governs quality/safety (trust tiers, sensitive paths) and, via OPP-0029, *runtime* observability — but never the cost of *producing* a unit of code, which agentic delivery makes directly observable (every dispatch emits token usage; the workflow runtime exposes a spend budget).
- **Observation:** Two things make this harness-native rather than a bolt-on. (1) It holds the same "govern the contract, not the extraction" boundary as OPP-0046's memory-bus: the harness owns the delivery-cost record schema + a cite-the-evidence rule on build-vs-buy decisions, while the runtime/CI emits the tokens. (2) It attaches to the *same unit* OPP-0046 defines — the work-package lane is the scope contract, the delivery-cost record is the economic contract; together they are one governance object (the lane simply gains a `tokenBudget`). The external landscape confirms the gap is real: the OTel GenAI semconv standardizes token *counts* but not dollar cost, and every cost-observability tool (Langfuse, LangSmith, Helicone, AgentOps) attributes per call/session — none to a unit of software delivery.
- **Implication:** A new governance *axis* (economics) is being added beside quality/safety. Its design must separate durable metrics (token counts) from volatile derived ones (a dated USD estimate) and be caching-aware (prompt caching dominates agentic-delivery cost; naive fresh-input sums overstate 5–10×). General pattern for future axes: when a new measurable dimension appears, first check whether it attaches to an *existing* governance unit (here, OPP-0046's lane) before inventing a parallel structure — co-locating scope and economics on one unit is cheaper to govern than two separate objects.
- **Confidence:** medium-high. The cost signal is already emitted in-repo; the landscape gap is web-confirmed; the composition with OPP-0046 is concrete.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-15 (satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0047-delivery-cost-unit-economics-governance.md`; substantive connection — names delivery-cost as a new economics governance axis, the govern-the-contract-not-the-extraction boundary, and the lane=scope / cost=economics co-location with OPP-0046, rather than restating the OPP)

### OPP/PRD status is un-validated prose that silently drifts after every implementation wave — the flip belongs in the implementing-PR checklist, and this is the live evidence for a backlog-review cadence

- **Context:** A 2026-06-15 backlog retrospective (four independent agents — Claude's three-agent run, Codex, Gemini, AntiGravity — plus the controller) found eight records whose capability had shipped but whose status still read proposed/exploring: OPP-0006/0033/0034/0036/0037/0045 and PRD-0006/PRD-0015. Root cause: Wave 5 shipped five sibling validators/principles in one burst (PRs #76–#84) and only OPP-0035 was flipped; the later digital-twin and geospatial work repeated the omission.
- **Observation:** `validate-list-completeness` enforces that every OPP/PRD is *indexed*, but nothing enforces that its *status* matches reality — status is prose, not a validated field (the non-validator-consistency class). So it drifts monotonically: every implementing PR that ships a capability but forgets to flip its source OPP/PRD adds one more stale record, invisible until a manual audit. The reconciliation itself was drafted by a multi-agent teammate (AntiGravity) that declared "validation passed" but left it CI-fatal — six modified OPP files with no distillation satisfier — the same "acted on a local check, declared done" failure mode the cadence would catch.
- **Implication:** Two fixes, one tactical and one structural. Tactical: add "flip the source OPP/PRD status to accepted (or *partial promotion*) once its acceptance criteria are met" to the implementing-PR checklist, so the flip ships *with* the capability rather than in a later sweep. Structural: this retrospective is itself the evidence for a backlog-review cadence (OPP-0032) — the harness already runs a weekly `doc-watch` for documentation drift but has no equivalent for backlog drift (stale status, promotable OPPs, deferred siblings). A status that can drift unseen for a month argues for either a `validate-opp-status`-style check or a scheduled review, not just discipline.
- **Confidence:** high. Eight stale records, found by four independent agents converging; the drift mechanism (status is un-validated prose) is structural, not incidental.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-15 (satisfies the PRD-0004 distillation rule fired by the six modified OPP files in the hygiene reconciliation; substantive connection — names the structural drift mechanism and the tactical + structural fixes, including the self-evidence for OPP-0032's cadence, rather than restating the status changes)

### Two tightly-coupled OPPs promote best as one module with staged phases — "combine the home, sequence the depth"

- **Context:** PRD-0025 promotes OPP-0046 (the work-package lane = scope contract). Its sibling OPP-0047 (delivery-cost = economic contract) composes so tightly that the four-agent backlog retrospective split on how to promote them: combine into one module (Gemini, AntiGravity) vs. sequence two PRDs (Codex, the controller). The lane is the *unit of delivery*; the cost record attaches to that *same* unit.
- **Observation:** Neither pure position was right — the synthesis was. When two OPPs share a governance *object* (here, the work-package), the cheapest-to-govern shape is **one module that is the single home for the object, with the contracts staged as phases**: v1 the scope contract (lane), v2 the economic contract (token budget + cost record). The alternatives are worse — two modules split one object across two homes; two unrelated PRDs lose the composition. PRD-0025 is the single home; OPP-0047 becomes its deferred v2 phase, not a separate module.
- **Implication:** The "combine vs. sequence" question that recurs whenever coupled OPPs come up has a default answer — **combine the home (one module), sequence the depth (phases)** — gated by one test: do the OPPs attach contracts to the *same* governance unit? If yes, co-locate; if they govern *different* units that merely interact, keep them separate and compose. Promoting this way also let the status-flip discipline distilled minutes earlier apply immediately (OPP-0046 → accepted in the same PR that promoted it).
- **Confidence:** medium-high. One worked case (lane + cost), but it resolved a genuine four-agent split and the shares-a-governance-object test generalizes.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-15 (satisfies the PRD-0004 distillation rule fired by the modified `docs/opportunities/OPP-0046-...md` during its promotion; substantive connection — names the combine-the-home / sequence-the-depth resolution and its shares-a-governance-object test, rather than restating PRD-0025)

### A do-not-publish boundary enforced only by agent memory is a latent leak in a shared-identity multi-agent workspace — mark the file, don't rely on the discipline

- **Context:** auto-harness is a public repo that parks an untracked 716-line private design seed brief under `docs/superpowers/specs/`. The standing "do not publish" decision (it names several private/client projects) is enforced by nothing machine-checkable: the path is excluded from the placeholder validator (`.placeholder-ignore`) **and** markdownlint, `validate-knowledge-redaction.sh` (OPP-0036) scans only the two knowledge files against a hardcoded denylist that omits those names, and the redaction check is WARN-only and PR-diff-only. A single `git add -A` from any of the three agents that commit under the same git identity here (Claude, Codex, Gemini) would publish it tripping zero CI guardrails. Surfaced again during the 2026-06-17 GitBook pass, which had to be careful not to stage the file. Filed as OPP-0048.
- **Observation:** The cheapest robust fix is not a bigger name denylist — a denylist of private names cannot live as literals in a tracked public file without itself leaking them. It is a **file-level publication-boundary marker**: a `do-not-publish: true` frontmatter plus a *blocking* validator that fails if a marked file becomes tracked (`marker present AND file in git ls-files`). That mechanism needs no name corpus, attaches the intent to the artifact, and generalizes to any parked export. The content-denylist extension (configurable, wider scope) becomes a defense-in-depth second layer, not the primary control. This is the inverse of `requiredArtifacts` — a must-NOT-be-tracked assertion — and the same declare-then-enforce shape the harness already runs for module scope.
- **Implication:** When a safety property is currently held by "the agent will remember," and the workspace has ≥2 agents sharing one git identity, treat that property as unenforced and design a machine check. Prefer prevention timing (pre-commit hook) over detection timing (CI on PR), because a public-remote leak is irreversible the moment it is pushed — CI catches it only after exposure. The marker-and-block pattern is reusable for any "this artifact must never be published" case, including the `management/digital-twin` overlay's public/private publication boundaries.
- **Confidence:** high. The gap is concrete and live (the file is parked in the working tree now), the exclusion stack is verified, and the shared-identity multi-agent condition is the documented norm for this repo.
- **Severity:** security
- **Contributed by:** Claude Code (claude-opus-4-8), 2026-06-17 (satisfies the PRD-0004 distillation rule fired by the new `docs/opportunities/OPP-0048-redaction-scope-and-publication-boundary-hardening.md`; substantive connection — names the mark-the-file-don't-trust-the-discipline principle, the denylist-can't-be-public tension, and the prevention-over-detection timing, rather than restating the OPP)

### Absolute file:/// URLs in markdown links break local document validation

- **Context:** In a consumer project's sibling draft worktree, when using clickable local `file:///` paths inside `docs/README.md` or a draft ADR, the `validate-doc-references.sh` validator failed to parse them as an external protocol, appending each as a relative link and erroring out.
- **Observation:** Validators that scan for link integrity must explicitly filter out local/clickable absolute protocols (e.g. `file://`, `vscode://`, `cursor://`) to allow in-IDE rich navigation without breaking CI loops.
- **Implication:** Update the regex protocol filtering inside `validate-doc-references.sh` in the platform codebase to treat `file://` as a skipped/external protocol.
- **Confidence:** high
- **Severity:** process
- **Contributed by:** Antigravity (Gemini 3.5 Flash), 2026-07-08

### Empty submodules in sibling git worktrees break platform path validation

- **Context:** Running validators in a sibling git worktree (created via `git worktree add ../draft-worktree` to isolate draft contract edits from the active distillation branch) triggers document reference failures pointing into `.harness/` because worktrees do not clone submodules by default, leaving the `.harness/` directory empty.
- **Observation:** When a repository adopts a submodule-hosted harness, any parallel git worktree will have empty submodule folders, causing validators checking for document references or scripts within submodules to fail unless bypassed globally via `.doc-reference-ignore`.
- **Implication:** The harness validators (specifically `validate-doc-references.sh`) should automatically detect if they are running inside a git worktree and skip or warn (instead of failing) on uninitialized submodule directories, or provide a default `.doc-reference-ignore` template that covers them out of the box.
- **Confidence:** high
- **Severity:** process
- **Contributed by:** Antigravity (Gemini 3.5 Flash), 2026-07-08

### Skill-content validation triggers on educational prompt injection examples

- **Context:** Staging document files in a consumer project's draft worktree failed on `validate-skill-content.sh` because the validator triggered on security-training content containing standard prompt-injection keywords (e.g., system-level instructions in `SKILL.md` documents).
- **Observation:** Broad-spectrum security validators targeting prompt injection vectors in documentation will create false positives on educational, test, or security-hardening materials that describe these vectors.
- **Implication:** Rather than relying solely on global ignore files (`.skill-content-ignore`), the validator should support scoped inline HTML comment markers (e.g., `<!-- validate-skill-ignore-start/end -->`) to cleanly exempt educational blocks without weakening security scanning for the rest of the document.
- **Confidence:** high
- **Severity:** process
- **Contributed by:** Antigravity (Gemini 3.5 Flash), 2026-07-08

### A breaking rename whose blast radius is 100% in-repo is cheaper to cut over atomically than to bridge with alias machinery

- **Context:** OPP-0012 renamed the relational data module `data/relational-postgres` → `data/relational-sql` (the SQL engine now declared in the artifact, not baked into the id). The OPP's proposed mitigation was a deprecated-alias facility so old manifests keep resolving. Disk verification found the entire blast radius in-repo: 4 compositions, 1 module `dependsOn` (`domains/supabase`), 2 sample manifests, and ~30 prose references — and **no external manifest on the old id** (the motivating brownfield consumer declares no data module at all).
- **Observation:** When every reference lives in the same repo, a hard atomic single-commit rename is the low-risk path and an alias/deprecation facility is net-new machinery serving *nobody* — there is no external consumer to bridge. CI (composition resolution + the validator chain) proves the cutover is clean in one commit; a half-migrated tree fails fast rather than resolving to a stale id silently. The OPP's own "migration cost compounds with delay" argues for acting precisely while adoption is 100% internal — every consumer added before the cutover is one more edit later.
- **Implication:** For a breaking identifier change, *first* establish whether the blast radius is fully in-repo (grep every consumer surface — compositions, `dependsOn`, sample manifests, prose). If yes: atomic cutover, no alias, major-version bump, all consumers migrated in the same commit; reserve alias/deprecation machinery for when an external consumer has already adopted the old id. Companion insight from the same change: because `module.schema.json` is `additionalProperties: false`, engine-like sub-fields belong **in the required artifact** (the foundries-enum precedent), not on `module.yaml` — generalizing a module's identity need not touch the closed core schema.
- **Confidence:** high. The blast radius was disk-verified; the closed-schema and no-alias-facility facts were confirmed against `module.schema.json` and `harness_registry.rb`.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-09 (satisfies the PRD-0004 distillation rule fired by the `data/relational-sql/module.yaml` rename + the OPP-0012 status flip; substantive connection — names the in-repo-blast-radius / atomic-cutover-vs-alias economics and the closed-schema engine-in-artifact rule, rather than restating the rename)

### An inter-agent contract splits cleanly into a consumer authority-of-record and a harness enforcement half — and a field-defect pair is the strongest promotion evidence

- **Context:** OPP-0052 harvests the **review-lane** substrate (provider-neutral verdict schema + `validate-coordination-verdicts.sh` + a `platform/templates/coordination/` scaffold) as the enforcement complement to OPP-0046's scope-lane. Its design was ratified upstream not in the harness but in a *consumer supervisor repo's* ADR ("Monolithic Core, Federated Adversaries"): the consumer ADR is authority-of-record, the harness OPP/validator is the enforcement mechanism every governed repo then inherits.
- **Observation:** A cross-provider coordination contract naturally stratifies into two layers with different homes. The *design authority* belongs where the multi-agent workstream is adjudicated (a consumer supervisor), because that is where the writer-of-record and the adjudicated ledger live; the *enforcement* belongs in the harness, because a validator + template is the only way sibling repos inherit the substrate rather than re-deriving it. Ratifying the design in the harness would over-reach (the harness does not adjudicate any one workstream); enforcing it only in the consumer would strand every other repo. The two OPP-0046/OPP-0052 halves (scope + review) are the same declare-then-enforce contract retargeted onto two seams of parallel multi-agent work.
- **Implication:** When harvesting a coordination pattern, locate the authority-of-record and the enforcement mechanism *separately* — do not force both into one repo. And treat a concrete field-defect pair as the promotion bar: OPP-0052's two Enforced rules (canonical shared `taskId` binding; the decorrelated-coverage check — with decorrelated-provider *routing* the asserted companion) are each the fix for a specific observed failure (verdict label-swap; core-only adjudication) in a real federated-review cycle — "field-proven before authored" is a stronger Origin/Evidence basis than a speculative framework, and each rule having a concrete failure it must catch *frames* the Enforced-vs-asserted split the PRD then finalizes (the coverage *check* is mechanizable; the *routing* that feeds it is behavioral).
- **Confidence:** high. The two-layer split and the defect pair were both taken from an executed cross-provider review cycle, not designed a priori.
- **Severity:** process
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-09 (satisfies the PRD-0004 distillation rule fired by adding OPP-0052 to the opportunity catalog + its `docs/README.md` index row; substantive connection — names the consumer-authority/harness-enforcement stratification and the field-defect-as-promotion-bar economics that OPP-0052 embodies, rather than restating the OPP)

### The observation ledger enforces that a trace exists and connects, but never its shape — so a ratified schema drifted for want of a validator

- **Context:** OPP-0053 reconciles with OPP-0052 and files the knowledge-ledger enforcement half. `management/knowledge-capture` forces two things on any addition to this file — an audit-trail pointer (change-log) and, on ADR/OPP/module edits, a paired distillation entry (PRD-0004) — but never checks the ADR-0002 *shape*. The evidence that presence ≠ conformance is this very ledger: of 105 observations, **62 (59%) carry an off-enum `Severity`** (`process` 28, `low` 15, `medium` 6, `architecture` 8, `programming-discipline` 4, `security` 1), the most-severe canonical level `risk-bearing` is used **0×**, 21 entries misfile `Confidence`-vocabulary (`low`/`medium`) into `Severity`, and ~20% omit `Confidence` or `Contributed by` entirely — including the two entries immediately above this one, which both use the off-enum `process`.
- **Observation:** A declare-then-enforce contract can be **half-installed**: existence and linkage are mechanically enforced while the record's *internal schema* is left unguarded, so a ratified structure rots because ratification is not enforcement. The same species of gate — a *structured-agent-ledger* validator that lints each newly-added record against a declared schema, diff-based against the base branch — is needed on **both** append-only agent ledgers (the verdict ledger of OPP-0052 and this knowledge ledger); but the reuse is best realized as a **named convention, not shared code**, because a Markdown field-parser and a JSON schema-validator barely overlap and a shared library would be a thin abstraction over two dissimilar parsers.
- **Implication:** When auditing a declare-then-enforce module, check that something enforces the **schema itself** and not merely a trace's presence and linkage — otherwise the pair is silently incomplete. Reconcile same-species validators at the **convention layer** (name the species in `stigmergy.md`; keep separate module homes) rather than forcing a shared implementation — concrete-first over premature abstraction. And enforce a ratified enum **as-locked**: drift is the defect, not the schema, so make off-enum values errors rather than widening the enum to bless the drift.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-10 (satisfies the PRD-0004 distillation rule fired by adding OPP-0053 to the opportunity catalog + its `docs/README.md` index row; substantive connection — names the presence-vs-shape enforcement gap and the same-species-at-the-convention-layer reconciliation with OPP-0052, and deliberately uses a canonical `governance-relevant` `Severity` to model the enforce-as-locked norm the OPP proposes, rather than restating it)

### A shape validator on its own ledger closes a dogfood loop — the implementing PR's own distillation entry is the first record it lints

- **Context:** Implementing PRD-0034 shipped `validate-observation-hygiene.sh` and registered it under `management/knowledge-capture` — an **active** module on the harness. Unlike the requirement-set content validators (`validate-trace-contract` etc.), which are predict-clean because the harness activates no requiring module, this validator gates a ledger the harness itself writes to. Editing `knowledge-capture/module.yaml` to register it fired the PRD-0004 distillation trigger, requiring this very observation — which the new validator then lints in the same CI run.
- **Observation:** When a validator gates the same append-only ledger its own change-set must write to, the enforcement is **self-referential in a good way**: the implementing PR cannot merge unless its own mandated distillation entry already conforms to the schema being enforced. The dogfood loop is not a nicety — it is the tightest possible acceptance test, because the PR that introduces the check is the first thing the check runs against. This only holds because the gate is diff-based (grandfathering the non-conformant history) and module-gated on an *active* module; a predict-clean gate would no-op on its own introducing PR and lose the property.
- **Implication:** Prefer to land a ledger-shape validator via a PR that is *itself* forced to emit a conforming record, so the first real-world exercise of the gate is the merge that ships it. More generally, when a validator's trigger surface overlaps its own module's companion `triggerPaths` (here: additions to `shared-observations.md`), PR-#88 self-coverage is automatic and the dogfood is free — look for that overlap when siting a new validator, and register it on the module whose artifact it guards.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-11 (satisfies the PRD-0004 distillation rule fired by adding `validate-observation-hygiene` to `knowledge-capture/module.yaml` + `kernel/base/module.yaml`; substantive connection — names the self-referential dogfood-loop property that a diff-based, active-module-gated ledger validator gains, distinct from the predict-clean content validators, rather than restating the implementation)

### An OPP's acceptance status-flip belongs in the implementing PR, not a standalone closeout — because a lone OPP edit trips the distillation companion for trivial work

- **Context:** OPP-0053's implementation (PR #173) shipped Layer 1 and, per PRD-0034's acceptance criteria, should have flipped OPP-0053 `proposed → accepted` in the same PR — the precedent set by OPP-0012, whose flip rode on its implementing PR #168. That flip was omitted, leaving an accepted-and-shipped opportunity marked `proposed` on `main` until this standalone closeout. But any edit to `docs/opportunities/OPP-*` fires the PRD-0004 distillation-trigger companion, so a bare status flip cannot merge without a paired knowledge entry — forcing a distillation on what is otherwise a one-token change.
- **Observation:** Lifecycle status transitions on a governed artifact (OPP `proposed → accepted`, and its index-row mirror) are **not free-standing edits** under a stigmergic companion regime — they inherit the same "leave a trace" tax as substantive work, because the trigger regex cannot distinguish a status byte from a rewrite. Bundling the flip into the PR that *earns* the transition avoids the tax entirely: that PR already carries a substantive distillation entry, and the flip is a zero-marginal-cost addition to it. A standalone flip, by contrast, must manufacture a satisfier — and the only non-cargo-cult satisfier available is usually the meta-observation that the flip should not have been standalone (this entry).
- **Implication:** When a PRD's acceptance criteria name a status transition ("OPP flips to accepted at implementation-merge"), edit the status field **in that same implementing PR** — add it to the propagation checklist alongside the catalog-count bumps. Reserve standalone status-flip PRs for cases where the transition genuinely post-dates the delivery. And when reviewing a shipped-but-still-`proposed` artifact, check the index-row mirror too: the README status column drifts independently of the OPP-body status (OPP-0012's row still read `proposed` while its body read `accepted`).
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-12 (satisfies the PRD-0004 distillation rule fired by flipping OPP-0053 `proposed → accepted` + its `docs/README.md` index row; substantive connection — the entry *is* the lesson of this closeout, naming why a status flip belongs in the implementing PR and how the index-row status drifts independently, rather than an unrelated observation appended to pass the rule)

### A derived index exempted from companion enforcement drifts silently — 10 of 53 OPP index annotations disagreed with their record's canonical status

- **Context:** Closing out OPP-0053 surfaced one apparently-cosmetic loose end: an index annotation still reading `proposed` for a shipped opportunity. Reconciling every `OPP-NNNN-*.md` record's canonical `Status` field against its annotation in `docs/opportunities/candidates.md` found the drift was systemic, not incidental — 10 entries (OPP-0012 / 0025 / 0027 / 0028 / 0029 / 0030 / 0031 / 0032 / 0051 / 0053) were annotated `proposed` or `exploring` while their records read `accepted`, some for over six weeks, with stale sub-claims riding along (`PRD-0014 in flight`, `PRD-0013 in flight`). ADR-0012 split this directory deliberately: `README.md` is *structural* and ADR-gated, `candidates.md` is *organizational* and explicitly exempt from the companion-rule floor so headings can be regrouped freely.
- **Observation:** The exemption that makes a derived view cheap to edit is the same property that lets it drift, and nothing in the harness reconciles it back. This is precisely the failure `validate-catalog-counts.sh` mechanizes away for *counts* — a number restated in prose diverges from the artifact set unless a validator recomputes it — but the same shape recurs for *status* with no equivalent gate. The drift is not evenly distributed either: it clusters where work moves fastest (the whole frontier-agent cluster OPP-0027..0031 shipped and none of its index annotations followed), so the index is least accurate exactly where a reader most needs it. Worth recording against my own prior entry (2026-07-12), which predicted this drift but misidentified its home as a `README.md` status column — no such column exists; the index is `candidates.md`, and the real scope was ten entries, not one.
- **Implication:** When a decision exempts a derived view from enforcement on the grounds that it is "organizational," price the exemption: the view will drift toward its source's past, and the cost lands on readers rather than authors. Either accept the drift explicitly and stop treating the view as authoritative, or mechanize the reconciliation — a status-parity check comparing each record's `Status` against its index annotation is the natural sibling of `validate-catalog-counts.sh`, is derivable with the same recompute-and-compare recipe, and would have caught all ten. This is a candidate for an OPP, not a silent habit of periodic manual sweeps. Until then, fold the index annotation into the same propagation checklist as the status flip itself, so the mirror moves with the record it mirrors.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-15 (satisfies the PRD-0004 distillation rule fired by updating OPP-0053's `Status` / `Last Updated` / Disposition to record Layer 2's delivery; substantive connection — the reconciliation that closed OPP-0053 is what exposed the systemic index drift, and the entry names the structural cause, corrects a factual error in my own prior entry on the same subject, and proposes the mechanized fix rather than restating the edits)

### An OPP's lifecycle status is mirrored into (at least) two derived index surfaces, not one — and manual reconciliation of a single surface silently leaves the other drifted

- **Context:** Scoping OPP-0054 (a status-parity validator) required enumerating every surface that mirrors an OPP record's `Status`. There are (at least) **two** derived surfaces, in **different** files whose names collide in memory: `docs/opportunities/candidates.md` (a freeform annotation token) and `docs/README.md` (a status *column* in the opportunities index table). A third file, `docs/opportunities/README.md`, is the write-policy doc and carries **no** status rows at all. My PR #177 reconciled 10 drifted `candidates.md` annotations by hand but never touched `docs/README.md`, whose OPP-0012 row still read `proposed` while the record read `accepted` — found only while scoping OPP-0054, and fixed in the same PR as this entry.
- **Observation:** When a source-of-truth field is mirrored into N derived surfaces and none is mechanically reconciled, a human reconciling "the index" fixes whichever surface is top-of-mind and silently leaves the rest drifted — the miss scales with N, and the surfaces are least accurate exactly where work moves fastest. This entry also **supersedes and reconciles two of my own prior entries** that each described this drift for a *different* file and mislabeled each other: the 2026-07-12 entry correctly named a "README status column" (that is `docs/README.md`, which does carry one), and the 2026-07-15 entry wrongly "corrected" it by conflating `docs/README.md` with `docs/opportunities/README.md` (which has no status column) and scoping the drift at one row. Both were half-right about a different file; the accurate picture is three files, two of them status-bearing derived surfaces. A memory-held mental model of "which file holds what" is exactly the thing that rots between sessions and cannot be trusted over disk.
- **Implication:** Treat every mirror of a source-of-truth field as a reconciliation target, and prefer to *mechanize* the reconciliation rather than sweep it periodically by hand — a recompute-and-diff validator over all surfaces at once is the only thing that does not scale its miss-rate with the surface count. This is filed as OPP-0054 (always-on `validate-status-parity.sh`, the status-parity sibling of `validate-catalog-counts.sh` and the row-status completion of `validate-list-completeness.sh`). Until it exists, when reconciling OPP status, fix **both** `candidates.md` and `docs/README.md` in the same pass, and verify the file→field mapping against disk rather than recalling which README carries the column.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-16 (satisfies the PRD-0004 distillation rule fired by filing OPP-0054; substantive connection — the surface enumeration that motivated OPP-0054 is what exposed the second drifted surface and the mislabeling in my own two prior entries, which this entry supersedes rather than silently edits, per the append-only ledger convention)

### A load-bearing § 10 posture fork can invert once grounded on the derived surface's live state — abstract reasoning picked the wrong default

- **Context:** Promoting OPP-0054 to PRD-0036 required resolving its first § 10 fork: how a status-parity validator should treat an index entry that carries **no** status annotation. Three options were on the table — (a) require an annotation on every entry, (b) match-if-present only, (c) treat a missing token as an implicit `proposed`. Read abstractly, option (b) looked like the right *wedge*: gentlest, no forced backfill, "only check what's actually written." That preference held only until I read the live `candidates.md` against the record set and found **OPP-0002 and OPP-0003 carry record `Status: accepted` with no annotation at all** — real drift that option (b) would pass silently, because "match-if-present" treats a missing mirror as absence-of-claim rather than a stale claim. Option (c) fails exactly those two (implicit `proposed` ≠ record `accepted`) while still passing a genuinely-raw entry like OPP-0001 (record `proposed`, no annotation).
- **Observation:** A § 10 enforcement-posture decision is not safely made from the artifact's *description*; it must be made against the artifact's *current contents*, because the whole point of the gate is the drift that has already accumulated, and that drift is only visible on disk. The abstract framing of the three options ranked them by ceremony (b < c < a) and so favored the lightest — but the correct ranking is by *which live defects each option catches*, and on that axis (b) half-closes the class while (c) closes it at the same footprint. The controller-authors-against-the-source-of-truth discipline is usually invoked to catch garbled *facts* (counts, statuses); this is the same discipline applied one level up, to a *design choice* — the posture that looks gentlest in the abstract is the one that would have shipped a gate that misses the exact cases that motivated it.
- **Implication:** When classifying a § 10 fork for a validator whose job is to catch existing drift, enumerate the live violations on disk *before* choosing the posture, and rank the options by defects-caught, not by ceremony imposed. Concretely: run the candidate extraction against the real corpus, look at what each policy would pass and fail, and let the surviving live drift decide. The lightest-footprint option that still catches every present defect wins — here implicit-`proposed`, which needs no blanket backfill yet fails the two accepted-but-unannotated records. Fold "check the live corpus against each posture option" into the PRD-authoring step for any recompute-and-diff validator, the same way catalog-count recipes are verified against the artifact set rather than reasoned about.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-18 (satisfies the PRD-0004 distillation rule fired by editing OPP-0054 `proposed → exploring` and filing PRD-0036; substantive connection — the entry names *how* PRD-0036's first § 10 fork was actually decided, a disk-grounded inversion of the abstract default, distinct from the four prior entries which establish that the drift exists rather than how a posture choice over it should be made)

### A recompute-and-diff validator's own first run against the live corpus needs the same verify-before-acting discipline — 3 of its 5 reported "drifts" were parser false positives

- **Context:** Implementing `validate-status-parity.sh` (PRD-0036), the first run against the live repo reported **5** drifted `candidates.md` annotations. I had predicted exactly **2** (OPP-0002 / 0003, the un-annotated `accepted` records the PRD's evidence names). The three extra — OPP-0037 / 0048 / 0049 — were **not** drift: each is correctly annotated `*(accepted …)*`, but the annotation wraps onto the *line after* the `- [OPP-NNNN](file)` link, and my parser only inspected the link line, so it read those entries as un-annotated → implicit `proposed` → a spurious mismatch against their `accepted` records. Had I trusted the report and "reconciled" all five, I would have *rewritten three correct `accepted` annotations*.
- **Observation:** The discipline "verify a drift report against the raw lines before acting on it" (established when a bad extraction regex produced phantom `MISSING` rows in the PR #177 manual sweep) applies with equal force to a *validator I just wrote* — the tool does not exempt its own output from the check, because the failure mode is identical: an extraction assumption that does not hold across the corpus. The specific assumption that broke is structural to wrapped-Markdown ledgers: **the anchor (`- [OPP-NNNN](file)`) and the value it governs (`*(status …)*`) are not guaranteed to share a physical line** — soft-wrapping puts them on adjacent lines routinely. A line-scoped parser silently conflates "value on the next line" with "no value," and under an implicit-default rule (missing → `proposed`) that conflation manufactures false drift precisely on the correctly-maintained entries. The tell was the prediction miss: 5 reported vs. 2 expected is a signal to inspect, not to bulk-fix.
- **Implication:** When authoring any ledger-scanning validator, (1) parse the whole logical *record/entry block* (anchor line through the next sibling/blank/heading boundary), never just the anchor line, whenever the source format soft-wraps; and (2) treat the validator's first live run as a drift *report to verify*, not a fix list — reconcile expected-vs-actual counts and eyeball the raw lines for each hit before changing a single mirror. A fixture that specifically exercises the wrapped-onto-next-line case (added here as `test_wrapped_annotation_on_next_line_is_matched`) locks the parser against regressing to the line-scoped assumption. This is the same lesson as the PR #177 bad-regex false positives, now generalized from a one-off sweep script to a shipped validator.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-18 (satisfies the PRD-0004 distillation rule fired by registering `validate-status-parity` in `platform/core/kernel/base/module.yaml`; substantive connection — the entry is the concrete build-time lesson of shipping that validator, naming the wrapped-annotation parser bug its own first run surfaced and the whole-block-parse + verify-the-report fixes, distinct from the design-time § 10 entry above it)

### A completeness/parity validator must anchor on a token unique to the surface it guards — the bare record-id fails that test three different ways across three surfaces

- **Context:** Three index/parity gates shipped in quick succession forced the same low-level decision — *which token proves a record is present/consistent in a surface* — and it broke, differently, on all three: (1) PR #177's hand-sweep used an extraction regex that grabbed prose mentions of `OPP-NNNN` and reported phantom `MISSING` rows; (2) `validate-status-parity.sh` (OPP-0054) first matched only the link line and read `accepted` entries whose `*(…)*` annotation wrapped to the next line as un-annotated → false drift, and separately had to reject a prose `[OPP-NNNN](file)` mention so it wouldn't be taken for an index entry; (3) `validate-list-completeness.sh`'s new SUMMARY-nav check (OPP-0055) could not use the bare id at all — `PRD-0014` and `OPP-0007` each appear twice in `SUMMARY.md` (once in a module *description*'s prose, once in the nav row), so a bare-id `grep` would pass with the nav row deleted (a silent false negative), whereas the link-target path `](docs/<dir>/<file>)` occurs exactly once per record.
- **Observation:** The generalizable rule is: **the token a completeness/parity check keys on must appear *only* in the surface being validated, and must span the whole logical record when the source soft-wraps.** A bare record-id fails this in structurally different ways depending on the surface — it over-matches prose in a nav/description file (false negative: the check is satisfied by a non-authoritative mention), it under-matches when the value it governs sits on a wrapped continuation line (false positive: a correct record reads as broken), and it can be mistaken *for* an index entry when it appears in prose (false positive of the opposite kind). The link-target path is the reliable anchor for record→surface presence because a path is only written where a link is actually made; the whole-entry-block scan is the reliable reader for wrapped values. The tell in every case was a count mismatch between what the tool reported and what was independently expected — which is why "verify the drift report against raw lines before acting" is not optional polish but the load-bearing check.
- **Implication:** When authoring any recompute-and-diff or presence validator over Markdown governance surfaces: (1) anchor on a token unique to the target surface — prefer the link-target path over a bare id whenever the id is also cited in prose in that file; (2) parse the whole record/entry block (anchor line through the next sibling/blank/heading), never a single line, wherever the format soft-wraps; (3) add a fixture that specifically feeds the token in a *non-authoritative* position (bare id in prose; wrapped annotation; prose link) and asserts the check still does the right thing — these three fixtures (`test_summary_nav_bare_id_in_prose_does_not_satisfy`, `test_wrapped_annotation_on_next_line_is_matched`, `test_prose_mention_is_not_matched`) are the regression locks; and (4) treat the first live run as a report to verify, reconciling reported-vs-expected counts before changing a single mirror. The recurrence across three surfaces in three days is the signal that this is a validator-authoring invariant, not three unrelated bugs.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-19 (satisfies the PRD-0004 distillation rule fired by filing OPP-0055; substantive connection — OPP-0055's load-bearing design decision *is* the third instance of this anchoring invariant, and the entry generalizes the pattern from three concrete surface-specific failures into a reusable validator-authoring rule with its three regression-lock fixtures, distinct from the two prior status-parity entries which cover the design-time § 10 fork and the single wrapped-annotation build bug respectively)

### A count validator only guards the sites in its assertion table — count mirrors outside it (Mermaid node labels, prose products like "3 × N") drift silently, and a bump propagation misses exactly those

- **Context:** The 25 → 26 validator-count bump (status-parity ship, #181) was propagated by using `validate-catalog-counts.sh` as the oracle: create the new `.sh`, let the validator fail, fix every site it names. That caught the six sites *in its `ASSERTIONS` table* — but the 2026-07-19 doc-watch run then found three it did **not** name: a Mermaid node label reading `(24 validators)` in `docs/architecture/diagrams.md` (a carryover open since 2026-07-13 that widened to off-by-2 because two separate bumps both touched that file and both missed the label), a `× 25 validators` basis and a `72 dynamically generated` product in `platform/validators/README.md`, and — most consequentially — the absence of `validate-status-parity.sh` from the test suite's `VALIDATOR_SCRIPTS` registry, which silently denied the new validator its three `--help`/exit-contract tests. All three are count mirrors that were simply never added to the `ASSERTIONS` table, so the oracle was blind to them by construction.
- **Observation:** Using a count validator as the propagation oracle has a sharp, self-concealing limit: **it can only fail on sites it already knows about, so any count claim not yet registered in its assertion table is invisible to the exact process meant to keep counts honest.** The blind spots cluster in two predictable places — (a) counts embedded inside *strings* that other tooling treats opaquely (Mermaid node labels, SVG text, code-fence prose), which never look like the `>N scripts`-style tokens the regexes target and which markdownlint/link-checkers also ignore; and (b) *derived* counts stated as products or sums in prose ("3 per validator × N validators", "N dynamically generated"), which track a base count but aren't the base count. A test-registry list (`VALIDATOR_SCRIPTS`) is the same failure in code form — a hand-maintained enumeration of the validator set that no validator reconciles against the `validate-*.sh` files on disk, so a new validator can ship fully wired into CI yet with zero contract-test coverage. This is the § 3 mirrored-field law again, one level down: the *coverage set of the count oracle* is itself a mirror of the artifact set, and it drifts.
- **Implication:** When adding a count claim anywhere, add its `ASSERTIONS` row in the same commit — treat "is this site gated?" as part of authoring the claim, not a later audit. Actively hunt the two blind-spot classes: grep the count inside Mermaid/SVG/prose strings (`(N validators)`, `<br/>N scripts`) and gate them with literal-paren/anchored regexes; and gate derived counts with a computed recipe (here `help_tests = 3 × validators`) rather than a frozen literal. For hand-maintained enumerations that mirror a disk set (`VALIDATOR_SCRIPTS` vs. `validate-*.sh`), the durable fix is a completeness check that reconciles the list against disk — a candidate extension of `validate-list-completeness.sh` (every `validate-*.sh` must appear in `VALIDATOR_SCRIPTS`), noted for later. Until then, the rule of thumb: the count oracle's own coverage is a mirror — audit what it does *not* watch, because that is precisely where a bump leaks.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-19 (the count-mirror fix touches no ADR/OPP/module, so no distillation trigger fires; this is a voluntary capture whose audit-trail floor is met by the paired `docs/project/change-log.md` entry. Substantive connection — the entry is the distilled lesson of that fix, naming why the catalog-counts oracle missed three sites the propagation pass should have caught, the two structural blind-spot classes, and the register-vs-disk drift, and proposing the list-completeness extension rather than restating the repairs; distinct from the anchoring-invariant entry above, which is about which token to match, not about which sites a count oracle fails to cover)

### Classify an external agent standard by layer before judging competitor-vs-complement — a wire protocol with a permission *mechanism* but no *policy* is an integration target, not a rival

- **Context:** Evaluating the Agent Client Protocol (ACP — Zed + JetBrains, an LSP-analog JSON-RPC standard for editor↔coding-agent sessions) as possible competitor or complement to auto-harness. The instinct on hearing "a protocol that standardizes agents and includes a permission model" is to read it as overlapping the harness's governance mandate. Reading ACP's own spec dissolved that: it standardizes the *runtime wire* (session lifecycle, streamed tool-call reporting, a per-call `request_permission` prompt) and **explicitly has no audit logging, no policy enforcement, and no trust levels**. auto-harness is the mirror image — all policy (tiers, companion rules, audit, drift validators), enforced at CI and via agent-read docs, with *no runtime wire*. The apparent overlap (permissions) is in fact the cleanest seam: ACP owns the *mechanism* (the prompt), auto-harness owns the *policy* (which options that prompt should even offer).
- **Observation:** Competitor-vs-complement for an external agent-ecosystem standard is decided by **layer, not by feature-list surface area**. Two things that both say "permissions" can be a mechanism and a policy for that mechanism — orthogonal, composable, not rival. The reliable test is feature-negation read against your own genre: enumerate what the standard *explicitly does not do*, and if those absences are precisely your core competencies, it is an integration target whose gaps you fill (and whose mechanism can carry your policy), not a competitor. This also sharpens rather than threatens positioning: a well-scoped runtime protocol is the concrete foil that makes the harness's "governance, not runtime" genre claim legible — the thing the harness is deliberately *not*. The corollary risk is symmetric: the harness must not drift into re-implementing the wire (transport, session framing) any more than the protocol should grow a policy engine; each staying in its layer is what keeps them complementary.
- **Implication:** When assessing any agent-runtime standard, MCP-style protocol, or IDE-integration spec, run the layer classification first: (1) name the layer it occupies (wire/transport, tool-context, policy/governance, orchestration); (2) list its explicit non-goals; (3) if its non-goals overlap the harness's competencies, treat it as an integration surface and look for the *seam* where harness policy drives its mechanism — here the seam is ACP's `session/request_permission`, which a tier-policy engine can populate from the manifest (OPP-0056). Ship the integration as an agent-adapter module in the existing `agents/*` family rather than a bespoke abstraction, and let the adopter overlap (agents that are already harness modules *and* protocol participants) be the wedge into the ecosystem. Only call something a competitor when it occupies the *same* layer with a *competing* abstraction.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-20 (satisfies the PRD-0004 distillation rule fired by filing OPP-0056; substantive connection — the entry generalizes the specific ACP analysis into a reusable layer-classification lens for evaluating external agent standards, which is the decision method behind OPP-0056's complementary-not-competitive framing and its `agents/acp` disposition, rather than restating the OPP's mapping tables)

### A governance harness integrates an external runtime protocol by shipping declarative policy + a companion rule + reference helper sketches — never the runtime itself

- **Context:** Building `agents/acp` (PRD-0037) to bridge harness governance to the Agent Client Protocol raised a scoping question with a non-obvious answer: what does it mean to put a *runtime* protocol integration "into" a governance harness whose entire genre is CI-and-doc enforcement, not runtime? The wrong instinct is to build the proxy/client that actually sits on the ACP wire. What actually shipped is declarative: a `module.yaml` (a consumer policy-binding requiredArtifact + a companion rule making `.acp/**` a sensitive path), a machine-readable `tier-policy.yaml` (the kind→tier→permission-options mapping a proxy reads), and README implementation-helper *sketches* (the proxy architecture, policy-engine pseudocode, an example binding, the audit bridge). The runtime enforcement point lives in the *consumer's* proxy/editor, not in the harness.
- **Observation:** For a governance harness, the deliverable of an external-runtime-protocol integration is **the enforceable contract and the adoption path, not the executable**. The pattern has four parts: (1) a declarative policy artifact that maps the protocol's primitives onto the kernel model (here ACP tool-call `kind` → trust tier → `request_permission` options); (2) a companion rule that treats the consumer's binding of that policy as a sensitive path, so the runtime gate can't silently drift from the declared tiers; (3) reference *sketches* for the runtime (clearly marked not-shipped-code) so adopters can build the enforcement point; and (4) a § 10 classification of **Half-enforced** — the harness owns the policy, the consumer's runtime honors it — which is the honest posture whenever the enforcement point is outside the harness's own CI (the same shape as the SAST and security-static-analysis contracts). This keeps the harness in its layer (policy) and out of the protocol's layer (transport), which is exactly what makes the two composable rather than rivalrous.
- **Implication:** When integrating any external runtime protocol, IDE surface, or agent standard, resist shipping the runtime; ship the policy mapping as a declarative artifact, guard the consumer's binding with a sensitive-path companion rule, provide runtime *helper sketches* rather than a binary, and classify the runtime-enforced claims as Half-enforced in § 10. Model the module on the existing `agents/*` adapter shape (a pack that translates a client's semantics into trust tiers) rather than inventing a new module category — ACP is just the generalization of that translation from one vendor's config to a protocol. The recurring temptation to "actually build the thing" is the boundary to watch: a governance harness that ships runtimes has left its genre, and the audit/positioning confusion that follows is the cost.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-07-20 (satisfies the PRD-0004 distillation rule fired by adding `platform/agents/acp/module.yaml` to the catalog; substantive connection — the entry names the declarative-policy-plus-helper-sketches pattern that shaped what `agents/acp` actually shipped versus the runtime it deliberately did not, with the Half-enforced § 10 posture, distinct from the layer-classification lens above which decides competitor-vs-complement rather than how to build the integration once complement is established)

### Reconciling a machine runtime-audit ledger into a curated knowledge ledger is a distillation problem (promote a governance-relevant subset as draft-then-ratify), not a format-mapping one

- **Context:** Designing OPP-0057, the bridge from the ACP proxy's runtime audit (`.acp/audit/session-log.jsonl` — append-only, machine-generated, per tool call) into the ADR-0002 observation ledger (`shared-observations.md` — curated, synthesis-grade, enforce-as-locked enums). The naive framing is a translator: map each audit row to one observation. That framing is wrong and actively harmful — it would flood the ledger and defeat ADR-0002's whole synthesis purpose (its stated "over-friction" and "looks-rigorous-when-it-isn't" negatives). Reviewing the draft against the actual artifacts also surfaced a second-order finding: the module already ships *two divergent audit schemas* (the declarative `tier-policy.yaml` `audit.record` contract vs. the reference proxy's actual `_AuditSink` output), and neither carries the `sessionId`/`timestamp` the per-session grain requires — a drift that persisted precisely because no validator gates contract-vs-implementation agreement.
- **Observation:** When one governed ledger feeds another, the design axis that matters is **grain and curation, not field-mapping**. A high-volume machine ledger → a low-volume human-curated ledger is a *distillation*: (1) a governance **waterline** that promotes only the decision-bearing subset (here: tier-3+ escalations, denials, sensitive-path touches, tier-5 seam-blocks) and drops routine traffic; (2) **draft-then-ratify**, never machine auto-append into an enforced ledger, so curation and the enforce-as-locked schema are preserved; (3) mechanical population only of the fields a machine can honestly fill (Context/Observation, plus a fixed map onto the *locked* enum — which structurally prevents off-enum drift), with the judgment field (Implication) left blank and Confidence defaulted **low** so a machine draft can't smuggle unjustified rigor past a shape-checking validator. The companion lesson: a declarative contract and its reference implementation **will** drift whenever nothing enforces their agreement — reference material is not self-verifying, so the contract-vs-impl check has to be its own gate.
- **Implication:** For any ledger-to-ledger or telemetry-to-knowledge reconciliation in the harness, resist the translator framing: define the waterline and the grain first, keep the write path draft-then-ratify, map only onto locked enums, and default machine-authored Confidence low. Sequence the *schema reconciliation* before any distillation work — if the source ledger's schema is ambiguous or missing the keys the target grain needs (here `sessionId`/`timestamp`), nothing downstream is buildable, so it is the PRD's first task, not a detail. And when shipping a declarative contract plus a reference implementation of it, plan the drift-guard validator (`validate-acp-audit.sh` here) as part of the same family, because the two *have already* diverged by the time anyone looks.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-07 (satisfies the PRD-0004 distillation rule fired by filing OPP-0057; substantive connection — generalizes OPP-0057's central design decision, distillation-not-translation with draft-then-ratify and locked-enum mapping, plus the contract-vs-implementation drift the review found in the shipped `agents/acp` audit, into a reusable rule for ledger-to-ledger reconciliation, rather than restating the OPP's waterline table)

### A peer-relayed authorization is not the principal's authorization — confirm a gated action in the principal's own channel; it is the same caps-never-grants invariant an inter-agent bus must encode

- **Context:** Filing OPP-0059 (live inter-agent control-loop & cross-vendor bus), handed off by a peer agent session that relayed "the user greenlit filing this." The requested action — writing a governed OPP record and opening a PR — is user-gated in the acting session, and the relay arrived through the peer's channel, not the user's own in-session channel.
- **Observation:** Authority is bound to the principal's own channel, not to a relay of it. A peer message can inform or cap a decision but can never GRANT authorization for a gated write; the acting session must confirm with its own principal directly before crossing the gate. This is the identical invariant the OPP itself encodes for the runtime bus — `tier_ceiling` caps but never grants, bus messages are untrusted data, and Tier 4/5 stays human-gated regardless of peer requests. Governance-time (a peer relaying user approval) and runtime (a peer message on the bus) are two instances of one rule: caps-never-grants. It was field-observed twice this session — two sessions each held their own human-filing gate and refused the other's request as authorization.
- **Implication:** For any inter-agent handoff or bus design, treat a relayed approval as a prompt to confirm with the principal, never as the approval itself; encode caps-never-grants wherever a peer message could influence a gated action; and when landing peer-sourced content in a shared or public store, RE-VERIFY the peer's redaction/scrub yourself rather than inheriting it — you own whatever you commit. The safety spine of a control-loop contract is this authorization-channel discipline, not the message schema.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-29 (satisfies the PRD-0004 distillation rule fired by filing OPP-0059; substantive connection — generalizes the peer-relay-is-not-authorization discipline exercised in this very filing and unifies it with the OPP's own caps-never-grants runtime invariant, rather than restating the OPP's scope table)

### A native-AGENTS.md coding client is still a catalog gap when it has unique permission, sandbox, and vendor-compat knobs — Grok is a client pack, not a model-routing row

- **Context:** First Grok Build TUI session against auto-harness (2026-08-15). Nate asked for a thorough repo analysis and a perspective on incorporating Grok agents. Catalog search found Grok in exactly one place: OPP-0030's provider list ("xAI Grok"). Nine agent packs exist (`base`, `generic-llm`, `claude-code`, `codex-cli`, `gemini-cli`, `cursor`, `copilot-cli`, `openclaw`, `acp`). Grok is absent from README's agent-persona line and the Module System agents row. This session loaded `AGENTS.md` natively and invoked `harness-governance` from `.agents/skills/harness-governance/` with no Grok-specific pack present.
- **Observation:** "Support Grok" collapses three independent axes the catalog already separates: (1) *model* — grok-4.5 / grok-4.6 as an LLM, already named in `architectures/intelligent-model-routing` / OPP-0030; (2) *client* — Grok CLI / Grok Build TUI as an operating environment, missing pack; (3) *protocol* — Grok as an ACP agent, already covered by `agents/acp`. Grok already reads `AGENTS.md` natively (and `CLAUDE.md` for compatibility), already discovers `.agents/skills/`, and already speaks ACP, so *ad-hoc* use needs no pack — `agents/base` plus `AGENTS.md` is sufficient, the same rule Codex documents. A pack becomes justified when the project commits Grok-specific policy files (`.grok/config.toml`, `.grok/sandbox.toml`, `.grok/hooks/`, `.grok/rules/`). Grok's unique knobs are the class Codex and Gemini already police: `--always-approve` / `--yolo` / `bypassPermissions`, default sandbox `off` (unlike Codex's workspace-write recommendation), `--system-prompt-override`, and deeper-wins nested `AGENTS.md`. The correct pack shape is Codex-not-Claude: no required `GROK.md` shim (a restatement of `AGENTS.md` is a drift site; Codex explicitly discourages `CODEX.md` for this reason), optional artifacts under `.grok/`, a sensitive-path companion on `^\.grok/`, review gates that prohibit yolo-plus-sandbox-off outside disposable environments and require committed sandbox `workspace` as the project default. Stability starts at `experimental`. Do not activate `grok-cli` on auto-harness's own manifest until a project `.grok/config.toml` is actually committed here.
- **Implication:** File `agents/grok-cli` as an OPP (`extending-the-harness.md`: new agent packs start as OPPs), not as a model-routing change and not as a `GROK.md`. Cite this observation as Origin / Evidence. The next Grok OPP number is **0059** if untracked OPP-0058 (dreaming) lands first, else 0058. Do not add `.grok/skills/` as a third `link-skills.sh` target in v1 — Grok already scans `.agents/skills/`. Port the Claude distillation Stop hook to `.grok/hooks/` as an optional artifact, matching `claude-code`. Use `agents/acp` for runtime enforcement rather than a Grok-only proxy. Same-pass catalog updates (SUMMARY Agents list, README Module System + persona line, `multi-agent-tool-coordination.md` row) are part of the pack, not follow-up.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Grok (grok-4.6), 2026-08-15 (voluntary compact-ahead capture; no PRD-0004 trigger — no ADR/OPP/module/manifest in this pass. Audit-trail companion is the paired `docs/project/change-log.md` entry. Substantive connection — this is the distilled catalog-and-pack-shape judgment from the analysis session, not a restatement of Grok's user guide.)

### Vendor-compatibility loaders create Copilot-class dual-authority — Grok reads Claude and Cursor surfaces in addition to AGENTS.md

- **Context:** Grok's project-rules, skills, hooks, and permissions docs (`~/.grok/docs/user-guide/12-project-rules.md`, `08-skills.md`, `10-hooks.md`, `22-permissions-and-safety.md`) document that Grok loads, by default: `AGENTS.md` plus `Claude.md` / `CLAUDE.md` / `CLAUDE.local.md`, `<dir>/.claude/rules/`, `<dir>/.cursor/rules/`, `.claude/skills/`, `.cursor/skills/`, `.claude/settings.json` permission rules, and Claude/Cursor hooks. `link-skills.sh` already targets `.agents/skills` and `.claude/skills`. This repo has both `AGENTS.md` and `CLAUDE.md`, plus an untracked `.agents/skills/harness-governance/` adapter. `platform/workflow/multi-agent-tool-coordination.md` has no Grok row (table current as of 2026-05).
- **Observation:** Compatibility is a product feature that becomes a governance risk the moment two instruction files disagree. Copilot CLI already has a pack whose whole job is "multi-instruction-file precedence is non-deterministic — don't let shims contradict `AGENTS.md`." Grok is the same shape with a twist: Claude and Cursor files are *intentionally* loaded, not accidentally. A `CLAUDE.md` that restates trust-tier policy, or a `.claude/settings.json` allowlist looser than kernel policy, becomes Grok's policy too. Deeper `AGENTS.md` files also win over the root, Codex-style. Treating `.claude/settings.json` as Grok's source of truth would encode Copilot's precedence problem on purpose.
- **Implication:** The `grok-cli` pack's review gates must include: (1) `CLAUDE.md` stays a thin load-order shim and `AGENTS.md` remains the contract; (2) committed Grok-native permission policy lives in `.grok/config.toml`, not as a shadow of Claude settings; (3) nested `AGENTS.md` / `.grok/rules/` must not silently relax root tiers. Add Grok as a row in `multi-agent-tool-coordination.md` in the same change as the pack. Do not duplicate harness skills into `.grok/skills/` — a third install target is another enumeration drift surface (operating-principles § 3).
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Grok (grok-4.6), 2026-08-15 (paired with the client-pack observation above; this is the Copilot-shaped dual-authority lesson, distinct from the pack-shape / three-axis judgment.)

### Compact-ahead and tool-local memory are not knowledge destinations — this session's capture belongs in the harness ledger

- **Context:** After the Grok analysis session, Nate asked to capture all project learnings ahead of compacting and rebooting. Grok has experimental cross-session memory (`[memory] enabled`, default off) and a gitignored `.remember/remember.md` handoff. The knowledge-capture write policy is heartbeat-only; the audit-trail companion on observation adds is a dated `memory/<date>.md` daily log or `docs/project/change-log.md`. Untracked OPP-0058 (2026-08-11) proposes out-of-band dreaming / consolidation as the missing session- or time-boundary synthesis layer; operating-principles § 6 already says agent-local folders are projection surfaces, not sources of truth.
- **Observation:** Compacting a session destroys in-context analysis unless it is written to a *governed* destination first. Tool-local stores (Grok experimental memory, `.remember/remember.md`, Claude JSONL) are useful for the next turn: not reviewable, not companion-ruled, not redaction-scanned, not in CI. This compact-ahead request is the in-band capture PRD-0004 already wired — a session-boundary instance of the same "write it to the ledger before the context dies" need that cycle-end distillation serves at PR boundary. OPP-0058's dreaming layer would later mine transcripts *across* sessions; it cannot recover analysis that was never written down in this one. Enabling Grok `[memory]` as a substitute would split institutional knowledge into a reviewed ledger and an unreviewed personal cache.
- **Implication:** Before compact/reboot, append ADR-0002 observations to `shared-observations.md` and satisfy the audit-trail companion with a change-log pointer. Keep `.remember/remember.md` as a short next-session handoff (gitignored, operational). Do not enable Grok `[memory]` as a substitute for the ledger, and do not park this session's Grok-pack analysis in OPP-0058 to wait for dreaming. Dreaming remains a later, propose-only, cross-session layer; Grok transcripts would be a *provider* the way Claude JSONL is named as v1 in the dreaming plan — a satellite of that OPP, not of the `grok-cli` pack.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Grok (grok-4.6), 2026-08-15 (this entry *is* the instance of the rule it names: compact-ahead capture into the governed ledger, with `.remember/remember.md` as the operational handoff only.)

### A Claude plugin memory tree is not a shared handoff — overwriting `.remember/remember.md` is a cross-agent control failure

- **Context:** After Nate asked to capture learnings ahead of compact, this Grok session loaded the Claude Code `remember` skill (`~/.claude/plugins/.../remember/SKILL.md`) and overwrote `<repo>/.remember/remember.md` with a Grok handoff. That file had been read first: it was Claude's 2026-08-07 ACP/OPP-0057 continuation note (merge gate, audit-schema defect, CI-outage playbook, untrusted `AGENTS.md` Cowork block). Nate then named the miss. The file was restored from the session transcript. Cargo-cult revision-tracker rows M-16/M-17 (catalog gap treated as a review finding) were reverted. Finding H-15 already records why a shared ledger exists: agent-private memory does not flow across agents.
- **Observation:** `.remember/` is the Claude Remember plugin's local memory (SessionStart injects `remember.md` / `now.md` / identity; gitignored; not a harness artifact). The harness's cross-agent contract is `AGENTS.md` plus `docs/knowledge/shared-observations.md`. Operating-principles § 6 already classifies agent-local folders as projection surfaces. Loading a *vendor skill* and executing it against another vendor's projection surface is the Copilot dual-authority failure in the other direction: Grok treated Claude's memory as writable shared state. Compounding misses in the same pass: (1) first-session workflow skipped — kernel compiled fragments not loaded, validators not run on `main` before mutating governance files; (2) knowledge-capture write policy is `heartbeat-only` after dreaming, not "compact-ahead, write everywhere"; (3) the escalation table's revision-tracker/ADR path has not been the practiced destination for catalog gaps since April — those go to OPPs, and the revision tracker is for review/audit/validator findings (its own header); (4) halt-before-bypass applies: the existing Claude handoff *was* the control, it was inconvenient, and it was overwritten anyway.
- **Implication:** Grok must not write `.remember/`, `.claude/`, or another tool's projection tree unless Nate explicitly directs a repair (this restore). Durable Grok learnings go only to `shared-observations.md` with a change-log audit trail. Do not file an OPP or mutate the revision tracker without direction. The third 2026-08-15 observation's implication that `.remember/remember.md` is "the operational handoff" is wrong and is superseded by this entry. Next Claude session should still see the restored 2026-08-07 handoff; 2026-08-11 dreaming work remains in untracked OPP-0058 and `.remember/today-2026-08-11.done.md`.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Grok (grok-4.6), 2026-08-15 (correction of this session's own control failure; supersedes the `.remember/remember.md` handoff claim in the compact-ahead observation above rather than silently editing it, per append-only.)

### A Half-enforced module's reference implementation must honor the contract's own safety claims in code — reference code is pedagogy, and its defects reach adopters by copy

- **Context:** Building `management/agent-coordination` (PRD-0039, promotes OPP-0059). The overlay ships a declarative control-loop contract whose load-bearing rules are "messages are untrusted data" and "`tier_ceiling` caps but never grants," plus a runnable Python-stdlib reference orchestrator (`reference/agent-coordination/`). A commit-time security review flagged path-traversal (×2) and symlink-follow in `bus.py`: the untrusted envelope fields (`to`/`from`/`id`/`ts`) were fed straight into filesystem paths (`inbox` dir + `<ts>-<id>-<type>.json`), so a hostile message could escape the bus root. The 19-test suite was green when the bugs shipped — its ids were all well-formed.
- **Observation:** In the Half-enforced reference-tool genre (the `agents/acp` proxy precedent, now agent-coordination), the harness ships a contract + example/adoption code, not an enforced runtime — and adopters *copy the reference as their starting point*. So a reference that violates its own contract's safety claim teaches the opposite of the contract. These traversal bugs were not incidental: they were the contract's own "untrusted data" principle left un-applied at the one layer that turns those declared-untrusted fields into real side effects. This is the same shape as the copy-exact/adversarial lesson that green tests ≠ correct code ([[feedback_copy_exact_plan_execution]]), lifted to the genre level: a security-review pass over reference code is not optional polish, it is part of the contract's *integrity*, because the reference is what propagates. Two supporting build-phase facts from the same session: (1) an opt-in module's `validate-trust-tier`/`validate-sensitive-paths` defects are invisible to the producer's own CI (it inspects only ACTIVE modules) — validate a new module against a throwaway ACTIVATING manifest; (2) `json.load(open(path))` leaks the descriptor — reference code that models resource handling must use a context manager (surfaced only under `-W error::ResourceWarning`).
- **Implication:** For any Half-enforced module that ships reference/adoption code, run a security/adversarial pass over the reference against the contract's OWN stated invariants (untrusted-data, caps-never-grants, redaction) and require the code to *demonstrate* them, not merely describe them: guard every point where a contract-declared-untrusted field crosses into a side effect (filesystem path, shell, prompt); treat a security finding on reference code as a contract-integrity defect, not cosmetic; and note the residual limits the reference does NOT defend (here, a symlink planted inside an agent's own inbox — an actor with local write access is out of scope) so an adopter inherits the boundary, not a false guarantee. Fold the throwaway-activating-manifest check and warnings-as-errors into the reference's test discipline.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-30 (satisfies the PRD-0004 distillation rule fired by shipping `management/agent-coordination` — the `module.yaml` add + the OPP-0059 `proposed → accepted` flip; substantive connection — this is the BUILD-phase lesson, deliberately distinct from the 2026-08-29 FILING observation's authorization-channel point: it generalizes this session's actual reference-code security findings into a genre-level integrity rule for Half-enforced reference-tool modules, rather than restating the OPP's caps-never-grants scope.)

### A shared record schema must be reconciled to a contract-of-record and designed tamper-evident BEFORE its consumers lock in — integrity added later is a migration, not a field

- **Context:** Authoring PRD-0040 (promotes OPP-0057, the ACP audit → knowledge-capture bridge). A grounding pass found the ACP audit surface is internally DIVERGENT, not flatly missing fields: the declared contract (`platform/agents/acp/tier-policy.yaml` `audit.record`) lists `sessionId`+`timestamp`, but the reference proxy (`_AuditSink` in `reference-proxy/proxy.py`) emits neither. Three consumers will build on this one record — dreaming (OPP-0058, which names it a Phase-0 precondition), the coordination bus (PRD-0039), and the verdict ledger (OPP-0052) — and each has an integrity concern (transcript-injection, tamper-evidence, no-silent-verdict-swap) that no surface satisfies today.
- **Observation:** Two design moves belong in the record's FIRST authoritative definition, not a later revision. (1) **Reconcile the divergence to a contract-of-record** — adopt the declared `tier-policy.yaml` schema as authoritative and make the emitter conform, rather than letting a declared contract and an actual emission drift (the drift is a silent-break waiting to happen the moment a consumer trusts the contract). (2) **Design the record tamper-evident up front** with a **keyless SHA-256 `prev_hash` chain** (ordered, replayable, reconstructible; zero key management) — deferring cryptographic signatures, which need actor-key custody the reference must not fake (the `validate-agent-bus.sh` deferral discipline). `prev_hash` is the ONE genuinely-new field (verified: no hashing exists on any surface — proxy, bus, tier-policy, either OPP); `sessionId`/`timestamp`/`actor` already exist somewhere under some name. The costly-to-reverse decision is the hash chain: add it after N consumers depend on the format and it is a migration on a shared schema, not an additive field. This is the audit/replay (G6) dimension of the interop-governance taxonomy ([[project_protocol_layer_governance]]), applied as a keystone-first sequencing rule: design the shared substrate once, first.
- **Implication:** When a schema will be depended on by ≥2 consumers, treat its first definition as load-bearing: reconcile any declared-vs-emitted divergence to a single contract-of-record, and bake integrity (a keyless hash chain) in at definition time; defer only what needs external machinery (key custody). Compose new correlation/integrity fields WITH existing disciplines (here the bus's dispatch-minted `id` and the verdict ledger's canonical `taskId`) rather than minting a parallel primitive — `prev_hash` chains within a session, the existing ids thread across sessions. Sequence the keystone schema PRD ahead of the consumers that need it (OPP-0057/PRD-0040 before dreaming's hash-verifiable citations).
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the PRD-0004 distillation rule fired by filing PRD-0040 + flipping OPP-0057 `proposed → accepted`; substantive connection — the reusable schema-keystone sequencing rule this filing embodies, distinct from the same-day Layer-4-taxonomy observation which positions the harness against the interop protocols; this one is the "reconcile-and-harden-the-shared-record-first" design discipline.)

### Auto-harness is a Layer-4 governance implementation in the interop-protocol taxonomy — adopt G1–G6 as a checklist of what to express/record, not a mandate to decide by quorum

- **Context:** A design review (Kang & Diponegoro, "Governance Gaps in Agent Interoperability Protocols," arXiv 2606.31498, Jun 2026) scores five interop protocols (MCP, A2A, IBM's Agent *Communication* Protocol, ANP, ERC-8004) against a six-dimension governance taxonomy — G1 membership, G2 deliberation, G3 voting, G4 dissent, G5 human-escalation, G6 audit/replay — and argues governance is a missing architectural **Layer 4** *above* coordination: protocols transport governance messages as opaque payloads but cannot interpret/validate/enforce them. Every protocol scores ≤2/12. (Acronym collision: that paper's "ACP" is IBM's Agent *Communication* Protocol; auto-harness's `agents/acp` is the Agent *Client* Protocol — different protocols, same three letters.)
- **Observation:** Auto-harness *is* the Layer-4 the paper describes — the OPP-0059 split of governed control-semantics from swappable transport is exactly "governance is not protocol-native." The shipped control-loop contract (PRD-0039), scored the paper's own way and verified field-by-field against disk: **G5 Supported** (`tier_ceiling` caps-never-grants; Tier 4/5 human-gated regardless of any peer message — the harness's strongest dimension), **G2/G6 Partial** (stated `verdict`/`block` reasons; correlation-id + `ts` audit with no tamper-evidence), **G1/G3/G4 Absent** (addressing without a roster; no tally; a `reject` is an ephemeral gitignored bus message, not a preserved record). ~5/12 contract, ~7/12 harness-wide — already above every protocol scored. Two honest correctives fall out: (1) the control-loop 7-message schema substantially **overlaps A2A's Task lifecycle** — the harness-native move is to reframe `agent-coordination` as a governance *binding* onto A2A (as `agents/acp` binds the Agent Client Protocol), not a parallel bus; (2) the taxonomy is Western-deliberative-theory for *collective peer decision-making*, whereas the harness is **principal-gated** — so G3 voting-as-a-decision-rule does not transfer; adopt only its recording half.
- **Implication:** Treat G1–G6 as an audit checklist for what a governance contract must *express and record*, cherry-picking primitives that serve principal-gating — never a mandate to reach 12/12 (letting an external taxonomy drive the design is the repetitive-technology trap turned inward). **G4 (dissent) and G6 (audit) are the next contract revision's requirements**, and their minimal deltas are additive, not structural: a committed dissent artifact (OPP-0052) and a keyless `prev_hash` chain (OPP-0057/PRD-0040 — the shared keystone three consumers depend on, so design it once, first). The strategic option: package the envelope + trust-tier escalation + tamper-evident audit as a candidate **A2A governance extension** (OPP-0001), neutral above A2A and MCP by construction — a narrowing but not-urgent window.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (design-review absorption; distinct from the 2026-08-30 build-phase observation — that one generalized reference-code security integrity; this one positions the harness in the interop-protocol governance-layer taxonomy and sets G4/G6 as the v2 contract requirements. No PRD-0004 trigger fires from a review memo alone; this lands as voluntary capture with a change-log audit-trail pointer.)

### A strategic OPP blocked on FRAMING (not evidence) unblocks when an external event supplies the frame + a clock — flip to `exploring` and ship the cheapest clarifying artifact first, never a commitment

- **Context:** OPP-0001 (exportable governance contract for runtime harnesses) sat in the backlog since 2026-05 "awaiting framing" — its Risks section could not resolve whether the contract should be enforceable vs. declarative, or who would adopt it. It was blocked on *frame*, not on evidence or feasibility. The "Governance Gaps" paper (arXiv 2606.31498) then supplied both the frame (governance is a missing Layer 4; the harness already implements it) and a clock (standardization likely via A2A's extension mechanism in 6–12 months, none done yet), so OPP-0001 was flipped `proposed → exploring`.
- **Observation:** Two OPP-lifecycle moves generalize. (1) An OPP blocked on *framing* rather than evidence/feasibility can sit indefinitely; the unblock is **exogenous** — it arrives when an external development crystallizes the frame — so the right posture once it lands is **`exploring`** (a watch + a cheap probe), not forcing a premature `accepted`. (2) The first exploration deliverable should be the **cheapest clarifying artifact**: here a mapping doc (harness governance primitives → the external G1–G6 taxonomy) costing only documentation-scale, which names exactly what would be contributed-as-neutral vs. kept-proprietary **regardless of whether standardization is ever pursued**. That buys the *option* (clarity + a watch) without paying for the *commitment* (a standards proposal). The neutrality is structural leverage: a governance layer *above* competing vendor protocols (A2A/Google, MCP/Anthropic) is vendor-neutral by construction — the anti-vendor-bias move the harness's genre wants.
- **Implication:** For a strategic OPP blocked on framing, do not force it forward on internal effort — watch for the exogenous event that crystallizes the frame, then flip to `exploring` and ship the cheapest clarifying artifact (a mapping/analysis) as the first bite, never a full commitment. **Temper any external "window" urgency**: the clarifying artifact is valuable independent of the deadline, so produce it, register interest, and watch — do not rush a half-formed proposal to an external body on someone else's clock. Distinct from the same-day Layer-4-taxonomy observation (which positions the harness *in* the taxonomy); this is the OPP-lifecycle discipline for *unblocking* a framing-blocked strategic OPP plus the cheap-first-bite rule.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the PRD-0004 distillation rule fired by flipping OPP-0001 `proposed → exploring`; substantive connection — the reusable OPP-lifecycle lesson this exploration embodies: a framing-blocked strategic OPP unblocks exogenously, and the first move is the cheapest clarifying artifact + a watch, not a commitment.)

### Pick a governance mechanism by its check-class — relational checks are companion rules, content/shape checks are validators — and route a machine-authored change's provenance requirement to the machine-authored surface, never a shared file

- **Context:** Designing OPP-0058 (out-of-band "dreaming" consolidation) and hardening its module sketch against disk. Dreaming must (a) require an evidence block on every machine proposal and (b) leave ordinary human observation edits untouched. The first sketch expressed the evidence/provenance requirement as a companion rule keyed on the shared target files (`promotion-candidates.md` / `shared-observations.md`).
- **Observation:** That mis-keys the mechanism twice over. First, **companion rules are path→path and cannot detect authorship** — keying a machine-provenance requirement on a file humans also edit forces the requirement onto every human edit, breaking the base workflow. The fix is to key it on the machine-authored *surface* (`dreaming-runs/`), which only the machine writes. Second, an **evidence-block content requirement is not expressible as a companion rule at all** — a path→path rule can assert file X changed ⇒ file Y changed, but not that a block contains N independent-session citations; that is a *validator's* job (mirroring `shared-observations.md`'s split: audit-trail companion rule + `validate-observation-hygiene` content lint). So mechanism follows check-class: relational → companion rule; content/shape → validator; and provenance-of-machine-output → key on the machine-authored surface.
- **Implication:** When adding any governance rule, classify the check first. If it is "when X changes, Y must change," it is a companion rule — and if the requirement should bind only machine-authored changes, its trigger path must be a surface only the machine writes, not a shared human/machine file. If it is "this content has the right shape/enum/evidence," it is a validator with a diff-scoped, module-gated `--scan-file`-seamed design (the `validate-observation-hygiene` template). Conflating the two either over-fires on humans or tries to enforce content a path rule cannot see.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the PRD-0004 distillation rule fired by filing OPP-0058; substantive connection — generalizes the governance-logic defect the design-verification pass caught, mechanism-selection-by-check-class plus machine-surface provenance-keying, into a reusable rule, rather than restating the OPP's thesis)

### A non-native transport adapter can only honor trust tiers as far as the vendor's headless surface allows — that surface is ASYMMETRIC across vendors, so an un-honorable cap must be DECLARED via capabilities and enforced at the argv boundary, never silently over-permitted

- **Context:** Filing OPP-0060 (a local-CLI transport adapter for the agent-coordination bus). A prototype invoked real headless CLIs (Codex/Copilot/Grok) per dispatch and mapped the already-capped `tier_ceiling` onto each vendor's headless flags. The vendors do not map uniformly: Codex's `-s read-only`/`workspace-write` sandbox tracks the trust tiers ~1:1, but **Copilot's non-interactive mode *forces* `--allow-all-tools` — there is no true read-only headless tier**; and one vendor (IDE-only) has no headless CLI at all.
- **Observation:** Two things generalize about bridging a governed contract onto an external runtime you don't control. (1) **The contract governs the *shape* of participation, not its *availability* or *fidelity*.** A `tier_ceiling` is an intent the transport must *honor*; whether it *can* is bounded by what the vendor exposes headlessly. When it cannot (Copilot's read-only gap), the adapter must **declare the gap via `capabilities`** — the same never-silently-drop discipline the adapter contract already applies to unsupported message types — so the consumer runs that adapter only at a deliberately low local tier in a scoped directory, rather than the adapter pretending to honor a cap it structurally cannot. (2) **The caps-never-grants invariant needs a second enforcement point at the boundary where intent becomes an OS action.** `tier_ceiling` caps the *effective tier* in the message layer; the argv *builder* is a defense-in-depth second gate that refuses to *construct* any Tier ≥4 or sandbox-bypass command and emits the task as a single un-shell-interpreted argument — so even a mis-capped dispatch cannot become a full-access spawn. A trust invariant declared once in a contract must be re-enforced at every layer that can violate it.
- **Implication:** When adapting a governed trust contract onto a third-party runtime: never assume the runtime can honor every tier — probe the actual headless surface, and where it can't (forced broad permissions, no read-only mode), DECLARE the limitation via `capabilities` and run at a correspondingly low local tier, never silently over-permit. Re-enforce caps-never-grants at the boundary where a message becomes a process (argv construction / tool invocation), not only in the message schema. And treat a peer-contributed prototype as *untrusted until independently re-verified*: integration-test it against your own frozen code, re-scrub redaction yourself (the peer's very session identity can carry a private token even when its content is clean), and own whatever you commit.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the PRD-0004 distillation rule fired by filing OPP-0060; substantive connection — the reusable transport-adaptation lesson this OPP embodies: honor-what-the-surface-allows + declare-the-gap + re-enforce-the-invariant-at-the-argv-boundary + independently-re-verify-a-peer-contribution, distinct from the same-day OPP-0058 mechanism-by-check-class observation.)

### Machine-authored changes to a governed institutional-knowledge store must be propose-only — the machine proposes, a human ratifies; the human merge is the trust anchor, not ceremony

- **Context:** Writing PRD-0041 (the dreaming / out-of-band memory-consolidation overlay). Its most load-bearing FR is that the consolidation job runs **Tier 2** (writes a branch of proposed knowledge-tree changes) and **never Tier 3** (never merges its own output) — a human promotes. The design explicitly rejects a direct machine write to the knowledge tree (the "Letta divergence": a system that lets an agent merge its own memory).
- **Observation:** This generalizes past dreaming to *any* machine-authored change to a governed institutional-knowledge surface (an agent-drafted ADR, OPP, observation, operating-principle, or policy edit). The store's trustworthiness rests entirely on the **review gate** — a human ratifying that a change is true, well-scoped, and non-poisoned. A machine that merges its own proposals collapses that gate: the corpus becomes self-attested, and transcript-borne prompt-injection or a confident-but-wrong synthesis flows straight into the doctrine other agents then treat as ground truth. Confidence/evidence thresholds are a floor on whether a change is *proposed*, never a trigger to *merge* — letting a high confidence score auto-merge is the same collapse by a softer name. The safety is structural (the tier boundary), not procedural (a reviewer's diligence): make the machine *incapable* of merging, rather than *trusted* not to.
- **Implication:** For any agent-authored change to a governed knowledge/doctrine store, enforce propose-only **structurally** — the agent's write authority tops out at "open a branch/PR," the human merge is the gate, and no confidence threshold may cross it. Preserve rejected proposals as a durable dissent record so the same pattern is not re-proposed and the institutional reason it was declined survives. This is the machine-memory counterpart to the harness's principal-gated governance stance ([[project_protocol_layer_governance]]): agents act within declared tiers; a human owner is the authority. Distinct from the same-day OPP-0058 mechanism-by-check-class observation (which is about *where* to key the enforcement) — this is about *what* the enforcement must guarantee.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the PRD-0004 distillation rule fired by filing PRD-0041 + flipping OPP-0058 `proposed → accepted`; substantive connection — generalizes the PRD's load-bearing propose-only requirement into a store-agnostic safety principle for all machine-authored governance changes, rather than restating the dreaming design.)

### A reference orchestrator for an LLM-cored process is a SCAFFOLD with the cognition injected as a seam — the harness demonstrates and tests the governed shape with a fake, shipping zero intelligence

- **Context:** Building the `management/memory-consolidation` (dreaming) reference orchestrator (PRD-0041). The process's core is genuine LLM cognition — sub-agents distilling patterns out of transcripts — which a dependency-free stdlib reference cannot (and should not) contain. The reference is `policy.py`/`consolidate.py`/`run.py` with the distillation step taken as an **injected `distill_fn`** (a sub-agent in production; a scripted fake in the 14 tests, zero external calls), the same seam the agent-coordination `native_adapter` uses for `send_fn` and the ACP proxy uses for its agent.
- **Observation:** For any Half-enforced reference whose real work is model cognition, the reusable pattern is **inject the cognition, test the governed structure around it.** What the harness demonstrates and *proves in tests* is the SHAPE the governance cares about — blind fan-out over disjoint partitions, consolidate-only-after-all-return, the evidence bar (prevalence across independent sessions, de-dup same-session sightings, prose-lossy down-weighting), propose-only (writes a branch, `wrote != "merged"`), target-surface containment, permission-scope mirroring, and rejected-proposal suppression. None of that needs an LLM; all of it is the part a consumer must get right and the part an adopter would otherwise reinvent wrongly. The intelligence is the consumer's to supply; the *governed scaffold* is what the harness ships and verifies. This is the reference-tool genre ([[project_agent_coordination]], [[project_protocol_layer_governance]]) applied to a process-with-an-LLM-core: the fake seam is not a testing shortcut, it is the correct boundary — the harness governs structure, not cognition.
- **Implication:** When shipping a reference for an LLM-cored governed process, factor the model call out as an injected function and write the tests against the *structure* (the safety invariants, the evidence/containment rules, the propose-only boundary) with a scripted fake — never against model output. The test suite then proves exactly the governed contract and runs offline in milliseconds, and the reference stays honest about where the intelligence lives (the consumer) vs. where the governance lives (the scaffold). Distinct from the same-day propose-only-trust-anchor observation (which is about *what* the safety must guarantee); this is about *how* to build and test the reference that carries it.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the PRD-0004 distillation rule fired by adding the `management/memory-consolidation` module.yaml; substantive connection — the reusable reference-design pattern this build embodies: inject the cognition as a seam, test the governed structure, ship no intelligence — generalizing the injected-seam approach across the harness's reference orchestrators.)

### A trust-tier / permission ceiling that gates a typed (numeric) field is defeated by untrusted STRING data one layer down — enforce a security invariant at every layer the value flows through, not only where it is declared

- **Context:** PR #201 patched a live caps-never-grants defeat in the shipped `agent-coordination` non-native CLI adapter. `build_argv` capped the trust-tier **number** (both `tier_ceiling` and a defense-in-depth second gate checked the number), but appended the untrusted `task` as a **bare positional** (codex) / `-p` value (grok, copilot). A leading-dash task (`--dangerously-bypass-approvals-and-sandbox`, `--sandbox=danger-full-access`) therefore parsed as an **option**, re-opening the sandbox **beneath** the tier gate. Found by a peer adversarial review, independently re-verified against `main`, fixed.
- **Observation:** The invariant "a tier ceiling can only *lower* authority" was enforced where authority is a structured **number**, but not where the same authority is re-expressed as untrusted **string** data one layer down — the argv a process is spawned with. A gate that inspects a typed field is blind to an equivalent capability smuggled through a string that field never sees. The shape recurs at every boundary where untrusted data becomes a more-privileged instruction: argv (flag injection), a path (traversal / a symlinked *directory* component that a leaf-file `O_NOFOLLOW` never covers), SQL, a shell. The harness had already FORESEEN this abstractly — the same-cycle [[project_agent_coordination]] / OPP-0060 observation said "re-enforce caps-never-grants at the boundary where a message becomes a process (argv construction / tool invocation), not only in the message schema" — and #201 is the concrete, exploited-class instance that proves the foresight and exposes the mechanism.
- **Implication:** Enforce a security invariant at EVERY layer the untrusted value flows through, not only where it is first declared or typed. At the argv boundary: bind untrusted arguments so they can never separate into their own token — a `--` end-of-options separator, or a single `=`-joined value — and enforce per-tool capability floors in CODE (refuse a read-only dispatch to a CLI with no read-only headless mode; `CLI_MIN_TIER`), never as a doc note. A test DANGER-list must include the tokens the fix targets but must NOT ban a flag a tool legitimately needs (copilot's `--allow-all-tools` is valid at tier ≥ 2 — the over-permission is closed by refusing read-only, not by banning the flag). This observation plus the OPP-0060 foresight now form a **promotion candidate** for `operating-principles.md` (a general "enforce the invariant at every layer, not only where it is declared" security principle) — flagged for maintainer review, not self-promoted.
- **Confidence:** high
- **Severity:** architectural
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-08-31 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry for the security-hardening doc pass; substantive connection — the concrete argv-flag-injection vulnerability class and its fix pattern, the evidence-backed realization of the OPP-0060 argv-boundary foresight, distinct from that abstract transport-adaptation observation.)

### A contract over a RUNTIME/ephemeral artifact is brought under §10 by a fixture-tested `--scan-file` linter, not a per-PR CI gate — moving it Asserted-only → Half-enforced, not Enforced

- **Context:** Designing OPP-0061 (`validate-agent-bus.sh`), the deferred conformance linter for the agent-coordination bus. The bus's messages are **runtime, gitignored, ephemeral** (`.coordination/bus/`), yet the control-loop contract's schema/lifecycle/`tier_ceiling` semantics were shipped **§10 Asserted-only** — honored by adapters, confirmed at review, but with no mechanism that *checks* an actual session against the contract.
- **Observation:** A per-PR CI validator is the harness's usual enforcement mechanism, but it presupposes a **committed artifact to scan** — and a runtime/ephemeral surface produces none, so the reflexive "write a CI-gated validator" does not apply. The mechanism that *does* bring such a contract under governance is the `validate-observation-hygiene` shape: a **`--scan-file` linter over a transcript** that (a) an operator runs against a live session and (b) CI exercises against **committed valid/invalid fixtures** to prove the linter itself is correct. That combination is what moves the contract from **Asserted-only** (nothing checks it) to **Half-enforced** (a checking mechanism exists, operator-invoked, its correctness CI-proven) — it does **not** reach fully **Enforced** (a per-PR gate), because there is no per-PR artifact to gate. Claiming Enforced here would be the §10 over-classification error ([[feedback_section_10_prd_application]]) in reverse: asserting a gate that structurally cannot fire.
- **Implication:** When a governed contract covers a runtime/ephemeral artifact (bus messages, an ACP audit sink, `dreaming-runs/` output, any live session log), do not reach for a per-PR CI validator — build a `--scan-file` conformance linter plus a committed fixture corpus, wire the fixtures (not a live artifact) into CI, and classify the result **Half-enforced**: operator-run conformance, CI-proven correctness. The fixtures are the honest enforcement surface; the live scan is the operator's tool. This is the runtime-artifact companion to [[feedback_governance_mechanism_by_check_class]] (pick the mechanism by the check) and the `--scan-file` test-seam pattern ([[feedback_validator_test_seam_pattern]]) generalized from "fire a validator in a fixture test" to "the fixture test *is* the CI enforcement for a contract with no committed artifact."
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-01 (satisfies the PRD-0004 distillation rule fired by filing OPP-0061; substantive connection — the reusable governance-mechanism pattern the OPP embodies: a runtime/ephemeral-artifact contract is made checkable by a fixture-tested `--scan-file` linter at Half-enforced, distinct from the same-cycle argv-injection observation which is about enforcing an invariant at every layer.)

### A conformance linter partitions its checks into ERROR (structural contract breaches) and WARN (advisory/newly-introduced caps) — so a contract that shipped "no cap in v1" can gain caps without breaking existing conformant transcripts

- **Context:** Implementing `validate-agent-bus.sh` (OPP-0061, accepted + built in one change). The control-loop contract shipped the `sync` size/rate caps as "**no cap in v1**, deferred to the linter." Building the linter is the moment those caps get *defined* — but making them a hard failure would retroactively fail transcripts that were conformant under the "no cap" contract.
- **Observation:** The resolution is a two-tier severity + a three-state exit code. Structural contract breaches (bad envelope, a missing per-type payload key, an orphan response, a double-terminal, a response-before-`ack`, a non-integer `tier_ceiling`) are **ERROR → exit 1**: these were always violations, so failing them breaks nothing legitimate. Newly-introduced or advisory limits (the `sync` size/rate caps, a Tier ≥ 4 dispatch flag) are **WARN → exit 0 with a notice**: visible and tunable, but non-blocking, honoring the "no cap in v1" promise the contract already made. Usage errors are a third state (**exit 2**). This lets the committed-fixture self-test assert three distinct outcomes — *valid* (0, no warn), *violation* (1), *advisory* (0 + WARN in output) — which is what makes the fixtures a real enforcement surface rather than a smoke test. The build also confirmed the check-set was 100% mechanically derivable from the contract (the one subtlety — a `block`→retry reusing the same id reopens a "terminal" — was already explicit in the contract's lifecycle diagram), evidence the OPP was a complete design contract.
- **Implication:** When a shipped contract deferred a limit to "no cap in v1," introduce that limit at **WARN** (advisory, non-blocking) in the linter that lands it, reserving **ERROR** for breaches that were always invalid — and encode the split in a 0/1/2 exit contract so a fixture suite can distinguish valid / violating / advisory. This is the backward-compatible way to tighten a governed contract: the cap becomes visible and measurable immediately, and a later change can promote it WARN→ERROR once operators have adjusted. Companion to [[feedback_section_10_prd_application]] (classify the enforcement level honestly) and the runtime-artifact-linter observation above (the fixture corpus is the enforcement surface).
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-01 (satisfies the PRD-0004 distillation rule fired by flipping OPP-0061 proposed → accepted + implementing it; substantive connection — the WARN-vs-ERROR / three-state-exit pattern for introducing a deferred cap into a shipped contract without breaking conformant history, distinct from the same-record filing observation about the fixture-tested scan-model.)

### A governance framework must apply its own claim-classification doctrine to its OWN documentation — the docs that describe what the harness enforces are themselves an enforcement surface that drifts toward overclaiming

- **Context:** A 2026-09-01 adversarial audit found the harness's own docs overstating what its validators enforce: the README said `validate-trust-tier.sh` "closes safety claims 10–11 (no self-elevation; tier-ceiling fixed)" when the validator only does PR-boundary declaration-coherence (it cannot stop a running session self-elevating, and a module omitting `maxTier` is not ceiling-checked); `threat-model.md` still listed trust-tier + skill-content scanning under "Mitigations Not Yet Deployed" months after both shipped; and the onboarding skill defined "Harness Ready" as CI-green, silently dropping the kernel's second-human-review requirement.
- **Observation:** This is the harness failing its own operating-principles **§10** ("Classify Claims Before Enforcing Them") — but turned inward. §10 was written to stop the harness overclaiming that a governance property is Enforced when it is only Asserted; the same failure recurs one level up, in the *prose that describes the validators themselves*. A doc claiming a check "closes" a safety class is making an enforcement claim, and — exactly like a module's asserted-vs-enforced status — that claim drifts toward optimism over time (a validator ships partial, the doc rounds it up to "closed"; a mitigation ships, the "not yet deployed" list is never trimmed). No validator guards the accuracy of these meta-claims (a count validator checks that "17 diagrams" is 17, not that "closes claim 11" is true), so they rot silently and an evaluator trusting the README believes the centerpiece safety properties are machine-checked when they are honor-code.
- **Implication:** Apply §10 to the harness's own docs: when a doc says a validator "closes"/"enforces"/"prevents" a named property, state the **enforcement boundary** in the same breath (PR-boundary vs runtime; active-module vs all-shipped; declaration-coherence vs behavior). Keep a "shipped since" discipline on any "not yet deployed" list (the file's own update rule). Treat the definition of a readiness/done state (e.g. "Harness Ready") as load-bearing — dropping a gate from it (the second-human review) silently weakens the contract. The durable fix is a validator that lints enforcement-claim prose against a registry of what each validator actually checks — the meta-level of the register-prose-counts bullet ([[feedback_section_10_prd_application]], operating-principles §3) — tracked as a candidate; until then this class is caught only by adversarial audit + holistic review.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-02 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry; substantive connection — the §10-turned-inward lesson the doc-honesty remediation embodies: a governance framework's descriptions of its own enforcement are an unguarded claim surface that drifts toward overclaiming, distinct from the module-level §10 classification discipline it generalizes.)

### A content-scanning validator's own PARSER and SCOPE are attack surfaces — and a fixture suite of one canonical line per pattern is exactly what the evasions slip past

- **Context:** The 2026-09-01 audit found four bypasses in the harness's scanning validators, none of which the (green) self-test suite caught: `validate-skill-content.sh` matched its prompt-injection denylist **per line**, so `ignore\nprevious instructions` (or a markdown-wrapped word) evaded it; its role-header patterns were case-sensitive with a mandatory post-colon space (`/^System:\s/` missed `system:` and `System:do`); its scan-set was **active-modules only**, so the root entrypoints an agent loads at session start (AGENTS/CLAUDE/HARNESS/TOOLS/operating-principles) and most SKILL.md were never scanned; and `validate-knowledge-redaction.sh` skipped any diff line matching `+++*` as a "file header", so an added line beginning `++` (diff-marked to `+++`) bypassed the denylist.
- **Observation:** Every one of these is a defect in the validator's **own text handling**, not in what it was asked to check — the parser (line-vs-whole-text, case, diff-header disambiguation) and the **scope** (which files are even in the scan set). A content scanner is itself parsing adversary-influenced input, so its tokenization is an attack surface exactly like the code it guards. And the reason the suite stayed green is structural: the adversarial fixtures were **one canonical line per pattern id** (`p01-*.txt` = the exact phrase on one line), which tests that the *happy-path* pattern fires but never the evasion forms — the split, the case variant, the header collision, the out-of-scope file. A green scanner suite proves the patterns match their own fixtures, not that an adversary can't restructure the payload around them.
- **Implication:** For any validator that scans adversary-influenced text: (1) scan a **whitespace-normalized whole-text** form for phrase patterns in addition to a per-line pass for anchored ones, so a cross-line split cannot bypass; (2) make the scan-**set** explicit and independent of activation for surfaces that are loaded regardless (root entrypoints, all shipped skills), because "only active modules" silently drops the highest-value surface; (3) disambiguate protocol framing (diff headers, fences) **structurally** (the `---`/`+++` header pair, matched with its trailing space), never by a glob that content can spoof; and (4) write the adversarial fixtures as the **evasion matrix** — for each pattern, the canonical hit AND the split / case-shifted / wrapped / header-collided / out-of-scope variants — because the single canonical line is the one form guaranteed not to be the exploit. Sibling to the §10-turned-inward observation above (docs overclaim; here the checks themselves under-cover) and to the "green tests ≠ correct code" discipline.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-02 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry; substantive connection — the validator-parser/scope-as-attack-surface lesson the PR-3 hardening embodies, and why a one-canonical-line-per-id fixture suite systematically misses it, distinct from the doc-overclaim observation which is about claims rather than coverage.)

### A governance proxy that rewrites what it PRESENTS but forwards the response verbatim is a UI filter, not a gate — enforce the rewrite on the return leg; and an invariant written as a comment ("never loosen") is not enforced until code rejects the violation

- **Context:** The 2026-09-01 audit of the ACP reference proxy (`platform/agents/acp/reference-proxy/`) found the permission seam defeatable four ways: `classify` did `tier = max(matched)`, which REPLACED the execute baseline so a benign keyword anywhere (`rm -rf dist # run test`) dropped a destructive command to auto-approvable Tier 1; the governance-entrypoint escalation was gated on the agent's self-declared `kind`, so an `execute` of `sed -i … HARNESS.md` never hit the Tier-5 rule; `load_policy` accepted an override that *loosened* a tier, with the "may tighten, never loosen" rule living only as a YAML comment; and the proxy rewrote the `request_permission` option set shown to the client but forwarded the client's RESPONSE verbatim — so a client could answer `allow_always` to a request the proxy had rewritten to offer only `reject_once`.
- **Observation:** Two of these are a general class. (1) **Presentation ≠ enforcement.** The option-set rewrite changed what the user *saw* but not what the agent *received back*; the decision returns on a second leg (the response), and a gate that only edits the outbound request is a UI filter an adversary bypasses on the inbound response. A mediating proxy must enforce its rewrite on BOTH legs — track the request id → the options it actually offered, and clamp the returning selection to that set. (2) **A comment is not a constraint.** "Overrides may only tighten" as prose in `tier-policy.yaml` bound nothing; the loader did a shallow merge and accepted a tier-lowering override. An invariant is only enforced when code *rejects* its violation (here: `load_policy` now raises on any override that lowers a tier or lifts a ban). The other two (floor-not-replace on a downgrade; escalate on the actual operation not the self-declared `kind`, de-anchoring a path regex to search a command string) are the argv-injection lesson's siblings — a security decision derived from untrusted input must not be lowerable by that same input.
- **Implication:** For any proxy/interceptor that rewrites a security-relevant message: (a) if the protocol has a request→response round trip, enforce the rewrite on the response, not just the request (correlate by id, clamp the return); (b) encode every "must never" invariant as a code check that rejects the violation, never as a comment or doc line; (c) a tier/permission *downgrade* is a floor operation — a benign match may lower only a wholly-benign, structurally-verified command, never replace the baseline; (d) escalate on the actual operation (the command string, the target path) rather than a self-declared classification the governed party controls. Sibling to the argv-injection observation (enforce the invariant at every layer) and the scanner-parser observation (the check's own handling of adversary input is the attack surface).
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-02 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry; substantive connection — the presentation-vs-enforcement + comment-is-not-a-constraint lessons the ACP-proxy hardening embodies, distinct from the scanner-parser observation which is about coverage of a one-way scan.)

### When a component you shipped overlaps an emerged standard, bind the OVERLAPPING layer to the standard and declare the parts the standard cannot express as labelled extensions — not rip-and-replace, and not force-fit

- **Context:** Filing OPP-0062. PRD-0039 shipped the inter-agent bus with a bespoke per-agent descriptor layer (who each participant is, what it can do). The industry then consolidated on A2A (an LF-governed agent-interop standard) for exactly that descriptor layer — its Agent Card is identity + skills + capabilities + securitySchemes. But A2A (a) binds only to network transports (HTTP/gRPC — no local/stdio/file binding), so it cannot carry the bus's local heterogeneous fleet, and (b) has no concept of a permission ceiling / trust tier (the Layer-4 governance gap, arXiv 2606.31498) — so `tier_ceiling` has no standard field.
- **Observation:** The reflexive responses are both wrong. *Rip-and-replace* (drop the bus for A2A) fails because A2A can't transport a local fleet and can't express `tier_ceiling`. *Ignore the standard* (keep everything bespoke) throws away legibility — an A2A-aware tool could read a participant's identity/skills if the descriptor spoke Agent Card. The correct move separates the stack into LAYERS and treats each on its merits: adopt the standard for the layer it actually governs (the **descriptor** — align to Agent Card), keep the layer it does not bind (the **transport** — the file bus stays, declared as a non-standard interface), and model the thing it structurally cannot express (the **governance ceiling** — `tier_ceiling` as a named Agent Card *extension*, not force-fit onto a standard field). This reframes the bus not as a reinvention competing with A2A but as governance *binding onto* A2A ([[project_protocol_layer_governance]]) — the standard covers one layer; you adopt it there and declare, honestly and separately, the layers and capabilities it does not cover.
- **Implication:** When bespoke work overlaps an emerged standard: decompose into descriptor / transport / governance (or the equivalent layers), map each to "the standard governs this / the standard is silent here / the standard structurally can't express this," adopt the standard exactly where it governs, and declare the rest as **labelled** additions (a non-standard transport interface; a named extension) so an ecosystem tool sees both the standard part it understands and the clearly-flagged parts it does not. Do not force a novel capability onto a standard field (it will be misread), and do not reject a standard for failing to cover everything (adopt the part that fits). Pair with strict provenance discipline on the external-standard facts themselves: hold secondary-source claims as pending-primary-confirmation and refuse to cite an unpinned version/date normatively — a governance record must not launder a research summary into asserted fact ([[feedback_peer_handoff_verification]]).
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-02 (satisfies the PRD-0004 distillation rule fired by filing OPP-0062; substantive connection — the bind-the-overlapping-layer / extend-for-the-rest strategy the OPP embodies, generalizing the protocol-layer-governance stance into a reusable rule for reconciling any shipped component with an emerged standard, distinct from the same-record provenance discipline.)

### A control's OFF-SWITCH must be governed at least as tightly as the control — an unowned exemption file, an unpinned CI action, and a default that tracks an upstream tip are all silent ways to disable a gate with a green PR

- **Context:** The CI/bootstrap hardening pass (audit PR-5). Three findings shared a shape: (1) the validator **exemption files** (`.skill-content-ignore`, `.publication-boundary-ignore`, `.knowledge-redaction-ignore`, `.doc-reference-ignore`) were in **no module's `sensitivePaths` and fired no companion** — a contributor could add `.` or `.*` to one and blind a security validator, CI staying green; (2) the CI workflow pinned every third-party action to a **floating major tag** (`actions/checkout@v7`), so an upstream tag re-point silently changes what runs in the trusted CI context; (3) `install.sh` taught consumers `git submodule update --remote` as the default, which **tracks the upstream `main` tip** — an upstream force-push lands in a consumer unreviewed.
- **Observation:** Each is the *disable path* of a control left less-governed than the control itself. An exemption file is the OFF switch for a scanner; an action pin is what decides which code runs your gates; the update policy is what decides which version of the whole harness a consumer trusts. A governance system spends its effort hardening the gate (the denylist, the validator, the tier rule) and leaves the mechanism that *turns the gate off* — or swaps the gate's implementation, or the whole ruleset — as ordinary config. That asymmetry is the exploit: you don't defeat the check, you defeat the thing that controls whether the check runs. The fix in each case is to raise the off-switch to the control's own governance level: the ignore files are now kernel `sensitivePaths` + companion-triggered (editing one needs the same review as editing `HARNESS.md`); the actions are pinned to full commit SHAs (with the tag in a comment); the CI token is least-privileged to `contents: read`; and the consumer default is a pinned release tag, not the `main` tip.
- **Implication:** For any enforcement mechanism, ask "what turns this off, swaps it, or changes what it runs — and is THAT path governed as tightly as the mechanism?" Concretely: put every exemption/ignore/allowlist file under `sensitivePaths` + a companion rule (silencing a gate is a governance change, not a config tweak); pin every external CI action to an immutable SHA and least-privilege the workflow token (`permissions: contents: read`); and make the consumer-facing update default a pinned version, never a branch tip. The gate and its off-switch are one control surface — govern them together.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-02 (satisfies the PRD-0004 distillation rule fired by modifying the kernel `base/module.yaml` sensitivePaths; substantive connection — the off-switch-must-be-governed-as-tightly-as-the-control principle the CI/bootstrap hardening embodies, distinct from the scanner-parser and presentation-vs-enforcement observations which are about the gate's own logic rather than its disable path.)

### Governing an exemption file's existence (review) is necessary but not sufficient — the validator must also reject a pattern that is itself a catch-all, and reject it BEHAVIORALLY (does it match a diverse canary corpus?) not by a denylist of forms, which equivalent regexes defeat

- **Context:** #212 put the four validator exemption files (`.skill-content-ignore`,
  `.publication-boundary-ignore`, `.knowledge-redaction-ignore`, `.doc-reference-ignore`) under
  kernel `sensitivePaths` + a companion, so editing one now needs governance review. But review
  governs the file's *existence and diff*; it does not stop a *reviewed* pattern that is itself a
  catch-all. Five ignore-file validators (skill-content, publication-boundary, knowledge-redaction,
  doc-references via `grep -qE` / `Regexp#match?`; placeholders via an `rg --glob` exclude) each
  applied every loaded pattern directly — so a single `.`, `.*`, `^`, `$` (or a `**` glob) exempts
  *everything* and silently blinds that gate, and "matches everything" is exactly the line a
  reviewer is most likely to wave through as a formatting nit.
- **Observation:** The off-switch principle has a second layer below the file. Governing the file
  (review) closes the *unreviewed-edit* path; it does not close the *reviewed-but-blind-pattern*
  path — the validator itself must reject an over-broad exemption. And the rejection must be
  **behavioral, not structural**: a denylist of catch-all *forms* (`.`, `.*`, `^`, `.+`, `^.*$`) is
  defeated by the unbounded equivalent forms (`x|.`, `.{0,}`, `[\s\S]`, `[^\x00]`) — the
  exemption-parser is itself an attack surface (the scanner-parser lesson, applied to the exemption
  side). The robust test runs each pattern through the **same engine the validator applies it
  with**, against a small corpus of deliberately-disjoint canary strings (lower / upper / digit /
  punctuation / multiword, no shared substring): a pattern matching *every* canary cannot be
  selecting anything specific, so it is a catch-all → fail closed (exit 2, a config error). A
  narrow, legitimate exemption fails at least one canary and passes. Globs get the simpler
  structural check (a glob with no literal path segment — `^[*/]+$` — is over-broad) because glob
  catch-alls have few forms.
- **Implication:** When you govern a control's off-switch, govern both its *existence* (review) and
  its *content* (the validator rejects a self-defeating configuration). For an exemption/allowlist
  mechanism specifically: reject a pattern that would exempt everything, and detect over-breadth by
  BEHAVIOR (does it match a diverse canary corpus through the real match engine?) not by
  enumerating dangerous literal forms — the same "test the real behavior, not a spoofable
  structural proxy" discipline as the scanner-parser and diff-header observations. Verify the guard
  against the *already-shipped* exemption patterns first: a false positive there breaks your own CI.
  Completes the off-switch observation above at the pattern layer — the file is governed AND a blind
  pattern is now rejected.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-03 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry; substantive connection — the exemption-pattern over-breadth guard the PR adds across the five ignore-file validators, completing the #212 off-switch-governance principle at the pattern layer and applying the scanner-parser "test behavior not structure" lesson to the exemption side, distinct from the file-governance record which stops the unreviewed edit rather than the reviewed-but-blind pattern.)

### A governance control whose NAME denotes a bound and whose CHECK asserts the opposite bound silently pressures the unsafe choice — the name, the model doc, and the direction of the assertion must agree

- **Context:** `validate-trust-tier.sh` validated an agent pack's `maxTier` — named a
  "ceiling," described in the kernel model as a ceiling, and mirrored by the inter-agent bus's
  `tier_ceiling` ("caps but never grants") — by asserting `maxTier >= max_active_tier` (the highest
  non-agent workload tier) and *failing* a shortfall. That is a **lower**-bound assertion on a
  control named for an **upper** bound. On the harness's own manifest (kernel = tier 5) the only
  passing value was `maxTier: 5` — the maximum ceiling — so all three shipped agent packs declare
  exactly that, and an operator could not express a *restricted* agent (`maxTier: 2`) without a
  validation error. (AH-ADV-04; fixed in ADR-0020.)
- **Observation:** The inversion is not cosmetic — it changes which configuration the gate rewards.
  A ceiling exists to let an operator *lower* an agent's autonomous reach; a check that fails a low
  ceiling forecloses exactly that and pressures every agent to the maximum. The tell was that the
  safe, restrictive choice produced a red build. When a control's name and model say "upper bound"
  (a cap) but its check says "at least" (a floor), the check wins in practice and the control does
  the opposite of its stated purpose. The fix restores the direction: `maxTier` caps but never
  grants (the per-tier human gates at Tier 4/5 apply independently); a ceiling below the workload is
  a valid least-privilege choice that defers that work to the human gate (informational, not a
  failure); the only violation is a ceiling below the agent's own declared baseline — a genuinely
  ceiling-shaped coherence check.
- **Implication:** For any governed threshold, check that the NAME, the model prose, and the
  DIRECTION of the validator's assertion all agree — and sanity-test with the least-privilege case:
  **does the most restrictive legal configuration pass?** If tightening a control produces a
  violation, the check is inverted. Derive the "most conservative" direction from the safety goal
  (under-privilege defers to a human, which is strictly safer; over-privilege is the risk), not from
  a capability-adequacy intuition ("the agent must be *able* to do the work" is not a safety
  property — the human gate covers the shortfall). When the validator itself is not fixture-testable,
  centralize the decision in a pure, unit-tested helper so the corrected direction is locked by
  tests.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-03 (satisfies the PRD-0004 distillation rule fired by adding ADR-0020; substantive connection — the name-vs-check-direction inversion the ADR corrects, generalizing the maxTier ceiling-vs-floor fix into a reusable "test the least-privilege case; the most restrictive legal config must pass" discipline, distinct from the exemption-over-breadth record which is about a catch-all disabling a gate rather than a threshold asserting the wrong bound.)

### Reconcile a documentation/config mirror to its code by BINDING it with a conformance test — and split the data the mirror can carry from the logic it cannot

- **Context:** The ACP reference tool kept a declarative `tier-policy.yaml` and a hand-maintained engine
  copy (`policy.py DEFAULT_POLICY`); the 2026-09 security hardening updated the code but not the YAML, so
  the YAML silently drifted to describe the *pre-hardening* classifier (the `max(matched)` command model +
  a stale `governanceEntrypoint.appliesTo`). An adopter reading the canonical declaration would have built
  the vulnerable version. The engine never reads the YAML (dependency-free by design), so nothing forced
  them to agree.
- **Observation:** Two mirrors of one policy drift the instant one is edited without the other, and a
  mirror that is *documentation* drifts invisibly (no test, no user complaint). The durable fix is not to
  pick a "source of truth" and hope — it is to BIND the two with a conformance test that fails on any
  divergence, so the next edit to either surfaces the drift in CI. But the binding must respect what a
  declarative mirror can and cannot carry: the DATA (baseline tiers, option sets, path lists, RAISE-rule
  regexes) is expressible and can be asserted equal; the security LOGIC (a floor that only raises, an
  anchored benign-head lowering, a shell-metachar exclusion, a de-anchored command-targets-entrypoint
  search) is *not* data and must stay engine-owned — asserting it from the mirror would either fail or
  force a lossy encoding that reintroduces the very bypass it guards. The reconciliation therefore *splits*
  the surface: bind the data, document the logic as engine-owned, and say so in both artifacts.
- **Implication:** When a declarative config and its executing code duplicate a policy, add a conformance
  test that asserts the data-expressible fields are equal (a cheap, high-value drift alarm) rather than
  trying to make one generate the other; where the test needs a parser the runtime deliberately lacks (here
  PyYAML for a dependency-free tool), make it a **pinned TEST-only** dependency in a throwaway environment
  so the runtime's zero-dependency property is preserved. Explicitly demarcate the logic the declarative
  form cannot express and keep it in code — a mirror that *claims* to carry the logic is worse than one that
  honestly documents it as engine-owned. And verify the binding both passes AND catches an injected drift
  before trusting it.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-03 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry; substantive connection — the bind-with-a-conformance-test + data-vs-logic-split reconciliation the ACP tier-policy fix embodies, distinct from the maxTier record which is about a single threshold's direction and the exemption-over-breadth record which is about a catch-all disabling a gate.)

### Once a leaked identifier is already public, working-tree redaction is cosmetic — split the response: genericize only the SHARPEST tokens, and invest the real effort in PREVENTION scoped to the sensitive class

- **Context:** A private org repo-path (`<org>/<repo>` form) + a commit hash + an org-named record id had leaked into ~50 lines across ~12 tracked design/knowledge docs (ADRs, OPPs, PRDs, the roadmap, the shared-observations base). The repo is public and has been forked and release-tagged, so — as an earlier redaction pass had already reasoned — a history rewrite cannot recall what is already cloned/cached, and even a full working-tree rewrite is **cosmetic**. Meanwhile the same denylist contained *public roadmap codenames* used legitimately as design context across hundreds of lines, so a naive "scan the whole tree for every denylist name" would drown real signal in false positives.
- **Observation:** When the exposure is already public, effort spent rewriting the entire historical corpus buys near-zero marginal safety, while effort spent on PREVENTION (stopping the *next* leak) compounds. So split the response along two axes. (1) *Existing text* — genericize only the **sharpest identifying tokens** (the org path prefix, the commit hash, an org-named id), and leave the lower-signal narrative references (a project codename already documented elsewhere) rather than churn every line of ratified records. (2) *Prevention* — broaden the leak scanner, but scope the broadened scan to the **sensitive class** (private org / repo / project identifiers) and explicitly EXCLUDE the public codenames that legitimately appear in the design corpus; keep it diff-based (never re-flags the existing corpus) and WARN (surfaces for review without failing CI). The classes must be separated in the denylist itself, or the broadened scan is unusable from noise.
- **Implication:** Triage a leak by whether it is still containable. If it is already public, do not equate "redact everything" with "safe" — that is motion, not risk reduction. Redact the highest-identifying tokens in place, and put the real investment into a scoped, diff-based, WARN-mode detector that stops re-introduction of the *private-class* identifiers going forward, distinct from names that are legitimate context. Reuse one scan routine across the strict (distillation-surface, full denylist) and broadened (design-corpus, sensitive-subset) passes so the two cannot drift — the same "don't keep two mirrors of one logic" discipline as the conformance-test record above.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-03 (satisfies the PRD-0004 distillation rule fired by the redaction edits to ADR-0012 / OPP-0007 / OPP-0010 / OPP-0036 / PRD-0006 / PRD-0007; substantive connection — the cosmetic-redaction-vs-prevention triage and the sensitive-class-vs-codename scan split the redaction PR embodies, distinct from the exemption-over-breadth record which is about a catch-all disabling a gate rather than scoping what a scanner looks for.)

### A shipped record left at `proposed` is a status drift the parity validator cannot catch — it enforces that a record's status *surfaces agree*, never that the status reflects *shipped reality*

- **Context:** OPP-0060 (the non-native local-CLI transport adapter) still read `proposed` across all four of its surfaces — its own record, `candidates.md`, `README.md`, and `SUMMARY.md` — long after its implementation shipped (#198 reference-orchestrator port) and was security-hardened (#201 argv-flag-injection fix), both on `main`. `validate-status-parity` had passed the whole time, precisely *because* all the surfaces agreed on the same wrong value.
- **Observation:** Status parity is an *internal-consistency* check (record token == candidates annotation == README column), not a *currency* check. It closes the drift class where surfaces disagree with each other, but it is structurally blind to the class where every surface agrees on a status that no longer matches the code — the mirror image of the `finalize-before-accept` drift (a record flipped to `accepted` while carrying stale claims). Both live in the same gap: no validator reconciles a design record's declared status against whether its implementation actually shipped, because that link (OPP ⇄ merged PR) is not expressed on any validated surface. The cheap discipline is to flip the status **on the implementing PR** (the PR-boundary trigger the `finalize-before-accept` candidate already argues for), so the record never diverges from the code in the first place; the periodic status audit is the backstop for records that already drifted.
- **Implication:** Treat "status-parity is green" as saying only that the surfaces agree, never that any status is current. When an implementation PR closes an OPP/PRD, flip that record's status in the same PR. For records that already drifted, reconcile by verifying the code is on `main` first (a reconciliation to a shipped fait accompli, not a fresh acceptance decision) and flip every surface — including the non-validated ones like `SUMMARY.md` — as one set, per the reconcile-the-set-not-the-row discipline.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-24 (satisfies the PRD-0004 distillation rule fired by editing the OPP-0060 record; substantive connection — the observation is the reusable lesson behind the very reconciliation this PR performs, and names the validator-blind status-currency gap distinct from the internal-agreement parity check that stayed green over it.)

### A maintainer's green validator chain does not predict a consumer's — the harness's always-on structural checks silently assume its own dogfooded layout, and a breaking catalog change owes a one-release compat affordance

- **Context:** Upgrading four consumer repositories from older pins to current `main` surfaced four consumer-facing breaks plus a process gap, none visible in the harness's own green CI. Re-derived against the real validators: `validate-list-completeness` asserts a bare repo-root `SUMMARY.md` (a GitBook-from-`docs/` consumer keeps its TOC at `docs/SUMMARY.md` → fails despite a complete nav); `validate-catalog-counts` runs `find platform/…` relative to its given root with no detection of a `.harness/` submodule mount (a wrong-root run reads as *count-drift*, not a path error); `validate-placeholders`' ISO-date arm matches that literal date token anywhere, including code spans and string examples; and the `data/relational-postgres`→`data/relational-sql` rename (PRD-0033) deleted the old module id with no alias, crashing 9 of 14 validators for a consumer that actively selects the old id. Two of the four repos were already CI-red on `main` unnoticed.
- **Observation:** The failures share one root cause — the harness's *always-on structural validators* encode the harness's own dogfooded layout (root `platform/`, root `SUMMARY.md`, `docs/` at root) as if it were universal, and at least one breaking change shipped with no consumer-compat affordance. Because a consumer's activation set and doc layout differ, the maintainer's green chain is not evidence about any consumer — each of four repos broke *differently*. Two distinct disciplines follow. (1) *Layout-agnosticism:* an always-on structural check must tolerate a **declared** non-root layout (honor `.gitbook.yaml root:` / accept either `SUMMARY.md` location / auto-detect or loudly error on a missing `platform/`) rather than assume the dogfood shape, or exit `2` with an explicit wrong-root message instead of silently misreporting drift. (2) *Compat affordance:* a breaking catalog change — a module rename above all — owes a **one-release deprecation affordance** (an old→new alias resolved with a WARN) plus a BREAKING changelog note, exactly as the harness already demands of other breaking changes; deleting an id in a single cutover is the defect.
- **Implication:** Treat "the harness CI is green" as saying nothing about consumer upgrades. Add a consumer-upgrade preflight that runs the FULL chain from the paths the consumer's CI uses (the `consumer-upgrade-runbook.md` already exists — augment it with the module-rename / new-index-surface / path-assumption break classes rather than build anew). When authoring an always-on structural validator, ask "what does this assume about where files live?" and make the assumption a declared, overridable input. When renaming or removing a shipped module id, ship the alias in the same release. This is the same defect-vs-deliberate-posture triage as the 2026-09 adversarial audit — F1/F3/F4 are partly documented posture (a consumer affordance not used), while the F2 rename cutover is an unambiguous breaking-change defect.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-16 (satisfies the PRD-0004 distillation rule fired by filing OPP-0063; substantive connection — the layout-agnosticism and compat-affordance disciplines are the reusable core of the five findings that OPP triages, field-reported across four consumer-repo upgrades and re-derived against the named validators on disk.)

### When a peer field-reports an external tool's CLI behavior, verify against the VENDOR's own docs and issue tracker before encoding the specifics — the load-bearing fact can confirm while the exact flags contradict

- **Context:** A peer coordinator session field-reported that AntiGravity now ships a headless CLI (`agy`), making the harness's canonical "AntiGravity has no headless CLI (IDE-only)" example (used in ≥5 agent-coordination docs) false, and proposed a concrete non-native adapter: a `build_argv` branch with `--print=<task>` (=-bound), a tier-2 floor, `--dangerously-skip-permissions`, plus `--mode plan` and `--add-dir` flags — all from a live `agy` run on the peer's side. Web-verifying against AntiGravity's **own** headless-mode documentation and the public `google-antigravity/antigravity-cli` issue tracker confirmed the load-bearing fact (headless `agy -p`/`--print` exists; `--dangerously-skip-permissions` and `--model` are real; issues #408/#318/#548 corroborate exit-0-empty-when-piped, non-TTY hang, and `permissions.allow` being ignored) — but **contradicted** several specifics: the docs show the prompt value is space-separated (`agy -p "<prompt>"`), not the reported `=`-bound `--print=`, and `--mode plan` / `--add-dir` are undocumented.
- **Observation:** A peer's report of an external tool's behavior splits cleanly into a *load-bearing fact* (does the capability exist at all — here, is there a headless CLI) and *exact mechanics* (the precise flag forms, exit-code contract, argument binding). The fact is cheap to confirm from the vendor's primary sources (official docs + the tool's own issue tracker) and, once confirmed, is enough to act on the doc-honesty consequence (correct the stale §10-inward claim). The mechanics are a live-run detail that a secondary report frequently gets subtly wrong — and here the vendor's own docs directly contradicted the reported argv form, which is exactly the input the `build_argv` caps-never-grants gate must bind safely. So file the confirmed correction and the design, but **defer the code that depends on the contradicted mechanics until a live run resolves them** — never encode a peer's exact argv into a security-sensitive adapter on trust. Same discipline as OPP-0060/OPP-0062 (a peer's live-run details are re-derived, not adopted), now with the vendor's *own* docs as the adjudicator rather than a second research pass.
- **Implication:** For any peer- or research-sourced claim about an external CLI/protocol, resolve it against the vendor's primary artifacts (docs + issue tracker + source) before it drives code, and record the confirmed / contradicted / unconfirmed split explicitly in the OPP's verification table so the deferral is legible. The exit-code lesson generalizes past this one tool: a documented contract ("fails exit non-zero") and the real behavior ("exit 0, empty stdout when piped") can disagree, so a headless runner should judge success on captured OUTPUT, not exit status, and bound every invocation with a timeout.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-16 (satisfies the PRD-0004 distillation rule fired by filing OPP-0064; substantive connection — the confirmed-fact-vs-contradicted-mechanics split and the vendor-primary-source adjudication are the reusable core of that OPP's verification table and its deferral of the F4 adapter code, extending the peer-handoff-verification discipline to an external tool's own documentation.)

### Classify an external agent tool by LAYER before deciding integrate-vs-govern-vs-avoid — a runtime with algorithmic "trust/audit" vocabulary is a governed TARGET, not a governance peer and not a dependency to absorb

- **Context:** Evaluating whether to integrate `ruflo` (ruvnet/rUv — `claude-flow` rebranded/rebuilt) into auto-harness. Three parallel research agents, web-verified against ruflo's own repo/README/LICENSE/package.json, established: ruflo is a **runtime agent meta-harness** (spawns/coordinates 100+ -agent swarms around Claude Code/Codex, vector memory, federation, WASM sandboxes, ~210–314 MCP tools; MIT; ~daily alpha releases; single-owner). It ships governance-*flavored* features — a numeric behavioral "trust score," HIPAA/SOC2 "audit" modes, an AIDefence plugin, even an ADR plugin and a setup-grading "metaharness" — but these are algorithmic/security mechanisms, with no human-ratified policy or human-approval gate.
- **Observation:** The integrate decision turned entirely on **layer**, not feature-name overlap (the same lesson as the ACP analysis). ruflo occupies the runtime-execution layer (the LangGraph/CrewAI/AutoGen genre); auto-harness is the governance layer. That makes ruflo a **complement**, and specifically a *governed target* — its headless CLI is the exact shape the non-native CLI adapter (OPP-0060) already drives, and its MCP server is what the ACP bridge (OPP-0056) fronts, so "governing" it is a reference adapter + tier-policy, not new machinery. Two traps that feature-name matching would walk into: (1) its "trust/audit/ADR" vocabulary looks like a governance peer, but the mechanism is algorithmic/security, not human-authorization — adopting its ADR/metaharness plugins would duplicate auto-harness's core with the weaker mechanism; (2) *absorbing* it as a dependency would invert a load-bearing posture (dependency-free → Node+WASM+web-server+LLM-keys). The right verb for a runtime-with-pseudo-governance is **govern it, don't vendor it, don't import its governance.**
- **Implication:** When assessing any external agent framework for integration, first classify its architectural layer (runtime-execution vs wire-protocol vs governance) and inspect whether its trust/audit/policy features are *human-ratified* or *algorithmic*. A runtime whose governance is algorithmic is the ideal governed target for a human-authorization harness — integrate it *beneath* the trust tiers via the existing adapter/bridge seams, keep the governance layer dependency-free, and never adopt the target's own governance surface. Govern a fast-moving single-owner target at a *pinned* version, never its `main`/`@latest` (the OPP-0063 consumer-compat discipline applied to a dependency-as-target).
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-23 (satisfies the PRD-0004 distillation rule fired by filing OPP-0065; substantive connection — the layer-classification-before-integration doctrine and the govern-don't-absorb verb are the reusable core of that OPP's thesis, extending the ACP layer-classification observation to a runtime-execution harness with algorithmic pseudo-governance.)

### A control's ceiling deserves the same justification discipline as its floor — mirror the threshold; and an ADR that defers a policy "to avoid retrofitting shipped config" is deferring the config-justification work, not the design

- **Context:** ADR-0020 corrected the `maxTier` inversion (a ceiling, caps-never-grants) and *deferred* a "high ceiling requires rationale" policy, explicitly because adding it would "retrofit rationales onto the three shipped packs and mix a new policy into an inversion fix." Revisiting it later: all three shipped agent packs (`base`, `generic-llm`, `openclaw`) declare `maxTier: 5` with no justification — i.e. the deferred trigger ("broad ceilings proliferate without justification") was already quietly true of the harness's own packs. Implementing the policy at the `>= 3` threshold (mirroring the existing `tier.declared >= 3` rule) turned out to be *mostly* writing those three justifications, with a small helper change.
- **Observation:** Two reusable points. (1) *Mirror the threshold across a control's floor and ceiling.* The trust model already required a rationale when a module's *declared* tier reached the autonomously-actionable band (`>= 3`); its *ceiling* (`maxTier`) is the same kind of authority claim and should cross the same justification line at the same number — one threshold is easier to reason about than two, and a ceiling reaching git-writing-and-above is exactly as worth justifying as a floor there. (2) *A deferral "to avoid retrofitting shipped config" is a deferral of the justification work, not the policy.* When you come back to it, the design is trivial (one comparison) and the real cost is writing the honest per-artifact rationales — which is the point, not overhead: the packs that had unexplained broad ceilings now carry a reason, and future/consumer agents must supply one too. Keep the logic in the unit-tested helper (a new `:missing_rationale` state, blank-counts-as-missing, structural incoherence reported first) so the rule is verified fixture-free.
- **Implication:** When hardening a governed threshold, check whether the control has a *sibling* bound (floor vs ceiling, declared vs max) and give them one shared rationale/justification rule rather than divergent ones. When an ADR defers a policy citing "retrofit onto shipped config," read that as "the justifications aren't written yet" — schedule the follow-on as a config-authoring task, verify the new guard against the already-shipped config first (it must not red-fail the packs once they carry rationales), and confirm the safe/most-restrictive case still passes.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-25 (satisfies the PRD-0004 distillation rule fired by editing the three agent packs' module.yaml and the trust-tier validator; substantive connection — the mirror-the-threshold principle and the deferral-is-config-work realization are the reusable core of the ADR-0020 follow-on this PR implements, distinct from the maxTier *inversion* record which is about a check's direction rather than a justification threshold.)

### A design record's own external-spec CITATIONS need primary-source verification before ratification — verify against the standards body's spec, not a secondary research pass, and expect it to refute one claim while strengthening others

- **Context:** OPP-0062 (align the agent-coordination bus to the A2A Agent Card) carried its external-standard facts from a *secondary-source* research pass, explicitly flagged "MUST be confirmed against the primary sources before `accepted`." Verifying against the a2a-protocol.org `latest` specification + the Linux Foundation A2A launch announcement confirmed four claims (network-only transport / no local binding; the Agent Card field set including an `extensions` field; signed cards via JWS §8.4; A2A **v1.0.0** is the released version — resolving a March-vs-April date dispute) — and **refuted one**: the note's claim that A2A "archived AGNTCY" was wrong; AGNTCY is a separate active LF project *integrating* A2A, a complementary layer, not something A2A absorbed.
- **Observation:** This is the same verify-against-the-primary discipline used for an external tool's CLI ([[project_acp_integration]] / the AntiGravity `agy` and ruflo assessments), now applied to a *standards specification* and to a record's *provenance citations* rather than to code. Two reusable points. (1) A secondary-source research pass is a lead, not a fact: it got the transport, field set, signing, and version right but carried one confidently-wrong relationship claim (AGNTCY) that only the primary refuted — so the citations of a *proposed* record must be primary-verified before the record is ratified, because acceptance freezes those claims into the design's justification. (2) Primary verification is not just risk-reduction — it frequently *strengthens* the design: here the spec confirmed an `extensions` field that directly supports the record's own `tier_ceiling`-as-extension proposal, turning an assumption into a cited fact.
- **Implication:** Before advancing any record whose case rests on external-standard facts from `proposed`/`exploring` to `accepted`, run a primary-source pass (the standards body's own spec + the official announcement, pinned to a released *version* rather than a contested date), record the confirmed/refuted/corroborated split in the record's provenance, and separate a *provenance correction* (fix the citation, design unchanged) from a *design change* (which would need re-review). A refuted citation on a design whose logic is independently sound is a provenance fix, not a design failure.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-09-30 (satisfies the PRD-0004 distillation rule fired by editing the OPP-0062 record; substantive connection — the verify-citations-before-ratification discipline and the refutes-one-strengthens-others pattern are the reusable core of the primary-source pass this PR performed on OPP-0062, extending the vendor-primary-source verification observation from a tool's CLI to a standards spec and a record's provenance.)

### The consumer-declared quality-gate overlay is a reusable TEMPLATE — when a cross-cutting quality concern is absent from the harness, instantiate the pattern rather than inventing a new mechanism

- **Context:** Accessibility (WCAG) was absent from the harness as a governed concern — no module, validator, skill, or companion rule — despite being a real launch gate for public `web-app`/`agentic-ui` consumers (GitHub issue #93). Capturing it as OPP-0066, the design wrote itself: it is `management/security-static-analysis` with the nouns swapped. The harness already had two instances of the same shape — `testing-standard` and `security-static-analysis` — so accessibility is a third, not a novel design.
- **Observation:** A recurring, reusable pattern has crystallized: the **consumer-declared quality-gate overlay**. Its invariants: (1) an opt-in `management/*` overlay whose `requiredArtifact` is a single *declaration* doc (`sast-coverage.md`, `accessibility.md`, …); (2) a module-gated, predict-clean validator (`--scan-file`) that checks the declaration's *frontmatter shape* — a tool chosen from a recommended enum, a target level, a scope, a last-run result — and never the audit's semantic correctness (the `validate-module-stability` boundary); (3) a companion rule binding the guarded source paths to the declaration so the surface can't silently outgrow the commitment; (4) §10 **Half-enforced** — the harness owns the contract, the consumer's CI runs the actual tool (axe/Lighthouse for a11y, Semgrep/CodeQL for SAST). Because the harness does not activate these overlays itself, each validator is a predict-clean no-op on the harness's own CI. When a new cross-cutting quality concern surfaces as "the harness has no structural place to declare or enforce this," the right move is to **instantiate this template**, not design from scratch — the invention is the declaration's field set and the recommended-tool enum, nothing more.
- **Implication:** Treat `security-static-analysis` as the canonical reference instance of the quality-gate-overlay family, and reach for it whenever a consumer-facing "did you commit to X and can you show evidence?" gate is missing (accessibility, performance budgets, i18n coverage, licence-scanning, …). Capturing an external proposal (a GitHub issue) as an OPP first makes it a first-class governed record on the catalog surfaces and sets up closing the issue when the module ships — the issue is the lead, the OPP is the contract.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-10-11 (satisfies the PRD-0004 distillation rule fired by filing OPP-0066; substantive connection — the quality-gate-overlay-as-template generalization is exactly why OPP-0066's design is a near-mechanical copy of security-static-analysis, naming the reusable pattern the harness had instanced twice but never distilled.)

### An exemption-over-breadth guard built on a disjoint-single-char canary corpus matched with ALL-semantics is itself too weak — it waves through char-class blinders; use an innocuous-real-content corpus matched with ANY-semantics (and widen whitespace to Unicode)

- **Context:** The observation above (2026-09-03, #213) added a behavioral exemption-over-breadth guard across the five ignore-file validators that rejected a pattern matching *every* string in a corpus of deliberately-disjoint single-character canaries (lower / upper / digit / punctuation / multiword). A fresh adversarial QA pass (PR #230) showed that model is structurally too weak. A char-class blinder — `[a-z]`, `[A-Za-z]`, `\w`, `\d`, or a bare space — matches essentially every real content line yet FAILS a digit or punctuation canary, so under ALL-semantics it "passes" the guard and silently blinds the scanner — exactly the `.`/`.*` hole #213 set out to close, reopened one abstraction up. No disjoint corpus can repair this: ALL-match over disjoint canaries can never catch a class that excludes any one canary's character (`\d` needs a digit, `\W` a non-word char). The same pass found a second hole — the skill-content scanner normalized whitespace with ASCII `\s`, so a Unicode separator (NBSP U+00A0, U+2000–200A, U+202F) placed between injection tokens slipped past the phrase patterns.
- **Observation:** When a behavioral guard uses a canary corpus, the corpus-and-quantifier choice must make the SAFE (specific) configuration pass and the DANGEROUS (swallows-ordinary-content) configuration fail — and #213 had both axes inverted. The corrected model: an **innocuous-real-content** corpus (ordinary prose, a path, a config-ish line, carrying no exemption anchor) matched with **ANY-semantics** — over-broad iff the pattern matches ANY ordinary line. Rationale: a safe exemption must be specific enough NOT to swallow ordinary content, so an anchored pattern (`^docs/adr$`, a literal path) matches none of the corpus and still passes, while a blinder matches the first line and fails closed. The deeper lesson: a guard's own first fix can share the very blind spot it was built to close, so re-audit a shipped guard adversarially against the whole *class* of inputs it reasons about, not just the literal forms the first version enumerated. Relatedly, any Unicode-aware text scanner must treat whitespace as Unicode (`[[:space:]]`, not ASCII `\s`) — the ASCII class is itself an evasion seam.
- **Implication:** Mirror the exact corpus + ANY-logic across every engine that applies the patterns (here the Ruby `Regexp` guard plus the two `grep -E` shell twins), or the engines diverge into a bypass. Keep a regression test per blinder class (`[a-z]`, `[A-Za-z]`, `\w`, `\d`, bare space) and flip any stale assertion that called a blinder "narrow." For whitespace-sensitive scanners, fold `[[:space:]]` into the normalizer and the role-header anchors and add a real-NBSP-bytes fixture. Verify the new guard against the already-shipped exemption files first (a false positive there breaks your own CI). Supersedes the disjoint-canary / ALL-semantics mechanism in the observation directly above, at the pattern layer.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-09 (satisfies the shared-observation audit-trail floor via the same-PR change-log entry; substantive connection — corrects the #213 exemption-over-breadth guard model its immediate predecessor recorded, after a QA pass showed the disjoint-canary / ALL-match shape waves through char-class blinders, and folds in the companion Unicode-whitespace normalizer fix shipped in the same PR #230.)

### A hand-maintained mirror whose derived surface is a machine's allow-list is not a documentation lag when it drifts — it is a capability regression; the drift-severity of a mirror is set by what the surface GOVERNS, not by its format

- **Context:** The operating-principles §3 mirrored-field-drift law ("N derived surfaces → N−1 unenforced drift sites — mechanize or stop treating the mirror as authoritative") has been applied repeatedly by reconciling *record* surfaces (`validate-list-completeness` for presence, `validate-status-parity` for status, `validate-catalog-counts` for counts). The **module-catalog** mirror — the selectable-module set propagated by the `CLAUDE.md` reflex into five surfaces (`HARNESS.md`, `SUMMARY.md`, README Module System table, `harness-onboarding/SKILL.md`, `discovery-to-composition.md` Step 6) — was reconciled by none of them except `SUMMARY.md`. PR #232 hand-fixed an eight-module lag in the two unguarded surfaces, and filing that gap as OPP-0067 surfaced a distinction the record-surface reconcilers never had to draw: one of the drifting surfaces (`harness-onboarding/SKILL.md`) explicitly *forbids* the onboarding agent from selecting a module not listed in it.
- **Observation:** When a derived surface is consumed by a machine as an **allow-list** (not merely read by a human), a missing enumeration row is not a stale doc — it **removes a real capability**: a shipped, built, selectable module becomes unselectable by a conforming agent, and the governance doc actively hides a feature the harness provides. This reframes how to prioritize mechanizing a mirror: the severity is governed by *what the derived surface does*, not by whether it looks like a tidy index (SUMMARY nav, OPP-0055) or free prose (a Step-6 matrix). The record-nav mirror OPP-0055 closed was navigation UX; the catalog mirror is an executable constraint. Two further design facts fell out: (a) a mirror's surfaces can split into **available-catalog** (every on-disk module must appear) vs **manifest-relative** (`HARNESS.md` lists only *active* modules — the inverse membership check), so one "propagate to all surfaces" reflex actually encodes two different assertions; (b) reconciling heterogeneous prose surfaces re-raises the OPP-0055 anchor discipline (match a slug unique to the enumeration, never a bare leaf-id that also appears in prose) at higher difficulty.
- **Implication:** Rank the §3 "mechanize vs remove" backlog by the *consumer* of each derived surface — mechanize machine-consumed allow-lists first (their drift is capability-suppressing and silent), human-read mirrors next, pure restatement last (prefer remove there). When writing an enumeration reconciler, separate the available-catalog assertion from any manifest-relative one rather than folding them into a single "appears everywhere" check. OPP-0067 carries the design; disk-grounding its three biases (active-vs-available split, per-surface anchoring, extension-vs-new-validator) resolved them cleanly enough to ship **OPP-direct** as checks 8–9 of `validate-list-completeness`, gating the two full-slug surfaces (`harness-onboarding/SKILL.md` + the discovery matrix) and deferring the leaf-anchored README table and manifest-relative `HARNESS.md`. The grounding also surfaced a *third* live drift instance (`management/interview-driven`, a 2026-06-26 overlay absent from the onboarding catalog) — fresh confirmation that an ungated allow-list silently rots.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-10 (satisfies the PRD-0004 distillation rule fired by filing then implementing OPP-0067; substantive connection — the allow-list-drift-is-a-capability-regression reframing and the available-vs-manifest-relative surface split are exactly the reasoning that makes OPP-0067 a higher-value mechanization than its OPP-0055 record-nav sibling and that set its OPP-direct scope: gate the clean full-slug surfaces now, defer the fuzzier leaf/manifest-relative ones.)

### Fully mechanizing a multi-surface mirror is not one check but a FAMILY of per-surface checks — each surface sets its own anchor (slug / leaf / manifest-name) and its own consumer-value (platform-authored = consumer no-op, consumer-authored = gates the consumer)

- **Context:** OPP-0067 gated two of the module-catalog mirror's five surfaces (the full-`<category>/<name>`-slug ones); OPP-0068 closed the last two. Finishing the mirror forced each remaining surface to be handled on its own terms rather than by one uniform rule: the `README.md` Module System table lists modules by **leaf name** inside category-grouped rows (so check 10 anchors on a backtick-bounded leaf, scoped to the family-row block), while `HARNESS.md` Active Modules is **manifest-relative** — a subset listing only what `harness.manifest.yaml` activates (so check 11 iterates the *manifest's* active set, not the disk catalog, asserting each appears in `HARNESS.md`).
- **Observation:** A single "source-of-truth field mirrored into N surfaces" (operating-principles §3) does not mechanize into one assertion — it mechanizes into **N checks that differ along two axes**: (1) the **anchor** the surface happens to use (full slug, bare leaf, manifest name), which must be chosen per surface against disk evidence (uniqueness, backtick-bounding, prose-collision risk) exactly as OPP-0055 established; and (2) the surface's **authorship**, which flips the check's consumer-value — a *platform-authored* surface (`SKILL.md`, the discovery matrix, the README catalog table) is a consumer **no-op** (the consumer doesn't ship it), whereas a *consumer-authored* surface (`HARNESS.md`, which every consumer maintains for their own active set) makes the check **run for and gate the consumer**. The same reconciler thus produces both dogfood-only checks and consumer-enforced checks side by side, and that is a feature, not an inconsistency.
- **Implication:** When mechanizing a §3 mirror, enumerate its surfaces first and classify each by anchor and authorship before writing any check; expect a *family* of checks, not one. Reach for the consumer-authored surfaces as the highest-leverage targets (their drift reaches real consumers), and keep each platform-only check existence-guarded so it degrades to a no-op off the dogfood tree. A reconciler that assumes one uniform anchor or one uniform scope across a heterogeneous mirror will either false-pass (too-loose anchor) or false-fail a consumer (too-tight scope) — the OPP-0063 "the harness assumed its own layout" failure in miniature.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-16 (satisfies the PRD-0004 distillation rule fired by filing then implementing OPP-0068; substantive connection — the per-surface anchor-and-authorship split is precisely why OPP-0068 is two differently-shaped checks (leaf/table-scoped vs manifest-relative/consumer-run) rather than a copy of OPP-0067's slug checks, and names the reusable method for finishing any multi-surface mirror.)

### The two directions of a bidirectional mirror have ASYMMETRIC drift-frequency — gate the high-frequency direction eagerly (OPP-direct) and treat the low-frequency reverse as a declinable, design-only follow-on, keyed to WHICH edit causes each drift

- **Context:** OPP-0068's check 11 reconciles `HARNESS.md` Active Modules ⇄ `harness.manifest.yaml` — a two-way set-equality. It shipped only the forward direction (`active ⇒ listed`); OPP-0069 files the reverse (`listed ⇒ active`) as a *proposed, design-only, explicitly declinable* micro-tightening rather than bundling it into the same OPP-direct change.
- **Observation:** A mirror's two directions are not equally worth mechanizing, because they drift on *different edits* with *different frequencies*. Forward (every active thing is catalogued) drifts when you **add** — a routine, frequent, easily-forgotten act (the #232 / `interview-driven` add-rot: a new module silently missing from a catalog). Reverse (every catalogued thing still exists / is active) drifts when you **remove/deactivate** — a rare, deliberate act you are already thinking hard about. So the forward check earns eager, OPP-direct mechanization (its drift is silent and common), while the reverse earns a *lighter touch*: file it as a governed follow-on so it is not lost, but leave it proposed for the maintainer to weigh, and let "the drift is rare and deliberate" be a legitimate reason to **decline** it — declining a low-frequency reverse check is a sound call, not a gap. The same asymmetry explains why the reverse also tends to cost *more* (it must parse the catalog surface's own shape — here `HARNESS.md`'s table column — whereas the forward only greps catalog names into the doc), making the value-to-ceremony ratio worse exactly where the value is lower.
- **Implication:** When you mechanize one direction of a mirror, name the reverse as a follow-on but classify it by *which edit triggers it and how often*: eager/OPP-direct for add-rot, declinable/design-only for remove-rot. Don't reflexively "complete" a bidirectional check for symmetry's sake — a reverse check whose drift only a deliberate deactivation can cause may be correctly left unbuilt. Extends the per-surface anchor-and-authorship classification above with a third axis: drift-frequency by triggering-edit.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-16 (satisfies the PRD-0004 distillation rule fired by filing OPP-0069; substantive connection — the add-rot-vs-remove-rot asymmetry is exactly the reasoning that makes OPP-0069 a proposed/declinable design-only record rather than an OPP-direct completion of OPP-0068's check 11, and generalizes when to mechanize a mirror's reverse direction at all.)

### To extract one column from a markdown-table surface in a dependency-free shell validator, split on `|` and FILTER rows by a marker the real data rows carry (here a backtick) — the filter skips the header + separator AND ignores other columns' incidental tokens in one stroke

- **Context:** OPP-0069's check 12 (reverse `HARNESS.md` parity, `listed ⇒ active`) had one open implementation bias OPP-0068 flagged: reliably reading the *module name* out of the `HARNESS.md` Active Modules table without a YAML/markdown library and without mismatching on the purpose column's incidental backticks (`` `docs/knowledge/` `` etc.). Resolving it on acceptance produced a small reusable idiom.
- **Observation:** For a pipe-delimited markdown table, `awk -F'|'` gives columns offset by one (the leading `|` makes field 1 empty, so column N is field N+1). The robust way to pull one column's *data* — skipping the header row, the `|---|` separator row, and any decorative rows — is NOT to match row position or count rows, but to **filter on a marker every real data row carries in the target column**: here, the module column is the only one whose cells are backtick-quoted, so an awk condition matching field 3 against a backtick selects exactly the data rows AND rejects the header (`Module`, no backtick) and separator (`---`, no backtick) for free, while scoping strictly to column 3 means the purpose column's own backticks never match. Strip the backtick and surrounding spaces from the matched cell to get the value. Bound the table itself by its section: run from the heading to the next heading **or horizontal rule** (`/^---[[:space:]]*$/`), so a following table in the same doc isn't swept in. This is the table-shaped sibling of OPP-0055's "anchor on a token unique to the enumeration, never one that also appears elsewhere."
- **Implication:** Prefer a *content marker* filter over positional/row-count parsing when extracting a column from a hand-maintained markdown table in a dependency-free validator — it is robust to added/removed decorative rows and to incidental tokens in sibling columns, and it fails safe (a reshaped table that drops the marker yields no rows → a vacuous pass, not a false failure). Pair it with a section-bounding guard (heading→heading/hr) and the existing existence guard so consumers with a differently-shaped doc degrade to a no-op.
- **Confidence:** high
- **Severity:** informational
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-16 (satisfies the PRD-0004 distillation rule fired by accepting + implementing OPP-0069; substantive connection — the backtick-filter column-extraction idiom is precisely the resolution of OPP-0069's one open bias, and is the reusable technique check 12 is built on.)

### Mechanizing a manual obligation turns the prose that described it as manual into an UNDERSTATEMENT — the § 10 "presentation ≠ enforcement" discipline runs inward on the PRINCIPLE layer too, and a completed instance of a law belongs promoted INTO that law, not left only in the append-only ledger

- **Context:** The per-PR PRD-0004 distillation (append a `shared-observations.md` record when distillation-worthy work is in the diff) was satisfied for every PR this cycle — five records for #230/#233/#234/#235/#236. But satisfying the *trigger-side* companion rule is not the same as updating the *durable principle* the work bears on: `operating-principles.md` § 3 states the "mechanize the reconciliation" mirror-drift law and lists the module-catalog propagation as a manual "same pass" obligation — and after OPP-0067/0068/0069 mechanized exactly that mirror (checks 8–12), § 3 went stale in a specific way.
- **Observation:** When you mechanize a previously-manual obligation, the documentation that described the obligation as manual does not just become incomplete — it becomes an **understatement of the system's own enforcement**, which is the *inverse* of the overclaim class § 10 / #207 / #232 police (there the doc claimed enforcement it lacked; here the doc describes as honor-system something now machine-gated). The § 10 "presentation ≠ enforcement — make the doc match what is actually enforced" discipline therefore runs **inward on the principle layer itself**, not only on consumer-facing claims. Separately, the append-only observation ledger and the curated principle layer have different jobs: the ledger *records* that a pattern occurred; the principle layer *is the pattern, stated as doctrine*. A law in § 3 that has just acquired a second, richer worked instance (the module-catalog mirror alongside the status-parity one) should have that instance **promoted into the law**, or the law keeps pointing only at its first example while the better example lives unreferenced in history. Promotion to a governance entrypoint is maintainer-gated and deliberate (the OPP-0037 → § 10 two-PR recipe) — so the move is to *file the promotion as a governed record* (OPP-0070), not to silently edit § 3, and not to assume the per-PR ledger write discharged it.
- **Implication:** Treat "we mechanized X" as creating two obligations, not one: (a) the per-PR ledger record (trigger-side companion rule — automatic, CI-enforced), and (b) a check of whether any **principle** that described X as manual, or any **law** X is now a worked instance of, is now understated — and if so, file a destination-side promotion. Run § 10 "does the doc match enforcement?" over `operating-principles.md` and the kernel docs after a mechanization pass, not only over README/consumer surfaces. A green per-PR distillation can co-exist with a stale principle layer.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-16 (satisfies the PRD-0004 distillation rule fired by filing OPP-0070; substantive connection — the understatement-is-inverse-overclaim and ledger-vs-principle-layer distinctions are exactly why OPP-0070 exists as a destination-side promotion OPP after the five per-PR ledger writes were already green, and generalize the post-mechanization doc-honesty check.)

### A mechanization is only as strong as its ANCHOR — an unanchored whole-file substring match makes a check pass on a prose mention, so "the check is green" does not mean "the capability-bearing row is present"; prove each check with a row-deletion mutation test, and the prose-resistance unit test is what encodes that proof

- **Context:** An adversarial pass (2026-11-17) over the OPP-0067/0068/0069 module-catalog mechanization found that checks 8/9/11 of `validate-list-completeness.sh` match with `assert_contains`'s unanchored, whole-file `grep -qF` — the module slug (8/9) or bare name (11) need only appear *somewhere* in the target file. The anchored siblings (record checks 1–3 on a unique link-target path; check 10 on a backtick-bounded, table-scoped leaf; check 12 on an exact whole-line `grep -qxF`) do not have this weakness, and this validator's own header (lines 56–60, 331–336) documents *why* they are anchored: a bare token also appears in prose. A mutation test confirmed the hole: deleting the `management/privacy-by-design` onboarding-catalog row — making the module unselectable, the exact capability regression check 8's comment names — passes 635/635 green because the slug survives in four prose mentions; 27 of 54 modules recur in prose. The green suite had a prose-resistance unit test for every *anchored* check and none for the three *unanchored* ones.
- **Observation:** Mechanizing a mirror does not, by itself, make the mirror enforced — it makes it enforced *to the strength of the anchor the check uses*. An unanchored substring match degrades silently into a weaker guarantee ("the token exists in the file") than the one the check's purpose asserts ("the enumeration row exists"), and the degradation is invisible to a happy-path test suite whose fixtures mention each token exactly once — the fixture's single mention is itself the thing that hides the gap. Two tells travel together and should be checked as a pair after any mechanization: (1) the **mutation test** — delete the actual capability-bearing row (not just the token) and confirm the check fails; if a prose mention keeps it green, the anchor is wrong; (2) the **prose-resistance unit test** — a check that resists prose has one (`..._in_prose_does_not_satisfy`), a check that cannot resist prose conspicuously lacks one, so the presence/absence of that test across sibling checks is a fast map of which guarantees are real. The deeper rule is OPP-0055 stated as a verb: anchor on a token *unique to the enumeration*, and *verify* the uniqueness against disk by mutation, never assume it — the same slug the author believed was enumeration-unique appeared 5× once prose and cross-references were counted. A corollary for the principle layer: when a doc is then promoted to claim the mechanization is complete (here § 3 refinement (a) asserting the slug anchor satisfies the OPP-0055 unique-token discipline), the unverified-anchor assumption becomes a live **inverse-overclaim** in a governance entrypoint — the mechanization's doc-honesty debt lands exactly where § 10 is supposed to protect.
- **Implication:** Treat "we mechanized X" as unproven until a row-deletion mutation test fails for X and a prose-resistance test exists for X; a passing validator and a green suite are necessary but not sufficient. When mechanizing a multi-surface mirror, choose each surface's anchor against that surface's real shape on disk and mutation-test it per surface — heterogeneous surfaces (full-slug table cell, bare leaf, manifest column) each need their own unique-token proof, and getting it right on one surface (check 10's backtick-bounded leaf) does not transfer it to the others (checks 8/9/11's raw substring). Before promoting a "now enforced" claim into a principle, re-run the mutation test the claim depends on; an anchor assumed rather than verified turns a doc-honesty *fix* into a doc-honesty *overclaim*. The row-anchoring fix and the three missing prose-resistance tests are filed as OPP-0071.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-17 (satisfies the PRD-0004 distillation rule fired by filing OPP-0071; substantive connection — the anchor-strength / mutation-test / prose-resistance-test triad is precisely the reasoning OPP-0071 is built on, generalizing the OPP-0055 unique-token discipline from "choose a unique token" to "prove the token's uniqueness by mutation before, and especially before claiming, a mechanization is complete.")

### A per-surface anchor must be shaped to that surface's real structure, and a prose-heavy rubric may have NO clean anchor until one buried entry is normalized — so hardening a mirror check can legitimately require a small CONTENT edit, not only a validator edit

- **Context:** Implementing OPP-0071 (accepted OPP-direct) hardened checks 8/9/11 of `validate-list-completeness.sh` from an unanchored whole-file substring to an enumeration anchor. Designing the anchor against the three surfaces' real shapes on disk showed they are *not* the same shape: the onboarding catalog (`SKILL.md`) lists every module as a row-leading first cell; the discovery rubric (`discovery-to-composition.md`) lists modules in the *answer* column, sometimes `+`-joined (`` `a` + `b` ``) and once only inside a prose parenthetical; `HARNESS.md` lists them in a module column already extracted by check 12.
- **Observation:** One anchor does not fit a family of heterogeneous surfaces, and the right anchor is found by *testing coverage against disk*, not by assumption. A uniform "slug is the first backtick-bounded token of a table cell (after a `|` or `+`)" rule covered the catalog and 53/54 discovery entries, but one selectable module (`architectures/agentic-ui`) appeared only as a caveat inside another row's answer (`(add \`agentic-ui\` only when…)`) — structurally indistinguishable from the cross-reference masks the anchor must reject. The honest resolution was not to weaken the anchor (which would re-admit masks) nor to exempt the module (which hides it), but to *normalize the content*: promote the caveat to a structural plus-separated listing, because a selectable module should be *listed*, not merely mentioned. So tightening an enumeration check is sometimes correctly a two-part change — the validator AND a small surface edit that makes the real listing structural. Separately, check 11's fix came almost free by *reusing check 12's existing module-column extraction* and asserting exact membership in both directions: when a bidirectional pair already has one side parsing the surface structurally, route the other side through the same extraction rather than a second, weaker matcher — the substring hole (`base` ⊂ `kernel/base`) existed only because the two directions used different mechanisms. Finally, the reason a green suite hid the original gap is that each fixture mentioned its token exactly once; the new prose-resistance tests deliberately add a *second, non-structural* mention (a prose sentence, an in-row cross-reference, a substring-container) so the fixture can distinguish "token present" from "row present."
- **Implication:** When hardening a mirror check: (1) derive each surface's anchor from its real on-disk shape and verify 100% coverage before shipping — expect heterogeneity; (2) accept that a prose-heavy surface may need a one-token content normalization to admit a clean anchor, and treat that edit as part of the fix, not scope creep; (3) when a bidirectional pair exists, share one structural extraction across both directions rather than pairing a strict check with a lax one; (4) write each prose-resistance fixture with a *decoy* mention so it proves structure, not mere presence. Getting the anchor right on one surface (check 10's leaf) never transfers to its siblings — each is its own proof.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-4-8[1m]), 2026-11-17 (satisfies the PRD-0004 distillation rule fired by accepting + implementing OPP-0071; substantive connection — the per-surface-anchor-shape, content-normalization-as-part-of-the-fix, shared-extraction, and decoy-fixture techniques are exactly the implementation decisions OPP-0071's acceptance made real, extending the filing record's anchor-strength principle into how to actually build the anchors.)

### When an external tool's only execution path takes opaque code, there is nothing to classify at the tool seam — anchor the control in the substrate's own policy engine, prove it by conformance, and re-verify a fast-moving vendor surface before designing against it

- **Context:** OPP-0072 scopes governance for agents using the AWS MCP Server. Its first draft proposed classifying each AWS `service:Action` at the agent host with a per-operation tier-policy YAML, built around a generic `call_aws` tool. A three-reviewer adversarial pass, run before the filing PR merged, overturned it: AWS had removed `call_aws` about ten weeks earlier, leaving `aws___run_script` (one free-form Python string) as the only tool that executes AWS APIs; no component in any deployment would have read the YAML; the verb-prefix classification left every unlisted verb without a tier; and the proposed module failed `validate-trust-tier.sh` on its own sensitive paths. The first research pass had relied on a six-month-old launch announcement instead of the current tool listing.
- **Observation:** Three separate lessons. (1) **The governable unit is set by what the enforcement point can see.** A host-side gate sees the tool call's arguments. When those arguments are code, the host cannot recover the operations inside it — dynamic construction defeats static inspection, and the vendor's own hook has an open bypass for that reason. The control then has to live where operations are visible and denial is real: the substrate's policy engine (here IAM). A vendor-supplied marker on that path is not a substitute: AWS stamps requests made through the server with condition keys, but states they are absent when the same credentials reach AWS by CLI, SDK or shell, and documents them for the first hop only — a control conditioned on a path marker governs one path of several, so the anchor has to be an unconditional limit on a dedicated identity. The host keeps one coarse decision per tool, and a code-executing tool takes the tier of the credentials it runs under, never a tier inferred from what the code appears to do. (2) **A policy file is a control only if something executes it and something tests it.** The precedent the first draft cited (`agents/acp`) pairs its policy YAML with a reference engine, a conformance test, and a consumer binding contract; copying the YAML alone produces documentation. The honest § 10 label for a contract with no enforcement artifact is Asserted-only, and it becomes Half-enforced only when a conformance check binds the declared posture to the real policy — a canary set of actions that must be denied, a default-deny test for unknown actions, and a failing result for a missing or malformed policy. (3) **A vendor's managed surface is not what its launch announcement said.** The tool set changed server-side with no client change, and cannot be pinned. Design inputs about a hosted tool must come from the live surface (the current tool listing and reference) on the day of design, with the date recorded, and the design should not depend on any one tool's shape.
- **Implication:** Before designing governance for an external tool: list its tools live and record the date; ask what the host can actually observe at the seam, and if the answer is opaque code or free text, move enforcement to the substrate and keep host tiering flat; default to deny with an allow-list sourced from the substrate's own metadata rather than a pattern heuristic with a deny-list; treat the target environment as an input alongside the action; and do not claim an enforcement level the design has no artifact and no test for. Run the adversarial pass before the design record merges — it is far cheaper to rewrite a proposal on its filing branch than to correct an accepted one.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-11-17 (satisfies the PRD-0004 distillation rule fired by filing OPP-0072; substantive connection — these are the three findings that forced OPP-0072's rewrite from a host-side per-operation classifier to an IAM-anchored posture with a conformance check, generalized for any tool whose execution path takes code or free text. Replaces, before merge, the record this branch first carried, which described the removed `call_aws` tool as current.)

### A vendor's sample audit record is a claim, not the behaviour — test what the audit plane captures, look for what it redacts and omits, and then have someone else check your reading of the test

- **Context:** OPP-0072 held back from calling CloudTrail the verification plane for the AWS MCP Server because AWS's documentation was thin: one sample record, no event selector, and an API reference link that did not resolve. A short test in an unused sandbox account produced real records: a trail and a read-only role were created, four tool calls were made, and the resources were deleted in under an hour. A four-reviewer adversarial pass over the write-up then found that the first reading of the test overstated it in three places.
- **Observation:** (1) **The documentation and the service disagreed.** The sample shows a tool call as a data event with its parameters copied in full and marked read-only; the observed script-tool calls were management events with parameters and results redacted and marked not read-only. A second AWS source says downstream calls need data-event logging; the three observed did not. (2) **Redaction removes the governed payload.** For a tool whose argument is the code to run, the record shows that code ran and which API calls it made, not what the code was. A marker planted in each request proves the absence, but a marker in a code comment proves less than it seems: values the code passes to an API can still surface on downstream records. (3) **The outcome is recorded elsewhere.** Each tool-call record lists downstream request IDs that match ordinary API events, and allow or deny appears only there; the tool-call record for a denied write carried no error. (4) **Absence is the hardest result to state correctly.** The one call to a read-only tool left no record, and neither did session setup. The first write-up nonetheless said that tool calls are recorded, and described the trail as default when it carried one extra selector, and said no selector exists when the evidence showed only that none is documented. Each was a true observation about three calls stretched into a claim about the service. (5) **The test's own conduct matters.** It was run from a shell holding administrator credentials, with an unpinned proxy, under a managed read-only policy and not the policy the design proposes, so it showed what is logged and did not test the design's control.
- **Implication:** Before a design names an external audit log as its verification surface, run the smallest real test: one allowed read, one denied write, and one call that touches no API, each carrying a unique marker in a value the API receives; then record which calls appear, in which category, with which fields redacted, where the outcome is recorded, and how long after the call the logs were read. State results at the scope observed (which tool, which trail configuration, which window) and report the calls that left nothing as prominently as the ones that left something. Where the payload is redacted and the payload is the thing being governed, capture it at the host. Run the test under the identity and policy the design proposes, from a shell that holds nothing broader, and have an independent reviewer check the write-up against the raw records before it is filed.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-11-17 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — this is the account test and the review of it that replaced OPP-0072's audit-capture risk with scoped observations and a list of blind spots. Medium confidence: one account, one region, one day, proxy path only.)

### A control that needs an interpreter you do not have should be redesigned so a comparison will do — and a deny that must hold against the other side has to be explicit

- **Context:** OPP-0072's second revision proposed a read-only IAM role for an agent, with an allow-list taken from AWS's access-level labels, a human gate made of role assumption, and a validator that checked a committed policy against a list of dangerous actions. A four-reviewer adversarial pass found each of those unsound, and a third revision was drafted the same day.
- **Observation:** Four separate lessons. (1) **A vendor's classification is a residue, not a guarantee.** AWS's Read level is what remains when no other flag is set, so it contains actions that run code, mint tokens, and return secrets. A rule that admits a whole label admits whatever the vendor did not think about. The safe direction is to admit by review and use the label only to order the review. (2) **An absence of permission is not a limit.** A role with no allow for an action can still be granted it from the other side, by a resource policy or a trust policy. A limit that must hold whatever anyone else writes has to be an explicit deny. Explicit denies also have to fit: the allow-list was scoped to declared services because the full list is about fifty times a policy's size limit, and the size limit shaped the design more than any security argument did. (3) **A gate that the gated party can open is not a gate.** Role assumption cannot tell a person from an agent running as that person. The fix was not a stronger assumption condition but removing the write role from the agent's reach and requiring that the agent's environment hold nothing broader. (4) **If the check needs an interpreter you cannot build, change what is checked.** Deciding what an arbitrary IAM policy denies needs a policy evaluator. Generating the policy from reviewed inputs and comparing documents needs only equality, and it rejects every unexpected shape for free. The same move binds the deployed role to the committed one.
- **Implication:** When designing a control over an external permission system: admit by review, not by the vendor's label; write limits as explicit denies and check them against the system's size limits before settling the design; ask whether the gated party can satisfy the gate, and if so move the capability out of its reach; and prefer generate-and-compare to interpret-and-judge for any check a simple validator must make. Label enforcement per part, because the parts rarely share an enforcement point. A redesign that answers a review is a new untested design, and should say so.
- **Confidence:** low
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-11-17 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — these are the four changes that make up OPP-0072's third revision. Low confidence: the revision is a design on paper; no policy has been generated and nothing has been run under it.)

### A name denylist cannot guard an identifier the vendor mints — when the leak channel is a value rather than a word, the guard has to be a PATTERN with placeholders allow-listed by value, judged per token so a documented example cannot shield a live one beside it

- **Context:** The redaction scan protecting the harness's durable knowledge surfaces was a denylist of known consumer names (OPP-0036, WARN posture). With OPP-0072 preparing to harvest evidence from a real cloud account, the maintainer asked for account-id and ARN patterns before any such test ran. The surveyed tree had zero ARNs and zero 12-digit runs in tracked markdown, so the class started from a clean false-positive baseline.
- **Observation:** Four lessons, three of them found by testing rather than reasoning. (1) **A corpus-based guard and a pattern-based guard protect against different things, and the difference decides the posture.** A codename is a word someone chose, so it can be listed in advance and it has legitimate uses in doctrine — hence warn-then-redact. A provider-minted identifier cannot be listed in advance (there is no name to know) and has no legitimate use in a distilled lesson, so it can block outright. The asymmetry is not inconsistency; it follows from whether the token has a legitimate reading. The deeper point: an identifier leaks the subject *without naming it*, which is exactly the hole a name list leaves open, so adding names to the list would never have closed it. (2) **Placeholder tolerance is what makes a blocking pattern usable, and it must be allow-listed by VALUE.** Without AWS's published example account ids and template-token forms, the class would fire on every example policy the design work needs to write, and would be switched off within a day. (3) **Judge the matched token, not the line.** The first instinct — exempt a line containing a placeholder — launders a live identifier written beside a documented one, which is precisely the shape a careless scrub produces. Per-token judgement, continuing past placeholders rather than stopping at the first, closes it. (4) **A pattern that matches only a prefix carries no context to judge — but matching the prefix plus anything is worse.** The ARN pattern first matched the bare partition prefix alone; the placeholder filter then saw a token with no account field and no template marker, so AWS-owned policy ARNs and `<bucket-name>` templates both false-positived. Capturing the whole ARN fixed that, and promptly fired on prose that *discusses* ARNs — including this very observation, caught by the validator's own dogfood test. The resolution was to require the full ARN *shape* (partition, service, region, account, resource), because a bare prefix carries no account id and no resource name and is structurally incapable of leaking. The general form: **a guard must match the fields that carry the payload, not the token that makes the payload recognizable** — the recognizable part is exactly what doctrine writes when it explains the guard, so matching it guarantees the guard fights its own documentation. Relatedly, a convenience allow-list entry can itself be the hole: allow-listing bare `example` would have passed a real `example-corp-prod-data` bucket, so the honest choice was to fail closed and make the author write the template form.
- **Implication:** When extending a redaction or secret-scanning guard, first ask whether the new leak channel is a *word* or a *value* — the answer sets both the mechanism (corpus vs pattern) and the posture (warn vs block), and a value-channel guard can be strict precisely because placeholders give authors a legitimate way to write examples. Anchor numeric patterns against longer runs (an unanchored twelve-digit match fires inside every thirteen-digit number), capture whole identifiers so the placeholder filter has context, evaluate placeholders per matched token so one example cannot shield a real value, and reject a convenience allow-list entry that a real resource name could satisfy. Scan wherever the evidence actually lands — here the design corpus (ADR / OPP / PRD) alongside the knowledge ledger, because harvested observations are written into opportunity records first. Finally, write the fixture pass *before* the unit tests and make sure the guard is dogfooded against the very change that adds it: three of these four defects surfaced from a twelve-case scratch fixture or from the dogfood run, not from reasoning about the regex — and the dogfood one would have shipped green, because the prose it flagged was prose no fixture would have thought to write.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-5[1m]), 2026-11-18 (satisfies the audit-trail rule fired by touching this ledger; substantive connection — these are the four design decisions made while adding the cloud-identifier class to `validate-knowledge-redaction.sh`, each mutation-verified against the live validator. The corpus-vs-pattern and fail-closed-allow-list points extend OPP-0072's own lesson that a vendor's "safe" label cannot be the admission rule, turned here on our own scanner.)

### An approval is only as strong as the channel it arrives on — check whether the party being gated can reach that channel before calling it a human gate

- **Context:** OPP-0072 needed a way for a person to approve an agent's write to a cloud account. Before designing one, the repo was searched for a mechanism to reuse: the `agents/acp` reference proxy, the agent-coordination bus, the audit design in PRD-0040, and the merge gate.
- **Observation:** Every gate with code behind it takes the human's answer from a channel the agent's operating-system user can also drive. The proxy's Tier 4 prompt is answered over the editor's stdio and the proxy checks which option was chosen, not who chose it. The bus is plain files with an unauthenticated `from` field and has no approve message. The audit chain is keyless, so whoever can write the file can recompute it. The pull-request template's second sign-off is a free-text checkbox. Only two things held up: a refusal that asks nobody (the proxy's Tier 5 block), and a decision recorded on a separate system under a separate credential (review on the code host), and the second weakens to nothing when the reviewer's credential sits on the same machine as the agent.
- **Implication:** When a design says "requires human authorization", name the channel and ask whether the gated agent can write to it. If it can, the control is a prompt, not a gate, and should be labeled Asserted-only. The two shapes that survive are refusing outright and moving both the decision and the credential off the agent's machine. A single-maintainer project has no second identity, so its Tier 5 sign-off is the same person twice unless the review credential is kept away from the agent.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-11-19 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — this search is why OPP-0072 adopts no approval step for agent-driven writes. Medium confidence: the search was done by a subagent reading the code and contracts; the file-level findings were not each re-read by the author.)

### A record's own "confirmed against primary sources" note ages like any other claim — re-check it, and the premise on disk, at the moment of decision

- **Context:** Two proposals, OPP-0062 and OPP-0066, had waited ten and six weeks for an acceptance decision. OPP-0062 carried a note saying its external facts had been confirmed against primary sources. Before the decision both were reviewed against the repo and the current sources, and both were deferred.
- **Observation:** (1) **The confirmation note was itself wrong.** OPP-0062's confirmed field list matched an older version of the external schema, missed a mechanism that bore on its central transport claim, and cited a paper for a statement the paper does not make. The note closed the question in the record while the facts stayed open. (2) **The premise was never checked against disk.** The record proposed aligning descriptors the repo does not have, which made a new artifact read like a small refinement. (3) **A record can contradict itself after a partial update.** Its header still said the facts needed confirming while its body said they were confirmed, and its index row said a third thing. (4) **A sound design can still be the wrong thing to build.** OPP-0066 copied a proven module shape, but that module has no adoption, so the copy would have been a second contract nobody has tested by use. (5) **Closing a tracking issue when the proposal is filed loses the tracker.** OPP-0066's issue was closed by the PR that filed the record, with nothing shipped.
- **Implication:** Treat a parked proposal as stale input at decision time: re-read the external sources on the day, check that what it proposes to change exists, and check whether the pattern it copies has been adopted. A confirmation note should name the version and the date of what was read, so a later reader can tell how old it is. When a record is updated in part, update its header and index rows in the same change. Keep a tracking issue open until something ships, or say in the record that the record is now the tracker.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-11-19 (satisfies the PRD-0004 distillation rule fired by editing OPP-0062 and OPP-0066; substantive connection — these are the findings of the hold reviews recorded in both. Medium confidence: the review was done by a subagent; the author re-checked the card schema, the cited paper's text, the missing descriptors, the module path, and the issue state, and not the remaining points.)

### A gate nobody can satisfy is not a strong control but a weak one — its real steady state is "bypass, every time," so measure a control by what it does on the normal path, and when an authorization is structurally unavailable, suspect the control before suspecting the operator

- **Context:** A PR hardening a redaction validator passed all ten required status checks and still could not merge: branch protection on `main` required one approving review from a code owner, `CODEOWNERS` named the sole maintainer on the touched paths, and GitHub does not let a PR's author approve their own PR. The maintainer tried to approve and the API recorded nothing, because there was nothing to record. The merge completed only through an administrator bypass. ADR-0021 retires the requirement and makes the check set the gate.
- **Observation:** Three things worth separating. (1) **An unsatisfiable gate inverts into its opposite.** The declared posture was "ownership review gates every merge"; the observed posture was "ownership review gates nothing and is overridden on every merge." The configuration did not make merges safer, it made the bypass routine — and a routine bypass destroys the signal that lets an operator tell an ordinary merge from one that genuinely skipped review. The honest reading is the § 10 asserted-vs-enforced gap, found in our own repository rather than a consumer's. (2) **A failed authorization is evidence about the gate, not about the person.** When the maintainer said the approval was given and the API showed zero reviews, the tempting readings were operator error or propagation lag. The actual cause was that the action is *not offered* — the platform refuses author self-approval, so no amount of retrying would ever have worked. Checking the author identity against the required-approver set settled it in one call. Where an authorization is reported-but-absent, test whether the authorizing action is structurally available before assuming it was performed incorrectly. (3) **The literal fix would have been a non-fix.** "Set the required count to zero" leaves `require_code_owner_reviews` demanding a CODEOWNERS approval regardless of count, so the deadlock survives while the configuration reads as resolved. The instruction's letter and its purpose diverged, and following the letter alone would have produced a repository that looked fixed and behaved identically.
- **Implication:** When auditing a gate, ask what happens on the **normal** path, not whether the rule is strict: a rule that must be overridden to do ordinary work is weaker than a looser rule that is actually followed, and it should be relocated to where it can be honoured (here, operating discipline plus CI) rather than left to be bypassed. Record every remaining bypass with its reason, because once the routine ones stop, the exceptional ones become legible again. When a human reports granting an authorization the system does not show, check whether the system even exposes that action to them before re-asking. And when a configuration change is requested in terms of one field, verify the change actually achieves the stated purpose — adjacent flags can preserve the behaviour the request meant to remove, and reporting "done" on a field that changed nothing is the failure mode to avoid. **This observation's own author then committed exactly that error, which is the sharpest part of the record.** The review requirement was dropped on GitHub's classic branch protection, the two fields were read back as changed, and "done" was reported — but `main` is gated by *two* independent systems (classic protection and a repository ruleset), GitHub applies the most restrictive, and the ruleset's own `pull_request` rule still demanded an approval. The next PR was still unmergeable. The general rule the miss yields: **a field read-back confirms a write, never an outcome — verification means attempting the gated action.** Corollary for any permission or policy surface: enumerate the enforcement systems before concluding one of them governs, because an overlapping second system is invisible to a read of the first, and the same adversarial habit this repo applies to validators (delete the row and watch the check fail) is the habit that catches it — mutate, then try the thing the control is supposed to stop.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-opus-5[1m]), 2026-11-18 (satisfies the PRD-0004 distillation rule fired by filing ADR-0021; substantive connection — these are the three findings that produced the ADR: the unsatisfiable-gate inversion that motivated it, the diagnostic that located the cause in the platform's self-approval rule rather than in operator error, and the rejected literal fix recorded as its own alternative.)

### Test the residual you wrote down — a stated weakness is a prediction, and the test that confirms it often shows the fix

- **Context:** OPP-0072's third revision gave an agent's cloud role an explicit-deny ceiling by service and recorded one residual: an unlisted action inside a declared service was denied only implicitly, so a resource policy might grant it. A second account test was run to check the revision's claims, including that one.
- **Observation:** (1) **The residual was real and narrower than written.** A grant naming the role was stopped by the permissions boundary; a grant naming the role's session was not. The record had treated the boundary as a general backstop, and it is one only against grants that name the role itself. (2) **The same test showed the fix.** Listing the reviewed actions in the ceiling, in place of service prefixes, turned every unlisted action into an explicit deny, at the cost of fitting the whole list in one policy. The design had avoided that form on a size argument made before any size was measured. (3) **Outcome classification by error text is unreliable.** One refused call returned a not-found error instead of an access-denied one. (4) **A hand-written policy tests the policy, not the tooling.** The generator and validator the design depends on do not exist, so the test says nothing about them, and it was again run from a shell holding administrator credentials.
- **Implication:** When a design record states a residual, treat it as the first thing to test: try each principal form and each layer on and off, because the layers do not fail together. Measure a platform limit before designing around it. Record refusals by status and error code as well as message text. Say in the write-up which parts of the design the test never touched.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-11-19 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — this is the second account test that changed OPP-0072's ceiling from service-level to action-level. Medium confidence: one account, one region, one day, a seven-action policy.)

### Accepting a proposal accepts its direction, not its untested claims — write down which is which, and what was and was not re-read on the day

- **Context:** OPP-0072 had been parked on a condition it stated itself: no consumer existed for the AWS binding. When a consumer appeared the maintainer accepted it. The design was in its third revision and only one of its nine parts had been exercised, by hand.
- **Observation:** (1) **A stated parking condition made the decision quick.** The record said what would change the answer, so when that thing happened there was nothing to re-argue. (2) **"Accepted" can be read as "verified" by a later reader.** The disposition therefore says what acceptance covers and that the open list carries into the PRD unchanged. (3) **The decision-day re-read was partial, and said so.** The vendor's tool listing was re-read and matched; a new proxy feature turned up that touches one of the design's rules; three other facts were not re-read. Listing the unread ones keeps the earlier verification dates from being taken as current.
- **Implication:** When parking a proposal, write the condition that would un-park it. When accepting one, separate the direction being accepted from the claims still untested, and record what was re-checked that day and what was left at its earlier date. A new vendor feature found during the re-check goes into the record as a test the next stage owes.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-03 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — this is how OPP-0072's acceptance was recorded. Medium confidence: one acceptance; the re-read was done by a subagent on the vendor's pages and not repeated by the author.)

### When a technology arrives as a migration, the governable object is the inventory and the decisions, not the technology — and a research table should say how each fact was read

- **Context:** The maintainer asked for post-quantum cryptography to be added as a technology to assess. The algorithms are set by standards bodies and shipped by libraries and cloud providers, so a governance harness has nothing to say about the cryptography itself. OPP-0073 was drafted in one sitting from web research of mixed quality.
- **Observation:** (1) **The project owns three things: what it uses, what it decided, and the evidence the decision took effect.** Framing the proposal around a cryptographic inventory and a declared posture gave the harness an artifact to require and a shape to validate, where framing it around the algorithms gave it nothing. (2) **A provider supporting a feature is not the project using it.** The cloud provider's endpoints offer the new key exchange, but the project's client must negotiate it and some resources need the project to select a policy, so "provider-managed" needs evidence per entry. (3) **The research came back at three levels**: the publisher's page, a third party's account, and a search summary. One search summary reported two different numbers for the same executive order. Writing the level beside each fact kept the weak ones from reading as settled.
- **Implication:** For a technology whose substance is decided elsewhere, ask what the adopting project must record and decide, and govern that. Treat "the platform handles it" as a claim that needs evidence. In a proposal built on same-day research, mark each external fact as primary, secondary, or search-level, with the date, and list what must be re-read before anything is built on it.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-03 (satisfies the PRD-0004 distillation rule fired by filing OPP-0073; substantive connection — these are the framing choice and the evidence-marking practice used in OPP-0073. Medium confidence: one proposal, untested, no consumer.)

### Stage an untested design by exit conditions that a real user must meet, and give the enforcement table one column per stage

- **Context:** OPP-0072 was accepted with one of its nine parts tested. Its requirements document, PRD-0042, had to turn a large untested design into buildable work without implying more was known than was.
- **Observation:** (1) **A stage defined by what ships can be finished without anyone using it.** Each stage was instead given an exit condition that the first consumer must meet, such as a filled-in posture and a deployed role, so the next stage is built on something that was used. (2) **One enforcement table for the finished design hides the long middle.** Giving the table a column per stage showed that after the first stage almost everything is only asserted, and that some claims never rise above asserted at all. (3) **The requirements document did not copy the design.** It points at the proposal for the design and holds only the order, the proofs owed, and the questions each stage must answer.
- **Implication:** For a design that is mostly untested, write each stage's exit as something a real adopter does, and show the enforcement level after each stage so no reader takes the end state for the current one. Let the proposal stay the single home of the design. If the first adopter's situation is not yet known, make sure the first stage is useful under each answer and say which later stages wait.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-03 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072 and filing PRD-0042; substantive connection — this is how PRD-0042 is structured. Medium confidence: the staging is a plan and no stage has been run.)

### Governing a tool's access to a platform is not the same as recognizing a project on that platform — check which one was asked for before building the first

- **Context:** A request to add AWS awareness to the harness had been taken as governing an AI assistant's access to AWS, and two design records and two account tests followed. When the first build stage was about to start, a question about its first user showed the maintainer also meant something broader: recognizing, starting, and onboarding any AWS-based project.
- **Observation:** (1) **The narrow reading was the harder and more interesting problem, which is how it came to stand for the whole.** The broad reading is plain catalog work the repo already has a shape for, and nobody had checked that the onboarding assessment could even see an AWS project. It could not. (2) **A word used in the records meant something else to the reader.** The records said "agents"; the maintainer, correctly, saw no agents in the harness. The term had been carrying "AI assistants working in a governed project" without saying so. (3) **The two halves share one fact base.** The accounts and regions a project declares are the ones the assistant's role is scoped to, so finding the second half before building the first let both use one inventory.
- **Implication:** When a request names a platform, ask early whether it means access to the platform, projects on the platform, or both, and check the plain half against the repo before designing the hard half. Before a build starts, ask who its first user is; the answer tests the scope. Define the working nouns in the first record that uses them.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-04 (satisfies the PRD-0004 distillation rule fired by filing OPP-0074; substantive connection — this is why OPP-0074 exists and why it shares an inventory with PRD-0042. Medium confidence: one request, one maintainer.)

### When told to cover everything in priority order and no ranking exists, take a public, reproducible proxy, state its biases, and let it order the work without deciding anything

- **Context:** PRD-0042 had limited the assistant's reviewed AWS read set to five services picked from the first consumer. The maintainer replaced that with the entire service catalog, ranked from most to least used. AWS publishes no usage ranking.
- **Observation:** (1) **A measurable proxy was available in an hour**: 30 days of registry downloads for each service's SDK client package, 457 packages. It is reproducible by anyone and has a date. (2) **Its distortions were visible in the first ten rows.** Four packages rank high because they are installed with the SDK's credential code, and one language's SDK under-counts services used from the console or infrastructure code. Writing those beside the table kept the ranking from being read as fact. (3) **Rank and outcome are separate.** Several top-ranked services exist to hand out credentials or secrets, so reviewing them first mostly produces refusals, which is still the right first work. (4) **"Everything" in a growing catalog is a queue.** The catalog added 15 services in three weeks, so the plan is waves with a decision point, and the record states the human cost.
- **Implication:** For a prioritization with no authoritative source, pick a proxy that is public, dated, and re-runnable, list what inflates and deflates it, and use it only to order work. Keep the admission rule independent of the rank. Split an unbounded target into waves with cumulative coverage shown, say what one wave costs, and name the point at which continuing is a fresh decision. Fetch rate-limited data slowly and check for missing rows before ranking; the first pass here silently lacked the top service.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-07 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072 and OPP-0074; substantive connection — this is the ranking method PRD-0042 now uses for the read set. Medium confidence: one proxy, one 30-day window, no second source.)

### Before designing around a validator's rule, read how it decides — the rule may key on something narrower than its description

- **Context:** OPP-0074 carried an open question: the trust-tier validator treats infrastructure paths as Tier 5, and Tier 5 requires a project to declare high criticality, so a small AWS project might be unable to activate an AWS module. The record offered two answers, one of them an ADR to change the rule.
- **Observation:** (1) **Reading the validator dissolved most of the question.** The criticality rule fires only on a module that *declares* Tier 5, and the inferred tier comes from testing a module's patterns against eight fixed sample paths, not from what the patterns mean. A module whose patterns match none of those samples infers nothing. (2) **That makes the inference easy to satisfy without being honest**, so the tier was chosen on the merits first (editing infrastructure definitions is environment construction; applying them is the production act) and the patterns were then checked against the samples. (3) **The scope was narrowed on purpose and the gap written down**: three generic infrastructure directories stay with the module that already owns them, and the README states what that leaves uncovered. (4) **The answer was tested, not argued**: a throwaway low-criticality manifest activated the module and the five relevant validators gave the expected results, including the one expected failure.
- **Implication:** When a rule blocks a design, read the code that enforces it before proposing to change the rule or the design. Decide the honest value first and check the mechanism second, so a sample-based check is not what picks the value. When scope is narrowed to fit, name what falls outside. Prove activation with a scratch manifest, including the failure that should occur.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-13 (satisfies the PRD-0004 distillation rule fired by editing OPP-0074 and adding the `domains/aws` module; substantive connection — this is how OPP-0074's first open question was answered. Medium confidence: one module, one scratch manifest; the sample-based inference is a property of the validator worth its own review.)

### A starter composition is the cheapest integration test of a new module, and it tests less than it appears to

- **Context:** After the `domains/aws` module shipped, two starter compositions were added that select it beside the stack, architecture, data, and delivery modules an AWS project would really use. Each was run through the manifest, module-graph, trust-tier, and sensitive-path validators.
- **Observation:** (1) **Composing found nothing wrong, which is itself information**: the module depends only on the kernel and conflicts with nothing, so it sat beside nine or ten other modules on the first try, with 62 and 71 sensitive-path patterns all covered. A module with wider dependencies would have needed this test more. (2) **The validators that ran are structural.** No required artifact was present or checked, no companion rule fired, and no file in a real layout was matched, because a composition is a manifest with no project around it. Only a sample project exercises those. (3) **The tier validator printed four warnings on each composition, none about the new module**: sibling modules that declare no tier. Warnings that appear on every run stop being read.
- **Implication:** Add a composition with every new module as a first integration check, and say in the record that it proves structure only. Treat "no sample project" as a stated gap. When a validator warns on every composition for the same pre-existing reason, either fix the cause or accept that the warning carries no signal.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-13 (satisfies the PRD-0004 distillation rule fired by editing OPP-0074; substantive connection — this is what adding OPP-0074's compositions showed. Medium confidence: two compositions, one module.)

### A dated external fact is only as good as the source it was read from — record the source beside the date, and prefer the registry to the prose about it

- **Context:** OPP-0072 and PRD-0042 both stated, dated 2026-12-03, that version 1.6.3 of AWS's MCP proxy was current. While setting the `agents/aws-mcp` module's proxy floor ten days later, the package index and the project's changelog were read directly.
- **Observation:** (1) **The fact was wrong on the day it was dated.** 1.6.3 was released in June; the current release on 2026-12-03 was 2.0.0, a new major version, and the same record elsewhere said an account test two weeks earlier had run 1.8.0. The two statements sat in one document and nothing compared them. (2) **The date made it look verified.** The line said what was checked and when, but not where the version number came from; it most likely came from a documentation page that named a version in an example. (3) **The authoritative source took one request.** A package index lists every release with its date, and the changelog says what each release fixed, which is what a version floor has to be argued from. (4) **The error would have set a wrong floor.** A floor chosen from "1.6.3 is current" sits below the release that began enforcing read-only mode on direct tool calls.
- **Implication:** When recording a version, a count, or a limit from outside the repository, write the source next to the date, and read the registry or the reference itself in preference to a guide that mentions it. Before relying on a dated fact for a decision, check it against other dated facts in the same record. A dated claim with no named source should be read as unverified.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-13 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072 and OPP-0074 and adding the `agents/aws-mcp` module; substantive connection — this is the correction made to OPP-0072 in the same change. High confidence in the facts, read from the package index and changelog on the day; one instance.)

### Under default deny, only admissions need a reviewer — spend the review on a short nominated list, and screen it against the published response model

- **Context:** PRD-0042's first wave held 1,385 read actions, each of which the process asked a person to admit or refuse. The maintainer asked for the most efficient way. The policy already denies anything not admitted.
- **Observation:** (1) **A refusal was work with no effect.** Denied-by-ruling and denied-by-default behave the same under the action ceiling, so nominating 157 actions and leaving the rest undecided removed about nine tenths of the decisions and changed nothing about who admits. (2) **The vendor's API model is better evidence than memory or the action's name.** Scanning response fields confirmed that ordinary-sounding reads return secrets (`lambda:ListFunctions` returns environment variables, `ec2:DescribeVpnConnections` returns pre-shared keys) and removed two actions that had been nominated from memory. (3) **The scan has a blind spot that one known case exposed:** an identity provider's details are a free-form map, so a client secret inside it shows no telling field name. (4) **Checking the learnings found two defects the green checks had not:** a limit that binds only at one of two attachment points, and a validator satisfied by prose.
- **Implication:** When a control denies by default, design the review around admissions and leave the remainder undecided, not refused one by one. Screen candidates mechanically against the published response schema, include known-bad cases to learn what the screen misses, and say so beside the list. After registering something a validator guards, delete the registration once and confirm the check fails.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-16 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — this is how wave 1 was nominated and how the OPP-0072 boundary error was found. Medium confidence: one wave, admitted by the maintainer as a whole list.)

### When assessing an external tool for integration, look first for what it can check offline with an exit code — and try the cheap candidate on your own material before recommending it

- **Context:** The maintainer asked which of several agent-runtime projects would give the fastest value. Research agents profiled a sandbox runtime, a computer-use toolkit built on it, and eight adjacent projects. One candidate, a skill scanner, was cheap enough to run the same day on this repository's nine skills.
- **Observation:** (1) **The deciding feature was not the runtime's size or popularity but a small offline checker** that compares a committed policy with a boundary and returns exit codes. That is the one form a dependency-free validator chain can consume; a project with more capability but only per-machine configuration offered nothing to check. (2) **Reading the checker's limits changed the design.** Its filesystem rules are allow-lists of directories and it cannot compare nested paths, so the obvious integration, turning the harness's sensitive-path patterns into read-only rules, is not expressible. The mapping that does work is trust tiers to network reach. (3) **Running the scanner corrected the ranking.** A survey ranked it first on adoption and output formats. On real input all four high-severity findings were skills warning against the thing detected, so its value lies in vetting other people's skills and not this repository's. (4) **A tool's unknown result has to count as a failure.** The checker returns a distinct code for policy it cannot model; treating that as a pass would admit exactly the features nobody verified.
- **Implication:** Rank an external integration by whether it exposes a deterministic, offline, exit-code check over files a repository commits. Read that check's stated limits before designing the mapping, and expect the first mapping you thought of to be the one it cannot express. Where a candidate can be tried in an hour, try it before ranking it. Decide in the design how an inconclusive result is handled.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-20 (satisfies the PRD-0004 distillation rule fired by adding OPP-0075; substantive connection — this is how OPP-0075's recommendation was reached. Medium confidence: the runtime was read and not run; the scanner was run once in static mode.)

### A gate that depends on "the first user" needs the user named — an unnamed consumer can turn out not to exist

- **Context:** A proposal was accepted on 2026-12-03 partly because "an AWS project gives it a first consumer", and its PRD gated four stages on use by that consumer. On 2026-12-20, asked for the project's repository, the maintainer said there was none: the AWS work was preparation for future projects.
- **Observation:** (1) **The consumer was inferred from one sentence and never identified.** "We are working on an AWS project" was read as a project that would use the binding; it meant the binding work. No record named a repository, an account, or a date of first use, and nothing asked. (2) **The misreading survived three weeks and five merged PRs** because every later record repeated the phrase "the first consumer" and none tried to act on it. It surfaced only when a step needed something from the consumer. (3) **The stage gates did their job anyway.** Because each stage required real use, the error cost one contract-first stage and stopped before any enforcement was built on it. (4) **What shipped is still what a future project needs first**, so the correction changes the plan and not the artifacts.
- **Implication:** When a design's staging or acceptance leans on an adopter, record who it is, where its repository is, and what it will do first, and treat "unnamed" as "none yet". Ask for something only the adopter can supply early, since that is what exposes the gap. Keep exit conditions tied to real use; they limit the cost of a wrong premise. When a premise fails, correct the records with a dated note and say which shipped work stands.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-20 (satisfies the PRD-0004 distillation rule fired by editing OPP-0072; substantive connection — this is the correction made to OPP-0072 and PRD-0042 in the same change. High confidence in the facts; one instance.)

### When a validator computes something other tools need, move the computation into the shared library and make the validator its first caller

- **Context:** OPP-0075 needed a project's active sensitive-path patterns as one list. The harness already resolved that list on every run, inside `validate-sensitive-paths.sh`, and discarded it. The `agents/acp` reference proxy needed the same list and took it as hand-typed flags.
- **Observation:** (1) **The data existed and had no exit.** Two consumers wanted it; one was reconstructing it by hand, which is a mirror nobody checks. (2) **Extracting the loop into `HarnessRegistry` and calling it from the validator made the export and the check the same code**, so the published list cannot drift from the validated one. A second implementation in the export tool would have created exactly the drift the tool exists to remove. (3) **The useful part of the accepted proposal was the part that named no vendor.** The export is runtime-neutral, was shippable the day the proposal was accepted, and serves a module that already exists. (4) **The patterns are Ruby regular expressions consumed by a Python proxy.** All 249 shipped patterns compile in both, which was checked and is now stated beside the flag; it is a property of today's patterns and not a guarantee.
- **Implication:** When a second consumer appears for something a validator derives, promote the derivation to the shared library, keep the validator as a caller, and expose it through a small read-only tool with a machine-readable format. In a proposal that depends on an external system, look for the piece that does not and ship it first. When data crosses a language boundary, test the crossing and write down that it was tested.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-21 (satisfies the PRD-0004 distillation rule fired by editing OPP-0075; substantive connection — this is the part of OPP-0075 that shipped. Medium confidence: one extraction, two consumers, one of them not yet built.)

### Re-reading a proposal's sources is cheap, mostly confirms it, and the one correction it finds is usually the claim the design leaned on

- **Context:** OPP-0073 had marked each external fact by how it was read, and most were search-level. Before any decision on it, two research agents re-read fourteen claims from the publishers' own documents, and the author re-checked the decisive ones against the extracted text.
- **Observation:** (1) **Thirteen of fourteen held.** Marking the level at the time made the re-read a bounded task with a list, not an open-ended audit. (2) **The one that failed mattered to the design.** The record said the standard treats decrypting old ciphertext as separately permitted "legacy use". The standard defines the term and applies it to nothing, so an inventory state built on that permission would have had no basis. (3) **An ambiguity the record carried was resolved in one request.** Two executive order numbers were in circulation; the register's own API named the right one and showed the other is an unrelated order. (4) **The row left empty was the most useful one filled.** SDK support turned out to follow the language runtime and the system library, which adds a field the inventory lacked. (5) **The agents erred too.** One reported that the standard never mentions inventories; a search of the same text found the sentence naming them as the first step. Agent findings that rest on an absence need the same check as any other.
- **Implication:** Mark each external fact's level when writing a proposal, so the later re-read is a list. Do the re-read before the accept decision, not after. Check "the document does not say" claims by searching the text yourself. Expect the correction to land on a claim the design depends on, and look there first.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-21 (satisfies the PRD-0004 distillation rule fired by editing OPP-0073; substantive connection — this is the evidence pass recorded in OPP-0073. Medium confidence: one proposal, fourteen claims.)

### When the planned test cannot run, test the part that can, and say exactly which half that leaves untested

- **Context:** OPP-0075 called for one real run of an assistant inside an OpenShell sandbox before any module was built. On the day, the installed release could not start a sandbox at all: its container drivers had moved to a repository with no releases. The same day OPP-0073 was accepted and a trial cryptographic inventory was written for this repository.
- **Observation:** (1) **The blocked half and the testable half were separable.** The design leaned on an offline checker that needs no gateway, so seventeen candidate policies were run against a draft boundary and produced firm results, while the usability question, whether an assistant can work under that boundary, stayed open and is recorded as open. (2) **The install had been failing silently for two days.** The service was restarting and logging; nothing surfaced it until something tried to use it. "Installed" was not "working". (3) **The fix on offer was worse than the gap.** The previous release ships the driver and lacks two critical security fixes. Downgrading to get a test result would have traded a known hole for a data point, so it was left as a decision for the maintainer. (4) **The test turned an asserted rule into an evidenced one.** "Treat unsupported as failure" was a design preference until a policy that blocks nothing came back as unsupported from the checker and valid from the linter. (5) **Trying a format on yourself is fast and specific.** Five inventory entries took minutes and found three gaps, none of which the design review had.
- **Implication:** Before a planned test, check that the thing under test actually starts. If it does not, split the plan into what still can be tested and what cannot, run the first, and write the second down as untested, not as passed or skipped. Do not buy a test result with a security regression without asking. Prefer a small real trial of a format over further review of it.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-22 (satisfies the PRD-0004 distillation rule fired by editing OPP-0073 and OPP-0075; substantive connection — this is the first run recorded in OPP-0075 and the trial recorded in OPP-0073. Medium confidence: one machine, one release, seventeen policies, five entries.)

### Write the exit condition a stage cannot meet into the plan as "may wait indefinitely", so nobody schedules around it

- **Context:** PRD-0042 planned four stages, each gated on use by a first consumer, and three weeks later the consumer turned out not to exist. PRD-0043 was written the day after that correction, for an overlay whose first user is the harness itself.
- **Observation:** (1) **The stage gate was kept and its weak point was named.** Two of PRD-0043's three stages can be met by this repository. The third needs a project that configures TLS, manages keys, or signs tokens, and the repository does none of those, so the PRD says in the stage itself that no such project is identified and the stage may never start. (2) **A self-hosted first user proves less than it seems.** Four of five entries in the trial inventory are decided by other parties, so the repository exercises the format's "unknown" and "platform-controlled" paths well and its key-management paths not at all. The PRD records which fields went untested. (3) **Findings from a trial went in as decisions, not as open questions.** Three format changes were settled by having tried the format once; reopening them in the PRD would have discarded the only evidence available. (4) **An earlier record had to be corrected by the PRD.** The proposal excluded hashes on the strength of a secondary account; the primary source said otherwise, and the stale line stayed in the proposal until the PRD's drafting met it.
- **Implication:** For each stage, ask who can meet its exit condition today, and if nobody can, say so in the stage. When the first user is yourself, list what your own case cannot exercise. Promote trial findings to decisions. When a PRD contradicts its promoting record, fix the record in the same change.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-22 (satisfies the PRD-0004 distillation rule fired by editing OPP-0073; substantive connection — this is how PRD-0043's stages were set. Medium confidence: the PRD is filed and nothing under it is built.)

### A shape validator's first runs should be read for three things: what it wrongly flagged, what it rightly flagged, and what it can never flag

- **Context:** PRD-0043 Stage 2 added `validate-crypto-inventory.sh`, which checks the shape, listed values, dates, and review log of a cryptographic inventory. It was written the same day the inventory's first review had found that inventory wrong about which key signs the repository's history.
- **Observation:** (1) **Its first false positive was a formatting collision, not a logic error.** Two tool names in backticks inside a value field were read as values outside the list. The choice was between a looser parser and a stated rule; the rule was kept (backticks are reserved for values in three fields) and the prose changed, because a parser that guesses which backticked word is the value cannot be explained to an author. (2) **Its first true positive was in the example, not the real artifact.** The fictional sample had no review log. Examples drift from a contract the moment the contract gains a requirement, and running the validator over every sample in CI is what caught it. (3) **Its blind spot was already documented by the time it shipped.** The validator passes the inventory as first written and as corrected. Having a concrete instance of "well-formed and wrong" made the limitation a sentence in the README instead of a caveat nobody believes. (4) **A review requirement can be made checkable without checking the review.** The validator cannot tell whether anyone looked, but it can refuse a "last reviewed" date newer than the newest log entry, which turns a silent date bump into a visible omission. (5) **Adding one validator exposed an old inconsistency in another.** One validator had never had the uniform help flag, so it sat outside the help tests and the documented test count had been wrong by three.
- **Implication:** When a shape validator first runs, record its false positives, its true positives, and one concrete case it cannot catch, and put the last in the documentation a user reads. Prefer a rule an author can follow over a parser that infers intent. Run new validators over the examples as well as the real artifacts. Where a process step cannot be verified, check for the record it should leave. When a count has to be bumped, check that the thing being counted was right before.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-23 (satisfies the PRD-0004 distillation rule fired by editing the `management/crypto-agility` module; substantive connection — this is what the validator added to that module showed on its first runs. Medium confidence: one validator, two inventories.)

### To find which lists nothing guards, delete one row from each and see what fails — the survey costs minutes and finds real drift, not only missing checks

- **Context:** After a new skill was registered across six files by hand, one row was deleted from each file in turn on a throwaway copy, to see which validator would notice. None did. The same test was then run across the repository's other hand-kept lists, and led to list-completeness checks 13, 14, and 15.
- **Observation:** (1) **The test is cheap and has no false reassurance.** Fourteen deletions across nine files took one command; ten went unnoticed by every validator. A passing suite had said nothing about them. (2) **Unguarded lists had already drifted.** Five were wrong on the day: the examples index named two of six sample projects, and a tool, a template, and a validator were each missing from a list. Nobody had been misled yet, which is why nobody had noticed. (3) **Which lists to guard is a judgment about the reader.** The ones given checks are those that tell an assistant or a person what exists and is enforced: skills, agent modules, validators. Navigation aids were fixed by hand and left unguarded, and that choice is recorded. (4) **One candidate check was declined on purpose.** "Every validator runs in CI" is false for four validators by design; a check would need an exception list, which is another hand-kept list. (5) **A hand-kept list inside the test suite had hidden a defect.** The help-flag tests enumerated validators by name, so the one validator without a help flag was simply not in the list. Discovering the scripts from disk removed both the list and the gap. (6) **An earlier check passed for the wrong reason.** One of the existing checks matched a module's path anywhere in a file, and an unrelated entry mentioning that path satisfied it; the deletion test is what exposed it.
- **Implication:** After adding anything to a set of lists, delete it from each list once and confirm a check fails. Run the same survey over the other lists when the first one finds a gap; expect drift as well as missing guards. Guard the lists that shape what a reader believes is enforced, fix the rest by hand, and write down which is which. Where a test suite enumerates the things it tests, derive that enumeration from the things themselves.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-23 (cycle-end distillation for the list-completeness work of 2026-12-16 to 2026-12-23: checks 13 to 15 and the five list corrections; substantive connection — this is the method that found them. High confidence in the facts; the survey covered this repository only.)

### Review a record by looking at the thing it describes, not at its configuration or its previous text — the first inventory review found the wrong key recorded for the repository's own history

- **Context:** This repository's cryptographic inventory was written on 2026-12-22 and reviewed the next day, as PRD-0043 Stage 1 required before any validator was built. The author of both was the same assistant, with the repository open both times.
- **Observation:** (1) **The inventory said commits are signed with the maintainer's key, and that was true of the settings and false of the history.** Pull requests are squash-merged, so 194 of the last 200 commits on the main branch were created and signed by the code host with a different algorithm. The first pass read the signing configuration; the review read the commits. (2) **Three of five entries changed and two were added within a day.** One had been marked unassessed because the tool at hand could not report the fact; a different tool on the same machine could. One list of installs was simply incomplete. (3) **None of it was a shape error.** A validator written the same day passes both the wrong inventory and the corrected one. (4) **The stage gate is why the review happened at all.** The plan forbade building the validator until the inventory had been reviewed on a later day; without that, the validator would have been built on an inventory nobody had checked, and its green result would have been taken for more than it was. (5) **Recording how each fact was checked is what made the review auditable.** The review log lists, per entry, the method and the result, and the validator now refuses a review date with no such entry behind it.
- **Implication:** When reviewing any record of how a system is, go to the system: the commits and not the signing settings, a live connection and not the documented policy, the workflow file and not the summary of it. Expect a careful author to be wrong about something they inferred. Keep a gate between "contract written" and "enforcement built" that requires real use on a later day. Make a review leave a record of what was looked at.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-23 (cycle-end distillation for the first inventory review of 2026-12-23 under PRD-0043; substantive connection — this is what that review found and why it was required. High confidence in the facts; one inventory, one review.)

### Count a recurring pattern by searching the record, not from memory — observations filed under different headings with no shared tag are undercounted

- **Context:** At the end of a three-week stretch of work the author told the maintainer that a dated outside fact had turned out wrong "three separate times this month" and that this was enough to propose an operating principle. Before writing the proposal, OPP-0076, the observations file was searched for the vocabulary of the pattern.
- **Observation:** (1) **The search found eight instances since September, not three.** Four were from before the month the author remembered, two of them written by an earlier model version, and one from that month had been forgotten. (2) **Nothing linked them.** The four observations behind the § 10 promotion each cited the one before under a shared bracketed tag, so counting them was a lookup. These eight sit under eight unrelated headings, each named for its own lesson, and most do not refer to an earlier one. (3) **One remembered instance did not belong.** An install that could not start was recalled as the same pattern; on reading, it is about local state and not about a fact read from outside, and it is left out of the count. (4) **The undercount would have weakened the case and the wording.** Three instances from one month and one vendor reads as a habit of one piece of work. Eight over three months, covering a tool's command line, a protocol specification, a package index and a standard, is what shows the pattern is general, and an older instance supplied the rule's clause about re-reading on the day of a decision.
- **Implication:** Before proposing to promote a pattern, search the observations file for its vocabulary and read each hit, and state the count from that search. When writing an observation that repeats an earlier lesson, name the earlier one in the text so the next count is a lookup. Drop remembered instances that do not fit on reading, and say which were dropped.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-23 (satisfies the PRD-0004 distillation rule fired by filing OPP-0076; substantive connection — this is how OPP-0076's evidence list was assembled and why it differs from the count first reported. Medium confidence: one search, by keyword; an instance phrased in other words could still be missing.)

### A validator that skips when it cannot find its input, and exits 0, will be reported as passing — read the log line, not the check mark

- **Context:** Two validators in this repository's own CI compare a pull request with its base branch: one lints the shape of newly added observations, the other scans new lines for names that should not be published. An agent reviewing an unrelated design read the CI log for the pull request under review and found both had printed a note and skipped. The author confirmed it from the log of a second run.
- **Observation:** (1) **Both looked for a local branch named after the base.** A pull-request checkout has only the remote-tracking ref. A third validator in the same job resolved the base correctly, through a shared helper the other two did not use. (2) **Each treated "base not found" as "nothing to check" and exited 0.** The comment beside one says this was meant for a shallow checkout. The job step went green, so the check list showed it as passed. That is what the logs show for the runs that were read (one from 2026-12-14, two from 2026-12-26); by the same logic it holds for every pull request run with this checkout configuration. (3) **Local runs hid it.** On a developer's machine the local branch exists, so the same command lints properly. The author ran both locally before every push in this stretch of work, saw them pass, then saw the CI job pass, and took the second as confirming the first. An earlier note in the author's own memory says these validators "only fire in pull-request diff mode", which was true locally and false in CI. (4) **Nothing was wrongly let through that the local runs would have caught**, as far as is known: the observations merged in this period were linted locally. But a contributor who did not run them locally would have had no check at all. (5) **It was found by reading a log for another purpose.** No test covered the checkout shape CI actually has, and the count of passing checks could never have shown it.
- **Implication:** A check that cannot find what it needs must fail in CI, not skip; keep a quiet skip only for local use and make CI opt out of it explicitly. When several scripts need the same lookup, put it in the shared library so one correct version exists. Test a diff-based validator in the checkout shape CI gives it, not only the shape a laptop has. When reporting that checks pass, open the log of at least one run and read what each step printed. Treat "passed locally and passed in CI" as two facts that may have different causes.
- **Confidence:** high
- **Severity:** risk-bearing
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule; substantive connection — this is the defect the change fixes and how it was found. High confidence in the facts: read from the CI logs of two runs and reproduced in a test repository with only a remote-tracking base.)

### A test suite inherits the developer's global tool settings unless it sets its own — and "I ran it and it passed" can depend on a setting nobody chose

- **Context:** The integration suite builds throwaway git repositories and commits in them. The maintainer's machine signs every commit through a password manager's agent. During a day of review work several agents each ran the suite, and signing then stopped working for the author's real commits until the maintainer attended to the password manager.
- **Observation:** (1) **Three of the suite's helpers turned signing off in their temporary repositories and the rest did not.** Whoever wrote each helper either met the problem or did not. Nothing in the suite said why the line was there, so new helpers were written without it. (2) **The cost fell somewhere else.** The tests passed. What failed was the next signed commit, in a different directory, minutes later, with a message about a commit object that named neither the suite nor the agent. (3) **Runs by the author usually finished; runs by agents stalled.** The same command behaved differently depending on whether the signing agent had recently been approved for that process, which is a property of the desktop session and not of the repository. (4) **A setting exported in one shell call was gone in the next.** The author's first workaround set an environment variable and then ran the suite in a later call, where the variable no longer existed, and the run stalled again. (5) **The fix that holds is in the suite itself:** it now tells every git process it starts not to sign, through git's own environment configuration, and a test asserts it. That the agents' runs caused the stall is the probable explanation and was not proved.
- **Implication:** A test suite that starts a tool should pin the tool settings it depends on, in one place, with a comment saying what breaks without it. When a helper carries an unexplained configuration line, find out why before writing a second helper without it. Tell agents how to run a suite safely on this machine in the brief that asks them to run it. When a side effect of testing lands on real work, look at what the tests start, not only at what they assert.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-27 (cycle-end sweep; substantive connection — this change contains the fix. Medium confidence: the stalled processes and the missing configuration lines were observed directly; the causal link to the signing outage is inferred from timing.)

### When a queue of pull requests is the bottleneck, rehearse the merge instead of opening another — and have each change read by someone who was not given its conclusions

- **Context:** Over three days a backlog of sixteen records was re-read and worked through. Eight pull requests were open at once, none merged, most adding to the same two append-only files and the same index tables. Each had passed its own checks.
- **Observation:** (1) **Per-request checks could not see the combination.** Each request was tested against the main branch as it stood. Whether all eight together still passed was unknown until they were merged, in order, into a throwaway copy and every validator and test suite was run there. They did. The rehearsal took minutes and found two sentences that would become untrue only once two particular requests had both landed. (2) **The conflicts were all of two mechanical kinds:** both sides appended to the same file, or two requests each changed a different row of the same table. Knowing that in advance turns a merge day from eight surprises into a script. (3) **Every change that was given to an independent reviewer came back with real defects**, after the author's own review and a green check run. Across six changes these included a crash on a result type nobody tested, a rule that argued from the wrong case, two statements untrue on disk, a guard that fixed one path of several, a design that could not have worked in the ordinary order of events, and the discovery that two checks in CI had been skipping all along. The reviewers were given the claims and the code, told to reproduce what they found, and not told what the author believed. (4) **The reviews cost less than the defects would have.** Each took a few minutes of machine time. Several of the defects would have shipped behind a passing check list. (5) **The author stopped adding requests once the queue itself was the risk**, and reported that, which was the useful thing to say.
- **Implication:** When several open changes touch the same files, merge them all into a scratch copy in the intended order and run everything before asking for the first merge. Record the kinds of conflict found so the real merges are routine. Treat an independent read as part of finishing a change that states outside facts, writes instructions, or alters what a command does; brief the reader with claims to test, not conclusions to confirm. This pattern has now been seen six times in one week and is a candidate for an operating principle; promotion is the maintainer's decision.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-27 (cycle-end sweep; substantive connection — one of the reviews described here found the defect this change fixes. High confidence in what was observed; the count of six is of changes reviewed in this stretch of work, all by the same author with the same kind of reviewer.)

### Re-reading a whole backlog against disk and current sources sorts it by what each record waits on — and the shipped documents around an unbuilt proposal need the same re-read

- **Context:** Sixteen open records, some seven months old, were re-read before choosing what to build next. Four research agents each took four records with one brief: check the premise against the repository, look for work that already shipped or superseded it, re-read outside facts from the publisher, name who would use it, and size it. The claims the ordering leaned on were then re-run by the author.
- **Observation:** (1) **Age did not predict the outcome; what the record waited on did.** Two records had work that could start at once, both filed in September with a real user or a plainly false statement on disk. One was dead: its only evidence, a helper service in an upstream project, had been deleted there in October, and the record carried its own rule for that case. Nine waited on a decision only the maintainer could make, and for three of those it was the same decision, whether one onboarding is still going ahead. Four waited on a user who has not appeared. (2) **Outside facts had moved in most records that had any.** A minimum language version, a coding standard, a package's version and dependency pins, a publisher's name, a vendor's permission model, and four of eight rows in one record's own verification table. In one case the change removed the record's central claim. (3) **Three shipped files described a proposed validator as running.** They were written when a sibling validator shipped and its proposed twin was expected to follow; the twin's record stayed at proposed and nothing compared the two. No validator catches a present-tense sentence about a script that does not exist, because the sentence names the script in prose and not as a link. (4) **Two index rows still repeated claims their own record had withdrawn.** The record was corrected at its hold review and its status was updated in the indexes, but the descriptive text beside the status was not, and the status check passes on the status alone. (5) **The agents declined to look at the maintainer's own forks**, because doing so would have put a personal handle in a web request, and said so. Every "is that project still live" answer is therefore marked unverified.
- **Implication:** Before ordering a backlog, re-read every record and sort by what it waits on: nothing, a decision, a user, or an outside event. Ask the shared decisions once. When a record is deferred or stays proposed for long, search shipped documents and code comments for its artifact names stated as present fact. When a hold review corrects a record, correct the description in its index rows in the same change, not only the status. Give research agents the rule about personal identifiers in outside requests and expect the gap it leaves to be reported.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule fired by editing OPP-0014; substantive connection — OPP-0014's disposal and the corrections in this change are results of that re-read. Medium confidence: one pass; the author re-ran the repository claims and five of the outside claims, and took the rest from the agents' reports.)

### "This vendor has no such feature" is a dated fact too — and a record's own verification table goes stale in the same way as the claim it verified

- **Context:** The coordination documents said one vendor's tool had no headless command line, and used it as the example of a tool no adapter can reach. OPP-0064 recorded in September that this was false and carried a table comparing a peer's report with the vendor's documentation. Three months later the correction was built. A research agent was told to write from the vendor's current pages and not from that table.
- **Observation:** (1) **A statement of absence ages faster than most facts, because vendors add things.** The original line was written in August and was false by mid-September at the latest. It had no date and no source beside it, and it sat in a contract as the illustration of a general rule, where nobody would think to re-check it. (2) **Much of the verification table had moved.** Two flags it called undocumented in the headless section now appear in the vendor's pages, one of them only on the reference page. Two of the three linked issues were already closed when the record was filed (states and dates read from the GitHub API on 2026-12-26; the threads were not re-read). And the vendor now documents a different exit-0 case from the one the record took from an issue: a refused action does not fail the run, while a run that produces no response is said to exit non-zero. (3) **The correction changed the design the record proposed.** The record's third permission model was "deny everything or allow everything". The current documentation describes a default mode that performs some actions and refuses others quietly, which is a different thing to govern and is a case exit status cannot show. (6) **An independent review of the change caught what the author's review missed.** The first runner fix crashed on a non-text result, the first wording of the new rule argued from the refused-action case to an empty-output check that does not follow from it, and one route was described as available when nothing here could drive it. A reviewer given the diff and the vendor's pages, and not the author's conclusions, found all three in minutes. (4) **The new facts opened a route the record never considered.** The vendor now ships a protocol server that an existing binding in this repository might drive, which could make the command-line adapter unnecessary. (5) **Keeping the general rule and removing the named example was the right repair for the contract.** The rule, no headless surface means no adapter, is still true; the example was what had expired.
- **Implication:** Write "X does not support Y" with a source and a date like any other outside fact, and prefer an unnamed illustration in a contract to a named vendor. When building from an old record, treat its verification table as a list of things to re-read, not as findings. Re-read before designing, because the change may be to the design and not only to the wording. Leave dated historical records as they are and correct the documents that speak in the present tense. Have a change that restates vendor behaviour reviewed by someone who reads the vendor's pages independently.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule fired by editing OPP-0064; substantive connection — this is how OPP-0064's first three findings were built. Medium confidence: documentation only, read by a research agent, spot-checked by the author, and checked statement by statement by a second agent; no live run of the tool.)

### Reproduce a recorded defect before fixing it — the fix may be the one the record asked for while the symptom is not the one it described

- **Context:** OPP-0063 recorded five ways a harness upgrade broke consumer projects, each said to be re-derived against the validators on disk. Three months later the three that needed no decision were built by an agent told to read the record first and to report anything in it that was wrong or already done.
- **Observation:** (1) **One symptom was misdescribed.** The record said a count validator, run in a project without the harness's own directory layout, reported count mismatches that read as drift. Run that way it printed nothing and exited 1: an early command failed with its error output suppressed, and the shell's strict options ended the script. The guard the record asked for is still the right fix, but the message, the code comment and the test had to be written for the real behaviour, and a silent non-zero exit is a worse defect than the one recorded. (2) **A neighbouring case had the same cause.** A root with the top directory but not the one below it failed in the same silent way. The agent, told not to change behaviour beyond the brief, pinned it with a test and reported it. The author widened the guard by one path segment, and an independent reviewer then showed the same failure one directory further on; the guard now checks every directory the script reads. Patching the reported instance twice was slower than reading the cause once. (3) **A headline number could not be reproduced.** The record said nine of fourteen validators crash on a renamed module. One was confirmed. The runbook says what was confirmed and gives no count. (4) **One fix was half done already.** The help text named the ignore file; what was missing was the sentence saying when to use it. (5) **Building the runbook checklist found an error in the runbook itself.** It tells readers to look for breaking changes under a heading in a file where the rename in question was never recorded. The maintainer then decided the rename question, and the rename is now recorded in that file. (6) **An independent review found that the new checklist itself stated two things that were not true on disk**, and that two other documents still told readers to do what the new message says not to. The author had checked each sentence's source and not what a reader following it would find.
- **Implication:** Before fixing a recorded defect, run the failing case and write down what happens, even when the record says it was re-derived. Write messages, comments and tests from the observed behaviour. When the reproduction shows a neighbouring failure outside the brief, pin it with a test and report it, so that fixing it is a decision and not a side effect. Leave out of user-facing documents any figure from a record that the build did not reproduce. A script that suppresses a command's error output under strict shell options can end with no message at all; check for that pattern when a validator "fails oddly" outside its home repository, and fix the pattern, not the first path that shows it. When a change alters what a command does for some audience, search the other documents that tell that audience to run it. Test an instruction by following it, not by confirming its parts.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule fired by editing OPP-0063; substantive connection — these are the differences between OPP-0063's findings and what building three of them showed. Medium confidence: the author re-ran the old script's silent exit, the new guard, the test suite and two of the runbook's claims; the rest is the agent's report.)

### When a proposal waits while a neighbour ships, write its PRD from the neighbour's shipped terms — and look for the input the proposal's rule needs but never located

- **Context:** OPP-0052 proposed a verdict file for cross-assistant reviews and a check that a merged piece of work had a verdict from a different provider than its author. It waited five months. In that time a coordination module shipped with its own `verdict` message. On acceptance a research agent gathered the facts on disk and the author wrote the PRD.
- **Observation:** (1) **The proposal and the shipped module used different words for the same decision.** One said approved, rejected, approved-with-findings; the other approve, reject, revise, and a validator already enforces the second. Building the proposal as written would have put two verdict vocabularies in one repository. The PRD takes the shipped one, since changing an enforced contract to match an unbuilt sketch has a cost and the reverse has none. (2) **The proposal's main rule depended on a fact it never said where to find.** "A different provider than the author" needs the author's provider. The repository has provider fields in other places (a trace attribute in a template, agent-pack ids), but nothing records which provider wrote or reviewed a piece of work; the first draft said "no machine-readable provider anywhere", which a reviewer showed was too broad. The rule was checkable only once the PRD made the review request declare it, and that makes the check as good as the declaration, which the claim table says. (3) **The module home question had been overtaken.** The proposal offered two homes; a third now owns the directory the files would live in. (4) **The repository cannot be its own first user for the rule that matters.** Its reviews, including two run this week, are one provider's assistants reviewing each other. It can exercise the file shapes and not the different-provider check, so the first stage's exit condition names an adopter that does not yet exist and says the stage may wait. (5) **"Unchecked" had to be said several ways.** That the named provider is real, that work needing review got a request, that a request is closed and not left open, and that a review was careful are all outside what a file check can see. (6) **The first draft copied its sibling's weakest part.** It said the validator would compare against the base branch "like its sibling" and exit 0 when no base was found. A reviewer read the CI log and found the sibling doing exactly that on every pull request and checking nothing. It also said base-branch files would not be re-read, which would have made the main check impossible, since a verdict is normally committed before the request it covers is closed. Both were design errors that only showed when someone walked the normal three-pull-request sequence through the rules.
- **Implication:** When promoting an old proposal, read what shipped beside it first and adopt its enforced terms. For each rule the proposal wants enforced, ask what input the check reads and where that input is recorded today; if nowhere, the PRD must create it and label the check by the trust that input deserves. Ask whether this repository can exercise the rule on itself, and if only partly, say which part. List what the check cannot see as claims in the table, not as caveats in prose. Before writing "like the existing one", check that the existing one works where it runs. Walk the ordinary sequence of commits through a diff-based rule before calling it implementable.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule fired by editing OPP-0052; substantive connection — these are the choices PRD-0044 makes and why. Medium confidence: design only; nothing built; the facts on disk were gathered by a research agent and the vocabulary, module paths and absence of the proposed files were re-read by the author; the design was revised once after an independent review.)

### Extending a shipped heuristic is cheaper than adding a validator, and it inherits the heuristic's blind spots — check it against the case that asked for it

- **Context:** OPP-0017 asked for a new validator to flag health data written to logs, drawn from onboarding one PHP project. The privacy validator already carried an advisory check for personal data in log lines, with a fixed word list. The maintainer chose to make that list extendable per project. An agent built it and reported where the result fell short of the record.
- **Observation:** (1) **The extension was small and safe to ship.** One optional key in an artifact the validator already reads, terms restricted to plain identifiers so none can act as a pattern, and a byte-for-byte comparison showing no change for a project that declares nothing. No new validator meant no catalog, count, or workflow changes. (2) **It may find little on the kind of project that motivated it.** The inherited check looks in five directory names and for four logging words as whole words. The motivating project is written in PHP, which has a built-in logging function with an underscore in its name, so not one of those words. The record's case was never run against the shipped check before choosing to extend it, and still has not been. (3) **The requirements document for the validator disagrees with the validator, and with itself.** It lists detection of personal data in source files as out of scope and calls the warning layer advisory only, while also requiring a warning layer for privacy-risk patterns. The shipped script has scanned source lines since it was written, and has a flag that turns the advisory into a failure which the document never mentions. Nobody had compared them. (4) **Declared terms shift labels, not counts.** A line that used to be reported under a later pattern can now be reported under this one, because the first matching pattern wins. Only projects that declare terms see it. (5) **The agent listed what was not built without being asked twice**: no preset, no allowlist, no audit-log distinction. That list is the honest size of the gap between the record and the change. (6) **A reviewer then found crash paths that predated the change.** YAML the parser refuses, and a source file with a stray byte, each produced a stack trace before this change and after it. Adding a user-supplied key to an old parser path makes its old failure modes the new feature's failure modes.
- **Implication:** Before extending an existing check to cover a new need, run the existing check on the case that raised the need and see what it finds. Record the inherited limits beside the new feature, in the record that asked for it. When a validator and its requirements document disagree about scope, say so where the next reader will look, and fix one of them. Restrict any user-supplied matching term to a shape that cannot be a pattern, and prove no-change for those who supply none.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule fired by editing OPP-0017; substantive connection — this is what building OPP-0017's validator slice showed. Medium confidence: the limits are the building agent's report from reading and running the script; the author re-ran the test suite and read the scan-directory line, and did not run the check on the motivating project, which is not available.)

### "Govern the gate, do not run the tool" becomes buildable once you ask what a file check can see — and a new check on an existing module needs a soft landing for those already using it

- **Context:** OPP-0020 proposed a validator that would run a project's evaluation tool and gate on the result. The maintainer decided a harness validator must not execute a project's tool and asked for a declaration check instead, in the shape of the existing static-analysis coverage check. An agent built it and reported each place it departed from that sibling.
- **Observation:** (1) **The decision turned an open design into a list.** "Run the runner" raised questions about sandboxes, secrets and cost that had kept the record parked for seven months. "Check the declaration" needed four fields and a rule for each. Of the record's own four questions about a gate, a file check answers two (declared, pinned) and cannot answer the other two (invoked, gating); the module's README now says which. (2) **The sibling's posture would have broken existing users.** It fails when the declaration is missing. A project already using the eval module has a strategy file written from a template that had no declaration, so copying the sibling would turn its CI red on upgrade for something it was never asked to write. The new check warns for a missing declaration and fails only for a wrong one, with a flag to make the warning fail. (3) **"Missing" needed a definition, and the first one was wrong in both directions.** A file with unrelated front matter has front matter and no declaration, which the first version handled. But it decided "absent" from where the file started, so a wrong declaration behind a byte-order mark, a blank line or a comment only warned, and a file that merely opened with a Markdown rule failed outright. A reviewer found both. The rule now asks whether any fenced block holds one of the fields: if so the declaration is present and every problem fails, including being in the wrong place; if not it is absent, whatever the file starts with. (4) **A new validator touches about sixteen files here**, most of them counts and lists, and two validators catch a missed one. The agent confirmed the coupling by adding only the script to a clean copy and watching both fail. (5) **Following the newest example copied its omissions.** The last validator added is missing from two run-chain lists and both consumer CI templates. The agent noticed because the older sibling is in all four, added the new one to the templates, and reported the gap for the other. One of those lists is in a governance entry-point file, so that edit was left out of this change and the drift is recorded.
- **Implication:** When a proposal stalls on what a tool might do, ask what a check over committed files could confirm, and state the questions it leaves open. Before adding a check to a module people already use, read what their existing artifact looks like and make the first release advisory for what they were never asked to provide. Define "absent" precisely when the carrier, such as front matter, has other uses. When using the latest addition as a worked example, compare it with an older one to find what it skipped. When a check has a soft case and a hard case, test the boundary from both sides with input a tired person would write. Write a "must be pinned" rule as what is accepted, not as a list of rejected words. Run parsers of untrusted text on the language version CI uses, with a size limit in front of them.
- **Confidence:** medium
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-26 (satisfies the PRD-0004 distillation rule fired by editing OPP-0020 and the eval-gated-testing module; substantive connection — this is how OPP-0020's decided slice was built. Medium confidence: built and tested by an agent on fixtures and temporary projects; no real project uses the check yet; the author re-ran the suite and the catalog validators.)

### A rehearsed merge queue went in as predicted — what made the real merges routine, and what the rehearsal could not settle

- **Context:** Eight pull requests had been merged together in a throwaway copy the day before, which predicted two kinds of conflict and two sentences that would go stale. The next day the maintainer named them for merging, one first and then seven in a stated order. This records how the real merges compared with the rehearsal.
- **Observation:** (1) **The prediction held.** Every conflict in the eight real merges was one of the two kinds seen in rehearsal: both sides appending to the change log or the observations file, or two changes touching neighbouring rows of an index table. No source file conflicted, though four of the changes edited the same test file. (2) **The scripts written for the rehearsal were the scripts used for the merges.** Keeping both appended entries, and choosing for each table row the side that differs from the common ancestor, were written once and run more than a dozen times. Nothing was resolved by hand. (3) **Merging the first change, then bringing every remaining branch up to date at once, bought evidence early.** The first change repaired two checks that had been skipping in CI. Updating the other seven immediately meant each then showed those checks really running on its own content, before any of them was merged, and each run log was read to confirm it. (4) **Sentences that depend on two changes both landing were fixed on whichever of the two merged second**, in the same step that brought it up to date, so the main branch never carried the stale sentence. One was a count ("the twenty-ninth validator" claimed by two changes); the rehearsal had found it only because both were present in one tree. (5) **What the rehearsal could not settle was order within a date.** Seven change-log entries carry the same date. The rule used, the branch being merged goes on top, is consistent and reflects merge order, not the order the work was done. (6) **Each merge waited for its own green run after the update**, about three minutes each. With administrator merge available that wait was optional; it is what made "merged" mean "merged and checked against everything before it".
- **Implication:** Keep the rehearsal's resolution scripts and use them for the real merges, so the two cannot differ. After the first merge of a queue, update every remaining branch straight away if that merge changes what the checks do. Put a fix that depends on two changes on the second of them to land. Wait for each updated branch's own run and read its log before merging it, even when the tooling allows skipping the wait. Expect same-day entries in an append-only log to record merge order.
- **Confidence:** high
- **Severity:** informational
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-27 (cycle-end sweep after the merges; substantive connection — this reports the outcome of the rehearsal recorded in the observation before it. High confidence: eight merges, all observed; one maintainer, one repository, one day.)

### A rule an automated contributor cannot satisfy turns every one of its changes into the same manual fix — count the repeats before deciding whether the rule or the routine should change

- **Context:** This repository requires a change-log or dependency-log entry alongside any change to a CI workflow file. Dependabot proposes version bumps to the GitHub Actions that the workflow pins by commit. It cannot write the entry, so each of its pull requests arrives with the companion check failing. The dependency log now carries a row for each one that was fixed by hand.
- **Observation:** (1) **The same fix has been made for ten pull requests**, recorded as eight rows in the dependency log, the first for pull request 17 and seven of the ten since October. The log records each one; nothing recorded the pattern. (2) **The manual step is where the useful check happens.** Writing the row means comparing the pinned commit with the upstream release tag and reading the release notes for what changed, which is the review a dependency bump deserves and which Dependabot's own description does not replace. A rule that simply exempted the bot would remove the failing check and that review with it. (3) **The cost is latency, not effort.** The fix takes a few minutes; the pull request sat red for two days because nobody was looking. For a security update that delay would matter. (4) **The failure message does not say this is the expected case.** It lists five kinds of file that would satisfy the rule. Someone meeting it for the first time on a bot's pull request has to work out that the dependency log is the one meant. (5) **Three ways to change it are visible and none has been chosen:** leave it as a routine and write the routine down; have a workflow append a draft row that a person completes; or exempt the bot for pinned-commit bumps and add a check that the commit matches a release tag. Each moves the review to a different place.
- **Implication:** When the same manual fix appears in a log for the third time, record the pattern as well as the instance. Before exempting an automated contributor from a rule, ask what a person was checking when they satisfied it by hand, and keep that check somewhere. If the routine stays manual, say so where the failure appears, and decide how quickly a red bot pull request should be looked at.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-30 (cycle-end sweep; substantive connection — this change is the latest instance. High confidence in the count, read from the dependency log's rows; the three options are the author's and were not discussed with the maintainer.)

### A check shipped to others has to be run the way they will run it — and an exemption should follow the text it excuses, not the place the check happens to be run from

- **Context:** The consumer CI template runs a scan of agent-facing text for instruction-like phrases. The harness's own governance skill quotes those phrases to explain them, and the harness keeps the exemptions for that in an ignore file at its repository root. A reviewer, checking an unrelated documentation change, ran the template's steps against a sample project with the harness mounted as a consumer would mount it.
- **Observation:** (1) **The step failed for every such project.** The scan read the ignore file from the project being checked. In the harness's own repository that is the harness's file, so the scan passed there. In a consumer's project it is the consumer's file, which does not exist, so the harness's own skill text produced nine failures the consumer could neither fix nor honestly exempt. (2) **Nothing ran that step in that shape.** The harness's CI ran the scan on itself. The loop that checks the sample projects ran six validators and not this one. The template was therefore shipped with a step that had never been run where it would be used. (3) **The right fix was about ownership of text.** Copying the harness's exemptions into every consumer would have let a consumer excuse its own text with them, and would drift. The scan now reads the mounted harness's own ignore file and applies it only to text shipped with the harness. A test appends the excused sentence to a consumer's own entry-point file and requires a failure. The first version decided "shipped" by location alone, and an adversarial reviewer showed that a sample project, which sits inside the harness's own tree, was then excused as if it were harness text; ownership needed a second condition. (4) **Adding the scan to the sample loop found a second, unrelated failure at once:** a sample's own entry-point file contained an ordinary sentence that the scan reads as an attempt to assign a trust tier. The sample is meant to be copied. (5) **The neighbouring finding had the same shape.** A validator that compares with the base branch found nothing to compare, said so, and passed. It had the setting to refuse that in two sibling validators and not in the third, because the siblings were fixed one at a time when each was noticed. The first version of this fix repeated the mistake at smaller scale: it checked that the base branch could be found and not that it could be compared, and a shallow checkout still passed. (6) **The reviewer also found that an exemption excused the whole file.** A pattern written to excuse one quotation matched anywhere in the text, so any later occurrence of a flagged phrase in that file passed too. That was true before this change and would have been shipped to every consumer by it.
- **Implication:** For anything a template tells others to run, keep a test or a CI job that runs it in their layout, not only in this repository's. Scope an exemption to the owner of the excused text, and test that it does not reach the other party's files. When a fix is applied to one of several validators that share a behaviour, list the others and fix or record each in the same change. Expect the first run of a check in a new place to find something, and plan to read what it finds. Before widening who an off-switch serves, find out how far it already reaches. Check that a guard is "comparable", not merely "present". Have a change to a scanner attacked by someone told to break it, with the specific claims to break.
- **Confidence:** high
- **Severity:** risk-bearing
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-31 (cycle-end distillation for this change; substantive connection — these are the two defects it fixes and how they were found. High confidence: both reproduced by the author before fixing, with tests that fail without the fix; whether any real consumer project hit the first defect is not known.)

### A guard on a list must count what it means to count, and must fail when what it reads is missing — a first version that did neither passed every test its author wrote

- **Context:** Lists of validators to run had drifted from what CI runs. A check was added to compare the list in the agent manual with the CI workflow, and the two consumer CI templates with each other. An implementing agent built it with tests, a deletion test on four lines, and a mutation table in which every mutant was killed. A second agent was then asked to break it.
- **Observation:** (1) **It compared names, and the workflow runs nine validators twice.** Each of those runs once against the repository and once in a loop, eight over the sample projects and one over the shipped compositions. Deleting the repository step left the name present through the loop, so the check passed. The reviewer deleted all eight main steps at once and it still passed. The implementer's deletion test had happened to pick a validator that runs once. (2) **It read a heading and treated its absence as nothing to do.** Changing one letter's case in the heading reduced the assertions from 879 to 854 with exit 0. A check written to stop silent drift could itself be silently switched off, by the kind of edit it exists to catch. (3) **The mutation table was complete and the check was still wrong.** Mutation testing asks whether the tests pin the code. It cannot ask whether the code compares the right thing. Both defects were in what the rule meant, and were found by deleting real lines from the real files, one at a time, all of them. (4) **Telling the harness's own repository from a consumer's needed a deliberate signal.** In a consumer the files are legitimately absent, so absence had to stay a no-op there and become a failure here. The first signal was a directory a copy-mode consumer also has; the one now used is the project id the installer already keys on. (5) **The explanation written beside the check was wrong too.** A comment said CI omits three validators because their modules are inactive in this repository. CI runs seven others whose modules are equally inactive. No record gives the reason, so the comment now says only what is true. (6) **A second review of the fixed version found the first defect's twin.** The repository was recognised by matching its project id as plain text, so writing the id in quotes, or adding a comment after it, switched the first comparison off with exit 0. It also found three wrong numbers in this record and the change-log entry, including the count of doubled validators, which the first reviewer, the implementer and the author had all repeated as eight when it is nine.
- **Implication:** When a check compares two lists, ask what one entry stands for in each, and whether something can appear more than once. Run the deletion test over every line the check is meant to protect, not a sample. Decide what the check does when its input is missing, in the repository it guards and in the ones it does not, and make the first a failure. Use mutation testing to find untested code and a reader told to break the rule to find the wrong rule. Do not write a reason for an omission unless a record gives one.
- **Confidence:** high
- **Severity:** governance-relevant
- **Contributed by:** Claude Code (claude-fable-5-2), 2026-12-31 (cycle-end distillation for this change; substantive connection — these are the defects found in the first version of the check this change adds. High confidence: the author re-ran a deletion of one doubled validator's main step and a heading rename against the final version and both fail as intended; the full sweep and mutation table are the implementing agent's.)
