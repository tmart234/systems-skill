# Supply Chain Cataloging (CycloneDX 2.0 Inventories & Multi-BOM)

This skill **catalogs** supply-chain facts as structured model elements and emits them into **CycloneDX 2.0 `inventories[]`** (covering SBOM, HBOM, CBOM, AI/ML-BOM, SaaSBOM, and raw-material provenance). It supports NIST SP 800-160 Vol. 1's **Commensurate Trustworthiness** and **Substantiated Integrity** (Vol. 2: *Provenance Tracking*) by maintaining accurate, versioned component inventories.

**Boundary rule:** This skill catalogs artifacts, suppliers, identifiers, cryptography inventories, and provenance facts. It **does not** run `CPE → CVE → threat` chaining, score supplier trustworthiness adversarially, or build supplier-as-actor threat personas — those belong to `threat-modeler`.

## What to Catalog (Attach at L3 Replaceable Units / LRUs)

Attach supply-chain metadata (`@SupplyChain` in SysML v2) to every L3 leaf `part` (`decomposition.md`):

| Fact | SysML v2 Element | CycloneDX 2.0 Target |
|---|---|---|
| **Component & Type** | `part` with artifact kind | `inventories[].components[]` (`type` ∈ `application`, `framework`, `library`, `container`, `platform`, `operating-system`, `device`, `device-driver`, `firmware`, `file`, `machine-learning-model`, `data`, `cryptographic-asset`, `material`, `service`) |
| **Supplier / Manufacturer** | `@SupplyChain.supplier` | `definitions.parties[]` (`roles: [{ "role": "manufacturer" | "supplier" }]` + `organization`) referenced by `component.parties[]` |
| **Identifiers (CPE / PURL / MPN / SWID)** | `@SupplyChain.cpe` / `purl` / `partNumber` | `component.identifiers[]`: `{ "party": "<asserter-refId>", "identities": [{ "scheme": "cpe" | "purl" | "mpn" | "part-number" | "model-number" | "swid" | ..., "value": "..." }] }` |
| **Exact Version** | `@SupplyChain.version` | `component.version` (exact resolved version, or omit + record `"unknown"` in `properties` — **never guess**) |
| **Provenance & Origins** | `@SupplyChain.provenance` | `component.origins[]`, `component.pedigree`, `component.certifications[]`, `component.hashes[]`, `component.evidence` |
| **Cryptographic Assets (CBOM)** | Crypto primitives/keys in `SecurityDesign` | `component` (`type: "cryptographic-asset"`, `cryptoProperties`, `agility` for post-quantum migration planning) |
| **AI / ML Models (ML-BOM)** | AI model `part` + datasets | `component` (`type: "machine-learning-model"`, `modelProperties`) + `blueprints[].behaviors` (`ai:*` taxonomy for agentic systems) |
| **Hardware & Raw Materials (HBOM)** | Physical boards, silicon, enclosures | `component` (`type: "device"` / `"material"`, `deviceType`, `boardLocation`, `materialForm`, `quantity`, `leadTime`, `origins`) |

## Multi-BOM Unification in CycloneDX 2.0

Because CycloneDX 2.0 consolidates software, hardware, firmware, services (`type: "service"`), cryptographic assets, ML models, and materials into one unified `inventories[]` model linked to `blueprints[]` (ABOM) via `asset.componentRef`:
- **SBOM / HBOM / CBOM / ML-BOM / SaaSBOM** are not separate silos — they live together in `inventories[]`, and every inventory component can be positioned inside its architectural `zone`, wired by `flows[]`, and governed by `behaviors` (BOB).
- When `threat-modeler` consumes the CycloneDX 2.0 document, it can immediately run `CPE/PURL → CVE` vulnerability correlation, PQC migration risk scoring, and supply-chain threat analysis directly against the exact architectural assets (`asset.componentRef`) without rediscovering the inventory.

## Accuracy Discipline

An un-versioned or guessed CPE/PURL produces false CVE chains downstream. Follow two strict rules:
1. **Never fabricate versions or identifiers.** When a version, supplier, or CPE is unknown at architecture/design time (`metadata.lifecycles: [{ "phase": "design" }]`), record `"se:versionStatus": "unknown"` (or legacy `"version": "unknown"`) and log an open assumption in `blueprints[].assumptions[]`.
2. **Attribute every identity claim.** CycloneDX 2.0 `identifiers[]` explicitly names the asserting `party` — keep supplier-declared identifiers distinct from build-verified or independent-audit identifiers.
