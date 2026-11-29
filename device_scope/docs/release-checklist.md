# DeviceScope Android release checklist

Status date: 20 September 2026  
Candidate: `1.0.0+1`

## Toolchain and binary

- [x] Flutter 3.44.6 / Dart 3.12.2
- [x] Android Gradle Plugin 9.0.1 / Gradle 9.1.0
- [x] Java 21 local toolchain (CI is configured for Java 17)
- [x] `compileSdk 36`, `targetSdk 36`, `minSdk 24`
- [ ] Replace `com.example.device_scope` with the owner-approved permanent ID
- [ ] Configure Play App Signing production credentials
- [x] Local debug-signed release AAB built
- [x] AAB SHA-256: `e12f30bfa62386b3b77db3e0c508b99c0cb9ca52a2ce662607eed3274bf052b4`
- [x] AAB size: 49,954,265 bytes

Local artifact: `build/app/outputs/bundle/release/app-release.aab`

## Quality evidence

- [x] `dart format --output=none --set-exit-if-changed .`
- [x] `flutter analyze` — no issues
- [x] `flutter test --coverage` — 12 tests passed, 68.9% project line coverage
- [x] `:app:testDebugUnitTest` — passed
- [x] Report tests prevent omitted sentinel/package/timestamp fields from leaking
- [x] Malformed/unsupported channel schema tests
- [x] Narrow 320dp / 1.5× text widget test
- [x] Compact shell / 2.0× text widget test
- [x] Failure/retry state widget test
- [x] API 36 emulator: release APK installed, launched, rendered live snapshot, and stayed foreground without app crash
- [ ] API 36 emulator: predictive-back gesture, rotation, tablet, and full interaction pass
- [ ] Two-vendor physical-device matrix
- [ ] Profile-mode frame/memory measurements on a physical device

A connected API 33 device appeared during toolchain inspection but disconnected
before installation; no physical-device result is claimed. The API 36 headless
emulator cold boot was unusually slow and displayed a System UI watchdog dialog;
DeviceScope itself rendered correctly and its filtered log contained no fatal
exception. This is smoke evidence, not a substitute for the remaining interactive
matrix.

## Security, privacy, and manifest

- [x] Native field allowlist and hard denylist reviewed
- [x] No identifier, package-inventory, network, location, or sensor-stream API in source
- [x] No analytics, advertising, backend, account, database, or background service
- [x] Merged release manifest inspected
- [x] No platform, dangerous, or runtime permission
- [x] AndroidX app-specific signature permission documented
- [x] Launcher activity is the only app component intentionally exported
- [x] AndroidX startup provider is not exported
- [x] AndroidX profile installer receiver is guarded by `android.permission.DUMP`
- [x] Direct dependencies are current/resolvable per `flutter pub outdated`
- [ ] Check dependencies against the current Play SDK Index/advisory sources before upload
- [ ] Supply support contact and owner/legal identity in privacy policy
- [ ] Host privacy policy at a stable public HTTPS URL

## Store and Play Console

- [x] Store copy and Data safety working draft created
- [x] Privacy policy draft created and privacy summary available in-app
- [x] API 36 phone/tablet target requirement rechecked on the official Play page
- [x] Google Play User Data/Data safety/privacy-policy requirements rechecked
- [x] New-personal-account closed-test rule rechecked (if applicable)
- [ ] Confirm app display name and permanent application ID
- [ ] Add support email and privacy-policy URL
- [ ] Produce final icon/feature graphic/phone/tablet screenshots
- [ ] Complete content rating, ads, app access, target audience, and Data safety forms
- [ ] Upload production-signed AAB to internal testing
- [ ] Test Play-delivered build on Android 16 and two physical vendors
- [ ] If the personal account was created after 13 November 2023, keep at least 12 testers opted into closed testing continuously for 14 days before applying for production access
- [ ] Roll out gradually and monitor Android vitals/reviews

Official policy checks:

- https://support.google.com/googleplay/android-developer/answer/11926878
- https://developer.android.com/about/versions/16/behavior-changes-16
- https://support.google.com/googleplay/android-developer/answer/10144311
- https://support.google.com/googleplay/android-developer/answer/14151465

## Known build-tool warnings

AGP 9 reports Flutter/dependency migration warnings for legacy Kotlin plugin DSL
flags and `shared_preferences_android`'s manifest namespace. They do not fail the
build or introduce permissions. Re-evaluate when the Flutter template and plugin
publish a coordinated built-in-Kotlin migration; do not locally patch the pub
cache.
