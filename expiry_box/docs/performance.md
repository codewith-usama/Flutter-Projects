# Performance notes

## Design controls

- Expiry/status/category indexes bound upcoming and filter queries.
- Search input is debounced by 250 ms.
- Date comparisons are inexpensive date-only calculations with no I/O during widget builds.
- Attachment data is streamed during copy rather than retained in widget state as full-resolution images.
- No background network service, periodic polling, or rebuild-triggered I/O exists.

## Not yet measured

Profile-mode measurements on a physical Android device are not available in this environment. Before release, populate this document with startup time, frame/build/raster timings, memory after repeated attachment workflows, and search behavior with at least 1,000 fabricated items. Use:

```bash
flutter run --profile
```

Inspect Flutter DevTools Performance and Memory views on an API 36 physical device. Do not claim a performance improvement without recording before/after evidence.

