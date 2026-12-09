# The Handoff Contract (`systems-engineer` ↔ `threat-modeler`)

This file defines the **only coupling** between `systems-engineer` (SEP / MBSE / SSE) and the external `threat-modeler` skill (SecEP). Because the two skills live in independent folders and cannot import each other, they interoperate strictly through **serialized artifacts, not shared prose**.

## Dual-Track Handoff Architecture

1. **Primary format (CycloneDX 2.0 ABOM + BOB):** `systems-engineer` emits a normative **CycloneDX 2.0 (ECMA-424)** document containing `metadata`, `inventories`, `definitions`, `profiles`, `blueprints` (**ABOM**), `blueprints[].behaviors` (**BOB**), engineered `controls`, and `perspectives` (`cyclonedx-2.0-abom-bob.md`, `assets/cyclonedx-2.0-abom-bob-example.json`). `threat-modeler` consumes it and appends the **TM-BOM analytical modules** (`threats`, `risks`, `vulnerabilities`, and threat-recommended `controls`) referencing our `refId`s / BOM-Links — without redrawing the architecture.
2. **Legacy compatibility adapter (Q1 / SPECTRA system block):** For `threat-modeler` workflows that still expect the lightweight custom Q1 JSON (`assets/interchange-schema.json`, `assets/interchange-example.json`), `systems-engineer` projects the exact same canonical model onto Q1 losslessly using the mapping below.

The matching drop-in snippet for `threat-modeler` lives in `assets/threat-modeler-pointer.md`.

---

## Direction 1 — `systems-engineer` → `threat-modeler`

SPECTRA standardizes the **inputs** to cyber analysis (architecture, assets, flows, trust boundaries, owner-stated categorizations, engineered safeguards) and separates them from analytical **outputs** (threats, attack paths, risk ratings). CycloneDX 2.0 codifies that exact seam across modules:

| SPECTRA Core Assertion | Legacy Q1 Field (`interchange-schema.json`) | CycloneDX 2.0 Primary Target (`cyclonedx-2.0`) |
|---|---|---|
| **system & scope** | `system`, `scope` (`level`, `phase`, `configuration`) | `inventories[0].subject` + `blueprints[0].scope` + `metadata.lifecycles` |
| **node (process)** | `assets[]` (`kind: "process"`) | `blueprints[].assets[]` (`componentRef` or `type: "process"|"service"|"subsystem"|"device"`) |
| **datastore** | `assets[]` (`kind: "datastore"`) | `blueprints[].dataStores[]` + `assets[]` (`type: "data-store"`) + `dataSets[]` |
| **external entity** | `assets[]` (`kind: "external_entity"`) | `definitions.parties[]` + `blueprints[].actors[]` (and/or `assets[]` with `partyRef`) |
| **channel & shared medium** | `flows[].channel` (`carrier`, `layers[]`) | `blueprints[].flows[]` (`protocols[]`, `encrypted`, `authentication`, `authorization`, `properties["se:carrierStack" | "se:sharedMedium" | "se:transferMode" | "se:transferSemantics"]`) + `assumptions[]` |
| **exchange / flow** | `flows[]` (`source`, `target`, `item`, `direction`) | `blueprints[].flows[]` (`type`, `source`, `destination`, `bidirectional`, `dataObjects`, `dataProfiles`) |
| **zone / trust boundary** | `trust_boundaries[]` + `flows[].crosses_boundary` | `blueprints[].zones[]` + `blueprints[].boundaries[]` (`zones[]`, `crossingRequirements`, `sessionManagement`) |
| **owner-stated impact** | `assets[].categorization` (FIPS-199 five-axis) | `assets[].classification` (`criticality`, `riskAttributes`, `safetyIntegrityLevels`) + `properties["se:fips199:*"]` |
| **domain & physical tags** | `assets[].domain`, `assets[].physical[]` | `assets[].properties` (`se:domain`, `se:physical`) + `zones[]` domain separation |
| **supply chain** | `assets[].supply_chain` (`artifact`, `supplier`, `cpe`, `version`, `provenance`) | `inventories[].components[]` (`identifiers[]`, `parties[]`, `version`, `origins[]`, `pedigree`) |
| **behaviors & modes** *(2.0 gain)* | `phases[]` (flat phase IDs only) | `blueprints[].behaviors` (**BOB**: `instances[]` + `graphs[]` [`activity` & `state-machine` for nominal/degraded/recovery]) |
| **control structure (STPA Step 2)** *(2.0 gain)* | *(not in Q1)* | `assets[].properties["se:controlRole" | "se:processModelEstimate"]`, `flows[].properties["se:controlPathRole" | "se:controlLoopId"]`, `assumptions[]` (`feedbackGap`), Control-Structure `perspectives[]` |
| **mission & requirements** *(2.0 gain)* | *(not in Q1)* | `definitions.businessObjectives[]`, `definitions.useCases[]`, `definitions.requirements[]` (`REQ`/`CR`/`SR` with `(G, T, R)` `fitCriterion`) |
| **engineered safeguards** *(2.0 gain)* | *(not in Q1)* | `controls[]` (`status: "planned"|"implemented"|"verified"`, `implementedBy`, `appliesTo`, `satisfies`) |
| **viewpoints** *(2.0 gain)* | *(not in Q1)* | `perspectives[]` (ISO 42010 curated JSONPath views, incl. Control-Structure) |

**Rule for `threat-modeler`:** Consume `inventories`, `blueprints` (ABOM), and `behaviors` (BOB) (or Q1 `assets`/`flows`/`trust_boundaries`) as authoritative architecture input — do **not** re-derive or redraw the system architecture on the analysis side.

---

## Direction 2 — `threat-modeler` → `systems-engineer` (The Return Loop)

The integration is a **closed loop, not a one-way pipe** (mirroring NIST SP 800-160 Vol. 1's closed-loop SSE framework):

`threat-modeler` returns **threat-derived security requirements (`SR-###`)** with parseable verification clauses (`VC-###`), **threat/vulnerability/attack references (`T#`, `V#`)**, and optionally a CycloneDX 2.0 document enriched with `threats` / `risks` / recommended `controls`. `systems-engineer` ingests them:

1. **Requirements ingestion:** Each `SR-###` becomes a SysML v2 `requirement` usage in `Requirements` (`requirements-traceability.md`) and a `definitions.requirements[]` entry in CycloneDX 2.0, preserving the `SR-###` ID verbatim.
2. **Architectural realization:** Engineer design updates, NIST 800-160 Vol. 1/2 mechanisms (`@SecurityMechanism`), or channel updates (`@SecurityChannel`) to satisfy each `SR-###`; wire **`satisfy`** and **`derive`** (to any spawned `REQ-###` or `CR-###`). Update CycloneDX 2.0 `controls[]` once accepted into the engineering baseline.
3. **Verification & Assurance Case closure:** Lift each parseable `verification` clause (`method`, `activity_id`, `activity`, `evidence`, `level`) into a SysML v2 `verification def` (`VC-###`), a **V&V matrix row**, and an **Assurance Case** `AssuranceEvidence` slot initialized to `insufficientEvidence` with declared `evidenceSource` and `scope` (`requirements-traceability.md`).
4. **Traceability back-references (without duplicating analysis):** Record `T#` / `V#` IDs as trace attributes (`threatRefs` on SysML v2 `@SecurityAsset` / `requirements`, `threat_refs` on Q1, or BOM-Links in CycloneDX 2.0) so the system model records *why* each requirement and mechanism exists while leaving full threat analysis in `threat-modeler`.

This closes the multi-V (`lifecycle.md`): **Canonical Model → CycloneDX 2.0 ABOM/BOB (or Q1) → Threat Model (`threats`/`risks`) → `SR-###` + `VC-###` → Realized Design + V&V + Assurance Case**.

---

## Mission-Phase Fan-Out Convention

Real systems operate across **N operational modes/phases** (e.g., `PH-boot`, `PH-operational`, `PH-degraded`, `PH-maintenance`, `PH-recovery`). Never fork the architecture into N separate models:

> **One model, one ABOM/BOB (or Q1), one threat model — phase-specific sub-DFDs and state-machine modes cross-referenced by phase ID.**

- In **CycloneDX 2.0:** Model operational/degraded/maintenance/recovery modes as a `behaviorGraph` (`kind: "state-machine"`) inside `blueprints[].behaviors.graphs[]`, and tag phase-scoped flows/assets via `properties` (`se:phase`).
- In **Legacy Q1:** Populate `phases[]` referencing `asset_ids[]` and `flow_ids[]`, with `flows[].phase`.

---

## Shared ID Conventions — Canonical Ownership

Lock ID ownership from day one so both skills stay synchronized across independent folders:

> **`threat-modeler`'s ID scheme is canonical for everything it owns (`AS#`, `ASM#`, `T#`, `V#`, `PR#`, `SR-###`). `systems-engineer` adopts those verbatim and originates only SE-native IDs (`REQ-###`, `CR-###`, `FN-###`, `CL-###`, `PMC-###`, `VC-###`, `AC-###`, element URIs, and CycloneDX `refId`s).**

| ID Pattern | Canonical Owner | Meaning | Used by `systems-engineer` |
|---|---|---|---|
| **AS#** | `threat-modeler` | Protected asset | Adopt verbatim on `@SecurityAsset`, Q1 `assets[].id`, and CycloneDX `assets[].refId` |
| **ASM#** | `threat-modeler` | Asset measure | Adopt verbatim |
| **T#** | `threat-modeler` | Threat / attack scenario | Reference only (back-ref on assets / requirements / SysML-Sec return loop) |
| **V#** | `threat-modeler` | Vulnerability | Reference only |
| **PR#** | `threat-modeler` | Threat-modeler-owned item | Reference only |
| **SR-###** | `threat-modeler` | Threat-derived security requirement | Ingest verbatim into `Requirements` & CycloneDX `definitions.requirements` |
| **REQ-###** | **`systems-engineer`** | SE-native requirement (stakeholder/system) | Author |
| **CR-###** | **`systems-engineer`** | Cyber resiliency requirement (NIST 800-160 Vol. 2) | Author |
| **FN-###** | **`systems-engineer`** | System function (`action def`) | Author |
| **CL-###** | **`systems-engineer`** | Control loop structure (STPA Step 2 structural hook) | Author |
| **PMC-###** | **`systems-engineer`** | Process-model correspondence (estimate vs. modeled process state) | Author |
| **VC-###** | **`systems-engineer`** | Verification case / V&V matrix activity | Author (or lift from `SR-###` verification clause) |
| **AC-###** | **`systems-engineer`** | Assurance Case claim / argument / evidence node | Author |
| **element URI** | **`systems-engineer`** | Stable model-element URI (SysML v2 API / Polarion) | Author (`urn:model:...`) |

If this table and `threat-modeler`'s ever conflict on overlapping rows (`AS#`, `ASM#`, `T#`, `V#`, `PR#`, `SR-###`), **`threat-modeler` wins**.

## Per-Industry Seam (Future Extensions)

When industry packs are added, split them along the exact same SEP/SecEP line:

| Industry | `systems-engineer` (SEP + SSE + Safety hooks) | `threat-modeler` (SecEP analysis) |
|---|---|---|
| **Aviation** | ARP-4754A / 4761A, DO-178C / ED-12 | DO-326A / 356A / 355A, ED-202-Set |
| **Medical** | IEC 62304 lifecycle, ISO 14971 hooks | IEC 81001-5-1, FDA premarket threat modeling |
| **Automotive** | ASPICE, ISO 26262 (`ASIL` tags) | ISO/SAE 21434 TARA |
| **Industrial / OT / Space** | IEC 62443-4-1 engineering lifecycle, NIST SP 800-82 / 800-160 | IEC 62443-3-2 risk assessment, ATT&CK for ICS / SPARTA |
