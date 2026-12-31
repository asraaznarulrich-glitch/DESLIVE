# DESLIVE — Android release checklist

## Build and technical QA
- [ ] Choose and record the final Android package ID.
- [ ] Create a secure upload keystore and back it up outside the repository.
- [ ] Configure a signed Android App Bundle (AAB) export in Godot.
- [ ] Test install, launch, pause/resume and uninstall/reinstall on real devices.
- [ ] Test touch movement, sprint and interaction on multiple screen sizes.
- [ ] Verify save persistence and recovery from invalid save files.
- [ ] Measure performance, memory use, battery use and thermal behavior.
- [ ] Confirm app icon, feature graphic, screenshots and age rating.
- [ ] Test offline behavior and network permissions.

## Store and legal readiness
- [ ] Finalize publisher/developer account and verify identity/payment profile.
- [ ] Publish a reviewed privacy policy matching every SDK in the release build.
- [ ] Complete content rating, data safety and target-audience declarations.
- [ ] Provide support contact and store listing in French and English.
- [ ] Check trademark, music, font, image and asset licenses.
- [ ] Complete Google Play testing requirements applicable to the account.

## Monetization — only after a stable free release
- [ ] Decide whether rewarded ads, one-time purchases or both fit the gameplay.
- [ ] Select a supported ad/payment provider for the publisher's country.
- [ ] Integrate official SDKs and server-side purchase verification where required.
- [ ] Never sell gameplay currency before purchase restoration and fraud checks work.
- [ ] Clearly disclose ads and purchases in the store listing and privacy policy.
- [ ] Test purchases in sandbox/test tracks before enabling production billing.

**Release gate:** do not submit a commercial build until every required item above is verified on the actual signed build.
