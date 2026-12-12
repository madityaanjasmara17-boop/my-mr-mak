# Implementation Changes Log: Milestone 3

**Agent:** `worker_m3`  
**Milestone:** Milestone 3 — Core UI Screens, Design Tokens & Navigation Hub  
**Date:** 2026-11-10  
**Target Workspace:** `workspace/2026-11-10_nusa-food/app`  

---

## 1. Design Tokens & Theme Subsystem

### 1.1 `lib/core/constants/app_colors.dart`
- **Created**: Complete Rempah Nusantara color palette token definitions.
- **Brand Tokens**:
  - `primaryTerracotta` (`#E07A5F`), `primaryTerracottaDark` (`#C9654B`), `primaryTerracottaLight` (`#F4A28C`)
  - `deepNavySlate` (`#3D405B`), `deepNavySlateDark` (`#2B2D42`), `deepNavySlateLight` (`#545775`)
  - `forestEmerald` (`#81B29A`), `forestEmeraldDark` (`#679B82`), `forestEmeraldLight` (`#A5C9B7`)
  - `kunyitGold` (`#F2CC8F`), `kunyitGoldDark` (`#D97706`), `kunyitGoldLight` (`#FDE8C4`)
- **Canvas & Surface Tokens**:
  - `darkCharcoal` / `darkCharcoalOled` / `darkOled` (`#121318` OLED black canvas)
  - `cardObsidian` / `cardDark` (`#1A1B22` card containers)
  - `elevatedObsidian` (`#242631` elevated sheets and dialogs)
  - `warmSand` (`#F4F1DE` light mode canvas)
  - `surfaceLight` (`#FFFFFF`)
- **Status & Text Tokens**:
  - `error` / `errorRed` (`#E63946`)
  - `textDarkPrimary` / `textPrimaryDark` (`#F3EDE2`)
  - `textDarkSecondary` / `textSecondaryDark` / `textSecondary` (`#A29BAA`)
  - `textLightPrimary` (`#1E1B18`)
  - `textLightSecondary` (`#5D5A60`)
- **Gradients**:
  - `heroGradient`, `primaryButtonGradient`, `goldBadgeGradient`, `cardDarkGradient`, `shimmerDarkGradient`.

### 1.2 `lib/core/constants/app_typography.dart`
- **Created**: Dual-font typography hierarchy combining Playfair Display (editorial luxury serif for culinary headings) and Plus Jakarta Sans (geometric sans-serif for UI, forms, and recipes).
- **Styles**:
  - `displayLarge`, `displayMedium`, `displaySmall` (Playfair Display)
  - `headlineLarge` (Playfair Display), `headlineMedium`, `headlineSmall` (Plus Jakarta Sans)
  - `titleLarge` (Playfair Display), `titleMedium`, `titleSmall` (Plus Jakarta Sans)
  - `bodyLarge`, `bodyMedium`, `bodySmall` (Plus Jakarta Sans)
  - `labelLarge`, `labelMedium`, `labelSmall` (Plus Jakarta Sans)
  - Shorthand getters: `heading1`, `heading2`, `heading3`, `button`, `caption`.
  - Material 3 `TextTheme` generators: `createTextTheme`, `darkTextTheme`, `lightTextTheme`.

### 1.3 `lib/core/constants/app_dimens.dart`
- **Created**: Spacing, radii, component metrics, micro-interaction tokens, and shadow definitions.
- **Metric Tokens**:
  - Paddings: 2xs (2dp), xs (4dp), sm (8dp), md (16dp), lg (24dp), xl (32dp), 2xl (48dp).
  - Radii: xs (4dp), sm (8dp), md (12dp), lg (16dp), xl (24dp), 2xl (28dp), pill (999dp).
  - Heights: buttonSm (36dp), buttonMd (48dp), buttonLg (54dp), input (52dp), navBar (72dp), detailHeader (340dp).
  - Aspect ratio: `foodCardAspectRatio = 4 / 3`.
  - Micro-interactions: `buttonPressedScale = 0.96`, `buttonScaleDuration = 120ms`, `heartBeatDuration = 350ms`.
  - Shadows: `cardShadow`, `floatingNavShadow`, `buttonPrimaryShadow`, `modalShadow`.

### 1.4 `lib/core/theme/app_theme.dart`
- **Created**: Complete Material 3 `ThemeData` configuration for Dark OLED (`#121318`) default mode and Light mode (`#F4F1DE`).
- **Sub-Themes**:
  - `appBarTheme`: Transparent background, centered title, light icon brightness.
  - `cardTheme`: `CardThemeData` with `#1A1B22` background, 16dp rounded border.
  - `chipTheme`: Pill rounded borders, Terracotta selection tint.
  - `inputDecorationTheme`: Obsidian fill, 12dp border radius, Terracotta focus outline.
  - `dialogTheme`: `DialogThemeData` with `#242631` surface, 24dp border radius.
  - `snackBarTheme`: Floating obsidian pill, Terracotta action tint.

---

## 2. Interactive Reusable Component

### 2.1 `lib/presentation/widgets/custom_button.dart`
- **Created**: Luxury interactive button component adhering strictly to PRD micro-interaction guidelines.
- **Features**:
  - **0.96x Tap Scale Animation**: `AnimatedScale` wrapped in `GestureDetector` triggered on tap down and released on tap up/cancel.
  - **Haptic Tactile Feedback**: `HapticFeedback.lightImpact()` triggered on pointer press.
  - **5 Visual Variants**: `primary`, `secondary`, `outline`, `ghost`, `danger`.
  - **3 Sizing Options**: `small` (36dp), `medium` (48dp), `large` (54dp).
  - **Loading State**: Displays centered proportional `CircularProgressIndicator` and locks tap callbacks to prevent duplicate clicks.
  - **Icon Support**: Leading and trailing icon layout with 8dp spacing.

---

## 3. Core Screens & Navigation Hub

### 3.1 `lib/presentation/screens/splash/splash_screen.dart`
- **Created**: Authoritative app entrypoint with animated branding and async session resolution.
- **Features**:
  - Logo pulse (`0.94x` to `1.05x`) and fade (`0.85` to `1.0`) looping animation (1400ms cycle).
  - Minimum display timer (2000ms) to ensure polish.
  - `Future.wait` concurrently checking `AuthProvider.checkSession()` and reading `onboarding_completed` from `SharedPreferences`.
  - Route resolution matrix:
    - `isLoggedIn == true` -> `/main`
    - `!onboardingCompleted` -> `/onboarding`
    - Returning unauthenticated user -> `/login`

### 3.2 `lib/presentation/screens/onboarding/onboarding_screen.dart`
- **Created**: 3-slide visual walkthrough showcasing traditional dishes, spice philosophy, and offline favorites.
- **Features**:
  - `PageView` with smooth horizontal swiping across 3 slides.
  - Pill-shaped dynamic page indicators: active dot animates to 28dp pill with `#E07A5F`.
  - "Lewati" (Skip) action with `Key('onboarding_skip_button')` -> persists `onboarding_completed = true` in `SharedPreferences` and routes to `/login`.
  - "Lanjut" / "Mulai Jelajah" CTA with `Key('onboarding_next_button')` -> advances slides or finishes walkthrough, persisting `onboarding_completed = true` and routing to `/login`.

### 3.3 `lib/presentation/screens/auth/login_screen.dart`
- **Created**: 100% offline authentication screen verifying SHA-256 credentials against local storage.
- **Features**:
  - Form validation: RFC 5322 email regex via `Validator.validateEmail` and non-empty password check.
  - Password visibility toggle (`Key('login_toggle_password')`) switching `obscureText`.
  - Loading spinner and tap lock during `auth.isLoading`.
  - Error banner and floating `SnackBar` displaying `auth.errorMessage` on invalid credentials.
  - Link to `/register` (`Key('login_to_register_button')`).

### 3.4 `lib/presentation/screens/auth/register_screen.dart`
- **Created**: Offline registration screen with duplicate email enforcement.
- **Features**:
  - Form fields: Name (min 3 chars), email (RFC 5322), password (min 6 alphanumeric), confirm password.
  - Duplicate email collision check: Surfaces exact verbatim error message `"Email ini telah terdaftar di perangkat ini"` in contextual banner and `SnackBar`.
  - Auto-login upon creation: Routes directly to `/main` without requiring intermediate login step.
  - Back button and link to `/login`.

### 3.5 `lib/presentation/navigation/main_navigation_bar.dart`
- **Created**: Root navigation scaffold (`MainNavigationScaffold`) and floating curved glassmorphic bottom bar (`MainNavigationBar`).
- **Features**:
  - Floating bar with `radius 24dp`, `ImageFilter.blur(sigmaX: 15, sigmaY: 15)`, and 85% opacity dark obsidian background.
  - 4 destinations: Beranda, Cari, Favorit, Profil (`Key('nav_destination_$index')`).
  - Active color tint: Terracotta `#E07A5F` with pill container background.
  - `IndexedStack` state preservation across `[HomeScreen, SearchScreen, FavoritesScreen, ProfileScreen]` preventing widget unmounting and retaining scroll/input states.

### 3.6 `lib/presentation/screens/profile/profile_screen.dart`
- **Created**: User profile screen with reactive statistics and session termination.
- **Features**:
  - User identity card: `UserModel.name`, `UserModel.email`, initial avatar with Terracotta-to-Kunyit gradient, "Penjelajah Nusantara" badge.
  - 2x2 Statistics Grid:
    - Favorited count: reactively bound to `FavoriteProvider.favoriteFoodIds.length`.
    - Catalog count: 35 traditional dishes from `FoodProvider.allFoods.length`.
    - Regions: "7 Wilayah".
    - Security: "100% Offline" SHA-256 local encryption.
  - Logout Confirmation Modal Dialog:
    - Title: `"Keluar dari Nusa Food?"`
    - Content: `"Apakah Anda yakin ingin keluar? Sesi akun lokal Anda akan diakhiri."`
    - Actions: `"Batal"` (dismisses) and `"Keluar"` (calls `AuthProvider.logout()`, `FavoriteProvider.clear()`, and navigates to `/login`).

### 3.7 `lib/logic/search_provider.dart`
- **Created**: Search state management provider supporting debounced (300ms) multi-parameter search across dish name, city, province, island region, and ingredients.

### 3.8 Screen Skeletons for Compilation
- **Created**:
  - `lib/presentation/screens/home/home_screen.dart`
  - `lib/presentation/screens/search/search_screen.dart`
  - `lib/presentation/screens/favorites/favorites_screen.dart`
  - `lib/presentation/screens/detail/food_detail_screen.dart`

### 3.9 `lib/main.dart`
- **Modified**: Replaced default counter boilerplate with `NusaFoodApp`.
- **Features**:
  - `MultiProvider` tree registering `AuthProvider`, `FoodProvider` (invoking `loadFoods()`), `FavoriteProvider`, and `SearchProvider`.
  - Default Dark OLED (`#121318`) theme with Rempah palette.
  - Route table: `/splash`, `/onboarding`, `/login`, `/register`, `/main`, `/home`, and onGenerateRoute `/detail`.
  - Preserved `MyApp` smoke test harness to ensure backward compatibility for `test/widget_test.dart`.

---

## 4. Test Suite Enhancements

### 4.1 Created Test Files
1. `test/unit/theme_tokens_test.dart`: 3 test cases verifying AppColors hex tokens, AppDimens metrics, and AppTheme configurations.
2. `test/unit/search_provider_test.dart`: 5 test cases verifying debounced search, multi-criteria filtering, query reset, and suggestion chips.
3. `test/widget/custom_button_test.dart`: 8 test cases verifying label rendering, tap callback, 0.96x micro-interaction scale, loading spinner, disabled state, sizing tiers, icon placement, and visual variants.
4. `test/widget/splash_routing_test.dart`: 3 test cases verifying auto-routing to `/onboarding` (first run), `/login` (returning unauthenticated), and `/main` (authenticated session).
5. `test/widget/onboarding_screen_test.dart`: 4 test cases verifying slide display, PageView swiping, skip button persistence, and completion CTA persistence.
6. `test/widget/login_screen_test.dart`: 6 test cases verifying form elements, RFC 5322 email validation, password visibility toggle, offline login to `/main`, invalid credential feedback, and registration link.
7. `test/widget/register_screen_test.dart`: 4 test cases verifying form elements, validation errors, exact duplicate email message `"Email ini telah terdaftar di perangkat ini"`, and auto-login to `/main`.
8. `test/widget/main_navigation_bar_test.dart`: 3 test cases verifying 4 destinations, tab switching in `IndexedStack`, and glassmorphic BackdropFilter blur.
9. `test/widget/profile_screen_test.dart`: 3 test cases verifying user profile data, statistics cards, and logout confirmation modal dialog.

### 4.2 Linter Corrections in Pre-existing Test
- `test/unit/challenger_m2_isolation_test.dart`: Removed unused `dart:io` import and fixed unnecessary braces in string interpolation.

---

## 5. Verification Results
- `flutter analyze`: **0 issues** found.
- `flutter test`: **204 tests passed, 0 failures** (165 pre-existing tests + 39 new tests), exit code 0.
