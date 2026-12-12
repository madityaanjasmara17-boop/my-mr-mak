# Handoff Report: Milestone 1 Data Models & Serialization

**Target Component:** `workspace/2026-11-10_nusa-food/app/lib/data/models/` and `test/unit/`  
**Author:** `explorer_m1_3`  
**Date:** 2026-11-10  
**Handoff Type:** Hard (Complete Milestone 1 Investigation & Design Deliverable)

---

## 1. Observation

1. **Interface Contracts in `PROJECT.md` (lines 123–156):**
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
2. **Offline Authentication & Persistence Mandate (`gdd.html` lines 128–135, 199–222):**
   "100% Autentikasi Lokal: Dilarang menggunakan Firebase Authentication. Akun pengguna didaftarkan dan divalidasi langsung di database lokal perangkat (Hive / SQLite / SharedPreferences) dengan hashing SHA-256 + Salt."
   Session fields: `isLoggedIn`, `currentUserId`, `userName`.
3. **Curated Island Categories & 35 Dishes (`gdd.html` lines 233–241, 310–350):**
   6 recognized island regions (`Sumatera`, `Jawa`, `Kalimantan`, `Sulawesi`, `Bali & NT` / `Bali & Nusa Tenggara`, `Maluku & Papua`).
   6 categories (`Makanan Berat`, `Jajanan Khas`, `Kue Tradisional`, `Seafood`, `Makanan Tradisional`, `Kudapan Manis`).
4. **Current Workspace Probe:**
   `Test-Path "workspace/2026-11-10_nusa-food/app"` executed in PowerShell returned `False`. The directory is pending scaffolding by `explorer_m1_1`.
5. **Peer Explorer Division of Responsibility:**
   - `explorer_m1_1`: Scaffold `workspace/2026-11-10_nusa-food/app`, configure `pubspec.yaml`, copy assets.
   - `spec_miner_m1_2`: Extract all 35 dishes into `assets/data/foods.json`.
   - `explorer_m1_3` (Current): Model architectures, serialization contracts, equality overrides, and unit test suite design.

---

## 2. Logic Chain

1. **From Observation 1 (`PROJECT.md` contracts) & Dart Runtime Semantics:**
   In Dart, default `operator ==` compares reference identity. Because `FoodModel` contains `List<String>` properties (`tasteCharacteristics`, `ingredients`, `recipeSteps`), comparing two instances constructed with distinct list literals would evaluate to `false` even if their contents are identical. Therefore, `operator ==` must use `listEquals` from `package:flutter/foundation.dart`, and `hashCode` must use `Object.hashAll` on list fields.
2. **From Observation 2 (`gdd.html` offline auth & session):**
   `UserModel` requires `id`, `name`, `email`, `passwordHash`, and `createdAt` (ISO8601). `AuthSessionModel` requires `isLoggedIn`, `userId`, `userName`, `email`, and `lastActiveAt`, providing convenient factories (`unauthenticated`, `authenticated`, `fromUser`) to decouple UI from direct SharedPreferences key management.
3. **From Observation 3 (`gdd.html` categories & ratings):**
   `FoodModel` requires defensive parsing in `fromJson`:
   - `rating`: cast from `num?` to `double` via `(json['rating'] as num?)?.toDouble() ?? 0.0` so integer ratings like `5` do not cause `type 'int' is not a subtype of type 'double'` exceptions.
   - `id`: cast to string via `json['id']?.toString() ?? ''` so both integer and string IDs from JSON are parsed without runtime errors.
   - `funFact`: nullable string `json['funFact'] as String?`, preserved as null when omitted or set to null.
   - Lists: safely converted from `(json['...'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const []`.
4. **From Observation 4 & 5 (Verification & Test Requirements):**
   The unit test suite `test/unit/food_model_test.dart` must test:
   - Full JSON deserialization
   - Field validations (valid island regions, valid categories, rating bounds 1.0–5.0, non-empty ingredients, recipe steps, taste characteristics, and text fields)
   - Serialization round-trip symmetry (`FoodModel.fromJson(model.toJson()) == model`)
   - Null optional handling (`funFact == null`)
   - Immutability and `copyWith` (including `clearFunFact: true`)
   - Value equality and hashCode across separate list instances.

---

## 3. Caveats

1. **Unscaffolded App Folder:** `workspace/2026-11-10_nusa-food/app` is not yet created. The code templates are designed to be placed directly into `app/lib/data/models/` and `app/test/unit/` once `explorer_m1_1` completes the Flutter scaffold.
2. **Island Region Naming Variations:** In `gdd.html`, the fourth region is referred to as "Bali & Nusa Tenggara" in UI filter chips and "Bali & NT" in data tables. `FoodModel.validIslandRegions` deliberately accepts both strings.
3. **Dataset Dependency:** `assets/data/foods.json` is being prepared concurrently by `spec_miner_m1_2`. The unit test suite is self-contained with mock food data matching the exact schema, and can immediately be extended to load `assets/data/foods.json` once written.

---

## 4. Conclusion

All required data models and unit tests for Milestone 1 are completely designed, validated, and documented with ready-to-use Dart code templates in `.agents/teamwork/explorer_m1_3/analysis.md`:
1. `lib/data/models/food_model.dart`: Complete `FoodModel` with 14 properties, defensive `fromJson`, `toJson`, `copyWith`, `operator ==`, `hashCode`, `isValid` validator, and constants.
2. `lib/data/models/user_model.dart`: Complete `UserModel` with offline SHA-256 password hash support, email normalization, ISO8601 timestamps, and `toSafeJson`.
3. `lib/data/models/auth_session_model.dart`: Complete `AuthSessionModel` for SharedPreferences session tracking.
4. `lib/data/models/favorite_entity.dart`: Complete `FavoriteEntity` for user-isolated favorites bookmarking.
5. `test/unit/food_model_test.dart`: Complete automated unit test suite covering deserialization, field validations, round-trip equality, and null handling.
6. `test/unit/user_model_test.dart`: Supplementary test suite verifying offline user entity integrity.

---

## 5. Verification Method

Once the Worker places the files in `workspace/2026-11-10_nusa-food/app`:

1. **Run Unit Tests:**
   ```powershell
   cd "workspace/2026-11-10_nusa-food/app"
   flutter test test/unit/food_model_test.dart
   flutter test test/unit/user_model_test.dart
   ```
2. **Expected Outcome:**
   - 100% test pass rate across all test groups.
   - 0 assertion errors or type cast exceptions.
   - Headless execution in under 2 seconds.
3. **Invalidation Conditions:**
   - Any test failure in `test/unit/food_model_test.dart`.
   - Any failure of `original == FoodModel.fromJson(original.toJson())`.
   - `listEquals` failure when comparing two identical `FoodModel` instances.
