---
name: qa-test-suite
category: QA & Testing
description: Plan, design, prioritize, trace, and export QA tests from requirements, user stories, bug reports, or existing test suites. Test case generation and suite exports default to the project's 30-column BrowserStack CSV template; the legacy eight-column format is used only when explicitly requested. Covers test plans, risk-based prioritization, traceability and regression coverage, optional Gherkin, and BrowserStack Test Management CSV generation, refinement, and conversion.
---

# QA Test Suite

Read [principles](references/principles.md) and [workflow selection](references/workflows.md) first. Follow the matching sections below. Resolve numbered cross-references using this index. Load only the guidance needed for the request.

**Output format** — The user's requested format takes priority, followed by the project's supplied template. Otherwise use the bundled 30-column BrowserStack CSV for test cases. This rule overrides defaults in all references. Validate custom formats against their own schema.

- [1. Purpose and when to use](references/principles.md)
- [2. Request classification and workflow selection](references/workflows.md)
- [3. Test-plan generation](references/test-plans.md)
- [4. User-story and requirement analysis](references/requirements.md)
- [5. Test-case generation](references/test-design.md)
- [6. Risk assessment and prioritization](references/risk.md)
- [7. Test coverage, traceability, and regression recommendations](references/coverage.md)
- [8. BrowserStack CSV generation and conversion](references/browserstack.md)
- [9. Output schemas and formatting rules](references/formats.md)
- [10. Validation, error handling, and final reporting](references/validation.md)

## Common tasks

- For a test plan, use sections 3, 4, 6 and 7.
- For new tests, use sections 4–7 and 9. Include section 8 for BrowserStack exports and suite conversion.
- For a coverage review, use sections 4, 6 and 7. Preserve existing IDs and report gaps.
- Before delivery, apply [section 10](references/validation.md). Distinguish generated, validated and executed work. Record missing evidence and unresolved expected behavior.

For the default export, run `python scripts/validate_csv.py <file.csv>` from this skill's directory. Review the content and traceability separately. See the [payment retry example](examples/payment-retry.md).
