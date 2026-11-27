# Framework notes: where to look first

Use these entry points to keep reading cheap. Always check the **merged** result when a build tool generates manifests (Android merged manifest: `app/build/intermediates/merged_manifests/` after a build, or `./gradlew :app:processReleaseManifest`; `apkanalyzer manifest print app-release.apk`).

## Native Android (Kotlin/Java, Compose/XML)

`app/src/main/AndroidManifest.xml`, `app/build.gradle(.kts)`, `gradle/libs.versions.toml`, `proguard-rules.pro`, `res/xml/network_security_config.xml`, `res/xml/data_extraction_rules.xml`, `res/values/strings.xml` (ad app ID, API keys), `google-services.json`, `src/debug` vs `src/main` vs `src/release`.

## Native iOS (Swift/SwiftUI/UIKit)

`Info.plist`, `*.entitlements`, `PrivacyInfo.xcprivacy`, `Podfile(.lock)`/`Package.resolved`, `*.xcodeproj/project.pbxproj` (bundle ID, signing, deployment target), `GoogleService-Info.plist`, `Assets.xcassets/AppIcon`, launch screen.

## Flutter

`pubspec.yaml`/`pubspec.lock`, `android/app/src/{main,debug,profile}/AndroidManifest.xml` (INTERNET in main?), `android/app/build.gradle`, `ios/Runner/Info.plist`, `lib/` constants for keys, `flutter_secure_storage` vs `shared_preferences`, `google_mobile_ads` (app IDs in both manifests), `--dart-define` values (not secret).

## React Native / Expo

`package.json`, `app.json`/`app.config.(js|ts)`, `eas.json`, `android/` and `ios/` (if prebuilt), `.env*` (`EXPO_PUBLIC_*` is public), `metro.config.js`, `react-native-google-mobile-ads` config in `app.json`, `expo-updates`/CodePush config, `AsyncStorage` vs `expo-secure-store`/Keychain, Hermes setting, permissions listed under `android.permissions` and `ios.infoPlist`.

## Capacitor / Ionic / Cordova

`capacitor.config.(ts|json)` (`server.url`, `cleartext`, `allowNavigation`), `android/` + `ios/` native projects, `www/` or `dist/` bundles (look for secrets), plugin list, WebView debugging flags. Minimum-functionality risk is highest here (GP-10, AS-15).

## Unity

`ProjectSettings/ProjectSettings.asset` (package name, version, scripting backend, ARM64, stripping), `Packages/manifest.json`, `Assets/Plugins/Android/` (manifests, gradle templates), ad SDK settings assets (AdMob/Unity Ads/mediation IDs), keystore settings (path/alias; never commit passwords), `Assets/StreamingAssets` for secrets, texture compression settings.

## Kotlin Multiplatform / Compose Multiplatform

`shared/` module (secrets, `expect/actual`), `androidApp/` and `iosApp/` per-platform configs, `libs.versions.toml`, iOS framework privacy manifest.

## .NET MAUI / others

Check `Platforms/Android/AndroidManifest.xml`, `Platforms/iOS/Info.plist`, `*.csproj` (application ID, version, trimming), secrets in `appsettings.json`.

## Roblox or other platform games

Not store-submitted mobile apps; this skill does not cover Roblox Creator Hub rules. For Unity/Godot mobile ports of such games, treat as Unity/Godot above and check IP/branding (LEG-10) carefully.
