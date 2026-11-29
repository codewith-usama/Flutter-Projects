# ADR-006: Persistence and privacy

Status: Accepted (Phase 1)

## Context

Recents, settings, and operation history improve continuity, but persistence must not become a hidden content store or disclosure channel.

## Decision

Use Drift/SQLite for recent descriptors and operation summaries, and SharedPreferences for small settings. Persist URI strings, provider metadata, detected format, access state, timestamps, output metadata, and failure codes—never source or output blobs. History and recents have bounded retention. Backups are disabled. Release logging emits only redacted event/failure categories.

## Consequences

The app can restore useful local state without duplicating documents or logging private data. Clearing local data removes metadata and managed cache, not user-owned documents. Durable URI grants are released when recent entries are removed where Android permits it.
