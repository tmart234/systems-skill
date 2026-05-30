# The handoff contract

This file defines the **only coupling** between this skill and threat-modeler.
The two are independent folders that cannot import each other, so they
interoperate through a **serialized artifact, not shared prose**. This skill
emits a structured **Q1 ("system BOM")** — the `system` block of the TM-BOM —
and ingests **SR-###** requirements back. Define the mapping once here; both
sides stay in sync without a shared file dependency.

The schema is `assets/interchange-schema.json`; a worked example is
`assets/interchange-example.json`; the matching pointer to paste into
threat-modeler is `assets/threat-modeler-pointer.md`.

## Direction 1 — MBSE → threat-modeler (the Q1)

SPECTRA standardizes the **inputs** to a cyber-analytics tool (architecture,
categorizations, current mitigations) and deliberately refuses to standardize the
**outputs** (vulnerabilities, risks, controls). That seam is the contract: this
skill produces the normalized **input** (Q1); threat-modeler produces the output.

SPECTRA's Core Assertions (Annex B: node / channel / flow / datastore / exchange
facts) map directly onto the TM-BOM `system` block. Emit this from the structural
model + DFD extraction (`domains-and-pathways.md`):

| SPECTRA Core Assertion | DFD element | TM-BOM `system`-block field |
|---|---|---|
| **node** | process | `assets[]` entry of kind `process` (component) |
| **datastore** | data store | `assets[]` entry of kind `datastore` |
| **external** | external entity | `assets[]` entry of kind `external_entity` |
| **channel** | carrier/connection | `flows[].channel` (protocol layers attached) |
| **exchange / flow** | data flow | `flows[]` (source, target, item, direction) |
| **zone / node boundary** | trust boundary | `trust_boundaries[]` + `flows[].crosses_boundary` |
| owner-stated impact | (tag) | `assets[].categorization` (FIPS-199 five-axis) |
| domain tag | (tag) | `assets[].domain` |
| CPE / artifact | (tag) | `assets[].supply_chain` |

threat-modeler populates its analytical sections (`threats[]`, `controls[]`,
`risks[]`) **from** this — it does not re-derive `assets[]`/`flows[]`/
`trust_boundaries[]`. That preserves threat-modeler's standalone independence
(delete its `industries/` and it still works) and prevents the architecture from
being redrawn (and drifting) on the analysis side.

### Scope enums

The `system` block carries scope enums so threat-modeler knows the analysis
frame: `level` (L1/L2/L3, `decomposition.md`), `phase` (the operational
mode/variant), and `configuration` (the snapshot). These are set by this skill at
emit time.

## Direction 2 — threat-modeler → MBSE (the return loop)

The integration is a **loop, not a pipe**. threat-modeler emits **SR-###**
security requirements (derived from its mitigations) plus **threat IDs (T#)**.
This skill ingests them:

1. Each **SR-###** becomes a `requirement` usage in the `Requirements` package
   (`requirements-traceability.md`), preserving the SR-### ID.
2. Wire **`satisfy`** from the design element that implements it; wire
   **`derive`** to any spawned REQ-###.
3. Lift the **verification clause** (the parseable shape in
   `requirements-traceability.md`) into the **V&V matrix** keyed by `activity_id`,
   wired with `verify`.
4. Keep the **T#** threat IDs as back-references (attributes / trace) on the
   affected `assets[]` so the model records *why* the requirement exists, without
   storing the threat analysis itself.

This is what closes the V (`lifecycle.md`): the model → Q1 → threat model →
SR-### → traced requirements → verification.

## Mission-phase fan-out convention

A model often has **N operational phases/variants**. To avoid each skill assuming
a different shape:

> **One model, one threat model, phase-specific sub-DFDs cross-referenced.**

This skill emits **one Q1** whose `flows[]`/`assets[]` carry a `phase` scope, with
a **sub-DFD per phase** cross-referenced by phase ID (not N separate Q1s).
threat-modeler produces **one** threat model that analyzes each phase's attack
surface, cross-referencing the same phase IDs. Phase is a *severity/attack-surface
dimension*, not a reason to fork the model.

## Shared ID conventions — canonical home: threat-modeler

**This is the highest-maintenance-risk item; lock it day one.** Both skills
reference assets, requirements, and elements. Since folders are independent and
cannot import, the convention is **documented in both and one is canonical**.

> **threat-modeler's ID scheme is canonical for everything it owns. This skill
> adopts it verbatim for the overlap and adds its own only for SE-native
> elements.**

| ID | Canonical owner | Meaning | Used by this skill |
|---|---|---|---|
| **AS#** | threat-modeler | asset | yes — adopt verbatim (security viewpoint assets) |
| **ASM#** | threat-modeler | asset measure | yes — adopt verbatim |
| **T#** | threat-modeler | threat | reference only (back-ref on assets) |
| **V#** | threat-modeler | vulnerability | reference only |
| **PR#** | threat-modeler | (threat-modeler-owned) | reference only |
| **SR-###** | threat-modeler | security requirement | yes — ingest verbatim |
| **REQ-###** | **this skill** | SE-native requirement | author |
| **FN-###** | **this skill** | function (`action def`) | author |
| **element URI** | **this skill** | stable model-element reference (v2 API / Polarion) | author |

Never re-mint an AS#/SR-### on this side; always reuse threat-modeler's. Only
REQ-###, FN-###, and element URIs originate here. If this table and
threat-modeler's ever disagree, **threat-modeler wins** for the overlapping rows.

## Per-industry seam (future work)

Industry packs are out of scope for v1, but when they come they split per
industry on the same describe/tag-vs-reason/attack line. Decide the seam once,
apply uniformly:

| Industry | → this skill (system + safety dev) | → threat-modeler (security) |
|---|---|---|
| Aviation | ARP-4754A / 4761A, DO-178C / ED-12 | DO-326A / 356A / 355A, ED-202-Set |
| Medical | IEC 62304 lifecycle | IEC 81001-5-1 |
| Automotive | ASPICE, ISO 26262 | ISO 21434 TARA |
