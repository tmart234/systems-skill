# Supply chain (catalog and tag)

This skill **catalogs** supply-chain facts as model elements: artifacts,
suppliers, and component identifiers. It **does not chain** them to
vulnerabilities or model suppliers as adversaries — CPE→CVE→threat chaining and
the supplier-as-actor persona are threat-modeler's (`SKILL.md` ownership table).
Catalog the facts; hand them over for analysis.

## What to catalog

Attach to the relevant `part` (typically L3 replaceable units / LRUs from
`decomposition.md`):

| Fact | Model element | Notes |
|---|---|---|
| **Artifact** | `item`/`part` with an artifact attribute | the deliverable: firmware image, library, board, OS |
| **Supplier** | a `part`/actor + supplier attribute | who provides it; one supplier per replaceable unit ideally |
| **CPE** | attribute on the artifact | Common Platform Enumeration identifier (`cpe:2.3:...`) |
| **Version / part number** | attribute | exact version is what makes a CPE actionable downstream |
| **Provenance** | attribute | origin, build source, signing status (a fact, not a judgment) |

## BOM / SBOM

- A **BOM** is the structural decomposition with supplier/part-number attributes —
  it falls out of the `decomposition.md` tree once units are tagged.
- An **SBOM** (software bill of materials) is the software-artifact subset with
  CPEs and versions. Emit it from the catalog (e.g. CycloneDX/SPDX fields map
  from the artifact attributes).
- The supply-chain catalog feeds the Q1 (`handoff.md`): artifacts and CPEs ride
  along on the corresponding `assets[]`/components so threat-modeler can run
  CPE→CVE without re-discovering the inventory.

## The boundary

- **In scope:** identify the artifact, name the supplier, record the CPE/version,
  note signing/provenance status, emit the SBOM.
- **Out of scope:** look up CVEs for a CPE, rate a supplier's trustworthiness,
  build a supplier-as-actor persona, reason about a compromised-update attack.
  Those are threat-modeler's. Provide the inventory; stop at the catalog.

A complete, accurately-versioned catalog is the most valuable thing this skill
can hand the analysis — an un-versioned or guessed CPE produces a useless
CVE chain downstream. When a version is unknown, record it as **unknown**, not a
guess.
