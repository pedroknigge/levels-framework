# LEVELS Framework — Examples and Anti-Patterns (v1.2.0 compatible)

## Concrete Examples

### Example A — One-off data cleanup script
- Lifespan: hours
- Blast radius: only me
- Scale: moderate but finite
- Change frequency: never
- Time pressure: hours
- Ownership: only me

```
TARGET LEVEL: 2 (Simple / Direct)
Justification: Disposable personal script, hours lifespan, only me, never changes.
Non-goals: No elaborate error hierarchies, no configurability, no metrics, no formal validation beyond basic checks.
Assumptions: Will be deleted or archived after the one-time run.
Re-evaluate if: Never (or if reused for production data).
```

Agent is forbidden from adding production-grade structure.

### Example B — Internal API used by three services
- Lifespan: months–years
- Blast radius: team + downstream services
- Scale: moderate, may grow
- Change frequency: occasionally
- Ownership: rotating team

```
TARGET LEVEL: 4 (Robust / Production)
Justification: Shared by multiple services, months-years lifespan, rotating ownership.
Non-goals: No formal verification, no extreme adversarial hardening.
Assumptions: Load remains moderate; growth will be gradual.
Re-evaluate if: Traffic grows 5–10x or a fourth critical consumer is added.
```

Must include structured errors, timeouts, basic metrics/logging, clear contracts. Core logic can stay Level 2–3 (hybrid pattern).

### Example C — Core authentication / payment library
- Lifespan: years
- Blast radius: security-sensitive / money
- Scale: large or growing

```
TARGET LEVEL: 4 minimum, selective Level 5 on critical invariants
Justification: Money + security blast radius, long lifespan, high scale.
Non-goals: Full formal verification of the entire library (too costly); apply Level 5 only to the core auth/payment decision paths.
Assumptions: Regulatory requirements exist but are standard.
Re-evaluate if: New high-value attack surface appears or formal certification is required.
```

Clear security invariants, thorough adversarial tests, careful error handling. Full formal verification only if cost of breach justifies the investment.

### Example D — Assessing existing code
Given a module that has:
- Nested loops with no caching
- Basic try/except that just logs and continues
- No timeouts, no structured errors, no metrics
- Clear variable names and simple control flow

```
ASSESSED LEVEL: 2 (Simple / Direct) with some Level 1 characteristics
Evidence: Clear naming and control flow (L2), but nested loops without indexing, weak error handling, no observability (L1 signals).
Gaps to Level 4: structured error types, timeouts, observability, deeper input validation.
Over-engineering signs: none.
Recommended action: Raise to Level 4 only if this module is now on a critical path or shared more widely.
Confidence: High
```

### Example E — Frontend feature (new)
- Lifespan: months–years
- Blast radius: external users
- Scale: moderate
- Change frequency: frequently
- Ownership: rotating frontend team

```
TARGET LEVEL: 4 (Robust / Production) with hybrid
Justification: User-facing, frequent changes, team ownership.
Non-goals: No extreme performance micro-optimizations, no formal UI verification.
Assumptions: Design system and existing error boundaries already provide some Level 4 shell.
Re-evaluate if: Feature becomes critical conversion path or accessibility requirements tighten.
```

Prefer Level 4 shell (error boundaries, loading/error states, accessibility, analytics) + Level 2–3 component logic.

## Common Anti-Patterns

1. **Silent escalation** — Agent starts adding caching, fancy abstractions, or formal checks without declaring a higher level.
2. **Premature Level 5** — Reaching for verification, complex invariants, or extreme generality before Level 4 basics exist.
3. **Level 1 on shared code** — Shipping brute-force solutions into a codebase owned by a team.
4. **Ignoring blast radius** — Treating a money or safety path as Level 2 because “it is just a small change.”
5. **Over-hardening stable code** — Spending Level 5 effort on a rarely-changed internal tool that already works.
6. **No non-goals** — Leaving the contract vague so the agent keeps expanding scope.
7. **Assessing without evidence** — Claiming a level without pointing to concrete code signals (error handling style, complexity, observability presence, etc.).
8. **Level inflation for impressiveness** — Choosing higher levels to look sophisticated rather than to match real constraints.
9. **Level deflation under false urgency** — Claiming extreme time pressure when the real constraint is preference for speed over correctness on a shared path.

## Hybrid Pattern (recommended default for most production code)

- **Outer shell = Level 4**: public API, error types, validation, timeouts, logging/metrics, configuration, partial failure handling.
- **Inner core = Level 2 or 3**: clear algorithms, sensible data structures, performance where measured.

This gives robustness where it matters most while keeping the interesting logic readable and cheap to change.
