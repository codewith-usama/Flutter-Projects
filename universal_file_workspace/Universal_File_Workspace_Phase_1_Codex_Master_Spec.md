# Universal File Workspace — Phase 1 Codex Master Specification

> **Project codename:** FileWorkbench  
> **Document purpose:** Complete autonomous implementation specification for Phase 1  
> **Primary release target:** Android / Google Play  
> **Prepared:** 20 September 2026  
> **Status:** Approved direction for Phase 1; implementation may proceed autonomously

---

# 0. How Codex must use this document

You are the lead product engineer, Flutter engineer, Android engineer, QA engineer, security reviewer, performance engineer, and release engineer for this project.

This document is the authoritative Phase 1 specification.

Your job is not merely to generate screens or make individual converters work. Your job is to build a production-quality, local-first file workspace that is useful as a standalone Google Play application **and** creates a durable architecture for later document families and workflows.

Work autonomously.

Do not stop after every phase to request approval.

For ordinary engineering decisions:

1. inspect the repository;
2. inspect official/current documentation when the decision depends on platform or package behavior;
3. choose the safest maintainable option;
4. record material decisions;
5. implement;
6. test;
7. continue.

Stop only when a decision genuinely cannot be made safely without the owner, such as:

- permanent Android application ID if it has not been supplied before release;
- production signing credentials;
- Play Console credentials or access;
- paid/proprietary SDK purchase approval;
- legal/company identity needed for a privacy policy;
- a new permission or data-collection behavior that materially changes the approved privacy model;
- a policy conflict that prevents the approved feature from being shipped.

If one of those blocks only release—not development—continue development using a clearly documented placeholder and create a release blocker note.

Do not invent credentials.

Do not commit credentials.

Do not claim commands/tests/builds were executed unless they were actually executed.

---

# 1. Product thesis

Build a **local-first universal file workspace**.

The product is NOT intended to recreate Microsoft Word, Excel, Adobe Acrobat, or a complete desktop office suite.

The product should answer this simpler and more useful question:

> “I have one or more files. What useful things can I safely do with them on my phone right now?”

The experience should be:

```text
Select/Open files
       ↓
Detect format and capabilities
       ↓
Show only valid actions
       ↓
Configure operation
       ↓
Preview when useful
       ↓
Process locally
       ↓
Save / Share / Continue with another operation
```

The long-term product direction is a file-processing workspace where operations can later compose into reusable workflows.

Phase 1 must establish that foundation while shipping a useful set of PDF, image, and text capabilities.

---

# 2. Why this product exists

Existing apps often fall into one of these categories:

- single-purpose format converter;
- PDF-only utility;
- image-only utility;
- cloud-first conversion service;
- large office suite;
- file manager with weak transformation tools.

This product should differentiate itself through:

1. **local-first processing;**
2. **minimal storage permissions;**
3. **consistent workflows across file types;**
4. **clear privacy behavior;**
5. **multi-file operations;**
6. **strong large-file and failure handling;**
7. **a capability-driven interface instead of dozens of unrelated converter screens;**
8. **a reusable operation engine that can later support DOCX, XLSX, OCR, signing, and advanced workflows.**

---

# 3. Phase 1 product promise

Phase 1 should be publishable and useful even if no later phase is ever implemented.

The user should be able to:

- open/import compatible files through the Android system document picker;
- preview PDFs, supported images, and plain-text files;
- inspect basic file details;
- convert common image formats;
- resize/compress supported images;
- combine multiple images into a PDF;
- merge multiple PDFs;
- extract selected PDF pages into another PDF;
- reorder/rotate PDF pages when the selected PDF engine safely supports it;
- render PDF pages to images;
- edit plain-text files safely;
- convert plain text to PDF;
- combine multiple text files;
- see progress for expensive operations;
- cancel operations;
- recover cleanly from failures;
- view recent files and recent operations;
- save results using Android's document creation flow;
- share generated outputs;
- continue processing a generated result through another compatible operation.

Everything in Phase 1 should work without creating an account.

Everything in Phase 1 should work without the application's own backend.

Everything in Phase 1 should process user file contents on-device.

---

# 4. Phase 1 supported file families

## 4.1 PDF

Phase 1 support:

- `.pdf`
- MIME `application/pdf`
- signature validation where feasible (`%PDF-`)

Capabilities:

- view;
- page thumbnails where practical;
- page count;
- file details;
- merge PDFs;
- extract/split selected pages;
- reorder pages if the chosen engine supports it reliably;
- rotate pages if the chosen engine supports it reliably;
- render selected/all pages to JPG or PNG;
- create PDFs from images;
- create PDFs from text;
- save/share;
- pass the generated PDF into another operation.

Not Phase 1:

- direct arbitrary PDF text editing;
- OCR;
- redaction;
- signatures;
- form filling;
- password removal;
- password creation;
- PDF/A conversion;
- advanced compression;
- annotations beyond whatever is necessary for internal preview;
- cloud conversion.

## 4.2 Images

Primary Phase 1 inputs:

- JPEG / JPG;
- PNG;
- WebP.

Primary Phase 1 outputs:

- JPEG;
- PNG;
- WebP;
- PDF.

Capabilities:

- preview;
- dimensions;
- size;
- format;
- convert format;
- resize;
- rotate;
- flip if inexpensive and cleanly supported;
- JPEG/WebP quality control;
- batch conversion;
- images to PDF;
- save/share;
- continue result into another operation.

Do not silently flatten animated content or destroy animation while pretending the conversion preserved the original semantics.

If animated WebP or another animated format is detected and Phase 1 does not preserve animation, show it as unsupported for conversion or explicitly explain that only a static frame would be processed **before** the user starts the operation.

Do not make unverifiable claims such as “all metadata removed” unless the encoder behavior has been verified and tested.

## 4.3 Plain text

Phase 1 support:

- `.txt`;
- `.md` as plain text;
- UTF-8;
- UTF-8 with BOM;
- optionally UTF-16 only if reliable detection/decoding is implemented and tested.

Capabilities:

- view;
- edit;
- search;
- basic replace if implementation remains simple and safe;
- copy;
- save-as;
- convert to PDF;
- merge multiple text files;
- count lines/words/characters;
- save/share.

Markdown is treated as text in Phase 1.

A rendered Markdown editor/renderer is optional and should NOT block Phase 1.

---

# 5. Explicitly unsupported in Phase 1

Do not allow scope creep.

The following belong to future phases:

- full DOCX editor;
- full XLSX editor;
- PPTX editor;
- DOCX → PDF;
- XLSX → PDF;
- PPTX → PDF;
- PDF → DOCX;
- OCR;
- scanner/camera document capture;
- e-signatures;
- PDF redaction;
- cloud sync;
- Google Drive API integration;
- Dropbox API integration;
- OneDrive API integration;
- app accounts;
- team collaboration;
- cloud conversion backend;
- AI summarization;
- AI file editing;
- background folder watching;
- automatic bulk device scanning;
- unrestricted file-system browsing;
- archive extraction;
- ZIP/RAR tools;
- audio/video transcoding;
- executable/APK manipulation;
- encryption vault;
- network file shares;
- LAN file transfer.

The architecture must make future extension possible without implementing these now.

---

# 6. Product principles

## 6.1 Local first

File contents stay on-device in Phase 1.

No file content is uploaded to an application-owned server.

No hidden telemetry should include file names, paths, document contents, hashes, previews, or metadata.

## 6.2 User-controlled file access

Use Android's privacy-preserving document APIs.

The user explicitly selects files.

The user explicitly selects the destination for exported files.

Do not request unrestricted storage access merely for convenience.

## 6.3 Capability-driven UI

Do not show 50 independent converter buttons without context.

Each selected file should be mapped to valid capabilities.

Examples:

```text
photo.png
─────────
View
Convert image
Resize
Compress
Rotate
Create PDF
Details
```

```text
report.pdf
──────────
View
Merge with PDFs
Extract pages
Reorder pages
Rotate pages
PDF to images
Details
```

```text
notes.txt
─────────
View / Edit
Text to PDF
Merge text
Word count
Details
```

The central `CapabilityResolver` must determine what operations are available.

Widgets must not contain duplicated format rules.

## 6.4 Never destroy originals by default

Phase 1 should prefer:

- Save As;
- Create Copy;
- Export;
- Share.

Do not overwrite a source file unless an explicit later feature is designed for safe in-place editing.

Text editing should also default to Save As unless the source's persisted write permission has been verified and the UI clearly communicates an overwrite action.

## 6.5 Honest progress and honest results

Do not display fake percentages.

If exact progress is known, show it.

If only stages are known, show stage progress.

If an operation cannot determine percentage accurately, use indeterminate progress plus the current stage.

Never report success before the output has been fully written and closed.

---

# 7. Navigation and information architecture

Use a small number of stable top-level destinations.

Recommended:

```text
Home
Workspace / Recents
Operations
Settings
```

Alternative naming may be chosen if UX testing suggests something clearer.

Do not add a routing dependency purely because the app has four tabs.

Standard Flutter navigation is acceptable unless deep links or complex nested restoration become real requirements.

---

# 8. Home screen

The Home screen should make the product understandable within seconds.

## Header

- app name;
- concise subtitle such as “Private file tools, on your device”;
- settings shortcut only if needed.

## Primary actions

Prominent:

- Open file;
- Select multiple files.

## Quick workflows

Show a restrained set:

- Images → PDF;
- Merge PDFs;
- Image Converter;
- PDF → Images;
- Text → PDF.

Do not show unavailable future tools.

## Recent section

Display recently selected/generated files that still have valid access.

For each recent item:

- file name;
- type icon;
- size if known;
- last opened/created;
- source/result indicator;
- context actions.

If persisted access is no longer valid:

- do not crash;
- display “Access expired”;
- offer Re-select or Remove from recents.

---

# 9. File details screen

Provide a reusable file details presentation.

Possible fields:

- display name;
- detected format;
- reported MIME type;
- actual signature/format confidence;
- size;
- modified date if provider exposes it;
- source provider label when known;
- image dimensions;
- PDF page count;
- text encoding;
- access mode: read / write;
- whether URI permission is persisted.

Do not display a raw filesystem path if a document provider exposes only a content URI.

Do not imply that content URIs are ordinary paths.

---

# 10. PDF viewer experience

Requirements:

- smooth scrolling;
- zoom;
- page indicator;
- large document lazy rendering;
- error state for invalid/corrupt/encrypted PDFs;
- loading state;
- page thumbnails only if memory/performance remain acceptable;
- dark app chrome without corrupting PDF colors;
- landscape behavior;
- tablet behavior;
- accessibility around controls.

Do not load all rendered pages into memory.

The viewer should be backed by a maintained PDF engine with lazy page rendering.

At implementation time, evaluate the current `pdfrx`/`pdfrx_engine` releases and their exact supported APIs.

As of the planning date, `pdfrx` is MIT-licensed, PDFium-based, and advertises viewing, editing/page manipulation, and combining capabilities. Re-verify current package health, license, API, and native binary implications before pinning a version.

If the selected open-source engine cannot reliably implement a required PDF mutation:

1. document the gap;
2. choose another maintained open-source solution if one exists;
3. do not silently add a commercial SDK;
4. do not fake the feature;
5. downgrade that specific operation from Phase 1 only if necessary while preserving the rest of the product.

---

# 11. PDF merge workflow

User journey:

```text
Merge PDFs
    ↓
Select 2+ PDFs
    ↓
Validate each file
    ↓
Show ordered list
    ↓
Drag to reorder
    ↓
Optional output name
    ↓
Merge
    ↓
Preview result
    ↓
Save / Share / Continue
```

Requirements:

- minimum 2 PDFs;
- validate access before starting;
- detect unsupported/encrypted/corrupt input;
- show each file's page count where feasible;
- allow reordering;
- do not hold every document fully in memory;
- preserve page order;
- clean temporary files after success/failure/cancellation;
- never modify originals;
- deterministic file naming;
- collision-safe export.

If one input becomes unavailable after selection, fail before output mutation and identify the affected item.

---

# 12. PDF extract/split workflow

Phase 1 should support the simpler, higher-value form:

> select pages from one PDF and export those pages as a new PDF.

UI:

- page thumbnails when practical;
- page number labels;
- multi-select;
- Select All;
- clear selection;
- optional page-range text field only if it can be validated cleanly.

If implementing range syntax, support documented forms such as:

```text
1-3
5
8-10
```

Reject:

- descending ranges unless intentionally supported;
- zero;
- negative page numbers;
- pages beyond document length;
- malformed strings.

Do not create an empty PDF.

---

# 13. PDF reorder/rotate

These are Phase 1 requirements only if the selected PDF engine exposes safe, well-tested page manipulation APIs.

Reorder:

- thumbnail/page list;
- drag;
- preserve all pages exactly once;
- no accidental duplication/deletion.

Rotate:

- 90° increments;
- selected page or selected pages;
- preview final orientation.

If engine limitations require expensive full rasterization to implement these, do NOT rasterize entire PDFs merely to claim support.

Preserving document quality is more important than checking a feature box.

---

# 14. PDF to image workflow

Allow rendering:

- current page;
- selected pages;
- all pages.

Outputs:

- PNG;
- JPEG.

Settings:

- output format;
- JPEG quality where applicable;
- target render scale/DPI preset.

Avoid misleading DPI precision if the library only exposes scale.

For many pages:

- show estimated output count;
- write one output at a time;
- avoid keeping all pages in memory;
- allow cancellation;
- export multiple outputs to a user-selected directory only if the chosen Android SAF flow supports this safely;
- otherwise create a managed batch export flow that asks for a destination and writes sequentially.

If directory export complicates Phase 1 excessively, support sharing/saving generated pages through a result list and explicitly document the limitation.

---

# 15. Images to PDF workflow

User journey:

```text
Images → PDF
   ↓
Select images
   ↓
Preview list
   ↓
Reorder
   ↓
Configure page layout
   ↓
Generate
   ↓
Preview
   ↓
Save / Share / Continue
```

Settings:

- page size:
  - Original/Fit;
  - A4;
  - Letter;
- orientation:
  - Auto;
  - Portrait;
  - Landscape;
- margins:
  - None;
  - Small;
  - Medium;
- image fitting:
  - contain;
  - cover only if cropping is made explicit.

Do not silently crop by default.

Correct image EXIF/orientation handling must be verified.

Use the maintained Dart `pdf` package or another verified open-source producer for creating new PDFs.

At planning time, the `pdf` package is Apache-2.0 and supports multi-page PDF creation from text/images. Re-check the exact release before pinning.

---

# 16. Image converter

Supported output:

- JPEG;
- PNG;
- WebP.

For each output expose only settings that make sense.

JPEG:

- quality;
- background behavior when source has alpha.

PNG:

- no fake “quality” percentage unless it maps to a real compression parameter users can understand.

WebP:

- quality;
- lossless toggle only if the selected encoder clearly supports it.

If converting transparency to JPEG:

- never silently use an arbitrary black background;
- default to white or allow background selection;
- explain that JPEG does not support transparency.

Batch conversion:

- multiple inputs;
- same output format/settings;
- collision-safe names;
- per-file result status;
- continue processing independent files when one fails;
- final summary.

---

# 17. Image resize

Allow:

- width;
- height;
- lock aspect ratio;
- preset percentages;
- “Do not upscale” option enabled by default.

Validate:

- positive values;
- maximum safe dimensions;
- decoded pixel/memory policy.

Do not decode extremely large images without resource checks.

Centralize image resource limits in `ResourcePolicy`.

Do not scatter arbitrary maximums through UI code.

---

# 18. Image compression

Do not pretend that every image format has the same compression semantics.

JPEG/WebP:

- quality slider;
- estimated or actual resulting size only after encoding;
- before/after size.

PNG:

- use real lossless encoding/compression settings if available;
- avoid a misleading quality slider that degrades unexpectedly.

For large images, perform decoding/encoding outside the UI isolate.

At planning time, the Dart `image` package supports common read/write formats and asynchronous isolate-based command execution. Re-verify the selected release, performance, native memory behavior, and license before pinning.

---

# 19. Text editor

This is not intended to become a code editor.

Requirements:

- plain text editing;
- undo/redo through Flutter's supported editing behavior;
- search;
- optional replace;
- line/word/character count;
- Save As;
- dirty-state indication;
- confirmation before discarding unsaved changes;
- large-file safeguards.

Do not load arbitrarily huge text into an editable TextField.

Create a centralized policy.

Example starting policy subject to profiling:

- small/normal text: editable;
- large text: view-only with explicit explanation;
- extremely large text: streamed preview or unsupported.

Determine final thresholds from memory/profile testing rather than hard-coding random values without evidence.

---

# 20. Text encoding

Default to UTF-8.

Handle BOM.

If decoding fails:

- do not replace the entire document silently and let the user save corrupt text;
- mark encoding unsupported;
- preserve original bytes;
- allow cancel/back.

If UTF-16 support is implemented:

- detect BOM;
- test LE/BE;
- retain correct round trip.

Do not add a huge character-encoding library unless real user value justifies it.

---

# 21. Text to PDF

Provide a clean export.

Settings may include:

- A4 / Letter;
- portrait / landscape;
- font size presets;
- margins;
- optional title.

Requirements:

- pagination;
- Unicode/font support for the app's chosen supported scripts;
- long lines wrap;
- no clipped text;
- large input handled with progress if generation is non-trivial.

Do not claim support for arbitrary fonts/languages unless tested.

If bundled fonts are required, verify license and include attribution.

---

# 22. Merge text files

Allow multiple `.txt`/`.md` sources.

User can:

- reorder;
- choose separator:
  - newline;
  - blank line;
  - custom short separator;
- export as TXT;
- optionally generate PDF directly.

Do not alter originals.

---

# 23. Operation continuation

A key product differentiator is that an output can become the next input.

Example:

```text
3 photos
  ↓
Images → PDF
  ↓
generated.pdf
  ↓
Merge with another PDF
  ↓
final.pdf
  ↓
Share
```

After a successful operation show actions such as:

- Preview;
- Save;
- Share;
- More actions.

`More actions` should call the same capability resolver used for normal inputs.

Do not create one-off chaining logic per screen.

---

# 24. Architecture

Use a feature-first architecture with explicit processing boundaries.

Recommended conceptual structure:

```text
lib/
  main.dart

  app/
    app.dart
    bootstrap.dart
    dependencies.dart
    app_shell.dart

  core/
    errors/
    logging/
    theme/
    ui/
    utils/
    validation/
    resource_policy/
    concurrency/

  platform/
    documents/
      document_gateway.dart
      document_gateway_android.dart
    sharing/

  file_core/
    domain/
      file_reference.dart
      file_descriptor.dart
      detected_format.dart
      file_capability.dart
      operation_kind.dart
    application/
      format_detector.dart
      capability_resolver.dart
      file_materializer.dart
    data/

  processing/
    domain/
      operation_job.dart
      operation_step.dart
      operation_progress.dart
      operation_result.dart
      output_artifact.dart
    application/
      operation_engine.dart
      operation_queue.dart
      temp_file_manager.dart
      cancellation.dart

  features/
    home/
    workspace/
    viewer/
    pdf_tools/
    image_tools/
    text_tools/
    operations/
    settings/

  engines/
    pdf/
    image/
    text/

  persistence/
    database/
    repositories/

android/
  app/src/main/kotlin/<namespace>/
    documents/
      DocumentGateway.kt
      DocumentMetadataMapper.kt
      DocumentCopyWorker.kt

test/
integration_test/
docs/
```

Do not follow directory names mechanically if the repository's existing conventions make a nearby structure cleaner.

Preserve the architectural boundaries.

---

# 25. State management

Use Riverpod unless the repository already has another approved production state solution.

Preferred:

- `flutter_riverpod`;
- hand-written providers;
- immutable state;
- `Notifier` / `AsyncNotifier` where appropriate;
- `StreamProvider` only for natural streams;
- scoped overrides for tests.

Avoid code generation unless there is a concrete benefit.

Avoid global mutable singletons.

Widgets should:

- render state;
- emit intents.

Widgets should NOT:

- manipulate PDFs;
- decode images;
- read files directly;
- manage database transactions;
- call Android MethodChannels directly.

---

# 26. File reference model

Do not assume every file has a POSIX path.

Create a model similar to:

```text
FileReference
  id
  uri
  displayName
  reportedMimeType
  sizeBytes?
  modifiedAt?
  persistableReadGranted
  persistableWriteGranted
  sourceKind
```

The URI is opaque outside the platform/document gateway.

Never parse a `content://` URI into a fake filesystem path.

---

# 27. Format detection

Do not trust extensions alone.

Detection should combine:

1. provider-reported MIME;
2. extension;
3. file signature/magic bytes where appropriate.

Create:

```text
DetectedFormat
  kind
  confidence
  mime
  extension
  signatureMatched
```

Potential kinds Phase 1:

- pdf;
- jpeg;
- png;
- webp;
- plainText;
- markdownText;
- unknown.

If signals disagree, prefer safe handling.

Example:

`invoice.pdf` containing a JPEG should not be passed blindly to the PDF engine.

---

# 28. Capability resolver

Centralize supported operations.

Conceptual:

```text
CapabilityResolver.resolve(FileDescriptor)
```

returns:

```text
view
details
convertImage
resizeImage
compressImage
imageToPdf
pdfToImage
mergePdf
extractPdfPages
editText
textToPdf
mergeText
share
```

For multiple selected files:

```text
CapabilityResolver.resolveSelection(files)
```

Examples:

- 2+ PDFs → merge;
- 2+ images → images to PDF / batch convert;
- 2+ text files → merge text;
- mixed PDF + image → no combine in Phase 1 unless a clearly defined workflow exists.

Do not expose an operation that will inevitably fail for the selection.

---

# 29. Android document access strategy

Phase 1 must use Android's Storage Access Framework or equivalent privacy-preserving system document APIs.

Core flows:

- `ACTION_OPEN_DOCUMENT` for selecting one or more files;
- `ACTION_CREATE_DOCUMENT` for user-selected output destinations;
- `ACTION_OPEN_DOCUMENT_TREE` only if a feature genuinely needs a destination folder;
- persist URI permissions only when appropriate and granted.

Do NOT request `MANAGE_EXTERNAL_STORAGE`.

Do NOT request broad storage permission simply to make implementation easier.

Google Play treats All Files Access as high-risk. User-selected file processing is specifically a case where Storage Access Framework is the preferred approach.

---

# 30. Native Android document gateway

Prefer a small Kotlin gateway rather than depending on a large general-purpose file-manager package if native SAF behavior is materially better.

The native gateway may expose:

- pick one document;
- pick multiple documents;
- create output document;
- select output folder if required;
- take persisted read permission;
- take persisted write permission;
- release permission;
- query metadata through `ContentResolver`;
- verify permission still exists;
- materialize/copy a content URI to an app-owned temporary file;
- stream/copy an output file into a destination URI.

Important:

**Do not transfer large file byte arrays over MethodChannel.**

Instead:

```text
content://source
      ↓ ContentResolver InputStream
native buffered copy
      ↓
app cache/temp file
```

For output:

```text
app temp output
      ↓
ContentResolver OutputStream
      ↓
user destination URI
```

The Dart/native boundary should exchange small metadata/progress/control messages, not multi-megabyte document payloads.

---

# 31. Persisted URI permissions

Recents can retain access only when Android/document provider grants it.

Requirements:

- store only necessary URI references;
- persist read permission when user intent flags permit;
- persist write only when needed;
- verify access at startup/on use;
- gracefully handle revoked permissions;
- allow removing a recent item;
- release persisted permission when appropriate if the app no longer needs it.

Do not assume all providers support persistence identically.

---

# 32. Materialization policy

Some processing engines require a real local file.

Create `FileMaterializer`.

Responsibilities:

- validate current source access;
- allocate an app-owned temp location;
- stream source into temp storage;
- enforce storage/resource limits;
- report progress when total size known;
- support cancellation;
- fsync/close when necessary;
- return a scoped temp handle;
- guarantee cleanup.

Do not litter cache files across feature code.

---

# 33. Temporary file manager

Create a single temporary-file lifecycle owner.

Responsibilities:

- operation-scoped directories;
- sanitized internal names;
- unique collision-proof names;
- cleanup after success;
- cleanup after cancellation;
- cleanup after failure;
- stale cleanup at startup;
- max cache budget;
- low-storage response.

Never use user-supplied file names directly as trusted paths.

Strip path separators/control characters from internal names.

---

# 34. Processing engine

Build a reusable operation engine.

Conceptual interfaces:

```text
FileOperation
  kind
  inputs
  configuration
  validate()
  estimate()
  execute(context)
```

```text
OperationContext
  cancellationToken
  tempManager
  progressSink
  resourcePolicy
  clock
```

```text
OperationProgress
  stage
  completedUnits?
  totalUnits?
  fraction?
  message
```

```text
OperationResult
  success / partialSuccess / failure / cancelled
  outputs
  warnings
  duration
```

This engine must be independent from UI.

---

# 35. Operation queue

Phase 1 does not need unlimited parallel processing.

Default to conservative concurrency.

Recommended starting rule:

- one heavy transformation at a time;
- lightweight metadata/view operations may happen concurrently;
- batch image items may use limited concurrency after profiling.

High parallelism on a phone can create:

- memory pressure;
- thermal load;
- jank;
- process death.

Centralize concurrency policy.

---

# 36. Cancellation

Cancellation must be real.

A Cancel button must:

- set a cancellation token;
- stop scheduling new batch items;
- abort/close resources where engine APIs permit;
- discard incomplete output;
- clean temporary files;
- return a cancelled state.

Do not let a cancelled operation later surface “Success”.

If a third-party engine cannot stop mid-call, cancellation should prevent subsequent stages and discard its result when control returns.

Document that limitation.

---

# 37. Operation history

Persist lightweight operation history.

Store:

- operation type;
- started/completed timestamps;
- status;
- input count;
- output count;
- non-sensitive format summary;
- duration;
- output references only when safe/valid;
- error category.

Do NOT store:

- source file contents;
- text contents;
- thumbnails indefinitely;
- full file paths;
- arbitrary extracted metadata;
- raw exception stack traces.

History should help the user understand recent work without becoming surveillance.

---

# 38. Database

Use Drift/SQLite if persistence needs justify it.

Likely entities:

```text
recent_files
operations
operation_outputs
app_settings
```

Keep schema small.

Do not store file blobs in SQLite.

Do not store thumbnails as giant database blobs.

Use migrations from the beginning.

Test migrations.

---

# 39. Settings

Phase 1 settings should be functional.

Suggested:

- theme: system/light/dark;
- default image output format;
- default JPEG/WebP quality;
- PDF image page size default;
- operation history retention;
- clear recents;
- clear operation history;
- clear cache;
- privacy;
- about;
- licenses.

Do not fill settings with switches that do nothing.

---

# 40. UI design direction

Use Material 3.

Aim for a professional productivity utility.

Avoid:

- giant gradient hero areas;
- neon/glass effects;
- endless nested rounded cards;
- random shadows;
- oversized icons;
- excessive animations;
- fake storage statistics;
- dashboard clutter.

Prefer:

- clear hierarchy;
- dense but readable utility layouts;
- contextual actions;
- bottom sheets for short configuration;
- full pages for complex operations;
- consistent file-type icons;
- meaningful empty states;
- clear primary CTA.

---

# 41. Responsive design

Support:

- compact phones;
- large phones;
- landscape;
- tablets;
- window resizing where Android allows.

Use:

- `NavigationBar` on compact;
- `NavigationRail` on wider screens if appropriate;
- constrained content width;
- multi-column layouts for tablet file lists/details where useful.

Test at representative widths.

No `RenderFlex` overflow.

Long filenames must:

- wrap or ellipsize intentionally;
- preserve access to the full name through details/tooltip/semantics.

---

# 42. Accessibility

Requirements:

- 48dp minimum interactive targets;
- readable contrast;
- proper semantics;
- buttons named by action, not icon only;
- file type/status never communicated only by color;
- text scaling through at least 2.0 in representative screens;
- keyboard/focus support where Flutter/platform provides it;
- logical traversal;
- progress semantics without noisy announcements every tiny percentage.

---

# 43. Animation

Use motion only when it improves orientation.

Examples:

- operation panel expansion;
- reorder feedback;
- success transition;
- navigation transition;
- item removal.

Do not animate expensive image/PDF content unnecessarily.

Respect reduced motion where practical.

---

# 44. Error taxonomy

Create typed failures.

Examples:

- permissionRevoked;
- fileNotFound;
- unsupportedFormat;
- malformedFile;
- encryptedPdfUnsupported;
- invalidConfiguration;
- insufficientStorage;
- fileTooLarge;
- decodeFailure;
- encodeFailure;
- pdfEngineFailure;
- destinationWriteFailure;
- operationCancelled;
- resourceLimitExceeded;
- unknown.

Map low-level exceptions at boundaries.

UI must not show raw stack traces.

Debug logs may contain technical details, but must redact sensitive file information where appropriate.

---

# 45. Corrupt and malicious input

Treat files as untrusted input.

Requirements:

- validate type;
- cap resource usage;
- handle parser exceptions;
- never execute embedded scripts;
- never execute shell commands based on filenames/content;
- do not launch arbitrary embedded URLs automatically;
- do not deserialize arbitrary executable data;
- isolate engine failure as much as platform/libraries allow.

A malformed PDF/image must not crash the whole app.

---

# 46. Resource policy

Create centralized `ResourcePolicy`.

It should cover:

- max temp cache budget;
- minimum free-space safety margin;
- large-file thresholds;
- large-text editable threshold;
- image decoded-pixel guard;
- batch item count warning;
- maximum concurrent heavy jobs;
- PDF render scale limits.

Initial values may be provisional.

After profiling, document evidence and update them.

The UI should warn rather than mysteriously fail when a known resource limit is approached.

---

# 47. Large image memory safety

Remember:

compressed image file size != decoded memory size.

Approximate RGBA memory:

```text
width × height × 4 bytes
```

Before decoding a known-dimension image:

- estimate decoded memory;
- compare against policy;
- avoid full-resolution decode when not needed for thumbnails;
- process in an isolate;
- release buffers promptly.

Do not create multiple full-resolution copies unless unavoidable.

---

# 48. Large PDF safety

PDF viewers should lazy render.

PDF mutations should avoid rasterizing documents.

For page thumbnails:

- cache a bounded number;
- use low resolution;
- evict old entries.

Clear viewer caches when document/session closes where the library exposes control.

---

# 49. CPU-heavy work

Do not run expensive image encoding, decoding, hashing, or large text processing synchronously on the UI isolate.

Use:

- package-provided threaded/isolate APIs;
- `Isolate.run`;
- long-lived worker isolate only if profiling justifies it.

Do not move trivial work into isolates unnecessarily.

Measure.

---

# 50. Performance targets

Do not promise numbers that were not measured.

Profile:

- cold start;
- home first frame;
- opening a normal image;
- opening a 50+ page PDF;
- scrolling PDF;
- converting a large image;
- merging representative PDFs;
- PDF-to-image multi-page job;
- memory before/after repeated jobs;
- cancellation cleanup;
- recents query.

Look for:

- dropped frames;
- duplicate operations;
- large memory spikes;
- unbounded caches;
- stale controllers;
- retained PDF documents;
- temp leaks.

Record measured results in `docs/performance.md`.

---

# 51. Security

Phase 1 security rules:

- no network upload of file contents;
- no app backend;
- no shell execution;
- no arbitrary code execution;
- no cleartext networking requirement;
- no permissive TLS override;
- no secrets in source;
- no sensitive file contents in logs;
- no broad external storage access;
- no exported Android components unless required;
- sanitize generated file names;
- treat MIME/extensions as untrusted;
- validate platform-channel arguments/results.

If the app has no functional internet requirement, do not add `INTERNET` simply because a package includes optional networking.

Inspect the merged manifest.

---

# 52. Privacy

Phase 1 privacy statement should be able to truthfully say:

- file contents are processed locally on the device;
- no account is required;
- the application does not upload files to its own servers;
- source access is user-selected through Android system file access;
- operation history is stored locally;
- users can clear recents/history/cache.

If a dependency later introduces analytics/network behavior, this privacy model must be re-reviewed before release.

---

# 53. Android permissions

Desired baseline:

**No dangerous runtime permissions.**

Do not request:

- `MANAGE_EXTERNAL_STORAGE`;
- `READ_MEDIA_IMAGES`;
- `READ_MEDIA_VIDEO`;
- `READ_EXTERNAL_STORAGE`;
- `WRITE_EXTERNAL_STORAGE`;
- Contacts;
- Location;
- Camera;
- Microphone;
- Phone;
- Accessibility;
- `QUERY_ALL_PACKAGES`.

Use SAF for user-selected files.

If an unexpected permission appears through a dependency:

1. inspect merged manifest;
2. identify source;
3. remove/override it if not required;
4. do not continue to release without documenting it.

---

# 54. Current Google Play baseline

At the planning date:

- new Android phone/tablet apps and updates submitted after 31 August 2026 must target Android 16 / API 36 or higher;
- compileSdk should be compatible with that target;
- Android 16 behavior such as edge-to-edge must be tested.

Set:

```text
targetSdk >= 36
compileSdk >= 36
```

Use the minSdk supported by the chosen current Flutter/toolchain/dependencies.

Do not reduce modern tooling solely to preserve an unnecessarily old minSdk.

---

# 55. Flutter baseline

At the planning date, Flutter 3.47 is the current 2026 stable release family.

Before implementation:

```bash
flutter --version
flutter doctor -v
```

Pin the actual exact stable patch used by the project.

Use the same version in CI.

Do not use a floating `stable` channel in CI.

---

# 56. Dependency policy

Every dependency must have a documented reason.

Before adding:

- verify current release;
- repository activity;
- license;
- open security concerns;
- Android permissions;
- native binaries;
- package size;
- Flutter/Dart compatibility.

Avoid packages for trivial helpers.

Prefer open-source dependencies for Phase 1.

Do not introduce a paid commercial document SDK without explicit owner approval.

---

# 57. Provisional dependency candidates

Re-verify exact versions before pinning.

Likely:

```text
flutter_riverpod
drift
drift_flutter
shared_preferences
path_provider
package_info_plus
share_plus
pdfrx
pdf
image
```

Development:

```text
flutter_lints
drift_dev
build_runner
integration_test
```

Potentially unnecessary:

- `go_router`;
- `dio`;
- `http`;
- generic file picker;
- chart library;
- Freezed;
- UUID package;
- analytics;
- crash reporting.

Do not add them unless a concrete need appears.

If the native SAF gateway replaces a generic picker cleanly, keep the dependency surface smaller.

---

# 58. PDF dependencies

Current planning candidates:

## `pdfrx`

Purpose:

- PDF viewing;
- rendering;
- page/document manipulation if current APIs support required operations.

Planning facts to re-verify:

- PDFium-based;
- MIT license;
- Android support;
- native PDFium binaries;
- manipulation APIs.

Audit:

- binary size impact;
- ABI packaging;
- minSdk;
- ProGuard/R8 behavior;
- current issues around large PDFs/encrypted PDFs.

## `pdf`

Purpose:

- create PDFs from images/text.

Planning facts to re-verify:

- Apache-2.0;
- multi-page creation;
- font handling.

Do not use `pdf` as a general existing-PDF editor unless its current APIs explicitly support the needed operation safely.

---

# 59. Image dependency

Candidate: Dart `image`.

Use for:

- decode;
- encode;
- resize;
- rotate;
- format conversion.

Verify:

- current WebP support;
- EXIF orientation behavior;
- metadata behavior;
- isolate/thread execution;
- very-large-image memory performance.

If image performance proves unacceptable on Android for large images, evaluate targeted native Android codecs behind an `ImageEngine` interface rather than rewriting the app.

---

# 60. Sharing

Use Android Sharesheet through a maintained plugin or small native bridge.

Requirements:

- content URI / FileProvider-safe sharing;
- correct MIME;
- grant temporary read access;
- no raw `file://` URI;
- temporary share artifacts cleaned later.

Do not assume target apps can access internal absolute paths.

---

# 61. Save/export behavior

Always write output to an app-owned temp file first.

Only mark operation successful after the temp result is complete and validated.

Then:

```text
Preview
Save
Share
More actions
```

Save should use Android document destination APIs.

If destination copy fails:

- the generated temp artifact remains available during the current session;
- show retry;
- do not rerun expensive processing unnecessarily.

---

# 62. File naming

Create a central output naming service.

Examples:

```text
photo_converted.jpg
document_merged.pdf
document_pages_1-3.pdf
notes.pdf
```

Rules:

- sanitize control/path characters;
- preserve meaningful stem;
- avoid absurd name length;
- correct extension;
- deterministic suffix;
- no overwrite without explicit destination-provider behavior.

Do not put timestamps everywhere unless needed for collision avoidance.

---

# 63. Recents

Recents should include:

- recently selected inputs with valid persisted access;
- generated session outputs if still materialized/persisted.

Limit count.

Suggested starting range: 20–50.

Do not create an infinite file activity history.

Provide clear/remove.

---

# 64. Empty states

Every major screen needs a useful empty state.

Home:
“Open a file to see the actions available for it.”

Recents:
“Files you open or create will appear here.”

Operations:
“Your recent conversions and document operations will appear here.”

Do not use filler illustrations that make the app feel childish.

---

# 65. Loading states

Avoid full-screen blocking spinners for localized work.

Examples:

- PDF viewer page skeleton/progress;
- file metadata row placeholder;
- operation progress card;
- thumbnails progressively loaded.

App navigation should remain responsive during long jobs.

---

# 66. Operation UX

Long operations need a persistent surface.

Options:

- dedicated operation screen;
- persistent operation panel reachable from navigation;
- both.

The user should be able to leave the operation configuration/result screen without losing awareness of a running foreground operation.

Phase 1 does not need Android background execution after the app process is terminated.

If the app goes to background:

- keep in-process work running only as platform lifecycle reasonably allows;
- do not add a foreground service in Phase 1;
- document that Android may kill long jobs if process is reclaimed.

A future phase can add robust background job execution after policy/UX review.

---

# 67. Lifecycle handling

Handle:

- app pause/resume;
- activity recreation;
- configuration changes;
- process loss where practical.

Do not assume the selected source URI remains accessible after a process restart unless permission was persisted.

Do not persist raw in-memory operation engine state that cannot safely resume.

If a job is interrupted by process death, mark its DB record as interrupted at next startup.

---

# 68. Logging

Create a small logging abstraction.

Debug:

- operation type;
- stage;
- durations;
- failure class;
- internal IDs.

Redact or avoid:

- file contents;
- text contents;
- complete user filename if unnecessary;
- raw URI;
- document provider identifiers;
- destination names where unnecessary.

Release logging should be minimal.

No `print()` scattered through production code.

---

# 69. Testing philosophy

Tests exist to protect behavior, not inflate coverage.

Prioritize:

- format detection;
- capability resolution;
- operation validation;
- naming;
- cancellation;
- cleanup;
- error mapping;
- PDF page selection logic;
- image configuration;
- text encoding;
- database retention;
- controllers;
- platform gateway contracts.

Do not write trivial tests that only assert Flutter framework behavior.

---

# 70. Unit tests

Minimum areas:

## File core

- extension/MIME/signature agreement;
- mismatched extension/signature;
- unknown file;
- capability matrix;
- mixed selection;
- safe output names.

## Resource policy

- thresholds;
- insufficient space decisions;
- image memory estimate;
- batch warnings.

## Operation engine

- success;
- failure;
- partial batch failure;
- cancellation;
- cleanup after each outcome;
- progress ordering;
- no success after cancel;
- destination copy retry.

## PDF

- page selection validation;
- ranges if supported;
- merge order model;
- no empty extraction;
- rotation model;
- output naming.

## Image

- output settings validation;
- aspect-ratio math;
- no-upscale behavior;
- transparent-to-JPEG background handling;
- batch partial failures.

## Text

- UTF-8;
- BOM;
- unsupported encoding;
- dirty state;
- line/word/character count;
- merge separators.

## Persistence

- migrations;
- recents;
- revoked access state;
- history retention;
- interrupted operation recovery.

---

# 71. Widget tests

Cover:

Home:

- empty;
- recents;
- compact;
- expanded;
- large text.

File action screen:

- PDF;
- image;
- text;
- unsupported.

Merge PDFs:

- 2 files;
- reorder;
- invalid input;
- running;
- result.

Image converter:

- single;
- batch;
- alpha→JPEG warning;
- progress;
- partial result.

Text editor:

- load;
- dirty state;
- discard confirmation;
- save-as result.

Operations:

- running;
- success;
- failure;
- cancelled;
- interrupted.

Responsive:

- compact phone;
- landscape;
- tablet;
- text scale 2.0.

Fail tests on Flutter layout exceptions.

---

# 72. Integration tests

Use deterministic fakes for platform boundaries where appropriate.

Core flows:

1. launch → pick mocked image → convert → preview → save;
2. select multiple mocked images → create PDF → preview result;
3. select multiple mocked PDFs → reorder → merge → result;
4. select PDF → extract pages → save;
5. select text → edit → save as → text to PDF;
6. start operation → cancel → verify no output and temp cleanup;
7. revoked persisted URI → recent item → reselect/remove flow.

Do not make CI depend on random external document providers.

---

# 73. Android instrumentation/manual tests

Some behavior must be validated on Android:

- SAF file selection;
- multiple selection;
- Google Drive document provider if available;
- Files by Google/local provider;
- persistable URI access;
- revoking permission;
- destination create flow;
- sharing output;
- large file streaming;
- activity recreation;
- API 36 edge-to-edge;
- tablet behavior.

Create a manual QA checklist.

---

# 74. Test fixtures

Maintain legal, small fixtures in repository:

- tiny valid PDF;
- multipage PDF;
- corrupt PDF;
- password/encrypted PDF if license permits redistribution;
- JPEG;
- PNG with alpha;
- WebP;
- malformed image;
- UTF-8 text;
- BOM text;
- unsupported encoding bytes.

Do not commit confidential or copyrighted user documents.

Generate synthetic fixtures when possible.

---

# 75. Coverage

Initial goal:

- >=80% on core domain/application logic;
- >=60% overall if meaningful;
- critical processing state machines should have stronger scenario coverage regardless of line percentage.

Do not block release solely because decorative UI lowered overall coverage.

Record coverage in CI.

---

# 76. Static quality

Use strong analyzer rules.

Required before merge/release:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Do not suppress warnings globally.

No unexplained broad `ignore_for_file`.

---

# 77. Performance profiling gate

Before Phase 1 is declared complete, profile on a physical Android device if available.

Representative scenarios:

- 20 MP JPEG → WebP;
- 20 MP PNG → JPEG;
- 15 images → PDF;
- merge 3 representative PDFs;
- 100-page PDF viewing;
- render 10 PDF pages to images;
- edit a reasonably large text file.

Record:

- peak memory if observable;
- operation duration;
- frame jank during work;
- cache growth;
- post-operation memory recovery.

Fix obvious leaks/jank.

---

# 78. Low-storage handling

Before materializing/creating large outputs:

- query available app storage where possible;
- estimate when possible;
- preserve safety margin.

On write failure:

- map to insufficient storage where evidence supports it;
- clean incomplete file;
- show actionable message.

Do not leave corrupt partial exports behind.

---

# 79. Security review checklist

Before release inspect:

- manifest;
- exported components;
- provider configuration;
- FileProvider paths;
- content URI grants;
- package permissions;
- native channels;
- filename sanitization;
- temp directory permissions;
- third-party licenses;
- native binary origin;
- dependency advisories;
- logging.

Test sharing so the receiving app gets access only to the intended artifact.

---

# 80. Privacy review checklist

Verify:

- no file upload;
- no hidden analytics;
- no file name telemetry;
- no content logging;
- cache deletion works;
- recents deletion works;
- operation history deletion works;
- persisted URI permissions are released when appropriate;
- privacy page matches actual implementation;
- Play Data Safety answers match dependencies.

---

# 81. CI

Create GitHub Actions.

Pull request workflow:

1. checkout;
2. set exact Flutter version;
3. cache pub/Gradle conservatively;
4. `flutter pub get`;
5. code generation verification;
6. format check;
7. analyze;
8. unit/widget tests with coverage;
9. optionally build debug APK;
10. upload coverage artifact.

Use least-privilege permissions.

Cancel superseded branch runs.

Pin action versions responsibly.

---

# 82. Release build verification

Before release:

```bash
flutter clean
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --coverage
flutter build appbundle --release
```

If signing is not configured:

- configure a safe release hook;
- do not commit signing key;
- report release-signing blocker;
- still verify the unsigned/local build path that is possible.

---

# 83. Android application ID

Do not publish with:

```text
com.example.*
```

If permanent application ID is not supplied:

- use a temporary local-development namespace;
- add a prominent release blocker;
- continue implementation;
- require permanent ID before Play upload.

Changing app ID after Play publication creates a different app identity.

---

# 84. Icons and branding

Phase 1 needs:

- launcher icon;
- adaptive icon;
- monochrome icon if current Android guidance supports it;
- app display name;
- coherent file/tool visual language.

If final brand is not provided, create neutral temporary assets suitable for development, clearly marked for replacement before production.

Do not use copyrighted competitor branding.

---

# 85. Play Store preparation

Prepare:

- app title;
- short description;
- full description;
- category recommendation;
- screenshots checklist;
- feature graphic requirement notes;
- privacy policy draft;
- Data Safety draft;
- content rating notes;
- permission declaration review;
- testing track plan;
- release notes.

Do not submit incorrect Data Safety answers merely to simplify approval.

---

# 86. Suggested store positioning

Avoid:

> “Edit every file format.”

Phase 1 cannot honestly promise that.

Prefer language such as:

> “Private PDF, image and text tools in one local-first workspace.”

Potential feature bullets:

- Merge and extract PDF pages;
- Convert PDF pages to images;
- Turn images into PDF;
- Convert and resize JPG, PNG and WebP;
- Edit text and export to PDF;
- Process files locally;
- No account required.

Only include features actually released.

---

# 87. Google Play policy posture

The project should deliberately avoid requesting All Files Access.

Current Play policy treats `MANAGE_EXTERNAL_STORAGE` as high-risk and says apps should use privacy-friendly alternatives such as Storage Access Framework when users select files for processing.

Although a document management app may sometimes qualify for All Files Access, Phase 1 does not need it.

Do not voluntarily enter that review path.

---

# 88. Play testing

Before production:

- internal test;
- closed/open testing as required by the developer account;
- physical-device validation.

If the Play account has special production-access testing requirements, follow the current Play Console instructions.

Do not hard-code outdated tester-count assumptions into product code.

---

# 89. README

Create a portfolio-quality README.

Sections:

# FileWorkbench

## Product

## Phase 1 Features

## Screenshots

## Local-First Privacy

## Architecture

## File Access on Android

## Processing Engine

## Supported Formats

## Capability Matrix

## Performance Strategy

## Security

## Testing

## Project Structure

## Running Locally

## Building Android

## Known Limitations

## Roadmap

Include Mermaid diagrams.

Explain design decisions, not just dependencies.

---

# 90. Architecture decision records

Create concise ADRs:

- ADR-001 — Local-first file processing and SAF;
- ADR-002 — File/capability architecture;
- ADR-003 — Operation engine, temp lifecycle, cancellation;
- ADR-004 — PDF engine choice;
- ADR-005 — Image processing engine;
- ADR-006 — Persistence and privacy.

Add more only when necessary.

---

# 91. Phase 1 implementation sequence

Codex should execute this sequence autonomously.

## Phase 1.0 — Repository inspection

If repository exists:

- inspect all files;
- inspect Flutter/Dart;
- inspect Gradle/AGP/Kotlin/JDK;
- inspect manifest;
- inspect existing dependencies;
- inspect tests;
- inspect CI;
- run baseline commands.

If greenfield:

- create a modern Flutter application;
- Android first;
- do not delete iOS automatically, but iOS release is not a Phase 1 requirement;
- use permanent app ID if owner supplied one;
- otherwise use clearly temporary namespace.

Gate:

- Flutter app launches;
- baseline analyze/test passes.

## Phase 1.1 — Foundation

Implement:

- app bootstrap;
- Riverpod DI;
- theme;
- adaptive shell;
- error model;
- logging;
- resource policy;
- core file models;
- capability models;
- test helpers.

Create ADR-001/002.

Gate:

- analyze/test clean;
- responsive shell works.

## Phase 1.2 — Android document gateway

Implement native SAF gateway.

Include:

- pick single;
- pick multiple;
- metadata;
- persist read;
- verify access;
- create document;
- copy URI → temp;
- copy temp → URI;
- cancellation/progress where practical.

Do not send file bytes over MethodChannel.

Add platform contract tests and Android manual tests.

Gate:

- local file provider works on API 36;
- persisted access verified;
- no broad storage permission.

## Phase 1.3 — Workspace and recents

Implement:

- recent files;
- file details;
- access-state verification;
- removal/reselection;
- database;
- retention;
- Home.

Gate:

- revoked URI handled safely;
- no file blobs in DB.

## Phase 1.4 — Format detector and capability resolver

Implement:

- MIME/extension/signature detection;
- PDF/JPEG/PNG/WebP/text kinds;
- single-file capabilities;
- multi-selection capabilities;
- unsupported state.

Gate:

- robust unit suite;
- mismatched extension tests.

## Phase 1.5 — Operation engine

Implement:

- jobs;
- progress;
- cancellation;
- operation queue;
- materialization;
- temp manager;
- output artifacts;
- operation history.

Gate:

- success/fail/cancel cleanup verified;
- interrupted job handling.

## Phase 1.6 — Image tools

Implement:

- preview;
- convert;
- resize;
- rotate;
- quality/compression;
- batch;
- output;
- image→PDF.

Run CPU-heavy work off UI isolate.

Gate:

- alpha behavior tested;
- large-image policy tested;
- no obvious jank.

## Phase 1.7 — PDF tools

Implement:

- viewer;
- thumbnails;
- merge;
- extract pages;
- PDF→images;
- reorder/rotate if engine supports safe non-raster manipulation.

Do not implement a poor rasterized substitute.

Gate:

- corrupt/encrypted behavior;
- large PDF behavior;
- ordering/page selection tests.

## Phase 1.8 — Text tools

Implement:

- view/edit;
- search;
- dirty state;
- save-as;
- counters;
- merge;
- text→PDF;
- encoding safeguards.

Gate:

- large-file behavior defined/tested;
- no silent encoding corruption.

## Phase 1.9 — Result continuation

Implement:

- Preview;
- Save;
- Share;
- More actions via capability resolver.

Gate:

- generated image can enter image/PDF workflows;
- generated PDF can enter PDF workflow.

## Phase 1.10 — UX polish

Review:

- spacing;
- typography;
- dark mode;
- empty/loading/error;
- file icons;
- operation progress;
- tablets;
- large text;
- landscape;
- accessibility.

Gate:

- representative widget matrix passes without overflow.

## Phase 1.11 — Performance and reliability

Profile:

- large image;
- large PDF;
- batches;
- repeated operations;
- cache;
- memory;
- cancellation.

Fix evidence-backed issues.

Create `docs/performance.md`.

## Phase 1.12 — Security/privacy/dependency audit

Inspect:

- permissions;
- manifest;
- SAF;
- FileProvider;
- temp files;
- logs;
- dependencies;
- licenses;
- advisories;
- Data Safety implications.

Gate:

- no unexpected dangerous permissions;
- no file uploads;
- no cleartext workaround;
- no secret leakage.

## Phase 1.13 — CI/release

Implement:

- GitHub Actions;
- reproducible Flutter version;
- coverage;
- release AAB verification;
- release docs.

Gate:

- clean checkout CI passes.

## Phase 1.14 — Play Store preparation

Produce:

- privacy policy draft;
- Data Safety worksheet;
- store descriptions;
- screenshots plan;
- release checklist;
- tester/release track guidance.

Do not invent Play credentials.

---

# 92. Definition of done for Phase 1

Phase 1 is complete only when:

- Android app launches reliably;
- targetSdk >= 36;
- user can select files through system document access;
- no All Files Access permission;
- PDF/image/text detection works;
- capability-driven actions work;
- image conversion works;
- image resize/compression works;
- images→PDF works;
- PDF viewer works;
- PDF merge works;
- PDF selected-page extraction works;
- PDF→images works;
- reorder/rotate implemented if safe engine support exists or clearly documented as deferred due engine limitation;
- text view/edit works;
- text→PDF works;
- text merge works;
- operation progress works;
- cancellation works;
- temp cleanup works;
- save/export works;
- share works;
- operation continuation works;
- recents work;
- revoked access is handled;
- dark/light/system theme works;
- representative responsive/accessibility tests pass;
- unit/widget/integration tests pass;
- analyzer passes;
- coverage recorded;
- dependencies audited;
- merged manifest audited;
- privacy claims match implementation;
- release AAB builds;
- README/ADRs exist;
- Play preparation documents exist.

---

# 93. Phase 1 non-blocking deferrals

If an individual PDF mutation proves impossible with a safe maintained open-source engine, Codex may defer **that exact operation** rather than introducing an unsafe hack or unapproved paid SDK.

It must:

- document investigation;
- document why;
- preserve architecture;
- continue all other Phase 1 work;
- list the item prominently in the completion report.

This exception does NOT permit silently omitting core infrastructure.

---

# 94. Future architecture hooks

Do not implement these features now, but avoid designing against them.

Future file families:

```text
DOCX
XLSX
PPTX
CSV
HTML
RTF
SVG
TIFF
HEIC/HEIF
Archives
```

Future services:

```text
OCR
Document scanner
Cloud conversion
Document comparison
Redaction
E-signatures
Batch pipelines
Saved workflows
Cloud providers
Desktop/web
Team workspaces
```

Future operations should plug into:

- `FormatDetector`;
- `CapabilityResolver`;
- `FileOperation`;
- `OperationEngine`;
- `OutputArtifact`.

They should not require a second parallel architecture.

---

# 95. Future DOCX/XLSX warning

Do not assume viewing/editing Office formats is equivalent to XML parsing.

When future phases start:

- evaluate mature document engines;
- distinguish viewing from editing;
- assess fidelity;
- assess licensing;
- assess server vs local processing;
- do not advertise full compatibility without conformance testing.

No Office-format shortcut should compromise Phase 1 architecture.

---

# 96. Future cloud-processing rule

If a future operation requires a server:

UI must explicitly distinguish:

```text
On-device
```

from:

```text
Cloud processing required
```

Before upload:

- explain data transfer;
- obtain meaningful user action/consent;
- use TLS;
- define retention;
- implement deletion;
- update privacy/Data Safety.

Phase 1 remains entirely local.

---

# 97. Future workflow engine direction

Long-term the operation model should be composable:

```text
Input
 ↓
Convert
 ↓
Resize
 ↓
Create PDF
 ↓
Merge
 ↓
Protect
 ↓
Export
```

Phase 1 does not need a visual workflow builder.

But `OperationResult.outputs` and capability resolution should make chaining possible.

---

# 98. Product-quality review

Before declaring complete, use the app like a normal user.

Try:

- open wrong extension;
- corrupt image;
- invalid PDF;
- very long filename;
- zero-byte file;
- provider permission revoked;
- huge image;
- many images;
- cancel at 10%;
- cancel near completion;
- background/resume;
- rotate device;
- dark mode;
- text scale 2.0;
- low storage;
- share result;
- destination write fails.

Fix confusing behavior.

A technically correct operation with poor recovery UX is not complete.

---

# 99. Completion report format

At the end, Codex must produce:

## Product delivered

## Supported file formats

## Operations implemented

## Architecture

## Native Android work

## Dependencies and licenses

## Android permissions

## File/privacy behavior

## Security review

## Performance measurements

## Tests

Include actual:

- test count;
- pass/fail;
- coverage;
- analyzer output status.

## Builds

Include actual:

- debug build;
- release AAB result.

## Play Store readiness

## Known limitations

## Deferred items

## Future Phase 2 recommendations

Do not claim verification that was not performed.

---

# 100. Hard engineering rules

These override convenience:

1. Never request broad storage access merely to avoid SAF complexity.
2. Never transfer entire user files through MethodChannel byte arrays.
3. Never assume content URIs are paths.
4. Never trust extension/MIME alone.
5. Never perform heavy conversion in `build()` or on the UI isolate.
6. Never overwrite user originals by default.
7. Never leave temp artifacts indefinitely.
8. Never show fake progress.
9. Never claim unsupported format fidelity.
10. Never add a paid SDK without approval.
11. Never upload file contents in Phase 1.
12. Never leak document contents into logs.
13. Never silently corrupt unsupported text encodings.
14. Never rasterize PDFs just to fake proper page manipulation.
15. Never mark an operation successful before output writing completes.
16. Never hide partial batch failures.
17. Never publish with `com.example.*`.
18. Never commit signing credentials.
19. Never suppress analyzer/test failures to reach release.
20. Prefer a smaller reliable feature over a broader unreliable one.

---

# 101. External policy/technology references checked during planning

These should be re-checked immediately before implementation/release because platform rules and packages change.

## Google Play target API

As of 31 August 2026, new Android phone/tablet apps and app updates submitted to Google Play must target Android 16 / API 36 or higher.

Reference:
https://support.google.com/googleplay/android-developer/answer/11926878

## Google Play All Files Access

`MANAGE_EXTERNAL_STORAGE` is restricted/high-risk. For user-selected import/processing, Google recommends privacy-friendly alternatives including Storage Access Framework.

Reference:
https://support.google.com/googleplay/android-developer/answer/10467955

## Android Storage Access Framework

Use system document access for user-selected files and output.

Reference:
https://developer.android.com/training/data-storage/shared/documents-files

## Flutter

Flutter 3.47 release family was announced in August 2026. Pin the exact stable patch installed/approved for the project.

Reference:
https://docs.flutter.dev/release/whats-new

## `pdfrx`

Current planning candidate for PDFium-based viewing/manipulation. MIT license. Re-check version/API before pinning.

Reference:
https://pub.dev/packages/pdfrx

## Dart `pdf`

Current planning candidate for creating PDFs. Apache-2.0. Re-check before pinning.

Reference:
https://pub.dev/packages/pdf

## Dart `image`

Current planning candidate for image decoding/manipulation/encoding. MIT license. Re-check performance and release before pinning.

Reference:
https://pub.dev/packages/image

---

# 102. Instruction to begin

Start by reading this entire specification.

Then:

1. inspect the repository;
2. produce a brief internal implementation plan and decision log;
3. execute Phase 1.0 through Phase 1.14 autonomously;
4. enforce every gate;
5. fix failures before moving on;
6. keep the repository buildable throughout;
7. finish with the completion report.

Do not stop after each sub-phase for routine approval.

The objective is a polished, privacy-respecting, production-quality Phase 1 that can be published independently and serve as the foundation for the much larger universal file workspace.
