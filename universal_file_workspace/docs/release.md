# Android release procedure

## Reproducible baseline

- Flutter 3.44.6 / Dart 3.12.2
- JDK 21 for Gradle; Java/Kotlin bytecode target 17
- Android compile/target SDK 36; minimum SDK 24
- Locked packages from `pubspec.lock`

## Release gates

Run from a clean checkout:

```sh
flutter clean
flutter pub get --enforce-lockfile
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage
flutter test -d <api-36-device> integration_test/phase1_flows_test.dart
flutter build apk --debug
flutter build appbundle --release
```

Then inspect the merged release manifest, AAB contents, ABI/native libraries, version name/code, application label/icon, and dependency notices. Perform the matrix in `docs/manual-qa.md` on the exact candidate.

## Owner-supplied prerequisites

Before any Play upload, the product owner must:

1. choose a permanent reverse-DNS application ID and verify namespace ownership;
2. provide final product name, icon/brand assets, publisher/legal identity, support contact, and hosted privacy-policy URL;
3. create an upload key or configure Play App Signing and keep credentials outside source control;
4. confirm countries, pricing, content rating, audience, category, and support URL;
5. provide or approve phone/tablet screenshots and store copy;
6. review the Data Safety declaration against the exact release dependencies.

The repository intentionally contains no signing secret and uses the temporary `dev.fileworkbench.local` identity. An unsigned AAB proves compilation only; it is not upload-ready.

## Phase 1 verification evidence

The 2026-09-27 clean local release gate used the locked dependency graph and produced:

- debug APK: `build/app/outputs/flutter-apk/app-debug.apk`, 181 MiB, SHA-256 `9fe4bece6f9284ab0215d441758e5bcd20e4d1e2713f8f697ed6a43711709593`; APK Signature Scheme v2 verified with the Android debug certificate;
- release AAB: `build/app/outputs/bundle/release/app-release.aab`, 73 MiB, SHA-256 `0be3d0425ca1416700acfeb3442dac1dbfb4fa578962d012c1cefa0ead942a25`; build succeeded and the bundle is intentionally unsigned;
- analyzer: no issues;
- tests: 108 passed, 0 failed; line coverage 1,734/4,262 (40.69%);
- API 36 integration suite: 6 test groups passed, covering all seven required logical flows.

This workspace is not a Git checkout and has no configured remote, so the hosted GitHub Actions job itself could not be executed here. The workflow is committed as configuration, and its equivalent clean locked-dependency commands passed locally. Run the hosted job after placing the source in the owner repository.

## Versioning and rollout

Increment `version` in `pubspec.yaml`, tag the reviewed source, build from that tag, and retain the CI evidence plus checksums. Start with internal testing, promote to closed testing after tester sign-off, use staged production rollout, and monitor Android vitals/crashes without adding content-collecting telemetry unless privacy documents and consent are re-reviewed.

## Rollback

Google Play cannot roll back to a lower version code. Halt the rollout, fix forward with a higher version code, and keep the previous signed artifact and source tag for investigation. Never restore persisted database data by downgrading schema code.
