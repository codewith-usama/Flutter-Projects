# ExpiryBox completion report

Report date: 19 September 2026  
Implemented version: `0.1.0+1`  
Status: functional local-first v1 and locally verified release candidate; owner release inputs and physical-device checks remain.

## Implemented product

- Upcoming dashboard grouped into overdue, next 7 days, next 30 days, and later, with summary counts and an actionable empty state.
- Searchable item inventory with active, overdue, upcoming, archived, and category filters.
- Add, edit, detail, archive, restore-through-edit, and delete workflows.
- Date-only expiry semantics with leap-year, month/year boundary, and DST-oriented tests.
- Multiple relative inexact reminders with stable app-owned notification IDs and edit/archive/delete cancellation.
- In-context Android notification permission; denial does not prevent item management.
- Explicit image selection through Android Photo Picker and document selection through the system picker.
- Validated attachment copies in app-private storage, secure open intents, missing-file handling, and best-effort orphan cleanup.
- System, light, and dark themes; compact bottom navigation and wide-layout navigation rail.
- Settings for theme and default reminder offsets, plus privacy and open-source license screens.

The intentionally omitted v1 features are account/cloud sync, OCR, analytics, advertisements, export/import, automatic backup, direct camera capture, and a complex calendar.

## Architecture

The Flutter UI uses hand-written Riverpod providers and application controllers. Domain value objects and policies are independent of widgets. External work is isolated behind `ItemRepository`, `ReminderScheduler`, and `AttachmentStore` contracts. Drift/SQLite persists item, reminder, and attachment metadata. Local notifications and private file storage implement the Android-facing boundaries.

Expiry dates are represented by a `LocalDate` value rather than an instant. Creation and update timestamps are UTC. The SQLite schema indexes expiry date, category, archive status, reminder item IDs, and attachment item IDs. Foreign-key cascade removes dependent metadata; controller orchestration cancels reminders and performs recoverable file cleanup.

## Dependencies

Runtime dependencies are Drift/Drift Flutter, Flutter Riverpod, Flutter Local Notifications, Flutter Timezone/timezone, image picker, file picker, shared preferences, path/path provider, `intl`, and `open_filex`. `flutter_lints` and Flutter's test SDK are development-only.

`flutter pub outdated --no-dev-dependencies` was run against the final lockfile. Direct runtime dependencies resolve at their declared current versions. No cloud, analytics, ad, account, HTTP, or background-network SDK is included. A dedicated third-party vulnerability database audit was not available in this environment; the lockfile and native manifest were reviewed directly.

The current Android plugins build successfully but emit future compatibility warnings for the Android Gradle Plugin built-in-Kotlin migration. `flutter_timezone` is specifically reported by Flutter as still applying the Kotlin Gradle Plugin and should be monitored before toolchain upgrades.

## Android configuration and permissions

- Flutter 3.44.6 / Dart 3.12.2
- Android Gradle Plugin 9.0.1 / Gradle 9.1.0 / Kotlin 2.3.20
- Java source level 17; build executed on Android Studio's JBR
- `compileSdk 36`, `targetSdk 36`, `minSdk 24`
- Predictive-back opt-in and edge-to-edge-compatible Flutter activity
- Android cloud backup and device-to-device transfer disabled for app data

The final generated merged release manifest was inspected. It requests:

- `android.permission.POST_NOTIFICATIONS`
- `android.permission.RECEIVE_BOOT_COMPLETED`
- `android.permission.VIBRATE`
- an Android-generated app-signature-scoped dynamic-receiver permission

There is no broad storage/media, camera, internet, location, contacts, calendar, microphone, or exact-alarm permission. Transitive broad-media declarations were explicitly removed. Only the launcher activity is exported; notification receivers, services, and providers are not exported.

## Data handling and privacy

Titles, categories, dates, notes, archive state, reminder settings, and attachment metadata stay in the local SQLite database. User-selected attachments are copied into app-private storage, capped at 25 MB, and never uploaded or analyzed. Theme and default reminder preferences use platform preferences. The app contains no application-controlled network path.

Deleting an item removes its metadata, cancels scheduled notifications, and makes a best-effort deletion of owned attachment copies. App startup cleans orphaned copies. Notification copy includes an item title and relative timing but excludes notes and attachments; the title may still be visible under the device's lock-screen settings.

The privacy policy and Data safety draft reflect the implemented behavior, including disabled Android backup. Publisher identity, contact email, and a stable public privacy-policy URL remain owner inputs.

## Verification evidence

The following commands were actually completed:

- `flutter pub get`
- `dart format --output=none --set-exit-if-changed .` — clean
- `flutter analyze` — no issues
- `flutter test` — 15 tests passed
- `flutter test --coverage` — 74.9% project-wide, 310/414 executable lines
- Gradle `bundleRelease` — successful in 42 seconds after the final manifest change

Coverage includes date behavior, item status/copy behavior, title validation, search/filter policy, stable notification IDs, database CRUD and cascade behavior, filename sanitization, orphan cleanup, missing-file deletion, dashboard grouping/empty state, narrow layout, and large text.

Final local artifact:

- Path: `build/app/outputs/bundle/release/app-release.aab`
- Size: 59,647,801 bytes
- SHA-256: `4cc2056f694e1464b1673b3063c35ef963398dc0adc8f144424c6349a3d42ca0`
- Signing: debug fallback for local verification only; not suitable for Play upload

GitHub Actions definitions are prepared for PR verification and manual signed AAB builds. They were not executed because this workspace is not an initialized Git repository or connected clean checkout.

## Performance findings

Database indexes, bounded list rendering, a 250 ms search debounce, streamed file copies, and avoidance of build-triggered I/O address the primary static risks. No polling or background network service exists.

Profile-mode performance was not measured because no physical Android device was available. The required device procedure and metrics are recorded in `docs/performance.md`; no unmeasured performance improvement is claimed.

## Security findings

- No secrets, production signing material, network endpoint, telemetry, or sensitive logging was added.
- User input is validated before file/database/platform boundaries, and copied filenames are sanitized.
- Internal file paths are not presented in the UI; attachments open through secure platform intents.
- App-private data is excluded from cloud and device-transfer backup.
- The generated release manifest was checked, including transitive permissions and exported components.
- Reminder scheduling is intentionally inexact and does not request exact-alarm privileges.

No app-specific encryption is implemented, so ExpiryBox is correctly described as a local-first organizer rather than an encrypted identity vault.

## Known limitations and unverified work

- The development application ID remains `com.example.expiry_box`; a permanent owner-approved ID cannot be invented.
- The default Flutter launcher artwork remains and must be replaced with adaptive and monochrome assets.
- Production signing credentials and Play App Signing are not configured.
- Physical-device checks for predictive back, edge-to-edge, rotation, accessibility, reminder delivery/reboot/timezone changes, attachment picker/open behavior, and profile performance are not verified.
- CI has not run from a clean public checkout.
- There is no account, cloud sync, OCR, calendar engine, export/import, or app-specific encryption.
- Inexact reminders may be delayed by Android, and notification titles may appear on the lock screen.

## Exact remaining Play release steps

1. Choose the permanent reverse-domain application ID, then update Android namespace/application ID and Kotlin package before the first Play upload.
2. Replace the default launcher art with owner-approved adaptive, legacy, and monochrome icons; verify the startup experience.
3. Configure Play App Signing and the protected CI secrets documented by the release workflow; produce a production-signed AAB and record its new checksum.
4. Initialize/push the repository, run PR CI from a clean checkout, and resolve any environment-specific failure.
5. Complete every physical-device and accessibility check in `docs/release-checklist.md`, including Android 16, phone/tablet, text scaling, notification denial/delivery/reboot, timezone changes, system pickers, and profile measurements.
6. Inspect the production-signed AAB in Android Studio App Bundle Explorer and repeat the merged-manifest audit.
7. Add publisher/legal name and support email to the privacy policy, publish it at a stable HTTPS URL, and insert that URL in Play Console.
8. Complete Data safety, content rating, ads, app access, target audience, and policy declarations from the supplied drafts and the final signed binary.
9. Capture phone/tablet screenshots using fabricated data, and create the 512×512 store icon and 1024×500 feature graphic.
10. Upload to Play internal testing, install the Play-delivered build, and repeat the critical smoke test.
11. If required for the owner account, complete the current closed-testing/production-access requirement; re-check Play policy immediately before submission.
12. Start a staged production rollout only after internal/closed testing is clean, then monitor Android vitals and user reports.
