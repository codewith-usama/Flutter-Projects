# Store listing and Data safety draft

## Positioning

Short description (80 characters maximum):

> Build and inspect REST requests on Android with local history and secure secrets.

Full description draft:

> HTTP Pocket is a focused mobile REST client for developers, QA engineers, support teams, and students. Build GET, POST, PUT, PATCH, DELETE, HEAD, and OPTIONS requests with query parameters, headers, authentication helpers, and raw, JSON, or form bodies. Inspect status, timing, byte count, headers, and bounded pretty/raw response bodies. Keep reusable requests and environments on the device, with platform secure storage for values marked secret. Import common cURL commands and export a redacted command for sharing. HTTP Pocket has no account, analytics, advertising, proxy, packet capture, vulnerability scanning, or app-owned request backend.

## Data safety working answers

Verify these in the current Play Console against the published privacy policy:

- Data collected by the developer: none.
- Data shared by the developer: none.
- Data processed ephemerally for core functionality: user-configured request data is transmitted to a user-selected third-party endpoint, not to the developer.
- Data stored only on device: settings, redacted history/request templates, collection names, environment metadata, non-secret values, and secure secret values.
- Encryption in transit: destination-dependent. HTTPS is verified normally; users can explicitly enable cleartext HTTP for development targets.
- Account creation: none.
- Deletion: in-app clear/delete controls and app uninstall.
- Ads: no.

Because the app lets users intentionally send arbitrary request contents to destinations they choose, obtain a Play policy review if the Data safety questionnaire wording changes or treats user-directed developer tools differently.

## Asset checklist

- [x] 512×512 source artwork, adaptive foreground/background, Android 13+ monochrome layer, and legacy density assets.
- Feature graphic if required by the selected listing configuration.
- Phone screenshots showing builder, JSON response, history, and a secret environment.
- Tablet screenshots after a real large-screen pass.
- Use demo endpoints and fake tokens only.
- Support email and public privacy-policy URL.
- Content rating, target audience, ads, app access, and category declarations.
