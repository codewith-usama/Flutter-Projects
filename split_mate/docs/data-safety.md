# Google Play Data safety draft

This draft reflects version `0.1.0+1`. Revalidate against the final AAB and the current Play Console wording before submission.

## Proposed answers

- Data collected by the developer: **No**.
- Data shared with third parties by the developer: **No**.
- Data encrypted in transit: **Not applicable**; the app has no developer-controlled network transmission.
- User can request deletion: **Not applicable to a developer-held account**. Users delete records locally, clear app storage, or uninstall.
- Independent security review: **No** unless one is actually completed later.

## Local-only data inventory

| Category | Purpose | Storage | Transmission | Retention |
|---|---|---|---|---|
| Group/member names | App functionality | Local app-private SQLite | None by default | Until record/app data is removed |
| Expense titles, amounts, dates, notes, allocations | App functionality | Local app-private SQLite | None by default | Until record/app data is removed |
| Recorded settlements | App functionality | Local app-private SQLite | None by default | Until record/app data is removed |
| Theme/default currency | Personalization | Local preferences | None | Until app data is removed |

## User-initiated sharing

Summary/CSV text is disclosed only when the user invokes the Android share sheet and chooses a destination. Confirm with current Play definitions whether this qualifies for the user-initiated-action exception in the final questionnaire. Do not describe receiving apps as developer-controlled processors.

## SDK/endpoints inventory

- Developer-controlled endpoints: none.
- Ads/analytics/crash SDKs: none.
- Payments/banking SDKs: none.
- Android platform share chooser: explicit user action.
- Drift/SQLite: local persistence only.
- SharedPreferences: local preferences only.
