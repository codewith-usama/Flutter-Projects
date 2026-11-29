# HTTP Pocket

HTTP Pocket is a focused, privacy-first REST API client for Android. It builds and sends explicit requests directly from the device to a user-selected destination, then exposes status, timing, headers, size, and a bounded body viewer. There is no account, analytics SDK, advertising SDK, proxy, VPN, packet capture, or HTTP Pocket backend.

> Release note: the Android application ID is still the template value `com.example.http_pocket`. Choose the permanent ID before the first Play upload; it cannot be changed after publication.

## Features

- GET, POST, PUT, PATCH, DELETE, HEAD, and OPTIONS requests.
- Ordered query/header editors, raw/JSON/form bodies, Bearer and Basic auth helpers.
- Cancellable `dart:io` transport with redirect, timeout, TLS, DNS, cancellation, and response-limit handling.
- Pretty/raw JSON, response headers, body search, copy warning, timing, and byte count.
- Redacted, 30-day bounded local history; response bodies are never written to history.
- Named saved requests/folders with duplicate, reorder, and delete actions.
- `{{variable}}` environments with unresolved/cycle detection and Keystore-backed secret values.
- Deliberately limited cURL import/export for `-X`, `-H`, `-d`/`--data`, `--data-raw`, and `--url`; shell expansion is rejected and exports are redacted.
- Material 3 light/dark/system themes with compact bottom navigation and larger-screen navigation rail.

## Architecture

The project is feature-first, with replaceable I/O boundaries:

```text
Material UI
    ↓
Riverpod WorkspaceController
    ├── RequestPreparer + VariableResolver + CurlCodec + SecretRedactor
    ├── HttpTransport → dart:io HttpClient → user-selected endpoint
    └── LocalRepository
          ├── Drift / SQLite: settings, redacted history, saved structures
          └── flutter_secure_storage: secret environment values
```

Widgets do not perform network, database, secure-storage, or cURL parsing work. `HttpTransport` and `SecretStore` are interfaces and are replaced by deterministic fakes in tests. Drift is used without generated code: schema creation and parameterized custom SQL are centralized in `AppDatabase` and `LocalRepository`.

## Security model

- Network path: `device → destination entered by the user`. Requests are never routed through an app-owned service.
- HTTPS is the default. The app never disables certificate validation or installs a permissive certificate callback.
- The Android manifest permits cleartext for legitimate localhost/LAN development, but HTTP requests are blocked in application logic by default. Enabling them requires a warning confirmation.
- Authorization, cookies, API-key/token/password patterns, and manually marked values default to secret/redacted behavior.
- Secret environment values are stored via `flutter_secure_storage`; Drift stores only an opaque secure-storage reference. Deleting values/environments cleans the reference, and startup removes orphaned app-owned secret keys.
- Redacted placeholders cannot be sent accidentally. The user must re-enter the value or resolve it through a secret environment variable.
- Responses stream into a configurable 256 KB–5 MB cap. The viewer virtualizes body lines and avoids a second formatted copy above 300 KB.
- Full response bodies are not persisted. No request data or stack traces are printed or sent to telemetry.

Redaction is intentionally conservative but cannot infer every secret embedded in arbitrary text. Mark sensitive fields secret and use `{{secretVariable}}` placeholders rather than literal credentials in bodies or URLs.

## Local data and privacy

Drift stores settings, redacted request-history snapshots, saved request templates, environment metadata, and non-secret environment values in app-private storage. History is limited by the selected count and 30 days. Secure values use platform secure storage. The app transmits only what the user explicitly sends to the selected endpoint.

See [Privacy policy draft](docs/privacy-policy.md) and [Data safety notes](docs/store-listing.md).

## Development

Requirements:

- Flutter 3.44.6 / Dart 3.12.2
- Android SDK 36 / build-tools 36.0.0
- Java 17+ (the verified local build used Android Studio JBR 21.0.10)

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter build appbundle --release
```

The repository intentionally has no code-generation step. Direct dependencies are pinned in `pubspec.yaml`; `pubspec.lock` is committed for reproducibility.

### Release signing

Release builds are unsigned unless `android/key.properties` exists. The manual GitHub workflow reconstructs this file and `android/app/upload-keystore.jks` from protected secrets when available. Both are ignored by Git. Use Play App Signing and never commit signing material.

Required optional workflow secrets:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `ANDROID_STORE_PASSWORD`

## Tests

The deterministic suite covers variable substitution/cycles, duplicate query encoding, method/body validation, secret detection/redaction, auth storage behavior, cURL safety, streaming caps, cancellation, Drift retention, secure-reference cleanup, controller transitions, malformed JSON fallback, and narrow/large-text rendering. Tests do not use the public internet.

Current verified result: 25 tests passing and 78.7% project line coverage. See [completion report](docs/completion-report.md) for the recorded run.

## Known limitations

- Android is the only release target configured.
- No multipart upload, GraphQL, WebSocket, gRPC, OAuth browser flow, sync, scheduling, scripting, proxying, traffic capture, scanning, or certificate bypass.
- cURL support is deliberately partial and never invokes a shell.
- JSON tree rendering is deferred; v1 provides bounded pretty/raw text and search.
- Real-device Android 16, accessibility-service, memory, and frame profiling remain owner verification items.
- The permanent application ID, production signing identity, contact email/privacy URL, screenshots, and Play Console declarations require owner decisions.

## Screenshots

Store screenshots are not fabricated in the repository. Capture them from a release/profile build using demo endpoints and fake tokens after the permanent application ID and visual assets are approved. Follow [the screenshot checklist](docs/screenshots/README.md).

## Release status

See [release checklist](docs/release-checklist.md) for completed engineering gates and the exact remaining Play Console/manual-device steps.
