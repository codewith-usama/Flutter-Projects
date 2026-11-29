# NetPulse

NetPulse is a privacy-conscious Android network diagnostic toolkit built with Flutter. It separates interface availability from actual internet reachability, resolves public DNS names, measures TCP connection-establishment latency, and keeps a bounded local history.

It is intentionally not a speed test, VPN, packet sniffer, Wi-Fi scanner, port scanner, or background monitor.

## Features

- Live Android network state for Wi-Fi, cellular, Ethernet, VPN, other, and offline transports
- Independent HTTPS reachability and ephemeral public-IP checks
- Local-address and DNS-server presence display without historical storage
- Validated A/AAAA DNS lookup for public hostnames
- Bounded-concurrency TCP 443 connection latency to curated public services
- Incremental diagnostics with network-generation invalidation
- Deterministic factual health summaries
- Drift/SQLite history with configurable diagnostic retention and a textual/chart latency summary
- Material 3 light, dark, and system themes with compact and large-screen navigation
- No accounts, analytics, ads, cloud sync, background service, or invasive permissions

## Architecture

The Flutter layer uses feature-first presentation, Riverpod controllers/providers, domain value objects, gateways, and Drift repositories. Kotlin exposes `ConnectivityManager`, `NetworkCapabilities`, and `LinkProperties` through one method channel and one lifecycle-bound event channel. Dart owns all active probes using `HttpClient`, `InternetAddress.lookup`, and `Socket.connect`.

Every default-network identity change increments a generation. A diagnostic captures its starting generation, limits active operations to three, and discards or marks late results stale when the generation changes.

See [ADR-001](docs/adr/001-architecture-and-privacy.md) for the main design decisions.

## Data handling

Saved on the device:

- diagnostic UTC timestamp, transport category, summary, check type/outcome, TCP duration, and typed error category;
- explicit DNS lookup hostname, UTC timestamp, duration, outcome, and returned public addresses;
- theme, curated target selection, and bounded retention settings.

Never saved: public IP, local IP, DNS-server addresses, SSID/BSSID, device IDs, raw exceptions, or debug logs. See the [privacy policy draft](docs/privacy-policy.md) and [Data safety draft](docs/data-safety.md).

## External endpoints

| Endpoint | Purpose | Data sent |
| --- | --- | --- |
| `https://connectivitycheck.gstatic.com/generate_204` | Small HTTPS reachability check | Normal request metadata and source IP |
| `https://api64.ipify.org` | Live public-IP display | Normal request metadata and source IP |
| `example.com` | System DNS health check | DNS query through the configured resolver |
| `one.one.one.one:443` | Optional Cloudflare TCP timing | TCP connection metadata and source IP |
| `dns.google:443` | Optional Google TCP timing | TCP connection metadata and source IP |
| `github.com:443` | Optional GitHub TCP timing | TCP connection metadata and source IP |

Provider behavior and policies must be rechecked immediately before release. NetPulse sends no account or device identifier.

## Requirements and setup

- Flutter 3.44.6 stable / Dart 3.12.2
- Android SDK 36
- JDK 21

```bash
flutter pub get
dart run build_runner build
flutter run
```

The Android namespace/application ID is currently the Flutter bootstrap placeholder `com.example.netpulse`. Replace it with the owner's permanent ID before any Play upload; application IDs cannot be changed after publication.

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter build appbundle --release
```

Release signing is optional for local/CI build-only validation. To sign, create untracked `android/key.properties` pointing to an untracked keystore. The release workflow accepts protected `SIGNING_KEY_BASE64`, `SIGNING_KEY_ALIAS`, `SIGNING_KEY_PASSWORD`, and `SIGNING_STORE_PASSWORD` secrets.

## Screenshots

Capture phone and tablet screenshots after real-device smoke testing: dashboard online/offline, diagnostic progress/result, DNS A/AAAA result, history chart, and light/dark themes.

## Known limits

- Android is the release platform; non-Android builds receive an unavailable platform-network snapshot.
- Reachability, DNS, and TCP timing are point-in-time observations, not bandwidth or universal connection-quality measurements.
- Captive portals, provider filtering, IPv6/NAT64, VPN routing, and OEM behavior require live device testing.
- The app deliberately rejects custom endpoints, raw IP DNS inputs, `.local`, and private-only DNS answers.

See the [release checklist](docs/release-checklist.md), [manual smoke matrix](docs/manual-test-matrix.md), and [completion report](docs/completion-report.md).
