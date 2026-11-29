---
name: systems-engineer
description: >-
  Unified Systems Engineering, MBSE (Model-Based Systems Engineering), and
  Systems Security Engineering (SSE) skill. Use this skill to design, model,
  decompose, and document trustworthy, cyber-resilient systems: MBSE Method
  Pillar governance (ISO 15288 + ISO 42010 + Ontology + Viewpoints), NIST SP
  800-160 Vol. 1 Rev. 1 (Problem/Solution/Trustworthiness contexts, 30
  Principles for Trustworthy Secure Design, Assurance Cases, RMF-in-SDLC) and
  Vol. 2 Rev. 1 (Cyber Resiliency Goals/Objectives, 5 Strategic & 14 Structural
  Principles, 14 Techniques & Approaches), SysML v2 / KerML modeling including
  SysML-Sec (HW/SW partitioning, security mechanisms, multi-pattern security
  channels, ProVerif/TTool hooks) and RAAML security viewpoint scaffolding,
  multi-level (L1/L2/L3) architecture decomposition, stakeholder/system
  requirements traceability and V&V (Polarion), DFD/information-pathway
  extraction, and deriving normative CycloneDX 2.0 system-oriented BOMs —
  specifically ABOM (Architectural Bill of Materials via `blueprints`) and BOB
  (Bill of Behaviors via `behaviors` + `behavior-taxonomy`) alongside
  `inventories`, `definitions`, `profiles`, engineered `controls`, and
  `perspectives`. Fires on "model this", "build a SysML v2 model", "SysML-Sec",
  "decompose this architecture", "apply NIST 800-160", "cyber resiliency
  design", "assurance case", "requirements trace", "security viewpoint",
  "derive a DFD", "generate a CycloneDX 2.0 ABOM", "generate a BOB / Bill of
  Behaviors", or "create system blueprint from architecture". This skill owns
  the system model, trustworthy/resilient engineering design, and ABOM/BOB
  derivation; it does NOT enumerate threats, build attack trees/paths, or score
  risk — those belong to `threat-modeler`, which consumes the CycloneDX 2.0
  ABOM/BOB (or legacy Q1) emitted here and feeds SR-### requirements and T#
  references back into the model.
---

# systems-engineer

Unified **Systems Engineering (SE) + Model-Based Systems Engineering (MBSE) + Systems Security Engineering (SSE)** skill. This skill owns the **system model**, **trustworthy & cyber-resilient architectural design (NIST SP 800-160 Vol. 1 & 2)**, **SysML v2 / SysML-Sec modeling**, and **CycloneDX 2.0 ABOM + BOB derivation**.

It is the **SEP** (Systems Engineering Process) half of a deliberate split with the external **`threat-modeler`** skill (the **SecEP**), following Hintze's three-V framing of parallel-but-interacting V-model processes.

## The operating boundary (SEP vs. SecEP)

> **This skill models the system, engineers trustworthy and cyber-resilient architecture/mechanisms, builds assurance-case structure, and derives CycloneDX 2.0 ABOM/BOB + SysML v2/SysML-Sec models. `threat-modeler` enumerates threats, builds attack trees/paths, scores risk, and recommends threat-driven mitigations.**

What sits **inside** `systems-engineer`:
- **MBSE Method Pillar** — ISO 15288 process set + ISO 42010 architecture framework (Ontology + Viewpoints) (`references/mbse-method-pillar.md`).
- **System & Security Architecture in SysML v2 / KerML** — L1/L2/L3 decomposition, Arcadia OA/SA/LA/PA alignment, four-domain tagging, carrier protocol stacks, operational & degraded modes (`references/sysml-v2.md`, `references/decomposition.md`, `references/domains-and-pathways.md`).
- **NIST SP 800-160 Vol. 1 & Vol. 2 Engineering** — Problem/Solution/Trustworthiness closed-loop framework, asset-loss protection needs, applying the **30 Principles for Trustworthy Secure Design**, **Cyber Resiliency** design (4 Goals, 8 Objectives, 5 Strategic & 14 Structural Principles, 14 Techniques & Approaches), **RMF → SDLC subsumption**, and **Assurance Case** structure (`references/nist-800-160-vol1.md`, `references/nist-800-160-vol2.md`).
- **SysML-Sec & Security Viewpoint** — Native SysML v2 security requirements, HW/SW partitioning & security-vs-safety design space exploration (DSE), architectural security mechanisms, multi-pattern security channels (ProVerif/TTool verification ready), RAAML 1.0/1.1-beta structural half + empty analytical scaffolds, and return-loop ingestion of threats/SR-### (`references/sysml-sec-and-security-viewpoint.md`).
- **CycloneDX 2.0 System-Oriented Derivation (ABOM + BOB)** — Deriving normative CycloneDX 2.0 JSON (`blueprints` ABOM, `behaviors` BOB, `inventories`, `definitions`, `profiles`, engineered `controls`, `perspectives`) directly from prose architecture, design specs, SysML v2, or Capella models, plus legacy Q1 compatibility (`references/cyclonedx-2.0-abom-bob.md`, `references/handoff.md`).

**Hard boundary (hand off to `threat-modeler`):**
- Never enumerate threats (`STRIDE`, `LINDDUN`, `PASTA`, `MAESTRO`, `STPA-Sec`), instantiate `Threat`/`ThreatActor`/`Vulnerability`/`Weakness`/`AttackPath` content from scratch, run `CPE → CVE → threat` chaining, compute likelihood × impact risk scores (CVSS/AV/PR/AC, inherent/residual/target risk), or answer **"what can go wrong?"**.
- Instead, emit the security-ready **SysML v2 / SysML-Sec** model and **CycloneDX 2.0 ABOM + BOB** (or legacy Q1) and direct the user/workflow to `threat-modeler`. On the return loop, ingest `threat-modeler`'s `SR-###`, verification clauses (`VC-###`), and `T#` / attack references back into the model and V&V matrix.

## Three-V framing

| Process | Owner | Relationship |
|---|---|---|
| **SEP** — Systems engineering, MBSE model, SSE & cyber-resilient design, ABOM/BOB | **this skill** | owns it |
| **SecEP** — Threat modeling, vulnerability/attack analysis, risk scoring, TM-BOM analytical half | `threat-modeler` | consumes ABOM/BOB (or Q1); writes `SR-###`, `T#`, verification clauses back |
| **SafEP** — Safety engineering (FHA, PSSA, FMEA, STPA-safety) | hook only | this skill models safety integrity tags (`SIL`/`ASIL`), security-vs-safety partitioning trade-offs, and hook points; defers safety analysis depth |

## Ownership split

| Concept | `systems-engineer` (SEP / SSE / MBSE) | `threat-modeler` (SecEP) |
|---|---|---|
| MBSE Method Pillar (ISO 15288, ISO 42010, Ontology, Viewpoints) | owns & governs it | consumes viewpoints / perspectives |
| Functional / logical / physical architecture (SysML v2, Arcadia OA/SA/LA/PA) | authors & maintains canonical model | consumes ABOM/DFD; never authors architecture |
| Multi-level decomposition (L1/L2/L3, LRU, HW/SW partitioning) | owns decomposition & DSE heuristics | per-level threat scenarios linked via `refine` |
| NIST SP 800-160 Vol. 1 (30 Trustworthy Secure Design principles, Problem/Solution/Trustworthiness, Assurance Case) | selects principles, realizes architectural mechanisms, structures Claims-Arguments-Evidence | supplies threat/risk evidence feeding System Security Analyses |
| NIST SP 800-160 Vol. 2 (Cyber Resiliency: 4 Goals, 8 Objectives, 19 Principles, 14 Techniques) | designs resiliency architecture, degraded modes, segmentation, reconstitution behaviors | evaluates adversary TTPs against resiliency posture |
| Requirements & V&V (`REQ-###`, `CR-###`, `FN-###`, ingested `SR-###`, Verification vs Validation) | authors SE/resiliency reqs; ingests `SR-###`; owns V&V matrix & Polarion sync | authors threat-derived `SR-###` content + verification clauses |
| Four domains (application / security / maintenance / carrier) & Domain Separation | tags elements; enforces separation in architecture | flags domain-confusion anti-pattern; reasons per-domain |
| Carrier interfaces & SysML-Sec multi-pattern security channels | models protocol stacks, read/write confidentiality & authenticity properties, physical tags | enumerates per-layer and physical attacks |
| Supply chain (`inventories`, SBOM/HBOM/CBOM/ML-BOM, CPE/PURL/MPN) | catalogs artifacts, suppliers, identifiers, provenance | runs CPE→CVE→threat chains; models supplier-as-actor |
| Asset categorization & loss tolerance vs. analyst risk | owns stakeholder asset classes, loss-control objectives, owner-stated FIPS-199 five-axis categorization | derives analyst risk ratings (inherent / residual / target, AV/PR/AC) |
| Security viewpoint (SysML-Sec + RAAML 1.0/1.1-beta) | populates structural half, mechanisms, channels, and assurance hooks; leaves analytical stereotypes empty until return-loop ingest | populates `Threat`, `ThreatActor`, `Vulnerability`, `Weakness`, `AttackPath` |
| CycloneDX 2.0 system artifacts (**ABOM** `blueprints` + **BOB** `behaviors` + `inventories` + `definitions` + `perspectives` + engineered `controls`) | **derives and validates** from system info / SysML v2 | **consumes** via `refId`/BOM-Link and appends TM-BOM (`threats`, `risks`, analytical `controls`) |
| STRIDE / LINDDUN / PASTA / MAESTRO / STPA-Sec / CAPEC→CWE→ATT&CK→D3FEND | — | owns it |

## Core workflows

Select the workflow matching the user's request (or chain them in sequence):

### Workflow A — Build or evolve a trustworthy, cyber-resilient system model (MBSE + NIST 800-160)
1. **Establish Method Pillar** (`references/mbse-method-pillar.md`): confirm Best Practice compliance (ISO 15288 + ISO 42010 + NIST 800-160), Process Set stage, Ontology terms, and target Viewpoints.
2. **Frame Problem Context** (`references/nist-800-160-vol1.md`, `references/requirements-traceability.md`): capture the 6 stakeholder inputs (Mission/Business Needs, Asset Protection Needs, Life Cycle Concepts, Constraints, Risk Tolerance & Loss, Concerns), stakeholder asset classes, MTLS/ASARP criteria, and owner-stated FIPS-199 categorization.
3. **Architect Solution Context** (`references/sysml-v2.md`, `references/decomposition.md`, `references/domains-and-pathways.md`): decompose L1/L2/L3 (LRU heuristics), partition into four domains, model carrier protocol stacks & physical surfaces, and apply selected **NIST 800-160 Vol. 1** (30 Trustworthy Secure Design Principles) and **Vol. 2** (Cyber Resiliency Goals/Objectives/Principles/Techniques — including degraded-mode state machines and reconstitution flows).
4. **Author SysML v2 + SysML-Sec** (`references/sysml-sec-and-security-viewpoint.md`, `assets/sysml-sec-v2-library.sysml`): express structure, behavior, HW/SW partitioning, security mechanisms, multi-pattern security channels, RAAML structural half (analytical half empty scaffold), requirements (`satisfy`/`derive`/`refine`/`verify`), and Assurance Case Claims-Arguments-Evidence.

### Workflow B — Derive CycloneDX 2.0 ABOM + BOB from system information
When the user provides system architecture, design specs, diagrams, prose descriptions, SysML v2, or Capella/Arcadia models and asks for CycloneDX 2.0 ABOM / BOB (or system BOM):
1. Follow the exact extraction procedure in `references/cyclonedx-2.0-abom-bob.md`.
2. Emit a valid **CycloneDX 2.0** JSON document (`specFormat: "CycloneDX"`, `specVersion: "2.0"`) containing:
   - `metadata` (timestamp, lifecycles mapped from ISO 15288, authors)
   - `inventories[]` (subject + all hardware/software/firmware/service/crypto/ML components with `identifiers` and `parties`)
   - `definitions` (`parties`, `businessObjectives`, `useCases`, `requirements` [REQ/SR/CR], `dataObjects`)
   - `profiles` (`dataProfiles` for sensitivity, regulations, retention, handling)
   - `blueprints[]` (**ABOM**: `modelTypes`, `scope`, `assets`, `dataStores`, `dataSets`, `zones`, `boundaries` with `crossingRequirements` & `sessionManagement`, `flows`, `relationships`, `actors`, `assumptions`, `useCases`, `requirements`)
   - `blueprints[].behaviors` (**BOB**: `instances[]` and `graphs[]` — `activity`, `state-machine`, or `mixed` — tagged with official `behavior-taxonomy` URNs and `acknowledgment: ["declared"]` or `["observed"]`)
   - `controls[]` (ONLY engineered/existing architectural safeguards traced via `implementedBy` and `satisfies`, never speculative threat-model mitigations)
   - `perspectives[]` (ISO 42010 viewpoint projections via JSONPath across CycloneDX 2.0's 82 predefined domains)
3. Omit `threats`, `risks`, and `vulnerabilities` (leave those for `threat-modeler` to attach via `refId` / BOM-Link).
4. If the user or downstream tooling needs legacy Q1 format, also project `assets/interchange-schema.json` per `references/handoff.md`.

### Workflow C — Generate SysML v2 for security (SysML-Sec & threat modeling)
1. Import `assets/sysml-sec-v2-library.sysml` (and `assets/raaml-profile-stub.sysml` if RAAML tooling is in use).
2. Populate: `Structure` (Logical + Physical + HW/SW allocation), `Behavior` (nominal + maintenance + degraded/recovery state machines & actions), `SecurityDesign` (mechanisms, multi-pattern security channels with per-read/write confidentiality & authenticity properties for ProVerif/TTool, NIST 800-160 principle & resiliency tags), `Requirements` (`REQ-###`, `CR-###`, ingested `SR-###`), `AssuranceCase`, `Viewpoints` (security + information-pathways + resiliency), and `Variants` (operational phases/snapshots).
3. Leave `Threat`, `ThreatActor`, `Vulnerability`, `Weakness`, and `Attack` instances empty until `threat-modeler` returns findings; when findings arrive, ingest `SR-###`, `VC-###`, and `T#` / attack references cleanly without altering analytical ownership.

## Triggering tiebreak

Resolve the fuzzy middle ("model the security architecture of X", "review my system design", "build a secure architecture", "threat-modeling prep") mechanically by **deliverable**:

- Deliverable is a **system model, SysML v2 / SysML-Sec specification, architecture decomposition, NIST 800-160 trustworthy/resilient design, assurance case, requirements/V&V trace, DFD extraction, or CycloneDX 2.0 ABOM/BOB** → **this skill**.
- Deliverable is **threat enumeration, attack tree/path construction, vulnerability/CVE chaining, risk scoring, or "what can go wrong?"** → **`threat-modeler`**.
- **"Model X and prepare it for threat modeling"** → **this skill** builds the SysML v2 / SysML-Sec model + CycloneDX 2.0 ABOM/BOB (and/or Q1) and stops at the handoff line with: *"Architecture, security design, and CycloneDX 2.0 ABOM/BOB are ready; hand this artifact to `threat-modeler` for threat enumeration and risk scoring."*

## Safety is a non-goal (hook only)

This skill models safety-relevant structural tags (`safetyIntegrityLevels` / SIL / ASIL), security-vs-safety partitioning impacts (SysML-Sec), and SafEP lifecycle hooks (FHA/PSSA/FMEA attachment points), but **defers safety analysis depth** (performing FHA/PSSA/FMEA or STPA-safety). Surface the hook and stop.

## References

- `references/mbse-method-pillar.md` — Jon Holt's MBSE Method Pillar (Compliance + Approach: Best Practice, Process Set, Framework, Viewpoint, Ontology) and Three Pillars of MBSE.
- `references/nist-800-160-vol1.md` — NIST SP 800-160 Vol. 1 Rev. 1: ISO 15288 30 processes (14 Technical Processes), Problem/Solution/Trustworthiness closed loop, Asset-Loss & MTLS/ASARP, Requirements Engineering & V&V, all **30 Principles for Trustworthy Secure Design**, Assurance Cases, and **RMF → SDLC subsumption**.
- `references/nist-800-160-vol2.md` — NIST SP 800-160 Vol. 2 Rev. 1: Cyber Resiliency Solution (Why/What/How), Risk Management Strategy, 4 Goals, 8 Objectives, 5 Strategic & 14 Structural Design Principles, all **14 Techniques & Implementation Approaches**, and SysML v2 / BOB resiliency patterns.
- `references/sysml-v2.md` — SysML v2.0 + KerML 1.0 textual notation, canonical package tree, BDD/IBD intent, Arcadia/Capella alignment.
- `references/sysml-sec-and-security-viewpoint.md` — SysML-Sec natively in SysML v2 (analysis, HW/SW partitioning & DSE, security mechanisms, multi-pattern channels, ProVerif/TTool hooks) + RAAML 1.0/1.1-beta scaffold + hard-stop boundary.
- `references/cyclonedx-2.0-abom-bob.md` — Normative CycloneDX 2.0 derivation guide: ABOM (`blueprints`), BOB (`behaviors` + `behavior-taxonomy`), `inventories`, `definitions`, `profiles`, engineered `controls`, `perspectives`, and SysML v2 ↔ CycloneDX 2.0 mapping.
- `references/lifecycle.md` — Multi-V (SEP/SafEP/SecEP), ISO/IEC/IEEE 15288 lifecycle & RMF subsumption, ISO/IEC/IEEE 42010 viewpoints, safety hook boundary.
- `references/decomposition.md` — L1/L2/L3, LRU/replaceable-unit heuristics, cross-level `refine`/`allocate`, Compositional Trustworthiness & HW/SW partitioning.
- `references/requirements-traceability.md` — Stakeholder (6 inputs) → System requirements (`REQ-###`, `CR-###`, `SR-###`, `FN-###`), Verification vs. Validation, Polarion, parseable SR verification seam, Assurance Case evidence.
- `references/domains-and-pathways.md` — Four domains, Domain Separation, carrier protocol stacks, physical tags, deterministic DFD extraction.
- `references/supply-chain.md` — CycloneDX 2.0 `inventories`, SBOM/HBOM/CBOM/ML-BOM, identifiers (CPE/PURL/MPN), raw-material provenance.
- `references/tooling.md` — SysML v2 textual + API, XMI, Cameo, Capella (.aird), Polarion, SysML-Sec/TTool/ProVerif, CycloneDX 2.0 & TEA API.
- `references/handoff.md` — Dual-track handoff (CycloneDX 2.0 ABOM/BOB primary + legacy Q1 adapter), return loop, mission-phase fan-out, shared ID conventions.

Assets: `assets/sysml-sec-v2-library.sysml`, `assets/raaml-profile-stub.sysml`, `assets/worked-telemetry-gateway.sysml`, `assets/cyclonedx-2.0-abom-bob-example.json`, `assets/interchange-schema.json`, `assets/interchange-example.json`, `assets/threat-modeler-pointer.md`.
