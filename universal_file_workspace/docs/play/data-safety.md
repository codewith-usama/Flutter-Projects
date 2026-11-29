# Google Play Data Safety worksheet — Phase 1 draft

Complete this in Play Console against the exact signed artifact and current Google definitions. This engineering worksheet is not a substitute for the publisher's legal/policy review.

## Proposed answers

| Play question | Phase 1 engineering answer | Basis/caveat |
|---|---|---|
| Does the app collect or share required user data? | No data is transmitted from the device to the developer or a developer-controlled third party. | All document processing is local; no analytics, ads, accounts, crash SDK, or backend. Validate with release network observation. |
| Is all user data encrypted in transit? | Not applicable to developer collection. | Document-provider and receiving share apps are separate apps/services selected by the user. Do not claim their transport behavior. |
| Can users request deletion? | Local app data can be cleared by the user. | Settings Clear local data, Android Clear storage, or uninstall; no developer server holds data. |
| Data shared for advertising/analytics | None. | No corresponding SDK or code path. |
| Files and docs | Processed ephemerally on device; not collected by developer. | User-selected SAF access. Confirm how current Play form distinguishes on-device processing/user-initiated transfer. |
| App activity/diagnostics/device IDs | Not collected by developer. | Do not add telemetry without reassessment. Google Play/platform operational data is governed by Google's terms, not app collection. |

## User-initiated transfers

Saving to a user-selected document provider and sharing to a user-selected app are explicit user actions. The publisher must answer the current Play form using its definitions for user-initiated transfers and third-party service providers; do not misrepresent cloud provider behavior as FileWorkbench collection.

## Verification before submission

- Diff direct/transitive dependencies and merged manifest.
- Observe network traffic on the signed release build during every workflow.
- Confirm no telemetry/crash/ads SDK, WebView upload, remote font, or network image.
- Confirm privacy policy, in-app privacy copy, support responses, and this worksheet agree.
- Recheck Google Play's current Data Safety definitions and target/audience requirements.
