# PRM: Permissions, privacy, data inventory

Goal: every permission is needed, requested at the right time, handled when denied, and every byte of user data is accounted for in the privacy policy, Play Data Safety form, and Apple privacy labels.

## Required output: Data inventory

| Data type | Collected by (code/SDK) | Purpose | Shared with | Optional? | Encrypted in transit | Deletable by user |
|---|---|---|---|---|---|---|

Build it from: your own code, every third-party SDK in `build.gradle`/`Podfile`/`pubspec.yaml`/`package.json` (ads, analytics, crash reporting, auth, attribution, push, payments, A/B testing, social SDKs), and backend calls. Typical SDK data: advertising ID, device ID, IP, crash logs, usage events, approximate location, purchase history.

## Android permissions

- **PRM-01 [HIGH] Every permission is justified by code.** List every `<uses-permission>` in the merged manifest (include libraries; note which are merged from SDKs). For each: where is the API used? Unused permissions (AI-added "just in case") must go with `tools:node="remove"` for library-merged ones. Output a table: permission, justified (yes/no), evidence.
- **PRM-02 [HIGH] Sensitive permissions** (see GP-15): SMS, call log, contacts, background location, all-files access, installed-apps query, install packages, overlay, accessibility, exact alarm, full-screen intent, phone state, microphone, camera. Each needs a core reason and, if restricted, a Play declaration; prefer alternatives (photo picker, coarse location, `ACTION_*` intents, SAF).
- **PRM-03 [HIGH] Runtime request flow.** Requested at the moment of need with a short rationale, not all at launch; denial handled (feature degrades, no crash, no loop); "Don't ask again" leads to a Settings explanation; `POST_NOTIFICATIONS` handled for Android 13+; location precision choice handled.
- **PRM-04 [MEDIUM] Foreground services and background work.** Each foreground service has the right `foregroundServiceType` and matching permission; no background work that needs a restricted permission; WorkManager preferred.
- **PRM-05 [MEDIUM] Hardware features.** `<uses-feature>` with `required="false"` for camera/GPS/bluetooth unless the app is useless without them (avoids excluding devices).
- **PRM-06 [HIGH] Device identifiers.** No IMEI/MAC/serial/phone number collection; use app-scoped IDs; advertising ID only via the ads SDK with consent and the declaration.

## iOS permissions

- **PRM-10 [HIGH] Purpose strings** present, specific, truthful for each API used; none for APIs never used (see AS-05). Localized if the app is localized.
- **PRM-11 [HIGH] Pre-permission design.** Explain value before triggering the system prompt (once only; iOS won't re-prompt); handle denial and Settings deep link; "When In Use" first, "Always" only with a clear need.
- **PRM-12 [MEDIUM] ATT** only if tracking; the app functions without consent.

## Privacy and data handling (both platforms)

- **PRM-20 [BLOCKER] Privacy policy is live, public, and accurate.** Reachable without login, linked in-app (settings/about/sign-up) and in store listings, matches the data inventory (including SDKs, ads, analytics, AI providers), states retention, deletion, contact, children's policy, user rights, and date. Auto-generated generic policies often contradict the app; flag mismatches.
- **PRM-21 [HIGH] Store privacy forms consistent.** Data Safety (Play) and Privacy labels (Apple) match the data inventory and the policy. Anything an SDK collects counts.
- **PRM-22 [HIGH] Consent where required.** UMP (EEA/UK/other regulated regions), ATT (iOS tracking), analytics opt-in/out toggles when needed, parental consent flows for children. Consent state persisted and respected by SDKs (set consent flags before SDK init).
- **PRM-23 [HIGH] Account and data deletion.** In-app deletion path (Apple requires), web deletion URL (Play requires), backend actually deletes or anonymizes data including third-party processors; confirmation and grace period explained. See GP-16, AS-18.
- **PRM-24 [MEDIUM] Data minimization.** No collection "because the AI template included it": email/phone/birthdate/location asked only if needed; analytics events free of PII; crash reports scrubbed.
- **PRM-25 [HIGH] Children's data.** If minors may use the app: age gate or kid-safe defaults, no behavioral ads, minimal collection, verifiable parental consent where laws require (COPPA/GDPR-K, Indonesian PDP rules for children). `VERIFY-LIVE`.
- **PRM-26 [MEDIUM] Sensitive screens.** Payment/health/ID screens protected from screenshots/recents preview (`FLAG_SECURE`/blur) when appropriate; clipboard not holding secrets; no PII in logs, URLs, or analytics.
- **PRM-27 [MEDIUM] Transfers and processors.** Data sent to third-party AI/analytics/backends in other countries disclosed; processors have DPAs where required; backups/exports don't leak other users' data.
- **PRM-28 [LOW] Contact and rights.** Support email/website works; process for access/correction requests stated.

## Legal context (summarize, do not give legal advice)

Indonesia: UU PDP (Law No. 27/2022) obligations, and private electronic system operator (PSE) registration requirements for services accessible in Indonesia (`VERIFY-LIVE`, flag as `NEEDS-MANUAL`). EU/UK: GDPR/UK-GDPR. US: CCPA/CPRA, COPPA. Other regions per target markets.
