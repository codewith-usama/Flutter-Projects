# Security and privacy review

Review date: 20 September 2026

## Scope and findings

- Money is integer minor units; no floating-point arithmetic is used for balances or allocations.
- Amount, percentage, title, note, membership, currency, payer-total, and split-total inputs are validated before persistence.
- Expense, payer, and split writes are transactional.
- Database foreign keys are enabled on every open. Historical member references use restrictive foreign keys; member removal is modeled as deactivation.
- Internal data uses app-private storage through Drift. No broad storage, Contacts, or other runtime permission is declared.
- The merged production manifest contains no Internet or sensitive runtime permission. Its sole `uses-permission` entry is the app-signature-scoped AndroidX dynamic-receiver permission; debug/profile manifests contain Flutter's development-only Internet permission.
- Sharing crosses the Android platform boundary only after explicit user action and uses `ACTION_SEND` with plain text.
- No app-controlled network endpoint, TLS override, WebView, shell execution, dynamic code, analytics, ad SDK, financial SDK, or embedded secret exists.
- Release signing material and `key.properties` are ignored; the Gradle release build never falls back to a debug key.
- User-entered names and notes are not printed or logged.

## Dependency surface

Runtime dependencies are Flutter, Riverpod, Drift/SQLite through Dart native assets, Path Provider, SharedPreferences, Intl, and UUID. The `drift_flutter` wrapper was deliberately removed because its current dependency graph pulled end-of-life native-library shims; the database now uses Drift's `NativeDatabase.createInBackground`. The system share sheet is implemented with a small native bridge, avoiding an additional sharing package. `flutter pub outdated` and ecosystem advisory checks should be rerun immediately before each release. Dependency updates require the normal analyzer, test, and AAB gates.

## Residual risks and required manual checks

- Anyone with access to an unlocked device or its platform backup may be able to access local data under Android's security model.
- Shared text is controlled by the destination app once the user selects it.
- No application-layer database encryption is provided; this app does not store bank credentials or payment tokens.
- Inspect the merged manifest and AAB for every release, not just source manifests.
- Confirm release keystore handling, Play App Signing, privacy URL, support email, and Data safety answers in the owner's Play Console.
- Perform a real-device TalkBack and Android 16 predictive-back/edge-to-edge pass.
