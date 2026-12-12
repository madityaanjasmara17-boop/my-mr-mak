# Milestone 1: Changes Summary

## Overview
Milestone 1 successfully delivered the complete foundation for the Nusa Food mobile application:
- Flutter 3.x project scaffolding with package identifier `com.nusafood.nusa_food`
- Dependency management in `pubspec.yaml`
- Full Clean Architecture folder structure
- Migration of all 36 culinary JPEG photos
- High-fidelity immutable data models with JSON serialization and deep equality
- Authentic 35-dish traditional dataset in `assets/data/foods.json`
- Comprehensive automated unit test suite with 37 passing assertions

---

## 1. Project Scaffolding & Configuration
- **Application Directory:** `workspace/2026-11-10_nusa-food/app`
- **Scaffold Command:** `flutter create --org com.nusafood --project-name nusa_food .`
- **Flutter Configuration:** `flutter config --no-enable-windows-desktop` applied to ensure clean build on Android-focused project.
- **Android Gradle DSL (`android/app/build.gradle.kts`):**
  - Explicitly configured:
    - `compileSdk = 36`
    - `minSdk = 24`
    - `targetSdk = 36`
    - `sourceCompatibility = JavaVersion.VERSION_17`
    - `targetCompatibility = JavaVersion.VERSION_17`
    - `jvmTarget = JVM_17`

---

## 2. Dependencies (`pubspec.yaml`)
Configured production dependencies and asset registrations:
- `provider: ^6.1.2`
- `shared_preferences: ^2.3.2`
- `crypto: ^3.0.8`
- `google_fonts: ^6.2.1`
- `cupertino_icons: ^1.0.8`
- `flutter_test: sdk: flutter`
- `flutter_lints: ^3.0.0`
- Registered assets:
  - `assets/data/`
  - `assets/images/`

---

## 3. Directory Layout (Clean Architecture)
Created the standard directory tree under `lib/` and `test/`:
- `lib/core/constants/`
- `lib/core/theme/`
- `lib/core/utils/`
- `lib/data/datasources/`
- `lib/data/models/`
- `lib/logic/`
- `lib/presentation/navigation/`
- `lib/presentation/screens/splash/`
- `lib/presentation/screens/onboarding/`
- `lib/presentation/screens/auth/`
- `lib/presentation/screens/home/widgets/`
- `lib/presentation/screens/detail/widgets/`
- `lib/presentation/screens/search/`
- `lib/presentation/screens/favorites/`
- `lib/presentation/screens/profile/`
- `lib/presentation/widgets/`
- `assets/data/`
- `assets/images/`
- `test/unit/`
- `test/widget/`

---

## 4. Visual Assets Ingestion
- Transferred all 36 curated culinary JPEG images from `workspace/2026-11-10_nusa-food/visuals/` to `workspace/2026-11-10_nusa-food/app/assets/images/`.
- Validated file integrity and physical existence on disk.

---

## 5. Domain & Data Models
1. **`lib/data/models/food_model.dart`**:
   - Fields: `id`, `name`, `originCity`, `originProvince`, `islandRegion`, `category`, `imagePath`, `rating`, `description`, `history`, `tasteCharacteristics`, `ingredients`, `recipeSteps`, `funFact`.
   - Defensive JSON parsing (supports both `originCity`/`city` and `originProvince`/`province` keys, numeric string/integer coercion).
   - Domain invariants validation (`isValid` checking ratings 1.0–5.0, recognized island regions, recognized categories, non-empty collections).
   - Value equality and hashCode via `listEquals` and `Object.hashAll`.
   - Immutable with `copyWith(clearFunFact: bool)`.

2. **`lib/data/models/user_model.dart`**:
   - Fields: `id`, `name`, `email`, `passwordHash`, `createdAt`.
   - Normalizes email to lowercase.
   - `toSafeJson()` method for stripping sensitive `passwordHash`.
   - Value equality and `copyWith`.

3. **`lib/data/models/auth_session_model.dart`**:
   - Fields: `isLoggedIn`, `userId`, `userName`, `email`, `lastActiveAt`.
   - Factories: `unauthenticated()`, `authenticated()`, `fromUser()`.
   - Serializes to/from `SharedPreferences` JSON structure.

4. **`lib/data/models/favorite_entity.dart`**:
   - Fields: `userId`, `foodId`, `favoritedAt`.
   - Factory helper: `FavoriteEntity.create(...)`.
   - Supports per-user favorite isolation (QA-05).

---

## 6. Curated Dataset (`assets/data/foods.json`)
Created authentic dataset containing all 35 traditional dishes from 6 island regions:
- Sumatera: Mie Aceh, Bika Ambon, Rendang Daging, Pempek Palembang, Siput Gonggong, Ikan Salai Asap, Pepes Ikan Tempoyak, Kolak Pisang Kepok, Lepat Bugis, Pindang Patin Kuah Asam, Martabak HAR Kari, Pempek Lenggang Panggang
- Jawa: Serabi Kinca Solo, Lumpia Goreng Semarang, Rawon Daging Kluwek, Gudeg Komplit Jogja, Nagasari Pisang Wangi, Sayur Batang Talas (Lompong)
- Bali & NT: Ayam Betutu Khas Gianyar, Ayam Taliwang Pedas, Se'i Sapi Asap Timor, Lawar Sayur & Daging Bali
- Kalimantan: Soto Banjar Limau Kuit, Ayam Panggang Bumbu Pontianak, Sayur Asam Ikan Baung Banjar, Kepiting Soka Asap Tarakan
- Sulawesi: Kepiting Saus Padang Makassar, Bubur Tinutuan Manado, Binte Biluhuta (Sup Jagung), Sop Konro Bakar Iga, Coto Makassar Sapi
- Maluku & Papua: Papeda & Ikan Kuah Kuning, Ikan Tongkol Bakar Manokwari, Kue Lontar Susu Kenari, Ikan Kuah Kuning Pala Ternate

---

## 7. Verification Tests
- `test/unit/food_model_test.dart`: 21 test specs covering deserialization, coercion, null safety, round-trip, validation, equality, immutability, and full dataset integration testing verifying that all 35 items load, validate, and have matching physical image files.
- `test/unit/user_model_test.dart`: 15 test specs covering `UserModel`, `AuthSessionModel`, and `FavoriteEntity`.
- `test/widget_test.dart`: 1 baseline widget test.
- **Total Test Result:** 37 / 37 passed (100%).
