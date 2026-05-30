# SysML v2 / KerML

**Target version.** SysML v2.0 reached **OMG final adoption on 2025-07-21**
(published as a standard 2025-09-03), built on **KerML 1.0** (final). This skill
targets the v2.0 **textual notation** as the primary authoring surface; graphical
notation is a view onto the same underlying model. SysML v1.x is legacy — ingest
it (see `tooling.md`) but author in v2.

## Why v2 changes the authoring model

SysML v1 was a UML profile; v2 is a first-class language with a formal semantic
foundation (KerML). Practical consequences for this skill:

- **Text is canonical.** A v2 model is a textual source tree; diagrams are
  projections. This is what makes the model diff-able, reviewable, and
  toolchain-portable, and it is why the handoff artifact (`handoff.md`) can be
  generated deterministically rather than redrawn.
- **Definition vs usage** is the core distinction (replaces class vs part).
  Everything is a *definition* (`part def`, `item def`, `port def`, `action def`,
  `requirement def`, …) that is then *used* in a context (`part`, `item`, `port`,
  `action`, …). A usage is a feature typed by a definition.
- **One namespace tree.** Packages nest; `import` pulls names in. The RAAML
  profile and the security viewpoint scaffold (`security-viewpoint.md`) are just
  imported packages.

## Model organization

Organize a model as a package tree. A workable default top-level structure:

```
package 'MySystem' {
    package Structure;       // part/item defs and usages, ports, connections
    package Behavior;        // actions, states, calculations
    package Requirements;    // requirement defs + satisfy/derive/refine/verify
    package Viewpoints;      // 42010 viewpoints, incl. the security viewpoint
    package Variants;        // operational modes / phases / configuration snapshots
}
```

### Structure (the "what it is" half — replaces BDD + IBD)

- **`part def` / `part`** — system, segments, assemblies, components. The
  decomposition tree (`decomposition.md`) is nested `part` usages.
- **`item def` / `item`** — things that flow (data, energy, material). Assets in
  the security viewpoint are typically items or parts carrying *-ility* attributes.
- **`port def` / `port`** — interaction points; conjugated ports for the other end.
- **`connection` / `interface`** — the IBD's connectors. An `interface def` types
  a connection; flows move items across it. Carrier-interface protocol stacks
  (`domains-and-pathways.md`) are modeled as layered interfaces.
- **`attribute`** — value properties (electrical/EM/physical tags, FIPS-199 levels).

The classic **BDD** (what blocks exist and how they compose) maps to the `part
def`/`item def` declarations and their nesting; the classic **IBD** (how the
parts connect internally) maps to the `part` usages plus `connection`/`port`
wiring. You do not draw a BDD or IBD here — you write the structure and project
the view.

### Behavior (the "what it does" half)

- **`action def` / `action`** — activities; `flow` connections move items between
  action steps. Functions (FN-### in `handoff.md`) are actions allocated to parts.
- **`state def` / `state`** — modes/phases as state machines; `entry`/`do`/`exit`,
  transitions on triggers.
- **`calc def`** — parametric/analytic relations (replaces parametric diagrams).
- **Allocation** — `allocate` relates behavior to structure (function → component).

### Requirements

- **`requirement def` / `requirement`** with `subject`, `assume`, `require`
  constraints. Traceability relations (`satisfy`, `derive`, `refine`, `verify`)
  are first-class — see `requirements-traceability.md`. Security requirements
  authored by threat-modeler (SR-###) are ingested as `requirement` usages here.

## Arcadia / Capella alignment

Many real models live in Capella (Arcadia method). Align the four Arcadia
perspectives to SysML v2 packages so DFD extraction (`domains-and-pathways.md`)
and ingest (`tooling.md`) are mechanical:

| Arcadia perspective | Intent | SysML v2 home |
|---|---|---|
| **OA** — Operational Analysis | stakeholder activities, before the system | `Behavior` + actors as `part`; informs requirements `subject` |
| **SA** — System Analysis | system as black box, capabilities | system `part def` + its boundary ports; functions as `action def` |
| **LA** — Logical Architecture | logical components, no tech commitment | `Structure.Logical` part tree + logical `interface` |
| **PA** — Physical Architecture | physical components, nodes, deployment | `Structure.Physical` part tree, nodes, deployment `allocate` |

LAB (Logical Architecture Blank) and PAB exchanges become `flow`/`connection`;
Capella *components* become `part`, *functions* become `action`, *exchanges*
become item `flow`s, *nodes/configuration items* become trust zones at extraction
time. Keep the LA→PA distinction: the security viewpoint usually tags the **PA**
(real deployment) but reasons about **LA** information pathways.
