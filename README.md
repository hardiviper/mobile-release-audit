# mobile-release-audit

An agent skill that audits a **vibe-coded mobile app before it goes public** (Google Play and App Store). It produces a verdict, a detailed report, and a **tickable fix checklist** you can hand back to your development agent, then verifies the fixes in a cheap re-audit.

Works with any [Agent Skills](https://agentskills.io)-compatible client: **OpenCode**, Claude Code, Codex, Cursor, Gemini CLI, and others.

## What it audits

| Prefix | Module | Examples |
|---|---|---|
| ADS | Ads / AdMob | test IDs in release, accidental-click placement, ads on empty screens, interstitial timing, rewarded integrity, UMP/ATT consent, kids/Families, `AD_ID`, `app-ads.txt` |
| GP | Google Play policy | target API, spam/minimum functionality, impersonation, deceptive behavior, metadata, Data safety, sensitive permissions, account deletion, UGC, AI content, loot-box odds |
| AS | Apple App Store | 2.1 completeness, 4.2/4.3, IAP, Sign in with Apple rule, account deletion, ATT, privacy manifest, purpose strings, UGC |
| PRM | Permissions & privacy | permission-by-permission justification, runtime flows, data inventory, policy vs reality |
| SEC | Security (MASVS-aligned) | storage, crypto, TLS, exported components, WebView, deep links, debuggable, dependencies, secrets in repo |
| BKD | Backend, keys, AI | LLM keys in the app, Firebase rules, Supabase RLS, API key restrictions, server-authoritative economies |
| UI | UI/UX & accessibility | placeholders, dead buttons, states, insets, large screens, contrast, touch targets, legal entry points |
| FUN | Features & functionality | release-only bugs (missing `INTERNET`, R8), stubs, auth, push, purchases, offline, upgrade path |
| PRF | Performance & stability | ANR, startup, leaks, images, battery, size |
| BLD | Build & signing | `com.example` IDs, keystore handling, minify, flavors, framework traps |
| MON | IAP / subscriptions / gacha | store billing, server-side validation, restore, disclosures, dark patterns |
| LEG | Legal & content rights | policy, ToS, third-party IP, AI-asset licenses, OSS notices, local law pointers |
| VIB | AI-generated-code pitfalls | hallucinated packages, hardcoded keys, mock data, insecure defaults, template leftovers |

Plus `templates/MANUAL-CHECKLIST.md` for everything only a human can verify in the Play Console, App Store Connect, AdMob, and cloud consoles.

## Install

### Ask your agent (simplest)

> Clone `https://github.com/hardiviper/mobile-release-audit`, run `./install.sh` inside my project, then use the mobile-release-audit skill to audit this app.

### Manual

```bash
git clone https://github.com/hardiviper/mobile-release-audit
cd your-app-project
bash ../mobile-release-audit/install.sh                 # OpenCode, this project
bash ../mobile-release-audit/install.sh --global        # OpenCode, every project
bash ../mobile-release-audit/install.sh --target claude # Claude Code
bash ../mobile-release-audit/install.sh --target agents # generic .agents/skills
```

Or copy `skills/mobile-release-audit/` into one of: `.opencode/skills/`, `~/.config/opencode/skills/`, `.claude/skills/`, `.agents/skills/`. The folder name must stay `mobile-release-audit` (OpenCode requires it to match the skill name).

## Use

In your agent, inside the app project:

```
Use the mobile-release-audit skill to audit this app before release.
```

Other prompts: `quick audit, blockers only` · `audit ads only` · `audit permissions and privacy` · `re-audit` (after fixes).

### Indonesian quick start

1. Install: `./install.sh` (OpenCode) atau salin folder `skills/mobile-release-audit/`.
2. Setelah development selesai, buka tab/agent **auditor** (model terkuat, konteks baru) dan ketik: *"Pakai skill mobile-release-audit untuk audit aplikasi ini sebelum rilis."*
3. Hasil ada di folder `audit/`: `AUDIT-REPORT.md`, `FIX-CHECKLIST.md`, `MANUAL-CHECKLIST.md`.
4. Pindah ke tab **development**: *"Kerjakan audit/FIX-CHECKLIST.md berurutan, tandai yang selesai dengan [~]."*
5. Balik ke tab auditor: *"re-audit"*. Auditor hanya memeriksa item `[~]` dan file yang berubah, jadi hemat token.

## The workflow (dev tab ↔ audit tab)

```
 Dev agent (cheaper model)            Auditor (strongest model, fresh context)
 ─────────────────────────            ────────────────────────────────────────
 build the app             ───────▶   full audit ──▶ audit/AUDIT-REPORT.md
                                                    audit/FIX-CHECKLIST.md  [ ]
 fix items, mark [~]       ◀───────   hand-off
 "ready for re-audit"      ───────▶   re-audit: verify [~] → [x] or back to [ ]
                                      new verdict: GO / GO-WITH-FIXES / NO-GO
```

Status marks: `[ ]` open · `[~]` fixed, awaiting verification · `[x]` verified (auditor only) · `[-]` accepted/N-A with reason · `[?]` needs a human.

Verdict rule: any open BLOCKER = **NO-GO**; any open HIGH = **GO-WITH-FIXES**; otherwise **GO**.

### Running the auditor on a different model (OpenCode)

`agents/release-auditor.md` is a primary agent with its own `model:` line and a permission block that blocks edits except in `audit/`. `install.sh` copies it to `.opencode/agents/`. Edit the `model:` line, then switch to it with Tab (or `@release-auditor`).

If you prefer `opencode.json`:

```json
{
  "agent": {
    "release-auditor": {
      "mode": "primary",
      "model": "provider/your-strongest-model",
      "permission": { "edit": { "*": "deny", "audit/**": "allow" }, "bash": "ask" }
    }
  }
}
```

OpenCode v2 changed some config syntax (for example a `permissions` list with `action/resource/effect`). Check the docs for your installed version if the agent does not load.

## Keeping cost low

- `scripts/preflight.sh` does a deterministic, no-LLM scan first (manifest flags, permissions, test ad IDs, masked secrets, TLS red flags, placeholders, SDK inventory). The auditor reads that instead of crawling the repo.
- Modules load on demand; not-applicable modules are skipped.
- Re-audit reads only the checklist, changed files, and a preflight diff.
- Use the strong model only for the audit and re-audit; do the fixing with your cheaper model.

## Outputs

```
audit/
├── preflight.txt          # raw scan leads (secrets masked)
├── AUDIT-REPORT.md        # verdict, ad placement map, data inventory, findings with evidence
├── FIX-CHECKLIST.md       # one tickable line per finding, rules for the dev agent
└── MANUAL-CHECKLIST.md    # console/legal/device items a human must do
```

Consider adding `audit/` to `.gitignore` if your reports contain sensitive details.

## Limits and honesty

- Not legal advice, and no guarantee of approval. Store policies, API-level requirements, and ad rules change; time-sensitive items are tagged `VERIFY-LIVE` and must be checked against the official pages (the skill uses web search when available, otherwise defers to you).
- Static review cannot prove runtime behavior or visual quality; such items are labeled `NEEDS-MANUAL`.
- Findings are labeled `CONFIRMED` / `SUSPECTED` / `NEEDS-MANUAL` to keep false positives visible.
- Scanners such as mobsfscan, masaudit, MobSF, gitleaks, and osv-scanner are optional inputs (see `references/tooling.md`).

## Contributing

PRs welcome: new checks (with detection hints and severity), framework notes, false-positive fixes, translations of templates. Keep checks specific and evidence-driven, and mark volatile rules `VERIFY-LIVE`.

## License

MIT (see `LICENSE`; replace the copyright holder before publishing).
