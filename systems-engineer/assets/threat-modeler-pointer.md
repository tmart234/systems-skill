# Drop-in pointer for the `threat-modeler` skill

This is the matching half of the handoff contract, intended to be **pasted into the external `threat-modeler` skill** (which lives in a separate, independent folder that this repository cannot edit). It is the only coupling `threat-modeler` needs back toward **`systems-engineer`** *(formerly `sysml-modeler`)*. Keep it short — `threat-modeler` stays standalone.

---

## Suggested addition to `threat-modeler`'s `SKILL.md` description

Add a hand-off clause so the two skills do not fight over the fuzzy middle ("model the security architecture of X", "review my system design", "build a secure architecture"):

> If the system must be **modeled, decomposed, or engineered first** — no DFD, no CycloneDX 2.0 ABOM/BOB, or no asset/flow inventory exists yet, or the request asks for SysML v2 / SysML-Sec modeling, NIST SP 800-160 Vol. 1/2 architecture/resiliency design, or ABOM/BOB generation — defer that to the **`systems-engineer`** skill (formerly `sysml-modeler`). `systems-engineer` produces the normalized **CycloneDX 2.0 ABOM + BOB** (primary) or **Q1 system block** (legacy adapter). This skill consumes it and performs threat enumeration, attack-path analysis, and risk scoring. This skill owns *"what can go wrong"*; `systems-engineer` owns *"what the system is and how it is engineered"*.

## Suggested addition to `threat-modeler`'s body (consume ABOM/BOB or Q1)

> ### Consuming CycloneDX 2.0 ABOM/BOB (or legacy Q1) from `systems-engineer`
>
> When a **CycloneDX 2.0 ABOM + BOB** (`specFormat: "CycloneDX"`, `specVersion: "2.0"`, containing `inventories`, `definitions`, `profiles`, `blueprints`, `blueprints[].behaviors`, and engineered `controls`) — OR a **legacy Q1** (`interchange-schema.json`) — is provided:
>
> **Populate `threats`, `risks`, `vulnerabilities`, and threat-recommended `controls` referencing the provided `refId`s / BOM-Links — do NOT re-derive or redraw `zones`, `boundaries`, `assets`, `flows`, or `behaviors`.** Re-drawing the architecture on the analysis side causes model/reality drift.
>
> - `assets[].classification` / `properties["se:fips199:*"]` (or Q1 `assets[].categorization`) is **owner-stated categorization**. Derive analyst **risk** (`inherentRisk`, `residualRisk`, `targetRisk`, AV/PR/AC) *from* it — they are distinct concepts.
> - `se:domain`, `flows[].protocols`, `se:sharedMedium`, `se:transferMode`, `se:transferSemantics`, `sysmlsec:attackerChannelModel`, `se:physical`, and `boundaries[].crossingRequirements` are the authoritative inputs to domain-confusion, bus-sharing, parser/transfer-differential, per-layer, boundary-bypass, and physical-attack reasoning.
> - `assets[].properties["se:controlRole" | "se:processModelEstimate"]`, `flows[].properties["se:controlPathRole" | "se:controlLoopId"]`, Control-Structure `perspectives[]`, and `assumptions[]` (`feedbackGap` / identity-transfer assumptions) provide the authoritative **STPA Step 2 control structure** — use them directly for STPA-Sec Steps 3–4 (UCAs, process-model corruption, and loss scenarios) without redrawing the control hierarchy.
> - `blueprints[].behaviors` (**BOB**) declares expected `activity` flows and `state-machine` modes (nominal, degraded, maintenance, recovery, fail-secure) — analyze mode-transition and degraded-mode attack surfaces directly against those state/activity `refId`s.
> - `inventories[].components[].identifiers[]` (CPE/PURL/MPN) feeds `CPE → CVE → threat` chains and supplier-as-actor personas.
> - Existing `controls[]` (`status: "planned"|"implemented"|"verified"`) represent **already-engineered** NIST 800-160 safeguards; evaluate their residual gaps rather than duplicating them.
> - Respect **mission-phase fan-out**: produce **one** threat model referencing all phase IDs / state-machine modes — do not fork into N separate threat models.

## Return path (`threat-modeler` → `systems-engineer`)

> When emitting **`SR-###`** security requirements, attach a **parseable verification clause** and originating **`T#`** threat references so `systems-engineer` can ingest them into SysML v2 / SysML-Sec, Polarion, the V&V matrix, and the Assurance Case without re-typing:
>
> ```json
> {
>   "id": "SR-014",
>   "threat_refs": ["T-007"],
>   "verification": {
>     "method": "test",
>     "activity_id": "VC-014",
>     "activity": "Run TLS 1.3 downgrade and unauthenticated-peer rejection test against carrier edge",
>     "evidence": "Automated protocol test report + packet capture",
>     "level": "L3"
>   }
> }
> ```
>
> `method` ∈ `test` | `analysis` | `inspection` | `demonstration` | `audit`.

## Shared ID conventions (`threat-modeler` is canonical for SecEP IDs)

> `threat-modeler`'s ID scheme is **canonical** for `AS#`, `ASM#`, `T#`, `V#`, `PR#`, and `SR-###`. `systems-engineer` adopts `AS#`/`ASM#`/`SR-###` verbatim and originates only SE-native IDs (`REQ-###`, `CR-###`, `FN-###`, `CL-###`, `PMC-###`, `VC-###`, `AC-###`, element URIs, and CycloneDX `refId`s). If the two ever disagree on an overlapping row, **`threat-modeler` wins**.
