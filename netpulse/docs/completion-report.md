# NetPulse completion report

Date: 19 September 2026

## Implemented

- Material 3 adaptive shell with dashboard, incremental diagnostics, DNS lookup, bounded history/detail chart, and settings/about/privacy pages
- Kotlin `ConnectivityManager` method/event bridge with transport preservation, filtered link metadata, deterministic disposal, and default-network generation tracking
- Dart HTTPS reachability/public-IP probes, system DNS, public-address filtering, TCP 443 timing, strict deadlines, bounded concurrency, and deterministic health summaries
- Generation-scoped public-IP cache and stale-result rejection after network switches
- Drift schema for diagnostic sessions/checks and DNS lookups/answers, transactional pruning/clearing, configurable diagnostic retention, and deliberate sensitive-field exclusion
- Light/dark/system themes, adaptive navigation, selectable long addresses, semantic status text, Material touch targets, and chart text alternative
- Adaptive/monochrome Android launcher resources and Android 12+ splash resources
- CI and manual/tag Android release workflows, privacy/Data safety/store copy drafts, ADR, performance notes, and smoke matrix

## Architecture and dependencies

Flutter presentation and Riverpod controllers depend on replaceable platform/probe/database providers. Kotlin is limited to network-state metadata; Dart owns active I/O. Dependencies are `flutter_riverpod`, `drift`, `drift_flutter`, `shared_preferences`, `package_info_plus`, and `fl_chart`; build-time generation uses `drift_dev` and `build_runner`.

## Permissions and data

Source manifest permissions are limited to `INTERNET` and `ACCESS_NETWORK_STATE`. No runtime permissions are requested. Public IP, local IP, DNS-server addresses, SSID/BSSID, identifiers, and raw errors are not persisted. See the README, privacy draft, and Data safety draft for the endpoint and retention inventory.

## Verification status

- Formatter: passed; 31 Dart files unchanged by the final format check
- Analyzer: passed with no issues
- Tests: 24 passed; coverage 42.7% raw and 61.8% when generated Drift code is excluded
- Release AAB: build passed; unsigned build-only artifact at `build/app/outputs/bundle/release/app-release.aab`, 58.5 MB
- AAB SHA-256: `9326845d7c4b6c52a410b6f009780ea59e30aa14cc4222f92792f85605063f0e`
- Merged manifest: minSdk 24, targetSdk 36; functional permissions are only `INTERNET` and `ACCESS_NETWORK_STATE`. AndroidX injects an app-signature-only dynamic-receiver permission; its exported profile receiver is protected by the system `DUMP` permission. The unused process-text package-visibility query was removed.
- Dependency report: all direct packages are current at the newest mutually resolvable versions. `build_runner` and some transitive packages have newer releases that are not currently resolvable together and were not forced.
- Repository/CI: workflow files are implemented, but this directory has no `.git` repository, so clean-checkout diff verification and a hosted GitHub Actions run were not possible.
- Physical Android/profile testing: not verified

## Known limitations and owner actions

The permanent Android application ID, production signing credentials, support email, and hosted privacy URL cannot be invented. Real-network/provider behavior, Android 16 device behavior, accessibility, store assets/screenshots, signed internal-track installation, Play declarations, and rollout remain owner/device/Play Console steps. Follow `docs/release-checklist.md` exactly.
