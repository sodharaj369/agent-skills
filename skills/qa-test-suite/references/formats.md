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
