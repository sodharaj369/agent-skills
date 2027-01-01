---
name: qa-release-readiness
category: QA & Testing
description: Use when asked to assess a build for launch, prepare a go/no-go report or evaluate release risks using test results, defects, acceptance criteria and operational evidence.
---

# Release readiness

Give a QA recommendation for a named candidate and scope. The release owner decides whether to deploy. Never publish a release or approve a waiver as part of this assessment.

## Establish the evidence

1. Identify build, environment, scope, cutoff, required gates and decision owner. Apply explicit project policy. Label any proposed criteria separately. If no policy is supplied, use the conservative fallback below and disclose it.
2. Map each critical requirement ID to its latest relevant execution, result, build, environment, evidence and open defects. Test designs and generated CSVs are unexecuted until results are supplied. Record stale results separately. Count a prior build only with documented applicability.
3. Reconcile planned cases with passed, failed, blocked, skipped and unrun cases. Deduplicate by case and relevant configuration. Retain failed history and flaky results. Use the latest comparable retest only when its order is known. Mark conflicting results unresolved. Never infer zero defects from an empty report.
4. Report execution coverage as (passed + failed) / planned and pass rate as passed / (passed + failed). Show counts. Use unknown for missing denominators and N/A for zero. Exclude blocked and skipped from executed unless project policy defines otherwise. Flag totals that cannot reconcile.
5. Review residual defects, severity, affected users, workarounds, retest evidence, rollback, monitoring and explicit risk acceptance. Record waiver scope, approver and expiry when supplied. Flag expired or unverified exceptions.

## Fallback decision when no policy is supplied

Evaluate in this order. A known blocker takes precedence over missing evidence.

- **NO-GO** — an applicable mandatory gate failed, a critical flow is demonstrably broken or an unresolved release blocker remains. Cite the evidence and exact clearance conditions.
- **HOLD** — missing scope, uncertain build identity, unverified critical fixes, incomplete critical coverage, conflicting records or unknown material risk prevents a decision. List the minimum evidence needed.
- **GO** — the candidate is identified, all required gates and critical flows have passing evidence, and residual risks have documented disposition. Limit the recommendation to the reviewed scope.

## Deliver a one-page decision

Open with verdict, build, scope and reason. Include a gate table with requirement, result, evidence ID and consequence. Show reconciled counts, blockers, residual risk and operational readiness. End with actions, known owners, and what would change the verdict. Keep unknown owners unassigned. Redact sensitive identifiers.

See the [worked release review](examples/payment-retry.md).
