# SysML v2 / KerML

**Target version.** SysML v2.0 reached **OMG final adoption on 2025-07-21** (published 2025-09-03), built on **KerML 1.0** (final). This skill targets the v2.0 **textual notation** as the canonical authoring surface; graphical diagrams are views onto the same underlying model. SysML v1.x is legacy — ingest it (`tooling.md`) and normalize into v2; never author new models in v1.

## Why v2 changes the authoring model

SysML v1 was a UML profile; v2 is a first-class language with a formal semantic foundation (KerML):

- **Text is canonical.** A v2 model is a textual source tree; diagrams are projections. Models are diff-able, code-reviewable, toolchain-portable, and deterministically transformable into **CycloneDX 2.0 ABOM + BOB** (`cyclonedx-2.0-abom-bob.md`) and legacy Q1 handoffs (`handoff.md`).
- **Definition vs. usage** replaces class vs. part. Declare reusable *definitions* (`part def`, `item def`, `port def`, `interface def`, `action def`, `state def`, `requirement def`, `metadata def`, `concern def`, `viewpoint def`) and instantiate them as *usages* (`part`, `item`, `port`, `interface`, `action`, `state`, `requirement`, …).
- **First-class metadata & viewpoints.** Security, SysML-Sec, RAAML, and NIST SP 800-160 annotations use standard `metadata def` (`@SecurityAsset`, `@TrustZone`, `@TrustworthyDesignPrinciple`, `@CyberResiliencyTechnique`, `@SecurityChannel`) rather than brittle UML stereotype hacks.
- **One namespace tree.** Packages nest; `import` pulls names in. `assets/sysml-sec-v2-library.sysml` and `assets/raaml-profile-stub.sysml` are imported packages.

## Canonical model organization

Organize every system model as a predictable package tree so extraction to DFDs, SysML-Sec verification tools, Polarion, and CycloneDX 2.0 ABOM/BOB is mechanical:

```sysml
package 'MySystem' {
    import SysMLSecV2Library::*;        // SysML-Sec + NIST 800-160 + RAAML + Assurance Case
    import SecurityViewpointScaffold::*; // Isolated RAAML 1.0 / 1.1-beta scaffold (optional)

    package Structure {
        package Logical;                 // Arcadia LA: logical parts, ports, interfaces
        package Physical;                // Arcadia PA: HW/SW nodes, LRUs, deployment zones, allocations
    }
    package Behavior;                    // Actions (FN-###), operational & degraded-mode state machines, calcs
    package SecurityDesign;              // Trust zones/boundaries, security mechanisms, multi-pattern channels
    package Requirements;                // Stakeholder & system REQ-###, CR-###, ingested SR-###, satisfy/derive/refine/verify
    package AssuranceCase;               // NIST 800-160 Claims, Arguments, Evidence (GSN-aligned)
    package Viewpoints;                  // ISO 42010 viewpoints (Security, InformationPathways, Resiliency)
    package Variants;                    // Operational modes / mission phases / configuration snapshots
}
```

### Structure (replaces BDD + IBD)

- **`part def` / `part`** — system, segments, assemblies, LRUs, components, execution nodes, and external actors. Nested `part` usages express the decomposition tree (`decomposition.md`).
- **`item def` / `item`** — things that flow (data, telemetry, commands, keys, energy, material). Map to CycloneDX 2.0 `dataObjects` / `dataProfiles` and flow payloads.
- **`port def` / `port`** — interaction points (`in`/`out`/`inout` directed features); use conjugated ports (`~PortDef`) on the receiving end. Expose **boundary ports** on subsystem `part def`s and wire internal sub-parts via `bind` / delegation `connection` (`pureDelegation`) or an explicit mediator part (`mediatedTransformation`) — never connect external architectures straight into internal child parts (`decomposition.md`).
- **`interface def` / `connection` / `flow`** — IBD wiring. Model carrier protocol stacks (`domains-and-pathways.md`), shared media (`@SharedMedium`), explicit exchange transfer modes/semantics (`@ExchangeTransfer`), and SysML-Sec multi-pattern security channels (`sysml-sec-and-security-viewpoint.md`) as typed `interface def` / `connection def` / `flow` constructs.
- **`attribute`** — value properties (domain tags, FIPS-199 categorization, physical surfaces, CPE/PURL, SIL/ASIL, timing/latency margins).
- **`allocate`** — maps logical parts to physical HW/SW nodes (`Structure.Logical` → `Structure.Physical`) and functions (`action`) to parts (`Behavior` → `Structure`), supporting SysML-Sec HW/SW partitioning.

The classic **BDD** maps to `part def`/`item def` declarations and specialization/composition; the classic **IBD** maps to `part` usages wired by `port`/`interface`/`connection`/`flow`. Author the canonical text and project diagrams on demand.

### Behavior (feeds CycloneDX 2.0 BOB)

- **`action def` / `action`** — activities and system functions (`FN-###`); `succession` (`first ... then ...`) and `flow` connections model control and item flow. Maps directly to CycloneDX 2.0 `behaviorGraph` (`kind: "activity"`).
- **`state def` / `state`** — operational modes, mission phases, and **NIST 800-160 Vol. 2 degraded/recovery/fail-secure state machines** (`entry`, `do`, `exit`, `transition ... accept ... if ... do ... then ...`). Maps directly to CycloneDX 2.0 `behaviorGraph` (`kind: "state-machine"`).
- **`calc def`** — parametric/analytic constraints (loss margins, crypto latency vs. safety deadlines, redundancy availability budgets).

### Requirements & Verification

- **`requirement def` / `requirement`** — captures `doc`, `subject`, `assume constraint`, `require constraint`, and structured `(G, T, R)` `@AcceptanceCriterionSpec` (`requirements-traceability.md`).
- **Traceability relationships** — `satisfy`, `derive` (via `#derivation` / `Derivation`), `refine`, `verify` (`verification def` / `verification`), and `concern` (`frame`). See `requirements-traceability.md`.

### Viewpoints & Views (ISO 42010 + MBSE Method Pillar)

- **`concern def` / `viewpoint def` / `view def` / `view`** — formal ISO 42010 viewpoints (`mbse-method-pillar.md`) declaring `stakeholder`, `frame <concern>`, and `filter` predicates over metadata tags (including the STPA Step 2 Control-Structure Viewpoint). Directly parallels CycloneDX 2.0 `perspectives[]`.

## Arcadia / Capella alignment

Many real engineering models originate in Capella (Arcadia method). Align Arcadia perspectives to SysML v2 packages and CycloneDX 2.0 `blueprint.modelTypes` so ingest and derivation are mechanical:

| Arcadia perspective | Intent | SysML v2 home | CycloneDX 2.0 `modelType` |
|---|---|---|---|
| **OA** — Operational Analysis | Stakeholder activities, operational actors, mission needs | `Behavior` (operational actions) + external actors as `part`; `Requirements` stakeholder needs | `conceptual`, `operational`, `process` |
| **SA** — System Analysis | System as black box, capabilities, boundary ports | L1 system `part def` + boundary ports; top-level `action def` (`FN-###`) | `architecture`, `behavioral` |
| **LA** — Logical Architecture | Technology-neutral logical components & exchanges | `Structure.Logical` part tree + logical `interface` / `flow` | `logical`, `data-flow` |
| **PA** — Physical Architecture | Real HW/SW nodes, LRUs, networks, deployment allocation | `Structure.Physical` part tree, nodes, `allocate` LA → PA, deployment zones | `physical`, `deployment`, `network` |

Capella *components* → `part`; *functions* → `action`; *functional/component exchanges* → `flow`/`connection`; *physical nodes / configuration items* → trust/deployment `zones[]` at extraction time. Keep the **LA → PA** seam explicit: the security viewpoint tags the **PA** (concrete deployment, HW/SW attack surface, supply chain) while analyzing **LA** information pathways and functional dependencies.

## Closed-World Structural Integrity Checklist (Tier 2 Verification)

Before emitting a SysML v2 model or deriving CycloneDX 2.0 ABOM/BOB, run this Tier 2 closed-world structural check (`mbse-method-pillar.md` — counterpart to CycloneDX 2.0 Step 9):

1. **Boundary encapsulation & delegation:** Every cross-subsystem connection connects exclusively to exposed subsystem boundary ports (no reaching directly into internal child parts). Every `@BoundaryDelegation` distinguishes `pureDelegation` (contract-preserving) from `mediatedTransformation` (wired through an explicit mediator/guard).
2. **Shared media vs. explicit exchanges:** Shared buses/media (`@SharedMedium`) enumerate all attached endpoints; every directed exchange joins ≥ 2 distinct endpoints and declares `@ExchangeTransfer` (`transferMode`, per-exchange `producerRole`/`consumerRole`, and **either** `identityAssumption` with time basis **or** `explicitTransferBehavior`).
3. **Trust-boundary mediation & domain separation:** Every flow crossing `@TrustZone`s has an explicit `@TrustBoundary` + wired `@SecurityMechanism` (or documented open assumption); no part silently spans multiple four-domain tags without a documented trade-off assumption.
4. **Control-structure well-formedness (when Control-Structure Viewpoint is present):** Every `ControlLoopStructure` names a `controllerPart`, a `controlledProcessPart`, ≥ 1 control-action path originating at the controller, and **either** ≥ 1 feedback path reaching the controller **or** a non-empty `feedbackGap`. Every `ProcessModelCorrespondence` pairs two **distinct** state variables (`estimateVariable != processStateVariable`).
5. **Traceability & allocation closure:** Every `REQ-###`, `CR-###`, and ingested `SR-###` has `satisfy` and `verify` (`VC-###`) links (or explicit gap note); every `allocate` source and target resolves to a declared part/action; every `AssuranceEvidence` declares `evidenceSource`, `outcome`, and `scope` (defaulting to `insufficientEvidence` until Tier 3 artifacts arrive).
6. **Hard-stop boundary check:** Analytical threat/attack/vulnerability/weakness scaffolds remain uninstantiated unless ingesting explicit `threat-modeler` return-loop outputs.

*(Passing Tier 1 syntax + Tier 2 structural checks confirms model integrity only — it never establishes behavioral or requirement satisfaction, which requires Tier 3 evaluation.)*
