# ADR-001: Local-first processing and Android SAF

Status: Accepted (Phase 1)

## Context

FileWorkbench needs reliable access to files from local storage and document providers without broad storage privileges or hidden uploads.

## Decision

All Phase 1 processing is on-device. Android inputs use `ACTION_OPEN_DOCUMENT`; destinations use `ACTION_CREATE_DOCUMENT`. Persistable grants are requested when a provider supports them and verified before reuse. Provider streams are copied to app-private cache only when an engine needs a path. Full document bytes never cross the Flutter method channel.

## Consequences

Users explicitly control access and destinations, and the app does not need `MANAGE_EXTERNAL_STORAGE`. Provider access can expire, so recents expose expired state and reselection. Engines can work with safe local paths while the gateway keeps content-URI semantics isolated.
