# BKD: Backend, API keys, cloud rules, AI/LLM features

A leaked key or an open database is the most expensive failure in a vibe-coded app. Check these before anything cosmetic.

## API keys and secrets in the client

- **BKD-01 [BLOCKER] LLM/AI provider keys inside the app** (OpenAI, Anthropic, Gemini, Mistral, ElevenLabs, image/video APIs). Anything shipped in the APK/IPA or JS bundle can be extracted. *Fix:* call your own backend/edge function that authenticates the user, rate-limits, applies budget caps and moderation, and holds the key server-side. Rotate any key that shipped.
- **BKD-02 [BLOCKER] Server-side secrets in the client.** Stripe secret key, Supabase `service_role`, Firebase Admin/service-account JSON, database connection strings, JWT signing secrets, webhook secrets, RevenueCat secret keys, SMTP passwords, push server keys.
- **BKD-03 [HIGH] Public env vars are not secret.** `EXPO_PUBLIC_*`, `NEXT_PUBLIC_*`, `VITE_*`, `--dart-define` values, Capacitor web assets, `BuildConfig` fields, `strings.xml`, `Info.plist` are all readable by users. Only public/publishable keys may live there.
- **BKD-04 [HIGH] Platform API keys unrestricted.** Google Maps/Places/Firebase/Cloud keys restricted by Android package + SHA-1 / iOS bundle ID and by API list; billing alerts and quotas set. (Firebase client keys are not secrets, but unrestricted keys enable abuse.)
- **BKD-05 [MEDIUM] Build-time vs runtime config.** Prod/dev endpoints separated by flavor; release does not point at localhost/staging/ngrok/10.0.2.2/LAN IPs.

## Firebase

- **BKD-10 [BLOCKER] Open security rules.** Firestore/RTDB/Storage rules `allow read, write: if true`, test-mode rules that expired or never restricted, rules that check only `request.auth != null` for sensitive data (any signed-in user reads everyone's data). Rules must scope access by `request.auth.uid` and validate writes.
- **BKD-11 [HIGH] App Check** enabled for Firestore/Storage/Functions/Auth where abuse matters (and Play Integrity/App Attest providers configured).
- **BKD-12 [HIGH] Cloud Functions.** Callable/HTTP functions verify auth/App Check, validate input, avoid IDOR (user IDs from request body), limit cost, no secrets echoed in responses/logs.
- **BKD-13 [MEDIUM] Auth config.** Authorized domains, SHA-1/SHA-256 for **release and Play App Signing** keys registered (Google Sign-In breaks in production otherwise), email enumeration protection, sensible password policy.

## Supabase / Postgres

- **BKD-20 [BLOCKER] Row Level Security.** RLS enabled on every exposed table; policies not `using (true)`; policies scoped to `auth.uid()`; RPC/functions `security definer` reviewed; storage buckets not public unless intended; `service_role` never in the client.
- **BKD-21 [HIGH] Views, RPCs and realtime** don't bypass RLS; schemas exposed by the API limited to what the app needs.

## Custom backends

- **BKD-30 [HIGH] AuthN/AuthZ on every endpoint.** IDOR checks (object ownership), admin routes protected, no debug/test endpoints, GraphQL introspection and verbose errors disabled in prod, default credentials removed, CORS not `*` for credentialed requests.
- **BKD-31 [HIGH] Input validation and rate limiting.** Login, OTP, password reset, purchase verification, AI endpoints, file upload (size/type limits, scan, no path traversal).
- **BKD-32 [HIGH] Purchases verified server-side.** Receipts/purchase tokens validated against Google/Apple (or RevenueCat webhooks with signature verification); entitlements stored server-side.
- **BKD-33 [MEDIUM] Transport and hosting.** HTTPS only, HSTS, valid certificates with monitoring for expiry; production DB not publicly reachable; backups and restore tested; secrets in environment/secret manager.
- **BKD-34 [MEDIUM] Observability and cost control.** Error reporting without PII, billing alarms/quotas on cloud + AI APIs, per-user quotas, kill switch / remote config to disable expensive features, minimum-supported-version check for force update.
- **BKD-35 [MEDIUM] Seed/test data and accounts.** No test admin users, sample data, or debug flags in the production project; separate dev and prod projects.

## AI / LLM features inside the app

- **BKD-40 [HIGH] Abuse and cost.** Auth required, per-user and global rate limits, max tokens/length limits, spending caps, protection against prompt-based cost attacks.
- **BKD-41 [HIGH] Prompt injection and data leakage.** System prompts and tool permissions assume untrusted user input and untrusted retrieved content; no secrets, other users' data, or admin tools in the model's context; tool calls authorized server-side with the user's identity.
- **BKD-42 [HIGH] Content safety.** Moderation of inputs/outputs where the audience or category requires it; in-app report button for generated content (Play requirement, see GP-18); no impersonation of real people; no medical/legal/financial advice presented as authoritative without disclaimers.
- **BKD-43 [MEDIUM] Disclosure and consent.** Users told that content is AI-generated and that data is sent to a third-party provider; privacy policy and store forms updated (see AS-19, AS-28).
- **BKD-44 [MEDIUM] Failure modes.** Timeouts, empty/refused outputs, provider downtime, and quota errors produce clear UI states, not infinite spinners or blank screens.
- **BKD-45 [LOW] Provider terms.** Usage complies with the provider's terms (age limits, disallowed use, attribution).

## Games and economies (relevant to simulators, gacha, tycoon, clicker apps)

- **BKD-50 [HIGH] Server-authoritative state.** Currency, inventory, progress, daily rewards, timers, gacha rolls; client cannot grant itself resources; idempotency keys on rewards/purchases.
- **BKD-51 [MEDIUM] Leaderboards and multiplayer.** Score submission validated/plausibility-checked; sessions authenticated; no trust in client timestamps.
