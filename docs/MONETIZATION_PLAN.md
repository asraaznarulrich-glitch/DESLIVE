# DESLIVE — Monetization plan

## Principles
- Keep the complete core life-simulation loop playable for free.
- No pay-to-win advantages, paid energy refills, loot boxes, or purchases required to progress.
- Monetization must be optional, clearly priced, age-appropriate, and disclosed before confirmation.
- Never show an interstitial ad during movement, an activity, a save, or a purchase.

## Proposed first release
1. Launch a stable free version without ads or purchases.
2. Measure retention and performance with privacy-respecting, disclosed analytics only if needed.
3. Consider optional rewarded ads only for a clearly defined cosmetic reward; the player must always be able to decline.
4. Consider one-time cosmetic packs (outfits, home decoration) after the game has enough original content.
5. Add subscriptions only if a genuine ongoing service is introduced; they are not appropriate for the current offline MVP.

## Technical requirements before any transaction
- For Android digital goods, use the payment method and billing flow required by Google Play policy in the target market.
- Verify purchase tokens server-side before granting entitlements.
- Persist entitlements and support purchase restoration across reinstalls/devices.
- Handle cancellation, refunds, duplicate callbacks, offline state and failed payments.
- Use test products and license testers before production.
- Never put private provider keys or signing credentials in the game client or Git repository.
- Confirm the selected ad/payment provider supports the publisher's country and account type before integration.

## Current implementation status
No ad SDK, analytics SDK, billing SDK, paid currency, or purchase flow is currently included. This is intentional: adding a fake purchase button or an unverified payment flow would put players and the publisher at risk.
