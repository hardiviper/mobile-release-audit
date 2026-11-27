# PRF: Performance and stability

Poor vitals reduce Play visibility and cause bad reviews. Most checks are static; runtime numbers need a device, profiler, or Play Console pre-launch/vitals (`NEEDS-MANUAL`). Thresholds change: `VERIFY-LIVE` Android vitals "bad behavior" limits (crash rate, ANR rate, per-device limits).

- **PRF-01 [HIGH] Main-thread work.** Network, disk, database, JSON parsing, bitmap decoding, or heavy loops on the UI/main thread (ANR source). *Detect:* `runBlocking`, synchronous I/O in `onCreate`/`build()`, `Thread.sleep`, missing `Dispatchers.IO`, RN heavy work on JS thread, Flutter heavy work outside isolates.
- **PRF-02 [HIGH] Startup cost.** Heavy SDK initialization in `Application.onCreate`/`AppDelegate` (ads, analytics, attribution, Firebase, remote config all at once). Defer or lazy-init; show first frame quickly; avoid blocking splash on network. Target a fast cold start on a low-end device.
- **PRF-03 [HIGH] Memory leaks and growth.** Static references to `Context`/`Activity`, unreleased listeners/receivers/observers/timers/streams/controllers, unbounded caches, bitmaps not recycled/downsampled, ad views not destroyed, WebViews not destroyed, Unity textures/objects never released.
- **PRF-04 [MEDIUM] Images and assets.** Oversized PNGs/JPEGs (>1 MB each), full-resolution images in lists, no caching library (Coil/Glide/`cached_network_image`/FastImage), unoptimized audio/video, uncompressed Unity textures. Prefer WebP/AVIF, vector drawables, density-appropriate sizes.
- **PRF-05 [MEDIUM] Lists and rendering.** Non-virtualized lists (`ScrollView` with many children, `Column` of thousands), missing item keys, nested scrolling, rebuild storms (Compose recomposition, Flutter `setState` at root, RN re-renders without memoization), heavy `build()`.
- **PRF-06 [MEDIUM] Network efficiency.** No caching/ETags, no pagination, chatty polling, retries without backoff, uncompressed payloads, loading everything at launch, requests continuing after leaving the screen.
- **PRF-07 [MEDIUM] Battery and background.** Wake locks, frequent alarms, continuous location, background loops, foreground service that never stops, frequent sync, ad refresh timers running when not visible.
- **PRF-08 [MEDIUM] Database.** Missing indexes on filtered columns, N+1 queries, large transactions on the main thread, unbounded table growth (logs, cache), no cleanup.
- **PRF-09 [MEDIUM] App size.** AAB/APK size and install size reasonable; unused resources/ABIs/languages shrunk (`shrinkResources`, language splits, `--split-per-abi` where relevant); unused libraries removed; Play size limits `VERIFY-LIVE`.
- **PRF-10 [MEDIUM] Release configuration for speed.** R8 enabled, debug logging off, Hermes on (RN), Flutter release/profile mode only, baseline profiles considered, no development-mode bundles (RN dev server URL) or sourcemaps shipped unintentionally.
- **PRF-11 [MEDIUM] Crash-proofing.** Null/empty/malformed data from network and storage handled; `!!`/`force unwrap`/`as!`/`.first` on empty lists; unchecked casts; exceptions in coroutines/futures/promises without handlers; global error boundary for UI frameworks.
- **PRF-12 [LOW] Thermal and low-end devices.** Test on 2-3 GB RAM devices; reduce effects/particles/ads preloading on low memory; handle `onTrimMemory`/memory warnings.
- **PRF-13 [LOW] Game-specific.** Per-frame allocations/GC spikes, unbounded object pools, Update loops doing work every frame needlessly, physics/particle counts, asset bundle size, IL2CPP + 64-bit for Unity.
- **PRF-14 [LOW] Observability.** Performance monitoring (Firebase Performance/Sentry) optional; crash-free rate tracked after launch; staged rollout with watch window.

## Manual measurements to request (when you cannot run the app)

Cold/warm start time, frame stats (jank %), memory after 10 minutes of use, battery drain over 30 minutes, network bytes for first launch, Play Console pre-launch report results.
