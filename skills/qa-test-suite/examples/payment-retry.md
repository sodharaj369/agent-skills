# Synthetic checkout example

## Input

PAY-01. When a payment succeeds and the client times out, retrying the same order once or repeatedly must leave exactly one debit.
PAY-02. A separate paid order for the same amount must create its own debit.

## Prompt

Generate a small BrowserStack regression suite for PAY-01 and PAY-02. Keep requirement IDs in Notes. List any unanswered questions separately.

## Expected coverage

[Expected CSV](payment-retry.csv) includes one retry, repeated retries and two distinct orders. Ask how long duplicate protection lasts. Neither requirement defines a time window.

Run `python scripts/validate_csv.py examples/payment-retry.csv` from the skill directory. A passing file demonstrates structural checks only. Execute the cases against a test checkout before reporting product results.
