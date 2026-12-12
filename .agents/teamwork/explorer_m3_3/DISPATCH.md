# Task Assignment: explorer_m3_3

## Milestone
Milestone 3: Core UI Screens, Design Tokens & Navigation Hub

## Objective
Technical exploration and specification of Main Navigation Hub, Glassmorphic Bottom Bar, Profile Screen, App Entrypoint, and Widget Testing Strategy:
1. Review `workspace/2026-11-10_nusa-food/map-blueprint.html`, `gdd.html`, and `execution-plan.md` for navigation layout and app shell structure.
2. Detail the exact design and implementation specifications for:
   - `lib/presentation/navigation/main_navigation_bar.dart`: Floating bottom navigation bar with rounded corners (`BorderRadius.circular(24)`), `BackdropFilter` blur effect (`ImageFilter.blur(sigmaX: 15, sigmaY: 15)`), 4 destinations (Home, Search, Favorites, Profile). Custom icon states (selected vs unselected tint with Terracotta `#E07A5F`), index switching without losing scroll state (`IndexedStack` or `PageView`).
   - `lib/presentation/screens/profile/profile_screen.dart`: Display active user name and email from `AuthProvider.currentUser`, user statistics cards (total traditional culinary catalog count: 35, favorited count: reactive from `FavoriteProvider.favoriteFoodIds.length`), aesthetic logout button triggering confirmation modal dialog ("Keluar dari Nusa Food?", "Apakah Anda yakin ingin keluar?", "Batal", "Keluar"), executing `AuthProvider.logout()` and navigating to `/login`.
   - `lib/main.dart`: Root widget configuration with `MultiProvider` registering `AuthProvider`, `FoodProvider`, `FavoriteProvider`, and `SearchProvider`. Route table definitions (`/splash`, `/onboarding`, `/login`, `/register`, `/main`, `/detail`). Dark OLED theme by default.
   - Widget test harness design: outline widget test scenarios in `test/widget/splash_routing_test.dart`, `test/widget/login_screen_test.dart`, and `test/widget/onboarding_screen_test.dart`.
3. Formulate implementation recommendations and code skeletons with zero compilation or lint errors.
4. Deliver report in `.agents/teamwork/explorer_m3_3/analysis.md` and handoff in `.agents/teamwork/explorer_m3_3/handoff.md`.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Map Blueprint: workspace/2026-11-10_nusa-food/map-blueprint.html
- GDD / PRD: workspace/2026-11-10_nusa-food/gdd.html
- App Workspace: workspace/2026-11-10_nusa-food/app
