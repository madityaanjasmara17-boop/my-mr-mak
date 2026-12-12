# Milestone 2 Review and Adversarial Analysis

**Author**: `reviewer_m2_1`  
**Role**: Reviewer & Adversarial Critic  
**Date**: 2026-11-10  
**Target Codebase**: `workspace/2026-11-10_nusa-food/app`  

---

## 1. Review Summary

**Verdict**: **APPROVE**  
**Integrity Status**: **CLEAN (No integrity violations detected)**  
**Overall Risk Assessment**: **LOW**

The Milestone 2 implementation for offline local authentication, cryptographic password hashing, email validation, and per-user favorite isolation strictly adheres to `PROJECT.md`, `ORIGINAL_REQUEST.md`, and Clean Architecture design principles.

---

## 2. Integrity and Anti-Cheat Verification

| Integrity Check | Status | Verification Detail |
|---|---|---|
| **Hardcoded Test Results** | PASS | Scanned `crypto_utils.dart`, `validator.dart`, `local_auth_source.dart`, `auth_provider.dart`, `local_favorite_source.dart`, `favorite_provider.dart`. Zero hardcoded branches or bypasses found. |
| **Dummy / Facade Logic** | PASS | All storage operations genuinely serialize/deserialize to `SharedPreferences` keys (`nusa_food_local_users_store`, `user_favorites_<userId>`). Cryptography uses genuine `package:crypto` SHA-256 with salt. |
| **External Dependency Shortcuts** | PASS | Pure offline Flutter/Dart implementation. No Firebase, AWS, Supabase, or external backend services in `pubspec.yaml` or source code. |
| **Independent Verification** | PASS | Headless test execution independently reproduced in terminal: `flutter test` (135/135 passed, 0 failures), `flutter analyze` (0 issues). |

---

## 3. Findings

### [Positive] Finding 1: Robust Cryptographic Salted Hashing
- **Where**: `lib/core/utils/crypto_utils.dart:17-39`
- **What**: Implementation adheres to `sha256(password + app_salt)` with a 64-character hexadecimal digest output.
- **Analysis**:
  - Empty passwords cleanly trigger `ArgumentError`.
  - Verification logic (`verifyPassword`) safely rejects empty inputs prior to invoking hashing.
  - Generates collision-resistant timestamped IDs (`usr_<millis>_<random4hex>`) for offline account creation.

### [Positive] Finding 2: Strict Duplicate Email Detection & Error Messaging
- **Where**: `lib/data/datasources/local_auth_source.dart:71-80`
- **What**: Enforces email uniqueness across local accounts with exact error message: `"Email ini telah terdaftar di perangkat ini"`.
- **Analysis**:
  - Case-insensitive and whitespace-insensitive matching (`email.trim().toLowerCase()`).
  - Correctly throws `AuthException('Email ini telah terdaftar di perangkat ini')`.
  - `AuthProvider.register()` catches `AuthException` and maps `e.message` directly into its reactive `errorMessage` state, ensuring user feedback is delivered to presentation layers without truncation.

### [Positive] Finding 3: RFC 5322 Email & Password Strength Validation
- **Where**: `lib/core/utils/validator.dart:8-88`
- **What**: Complete regex and constraint validation matching project specifications.
- **Analysis**:
  - RFC 5322 regex strictly verifies syntax and subdomains without regex catastrophic backtracking (ReDoS) vulnerability.
  - Password rules enforce length >= 6, with both alpha (`[a-zA-Z]`) and numeric (`[0-9]`) characters.
  - Localized Indonesian error strings provided for all form field validations.

### [Positive] Finding 4: Multi-User Bookmark Isolation (QA-05 Contract)
- **Where**: `lib/data/datasources/local_favorite_source.dart:19-25` and `lib/logic/favorite_provider.dart:69-98`
- **What**: Isolated storage key pattern `user_favorites_<userId>` prevents cross-account bookmark leakage.
- **Analysis**:
  - Blank/whitespace user IDs throw `ArgumentError`.
  - `FavoriteProvider.clear()` purges in-memory cached sets upon user logout.
  - Optimistic UI updates guarantee immediate responsiveness for heart-beat micro-interactions, reverting state gracefully if persistence fails.
  - Includes `undoRemoveFavorite()` support for the Milestone 5 SnackBar undo feature.

---

## 4. Adversarial Challenge & Stress Tests

### Challenge 1: Local Account Storage Corruption Resilience
- **Assumption**: `SharedPreferences` string under `_keyUsersStore` contains valid JSON.
- **Attack Scenario**: App crash or external file edit leaves corrupted/truncated JSON in local storage.
- **Observed Defense**: `local_auth_source.dart:44-51` wraps `jsonDecode` in a `try-catch` block and falls back to an empty list `[]` instead of unhandled exception crash.
- **Risk**: LOW.

### Challenge 2: Email Normalization Under Case & Whitespace Variations
- **Assumption**: Registration and login handle messy user input (e.g., `'  USER@DOMAIN.COM  '`).
- **Stress Test**:
  - Register with `'   BUDI@NusaFood.ID   '`.
  - Query duplicate with `'budi@nusafood.id'`.
  - Login with `'  budi@nusafood.id  '`.
- **Result**: PASS. `local_auth_source.dart` consistently normalizes via `.trim().toLowerCase()` in `registerUser`, `loginUser`, and `getUserByEmail`.

### Challenge 3: Unauthenticated Favorite State Mutation
- **Assumption**: Calling `toggleFavorite` before user login does not corrupt global storage.
- **Attack Scenario**: Invoke `favoriteProvider.toggleFavorite(food)` when `currentUserId` is null.
- **Observed Defense**: `favorite_provider.dart:105-109` checks `_currentUserId == null`, sets `errorMessage = 'Pengguna belum login'`, and aborts immediately without touching storage.
- **Result**: PASS.

### Challenge 4: Constant-Time Comparison Observation (Cryptographic Hygiene)
- **Assumption**: `CryptoUtils.verifyPassword` uses `computedHash == storedHash`.
- **Attack Scenario**: Remote timing attacks could theoretically observe character-by-character comparison timing in distributed networks.
- **Mitigation Assessment**: Because Nusa Food is a 100% offline local Android client with zero network exposure, local timing side-channel attacks on hex digests are practically non-exploitable on mobile hardware. However, for future enterprise hardening, a constant-time comparison helper (or HMAC comparison) could be considered. Not blocking for M2.

---

## 5. Verified Claims Summary

| Claim | Method | Result |
|---|---|---|
| `crypto_utils.dart` deterministic SHA-256 + salt | `flutter test test/unit/crypto_utils_test.dart` (16 tests) | PASS |
| `validator.dart` RFC 5322 & password strength | `flutter test test/unit/validator_test.dart` (11 tests) | PASS |
| Duplicate email message: "Email ini telah terdaftar di perangkat ini" | `flutter test test/unit/local_auth_test.dart` (15 tests) & code inspection | PASS |
| Isolated user favorites (`user_favorites_<userId>`) | `flutter test test/unit/favorite_isolation_test.dart` (9 tests) | PASS |
| Island filter (<50ms) & 35 dishes catalog | `flutter test test/unit/food_provider_test.dart` (15 tests) | PASS |
| Static analysis cleanliness | `flutter analyze` | PASS (0 issues) |
| Complete test suite execution | `flutter test` (135 tests) | PASS (135/135) |

---

## 6. Coverage Gaps & Unexplored Areas

- **UI Widget Forms (Login & Register Screens)**: Out of scope for Milestone 2 (scheduled for Milestone 3). All business logic, validators, and providers are prepared and verified for presentation consumption.
- **Native Android Keystore / Flutter Secure Storage**: The GDD explicitly specifies `SharedPreferences` offline storage with SHA-256 + salt password hashing. This was verified to match the PRD specification exactly.
