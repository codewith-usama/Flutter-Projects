# Security and privacy audit

Audit date: 2026-09-27

## Outcome

Source review found no app content-upload path, analytics/ads SDK, embedded secret, broad-storage request, cleartext workaround, or direct external-file path assumption. The app uses user-mediated SAF access and app-private processing storage. The final merged release manifest and packaged AAB were also inspected.

## Data flow

1. Android DocumentsUI returns a `content://` URI plus scoped grant.
2. Dart receives bounded metadata/signature bytes only.
3. When an engine requires a path, Kotlin streams the provider into a canonical path beneath `cacheDir` using a 64 KiB buffer.
4. CPU work runs locally and writes beneath the managed app cache.
5. Save streams to a user-created SAF destination; Share occurs only after a user action through Android's sharesheet.
6. Scratch files are removed on terminal operation states; retained results are evicted by lifecycle/budget rules or Clear local data.

## Permissions and components

- Source release manifest declares no `<uses-permission>`.
- No `MANAGE_EXTERNAL_STORAGE`, `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `READ_MEDIA_*`, internet, camera, contacts, location, microphone, notification, or advertising-ID permission is requested by app source.
- Main activity is exported only because it is the launcher. It uses `singleTop`, an empty task affinity, and explicit configuration handling.
- `android:allowBackup="false"` and `android:fullBackupContent="false"` prevent Android backup of local metadata/cache.
- The merged release manifest has minimum SDK 24 and target SDK 36. Its only `<uses-permission>` is AndroidX's app-signature `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`; it adds no user-granted capability.
- The merged Share `FileProvider` is non-exported, grants URI permissions, and exposes only `cache/share_plus/`.
- Other merged providers/activities are non-exported. The AndroidX profile receiver is exported only behind the platform `android.permission.DUMP` permission.

## Boundary validation

- Native input/destination URIs must use the `content` scheme.
- Native local paths are canonicalized and must be descendants of the app cache; path traversal and arbitrary source paths are rejected.
- Header reads are capped at 65,536 bytes and MIME/extension are treated as hints, not authority.
- Database rows contain references/metadata/history, never source file blobs.
- Deletes are restricted to the managed results root.
- Free-space policy preserves at least 128 MiB before provider materialization or output allocation where Android can report capacity.

## Untrusted input controls

- Typed detection and engine errors cover corrupt/zero-byte/mismatched/unsupported files.
- Images above 50 megapixels are rejected before unsafe transform work.
- PDF work is page-based; rendering scale is capped and selected ranges are validated.
- Text decoding recognizes UTF BOMs/validated UTF-8 and rejects unsupported bytes instead of replacement-character corruption.
- Text-to-PDF rejects scripts outside the embedded font coverage.
- Heavy jobs are serialized, cancellation removes partial local outputs, and success is emitted only after output write completion.

## Logging and secrets

The release logger records redacted category/status data only. No URI, path, filename, text, image/PDF content, or stack trace containing user identifiers is intentionally logged. Repository search and source review found no signing key, password, API token, backend endpoint, or analytics configuration. CI permissions are `contents: read`; action versions are immutable commit SHAs.

## Privacy claims

The implementation supports these statements: processing is on-device; content is not uploaded; no account is required; no analytics or ads are included; the app stores local settings, operation summaries, and user-selected document references; originals are not overwritten by default. These claims must be re-reviewed if any dependency, crash service, cloud feature, provider SDK, or telemetry is added.

## Residual risks and release controls

- PDF/image parsers process attacker-controlled content. Keep dependencies patched, run corrupt/oversize fixtures, and monitor upstream advisories.
- A destination provider can fail or revoke access mid-stream. The UI preserves the completed local result for retry and never claims a failed save succeeded.
- Share hands a result to an app selected by the user; that receiving app has its own privacy behavior.
- Persisted SAF grants and recents reveal metadata locally. Clear local data and per-recent removal provide deletion controls.
- Physical-device provider, low-storage, process-death, accessibility, and network-observation checks remain mandatory for each signed release candidate.

## Authoritative platform posture

Android's [Storage Access Framework guidance](https://developer.android.com/training/data-storage/shared/documents-files) supports user-mediated document access without broad storage privileges. Google Play's [target API policy](https://support.google.com/googleplay/android-developer/answer/11926878) must be rechecked at submission; this build targets API 36. All Files Access remains intentionally absent.

## Final artifact evidence

- Release AAB: `build/app/outputs/bundle/release/app-release.aab`, 73 MiB on disk, SHA-256 `0be3d0425ca1416700acfeb3442dac1dbfb4fa578962d012c1cefa0ead942a25`.
- The AAB includes arm64-v8a, armeabi-v7a, and x86_64 Flutter/PDFium/SQLite native libraries, Flutter notices, and the two Noto Sans font assets.
- The AAB is intentionally unsigned because no owner upload key was provided. No key or signing password exists in source.
