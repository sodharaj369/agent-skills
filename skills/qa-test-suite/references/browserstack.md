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
