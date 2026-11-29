# NetPulse privacy policy draft

Last updated: 19 September 2026

NetPulse is a network diagnostic utility. It does not require an account and contains no advertising, analytics, tracking SDK, cloud sync, VPN, or background monitoring.

## Data stored on your device

NetPulse stores diagnostic timestamps, transport categories, factual check outcomes, TCP connection durations, deterministic summaries, typed failure categories, explicit DNS lookup hostnames and public DNS answers, and app settings. History is kept in app-private storage and is pruned by age and count. You can clear saved history in the app.

NetPulse does not save your public IP address, local IP addresses, configured DNS-server addresses, Wi-Fi SSID/BSSID, device identifiers, raw exception text, or debug logs.

## Network requests

NetPulse contacts the endpoints listed in the app and README only when showing live status, running a diagnostic, or performing a lookup. Network providers naturally receive the source IP and normal connection/request metadata. NetPulse does not add an account ID, advertising ID, or persistent device ID.

DNS lookups use the resolver configured by the operating system/network. TCP latency opens and immediately closes a connection to port 443 on an enabled curated public target. It does not send application payload data to that target.

## Permissions

The Android app uses normal `INTERNET` and `ACCESS_NETWORK_STATE` permissions. It does not request location, nearby devices, storage/media, contacts, notification, VPN, or local-network scanning permissions.

## Deletion and retention

Diagnostic retention is configurable to 7, 30, or 90 days and 25, 50, or 100 sessions; the first boundary reached is applied. DNS history is limited to 20 lookups or 30 days. Clearing history removes both categories from the device. Uninstalling the app removes app-private data under normal Android behavior.

## Contact

Before publication, replace this section with the owner’s public support email and hosted privacy-policy URL.
