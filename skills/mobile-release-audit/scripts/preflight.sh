#!/usr/bin/env bash
# mobile-release-audit preflight: cheap, read-only, dependency-free pattern scan.
# Usage: preflight.sh [project_dir=.] [output_file=audit/preflight.txt]
# Output is INPUT for the auditor to triage. A hit is a lead, not a verdict.
# Secrets are masked. Requires: bash, grep, find, sed, awk.

set -u
ROOT="${1:-.}"
OUT="${2:-audit/preflight.txt}"
MAXHITS="${MAXHITS:-12}"

if [ ! -d "$ROOT" ]; then echo "preflight: '$ROOT' is not a directory" >&2; exit 0; fi
ROOT="$(cd "$ROOT" && pwd)"
case "$OUT" in /*) ;; *) OUT="$ROOT/$OUT" ;; esac
mkdir -p "$(dirname "$OUT")"

EXCL=(--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=build --exclude-dir=Pods
      --exclude-dir=.gradle --exclude-dir=DerivedData --exclude-dir=.dart_tool --exclude-dir=dist
      --exclude-dir=.next --exclude-dir=vendor --exclude-dir=.idea --exclude-dir=.expo
      --exclude-dir=audit --exclude-dir=Library --exclude-dir=Temp --exclude-dir=Obj
      --exclude-dir=.venv --exclude-dir=__pycache__ --exclude-dir=coverage)
BIN=(--binary-files=without-match)
PRUNE=( -name node_modules -o -name .git -o -name build -o -name Pods -o -name .gradle -o -name DerivedData -o -name .dart_tool -o -name dist -o -name audit -o -name Library -o -name Temp )

exec 3>"$OUT"
say() { printf '%s\n' "$*" >&3; }

# Light mask: hides things that look like real secrets but keeps permission names, IDs, URLs readable.
mask_light() {
  sed -E \
    -e 's/(sk-(ant-|proj-|live-|test-)?)[A-Za-z0-9_-]{16,}/\1…[masked]/g' \
    -e 's/AIza[0-9A-Za-z_-]{20,}/AIza…[masked]/g' \
    -e 's/AKIA[0-9A-Z]{12,}/AKIA…[masked]/g' \
    -e 's/gh[pousr]_[A-Za-z0-9]{20,}/ghp_…[masked]/g' \
    -e 's/eyJ[A-Za-z0-9_-]{15,}(\.[A-Za-z0-9_-]+)*/eyJ…[masked]/g' \
    -e "s/([\"'])[A-Za-z0-9_+=-]{20,}([\"'])/\1[masked]\2/g" \
    -e 's/((key|Key|KEY|token|Token|TOKEN|secret|Secret|SECRET|password|Password|PASSWORD)=)[^&"'"'"' )]+/\1[masked]/g'
}
# Strict mask: hides every quoted value of 8+ chars (used for secret-looking assignments).
mask_strict() {
  mask_light | sed -E "s/([\"'])[^\"']{8,}([\"'])/\1[masked]\2/g"
}
MASKER=mask_light

# gsec "Title" "ERE" [include-glob ...]   -> prints up to MAXHITS file:line:text
# Env knobs (set per call): ICASE=1 case-insensitive, MASKER=mask_strict, FILTER_OUT='regex of lines to drop'
gsec() {
  local title="$1" re="$2"; shift 2
  local inc=() gi=()
  for g in "$@"; do inc+=(--include="$g"); done
  [ "${ICASE:-0}" = "1" ] && gi=(-i)
  local res
  res="$(cd "$ROOT" && grep -rInE "${gi[@]}" "${EXCL[@]}" "${BIN[@]}" "${inc[@]}" -e "$re" . 2>/dev/null | cut -c1-220)"
  if [ -n "${FILTER_OUT:-}" ] && [ -n "$res" ]; then
    res="$(printf '%s\n' "$res" | grep -vE "$FILTER_OUT" || true)"
  fi
  if [ -n "$res" ]; then
    local n; n="$(printf '%s\n' "$res" | wc -l | tr -d ' ')"
    say ""; say "### $title  ($n hit(s), showing up to $MAXHITS)"
    printf '%s\n' "$res" | head -n "$MAXHITS" | ${MASKER:-mask_light} >&3
  fi
}

# gsecm: like gsec but masks the whole match (for real secret formats)
gsecm() {
  local title="$1" re="$2"
  local res
  res="$(cd "$ROOT" && grep -rIoEn "${EXCL[@]}" "${BIN[@]}" -e "$re" . 2>/dev/null | sed -E 's/^([^:]+:[0-9]+:)(.{5}).*/\1\2…[masked]/')"
  if [ -n "$res" ]; then
    local n; n="$(printf '%s\n' "$res" | wc -l | tr -d ' ')"
    say ""; say "### $title  ($n hit(s), showing up to $MAXHITS)  [REAL-SECRET-FORMAT: treat as leaked until proven otherwise]"
    printf '%s\n' "$res" | head -n "$MAXHITS" >&3
  fi
}

findsec() {
  local title="$1"; shift
  local res
  res="$(cd "$ROOT" && find . \( "${PRUNE[@]}" \) -prune -o -type f \( "$@" \) -print 2>/dev/null | head -n 30)"
  if [ -n "$res" ]; then say ""; say "### $title"; printf '%s\n' "$res" >&3; fi
}

say "# Preflight report"
say "root: $ROOT"
say "date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
say "note: hits are leads for the auditor, not verdicts. Secret-like values are masked."

# ---------- 1. Fingerprint ----------
say ""; say "## 1. Project fingerprint"
fp() { local label="$1"; shift; local r; r="$(cd "$ROOT" && find . \( "${PRUNE[@]}" \) -prune -o -type f \( "$@" \) -print 2>/dev/null | head -n 5)"; [ -n "$r" ] && { say "- $label:"; printf '%s\n' "$r" | sed 's/^/    /' >&3; }; }
fp "Android manifest" -name AndroidManifest.xml
fp "Gradle build" -name 'build.gradle' -o -name 'build.gradle.kts'
fp "iOS Info.plist" -name Info.plist
fp "Xcode project" -name '*.xcodeproj' -o -name '*.xcworkspace'
fp "Flutter pubspec" -name pubspec.yaml
fp "package.json" -name package.json
fp "Expo/RN config" -name app.json -o -name 'app.config.js' -o -name 'app.config.ts' -o -name eas.json
fp "Capacitor config" -name 'capacitor.config.*'
fp "Unity ProjectSettings" -name ProjectSettings.asset
fp "KMP/Gradle settings" -name 'settings.gradle' -o -name 'settings.gradle.kts'
fp "Privacy manifest" -name PrivacyInfo.xcprivacy
fp "Network security config" -name 'network_security_config.xml'
fp "Proguard/R8 rules" -name 'proguard-rules.pro' -o -name 'proguard*.txt'
fp "google-services / GoogleService-Info" -name google-services.json -o -name GoogleService-Info.plist

# ---------- 2. Android manifest and gradle ----------
say ""; say "## 2. Android manifest and gradle flags"
gsec "debuggable / testOnly" 'android:debuggable="true"|android:testOnly="true"|debuggable[[:space:]]*(=|true)[[:space:]]*true' '*.xml' '*.gradle' '*.kts'
gsec "allowBackup" 'android:allowBackup="true"' '*.xml'
gsec "cleartext traffic" 'usesCleartextTraffic="true"|cleartextTrafficPermitted="true"' '*.xml'
gsec "exported components (review each for permission/intent-filter)" 'android:exported="true"' '*.xml'
gsec "uses-permission (review each against code use)" '<uses-permission[^>]*android:name="[^"]+"' 'AndroidManifest.xml'
gsec "AD_ID / advertising permission" 'permission\.AD_ID|AD_SERVICES_CONFIG|ADID' '*.xml'
gsec "SDK levels" '(compileSdk|targetSdk|minSdk)(Version)?[[:space:]]*[=(]?[[:space:]]*[0-9a-zA-Z.()]+' '*.gradle' '*.kts' '*.properties'
gsec "application/bundle id and versions" '(applicationId|namespace|versionCode|versionName)[[:space:]]*[=(]?[[:space:]]*"?[A-Za-z0-9._-]+' '*.gradle' '*.kts'
gsec "template/placeholder identifiers" 'com\.example|com\.yourcompany|org\.reactjs\.native\.example|host\.exp\.exponent|com\.mycompany' '*.gradle' '*.kts' '*.xml' '*.plist' '*.json' '*.yaml' '*.pbxproj'
gsec "minify / shrink flags" '(isMinifyEnabled|minifyEnabled|isShrinkResources|shrinkResources)[[:space:]]*(=|true|false)' '*.gradle' '*.kts'
gsec "signing configs (debug key in release?)" 'signingConfig(s)?[[:space:].{(]' '*.gradle' '*.kts'
gsec "foreground services" 'foregroundServiceType|FOREGROUND_SERVICE' '*.xml'

# ---------- 3. iOS plist and project ----------
say ""; say "## 3. iOS plist / project flags"
gsec "ATS exceptions" 'NSAllowsArbitraryLoads|NSExceptionAllowsInsecureHTTPLoads' '*.plist'
gsec "usage-description keys (compare with APIs used)" 'NS[A-Za-z]+UsageDescription' '*.plist'
gsec "ATT / tracking" 'NSUserTrackingUsageDescription|ATTrackingManager|requestTrackingAuthorization' '*.plist' '*.swift' '*.m' '*.dart' '*.ts' '*.tsx' '*.js'
gsec "background modes" 'UIBackgroundModes' '*.plist'
gsec "export compliance key" 'ITSAppUsesNonExemptEncryption' '*.plist'
gsec "entitlements (push env, associated domains)" 'aps-environment|associated-domains|applesignin' '*.entitlements'
gsec "bundle id / version in project" 'PRODUCT_BUNDLE_IDENTIFIER|MARKETING_VERSION|CURRENT_PROJECT_VERSION|IPHONEOS_DEPLOYMENT_TARGET' '*.pbxproj'

# ---------- 4. Ads ----------
say ""; say "## 4. Ads (AdMob and networks)"
gsec "GOOGLE TEST AD IDs present (must NOT ship in release)" 'ca-app-pub-3940256099942544'
gsec "AdMob IDs (app IDs use ~, ad unit IDs use /)" 'ca-app-pub-[0-9]{16}[~/][0-9]{10}'
gsec "AdMob app ID in manifest/plist (missing = launch crash)" 'com\.google\.android\.gms\.ads\.APPLICATION_ID|GADApplicationIdentifier' '*.xml' '*.plist' '*.json'
gsec "ad SDK / ad format usage (build the Ad placement map from these)" 'AdView|BannerAd|InterstitialAd|RewardedAd|RewardedInterstitialAd|AppOpenAd|NativeAd|GADBannerView|GADInterstitialAd|GADRewardedAd|google_mobile_ads|react-native-google-mobile-ads|MobileAds\.(initialize|setRequestConfiguration)|MobileAds\.instance' '*.kt' '*.java' '*.swift' '*.m' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.cs' '*.json' '*.yaml' '*.gradle' '*.kts'
gsec "other ad networks / mediation" 'applovin|unityads|UnityAds|ironsource|IronSource|appodeal|Appodeal|vungle|chartboost|AudienceNetwork|facebook.*ads|pangle|mintegral|inmobi|LevelPlay' '*.gradle' '*.kts' '*.yaml' '*.json' '*.kt' '*.java' '*.swift' '*.dart' '*.cs' 'Podfile'
gsec "consent (UMP) usage" 'UserMessagingPlatform|ConsentInformation|ConsentForm|canRequestAds|requestConsentInfoUpdate|AdsConsent|AdsConsentStatus' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.cs'
gsec "child-directed / under-age flags" 'tagForChildDirectedTreatment|tagForUnderAgeOfConsent|TFCD|TFUA|childDirected|max_ad_content_rating|maxAdContentRating' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.cs'
ICASE=1 gsec "wording that may induce ad clicks" '(click|tap)[[:space:]]+(on[[:space:]]+)?(the[[:space:]]+|our[[:space:]]+)?ads?\b|support[[:space:]]+us[[:space:]]+by[[:space:]]+(clicking|tapping|watching)|klik[[:space:]]+iklan|tekan[[:space:]]+iklan' '*.xml' '*.strings' '*.json' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.arb'
gsec "invisible/hidden ad views" 'adView.*(alpha[[:space:]]*=[[:space:]]*0|View\.GONE|View\.INVISIBLE)|banner.*(opacity:[[:space:]]*0|Visibility\()' '*.kt' '*.java' '*.dart' '*.tsx' '*.js' '*.xml'
findsec "app-ads.txt in repo (should be on your website, not only here)" -name 'app-ads.txt'

# ---------- 5. Secrets ----------
say ""; say "## 5. Secrets and sensitive files (masked)"
gsecm "Google API key format (AIza…)" 'AIza[0-9A-Za-z_-]{35}'
gsecm "OpenAI/Anthropic/other sk- keys" 'sk-(ant-|proj-|live-|test-)?[A-Za-z0-9_-]{20,}'
gsecm "AWS access key id" 'AKIA[0-9A-Z]{16}'
gsecm "GitHub token" 'gh[pousr]_[A-Za-z0-9]{30,}'
gsecm "Slack token" 'xox[baprs]-[A-Za-z0-9-]{10,}'
gsecm "Stripe live/secret key" '(sk|rk)_live_[A-Za-z0-9]{16,}'
gsecm "Private key block" '-----BEGIN ([A-Z ]+ )?PRIVATE KEY-----'
gsecm "Long JWT-like token (check for service_role)" 'eyJ[A-Za-z0-9_-]{20,}\.eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{10,}'
ICASE=1 MASKER=mask_strict gsec "secret-looking assignments (values masked)" '(api[_-]?key|apikey|secret|token|passw(or)?d|private[_-]?key|client[_-]?secret|storePassword|keyPassword)[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"']{8,}["'"'"']' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.json' '*.xml' '*.gradle' '*.kts' '*.properties' '*.plist' '*.yaml' '*.yml' '*.env' '*.cs' '*.py'
gsec "Supabase service_role / Firebase admin mentions" 'service_role|serviceAccount|firebase-adminsdk|private_key_id' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.json' '*.env'
gsec "public-env prefixes holding keys (these are NOT secret)" '(EXPO_PUBLIC|NEXT_PUBLIC|VITE|REACT_APP)_[A-Z0-9_]*(KEY|SECRET|TOKEN)' '*.env' '*.js' '*.ts' '*.tsx' '*.json' '*.md'
findsec "sensitive files present (check .gitignore and git history)" -name '.env' -o -name '.env.*' -o -name '*.jks' -o -name '*.keystore' -o -name '*.p12' -o -name '*.pem' -o -name '*.p8' -o -name 'keystore.properties' -o -name 'local.properties' -o -name 'service-account*.json' -o -name '*serviceAccount*.json' -o -name 'secrets.*' -o -name '*.mobileprovision'
findsec "agent/prompt artifacts (may contain keys or internal notes)" -name 'AGENTS.md' -o -name 'CLAUDE.md' -o -name 'GEMINI.md' -o -name '.cursorrules' -o -name 'opencode.json' -o -name 'opencode.jsonc'
if [ -f "$ROOT/.gitignore" ]; then
  say ""; say "### .gitignore coverage"
  for p in '.env' 'keystore' '.jks' 'local.properties' 'google-services' 'service-account' '.p12' '.pem'; do
    if grep -qiF -- "$p" "$ROOT/.gitignore" 2>/dev/null; then say "- mentions $p: yes"; else say "- mentions $p: NO"; fi
  done
else
  say ""; say "### .gitignore: MISSING"
fi
if [ -d "$ROOT/.git" ] && command -v git >/dev/null 2>&1; then
  say ""; say "### tracked sensitive-looking files (git ls-files)"
  (cd "$ROOT" && git ls-files 2>/dev/null | grep -iE '(^|/)\.env($|\.)|\.jks$|\.keystore$|\.p12$|\.pem$|\.p8$|keystore\.properties$|service-account|serviceAccount|secrets\.' | head -n 20) >&3
fi

# ---------- 6. Network and TLS ----------
say ""; say "## 6. Network and TLS"
FILTER_OUT='xmlns|schemas\.android\.com|www\.w3\.org|apple\.com/DTDs|schemas\.xmlsoap|java\.sun\.com|maven\.apache\.org|localhost|127\.0\.0\.1|10\.0\.2\.2' gsec "plain http:// URLs (non-localhost, namespaces filtered)" 'http://[A-Za-z0-9]' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.xml' '*.json' '*.plist' '*.cs' '*.gradle' '*.kts'
gsec "dev/loopback/LAN endpoints" 'localhost|127\.0\.0\.1|10\.0\.2\.2|192\.168\.[0-9]+\.[0-9]+|ngrok|\.local:[0-9]+' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.json' '*.xml' '*.plist' '*.properties' '*.env' '*.cs'
gsec "TLS validation disabled" 'TrustAllCerts|trustAllCerts|ALLOW_ALL_HOSTNAME_VERIFIER|X509TrustManager[[:space:]]*\{|checkServerTrusted[[:space:]]*\([^)]*\)[[:space:]]*\{[[:space:]]*\}|badCertificateCallback[^;]*true|rejectUnauthorized[[:space:]]*:[[:space:]]*false|NSAllowsArbitraryLoads|setHostnameVerifier|onReceivedSslError' '*.kt' '*.java' '*.swift' '*.m' '*.dart' '*.ts' '*.tsx' '*.js' '*.plist'
gsec "HTTP logging in code (check release)" 'HttpLoggingInterceptor|Level\.BODY|LogInterceptor|logPrint|NSURLSession.*debug' '*.kt' '*.java' '*.dart' '*.swift' '*.ts' '*.js'

# ---------- 7. WebView and platform ----------
say ""; say "## 7. WebView and platform interaction"
gsec "WebView risky settings" 'setJavaScriptEnabled|addJavascriptInterface|setAllowFileAccess|setAllowUniversalAccessFromFileURLs|setAllowFileAccessFromFileURLs|setMixedContentMode|WebView\.setWebContentsDebuggingEnabled|javaScriptEnabled|javascriptMode|allowFileAccess|originWhitelist|webviewDebuggingEnabled' '*.kt' '*.java' '*.dart' '*.tsx' '*.js' '*.jsx' '*.swift' '*.cs'
gsec "WebView usage (minimum-functionality risk if app is just a wrapper)" 'WebView|WKWebView|webview_flutter|react-native-webview|InAppWebView' '*.kt' '*.java' '*.dart' '*.tsx' '*.js' '*.jsx' '*.swift' '*.yaml' '*.json'
gsec "mutable PendingIntent / implicit risk" 'PendingIntent\.(getActivity|getService|getBroadcast)\([^)]*\b0\)|FLAG_MUTABLE' '*.kt' '*.java'
gsec "dynamic code loading" 'DexClassLoader|PathClassLoader|System\.loadLibrary\([^)]*\+|Runtime\.getRuntime\(\)\.exec|CodePush|expo-updates|eval\(|new Function\(' '*.kt' '*.java' '*.js' '*.ts' '*.tsx' '*.json' '*.dart'
gsec "FileProvider paths (overly broad?)" 'path="(\.|/)"' '*.xml'

# ---------- 8. Storage and logging ----------
say ""; say "## 8. Storage and logging"
gsec "sensitive data in insecure storage" '(SharedPreferences|getSharedPreferences|AsyncStorage|localStorage|UserDefaults|shared_preferences|SharedPreferencesKey|MMKV)[^;]{0,120}(token|password|passwd|secret|pin|session|jwt|authorization)' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx'
gsec "world-readable / external storage writes" 'MODE_WORLD_READABLE|MODE_WORLD_WRITEABLE|getExternalStorageDirectory|Environment\.getExternalStorage|WRITE_EXTERNAL_STORAGE|MANAGE_EXTERNAL_STORAGE' '*.kt' '*.java' '*.xml' '*.dart'
gsec "weak crypto" 'MessageDigest\.getInstance\("(MD5|SHA-?1)"\)|Cipher\.getInstance\("(DES|AES)(/ECB[^"]*)?"\)|"AES/ECB|java\.util\.Random|Math\.random\(\)|createCipher\(|md5\(|crypto-js' '*.kt' '*.java' '*.js' '*.ts' '*.tsx' '*.dart' '*.swift'
gsec "logging that may include sensitive values" '(Log\.[dviwe]|println|print|debugPrint|console\.(log|debug)|NSLog|Timber\.[dviwe])[^;]{0,80}(token|password|passwd|secret|authorization|email|phone|apiKey|api_key)' '*.kt' '*.java' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.swift'
gsec "SQL string building" '(rawQuery|execSQL|query)\([^)]*(\+|\$\{|String\.format)' '*.kt' '*.java'

# ---------- 9. Hygiene markers ----------
say ""; say "## 9. Hygiene markers (placeholders, stubs, debug leftovers)"
gsec "TODO / FIXME / HACK / XXX" '\b(TODO|FIXME|HACK|XXX)\b' '*.kt' '*.java' '*.swift' '*.m' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.cs' '*.xml'
gsec "not-implemented stubs" 'NotImplementedError|UnsupportedOperationException\("?[Nn]ot|TODO\(\)|fatalError\("?[Nn]ot|throw[[:space:]]+UnimplementedError|not[[:space:]]+implemented' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.py'
gsec "placeholder text" 'lorem ipsum|Lorem ipsum|placeholder text|Hello World|hello world|your[_ -]?(app|company|name|email)[_ -]?here|example\.com|test@test|foo@bar|dummy|John Doe|Jane Doe' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.xml' '*.json' '*.strings' '*.arb' '*.html' '*.cs'
gsec "mock / fake data in app code" '\b(mockData|MockData|fakeData|FakeData|sampleData|SampleData|mock[A-Z][A-Za-z]*Repository|FakeRepository|useMock|USE_MOCK|isMock)\b' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.cs'
gsec "debug flags and dev menus" 'DEBUG_MODE|isDebugMode|debugShowCheckedModeBanner[[:space:]]*:[[:space:]]*true|DevMenu|devMenu|developerMode|showDebug|__DEV__[[:space:]]*\|\||enableDevTools|StrictMode\.enable' '*.kt' '*.java' '*.dart' '*.ts' '*.tsx' '*.js' '*.swift'
gsec "fake social proof / invented counters" '(online|active)[[:space:]]+(players|users)[^;]{0,40}(random|Random|nextInt|Math\.floor)|fake[_ ]?(review|rating|user|testimonial)|fakeReviews' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx'
gsec "print/console statements count (sample)" '\b(console\.log|print\(|debugPrint\(|println\(|Log\.d\()' '*.kt' '*.java' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.swift'

# ---------- 10. Store-feature inventory ----------
say ""; say "## 10. Store-feature inventory (what the policies care about)"
gsec "account creation / auth" 'createUserWithEmail|signInWith|FirebaseAuth|supabase\.auth|GoogleSignIn|ASAuthorization|SignInWithApple|signUp|sign_up|register\(' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx'
gsec "account DELETION (needed if accounts exist)" '(delete|remove)[_ ]?(my[_ ]?)?account|deleteUser|deleteAccount|account[_ ]?deletion|hapus[[:space:]]+akun|requestAccountDeletion' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.xml' '*.strings' '*.arb' '*.json'
gsec "privacy policy / terms links" 'privacy[-_ ]?policy|PrivacyPolicy|terms[-_ ]?(of[-_ ]?(service|use))?|kebijakan[[:space:]]+privasi|syarat' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.xml' '*.strings' '*.arb' '*.json'
gsec "billing / purchases" 'BillingClient|in_app_purchase|react-native-iap|expo-in-app-purchases|StoreKit|SKPaymentQueue|Purchases\.|purchases_flutter|RevenueCat|revenuecat|react-native-purchases|launchBillingFlow' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.yaml' '*.json' '*.gradle' '*.kts'
gsec "restore purchases" 'restorePurchases|restore_purchases|queryPurchases|restoreTransactions|Restore[[:space:]]+Purchases' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js'
gsec "external payment links/providers (check against store billing rules)" 'stripe|paypal|midtrans|xendit|doku|gopay|ovo|dana|trakteer|saweria|buymeacoffee|ko-fi|checkout\.' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.json' '*.yaml' '*.gradle' '*.kts'
gsec "loot box / gacha / random reward (odds disclosure needed if paid)" 'gacha|loot[_ ]?box|lootbox|spin[_ ]?wheel|random[_ ]?(drop|reward|item)|drop[_ ]?rate|pity' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.cs' '*.json' '*.strings' '*.arb'
gsec "UGC: chat/post/upload/report/block" 'sendMessage|chatRoom|ChatMessage|postComment|uploadImage|reportUser|blockUser|report[_ ]?content|flagContent' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx'
gsec "LLM/AI providers called from the app" 'openai|anthropic|generativelanguage\.googleapis|gemini|api\.mistral|elevenlabs|replicate\.com|stability\.ai|huggingface|chat/completions|messages\.create' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.jsx' '*.json' '*.yaml' '*.env'
gsec "analytics / crash / attribution SDKs (feed the data inventory)" 'firebase_analytics|FirebaseAnalytics|crashlytics|Crashlytics|sentry|Sentry|appsflyer|AppsFlyer|adjust|Adjust|amplitude|mixpanel|posthog|segment|onesignal|OneSignal|facebook[-_]?(sdk|login)|singular|branch\.io|clarity|datadog|bugsnag' '*.gradle' '*.kts' '*.yaml' '*.json' 'Podfile' '*.kt' '*.java' '*.swift' '*.dart'
gsec "push notifications" 'FirebaseMessaging|firebase_messaging|POST_NOTIFICATIONS|registerForRemoteNotifications|UNUserNotificationCenter|expo-notifications|OneSignal' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.xml' '*.json'
gsec "location / camera / mic / contacts APIs in code" 'LocationManager|FusedLocationProvider|CLLocationManager|geolocator|expo-location|requestLocationPermission|CameraX|AVCaptureSession|expo-camera|image_picker|RECORD_AUDIO|AVAudioSession|ContactsContract|CNContactStore|expo-contacts|READ_CONTACTS' '*.kt' '*.java' '*.swift' '*.dart' '*.ts' '*.tsx' '*.js' '*.xml'
gsec "Firebase/Supabase rules files (review for open access)" 'allow[[:space:]]+(read|write|read,[[:space:]]*write)[[:space:]]*:[[:space:]]*if[[:space:]]+true|".read"[[:space:]]*:[[:space:]]*true|".write"[[:space:]]*:[[:space:]]*true|using[[:space:]]*\([[:space:]]*true[[:space:]]*\)|disable row level security|DISABLE ROW LEVEL SECURITY' '*.rules' '*.json' '*.sql'
findsec "Firebase/Supabase config files" -name 'firestore.rules' -o -name 'storage.rules' -o -name 'database.rules.json' -o -name 'firebase.json' -o -name 'config.toml' -o -name '*.sql'

# ---------- 11. Dependencies ----------
say ""; say "## 11. Dependencies (verify each exists, is intended, and is pinned)"
gsec "unpinned versions" '"(latest|\*)"|:[[:space:]]*any[[:space:]]*$|implementation[[:space:]]*\(?["'"'"'][^"'"'"']+:\+["'"'"']|:[[:space:]]*"\^?0\.0\.0"' 'package.json' 'pubspec.yaml' '*.gradle' '*.kts'
for f in package.json pubspec.yaml; do
  p="$(cd "$ROOT" && find . \( "${PRUNE[@]}" \) -prune -o -type f -name "$f" -print 2>/dev/null | head -n 3)"
  for x in $p; do
    say ""; say "### $x dependency names"
    if [ "$f" = package.json ]; then
      awk '/"(dependencies|devDependencies)"[[:space:]]*:/{on=1;next} on&&/\}/{on=0} on{gsub(/[",]/,""); print "   " $0}' "$ROOT/$x" | head -n 60 >&3
    else
      awk '/^(dependencies|dev_dependencies):/{on=1;next} /^[a-z_]+:/{on=0} on&&/^[[:space:]]+[a-z0-9_]+:/{print "   " $0}' "$ROOT/$x" | head -n 60 >&3
    fi
  done
done
for lf in package-lock.json yarn.lock pnpm-lock.yaml pubspec.lock Podfile.lock Package.resolved gradle.lockfile; do
  if [ -n "$(cd "$ROOT" && find . \( "${PRUNE[@]}" \) -prune -o -type f -name "$lf" -print 2>/dev/null | head -n 1)" ]; then say "- lockfile present: $lf"; fi
done

# ---------- 12. Size and assets ----------
say ""; say "## 12. Large assets (>1 MB)"
(cd "$ROOT" && find . \( "${PRUNE[@]}" \) -prune -o -type f -size +1M \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.mp3' -o -iname '*.wav' -o -iname '*.mp4' -o -iname '*.ttf' -o -iname '*.otf' -o -iname '*.json' -o -iname '*.so' -o -iname '*.aar' \) -print 2>/dev/null | head -n 200 | while IFS= read -r f; do printf '%s\t%s\n' "$(wc -c < "$f" | tr -d ' ')" "$f"; done | sort -rn | head -n 15 | awk -F'\t' '{printf "   %.1f MB  %s\n", $1/1048576, $2}') >&3

say ""
say "## End of preflight"
exec 3>&-
echo "preflight written to: $OUT"
exit 0
