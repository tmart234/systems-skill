# Domains, Pathways, and Deterministic DFD / ABOM Extraction

This capability bridges structural systems engineering to **CycloneDX 2.0 ABOM (`data-flow` + `architecture` blueprints)** and **DFD / Q1 extraction** for `threat-modeler`. Everything here is **structural and architectural**: partitioning domains cleanly, modeling protocol stacks and security channels faithfully, and projecting deterministic views without performing adversarial threat enumeration.

## The Four Domains (enforcing NIST 800-160 Domain Separation)

Tag every architectural element (`part`, `flow`, `interface`, `asset`) with the domain it serves. Clean partitioning operationalizes **NIST SP 800-160 Vol. 1 Domain Separation** and lets `threat-modeler` reason per-domain and flag the **domain-confusion anti-pattern** (one element silently serving two domains):

| Domain | What lives here | SysML v2 / CycloneDX 2.0 Tag |
|---|---|---|
| **Application** | Mission/business functions the system exists to perform | `domain = application` (`se:domain = application`) |
| **Security** | Protection, trust, crypto, authN/Z, monitoring, and recovery mechanisms (TCB) | `domain = security` (`se:domain = security`) |
| **Maintenance** | Diagnostics, firmware update, configuration, telemetry logging, admin control plane | `domain = maintenance` (`se:domain = maintenance`) |
| **Carrier** | Transport, radio, bus, and network communication substrate | `domain = carrier` (`se:domain = carrier`) |

**Architectural rule:** An element spanning two domains (e.g., an application parser sharing privileges with a maintenance updater or cryptographic key store) violates **Domain Separation** and **Minimal Trusted Elements**. Split it cleanly across domains and trust zones, or explicitly document the trade-off in `assumptions[]`.

## Carrier Interfaces, Shared Media & Multi-Pattern Security Channels

Where components communicate, model **both physical topology and intended logical exchanges** cleanly — never a bare unlabeled line:
- **Separate shared-medium topology from intended exchanges (`@SharedMedium` vs. `@ExchangeTransfer`):** On a shared bus or medium (CAN, SPI, I2C, Ethernet VLAN, shared memory, RF spectrum), model which endpoints physically share the medium (`@SharedMedium`, mapped to `se:sharedMedium` in ABOM) separately from the **intended directed exchanges** (`flow` / `@ExchangeTransfer`). Sharing a bus does **not** imply every endpoint is intended to exchange with every other endpoint, yet every co-resident endpoint inherits snooping, spoofing, and contention exposure (critical for NIST 800-160 **Least Sharing** and `threat-modeler` bus-level analysis).
- **Separate what is transferred from how it is transferred, and assign roles per exchange:** Type the payload (`item def` / `dataObject`) independently from the **transfer mode** (`discreteMessage`, `periodicSampled`, `eventDriven`, `continuousStream`, `requestResponse`, `sharedState`, `physicalActuation`) and **carrier stack** (`interface def` / `@CarrierStack`: physical → link → network → transport → application). Assign `producer` / `consumer` roles **per exchange**, not permanently to an endpoint — the same bidirectional bus port can consume sensor feedback on one exchange and produce actuator commands on another.
- **Declare transfer semantics explicitly (`@ExchangeTransfer`):** When an exchange feeds component behavior, state explicitly whether the model assumes ideal representation/time preservation (`identityAssumption`, recorded in `assumptions[]` with time basis) or models an explicit transfer behavior (`explicitTransferBehavior`: sampling, buffering, framing, encryption, latency) (`decomposition.md`).
- **Attach SysML-Sec `@SecurityChannel` properties** (`sysml-sec-and-security-viewpoint.md`) capturing engineered read/write confidentiality, authenticity, freshness, and channel exposure assumptions (`publicDolevYao`, `physicallyProtected`, etc.).
- **Tag physical characteristics** on physical carriers and enclosures (`electrical`, `em`, `acoustic`, `optical`) via `@PhysicalSurface` — these feed physical-attack enumeration in `threat-modeler` and **Minimize Detectability** reviews here.
- **Separate logical channels by domain:** A maintenance channel and an application channel traversing the same physical carrier are modeled as **two distinct logical flows** with independent `crossingRequirements` and `authentication`/`authorization`.

## Information-Pathways Viewpoint

The **information-pathways viewpoint** (ISO 42010, `lifecycle.md`) projects the canonical SysML v2 model down to *"what data moves where, over which protocols, across which trust boundaries, in which operational phase"*. It projects identically into:
1. **CycloneDX 2.0 ABOM (`blueprints[]` with `modelTypes: ["data-flow", ...]`)** — primary output (`cyclonedx-2.0-abom-bob.md`);
2. **Mermaid DFD / Legacy Q1 (`assets/interchange-schema.json`)** — compatibility view (`handoff.md`).

## Deterministic Extraction Procedure (SysML v2 / Capella → ABOM & DFD)

Derive the ABOM and DFD mechanically from the canonical model so architecture and threat analysis never drift:

| SysML v2 / Capella Source | DFD / Q1 Element | CycloneDX 2.0 ABOM Element |
|---|---|---|
| Logical/physical component (`part`, Capella component) | **Process** (`assets[].kind = process`) | `blueprints[].assets[]` (`componentRef` or inline `process`/`service`/`subsystem`/`device`) |
| State-holding `part` / buffer / DB / queue | **Data Store** (`assets[].kind = datastore`) | `blueprints[].dataStores[]` + `assets[]` (`type: "data-store"`) |
| Off-system actor / external system `part` | **External Entity** (`assets[].kind = external_entity`) | `definitions.parties[]` + `blueprints[].actors[]` (and/or `assets[]` with `partyRef`) |
| `item def` payload moving on a `flow` | `flows[].item` | `definitions.dataObjects[]` + `profiles.dataProfiles[]` + `blueprints[].dataSets[]` |
| `flow` / `connection` / `@SecurityChannel` | **Data Flow** (`flows[]` + `channel.layers[]`) | `blueprints[].flows[]` (`type`, `protocols[]`, `encrypted`, `authentication`, `authorization`, `dataObjects`, `dataProfiles`) |
| PA node / `@TrustZone` / domain enclave | **Trust Zone** (`trust_boundaries[]`) | `blueprints[].zones[]` (`type: "trust" | "physical" | "network" | ...`) |
| Boundary `port` / `@TrustBoundary` between ≥ 2 zones | `flows[].crosses_boundary` | `blueprints[].boundaries[]` (`zones: [z1, z2]`, `crossingRequirements`, `sessionManagement`) |
| Operational `Variants` / `state def` | `phases[]` sub-DFDs | `behaviors.graphs[]` (`state-machine`) + `flows[].properties` (`se:phase`) |

### Seven-step extraction algorithm

1. **Choose the grain.** Select the decomposition level (`L1`, `L2`, or `L3` from `decomposition.md`).
2. **Enumerate phases/modes.** Include all relevant operational `Variants` (nominal, degraded, maintenance, update, recovery) using the mission-phase fan-out convention (`handoff.md` — one model, phase-tagged flows/sub-DFDs, not N forked models).
3. **Project structure → nodes.** Map components → assets/processes, state holders → `dataStores`, off-system actors → `actors`/external entities, and structural containment/allocation → `relationships[]`.
4. **Project exchanges → flows.** Map every `flow`/`connection` → directed flow labeled with item/dataObject, protocol stack, encryption, authN/Z, domain, and phase.
5. **Project deployment & domains → zones & boundaries.** Map PA nodes, enclaves, and domain enclaves → `zones[]`; emit explicit `boundaries[]` with `crossingRequirements` wherever a flow crosses zones.
6. **Carry security & supply-chain tags through.** Preserve `AS#` IDs, domain tags, FIPS-199 five-axis categorizations (`riskAttributes` + `properties`), `SIL`/`ASIL`, physical tags, NIST 800-160 mechanism controls, and supply-chain identifiers (`inventories[]`).
7. **Emit, don't analyze.** Output the CycloneDX 2.0 ABOM/BOB (and optional Mermaid DFD / legacy Q1). **Stop before** applying STRIDE, LINDDUN, PASTA, MAESTRO, STPA-Sec, or enumerating threats — hand off to `threat-modeler`.

Always regenerate projected DFDs and ABOMs from the canonical SysML v2 model whenever architecture changes; never hand-edit projections in isolation.
