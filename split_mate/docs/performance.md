# Performance review

Review date: 20 September 2026

## Implemented safeguards

- Domain calculations are pure synchronous integer operations.
- Drift streams drive UI changes; widgets do not start database I/O from `build()`.
- Payers and splits are fetched in two batched queries for a group's expense set rather than one query per expense.
- Group-list counts, totals, and outstanding balances are produced by one aggregate SQL query rather than loading each group ledger separately.
- Group and expense screens use lazy scrolling widgets.
- Provider subscriptions are scoped to group summaries, one group ledger, or settings.
- Database indexes cover group foreign keys, expense/settlement date ordering, archived groups, and member references.
- No polling, background service, analytics, image pipeline, chart rendering, or network work exists.

## Verification status

Automated tests exercise hundreds of randomized allocations and ledgers, but that is correctness testing rather than a frame-time measurement. Profile-mode testing on a physical Android device with a synthetic group containing hundreds/thousands of expenses was not available in this environment and must not be considered verified.

Suggested manual profile command:

```bash
flutter run --profile
```

While recording Flutter DevTools Performance and Memory views, test cold start, a 1,000-expense group, repeated tab changes, expense edits, report generation, and ten create/delete cycles. Record build/raster frame times, peak memory, post-cycle retained memory, and database-query timing here before production rollout.
