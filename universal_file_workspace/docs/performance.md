# Phase 1 performance and reliability evidence

Measurement date: 2026-09-27

## Environments and method

The repeatable engine probe ran with Flutter 3.44.6 in the macOS Flutter test process on an Apple MacBook Air `Mac14,2` (arm64, 8 GiB RAM, Darwin 25.0.0). The probe is `tool/performance_probe_test.dart`; it reports wall time, resident memory before/after each stage, process maximum RSS, and output bytes. Inputs are deterministic solid-color fixtures, so timing/memory exercises dimensions and page counts but output sizes are more compressible than photographs.

Android smoke measurements used a 1080×2400, 420 dpi Android 16/API 36 arm64 emulator. No physical Android device was available. Host timings are engineering comparisons, not end-user performance promises.

## Engine workload results

| Scenario | Time | RSS before → after | Output |
|---|---:|---:|---:|
| 20 MP JPEG (5120×3840) → 50% WebP | 6,511 ms | 352.2 → 432.1 MB | 8,820 B |
| 20 MP PNG → 50% JPEG | 6,443 ms | 432.9 → 323.4 MB | 135,013 B |
| 15 × 1600×1200 JPEG → PDF | 3,763 ms | 333.5 → 359.9 MB | 123,350 B |
| Create deterministic 100-page PDF fixture | 31 ms | 361.3 → 383.3 MB | 38,027 B |
| Inspect 100-page PDF | 9 ms | 383.3 → 385.0 MB | — |
| Merge three representative PDFs (5 pages) | 10 ms | 385.0 → 385.4 MB | 9,594 B |
| Render 10 selected pages of 100 to JPEG at 1.5× | 1,241 ms | 385.5 → 271.7 MB | 322,528 B |
| Five repeated 1600×1200 JPEG operations | 6,680 ms | 271.9 → 236.5 MB | Included in cache total |
| Save/read/count 45,000 lines (1.92 MB) | 96 ms | 240.4 → 199.0 MB | 1,923,889 B |
| Query newest 40 of 60 recents | 11 ms | 201.9 → 202.2 MB | — |
| Cancel an active 20 MP image transform | **30 ms** | 202.2 → 250.9 MB | 0 B |

Maximum process RSS observed over the entire probe was 747,241,472 bytes (712.6 MiB). That maximum includes constructing and encoding both synthetic 20 MP source fixtures in the test process, not only application engine work. Post-operation readings recovered below the starting readings after PDF rendering and repeated image work, with no evidence of retained per-job buffers in this probe. Managed deterministic fixture/output growth was 3,370,502 bytes (3.21 MiB).

## Evidence-backed fix

The first probe used `Isolate.run` for image work. Cancellation deleted the result correctly but could not interrupt the isolate and took 10,520 ms. Image transforms and images-to-PDF now run in a dedicated killable isolate with a cancellation listener. The identical active-cancel scenario completed in 30 ms and left no output. Unit tests also verify one-shot cancellation listener behavior and output cleanup.

## Android observations

- Cleared-data debug cold launch: 4,552 ms on the API 36 emulator.
- Subsequent process-death cold launches with persisted SAF state: 2,718 ms and 2,635 ms.
- Home exposed all expected semantic labels; all four navigation destinations were exercised without a crash/ANR.
- Six integration flows completed on API 36 in about three seconds after install.
- Android graphics statistics from this virtual device were dominated by emulator/debug cold-start behavior and were not reliable enough to claim a frame-jank number. Release/profile frame tracing on physical low/mid-range hardware remains a production gate.

## Guardrails selected from the evidence

- Decode guard: 50 megapixels. A 20 MP transform already requires material full-resolution buffers and produced the highest per-operation pressure.
- Heavy-job concurrency: one. The batch and large-image cases benefit more from bounded peak memory than parallel throughput.
- App cache budget: 512 MiB; free-space reserve: 128 MiB; retained generated results expire after seven days.
- Editable text: 2 MiB; view-only preview: up to 20 MiB.
- PDF render scale: maximum 3×; viewer/page rendering remains lazy and bounded.
- Large batch warning: 25 items.

## Required signed-candidate follow-up

Before production, repeat the scenarios on at least one physical low/mid-range phone and one representative tablet. Capture profile/release cold start and first frame, Android Studio frame timeline during PDF scrolling and active transforms, peak Java/native/PSS, thermal behavior, background/resume, provider I/O, real photographic images, complex 100+ page PDFs, and low-storage behavior. Fix any reproducible frame stalls, process death, retained memory, or temp growth before rollout.
