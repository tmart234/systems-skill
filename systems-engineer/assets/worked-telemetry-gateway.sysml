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
//   - Four-domain tagging & Domain Separation (application/security/maintenance/carrier)
//   - Multi-pattern Security Channels + ProVerif formal verification target
//   - NIST SP 800-160 Vol. 1 principles & Vol. 2 degraded/recovery state machine
//   - Stakeholder/System Requirements (REQ/CR/ingested SR) + Verification (VC)
//   - GSN-style Assurance Case & ISO 42010 Viewpoints
//   - Hard stop: zero threat/attack/risk instances authored here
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
                @SupplyChain {
                    artifactName = "relay-firmware";
                    supplierName = "Acme Embedded";
                    cpe = "cpe:2.3:a:acme:relay_fw:3.2.1:*:*:*:*:*:*:*";
                    purl = "pkg:generic/acme/relay-firmware@3.2.1";
                    artifactVersion = "3.2.1";
                    provenance = "signed, internal build";
                }
                port toBuffer : BufferWritePort;
                port toHsm    : CryptoServicePort;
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
                port batchIn     : TelemetryInPort;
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

                // Physical hardware nodes
                part mainMcu     : MainMcuNode;
                part discreteHsm : DiscreteHsmNode;
                part radioModule : RadioModuleNode;

                // Logical subsystems allocated onto physical nodes
                part relayService : Logical::TelemetryRelayService;
                part localBuffer  : Logical::LocalTelemetryBuffer;
                part modemStack   : Logical::CellularModemStack;
                part hsmRot       : Logical::HardwareRootOfTrust;

                // SysML-Sec HW/SW Allocations (Minimal Trusted Elements + Domain Separation)
                allocate relayService to mainMcu;
                allocate localBuffer  to mainMcu;
                allocate hsmRot       to discreteHsm;
                allocate modemStack   to radioModule;

                // Internal item flows
                flow F1 from relayService.toBuffer.rec to localBuffer.writeIn.rec;
                flow F2 from localBuffer.batchOut.batch to modemStack.batchIn.batch;
            }
        }

        // ---- Top-Level System Context (L1) --------------------------
        part def TelemetryDeploymentContext {
            part gateway     : Physical::TelemetryGateway;
            part opsCloud    : OperationsCloud;
            part maintLaptop : FieldMaintenanceLaptop;

            interface F3_uplink : CellularTelemetryChannel
                connect gateway.modemStack.carrierEdge to opsCloud.ingestPort;

            interface F4_diag : LocalMaintenanceChannel
                connect maintLaptop.diagPort to gateway.relayService.diagIn;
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
    // 4. REQUIREMENTS & VERIFICATION (REQ-###, CR-###, ingested SR-###)
    // =================================================================
    package Requirements {
        requirement def 'REQ-001' {
            doc /* The Telemetry Gateway shall relay sensor telemetry to Operations Cloud
                   with end-to-end batch integrity across nominal operations. */
        }

        requirement def 'CR-001' {
            doc /* NIST SP 800-160 Vol. 2 (Withstand/Continue): Upon carrier disruption or
                   detected carrier anomaly, the gateway shall isolate the cellular modem
                   and continue local telemetry buffering in DegradedStoreAndForward mode
                   for at least 72 hours. */
        }

        // Example return-loop ingested requirement from `threat-modeler`
        requirement def 'SR-014' {
            doc /* Ingested from threat-modeler (threat_refs: T-007): The carrier edge
                   shall enforce TLS 1.3 mutual authentication with HSM-backed device
                   certificates and reject protocol downgrade attempts. */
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

        satisfy requirement 'SR-014' by SecurityDesign::CarrierBoundaryGuard;
        satisfy requirement 'CR-001' by SecurityDesign::LocalBufferFailoverMechanism;
    }

    // =================================================================
    // 5. ASSURANCE CASE (NIST SP 800-160 Vol. 1 Appendix F)
    // =================================================================
    package AssuranceCase {
        part 'AC-001' : AssuranceClaim {
            attribute :>> claimId = "AC-001";
            attribute :>> statement = "Telemetry Gateway prevents unauthorized command injection and protects telemetry integrity across the carrier edge.";
            attribute :>> context = "Fielded v3 configuration across PH-operational and PH-maintenance phases.";
        }

        part 'AC-ARG-001' : AssuranceArgument {
            attribute :>> argumentId = "AC-ARG-001";
            attribute :>> strategy = "Argue by NIST SP 800-160 Vol. 1 Mediated Access + Minimal Trusted Elements + Vol. 2 Substantiated Integrity.";
            ref :>> supportedClaim = 'AC-001';
        }

        part 'AC-EV-014' : AssuranceEvidence {
            attribute :>> evidenceId = "AC-EV-014";
            attribute :>> verificationCaseId = "VC-014";
            attribute :>> method = VerificationMethodKind::test;
            attribute :>> artifactDescription = "TLS 1.3 downgrade test report + ProVerif model verification log";
            attribute :>> status = "pending";
        }
    }

    // =================================================================
    // 6. VIEWPOINTS (ISO/IEC/IEEE 42010 — mirrors CycloneDX 2.0 perspectives)
    // =================================================================
    package Viewpoints {
        concern def InformationPathwaysConcern {
            doc /* What data moves where, over which carrier stack, across which trust boundaries. */
        }
        viewpoint def InformationPathwaysViewpoint {
            frame InformationPathwaysConcern;
        }
        concern def CyberResiliencyConcern {
            doc /* How essential telemetry functions withstand disruption and reconstitute cleanly. */
        }
        viewpoint def CyberResiliencyViewpoint {
            frame CyberResiliencyConcern;
        }
    }
}
