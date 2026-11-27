# Manual Checklist: things the AI cannot verify from the repo

Delete sections that do not apply. Tick items yourself. Requirements marked (verify) change over time: check the current official page before relying on this list.

## Google Play Console

- [ ] Developer account verified; account type matches intent (verify current verification and testing requirements for new personal accounts)
- [ ] App created with the final package name; Play App Signing enabled; upload key backed up
- [ ] Store listing: title, short and full description accurate (no keyword stuffing, no unverifiable claims), icon 512×512, feature graphic, phone screenshots (tablet if supported), category, contact email, website
- [ ] Privacy policy URL set and publicly reachable
- [ ] **Data safety** form completed from the data inventory (includes all SDKs); matches privacy policy
- [ ] **App content** declarations: ads (yes/no), target audience and content, content rating (IARC), news/health/financial/government declarations if relevant, advertising ID, data deletion/account deletion URL
- [ ] **App access**: reviewer credentials and instructions if login or restricted areas exist
- [ ] Permission declaration forms submitted for restricted permissions (SMS, call log, background location, all-files, package visibility, full-screen intent, foreground service types, etc.)
- [ ] Loot box / paid random item odds disclosed in-app and, where asked, in the listing
- [ ] Internal testing → closed testing run (tester count/duration if required) → pre-launch report reviewed
- [ ] Production release as **staged rollout**; release notes written; previous AAB kept for rollback
- [ ] Android vitals monitored after launch (crash rate, ANR rate)

## Apple App Store Connect

- [ ] Apple Developer Program membership active; bundle ID, capabilities, certificates/profiles correct
- [ ] App record: name, subtitle, description, keywords, support URL, marketing URL, privacy policy URL
- [ ] **App Privacy** labels completed from the data inventory (includes all SDKs)
- [ ] Age rating questionnaire answered truthfully (verify current structure)
- [ ] Export compliance answered; screenshots for every supported device family and required sizes
- [ ] **App Review notes**: demo account, steps to reach gated features, explanation of AI/subscription behavior, working contact phone/email
- [ ] Subscriptions/IAP created, localized, approved with the app version; restore purchases works in sandbox
- [ ] TestFlight internal/external testing done on a real device; phased release chosen
- [ ] ATT usage description and prompt tested if tracking is used

## AdMob / ad networks

- [ ] AdMob app created for each platform and **linked to the store listing**
- [ ] Real ad unit IDs only in release builds; test devices registered for your own phones
- [ ] `app-ads.txt` published on the developer website listed in the store listing, and verified in AdMob
- [ ] Payments profile, tax info, address verification completed
- [ ] GDPR/UK consent message (UMP) created and published; privacy options entry works; US-state regulations message if needed (verify)
- [ ] Sensitive ad categories and unwanted advertisers blocked; child-directed settings correct for the audience
- [ ] Never tap your own live ads; watch the Policy center after launch

## Backend and cloud consoles

- [ ] Firebase/Supabase/custom backend: production project separate from dev; rules/RLS reviewed in the console
- [ ] API keys restricted (package + SHA-1, bundle ID, API list); quotas and billing alerts set
- [ ] Release **and Play App Signing** SHA-1/SHA-256 registered for Google Sign-In/Firebase/Maps
- [ ] App Check / Play Integrity / App Attest configured where used
- [ ] AI provider keys only on the server; spending caps and rate limits set
- [ ] Backups, monitoring, error alerts, and an on-call path for launch week

## Legal and business

- [ ] Privacy policy and Terms reviewed by someone qualified for your target markets
- [ ] Indonesia: UU PDP obligations and PSE registration status checked (verify with the authority)
- [ ] Trademark/name clearance; no third-party IP in assets; AI-asset license records kept
- [ ] Open-source license notices included
- [ ] Support email monitored; refund/complaint process defined

## Real-device release test (signed release build)

- [ ] Clean install on a low-end and a recent device; min-SDK/OS device if possible
- [ ] Offline start; slow network; airplane mode mid-action
- [ ] Every permission denied, then granted from Settings
- [ ] Core flow, login/logout/delete account, purchase + restore, ad formats (test ads), push (foreground/background/killed)
- [ ] Upgrade over the previous version with existing data
- [ ] Rotate, font size 200%, dark mode, screen reader smoke test
