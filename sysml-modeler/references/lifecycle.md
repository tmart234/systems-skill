# Lifecycle, viewpoints, and where security/safety hook in

This skill owns the **system model** across the lifecycle. Security (SecEP) and
safety (SafEP) are parallel processes that **hook into** the model at defined
points. Knowing *where* they attach is in scope; doing their analysis is not.

## Multi-V (Hintze three-V)

Hintze frames system development as three parallel, interacting V-models:

- **SEP** — Systems Engineering Process. Owns the system model (this skill).
- **SecEP** — Security Engineering Process. Reads the model, produces security
  artifacts, writes requirements back (threat-modeler).
- **SafEP** — Safety Engineering Process. Reads the model, produces safety
  artifacts (hook-only here; see non-goal below).

The three Vs share the **left side** (the model — definition, decomposition) and
re-converge on the **right side** (verification — the V&V matrix; see
`requirements-traceability.md`). The model is the shared spine; SecEP and SafEP
descend their own left legs from it and feed their verification activities back
into the SEP V&V matrix.

```
        SEP (this skill, owns the model)
       /  \
      /    \  ← decomposition          integration/V&V →
     /      \
   SecEP    SafEP   (hook left at definition; feed right at verification)
```

## ISO 15288 phases (where hooks attach)

| 15288 stage | SEP work (this skill) | Hook point |
|---|---|---|
| Concept | stakeholder needs, operational analysis (Arcadia OA) | SecEP: indirect assets, stakeholders as harm targets; SafEP: hazards-of-concern |
| Development | architecture (SA/LA/PA), decomposition, requirements | **primary hook** — emit the Q1 (`handoff.md`); ingest SR-### back |
| Production / Utilization / Support | configuration snapshots, modes/phases | SecEP: per-phase attack surface; SafEP: operational hazards |
| Retirement | decommissioning model | SecEP: data-at-rest/disposal assets |

The **Development** stage is where the loop runs: this skill produces the
normalized model, threat-modeler analyzes, SR-### flow back as traced requirements.

## ISO 42010 viewpoints

ISO/IEC/IEEE 42010 frames an architecture description as a set of **views**
governed by **viewpoints**, each addressing **stakeholder concerns**. This skill
sets up the viewpoints; the security viewpoint is one of them.

- Define viewpoints in the `Viewpoints` package (`sysml-v2.md`).
- The **security viewpoint** (`security-viewpoint.md`) frames the concern "what
  must be protected and where security attaches" — a *structural* concern.
- The **information-pathways viewpoint** (`domains-and-pathways.md`) is the view
  that gets projected to a DFD for threat-modeler.
- Viewpoints carry the *concern* and the *stakeholder*; they do **not** carry the
  threat analysis. A viewpoint says "here is where to look"; threat-modeler says
  "here is what is wrong."

## Safety: non-goal with a hook

Safety will constantly brush against this skill — FHA, PSSA, FMEA, STPA-safety,
and RAAML carries all of these as profiles. **Defer safety depth.** The rule:

- **In scope:** know the hook points (concept-stage hazards, development-stage
  FHA/PSSA attachment, FMEA on the decomposition, the safety viewpoint scaffold),
  and tag where they attach.
- **Out of scope:** performing FHA/PSSA/FMEA, deriving safety requirements,
  running STPA. STPA — including STPA-Sec — lives in threat-modeler.

If a request asks for safety analysis depth, surface the hook ("the FHA attaches
here; the safety viewpoint scaffold is ready") and stop. Flagging safety as an
explicit non-goal here is what keeps it from silently creeping in.
