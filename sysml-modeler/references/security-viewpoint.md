# Security viewpoint (RAAML scaffold + the hard stop)

This file is where the discipline rule bites hardest. The security viewpoint is
**scaffolding plus the structural half** — built here — with the **analytical
half left empty** for threat-modeler. Read the hard-stop section before populating
anything.

## RAAML version pin

RAAML (Risk Analysis and Assessment Modeling Language, OMG) splits across versions:

- **RAAML 1.0** (final, Dec 2022) — **safety + reliability only**. Carries
  structural and safety/reliability profiles (Item, Asset, Loss, Impact; FTA,
  FMEA, STPA, GSN). **No security stereotypes.**
- **RAAML 1.1** (**Beta1**) — adds the **security** analysis extensions
  (Threat, ThreatActor, Vulnerability, Weakness).

**Pin:** use **RAAML 1.1 beta** for the security stereotypes, and keep the
structural stereotypes (Item, Asset, Loss, Impact) on **1.0-stable** ground.

> ⚠️ **Beta risk.** RAAML 1.1 is beta; its security stereotype set may change
> before final. Import it in an isolated package (`assets/raaml-profile-stub.sysml`)
> so a version bump is a one-file change. Do not scatter 1.1 stereotypes through
> the model. If 1.1 stereotypes are unavailable in the target tool, fall back to
> declaring the four security stereotypes as local profile extensions named
> identically, and leave a `// RAAML-1.1-pending` marker.

## What this skill populates: the structural half

Set up the profile and fill **only** the structural elements:

- **`Item`** — an element in scope of analysis (the thing under consideration).
- **`Asset`** — a protected element, carrying **\*-ility value attributes**
  (confidentiality, integrity, availability, and other -ilities) as owner-stated
  levels. Assets get **AS#** IDs (canonical scheme, `handoff.md`); asset
  *measures* get **ASM#**.
- **`Loss`** — a stakeholder-relevant loss (what bad outcome matters). Tied to
  indirect assets / harm targets from the concept stage (`lifecycle.md`).
- **`Impact`** — the consequence dimension, carrying **owner-stated FIPS-199
  five-axis categorization** (the impact *levels* per security objective). This
  is **categorization**, not risk: an owner-stated property, not an analyst
  derivation (see the categorization-vs-risk row in `SKILL.md`).

These are facts about the system the owner asserts. Populate them from the model
and the owner's statements.

## What this skill leaves empty: the analytical half

Create the stereotypes as **empty scaffolding only**, ready for threat-modeler to
populate — never instantiate them with content:

- **`Threat`** — leave empty. Enumerating threats is the hard stop.
- **`ThreatActor`** — leave empty. (Supplier-as-actor persona is threat-modeler's.)
- **`Vulnerability`** — leave empty.
- **`Weakness`** — leave empty. (CWE mapping is threat-modeler's.)

Wire the relationships' *shapes* (an Asset *can be* affected by a Threat; a
Vulnerability *can be* a Weakness instance) so the viewpoint is structurally
ready — but populate **zero** instances.

## The hard stop

> You have built the security viewpoint when the structural half is populated and
> the analytical half is empty scaffolding. **Stop there.** To go further — to
> name a threat, score a risk, choose a control, build an attack tree, or apply
> STRIDE/LINDDUN/CAPEC — **invoke threat-modeler**, handing it the Q1
> (`handoff.md`).

Concretely, the moment a request would have you:

- write a `Threat`, `ThreatActor`, `Vulnerability`, or `Weakness` *instance*, or
- assign a likelihood, risk score, or CVSS/AV/PR/AC value, or
- select a mitigation, control, or crypto suite, or
- answer "what can go wrong"

— you are over the line. Produce the security-ready model and say: *"To analyze
this, use threat-modeler; here is the Q1."* This keeps the skill excellent at the
security-relevant description and silent on threat enumeration.
