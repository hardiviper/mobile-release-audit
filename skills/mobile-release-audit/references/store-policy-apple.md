# AS: Apple App Store Review Guidelines and technical requirements

Use only when shipping to iOS/iPadOS. Guideline numbers come from the App Store Review Guidelines and change over time; anything marked `VERIFY-LIVE` must be confirmed on developer.apple.com (web search if available), otherwise put in the manual checklist.

## Technical gate

- **AS-01 [BLOCKER] Minimum Xcode/SDK for submission.** Build must use the Xcode/iOS SDK version Apple currently requires. `VERIFY-LIVE`.
- **AS-02 [BLOCKER] Privacy manifest.** `PrivacyInfo.xcprivacy` present for the app; declares required-reason API usage (file timestamp, UserDefaults, system boot time, disk space, active keyboard APIs, etc.) and collected data types; commonly used third-party SDKs ship their own manifests/signatures. *Detect:* file presence, `UserDefaults` use, SDK list. `VERIFY-LIVE`.
- **AS-03 [HIGH] Export compliance.** `ITSAppUsesNonExemptEncryption` set correctly in Info.plist (most apps using only HTTPS = exempt, but declare it).
- **AS-04 [HIGH] Entitlements and capabilities match.** Push (`aps-environment` production for release), associated domains, Sign in with Apple, background modes only if used and justified, HealthKit/etc. only if used.
- **AS-05 [HIGH] Usage-description strings (permission purpose).** Every protected API used has a specific, honest `NS…UsageDescription` (camera, photos, location when-in-use, microphone, contacts, Face ID, Bluetooth, motion, tracking). Missing key = crash; vague/wrong text = rejection; unused keys for permissions never requested = possible rejection.
- **AS-06 [MEDIUM] ATS.** No `NSAllowsArbitraryLoads` without strong justification; exceptions scoped to specific domains.
- **AS-07 [MEDIUM] Icons, launch screen, device support.** 1024×1024 icon without alpha/rounded corners, launch screen present, iPad layout works if iPad is supported (screenshots required for supported families).

## Guidelines (Apple numbering)

- **AS-10 [BLOCKER] 2.1 App completeness.** No crashes, no placeholder/lorem/"coming soon" content, no dead buttons, backend live and stable during review, demo account + steps in App Review notes for gated features, hardware/geo-specific features explained.
- **AS-11 [HIGH] 2.3 Accurate metadata.** Screenshots show the real app (no Android UI/other-platform names), description matches features, no hidden/undocumented features, accurate age rating answers, keywords not stuffed or using others' trademarks.
- **AS-12 [BLOCKER] 3.1.1 In-App Purchase.** Digital content/features/subscriptions/virtual currency must use IAP (limited external-link exceptions by region; `VERIFY-LIVE`). No steering to outside payment inside the app unless currently allowed.
- **AS-13 [HIGH] 3.1.1 Loot boxes.** Odds disclosed before purchase for paid random items.
- **AS-14 [HIGH] 3.1.2 Subscriptions.** Price, period, trial terms, auto-renew disclosure before purchase; manage/cancel path; restore purchases available; ongoing value.
- **AS-15 [BLOCKER] 4.1 Copycats / 4.2 Minimum functionality / 4.3 Spam.** Web-wrapper apps with no native value, template reskins, many near-duplicate apps, trivial apps (single static screen), impersonation of other brands.
- **AS-16 [HIGH] 4.8 Login services.** If the app uses a third-party/social login as the primary account method, offer an equivalent privacy-preserving login option (Sign in with Apple or an alternative that meets the criteria). `VERIFY-LIVE` current wording.
- **AS-17 [BLOCKER] 5.1.1 Data collection and storage.** Privacy-policy link in App Store Connect and in-app; consent for data collection; no collecting data not needed for functionality; App Privacy "nutrition label" matches actual collection **including SDKs**.
- **AS-18 [BLOCKER] 5.1.1(v) Account deletion.** If accounts can be created in-app, users must be able to initiate deletion in-app (not just email/link to support).
- **AS-19 [HIGH] 5.1.2 Data use and sharing / ATT.** Tracking (IDFA, cross-app data sharing, ads attribution) requires the ATT prompt before tracking and a truthful `NSUserTrackingUsageDescription`; no gating features behind granting tracking; disclose and obtain permission before sharing personal data with third-party AI services. `VERIFY-LIVE`.
- **AS-20 [HIGH] 1.2 User-generated content.** Content filtering, report mechanism, ability to block abusive users, published contact info, timely removal.
- **AS-21 [HIGH] 1.3 Kids category / child-directed.** No third-party advertising or analytics that collect identifiers in Kids Category, parental gates for links/purchases, strict privacy.
- **AS-22 [BLOCKER] 1.1 / 1.4 / 5.3 Objectionable content, physical harm, gambling/lotteries.** Real-money gaming requires licensing and eligibility; sweepstakes rules; no defamatory or discriminatory content; medical/health claims need support.
- **AS-23 [BLOCKER] 5.2 Intellectual property.** No third-party trademarks, characters, music, or content without rights; no impersonation of official apps/services.
- **AS-24 [HIGH] 2.5 Software requirements.** Public APIs only; no downloaded code that changes the app's primary purpose (interpreted-code update frameworks like CodePush/Expo Updates must not alter core purpose/features after review); no unrelated background modes; no non-functional push dependency.
- **AS-25 [MEDIUM] 5.6 Developer code of conduct / reviews.** No fake reviews or manipulated ratings; review prompts via the system API (`SKStoreReviewController`/`requestReview`) only, not custom gating ("rate us 5 stars to unlock").
- **AS-26 [MEDIUM] Age rating questionnaire.** Answers current and truthful (violence, gambling-like mechanics, UGC, web access, AI chat). Apple's rating structure changes; `VERIFY-LIVE`.
- **AS-27 [MEDIUM] App Review notes (NEEDS-MANUAL).** Demo credentials, how to trigger hidden features, explanation of AI features, subscription test path, contact phone/email reachable.
- **AS-28 [LOW] AI/third-party data sharing disclosure.** If prompts/user data go to an LLM provider, disclose in privacy policy/labels and obtain consent where required. `VERIFY-LIVE`.
