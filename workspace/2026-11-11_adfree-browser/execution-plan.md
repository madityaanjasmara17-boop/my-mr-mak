# AdFree Browser · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

## Phase 1 · Design
- [x] Product design document (GDD tab)
- [x] Architecture map (map blueprint tab)
- [x] Screenshots of the running app (visuals tab)

## Phase 2 · Ad blocking
- [x] Ghostery filter engine with uBO, EasyList, EasyPrivacy, cookie lists, ABPindo, uBO quick-fixes; cached, refreshed every 12 h
- [x] Network blocking per tab with blocked counter and per-site off switch
- [x] Cosmetic filtering and uBO scriptlets in the requesting frame, no name clashes
- [x] Ad pop-ups denied
- [x] Stealth: local stand-ins (blank image, empty script, uBO redirects), first-party bait allowed, generic hiding by opacity, CSP patched, strict-dynamic pages fall back to cancel, Chrome user agent
- [x] Detector test page reports "No ad blocking detected" while the ad image is still blocked
- [x] YouTube: ad data stripped before the player reads it, fallback skipper, anti-adblock dialog removed, ad slots hidden
- [x] YouTube start-up delay: YouTube's own playback telemetry (`api/stats/qoe`, `ptracking`, `youtubei/v1/log_event`) is always allowed — blocking it made YouTube hold videos at 0:00 with "Mengalami gangguan?" for 15–25 s; the forced-reload recovery was removed; skip buttons are clicked only when visible; the warning toast is hidden
- [x] YouTube SABR self-heal: when googlevideo keeps answering `sabr.malformed_config` and the player stays at 0:00, the page reloads itself once (~8 s, max 2× per video) and playback continues

## Phase 3 · Browser
- [x] Tabs, address bar with search, back/forward/reload/home, shortcuts
- [x] Unlimited profiles with own storage, default profile, edit, delete, open window per profile
- [x] Photo/video/gradient background with dim and blur, per profile
- [x] Bookmarks, new-tab shortcuts, find in page, downloads, incognito, tab mute, Picture-in-Picture, zoom, reopen closed tab, search engine choice, restore last tabs, clear data
- [x] Launcher `Start AdFree Browser.cmd` and README
- [x] "Tambahkan email": new account opens Google sign-in; name, email and photo follow the signed-in account; abandoned sign-ins removed
- [x] Reopen the last used account (or always the default, by setting)
- [x] MCP server with 14 browser tools, local token-protected control API, on/off switch
- [x] Copy-paste prompt so any AI installs the MCP server by itself (no path inside; the AI finds it)
- [x] Passkey requests off by default (no Windows Security popup), switch in settings
- [x] Window opens maximised (fills the screen); fullscreen only from the active tab of a focused window (a background tab's request is cancelled)

## Phase 4 · Packages
- [x] Windows installer (NSIS) with icon, desktop and Start Menu shortcuts
- [x] Android APK: WebView browser with ad blocking, YouTube guard, home background, tabs
- [ ] Android: separate account profiles and MCP (not built yet)
- [ ] Owner runs the installer and installs the APK on a phone

## Phase 5 · Verify
- [x] Self-test: YouTube (2 videos), adblock-tester.com, fivefilters detector, kompas.com, Google sign-in page, new tab with video, settings
- [x] API test: 12 extra profiles, default switch, edit, cookie isolation between profiles and incognito, save to disk
- [x] MCP end-to-end: stdio client → server auto-starts browser → every tool answers; typing and submit on Bing
- [ ] Real Google sign-in in a profile, and name/email following it (needs the owner's account; Google may refuse Electron browsers)
- [ ] Owner pastes the install prompt into their AI and uses the tools
- [ ] Owner uses it for a few days; fix sites that break
