# Data inventory and native allowlist

This file is the privacy boundary for the Android channel. A new field should be
added only when it is diagnostically useful, supported by a public API, and does
not carry disproportionate privacy or permission cost.

| Category | Allowed fields | Android source | Reason |
|---|---|---|---|
| System | manufacturer, model, device family, release, API, security patch, build type/tags, locale, time zone, 32/64-bit ABIs | `Build`, `Configuration`, `TimeZone` | Reproduce OS/device environment |
| Display | physical/window pixels, window dp, density/DPI, refresh modes, font scale, orientation | `DisplayMetrics`, `WindowMetrics`, `Configuration` | Diagnose layout/rendering issues |
| Memory | total, available, low-memory flag | `ActivityManager.MemoryInfo` | Diagnose resource pressure; point-in-time only |
| Storage | total/available bytes, fixed scope label | `StatFs(filesDir)` | Diagnose app-volume capacity without broad storage access |
| Battery | percentage and charge state | `ACTION_BATTERY_CHANGED` sticky broadcast | Useful transient environment context |
| Thermal | current coarse Android thermal status | `PowerManager` | Diagnose throttling context; unsupported below API 29 |
| Capabilities | camera, Bluetooth, BLE, NFC, GPS feature flags | `PackageManager.hasSystemFeature` | Hardware-presence context without scanning or permission prompts |
| Sensors | name, Android type, vendor, version, range, resolution, power | `SensorManager.getSensorList` | Hardware metadata only; no readings |
| App | label, package, version/build, target SDK, install/update time, debug flag | `PackageManager`, `ApplicationInfo` | Reproduce app environment |

The channel returns only primitive maps/lists and uses explicit `available`,
`unavailable`, and `unsupported` values. Dart validates schema version 1 and all
field types before data reaches the UI.

## Hard denylist

Do not add any of the following to the UI, logs, native payload, clipboard, or
report:

- IMEI, IMSI, SIM serial, phone number, hardware serial
- Android ID, advertising ID, or any invented fingerprint
- Wi-Fi SSID/BSSID, MAC addresses, IP/network identifiers
- accounts, contacts, call/SMS data, notification content
- precise/coarse location or location-derived network details
- installed-app inventory or broad package visibility
- raw sensor streams

## Permission policy

The release manifest requests no Android platform permission and no dangerous or
runtime permission. AndroidX contributes an app-specific
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` protected at signature level; it is
internal to the app and cannot expose user data. In particular, the app must
never request `READ_PHONE_STATE`, contacts, location, nearby devices, broad
storage, or `QUERY_ALL_PACKAGES` for v1. Debug/profile manifests contain
`INTERNET` only for Flutter development tooling; it does not appear in the
merged release manifest.
