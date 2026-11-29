# DeviceScope completion report

Report date: 20 September 2026

## Outcome

The v1 implementation is functionally complete in the repository: native Android
inspection, schema validation, adaptive/searchable UI, conservative diagnostic
report copy/share, settings, tests, CI, release workflow, privacy inventory,
store copy, and release documentation are present.

It is not yet publishable because the owner must choose the permanent Android
application ID, provide signing identity/support contact/privacy URL, and perform
the documented Android 16/physical-device/Play Console checks.

## Implemented features

- Overview with search and copyable safe values
- System, display, memory, app-volume storage, battery, and thermal details
- Camera/Bluetooth/BLE/NFC/GPS feature flags without scanning permissions
- Sensor metadata list without raw sensor readings
- App metadata and build context
- Explicit available/unavailable/unsupported field states
- Local Markdown diagnostic report with optional sections, preview, clipboard,
  native share sheet, and privacy warning
- Material 3 light/dark/system themes persisted locally
- compact bottom navigation and larger-screen navigation rail
- refresh on demand and throttled refresh on app resume
- adaptive/monochrome launcher resources and system license screen

## Architecture

Flutter is organized by feature with immutable domain values, a replaceable
`DeviceInfoGateway`, hand-written Riverpod providers, and pure report formatting.
The MethodChannel payload is schema-versioned and type-checked on Dart before it
reaches presentation. Kotlin mappers are separated by Android concern and emit
only allowlisted primitives.

Dependencies are deliberately limited to `flutter_riverpod` and
`shared_preferences`. Sharing uses an application-owned Android intent rather
than another plugin.

## Data handling and permissions

All diagnostics are read and rendered locally. A generated report is transient.
Only the theme choice is stored, in app-private preferences. The app has no
application-controlled network endpoint or automatic transmission.

The merged release manifest has no Android platform/dangerous/runtime
permission. AndroidX adds one app-specific signature permission for non-exported
dynamic receiver compatibility. The launcher activity is exported as required;
the AndroidX startup provider is not exported; the profile-installer receiver is
protected by the platform `DUMP` permission.

The source/manifest audit found none of the denied phone state, broad package,
Android ID, advertising ID, serial, Wi-Fi, installed-app, or location APIs.

## Verification performed

| Check | Result |
|---|---|
| Format check | Passed |
| Flutter analyzer | Passed, no issues |
| Dart/widget tests | 12 passed |
| Coverage | 68.9% project line coverage (639/927) |
| Kotlin app unit test | Passed |
| Release AAB | Built successfully, local debug signing |
| Merged release manifest | Inspected |
| Dependency resolution/outdated check | Direct dependencies current and resolvable |
| API 36 release smoke | Installed, foreground, rendered snapshot, no app fatal exception |

Final local AAB:

- path: `build/app/outputs/bundle/release/app-release.aab`
- size: 49,954,265 bytes
- SHA-256: `e12f30bfa62386b3b77db3e0c508b99c0cb9ca52a2ce662607eed3274bf052b4`

## Performance findings

Code review confirms one snapshot request at launch/refresh/throttled resume, no
polling or sensor streams, a 200-item native sensor cap, lazy sensor rendering,
and pure local report generation. The API 36 release rendered correctly, but the
headless emulator's cold boot was slow enough to trigger a System UI watchdog;
that host/emulator condition is not reported as app performance. Physical-device
profile measurements were not possible because the device disconnected before
installation, so no measured frame or memory claim is made. The exact manual
profile workflow is in `docs/performance.md`.

## Security findings

No high-risk data API, dangerous permission, secret, remote endpoint,
certificate override, exported custom component, or release logging was found.
The release signing hook reads credentials from CI environment variables and
keeps them out of source control. Local builds deliberately fall back to debug
signing and must not be uploaded to production.

Build tooling emits non-fatal AGP 9/Kotlin migration warnings from the Flutter
template and `shared_preferences_android`; these are recorded in the release
checklist rather than hidden or patched in dependency caches.

## Current policy review

Official pages were checked on 20 September 2026. New phone/tablet apps and
updates require API 36 after 31 August 2026, matching this binary. Android 16
enforces edge-to-edge, enables predictive-back behavior for API 36 targets, and
expects adaptive layouts. Play still requires an accurate Data safety section
and public, in-app-accessible privacy policy. The 12-testers-for-14-days rule
continues to apply to personal developer accounts created after 13 November 2023.

## Exact owner/Play steps remaining

1. Choose the permanent application ID and update Gradle/Kotlin package paths.
2. Add developer/support identity and email to the privacy policy and store listing.
3. Host the privacy policy at a stable public HTTPS URL.
4. Add production signing secrets or enroll the first upload in Play App Signing.
5. Run API 36 emulator tests for edge-to-edge, predictive back, phone/tablet,
   portrait/landscape, and text scales 1.0/1.5/2.0.
6. Run the physical two-vendor smoke/profile matrix, including report sharing.
7. Capture safe phone/tablet/dark-mode store screenshots and feature assets.
8. Complete Data safety, content rating, ads, app access, target audience, and
   support-contact fields from the supplied drafts.
9. Upload a production-signed AAB to internal testing and test the Play-delivered build.
10. Complete the closed-test production-access requirement if the account is in scope,
    then use a staged production rollout and monitor Android vitals.
