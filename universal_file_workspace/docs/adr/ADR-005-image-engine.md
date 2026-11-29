# ADR-005: Image processing engine

Status: Accepted (Phase 1)

## Context

JPEG, PNG, and WebP need deterministic local transforms with explicit alpha behavior and bounded memory use.

## Decision

Use the MIT-licensed pure-Dart `image` package. Decode/transform/encode runs in a worker isolate. Inputs above 50 megapixels are rejected before full transform work. JPEG outputs flatten transparency against a user-visible/default background; PNG and WebP preserve alpha when supported. Batch items report partial failures individually.

## Consequences

The UI isolate remains responsive and behavior is testable across platforms. Very large images are rejected rather than risking process death. The single-operation queue trades throughput for predictable mobile memory.
