// =====================================================================
// Worked Example: Telemetry Gateway (SysML v2.0 + SysML-Sec + NIST 800-160)
//
// Canonical source model from which BOTH:
//   - assets/cyclonedx-2.0-abom-bob-example.json  (Primary: CDX 2.0 ABOM+BOB)
//   - assets/interchange-example.json             (Legacy Q1 adapter)
// are deterministically derived.
//
// Demonstrates:
//   - Logical & Physical architecture with SysML-Sec HW/SW allocation
//   - Subsystem boundary-port exposure (pure delegation vs. mediated transformation)
//   - Shared-medium topology (@SharedMedium) vs. intended exchanges (@ExchangeTransfer)
//   - Four-domain tagging & Domain Separation (application/security/maintenance/carrier)
//   - Multi-pattern Security Channels + ProVerif formal verification target
//   - STPA Step 2 structural Control-Structure Viewpoint (roles, paths, feedback gap,
//     distinct controller process-model estimate vs. modeled process state)
//   - NIST SP 800-160 Vol. 1 principles & Vol. 2 degraded/recovery state machine
//   - Stakeholder/System Requirements (REQ/CR/ingested SR) with (G, T, R) criteria + V&V
//   - GSN-style Assurance Case with provenance/outcome/scope discipline & ISO 42010 Viewpoints
//   - Hard stop: zero threat/attack/risk/UCA instances authored here
// =====================================================================

package 'TelemetryGatewaySystem' {
    private import ScalarValues::*;
    private import SysMLSecV2Library::*;

    // =================================================================
    // 1. STRUCTURE (Items, Ports, Interfaces, Logical + Physical Parts)
    // =================================================================
    package Structure {

        // ---- Items flowing through the system -----------------------
        item def TelemetryRecord {
            attribute sensorId : String;
            attribute payloadBytes : String;
            attribute timestamp : String;
        }

        item def TelemetryBatch {
            attribute batchId : String;
            attribute recordCount : Integer;
            attribute hmacTag : String;
        }

        item def MaintenanceCommand {
            attribute commandId : String;
            attribute operatorSignature : String;
        }

        item def SignedFirmwareImage {
            attribute firmwareVersion : String;
            attribute signature : String;
        }

        item def CarrierControlCommand {
            attribute actionName : String;    // "isolateModem" | "resumeUplink" | "resetBaseband"
            attribute sequenceNo : Integer;
        }

        item def CarrierLinkHealth {
            attribute linkUp : Boolean;
            attribute handshakeErrorCount : Integer;
        }

        // ---- Ports --------------------------------------------------
        port def TelemetryOutPort { out item batch : TelemetryBatch; }
        port def TelemetryInPort  { in  item batch : TelemetryBatch; }
        port def BufferWritePort  { out item rec : TelemetryRecord; }
        port def BufferReadPort   { in  item rec : TelemetryRecord; }
        port def CarrierLinkPort  { inout item batch : TelemetryBatch; }
        port def DiagPort         { inout item cmd : MaintenanceCommand; }
        port def CryptoServicePort {
            in  item payload : TelemetryBatch;
            out item signedBatch : TelemetryBatch;
        }
        port def CarrierControlPort {
            out item cmd : CarrierControlCommand;
            in  item health : CarrierLinkHealth;
        }

        // ---- Layered Carrier & SysML-Sec Multi-Pattern Channels -----
        interface def CellularTelemetryChannel {
            @CarrierStack {
                carrierName = "cellular LTE";
                physicalLayer = "LTE-Uu";
                networkLayer = "IP";
                transportLayer = "TLS 1.3";
                applicationLayer = "MQTT";
            }
            @SecurityChannel {
                writeConfidentiality = ConfidentialityMode::transportEncrypted;
                readConfidentiality  = ConfidentialityMode::transportEncrypted;
                writeAuthenticity    = AuthenticityMode::mutualAuthCert;
                readAuthenticity     = AuthenticityMode::mutualAuthCert;
                freshness            = FreshnessMode::nonce;
                cipherSuite          = "TLS_AES_256_GCM_SHA384";
                attackerModel        = AttackerChannelModel::publicDolevYao;
            }
            end modemEnd : CarrierLinkPort;
            end cloudEnd : ~CarrierLinkPort;
        }

        interface def LocalMaintenanceChannel {
            @CarrierStack {
                carrierName = "local USB";
                physicalLayer = "USB 2.0";
                applicationLayer = "signed-vendor-diag";
            }
            @SecurityChannel {
                writeConfidentiality = ConfidentialityMode::none;
                readConfidentiality  = ConfidentialityMode::none;
                writeAuthenticity    = AuthenticityMode::digitalSignature;
                readAuthenticity     = AuthenticityMode::digitalSignature;
                freshness            = FreshnessMode::challengeResponse;
                attackerModel        = AttackerChannelModel::physicallyProtected;
            }
            end laptopEnd  : DiagPort;
            end gatewayEnd : ~DiagPort;
        }

        // ---- External Actors (L1 Boundary) --------------------------
        part def OperationsCloud {
            @SecurityAsset {
                assetId = "AS4";
                assetClass = AssetClassKind::systemComponent;
                domain = DomainKind::application;
                level = DecompositionLevel::L1;
                elementUri = "urn:model:acme:telemetry-gateway/actor/ops-cloud";
                lossObjective = LossControlObjectiveKind::lossPrevention;
            }
            port ingestPort : ~CarrierLinkPort;
        }

        part def FieldMaintenanceLaptop {
            @SecurityAsset {
                assetId = "AS5";
                assetClass = AssetClassKind::systemComponent;
                domain = DomainKind::maintenance;
                level = DecompositionLevel::L1;
                elementUri = "urn:model:acme:telemetry-gateway/actor/maint-laptop";
                lossObjective = LossControlObjectiveKind::lossPrevention;
            }
            port diagPort : DiagPort;
        }

        // ---- Logical Architecture (Arcadia LA) ----------------------
        package Logical {
            part def TelemetryRelayService {
                @SecurityAsset {
                    assetId = "AS1";
                    assetClass = AssetClassKind::systemComponent;
                    domain = DomainKind::application;
                    level = DecompositionLevel::L2;
                    elementUri = "urn:model:acme:telemetry-gateway/part/relay-service";
                    lossObjective = LossControlObjectiveKind::lossLimitation;
                    fips199 = new Fips199Categorization(
                        confidentiality = ImpactLevel::moderate,
                        integrity = ImpactLevel::high,
                        availability = ImpactLevel::high,
                        authenticity = ImpactLevel::high,
                        nonRepudiation = ImpactLevel::moderate
                    );
                }
                @ControlRole {
                    role = ControlRoleKind::controller;
                    controlLoopId = "CL-001";
                    responsibility = "Decide operational vs. degraded store-and-forward mode and command modem isolation from link health and HSM attestation feedback.";
                }
                @SupplyChain {
                    artifactName = "relay-firmware";
                    supplierName = "Acme Embedded";
                    cpe = "cpe:2.3:a:acme:relay_fw:3.2.1:*:*:*:*:*:*:*";
                    purl = "pkg:generic/acme/relay-firmware@3.2.1";
                    artifactVersion = "3.2.1";
                    provenance = "signed, internal build";
                }
                // Controller process-model estimate (distinct from actual modem state)
                attribute estimatedCarrierHealthy : Boolean;
                port toBuffer : BufferWritePort;
                port toHsm    : CryptoServicePort;
                port modemCtl : CarrierControlPort;
                port diagIn   : ~DiagPort;
            }

            part def LocalTelemetryBuffer {
                @SecurityAsset {
                    assetId = "AS2";
                    assetClass = AssetClassKind::information;
                    domain = DomainKind::application;
                    level = DecompositionLevel::L2;
                    elementUri = "urn:model:acme:telemetry-gateway/part/buffer";
                    lossObjective = LossControlObjectiveKind::lossRecovery;
                    fips199 = new Fips199Categorization(
                        confidentiality = ImpactLevel::moderate,
                        integrity = ImpactLevel::high,
                        availability = ImpactLevel::moderate,
                        authenticity = ImpactLevel::moderate,
                        nonRepudiation = ImpactLevel::low
                    );
                }
                port writeIn  : BufferReadPort;
                port batchOut : TelemetryOutPort;
            }

            part def CellularModemStack {
                @SecurityAsset {
                    assetId = "AS3";
                    assetClass = AssetClassKind::systemComponent;
                    domain = DomainKind::carrier;
                    level = DecompositionLevel::L2;
                    elementUri = "urn:model:acme:telemetry-gateway/part/modem";
                    lossObjective = LossControlObjectiveKind::lossDelay;
                    fips199 = new Fips199Categorization(
                        confidentiality = ImpactLevel::low,
                        integrity = ImpactLevel::high,
                        availability = ImpactLevel::high,
                        authenticity = ImpactLevel::high,
                        nonRepudiation = ImpactLevel::low
                    );
                }
                @ControlRole {
                    role = ControlRoleKind::controlledProcess;
                    controlLoopId = "CL-001";
                    responsibility = "Execute cellular transport, enforce modem isolation commands, and report link health status.";
                }
                @PhysicalSurface {
                    surfaces = (PhysicalSurfaceKind::electrical, PhysicalSurfaceKind::em);
                }
                @SupplyChain {
                    artifactName = "modem-module";
                    supplierName = "Nimbus Radio";
                    cpe = "cpe:2.3:h:nimbus:nr_modem:*:*:*:*:*:*:*:*";
                    artifactVersion = "unknown";
                    provenance = "COTS module";
                }
                // Modeled controlled-process state (distinct from controller estimate)
                attribute actualCarrierLinkHealthy : Boolean;
                port batchIn     : TelemetryInPort;
                port ctlIn       : ~CarrierControlPort;
                port carrierEdge : CarrierLinkPort;
            }

            part def HardwareRootOfTrust {
                @SecurityAsset {
                    assetId = "AS6";
                    assetClass = AssetClassKind::systemComponent;
                    domain = DomainKind::security;
                    level = DecompositionLevel::L2;
                    elementUri = "urn:model:acme:telemetry-gateway/part/hsm-rot";
                    lossObjective = LossControlObjectiveKind::lossPrevention;
                    fips199 = new Fips199Categorization(
                        confidentiality = ImpactLevel::high,
                        integrity = ImpactLevel::high,
                        availability = ImpactLevel::high,
                        authenticity = ImpactLevel::high,
                        nonRepudiation = ImpactLevel::high
                    );
                }
                @ControlRole {
                    role = ControlRoleKind::sensor;
                    controlLoopId = "CL-001";
                    responsibility = "Supply verified boot/firmware attestation and cryptographic handshake health feedback to the controller.";
                }
                @SupplyChain {
                    artifactName = "secure-element-hsm";
                    supplierName = "Acme Silicon";
                    partNumber = "ACME-SE-400";
                    artifactVersion = "2.0.0";
                    provenance = "FIPS 140-3 Level 3 certified discrete secure element";
                }
                port cryptoSvc : ~CryptoServicePort;
            }
        }

        // ---- Physical Architecture & SysML-Sec HW/SW Partitioning ---
        package Physical {
            part def MainMcuNode {
                @ExecutionNode {
                    nodeKind = "MCU";
                    isolation = IsolationKind::hardwareEnforced;
                    trustedComputingBase = false;
                }
            }

            part def DiscreteHsmNode {
                @ExecutionNode {
                    nodeKind = "HSM";
                    isolation = IsolationKind::physical;
                    trustedComputingBase = true;
                }
            }

            part def RadioModuleNode {
                @ExecutionNode {
                    nodeKind = "RadioModem";
                    isolation = IsolationKind::physical;
                    trustedComputingBase = false;
                }
            }

            part def TelemetryGateway {
                @TrustZone {
                    zoneId = "zone-gateway-enclosure";
                    zoneType = ZoneTypeKind::physical;
                    trustTier = 2;
                    isolation = IsolationKind::physical;
                }
                // Shared physical SPI bus topology (distinct from intended exchanges)
                @SharedMedium {
                    mediumId = "MED-INTERNAL-SPI";
                    mediumKind = "SPI";
                    connectedEndpoints = ("mainMcu.spi", "discreteHsm.spi", "radioModule.spi");
                }

                // Exposed subsystem boundary ports (never wire externally into child parts)
                port carrierExternalPort : CarrierLinkPort;
                port maintExternalPort   : ~DiagPort;

                // Physical hardware nodes
                part mainMcu     : MainMcuNode;
                part discreteHsm : DiscreteHsmNode;
                part radioModule : RadioModuleNode;

                // Logical subsystems & boundary guard allocated onto physical nodes
                part relayService : Logical::TelemetryRelayService;
                part localBuffer  : Logical::LocalTelemetryBuffer;
                part modemStack   : Logical::CellularModemStack;
                part hsmRot       : Logical::HardwareRootOfTrust;
                part carrierGuard : SecurityDesign::CarrierBoundaryGuard;

                // SysML-Sec HW/SW Allocations (Minimal Trusted Elements + Domain Separation)
                allocate relayService to mainMcu;
                allocate localBuffer  to mainMcu;
                allocate hsmRot       to discreteHsm;
                allocate modemStack   to radioModule;
                allocate carrierGuard to mainMcu;

                // Mediated transformation at carrier boundary (TLS 1.3 mTLS + MQTT validation)
                connection carrierBoundaryMediation
                    connect modemStack.carrierEdge to carrierGuard.internalSide;
                bind carrierExternalPort = carrierGuard.externalSide {
                    @BoundaryDelegation {
                        delegationKind = "mediatedTransformation";
                        exposedPort = "TelemetryGateway::carrierExternalPort";
                        internalTarget = "modemStack::carrierEdge";
                        transformationMechanism = "CarrierBoundaryGuard (TLS 1.3 mTLS termination + MQTT payload validation)";
                    }
                }

                // Pure delegation at physical maintenance boundary (contract preserved to relayService.diagIn)
                bind maintExternalPort = relayService.diagIn {
                    @BoundaryDelegation {
                        delegationKind = "pureDelegation";
                        exposedPort = "TelemetryGateway::maintExternalPort";
                        internalTarget = "relayService::diagIn";
                    }
                }

                // Internal exchanges with explicit transfer modes & transfer semantics
                flow F1 from relayService.toBuffer.rec to localBuffer.writeIn.rec {
                    @ExchangeTransfer {
                        transferMode = TransferModeKind::eventDriven;
                        producerRole = "relayService.toBuffer";
                        consumerRole = "localBuffer.writeIn";
                        transferSemantics = TransferSemanticsKind::identityAssumption;
                        identityAssumptionNote = "In-MCU DMA/flash write preserves CBOR TelemetryRecord representation within a single 10 ms tick.";
                    }
                }
                flow F2 from localBuffer.batchOut.batch to modemStack.batchIn.batch {
                    @ExchangeTransfer {
                        transferMode = TransferModeKind::discreteMessage;
                        producerRole = "localBuffer.batchOut";
                        consumerRole = "modemStack.batchIn";
                        transferSemantics = TransferSemanticsKind::explicitTransferBehavior;
                        transferBehaviorRef = "Behavior::FN-001_RelayTelemetry::authenticateAndTransmit";
                    }
                }
                flow F5_hsmAttestation from relayService.toHsm.payload to hsmRot.cryptoSvc.payload {
                    @ExchangeTransfer {
                        transferMode = TransferModeKind::requestResponse;
                        producerRole = "relayService.toHsm";
                        consumerRole = "hsmRot.cryptoSvc";
                        transferSemantics = TransferSemanticsKind::explicitTransferBehavior;
                        transferBehaviorRef = "SecurityDesign::SecureBootAndAttestation";
                    }
                    @ControlPath {
                        pathKind = ControlPathKind::feedback;
                        controlLoopId = "CL-001";
                        sourcePart = "HardwareRootOfTrust";
                        targetPart = "TelemetryRelayService";
                    }
                }
                flow F6_modemControl from relayService.modemCtl.cmd to modemStack.ctlIn.cmd {
                    @ExchangeTransfer {
                        transferMode = TransferModeKind::discreteMessage;
                        producerRole = "relayService.modemCtl";
                        consumerRole = "modemStack.ctlIn";
                        transferSemantics = TransferSemanticsKind::identityAssumption;
                        identityAssumptionNote = "SPI control command framing preserves CarrierControlCommand within 50 ms watchdog interval.";
                    }
                    @ControlPath {
                        pathKind = ControlPathKind::controlAction;
                        controlLoopId = "CL-001";
                        sourcePart = "TelemetryRelayService";
                        targetPart = "CellularModemStack";
                    }
                }
                flow F7_modemHealth from modemStack.ctlIn.health to relayService.modemCtl.health {
                    @ExchangeTransfer {
                        transferMode = TransferModeKind::periodicSampled;
                        producerRole = "modemStack.ctlIn";
                        consumerRole = "relayService.modemCtl";
                        transferSemantics = TransferSemanticsKind::explicitTransferBehavior;
                        transferBehaviorRef = "Periodic 1 Hz baseband link-health polling and debounce";
                    }
                    @ControlPath {
                        pathKind = ControlPathKind::feedback;
                        controlLoopId = "CL-001";
                        sourcePart = "CellularModemStack";
                        targetPart = "TelemetryRelayService";
                    }
                }
            }
        }

        // ---- Top-Level System Context (L1) --------------------------
        // Connects strictly to exposed boundary ports on TelemetryGateway.
        part def TelemetryDeploymentContext {
            part gateway     : Physical::TelemetryGateway;
            part opsCloud    : OperationsCloud;
            part maintLaptop : FieldMaintenanceLaptop;

            interface F3_uplink : CellularTelemetryChannel
                connect gateway.carrierExternalPort to opsCloud.ingestPort;

            interface F4_diag : LocalMaintenanceChannel
                connect maintLaptop.diagPort to gateway.maintExternalPort;
        }
    }

    // =================================================================
    // 2. SECURITY DESIGN (Zones, Boundaries, NIST 800-160 Mechanisms)
    // =================================================================
    package SecurityDesign {
        part def CarrierBoundaryGuard {
            @TrustBoundary {
                boundaryId = "TB-carrier-edge";
                betweenZones = ("zone-gateway-enclosure", "zone-carrier-untrusted");
                authRequired = ("mtls", "certificate");
                authzModel = "rbac";
                dataValidation = true;
                loggingEnabled = true;
                monitoringEnabled = true;
            }
            @SecurityMechanism {
                controlId = "CTRL-MTLS-CARRIER";
                kind = MechanismKind::preventive;
                status = "implemented";
                vol1Principles = (
                    TrustworthyDesignPrinciple::mediatedAccess,
                    TrustworthyDesignPrinciple::domainSeparation,
                    TrustworthyDesignPrinciple::defenseInDepth
                );
                vol2Techniques = (
                    CyberResiliencyTechnique::segmentation,
                    CyberResiliencyTechnique::substantiatedIntegrity
                );
            }
            port internalSide : ~Structure::CarrierLinkPort;
            port externalSide : Structure::CarrierLinkPort;
        }

        part def SecureBootAndAttestation {
            @SecurityMechanism {
                controlId = "CTRL-SECURE-BOOT";
                kind = MechanismKind::preventive;
                status = "implemented";
                vol1Principles = (
                    TrustworthyDesignPrinciple::minimalTrustedElements,
                    TrustworthyDesignPrinciple::protectiveDefaults,
                    TrustworthyDesignPrinciple::trustworthySystemControl
                );
                vol2Techniques = (
                    CyberResiliencyTechnique::substantiatedIntegrity
                );
            }
        }

        part def LocalBufferFailoverMechanism {
            @SecurityMechanism {
                controlId = "CTRL-DEGRADED-BUFFER";
                kind = MechanismKind::recovery;
                status = "implemented";
                vol1Principles = (
                    TrustworthyDesignPrinciple::protectiveFailure,
                    TrustworthyDesignPrinciple::protectiveRecovery,
                    TrustworthyDesignPrinciple::continuousProtection
                );
                vol2Techniques = (
                    CyberResiliencyTechnique::redundancy,
                    CyberResiliencyTechnique::adaptiveResponse
                );
            }
        }
    }

    // =================================================================
    // 3. BEHAVIOR (Functions FN-### & Vol. 2 Degraded/Recovery Modes)
    // =================================================================
    package Behavior {
        action def 'FN-001_RelayTelemetry' {
            @BehaviorTaxonomyTag {
                taxonomyUrn = "network:transmission:sendsData";
                acknowledgment = "declared";
                triggerKind = "continuous";
            }
            @FormalVerificationTarget {
                verifier = FormalVerifierKind::proverif;
                queries = (FormalQueryKind::secrecy, FormalQueryKind::strongAuthenticity, FormalQueryKind::freshness);
                verificationCaseId = "VC-014";
            }
            action ingestRecord {
                @BehaviorTaxonomyTag {
                    taxonomyUrn = "data:ingestion:receivesMessage";
                    acknowledgment = "declared";
                    triggerKind = "event-driven";
                }
            }
            action bufferRecord {
                @BehaviorTaxonomyTag {
                    taxonomyUrn = "data:storage:storesData";
                    acknowledgment = "declared";
                    triggerKind = "event-driven";
                }
            }
            action authenticateAndTransmit {
                @BehaviorTaxonomyTag {
                    taxonomyUrn = "security:authentication:authenticatesDevice";
                    acknowledgment = "declared";
                    triggerKind = "scheduled";
                }
            }
            first ingestRecord then bufferRecord;
            first bufferRecord then authenticateAndTransmit;
        }

        // NIST SP 800-160 Vol. 2 — Operational, Degraded, Recovery & Fail-Secure Modes
        state def GatewayOperationalModes {
            entry; then SecureBoot;

            state SecureBoot {
                doc /* Verify firmware signature via HSM root of trust before enabling carrier. */
            }
            state NominalOperational {
                doc /* PH-operational: relay telemetry over mTLS LTE uplink. */
            }
            state DegradedStoreAndForward {
                doc /* Vol. 2 Withstand/Continue: carrier disrupted or anomalous; isolate modem
                       and continue local encrypted buffering without data loss. */
            }
            state FieldMaintenance {
                doc /* PH-maintenance: carrier disabled; accept only signed USB diagnostics. */
            }
            state AuthenticatedRecovery {
                doc /* Vol. 2 Recover/Reconstitute: re-verify firmware from immutable HSM golden image. */
            }
            state FailSecureLockdown {
                doc /* Vol. 1 Protective Failure: integrity check failed; zeroize ephemeral keys & halt carrier. */
            }

            transition bootOk       first SecureBoot              then NominalOperational;
            transition bootFail     first SecureBoot              then FailSecureLockdown;
            transition carrierLoss  first NominalOperational      then DegradedStoreAndForward;
            transition carrierRest  first DegradedStoreAndForward then NominalOperational;
            transition enterMaint   first NominalOperational      then FieldMaintenance;
            transition exitMaint    first FieldMaintenance        then SecureBoot;
            transition tamperEvent  first NominalOperational      then FailSecureLockdown;
            transition startRecov   first FailSecureLockdown      then AuthenticatedRecovery;
            transition recovDone    first AuthenticatedRecovery   then SecureBoot;
        }
    }

    // =================================================================
    // 4. CONTROL STRUCTURE (STPA Step 2 Structural Half — Leveson & Thomas)
    //    Structural overlay only. Steps 3-4 (UCAs / loss scenarios)
    //    belong to `threat-modeler` (STPA-Sec) or SafEP (STPA-Safety).
    // =================================================================
    package ControlStructure {
        part 'CL-001' : ControlLoopStructure {
            attribute :>> loopId = "CL-001";
            attribute :>> controllerPart = "Structure::Logical::TelemetryRelayService";
            attribute :>> controlledProcessPart = "Structure::Logical::CellularModemStack";
            attribute :>> controlActionPaths = ("F6_modemControl");
            attribute :>> feedbackPaths = ("F7_modemHealth", "F5_hsmAttestation");
            attribute :>> feedbackGap = "No independent out-of-band RF spectrum sensor exists to distinguish external RF jamming from modem baseband hang; controller infers disruption solely from baseband health polling and handshake timeouts.";
            attribute :>> stpaAnalysisStatus = "structuralOnly — hand off to threat-modeler for STPA-Sec Steps 3-4 (UCAs & loss scenarios) or SafEP for STPA-Safety";
        }

        // Pairs controller's estimated state with DISTINCT modeled process state (never equate)
        part 'PMC-001' : ProcessModelCorrespondence {
            attribute :>> correspondenceId = "PMC-001";
            attribute :>> controllerPart = "Structure::Logical::TelemetryRelayService";
            attribute :>> estimateVariable = "TelemetryRelayService::estimatedCarrierHealthy";
            attribute :>> processStateVariable = "CellularModemStack::actualCarrierLinkHealthy";
            attribute :>> updateSource = "F7_modemHealth";
        }
    }

    // =================================================================
    // 5. REQUIREMENTS & VERIFICATION (REQ-###, CR-###, ingested SR-###)
    // =================================================================
    package Requirements {
        requirement def 'REQ-001' {
            @AcceptanceCriterionSpec {
                measure = "Verified HMAC/mTLS batch integrity match rate";
                contextReference = "100% of relayed telemetry batches in NominalOperational mode";
                satisfactionPredicate = "G == T and corruptedBatchesAccepted == 0";
                applicableMode = "NominalOperational";
            }
            doc /* The Telemetry Gateway shall relay sensor telemetry to Operations Cloud
                   with end-to-end batch integrity across nominal operations. */
        }

        requirement def 'CR-001' {
            @AcceptanceCriterionSpec {
                measure = "Continuous lossless local encrypted buffer retention duration with modem isolated";
                contextReference = "72 hours at nominal sensor rate in DegradedStoreAndForward mode";
                satisfactionPredicate = "G >= T and droppedRecords == 0";
                applicableMode = "DegradedStoreAndForward";
            }
            doc /* NIST SP 800-160 Vol. 2 (Withstand/Continue): Upon carrier disruption or
                   detected carrier anomaly, the gateway shall isolate the cellular modem
                   and continue local telemetry buffering in DegradedStoreAndForward mode
                   for at least 72 hours. */
        }

        // Example return-loop ingested requirement from `threat-modeler`
        requirement def 'SR-014' {
            @AcceptanceCriterionSpec {
                measure = "Unauthenticated or pre-TLS-1.3 sessions accepted at TB-carrier-edge";
                contextReference = "0 accepted sessions across nominal and attack-probe traces";
                satisfactionPredicate = "G == T";
                applicableMode = "NominalOperational";
            }
            doc /* Ingested from threat-modeler (threat_refs: T-007): The carrier edge
                   shall enforce TLS 1.3 mutual authentication with HSM-backed device
                   certificates and reject protocol downgrade attempts. */
        }

        verification def 'VC-001' {
            doc /* Method: test | Level: L2
                   Verify end-to-end HMAC/mTLS batch integrity across nominal relay traces
                   and confirm rejection of tampered batches. */
            objective {
                verify requirement req001 : 'REQ-001';
            }
        }

        verification def 'VC-014' {
            doc /* Method: test + ProVerif analysis | Level: L3
                   Run TLS 1.3 downgrade and unauthenticated-peer rejection test against
                   carrier edge + verify ProVerif secrecy/authenticity queries. */
            objective {
                verify requirement sr014 : 'SR-014';
            }
        }

        verification def 'VC-CR-001' {
            doc /* Method: test | Level: L2
                   Inject carrier link fault and verify automated transition to
                   DegradedStoreAndForward with zero telemetry loss and modem isolation. */
            objective {
                verify requirement cr001 : 'CR-001';
            }
        }

        satisfy requirement 'REQ-001' by SecurityDesign::SecureBootAndAttestation;
        satisfy requirement 'SR-014'  by SecurityDesign::CarrierBoundaryGuard;
        satisfy requirement 'CR-001'  by SecurityDesign::LocalBufferFailoverMechanism;
    }

    // =================================================================
    // 6. ASSURANCE CASE (NIST SP 800-160 Vol. 1 Appendix F)
    //    Separates formal/model proof from empirical test evidence and
    //    initializes unexecuted items to `insufficientEvidence`.
    // =================================================================
    package AssuranceCase {
        part 'AC-001' : AssuranceClaim {
            attribute :>> claimId = "AC-001";
            attribute :>> statement = "Telemetry Gateway prevents unauthorized command injection and protects telemetry integrity across the carrier edge.";
            attribute :>> context = "Fielded v3 configuration across PH-operational and PH-maintenance phases.";
        }

        part 'AC-ARG-001' : AssuranceArgument {
            attribute :>> argumentId = "AC-ARG-001";
            attribute :>> strategy = "Argue by NIST SP 800-160 Vol. 1 Mediated Access + Minimal Trusted Elements + Vol. 2 Substantiated Integrity, combining formal protocol verification with empirical hardware-in-the-loop testing.";
            ref :>> supportedClaim = 'AC-001';
        }

        // Model-level formal proof evidence (valid under stated Dolev-Yao / HSM assumptions)
        part 'AC-EV-014-PROOF' : AssuranceEvidence {
            attribute :>> evidenceId = "AC-EV-014-PROOF";
            attribute :>> verificationCaseId = "VC-014";
            attribute :>> method = VerificationMethodKind::analysis;
            attribute :>> evidenceSource = EvidenceSourceKind::formalProof;
            attribute :>> outcome = AssessmentOutcomeKind::insufficientEvidence;
            attribute :>> scope = AssessmentScopeKind::requirementLevel;
            attribute :>> artifactDescription = "ProVerif formal verification log for TLS 1.3 mTLS secrecy, strong authenticity, and freshness queries";
            attribute :>> assumptions = ("Dolev-Yao public carrier channel model", "Ideal non-exportable HSM private-key primitive");
        }

        // Empirical test evidence (distinct from formal proof; trace-level until full test suite closes)
        part 'AC-EV-014-TEST' : AssuranceEvidence {
            attribute :>> evidenceId = "AC-EV-014-TEST";
            attribute :>> verificationCaseId = "VC-014";
            attribute :>> method = VerificationMethodKind::test;
            attribute :>> evidenceSource = EvidenceSourceKind::observedTest;
            attribute :>> outcome = AssessmentOutcomeKind::insufficientEvidence;
            attribute :>> scope = AssessmentScopeKind::traceLevel;
            attribute :>> artifactDescription = "Hardware-in-the-loop TLS 1.3 downgrade and unauthenticated-peer rejection test report + packet capture";
            attribute :>> assumptions = ("Lab LTE bench harness representative of fielded carrier MTU and timing");
        }

        part 'AC-EV-CR-001' : AssuranceEvidence {
            attribute :>> evidenceId = "AC-EV-CR-001";
            attribute :>> verificationCaseId = "VC-CR-001";
            attribute :>> method = VerificationMethodKind::test;
            attribute :>> evidenceSource = EvidenceSourceKind::observedTest;
            attribute :>> outcome = AssessmentOutcomeKind::insufficientEvidence;
            attribute :>> scope = AssessmentScopeKind::subsystemLevel;
            attribute :>> artifactDescription = "72-hour carrier fault-injection soak test confirming modem isolation and zero dropped telemetry records";
            attribute :>> assumptions = ("Nominal field sensor ingestion rate during soak window");
        }
    }

    // =================================================================
    // 7. VIEWPOINTS (ISO/IEC/IEEE 42010 — mirrors CycloneDX 2.0 perspectives)
    // =================================================================
    package Viewpoints {
        concern def InformationPathwaysConcern {
            doc /* What data moves where, over which shared medium and carrier stack, with what transfer semantics, across which trust boundaries. */
        }
        viewpoint def InformationPathwaysViewpoint {
            frame InformationPathwaysConcern;
        }
        concern def ControlStructureConcern {
            doc /* Which components hold control authority, which exchanges carry control actions vs. feedback, where feedback gaps exist, and how controller state estimates correspond to distinct modeled process states (STPA Step 2 structural half). */
        }
        viewpoint def ControlStructureViewpoint {
            frame ControlStructureConcern;
        }
        concern def CyberResiliencyConcern {
            doc /* How essential telemetry functions withstand disruption and reconstitute cleanly. */
        }
        viewpoint def CyberResiliencyViewpoint {
            frame CyberResiliencyConcern;
        }
    }
}
