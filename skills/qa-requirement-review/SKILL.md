---
name: qa-requirement-review
category: QA & Testing
description: Use before test design to review user stories, specifications, tickets and acceptance criteria for gaps, contradictions, testability and unresolved product decisions.
---

# Requirement review

Help product and engineering agree on observable behavior before test design. Work from supplied material and preserve its business meaning. Start with a partial review when context is incomplete.

## Review procedure

1. Identify the objective, actors, scope, source versions and stated exclusions. Preserve source IDs. For unnumbered text assign local IDs such as R1 and quote the relevant fragment. Keep IDs stable across revisions.
2. Split compound statements into independently verifiable rules. For each, capture precondition, trigger, observable outcome, exceptions and affected state. Label confirmed facts, inferred risks and proposed behavior separately.
3. Walk a normal flow and the most consequential alternative. Check relevant boundaries, permissions, duplicate actions, retries, concurrency, partial failures, time zones, integrations and recovery. Skip irrelevant categories.
4. Look for terms such as fast, valid and duplicate whose meaning changes the expected result. Compare conflicting sources side by side. Resolve only where explicit precedence exists. Never invent thresholds, matching keys, role access or error wording.
5. Prioritize questions by effect on release risk and testability. For each, give two concrete interpretations or a counterexample and explain how the expected result changes. Ask a single decision per question. Route to a known owner or suggest a role.
6. Rewrite confirmed behavior as concise Given/When/Then criteria. Keep proposed alternatives outside confirmed criteria. Avoid prescribing implementation unless the source requires it.

## Deliver

- **Readiness** — ready, partially ready or blocked for test design, with affected scope and reason.
- **Rule table** — source ID, source fragment, observable rule, status and evidence needed.
- **Decisions** — ordered open questions with local IDs, linked source IDs, impact and suggested decision maker.
- **Handoff** — confirmed criteria with IDs, high-risk scenarios, unresolved decisions and exclusions. Mark cases dependent on an unanswered decision as Needs clarification. Carry these IDs into test design and defect reports.

For a narrow request, return just the relevant findings. See the [worked review](examples/payment-retry.md).
