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
