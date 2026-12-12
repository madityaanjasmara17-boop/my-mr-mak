# Empirical Challenge Analysis: Milestone 2 Local Auth

**Author**: `challenger_m2_1`  
**Target**: `workspace/2026-11-10_nusa-food/app`  
**Milestone**: Milestone 2: Offline Local Auth & Per-User Favorites Isolation  
**Date**: 2026-11-10T06:30:30Z  

---

## Challenge Summary

**Overall risk assessment**: **LOW**  
**Milestone 2 Local Auth Verdict**: **APPROVE**

The local authentication, cryptographic hashing, duplicate email rejection, incorrect credential handling, and session persistence components have been empirically challenged through a dedicated adversarial test suite (`test/unit/adversarial_local_auth_test.dart`) executing 18 adversarial scenarios across boundary conditions, brute-force simulation, case variation, and corrupted storage states. All 18 adversarial test cases passed with zero failures, and the entire test suite (153 tests) executed cleanly.

---

## Challenges & Empirical Findings

### [Low] Challenge 1: Case Sensitivity & Padding Collision in Duplicate Email Rejection
- **Assumption challenged**: The system must enforce unique emails across devices completely offline, even when an attacker or user inputs varying case (`USER@EXAMPLE.COM` vs `user@example.com`) or adds leading/trailing whitespaces (`  user@example.com  `). Furthermore, the system must emit the exact localized string: `"Email ini telah terdaftar di perangkat ini"`.
- **Attack scenario**:
  1. Register a primary user with email `rendang.master@nusafood.id`.
  2. Attempt registration with uppercase variant `RENDANG.MASTER@NUSAFOOD.ID`.
  3. Attempt registration with mixed-case variant `Rendang.Master@NusaFood.Id`.
  4. Attempt registration with whitespace padding `   rendang.master@nusafood.id   `.
  5. Attempt duplicate registration through high-level `AuthProvider.register` to verify UI-facing state.
  6. Register a sequence of 10 users and attempt duplicate collisions against all 10.
- **Empirical observation**:
  - `LocalAuthSource.registerUser` normalizes emails via `.trim().toLowerCase()` prior to collision lookup.
  - In every scenario, an `AuthException` was thrown with verbatim message: `'Email ini telah terdaftar di perangkat ini'`.
  - In `AuthProvider.register`, the duplicate attempt returned `false`, reset `currentUser` to `null`, `isLoggedIn` to `false`, and set `authProvider.errorMessage` to exact string `'Email ini telah terdaftar di perangkat ini'`.
  - Under sequential 10-user pool stress, zero duplicate accounts were admitted to local storage.
- **Blast radius**: Negligible (Protected).
- **Result**: **PASS**.

---

### [Low] Challenge 2: SHA-256 Hashing Invariance, Length, and Non-Plaintext Leakage
- **Assumption challenged**: Plaintext passwords must never be stored anywhere on the local device or exposed via API representations. SHA-256 digest must be strictly 64 lowercase hexadecimal characters, incorporate salt (`defaultAppSalt`), and differ from raw unsalted SHA-256.
- **Attack scenario**:
  1. Hash 5 diverse passwords: short (`Short1`), standard (`StandardPassword123`), symbols (`Rempah!Nusantara#2026$Kunyit`), extreme length (`BumbuRawon...` 58 chars), and Indonesian unicode with emojis (`CotoMakassar123🌶️🍲`).
  2. Test against regular expression `^[a-f0-9]{64}$`.
  3. Compare salted digest against raw unsalted `sha256(password)`.
  4. Inspect raw `SharedPreferences` JSON storage (`nusa_food_local_users_store`) to ensure raw password strings never appear.
  5. Test `UserModel.toSafeJson()` to confirm `passwordHash` and password fields are strictly absent.
  6. Pass empty password `""` to verify defensive rejection (`ArgumentError`).
- **Empirical observation**:
  - All generated digests are strictly 64 characters matching `^[a-f0-9]{64}$`.
  - Salted hash strictly diverges from unsalted SHA-256 (no rainbow-table vulnerability).
  - Raw `SharedPreferences` JSON string contains only hashed digests; verbatim plaintext passwords never appear in disk store.
  - `UserModel.toSafeJson()` omits `passwordHash` entirely while retaining `id`, `name`, `email`, and `createdAt`.
  - Empty password throws `ArgumentError('Password cannot be empty')`.
- **Blast radius**: Negligible (Protected).
- **Result**: **PASS**.

---

### [Low] Challenge 3: Clean Failure on Incorrect Credentials Without Unhandled Exceptions
- **Assumption challenged**: Logging in with incorrect password, wrong casing, empty password, or non-existent email must fail gracefully without throwing unhandled exceptions, breaking UI thread, or corrupting state under repeated rapid attempts.
- **Attack scenario**:
  1. Register valid account.
  2. Attempt login with wrong password via `LocalAuthSource.loginUser` (expects `AuthException('Kata sandi salah')`).
  3. Attempt login with wrong password casing (`passwordrawon123` vs `PasswordRawon123`).
  4. Attempt login via `AuthProvider.login` with wrong credentials.
  5. Simulate 5 consecutive brute-force failures in loop, followed by legitimate login.
  6. Attempt login with empty password and invalid email syntax.
- **Empirical observation**:
  - `LocalAuthSource.loginUser` threw `AuthException('Kata sandi salah')` on wrong passwords and casing mismatches.
  - `AuthProvider.login` caught all exceptions cleanly, returned `false`, reset `currentUser` to `null`, kept `isLoggedIn == false`, and populated `errorMessage = 'Kata sandi salah'`.
  - After 5 consecutive failed attempts, provider state remained stable and immediately accepted valid credentials.
  - Empty password was caught before hashing with `errorMessage = 'Kata sandi tidak boleh kosong'`.
  - Non-existent email resulted cleanly in `errorMessage = 'Email tidak terdaftar'`.
- **Blast radius**: Negligible (Protected).
- **Result**: **PASS**.

---

### [Low] Challenge 4: Session Persistence, App Re-Hydration, Stale State Recovery, and Clean Logout
- **Assumption challenged**: Session tokens and user state in `SharedPreferences` must persist accurately across cold app restarts, must not leak across sequential user logins, must be completely purged on logout, and must recover cleanly without crashing if storage is corrupted or points to a non-existent user.
- **Attack scenario**:
  1. Register user and inspect raw `SharedPreferences` keys (`isLoggedIn`, `currentUserId`, `userName`, `email`, `lastActiveAt`).
  2. Simulate cold app restart: instantiate a fresh `AuthProvider` and trigger `checkSession()`.
  3. Execute `authProvider.logout()` and verify low-level preferences keys are removed and `isLoggedIn == false`.
  4. Inject corrupted/stale session: manually write `isLoggedIn = true` with a ghost `currentUserId = 'usr_bogus_ghost_id'`, then trigger `checkSession()`.
  5. Sequential user login-logout isolation: User A logs in -> logs out -> User B logs in -> verify User B session has zero User A metadata.
- **Empirical observation**:
  - Raw session keys are set accurately on registration/login (`keyLastActiveAt` is a fresh ISO timestamp).
  - Fresh `AuthProvider` successfully hydrates `currentUser` matching registered user.
  - `logout()` completely purges `keyCurrentUserId`, `keyUserName`, `keyEmail`, `keyLastActiveAt`, and flips `keyIsLoggedIn` to `false`. Registered user records remain intact in database.
  - Stale session attack was handled gracefully: `checkSession()` detected that `getUserById('usr_bogus_ghost_id')` returned `null`, purged the orphan session keys from storage, and reset provider to unauthenticated without throwing.
  - User A and User B session transitions are strictly isolated with zero data cross-contamination.
- **Blast radius**: Negligible (Protected).
- **Result**: **PASS**.

---

## Stress Test Results

| # | Scenario | Expected Behavior | Actual Behavior | Result |
|---|----------|-------------------|-----------------|--------|
| 1 | Register duplicate email (exact) | Throws exact "Email ini telah terdaftar di perangkat ini" | Threw `AuthException('Email ini telah terdaftar di perangkat ini')` | **PASS** |
| 2 | Register duplicate email (uppercase) | Throws exact "Email ini telah terdaftar di perangkat ini" | Threw `AuthException('Email ini telah terdaftar di perangkat ini')` | **PASS** |
| 3 | Register duplicate email (whitespace) | Throws exact "Email ini telah terdaftar di perangkat ini" | Threw `AuthException('Email ini telah terdaftar di perangkat ini')` | **PASS** |
| 4 | AuthProvider duplicate registration | Returns false, sets exact error message | Returned `false`, set `errorMessage` verbatim | **PASS** |
| 5 | 10-user sequential duplicate flood | Rejects all 10 duplicate attempts | Rejected 10/10, store count remained 10 | **PASS** |
| 6 | SHA-256 digest length & regex | 64 lowercase hex characters | 64 chars matching `^[a-f0-9]{64}$` | **PASS** |
| 7 | Salt incorporation | Distinct from unsalted sha256 | Distinct from unsalted sha256 | **PASS** |
| 8 | Password non-plaintext check | Raw password never appears in storage | 0 occurrences in SharedPreferences JSON | **PASS** |
| 9 | toSafeJson() sanitization | passwordHash omitted | `passwordHash` omitted from map | **PASS** |
| 10 | Empty password hashing | ArgumentError thrown | Threw `ArgumentError('Password cannot be empty')` | **PASS** |
| 11 | Login incorrect password | Caught AuthException('Kata sandi salah') | Threw `AuthException('Kata sandi salah')` | **PASS** |
| 12 | Login password case mismatch | Fails with 'Kata sandi salah' | Threw `AuthException('Kata sandi salah')` | **PASS** |
| 13 | AuthProvider incorrect password | Returns false, sets errorMessage, no crash | Returned `false`, clean state | **PASS** |
| 14 | Brute-force rapid 5x failures | No state corruption, allows subsequent login | 5x failed cleanly, 6th valid login succeeded | **PASS** |
| 15 | Login non-existent email | Fails cleanly with 'Email tidak terdaftar' | Returned `false`, `errorMessage = 'Email tidak terdaftar'` | **PASS** |
| 16 | Session persistence & re-hydration | Restores user on cold start checkSession() | Restored user and session state | **PASS** |
| 17 | Logout session purge | Removes all session keys from storage | All 5 keys cleared, user accounts kept | **PASS** |
| 18 | Stale ghost session recovery | Purges invalid session, resets state safely | Stale keys wiped, clean unauthenticated state | **PASS** |

---

## Unchallenged Areas

- **UI Widget Rendering of Login / Register Forms**: Milestone 3 scope. Forms will be challenged when presentation widgets are built.
- **Biometric Authentication**: Out of scope per PRD/PROJECT.md (app uses purely offline credential hashing and SharedPreferences session management).
