# Android release checklist

## Build identity

- Version: `0.1.0+1`
- Flutter: 3.44.6 stable; Dart 3.12.2
- Android Gradle Plugin: 9.0.1; Kotlin: 2.3.20; Java: 21
- compileSdk/targetSdk: 36/36
- Minimum SDK: 24 (confirmed from merged release manifest)
- Application ID: **BLOCKED — replace `com.example.netpulse` with owner-selected permanent ID**
- Signing: debug signing removed from release; owner keystore/Play App Signing still required

## Automated gates

- [x] `flutter pub get`
- [x] `dart run build_runner build`
- [x] `dart format --output=none --set-exit-if-changed .`
- [x] `flutter analyze`
- [x] `flutter test --coverage`
- [x] `flutter build appbundle --release` (unsigned build-only artifact)
- [x] AAB SHA-256: `9326845d7c4b6c52a410b6f009780ea59e30aa14cc4222f92792f85605063f0e`

## Security and privacy

- Expected permissions: `INTERNET`, `ACCESS_NETWORK_STATE`
- [x] Inspect merged release manifest: min/target 24/36; `INTERNET` and `ACCESS_NETWORK_STATE`; AndroidX also adds an app-signature-only dynamic-receiver permission. Launcher activity is exported; AndroidX startup provider is not exported; profile receiver is protected by `android.permission.DUMP`.
- [ ] Inspect final AAB with bundletool/Android Studio APK Analyzer
- [x] `flutter pub outdated`: all direct dependencies current; newer non-resolvable build/transitive releases were not forced. In-app license UI is present.
- [ ] Live-test and re-verify every endpoint’s suitability, policy, and semantics
- [ ] Replace privacy-policy contact placeholder and host policy at a public URL
- [ ] Reconcile Data safety answers with current Play form wording and final AAB
- [ ] Confirm no secrets, keystores, `key.properties`, tokens, or private paths are tracked

## Device and Play checks

- [ ] Complete `docs/manual-test-matrix.md` on at least one physical Android 16 device
- [ ] Verify edge-to-edge, predictive back, rotation, tablet layout, TalkBack, and large text
- [ ] Profile repeated diagnostic runs and update `docs/performance.md` with measurements
- [ ] Verify adaptive/monochrome launcher appearance across launcher shapes
- [ ] Capture phone/tablet screenshots listed in README
- [ ] Finalize short/full store descriptions, support email, feature graphic, content rating, ads declaration, target audience, and app access
- [ ] Upload signed AAB to internal testing and install from Play
- [ ] If applicable, complete the current personal-account closed-test production-access requirement
- [ ] Stage production rollout and monitor Android vitals/reviews

## Store copy draft

Short description: Understand your connection with clear network, DNS and TCP-latency diagnostics.

Positioning: NetPulse is a privacy-conscious network troubleshooting toolkit. It does not measure bandwidth, provide anonymity, or monitor traffic.
