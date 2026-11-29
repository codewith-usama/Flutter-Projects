# ADR-004: PDF engines

Status: Accepted (Phase 1)

## Context

Phase 1 needs fast PDF viewing/rendering plus safe page-level manipulation and creation without rasterizing pages or using a paid SDK.

## Decision

Use `pdfrx`/PDFium for viewing, inspection, thumbnails, and rendering. Use its document-editing API for merge, extraction, reorder, and rotation so original page content remains vector/native. Use the Apache-2.0 Dart `pdf` package only for newly created image/text PDFs.

## Consequences

Core mutations do not degrade fidelity through rasterization. Native PDFium binaries increase artifact size and require platform-specific testing/licence review. Encrypted PDFs are detected and reported; password entry is deferred.
