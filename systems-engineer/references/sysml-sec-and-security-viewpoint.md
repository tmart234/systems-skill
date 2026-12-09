# SysML-Sec & Security Viewpoint (SysML v2 + RAAML + Threat-Modeling Seam)

This reference governs how `systems-engineer` generates **SysML v2 models built specifically for security engineering, SysML-Sec workflows, and downstream threat modeling**.

It unites three complementary standards in one canonical SysML v2 representation (`assets/sysml-sec-v2-library.sysml`):
1. **SysML-Sec (Apvrille & Roudier, ported natively to SysML v2)** — security requirements, HW/SW partitioning & security-vs-safety Design Space Exploration (DSE), architectural security mechanisms, multi-pattern security channels, and formal verification readiness (ProVerif / UPPAAL / TTool).
2. **NIST SP 800-160 Vol. 1 & 2** — Trustworthy Secure Design principle tags, Cyber Resiliency technique tags, Asset/Loss protection needs, and GSN-aligned Assurance Cases.
3. **RAAML 1.0 / 1.1-beta** — standardized structural security viewpoint (`Item`, `Asset`, `Loss`, `Impact`) plus empty analytical scaffolds (`Threat`, `ThreatActor`, `Vulnerability`, `Weakness`) that `threat-modeler` populates.

---

## 1. SysML-Sec in SysML v2 — Four Engineering Stages

Traditional SysML-Sec extended SysML v1 / UML diagrams (implemented in TTool/DIPLODOCUS) across iterative embedded-system co-design stages. In **SysML v2**, those extensions become clean, first-class `metadata def`, `requirement def`, `part def`, `interface def`, `action def`, and `state def` constructs without UML profile fragility.

### Stage A — Security Analysis & Asset Framing (Problem Context)
What `systems-engineer` authors here:
- **Protected Assets (`@SecurityAsset` / RAAML `Asset`):** Tagged with canonical `AS#` ID, NIST 800-160 asset class, four-domain tag (`application`/`security`/`maintenance`/`carrier`), owner-stated FIPS-199 five-axis categorization (`C/I/A/Authenticity/NonRepudiation`), and safety integrity level (`SIL`/`ASIL`) where applicable.
- **Stakeholder Losses & Protection Needs (`@StatedLoss` / RAAML `Loss`):** Stakeholder-relevant harm statements and loss-control objectives (`lossPrevention` vs. `lossLimitation`).
- **Security & Resiliency Objectives / Requirements:** Stakeholder and system security objectives (`REQ-###`, `CR-###`, and ingested `SR-###`) typed with SysML-Sec security property kinds (`confidentiality`, `integrity`, `availability`, `authenticity`, `freshness`, `nonRepudiation`, `isolation`, `resilience`).
- **Attack Surface & Trust-Zone Framing:** Entry points, trust zones (`@TrustZone`), trust boundaries (`@TrustBoundary`), carrier protocol stacks (`@CarrierStack`), and physical surfaces (`@PhysicalSurface`: electrical, EM, acoustic, optical).
- **Attack / Threat Scaffolding (Boundary Rule):** Define the typed `AttackScaffold` / `ThreatScaffold` / `ThreatActorScaffold` / `VulnerabilityScaffold` / `WeaknessScaffold` shapes and relationship hooks (`threatens`, `exploits`, `mitigates`), but **leave instances empty** on first pass. `threat-modeler` owns threat enumeration and attack-graph construction; when `threat-modeler` returns `T#` / `V#` / `SR-###` outputs, ingest them cleanly as traced back-references and requirement usages.

### Stage B — HW/SW Partitioning & Security-vs-Safety DSE
A signature strength of SysML-Sec is modeling **hardware/software partitioning** early, because adding cryptographic or monitoring mechanisms can degrade latency, bus bandwidth, or real-time safety deadlines:
- **Functional Model (`Behavior`):** Express system functions (`FN-###`) and security functions (e.g., `VerifyFirmwareSignature`, `EncryptTelemetryBatch`, `EnforceBoundaryPolicy`) as `action def` usages with compute/memory/timing attributes.
- **Candidate Execution Architecture (`Structure.Physical`):** Model hardware execution nodes (`@ExecutionNode`: MCU/CPU, HSM/SecureElement, TEE, FPGA, SharedBus, DedicatedBus, Memory, RadioModem) with isolation class (`physical`, `hardwareEnforced`, `virtualized`, `softwareOnly`) and trust tier.
- **Explicit `allocate` Mapping:** Bind functional `action`s and logical `part`s onto physical nodes (`allocate relayService to mainMcu; allocate keyVault to hsmModule;`).
- **Security-vs-Safety Trade-off Calculations (`calc def`):** Model latency/CPU/memory budgets (NIST 800-160 **Loss Margins**) so adding TLS/signing/attestation can be checked quantitatively against safety/mission deadlines before hardware freeze.

### Stage C — Security Mechanism & Multi-Pattern Security Channel Design
In the **Solution Context**, `systems-engineer` models concrete architectural safeguards derived from NIST SP 800-160 Vol. 1 & 2 principles and ingested `SR-###` requirements:
- **Security Mechanisms (`@SecurityMechanism`):** Explicit architectural parts or behaviors (e.g., Secure Bootloader, mTLS Termination Engine, Reference Monitor / Policy Guard, Hardware Root of Trust, Watchdog / Anomaly Detector, Immutable Audit Logger) tagged with:
  - `mechanismKind` (`preventive`, `detective`, `corrective`, `compensating`, `deterrent`, `recovery`)
  - `nistVol1Principles` (from the 30 Principles for Trustworthy Secure Design)
  - `nistVol2Techniques` (from the 14 Cyber Resiliency Techniques)
  - `satisfies` links to `REQ-###` / `SR-###` / `CR-###`
- **Multi-Pattern Security Channels (`@SecurityChannel`):** Following modern SysML-Sec channel modeling, annotate communication `interface def` / `connection` / `flow` elements with **fine-grained, per-direction (read/write) security properties** and cryptographic/protocol parameters so a single physical carrier can carry multiple distinct security patterns cleanly:
  - `confidentialityMode` (`none`, `transportEncrypted`, `payloadEncrypted`, `endToEndEncrypted`)
  - `authenticityMode` (`none`, `mac`, `digitalSignature`, `mutualAuthCert`, `psk`)
  - `freshnessMode` (`none`, `nonce`, `sequenceNumber`, `timestampWindow`, `challengeResponse`)
  - `keyExchange` / `cipherSuite` / `protocolStack` (e.g., `LTE-Uu / IP / TLS 1.3 (mTLS) / MQTT`)
  - `attackerChannelModel` (`publicDolevYao`, `eavesdropOnly`, `physicallyProtected`, `airGapped`) — structural tag declaring the channel exposure assumption for downstream formal verification or threat modeling.

### Stage D — Formal Verification & Assurance Case Readiness
SysML-Sec models can feed formal verifiers (**ProVerif** for cryptographic protocol secrecy/authenticity, **UPPAAL / TTool** for timed safety-security interaction, theorem provers like Isabelle/Tamarin):
- Tag verifiable protocol `action def` / `state def` blocks with `@FormalVerificationTarget` specifying target backend (`proverif`, `tamarin`, `uppaal`, `ttool`, `modelCheck`), declared **security queries** (`secrecy`, `strongAuthenticity`, `weakAuthenticity`, `freshness`, `liveness`, `nonInterference`), and declared **channel exposure assumptions** (`public` vs. `private` channel).
- Wire verification outputs (`VC-###` proof logs, counterexamples, test reports) into the **Assurance Case** (`AssuranceCase` package: `AssuranceClaim` ← `AssuranceArgument` ← `AssuranceEvidence`) and V&V matrix (`requirements-traceability.md`).

---

## 2. RAAML Version Pin & Isolation

RAAML (Risk Analysis and Assessment Modeling Language, OMG) splits across versions:
- **RAAML 1.0 (final, Dec 2022):** Safety + reliability + core structural primitives (`Item`, `Asset`, `Loss`, `Impact`, `Factor`; FTA, FMEA, STPA, GSN). **No security stereotypes.**
- **RAAML 1.1 (Beta1):** Adds security analysis extensions (`Threat`, `ThreatActor`, `Vulnerability`, `Weakness`).

**Pin & isolation rule:**
- Keep structural primitives (`Item`, `Asset`, `Loss`, `Impact`) and GSN Assurance Case hooks on **RAAML 1.0-stable** ground.
- Isolate **RAAML 1.1-beta** security extensions strictly inside `assets/raaml-profile-stub.sysml` (and mirrored via pure SysML v2 `metadata def` in `assets/sysml-sec-v2-library.sysml`) so a final RAAML 1.1 release is a one-file change. If target tooling lacks RAAML 1.1, keep the local fallback definitions marked `// RAAML-1.1-pending`.

---

## 3. Control-Structure Viewpoint (STPA Step 2 Structural Half)

Following Leveson & Thomas (*STPA Handbook*, Ch. 2 Step 2) and NIST SP 800-160 Vol. 1 (**Trustworthy System Control** / **Anomaly Detection**), `systems-engineer` models the **hierarchical control structure as a viewpoint over the SAME canonical architecture** — never a separate, forked diagram:

- **Control Roles (`@ControlRole`):** Tag existing `part` usages as `controller`, `controlledProcess`, `sensor`, or `actuator`, recording `responsibility` and optional `parentController` (hierarchical control authority).
- **Control Action & Feedback Paths (`@ControlPath`):** Tag existing directed exchanges/flows as `controlAction` (command/authority downward) or `feedback` (state/status upward) without duplicating topology.
- **Controller Process Model ≠ Modeled Process State (`ProcessModelCorrespondence`):** Explicitly pair a controller's *estimated/believed state variable* (`estimateVariable`) with a **distinct** *modeled process state variable* (`processStateVariable`) — **never equate them**. Issuing a command is not the same as effecting the state, and divergence between the controller's estimate and actual state (via stale, dropped, or spoofed feedback) is a core systems-engineering and security concern.
- **Explicit Feedback Gaps (`ControlLoopStructure.feedbackGap`):** Under open-world discipline (`mbse-method-pillar.md`), omitting a feedback flow does not prove feedback is absent. Every `ControlLoopStructure` MUST declare either ≥ 1 `feedbackPaths` reaching the controller **or** an explicit `feedbackGap` (and document known open-loop gaps such as unmonitored external RF jamming or physical tampering).

**Boundary split (identical to RAAML & DFD/STRIDE):**
- **`systems-engineer` owns Step 2 (Structural Control Structure):** control roles, control/feedback paths, explicit `feedbackGap`s, and `ProcessModelCorrespondence` pairings.
- **`threat-modeler` owns STPA-Sec Steps 3–4:** enumerating Insecure Control Actions (UCAs) and adversary-induced loss scenarios / process-model corruption attacks.
- **`SafEP` owns STPA-Safety Steps 3–4:** safety hazards, Unsafe Control Actions, and safety loss scenarios.

---

## 4. What `systems-engineer` Populates vs. Leaves for `threat-modeler`

| Model element / SysML-Sec construct | `systems-engineer` (SEP / SSE) | `threat-modeler` (SecEP) |
|---|---|---|
| `Structure` (Logical + Physical + HW/SW `allocate`, boundary delegation, `@SharedMedium`, `@ExchangeTransfer`), `Behavior` (nominal + degraded/recovery modes) | **Populates completely** | Reads via ABOM/BOB (or Q1) |
| `@SecurityAsset` (`AS#`, asset class, domain, owner-stated FIPS-199 five-axis, `SIL`/`ASIL`), `@StatedLoss` | **Populates completely** | Consumes; derives analyst risk |
| `@TrustZone`, `@TrustBoundary` (`crossingRequirements`), `@CarrierStack`, `@PhysicalSurface`, `@SupplyChain` | **Populates completely** | Consumes for attack enumeration |
| `@SecurityMechanism`, `@SecurityChannel` (multi-pattern read/write crypto/auth properties), NIST 800-160 Vol. 1/2 principle & resiliency tags | **Populates architectural design** | Evaluates residual weaknesses & recommends additional controls |
| Control-Structure Viewpoint (STPA Step 2: `@ControlRole`, `@ControlPath`, `ControlLoopStructure` + `feedbackGap`, `ProcessModelCorrespondence`) | **Populates structural half** | Consumes for STPA-Sec Steps 3–4 (UCAs, loss scenarios) |
| `@FormalVerificationTarget` queries & `AssuranceCase` (`Claim`, `Argument`, scoped `Evidence` with provenance/outcome) | **Populates structure & SE/proof evidence** | Supplies threat/risk assessment evidence |
| `Threat`, `ThreatActor`, `Vulnerability`, `Weakness`, `Attack` / `AttackTree` / `AttackPath` | **Empty scaffolding only** (ingests `T#`/`V#` back-refs on return loop) | **Populates analytical instances** |
| Likelihood, CVSS/AV/PR/AC, inherent/residual/target risk scores, STRIDE/LINDDUN/PASTA/MAESTRO/STPA-Sec UCAs | **Never authors** | **Owns completely** |

## 5. The Hard Stop (Pre-Threat-Model Boundary)

> You have finished the security-ready SysML v2 / SysML-Sec model when:
> 1. Structural (with boundary-port delegation, `@SharedMedium`, and explicit `@ExchangeTransfer` semantics), behavioral (including degraded/recovery), and HW/SW allocation packages are complete;
> 2. Assets, losses, owner-stated categorizations, trust zones/boundaries, carrier stacks, physical surfaces, supply-chain facts, and (where applicable) the STPA Step 2 Control-Structure Viewpoint are tagged;
> 3. Engineered NIST 800-160 mechanisms, multi-pattern security channels, formal-verification targets, `(G, T, R)` acceptance criteria, and scoped Assurance Case scaffolds are modeled and pass the Tier 2 structural checklist (`sysml-v2.md`); AND
> 4. Analytical threat/attack/vulnerability/weakness scaffolds remain **uninstantiated** (unless ingesting existing `threat-modeler` outputs).
>
> **Stop there.** The moment a request asks to enumerate threats ("what can go wrong?"), identify STPA-Sec UCAs/loss scenarios, construct attack paths, look up CVEs from CPEs, or score risk, emit the **CycloneDX 2.0 ABOM + BOB** (`cyclonedx-2.0-abom-bob.md`) and/or legacy Q1 (`handoff.md`) and hand off to **`threat-modeler`**: *"The SysML v2 / SysML-Sec model and CycloneDX 2.0 ABOM/BOB are ready; hand this artifact to `threat-modeler` for threat enumeration, attack analysis, and risk scoring."*

See `assets/sysml-sec-v2-library.sysml` for the reusable library and `assets/worked-telemetry-gateway.sysml` for a complete worked model.
