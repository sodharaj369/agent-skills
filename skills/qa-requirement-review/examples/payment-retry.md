# Synthetic requirement review

## Input

- PAY-01. After a successful payment followed by a client timeout, retrying the same order once or repeatedly must leave exactly one debit.
- PAY-02. A separate paid order for the same amount must create its own debit.
- PAY-03. Customers should be able to retry for a reasonable time.

## Expected review

**Partially ready.** PAY-01 and PAY-02 support immediate retry and distinct-order testing. A delayed retry boundary requires a product decision.

| Source | Observable acceptance criterion | Evidence |
| --- | --- | --- |
| PAY-01 | Given a debit committed before timeout, when the same order is retried once or repeatedly, then exactly one debit remains for that order. | Transaction history by order ID |
| PAY-02 | Given a paid order, when a separate order of the same amount succeeds, then each order has its own debit. | Two order IDs and debit records |

**Q1 · PAY-03 · Needs clarification.** Does retry eligibility expire? Product should define any cutoff and its starting event. A retry the next day could be allowed or rejected. Neither choice permits a second debit for an already paid order.

**Handoff** — design single retry, repeated retry and distinct-order control cases. Defer expiry boundary expectations until Q1 is answered. No specific timeout duration or implementation key is assumed.
