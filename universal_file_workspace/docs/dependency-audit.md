# Dependency and license audit

Audit date: 2026-09-26

Resolved versions are locked in `pubspec.lock`; CI uses `flutter pub get --enforce-lockfile`. `flutter pub outdated --no-dev-dependencies` reported every direct dependency current/resolvable except `pdfrx`: 2.4.8 is intentionally pinned because 2.5+ requires a newer Flutter/material UI migration than the project baseline. Re-evaluate that pin when the Flutter baseline is upgraded.

## Direct runtime dependencies

| Package | Version | Purpose | License verified from installed package |
|---|---:|---|---|
| `drift` | 2.35.0 | Typed SQLite persistence | MIT |
| `drift_flutter` | 0.3.1 | Flutter Drift setup | MIT |
| `flutter_riverpod` | 3.4.3 | Dependency injection/state | MIT |
| `image` | 4.10.1 | Local image codecs/transforms | MIT |
| `package_info_plus` | 10.2.1 | Version display | BSD-3-Clause |
| `path` | 1.9.1 | Safe path composition | BSD-3-Clause |
| `path_provider` | 2.1.6 | App-private directories | BSD-3-Clause |
| `pdf` | 3.13.1 | New PDF generation | Apache-2.0 |
| `pdfrx` | 2.4.8 | PDFium viewer/render/manipulation | MIT |
| `share_plus` | 13.3.0 | Android Sharesheet | BSD-3-Clause |
| `shared_preferences` | 2.5.5 | Small settings | BSD-3-Clause |

Noto Sans Regular/Bold is redistributed under SIL OFL 1.1; `assets/fonts/OFL.txt` is packaged with the application.

## Native and transitive considerations

`pdfrx` pulls `pdfrx_engine`, `pdfium_flutter`, and `pdfium_dart` and bundles PDFium on Android. The Dart bridge packages are MIT. PDFium itself is BSD-3-Clause and includes third-party components under their own compatible notices. The generated Flutter `NOTICES` asset must be retained and inspected on every release; the product owner should retain the PDFium third-party notice bundle alongside release evidence.

The package choices do not add analytics, advertising, authentication, content upload, or a general HTTP client used by application code. `share_plus` exports only by explicit user action through Android's sharesheet. PDFium native code expands the parser attack surface, so malformed-input tests and dependency updates are release gates.

## Advisory check

Every non-SDK package/version from `flutter pub deps --json` was submitted to OSV's batch API using ecosystem `Pub` on 2026-09-26. Result: **0 dependency versions returned a known advisory**. This is a point-in-time database check, not a guarantee; repeat it for every release and investigate PDFium/Chromium advisories separately because the native binary version may not map to a Pub advisory.

## Maintenance evidence

- [`pdfrx` registry page](https://pub.dev/packages/pdfrx) documents PDFium-based viewing/manipulation and MIT licensing. Latest was 2.6.5 at audit time; the compatibility pin is documented in `pubspec.yaml`.
- [`pdf` registry page](https://pub.dev/packages/pdf) identifies Apache-2.0 licensing and active PDF production support.
- [`image` registry page](https://pub.dev/packages/image) is the maintained pure-Dart image codec/transform package.
- Platform packages are from the Flutter Community/Flutter-maintained package families and retain their bundled license files.

## Release actions

1. Run `flutter pub outdated`, the OSV batch query, and full tests.
2. Review changelogs before any upgrade, especially codecs/parsers and Android plugins.
3. Inspect the packaged `NOTICES` and PDFium notices.
4. Do not accept a new dependency that adds data collection/network behavior without privacy and Data Safety review.
5. Do not auto-upgrade across incompatible PDF APIs merely to remove the documented pin.
