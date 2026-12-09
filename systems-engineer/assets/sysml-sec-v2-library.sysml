// =====================================================================
// SysML-Sec + NIST SP 800-160 Vol. 1 & 2 + RAAML Library (SysML v2.0)
//
// Canonical reusable ontology & metadata package for `systems-engineer`.
// Provides first-class SysML v2 definitions for:
//   1. MBSE four-domain, decomposition, boundary delegation & shared-medium
//      / explicit transfer semantics
//   2. SysML-Sec (analysis, HW/SW partitioning, mechanisms, multi-pattern
//      security channels, formal verification targets for ProVerif/TTool)
//   3. NIST SP 800-160 Vol. 1 Rev. 1 (all 30 Trustworthy Secure Design
//      principles, 6 asset classes, loss control, GSN-style Assurance Case
//      with epistemic provenance/outcome/scope discipline)
//   4. NIST SP 800-160 Vol. 2 Rev. 1 (4 goals, 8 objectives, all 14
//      Cyber Resiliency techniques)
//   5. STPA Step 2 structural Control-Structure Viewpoint (control roles,
//      control/feedback paths, explicit feedback gaps, controller process
//      model vs. distinct modeled process state — structural half only)
//   6. CycloneDX 2.0 ABOM + BOB derivation annotations & (G, T, R) criteria
//   7. Empty analytical scaffolds for `threat-modeler` (SecEP boundary)
// =====================================================================

package SysMLSecV2Library {
    private import ScalarValues::*;

    // ---- Core Enumerations -------------------------------------------

    enum def DomainKind {
        application;
        security;
        maintenance;
        carrier;
    }

    enum def DecompositionLevel {
        L1;
        L2;
        L3;
    }

    enum def ImpactLevel {
        low;
        moderate;
        high;
    }

    // NIST SP 800-160 Vol. 1 Rev. 1 — Six Asset Classes (Table 1)
    enum def AssetClassKind {
        information;
        systemComponent;
        serviceCapability;
        physicalFacility;
        personnel;
        intangibleOrganizational;
    }

    // NIST SP 800-160 Vol. 1 Rev. 1 — Loss Control Objectives (Table 2)
    enum def LossControlObjectiveKind {
        lossPrevention;
        lossLimitation;
        lossRecovery;
        lossDelay;
    }

    enum def PhysicalSurfaceKind {
        electrical;
        em;
        acoustic;
        optical;
    }

    enum def ZoneTypeKind {
        trust;
        physical;
        network;
        logical;
        deployment;
        compliance;
        data;
        availability;
        functional;
        organizational;
    }

    enum def IsolationKind {
        physical;
        hardwareEnforced;
        virtualized;
        softwareOnly;
        none;
    }

    // CycloneDX 2.0 control categories
    enum def MechanismKind {
        preventive;
        detective;
        corrective;
        compensating;
        deterrent;
        recovery;
    }

    // SysML-Sec multi-pattern security channel properties
    enum def ConfidentialityMode {
        none;
        transportEncrypted;
        payloadEncrypted;
        endToEndEncrypted;
    }

    enum def AuthenticityMode {
        none;
        mac;
        digitalSignature;
        mutualAuthCert;
        psk;
    }

    enum def FreshnessMode {
        none;
        nonce;
        sequenceNumber;
        timestampWindow;
        challengeResponse;
    }

    enum def AttackerChannelModel {
        publicDolevYao;
        eavesdropOnly;
        physicallyProtected;
        airGapped;
    }

    enum def FormalVerifierKind {
        proverif;
        tamarin;
        uppaal;
        ttool;
        modelCheck;
    }

    enum def FormalQueryKind {
        secrecy;
        strongAuthenticity;
        weakAuthenticity;
        freshness;
        liveness;
        nonInterference;
        schedulability;
    }

    enum def VerificationMethodKind {
        test;
        analysis;
        inspection;
        demonstration;
        audit;
    }

    // Epistemic & Assurance Evidence discipline (never conflate model vs. empirical)
    enum def EvidenceSourceKind {
        analytical;
        simulated;
        formalProof;
        observedTest;
        fieldObserved;
        auditInspection;
    }

    enum def AssessmentOutcomeKind {
        pass;
        fail;
        insufficientEvidence;
        notApplicable;
    }

    enum def AssessmentScopeKind {
        traceLevel;
        requirementLevel;
        subsystemLevel;
        systemLevel;
    }

    // Architectural exchange, shared medium & transfer semantics
    enum def TransferModeKind {
        discreteMessage;
        periodicSampled;
        eventDriven;
        continuousStream;
        requestResponse;
        sharedState;
        physicalActuation;
    }

    enum def ExchangeRoleKind {
        producer;
        consumer;
        bidirectionalPeer;
    }

    enum def TransferSemanticsKind {
        identityAssumption;
        explicitTransferBehavior;
    }

    // STPA Step 2 Structural Control-Structure roles & paths (structural half only)
    enum def ControlRoleKind {
        controller;
        controlledProcess;
        sensor;
        actuator;
    }

    enum def ControlPathKind {
        controlAction;
        feedback;
    }

    // ---- NIST SP 800-160 Vol. 1 Rev. 1 — All 30 Principles -----------

    enum def TrustworthyDesignPrinciple {
        anomalyDetection;
        clearAbstractions;
        commensurateProtection;
        commensurateResponse;
        commensurateRigor;
        commensurateTrustworthiness;
        compositionalTrustworthiness;
        continuousProtection;
        defenseInDepth;
        distributedPrivilege;
        diversityDynamicity;
        domainSeparation;
        hierarchicalProtection;
        leastFunctionality;
        leastPersistence;
        leastPrivilege;
        leastSharing;
        lossMargins;
        mediatedAccess;
        minimizeDetectability;
        minimalTrustedElements;
        protectiveFailure;
        protectiveRecovery;
        redundancy;
        protectiveDefaults;
        reducedComplexity;
        selfReliantTrustworthiness;
        structuredCompositionAndDecomposition;
        substantiatedTrustworthiness;
        trustworthySystemControl;
    }

    // ---- NIST SP 800-160 Vol. 2 Rev. 1 — Cyber Resiliency ------------

    enum def CyberResiliencyGoal {
        anticipate;
        withstand;
        recover;
        adapt;
    }

    enum def CyberResiliencyObjective {
        understand;
        preventAvoid;
        prepare;
        continueMission;
        constrain;
        reconstitute;
        transform;
        reArchitect;
    }

    enum def CyberResiliencyTechnique {
        adaptiveResponse;
        analyticMonitoring;
        contextualAwareness;
        coordinatedProtection;
        deception;
        diversity;
        dynamicPositioning;
        nonPersistence;
        privilegeRestriction;
        realignment;
        redundancy;
        segmentation;
        substantiatedIntegrity;
        unpredictability;
    }

    // ---- Reusable Value Structures -----------------------------------

    attribute def Fips199Categorization {
        attribute confidentiality : ImpactLevel;
        attribute integrity : ImpactLevel;
        attribute availability : ImpactLevel;
        attribute authenticity : ImpactLevel;
        attribute nonRepudiation : ImpactLevel;
    }

    // ---- First-Class SysML v2 Metadata Definitions -------------------

    metadata def SecurityAsset {
        attribute assetId : String;                       // AS# (canonical: threat-modeler)
        attribute assetClass : AssetClassKind;
        attribute domain : DomainKind;
        attribute level : DecompositionLevel;
        attribute elementUri : String;                    // stable URI (owned by systems-engineer)
        attribute lossObjective : LossControlObjectiveKind;
        attribute fips199 : Fips199Categorization;
        attribute safetyIntegrityLevel : String[0..1];    // e.g. "IEC61508:SIL-2", "ISO26262:ASIL-B"
        attribute threatRefs : String[*];                 // Return-loop T# back-refs only
    }

    metadata def StatedLoss {
        attribute lossId : String;
        attribute description : String;
        attribute lossObjective : LossControlObjectiveKind;
    }

    metadata def TrustZone {
        attribute zoneId : String;
        attribute zoneType : ZoneTypeKind;
        attribute trustTier : Integer;                    // Higher = more trusted (Hierarchical Protection)
        attribute isolation : IsolationKind;
    }

    metadata def TrustBoundary {
        attribute boundaryId : String;
        attribute betweenZones : String[2..*];
        attribute authRequired : String[*];
        attribute authzModel : String[0..1];
        attribute dataValidation : Boolean;
        attribute loggingEnabled : Boolean;
        attribute monitoringEnabled : Boolean;
    }

    metadata def CarrierStack {
        attribute carrierName : String;
        attribute physicalLayer : String[0..1];
        attribute linkLayer : String[0..1];
        attribute networkLayer : String[0..1];
        attribute transportLayer : String[0..1];
        attribute applicationLayer : String[0..1];
    }

    metadata def PhysicalSurface {
        attribute surfaces : PhysicalSurfaceKind[1..*];
    }

    // Shared medium/bus topology (distinct from intended logical exchanges)
    metadata def SharedMedium {
        attribute mediumId : String;
        attribute mediumKind : String;                    // CAN | SPI | I2C | EthernetVLAN | SharedMemory | RF
        attribute connectedEndpoints : String[2..*];      // All endpoints physically/logically sharing medium
    }

    // Explicit exchange transfer mode, per-exchange roles & behavior-binding semantics
    metadata def ExchangeTransfer {
        attribute transferMode : TransferModeKind;
        attribute producerRole : String;                  // Endpoint/part producing in THIS exchange
        attribute consumerRole : String;                  // Endpoint/part consuming in THIS exchange
        attribute transferSemantics : TransferSemanticsKind;
        attribute transferBehaviorRef : String[0..1];     // Required if explicitTransferBehavior (sampling, crypto, framing)
        attribute identityAssumptionNote : String[0..1];  // Required if identityAssumption (time basis & preservation)
    }

    // Subsystem boundary exposure: pure delegation vs. mediated transformation
    metadata def BoundaryDelegation {
        attribute delegationKind : String;                // "pureDelegation" | "mediatedTransformation"
        attribute exposedPort : String;
        attribute internalTarget : String;
        attribute transformationMechanism : String[0..1]; // Required when mediatedTransformation
    }

    metadata def SupplyChain {
        attribute artifactName : String;
        attribute supplierName : String;
        attribute cpe : String[0..1];                     // Omit if unknown; never guess
        attribute purl : String[0..1];
        attribute partNumber : String[0..1];
        attribute artifactVersion : String;               // Exact version or "unknown"
        attribute provenance : String;
    }

    // SysML-Sec HW/SW Partitioning & Execution Node
    metadata def ExecutionNode {
        attribute nodeKind : String;                      // MCU | HSM | TEE | FPGA | CloudNode | Bus
        attribute isolation : IsolationKind;
        attribute trustedComputingBase : Boolean;         // Minimal Trusted Elements marker
    }

    // SysML-Sec + NIST 800-160 Architectural Security Mechanism
    metadata def SecurityMechanism {
        attribute controlId : String;                     // Maps to CycloneDX 2.0 controls[].refId
        attribute kind : MechanismKind;
        attribute status : String;                        // planned | in-progress | implemented | verified
        attribute vol1Principles : TrustworthyDesignPrinciple[*];
        attribute vol2Techniques : CyberResiliencyTechnique[*];
    }

    // SysML-Sec Multi-Pattern Security Channel (per-direction properties)
    metadata def SecurityChannel {
        attribute writeConfidentiality : ConfidentialityMode;
        attribute readConfidentiality : ConfidentialityMode;
        attribute writeAuthenticity : AuthenticityMode;
        attribute readAuthenticity : AuthenticityMode;
        attribute freshness : FreshnessMode;
        attribute cipherSuite : String[0..1];
        attribute attackerModel : AttackerChannelModel;
    }

    // SysML-Sec Formal Verification Target (ProVerif / UPPAAL / TTool)
    metadata def FormalVerificationTarget {
        attribute verifier : FormalVerifierKind;
        attribute queries : FormalQueryKind[1..*];
        attribute verificationCaseId : String;            // VC-###
    }

    // Context-dependent acceptance criterion: Mesarovic (G, T, R) split
    metadata def AcceptanceCriterionSpec {
        attribute measure : String;                       // G: performance metric evaluated
        attribute contextReference : String;              // T: threshold for the declared operating context
        attribute satisfactionPredicate : String;         // R: pass/fail relation comparing G against T
        attribute applicableMode : String[0..1];          // Operational / degraded / maintenance context
    }

    // CycloneDX 2.0 BOB Behavior Taxonomy Binding
    metadata def BehaviorTaxonomyTag {
        attribute taxonomyUrn : String;                   // Official behavior-taxonomy.schema.json value
        attribute acknowledgment : String;                // "declared" | "observed"
        attribute triggerKind : String;                   // startup | event-driven | continuous | ...
    }

    // ---- STPA Step 2 Structural Control-Structure Viewpoint ----------
    // Structural overlay only (roles, paths, feedback gaps, process-model
    // separation). Steps 3-4 (UCAs & loss scenarios) belong to
    // `threat-modeler` (STPA-Sec) or SafEP (STPA-Safety).

    metadata def ControlRole {
        attribute role : ControlRoleKind;
        attribute controlLoopId : String;
        attribute responsibility : String;
        attribute parentController : String[0..1];        // Optional hierarchical parent controller
    }

    metadata def ControlPath {
        attribute pathKind : ControlPathKind;
        attribute controlLoopId : String;
        attribute sourcePart : String;
        attribute targetPart : String;
    }

    part def ProcessModelCorrespondence {
        attribute correspondenceId : String;              // PMC-###
        attribute controllerPart : String;
        attribute estimateVariable : String;              // Controller's estimated/believed state
        attribute processStateVariable : String;          // Distinct modeled process state (NEVER equate)
        attribute updateSource : String[0..1];            // Feedback path updating estimate, or "none"
    }

    part def ControlLoopStructure {
        attribute loopId : String;                        // CL-###
        attribute controllerPart : String;
        attribute controlledProcessPart : String;
        attribute controlActionPaths : String[1..*];
        attribute feedbackPaths : String[*];
        attribute feedbackGap : String[0..1];             // Required if feedbackPaths empty or known open-loop gap
        attribute stpaAnalysisStatus : String;            // "structuralOnly" — hand off Steps 3-4
    }

    // ---- NIST SP 800-160 Assurance Case Primitives (GSN-aligned) -----

    part def AssuranceClaim {
        attribute claimId : String;                       // AC-###
        attribute statement : String;
        attribute context : String;
    }

    part def AssuranceArgument {
        attribute argumentId : String;                    // AC-ARG-###
        attribute strategy : String;
        ref part supportedClaim : AssuranceClaim;
        ref part subClaims : AssuranceClaim[*];
    }

    part def AssuranceEvidence {
        attribute evidenceId : String;                    // AC-EV-###
        attribute verificationCaseId : String;            // VC-###
        attribute method : VerificationMethodKind;
        attribute evidenceSource : EvidenceSourceKind;    // Model/simulated vs. empirical observed
        attribute outcome : AssessmentOutcomeKind;        // pass | fail | insufficientEvidence | notApplicable
        attribute scope : AssessmentScopeKind;            // traceLevel vs. requirement/subsystem/systemLevel
        attribute artifactDescription : String;
        attribute assumptions : String[*];                // Stated assumptions bounding this evidence
    }

    // ---- Empty Analytical Scaffolds (OWNED BY threat-modeler) --------
    // DISCIPLINE: Do NOT instantiate threat/attack/vuln/weakness content
    // from scratch in `systems-engineer`. Populate only via return-loop
    // back-references after `threat-modeler` completes analysis.

    part def ThreatScaffold {
        attribute threatId : String;                      // T# (canonical: threat-modeler)
    }

    part def ThreatActorScaffold {
        attribute actorId : String;
    }

    part def VulnerabilityScaffold {
        attribute vulnerabilityId : String;               // V# (canonical: threat-modeler)
    }

    part def WeaknessScaffold {
        attribute cweId : String;
    }

    action def AttackScaffold {
        attribute attackId : String;                      // Populated by threat-modeler / SecEP
    }
}
