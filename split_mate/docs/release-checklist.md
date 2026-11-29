# Release checklist

## Candidate

- Version: `0.1.0+1`
- Flutter: `3.44.6` (`ee80f08bbf`)
- Dart: `3.12.2`
- Android Gradle Plugin: `9.0.1`
- Gradle: `9.1.0`
- Kotlin: `2.3.20`
- Java: `21.0.10`
- compileSdk / targetSdk: `36 / 36`
- minSdk: `24` (verified in merged release manifest)
- Application ID: `com.example.split_mate` — **must be replaced/confirmed before first Play upload**

## Automated gates

- [x] `flutter pub get`
- [x] `dart run build_runner build`
- [x] format check
- [x] `flutter analyze` — no issues
- [x] `flutter test` — 30 tests passed
- [x] `flutter test --coverage` — 39.2% raw / 62.6% excluding generated Drift code / 90.5% across domain, repository, and report logic
- [x] unsigned release AAB build
- [x] SHA-256 recorded for the final unsigned candidate: `88198ebadf2eaf2279d7dee75d5cf4f462cb9cc3ca7108f6749e40ff1fbedf7a`
- [ ] Run the configured CI workflow from a clean GitHub checkout; this local directory is not currently a Git repository.
- [ ] Repeat checksum for the final production-signed AAB

## Final manifest/AAB

- [x] Inspect merged release manifest.
- [x] Confirm no release `INTERNET`, Contacts, storage, media, location, camera, or microphone permission. The only merged `uses-permission` is an app-signature-scoped AndroidX dynamic-receiver permission.
- [x] Confirm only launcher activity is exported. AndroidX provider/profile receiver are explicitly non-exported.
- [ ] Inspect AAB with Android Studio APK Analyzer/bundletool.
- [x] Confirm adaptive and monochrome launcher icon and Android 12+ splash resources are packaged by the successful build; visual device check remains below.
- [ ] Confirm release is production-signed through Play App Signing; never use a debug key.

## Device/accessibility

- [x] Android 16 emulator launch smoke: app installed, reached the Groups screen, and had no app-process fatal exception/ANR. The emulator system image raised unrelated System UI/Google-app ANRs, so deeper interaction remains required.
- [x] Automated responsive checks: 360dp-equivalent narrow viewport at 1.5× text, phone viewport at 2× text, and 1024dp tablet navigation-rail layout; no Flutter layout exception/overflow.
- [ ] Android 16 phone: edge-to-edge and predictive back.
- [ ] Narrow phone portrait/landscape.
- [ ] Large phone/tablet portrait/landscape.
- [ ] Text scale 1.0, 1.5, and 2.0.
- [ ] TalkBack traversal, labels, and live allocation state.
- [ ] Light/dark/system themes and contrast.
- [ ] Create group → unequal expense → balances → settlement → edit → share smoke flow.
- [ ] Profile-mode synthetic large-group pass; record findings in `docs/performance.md`.

## Play Console / policy

- [ ] Re-check target API, User Data, Data safety, minimum-scope permission, financial-features, and production-access policies on official Google pages.
- [ ] Complete Financial features declaration as an offline expense calculator with none of the listed regulated features, if still accurate.
- [ ] Upload hosted privacy policy matching `docs/privacy-policy.md`.
- [ ] Complete Data safety using the final AAB and `docs/data-safety.md`.
- [ ] Complete ads, app access, content rating, target audience, and category declarations.
- [ ] Add support email and listing assets/copy.
- [ ] Upload to internal testing and install from Play.
- [ ] If applicable to the developer account, complete the currently required closed test before production access.
- [ ] Use staged production rollout and monitor Android vitals/reviews.

## Signing secrets

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `ANDROID_STORE_PASSWORD`

Never store these values, a `.jks`, `key.properties`, or Play service-account JSON in Git.
