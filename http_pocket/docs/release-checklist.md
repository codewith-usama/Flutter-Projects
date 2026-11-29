# Android release checklist

Snapshot date: 20 September 2026  
App version: `0.1.0+1`

## Verified engineering gates

- [x] Flutter 3.44.6 / Dart 3.12.2.
- [x] Android SDK and build-tools 36.0.0; compile/target API 36.
- [x] Minimum SDK 24 in the merged release manifest.
- [x] AGP 9.0.1, Gradle 9.1.0, Kotlin 2.3.20, Android Studio JBR 21.0.10; Java/Kotlin bytecode target 17.
- [x] `dart format --output=none --set-exit-if-changed .` passed.
- [x] `flutter analyze` passed with no issues.
- [x] 25 deterministic tests passed, including coverage, transport, persistence, application, and responsive widget tests.
- [x] Direct dependencies are current according to `flutter pub outdated --no-dev-dependencies`.
- [x] Unsigned release AAB built successfully.
- [x] Merged release manifest inspected.
- [x] Branded adaptive, round, monochrome, legacy launcher, and startup assets compiled successfully.
- [x] Debug-signed app cold-started and rendered on an Android 16 / API 36 emulator with no app crash/Flutter error in filtered logcat; the headless emulator itself showed unrelated system-app ANRs, so physical interaction testing remains required.

Local AAB: `build/app/outputs/bundle/release/app-release.aab` (58.2 MB)  
SHA-256: `b16dee9c04cf07a2468964d0f10f25f52649b09da6184bdc5459b4df967981eb`

The checksum applies to the unsigned local artifact produced before production signing configuration. Recompute it for the final signed AAB.

## Merged manifest review

- Declared runtime permission: `android.permission.INTERNET` only.
- Package/application ID: `com.example.http_pocket` — **placeholder; must be replaced before first upload**.
- Launcher activity exported only because it owns the MAIN/LAUNCHER intent filter.
- AndroidX profile installer receiver is exported with the signature-level/system `android.permission.DUMP` permission.
- AndroidX startup provider is not exported.
- PROCESS_TEXT is a package-visibility query, not a runtime permission.
- `usesCleartextTraffic=true` is intentional platform support for developer LAN targets; application policy blocks HTTP by default and requires warning acknowledgement.
- No VPN, accessibility, location, storage, media, contacts, package visibility, background-service, or certificate-bypass capability.

## Owner decisions and manual verification required

- [ ] Choose and set the permanent Android namespace/application ID; update Kotlin package/path and documentation.
- [ ] Supply owner-controlled release signing and enroll in Play App Signing.
- [ ] Run a signed AAB through `bundletool`/Play internal testing and recompute SHA-256.
- [ ] Test API 36 edge-to-edge and predictive back on physical Android devices.
- [ ] Test portrait, landscape, split-screen, phone, tablet/foldable, and text scale 1.0/1.5/2.0 with TalkBack.
- [ ] Profile startup, frame/build/raster time, and memory as described in `docs/performance.md`.
- [ ] Publish the privacy policy with owner identity/contact and supply its URL.
- [ ] Capture sanitized phone/tablet screenshots and final store artwork.
- [ ] Complete Data safety, content rating, ads, target audience, category, app access, and contact declarations.
- [ ] Upload to internal testing, then complete a closed/real-device test before production.
- [ ] If the developer account is a personal account created after 13 November 2023, keep at least 12 testers continuously opted in for 14 days before applying for production access.
- [ ] Re-check Play policy and target API requirements immediately before submission.

## Known limitations

See the README. Most importantly: partial safe cURL support, no multipart/advanced protocols, no full JSON tree, Android-only release setup, and no completed real-device/profile pass.
