# BLD: Build, signing and release configuration

Only items verifiable from the repo are here. Store-console items live in `templates/MANUAL-CHECKLIST.md`.

## Identity and versioning

- **BLD-01 [BLOCKER] Application ID / bundle ID is final and yours.** Not `com.example.*`, `com.yourcompany.*`, `com.android.*`, `host.exp.exponent`, `org.reactjs.native.example.*`, or a template default; cannot be changed after publishing.
- **BLD-02 [HIGH] Version numbers.** `versionCode` strictly increasing (Android) / build number (iOS) higher than any previous upload; `versionName`/marketing version sensible and consistent across platforms; single source of truth.
- **BLD-03 [MEDIUM] App name and metadata** in manifest/Info.plist/`app.json`/`pubspec.yaml` are final (display name, description, author, repository), not template placeholders.

## Signing

- **BLD-10 [BLOCKER] Release signing is correct.** Release build type does not use the debug keystore; upload keystore exists, is backed up offsite, and is **not** in the repo (`.jks/.keystore/.p12/.pem`, `keystore.properties` ignored). Play App Signing enrolled. Losing the upload key means a painful reset.
- **BLD-11 [HIGH] Credentials not in build files.** Keystore passwords, API keys, App Store Connect keys not hardcoded in `build.gradle`, `gradle.properties`, `eas.json`, CI YAML; use env/CI secrets/`local.properties` (ignored).
- **BLD-12 [MEDIUM] iOS signing/provisioning** uses distribution certificates/profiles matching the App ID and capabilities; automatic signing acceptable for solo devs, but verify the archive's entitlements.

## Build type hygiene

- **BLD-20 [BLOCKER] Release is not debuggable and ships no test hooks.** `debuggable false`, no `BuildConfig.DEBUG`-only bypasses compiled in, no `android:testOnly`, no dev server URLs, no `leakcanary`/`flipper`/`stetho`/`chucker` in release (use `debugImplementation`).
- **BLD-21 [HIGH] Shrinking and obfuscation configured and tested.** `minifyEnabled`/`isMinifyEnabled true`, `shrinkResources true`, keep rules for reflection/serialization/JNI/ad SDKs; mapping file and native debug symbols uploaded (Crashlytics/Play); iOS dSYMs uploaded; Flutter `--obfuscate --split-debug-info`.
- **BLD-22 [HIGH] Flavors/environments.** Prod endpoints, prod Firebase/Supabase project, prod ad unit IDs, prod IAP product IDs only in release; no staging URLs.
- **BLD-23 [MEDIUM] Network security config** debug overrides (user CAs, cleartext) only in `src/debug`, not main.
- **BLD-24 [MEDIUM] Toolchain pinned and current.** AGP/Gradle/Kotlin/Xcode/Flutter/Node/Unity versions pinned and supported; `compileSdk`/`targetSdk` meet current requirement (`VERIFY-LIVE`, see GP-01); `minSdk`/iOS deployment target chosen deliberately.
- **BLD-25 [MEDIUM] Artifact type and ABIs.** AAB for Play; 64-bit ABIs included; native libs meet the current alignment requirement (see GP-03).
- **BLD-26 [MEDIUM] Reproducible build.** Lockfiles committed; clean clone builds with documented steps; no dependency on local-only files.
- **BLD-27 [LOW] CI.** A release workflow builds, runs tests/lint, and uploads artifacts; secrets only via CI secret storage.

## Framework-specific traps

- **Flutter:** `INTERNET` in main manifest; `flutter build appbundle --release`; `applicationId`; obfuscation flags; `flutter_native_splash`/icons generated; `google_mobile_ads` app ID in manifest and `Info.plist` (missing app ID crashes at launch).
- **React Native / Expo:** `app.json`/`app.config` `android.package`, `ios.bundleIdentifier`, `version`, `android.permissions` trimmed; Expo-added default permissions reviewed; `EXPO_PUBLIC_*` secrets; EAS production profile; Hermes; OTA update channel and policy; no dev client in production.
- **Capacitor/Cordova/Ionic:** `server.url` and `cleartext` not left pointing to a dev server; web assets contain no secrets; plugin permissions reviewed; `allowNavigation` restricted.
- **Unity:** Android package name, scripting backend IL2CPP + ARM64, stripping level tested, keystore path/aliases not committed, ad SDK manifest merging, texture compression, Android App Bundle build.
- **KMP:** shared module secrets, per-platform release configs, iOS framework embedding and privacy manifest.

## Release process (record the plan, do not execute)

Internal testing → closed testing (required for some new accounts, `VERIFY-LIVE`) → staged production rollout (e.g. start small, watch vitals) → expand. Prepare release notes, rollback plan (hotfix path, previous AAB), and monitoring (crash-free rate, ANR, reviews). iOS: TestFlight internal/external, phased release.
