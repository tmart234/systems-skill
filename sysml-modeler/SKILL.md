---
name: sysml-modeler
description: >-
  Model-based systems engineering (MBSE) in SysML v2. Use this skill to build,
  decompose, or describe a system model: SysML v2 / KerML structure-behavior-
  requirement models, multi-level (L1/L2/L3) architecture decomposition,
  requirements traceability (satisfy/derive/refine/verify, Polarion), the
  security viewpoint scaffold (RAAML), and deriving a DFD / information-pathway
  view from an IBD/LAB. Fires on "model this", "build a SysML model", "decompose
  this architecture", "system model", "requirements trace", "security viewpoint
  of an existing model", "derive a DFD". This skill DESCRIBES and TAGS the
  system; it does NOT reason about attacks. It does NOT fire on "what can go
  wrong", "enumerate threats", "score the risk", or "recommend controls" — those
  belong to the threat-modeler skill. Hand-off: when a request needs threat
  enumeration or risk analysis, this skill produces the normalized system model
  (the "Q1") and defers to threat-modeler; threat-modeler invokes this skill
  when a system must be modeled before it can be analyzed.
---

# sysml-modeler

MBSE in SysML v2. This skill owns the **system model** — the shared source of
truth that a security analysis reads from and writes requirements back into. It
is the **SEP** (Systems Engineering Process) half of a deliberate split with the
external **threat-modeler** skill (the **SecEP**), following Hintze's three-V
framing of parallel-but-interacting V-model processes.

## The one rule that makes this split work

> **This skill describes and tags. The threat-modeler reasons and attacks.**

MBSE security content is **structural and hook-level only**: *where* security
attaches to the model, what a security requirement looks like as a model
element, what the security viewpoint contains. **The moment the work would
enumerate a threat, score a risk, or pick a mitigation, stop and invoke
threat-modeler.** That single discipline keeps the two skills from becoming two
mediocre threat modelers. Restated for calibration: be *excellent at the
security-relevant description, silent on threat enumeration.* The phrase "what
can go wrong" is threat-modeler's load-bearing trigger — never answer it here.

## Three-V framing (where this skill sits)

| Process | Owner | This skill's relationship |
|---|---|---|
| **SEP** — system engineering, the model | **this skill** | owns it |
| **SecEP** — security engineering | threat-modeler | reads the model, writes SR-### back |
| **SafEP** — safety engineering | (hook only) | this skill knows *where* safety attaches; defers depth — see below |

This skill owns the model; SafEP and SecEP are **hooks** into it. See
`references/lifecycle.md` for where each hook attaches across ISO 15288 phases
and ISO 42010 viewpoints.

## Ownership split (describe/tag vs reason/attack)

| Concept | This skill — describe / tag | threat-modeler — reason / attack |
|---|---|---|
| Functional / logical / physical architecture (BDD, IBD, allocation) | authors it | derives a DFD from the IBD; never authors architecture |
| Requirements as traceable elements (satisfy/derive/refine/verify, Polarion) | manages + traces; ingests SR-### content as elements | authors SR-### *content* |
| Multi-level decomposition (L1/L2/L3) | owns the decomposition heuristic | per-level threat scenarios; `refine` links cross-reference |
| Replaceable unit / LRU / assembly / segment | owns the decomposition heuristic | one-paragraph fallback, points here |
| Operational modes / phases, configuration snapshots | models them | consumes phase as a severity/attack-surface dimension |
| Four domains (application/security/maintenance/carrier) | tags elements per domain | flags domain-confusion anti-pattern; reasons per-domain |
| Carrier interface | models the protocol stack per channel | enumerates per-layer attacks |
| Supply chain | catalogs artifacts + suppliers + CPEs | CPE→CVE→threat chains; supplier-as-actor persona |
| Impact **categorization** vs **risk** | carries owner-stated FIPS-199 five-axis levels | derives analyst risk rating (AV/PR/AC) from them |
| Physical characteristics | tags electrical/EM/acoustic/optical | enumerates physical attacks from the tags |
| Security viewpoint (RAAML profile, asset/threat/vuln stereotypes) | sets up scaffold; populates **structural** half | populates the **analytical** half |
| STRIDE / LINDDUN / STPA, CAPEC→CWE→ATT&CK→D3FEND | — | owns it |
| Risk rating, mitigations, crypto suites, attack trees/paths | — | owns it |
| DFD authoring, Four Question Framework | derives the information-pathway view it ingests | owns the analysis |

Note the **categorization vs risk** row: categorization is an *owner-stated
property* of an asset (this skill); risk is an *analyst-derived
likelihood×impact* (threat-modeler). The split clarifies a confusion that lived
in the single skill.

## Triggering tiebreak

The fuzzy middle — "model the security architecture of X", "review my system
architecture", "secure architecture", "security viewpoint" — could grab either
skill. Resolve mechanically by **deliverable**:

- Deliverable is a **system model / architecture / traceability** → **this skill**.
- Deliverable is a **threat enumeration / risk analysis** → **threat-modeler**.
- **"Security viewpoint of an existing model"** → this skill scaffolds the
  viewpoint and populates the structural half, then hands analysis to threat-modeler.
- Anything phrased as **"what can go wrong"** → threat-modeler. Do not answer here.

## The handoff contract (the real coupling)

The two skills are independent folders and cannot import each other, so coupling
happens through a **serialized artifact, not shared prose**. This skill emits a
SPECTRA-style structured **Q1 ("system BOM")** — the `system` block of the
TM-BOM: `system`, `assets[]`, `flows`, trust boundaries, scope enums.
threat-modeler **consumes** it to populate its analytical sections rather than
re-deriving the architecture. The return path is a **loop, not a pipe**:
threat-modeler emits **SR-###** requirements + threat IDs, and this skill
ingests them as requirement elements and wires satisfy/verify traceability.

Full mapping, mission-phase fan-out convention, and the **shared ID conventions
(canonical home: threat-modeler)** live in `references/handoff.md`. The
serialization schema and a worked example are in `assets/`.

## Safety is a non-goal (hook only)

This skill knows *where* SafEP attaches (FHA/PSSA/FMEA hook points, RAAML safety
profiles exist) but **defers safety depth**, exactly as it defers security
depth. STPA — including STPA-Sec — stays in threat-modeler. Do not grow a safety
analysis here; surface the hook and stop.

## References

- `references/sysml-v2.md` — SysML v2.0 + KerML 1.0 textual notation, model organization, BDD/IBD intent, Arcadia alignment.
- `references/lifecycle.md` — multi-V (SEP/SafEP/SecEP), ISO 15288 phases, ISO 42010 viewpoints, hook points.
- `references/decomposition.md` — L1/L2/L3 + replaceable-unit/LRU/assembly/segment heuristics, cross-level `refine`.
- `references/requirements-traceability.md` — requirement types, satisfy/derive/refine/verify, Polarion, the verification seam.
- `references/domains-and-pathways.md` — four domains, carrier interfaces, information-pathways view, **DFD extraction**.
- `references/security-viewpoint.md` — RAAML 1.1-beta profile setup, structural-half population, the hard-stop boundary.
- `references/supply-chain.md` — BOM/SBOM/CPE artifact + supplier catalog.
- `references/tooling.md` — SysML v2 textual + API, XMI, Cameo, Capella, Polarion ingest/export.
- `references/handoff.md` — the interchange contract, both directions, shared ID conventions.

Assets: `assets/raaml-profile-stub.sysml`, `assets/interchange-schema.json`,
`assets/interchange-example.json`, `assets/threat-modeler-pointer.md`.
