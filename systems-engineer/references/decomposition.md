# Multi-Level Decomposition & Partitioning

This skill **owns the decomposition heuristic** — how a system breaks into levels, replaceable units, trust zones, and HW/SW partitions. Grounded in NIST SP 800-160 Vol. 1's **Structured Composition and Decomposition**, **Compositional Trustworthiness**, **Minimal Trusted Elements**, and **Reduced Complexity** principles (`nist-800-160-vol1.md`), a clean decomposition makes both SysML-Sec partitioning and per-level `threat-modeler` scenarios traceable without drift.

## Levels (L1 / L2 / L3)

A pragmatic three-level convention; add L4+ only when system scale warrants:

| Level | Granularity | Typical SysML v2 | CycloneDX 2.0 Mapping | Security & Resiliency Relevance |
|---|---|---|---|---|
| **L1** | System / system-of-systems | Top `part def`, boundary ports | `inventories[].subject`, `blueprint.scope` | System-edge trust boundary; external actors; mission objectives |
| **L2** | Segment / subsystem | Nested `part`, segment interfaces, logical/physical zones | L2 `assets[]` (`subsystem`), `zones[]`, `relationships[].composes` | Trust zones & domain separation; cross-segment flows; degraded-mode boundaries |
| **L3** | Assembly / replaceable unit (LRU) / component | Leaf `part`, component ports, HW/SW execution nodes | `inventories[].components[]`, leaf `assets[]`, `identifiers[]` | Component attack surface; supply-chain CPE/PURL; TCB isolation; HW/SW partitioning |

Keep levels consistent across the model — an L3 component should represent the same engineering grain everywhere so `threat-modeler`'s per-level scenarios and V&V test levels align cleanly.

## Replaceable-unit (LRU) heuristics

Decide where to stop decomposing using **replaceability and trust boundaries**, not arbitrary tree depth. A unit is a **good L3 leaf** when it is independently:

1. **Replaceable** — an **LRU** (Line-Replaceable Unit) / field-replaceable module or independently deployable software/container artifact swapped as a whole.
2. **Sourced** — has a single supplier, part number, PURL, or CPE (`supply-chain.md`). Supply-chain cataloging and CycloneDX 2.0 `inventories` attach cleanly here.
3. **Bounded by a typed interface** — interacts across an explicit `port` / `interface def` (Clear Abstractions), not tangled internal wiring. Makes it a clean DFD process and ABOM asset.
4. **Assigned to one domain** — `application` / `security` / `maintenance` / `carrier` (`domains-and-pathways.md`). A unit spanning multiple domains violates **Domain Separation** and is a decomposition smell — split it or flag it explicitly.
5. **Aligned with a trust tier** — isolates **Minimal Trusted Elements** (TCB, HSM, key store, reference monitor) from large untrusted parsers or network stacks.

Heuristic grain progression (coarse → fine): **system (L1) → segment / subsystem (L2) → assembly → LRU / replaceable unit / component (L3)**. Stop at the LRU/component boundary unless a finer element is independently sourced, holds a distinct cryptographic root of trust, or defines a separate trust boundary.

## HW/SW Partitioning (SysML-Sec)

When modeling cyber-physical, embedded, edge, or distributed systems:
- Keep **Logical Architecture (LA)** functions (`action def` / logical `part`) distinct from **Physical Architecture (PA)** execution resources (`@ExecutionNode`: CPU, HSM/TEE, bus, memory, radio, cloud node).
- Use SysML v2 `allocate` (and CycloneDX 2.0 `relationships[].realizes` / `contains`) to bind functions to hardware/software nodes.
- Isolate security-critical functions (key management, signature verification, policy enforcement) onto dedicated or hardware-enforced nodes (**Minimal Trusted Elements**, **Least Sharing**, **Hierarchical Protection**), and verify timing/compute headroom against safety/mission deadlines (**Loss Margins**).

## Subsystem Boundary Exposure: Pure Delegation vs. Mediated Transformation

Respect subsystem encapsulation across decomposition levels (NIST SP 800-160 Vol. 1 **Clear Abstractions** and **Mediated Access**):

- **Expose boundary ports — never wire straight into internals:** Cross-subsystem connections in an enclosing architecture (`L1` or `L2`) MUST connect exclusively to **exposed boundary ports** on the subsystem `part def`, never reaching directly into an internal child part (e.g., connect to `gateway.carrierExternalPort`, not `gateway.modemStack.carrierEdge`).
- **Pure delegation (`delegationKind = "pureDelegation"`):** Uses SysML v2 `bind` / delegating `connection` purely to expose an internal endpoint at the subsystem boundary **while preserving the interface contract semantics**.
- **Mediated transformation (`delegationKind = "mediatedTransformation"`):** Whenever crossing the subsystem boundary involves **buffering, encoding/decoding, sampling, filtering, protocol translation, authentication, or TLS termination**, it is **not** pure delegation — wire an explicit boundary mediator or `@SecurityMechanism` part/behavior directly on the path (tagged via `@BoundaryDelegation` in `assets/sysml-sec-v2-library.sysml`).

## Compositional Trustworthiness, Transfer Semantics & Cross-Level Traceability

NIST SP 800-160 Vol. 1 warns that **trustworthy components do not automatically compose into a trustworthy system** (*Compositional Trustworthiness*): emergent vulnerabilities appear at interfaces, shared buses, shared identity planes, mode transitions, and hidden transfer assumptions.

- **Explicit architecture-to-behavior transfer semantics:** When binding an architectural exchange to component behaviors (e.g., sensor output → controller input, or sender frame → receiver parser), **never silently assume instantaneous, lossless, format-identical transfer**. Declare **strictly one** choice via `@ExchangeTransfer`:
  1. **`identityAssumption`** — an explicit, auditable assumption that bound values/representations are preserved over a declared time basis (mirrored in CycloneDX 2.0 `blueprints[].assumptions[]`); OR
  2. **`explicitTransferBehavior`** — a named transfer behavior modeling sampling, buffering, serialization/parsing, cryptographic framing, latency, or loss/reordering (essential for ProVerif/UPPAAL verification and NIST 800-160 **Loss Margins**).

Maintain explicit cross-level relationships as the tree is built (never retroactively):
- **Composition** (nested `part` usages / ABOM `relationships[].composes`) — structural containment (L1 → L2 → L3).
- **`refine`** — finer-level requirements, functions, and structural elements refine coarser ones across L1 → L2 → L3. When `threat-modeler` returns system-level `SR-###` requirements, the `refine` chain traces them cleanly to the L3 components that satisfy and verify them.
- **`allocate`** — function (`action`) → structure (`part`), and logical (`Structure.Logical`) → physical (`Structure.Physical`) (ABOM `relationships[].realizes`).
- **Integration-level V&V** — verify emergent security and cyber-resiliency properties at L2 and L1 integration boundaries, not only at L3 unit level.
