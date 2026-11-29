# ADR-001: Native state, Dart probes, and local-only history

Status: accepted — 19 September 2026

## Decision

Use a small Kotlin bridge for event-driven Android network metadata and keep active network probes in Dart. Use Riverpod for dependency replacement/state flow and Drift/SQLite for bounded local history.

The native bridge registers a default-network callback only while Flutter listens and unregisters it on cancellation or engine cleanup. It exposes transport capabilities, filtered link addresses, DNS-server presence, validation capability, and a generation tied to default-network identity.

Dart performs HTTPS reachability/public-IP requests, system DNS resolution, and TCP 443 connection timing with strict operation and overall deadlines and a three-operation concurrency limit. A run never combines results from different generations.

## Privacy consequences

History stores factual outcomes and durations but never stores public IP, local IP, DNS-server addresses, persistent identifiers, or raw exception strings. Only explicit DNS lookups store public answer addresses. The app requests only `INTERNET` and `ACCESS_NETWORK_STATE`.

## Rejected alternatives

- `connectivity_plus`: unnecessary extra native dependency for capabilities already exposed by the platform API.
- HTTP/DNS packages: Dart SDK primitives cover the bounded v1 probes.
- ICMP shell ping, VPN, packet capture, Wi-Fi scanning, LAN discovery, and arbitrary targets: inconsistent with the product and permission/privacy boundary.
