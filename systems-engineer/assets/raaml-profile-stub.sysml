// =====================================================================
// Security viewpoint scaffold — RAAML profile import (SysML v2 textual)
//
// Pin: RAAML 1.1 beta for the SECURITY stereotypes (Threat, ThreatActor,
// Vulnerability, Weakness); structural stereotypes (Item, Asset, Loss,
// Impact) and GSN Assurance Case hooks sit on RAAML 1.0-stable ground.
// See references/sysml-sec-and-security-viewpoint.md.
//
// DISCIPLINE: `systems-engineer` populates the STRUCTURAL half, engineered
// security mechanisms/channels (via SysMLSecV2Library), and Assurance Case
// structure. The RAAML analytical stereotypes below are EMPTY SCAFFOLDING —
// leave them uninstantiated and invoke `threat-modeler` to populate them.
//
// If RAAML 1.1 stereotypes are unavailable in the target tool, keep the
// local fallback definitions marked `// RAAML-1.1-pending` and bump when
// 1.1 finalizes — a one-file change.
// =====================================================================

package SecurityViewpointScaffold {
    private import ScalarValues::*;
    public import SysMLSecV2Library::*;

    // ---- Profile imports -------------------------------------------------
    // Structural + safety/reliability + GSN (RAAML 1.0, final)
    import RAAML::Core::*;          // Item, Asset, Loss, Impact, Factor
    // Security extensions (RAAML 1.1, BETA — version-pinned, isolated here)
    import RAAML::Security::*;      // Threat, ThreatActor, Vulnerability, Weakness // RAAML-1.1-pending

    // ---- ISO 42010 viewpoint framing ------------------------------------
    concern def SecurityProtectionConcern {
        doc /* What assets must be protected, which NIST 800-160 mechanisms
               and SysML-Sec channels enforce protection, and where SecEP
               threat analysis attaches. */
    }

    viewpoint def SecurityViewpoint {
        frame SecurityProtectionConcern;
        // Structural + engineered mechanism view; adversarial analysis lives in threat-modeler
    }

    // =====================================================================
    // STRUCTURAL HALF — `systems-engineer` POPULATES these.
    // =====================================================================

    // An Asset carries owner-stated *-ility levels + FIPS-199 categorization.
    // ID scheme: AS# (canonical owner: threat-modeler — adopt verbatim).
    part def ProtectedAsset :> Asset {
        attribute assetId : String;                 // "AS1", "AS2", ...
        attribute assetClass : AssetClassKind;      // NIST SP 800-160 Vol. 1 Table 1
        attribute domain : DomainKind;              // application|security|maintenance|carrier
        attribute fips199 : Fips199Categorization;  // Categorization, NOT analyst risk
        attribute threatRefs : String[*];           // Return-loop T# back-references only
    }

    part def StakeholderLoss :> Loss {
        attribute lossId : String;
        attribute description : String;             // Stakeholder-relevant outcome
        attribute lossObjective : LossControlObjectiveKind;
    }

    // =====================================================================
    // ANALYTICAL HALF — EMPTY SCAFFOLDING. Do NOT instantiate here.
    // `threat-modeler` populates these from the CycloneDX 2.0 ABOM/BOB or Q1.
    // =====================================================================

    part def RaamlThreatScaffold        :> Threat        { /* threat-modeler owns (T#) */ }  // RAAML-1.1-pending
    part def RaamlThreatActorScaffold   :> ThreatActor   { /* threat-modeler owns      */ }  // RAAML-1.1-pending
    part def RaamlVulnerabilityScaffold :> Vulnerability { /* threat-modeler owns (V#) */ }  // RAAML-1.1-pending
    part def RaamlWeaknessScaffold      :> Weakness      { /* threat-modeler owns (CWE)*/ }  // RAAML-1.1-pending

    // Relationship SHAPES only — zero threat/attack instances authored here.
    // <<stop>> To populate the analytical half, hand off CycloneDX 2.0 ABOM/BOB
    // (or legacy Q1) to `threat-modeler`.
}
