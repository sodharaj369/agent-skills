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
