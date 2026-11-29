# Phase 1 completion report

Verification date: 2026-09-27

## Product delivered

FileWorkbench Phase 1 is implemented as an Android-first, local-only Flutter application. It provides a shared workspace, recent documents, operation history, recoverable result screens, capability-driven follow-on actions, adaptive Material 3 phone/tablet navigation, light/dark/system themes, and user-controlled save/share flows. The Android application launches on API 36 and requires API 24 or newer.

## Supported file formats

- PDF: signature-validated viewing and transformations; PDF output plus JPEG/PNG page rendering.
- Images: JPEG, PNG, and WebP input/output; image sequences can produce PDF.
- Text: validated UTF-8, UTF-8 BOM, and UTF-16 LE/BE for `.txt` and `.md`; UTF-8/UTF-16 save and PDF output.
- Text-to-PDF embeds Noto Sans and supports Latin, Greek, and Cyrillic. Ambiguous, corrupt, encrypted/password-protected, unsupported-encoding, and unsupported-script inputs are rejected with explicit states.

## Operations implemented

- Image preview, JPEG/PNG/WebP conversion, percentage/bounded resize, rotation, quality control, transparent-to-JPEG compositing warning, batch processing with partial results, and images-to-PDF.
- PDF viewing with lazy pages, zoom, page indicator and thumbnails; ordered merge, selected-page extraction, full reorder, selected-page rotation, and selected-page JPEG/PNG rendering without rasterizing PDF mutations.
- Text view/edit/search/count, dirty-state protection, save-as, ordered text merge with separators, and Unicode PDF generation.
- FIFO heavy-operation scheduling, validation/estimation/execution stages, progress, cancellation, cleanup, retryable save, explicit share, history, and continued processing from generated image/PDF results.

## Architecture

The code separates Material 3 feature UI, Riverpod dependency wiring, format/capability domain logic, a typed operation engine/queue, image/PDF/text engines, Drift repositories, managed cache lifecycle, and a platform-neutral `DocumentGateway`. Typed `OutputArtifact` values and the same capability resolver connect imported and generated documents. Architectural decisions are recorded in `docs/adr/ADR-001` through `ADR-006`.

## Native Android work

The Kotlin SAF gateway implements `ACTION_OPEN_DOCUMENT`/`ACTION_CREATE_DOCUMENT`, multiple selection, persistable grant capture/verification/release, bounded metadata/header reads, available-cache reporting, and cancellable URI-to-cache/cache-to-URI streaming with 64 KiB buffers and byte progress. It validates `content://` schemes and canonical app-cache paths. Android builds use compile/target SDK 36, minimum SDK 24, JDK 21, and Java/Kotlin target 17.

## Dependencies and licenses

Runtime packages are exactly locked. Direct dependencies and licenses are documented in `docs/dependency-audit.md`; primary licenses are MIT, BSD-3-Clause, and Apache-2.0. Noto Sans is SIL OFL 1.1. PDFium and transitive notices remain packaged. The 2026-09-26 OSV batch query found zero known advisories for all resolved Pub package versions; native PDFium advisories still require release-by-release review. `pdfrx` remains intentionally pinned to 2.4.8 for the selected Flutter compatibility baseline.

## Android permissions

The final merged release manifest requests no dangerous or broad storage permission and no internet permission. Its sole `<uses-permission>` is AndroidX's application-signature receiver permission. The launcher activity is exported; the share provider, share receiver, URL launcher activity, and AndroidX initialization provider are not. The profile installer receiver is guarded by `android.permission.DUMP`. Backup is disabled.

## File/privacy behavior

Users select every source and destination through Android DocumentsUI. Processing stays on device; the app contains no account, backend, upload path, ads, or analytics. Full document bytes do not cross the Flutter method channel. Originals are not overwritten by default. The database stores settings, operation summaries, and SAF references/metadata—not source blobs or retained output filesystem paths. Scratch data is removed at terminal states; retained results have a 512 MiB budget and seven-day expiry. Clear local data removes app-owned metadata/cache without deleting user documents.

## Security review

Source, merged manifest, FileProvider scope, URI/path validation, logging, secrets, temp lifecycle, dependency behavior, and packaged native libraries were reviewed. No embedded secret, cleartext workaround, content logging, hidden network path, or unexpected dangerous permission was found. Startup recovery marks interrupted work failed and scrubs legacy output paths/URIs. Remaining parser risk is bounded with typed detection, size/page/scale controls, one heavy job at a time, malformed fixtures, and dependency review.

## Performance measurements

The repeatable probe used 20 MP images, a 15-image PDF build, a 100-page PDF, repeated operations, 1.92 MiB text, 60 recents, cache inspection, and active cancellation. Representative results: 20 MP JPEG→WebP 6,511 ms; 20 MP PNG→JPEG 6,443 ms; 15 images→PDF 3,763 ms; inspect 100-page PDF 9 ms; render 10/100 pages 1,241 ms; active 20 MP cancellation 30 ms with no output. Maximum process RSS was 712.6 MiB including synthetic source construction. API 36 emulator cold launch after clearing data was 4,552 ms. Full methodology and limitations are in `docs/performance.md`.

## Tests

- Final clean-state test run: **108 passed, 0 failed**.
- Coverage: **1,734/4,262 lines, 40.69% overall**, recorded in `coverage/lcov.info` and CI. The specification's aspirational 60% overall target is not met; generated Drift code and feature UI materially reduce the aggregate. Critical tested files include operation engine/queue and core policies at 100%, PDF engine 88.8%, text engine 90.6%, format detection 94.9%, and image engine 62.9%. This is recorded rather than obscured, consistent with the specification's instruction not to block solely on decorative/generated coverage.
- API 36 Android integration: **6/6 test groups passed**, covering all seven required logical flows (some related PDF/text flows share a test group).
- Analyzer: **No issues found** with fatal infos/warnings.
- Formatting: **67 files checked, 0 changed**.
- Native SAF local-provider selection and persisted access were manually verified across force-stop/restart on API 36. Physical-device, tablet, and Google Drive-provider runs were unavailable and are not claimed.

## Builds

- Debug APK: succeeded; 181 MiB; SHA-256 `9fe4bece6f9284ab0215d441758e5bcd20e4d1e2713f8f697ed6a43711709593`; v2 debug signature verified.
- Release AAB: succeeded; 73 MiB on disk (Flutter reported 76.4 MB); SHA-256 `0be3d0425ca1416700acfeb3442dac1dbfb4fa578962d012c1cefa0ead942a25`.
- The AAB packages arm64-v8a, armeabi-v7a, and x86_64 Flutter/PDFium/SQLite libraries, notices, and Noto fonts.
- The release AAB is intentionally unsigned because owner signing credentials were not provided. No signing secret is committed.

## Play Store readiness

Draft privacy policy, Data Safety worksheet, short/full listing copy, screenshot/feature-graphic plan, content-rating worksheet, testing-track guidance, release notes, release procedure, and release checklist are present under `docs/play/`. The engineering candidate builds and the release manifest is suitable for owner review. Upload is blocked until the owner supplies a permanent application ID, final branding, legal/publisher/support details, hosted privacy-policy URL, upload-key/Play App Signing configuration, approved screenshots/feature graphic, and Play Console choices. The exact signed candidate must then complete physical-device/provider/manual checks and Play-generated install testing.

## Known limitations

- Android is the only Phase 1 release target.
- Provider grant durability varies; expired documents require reselection.
- Password/encrypted PDFs are detected but cannot be opened.
- Text-to-PDF intentionally rejects scripts outside bundled font coverage.
- Results in private cache are temporary until saved/shared.
- Overall coverage remains below the aspirational 60% target; coordinator/UI and generated database paths are the main gaps.
- No physical Android phone/tablet, configured Google Drive provider, signed Play bundle, network-capture run, or hosted GitHub Actions run was available in this workspace.

## Deferred items

No required Phase 1 PDF/image/text operation was deferred. Owner-controlled release identity, branding, signing, legal approval, store assets, and console submission remain external prerequisites. Physical-device/provider/performance/accessibility/network QA and hosted clean-checkout CI must be completed on the exact signed candidate before production rollout. Additional automated coordinator/UI coverage should be raised in the next hardening pass.

## Future Phase 2 recommendations

Prioritize physical-device performance and accessibility hardening, broader coordinator/controller coverage, saved multi-step workflows, OCR/scanning, annotations/redaction, archives, more text/font families, and additional file formats/platforms. Any cloud conversion must be explicit-consent, capability-gated, and accompanied by a new privacy/Data Safety/security review. Upgrade the Flutter/PDF stack in a dedicated compatibility change and re-run parser/advisory/performance gates.
