# Performance notes

The app performs one snapshot channel call on launch, explicit refresh, and app
resume after a 30-second throttle. Static system/sensor data is not polled.
Report generation is synchronous, pure, and bounded; the native sensor list is
capped at 200 entries and rendered lazily.

No timer, background service, network client, database, sensor stream, or
analytics SDK exists. Riverpod owns the external boundary and the five
destinations preserve local UI state in an `IndexedStack`.

Static analysis and deterministic tests have been run. A release APK installed
and rendered a valid snapshot on an API 36 emulator without an app crash. The
headless emulator had an abnormally slow cold boot and raised a System UI
watchdog, so its startup time is not a useful app measurement. Flutter
profile-mode frame/build/raster timings and repeated-refresh memory behavior
remain **not verified** because the connected physical Android device became
unavailable before installation.

Manual profile command:

```bash
flutter run --profile
```

On a physical device, inspect startup, switching among all destinations,
expanding a long sensor list, repeated refresh, report copy/share, and portrait /
landscape transitions in DevTools. Record device/API and measurements here
before release.
