# Tooling: optional scanners and helpers

The audit works with zero extra tools. If a scanner is already installed, use it to save tokens: its output is **input to triage**, never a finding by itself. Dedupe against your own evidence and discard false positives. Never paste raw scanner dumps into the report; cite rule ID + location only. Mask secrets.

| Purpose | Tool | Typical command |
|---|---|---|
| Android/iOS source SAST (MASVS-style) | `mobsfscan` | `pip install mobsfscan` then `mobsfscan . --json -o audit/mobsfscan.json` |
| Mobile security audit with fix guidance | `masaudit` | `masaudit .` (writes SECURITY-AUDIT.md) |
| Built APK/IPA static+dynamic analysis | MobSF | run via Docker, upload the release artifact |
| Android lint (incl. security, a11y, perf) | Android Gradle | `./gradlew lintRelease` |
| Secrets in files/history | `gitleaks`, `trufflehog` | `gitleaks detect --no-git -s .` and `gitleaks detect -s .` |
| Dependency vulnerabilities | `osv-scanner`, `npm audit`, Gradle dependency-check | `osv-scanner -r .` |
| Generic SAST | `semgrep` | `semgrep --config auto .` |
| Inspect built Android artifact | `apkanalyzer`, `aapt2`, `bundletool` | `apkanalyzer manifest print app.apk`, `aapt2 dump badging app.apk`, `bundletool validate --bundle app.aab` |
| iOS plist/privacy | `plutil`, Xcode privacy report | `plutil -p Info.plist`; Xcode Organizer → Archive → Generate Privacy Report |
| E2E smoke tests | Maestro | YAML flows run on emulator/device |
| Runtime checks | LeakCanary (debug), StrictMode, Instruments, Android Studio Profiler | |
| Store-side checks | Play Console pre-launch report and vitals, Firebase Test Lab, TestFlight | `NEEDS-MANUAL` |

Rules of use:

1. Prefer tools that run locally and read-only. Do not install or run anything that uploads the app or its source to a third-party service without telling the user.
2. If a tool is missing, do not stop; note "scanner not available" and continue with grep-based checks from `scripts/preflight.sh`.
3. Record which tools ran, version, and date in the report's "Tooling" section.

## Related community skills and repos (complementary; install alongside if you like)

- `android/skills` → `play/play-policy-insights` (official Play policy guidance for coding agents).
- `devsemih/appstore-review-skill` → `playstore-review` (Play policy checker with parallel subagents).
- `masaudit` (OWASP MAS-based mobile source scanner with plain-language fixes).
- `mobsfscan` and MobSF (static/dynamic analysis).
- `benavlabs/vibe-check` (security checklist for vibe-coded apps, web-leaning).
- SecHelix (evidence-first security audit with an AI-built-app launch profile).
- `yasserstudio/gpc-skills` → `gpc-preflight` (AAB/APK preflight and Play compliance checks).

This skill is original work inspired by the problem these projects address; verify their licenses before copying any content from them.
