# LEG: Legal, content rights, local law

Flag risks and gaps; do not give legal advice. Anything requiring a lawyer or an official registration is `NEEDS-MANUAL`.

## Documents

- **LEG-01 [BLOCKER] Privacy policy** exists, is public, accurate, and linked (see PRM-20). Includes: data collected, purposes, SDKs/third parties, retention, deletion, user rights, children, contact, effective date, region-specific disclosures.
- **LEG-02 [HIGH] Terms of Service / EULA** present for apps with accounts, UGC, purchases, AI features, or competitive play; includes acceptable use, termination, refunds reference to store policies, liability limits. Apple's standard EULA is acceptable if no custom needs.
- **LEG-03 [HIGH] Account deletion page** (web URL) and in-app path consistent with the policy.
- **LEG-04 [MEDIUM] Support contact** (working email/website) in the app, the listing, and the policies.
- **LEG-05 [MEDIUM] Disclaimers** where relevant: health/medical, financial/investment, legal, prediction/entertainment, "not affiliated with" for fan content (note: a disclaimer does not cure trademark/copyright misuse).

## Content rights

- **LEG-10 [BLOCKER] Third-party IP.** Characters, logos, music, sound effects, fonts, icons, maps, screenshots, 3D models, videos, game names or mechanics copied from others; names that resemble well-known brands or platforms; "inspired by" clones that reproduce protected expression.
- **LEG-11 [HIGH] AI-generated assets.** Image/audio/3D/text generators: provider terms allow commercial use; no outputs that reproduce identifiable people, characters, or brands; keep records (prompts, tool, date, license). Disclose AI use where stores/law require.
- **LEG-12 [HIGH] Open-source licenses.** Include required notices (Apache-2.0, MIT, BSD attribution); avoid GPL/AGPL in a closed app unless compliant; provide a "Licenses" screen. *Detect:* dependency list + license scanner output (`NEEDS-MANUAL` if tooling absent).
- **LEG-13 [MEDIUM] Font/icon/asset licenses** allow app embedding and commercial use (some are desktop-only or non-commercial).
- **LEG-14 [MEDIUM] Third-party brand use.** Sign-in buttons, payment badges, store badges, platform names used per their brand guidelines; no implication of endorsement.
- **LEG-15 [HIGH] Testimonials and ratings.** No fabricated reviews, quotes, press logos, user counts, or awards in the app or listing.

## Regulated content and mechanics

- **LEG-20 [HIGH] Age suitability.** Content rating matches reality; if any chance of minors: child-safety measures, parental flows, no adult content; if adult content: age verification and store restrictions.
- **LEG-21 [HIGH] Gambling, contests, sweepstakes, crypto, lending, health claims** each trigger specific store policies and local law (see GP-24/GP-26, AS-22). Flag and ask the user for licensing/eligibility evidence.
- **LEG-22 [MEDIUM] UGC liability.** Terms, reporting, moderation, takedown process (DMCA or local equivalent), contact for rights holders.
- **LEG-23 [MEDIUM] Location-based and camera/mic features** disclosures (recording consent laws), especially for live/voice chat.

## Local law and developer accounts (typical for Indonesian developers; `VERIFY-LIVE`, `NEEDS-MANUAL`)

- Personal Data Protection Law (UU PDP No. 27/2022): lawful basis/consent, data subject rights, breach notification, processor contracts, cross-border transfer.
- Private electronic system operator (PSE Lingkup Privat) registration expectations for services available in Indonesia; check current requirements with the authority.
- Business/tax considerations for app revenue (ad payouts, IAP) and developer account type (individual vs organization; store verification requirements).
- Other target markets: GDPR/UK-GDPR, CCPA/CPRA, COPPA, local consumer protection and gaming laws.

## Store-listing claims

- **LEG-30 [HIGH] Claims match reality.** "Free" with heavy IAP, "no ads" with ads, "offline" requiring network, "secure/encrypted" without basis, "official", "#1", health/earning claims. Mismatch is a metadata/deception violation (GP-12/GP-13, AS-11).
