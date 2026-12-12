# Task Assignment: explorer_m3_2

## Milestone
Milestone 3: Core UI Screens, Design Tokens & Navigation Hub

## Objective
Technical exploration and specification of Splash Screen, Onboarding Flow, and Authentication Screens:
1. Review `workspace/2026-11-10_nusa-food/map-blueprint.html`, `gdd.html`, and `execution-plan.md` for screen layout, user flows, and state interactions.
2. Detail the exact design and implementation specifications for:
   - `lib/presentation/screens/splash/splash_screen.dart`: Nusa Food branding logo with gentle pulse/fade animation, async session resolution (`AuthProvider.checkSession()`), SharedPreferences check for `onboarding_completed`. Routing destinations: `/home` (if authenticated), `/onboarding` (if first launch), or `/login` (if onboarding seen but unauthenticated).
   - `lib/presentation/screens/onboarding/onboarding_screen.dart`: 3-slide visual walkthrough (Slide 1: 35+ Kuliner Tradisional Nusantara, Slide 2: Kisah Sejarah & Filosofi Rempah, Slide 3: Simpan Resep & Favorit 100% Offline). Smooth `PageView`, pill-shaped active slide indicator, "Lewati" (Skip) button, "Lanjut" / "Mulai Jelajah" CTA button saving `onboarding_completed = true` and navigating to `/login`.
   - `lib/presentation/screens/auth/login_screen.dart`: Form with email and password inputs, show/hide password toggle button, real-time validation via `Validator`, submission via `AuthProvider.login()`, loading spinner, error feedback banner, and link to Register screen.
   - `lib/presentation/screens/auth/register_screen.dart`: Form with name, email, password, and confirm password inputs, validation, duplicate email warning with exact message `"Email ini telah terdaftar di perangkat ini"`, submission via `AuthProvider.register()`, auto-login upon creation, and link to Login screen.
3. Formulate implementation recommendations and code skeletons with zero compilation or lint errors.
4. Deliver report in `.agents/teamwork/explorer_m3_2/analysis.md` and handoff in `.agents/teamwork/explorer_m3_2/handoff.md`.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Map Blueprint: workspace/2026-11-10_nusa-food/map-blueprint.html
- GDD / PRD: workspace/2026-11-10_nusa-food/gdd.html
- App Workspace: workspace/2026-11-10_nusa-food/app


## 2026-11-10T06:36:45Z
You are explorer_m3_2. Your state folder is: .agents/teamwork/explorer_m3_2/

MANDATORY FIRST STEP:
Read ORIGINAL_REQUEST.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
Also read PROJECT.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
Also read DISPATCH.md in your state folder:
.agents/teamwork/explorer_m3_2/DISPATCH.md

Your task is technical exploration and specification for Milestone 3 (Splash Screen, Onboarding Flow, and Authentication Screens):
1. Review workspace/2026-11-10_nusa-food/map-blueprint.html, gdd.html, and execution-plan.md for screen layouts, user flows, and state interactions.
2. Formulate complete code specifications and architectures for:
   - lib/presentation/screens/splash/splash_screen.dart: Nusa Food branding logo with gentle pulse/fade animation, async session resolution (AuthProvider.checkSession()), SharedPreferences check for `onboarding_completed`. Routing destinations: `/home` (if authenticated), `/onboarding` (if first launch), or `/login` (if onboarding seen but unauthenticated).
   - lib/presentation/screens/onboarding/onboarding_screen.dart: 3-slide visual walkthrough (Slide 1: 35+ Kuliner Tradisional Nusantara, Slide 2: Kisah Sejarah & Filosofi Rempah, Slide 3: Simpan Resep & Favorit 100% Offline). Smooth PageView, pill-shaped active slide indicator, "Lewati" (Skip) button, "Lanjut" / "Mulai Jelajah" CTA button saving `onboarding_completed = true` via SharedPreferences and navigating to `/login`.
   - lib/presentation/screens/auth/login_screen.dart: Form with email and password inputs, show/hide password toggle button, real-time validation via Validator, submission via AuthProvider.login(), loading spinner, error feedback banner, and link to Register screen.
   - lib/presentation/screens/auth/register_screen.dart: Form with name, email, password, and confirm password inputs, validation, duplicate email warning with exact message "Email ini telah terdaftar di perangkat ini", submission via AuthProvider.register(), auto-login upon creation, and link to Login screen.
3. Check existing AuthProvider, Validator, and LocalAuthSource in workspace/2026-11-10_nusa-food/app to ensure seamless integration.
4. Write your comprehensive analysis report in `.agents/teamwork/explorer_m3_2/analysis.md` and your handoff in `.agents/teamwork/explorer_m3_2/handoff.md`.
5. Send a completion message via send_message to the orchestrator.
