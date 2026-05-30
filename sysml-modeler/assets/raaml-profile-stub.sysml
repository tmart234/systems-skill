// =====================================================================
// Security viewpoint scaffold — RAAML profile import (SysML v2 textual)
//
// Pin: RAAML 1.1 beta for the SECURITY stereotypes (Threat, ThreatActor,
// Vulnerability, Weakness); structural stereotypes (Item, Asset, Loss,
// Impact) sit on 1.0-stable ground. See references/security-viewpoint.md.
//
// DISCIPLINE: this skill populates the STRUCTURAL half only. The security
// stereotypes below are EMPTY SCAFFOLDING — leave them uninstantiated and
// invoke threat-modeler to populate them. Populating them here is the hard
// stop.
//
// If RAAML 1.1 stereotypes are unavailable in the target tool, keep the
// local fallback definitions marked `// RAAML-1.1-pending` and bump when 1.1
// finalizes — a one-file change.
// =====================================================================

package SecurityViewpointScaffold {

    // ---- Profile imports -------------------------------------------------
    // Structural + safety/reliability (RAAML 1.0, final)
    import RAAML::Core::*;          // Item, Asset, Loss, Impact, Factor
    // Security extensions (RAAML 1.1, BETA — version-pinned, isolated here)
    import RAAML::Security::*;      // Threat, ThreatActor, Vulnerability, Weakness

    // ---- 42010 viewpoint framing ----------------------------------------
    // Concern: "what must be protected, and where security attaches."
    // Stakeholder: security engineer (SecEP). Structural concern only.
    viewpoint securityViewpoint {
        // frames the structural security concern; analysis lives in threat-modeler
    }

    // =====================================================================
    // STRUCTURAL HALF — this skill POPULATES these (example shapes below).
    // =====================================================================

    // An Asset carries owner-stated *-ility levels + FIPS-199 categorization.
    // ID scheme: AS# (canonical owner: threat-modeler — adopt verbatim).
    part def ProtectedAsset :> Asset {
        attribute assetId : String;                 // "AS1", "AS2", ...
        attribute domain : DomainKind;              // application|security|maintenance|carrier
        attribute confidentiality : ImpactLevel;    // owner-stated
        attribute integrity : ImpactLevel;          // owner-stated
        attribute availability : ImpactLevel;       // owner-stated
        // FIPS-199 five-axis categorization (categorization, NOT risk)
        attribute fips199 : Fips199Categorization;
    }

    part def StatedLoss :> Loss {
        attribute lossId : String;
        attribute description : String;             // stakeholder-relevant outcome
    }

    enum def DomainKind { application; security; maintenance; carrier; }
    enum def ImpactLevel { low; moderate; high; }   // FIPS-199 levels
    attribute def Fips199Categorization {
        attribute confidentiality : ImpactLevel;
        attribute integrity : ImpactLevel;
        attribute availability : ImpactLevel;
        attribute authenticity : ImpactLevel;       // five-axis
        attribute nonRepudiation : ImpactLevel;
    }

    // =====================================================================
    // ANALYTICAL HALF — EMPTY SCAFFOLDING. Do NOT instantiate here.
    // threat-modeler populates these from the Q1. Shapes wired, zero content.
    // =====================================================================

    part def ThreatScaffold        :> Threat        { /* threat-modeler owns (T#) */ }
    part def ThreatActorScaffold   :> ThreatActor   { /* threat-modeler owns      */ }
    part def VulnerabilityScaffold :> Vulnerability { /* threat-modeler owns (V#) */ }
    part def WeaknessScaffold      :> Weakness      { /* threat-modeler owns (CWE)*/ }

    // Relationship SHAPES only (an Asset can be affected by a Threat; a
    // Vulnerability can be an instance of a Weakness) — no instances.
    // <<stop>> To populate the analytical half, invoke threat-modeler with the Q1.
}
