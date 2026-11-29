# DeviceScope — Android Device Inspector

DeviceScope is a privacy-conscious Flutter/Android app for inspecting useful,
non-sensitive device and app characteristics and creating a report suitable for
bug reports. It works offline, requires no account, and does not send diagnostics
to a server.

## What it includes

- Android version/API, security patch, locale, time zone, and supported ABIs
- physical display and app-window metrics, density, refresh rates, and font scale
- total/available RAM and explicitly scoped app-accessible filesystem statistics
- battery state and Android thermal status where supported
- hardware capability flags and sensor metadata without reading sensor streams
- app version, target SDK, install/update time, and build type
- searchable, adaptive Material 3 UI with light/dark/system themes
- configurable Markdown report with copy and native Android sharing

DeviceScope deliberately excludes persistent identifiers, phone/SIM data,
accounts, location, network identifiers, advertising IDs, and installed-app
inventory. See [the field inventory](docs/data-inventory.md).

## Architecture

```text
Flutter UI → Riverpod providers → DeviceInfoGateway interface
                                 ↓
                         validated MethodChannel schema
                                 ↓
              focused Kotlin mappers over safe Android APIs
```

The Flutter side uses immutable domain models and rejects malformed channel
payloads. Kotlin is split into system, display, memory/storage,
battery/thermal, sensor/capability, and app mappers. Snapshots are read on
launch, explicit refresh, and a throttled app resume. Report generation is pure
and local.

## Development

Prerequisites: Flutter 3.44.6, Dart 3.12.2, Java 17, Android SDK 36.

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter run
```

Build a local release bundle:

```bash
flutter build appbundle --release
```

The local release fallback uses debug signing and is not publishable. The
release workflow accepts `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`
GitHub secrets for production signing.

## Important release blocker

The permanent Android application ID was not supplied. The starter namespace
`com.example.device_scope` remains intentionally visible and **must be replaced
before the first Play upload** in the Gradle namespace/application ID, Kotlin
package/directory, and manifest activity resolution. Application IDs are
permanent after publication, so the project does not invent the owner's identity.

## Tests and release material

- Dart schema/report/widget tests: `test/`
- Kotlin allowlist policy test: `android/app/src/test/`
- pull-request and release workflows: `.github/workflows/`
- privacy policy draft: [docs/privacy-policy.md](docs/privacy-policy.md)
- release checklist: [docs/release-checklist.md](docs/release-checklist.md)
- completion evidence: [docs/completion-report.md](docs/completion-report.md)

## Screenshots

Capture release builds with demo-safe data for:

1. Overview (phone)
2. Display and memory details
3. Sensors/capabilities
4. Diagnostic report
5. Dark mode
6. Tablet/landscape

Never include serials, unique identifiers, notification content, or personal
data in store imagery.

## Known limitations

- Values depend on what each Android version/vendor exposes.
- Available RAM and battery are point-in-time snapshots.
- Storage describes the app-accessible internal volume, not all physical media.
- Capability flags indicate Android-reported hardware presence, not health.
- Sensor metadata is capped at 200 entries; readings are never streamed.
- No iOS implementation is in scope for v1.

DeviceScope is an inspection/reporting tool, not a hardware certification,
benchmark, antivirus, root detector, or device-health authority.
