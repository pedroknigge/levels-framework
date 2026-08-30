# LEVELS Framework — Scoring Details and Edge Cases (v1.2.0 compatible)

## Decision Rules (expanded)

Apply in strict order. The first applicable rule sets the floor. You may go higher with justification; you may not go lower without explicit acceptance of risk.

1. **Safety / Money / External Users**  
   If blast radius touches users, money, or safety → minimum Level 4.  
   Level 5 only when failure cost is extreme and measurable (security-critical, medical, high-value financial).

2. **Long-lived shared infrastructure**  
   Libraries, core services, public APIs with years of expected life and rotating owners → default Level 4.

3. **Scale uncertainty**  
   “Unknown but growing” or already large → minimum Level 3. Prefer Level 4 boundaries so growth does not force a rewrite.

4. **High change + shared ownership**  
   Prefer a simple (Level 2–3) core with Level 4 seams. Avoid deep Level 5 cleverness that becomes rigid under frequent change.

5. **Extreme time pressure**  
   Minutes or a few hours → start at Level 1–2. Record the debt. Escalate only after a working version exists and evidence appears.

6. **Disposable / personal**  
   Lifespan ≤ days and blast radius = only me → Level 1 or 2 is rational and preferred.

## Signals for Assessment

Use these concrete signals when assessing existing code:

**Level 1 signals**
- Nested loops over full domain with no early exit or indexing
- No input validation beyond what the language forces
- “It works on the sample”
- Magic numbers, copy-paste, no abstraction

**Level 2 signals**
- Clear control flow and naming
- Appropriate basic collections
- Simple early returns / guards
- Minimal but present validation

**Level 3 signals**
- Asymptotic improvement over naive (memoization, better algorithms, indexing)
- Caching or batching that is justified by measured or expected load
- Careful constant-factor attention

**Level 4 signals**
- Structured error types and recovery strategies
- Timeouts, circuit breakers, or back-pressure
- Logging / metrics / tracing at decision points
- Configurability of important knobs
- Explicit handling of partial failure and invalid input
- Documentation of invariants and failure modes

**Level 5 signals**
- Explicit invariants that are checked or proven
- Formal specifications or model-checked core
- Adversarial / fuzz / property-based testing as primary
- Designs that make entire error classes impossible by construction
- Extreme fault tolerance or consensus mechanisms

## Edge Cases

- **Legacy code that is Level 1 but critical**  
  Do not pretend it is Level 4. Assess honestly, then decide whether the current change is the right moment to raise the level of the touched surface.

- **Generated code or AI-written code**  
  Treat it as Level 1–2 until reviewed. The framework still applies; generation speed does not change the required level.

- **Removal of Level 4/5 code**  
  Removing robustness is a deliberate de-escalation. Document why the lower level is now acceptable.

- **Conflicting signals**  
  When lifespan says Level 2 but blast radius says Level 4, blast radius wins.

- **Unknown context**  
  Default to Level 4 for anything that might be shared or long-lived. It is cheaper to simplify later than to retrofit robustness.

- **Mid-work evidence change**  
  If measurements, incidents, or new requirements appear, stop and re-declare TARGET LEVEL before continuing. Silent drift is the main failure mode of agents using this framework.

## Quick Self-Check Questions for Agents

Before declaring a level, ask:
- If this fails in production next week, what is the real cost?
- Who will read or modify this code in six months?
- Am I adding complexity that has no current measured need?
- Can I achieve the same robustness with a simpler outer shell?
- Have I written clear Non-goals so I do not keep expanding scope?
