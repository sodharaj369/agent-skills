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
