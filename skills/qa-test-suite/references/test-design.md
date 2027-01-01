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
