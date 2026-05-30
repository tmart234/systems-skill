# Requirements and traceability

This skill **manages and traces** requirements as model elements. It authors
SE-native requirements (REQ-###) and **ingests** security requirements (SR-###)
authored by threat-modeler, wiring them into the traceability web. It does not
author SR-### *content* — that is threat-modeler's (`handoff.md`).

## Requirement types

| Prefix | Owner | Meaning |
|---|---|---|
| **REQ-###** | this skill | SE-native requirement (functional, performance, interface, …) |
| **FN-###** | this skill | function (an `action def`) the requirements constrain |
| **SR-###** | threat-modeler (canonical) | security requirement; ingested here as a `requirement` |

ID conventions are canonically owned by threat-modeler for everything it owns;
this skill adopts AS#/ASM#/SR-### verbatim and adds only SE-native prefixes. The
full table is in `handoff.md` — treat it as the single source of truth.

## Traceability relations (SysML v2)

All four are first-class relationships; author them as the model grows, not after.

- **`satisfy`** — a design element (`part`/`action`) satisfies a `requirement`.
  This is the primary trace: SR-### ← satisfied by → the component/control element.
- **`derive`** — a lower requirement is derived from a higher one (REQ → REQ, or
  SR → REQ when a security requirement spawns a derived system requirement).
- **`refine`** — a requirement refines another across decomposition levels
  (mirrors the structural `refine` in `decomposition.md`).
- **`verify`** — a verification case (`requirement def` acting as a check, or an
  `action`/test) verifies a requirement. This is the seam to the V&V matrix.

## Polarion ingest/export

Requirements frequently live in (or must land in) Polarion. See `tooling.md` for
the mechanics. The contract here:

- **Export:** REQ-### and ingested SR-### become Polarion work items; `satisfy`/
  `derive`/`refine`/`verify` become Polarion links. Element URIs (`handoff.md`)
  are the stable cross-reference.
- **Import:** Polarion requirement items become `requirement` usages in the
  `Requirements` package, preserving their work-item ID as the element ID.

## The verification seam (parseable SR verification clause)

threat-modeler's SR-### rows already name **verification activities** (test IDs,
audit steps, runbook drills). This skill owns the **V-side of the V-model**, so
those activities should plug straight into the V&V matrix **without re-typing** —
but only if the verification clause arrives in a parseable shape.

**Required shape** of an SR-### verification clause (defined here so threat-modeler
can emit it and this skill can lift it — mirror in `handoff.md`):

```json
{
  "id": "SR-014",
  "verification": {
    "method": "test",            // test | analysis | inspection | demonstration | audit
    "activity_id": "VC-014",     // becomes a verify-case element / V&V matrix row
    "activity": "Run TLS downgrade resistance test against the carrier interface",
    "evidence": "test report",   // what artifact closes the row
    "level": "L3"                // decomposition level the activity runs at
  }
}
```

On ingest, each `verification` block becomes:

1. a verification element wired to the SR-### with `verify`, and
2. a **V&V matrix row** keyed by `activity_id`, at the stated `level`.

`method` maps to the four classic verification methods (test/analysis/
inspection/demonstration) plus `audit` for process/security checks. If a clause
is missing or free-text only, ingest the SR-### but flag the verification as
**unparseable — needs structured clause** rather than guessing the method.
