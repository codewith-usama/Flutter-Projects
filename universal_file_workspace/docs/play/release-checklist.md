# Play release checklist

## Ownership and policy

- [ ] Permanent application ID and developer identity approved.
- [ ] Final icon/feature graphic/name supplied; no temporary branding remains.
- [ ] Privacy policy completed by owner/legal reviewer and hosted publicly.
- [ ] Data Safety form revalidated against signed artifact and current definitions.
- [ ] Content rating, target audience, ads declaration, app access, category, and support contacts completed.
- [ ] Store listing/screenshots accurately match the released feature set.

## Engineering candidate

- [ ] Version code/name incremented and source tagged.
- [ ] CI clean-checkout job passed on pinned Flutter 3.44.6.
- [ ] Unit/widget/contract/flow tests, API 36 integration tests, analyzer, and formatting passed.
- [ ] Physical phone/tablet manual matrix completed, including configured cloud provider where offered.
- [ ] Performance and low-storage checks repeated on representative low/mid-range hardware.
- [ ] Dependency/OSV/PDFium advisory and license notices reviewed.
- [ ] Release merged manifest contains no unexpected/dangerous permission or exported component.
- [ ] Signed release AAB built, inspected, installed via Play-generated APKs, and checksummed.
- [ ] Network observation confirms no app content upload/telemetry.

## Rollout

- [ ] Upload to internal testing; complete install/update/uninstall and data-migration smoke tests.
- [ ] Promote to closed testing only after tester sign-off.
- [ ] Review pre-launch report, accessibility, Android vitals, policy warnings, and device compatibility.
- [ ] Use staged production rollout with named owner and stop criteria.
- [ ] Keep previous artifact/source evidence and prepare a higher-version-code fix-forward path.
