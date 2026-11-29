# HTTP Pocket privacy policy draft

Last updated: 20 September 2026

This draft must be published at an owner-controlled public URL and updated with the owner's legal name and contact email before Google Play submission.

## Summary

HTTP Pocket is a developer REST client. It does not require an account and does not include advertising, analytics, crash reporting, or an HTTP Pocket cloud service.

## Data handled on the device

The app stores these categories in app-private local storage:

- settings such as theme, timeout, redirect, history, cleartext, and response-size preferences;
- redacted request-history templates and response metadata such as status, duration, byte count, error category, and timestamp;
- saved request templates and collection/folder names;
- environment names, variable names, and ordinary non-secret values.

Values marked secret are stored separately using platform secure storage backed by Android security mechanisms. The local database keeps only a reference for those values. Response bodies are not stored in request history.

Local history is limited to the configured entry count and 30 days. The user can clear history and delete saved requests/environments in the app. Uninstalling the app removes its app-private data according to Android platform behavior.

## Network requests

When the user taps Send, HTTP Pocket sends the configured URL, method, query parameters, headers, and body directly from the device to the destination selected by the user. That destination may receive the request contents plus ordinary network metadata such as IP address and TLS connection information. The destination's privacy practices are outside HTTP Pocket's control.

HTTP Pocket does not copy requests to an app-owned server. HTTPS certificate verification is not disabled. Cleartext HTTP is disabled in application settings by default and requires an explicit warning acknowledgement.

## Sharing and collection by the developer

The app does not transmit personal data to the HTTP Pocket developer and does not sell or share data with advertising or analytics companies. User-initiated requests to third-party endpoints are the app's core functionality and go only to the endpoint the user selected.

## Security

The app masks fields marked secret in normal displays, history, saved structures, and cURL exports; recognizes common authorization, cookie, token, API-key, password, and session names; bounds response memory; and stores secret environment values using platform secure storage. No redaction system can identify every credential embedded in arbitrary text, so users should mark sensitive fields and use secret environment variables.

## Children

HTTP Pocket is a developer tool and is not designed for children.

## Changes

Material changes to data handling should be reflected in this policy and in the Google Play Data safety form before release.

## Contact

Owner name: **TODO**  
Privacy contact: **TODO**
