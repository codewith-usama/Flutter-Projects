# Android release checklist

Release candidate: `0.1.0+1`  
Checklist updated: 19 September 2026

## Toolchain and application

- [x] Flutter 3.44.6 / Dart 3.12.2 pinned in CI
- [x] Android Gradle Plugin 9.0.1 / Gradle 9.1.0 / Kotlin 2.3.20
- [x] Java language level 17
- [x] `compileSdk 36`, `targetSdk 36`, `minSdk 24`
- [ ] Replace development ID `com.example.expiry_box` with owner-approved permanent application ID
- [ ] Replace default legacy launcher artwork; verify adaptive and monochrome icon on launchers
- [ ] Configure Play App Signing and protected CI signing secrets
- [ ] Increment version/build number for the intended release

## Automated verification

- [x] `flutter pub get`
- [x] `dart format` clean
- [x] `flutter analyze` — no issues
- [x] `flutter test` — 15 tests passed
- [x] `flutter test --coverage` — 74.9% project-wide (310/414 executable lines)
- [x] Release AAB build completed with Gradle `bundleRelease`
- [x] Record SHA-256 for the locally built AAB: `4cc2056f694e1464b1673b3063c35ef963398dc0adc8f144424c6349a3d42ca0`
- [ ] CI passes from a clean public-repository checkout

## Final Android surface

Intended permissions:

- `android.permission.POST_NOTIFICATIONS`
- `android.permission.RECEIVE_BOOT_COMPLETED`
- `android.permission.VIBRATE`

Explicitly prohibited/absent from source manifest: broad media/storage, camera, location, contacts, calendar, microphone, internet, `SCHEDULE_EXACT_ALARM`, and `USE_EXACT_ALARM`.

- [x] Inspected generated merged release manifest after the final successful build
- [x] Confirmed only launcher activity is exported; notification receivers remain non-exported
- [x] Confirmed Android cloud backup and device-transfer backup are disabled; privacy wording updated
- [ ] Inspect AAB with Android Studio App Bundle Explorer
- [x] Dependency/version audit on the final lockfile with `flutter pub outdated --no-dev-dependencies`

Final merged permissions are `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, and Android's app-signature-scoped dynamic-receiver permission. No broad media/storage, network, camera, or exact-alarm permission is present.

The local artifact is 59,647,801 bytes at `build/app/outputs/bundle/release/app-release.aab`. It uses the debug signing fallback because production credentials were not supplied, so it is verification-only and must not be uploaded to Play.

## Device and accessibility QA

- [ ] Android 16/API 36 physical device: first run, create/edit/archive/delete
- [ ] Predictive back in form/detail/system pickers
- [ ] Edge-to-edge and keyboard behavior
- [ ] Notification allowed and denied flows
- [ ] Inexact notification delivery, reboot restoration, timezone/date change
- [ ] Photo Picker and PDF/document picker; source removal after private copy
- [ ] Missing/open-without-handler attachment recovery
- [ ] Portrait and landscape at narrow/common phone widths
- [ ] Tablet/large screen navigation rail
- [ ] Text scale 1.0, 1.5, and 2.0; TalkBack focus/labels/contrast
- [ ] Light, dark, and system themes
- [ ] Profile performance and memory; record results in `docs/performance.md`

## Play Console and store listing

- [ ] Publish `docs/privacy-policy.md` at a stable public HTTPS URL after adding publisher/contact details
- [ ] Complete Data safety from `docs/data-safety.md` against final SDK/manifest behavior
- [ ] Content rating, ads, app access, target audience, and policy declarations
- [ ] Add support email and privacy URL
- [ ] Capture phone/tablet screenshots with fabricated data
- [ ] Create 512×512 icon and 1024×500 feature graphic
- [ ] Upload signed AAB to internal testing and install from Play
- [ ] Confirm whether the account requires 12 opted-in testers for 14 continuous days
- [ ] Closed testing, production access application, and staged rollout as applicable

## Known limitations

- No account, sync, export/import, OCR, calendar view, or app-specific encryption.
- Notification delivery is intentionally inexact and may be delayed by the operating system.
- Item titles may appear on the lock screen according to system notification settings.
- Attachment types are limited to common images, PDF, text, and Word documents; 25 MB each.
- Current third-party Android plugins emit Gradle built-in-Kotlin migration warnings; the release build succeeds, but `flutter_timezone` must be monitored for a compatible update before a future Flutter/Gradle upgrade.
- Physical-device performance, notification delivery/reboot behavior, accessibility, and Play-delivered installation remain unverified.
