# Synthetic investigation

## Input

PAY-01 requires a single debit after retry. In staging on rc3, submit order O7, simulate a timeout after commit and retry once with the same key K7. QA recorded one failing attempt. The issue is tracked as BUG-7.

| ID | UTC | Observation |
| --- | --- | --- |
| E1 | 10:00:00 | Request A submits O7 with K7 |
| E2 | 10:00:01 | Ledger entry L1 commits a £3 debit for O7 |
| E3 | 10:00:02 | Client receives a 504 for A |
| E4 | 10:00:04 | Request B retries O7 with K7 |
| E5 | 10:00:05 | Ledger entry L2 commits a £3 debit for O7 |

## Expected findings

**BUG-7 · rc3 · PAY-01 · Open · Proposed blocker.** One of one reported runs shows two distinct committed debits for O7 (£6 total versus £3 expected). E2 and E5 establish a ledger discrepancy. External settlement and wider customer impact are unknown.

The second write follows B. Missing request-to-entry IDs leave retry handling and worker redelivery as competing explanations. Compare the producer request and worker delivery IDs for L1 and L2. A shared producer with two deliveries would favor redelivery. Root cause remains open.

**Proposed retest** — run a no-retry control, one retry and repeated retries after timeout. Check one debit per order and reconcile the balance. Pay a second order of the same amount to verify it receives its own debit. Supply results and ledger evidence for the release candidate.
