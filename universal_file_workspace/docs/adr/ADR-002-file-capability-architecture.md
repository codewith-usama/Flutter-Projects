# ADR-002: File detection and capability-driven actions

Status: Accepted (Phase 1)

## Context

Extensions and reported MIME types are untrusted, and imported/generated files should use the same workflows.

## Decision

`FileDescriptor` combines a reference with a detected format. `FormatDetector` evaluates bounded signatures, MIME, extension, and text decoding evidence. `CapabilityResolver` derives actions from detected kinds and the entire selection. UI screens render those capabilities instead of maintaining separate format switchboards.

## Consequences

Mismatched extensions are handled safely, unsupported content is not overclaimed, and new file families can plug into one detection/action model. Generated `OutputArtifact` values convert back into the same descriptor flow for continuation.
