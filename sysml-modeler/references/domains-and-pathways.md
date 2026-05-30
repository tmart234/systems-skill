# Domains, pathways, and DFD extraction

This is the **net-new, most security-facing capability** of the skill.
threat-modeler is Mermaid-DFD-first; its DFD is *derived* from this skill's
structural model. This file defines the tagging the derivation relies on and the
extraction procedure itself. Everything here is **describe/tag** — projecting the
view, never analyzing it.

## The four domains

Tag every element with the domain it serves. The domains partition function, and
a clean partition is what lets threat-modeler reason per-domain and flag the
**domain-confusion anti-pattern** (one element silently serving two domains).

| Domain | What lives here | Tag |
|---|---|---|
| **Application** | the mission/business function the system exists for | `domain = application` |
| **Security** | protection mechanisms (authN/Z, crypto, monitoring) | `domain = security` |
| **Maintenance** | diagnostics, update, configuration, logging | `domain = maintenance` |
| **Carrier** | the transport/communication substrate | `domain = carrier` |

Tag as a SysML v2 `attribute` (or a viewpoint-defined metadata stereotype). An
element spanning domains is a decomposition smell (`decomposition.md`) — split it
or flag it; do **not** rationalize the threat consequences here.

## Carrier interfaces (protocol stack per channel)

Where the system communicates, model the **protocol stack per channel**, not just
a line. This skill describes the layers; threat-modeler enumerates per-layer
attacks from them.

- Model each communication channel as a layered `interface` (physical → link →
  network → transport → application), each layer typed by its protocol.
- Tag physical characteristics on the carrier (electrical / EM / acoustic /
  optical) as attributes — these become the inputs to physical-attack
  enumeration (threat-modeler), but the enumeration is not done here.
- Distinguish channels by domain: a maintenance channel and an application
  channel over the same physical carrier are two logical channels.

## Information-pathways viewpoint

The **information-pathways view** is the ISO 42010 view (`lifecycle.md`) that
projects the structural model down to "what data goes where". It is the artifact
threat-modeler ingests. It is essentially SPECTRA's information-pathways
viewpoint and aligns to the TM-BOM `flows`/`assets` (`handoff.md`).

## DFD extraction procedure (IBD / LAB → DFD)

Derive a DFD deterministically from the structural model so the threat model and
reality cannot drift. The mapping:

| SysML v2 / Capella source | DFD element | Notes |
|---|---|---|
| physical/logical **component** (`part`, Capella component) | **process** | leaf parts at the chosen level become processes |
| **item store** / persistent `item`, datastore part | **data store** | parts whose role is to hold state |
| **exchange / `flow` / connection** carrying items | **data flow** | direction from the flow; label with the item type |
| external **actor** / off-system `part` | **external entity** | anything outside the system boundary (L1) |
| **node / configuration item / deployment zone** | **trust boundary** | PA nodes and config items become trust zones |
| boundary **port** crossing a node edge | **flow crossing a boundary** | the high-value rows for threat-modeler |

### Procedure

1. **Choose the level.** Pick the decomposition level (`decomposition.md`)
   matching the analysis grain — usually L2 segments or L3 components.
2. **Pick the configuration.** Select the operational mode/phase variant
   (`Variants` package). One DFD is per-phase; see mission-phase fan-out in
   `handoff.md`.
3. **Map structure → nodes.** Components at the level → processes; state-holding
   parts → data stores; off-system actors → external entities.
4. **Map exchanges → flows.** Each item-carrying `flow`/connection → a directed
   data flow, labelled with the item (and its domain tag).
5. **Map deployment → trust boundaries.** PA nodes / configuration items /
   deployment zones → trust boundaries; mark every flow that crosses one.
6. **Carry the tags through.** Domain tags, carrier protocol layers, physical
   characteristics, and FIPS-199 categorization (`security-viewpoint.md`) ride
   along on the corresponding DFD elements.
7. **Emit, don't analyze.** Serialize the result into the Q1 / TM-BOM `system`
   block (`handoff.md`) and hand to threat-modeler. **Do not** apply the Four
   Question Framework, run STRIDE, or annotate threats here — that is the hard
   stop. The DFD is an *output description*, not an analysis.

Because the DFD is generated from the model, regenerate it whenever the model
changes rather than hand-editing — hand-editing is exactly what reintroduces the
model/reality drift this procedure exists to prevent.
