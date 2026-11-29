# Google Play Data safety draft

This draft must be reconciled with the final AAB and current Play form wording before submission.

- Accounts: none
- Ads: none
- Analytics: none
- Data sold: none
- Data shared by an embedded third-party SDK: none; the app directly contacts documented diagnostic endpoints
- Approximate location: not collected
- Device identifiers: not collected
- App activity: not collected for analytics
- Local diagnostic history: app functionality, app-private, user-deletable, not transmitted by NetPulse to an app backend
- User-entered DNS hostname and public answers: app functionality, stored locally in bounded history, user-deletable
- Public/local IP and DNS-server addresses: live display only; not persisted
- Encryption in transit: HTTPS for reachability and public-IP HTTP requests; DNS transport is controlled by Android/network configuration; TCP timing establishes port 443 connections without an application payload
- Deletion request mechanism: in-app Clear history; no server-side account/data exists

Provider requests necessarily expose source IP and normal network metadata to Google connectivity check, ipify, DNS infrastructure, and enabled TCP target operators. Confirm the correct Play disclosure treatment against current policy and each provider’s current terms immediately before release.
