# ADS: Ads / AdMob placement, consent, account safety

Goal: avoid invalid-traffic flags, AdMob policy violations, Google Play "disruptive ads" enforcement, and ad-account bans. Applies to AdMob and to mediation networks (AppLovin, Unity Ads, Meta, etc.).

Rules shift. Items marked `VERIFY-LIVE` must be checked against the current AdMob Program Policies, AdMob placement guidelines, and Google Play Ads policy.

## Locate ad code first

Search for: `AdView`, `BannerAd`, `InterstitialAd`, `RewardedAd`, `RewardedInterstitialAd`, `AppOpenAd`, `NativeAd`, `GADBannerView`, `GADInterstitialAd`, `google_mobile_ads`, `react-native-google-mobile-ads`, `MobileAds.initialize`, `applovin`, `unityads`, `IronSource`, `Appodeal`, `ca-app-pub-`.

For every ad unit build a row of the **Ad placement map** (required output):

| Screen | Format | Trigger | Frequency cap | Nearest tappable control | Dismissible | Risk |
|---|---|---|---|---|---|---|

## Checks

- **ADS-01 [BLOCKER] Test IDs in release, or real IDs in debug.** Google's sample IDs (`ca-app-pub-3940256099942544…`) in a release build means no revenue; real ad unit IDs used while developing/testing risks invalid-traffic flags. *Detect:* preflight `ADS` section, `strings.xml`, `Info.plist` `GADApplicationIdentifier`, Dart/TS constants. *Fix:* debug/dev builds use test IDs, release uses real IDs via build flavors/BuildConfig/env; also use test device IDs for real-ID builds on your own phone.
- **ADS-02 [BLOCKER] Inducing clicks.** Any text, arrow, animation, reward, or layout that encourages tapping ads ("tap the ad to support us", rewarding ad clicks, pointing arrows, ad styled as a button). Rewards must be for *watching*, never for clicking.
- **ADS-03 [BLOCKER] Accidental-click placement.** Banner/native ad directly adjacent to frequently tapped controls (game buttons, nav, Next/Continue, close buttons) with no clear gap; ad appearing under the finger right after a tap; interstitial popping up as the user taps a different target. Keep a clear gap and separate ads from controls (no official dp number; use generous spacing, commonly ≥16dp). `VERIFY-LIVE` placement guidance.
- **ADS-04 [HIGH] Ads on screens without real content.** Splash/loading, login, permission, error, empty, thank-you/confirmation, settings-exit, "exit app" screens, or screens that are mostly ad. Ads need meaningful publisher content on the same screen.
- **ADS-05 [HIGH] Interstitial/app-open timing.** Shown on app launch before content, on back-press/exit, after every tap/level, repeated in short intervals, or stacked back-to-back. Use natural breaks, frequency caps (time + count), no ads during active interaction (mid-gameplay, mid-typing, mid-payment). App Open ads: on foreground resume only, capped, never covering a splash that has no content.
- **ADS-06 [HIGH] Rewarded ad integrity.** Must be opt-in with the reward stated before; reward granted only in the earned-reward callback (not on show/dismiss); no forced rewarded ads; consider server-side verification for valuable rewards; handle "no fill" gracefully (don't give or withhold unfairly).
- **ADS-07 [HIGH] Ad view tampering/overlap.** Ad view hidden, 1px, `alpha=0`, `visibility=gone` but still loaded; ad overlapping app content or nav bar; app UI layered over ads; cropping/scaling/modifying creatives; ad inside scrollable view that hides it; placing ads over system UI.
- **ADS-08 [HIGH] Consent (UMP) and ATT.** Google UMP SDK integrated and run **before** first ad request for EEA/UK (and other regulated regions); gate `MobileAds.initialize`/ad load on `canRequestAds`; expose a "Privacy options" entry in settings where required; iOS: ATT prompt + `NSUserTrackingUsageDescription` if IDFA/tracking is used. Privacy policy must disclose ads/SDKs. `VERIFY-LIVE` regional requirements.
- **ADS-09 [HIGH] Children and mixed audiences.** If the app is for children or the audience includes children: Families policy, child-directed treatment tags (TFCD/TFUA), only Google-certified ad SDKs/mediation adapters, no personalized ads, no advertising ID collection, age-appropriate ad content filtering. `VERIFY-LIVE`.
- **ADS-10 [MEDIUM] `AD_ID` permission and declaration.** Apps targeting Android 13+ that use ads/advertising ID need the `com.google.android.gms.permission.AD_ID` permission (ad SDKs usually merge it); the Play Console advertising-ID declaration must match; child-directed apps must remove it.
- **ADS-11 [MEDIUM] Failure handling.** App must not crash, freeze, or block navigation when an ad fails, is slow, or has no fill; don't make users wait on ad load; no infinite reload loops; dispose/destroy ad views on lifecycle end; don't preload unlimited units; avoid memory leaks.
- **ADS-12 [MEDIUM] Mediation hygiene.** Each mediation adapter listed in Google's certified/GDPR lists where relevant; adapters up to date; no unknown/unvetted ad SDKs; per-network child/consent flags forwarded.
- **ADS-13 [MEDIUM] Native ad rules.** Ad clearly labeled ("Ad"/"Sponsored"); all required asset views registered; AdChoices visible; native ad not styled to be indistinguishable from app content.
- **ADS-14 [MEDIUM] Ads outside the app.** Ads via notifications, lock screen, home-screen widgets, floating overlays, or after the app closes are disallowed (Google Play disruptive ads). Check services, `SYSTEM_ALERT_WINDOW`, notification content.
- **ADS-15 [MEDIUM] Ad density and UX.** App content should dominate; avoid multiple stacked ad units, ad-wall pagination, ad before every list item, forced watch-to-continue loops with no value. Full-screen ads must be dismissible within a reasonable time.
- **ADS-16 [MEDIUM] Game-specific placement.** No interstitial between "tap to retry/play" and gameplay when it causes mis-taps; no ad immediately after a rewarded ad; no ad during active play; counters reset sensibly across sessions.
- **ADS-17 [LOW] `app-ads.txt` and account hygiene (NEEDS-MANUAL).** `app-ads.txt` published on the developer website listed in the store listing; AdMob app linked to the store listing; payments profile complete; sensitive ad categories blocked in AdMob console; no own-device clicking on live ads.
- **ADS-18 [MEDIUM] Policy-content coupling.** Ads must not run beside prohibited/sensitive content that AdMob restricts (adult, gambling with real money, dangerous content, copyrighted material you do not own). Cross-check with LEG and store policy modules.

## Reporting

Summarize as: ad units total, units with test IDs, units flagged, consent implemented (yes/no/partial), children audience (yes/no/unknown). Do not claim "will be banned"; say "high risk of a policy violation because …".
