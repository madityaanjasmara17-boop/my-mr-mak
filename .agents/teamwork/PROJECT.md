# Project: Nusa Food Flutter Mobile App

## Architecture
The application follows Flutter Clean Architecture with Provider state management, strict offline persistence, and zero external cloud dependencies (No Firebase).

```
workspace/2026-11-10_nusa-food/app/
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart        # Rempah Nusantara palette tokens
│   │   │   ├── app_typography.dart    # Plus Jakarta Sans & Playfair Display scale
│   │   │   └── app_dimens.dart        # Spacing, radius, shadow tokens
│   │   ├── theme/
│   │   │   └── app_theme.dart         # Dark OLED (#121318) and Light (#F4F1DE) theme definitions
│   │   └── utils/
│   │       ├── crypto_utils.dart      # SHA-256 + salt password hashing
│   │       └── validator.dart         # RFC 5322 email & password strength validation
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── local_auth_source.dart      # Local offline user accounts & password storage
│   │   │   ├── local_food_source.dart      # JSON parser for 35 curated Nusantara dishes
│   │   │   └── local_favorite_source.dart  # Isolated per-user favorite storage
│   │   └── models/
│   │       ├── user_model.dart             # UserModel (id, name, email, passwordHash)
│   │       ├── food_model.dart             # FoodModel (id, name, origin, island, category, history, taste, ingredients, recipe, image)
│   │       └── auth_session_model.dart     # Session state model
│   ├── logic/
│   │   ├── auth_provider.dart              # Offline login, register, session hydration, logout
│   │   ├── food_provider.dart              # Food dataset, island filtering, recommendations
│   │   ├── favorite_provider.dart          # Per-user isolated favorites toggle & sync
│   │   └── search_provider.dart            # 300ms debounced multi-criteria search
│   ├── presentation/
│   │   ├── navigation/
│   │   │   └── main_navigation_bar.dart    # Curved glassmorphism floating bottom bar
│   │   ├── screens/
│   │   │   ├── splash/
│   │   │   │   └── splash_screen.dart      # Logo animation & session-based routing
│   │   │   ├── onboarding/
│   │   │   │   └── onboarding_screen.dart  # 3-slide visual onboarding walkthrough
│   │   │   ├── auth/
│   │   │   │   ├── login_screen.dart       # Offline login form
│   │   │   │   └── register_screen.dart    # Offline register form with email duplicate check
│   │   │   ├── home/
│   │   │   │   ├── home_screen.dart        # Greeting, carousel, island chips, food grid
│   │   │   │   └── widgets/                # Carousel item, food card, island chip
│   │   │   ├── detail/
│   │   │   │   ├── food_detail_screen.dart # SliverAppBar parallax, hero photo, recipe, history
│   │   │   │   └── widgets/                # Heart-beat button, recipe step card, spice chips
│   │   │   ├── search/
│   │   │   │   └── search_screen.dart      # Real-time search with empty suggestion chips
│   │   │   ├── favorites/
│   │   │   │   └── favorites_screen.dart   # Isolated user favorites grid & undo snackbar
│   │   │   └── profile/
│   │   │       └── profile_screen.dart     # User stats & logout confirmation dialog
│   │   └── widgets/
│   │       ├── custom_button.dart          # 0.96x tap scale micro-interaction button
│   │       └── empty_state_view.dart       # Aesthetic empty bowl placeholder
│   └── main.dart                           # App entry point, MultiProvider registration
├── assets/
│   ├── data/
│   │   └── foods.json                      # 35 authentic Nusantara dishes metadata
│   └── images/                             # 36 high-resolution JPEG culinary photos
├── test/
│   ├── unit/
│   │   ├── crypto_utils_test.dart          # SHA-256 + salt verification
│   │   ├── local_auth_test.dart            # Offline registration, email uniqueness & login
│   │   ├── favorite_isolation_test.dart    # Per-user favorite isolation verification
│   │   └── food_model_test.dart            # 35 dishes JSON parsing & schema completeness
│   └── widget/
│       ├── splash_routing_test.dart        # Session routing verification
│       ├── island_filter_test.dart         # Category filtering responsiveness
│       └── heart_beat_animation_test.dart  # Micro-interaction verification
└── pubspec.yaml                            # Dependencies: provider, shared_preferences, crypto, google_fonts
```

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Flutter Scaffold & Assets Setup | Initialize Flutter app, pubspec.yaml with provider, shared_preferences, crypto, google_fonts, assets/images/ copying | M1 | Survey |
| 2 | Data Models & Serialization | FoodModel, UserModel, AuthSessionModel, FavoriteModel with complete JSON serialization/deserialization | M1 | Survey |
| 3 | Static 35 Dishes Dataset | Complete 35 traditional dishes in assets/data/foods.json with history, taste profile, ingredients, recipes, and image asset mapping | M1 | Survey |
| 4 | Offline SHA-256 Cryptography | SHA-256 + salt hashing function for password security, RFC 5322 email regex, input validation utilities | M2 | Survey |
| 5 | Local Auth Storage & Service | LocalAuthSource handling offline registration, email uniqueness check, credential verification, and user storage | M2 | Survey |
| 6 | Session Persistence | SharedPreferences session management (isLoggedIn, currentUserId, userName), auto-login on app resume | M2 | Survey |
| 7 | Per-User Favorites Isolation | LocalFavoriteSource isolating favorited dish IDs per userId (`user_favorites_<userId>`), preventing cross-user data leakage | M2 | Survey |
| 8 | Auth & Favorite Providers | AuthProvider (register, login, logout, checkSession) and FavoriteProvider (toggle, isFavorite, getFavorites) | M2 | Survey |
| 9 | Design Tokens & Rempah Theme | AppColors (Terracotta #E07A5F, Deep Slate #3D405B, Emerald #81B29A, Kunyit #F2CC8F, Dark OLED #121318), AppTypography, AppTheme | M3 | Survey |
| 10 | Splash Screen & Auto-Routing | Animated branding screen checking session and routing to Home (authenticated), Onboarding (first run), or Login | M3 | Survey |
| 11 | 3-Slide Visual Onboarding | Walkthrough slides (35+ dishes, history & rempah, 100% offline favorites) with pill page indicators and skip/continue buttons | M3 | Survey |
| 12 | Offline Login Screen | Email and password fields with show/hide password toggle, validation, SHA-256 verification, and error feedback | M3 | Survey |
| 13 | Offline Register Screen | Name, email, password, confirm password fields, email duplication warning, auto-login upon creation | M3 | Survey |
| 14 | Curved Glassmorphic Bottom Nav | Floating bottom navigation bar with BackdropFilter blur and custom active tab indicators | M3 | Survey |
| 15 | Profile Screen & Logout Modal | User stats (favorites count, explored count) and aesthetic confirmation dialog ("Keluar dari Nusa Food?") | M3 | Survey |
| 16 | Home Personalized Greeting | Dynamic greeting based on device time ("Selamat Pagi/Siang/Sore/Malam, [Name]! 👋") | M4 | Survey |
| 17 | Recommended Carousel | Auto-scrolling carousel (4.5s interval) showcasing featured culinary dishes with rating badges and origin tags | M4 | Survey |
| 18 | Horizontal Island Filter Chips | 7 interactive chips (Semua, Sumatera, Jawa, Kalimantan, Sulawesi, Bali/NT, Maluku/Papua) with <50ms filtering | M4 | Survey |
| 19 | Staggered 2-Column Food Grid | 2-column food card grid with 4:3 image ratio, category badges, origin pin, and favorite heart toggle | M4 | Survey |
| 20 | Parallax SliverAppBar Header | Food Detail header (340dp height) scrolling with 0.5x parallax rate and smooth pin collapse | M4 | Survey |
| 21 | Hero Image Transition | Seamless shared element Hero animation with tag `food-hero-${food.id}` between card and detail header | M4 | Survey |
| 22 | Floating Heart-Beat Animation | Scale pulse micro-interaction (1.0 -> 1.35 -> 0.88 -> 1.0, 350ms) with #E07A5F color shift on favorite toggle | M4 | Survey |
| 23 | Comprehensive Detail Sections | Sejarah & Filosofi narrative, Karakteristik Rasa tags, Bahan Utama & Rempah chips, Step-by-step recipe, Antique Fun Fact card | M4 | Survey |
| 24 | Debounced Smart Search | Real-time multi-parameter search (dish name, city, province, ingredients) with 300ms debounce timer | M5 | Survey |
| 25 | Search Empty State & Suggestions | Aesthetic empty bowl illustration with clickable suggestion chips (Rendang, Rawon, Gudeg, Pempek) | M5 | Survey |
| 26 | Favorites Collection Screen | Dedicated screen displaying favorited dishes for the active logged-in user in a 2-column grid | M5 | Survey |
| 27 | Instant Unfavorite with Undo | Instant removal of favorite with animated collapse and SnackBar "Batalkan" (Undo) action | M5 | Survey |
| 28 | Favorites Empty State | Empty state illustration with "Belum Ada Favorit" and "Jelajah Sekarang" CTA button routing to Home | M5 | Survey |
| 29 | Comprehensive Automated Tests | Automated unit & widget tests (`flutter test`) verifying QA-01 to QA-07, auth hashing, favorite isolation, and UI flows | M6 | Survey |
| 30 | Android Build Verification | Flutter test pass (100%) and Android compilation verification | M6 | Survey |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Project Scaffold, Data Models & 35 Dishes Dataset | Flutter create, pubspec.yaml dependencies, asset copying, FoodModel, UserModel, FavoriteModel, foods.json dataset | none | DONE |
| M2 | Offline Local Auth & Per-User Favorites Isolation | SHA-256 + salt crypto, LocalAuthSource, LocalFavoriteSource, AuthProvider, FavoriteProvider, session persistence | M1 | DONE |
| M3 | Core UI Screens, Design Tokens & Navigation Hub | AppTheme, AppColors, Splash routing, 3-slide Onboarding, Login screen, Register screen, Bottom Nav, Profile screen | M2 | IN_PROGRESS |
| M4 | Discovery, Island Filters & Detail with Parallax & Hero | Home screen, greeting, carousel, 7 island chips, food grid, Food Detail screen, SliverAppBar parallax, Hero animation, heart-beat button, recipe & history | M3 | PLANNED |
| M5 | Smart Search & Favorites Collection Screen | Debounced search (300ms), search suggestions, Favorites Collection screen, instant unfavorite, SnackBar undo, empty states | M4 | PLANNED |
| M6 | Automated Verification Test Suite & Final Polish | Flutter test suite covering unit & widget tests (QA-01 to QA-07), verification gate, adversarial hardening | M5 | PLANNED |

## Interface Contracts

### UserModel
```dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;
  Map<String, dynamic> toJson();
  factory UserModel.fromJson(Map<String, dynamic> json);
}
```

### FoodModel
```dart
class FoodModel {
  final String id;
  final String name;
  final String originCity;
  final String originProvince;
  final String islandRegion; // 'Sumatera' | 'Jawa' | 'Kalimantan' | 'Sulawesi' | 'Bali & NT' | 'Maluku & Papua'
  final String category;     // 'Makanan Berat' | 'Jajanan Khas' | 'Kue Tradisional' | 'Seafood' | 'Makanan Tradisional'
  final String imagePath;
  final double rating;
  final String description;
  final String history;
  final List<String> tasteCharacteristics;
  final List<String> ingredients;
  final List<String> recipeSteps;
  final String? funFact;
  Map<String, dynamic> toJson();
  factory FoodModel.fromJson(Map<String, dynamic> json);
}
```

### AuthProvider Contract
```dart
abstract class IAuthProvider {
  bool get isLoggedIn;
  UserModel? get currentUser;
  String? get errorMessage;
  Future<bool> register({required String name, required String email, required String password});
  Future<bool> login({required String email, required String password});
  Future<void> logout();
  Future<void> checkSession();
}
```

### FavoriteProvider Contract
```dart
abstract class IFavoriteProvider {
  Set<String> get favoriteFoodIds;
  List<FoodModel> get favoriteFoods;
  bool isFavorite(String foodId);
  Future<void> toggleFavorite(FoodModel food);
  Future<void> loadFavorites(String userId);
}
```

## Code Layout
- Target application path: `workspace/2026-11-10_nusa-food/app`
- Test suite path: `workspace/2026-11-10_nusa-food/app/test`
- Assets path: `workspace/2026-11-10_nusa-food/app/assets`
