# Performance notes

## Implemented controls

- Response bytes are consumed as a stream and retained only up to a configurable 256 KB–5 MB cap.
- Breaking from the response stream cancels further subscription work and the per-request `HttpClient` is force-closed.
- Response body lines use `ListView.builder` rather than one tree of rich spans.
- Pretty JSON is skipped above 300 KB to avoid retaining a second large string.
- History is capped and date-pruned; visible lists use lazy builders.
- New sends cancel the prior request token; no polling, background work, or build-triggered I/O is used.

## Measured in this environment

- Automated streaming-cap test: a 256-byte response with a 32-byte cap retained 32 body characters and reported truncation.
- Cancellation test: a delayed local response was cancelled and mapped to the typed cancellation failure.
- Responsive widget tests passed at 360 logical pixels and 1.5× text scale after fixing two detected overflows.
- A debug-signed build cold-started and rendered the request builder on a headless Android 16 / API 36 emulator. HTTP Pocket owned the resumed activity and its filtered logcat contained no Flutter error, fatal exception, or RenderFlex overflow.

## Not yet measured

The headless Play-system emulator produced unrelated system-app ANR dialogs under software rendering, so it was not used to claim interaction latency or frame performance. No physical Android device was available for profile-mode frame, raster, startup, or repeated-request memory measurements. Before release, run:

```bash
flutter run --profile
```

On at least one API 36 physical phone and a large-screen device, inspect Flutter DevTools frame/build/raster times and memory after repeated 5 MB, large JSON, cancellation, rotation, and navigation workflows. Record device model, build, observations, and any trace links here.
