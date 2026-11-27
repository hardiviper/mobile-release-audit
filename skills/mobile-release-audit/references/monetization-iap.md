# MON: Monetization, in-app purchases, subscriptions, virtual economies

Applies to IAP, subscriptions, paid apps, virtual currency, gacha/loot boxes, "remove ads", donations. Rules differ by region and change; `VERIFY-LIVE` anything about external payment links, alternative billing, or fee programs. Never advise bypassing store billing.

- **MON-01 [BLOCKER] Store billing for digital goods.** Google Play Billing / StoreKit for digital content, features, currency, subscriptions, unlocks. No in-app card forms, QR codes, crypto wallets, PayPal, or "buy cheaper on our website" text for digital goods unless a current program explicitly allows it for the region.
- **MON-02 [BLOCKER] Entitlements validated server-side.** Purchase tokens/receipts verified with Google Play Developer API / App Store Server API (or RevenueCat with webhooks); the client cannot flip `isPremium`; entitlement tied to the account.
- **MON-03 [HIGH] Purchase lifecycle handled.** Pending purchases, cancellation, errors, already-owned, consumable consumption, acknowledgement within the required window (`VERIFY-LIVE`), duplicate callbacks idempotent, app killed mid-purchase, refunds/revokes handled.
- **MON-04 [HIGH] Restore purchases.** Visible "Restore purchases" (Apple requires it for non-consumables/subscriptions); works after reinstall and on a new device.
- **MON-05 [HIGH] Subscription disclosure.** Before purchase show price, billing period, auto-renewal, trial length and what happens after, how to cancel/manage; links to Terms and Privacy; localized prices from the store (not hardcoded); no hidden charges.
- **MON-06 [HIGH] Loot boxes / gacha odds.** Disclose drop rates before purchase in-app and in the store listing where required; rates match the code; pity systems described; no misleading "limited time" claims that reset constantly (see MON-08). Consider age-appropriateness and regional gambling rules.
- **MON-07 [BLOCKER] Real-money gambling mechanics.** Cash-out, real-money wagering, sweepstakes, or prizes of monetary value need licensing and are restricted by both stores; "social casino" content has age and region restrictions.
- **MON-08 [HIGH] Dark patterns.** Fake countdown timers/scarcity, confirmshaming, hidden close buttons on offers, pre-checked purchases, accidental-purchase risks (one-tap buy next to common buttons), misleading "free" claims. Counts as deceptive behavior (GP-12, AS-11).
- **MON-09 [HIGH] "Remove ads" / premium tiers.** Purchase actually removes ads (including future ad formats) and persists across reinstall; consent/ATT still handled for non-premium users.
- **MON-10 [MEDIUM] Product setup consistency.** Product IDs in code match store consoles; test with license testers (Android) and sandbox (iOS) accounts; base plans/offers correct; prices/tiers for target regions (including Indonesian rupiah if relevant); tax settings configured.
- **MON-11 [MEDIUM] Children.** No purchases without parental gate in child-directed apps; no manipulative monetization toward minors.
- **MON-12 [MEDIUM] Virtual currency integrity.** Server-authoritative balances; no client-side grants; earning via ads uses server-side verification where values are material; refunds/revokes adjust balances.
- **MON-13 [MEDIUM] Donations and tips.** In-app tips for digital creator content are usually digital goods; follow store rules; external donation links only for registered nonprofits where allowed (`VERIFY-LIVE`).
- **MON-14 [LOW] Analytics and revenue reconciliation.** Revenue events don't contain PII; reconcile store reports with backend.
- **MON-15 [MEDIUM] Mixed ads + IAP + AI credits.** AI credits/tokens sold as digital goods go through store billing; cost per credit covers provider cost; abuse limits (see BKD-40).
