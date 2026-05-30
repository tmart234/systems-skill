# systems-skill

MBSE and systems engineering skill.

This repo holds the **`sysml-modeler`** skill — the systems-engineering (SEP)
half of a deliberate split with the external **threat-modeler** skill (the
SecEP), following Hintze's three-V framing. The one rule that makes the split
work:

> **`sysml-modeler` describes and tags. `threat-modeler` reasons and attacks.**

`sysml-modeler` owns the system model in **SysML v2** — architecture,
decomposition, requirements traceability, the RAAML security-viewpoint scaffold,
and deriving a DFD / Q1 ("system BOM") from an IBD/LAB. It produces the
normalized system description and **stops** at the moment work would enumerate a
threat, score a risk, or pick a mitigation — at which point it hands off to
`threat-modeler`. The two skills are independent folders coupled only through a
serialized handoff artifact (the TM-BOM `system` block), not shared prose.

## Layout

```
sysml-modeler/
  SKILL.md                       scope, the describe/tag rule, ownership split, triggering tiebreak
  references/
    sysml-v2.md                  SysML v2.0 + KerML 1.0 textual notation, BDD/IBD intent, Arcadia alignment
    lifecycle.md                 multi-V (SEP/SafEP/SecEP), ISO 15288 phases, ISO 42010 viewpoints
    decomposition.md             L1/L2/L3, replaceable-unit/LRU heuristics, cross-level refine
    requirements-traceability.md satisfy/derive/refine/verify, Polarion, the verification seam
    domains-and-pathways.md      four domains, carrier interfaces, DFD extraction
    security-viewpoint.md        RAAML 1.1-beta scaffold, structural-half population, the hard stop
    supply-chain.md              BOM/SBOM/CPE artifact + supplier catalog
    tooling.md                   SysML v2 API, XMI, Cameo, Capella, Polarion ingest/export
    handoff.md                   the interchange contract, both directions, shared ID conventions
  assets/
    raaml-profile-stub.sysml     empty security viewpoint scaffold
    interchange-schema.json      JSON Schema for the Q1 / TM-BOM system block
    interchange-example.json     worked Q1 example
    threat-modeler-pointer.md    drop-in snippet for the threat-modeler side of the contract
```

The two pieces that actually couple the skills are `references/handoff.md` and
`assets/threat-modeler-pointer.md`; everything else is independent.
