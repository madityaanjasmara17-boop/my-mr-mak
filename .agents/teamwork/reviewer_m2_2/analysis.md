# Review and Adversarial Analysis Report: Milestone 2

**Reviewer**: `reviewer_m2_2` (Roles: reviewer, critic)  
**Milestone**: Milestone 2: Offline Local Auth & Per-User Favorites Isolation  
**Target Codebase**: `workspace/2026-11-10_nusa-food/app`  
**Date**: 2026-11-10  
**State Folder**: `.agents/teamwork/reviewer_m2_2/`  

---

## 1. Review Summary

**Verdict**: **APPROVE**  
**Integrity Assessment**: **NO INTEGRITY VIOLATIONS DETECTED**  
- Zero hardcoded test results or fake implementations in production sources.
- Real, robust SharedPreferences persistence for per-user favorites.
- In-memory dataset ingestion and filtering using real asset JSON data.
- Full contract compliance with `PROJECT.md` (`IFavoriteProvider`, `FoodModel`, etc.).
- Complete test suite passes with 135 passing tests and 0 static analysis issues.

---

## 2. Scope & Target Files Reviewed

1. `lib/data/datasources/local_favorite_source.dart` (lines 1-132)
2. `lib/data/datasources/local_food_source.dart` (lines 1-111)
3. `lib/logic/favorite_provider.dart` (lines 1-165)
4. `lib/logic/food_provider.dart` (lines 1-129)
5. `test/unit/favorite_isolation_test.dart` (lines 1-226)
6. `test/unit/food_provider_test.dart` (lines 1-213)

---

## 3. Detailed Review Findings

### 3.1 Correctness & Specification Conformance

#### A. Strict Per-User Favorites Isolation (`QA-05`)
- **Key Scoping**: In `LocalFavoriteSource`, keys are partitioned via `_getUserKey(userId)` producing `user_favorites_${cleanId}`. Blank or whitespace user IDs strictly throw `ArgumentError`.
- **Cross-Account Leakage Prevention**:
  - In `LocalFavoriteSource`, each user's favorites list is stored under a distinct key (`user_favorites_userA` vs `user_favorites_userB`).
  - `clearFavorites(userId)` only removes the key corresponding to that user, leaving other users untouched.
  - In `FavoriteProvider`, calling `clear()` resets `_currentUserId = null`, `_favoriteFoodIds = <String>{}`, and `_lastRemovedFood = null`.
  - In multi-user switching tests (`favorite_isolation_test.dart`), when User A favorites Rendang, logs out, and User B logs in, User B observes an empty favorites set. When User B favorites Pempek and logs out, User A logs back in and observes exclusively Rendang (never Pempek).
- **Contract Conformance**: `FavoriteProvider` implements `IFavoriteProvider` specified in `PROJECT.md` line 171-180 with exact signatures:
  - `Set<String> get favoriteFoodIds`
  - `List<FoodModel> get favoriteFoods`
  - `bool isFavorite(String foodId)`
  - `Future<void> toggleFavorite(FoodModel food)`
  - `Future<void> loadFavorites(String userId)`

#### B. 7 Island Category Filtering & Performance (`QA-03`)
- **Filter Chips**: Defined in `FoodProvider.islandFilterChips` as `['Semua', 'Sumatera', 'Jawa', 'Kalimantan', 'Sulawesi', 'Bali & Nusa Tenggara', 'Maluku & Papua']` matching GDD 3.2.
- **Alias Normalization**: Both `LocalFoodSource.getFoodsByIsland` and `FoodProvider.filteredFoods` recognize aliases `Bali & Nusa Tenggara`, `Bali & NT`, and `bali/nt`, ensuring consistent UI filtering regardless of chip label variant.
- **Partition Completeness**: The sum of dishes across the 6 regional island categories equals exactly 35 dishes with zero omissions and zero cross-island duplicates.
- **Latency Verification (<50ms)**: Measured in `food_provider_test.dart` using `Stopwatch`. In-memory filtering across the 35 dishes resolves in under 1ms (sub-millisecond), well within the <50ms threshold requirement.

#### C. Recommendation Carousel Selection
- `LocalFoodSource.getRecommendedFoods({int limit = 5})` and `FoodProvider.loadFoods()` sort dishes descending by `rating` and select the top 5.
- Verified in `assets/data/foods.json`: The top 5 dishes have ratings in the 4.8 - 5.0 range (e.g., Rendang 5.0, Gudeg 4.9, Rawon 4.9, Coto Makassar 4.9, Pempek 4.8).

#### D. Optimistic UI Updates & Undo Capability
- `FavoriteProvider.toggleFavorite` performs an optimistic update on `_favoriteFoodIds` and fires `notifyListeners()` immediately for smooth heart-beat animation.
- If persistence fails in `_favoriteSource.toggleFavorite`, the change is cleanly reverted in the `catch` block and `_errorMessage` is recorded.
- `undoRemoveFavorite()` allows the UI SnackBar ("Batalkan") to restore the last removed dish seamlessly.

---

## 4. Adversarial Challenge & Stress-Test Report

### Overall Risk Assessment: **LOW**

### Adversarial Challenges Evaluated

#### Challenge 1: Unauthenticated Favorite Manipulation
- **Assumption**: A caller or UI widget invokes `toggleFavorite` before authentication completes.
- **Stress Scenario**: Invoke `toggleFavorite(food)` with `_currentUserId == null`.
- **Result**: `FavoriteProvider` intercepts the call, sets `_errorMessage = 'Pengguna belum login'`, notifies listeners, and does not alter favorites or write to storage.
- **Verdict**: PASS.

#### Challenge 2: Blank or Malformed User / Food Identifiers
- **Assumption**: Corrupted or whitespace-only IDs might bypass validation and create corrupt storage keys like `user_favorites_`.
- **Stress Scenario**:
  - Pass `userId: '   '` or `''` to `getFavoriteIds` / `addFavorite`.
  - Pass `foodId: '   '` or `''` to `isFavorite` / `addFavorite` / `toggleFavorite`.
- **Result**:
  - `_getUserKey` throws `ArgumentError('User ID must not be empty')`.
  - `cleanFoodId.isEmpty` returns `false` without modifying storage.
- **Verdict**: PASS.

#### Challenge 3: In-Memory Headless Unit Test Compatibility
- **Assumption**: `LocalFoodSource` relies on Flutter's `rootBundle`, which fails in headless Dart tests without `TestWidgetsFlutterBinding`.
- **Stress Scenario**: Calling `loadFoods()` in a pure unit test (`test/unit/food_provider_test.dart`).
- **Result**: `LocalFoodSource` catches the asset bundle error and cleanly falls back to reading from `File(_assetPath)`. All unit tests run fast and hermetically without failing.
- **Verdict**: PASS.

#### Challenge 4: Island Query Robustness & Extreme Inputs
- **Assumption**: User or code passes unsupported island names (e.g., `'Atlantis'`, lowercase `'sumatera'`, or spaces `'  Jawa  '`).
- **Stress Scenario**: Query `getFoodsByIsland('Atlantis')`, `selectIsland('  jawa  ')`.
- **Result**: Unrecognized islands safely return an empty list without throwing errors. Valid islands with irregular casing or whitespace are trimmed and normalized cleanly.
- **Verdict**: PASS.

---

## 5. Verification Commands and Real Execution Outputs

1. **Static Analysis (`flutter analyze`)**:
   - Command: `cd "workspace/2026-11-10_nusa-food/app"; flutter analyze`
   - Exit code: `0`
   - Verbatim Output:
     ```
     Analyzing app...                                                
     No issues found! (ran in 8.1s)
     ```

2. **Full Automated Test Suite (`flutter test`)**:
   - Command: `cd "workspace/2026-11-10_nusa-food/app"; flutter test`
   - Exit code: `0`
   - Verbatim Output:
     ```
     00:08 +135: All tests passed!
     ```

3. **Per-User Favorite Isolation Suite (`favorite_isolation_test.dart`)**:
   - Command: `flutter test test/unit/favorite_isolation_test.dart`
   - Exit code: `0`
   - Verbatim Output:
     ```
     00:03 +9: All tests passed!
     ```

4. **Food Catalog & Island Filtering Suite (`food_provider_test.dart`)**:
   - Command: `flutter test test/unit/food_provider_test.dart`
   - Exit code: `0`
   - Verbatim Output:
     ```
     00:00 +15: All tests passed!
     ```

---

## 6. Conclusion & Recommendation

The work delivered for Milestone 2 meets all criteria:
- **Quality**: High code quality, null-safe, clean architecture.
- **Integrity**: 100% genuine implementation, zero facades, zero hardcoded cheat values.
- **Requirements**: QA-03 (<50ms filtering) and QA-05 (strict per-user favorites isolation) verified.
- **Stability**: Zero analyzer warnings, 135 passing unit tests.

**Verdict: APPROVE**. The codebase is in excellent health and fully ready for Milestone 3.
