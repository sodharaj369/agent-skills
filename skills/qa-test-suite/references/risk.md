## 6. Risk assessment and prioritization

### 6.1 Priority versus risk and severity

| Concept | Scale | Where it is used |
|---|---|---|
| Test-case Priority | `High`, `Medium`, `Low` | Every test case, tag, and traceability field |
| Risk impact | Low, Medium, High, Critical | Risk analysis tables only |
| Defect severity | for example Critical, High, Medium, Low | Exit criteria and defect reporting only |

### 6.2 Priority definitions

- **High:** critical business flows, payment and pricing, data integrity, major integrations, security-sensitive behaviour, and high-impact regression risks.
- **Medium:** standard functional testing, important validations, negative scenarios, normal regression coverage.
- **Low:** cosmetic issues, minor usability concerns, low-impact edge cases.

Assess each scenario independently. Do not assign High to most cases merely because they are regression tests. Retain valid source priorities when appropriate.

### 6.3 Mapping existing priorities

Map thoughtfully and report the mapping used. Default mapping, unless risk review justifies otherwise:

| Source value | Output |
|---|---|
| Critical, Blocker, Highest, P0, P1 | `High` |
| High, Major | `High` (or `Medium` if risk review shows low impact) |
| Medium, Normal, P2 | `Medium` |
| Low, Minor, Trivial, P3 | `Low` |
| Unknown or missing | Assess by risk; note in Notes |

Never output the source label in the Priority column. Preserve it in Notes when useful (for example `Source priority: Critical`).

### 6.4 Risk assessment matrix

Illustrative format and scoring (numbers are heuristics, not requirements):

```markdown
| Risk ID | Risk Description | Likelihood | Impact | Score | Mitigation   |
|---------|------------------|------------|--------|-------|--------------|
| R-01    | <risk>           | Medium     | High   | 6     | <mitigation> |

Likelihood: Low (1), Medium (2), High (3)
Impact: Low (1), Medium (2), High (3), Critical (4)
Score = Likelihood x Impact
Priority heuristic: Score >= 6 = High, 4-5 = Medium, < 4 = Low
```

Recalculate every score from the stated inputs and check the arithmetic (the original sample contained a Low x Critical row scored 8 instead of 4). Present any scoring scheme as a heuristic to calibrate with the team.

### 6.5 Optional scenario-level calculator (illustrative heuristic)

Use only to make prioritization consistent. The weights and cut-offs below are not approved requirements and must be calibrated. Output is always `High`, `Medium`, or `Low`.

```
businessImpact (1-5): from story priority (critical=5, high=4, medium=3, low=2);
                      payment-related => 5; authentication-related => at least 4
failureLikelihood (1-5): boundary=4, negative=3, implicit=3, positive=2
complexity (1-5): default 2; payment-related=5; data AND auth related=4
riskScore = 0.5*businessImpact + 0.3*failureLikelihood + 0.2*complexity
priority  = High if riskScore >= 3.5; Medium if >= 2.5; otherwise Low
```

The payment, auth, and data flags must come from the supplied requirements, not guesses. If everything comes out High, recalibrate and make sure the inputs vary by scenario instead of defaulting to maximum values. A story-level priority of `critical` maps to test-case `High`.

The plan heuristic (Section 6.4, High at score 6) and this calculator (High at 3.5) use different scales. Use one scheme consistently within a deliverable, name it, and state that it is illustrative.

### 6.6 Prioritized execution order

High-risk and data-integrity scenarios run first. Within a priority, run smoke and positive paths before edge cases. Every generated test has a priority; a flat unprioritized list is not acceptable.
