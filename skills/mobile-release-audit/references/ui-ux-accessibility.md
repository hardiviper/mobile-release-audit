# UI: UI/UX and accessibility

Static review of layouts/composables/widgets covers many items. Visual items need screenshots or a running app: if you have an emulator/simulator, `adb exec-out screencap`, Maestro, or computer-use tooling, use it; otherwise mark visual items `NEEDS-MANUAL` and give the user a short device checklist. Never claim a screen "looks fine" without seeing it.

Build a **screen inventory** first (every route/activity/screen) and mark which were reviewed.

## Completeness and polish

- **UI-01 [HIGH] Placeholder content.** Lorem ipsum, "Hello World", "TODO", sample names/avatars, `example.com`, default framework icon, "My Application" label, default splash, stock empty states.
- **UI-02 [HIGH] Dead or fake UI.** Buttons with empty `onClick`, links to `#`, toggles that do nothing, fake counters ("1,234 players online"), fake reviews/testimonials, non-functional search/filter, "coming soon" screens reachable in production.
- **UI-03 [HIGH] State coverage per screen.** Loading, empty, error (with retry), offline, partial data, success; long text, large numbers, missing images. No infinite spinners; no blank screens on failure.
- **UI-04 [MEDIUM] App identity.** Adaptive icon (Android) and 1024 icon without alpha (iOS), consistent app name and short name, Android 12+ splash screen configured, notification icon is a proper monochrome glyph (not a solid square), status/nav bar colors correct.
- **UI-05 [MEDIUM] Consistency.** Spacing, typography, colors, button styles consistent (design tokens); no mixed languages in one screen; no unstyled default widgets.
- **UI-06 [MEDIUM] Copy quality.** Typos, machine-translated strings, inconsistent tone, hardcoded strings instead of resources (blocks localization), error messages that expose internals.

## Layout and devices

- **UI-10 [HIGH] Insets, notches, edge-to-edge.** Content not hidden behind status/navigation bars, cutouts, home indicator, or the keyboard (`windowSoftInputMode`, `KeyboardAvoidingView`, `SafeArea`). Newer Android targets enforce edge-to-edge (`VERIFY-LIVE`).
- **UI-11 [MEDIUM] Orientation and size classes.** Rotation doesn't lose state or break layout (or orientation is deliberately locked with a reason); tablets/foldables/large screens usable (`VERIFY-LIVE` large-screen requirements); small phones (320-360dp wide) don't clip or overflow.
- **UI-12 [MEDIUM] Dark mode.** Either supported correctly or explicitly forced; no unreadable text/icons.
- **UI-13 [MEDIUM] Navigation.** Back button/gesture behaves (predictive back, no trapping, no exiting from nested flows unexpectedly), no dead ends, deep links land on valid screens, state restored after process death.
- **UI-14 [MEDIUM] Destructive actions** (delete, reset progress, logout, purchases) have confirmation; irreversible actions are labeled.
- **UI-15 [LOW] Motion and feedback.** Reasonable animation durations, honor reduced-motion setting, haptics not excessive, pressed states visible.

## Accessibility

- **UI-20 [HIGH] Labels for non-text controls.** `contentDescription`/`accessibilityLabel`/`Semantics`/`aria-label` on icon buttons and images; decorative images hidden from screen readers.
- **UI-21 [MEDIUM] Touch targets** ≥ 48dp (Android) / 44pt (iOS), spaced apart.
- **UI-22 [MEDIUM] Contrast** ≥ 4.5:1 for body text (3:1 for large text/UI icons); meaning not conveyed by color alone.
- **UI-23 [MEDIUM] Font scaling.** Works at 200% font size; no fixed-height text containers; no clipped buttons.
- **UI-24 [LOW] Screen-reader flow.** Logical focus order, headings marked, state announced (selected, disabled), custom components expose roles.
- **UI-25 [LOW] Localization readiness.** RTL layout mirrored if RTL languages shipped; plurals and date/number formats via locale APIs; the store listing language matches the in-app languages.

## Required in-app destinations

- **UI-30 [HIGH] Legal and support entry points.** Settings/About has Privacy Policy, Terms, support contact, app version, open-source licenses, and (if accounts exist) delete account and logout; ads consent/privacy options entry where required.
- **UI-31 [MEDIUM] Onboarding and first run.** First launch works with no data, no login, no permissions; users can skip optional onboarding; no immediate blocking prompts (permissions, rating, ads) before value is shown.
- **UI-32 [MEDIUM] Rating prompts.** Use the system API at appropriate moments; no incentivized or gated ratings.

## Manual device checklist to emit when visual verification is not possible

Cold start on a small phone and a tablet; rotate on every main screen; font size 200%; dark mode; offline start; deny each permission; kill and reopen mid-flow; back-navigate from every screen; screen reader on the first-run path.
