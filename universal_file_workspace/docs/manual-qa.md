# Phase 1 manual QA matrix

This checklist complements deterministic automated tests. Record the date, build hash, device, Android version, provider, and observed result for every release candidate. Never mark an unperformed item as passed.

## Baseline environment

| Item | Release-candidate result |
|---|---|
| API 36 emulator launch | Passed 2026-09-27 with normal debug APK; cleared-data cold launch 4.552 s |
| Local Files/DocumentsUI provider | Passed 2026-09-27 using synthetic JPEG from Downloads |
| Persisted local-provider grant | Passed across force-stop/process restart; recent remained readable and not expired |
| API 36 integration flows | 6/6 passed on emulator |
| Final normal APK smoke | Installed and cold-launched on API 36; activity resumed with no crash/ANR in recent logs |
| Physical API 24–35 phone | Not available in this workspace |
| Physical/tablet API 36 | Not available in this workspace |
| Google Drive provider | Not configured in the emulator; must be tested if offered in production |

## File access and persistence

- Pick one and multiple PDF/image/text files using DocumentsUI.
- Confirm cancelled pick returns to the app without an error.
- Relaunch and open each recent file after process death.
- Revoke a persisted permission in system settings/provider, relaunch, and confirm the recent is marked expired with Reselect/Remove recovery.
- Remove a recent and verify the user-owned source remains untouched.
- Create an output in a user-selected folder, overwrite only after Android's confirmation behavior, cancel a destination, and retry save.
- Exercise a provider that reports unknown size and a non-local provider that supports persisted grants.

## Functional workflows

- Image: alpha PNG→JPEG, JPEG→PNG/WebP, percent resize, bounded resize, rotation, low/high quality, batch partial failure, images→PDF.
- PDF: view/zoom/page indicator/thumbnails, merge ordering, extract ranges, reorder all pages, rotate selected pages, PNG/JPEG rendering.
- Text: UTF-8/BOM/UTF-16, search, dirty-state back navigation, save-as, counters, merge order/separator, Unicode PDF.
- Result: preview, save, share, and more actions; re-enter generated image/PDF workflows.

## Adversarial and recovery cases

- Wrong extension, zero-byte file, malformed image, corrupt PDF, encrypted PDF, unsupported text bytes, and very long filename.
- Image above the decoded-pixel policy; large/batch warning thresholds; 100-page PDF; large text view-only and unsupported thresholds.
- Cancel near 10% and near completion during provider copy and CPU work; confirm no false success and no partial destination result claimed.
- Force low free storage below the 128 MiB reserve and confirm processing stops before materialization/output allocation with a recoverable message.
- Background/resume and activity recreation while viewing and while an operation is active.
- Destination write failure followed by save retry.

## UI/accessibility matrix

- Phone portrait/landscape and 600+ dp tablet layouts.
- Light, dark, and system theme.
- Text scale 1.0, 1.3, and 2.0; largest display size; TalkBack traversal and meaningful labels.
- Keyboard navigation/focus where available; minimum touch targets; contrast; no clipped progress or filenames.
- Edge-to-edge system bars, rotation, split screen, empty/loading/error/partial-success states.

## Privacy/security observations

- Monitor network traffic: no app-initiated content upload or analytics traffic.
- Inspect release merged manifest: no dangerous/broad storage permission and no unexpected exported component.
- Inspect logs during failures: no content, URI, path, or filename leakage.
- Confirm Clear local data removes recents/history/settings/cache but not user-owned documents.
- Confirm Android backup is disabled and app-private temporary files are inaccessible to other apps except explicit share grants.
