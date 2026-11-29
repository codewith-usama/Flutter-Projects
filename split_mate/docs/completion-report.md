# Completion report

Report date: 20 September 2026

## Implemented product

SplitMate now covers the coherent offline v1: groups and archiving, manual members and deactivation, expenses with multiple payers, four split modes and exclusions, edit/delete recalculation, per-member balances, deterministic settlement suggestions, offline recorded payments, text/CSV sharing, preferences, privacy/about material, light/dark themes, and responsive navigation.

## Architecture and dependencies

Pure Dart value objects/calculators sit behind a repository boundary. Riverpod exposes Drift-backed streams to Material 3 screens. SQLite data uses a normalized relational model with foreign keys, indexes, and transactional aggregate writes. Runtime packages are `flutter_riverpod`, `drift`, `path_provider`, `shared_preferences`, `intl`, and `uuid`; code generation uses `drift_dev` and `build_runner`. SQLite is loaded through current Dart native assets rather than deprecated Flutter native-library shims.

## Permissions and data handling

The release source manifest declares no runtime permissions. Debug/profile Flutter manifests declare development-only Internet access. The launcher activity is the only intentionally exported component. User data remains in the app-private database/preferences. Sharing occurs only through an explicit Android chooser action. No developer-controlled endpoint or third-party data SDK exists.

## Correctness and tests

Tests cover money parsing and supported integer bounds, locale-aware formatting, currency mismatches, exact/equal/percentage/share allocation, exclusions, indivisible remainders, deterministic ID tie-breaking, one-member and multiple-payer cases, balance sum invariants, settlement-to-zero invariants, repository transactions/edit/delete/deactivate/archive flows, and randomized allocations/ledgers. Widget checks cover a 360dp-equivalent narrow viewport at 1.5× text, a phone viewport at 2× text, and a tablet navigation-rail layout; they fail on Flutter layout exceptions.

The final suite contains 30 passing tests. Line coverage is 39.2% raw, 62.6% when generated Drift code is excluded, and 90.5% across the domain, repository, and report logic. UI coverage is intentionally behavior-focused rather than line-count-driven.

## Performance

Payer/split reads are batched, indexed history uses lazy lists, and no I/O originates from widget builds. No physical Android device was available for a profile-mode measurement, so frame time and large-dataset memory remain explicitly unverified. See `docs/performance.md`.

## Security review

No secret, analytics, account, network API, payment SDK, Contacts integration, broad storage access, permissive TLS behavior, or user-input shell execution exists. Release signing is optional and injected outside Git; unsigned builds never fall back to the debug key. See `docs/security.md`.

## Known limitations

- One currency per group; no conversion.
- Android-only release configuration.
- No cloud sync/account/backup/import.
- CSV is shared as text rather than written through a document picker.
- Greedy settlements are deterministic but not advertised as transfer-count-minimal.
- Permanent application ID, production signing identity, hosted privacy URL, support email, Play forms/assets, internal-track install, Android 16 physical-device pass, and profile measurements require the owner/device/Play Console.

## Final verification results

- Dependency resolution: passed; all direct dependencies are current and the EOL SQLite shim packages were removed.
- Drift generation: passed.
- Format check: passed.
- Static analysis: passed with no issues.
- Tests: 30 passed, including randomized/property-style checks plus narrow 1.5× text, phone 2× text, and tablet widget checks through representative app screens.
- Release AAB: built successfully at `build/app/outputs/bundle/release/app-release.aab` (58.8 MB).
- AAB signing: intentionally unsigned because no owner signing credentials were supplied; `jarsigner` verified it is unsigned rather than debug-signed.
- Unsigned AAB SHA-256: `88198ebadf2eaf2279d7dee75d5cf4f462cb9cc3ca7108f6749e40ff1fbedf7a`.
- Merged manifest: minSdk 24, targetSdk 36; no sensitive/runtime permission; launcher activity exported; AndroidX provider and profile receiver non-exported.
- Android 16 emulator launch: passed. The installed debug build reached and rendered the Groups screen, remained the top-resumed activity, and produced no SplitMate fatal-exception or ANR entry. The emulator itself repeatedly raised unrelated System UI/Google-app ANRs, so this is only a launch smoke check and not a substitute for the device matrix below.
- GitHub Actions: CI and release workflows are configured, but hosted execution is not verified because this local project directory is not currently a Git repository or connected to GitHub.
- Not verified: physical Android device, Android 16 predictive-back/edge-to-edge interaction, TalkBack, profile-mode performance, final application ID, production signing, Play internal track, and Play Console forms/assets.
