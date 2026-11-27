# SEC: App security (aligned with OWASP MASVS: storage, crypto, auth, network, platform, code, resilience)

Severity guidance: leaked live secret, exported component exposing data, disabled TLS validation, or client-trusted payments = BLOCKER/HIGH. Hardening-only items (obfuscation, root detection) scale with app risk: LOW for simple apps, MEDIUM/HIGH for finance, health, competitive games with real-money economy.

## Storage

- **SEC-01 [HIGH] Secrets/tokens in plaintext storage.** `SharedPreferences`, `AsyncStorage`, `localStorage`, `UserDefaults`, plain SQLite/Realm/Hive for tokens, passwords, API keys, PII. Use Keystore-backed `EncryptedSharedPreferences`/DataStore + Keystore, iOS Keychain, `flutter_secure_storage`, `expo-secure-store`.
- **SEC-02 [HIGH] Sensitive data in logs.** `Log.d/println/print/console.log/NSLog` with tokens, passwords, emails, payloads; release builds must strip or disable verbose logs.
- **SEC-03 [MEDIUM] Backups.** `android:allowBackup="true"` without `dataExtractionRules`/`fullBackupContent` exclusions for sensitive data; iOS files that should be excluded from iCloud backup.
- **SEC-04 [MEDIUM] External/shared storage.** Writing private data to external storage or world-readable files; sensitive data in cache without cleanup.
- **SEC-05 [LOW] Keyboard/clipboard exposure.** Password fields disable suggestions/autofill leakage appropriately; no secrets copied to clipboard.

## Crypto

- **SEC-10 [HIGH] Hardcoded keys/IVs/salts; ECB mode; static IV; MD5/SHA-1 for security; `java.util.Random`/`Math.random` for tokens; custom crypto; client-side password hashing as the only protection.** Use platform crypto with Keystore/Keychain keys, AES-GCM, secure random.

## Authentication and session

- **SEC-20 [BLOCKER] Authorization decided only on the client.** Premium flags, admin screens, price/score/currency changes, "isPaid" stored locally and trusted. The backend must enforce access.
- **SEC-21 [HIGH] Token handling.** Short-lived access tokens + refresh; tokens not in URLs; logout clears tokens/caches; no long-lived static bearer tokens in the app; OAuth uses PKCE and system browser, no embedded client secret.
- **SEC-22 [MEDIUM] Biometrics.** Used with a crypto-bound key (`CryptoObject`/Keychain access control), not as a simple boolean check that can be bypassed.
- **SEC-23 [MEDIUM] Account flows.** Password reset, email verification, rate limiting on the backend, no user enumeration, no default/test accounts left active.

## Network

- **SEC-30 [BLOCKER] TLS validation disabled.** Trust-all `TrustManager`, `ALLOW_ALL_HOSTNAME_VERIFIER`, WebView `onReceivedSslError` → `proceed()`, Dart `badCertificateCallback => true`, Alamofire/URLSession disabling evaluation, Axios `rejectUnauthorized:false`.
- **SEC-31 [HIGH] Cleartext traffic.** `usesCleartextTraffic="true"`, `http://` endpoints (except localhost in debug source set), iOS ATS exceptions; ensure `network_security_config` is strict in release.
- **SEC-32 [LOW/MEDIUM] Certificate pinning.** Optional; if used, with backup pins and an update path (a bad pin bricks the app). Recommend only for high-risk apps.
- **SEC-33 [MEDIUM] Network logging/proxy leftovers.** HTTP logging interceptors, Charles/proxy configs, debug trust anchors present in release.

## Platform interaction

- **SEC-40 [HIGH] Exported components.** Activities/services/receivers/providers with `android:exported="true"` (or implicit via intent-filter on old targets) that handle sensitive actions or data without permission checks; `ContentProvider` exposed; `FileProvider` paths too broad (`path="."`, root).
- **SEC-41 [HIGH] PendingIntent / Intent safety.** Mutable `PendingIntent`s, implicit intents carrying sensitive data, unvalidated intent extras, intent redirection.
- **SEC-42 [HIGH] Deep links.** Unvalidated parameters, open redirect, auth tokens in links, custom schemes hijackable (prefer verified App Links / Universal Links with `assetlinks.json` / `apple-app-site-association`).
- **SEC-43 [HIGH] WebView.** JavaScript enabled with untrusted content, `addJavascriptInterface` on remote pages, `setAllowFileAccess`/`AllowUniversalAccessFromFileURLs`, loading arbitrary URLs from intents, no URL allow-list, mixed content allowed, WKWebView message handlers exposing native functions.
- **SEC-44 [MEDIUM] Tapjacking/overlay protection** on sensitive confirmation screens (`filterTouchesWhenObscured`).
- **SEC-45 [MEDIUM] iOS specifics.** Keychain item accessibility (`AfterFirstUnlock` vs `WhenUnlocked`), custom URL schemes carrying data, pasteboard use, shared app-group data.

## Code quality and build

- **SEC-50 [BLOCKER] Debuggable/test code in release.** `debuggable=true`, `BuildConfig.DEBUG` gates missing, backdoor routes, hidden dev menu, feature flags enabling admin/free currency, test credentials, mock payment/IAP bypass.
- **SEC-51 [HIGH] Vulnerable or abandoned dependencies.** Run available audit tools (`osv-scanner`, `npm audit`, Gradle dependency check, `pod outdated`, `dart pub outdated`); flag known-vulnerable or unmaintained libs and outdated ad/analytics SDKs.
- **SEC-52 [HIGH] Injection and unsafe parsing.** SQL built from user input (`rawQuery`, string concatenation), `eval`/`new Function`, unsafe deserialization, path traversal on file names, zip-slip, XSS in WebView content.
- **SEC-53 [MEDIUM] Dynamic code loading.** `DexClassLoader`, remote JS bundles, CodePush/OTA updates that could change the app's purpose (store policy risk), downloading executables.
- **SEC-54 [MEDIUM] R8/ProGuard/obfuscation** enabled and keep rules tested (also a size/perf win). Flutter `--obfuscate --split-debug-info`; RN Hermes + minification. Upload mapping files.
- **SEC-55 [MEDIUM] Error handling.** Raw exceptions/stack traces shown to users or sent to third parties with PII; empty `catch` blocks hiding security failures.

## Resilience (only by risk)

- **SEC-60 [MEDIUM] Games and economies: server-authoritative.** Currency, items, score, timers, gacha RNG, rewards validated and computed on the server; client sends actions, not results. Idempotency on purchase/reward endpoints (double-tap/duplicate-request exploits).
- **SEC-61 [LOW/MEDIUM] Integrity signals.** Play Integrity / App Attest for fraud-prone flows; root/jailbreak checks are speed bumps, not security; do not rely on them.

## Supply chain and repo

- **SEC-70 [HIGH] Secrets in repo/history.** Run/inspect preflight secrets section; check `.env`, `google-services.json` vs service-account JSON (service accounts and Firebase admin keys must never be in the app), `local.properties`, `keystore.properties`, `.p12/.jks/.pem`, CI configs, agent/prompt files (`AGENTS.md`, `.cursor/`, `.claude/`, `.opencode/`), `README` examples with real keys. Recommend rotating anything that ever touched git and, if needed, history rewriting.
- **SEC-71 [HIGH] Hallucinated or typosquatted packages.** Verify every dependency exists, is the intended package (name, publisher, downloads/age), and is pinned. Unknown single-maintainer package with install scripts = SUSPECTED.
- **SEC-72 [MEDIUM] Lockfiles and pinning.** `package-lock`/`yarn.lock`/`pnpm-lock`, `Podfile.lock`, `pubspec.lock`, Gradle versions pinned (no `+`/`latest`/`any`).
- **SEC-73 [MEDIUM] CI/CD.** Secrets in repo variables not in files; third-party actions pinned; release signing keys not exposed to PR builds.
