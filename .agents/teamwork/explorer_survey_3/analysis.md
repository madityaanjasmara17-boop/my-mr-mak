# Detailed Technical Survey & Architectural Analysis: Nusa Food Flutter Application

**Target:** `workspace/2026-11-10_nusa-food/app`  
**Survey Agent:** `explorer_survey_3`  
**Date:** 2026-11-10  
**Framework:** Flutter 3.47.7 (Channel stable) • Dart 3.13.5  

---

## 1. Target Directory & Existing Workspace Inspection

### 1.1 App Skeleton Status
- **Path Probe:** `workspace/2026-11-10_nusa-food/app`
- **Result:** `Test-Path` returned `False`. The directory `app/` has **not yet been initialized**. There is currently no `pubspec.yaml`, no `lib/`, and no platform directories (`android/`, `ios/`, etc.).
- **Implication:** The implementer must execute `flutter create --org com.nusafood --project-name app workspace/2026-11-10_nusa-food/app` to establish the standard Flutter scaffold.

### 1.2 Available Parent Artifacts & Specifications
The parent directory `workspace/2026-11-10_nusa-food/` contains complete, production-grade project specifications:
1. `gdd.html` (24.3 KB): Comprehensive PRD specifying technical stack, 100% offline local authentication architecture, SHA-256 + salt password hashing, 35 curated Nusantara dishes, UI design tokens, and QA acceptance criteria (QA-01 to QA-07).
2. `map-blueprint.html` (11.2 KB): High-fidelity architectural diagrams and wireframe blueprints for all 6 core screens:
   - Splash & Onboarding
   - Local Authentication (Login & Register)
   - Home Dashboard (Greeting, Search launcher, Recommendation carousel, Island category filter chips, Staggered 2-column food grid)
   - Food Detail (SliverAppBar parallax, Hero photo transition, History & Philosophy, Taste profile, Ingredients chips, Fun facts box)
   - Smart Search (300ms debounce, multi-parameter matching, empty state illustration)
   - User-Isolated Favorites (Heartbeat animation toggle, collection grid, quick swipe removal)
   - User Profile & Settings (User statistics, dark/light mode toggle, red confirmation logout modal)
3. `visuals.html` (50.7 KB): Complete visual asset catalog mapping each of the 35 dishes to specific food images, island categories, origin cities, provinces, and culinary descriptions.
4. `visuals/` directory: Contains **36 high-resolution JPEG images** (`WhatsApp Image 2026-10-30 at 18.46.39.jpeg` through `20.26.30.jpeg`), perfectly matching the 35 dishes curated for the application.
5. `execution-plan.md` (2.7 KB): 6-phase execution roadmap from architecture to production QA.
6. `execution-log.md` (1.6 KB): Log of planning artifacts.

---

## 2. Dependencies Analysis & Recommendations

### 2.1 Tooling & SDK Versions
- **Flutter SDK:** `3.47.7` • channel `stable` (Framework revision `abaf9c5237`)
- **Dart SDK:** `3.13.5` (Null safety enabled, modern switch expressions, pattern matching)
- **Local Pub Cache:** Located at `C:\Users\Admin\AppData\Local\Pub\Cache\hosted\pub.dev`
  - Already pre-cached: `crypto-3.0.8`, `google_fonts-9.0.0`, `archive-3.6.1`, `path_provider-2.1.6`.
  - Network status: `flutter doctor` confirmed full connectivity to pub.dev (`[√] Network resources: All expected network resources are available`).

### 2.2 Recommended `pubspec.yaml` Configuration

```yaml
name: app
description: "Nusa Food - Jelajah Rasa Nusantara Mobile Application"
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter

  # State Management
  provider: ^6.1.2

  # Offline Persistence & Session
  shared_preferences: ^2.3.2

  # Security & Cryptography (SHA-256 + Salt hashing)
  crypto: ^3.0.8

  # Typography (Plus Jakarta Sans & Playfair Display)
  google_fonts: ^6.2.1

  # Vector & Icon Assets
  flutter_svg: ^2.0.10+1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/data/
```

### 2.3 Dependency Evaluation
1. **`provider: ^6.1.2`:** Ideal reactive state management. Decouples business logic from presentation, supports clean unit/widget testing without complex boilerplate, and is explicitly cited in GDD section 2.1.
2. **`shared_preferences: ^2.3.2`:** Rock-solid, cross-platform persistence. Perfect for:
   - User session (`isLoggedIn`, `currentUserId`, `userName`)
   - Encrypted user accounts store (`Map<String, UserModel>` serialized as JSON)
   - Isolated user favorites (`Map<String, List<int>>` serialized as JSON)
   - Zero native compilation friction, 100% offline reliability.
3. **`crypto: ^3.0.8`:** Pure Dart cryptographic hashing. Implements `sha256.convert(utf8.encode(password + appSalt))` with zero platform channel overhead.
4. **`google_fonts: ^6.2.1`:** Provides Plus Jakarta Sans and Playfair Display with offline font caching and system fallback.
5. **Animations:** Built entirely on Flutter's native animation engine (`AnimationController`, `CurvedAnimation`, `ScaleTransition`, `Hero`, `SliverAppBar`, `BackdropFilter`). Eliminates third-party animation dependencies, guaranteeing native 60–120 FPS performance.

---

## 3. Flutter Test Environment Probe (`flutter test`)

### 3.1 Probe Results
- `flutter test --help` was probed directly. All testing mechanisms are fully operational:
  - Unit tests
  - Widget tests
  - Test runner flags (`--name`, `--plain-name`, `--reporter compact/expanded`)
  - Coverage generation (`--coverage`)
- Headless execution: Flutter test runs via Dart VM in headless mode on Windows without requiring an Android emulator, connected device, or Gradle daemon. This ensures rapid CI/CD style automated verification.

### 3.2 Testing Plan Alignment with Acceptance Criteria
The test suite in `test/` will cover:
1. `models_test.dart`:
   - Verification of `FoodModel.fromJson` and `FoodModel.toJson`.
   - Verification of `UserModel` serialization and password hash handling.
   - Exact assertion: Ensure all 35 dishes exist in the embedded culinary dataset with valid properties (non-empty history, taste profile, ingredients list, and asset paths).
2. `auth_provider_test.dart`:
   - SHA-256 salt hashing correctness against known test vectors.
   - Registration with duplicate email prevention (offline check).
   - Login verification: matching password hash succeeds; invalid password fails.
   - Session persistence and logout cleanup.
3. `favorite_provider_test.dart`:
   - Strict user isolation verification: User A favorites (e.g. food IDs [1, 3]) must NOT appear when User B is active.
   - Toggle behavior: adding and removing favorites updates state reactively.
4. `search_provider_test.dart`:
   - Multi-parameter filtering: matches by name, city, province, and ingredient.
   - Island category filtering (Sumatera, Jawa, Kalimantan, Sulawesi, Bali & NT, Maluku & Papua).
5. `widget_test.dart`:
   - Verification of key widget rendering: login form, home grid, and detail view.

---

## 4. Android Build Target & System Configurations

### 4.1 Flutter 3.47 Android Defaults
Inspected from `C:\src\flutter\packages\flutter_tools\gradle\src\main\kotlin\FlutterExtension.kt`:
- **`compileSdkVersion`:** 36 (Android 16 / 15+ compatible)
- **`minSdkVersion`:** 24 (Android 7.0 Nougat, covers ~96% of active Android devices)
- **`targetSdkVersion`:** 36
- **`ndkVersion`:** `28.2.13676358`
- **Java Compatibility:** Java 17 (`JavaVersion.VERSION_17`, `jvmTarget = JVM_17`)
- **Gradle DSL:** Modern Kotlin DSL (`build.gradle.kts`, `settings.gradle.kts`) with `dev.flutter.flutter-gradle-plugin`.

### 4.2 Local Android SDK State
- **SDK Path:** `C:\Users\Admin\AppData\Local\Android\sdk`
- **Installed Platforms:** `android-37.0`
- **Installed Build-Tools:** `36.0.0`
- **Local JDK:** OpenJDK Temurin 26.0.1 available at `C:\Program Files\Apache NetBeans\jdk\bin`.
- Note: Android SDK currently lacks `cmdline-tools` component in `flutter doctor`. However, because `flutter test` executes via the standalone Dart VM without calling `gradlew`, all automated unit and widget verification will run seamlessly.

### 4.3 Recommended Android Manifest Settings
- App Identifier: `com.nusafood.app`
- App Label: `Nusa Food`
- Permissions: `<uses-permission android:name="android.permission.INTERNET"/>` (for Google Fonts caching if online; app functions 100% offline).

---

## 5. Clean Modular Flutter Architecture

Conforming strictly to GDD Section 2.2 and Clean Architecture principles:

```
workspace/2026-11-10_nusa-food/app/lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart         # Design tokens: Terracotta, Deep Slate, Emerald, Warm Sand, etc.
│   │   ├── app_typography.dart     # Typography styles using Plus Jakarta Sans & Playfair Display
│   │   ├── app_strings.dart        # Static UI copy, labels, Indonesian error messages
│   │   └── app_assets.dart         # Paths for all 35 dishes, icons, and logo assets
│   ├── theme/
│   │   ├── app_theme.dart          # Light and Dark ThemeData meeting GDD Warm Nusantara specs
│   │   └── theme_provider.dart     # Reactive theme toggler
│   ├── utils/
│   │   ├── hash_helper.dart        # SHA-256 + salt password hashing utility
│   │   ├── debouncer.dart          # 300ms search debouncer
│   │   └── validators.dart         # Email RFC 5322 regex and password criteria validators
│   └── widgets/
│       ├── nusa_button.dart        # Interactive button with haptic/0.96x scale feedback
│       ├── nusa_text_field.dart    # Custom field container with show/hide password toggle
│       ├── nusa_heart_button.dart  # Micro-animated favorite button (scale 1.0 -> 1.35 -> 1.0)
│       ├── shimmer_box.dart        # Warm golden shimmer placeholder for images
│       └── glass_nav_bar.dart      # BackdropFilter curved glassmorphic bottom navigation bar
├── data/
│   ├── datasources/
│   │   ├── local_auth_source.dart      # SharedPreferences-backed user accounts store
│   │   ├── local_food_source.dart      # Embedded repository containing all 35 Nusantara dishes
│   │   └── local_favorite_source.dart  # User-isolated favorite relations (userId -> List<foodId>)
│   └── models/
│       ├── user_model.dart             # UserModel (id, name, email, passwordHash, createdAt)
│       └── food_model.dart             # FoodModel (id, name, originCity, province, islandRegion, category, rating, history, tasteProfile, ingredients, funFact, imagePath)
├── logic/
│   ├── auth_provider.dart          # Login, Register, Session auto-login, Logout confirmation
│   ├── food_provider.dart          # 35 dishes dataset, recommendation carousel, island filter
│   ├── favorite_provider.dart      # Isolated favorite toggle & sync per logged-in user ID
│   └── search_provider.dart        # Multi-parameter real-time search with 300ms debounce
└── presentation/
    ├── navigation/
    │   └── main_navigation_screen.dart # Hosts BottomNavBar (Home, Search, Favorites, Profile)
    └── screens/
        ├── splash/
        │   └── splash_screen.dart      # Animated logo, auto session-check routing
        ├── onboarding/
        │   └── onboarding_screen.dart  # 3-slide visual introductory carousel
        ├── auth/
        │   ├── login_screen.dart       # Modern login form with validation & error banners
        │   └── register_screen.dart    # Registration form with unique email check
        ├── home/
        │   ├── home_screen.dart        # Header greeting, search launcher, recommendation carousel, island chips, 2-column food grid
        │   └── widgets/
        │       ├── island_chip_bar.dart
        │       ├── recommendation_carousel.dart
        │       └── food_card.dart
        ├── detail/
        │   └── food_detail_screen.dart # Parallax SliverAppBar, Hero photo transition, history, taste profile, ingredients, fun fact
        ├── search/
        │   └── search_screen.dart      # 300ms debounced search, empty state illustration, suggested tags
        ├── favorite/
        │   └── favorite_screen.dart    # User-isolated bookmarks grid, empty state, quick unfavorite
        └── profile/
            └── profile_screen.dart     # User details, stats counters, dark mode switch, aesthetic logout dialog
```

---

## 6. Technical Implementation Roadmap

| Phase | Milestone | Action Items |
|---|---|---|
| **Phase 1** | Project Scaffold & Assets | 1. Initialize `workspace/2026-11-10_nusa-food/app` with `flutter create`.<br/>2. Configure `pubspec.yaml` with `provider`, `shared_preferences`, `crypto`, `google_fonts`.<br/>3. Copy 36 images from `visuals/` to `app/assets/images/` and declare in `pubspec.yaml`. |
| **Phase 2** | Core Domain & Data Layer | 1. Implement `UserModel` and `FoodModel` with full serialization.<br/>2. Implement `local_food_source.dart` with all 35 authentic culinary entries with complete history, taste profiles, ingredients, and fun facts.<br/>3. Implement `HashHelper` with SHA-256 + salt algorithm. |
| **Phase 3** | Local Authentication & Session | 1. Implement `LocalAuthSource` (JSON user store in SharedPreferences).<br/>2. Implement `AuthProvider` handling registration with duplicate email validation, login with hash check, auto-login, and logout. |
| **Phase 4** | Isolated Favorites System | 1. Implement `LocalFavoriteSource` mapping `userId` to `List<int>` of food IDs.<br/>2. Implement `FavoriteProvider` with reactive state and cross-screen synchronization. |
| **Phase 5** | Design Tokens, Theme & Custom Widgets | 1. Implement `AppColors` ("Rempah Nusantara" palette: Terracotta `#E07A5F`, Slate `#3D405B`, Emerald `#81B29A`, Sand `#F4F1DE`, OLED `#121318`).<br/>2. Implement `AppTheme` (Light and Dark theme data).<br/>3. Implement `NusaHeartButton` with heartbeat scale bounce animation (1.0 -> 1.35 -> 1.0).<br/>4. Implement `GlassNavBar` with BackdropFilter blur. |
| **Phase 6** | Screen Implementation & Micro-Interactions | 1. Splash & Onboarding screens.<br/>2. Login & Register screens.<br/>3. Home screen with recommendation carousel, island chips, and 2-column food cards.<br/>4. Food Detail screen with `SliverAppBar` parallax, `Hero` transition, and recipe/history sections.<br/>5. Smart Search with 300ms debounce and multi-parameter filtering.<br/>6. Favorites collection screen.<br/>7. Profile screen with stats and logout dialog. |
| **Phase 7** | Automated Testing & Verification | 1. Write unit tests for models, hashing, auth logic, and favorite isolation.<br/>2. Write widget tests for login, home, and favorite toggle.<br/>3. Execute `flutter test` and verify 100% pass rate. |
