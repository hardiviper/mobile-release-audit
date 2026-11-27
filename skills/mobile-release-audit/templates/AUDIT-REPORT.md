# Release Audit Report: {{APP_NAME}}

| | |
|---|---|
| Version audited | {{VERSION / commit}} |
| Date | {{YYYY-MM-DD}} |
| Auditor model | {{model}} |
| Mode | {{full / quick / module / reaudit #N}} |
| Platforms | {{Android / iOS}} |
| Framework | {{native / Flutter / RN-Expo / Capacitor / Unity / KMP}} |

## Verdict: {{NO-GO | GO-WITH-FIXES | GO}}

{{One or two sentences: why, and the single most important thing to fix first.}}

| Severity | Open | Fixed (verified) | Accepted/N-A | Needs human |
|---|---|---|---|---|
| BLOCKER | | | | |
| HIGH | | | | |
| MEDIUM | | | | |
| LOW | | | | |

## App profile and assumptions

- Category / audience: {{…}}
- Monetization: {{ads / IAP / subscription / none}}
- Login and user data: {{…}}
- Backend: {{Firebase / Supabase / custom / none}}
- AI/LLM features: {{yes/no, provider}}
- UGC / chat: {{yes/no}}
- Target regions: {{…}}
- Assumptions made (not confirmed with the user): {{list}}

## Top blockers

1. {{ID}}: {{one line}}
2. …

## Ad placement map (if ads)

| Screen | Format | Trigger | Frequency cap | Nearest tappable control | Dismissible | Risk |
|---|---|---|---|---|---|---|

## Data inventory (privacy, Data Safety, Apple labels)

| Data type | Collected by | Purpose | Shared with | Optional | Deletable |
|---|---|---|---|---|---|

## Permissions table

| Permission | Declared in | Justified by code | Verdict |
|---|---|---|---|

## Feature inventory

| Feature | Status (implemented/stub/partial) | Evidence | Verified how |
|---|---|---|---|

## Findings

Order: BLOCKER, HIGH, MEDIUM, LOW. One block per finding, using this exact shape.

### {{PREFIX-NN}} · {{SEVERITY}} · {{CONFIRMED|SUSPECTED|NEEDS-MANUAL}} · {{Play / Apple / AdMob / Security / …}}

**Title:** {{short}}
**Where:** `{{path:line}}` {{(more locations)}}
**Evidence:** {{≤5 lines or a precise description; secrets masked}}
**Why it matters:** {{rejection / ban / leak / crash / user harm}}
**Fix:** {{concrete steps, with paste-ready snippet when short}}
**Verify:** {{how the auditor will confirm: file/config check, command, or manual step}}

## Not applicable modules

| Module | Reason |
|---|---|

## Items needing a human (see MANUAL-CHECKLIST.md)

- {{…}}

## Tooling

| Tool | Version | Ran? | Notes |
|---|---|---|---|

## Audit history

| # | Date | Model | Mode | Verdict | Verified | Failed | New |
|---|---|---|---|---|---|---|---|
| 1 | | | full | | | | |
