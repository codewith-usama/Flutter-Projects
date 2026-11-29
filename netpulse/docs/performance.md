# Performance notes

## Implemented safeguards

- Native event callbacks replace polling and are disposed deterministically.
- Dashboard I/O is provider-driven rather than triggered by widget rebuilds.
- Public IP has a 30-second, generation-scoped in-memory cache.
- Diagnostic work has per-operation and 15-second overall deadlines, three-operation concurrency, and stale-run rejection.
- History is pruned by age/count, reads are capped, and charts use only the small bounded per-session target set.
- Riverpod providers isolate async state and avoid mutable global services.

## Measurement status

Static analysis, deterministic tests, and release build are recorded in the completion report. Flutter profile-mode frame, memory, startup, socket, and repeated-run measurements require a physical Android device and are not verified in this environment.

Recommended device pass:

```bash
flutter run --profile
```

Use DevTools Performance and Memory while launching cold, switching all destinations, running 20 diagnostics, switching networks mid-run, opening history repeatedly, and resuming the app. Verify no duplicate probe burst, lingering sockets, callback growth, sustained memory growth, or missed frames.
