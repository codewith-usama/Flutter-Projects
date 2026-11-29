# ExpiryBox

ExpiryBox is a local-first Android app for tracking document expiries, warranties, insurance renewals, subscriptions, certifications, vehicle dates, and household items. It requires no account and does not upload or analyze user content.

## What is implemented

- Upcoming dashboard grouped into overdue, next 7 days, next 30 days, and later
- Search across titles, categories, and notes; active, overdue, upcoming, archived, and category filters
- Add/edit/detail/archive/delete flows with date-only semantics
- Multiple relative reminders using inexact local notifications
- Android Photo Picker and system document picker; selected files are copied to app-private storage
- Light, dark, and system themes; bottom navigation on phones and navigation rail on wider layouts
- Drift/SQLite persistence with indexed expiry, category, reminder, and attachment queries
- Privacy notice and dependency license UI

Calendar, cloud sync, accounts, OCR, analytics, automatic backup/export, and broad storage access are intentionally outside v1.

## Architecture

The project uses feature-first presentation code over explicit external boundaries:

```text
Material 3 screens
       │
Riverpod application controllers
       │
domain values and repository/gateway contracts
       │
Drift SQLite │ local notifications │ private attachment store
```

Expiry dates use `LocalDate`, not UTC instants. This prevents DST and timezone changes from moving an expiry to the preceding or following day. Timestamps such as creation/update times are stored in UTC.

Notable boundaries:

- `ItemRepository` owns item/reminder/attachment metadata persistence.
- `ReminderScheduler` isolates platform notification APIs for testing.
- `AttachmentStore` owns picker input, validation, private copying, opening, and cleanup.
- `ItemsController` coordinates persistence, rescheduling, archive/delete, and best-effort file cleanup.

## Run locally

Prerequisites: Flutter 3.44.6, Dart 3.12.2, Android SDK 36, and Java 17.

```bash
flutter pub get
flutter run
```

Quality gates:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter build appbundle --release
```

The development namespace is still `com.example.expiry_box`. Choose the permanent package ID before the first Play upload, then update the namespace, application ID, and Kotlin package together.

## Privacy and permissions

The Android app requests only notification, vibration, and reboot-completed capabilities. It deliberately does not request `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, legacy storage, camera, contacts, calendar, location, internet, or exact-alarm permissions. See [privacy-policy.md](docs/privacy-policy.md) and [data-safety.md](docs/data-safety.md).

Files are copied into the application-support directory. Removing the source file does not break the copy. Deleting an item removes its database records, cancels reminders, and makes a best-effort attempt to remove owned file copies. Notification text includes an item title and may be visible according to lock-screen settings.

## Screenshots

Store-ready screenshots still need to be captured from a release build on real phone and tablet hardware with fabricated demo records. Suggested frames:

1. Upcoming dashboard in light theme
2. Add item with reminder choices
3. Item details with a fabricated attachment
4. Search/filter view
5. Upcoming dashboard in dark theme

Never use real identity documents in repository or store assets.

## Release

PR CI formats, analyzes, tests with coverage, and builds a debug APK. The manual Android workflow creates an AAB and supports signing via protected repository secrets. Local builds fall back to the debug signing key strictly for verification; they are not suitable for Play submission.

See [release-checklist.md](docs/release-checklist.md) and [completion-report.md](docs/completion-report.md) for current verification state and remaining owner actions.
