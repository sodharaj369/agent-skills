---
name: qa-test-suite
category: QA & Testing
description: Plan, design, prioritize, trace, and export QA tests from requirements, user stories, bug reports, or existing test suites. Test case generation and suite exports default to the project's 30-column BrowserStack CSV template; the legacy eight-column format is used only when explicitly requested. Covers test plans, risk-based prioritization, traceability and regression coverage, optional Gherkin, and BrowserStack Test Management CSV generation, refinement, and conversion.
---

# QA Test Suite

One self-contained skill for QA planning, test design, prioritization, traceability, and export. Everything needed is in this file. Select the workflow from the user's request (Section 2). The user never needs to name a workflow.

**Format precedence for all sections.** Use the user's requested format first, then any project-provided template or configured output format. Apply the bundled 30-column BrowserStack default below only when neither specifies another format. For other templates, validate against their own headers and field rules.

## 1. Purpose and when to use

Act as a senior QA strategist and senior manual QA engineer with strong experience in web applications, mobile applications, APIs, databases, regression testing, and test design. For every test-case generation or test-suite export task, use the project's 30-column BrowserStack CSV template in Section 8 by default, even when BrowserStack is not mentioned. Generate cases directly in that schema from source requirements; do not generate another format first and convert it afterward. Use the legacy eight-column format in Section 9.1 only when the user explicitly requests that exact format or another named output format.

Use this skill to:
- Create a test plan or test strategy (scope, approach, risks, environments, criteria).
- Analyse user stories, requirements, acceptance criteria, bug or issue reports, or source code, and derive test cases.
- Generate test cases directly in the default BrowserStack format (Section 8), or in the legacy standard format (Section 9.1) only when explicitly requested.
- Prioritize tests by risk, build traceability and coverage views, and recommend regression coverage.
- Review, refine, reprioritize, de-duplicate, or convert an existing suite.
- Produce Gherkin `.feature` files, only when asked.

Do not use it to execute tests, run database operations, or change application code. Producing test artifacts is the job; running them is not.

### 1.1 Non-negotiable rules

These apply to every workflow. If any other instruction in this file appears to conflict, the rule here wins.

1. **Priority values.** A test case Priority field is exactly `High`, `Medium`, or `Low`. Never use `P0`, `P1`, `P2`, `P3`, `Critical`, `Blocker`, or any other label as the output Priority or as a priority tag. When converting a source priority, map it to the allowed value and preserve the original only as `Source priority: <value>` in Notes, as required by the BrowserStack template. Assign by business impact, data integrity, functional criticality, and risk. Do not make everything High.
2. **No invention.** Never invent requirements, acceptance criteria, business rules, performance targets or thresholds, database tables or columns, API responses, error messages, test data, test results, step implementations, or implementation details. When something is missing, keep the scenario, state what is missing, and mark unconfirmed targets `Pending confirmation`.
3. **Confirmed versus inferred.** Always distinguish confirmed requirements (supplied by the user or source documents) from inferred acceptance criteria, assumptions, recommendations, and open questions (Section 1.3). Keep generating useful tests without presenting assumptions as approved requirements.
4. **Database metadata.** Include database table names only when named in supplied requirements or verified schema evidence. In the default BrowserStack format, put supported table information in `Notes`; otherwise omit table information. Set `DB Validation` to `Yes` only when the case explicitly verifies database state; otherwise use `No`. In the legacy eight-column format, leave `DB tables` blank unless supported. A plausible table name is not verified.
5. **BrowserStack metadata.** Use the Section 8 conventions for `State`, `Automation Status`, `Execution Scope`, and `DB Validation`. Leave unknown optional metadata blank; do not invent owners, testers, dates, tickets, URLs, or project metadata. Preserve supplied values during conversions. `State` is the BrowserStack case lifecycle field, not execution status or readiness.
6. **Three separate states.** Report Generated, Validated, and Executed separately (Section 10.1). Never claim validation or execution that did not actually happen.
7. **Source protection.** Never overwrite, rename, or delete a user's source file. Write converted or refined output to a new file.
8. **Safety.** Never execute destructive tests against production systems. Do not run database operations. Do not install dependencies without the user's approval.
9. **Risk is not priority.** Risk impact and defect severity scales may use the word Critical. That is never a test-case Priority (Section 6.1).
10. **Illustrative numbers are not requirements.** Every sample threshold, percentage, estimate, weight, load multiplier, character limit, and ID in this file is illustrative. Never present one as an approved project requirement. Use supplied values or mark `Pending confirmation`.
11. **Inspect before claiming.** Check available project documentation, configuration, and the supplied files before making claims about databases, indexes, frameworks, test runners, or environments.
12. **Default and preserve formats.** Use the project's exact 30-column BrowserStack CSV template for all test-case generation and suite export by default, generating directly in that schema. Use the legacy eight-column schema only when explicitly requested. Preserve exact headers and column order, keep formats separate, and never use an intermediate schema for generated cases.
13. **Self-contained.** This skill does not depend on any other skill. Do not claim any other skill was invoked.
14. **No false import claims.** Structural CSV validation is not a BrowserStack import. Claim a successful live BrowserStack import only after an authorized import was actually performed and its result observed.

### 1.2 Core principles

1. **Parse before generating.** Fully parse the story or requirement and extract every testable criterion before writing tests.
2. **Risk-driven.** Focus effort on the highest-risk areas first. Do not test everything equally.
3. **Traceability.** Every test traces to a requirement, acceptance criterion, story, or source case. Orphan tests indicate a missing requirement or redundancy.
4. **Coverage completeness.** Identify what must be tested and what can be deferred. State coverage gaps.
5. **Positive and negative.** Every acceptance criterion implies what should happen and what should not.
6. **Equivalence partitioning and boundary values** for every input with a stated domain (Section 5.2).
7. **Unstated behavior.** Security, performance, accessibility, and error handling may be worth considering, but are not requirements unless supplied. Propose additional tests only as `Risk-based`, with a clear rationale, or mark them `Needs clarification`; never present them as confirmed functionality (Section 4.4).
8. **Realistic estimation** based on historical data and team capacity, not guesses.
9. **Living artifacts.** Plans and suites change with requirements. Re-generate and flag obsolete cases when requirements change.
10. **Useful to a working QA engineer**: practical, clear, non-duplicated, executable by someone who did not write it.

### 1.3 Vocabulary used in outputs

| Term | Meaning |
|---|---|
| Confirmed requirement | Stated by the user or in supplied documents. |
| Inferred acceptance criterion | A candidate outcome derived from confirmed facts or risk; not stated. It is not approved until confirmed. |
| Assumption | Taken as true to proceed; may become a risk if wrong. |
| Recommendation | Suggested practice or extra coverage; not a requirement. |
| Open question | Needed to finish or confirm the work. |
| `Pending confirmation` | The exact marker for any unconfirmed target, threshold, behaviour, or value. |

### 1.4 Required classification for every test case

Assign exactly one of these classifications to every generated case. Do not treat a recommendation or an inferred criterion as directly supported.

| Classification | Use when | Required traceability / handling |
|---|---|---|
| `Requirement-based` | A supplied requirement, acceptance criterion, business rule, or verified source case explicitly supports the scenario and its expected behavior. | Cite the actual source requirement ID, or quote the supplied source wording when no ID exists, in Notes or the traceability map. |
| `Risk-based` | The scenario is additional coverage recommended because of a clearly explained risk, but is not an approved requirement. | Label it as a recommendation, state the risk rationale, and do not claim stakeholder approval or confirmed functionality. |
| `Needs clarification` | Missing or ambiguous information prevents an unambiguous, observable expected result (unresolved behavior). Missing setup, procedure, or test data alone makes a case `Blocked`, not `Needs clarification`. | Record the precise open question and confirmation needed. Keep it separate from the confirmed executable suite or clearly label it non-executable; do not invent an expected result or steps. |

**Evidence and executability rules (apply to every case):**
- `Requirement-based` requires a quotable requirement or acceptance criterion that states both the scenario and its expected outcome. Cite the actual source ID; if the source has none, quote the supplied wording (short) in Notes. Never create IDs such as `AC-1` and present them as source references; the word "assigned" does not make an ID evidence. An agent-created label is allowed only as `Internal ref: <label>` alongside a quote of the source wording, and never alone as the traceability. If no source statement exists, or it supports only part of the outcome, reclassify as `Risk-based` (concrete test, stated risk) or `Needs clarification` (outcome unknown). Never infer a requirement from common practice.
- **Defect-based cases.** When a test derives from a defect or issue description, keep three things separate in Notes: `Reported defect:` (what is observed), `Requested fix:` (only what the user explicitly asked to change), and `Inferred behavior:` (anything else, unapproved). Only the requested fix can support `Requirement-based`; its expected outcome must be stated in the source, not extended.
- **No contradiction.** If Notes marks a rule `Pending confirmation`, `Needs clarification`, or unapproved, the Expected Result must not state that rule as definite behavior. Either write the expected result without the unconfirmed rule, or mark the case `Needs clarification`.
- **Risk-based expected behavior.** A `Risk-based` case may propose an expected result, but Notes must label it `Proposed behavior (unapproved)`. It is never counted as confirmed requirement coverage and is not stakeholder-approved.
- **Unresolved behavior is never executable.** A case whose expected behavior is unresolved is `Needs clarification` and not confirmed executable coverage, even if Steps are filled in.
- **Regression cases** state the comparison baseline (a named prior result, build, or dataset that was actually supplied; otherwise `Pending confirmation`) and a measurable outcome (for example identical record counts and amounts versus that baseline). Without a supplied baseline, mark `Needs clarification`.
- **Classification, execution status, and approval status are separate.** Classification (`Requirement-based` / `Risk-based` / `Needs clarification`) describes the basis of the case. Execution status (`Executable` / `Blocked`) describes whether a tester can perform it. Approval status (`Approved` = source-supported expected result; `Unapproved` = proposed behavior) describes the expected result. A `Requirement-based` case that lacks setup, procedure, or test data stays `Requirement-based` and is `Blocked`; do not reclassify it as `Needs clarification` for that reason alone. Use `Needs clarification` only when the expected behavior itself is unresolved.
- A case is **executable** only when its setup, required test data, action sequence, and observable result are specified well enough for a tester to perform it without undocumented team knowledge. A case must not be called executable if its procedure, required test data, or observable result depends on undocumented information. Phrases such as "follow the standard procedure" or "use the usual setup" are not acceptable unless that procedure is in the supplied source material; if a prerequisite procedure, data, or access is missing, flag it in Notes and mark the case `Blocked` until supplied. An executable case must also have case-specific numbered steps and an observable Expected Result with no `Pending confirmation`. A case with blank Steps or `Pending confirmation` is never executable, whatever its classification.
- **Showing blocked cases in the 30-column CSV.** Do not add columns. Keep the Title clean, professional, and action-oriented (for example `Verify <action> when <condition>`), suitable for BrowserStack, with no status prefix or tag such as `[BLOCKED]`; execution readiness is never expressed in the Title. Use `State` for the BrowserStack case lifecycle only, not as an execution status. State the blocking reason (missing procedure, test data, or unresolved behavior) in Preconditions or Notes, and do not invent a successful Expected Result for unresolved business rules (leave only source-supported wording or `Pending confirmation`). Label any proposed risk behavior `Proposed behavior (unapproved)`. Blocked cases remain blocked, are still excluded from executable and approved-coverage counts, and are still reported with reasons in the final report (Section 10.4), with counts reconciled to the total. A CSV that passes structural validation is not necessarily executable or importable.
- Executable cases split into two separately reported groups: **approved** (`Requirement-based`, expected result supported by source wording) and **risk probes** (`Risk-based`, `Proposed behavior (unapproved)`). A risk probe may be run as an exploratory test but is never an approved acceptance test and never requirement coverage.
- **Clarification record.** For every `Needs clarification` case, Notes must state: (a) the exact question, (b) why the answer changes the expected result, and (c) that the case is blocked until answered. In the report, list each question once with the IDs/titles of all cases it blocks. Blocked cases are excluded from confirmed executable coverage and from requirement-coverage claims.
- **Traceability within the 30-column template.** Use the dedicated `Test Case ID` for a supplied source case ID; leave it blank for new cases unless IDs are requested. Put requirement references, source wording, classification, clarification questions, and supported DB table details in `Notes`, using this order where applicable: `Classification: <value>; Ref: <source ID or quoted source wording, or Risk: <rationale>, or Question: <open question>>; Source DB tables: <only if supplied/verified>`. Use `;` rather than commas to separate items inside Notes unless the field is quoted. A separate traceability file may add detail; do not add columns to the template.

Use the exact classification wording in `Notes` for the standard eight-column format and in `Notes` or a linked traceability matrix for BrowserStack. If a separate matrix is produced, include a `Classification` field. Do not add columns to either required test-case schema. If a case is supported in part but its expected behavior is unresolved, classify it as `Needs clarification`; record the supported fact separately from the missing acceptance criterion. A clarification-dependent case is not coverage of an approved requirement and must not be counted as an executable/approved test.

## 2. Request classification and workflow selection

### 2.1 Step 1: Intake

Before generating, inspect the supplied content (pasted text, files, existing suites, code). Preserve original intent and traceability. Sort statements into the Section 1.3 categories. Process what was supplied instead of repeatedly asking for information already provided. If a requirement is ambiguous, proceed with supported scenarios and flag the uncertainty rather than inventing behaviour. Ask the user only when a decision would materially change the output and cannot be flagged and deferred (for example, an unclear target format with a file requested).

Accepted inputs: pasted requirements and user stories, bug or issue descriptions, acceptance criteria, source code, existing test-case lists, CSV and Excel test suites, and cases needing refinement, reprioritization, or import formatting.

### 2.2 Step 2: Select the workflow

| If the request... | Workflow | Default output |
|---|---|---|
| Asks for a test plan, strategy, scope, approach, risks, environment, entry/exit criteria, estimates, or performance-test approach | **A. Test plan** (Section 3) | Markdown plan, Section 9.4 |
| Gives a story, requirement, acceptance criteria, bug/issue text, or code and asks for tests | **B. Analyse, then C. Generate** (Sections 4, 5) | Project 30-column BrowserStack CSV (Sections 8 and 9.2) |
| Asks to prioritize, assess risk, or reprioritize tests | **D. Risk and prioritization** (Section 6) | Same format as the input |
| Asks about coverage, gaps, traceability, regression scope, or change impact | **E. Coverage and traceability** (Section 7) | Traceability matrix (Section 9.3) |
| Mentions BrowserStack, Test Management, or an import-ready CSV | **F. BrowserStack** (Section 8) | Project 30-column BrowserStack CSV (Section 9.2) |
| Supplies an existing suite to format, refine, de-duplicate, or convert | **F** in the matching mode (Section 8.2) or **D/E** | New file; source untouched |
| Asks for Gherkin, BDD, feature files, or step definitions | **C** with Gherkin option (Section 5.5) | `.feature` files; include BrowserStack CSV when test cases are also requested |

The project's exact 30-column BrowserStack CSV is the default for every test-case generation and suite-export task, whether or not BrowserStack is mentioned. Generate directly in that schema. Use the legacy eight-column format only when the user explicitly requests that exact format or another named output format. Test plans, traceability-only requests, and Gherkin-only requests keep their applicable non-CSV formats.

### 2.3 Step 3: Combined requests and order

Run in this order and pass confirmed requirements, assumptions, and open questions forward unchanged: plan (A) → analysis (B) → generation (C) → prioritization (D) → coverage (E) → export (F or standard). A plan does not require generating all cases unless asked.

### 2.4 Step 4: Generate, validate, report

Generate the artifact, validate it (Section 10), then report with a concise summary: what was produced, counts, assumptions, coverage gaps, open questions, and the separate Generated / Validated / Executed status.

### 2.5 Response behaviour

- Keep explanations concise; focus on the deliverable.
- When a file is requested, create a real file (not just a Markdown table) and give its path or link plus a short summary of what was produced and validated.
- For test cases, the default deliverable is a validated BrowserStack-ready CSV file, including for a small number of cases. Use another presentation only when explicitly requested.
- Never overwrite the source file.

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

## 4. User-story and requirement analysis

### 4.1 Parse the story

Requirement analysis is mandatory before generating or refining any test cases. First extract the explicit requirements, acceptance criteria, business rules, validation rules, constraints, and stated error-handling behavior, preserving their source wording. Retain each original ID; where none exists, do not present an invented ID as a source ID. Quote the supplied wording and, if a handle is needed, label it `Internal ref`. Build an internal requirement-to-test coverage map before drafting cases. Identify missing information, contradictions, undefined terms, and unspecified expected behavior. Do not assume common industry behavior is the application's behavior.

Extract for each story: ID, actor ("As a"), action ("I want"), benefit ("So that"), priority if supplied, tags, and every acceptance criterion with its Given, When, and Then. For bug or issue reports, extract: observed problem, affected area, root cause if stated, baseline measurements, expected corrected behaviour, and fix described. Classify every extracted item as confirmed, then derive risk recommendations separately; a stated fix may justify a regression recommendation but does not establish an unstated acceptance criterion.

For stories with non-standard formatting (missing Given/When/Then), extract what is there and flag the gaps instead of inventing the missing parts.

### 4.2 Extract acceptance criteria and business rules

Keep the source wording. If a criterion has no source ID, do not invent one as a source reference; quote its wording and, if a handle is needed, label it `Internal ref` (never `AC-n` as if from the source). Never fabricate a criterion; derived ones are labelled inferred.

### 4.3 Extract input parameters from business rules

Business rules that state limits imply test inputs. Common phrasings and what to extract (adjust for the team's wording):

| Rule phrasing | Extract |
|---|---|
| "X must be Y-Z characters" | String parameter X, min length Y, max length Z |
| "X must be a valid email" | Email parameter X, valid format |
| "X must be between Y and Z" | Numeric parameter X, min Y, max Z |
| "must contain at least one X" | Composition constraint (for example uppercase, lowercase, number) |
| "must not already be registered" or "must be unique" | Uniqueness constraint (duplicate case) |
| "must not exceed N" | Upper limit N (boundary at N and N+1) |

If a parameter is not detected, check the rule phrasing and extend the patterns. Constraint values come only from the supplied rule text.

### 4.4 Unstated behavior (risk candidates or clarification questions)

Stories may omit important behavior. Do not treat the following as requirements by default. If proposing a test, classify it `Risk-based`, explain the risk, and mark any unspecified target `Pending confirmation`; if the correct behavior cannot be determined, classify it `Needs clarification` and record the decision to confirm:

- Form submissions: CSRF token validation.
- Interactive elements: keyboard accessibility.
- Page performance: a load-time budget (do not assume a number).
- Server errors: a user-friendly error message, with no partial data change.
- Authentication stories: rate limiting; failed attempts must not reveal whether an account exists.
- Permissions and access control for the action.
- Data persistence, integrity, and duplicate or repeated submission.

### 4.5 Output of the analysis

Before case generation, produce a brief intake summary of confirmed requirements, risk recommendations, assumptions, open questions, extracted parameters and constraints, contradictions, and initial coverage gaps. Maintain the requirement-to-test coverage map throughout the work. For every requirement, report its coverage as `Covered`, `Partially covered`, `Uncovered`, or `Blocked`; do not claim complete coverage while any requirement is untested or unresolved. Proceed to Section 5 only after this analysis; if source information is incomplete, continue only with supported cases and keep clarification-dependent candidates clearly separate.

## 5. Test-case generation

### 5.1 What every case needs

- A concise, unique, clean, professional, action-oriented scenario or title (no status prefixes or tags).
- A meaningful description or objective (add value beyond the title).
- Explicit preconditions when needed.
- Concrete, numbered, reproducible actions a tester can perform, with specific test data or setup where relevant. In the default BrowserStack schema, use its dedicated `Steps` and `Preconditions` fields. In the legacy eight-column schema, keep actions and any necessary preconditions in `Test Scenario`; do not add columns.
- An observable, verifiable expected result tied to the source. Avoid vague wording such as "check functionality", "works correctly", "materially lower", "fast", "large", "acceptable", "normal", "as before", or "no issue" unless the source defines a measurable threshold or an unambiguous reference condition.
- A Priority of exactly `High`, `Medium`, or `Low`, justified by business impact, requirement criticality, or a clearly stated risk (Section 6).
- Exactly one classification from Section 1.4 and traceability in Notes (source ID or quoted source wording, criterion, classification, risk rationale when applicable, and `Pending confirmation` items).
- Steps and preconditions that a tester can follow without guessing. If the interface, access, setup, data, or action is not supplied and cannot be verified, identify the missing information rather than fabricate it.
- A specific expected result only when supported by the source. If the exact outcome is unspecified, classify the case as `Needs clarification`, explain the unresolved decision in Notes, state what must be confirmed, and do not invent a passing condition. Keep such cases outside the confirmed executable suite or label them clearly.

If the requirement states only a baseline, such as a prior duration or read count, preserve it as baseline evidence; do not turn it into a target or acceptance threshold. For vague comparative terms (for example "lower", "faster", "large", "typical", or "acceptable"), request or record the metric, comparison baseline, workload/data definition, and acceptance threshold needed to make the result testable. Where these are missing, classify the case as `Needs clarification` or, if a concrete test can still be defined without that missing decision, `Risk-based`; never present the vague phrase as a pass/fail result.

**Data-mapping and lookup behavior (for example resolving an account/ID from one table or a mapping table).** A requirement that "either source may be used" does not by itself define the following; each needs explicit supplied evidence before a case that depends on it can be `Requirement-based`. Without it, the case is `Needs clarification` (expected result unknown) or `Risk-based` (concrete test that does not assert the unknown outcome): source precedence when both exist; behavior when no mapping or value exists; conflicting values between sources; duplicate or multiple mapping records; duplicate-payment/record handling; retry or reprocessing of previously skipped items; duplicate-import prevention; batch isolation (one failure not blocking others); blank versus null handling; performance expectations and thresholds. Any case asserting one of these as expected behavior without supplied evidence must be flagged `Needs clarification`, or `Risk-based` with `Proposed behavior (unapproved)`. Describe the observable behavior only; do not name resolution logic, joins, or columns that the sources do not state.

Do not assert a specific database table, index, query plan/access path, schema detail, or internal implementation as a required result unless it is explicitly required by supplied requirements or supported by a verified schema/approved technical design. A reported root cause does not itself approve a particular fix or implementation. A verified schema can confirm that an object exists; it does not establish that the object or query plan is the required acceptance criterion. Prefer observable user/system behavior; label diagnostic implementation checks as recommendations unless explicitly required.

### 5.2 Equivalence partitioning

Divide each input domain into valid, invalid, and boundary classes. Each class needs at least one representative. Use only limits from supplied requirements. Values are placeholders.

| Parameter type | Classes to cover |
|---|---|
| Email | Valid standard; valid with subdomain; valid with plus alias; missing `@`; missing domain; missing local part; consecutive dots in domain; empty |
| String with min and max length | At minimum; below minimum; at maximum; above maximum; mid-range valid; empty |
| Number with min and max | Minimum; below minimum; maximum; above maximum; mid-range valid; zero (invalid when min > 0); negative |
| Composition rule (for example at least one number) | Each required component missing in turn; all present |
| Uniqueness | New value; duplicate value |

### 5.3 Boundary values and decision tables

- A stated limit implies tests at the boundary, one below, and one above. For a range, test min, min-1, max, max+1.
- Use decision tables for combinations of conditions (for example account state versus credentials). List each condition, each combination, and the expected action. Derive actions from supplied rules only.

```markdown
| Condition        | Case 1       | Case 2       | Case 3       |
|------------------|--------------|--------------|--------------|
| <condition A>    | Y            | N            | Y            |
| <condition B>    | Y            | -            | N            |
| **Action**       | <from rules> | <from rules> | <from rules> |
```

### 5.4 Coverage checklist

Cover the applicable items: positive and negative scenarios; required, empty, invalid, and boundary values; business rule validations; permissions and access control; data persistence and integrity; duplicate actions and repeated submissions; error handling and recovery; regression and integration risks; database validation **only when supported by requirements**.

For every positive path consider relevant negative scenarios (for example invalid credentials, expired or locked accounts, missing fields), but generate them only when their behavior is supported by a requirement or clearly labelled `Risk-based` with its rationale. If expected rejection behavior is unspecified, mark the candidate `Needs clarification` and record the question; do not invent the rejection result. Do not over-generate: use data-driven rows or outlines for many values of the same flow, and focus on the most informative values instead of one case per value.

### 5.5 Gherkin and automation (only when requested)

Generate Gherkin `.feature` files only when requested or when the task explicitly requires them.

- One feature file per story; keep it focused. If a file exceeds about 200 lines, consider splitting the story.
- Tag scenarios: story and criterion IDs, type (`@positive`, `@negative`, `@boundary`, `@implicit`), priority (`@High`, `@Medium`, `@Low`), and feature area. Never `@P0`/`@P1`.
- Use `Background` for preconditions common to all scenarios; use `Scenario Outline` with `Examples` for data-driven cases.
- Escape quotes and special characters from acceptance criteria before inserting them.
- Put cross-cutting concerns (security, performance, accessibility) in dedicated feature files rather than scattering them.

```gherkin
@US-<id>
Feature: <story action>
  As a <actor>
  I want <action>
  So that <benefit>

  Background:
    Given <precondition common to all scenarios>

  @AC-<id> @positive @High
  Scenario: <trigger> - happy path
    When <trigger>
    Then <expected outcome>

  @AC-<id> @boundary @High
  Scenario Outline: Boundary values for <parameter>
    When I provide <parameter> as "<value>"
    Then the result should be "<expected>"

    Examples:
      | parameter | value | expected |
      | <name>    | <min> | accepted |
```

**Step definitions.** Create them only when the project has a runner. Inspect the project structure and dependencies first (for example `package.json`, `cucumber.config.*`, an existing steps folder) and do not create runner-specific files otherwise. Generated step definitions are skeletons with `TODO` bodies. Never invent step implementations, selectors, test IDs, URLs, or database behaviour. Make steps reusable and parameterized (for example `When('I provide {word} as {string}', ...)`) rather than duplicating near-identical literal steps. Normalize articles and prepositions so Gherkin text matches step text exactly. Ambiguous-step errors mean near-duplicate literals; replace them with parameterized steps.

Optional layout and runner config (use only if the project adopts Cucumber and none exists; adapt to the project):

```
tests/generated/features/<story>.feature
tests/generated/step-definitions/<story>.steps.ts
tests/generated/traceability/traceability-matrix.json
cucumber.config.ts   (paths: features/**/*.feature; require: step-definitions/**/*.ts)
```

Equivalent generators for Python (pytest-bdd) or Java (Cucumber-JVM) follow the same parse and generation rules. Use them only if the project already uses that stack.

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

## 7. Test coverage, traceability, and regression recommendations

### 7.1 Traceability matrix

Map every test case to its source requirement and classification. When the format has no ID or Classification column, keep both in Notes and, if detailed mapping is needed, provide a separate traceability file instead of adding columns.

```markdown
| Req / AC ID | Statement (confirmed / risk recommendation / open question) | Test case ID or scenario | Classification | Test type | Generated | Validated | Executed |
|-------------|----------------------------------|--------------------------|----------------|-----------|-----------|-----------|----------|
| <id>        | <text> (confirmed)               | TC-001, TC-002           | Requirement-based | E2E | Yes | No | No |
```

Machine-readable form (optional):

```json
{
  "generated": "<ISO timestamp>",
  "totalStories": 0,
  "totalCriteria": 0,
  "totalTestCases": 0,
  "coverageByStory": { "<storyId>": { "total": 0, "implemented": 0, "passing": 0 } },
  "entries": [
    { "testCaseId": "TC-001", "storyId": "<id>", "criterionId": "<id or implicit>",
      "scenarioType": "positive|negative|boundary|implicit", "scenarioTitle": "<title>",
      "priority": "High|Medium|Low", "classification": "Requirement-based|Risk-based|Needs clarification",
      "equivalenceClass": "<optional>",
      "featureFile": "<optional>", "status": "generated|implemented|passing|failing|skipped" }
  ]
}
```

`passing` and `failing` may be recorded only when a real test run produced that result. This `status` is a traceability state, separate from BrowserStack's `State` lifecycle field; do not use `State` to report execution results.

### 7.2 Coverage analysis

- Map every extracted requirement or criterion to its test cases and report its status as `Covered`, `Partially covered`, `Uncovered`, or `Blocked`.
- List requirements or criteria with no test (gaps) and tests with no traceable requirement (orphans).
- Report `Requirement-based` coverage separately from `Risk-based` recommendations and `Needs clarification` cases. Risk-based tests do not count as confirmed requirement coverage; clarification-dependent cases do not count as executable coverage.
- Report coverage by story or feature, by test type, and by priority.
- Report which tests are Generated, Validated, and Executed, separately.

### 7.3 Regression recommendations

For any change (fix, new feature, index or schema change, configuration change), recommend regression coverage as `Risk-based`, with a clear rationale:
- Adjacent functions that read or write the same data or share the changed component.
- Other operations affected by the same mechanism (for example other deletions, other queries on the same data).
- Negative-path and data-integrity checks that confirm existing behaviour is preserved.
- Non-functional side effects relevant to the change (performance, concurrency, storage), with targets `Pending confirmation`.
- Deployment and rollback checks when the change is deployed as a script or migration.

Choose regression scope by risk, not by volume. Do not make most regression cases High by default.

### 7.4 Change impact

When requirements change, re-generate and compare: new cases, changed cases, and obsolete cases to flag (do not silently delete). Keep source IDs stable. Use the traceability matrix to find affected tests.

### 7.5 Duplicate detection

Identify potential duplicates and report them with the reason. Do not silently delete or merge distinct cases. A brief case is not a duplicate merely because it is short or overlaps another case. Flag unclear ones for review.

## 8. BrowserStack CSV generation and conversion

Use the project's 30-column BrowserStack template for every test-case generation and suite-export task, even when BrowserStack or import-ready output is not explicitly mentioned. Generate new cases directly in this schema from original requirements. Also use this workflow when the user explicitly requests BrowserStack, Test Management, or an import-ready CSV, or when converting an existing suite. BrowserStack import fields can vary by project; users must map fields and inspect the preview before importing.

### 8.1 Required headers and field conventions

Keep these exact 30 headers in this exact order, with no additional columns:

```csv
Test Case ID,Title,State,Owner,Priority,Type of Test Case,Automation Status,Description,Preconditions,Template Type,Template Name,Steps,Steps: Additional Data,Expected Result,Issues,Tags,Related Ticket,Execution Scope,Area,DB Validation,Tester,Notes,Attachments,Created At,Created By,Last Updated At,Last Updated By,Project Name,Test Case URL,AI Prompt
```

| Field | Convention |
|---|---|
| Test Case ID | Leave blank unless the user supplies an ID or explicitly requests generated IDs. Preserve supplied source case IDs here. |
| Title | Short, specific, and describes one test objective. Do not add blocked/status prefixes. |
| State | `Active` unless otherwise specified. This is BrowserStack case lifecycle, not execution status, execution readiness, or test result. |
| Owner | Leave blank unless supplied. Never invent an owner. |
| Priority | Exactly `High`, `Medium`, or `Low`. Map source `Critical` to `High` and retain the original value in `Notes`. |
| Type of Test Case | Use an appropriate supported type, such as `Functional`, `Negative`, or `Security`. Preserve an existing supplied type such as `Regression`; do not confuse this field with the Section 1.4 classification. |
| Automation Status | `Not Automated` unless automation exists or a supplied source value says otherwise. Do not imply automation was run. |
| Description | Explain the objective or risk; do not simply repeat the title. |
| Preconditions | Include only supported prerequisites needed to execute the case; state missing setup/data/access for blocked cases. |
| Template Type | `Steps` for step-based cases; otherwise leave blank. |
| Template Name | Use the project template name only if known; otherwise leave blank. |
| Steps | Put the complete, case-specific, actionable procedure here. Number steps for readability. Do not invent steps from a title or feature label. |
| Steps: Additional Data | Put supported test data, variants, or execution notes needed for the steps here; otherwise leave blank. |
| Expected Result | State observable, verifiable outcomes supported by the source. |
| Issues | Preserve supplied issue information; do not invent issue references. |
| Tags | Separate multiple supplied or justified tags with semicolons. Do not use priority labels or classification as tags unless the source explicitly requires them. |
| Related Ticket | Preserve a supplied ticket reference; otherwise leave blank. |
| Execution Scope | Use `Manual` unless a supplied template or requirement specifies another scope, such as `Client` or `Integration`. Preserve a known source value. |
| Area | Use a supplied or verified feature/module name; otherwise leave blank. |
| DB Validation | `Yes` only when the case explicitly verifies database state; otherwise `No`. This field does not authorize running database operations. |
| Tester | Leave blank unless supplied; map an existing executor only when its meaning matches this field. |
| Notes | Include exactly one Section 1.4 classification and traceability. Add supported source DB table details here only when supplied or verified. |
| Attachments, Created At, Created By, Last Updated At, Last Updated By, Project Name, Test Case URL, AI Prompt | Preserve supplied values in conversions; otherwise leave blank. Never invent dates, URLs, tickets, or metadata. |

Preserve requirement/acceptance-criterion IDs and source wording in `Notes`; use `Test Case ID` for a supplied test-case ID. Do not add columns. Leave unknown optional metadata blank. For new cases, use `Active`, `Not Automated`, and `No` for the specified defaults above; do not treat these defaults as evidence that a test was executed or database state was checked.

### 8.2 Modes (state which mode is used)

1. **Format Only:** preserve existing test-case content and change only structure/formatting and the explicit field defaults in Section 8.1.
2. **Refine Existing Cases:** improve descriptions, steps, expected results, and priorities while preserving original scenarios and traceability.
3. **Generate New Cases:** create additional coverage from supplied requirements or user stories (Sections 4 and 5).

### 8.3 Rules for Format Only

- Do not add, remove, or reword scenarios, and do not generate new coverage.
- Map fields by meaning, not just similar names. Apply Section 8.1 defaults only where the corresponding target field is blank; preserve supplied values and flag mapping limitations rather than inventing content.
- A **standard source** has exactly the eight columns in Section 9.1. A **richer source** has dedicated IDs, Preconditions, Steps, or other structured fields. Inspect actual headers and do not treat these source types as interchangeable.
- For a richer source, map matching fields directly where their meanings match. Preserve source IDs in `Test Case ID`; map dedicated Preconditions and Steps directly; preserve title, description, expected result, priority, type, execution data, and notes. Do not map source execution `Status` to BrowserStack `State`, because lifecycle state and execution status are different. Preserve an unmappable execution status in `Notes`. Map `Executed By` to `Tester` only when its meaning matches. Do not derive missing fields from other columns.
- For the standard eight-column source, map `Test Scenario` to `Title` and `Features` to `Area`. Leave `Description`, `Preconditions`, and `Steps` blank unless the source contains those values or an explicitly numbered action list; do not turn a scenario title or sentence into steps or preconditions. Preserve explicit steps in `Steps`, numbering them without changing their meaning. Copy `Expected Result` and `Priority` with only the priority mapping in Section 6.3. Map `Executed By` to `Tester` when appropriate. Do not map source `Status` to `State`; preserve it in `Notes`. If Notes contains a supplied source test-case ID, move/preserve it in `Test Case ID` and retain the original Notes content. Preserve source IDs and classification. Map supported `DB tables` values into `Notes` as `Source DB tables: <value>`; do not copy unverified names.
- For any other source schema, inspect the actual headers and map each field explicitly before conversion. If a mapping is ambiguous, do not guess: preserve the source value where possible, mark the conversion/case `Needs clarification`, and name the open question.
- Each converted case must carry exactly one Section 1.4 classification. Preserve a supplied classification; if none exists, use `Requirement-based` only when an explicit source requirement supports the case, `Risk-based` only with a stated risk rationale, or `Needs clarification` when its support or expected behavior cannot be established. Put the classification in `Notes` without adding a column.
- Validate the converted output against the source row-by-row. Check record count, source IDs, and every mapped field (including multi-value text, known-defect notes, execution status, and executor). Report priority mapping, defaults, omissions, and mismatches rather than silently accepting them.

### 8.4 Rules for Refine Existing Cases

- Do not copy the Title into Description. Explain the scenario, objective, or risk where the source provides enough information.
- Steps are actionable and reproducible: setup, action, and verification where applicable.
- Expected Results describe observable outcomes that can be verified during execution.
- Replace placeholders such as "X", "verify correctly", or "works as expected" only when the correct behaviour can be established from the source.
- Never invent business rules, test data, database tables, error messages, or expected outcomes.
- Apply exactly one Section 1.4 classification to each case. If the expected behavior or executable steps are not supported clearly enough, mark the case `Needs clarification` and record the precise question instead of supplying a plausible outcome.
- Require observable expected results. Phrases such as "works correctly", "materially lower", "fast", "large", "acceptable", "normal", and "as before" are not pass/fail criteria without a defined metric, threshold, dataset, or reference behavior; flag the missing criterion and classify it `Needs clarification` or `Risk-based` as appropriate.
- Do not require a specific table, index, query plan, access path, or internal implementation unless supplied requirements or a verified schema/approved technical design supports that claim. A root-cause description alone does not establish the acceptance criterion.
- When information is missing, preserve the scenario and flag the uncertainty in Notes.
- Distinguish intended behaviour from known defects. Do not change the expected result merely to match a known defect.
- Assign High, Medium, or Low per individual risk. Do not make most cases High simply because they are regression tests.
- Preserve source IDs, meaningful notes, and existing execution statuses.
- Do not remove a case because it is brief or overlaps another case. Flag potential duplicates for review.
- Preserve meaningful original scenarios; add missing scenarios only when justified by the requirements; clearly distinguish existing cases from newly added cases.
- Do not replace the original source file.

In every existing-suite mode, report: original count, retained count, added cases, duplicate candidates, and items needing clarification. For newly generated cases, report total cases and counts by classification and priority.

### 8.5 CSV export rules

For every generated test-case deliverable, create a CSV using the exact project 30-column template unless the user explicitly requests another named format:
- Generate a real CSV file, not just a Markdown table.
- Encode as UTF-8. A BOM may be used for spreadsheet compatibility; validate and report the encoding actually written.
- Use exactly the 30 headers in Section 8.1, in their specified order, with no additional columns.
- Use correct CSV quoting: quote fields containing commas, quotation marks, or line breaks; escape embedded quotation marks by doubling them.
- Keep one data record per test case. Quoted newlines inside a field are valid CSV; do not add blank separator records.
- Put all steps for one case in its `Steps` cell and number them for readability. Use `Steps: Additional Data` only for supported case data/variants or execution notes.
- Create case-specific steps and preconditions only from source requirements, verified technical evidence, or explicit source-case content. Never fabricate details; if the case cannot be made executable, state the blocker in Preconditions or Notes and classify unresolved expected behavior as `Needs clarification`.
- Build generated cases directly from original requirements in this schema; do not create an eight-column intermediate. Put requirement references and classification in `Notes`. Use only `High`, `Medium`, or `Low` for Priority.
- Apply the explicit defaults in Section 8.1. Leave unknown optional metadata blank. Preserve supplied execution information in its semantically matching field; never confuse `State` with execution status.
- Include database table information in `Notes` only when supported by supplied requirements or verified schema evidence; otherwise omit it. Set `DB Validation` to `Yes` only for cases explicitly verifying database state.
- Preserve every source case unless removal is explicitly authorized. Report duplicate candidates separately; do not silently remove, merge, overwrite, or omit cases. Preserve un-mappable information in `Notes` when appropriate or disclose the limitation.
- Avoid blank records and malformed columns.
- Write to a new file; never overwrite the source.

**Gate A — Test accuracy (mandatory before delivering any test cases).** Check every case against its source requirement or clearly stated risk: ensure a requirement reference or `Risk-based` classification; concrete, executable, case-specific steps; supported preconditions and sufficient test data without unsupported assumptions; an exact, observable expected result supported by the source; appropriate priority; and exactly one classification. Identify missing coverage, ambiguity, contradictions, overlaps, duplicates, unsupported assumptions, missing prerequisites/data, subjective results, and non-executable cases. Flag unresolved expected behavior as `Needs clarification`, state what must be confirmed, and never present it as confirmed functionality. Report clarification-dependent cases separately from confirmed executable cases. Report this content assessment separately from structural validation.

For the bundled template, run `python3 scripts/validate_csv.py <export.csv>` from this skill directory when available. Report any errors or skipped checks. Continue with the full checks below even when the script passes.

**Gate B — BrowserStack compatibility (mandatory before delivering the CSV).** Re-read the saved CSV and compare it with the source cases. Verify:
1. Exact 30 header names and order from Section 8.1; no unexpected columns.
2. Priority values are only `High`, `Medium`, or `Low`; check controlled metadata against Section 8.1 where applicable.
3. Valid UTF-8 CSV parsing and quoting; each record has exactly 30 fields; record count matches; no blank separator records.
4. Source-to-output record counts and IDs; preserve every source case unless removal was explicitly authorized.
5. Preservation of expected-result meaning, priority, execution information, source IDs, traceability, and relevant notes; verify row-by-row and report mapping changes.
6. Preconditions and steps remain meaningful and case-specific; no field was fabricated to fill empty content.
7. Any defaults, priority mappings, omissions, limitations, and duplicate candidates are explicitly reported. Do not silently drop, merge, or delete source cases.

Report structural validation separately from test-content quality and from live BrowserStack import validation. A valid CSV does not prove a successful import; never claim an import succeeded unless it was actually performed and verified.

### 8.6 Final quality gate

Before delivering any generated or refined test cases, check:
1. Is each case classified exactly as `Requirement-based`, `Risk-based`, or `Needs clarification`?
2. Does each case test a clear, identifiable scenario?
3. Can a tester execute the supplied preconditions and steps without guessing?
4. Is the expected result observable, concrete, and supported by the requirements?
5. Are vague comparative words backed by an approved measurable/defined criterion, or explicitly blocked?
6. Does the description add value without repeating or changing source meaning?
7. Is the priority justified by risk?
8. Are ambiguous details explicitly flagged?
9. Are source scenarios, text, IDs, execution data, and notes preserved?
10. Does the exported CSV satisfy the exact 30-column template and field conventions?

Report formatting validation separately from test-content quality. A structurally valid CSV must not be described as a fully refined or requirement-validated suite.

### 8.7 Example (illustrative)

```csv
Test Case ID,Title,State,Owner,Priority,Type of Test Case,Automation Status,Description,Preconditions,Template Type,Template Name,Steps,Steps: Additional Data,Expected Result,Issues,Tags,Related Ticket,Execution Scope,Area,DB Validation,Tester,Notes,Attachments,Created At,Created By,Last Updated At,Last Updated By,Project Name,Test Case URL,AI Prompt
,<scenario title>,Active,,High,Functional,Not Automated,<objective>,<supported setup>,Steps,,1. <action> | 2. <verify>,,<observable result>,,,,Manual,<area>,No,,Classification: Requirement-based; Ref: <quoted source wording>,,,,,,,,
```

## 9. Output schemas and formatting rules

### 9.1 Legacy eight-column test-case format (explicit request only)

Use this format only when the user explicitly requests these exact columns or another named output format. It is not the default and must not be used as an intermediate for BrowserStack-ready CSV generation or export.

Columns, exact names and order:

```
Features | Test Scenario | Expected Result | Priority | DB tables | Status | Executed By | Notes
```

| Column | Content and rules |
|---|---|
| Features | Feature, module, or area under test. |
| Test Scenario | A specific, meaningful scenario with concrete tester actions, necessary preconditions, and relevant test data/setup. This field carries the steps because this legacy schema has no separate Steps or Preconditions column. |
| Expected Result | The exact observable outcome supported by the source. When the exact outcome is unspecified, classify the case as `Needs clarification`, explain the open decision in Notes, and do not invent a passing condition. |
| Priority | Exactly `High`, `Medium`, or `Low`. |
| DB tables | Only tables supported by supplied requirements or a verified schema; otherwise blank. Multiple tables: comma-separated and quoted. |
| Status | Blank unless explicitly supplied. |
| Executed By | Blank unless explicitly supplied. |
| Notes | Source IDs, confirmed vs inferred, assumptions, `Pending confirmation` items, source priority. |

Output forms (honour the user's explicit format request):
- **Tab-separated:** when requested for direct pasting into Excel. Use the exact header row, one row per case, TAB between columns, no quoting, and replace tabs and newlines inside cells with a space.
- **CSV file:** comma-separated with standard quoting, one record per case, UTF-8. If the content contains non-ASCII characters, write UTF-8 with BOM so Excel reads it correctly. If it is ASCII only, BOM is optional.
- **No format stated:** use the BrowserStack-compatible CSV in Section 9.2, including for a small number of cases.

Example (illustrative; DB tables blank because nothing is verified):

```
Features	Test Scenario	Expected Result	Priority	DB tables	Status	Executed By	Notes
<Feature>	<Scenario with the key condition>	Pending confirmation	High				Classification: Needs clarification; Source: <id>; Open question: <expected behavior or target>
```

No ID column exists in this format. Do not add columns. Keep IDs in Notes or in a separate traceability file.

### 9.2 Default BrowserStack-compatible CSV format

Exact 30 headers and rules: Sections 8.1 and 8.5. This is the default output for all test-case generation and suite-export tasks. Do not add a `DB tables` column; put supported table information in `Notes` only when supplied requirements or verified schema evidence support it. Use the legacy eight-column format in Section 9.1 only when explicitly requested.

### 9.3 Traceability and coverage outputs

Section 7.1. Use CSV or Markdown with columns such as: Reference, Type (Confirmed, Inferred acceptance criterion, Assumption, Open question), Statement, Source, Mapped test cases, Status. Test-case Priority values anywhere in these files are High, Medium, or Low only.

### 9.4 Test plan

Markdown following Section 3.2, with the confirmed, inferred, assumption, and open-question appendix.

### 9.5 Gherkin

Section 5.5. Files go under `tests/generated/features/` unless the project defines another location.

### 9.6 General formatting rules

- Exact header names and order; never rename, reorder, or drop columns in a requested format.
- One test case per record; no blank records.
- Plain text in cells; quote fields containing line breaks according to Section 8.5.
- Do not mix the legacy eight-column and BrowserStack formats in one file.
- Use `Pending confirmation` (exact spelling) for unconfirmed values.
- New files get descriptive names; never reuse the source file's path.

## 10. Validation, error handling, and final reporting

### 10.1 Three separate states

| State | Meaning | Claim only if |
|---|---|---|
| Generated | Content or files were produced | The file or content exists |
| Validated | Format or syntax was checked (CSV structure, Gherkin parse) | A check or command actually ran successfully, and you saw its result |
| Executed | Tests were run against a system | A real test run occurred |

Formatting validity is not requirement validation. A validated CSV is not an executed suite. If a check could not run, say so and say why.
For BrowserStack specifically, a parsed and structurally valid CSV is not proof of successful import. Report a live import as not performed unless an authorized BrowserStack import was actually run and its result observed.

### 10.2 Validation procedures

Re-read the saved artifact. Do not validate from memory of what you intended to write.

**Gate A — Test-content validation (mandatory before producing any test-case output).** For every case, verify source support and traceability, actionable steps, preconditions and test data where relevant, exact observable expected result, priority rationale, and classification. Identify unsupported assumptions, unresolved behavior, coverage gaps, duplicates/overlaps, missing prerequisites/data, subjective outcomes, and non-executable cases. Correct supported defects; label unresolved cases `Needs clarification` and do not count them as confirmed executable coverage. Report content quality separately from structural validation.

**Legacy eight-column format (CSV or tab-separated; only when explicitly requested)**
1. Header row equals the exact eight columns in order.
2. Record count equals the number of cases generated.
3. Every record has the same number of fields as the header. No blank records.
4. Priority values are only `High`, `Medium`, `Low`.
5. `DB tables` values are only supplied or verified tables; otherwise blank.
6. `Status` and `Executed By` blank unless supplied.
7. Every case has exactly one classification from Section 1.4 in Notes or the separate traceability matrix.
8. Expected results are concrete and observable; vague terms have a source-defined acceptance criterion or the case is `Needs clarification`/`Risk-based` and clearly identified as such.
9. No unsupported database/index/query-plan/internal implementation assertion.
10. No unconfirmed number presented as fact; unconfirmed items say `Pending confirmation`.

**Gate B — BrowserStack compatibility validation (mandatory after every default test-case generation or suite export).**
1. Exact 30 headers and order from Section 8.1; no additional columns.
2. Valid UTF-8 encoding and CSV quoting; a BOM is optional.
3. Parses as CSV, and every record has 30 fields; record count matches; no blank records.
4. Priority values only High, Medium, Low; check specified metadata defaults and values.
5. Source case IDs are preserved in `Test Case ID`; requirement traceability and classification are preserved in `Notes`.
6. Preserve execution status separately from `State`; map executor to `Tester` only when meanings match.
7. Numbered steps remain in the `Steps` field where supported; no unsupported procedures/data are added.
8. Source file unchanged (do not overwrite; if possible confirm its timestamp or hash is unchanged).
9. Validate mapped field preservation against the source row-by-row; report all defaults, mapping changes, omissions, mismatches, and priority mappings.
10. Confirm each case classification is preserved or added to Notes where the source format has no classification field.
11. Report duplicate candidates, retained and added counts, and items needing clarification.

**Gherkin**
Validate syntax with an available compatible parser or runner when possible (for example a Gherkin parser or `cucumber-js --dry-run`, only if already installed or the user approves installation). If none is available, report Generated only, with syntax validation not run.

**Test plan**
Check that every Section 3.2 part is present or explicitly marked not applicable, that unconfirmed targets are `Pending confirmation`, and that exit criteria are unchecked.

**Tooling.** Use whatever CSV-capable tool is available (for example a scripting language's CSV reader). Prefer a parser that exposes per-record field counts. Do not install dependencies or run database operations without approval. If no parser is available, say validation was limited to what could be checked (for example headers and encoding).

### 10.3 Error handling

| Situation | Behaviour |
|---|---|
| Source requirement is ambiguous or incomplete | Proceed with supported scenarios; flag in Notes and Open questions; do not invent. |
| Schema or table names not supplied | Omit database table information from BrowserStack `Notes`; for the explicitly requested legacy format leave `DB tables` blank. Do not invent a schema reference. |
| No target or threshold supplied | Write `Pending confirmation`. |
| Source priority uses a forbidden label | Map to High/Medium/Low (Section 6.3); report the mapping. |
| Existing file is locked or open in another program | Do not work around it by replacing the file. Report the lock and ask the user to close it, or write a new file instead. |
| Output path already exists | Do not overwrite a source file; choose a new name. |
| Validation tool unavailable | Report what could and could not be validated; do not claim success. |
| Parse or validation failure | Stop, report the failure and its location, fix the output, re-validate; never hand over a file reported as valid when it was not. |
| Conflicting instructions | Use the safer behaviour, document the conflict (Section 10.5), and continue. |
| Request to run destructive tests on production, or run database operations | Decline; provide a non-production plan or ask for approval and environment. |
| Source has duplicates | Flag; do not delete. |

### 10.4 Final report

Keep it concise and honest. Include:

1. **Generated file paths** and the mode/format used; default test-case deliverables use the project's 30-column BrowserStack CSV.
2. **Case counts**, each on its own line, with every case counted once: (a) total generated; (b) executable approved cases (`Requirement-based`, source-supported expected result); (c) executable unapproved risk probes (`Risk-based`, `Proposed behavior (unapproved)`); (d) blocked cases, broken down by classification: `Requirement-based`, `Risk-based`, `Needs clarification`, each with its reason (missing requirements, setup instructions, test data, or unresolved behavior); (e) approved requirement coverage (requirements covered by executable approved cases only; blocked and risk-based cases excluded). Also report counts by classification and by priority (`High`, `Medium`, `Low`). For conversions also report source, retained, added, and duplicate-candidate counts. Counts must reconcile: (b) + (c) + (d) = (a), and the classification counts sum to (a).
3. **Requirement coverage gaps:** status for each requirement (`Covered`, `Partially covered`, `Uncovered`, or `Blocked`), plus uncovered or blocked requirements. Do not state complete coverage or test accuracy unless supporting requirements exist for each case.
4. **Clarification questions:** each exact question, why it affects the expected result, and the cases it blocks.
5. **Content-quality validation** (Gate A) results, including unsupported assumptions, duplicates/overlaps, and non-executable cases, reported separately from structural validation.
6. **Structural CSV validation** (Gate B) results for the default CSV, separately from content quality.
7. **Live BrowserStack import status** (normally "not performed"), and whether any tests were executed. Report four outcomes separately and never equate them: CSV structural validity, test executability, approved expected behavior, and successful BrowserStack import.
8. **Limitations and validation not performed.**

Never describe the work as verified, complete, or executed beyond what the checks and evidence support.

### 10.5 Documented source conflicts and the safer behaviour used

The instructions merged into this skill disagreed in places. Until the user resolves them, the safer behaviour below applies.

| # | Conflict | Behaviour used |
|---|---|---|
| 1 | Legacy standard format (8 columns) vs project BrowserStack format (30 columns) | The exact project 30-column template is the default; use the legacy eight-column format only when explicitly requested. Keep their headers separate. |
| 2 | Priority scales: risk/severity tables use "Critical"; test-case Priority forbids it; source suites may use P0-P3 | Output Priority is High/Medium/Low only; map source values and, when needed, retain the original as `Source priority: <value>` in Notes without treating it as the case Priority. |
| 3 | Two different priority heuristics (score >= 6 for High in the plan vs 3.5 in the scenario calculator) | Both are labelled illustrative; use one consistently and name it; calibrate with the team. |
| 4 | Plan risk sample had an arithmetic inconsistency (Low x Critical = 4, listed as 8) | Recalculate scores from stated inputs; do not copy the sample values. |
| 5 | Gherkin "for traceability" as a principle vs "Gherkin only when requested" | Traceability uses IDs and the matrix by default; Gherkin only on request. |
| 6 | Sample implicit requirements stated fixed numbers (for example a 3-second load time) as if required | Treated as candidate inferred tests; targets are `Pending confirmation`. |
| 7 | Sample step definitions hard-coded selectors and test IDs | Step definitions are skeletons with TODO bodies; no invented selectors or implementations. |
| 8 | BrowserStack `State` vs source execution status and executor fields | `State` is lifecycle metadata and defaults to `Active`; do not map execution status to it. Preserve execution status in `Notes` when no semantic target exists; map executor to `Tester` only when meanings match. |
| 9 | Traceability `status` values (`passing`, `failing`) vs BrowserStack `State` | Different artifacts. `passing`/`failing` require real run evidence; `State` is not a test result. |
| 10 | Default delivery form not specified (tab-separated vs CSV vs table) | The default test-case deliverable is the project's exact 30-column BrowserStack CSV, even for a few cases; honor an explicitly requested alternate format. |
| 11 | BOM: optional UTF-8 encoding detail in the project template | Write valid UTF-8; a BOM is optional and does not replace CSV parsing/field-count validation. |
| 12 | Plan guidance includes heuristics (about 40% negative cases, 20-30% estimate buffer, coverage percentages) | Presented as recommendations, never as approved requirements. |
| 13 | Python and Java generator variants were reduced rule sets of the TypeScript one | One consolidated rule set; port to another stack only if the project uses it. |
| 14 | BrowserStack "Format Only" preserves content vs generator's "add negatives for every positive" | Do not add coverage in Format Only mode; additions only in Generate or Refine modes, and labelled as added. |
| 15 | Standard format has no dedicated Steps or Preconditions fields, while the 30-column BrowserStack template does | Leave them blank in Format Only unless the source contains explicit procedures or numbered steps; do not invent content. In Refine/Generate, author only from supplied information. Preserve supported DB table values in Notes because the template has no DB tables column. |

If you find another conflict while working, state it, use the safer behaviour, and continue.

### 10.6 Quick checklist before replying

- Correct workflow and format chosen; source files untouched.
- Priority values exactly High/Medium/Low everywhere.
- Nothing invented: tables, thresholds, messages, steps, results.
- Confirmed vs inferred vs assumptions vs open questions separated.
- Output re-read and validated; results reported honestly; Generated, Validated, Executed stated separately.
- Gaps, unresolved issues, and checks that could not run disclosed.
