# FUN: Features and functional correctness

Goal: every advertised feature actually works in a **release build**, on a clean install, with real network and real permissions.

## Feature inventory (required output)

List every user-facing feature (from navigation, listing description, README, strings). For each: implemented / stubbed / partial, evidence (`file:line`), tested path (static / run / NEEDS-MANUAL). A feature in the store listing that is stubbed in code is a deception risk (GP-12/AS-11).

## Checks

- **FUN-01 [BLOCKER] Release build has network access.** Flutter/RN/Expo: the `INTERNET` permission often exists only in the debug manifest; release then has no network. Verify the main/release manifest (and iOS `NSAppTransportSecurity` for HTTP APIs).
- **FUN-02 [BLOCKER] Works only in debug.** R8/ProGuard stripping reflection/serialization/JNI classes, Gson/Moshi models, Retrofit interfaces, enums, WebView JS interfaces, Firebase models; missing keep rules; debug-only config. Must be tested on the signed release build.
- **FUN-03 [BLOCKER] Stubbed or mocked core logic.** Mock repositories, fake API responses, hardcoded user, `if (true)` purchase unlocks, `TODO()`/`NotImplementedError`/`UnsupportedOperationException`, sample JSON in assets used as live data.
- **FUN-04 [HIGH] Authentication flows.** Sign-up, login, logout, token refresh/expiry, forgot password, email verification, account switching, social login with **release and Play-signing SHA-1** and correct bundle IDs, session after app kill.
- **FUN-05 [HIGH] Deep links and app links** open the right screens; `assetlinks.json` / AASA hosted and valid; links from emails/push work cold and warm.
- **FUN-06 [HIGH] Push notifications.** Token registration, permission flow (Android 13+, iOS), channels (Android 8+), topic subscription, tap actions, icons, silent pushes not abused, unsubscribe on logout, production APNs/FCM configuration.
- **FUN-07 [HIGH] Purchases and subscriptions work end-to-end.** Fetch products, purchase, pending state, acknowledge/consume (Play requires acknowledgement of purchases within the required window or they are refunded; `VERIFY-LIVE`), restore, entitlement persists across reinstall and devices, refund/cancel handling. Test with license testers/sandbox. See MON module.
- **FUN-08 [HIGH] Data persistence and migration.** Schema versions with proper migrations (no `fallbackToDestructiveMigration` in release unless intended), upgrade from the previous version keeps user data, backup/restore consistent.
- **FUN-09 [HIGH] Offline and poor network.** Timeouts, retry with backoff, cached content, airplane mode, captive portals, mid-request failures, large responses; no crash on `null`/empty JSON; unexpected server fields.
- **FUN-10 [HIGH] Permission denial paths** for every requested permission (see PRM-03/PRM-11).
- **FUN-11 [MEDIUM] Lifecycle and state.** Process death, rotation, background/foreground, multi-window, low memory; no lost form data or double-submitted actions; WorkManager/background tasks survive Doze and restart.
- **FUN-12 [MEDIUM] Double-tap and race conditions.** Duplicate purchases, duplicate rewards, duplicate network calls, double navigation; buttons disabled while pending; idempotent server calls.
- **FUN-13 [MEDIUM] Input edge cases.** Empty, very long, emoji, RTL, special characters, leading/trailing spaces, numeric overflow, negative numbers, pasted content, locale decimal separators, time zones and DST.
- **FUN-14 [MEDIUM] Files, sharing, media.** Camera/gallery/file pickers on Android 13+ and iOS, large files, unsupported formats, share sheets, FileProvider URIs, storage-full handling.
- **FUN-15 [MEDIUM] Crash and error reporting initialized** (Crashlytics/Sentry) with release symbols/mapping uploaded and PII scrubbed; global error handlers don't swallow errors silently.
- **FUN-16 [MEDIUM] Remote config and feature flags** have safe defaults; app works if the config fetch fails; a kill switch exists for risky features; forced-update path for broken versions.
- **FUN-17 [MEDIUM] Time and localization behavior.** Date/time zones, locale formats, currency formatting, pluralization, language switching.
- **FUN-18 [LOW] Analytics events** fire once with sensible names; no PII; consent respected.
- **FUN-19 [LOW] App size and install state.** Works after app data clear, after reinstall, on SD-card/external storage variants where relevant.

## Release smoke test (emit as a checklist for the human or an E2E tool such as Maestro)

1. Install the **signed release build** on a real device (not an emulator only).
2. First launch, no login, no network, then with network.
3. Complete the core flow end-to-end (name it from the feature inventory).
4. Sign up, log out, log in, delete account.
5. Deny each permission, then grant from Settings.
6. Make a test purchase and restore it.
7. Trigger each ad format once with test ads in a debug-equivalent build; confirm consent flow.
8. Receive a push while backgrounded and killed; tap it.
9. Upgrade over the previous version with existing data.
10. Check the minimum supported OS version, the latest OS version, a low-RAM device.
