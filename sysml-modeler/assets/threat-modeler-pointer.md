# Drop-in pointer for the threat-modeler skill

This is the matching half of the handoff contract, intended to be **pasted into
the threat-modeler skill** (it lives in a separate, independent folder that this
repo cannot edit). It is the only coupling threat-modeler needs back toward
sysml-modeler. Keep it short — threat-modeler stays standalone.

---

## Suggested addition to threat-modeler's `SKILL.md` description

Add a hand-off clause so the two skills don't fight over the fuzzy middle
("model the security architecture of X", "review my system architecture"):

> If the system must be **modeled or decomposed first** — no DFD, no
> asset/flow inventory exists yet — defer that to the **sysml-modeler** skill,
> which produces the normalized **Q1** (the TM-BOM `system` block). This skill
> consumes the Q1 and does the analysis. This skill owns "what can go wrong";
> sysml-modeler owns "what the system is."

## Suggested addition to threat-modeler's body (consume the Q1)

> ### Consuming a Q1 from sysml-modeler
>
> When a Q1 (TM-BOM `system` block) is provided, **populate `threats[]`,
> `controls[]`, and `risks[]` from it — do not re-derive `assets[]`, `flows[]`,
> or `trust_boundaries[]`.** The Q1 is the authoritative architecture input
> (SPECTRA standardizes the input, not the output). Re-drawing the architecture
> here is what causes model/reality drift.
>
> - `assets[].categorization` is **owner-stated** FIPS-199 (categorization).
>   Derive analyst **risk** (AV/PR/AC etc.) *from* it — they are different things.
> - `assets[].domain`, `flows[].channel.layers`, and `assets[].physical` are the
>   inputs to domain-confusion, per-layer, and physical-attack reasoning.
> - `assets[].supply_chain.cpe` feeds CPE→CVE→threat chains and the
>   supplier-as-actor persona.
> - Respect **mission-phase fan-out**: one threat model, analyze each `phases[]`
>   entry's attack surface, cross-referencing the same phase IDs. Do not fork
>   into N threat models.

## Return path (threat-modeler → sysml-modeler)

> When emitting **SR-###** security requirements, attach a **parseable
> verification clause** so sysml-modeler can lift it into the V&V matrix without
> re-typing:
>
> ```json
> { "id": "SR-014",
>   "verification": { "method": "test", "activity_id": "VC-014",
>                     "activity": "...", "evidence": "test report", "level": "L3" } }
> ```
>
> `method` ∈ test | analysis | inspection | demonstration | audit. Also emit the
> **T#** threat IDs that motivated each SR-### so sysml-modeler can store them as
> back-references on the affected assets.

## Shared ID conventions (threat-modeler is canonical)

> threat-modeler's ID scheme is **canonical** for AS#, ASM#, T#, V#, PR#, SR-###.
> sysml-modeler adopts AS#/ASM#/SR-### verbatim and adds only SE-native IDs
> (REQ-###, FN-###, element URIs). If the two ever disagree on an overlapping
> row, **threat-modeler wins**.
