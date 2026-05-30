# Multi-level decomposition

This skill **owns the decomposition heuristic** — how a system breaks into
levels and units. threat-modeler keeps only a one-paragraph fallback and points
here. A clean decomposition is what makes per-level threat scenarios and
cross-level `refine` links possible downstream.

## Levels (L1 / L2 / L3)

A pragmatic three-level convention; extend with L4+ only when the system warrants.

| Level | Granularity | Typical SysML v2 | Typical security relevance |
|---|---|---|---|
| **L1** | System / system-of-systems | top `part def`, boundary ports | trust boundary at the system edge; external actors |
| **L2** | Segment / subsystem | nested `part`, segment interfaces | trust zones between segments; cross-segment flows |
| **L3** | Assembly / replaceable unit / component | leaf `part`, component ports | attack surface at component interfaces; supply-chain units |

Keep levels consistent across the model — a "component" at L3 should mean the
same scale everywhere, so threat-modeler's per-level scenarios line up.

## Replaceable-unit heuristics

Decide where to stop decomposing using replaceability, not arbitrary depth. A
unit is a **good leaf** when it is independently:

- **Replaceable** — an **LRU** (Line-Replaceable Unit) / field-replaceable unit:
  swapped as a whole without further disassembly. Natural L3 leaf.
- **Sourced** — has a single supplier / part number / CPE (`supply-chain.md`).
  Supply-chain analysis attaches at this granularity.
- **Bounded by an interface** — its interactions cross a typed `interface`/`port`,
  not internal wiring. This is what makes it a DFD process at extraction time.
- **Assigned to one domain** — application / security / maintenance / carrier
  (`domains-and-pathways.md`); a unit that spans domains is a decomposition smell.

Heuristic hierarchy of grain (coarse → fine): **segment → assembly → LRU /
replaceable unit → component**. Stop at the LRU/component boundary unless a finer
unit is independently sourced or independently a trust boundary.

## Cross-level `refine` links

Decomposition is only useful if levels stay traced to each other. Use SysML v2
relationships to wire the tree:

- **Composition** (nested `part` usage) — structural containment (L2 inside L1).
- **`refine`** — a finer-level element refines a coarser one across the L1→L2→L3
  boundary; this is the link threat-modeler's per-level threat scenarios
  cross-reference. A high-level requirement or function `refine`s into the
  detailed ones at the next level down.
- **`allocate`** — function (action) to structure (part), and logical-to-physical
  (LA part `allocate` to PA part), preserving the Arcadia LA→PA seam.

When threat-modeler returns per-level threats and SR-### (`handoff.md`), the
`refine` chain is what lets a system-level security requirement decompose to the
component that actually satisfies it. Author the `refine` links during
decomposition, not retroactively — retrofitting them is the main source of
model/reality drift.
