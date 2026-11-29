# ADR-003: Operation engine, temp lifecycle, and cancellation

Status: Accepted (Phase 1)

## Context

Conversions may be CPU-, memory-, and I/O-heavy and can leave sensitive partial files if lifecycle rules are scattered across screens.

## Decision

All transforms run through typed operations with validate/estimate/execute stages, truthful progress, a shared cancellation token, and terminal `OperationResult`. A bounded queue serializes heavy jobs. `TempFileManager` owns operation scratch and retained-result roots, validates deletion scope, checks free space, enforces a 512 MiB result budget, and removes stale scratch. `OperationEngine` performs cleanup for success, failure, and cancellation while preserving completed outputs.

## Consequences

Screens do not implement ad hoc file lifecycle logic. Cancellation propagates to native streaming copies and compute work, partial outputs are removed, and interrupted history entries can be recovered. A retained result is still cache data and must be saved for permanence.
