# Tooling: ingest and export

This is a **net-new capability area** — the threat-modeler touches none of these
formats. The skill must read real models out of these tools, normalize them into
the SysML v2 package structure (`sysml-v2.md`), and emit the Q1 (`handoff.md`)
and requirements (`requirements-traceability.md`). Treat every ingest as
*normalize into the canonical v2 model*, not *work in the foreign format*.

## SysML v2 textual + API

- **Textual notation** is the canonical source (`sysml-v2.md`). Author and diff here.
- **Systems-Modeling API & Services** (the OMG SysML v2 API, v1.0) — the
  programmatic interface for reading/writing v2 models in a repository. Use it to
  push/pull model elements and to generate the Q1 deterministically rather than
  by hand. Element URIs from the API are the stable cross-reference IDs
  (`handoff.md`).
- The reference implementation tree (Systems-Modeling/SysML-v2-Release) is the
  source of truth for current syntax; pin to a release tag when scripting.

## XMI

- **XMI** is the interchange for SysML v1.x and UML-profile tools. Ingest v1.x
  XMI by mapping UML `Class`/`Property`/`Port`/`Connector` to v2 `part def`/
  `part`/`port`/`connection`. Treat v1.x XMI as **legacy input only** — normalize
  to v2, do not author back to v1.
- Preserve original element IDs as attributes so traceability survives the
  conversion.

## Cameo / MagicDraw

- Cameo Systems Modeler (MagicDraw) is the dominant v1.x SysML tool and an early
  v2 adopter. Export via XMI (v1.x) or the v2 API (v2). When ingesting, map Cameo
  *stereotypes* to the v2/RAAML profile stereotypes (`security-viewpoint.md`).

## Capella (.aird / Arcadia)

- Capella stores models as `.aird` (+ `.capella`/`.melodymodeller`) over EMF.
  Map the four Arcadia perspectives to v2 packages per the table in `sysml-v2.md`
  (OA→behavior/actors, SA→system black box, LA→logical structure, PA→physical
  structure/nodes).
- Capella **exchanges** → `flow`/`connection`; **components** → `part`;
  **functions** → `action`; **nodes/configuration items** → trust zones at DFD
  extraction (`domains-and-pathways.md`).
- This is the day-to-day path: Capella LA/PA model in → normalized v2 → DFD out.

## Polarion

- Polarion holds requirements as work items with links. Ingest/export per
  `requirements-traceability.md`: REQ-###/SR-### ↔ work items; satisfy/derive/
  refine/verify ↔ work-item links; element URIs as the cross-reference.
- The verification seam (`requirements-traceability.md`) lands SR-### verification
  activities as Polarion test/verification work items keyed by `activity_id`.

## Practical rule

When a model arrives in any foreign format, **first** normalize it into the v2
package tree, **then** do the modeling/extraction/handoff work against the
canonical model. Working directly in the foreign format is what makes the
toolchain non-portable and the Q1 non-reproducible.
