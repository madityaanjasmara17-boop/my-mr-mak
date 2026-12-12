# Task Assignment: worker_m3

## Milestone
Milestone 3: Core UI Screens, Design Tokens & Navigation Hub

## Objective
Implement Milestone 3 end-to-end in `workspace/2026-11-10_nusa-food/app`:
1. Design Tokens & Theme:
   - `lib/core/constants/app_colors.dart`: Rempah Nusantara palette (#E07A5F Terracotta, #3D405B Deep Navy Slate, #81B29A Forest Emerald, #F2CC8F Kunyit Gold, #F4F1DE Warm Sand, #121318 Dark Charcoal OLED, #1A1B22 Card Obsidian, #242631 Elevated Obsidian), text colors, status colors, gradients.
   - `lib/core/constants/app_typography.dart`: Plus Jakarta Sans for UI/body, Playfair Display for headers and titles. Material 3 TextTheme generators (`darkTextTheme` & `lightTextTheme`).
   - `lib/core/constants/app_dimens.dart`: Paddings, border radiuses, icon sizes, component heights (button 48dp, navBar 72dp, detail header 340dp), 4:3 card aspect ratio, shadows, 0.96x micro-interaction scale.
   - `lib/core/theme/app_theme.dart`: ThemeData for Dark OLED (`#121318`) default mode and Light mode (`#F4F1DE`).
2. Interactive Reusable Component:
   - `lib/presentation/widgets/custom_button.dart`: Reusable button featuring 0.96x tap scale micro-interaction (`AnimatedScale`), `HapticFeedback.lightImpact()`, variants (primary, secondary, outline, ghost, danger), loading spinner, leading/trailing icon support.
3. Core Screens & Navigation Hub:
   - `lib/presentation/screens/splash/splash_screen.dart`: Logo pulse/fade animation, async session resolution (`AuthProvider.checkSession()`), SharedPreferences check for `onboarding_completed`, 3-way route resolution (`/main`, `/onboarding`, `/login`).
   - `lib/presentation/screens/onboarding/onboarding_screen.dart`: 3-slide visual storytelling walkthrough, PageView, pill-shaped dynamic indicators, "Lewati" skip button, "Lanjut" / "Mulai Jelajah" CTA, and `onboarding_completed = true` persistence.
   - `lib/presentation/screens/auth/login_screen.dart`: Offline authentication form, show/hide password toggle, real-time validation via `Validator`, `AuthProvider.login()` submission, loading state, error banner, and link to Register.
   - `lib/presentation/screens/auth/register_screen.dart`: Offline registration form with name, email, password, confirm password, duplicate email rejection with exact error message `"Email ini telah terdaftar di perangkat ini"`, `AuthProvider.register()` submission, auto-login upon creation, and link to Login.
   - `lib/presentation/navigation/main_navigation_bar.dart`: Floating curved glassmorphic bottom bar (`radius 24`, `blur 15x15`, `opacity 0.85`, `#E07A5F` active tint) and `IndexedStack` state preservation across 4 destinations (Home, Search, Favorites, Profile).
   - `lib/presentation/screens/profile/profile_screen.dart`: User info from `AuthProvider.currentUser`, statistics cards (catalog count: 35, favorited count: reactive from `FavoriteProvider.favoriteFoodIds.length`), aesthetic logout button with confirmation dialog ("Keluar dari Nusa Food?", "Apakah Anda yakin ingin keluar?", "Batal", "Keluar") executing `AuthProvider.logout()`, `FavoriteProvider.clear()`, and navigating to `/login`.
   - `lib/logic/search_provider.dart`: Multi-criteria culinary search provider with 300ms debounce timer and suggestion chips.
   - Initial screen skeletons for compilation: `lib/presentation/screens/home/home_screen.dart`, `search_screen.dart`, `favorites_screen.dart`, `food_detail_screen.dart`.
   - `lib/main.dart`: Root widget configuration with `MultiProvider` registering `AuthProvider`, `FoodProvider` (calling `loadFoods()`), `FavoriteProvider`, and `SearchProvider`. Route table (`/splash`, `/onboarding`, `/login`, `/register`, `/main`, `/home`, `/detail`). Default Dark OLED theme (`#121318`).
4. Automated Widget Tests:
   - `test/widget/custom_button_test.dart`: Tap scale micro-interaction and loading states.
   - `test/widget/splash_routing_test.dart`: Session auto-routing.
   - `test/widget/onboarding_screen_test.dart`: 3-slide walkthrough, skip, and completion.
   - `test/widget/login_screen_test.dart`: Form validation, toggle password, offline auth.
5. Verification:
   - Run `flutter analyze` and ensure 0 issues.
   - Run `flutter test` and ensure all tests (existing 165 + new widget tests) pass with exit code 0.

## Write Ownership
You exclusively own:
- `workspace/2026-11-10_nusa-food/app/lib/core/constants/`
- `workspace/2026-11-10_nusa-food/app/lib/core/theme/`
- `workspace/2026-11-10_nusa-food/app/lib/presentation/`
- `workspace/2026-11-10_nusa-food/app/lib/logic/search_provider.dart`
- `workspace/2026-11-10_nusa-food/app/lib/main.dart`
- `workspace/2026-11-10_nusa-food/app/test/widget/`

## Mandatory Integrity Warning
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Explorer 1 Specifications: .agents/teamwork/explorer_m3_1/analysis.md
- Explorer 2 Specifications: .agents/teamwork/explorer_m3_2/analysis.md
- Explorer 3 Specifications: .agents/teamwork/explorer_m3_3/analysis.md
- App Workspace: workspace/2026-11-10_nusa-food/app

## Outputs
- Changes Log: .agents/teamwork/worker_m3/changes.md
- Handoff Report: .agents/teamwork/worker_m3/handoff.md


## 2026-11-10T06:47:59Z
You are worker_m3. Your state folder is: .agents/teamwork/worker_m3/

MANDATORY FIRST STEP:
Read ORIGINAL_REQUEST.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
Also read PROJECT.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
Also read DISPATCH.md in your state folder:
.agents/teamwork/worker_m3/DISPATCH.md
Also read the comprehensive technical specifications formulated by the 3 Explorers:
- .agents/teamwork/explorer_m3_1/analysis.md (Design Tokens, Palette, Typography, AppTheme, CustomButton)
- .agents/teamwork/explorer_m3_2/analysis.md (Splash, Onboarding, Login, Register)
- .agents/teamwork/explorer_m3_3/analysis.md (Main Navigation Bar, Profile Screen, main.dart, SearchProvider, Skeletons, Widget Tests)

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.
