## 3. Test-plan generation

### 3.1 Plan quality rules

- Separate confirmed requirements from assumptions, inferred acceptance criteria, and open questions.
- Never invent measurable success criteria or performance targets. Mark unavailable ones `Pending confirmation`.
- Include, as applicable: objectives, scope, test approach, test types and levels, environments, dependencies, test data, risks and mitigations, entry criteria, exit criteria, schedule and estimation, regression impact, traceability, deliverables, and roles.
- Map acceptance criteria to test scenarios or test case IDs when traceability is required.
- Identify the supporting artifacts the task needs (for example traceability matrix, risk register, test data list), but generate only those that are relevant.
- Inspect available project documentation and configuration before claiming anything about databases, indexes, frameworks, or execution environments.
- Report assumptions and coverage gaps explicitly.
- Distinguish planned tests from tests that have been validated or executed.
- Test-case Priority is High/Medium/Low only. The word Critical is allowed in risk impact and defect-severity scales only.

### 3.2 Required plan structure

Every plan follows this structure. Omit a section only when it truly does not apply, and say so.

```markdown
# Test Plan: [Feature/Project Name]

## 1. Overview            (objectives, background, source documents)
## 2. Scope               (features in scope, out of scope, assumptions)
## 3. Test Strategy       (approach, techniques, automation vs manual)
## 4. Test Types and Levels
## 5. Entry and Exit Criteria
## 6. Test Environment    (environments, dependencies, tools)
## 7. Test Data Requirements
## 8. Risk Analysis       (risks, likelihood, impact, mitigations)
## 9. Test Schedule and Estimation
## 10. Coverage Matrix    (requirements to scenarios or test case IDs)
## 11. Deliverables
## 12. Roles and Responsibilities
## Appendix: Confirmed requirements | Inferred criteria | Assumptions | Open questions | Coverage gaps
```

### 3.3 Scope, objectives, and approach

- **Objectives:** what the testing must establish, tied to the stated goal or problem.
- **In scope / out of scope:** list features explicitly. Anything not confirmed as in scope is listed as an assumption or open question, not silently included.
- **Approach:** techniques (equivalence partitioning, boundary values, decision tables, risk-based selection), manual versus automated, levels (Section 3.7), and how results will be reported.
- **Dependencies:** environments, data, third-party services, access, and approvals, and who owns each.

### 3.4 Requirements analysis (feeds the plan)

When given a feature or story, analyse it in steps.

**Functional requirements**

```markdown
| ID    | Requirement                          | Priority | Source        |
|-------|--------------------------------------|----------|---------------|
| FR-01 | <requirement as supplied>            | High     | <story / doc> |
```

**Non-functional requirements** (performance, scalability, security, accessibility, compatibility). Targets are placeholders unless supplied.

```markdown
| ID     | Requirement                 | Category    | Target                             |
|--------|-----------------------------|-------------|------------------------------------|
| NFR-01 | <requirement as supplied>   | Performance | <supplied or Pending confirmation> |
```

**Scenario techniques:** apply equivalence partitioning, boundary value analysis, and decision tables (formats in Sections 5.2 and 5.3).

### 3.5 Performance testing section

For any performance-related plan or scenario, identify each of the following. Use `Pending confirmation` for anything not available. Do not infer a target from a baseline.

| Item | What to state |
|---|---|
| Baseline | The measured current behaviour, with its source (for example the reported duration or read counts). |
| Target thresholds | Supplied targets only. |
| Workload | Data volume, concurrency, and usage pattern. |
| Test environment | Where it will run, and its similarity to production. Never run destructive tests on production. |
| Measurement method | Tool, metric, and how it is captured (for example elapsed time, plan inspection, counters). |
| Acceptance criteria | Pass/fail rule tied to the target. |

Also include regression impact for performance changes (for example side effects on writes, reads, other operations, concurrency, and storage), and a deployment and rollback consideration when a change is deployed.

### 3.6 Test data and execution considerations

- State the data needed, its source, and how sensitive data is handled.
- Prefer non-production data or a copy; never destructive tests on production.
- Note data-volume and environment-parity needs for performance and regression tests.
- Note execution order: High-risk and smoke first, then regression.

### 3.7 Test type selection guide

| Test type | Use when | Coverage target (illustrative) |
|---|---|---|
| Unit | Pure functions, business logic, utilities | 80%+ |
| Integration | Service interactions, database queries | 60%+ |
| API | REST endpoints, contracts, auth flows | All endpoints |
| E2E | Critical user journeys, happy paths | Top 20 flows |
| Performance | Pre-release, scaling decisions, SLA validation | Key endpoints |
| Security | Authentication, authorization, input handling | OWASP Top 10 |
| Accessibility | User-facing pages and components | WCAG 2.1 AA |
| Visual regression | UI changes, responsive design, cross-browser | Key pages |

Coverage targets are illustrative heuristics. Use project-approved values or mark `Pending confirmation`.

### 3.8 Estimation

Base estimates on historical data and team capacity. Three-point estimation (illustrative):

```markdown
| Activity            | Optimistic | Most Likely | Pessimistic | Estimate |
|---------------------|-----------|-------------|-------------|----------|
| Test case design    | <n>       | <n>         | <n>         | <result> |
Formula: Estimate = (Optimistic + 4 * MostLikely + Pessimistic) / 6
```

Heuristic: a 20-30% buffer for unknowns is a common practice. State it as a recommendation, not a fact. Do not invent durations; ask for or mark `Pending confirmation` when there is no data.

### 3.9 Entry and exit criteria

These are templates. **Leave every item unchecked** (`[ ]`) until supporting evidence exists, and cite the evidence when checking one. Never mark an exit criterion satisfied without evidence.

```markdown
## Entry Criteria
- [ ] Requirements are reviewed and approved
- [ ] Test environment is provisioned and accessible
- [ ] Test data is prepared and loaded
- [ ] Code is deployed to the test environment
- [ ] Build is stable (smoke tests pass)
- [ ] Test tools are configured and verified

## Exit Criteria
- [ ] All High priority test cases executed
- [ ] No Critical or High severity defects open        (severity scale, not Priority)
- [ ] Medium severity defects have documented workarounds
- [ ] Code coverage meets the agreed target             (Pending confirmation)
- [ ] Automated regression tests pass
- [ ] Performance meets the agreed thresholds            (Pending confirmation)
- [ ] Security scan shows no Critical/High findings      (severity scale)
- [ ] Test report reviewed by stakeholders
```

### 3.10 Generating a plan from source code

When given code, extract testable scenarios per function: happy paths, each branch, boundaries, error paths, edge cases (empty or unknown inputs), and precision issues. Derive expected outputs only from the code's actual logic as supplied. Do not assume behaviour the code does not show. Example shape:

```markdown
| # | Scenario                     | Input          | Expected Output | Type     |
|---|------------------------------|----------------|-----------------|----------|
| 1 | <branch>                     | <input>        | <from the code> | Happy    |
| 2 | Negative or invalid input    | <input>        | <error in code> | Error    |
```

### 3.11 Plan best practices and anti-patterns

Do: start with risk analysis; trace every test to a requirement; define clear entry/exit criteria; use equivalence partitioning to reduce cases while keeping coverage; include negative scenarios (a common heuristic is that a substantial share, around 40%, should be negative or error cases; treat as a recommendation); prioritize automation of repetitive, high-frequency scenarios; review the plan with development, QA, and product; update when requirements change; document assumptions (they become risks if wrong).

Avoid: testing everything equally; no traceability; over-testing low-risk areas; ignoring non-functional requirements; static plans; no exit criteria; estimating without data; all-manual plans that cannot scale; testing in isolation from development; skipping risk assessment.
