# Lifecycle, Viewpoints, and Multi-V Hooks

This skill owns the **system model and engineering design** across the full **ISO/IEC/IEEE 15288** life cycle, integrating **NIST SP 800-160 Vol. 1 & 2** ("Secure By Design" and cyber resiliency) and **ISO/IEC/IEEE 42010** architecture viewpoints (`mbse-method-pillar.md`). Security analysis (`SecEP` / `threat-modeler`) and safety analysis (`SafEP`) are parallel processes that hook into this canonical spine at defined points.

## Multi-V (Hintze three-V)

Hintze frames complex system engineering as three parallel, interacting V-models:

- **SEP** — Systems Engineering Process (including Systems Security Engineering architectural design & MBSE). **Owned by this skill.**
- **SecEP** — Security Analysis Process (threat enumeration, vulnerability/attack modeling, risk scoring). **Owned by `threat-modeler`.**
- **SafEP** — Safety Engineering Process (FHA, PSSA, FMEA, STPA-safety). **Hook-only here.**

The three Vs share the **left side** (the canonical SysML v2 model, decomposition, and CycloneDX 2.0 ABOM/BOB) and re-converge on the **right side** (V&V matrix and Assurance Case; `requirements-traceability.md`):

```text
         SEP (systems-engineer: owns canonical model, 800-160 design, ABOM/BOB, V&V, Assurance Case)
        /   \
       /     \  ← decomposition & design        integration, V&V & Assurance Case →
      /       \
   SecEP     SafEP   (hook left at definition; feed SR-###/evidence right at verification)
```

## ISO/IEC/IEEE 15288 Technical Processes & RMF Subsumption

NIST SP 800-160 Vol. 1 builds security into all **30 ISO/IEC/IEEE 15288:2015 processes** (2 Agreement, 6 Organizational Project-Enabling, 8 Technical Management, and **14 Technical Processes**) so an engineering-driven SDLC **subsumes** the NIST SP 800-37 Rev. 2 RMF (`nist-800-160-vol1.md`):

| # | ISO 15288 Technical Process | RMF Step Subsumed | `systems-engineer` (SEP / SSE) Deliverable | SecEP / SafEP Hook |
|---|---|---|---|---|
| 1 | **Business or mission analysis** | Prepare | Mission needs, asset classes, risk tolerance, MBSE Method Pillar, `businessObjectives` | SecEP: indirect assets & harm targets; SafEP: preliminary hazards |
| 2 | **Stakeholder needs & requirements definition** | Categorize | 6 stakeholder inputs (`requirements-traceability.md`), stakeholder security/resiliency needs, FIPS-199 categorization, `useCases` | SecEP: stakeholder protection & adversity assumptions |
| 3 | **System requirements definition** | Select | `REQ-###`, `CR-###` (cyber resiliency), Verification vs. Validation criteria, ingested `SR-###` | SecEP: threat-derived `SR-###` flow back here |
| 4 | **System architecture definition** | Select / Implement | L1/L2/L3 decomposition, Arcadia LA/PA, four domains, trust zones/boundaries, NIST 800-160 Vol. 1/2 principles & techniques, **ABOM (`blueprints`) + BOB (`behaviors`)** | **Primary SecEP handoff:** emit ABOM/BOB (or Q1) to `threat-modeler`; SafEP: FHA/PSSA hook |
| 5 | **Design definition** | Implement | SysML-Sec HW/SW partitioning & DSE, `@SecurityMechanism`, multi-pattern `@SecurityChannel`, degraded-mode state machines, supply-chain catalog (`inventories`) | SecEP: refined L3 ABOM/BOB & CPEs; SafEP: FMEA & latency/safety margin checks |
| 6 | **System analysis** | Assess | Trade-off `calc def` (cost/latency/loss margins), SysML-Sec formal verification prep (ProVerif/UPPAAL), resilience baseline | SecEP: System Security Analyses (STRIDE/attack paths/risk scoring) |
| 7 | **Implementation** | Implement | Realized components, build-stage CycloneDX 2.0 `inventories` (exact versions, PURL/CPE, provenance) | SecEP: code/artifact vulnerability & VEX evidence |
| 8 | **Integration** | Implement | Compositional Trustworthiness checks across integrated interfaces & trust boundaries | SecEP: integration boundary testing |
| 9 | **Verification** | Assess | *"Was the system built correctly?"* — V&V Matrix (`VC-###`), `verify` links, formal proofs, fault/recovery drills | SecEP: security verification evidence (`SR-###` clauses) |
| 10 | **Transition** | Authorize | Demonstrated Assurance Case (Claim → Argument → Evidence) for MTLS + ASARP acceptance | SecEP: residual risk sign-off input |
| 11 | **Validation** | Assess / Authorize | *"Was the correct system built?"* — Operational validation against stakeholder mission & protection needs | SecEP/SafEP: operational exercises & red-team validation |
| 12 | **Operation** | Monitor | Operational mode `Variants`, BOB `declared` vs. `observed` behavior drift monitoring | SecEP: runtime anomaly/threat intelligence loop |
| 13 | **Maintenance** | Monitor | Signed update/maintenance channels (`Trustworthy System Control`), configuration snapshots, re-architecting (Vol. 2 Adapt) | SecEP: delta threat review on architecture changes |
| 14 | **Disposal** | Monitor | Decommissioning model, data-at-rest sanitization & cryptographic zeroization (`dataProfile.disposal`, `Least Persistence`) | SecEP: residual asset disposal exposure |

## ISO/IEC/IEEE 42010 Viewpoints ↔ CycloneDX 2.0 Perspectives

ISO/IEC/IEEE 42010 frames an architecture description as a set of **views** governed by **viewpoints**, each addressing explicit **stakeholder concerns** and grounded in the **Ontology** (`mbse-method-pillar.md`).

Define viewpoints in the SysML v2 `Viewpoints` package and mirror them in CycloneDX 2.0 `perspectives[]`:
- **Structural & Decomposition Viewpoint** — L1/L2/L3 architecture, boundary-port delegation, HW/SW allocation, replaceable units.
- **Information-Pathways Viewpoint** — projects `Structure` + `domains-and-pathways.md` down to DFD / ABOM `flows`, shared media, transfer semantics, & `boundaries`.
- **Control-Structure Viewpoint (STPA Step 2 Structural Hook)** — overlays control hierarchy (`Controller`, `ControlledProcess`, `Sensor`, `Actuator`), control-action vs. feedback paths, explicit `feedbackGap`s, and controller process-model vs. distinct modeled process-state correspondence over the same canonical architecture (`sysml-sec-and-security-viewpoint.md`), feeding both `SecEP` (STPA-Sec) and `SafEP` (STPA-Safety).
- **Security & SysML-Sec Viewpoint** — frames *"what must be protected, how trustworthy mechanisms/channels enforce policy, and where threat analysis attaches"* (`sysml-sec-and-security-viewpoint.md`).
- **Cyber Resiliency Viewpoint** — frames NIST 800-160 Vol. 2 degraded modes, segmentation, redundancy, and reconstitution (`nist-800-160-vol2.md`).
- **Assurance Case Viewpoint** — frames Claims, Arguments, and provenance/scope-qualified Evidence for authorization/certification (`nist-800-160-vol1.md`).

Viewpoints organize concerns and project model facts; they do **not** run adversarial threat enumeration or safety hazard analysis.

## Safety: non-goal with a hook

Safety constantly intersects systems engineering and SysML-Sec (FHA, PSSA, FMEA, STPA-safety, ISO 26262, ARP-4761A, IEC 61508). **Defer safety analysis depth:**
- **In scope:** tag safety integrity levels (`SIL`/`ASIL` in SysML v2 & CycloneDX 2.0 `assetClassification.safetyIntegrityLevels`), model security-vs-safety partitioning trade-offs (e.g., cryptographic compute overhead vs. real-time deadlines in SysML-Sec), model the **STPA Step 2 structural control structure** (roles, control/feedback paths, feedback gaps, process-model separation), and mark SafEP hook points (FHA/PSSA/FMEA/STPA-safety attachment).
- **Out of scope:** performing FHA/PSSA/FMEA, deriving safety requirements, or running STPA Steps 3–4 (identifying Unsafe Control Actions / safety loss scenarios — and STPA-Sec Steps 3–4 stay in `threat-modeler`). Surface the hook and stop.
