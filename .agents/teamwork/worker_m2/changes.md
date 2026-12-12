# Implementation Log: Milestone 2 (Offline Local Auth & Per-User Favorites Isolation)

**Agent**: `worker_m2`  
**Milestone**: Milestone 2  
**Date**: 2026-11-10  
**Target Codebase**: `workspace/2026-11-10_nusa-food/app`  

---

## 1. Summary of Changes

Milestone 2 delivers 100% genuine, offline-first authentication, cryptographic utilities, local persistence via `SharedPreferences`, multi-user favorites isolation (QA-05), and culinary catalog management with island filtering (QA-03). Zero Firebase or external cloud dependencies were introduced.

### Files Created:
1. **`lib/core/utils/crypto_utils.dart`**
   - Implements `CryptoUtils.hashPassword(String password, {String salt = defaultAppSalt})` producing deterministic 64-character lowercase SHA-256 hex digests with default app salt `'nusa_food_rempah_secret_salt_2026'`. Enforces non-empty password validation via `ArgumentError`.
   - Implements `CryptoUtils.verifyPassword(String password, String storedHash, {String salt = defaultAppSalt})` returning boolean verification status without exceptions.
   - Implements `CryptoUtils.generateUniqueId([String prefix = 'usr'])` producing collision-resistant user identifiers (`usr_<timestamp>_<randomHex>`).

2. **`lib/core/utils/validator.dart`**
   - Implements RFC 5322 regex validation (`isValidEmail`).
   - Implements alphanumeric password criteria validation (`isValidPassword`: >= 6 characters, at least 1 letter, at least 1 digit).
   - Implements full name validation (`isValidName`: >= 3 characters).
   - Implements password matching verification (`isPasswordMatch`).
   - Implements localized form validators: `validateName`, `validateEmail`, `validatePassword`, `validateConfirmPassword`.

3. **`lib/data/datasources/local_auth_source.dart`**
   - Offline SharedPreferences storage under `nusa_food_local_users_store`.
   - Enforces unique email check (case-insensitive and trimmed) throwing `AuthException('Email ini telah terdaftar di perangkat ini')` on duplication.
   - Implements credential verification using `CryptoUtils.verifyPassword`.
   - Manages active user session keys (`isLoggedIn`, `currentUserId`, `userName`, `email`, `lastActiveAt`) with immediate session persistence on registration (auto-login) and complete session clearing on logout.

4. **`lib/data/datasources/local_favorite_source.dart`**
   - Implements strict per-user favorite isolation by prefixing SharedPreferences keys with user ID: `user_favorites_${userId}`.
   - Enforces non-empty `userId` guard throwing `ArgumentError`.
   - Implements `getFavoriteIds`, `isFavorite`, `addFavorite`, `removeFavorite`, `toggleFavorite`, `clearFavorites`, and `getFavoriteCount`.

5. **`lib/data/datasources/local_food_source.dart`**
   - Ingests and parses all 35 authentic Nusantara dishes from `assets/data/foods.json`.
   - Dual-mode loading: uses `AssetBundle` when running in Flutter, with automatic fallback to `File('assets/data/foods.json')` for headless unit tests.
   - In-memory caching for zero redundant disk I/O.
   - Implements `getFoodsByIsland` with alias normalization (`Bali & NT` and `Bali & Nusa Tenggara`), and `getRecommendedFoods`.

6. **`lib/logic/auth_provider.dart`**
   - Strictly conforms to `IAuthProvider` interface contract from `PROJECT.md`.
   - Manages reactive authentication state (`isLoggedIn`, `currentUser`, `errorMessage`, `isLoading`, `session`).
   - Validates inputs before database execution using `Validator`.
   - Implements session hydration via `checkSession()`.

7. **`lib/logic/favorite_provider.dart`**
   - Strictly conforms to `IFavoriteProvider` interface contract from `PROJECT.md`.
   - Reactive favorite state management (`favoriteFoodIds`, `favoriteFoods`, `isFavorite`, `toggleFavorite`, `loadFavorites`).
   - Implements optimistic UI updates with rollback on failure.
   - Implements SnackBar undo restoration via `undoRemoveFavorite()`.
   - Implements in-memory cache sanitization via `clear()` upon logout to prevent cross-account data leakage.

8. **`lib/logic/food_provider.dart`**
   - State provider for the 35 culinary dishes and 7 horizontal island chips (`Semua`, `Sumatera`, `Jawa`, `Kalimantan`, `Sulawesi`, `Bali & Nusa Tenggara`, `Maluku & Papua`).
   - Sub-50ms query latency for island filtering (QA-03).
   - Curates top 5 recommendation carousel dishes sorted by rating descending.

### Test Files Created:
9. **`test/unit/crypto_utils_test.dart`** (16 tests)
   - Deterministic hashing, digest format, salt variation, avalanche effect, password sensitivity, verification matching, empty input guards, and unique ID generation.

10. **`test/unit/validator_test.dart`** (11 tests)
    - RFC 5322 email syntax, alphanumeric password strength, name length, password confirmation, and localized form validator messages.

11. **`test/unit/local_auth_test.dart`** (15 tests)
    - Offline user registration, duplicate email rejection (`"Email ini telah terdaftar di perangkat ini"`), credential verification, login failure handling, session persistence, and `AuthProvider` integration.

12. **`test/unit/favorite_isolation_test.dart`** (9 tests)
    - Storage key scoping (`user_favorites_${userId}`), multi-user switching invariant (QA-05), optimistic updates, and SnackBar undo.

13. **`test/unit/food_provider_test.dart`** (15 tests)
    - Catalog completeness (35 dishes), valid schemas, 7 island chips (< 50ms latency), regional alias normalization, recommendation carousel curation, and dish lookup.

### Files Modified:
14. **`test/unit/challenger_m1_test.dart`**
    - Corrected minor linting warnings (`prefer_const_declarations` and `prefer_const_literals_to_create_immutables`) so `flutter analyze` reports 0 issues.

---

## 2. Verification Commands & Results

1. **`flutter pub get`**
   - Exit code: `0`
   - All packages resolved successfully.

2. **`flutter analyze`**
   - Output: `No issues found! (ran in 4.9s)`
   - Exit code: `0`

3. **`flutter test`**
   - Output: `All tests passed! (135 tests)`
   - Exit code: `0`
