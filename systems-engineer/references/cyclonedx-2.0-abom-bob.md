# Deriving System-Oriented CycloneDX 2.0 Artifacts (ABOM + BOB)

**Target specification:** **OWASP CycloneDX 2.0 (ECMA-424)** — the modular *Transparency Exchange Language* (normative schemas under `CycloneDX/specification` `schema/2.0/`).

CycloneDX 2.0 expands far beyond software inventories into a full, machine-readable language for system architecture, expected vs. observed behavior, engineering requirements, use cases, data profiles, controls, threat models, risks, and stakeholder perspectives. Crucially, CycloneDX 2.0 preserves the exact SEP/SecEP boundary natively:

> *"Threat, risk, and privacy analyses are represented in their own models, which reference the blueprint, rather than as blueprint model types."* — `cyclonedx-blueprint-2.0.schema.json`

This skill derives the **system-oriented CycloneDX 2.0 artifacts** directly from **any system input** the user supplies (prose architecture, design documents, diagrams, component lists, SysML v2 / SysML-Sec models, or Capella/Arcadia models):
- **ABOM** (*Architectural Bill of Materials*) → `blueprints[]`
- **BOB** (*Bill of Behaviors*) → `blueprints[].behaviors` (`instances[]` + `graphs[]` using `behavior-taxonomy.schema.json`)
- **System Inventory** → `inventories[]` (hardware, software, firmware, OS, services, ML models, crypto assets, materials)
- **Engineering Context** → `definitions` (`parties`, `businessObjectives`, `useCases`, `requirements`, `dataObjects`) + `profiles` (`dataProfiles`)
- **Engineered Safeguards** → `controls[]` (ONLY architectural/engineered controls already designed/implemented, linked via `implementedBy` & `satisfies`)
- **Stakeholder Viewpoints** → `perspectives[]` (ISO/IEC/IEEE 42010 viewpoints expressed as JSONPath views across 82 predefined domains)

**What this skill omits:** `threats`, `risks`, and `vulnerabilities` (owned by `threat-modeler`, which appends them referencing our `refId`s / BOM-Links).

---

## Critical CycloneDX 1.x → 2.0 Schema Changes

Never emit CycloneDX 1.x shapes when targeting 2.0. Verify these normative 2.0 rules:

1. **Envelope:** Use `"specFormat": "CycloneDX"` and `"specVersion": "2.0"` (replaces `bomFormat`). Include `"serialNumber": "urn:uuid:<lowercase-uuid-v4>"` and `"version": 1`.
2. **Inventories replace top-level `components` and `services`:** Components live inside `inventories[]`, each with `{ "refId", "subject", "components": [...] }`. Services are consolidated into `component` with `"type": "service"` (using `endpoints` and `dataProfiles`).
3. **Unified `refId` referencing:** Use `"refId"` (not `bom-ref`) for every linkable element (`^(?!urn:cdx:)`). Cross-document links use BOM-Link (`urn:cdx:...`); intra-document links use `refId`.
4. **Role-based `parties`:** Every organization, person, system, or persona declares `"roles": [{ "role": "<predefined-role>" }]` plus **exactly one** identity sub-shape (`organization`, `person`, `system`, or `persona`).
5. **Typed `identifiers`:** Component CPEs, PURLs, MPNs, part numbers, serial numbers, etc. live in `identifiers[]`: `{ "party": "<party-refId>", "identities": [{ "scheme": "cpe" | "purl" | "mpn" | ..., "value": "..." }] }`.
6. **Modular top-level sections:** `metadata`, `inventories`, `dependencies`, `compositions`, `controls`, `definitions`, `blueprints`, `profiles`, `perspectives`, `properties`, `externalReferences`, `signatures`.

---

## Step-by-Step Derivation Procedure (System Info → CycloneDX 2.0)

When a user provides system architecture, design specs, prose, diagrams, or a SysML v2 / Capella model, execute these 9 steps deterministically:

### Step 1 — Establish Document Envelope & Metadata (`metadata`)
- Set `$schema`: `"https://cyclonedx.org/schema/2.0/cyclonedx-2.0.schema.json"`, `specFormat`: `"CycloneDX"`, `specVersion`: `"2.0"`, `serialNumber`, `version`.
- Map the current ISO 15288 stage (`lifecycle.md`) to `metadata.lifecycles`:
  - Concept / Architecture / Design → `{ "phase": "design" }`
  - Pre-build / Source / Integration prep → `{ "phase": "pre-build" }`
  - Build / Implementation → `{ "phase": "build" }`
  - Verification / Release → `{ "phase": "post-build" }`
  - Operation / Maintenance → `{ "phase": "operations" }`
  - Disposal / Retirement → `{ "phase": "decommission" }`
- Record `metadata.timestamp` (RFC 3339) and `metadata.authors` (`organizationalContact`).

### Step 2 — Catalog Parties & System Inventory (`definitions.parties`, `inventories[]`, `dependencies[]`)
- Declare organizations, suppliers, operators, maintainers, and external systems in `definitions.parties[]` (each with `refId`, `roles[]`, and exactly one of `organization` / `person` / `system` / `persona`).
- Create an `inventories[]` entry whose `subject` is the L1 system `component` (`type`: `"device"` | `"application"` | `"platform"` | `"service"` | …) and whose `components[]` lists every L2/L3 subsystem, LRU, firmware, OS, library, hardware device, service, ML model, cryptographic asset, and raw material.
- Attach known `identifiers[]` (`cpe`, `purl`, `mpn`, `part-number`, `model-number`, `swid`, `serial-number`), `parties[]` references, and `version` (never guess unknown versions — omit or mark `"unknown"` in `properties`).
- Emit structural/build dependency edges in `dependencies[]`.

### Step 3 — Capture Mission Context, Use Cases, Requirements & Data (`definitions`, `profiles`)
Map NIST SP 800-160 Vol. 1 Problem Context & Requirements Engineering directly into CycloneDX 2.0:
- `definitions.businessObjectives[]` — mission/business objectives (`refId`, `name`, `description`, `criticality`: `minimal|low|moderate|high|critical`, `owner`).
- `definitions.useCases[]` — operational & maintenance use cases (`refId`, `name`, `actors`, `preconditions`, `postconditions`, `mainFlow`, `alternativeFlows`, `exceptions`, `successCriteria`, `requirements`, `businessObjectives`).
- `definitions.requirements[]` — `REQ-###`, `CR-###`, and ingested `SR-###` (`refId`, `id`, `name`, `description`, `type`: **array** of `requirementType` strings e.g. `["security"]` / `["availability", "reliability"]`, `priority`, `status` ∈ `draft|proposed|approved|implemented|verified|...`, `acceptanceCriteria`, `dependencies`, `parent`, `rationale`, `fitCriterion` — structure measurable `fitCriterion` using Mesarovic's `(G, T, R)` split: performance measure `G`, context-dependent reference `T`, and satisfaction predicate `R`).
- `definitions.dataObjects[]` — structured payloads/messages (`refId`, `name`, `profile`, `informationTypes`, `format`: object `{ "mediaType", "url", "comment" }`, `attributes[]`).
- `profiles.dataProfiles[]` — data sensitivity & lifecycle governance (`refId`, `name`, `classification` ∈ `public|internal|confidential|restricted|classified`, `informationTypes` ∈ `telemetry|operational|credentials|authentication|logs|pii|phi|pci|safety|device|communication|...`, `purposes`, `jurisdictions`, `regulations`, `retention`, `ttl`: **integer seconds**, `handling`, `disposal`).

### Step 4 — Derive the ABOM (`blueprints[]`)
Emit one primary `blueprint` (or separate blueprints if distinct abstraction levels/views are explicitly requested) with:
- **`metadata.ordinalVersion`** — **string** matching `^[0-9]+(\.[0-9]+)*$` (e.g., `"1.0"`, never an integer).
- **`modelTypes`** *(required, non-empty)* — pick all applicable predefined values:
  `architecture` | `conceptual` | `logical` | `physical` | `data-flow` | `deployment` | `network` | `behavioral` | `operational` | `process`.
- **`scope`** — `{ "refId", "name", "description", "boundaries": [...], "includedComponents": [...], "excludedComponents": [...] }`.
- **`zones[]`** — trust, physical, network, logical, deployment, compliance, organizational, availability, or data zones (`refId`, `name`, `type`, `parent`, `characteristics[]`, `constraints[]`, `inScope`).
  - *NIST 800-160 tip:* Model separate zones for distinct domains (application, security/TCB, maintenance, carrier, recovery plane) to express **Domain Separation** and **Hierarchical Protection**.
- **`boundaries[]`** — explicit boundaries separating/connecting ≥ 2 `zones` (`refId`, `name`, `type` ∈ `trust|network|physical|data|functional|organizational|process`, `zones: [zoneA, zoneB]`, `crossingRequirements`: `{ authentication[], authorization[], dataValidation, dataTransformation, logging, monitoring, rateLimit, protocols[] }`, `sessionManagement`: `{ accessTokenExpires, accessTokenTtl, idleTimeout, absoluteTimeout, ... }` — timeouts/TTLs are **integer seconds**).
  - *NIST 800-160 tip:* `crossingRequirements` directly captures **Mediated Access** and **Protective Defaults**!
- **`assets[]`** — every architectural node/component/actor-asset in the model. Every asset MUST have `refId` and satisfy **strictly one (`oneOf`)** of the three asset shapes — **do NOT include `type` alongside `componentRef` or `partyRef`**, or it violates `oneOf` exclusivity:
  1. `componentRef` (links to a component in `inventories[]` / `definitions.components[]` — omit `type`)
  2. `partyRef` (links to a party in `definitions.parties[]` — omit `type`)
  3. Inline (`type` ∈ `actor|agent|api|broker|cache|component|container|data|data-store|device|endpoint|function|gateway|infrastructure|interface|model|module|network|process|queue|resource|service|stream|subsystem|system|tool` + `name` — omit `componentRef`/`partyRef`)
  - Attach `zone`, `responsibilities[]`, `interfaces[]` (`name`, `type` ∈ `rest|graphql|grpc|soap|messaging|file|database|cli|gui|api|event|stream`, `protocol`, `dataFormat`, `authentication`, `operations`), `authentication[]`, `authorization[]`, `useCases[]`, `classification` (`criticality`, `safetyIntegrityLevels`, `riskAttributes` ∈ `confidentiality|integrity|availability|authenticity|non-repudiation|accountability|privacy|...`), and `properties[]` (for `se:domain`, `se:level`, `se:fips199:*`, `se:physical`, `se:elementUri`, `se:controlRole` [`controller|controlledProcess|sensor|actuator`], `se:processModelEstimate` [distinct from modeled process state], `nist800160:principle`, `nist800160:resiliencyTechnique`).
- **`dataStores[]` & `dataSets[]`** — explicit persistent stores (`type` ∈ `relational|document|key-value|in-memory|file|object|message-queue|time-series|event-log|cache|...`, `zone`, `dataSets[]`, `authorization[]`) and datasets (`dataProfiles[]`, `dataObjects[]`, `placements[]` with `dataStore`, `encrypted`, `retention`).
- **`flows[]`** — directed runtime exchanges (`refId`, `name`, `source`, `destination`, `type` ∈ `data|control|energy|event|financial|message|physical|process|signal`, `bidirectional`, `synchronous`, `encrypted`, `protocols[]`, `dataProfiles[]`, `dataObjects[]`, `authentication[]`, `authorization[]`, `timing`, `volume`, `sequence`, `properties[]` e.g. `se:phase`, `se:domain`, `se:crossesBoundary`, `se:carrierStack`, `se:sharedMedium`, `se:transferMode`, `se:transferSemantics` [`identityAssumption|explicitTransferBehavior`], `se:controlPathRole` [`controlAction|feedback`], `se:controlLoopId`).
- **`relationships[]`** — static structural/MBSE relationships complementing runtime flows: `{ "ref": "<source>", "composes": [...], "contains": [...], "realizes": [...], "dependsOn": [...], "serves": [...], "aggregates": [...], "associates": [...], "generalizes": [...] }`.
  - *MBSE tip:* Map SysML v2 L1→L2→L3 nesting to `composes`, LA→PA allocation to `realizes`, physical hosting to `contains`, and functional dependencies to `dependsOn`.
- **`actors[]`** — human, external system, or agent actors (`refId`, `party`, `zone`, `permissions[]`, `inScope`).
- **`assumptions[]`** — explicit engineering, trust, transfer, feedback-gap, and environmental assumptions (`refId`, `description`, `topic` ∈ `availability|business|compliance|operational|performance|security|technical`, `relatedAssets[]`, `validity` ∈ `verified|unverified|unknown|invalid`, `impact`, `validationMethod`). Record every `identityAssumption` transfer choice (with time basis) and every control-loop `feedbackGap` here so open-world gaps stay auditable.
- **`useCases[]` & `requirements[]`** — cross-references linking blueprint `assets[]` and `flows[]` to `definitions.useCases` and `definitions.requirements`.

### Step 5 — Derive the BOB (`blueprints[].behaviors`)
The **Bill of Behaviors (BOB)** models *what the system is declared (designed) to do* versus *what it is observed to do at runtime* — crucial for anomaly detection, agentic AI bounds, and NIST 800-160 Vol. 2 degraded-mode / recovery verification.

Populate `blueprints[].behaviors` with two complementary structures:
1. **`instances[]` (`behaviorInstance`):** Atomic security-, safety-, resilience-, hardware-, network-, data-, or AI-relevant behaviors performed by assets:
   - Required: `refId`, `behavior` (valid colon-delimited URN from `behavior-taxonomy.schema.json`, e.g., `hardware:boot:executesSecureBoot`, `security:authentication:authenticatesDevice`, `security:integrity:attestsIntegrity`, `system:resilience:degradesGracefully`, `ai:agent:invokesTool`, `ai:agent:requestsUserApproval`).
   - Recommended: `acknowledgment` (`["declared"]` for design-time architecture; `["observed"]` for runtime telemetry; `["declared", "observed"]` when verified), `trigger` (`startup|shutdown|scheduled|event-driven|user-initiated|api-call|signal|condition-based|continuous|on-demand|unknown`), `actors[]` (who performs it), `targets[]` (what it acts upon).
2. **`graphs[]` (`behaviorGraph`):** Behavioral flows over time mirroring SysML v2 `action def` and `state def`:
   - `kind`: `"activity"` (process/action flow), `"state-machine"` (operational/degraded/fail-secure/recovery modes), or `"mixed"`.
   - `subject`: `refId` of the system or subsystem asset whose behavior is modeled.
   - `acknowledgment`: `["declared"]` (at design time).
   - `ordering`: `"sequential"` (requires `ordinal` on every node), `"parallel"`, or `"unordered"` (omit when explicit `transitions[]` define execution order).
   - `nodes[]`: `refId`, `kind` ∈ `initial|activity|state|event|gateway|final`, `name`, `description`:
     - Activity nodes MUST specify **exactly one** of `behavior` (taxonomy URN), `ref` (reference to a `behaviorInstance`), or `graph` (nested `behaviorGraph`).
     - State nodes can attach `onEntry`, `doActivity`, `onExit` (each referencing a `behaviorInstance` `refId`).
     - Gateway nodes set `gatewayKind` ∈ `exclusive|inclusive|parallel|complex`.
     - Event nodes set `eventType` (from `trigger` enum).
   - `transitions[]`: `refId`, `source`, `target`, `name`, `description`, `trigger` (**must** use the predefined `trigger` enum: `startup|shutdown|scheduled|event-driven|user-initiated|api-call|signal|condition-based|continuous|on-demand|unknown`; put domain event details in `name`/`description`/`guard`), `guard`, `effect`, `default`.

#### Behavior Taxonomy Domains (`behavior-taxonomy.schema.json`)
Always pick real hierarchical URNs (`domain`, `domain:category`, or `domain:category:behavior`) from the 12 official domains:
- `ai` (`agent`, `explainability`, `fairness`, `generative`, `inference`, `management`, `quality`, `robustness`, `training`)
- `application` (`codeExecution`, `configuration`, `controlFlow`, `dependencyManagement`, `externalIntegration`, `observability`, `requestHandling`, `responseGeneration`, `stateManagement`)
- `data` (`encoding`, `ingestion`, `output`, `parsing`, `query`, `storage`, `transformation`)
- `evasion` (`analysisResistance`, `antiSecurity`, `indirection`, `obfuscation`) *(primarily for `observed` anomaly/runtime analysis)*
- `file` (`directory`, `disk`, `operations`)
- `gui` (`display`, `session`, `window`)
- `hardware` (`actuator`, `boot`, `firmware`, `memory`, `peripheral`, `physicalSecurity`, `security`, `sensor`, `sideChannelDefense`)
- `network` (`connection`, `discovery`, `protocol`, `remoteInteraction`, `routing`, `trafficControl`, `transmission`)
- `privacy` (`collection`, `deletion`, `inference`, `minimization`, `privacyEnhancement`, `retention`, `sharing`, `subjectRights`, `transparency`)
- `safety` (`autonomousBehavior`, `contentSafety`, `harmPrevention`, `hazardManagement`, `humanInteraction`, `operationalSafety`)
- `security` (`auditing`, `authentication`, `authorization`, `cryptography`, `errorHandling`, `inputHandling`, `integrity`, `outputHandling`, `session`, `threatResponse`)
- `system` (`configuration`, `informationGathering`, `kernelInteraction`, `lifecycle`, `operationalState`, `persistence`, `processControl`, `resilience`, `resourceManagement`, `serviceControl`, `synchronization`, `timing`, `userManagement`)

### Step 6 — Emit Engineered Architectural Controls (`controls[]`)
Record ONLY controls that are **already engineered into the architecture/design** (e.g., NIST 800-160 Vol. 1/2 safeguards, SysML-Sec `@SecurityMechanism` elements, boundary guards, secure boot):
- `refId`, `name`, `description`, `category` (`preventive|detective|corrective|compensating|deterrent|recovery`), `status` (`planned|in-progress|implemented|verified`), `appliesTo[]` (protected assets/zones/boundaries), `implementedBy[]` (implementing components/assets), `satisfies[]` (requirement `refId`s), `properties[]` (NIST 800-160 Vol. 1 principle & Vol. 2 technique tags).
- **Boundary rule:** Do NOT invent speculative threat-mitigation recommendations here (`status: "recommended"` derived from unrun threat modeling belongs to `threat-modeler`).

### Step 7 — Project ISO 42010 Viewpoints as CycloneDX 2.0 `perspectives[]`
Every MBSE viewpoint (`mbse-method-pillar.md`) can be exported as a CycloneDX 2.0 `perspective` (`refId`, `name`, `description`, `domains[]` from the 82 predefined domains, `mappings[]` with JSONPath `expression`, `nativeName`, `nativeDescription`, `relevance`: `required|recommended|optional|informative`, `rationale`). Recommended default perspectives for systems engineering:
1. **Systems & Architecture Viewpoint** (`domains`: `["embedded-systems", "interoperability", "reliability"]` or custom `{ "name": "systems-engineering" }`).
2. **Threat-Modeling Intake Viewpoint** (`domains`: `["threat-modeling", "cyber-security"]`) — highlights `$.blueprints[*].zones`, `$.blueprints[*].boundaries`, `$.blueprints[*].assets`, `$.blueprints[*].flows`, `$.blueprints[*].behaviors`, `$.inventories[*].components[*].identifiers`.
3. **Cyber Resiliency Viewpoint (NIST 800-160 Vol. 2)** (`domains`: `["resilience", "operational-security"]`) — highlights degraded-mode `behaviorGraph`s, redundant assets, segmented recovery zones, and `CR-###` requirements.
4. **Control-Structure Viewpoint (STPA Step 2 Structural Hook)** (`domains`: `["operational-security", "functional-safety"]`) — projects control-role assets (`se:controlRole`, `se:processModelEstimate`), control-action vs. feedback flows (`se:controlPathRole`, `se:controlLoopId`), and open-loop `feedbackGap` / transfer `assumptions[]` for downstream STPA-Sec (`threat-modeler`) or STPA-Safety (`SafEP`).

### Step 8 — Handle Incomplete Inputs Honestly
When deriving an ABOM/BOB from incomplete prose or early-concept design docs:
- Populate every known element cleanly; never fabricate CPEs, exact firmware versions, crypto suites, or authentication methods.
- Record open architectural unknowns, identity-transfer assumptions, and control-loop feedback gaps explicitly in `blueprints[].assumptions[]` with `"validity": "unverified"` (or `"unknown"`) and flag missing items in a concise "Derivation Gaps" note to the user.

### Step 9 — Validate Before Emitting (Tier 1 Schema + Tier 2 Structural Integrity)
Verify before returning JSON:
1. Valid JSON; `specFormat == "CycloneDX"`, `specVersion == "2.0"`.
2. Every `refId` is globally unique in the document and does not start with `urn:cdx:`.
3. Every `ref` / `source` / `destination` / `zone` / `zones[]` / `componentRef` / `partyRef` / `appliesTo` / `implementedBy` / `satisfies` / `actors` / `targets` resolves to an existing `refId` in the document.
4. Schema strictness checks:
   - `boundary.zones` has `>= 2` unique zone `refId`s;
   - `asset` matches strictly one `oneOf` branch (`componentRef` OR `partyRef` OR inline `type`+`name`, never `type` alongside `componentRef`/`partyRef`);
   - `behaviorGraph` `activity` node has strictly one of `behavior`, `ref`, or `graph`;
   - `transition.trigger` uses the predefined `trigger` enum;
   - `requirement.type` is an array; `dataObject.format` is an object; `ordinalVersion` is a dot-numeric string; `ttl`/`idleTimeout`/`absoluteTimeout` are integer seconds;
   - `party` has strictly one of `organization`, `person`, `system`, or `persona`.
5. No `threats`, `risks`, or `vulnerabilities` arrays populated unless explicitly ingesting `threat-modeler` outputs.

*(Remember the Three-Tier Verification Stack in `mbse-method-pillar.md`: passing Step 9 validates Tier 1 schema and Tier 2 structural integrity — it does **not** verify behavioral correctness or requirement satisfaction, which requires Tier 3 evaluation.)*

---

## SysML v2 ↔ CycloneDX 2.0 Deterministic Mapping Table

| SysML v2 / SysML-Sec Element | CycloneDX 2.0 Target |
|---|---|
| Top L1 `part def` / `part` | `inventories[0].subject` + `blueprints[0].scope` |
| L2/L3 `part` (`Structure.Physical`) + `@SupplyChain` | `inventories[0].components[]` + `blueprints[].assets[]` (`componentRef`) |
| External actor `part` | `definitions.parties[]` + `blueprints[].actors[]` (and/or `assets[]` with `partyRef`) |
| State-holding `part` / buffer / DB | `blueprints[].dataStores[]` + `blueprints[].assets[]` (`type: "data-store"`) |
| `item def` / payload with sensitivity | `definitions.dataObjects[]` + `profiles.dataProfiles[]` + `blueprints[].dataSets[]` |
| `@TrustZone` / PA deployment node / domain group | `blueprints[].zones[]` |
| `@TrustBoundary` / `@BoundaryDelegation` (`mediatedTransformation`) | `blueprints[].boundaries[]` + `crossingRequirements` + `sessionManagement` |
| `flow` / `connection` / `@SecurityChannel` / `@CarrierStack` / `@SharedMedium` / `@ExchangeTransfer` | `blueprints[].flows[]` (`protocols`, `encrypted`, `authentication`, `authorization`, `dataObjects`, `properties["se:sharedMedium" | "se:transferMode" | "se:transferSemantics"]`) + `assumptions[]` (for `identityAssumption`) |
| `@ControlRole` / `@ControlPath` / `ControlLoopStructure` / `ProcessModelCorrespondence` | `assets[].properties["se:controlRole" | "se:processModelEstimate"]` + `flows[].properties["se:controlPathRole" | "se:controlLoopId"]` + `assumptions[]` (for `feedbackGap`) + Control-Structure `perspectives[]` |
| Nested `part` composition / `allocate` (LA→PA) / dependency | `blueprints[].relationships[]` (`composes`, `realizes`, `contains`, `dependsOn`) |
| `action def` / `FN-###` | `blueprints[].behaviors.instances[]` + `graphs[]` (`kind: "activity"`) |
| `state def` (operational + degraded + recovery + fail-secure) | `blueprints[].behaviors.graphs[]` (`kind: "state-machine"`) |
| `@SecurityMechanism` (NIST 800-160 Vol. 1/2) | `controls[]` (`implementedBy`, `appliesTo`, `satisfies`) |
| `requirement` (`REQ-###`, `CR-###`, ingested `SR-###`) + `@AcceptanceCriterionSpec` `(G, T, R)` | `definitions.requirements[]` (`fitCriterion`, `acceptanceCriteria`) + `blueprints[].requirements[]` |
| Operational `use case` / mission objective | `definitions.businessObjectives[]` + `definitions.useCases[]` + `blueprints[].useCases[]` |
| `viewpoint def` (ISO 42010) | `perspectives[]` |

See `assets/cyclonedx-2.0-abom-bob-example.json` for a complete, schema-validated CycloneDX 2.0 ABOM + BOB derived directly from `assets/worked-telemetry-gateway.sysml`.
