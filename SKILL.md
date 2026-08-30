---
name: levels-framework
description: Decision heuristic for choosing solution quality level (1 Naive to 5 Hardened) when creating, updating, changing, or removing features/code with any AI agent. Also assesses current level of existing code. Triggers include levels framework, target level, assess code level, LEVELS decision, coding levels, solution level for feature, robustness level, decide LEVELS, framework de niveles, niveles de calidad, nivel de solución, nivel objetivo, evaluar nivel de código, LEVELS, analizar nivel de código.
---

# Levels Framework (LEVELS) v1.2.0

Apply this framework **before** writing, changing, or removing any significant code. It forces an explicit target quality level so agents do not default to over-engineering or under-engineering.

## Core Principle

Declare a **TARGET LEVEL** before substantial work. All design, implementation, and review decisions are judged against that declaration. Escalate or de-escalate only with explicit justification and evidence.

The cheapest correct solution that matches real constraints is the goal — not the most sophisticated one.

## The Five Levels

| Level | Name                  | Dominant Goal                          | Agent Behavior                                      | Cost    |
|-------|-----------------------|----------------------------------------|-----------------------------------------------------|---------|
| 1     | Naive / Brute-force   | Fastest correct-on-happy-path          | Direct translation of requirements, minimal structure | Lowest  |
| 2     | Simple / Direct       | Clean, readable, obviously correct     | Sensible data structures, clear control flow, basic validation | Low     |
| 3     | Efficient / Optimized | Good performance under expected load   | Better algorithms, caching, reduced asymptotic complexity | Medium  |
| 4     | Robust / Production   | Survives real inputs, failures, ops    | Structured errors, observability, edge cases, configurability, timeouts, partial failure handling | High    |
| 5     | Hardened / Principled | Strong guarantees, formal properties   | Invariants, verification, extreme fault tolerance, adversarial resilience | Highest |

**Level 5 is rare.** Use only when failure cost is extreme and measurable (security-critical systems, high-value financial, safety).

## Quick Decision Matrix

Use this for rapid orientation. Full process still required for non-trivial work. First matching row sets the **minimum** level.

| Blast Radius \ Lifespan     | ≤ days (disposable) | Months          | Years / permanent     |
|-----------------------------|---------------------|-----------------|-----------------------|
| Only me                     | 1–2                 | 2–3             | 2–3                   |
| Small team                  | 2                   | 3               | 3–4                   |
| Users / money / safety      | 4                   | 4               | 4 (selective 5)       |

**Important:** Blast radius rule always takes precedence. Short lifespan only allows temporary lower levels when combined with extreme time pressure **and** explicit technical debt recording.

**Modifiers (apply after matrix):**
- Large or unknown-but-growing scale → raise by ~1 (usually prefer Level 4 boundaries)
- High change frequency + shared ownership → prefer **hybrid** (Level 2–3 core + Level 4 shell)
- Extreme time pressure (minutes/hours) → start 1–2, record technical debt, escalate only with evidence
- Long-lived library / public API / critical path → default 4

**Hybrid is the recommended default for most production code**: Level 4 outer shell (API, errors, validation, timeouts, observability, config) around a Level 2–3 core.

## Mandatory Process

### 1. Context Intake

Answer these questions (infer when reasonable; ask only if critical information is missing):

1. **Lifespan** — hours / days / weeks / months / years / permanent
2. **Blast radius** — only me / small team / external users / money / safety-critical
3. **Scale & load** — tiny / moderate / large / unknown-but-growing
4. **Change frequency** — never / rarely / occasionally / frequently
5. **Time pressure** — minutes / hours / days / none
6. **Ownership** — original author only / rotating team / open source / unknown

Optional: Regulatory / compliance / high security sensitivity?

### 2. Decide Target Level

Apply rules in strict order. First matching rule sets the *minimum* recommended level. Going higher requires justification; going lower requires explicit risk acceptance.

1. Blast radius includes users, money, or safety → **minimum Level 4**
2. Lifespan ≤ days **and** blast radius = only me → Level 1 or 2
3. Extreme time pressure (minutes / few hours) → start at 1–2, escalate only on evidence
4. Scale is large or unknown-but-growing → minimum Level 3 (usually prefer 4 boundaries)
5. High change frequency **and** shared ownership → prefer hybrid (2–3 core + 4 seams). Avoid rigid Level 5.
6. Critical path, library, public API, or long-lived infrastructure → default Level 4
7. Otherwise → Level 2 or 3

When in doubt about shared or long-lived code → default to Level 4 (cheaper to simplify later than retrofit robustness).

### 3. Explicit Declaration (required before coding)

Always output this block:

```
TARGET LEVEL: N (Name)
Justification: [1-3 sentences referencing the context answers]
Non-goals: [what we deliberately skip]
Assumptions: [key inferences made about context]
Re-evaluate if: [concrete triggers — e.g. "scale exceeds X", "first production incident", "new regulatory requirement"]
```

This is the contract. Non-goals are as important as the level itself.

### 4. Document the Decision (recommended)

In code, leave a short durable note near the top of the changed module or in a nearby ADR:

```
// LEVELS: TARGET 4 (Robust/Production)
// Justification: Shared internal API used by 3 services, months-years lifespan.
// Non-goals: No formal verification, no micro-optimizations beyond measured needs.
// Re-evaluate: if traffic grows 10x or ownership rotates to another team.
```

For multi-file or architectural changes, prefer a short ADR.

### 5. Implementation Discipline

- Stay inside the declared level. Do not silently drift higher (over-engineering) or lower (cutting corners).
- Prefer incremental escalation: working version first, then raise level only where evidence demands.
- If new evidence appears (measurements, new edge cases, changed requirements, incidents), **re-declare** explicitly before changing direction.

### 6. Review Gate

After implementation or change:

- Does the result meet the declared level?
- Are any parts higher than necessary? Propose simplification.
- Are there gaps below the declared level? Fix them or explicitly accept the residual risk.
- Is the decision still documented and accurate?

## Usage Modes

### New Feature / Greenfield
Full process → declare TARGET LEVEL → implement only what the level requires → review gate.

### Update / Change Existing Code
1. Assess current level of the affected surface (see Assessment).
2. Decide whether the change requires higher, same, or lower target.
3. Declare the TARGET LEVEL for *this change*.
4. Implement the delta at that level. Do not raise surrounding code unless the change itself demands it.

### Remove Code
Assess level and dependencies of the code being removed. Prefer surgical removal that preserves the level of remaining code. Document any intentional lowering of robustness.

### Assess Existing Code ("what level is this?")
Produce:

```
ASSESSED LEVEL: N (Name)
Evidence: [concrete signals from the code]
Gaps to next level: [what would be required to reach N+1]
Over-engineering signs: [parts that exceed practical need]
Recommended action: [keep / simplify / harden specific parts]
Confidence: High / Medium / Low
```

**Lightweight Assessment Checklist (signals):**
- **L1**: Nested loops no indexing, magic numbers, "works on sample", almost no validation
- **L2**: Clear naming & control flow, basic guards, sensible collections
- **L3**: Better algorithms / caching / asymptotic improvement justified by load
- **L4**: Structured errors, timeouts, observability, config, partial failure handling, explicit invariants documentation
- **L5**: Checked/proven invariants, formal specs, adversarial/property testing as primary, designs that make error classes impossible

## When to Lighten or Skip

- Pure one-liner or trivial config change with zero blast radius → may skip formal declaration.
- User already explicitly specified the desired level → respect it and record.
- Pure documentation or non-executable content → framework optional.

Still recommended for any change that touches shared logic, error paths, or performance-sensitive code.

## Agent Prompt Snippet

When starting any coding task, follow:

```
Apply the LEVELS framework (v1.2.0).
1. Answer the six context questions (infer reasonably).
2. Use the Quick Decision Matrix + ordered rules to choose minimum level.
3. Declare TARGET LEVEL with Justification, Non-goals, Assumptions, and Re-evaluate if.
4. Prefer Hybrid (L4 shell + L2/3 core) for production work.
5. Only then design and implement. Stay accountable to the declared level.
6. Re-declare explicitly if evidence changes.
```

## Key Nuances for Agents

- Agents default to Level 3 and especially Level 5. This framework exists to give permission (and obligation) to stay at Level 2 when that is correct.
- Readability and maintainability usually peak at Levels 2–4.
- Future maintainers (human or agent) benefit enormously from the recorded decision.
- Hybrid solutions are almost always better than pure Level 4 or pure Level 5 for normal production code.
- Level 5 should be the exception, not the aspiration.
- Non-goals are as important as the chosen level — they prevent scope creep.

## References

- Detailed examples and anti-patterns: `references/examples-and-antipatterns.md`
- Full scoring signals and edge cases: `references/scoring-details.md`
