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
