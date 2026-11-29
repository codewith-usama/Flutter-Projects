# Google Play testing and rollout guidance

1. **Internal testing:** upload the signed AAB, verify Play App Signing, install from Play on at least API 24, a representative mid-range phone, API 36, and a tablet. Exercise clean install, update, process death, and every SAF provider intended for support.
2. **Closed testing:** recruit users who work with real but non-sensitive representative PDFs/images/text. Collect workflow, provider, performance, accessibility, and failure-recovery feedback without asking users to submit private source files.
3. **Pre-launch report:** investigate every crash/ANR, security warning, layout issue, permission finding, and unsupported-device result. Document accepted false positives.
4. **Open testing (optional):** use only when support/privacy processes are ready and listing claims are final.
5. **Production:** start staged, define health thresholds and an on-call owner, halt on parser crashes, data-loss reports, unexpected network/permission behavior, or material regression.

Testing tracks do not replace signed-candidate manual QA. Play credentials and console operations belong to the product owner and are not present in this repository.
