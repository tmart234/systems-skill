# Tooling: Ingest, Verification Hooks, and Export

Per the **Three Pillars of MBSE** (`mbse-method-pillar.md`), **Tool** is always subordinate to **Method** and **Language**. Treat every foreign format as an ingest/export adapter around the canonical **SysML v2.0** model and **CycloneDX 2.0** interchange format — never work directly in a proprietary tool dialect.

## 1. SysML v2 Textual + Systems-Modeling API & Services

- **Textual notation** (`sysml-v2.md`) is the canonical source of truth: diff-able, version-controlled in Git, and reviewable alongside code and CycloneDX 2.0 JSON.
- **OMG SysML v2 API & Services (v1.0)** — REST/OSLC programmatic interface for querying, committing, and branching v2 models in a repository. Element URIs from the API (`urn:model:...` or repository UUID URIs) serve as stable cross-references across Polarion, CycloneDX 2.0 (`se:elementUri`), and legacy Q1 (`element_uri`).
- Pin syntax to the OMG SysML v2.0 final release / `Systems-Modeling/SysML-v2-Release` reference implementation when automating parsers or generators.

## 2. SysML-Sec / Formal Verification Tool Hooks (TTool, ProVerif, UPPAAL)

SysML v2 models tagged with `@SecurityChannel`, `@ExecutionNode`, and `@FormalVerificationTarget` (`sysml-sec-and-security-viewpoint.md`) are structured for mechanical export to formal verifiers:
- **ProVerif / Tamarin** — protocol `action def` flows + `@SecurityChannel` confidentiality/authenticity/freshness parameters + attacker channel model (`publicDolevYao` vs. `private`) → formal secrecy and authentication queries.
- **TTool / DIPLODOCUS / UPPAAL** — HW/SW `allocate` mappings + timing/compute `calc def` constraints + state machines → schedulability, latency, and security-vs-safety interference verification.
- Record resulting proofs, models, and counterexamples as `VC-###` verification artifacts linked into `AssuranceCase`.

## 3. CycloneDX 2.0 (JSON Schema & TEA API)

- **Normative JSON Schema (Draft 2020-12):** Validate every derived ABOM + BOB document against `cyclonedx-2.0.schema.json` (or `cyclonedx-2.0-bundled.schema.json` + `behavior-taxonomy.schema.json`) from `CycloneDX/specification` (ECMA-424).
- **CycloneDX 2.0 API & Transparency Exchange API (TEA):** The same modular 2.0 data model supports both file artifacts (pipelines, procurement, regulatory packages, `threat-modeler` handoff) and API queries (`cyclonedx-api-2.0.schema.json`) for live insights across supply-chain stakeholders.
- **Threat-modeling tool portability:** Because CycloneDX 2.0 ABOM (`blueprints`) + BOB (`behaviors`) is tool-neutral, threat-modeling tools (and `threat-modeler`) can ingest the architecture once and preserve links across tool migrations, audits, and M&A.

## 4. Legacy & Enterprise MBSE / ALM Ingest & Export

### XMI (SysML v1.x / UML)
- Ingest v1.x XMI by mapping UML `Class`/`Property`/`Port`/`Connector`/`Activity`/`StateMachine` to SysML v2 `part def`/`part`/`port`/`connection`/`action`/`state`.
- Treat v1.x XMI as **legacy input only** — normalize into SysML v2, preserve original XMI IDs as trace attributes, and never author back to v1.

### Cameo Systems Modeler / MagicDraw
- Export via XMI (v1.x) or SysML v2 API (v2). Map Cameo/RAAML stereotypes to `assets/sysml-sec-v2-library.sysml` and `assets/raaml-profile-stub.sysml`.

### Capella (`.aird` / Arcadia)
- Capella stores models as `.aird` (+ `.capella`/`.melodymodeller`) over EMF.
- Normalize Arcadia perspectives cleanly into SysML v2 packages per `sysml-v2.md` (OA → operational behavior/actors, SA → black-box L1, LA → `Structure.Logical`, PA → `Structure.Physical` + deployment zones).
- Day-to-day pipeline: **Capella LA/PA → normalized SysML v2 → CycloneDX 2.0 ABOM + BOB (and DFD)**.

### Polarion ALM
- Requirements and verification work items sync bidirectionally (`requirements-traceability.md`):
  - `REQ-###`, `CR-###`, and ingested `SR-###` ↔ Polarion requirement work items.
  - `satisfy`/`derive`/`refine`/`verify` ↔ Polarion trace links keyed by element URI.
  - `VC-###` verification clauses ↔ Polarion test/verification work items.

## 5. Three-Tier Verification & Validation Tooling

Match the tool to the exact claim being checked (`mbse-method-pillar.md`):
- **Tier 1 (Syntax / Schema):** SysML v2 parser / KerML type checker and CycloneDX 2.0 JSON Schema (`Draft 2020-12`) validators. Confirms format compliance only.
- **Tier 2 (Closed-World Structural Integrity):** Automated authored-model checkers — SysML v2 API queries, Python/CI checks enforcing the `sysml-v2.md` Tier 2 checklist and `cyclonedx-2.0-abom-bob.md` Step 9 checks, or (when organizations project models into W3C RDF/OWL graphs) **W3C SHACL** shapes with SPARQL constraints over the authored graph. Confirms structural completeness (boundary-port exposure, control-loop feedback-or-gap, refId/traceability closure) without proving runtime behavior.
- **Tier 3 (Behavioral, Formal & Empirical Evaluation):** ProVerif, Tamarin, UPPAAL/TTool, simulation harnesses, and physical hardware-in-the-loop / operational tests (`VC-###`). Only Tier 3 produces scoped verification evidence (`pass` | `fail` | `insufficientEvidence` | `notApplicable`) for the Assurance Case.

## Practical Rule

When system input arrives in **any** format — prose specs, whiteboard architecture, Capella `.aird`, Cameo XMI, or Polarion exports — **first** normalize into the canonical Ontology + SysML v2 structure, **then** run Tier 1–2 structural validation before deriving CycloneDX 2.0 ABOM/BOB, DFDs, formal verification exports, and V&V matrices from that single source of truth. Never treat Tier 1–2 validation success as proof of requirement satisfaction.
