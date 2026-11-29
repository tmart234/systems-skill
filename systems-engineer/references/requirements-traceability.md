# Requirements Engineering, Traceability, and V&V

> *"Security requirements, a subset of system requirements, help to protect the mission."* — NIST SP 800-160 Vol. 1

This skill **authors, structures, and traces** stakeholder and system requirements (including engineering security objectives and cyber-resiliency requirements) and **ingests** threat-derived security requirements (`SR-###`) from `threat-modeler`, wiring every requirement into SysML v2, Polarion, CycloneDX 2.0 `definitions.requirements`, the V&V matrix, and the Assurance Case.

## Stakeholder → System Requirements Flow (NIST SP 800-160 Vol. 1)

Capture all **six stakeholder inputs** before writing system requirements so protection needs trace to mission loss rather than arbitrary control checklists (`nist-800-160-vol1.md`):

1. **Mission and Business Needs** — what capabilities must succeed (`definitions.businessObjectives`).
2. **Asset Protection Needs** — assets across the 6 classes, loss-control objectives (Prevention vs. Limitation).
3. **Life Cycle Concepts** — operational, maintenance, update, degraded, and disposal concepts (`Variants`).
4. **Constraints** — regulatory, contractual, SWaP (size/weight/power), safety, latency, and cost limits.
5. **Risk Tolerance and Loss** — MTLS + ASARP thresholds, owner-stated FIPS-199 five-axis categorization, maximum tolerable outage/degradation.
6. **Concerns** — stakeholder security, safety, privacy, and resilience concerns (`concern def` / ISO 42010).

These six inputs produce **Stakeholder Requirements** (containing **Stakeholder Security Requirements**), which derive **System Requirements** (containing **System Security Requirements** and **Cyber Resiliency Requirements**), which are realized in the **System**.

### Verification vs. Validation (both loops required)
- **Verification** (*System → System Requirements*): **"Was the system built correctly?"** — objective proof that realized elements meet `REQ-###`, `SR-###`, and `CR-###` (`verify` links + V&V matrix `VC-###`).
- **Validation** (*System → Stakeholder Requirements*): **"Was the correct system built?"** — confirmation in realistic operational/adversarial scenarios that the system actually protects the mission and satisfies stakeholder needs.

## Requirement & Function ID Conventions

| Prefix | Canonical Owner | Meaning | CycloneDX 2.0 `requirement.type` |
|---|---|---|---|
| **REQ-###** | `systems-engineer` | SE-native requirement (functional, performance, interface, stakeholder/system security objective) | `functional`, `non-functional`, `system`, `performance`, `security`, … |
| **CR-###** | `systems-engineer` | Cyber resiliency requirement (NIST SP 800-160 Vol. 2: degraded modes, segmentation, reconstitution, integrity) | `availability`, `reliability`, `security` (+ `nist800160:resiliencyTechnique` property) |
| **FN-###** | `systems-engineer` | System function (`action def`) constrained by requirements | `blueprints[].behaviors` (`behaviorInstance` / `behaviorGraph`) |
| **SR-###** | `threat-modeler` (canonical) | Threat-derived security requirement; ingested verbatim here as a SysML v2 `requirement` | `security` (linked to `controls[].satisfies`) |
| **VC-###** | `systems-engineer` (or `threat-modeler` clause) | Verification case (`verification def` / V&V matrix row) | `acceptanceCriteria` / Assurance Case evidence |

Full shared ID table lives in `handoff.md`. Never re-mint `AS#`, `ASM#`, `T#`, `V#`, `PR#`, or `SR-###` — adopt `threat-modeler`'s IDs verbatim.

## SysML v2 Traceability Relations

Author all four relationships as the model grows — never retroactively:

- **`satisfy`** — a design element (`part`, `@SecurityMechanism`, `@SecurityChannel`, `action`, `state`) satisfies a `requirement`. Maps to CycloneDX 2.0 `controls[].satisfies` and `component.requirementAssertions[]`.
- **`derive`** — a lower-level requirement is derived from a higher one (Stakeholder → System `REQ-###`, or `SR-###` → derived `REQ-###` / `CR-###`). Maps to CycloneDX 2.0 `requirement.parent` / `requirement.dependencies[]`.
- **`refine`** — a requirement or function refines another across decomposition levels (`L1 → L2 → L3`, mirroring `decomposition.md`).
- **`verify`** — a `verification def` / verification case (`VC-###`) verifies a requirement, producing objective evidence for the **Assurance Case** (`nist-800-160-vol1.md`).

## Polarion Ingest / Export

See `tooling.md` for toolchain mechanics. Contract:
- **Export:** `REQ-###`, `CR-###`, and ingested `SR-###` become Polarion work items; `satisfy`/`derive`/`refine`/`verify` become Polarion links keyed by stable **element URIs** (`handoff.md`).
- **Import:** Polarion requirement items become `requirement` usages in `Requirements`, preserving their work-item ID.

## The Verification Seam (Parseable `SR-###` Verification Clause)

`threat-modeler`'s `SR-###` rows name verification activities (tests, formal proofs, audit checks, recovery drills). Because `systems-engineer` owns the V-side of the V-model and the Assurance Case, those activities plug directly into the V&V matrix **without re-typing** when emitted in this parseable JSON shape (mirrored in `handoff.md` and `assets/threat-modeler-pointer.md`):

```json
{
  "id": "SR-014",
  "threat_refs": ["T-007"],
  "verification": {
    "method": "test",            // test | analysis | inspection | demonstration | audit
    "activity_id": "VC-014",     // becomes a SysML v2 verification def + V&V matrix row
    "activity": "Run TLS 1.3 downgrade and unauthenticated-peer rejection test against carrier edge",
    "evidence": "Automated protocol test report + packet capture",
    "level": "L3"                // L1 | L2 | L3 decomposition level
  }
}
```

On ingest, each `verification` block becomes:
1. A SysML v2 `verification def` (`VC-###`) wired to `SR-###` via `verify`;
2. A **V&V matrix row** keyed by `activity_id` at the stated `level`;
3. An **Assurance Case** evidence slot (`AssuranceEvidence` in `AssuranceCase`) awaiting objective closure artifact;
4. A CycloneDX 2.0 `definitions.requirements[].acceptanceCriteria` entry.

`method` covers the four classic SE verification methods (`test`, `analysis`, `inspection`, `demonstration` — with `analysis` encompassing SysML-Sec ProVerif/UPPAAL formal proofs) plus `audit` for process/compliance checks. If an incoming `SR-###` lacks a structured verification clause, ingest the requirement and flag it as **unparseable — needs structured clause** rather than guessing.
