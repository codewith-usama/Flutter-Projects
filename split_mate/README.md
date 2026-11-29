# SplitMate

SplitMate is an offline Android app for recording shared group expenses and calculating clear, deterministic settlement suggestions. It does not create accounts, connect to financial institutions, hold money, or transfer money.

## What is implemented

- Active and archived groups with one enforced currency per group.
- Manual member entry without Contacts permission; historically referenced members are deactivated rather than deleted.
- Expenses with one or multiple payers, participant exclusions, notes, dates, and categories.
- Equal, exact-amount, percentage, and shares/weights split modes.
- Integer-minor-unit money arithmetic and stable largest-remainder allocation.
- Per-member balances and deterministic greedy settlement suggestions.
- Offline “record as paid” bookkeeping that recalculates outstanding balances.
- Human-readable and CSV reports through Android's system share sheet.
- Local Drift persistence, system/light/dark themes, adaptive layouts, and large-text support.

## Screenshots

Store screenshots should be captured from a release-like build with fictitious data. Recommended frames: group list, unequal split editor, balances, suggested settlements, and expense history. Do not capture real names, notes, or expense data.

## Architecture

The app uses Flutter 3.44.6, Riverpod, and Drift with SQLite through Dart native assets.

```text
presentation (Material 3 screens)
        |
Riverpod providers / repository boundary
        |
pure Dart domain services ---- Drift database
        |
Android share MethodChannel (explicit user action only)
```

The arithmetic layer is independent of Flutter and persistence: `Money` parses and stores integer minor units; `SplitCalculator` creates exact allocations; `ExpenseValidator` enforces invariants; `BalanceCalculator` centralizes the ledger formula; and `SettlementEngine` deterministically matches debtors and creditors.

Expense, payer, and split rows are written in one transaction. Foreign keys prevent deletion of historically referenced members. Database reads batch payer and split rows to avoid an expense-level N+1 query, while the group list uses one aggregate query for counts, totals, and outstanding balances.

## Calculation rules

- A group has exactly one currency; there is no FX conversion.
- Equal, percentage, and weighted splits use largest-remainder allocation.
- Fractional remainders are ranked largest first. Equal remainders are resolved by ascending stable member ID.
- Exact shares and all payer contributions must equal the expense total in minor units.
- A balance is `paid - owed + recorded payments sent - recorded payments received`.
- Settlement suggestions preserve every balance exactly. They are deterministic suggestions, not a claim of a mathematically minimum transfer count.

## Setup

Requirements: Flutter `3.44.6`, Dart `3.12.2`, Android SDK 36, and Java 21.

```bash
flutter pub get
dart run build_runner build
flutter run
```

Quality checks:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter build appbundle --release
```

The permanent Android application ID is intentionally still `com.example.split_mate`. The owner must choose and confirm the final unique ID before the first Play upload; changing it after publication is not supported by Google Play.

## Release signing

Local/CI production signing is optional and secret-driven. Create `android/key.properties` outside Git:

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Place the keystore at `android/app/upload-keystore.jks`. Both paths are ignored. Without this file, the project deliberately produces an unsigned release bundle instead of using a debug key.

The manual/tag workflow accepts `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, and `ANDROID_STORE_PASSWORD` GitHub secrets.

## Privacy and security

All group names, member names, expenses, notes, and recorded settlements stay in the app-private local database. The app contains no analytics, ads, accounts, cloud sync, network API, payment SDK, banking SDK, or Contacts integration. Sharing is initiated explicitly and hands text to an app chosen by the user; after that, the receiving app controls the copy.

See [privacy policy](docs/privacy-policy.md), [security review](docs/security.md), and [Data safety draft](docs/data-safety.md).

## Known v1 limitations

- Android is the only configured release platform.
- No cloud sync, shared live group, account, or backup/import flow.
- No currency conversion; create separate groups for different currencies.
- CSV is shared as text through the Android chooser rather than written to broad storage.
- Settlement suggestions use a deterministic greedy matcher and do not claim a provably minimum number of transfers.
- Android 16 emulator launch passed; real-device interaction, TalkBack, profile-mode performance, Play internal-track, and Play Console policy forms remain owner/release-device steps.

## Release material

- [Release checklist](docs/release-checklist.md)
- [Completion report](docs/completion-report.md)
- [Store listing draft](docs/store-listing.md)
- [Performance review](docs/performance.md)
- [Play policy notes](docs/play-policy-notes.md)
