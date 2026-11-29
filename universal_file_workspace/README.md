# FileWorkbench

FileWorkbench is an Android-first, local-only workspace for inspecting and transforming user-selected PDF, image, and plain-text files. It is designed around Android's Storage Access Framework (SAF): users choose every input and output location, originals are not overwritten, and document contents are not uploaded.

The verified Phase 1 results, evidence, and remaining owner-controlled release prerequisites are recorded in the [Phase 1 completion report](docs/phase-1-completion-report.md).

## Product

The Phase 1 product combines focused tools with a shared workspace, recent-file access, honest operation progress, recoverable results, and capability-driven next actions. A generated image can immediately enter another image or PDF workflow; a generated PDF can be viewed, split, reordered, rotated, rendered, or merged.

## Phase 1 Features

- PDF viewing, page thumbnails, merge, selected-page extraction, reorder, rotation, and PDF-to-image rendering.
- JPEG, PNG, and WebP preview, conversion, percentage or bounded resize, rotation, compression controls, batches, and images-to-PDF.
- UTF-8/UTF-16 text viewing and editing, search, counters, save-as, merge, and Unicode text-to-PDF for Latin, Greek, and Cyrillic.
- Adaptive phone/tablet navigation, light/dark/system themes, large-text-safe layouts, recent files, operation history, and configurable output defaults.
- Local processing with bounded queues, cancellation, truthful progress, managed temporary files, cache limits, and free-space checks.

## Screenshots

Production screenshots are intentionally not committed before final branding and permanent application identity are supplied. The required phone and tablet shot list, captions, accessibility checks, and capture matrix are in [docs/play/screenshots-plan.md](docs/play/screenshots-plan.md).

## Local-First Privacy

File contents stay on the device. The app has no analytics SDK, advertising SDK, account system, backend, or upload path. It stores only settings, operation summaries, and durable SAF references/metadata; it never stores source file blobs in the database. See [privacy policy](docs/play/privacy-policy.md) and [Data Safety worksheet](docs/play/data-safety.md).

## Architecture

```mermaid
flowchart LR
  UI[Material 3 features] --> DI[Riverpod providers]
  DI --> FC[Format + capability core]
  DI --> OP[Operation coordinator + queue]
  DI --> DB[(Drift metadata)]
  OP --> IMG[Image engine]
  OP --> PDF[PDF engine]
  OP --> TXT[Text engine]
  OP --> TMP[Managed cache]
  FC --> SAF[Android SAF gateway]
  OP --> SAF
  SAF --> DOCS[User-selected documents]
```

Domain models and policies are platform-neutral. The only Android-specific file-access code lives behind `DocumentGateway`. Operations return typed `OutputArtifact` values and the same capability resolver handles imported and generated files.

## File Access on Android

The native Kotlin gateway uses `ACTION_OPEN_DOCUMENT` and `ACTION_CREATE_DOCUMENT`, persists grants when providers permit it, verifies grants before reuse, and streams content URI data to/from app-private cache using 64 KiB buffers. Only metadata, small signature headers (maximum 64 KiB), commands, cancellation, and copy progress cross the method channel; full files never do. No broad storage permission is requested.

## Processing Engine

Heavy work runs outside Flutter's UI isolate. A one-at-a-time heavy-operation queue limits peak memory, cancellation is propagated into native copies and CPU work, partial files are removed, output completion is verified before success, and interrupted operation records recover as failed on next startup. Managed operation scratch space is cleaned after every terminal state; retained results are subject to age and size budgets.

## Supported Formats

| Family | Inputs | Outputs |
|---|---|---|
| PDF | Signature-validated PDF | PDF, PNG, JPEG |
| Image | JPEG, PNG, WebP | JPEG, PNG, WebP, PDF |
| Text | UTF-8, UTF-8 BOM, UTF-16 LE/BE; `.txt`, `.md` | UTF-8/UTF-16 text, PDF |

Unsupported or ambiguous formats are identified honestly. Office documents, archives, OCR, encryption, signatures, annotations, and cloud conversion are outside Phase 1.

## Capability Matrix

| Selection | Available actions |
|---|---|
| One PDF | View, extract, reorder, rotate, render pages, merge with more PDFs |
| Multiple PDFs | Merge |
| One image | Preview, convert, resize, rotate, compress, add to PDF |
| Multiple images | Batch transforms, create PDF |
| One editable text file | View/edit/search, save-as, create PDF, merge with more text |
| Multiple text files | Merge |
| Unsupported file | Details, access-state recovery, remove from recents |

## Performance Strategy

Inputs from providers are streamed into private cache, image decode size is capped at 50 megapixels, large text changes to view-only/unsupported modes, PDF rendering is page-based and bounded, output work is serialized, and storage is checked before materialization/output allocation. Measured scenarios and the device/test environment are recorded in [docs/performance.md](docs/performance.md).

## Security

- No `MANAGE_EXTERNAL_STORAGE`, legacy storage, camera, contacts, location, advertising, or internet permission in the release manifest.
- Content URIs and app-cache paths are validated natively; arbitrary paths are rejected.
- Logs redact names, URIs, paths, and document contents.
- Backups are disabled so persisted references and operation metadata are not copied off-device by Android backup.
- Corrupt, oversized, revoked, unsupported, cancelled, and low-storage cases use typed failures and do not report false success.

Audit details are in [docs/security-privacy-audit.md](docs/security-privacy-audit.md).

## Testing

The repository includes unit, widget, platform-contract, persistence, real-fixture engine, and Android integration tests. Fixtures cover valid/corrupt PDFs, JPEG/PNG/WebP (including alpha), malformed images, UTF-8/BOM/UTF-16 text, and unsupported encodings. The release commands are:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --coverage
flutter test -d <android-device> integration_test/phase1_flows_test.dart
flutter build apk --debug
flutter build appbundle --release
```

## Project Structure

```text
lib/
  app/                  bootstrap, providers, adaptive shell
  core/                 failures, logging, resource policy
  file_core/            file models, detection, capabilities
  platform/documents/   Dart SAF contract and Android channel client
  processing/           operations, queue, cancellation, temp lifecycle
  engines/              image, PDF, and text implementations
  persistence/          Drift database and repositories
  features/             home, workspace, viewers, tools, results, settings
android/.../documents/  native Kotlin SAF gateway
test/                   unit/widget/contract tests and deterministic fixtures
integration_test/       Android end-to-end flows
docs/                   ADRs, audits, performance, release and Play material
```

## Running Locally

Prerequisites: Flutter 3.44.6, Dart 3.12.2, JDK 17 or newer, and Android SDK/API 36.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d <android-device>
```

The app requires Android 7.0/API 24 or newer. Use an API 36 emulator for the release-baseline checks.

## Building Android

```sh
flutter build apk --debug
flutter build appbundle --release
```

Release signing is deliberately absent from source control. Before Play upload, replace the temporary `dev.fileworkbench.local` identity, configure an uncommitted upload key/Play App Signing, provide final branding, and build the AAB again. See [docs/release.md](docs/release.md).

## Known Limitations

- Phase 1 is Android-only; iOS, desktop, and web are not release targets.
- Some document providers do not offer durable grants; those files must be reselected after access expires.
- PDF passwords are not requested in Phase 1; encrypted PDFs produce a clear unsupported/password error.
- Text-to-PDF embeds Noto Sans for Latin, Greek, and Cyrillic. Other scripts are rejected rather than silently rendered incorrectly.
- Results remain in app-private cache until saved/shared and are eventually evicted; cache is not permanent storage.
- Final Play identity, signing credentials, screenshots, legal publisher identity/contact details, and store-console submission require the product owner.

## Roadmap

The architecture leaves extension points for additional file families, OCR/scanning, annotations/redaction, archives, saved multi-step workflows, explicit-consent cloud conversions, and additional platforms. These additions must preserve capability-based actions, typed artifacts, explicit privacy boundaries, and honest format fidelity.
