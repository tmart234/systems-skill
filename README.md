# systems-skill

Unified **Systems Engineering, MBSE, and Systems Security Engineering (SSE)** skill.

This repository holds the **`systems-engineer`** skill — consolidating **Model-Based Systems Engineering (MBSE)** (formerly split between `MBSE-skill` and `sysml-modeler`), **NIST SP 800-160 Volumes 1 & 2** trustworthy secure & cyber-resilient engineering, **SysML v2 / SysML-Sec / RAAML** security-ready modeling, and **CycloneDX 2.0** system-oriented BOM derivation (**ABOM** `blueprints` + **BOB** `behaviors` + `inventories` + `definitions` + `perspectives`).

It remains the **SEP** (Systems Engineering Process) half of a deliberate split with the external **`threat-modeler`** skill (the **SecEP**), following Hintze's three-V framing:

> **`systems-engineer` models, engineers trustworthy/resilient design, and derives system BOMs (ABOM/BOB). `threat-modeler` enumerates threats, builds attack paths, and scores risk.**

## What `systems-engineer` does

1. **MBSE Method Pillar, Epistemic Discipline & Three-Tier Verification** — Grounded in Jon Holt's Method Pillar (`METHOD = PROCESS SET + FRAMEWORK`, where `Framework = Ontology + Viewpoints`, compliant with ISO/IEC/IEEE 15288 & ISO/IEC/IEEE 42010), strict separation of prescribed design vs. predicted/simulated behavior vs. realized system vs. observed evidence (absent ≠ negative evidence), and a Three-Tier Verification Stack (syntax/schema → closed-world structural integrity → behavioral/formal/empirical evaluation).
2. **NIST SP 800-160 Vol. 1 Rev. 1 & Vol. 2 Rev. 1** — Embeds Secure-by-Design across ISO/IEC/IEEE 15288's 30 life cycle processes (highlighting the 14 Technical Processes), Problem/Solution/Trustworthiness closed-loop contexts, asset-loss protection needs, all **30 Principles for Trustworthy Secure Design**, `(G, T, R)` context-dependent acceptance criteria, provenance/outcome/scope-qualified **Assurance Cases**, **RMF → SDLC subsumption**, and **Cyber Resiliency Engineering** (4 Goals, 8 Objectives, 5 Strategic & 14 Structural Design Principles, 14 Techniques & Implementation Approaches).
3. **SysML v2, SysML-Sec & STPA Step 2 Control-Structure Viewpoint** — Authors canonical **SysML v2.0 / KerML 1.0** models with boundary-port delegation (pure delegation vs. mediated transformation), shared-medium vs. intended exchange separation, explicit transfer semantics, native **SysML-Sec** constructs (security requirements, HW/SW partitioning & design space exploration, security mechanisms, multi-pattern security channels, ProVerif/TTool verification hooks), **RAAML 1.0 / 1.1-beta** security viewpoint scaffolding, **STPA Step 2 structural control structures** (roles, control/feedback paths, explicit feedback gaps, controller process-model vs. distinct process-state separation), and **GSN-style Assurance Case** traceability.
4. **CycloneDX 2.0 ABOM & BOB Derivation** — Takes system architecture, design documents, SysML v2, or Capella/Arcadia models and derives normative **CycloneDX 2.0 (ECMA-424)** JSON artifacts: **ABOM** (`blueprints`: zones, boundaries, crossing requirements, assets, dataStores, dataSets, flows, relationships, actors, assumptions), **BOB** (`behaviors`: declared/observed instances + activity/state-machine graphs using the official behavior taxonomy), `inventories`, `definitions` (`businessObjectives`, `useCases`, `requirements`, `dataObjects`, `parties`), `profiles` (`dataProfiles`), engineered `controls`, and ISO 42010–aligned `perspectives` (including Control-Structure).
5. **Closed-Loop Handoff to `threat-modeler`** — Emits CycloneDX 2.0 ABOM/BOB (primary) or legacy Q1 `interchange-schema.json` (compatibility adapter) to `threat-modeler`, and ingests returned `SR-###` requirements, verification clauses (`VC-###`), and `T#` threat references back into SysML v2 / SysML-Sec, Polarion, and the V&V matrix.

## Layout

```text
systems-engineer/
  SKILL.md                                 Unified entry point, scope, SEP/SecEP split, workflows, triggering tiebreak
  references/
    mbse-method-pillar.md                  Jon Holt Method Pillar, Epistemic Discipline (4 claims), Three-Tier Verification Stack
    nist-800-160-vol1.md                   Vol. 1 Rev. 1: ISO 15288, Problem/Solution/Trustworthiness, 30 Principles, scoped Assurance Case, RMF→SDLC
    nist-800-160-vol2.md                   Vol. 2 Rev. 1: CREF (Why/What/How), 4 Goals, 8 Objectives, 5 Strategic & 14 Structural Principles, 14 Techniques
    sysml-v2.md                            SysML v2.0 + KerML 1.0 textual notation, boundary delegation, Arcadia alignment, Tier 2 structural checklist
    sysml-sec-and-security-viewpoint.md    SysML-Sec in SysML v2, RAAML 1.0/1.1-beta scaffold, STPA Step 2 Control-Structure Viewpoint
    lifecycle.md                           Multi-V (SEP/SafEP/SecEP), ISO 15288 14 Technical + 30 processes, RMF subsumption, ISO 42010 viewpoints
    decomposition.md                       L1/L2/L3, LRU heuristics, boundary delegation vs. transformation, explicit transfer semantics, HW/SW partitioning
    requirements-traceability.md           Stakeholder (6 inputs) → System requirements, (G, T, R) criteria, Verification vs Validation, Polarion, V&V seam
    domains-and-pathways.md                Four domains, shared media vs. intended exchanges, transfer mode/semantics, carrier stacks, DFD extraction
    cyclonedx-2.0-abom-bob.md              Normative CycloneDX 2.0 derivation guide: ABOM, BOB, inventories, definitions, perspectives (incl. Control-Structure)
    supply-chain.md                        BOM/SBOM/HBOM/CBOM/ML-BOM cataloging in CycloneDX 2.0 inventories, identifiers (CPE/PURL/MPN), provenance
    tooling.md                             SysML v2 API, XMI, Cameo, Capella (.aird), Polarion, SysML-Sec/ProVerif, CycloneDX 2.0, Three-Tier Verification
    handoff.md                             Dual-track contract: CycloneDX 2.0 ABOM/BOB (primary) + legacy Q1 adapter, return loop, shared IDs
  assets/
    sysml-sec-v2-library.sysml             Reusable SysML v2 library (SysML-Sec + RAAML + NIST 800-160 Vol 1/2 + STPA Step 2 + scoped Assurance Case)
    raaml-profile-stub.sysml               Isolated RAAML 1.0 / 1.1-beta security viewpoint scaffold
    worked-telemetry-gateway.sysml         Worked SysML v2 + SysML-Sec model (Telemetry Gateway with boundary delegation & control structure)
    cyclonedx-2.0-abom-bob-example.json    Schema-validated CycloneDX 2.0 ABOM + BOB derived from the Telemetry Gateway model
    interchange-schema.json                Legacy Q1 JSON Schema (compatibility adapter for threat-modeler)
    interchange-example.json               Legacy Q1 worked example (Telemetry Gateway)
    threat-modeler-pointer.md              Drop-in snippet for the threat-modeler side of the contract
```

## Migration note

`systems-engineer` supersedes and consolidates the former `sysml-modeler` skill folder and the `tmart234/MBSE-skill` repository. Existing `threat-modeler` integrations using `assets/interchange-schema.json` remain supported via the compatibility mapping in `references/handoff.md` and `assets/threat-modeler-pointer.md`.
