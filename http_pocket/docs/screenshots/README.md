# Screenshot checklist

Capture from a profile or release build on representative phone and tablet devices.

1. Use a controlled/demo HTTPS endpoint and obviously fake values such as `demo-token-not-real`.
2. Clear prior history and ensure no personal host names, LAN addresses, credentials, or response data are visible.
3. Capture the request builder, a successful pretty JSON response, bounded/redacted history, and an environment whose secret value remains masked.
4. Capture both compact navigation and the larger-screen navigation rail.
5. Re-check every image at full resolution before upload; do not rely only on the UI mask.

Suggested filenames: `phone-builder.png`, `phone-response.png`, `phone-history.png`, `tablet-environment.png`.
