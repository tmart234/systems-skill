# The MBSE Method Pillar & Governance

Model-Based Systems Engineering (MBSE) only succeeds when models are governed by an explicit **method** rather than ad-hoc diagrams. Following Jon Holt (*Systems Engineering Demystified*, Fig. 2.9 — *"MBSE in a slide and a bit"*), MBSE stands on **Three Pillars** — **Method**, **Language**, and **Tool** — and the **Method Pillar** hands you five non-negotiable building blocks so you do not invent them yourself.

```text
                       THREE PILLARS OF MBSE
     +--------------------+--------------------+--------------------+
     |       METHOD       |      LANGUAGE      |        TOOL        |
     | Process Set +      | SysML v2.0 /       | SysML v2 API,      |
     | Framework          | KerML 1.0 (+RAAML, | Cameo, Capella,    |
     | (this file)        | SysML-Sec)         | Polarion, CDX 2.0  |
     +--------------------+--------------------+--------------------+
```

## The Method Pillar (Compliance + Approach)

> **Formula:** `METHOD = PROCESS SET + FRAMEWORK`
> where `FRAMEWORK = ONTOLOGY + VIEWPOINTS`, and both `Process Set` and `Framework` are **compliant with** `Best Practice`.

```text
+-----------------------------------------------------------------------+
| Compliance                                                            |
|   [1] Best Practice  (ISO/IEC/IEEE 15288, ISO/IEC/IEEE 42010,         |
|                       NIST SP 800-160 Vol. 1 & Vol. 2)                |
+-----------------------------------------------------------------------+
                  ▲                                  ▲
                  | is compliant with                | is compliant with
+-----------------|----------------------------------|------------------+
| Approach        |                                  |                  |
|                 +--- [2] Process Set --------------+                  |
|                 |       (The HOW)                                     |
|                 |           | describes how to use                    |
|                 |           ▼                                         |
|                 +--- [3] Framework                                    |
|                          (The WHAT)                                   |
|                          /        \                                   |
|             is made up of          is made up of                      |
|                        ▼            ▼                                 |
|             [5] Ontology ◄───── [4] Viewpoint                         |
|                 (DSL)    is based on (View template)                  |
|                                                                       |
|              METHOD = PROCESS SET + FRAMEWORK                         |
+-----------------------------------------------------------------------+
```

### The five elements of a finished method

| # | Element | Layer | What it defines | Concrete realization in `systems-engineer` |
|---|---|---|---|---|
| **1** | **Best Practice** | Compliance | The external standards the approach must comply with — **ISO/IEC/IEEE 15288** for life cycle processes and **ISO/IEC/IEEE 42010** for architecture frameworks (extended for security and resilience by **NIST SP 800-160 Vol. 1 & 2**). | `lifecycle.md`, `nist-800-160-vol1.md`, `nist-800-160-vol2.md` |
| **2** | **Process Set** | Approach (*The HOW*) | The repeatable steps to build the framework, execute engineering activities across life cycle stages, and produce views from the model. Describes how to use the Framework. | ISO 15288 14 Technical Processes (`lifecycle.md`), Problem/Solution/Trustworthiness closed loop (`nist-800-160-vol1.md`), DFD & CycloneDX 2.0 ABOM/BOB derivation procedures |
| **3** | **Framework** | Approach (*The WHAT*) | The blueprint of the whole model: **Ontology + Viewpoints** together. Defines every allowed concept, relationship, and stakeholder view. | Canonical SysML v2 package architecture (`sysml-v2.md`) + `assets/sysml-sec-v2-library.sysml` + Arcadia OA/SA/LA/PA alignment |
| **4** | **Viewpoint** | Approach | The template for a **view**: **who** looks at it (stakeholder), **why** (concerns), and **what information** it must hold (model kinds & projection rules). Always *based on* the Ontology. | ISO 42010 viewpoints in `Viewpoints` package (Structure, Behavior, Information-Pathways/DFD, Security/SysML-Sec, Cyber-Resiliency, Assurance Case) and **CycloneDX 2.0 `perspectives[]`** |
| **5** | **Ontology** | Approach | The authoritative concepts, types, relationships, and shared IDs everything traces back to — the **domain-specific language (DSL)** of the engineering effort. | SysML v2 / KerML defs + `sysml-sec-v2-library.sysml` metadata + shared IDs (`REQ-###`, `SR-###`, `CR-###`, `FN-###`, `AS#`, `ASM#`, `VC-###`) + CycloneDX 2.0 schema & behavior taxonomy |

## Practical rules for applying the Method Pillar

1. **Never draw before defining the Ontology.** Every element in a SysML v2 model or CycloneDX 2.0 blueprint must instantiate a known ontological concept (`part def`, `action def`, `requirement def`, `Asset`, `Zone`, `Boundary`, `Flow`, `Behavior`, `SecurityMechanism`, `Claim/Evidence`). Inventing ad-hoc labels breaks traceability and deterministic ABOM/BOB generation.
2. **Separate Viewpoint from View.** A *viewpoint* is the reusable template (stakeholder + concern + query/filter); a *view* is a specific projection of the underlying model (e.g., an L2 Information-Pathways DFD for the `PH-operational` phase, or a CycloneDX 2.0 `perspective` filtering JSONPath queries for `cyber-security` or `functional-safety`). Never hand-edit a projected view — edit the canonical model and regenerate the view.
3. **Bind Process Set to Framework.** Every ISO 15288 technical process consumes and produces specific Framework views:
   - *Business/Mission Analysis & Stakeholder Needs* → Operational View (Arcadia OA), Stakeholder Needs/Loss Register, `businessObjectives`, `useCases`.
   - *System Requirements Definition* → Requirements View (`REQ-###`, `SR-###`, `CR-###`), Verification/Validation criteria.
   - *System Architecture & Design Definition* → Logical & Physical Views (LA/PA), HW/SW Partitioning, Security Mechanisms & Channels, CycloneDX 2.0 **ABOM (`blueprints`)** + **BOB (`behaviors`)**.
   - *System Analysis, Verification & Validation* → Assurance Case View, V&V Matrix, SysML-Sec formal verification exports, System Security Analyses (fed by `threat-modeler`).
4. **Keep Tool subordinate to Method and Language.** Whether the source arrives as prose, Cameo XMI, Capella `.aird`, Polarion work items, or SysML v2 text, normalize it into the canonical **Ontology + Framework** first (`tooling.md`), then generate views and CycloneDX 2.0 artifacts.

## Epistemic Discipline (Four Distinct Claims & Open-World Honesty)

A rigorous MBSE model keeps four claims strictly separate and never conflates them:

1. **Prescribed Design Specification** — what the architecture specifies or permits (`part def`, `interface def`, `requirement`, CycloneDX 2.0 `blueprints[]` and `declared` behaviors). A design specification does **not** assert physical installation, runtime feasibility, or operational occurrence.
2. **Predicted / Simulated Behavior** — what an analytical or formal model predicts under stated assumptions (ProVerif/UPPAAL proofs, timing `calc def`, simulation traces). A simulated trace is **not** evidence that a physical process occurred.
3. **Realized Physical System** — the actually built, deployed, and executing configuration (hardware, firmware, people, environment).
4. **Observed Trace & Empirical Evidence** — a descriptive record of what a realized system actually did (`observed` behaviors in BOB, test logs, field telemetry). A trace is a *record of* a process, not the process itself — and observing a predicted trace still fails if it violates an acceptance criterion.

Three corollary rules govern every model authored by this skill:
- **Absent statements ≠ negative evidence (open-world honesty):** An omitted flow, omitted feedback path, unstated firmware version, or unmodeled constraint means *unknown or out of current scope*, never proof of absence. Record deliberate exclusions or gaps explicitly (e.g., `scope.excludedComponents`, `feedbackGap`, `assumptions[]`).
- **Simulated/formal evidence ≠ empirical observation:** Tag evidence provenance explicitly (`analytical` / `simulated` / `formalProof` vs. `observedTest` / `fieldObserved`) in Assurance Cases and V&V records (`nist-800-160-vol1.md`, `requirements-traceability.md`).
- **Trace-level verdict ≠ system-wide acceptance:** A single passing (or failing) trace/test record evaluates that trace against a criterion; it does not establish model-wide or system-wide acceptance without coverage argument and substantiated evidence.

## Three-Tier Verification Stack (Never Conflate Checks)

Use different checks for different claims (`tooling.md`):

| Tier | What it checks | Typical mechanisms | What passing proves — and does NOT prove |
|---|---|---|---|
| **Tier 1 — Syntax, Typing & Schema** | Well-formed grammar, valid type references, schema conformance | SysML v2 parser, CycloneDX 2.0 JSON Schema (`cyclonedx-2.0.schema.json`) | Proves the artifact parses cleanly. **Does not** prove architectural integrity or requirement satisfaction. |
| **Tier 2 — Closed-World Structural Integrity** | Authored-model invariants (boundary-port compliance, control-loop feedback-or-gap completeness, `satisfy`/`verify` closure, no undocumented domain mixing, refId resolution) | SysML v2 Tier 2 checklist (`sysml-v2.md`), CycloneDX 2.0 Step 9 checks (`cyclonedx-2.0-abom-bob.md`), model-API queries, or SHACL-style graph rules | Proves the authored model is structurally complete and internally consistent. **Does not** prove timing, behavioral correctness, or safety/security satisfaction. |
| **Tier 3 — Behavioral, Formal & Empirical Evaluation** | Protocol secrecy/authenticity, timing/schedulability, transfer compatibility, degraded-mode execution, physical testing | ProVerif, Tamarin, UPPAAL/TTool, simulation, hardware-in-the-loop & field V&V (`VC-###`) | Produces scoped evidence (`pass` / `fail` / `insufficientEvidence` / `notApplicable`) feeding the Assurance Case. |

> **Invariant:** A successful model export, SysML parse, or CycloneDX schema/structural check (Tiers 1–2) **never** establishes that a requirement is satisfied or that a system is trustworthy.

## Mapping the Method Pillar to CycloneDX 2.0 & Security Engineering

| Method Pillar element | SysML v2 / MBSE manifestation | CycloneDX 2.0 manifestation |
|---|---|---|
| **Best Practice** | ISO 15288 + ISO 42010 + NIST SP 800-160 Vol. 1/2 | `metadata.lifecycles` + `definitions.standards` + ECMA-424 conformance |
| **Process Set** | Life cycle hooks, Three-Tier Verification Stack & derivation workflows | Deterministic extraction from model → ABOM/BOB → TM-BOM → return loop |
| **Ontology** | KerML/SysML v2 defs + `sysml-sec-v2-library.sysml` | CycloneDX 2.0 modular schemas + `behavior-taxonomy.schema.json` + shared IDs |
| **Viewpoint** | SysML v2 `viewpoint` / `view` declarations (incl. Control-Structure Viewpoint) | `perspectives[]` (domain + JSONPath `mappings[]` + `nativeName`/`relevance`) |
| **Framework** | Integrated model tree (`Structure`, `Behavior`, `SecurityDesign`, `Requirements`, `AssuranceCase`, `Viewpoints`, `Variants`) | Unified CycloneDX 2.0 document (`inventories` + `definitions` + `profiles` + `blueprints` + `behaviors` + `controls` + `perspectives`) |
