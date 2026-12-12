# Forensic Audit Report: Milestone 2 (Offline Local Auth & Per-User Favorites Isolation)

**Target Codebase**: `workspace/2026-11-10_nusa-food/app`  
**Auditor**: `auditor_m2_1`  
**Timestamp**: 2026-11-10T06:30:00Z  
**Active Profile**: General Project (Flutter / Dart)  
**Governing Integrity Mode**: Development Mode (directly inferred from `ORIGINAL_REQUEST.md:8`)  
**Verdict**: **CLEAN**

---

## 1. Executive Summary

A comprehensive forensic integrity audit was conducted on Milestone 2 deliverables within `workspace/2026-11-10_nusa-food/app`. The audit focused on detecting prohibited patterns, including hardcoded test results, facade implementations, dummy stubs, cross-user data leakage, cryptographic bypasses, and trivial test tautologies.

All forensic checks passed without exceptions. The implementation uses genuine `SharedPreferences` persistence for both user accounts and favorite isolation, executes genuine salted SHA-256 cryptographic hashing via `package:crypto`, strictly enforces case-insensitive duplicate email rejection with exact error string matching, isolates favorites by user ID (`user_favorites_<userId>`), and features a robust 153-test suite with zero tautological assertions.

---

## 2. 2-Phase Forensic Investigation

### Phase 1: Mode-Agnostic Investigation (Observations)

| Category | Item Inspected | Direct Observation |
|---|---|---|
| **Storage Persistence** | `LocalAuthSource` (`lib/data/datasources/local_auth_source.dart`) | Implements full JSON serialization (`jsonDecode` / `jsonEncode`) reading and writing to SharedPreferences key `nusa_food_local_users_store`. Session state is persisted under keys `isLoggedIn`, `currentUserId`, `userName`, `email`, and `lastActiveAt`. No dummy in-memory maps or static bypasses are present. |
| **Favorite Isolation** | `LocalFavoriteSource` (`lib/data/datasources/local_favorite_source.dart`) | Partitions all bookmarks by key pattern `user_favorites_${userId.trim()}` via `prefs.getStringList` and `prefs.setStringList`. Enforces non-empty `userId` with `ArgumentError`. |
| **Password Security** | `CryptoUtils` (`lib/core/utils/crypto_utils.dart`) | Salted SHA-256 hashing via `sha256.convert(utf8.encode('$password$salt'))` with `defaultAppSalt = 'nusa_food_rempah_secret_salt_2026'`. Produces 64-character lowercase hex digest. Plaintext password is NEVER persisted in `UserModel` or stored in SharedPreferences. |
| **Email Validation** | `LocalAuthSource.registerUser` | Normalizes input via `.trim().toLowerCase()`, inspects all stored accounts in SharedPreferences, and throws exact `AuthException('Email ini telah terdaftar di perangkat ini')` when a duplicate is detected. |
| **Test Quality** | `test/unit/*.dart` | 153 automated tests executed. No trivial tautologies (`expect(true, isTrue)`) detected. Test suites assert specific cryptographic properties (avalanche effect, digest length, format), multi-user isolation invariants, and round-trip serialization. |
| **Artifact Check** | Workspace file audit | Searched for pre-populated `*.log`, `*result*`, `*output*` artifacts. Only internal Flutter engine hook caches in `.dart_tool` found. No fake verification logs or pre-recorded test outputs exist. |

### Phase 2: Mode-Specific Flagging (Development Mode)

From `ORIGINAL_REQUEST.md` (Line 8):
> `Integrity mode: development`

| Prohibited Pattern | Evaluation Under Development Mode | Status |
|---|:---:|:---:|
| **Hardcoded test results** | 🔴 Flag if present | **PASS** (None found) |
| **Facade implementations** | 🔴 Flag if present | **PASS** (All methods implement real logic) |
| **Fabricated verification outputs** | 🔴 Flag if present | **PASS** (No pre-baked logs) |
| **Copied core logic from external source** | ✅ Permitted in Dev Mode | **PASS** (Clean implementation) |
| **Used pre-built framework for core feature** | ✅ Permitted in Dev Mode | **PASS** (Standard Flutter & Provider used) |
| **Delegated core work to external tool** | ✅ Permitted in Dev Mode | **PASS** (Pure Dart/Flutter codebase) |

---

## 3. Detailed Forensic Check Results

### Check 1: Genuine SharedPreferences Storage (No Stubs / Facades)
- **Target Files**:
  - `lib/data/datasources/local_auth_source.dart`
  - `lib/data/datasources/local_favorite_source.dart`
- **Findings**:
  - `LocalAuthSource` constructs `_prefs` via `SharedPreferences.getInstance()` or injected custom instance.
  - `getAllUsers()` reads string from `_keyUsersStore` (`nusa_food_local_users_store`), deserializes each record to `UserModel.fromJson`, and returns dynamic `List<UserModel>`.
  - `_saveUsers()` serializes to JSON using `jsonEncode(users.map((u) => u.toJson()).toList())`.
  - `LocalFavoriteSource` reads and writes `List<String>` through `prefs.getStringList(key)` and `prefs.setStringList(key, currentSet.toList())`.
  - Both sources feature real persistence logic, error handling, and parameter validation.
- **Verdict**: **PASS**

### Check 2: Cryptographic Password Hashing (SHA-256 + Salt, No Plaintext Storage)
- **Target Files**:
  - `lib/core/utils/crypto_utils.dart`
  - `lib/data/models/user_model.dart`
  - `lib/data/datasources/local_auth_source.dart`
- **Findings**:
  - `CryptoUtils.hashPassword` calculates `sha256.convert(utf8.encode('$password$salt'))`.
  - Salt is non-empty (`'nusa_food_rempah_secret_salt_2026'`), resulting in distinct hashes from bare SHA-256.
  - In `LocalAuthSource.registerUser`:
    ```dart
    final passwordHash = CryptoUtils.hashPassword(password);
    final newUser = UserModel(
      id: CryptoUtils.generateUniqueId('usr'),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: passwordHash,
      createdAt: DateTime.now(),
    );
    ```
  - Plaintext `password` parameter is discarded immediately after hashing.
  - `UserModel` definition contains only `passwordHash`, omitting raw passwords.
  - `UserModel.toSafeJson()` explicitly strips `passwordHash` for security sanitization.
  - `UserModel.toString()` displays `UserModel(id: $id, name: $name, email: $email, createdAt: $createdAt)`, omitting hashes.
  - Raw SharedPreferences inspection confirmed zero instances of plaintext passwords stored.
- **Verdict**: **PASS**

### Check 3: Genuine Duplicate Email Rejection
- **Target Files**:
  - `lib/data/datasources/local_auth_source.dart`
  - `lib/logic/auth_provider.dart`
- **Findings**:
  - Registration normalizes input via `email.trim().toLowerCase()`.
  - Checks storage dynamically:
    ```dart
    final isDuplicate = users.any(
      (u) => u.email.trim().toLowerCase() == normalizedEmail,
    );
    if (isDuplicate) {
      throw const AuthException('Email ini telah terdaftar di perangkat ini');
    }
    ```
  - `AuthProvider.register` catches `AuthException` and exposes `e.message` as `errorMessage` while returning `false`.
  - Adversarial challenge test verified exact duplicate detection across uppercase, lowercase, mixed case, and whitespace padding variations across a pool of 10 sequential users.
- **Verdict**: **PASS**

### Check 4: Strict Per-User Favorites Isolation (QA-05 Invariant)
- **Target Files**:
  - `lib/data/datasources/local_favorite_source.dart`
  - `lib/logic/favorite_provider.dart`
- **Findings**:
  - Every storage key is constructed via `_getUserKey(String userId) => '$keyPrefix$cleanId'`.
  - An empty user ID throws `ArgumentError('User ID must not be empty')`.
  - `FavoriteProvider.loadFavorites(userId)` strictly binds to the provided `userId` and clears state if `userId` is empty.
  - `FavoriteProvider.clear()` purges in-memory cached favorites upon user logout.
  - Multi-user switching test proved: User A (Rendang) -> Logout -> User B (empty) -> User B (Pempek) -> Logout -> User A (only Rendang). No data leakage occurs.
- **Verdict**: **PASS**

### Check 5: Unit Test Suite Quality (Zero Tautologies)
- **Target Files**: `test/unit/*.dart`
- **Findings**:
  - Regex search for `expect(true, isTrue)`, `expect(false, isFalse)`, `expect(1, 1)` yielded 0 matches.
  - Tests verify mathematical and cryptographic properties (avalanche effect > 20 characters), exact exception types (`isA<AuthException>()`), error strings, and data layer state mutations.
- **Verdict**: **PASS**

### Check 6: Independent Build & Test Execution
- **Commands Executed**:
  1. `flutter analyze`
     - Result: `No issues found! (ran in 10.9s)` (Exit code 0).
  2. `flutter test`
     - Result: `00:07 +153: All tests passed!` (Exit code 0).
     - Coverage: 153 tests across 10 test suites (auth, crypto, validation, model serialization, provider state, and adversarial challenges).
- **Verdict**: **PASS**

---

## 4. Empirical Evidence

### Raw Command Outputs

#### 1. `flutter analyze`
```
Analyzing app...                                                
No issues found! (ran in 10.9s)
```

#### 2. `flutter test`
```
00:07 +153: All tests passed!
```

#### 3. Prohibited Pattern Scan (Placeholders & Stubs)
Command:
```powershell
Select-String -Path "workspace\2026-11-10_nusa-food\app\lib\*.dart", "workspace\2026-11-10_nusa-food\app\lib\**\*.dart" -Pattern "TODO|FIXME|unimplemented"
```
Output:
*(Empty - zero stubs or unimplemented tags in production codebase)*

#### 4. Pre-populated Log Artifact Scan
Command:
```powershell
Get-ChildItem -Recurse -File "workspace\2026-11-10_nusa-food\app" -Include "*.log", "*result*", "*output*"
```
Output:
`workspace\2026-11-10_nusa-food\app\.dart_tool\hooks_runner\objective_c\8e04c28b44\output.json`
*(Confirmed standard Flutter build tool internal cache; zero fake test result artifacts)*

---

## 5. Final Audit Verdict

```markdown
## Forensic Audit Report

**Work Product**: workspace/2026-11-10_nusa-food/app (Milestone 2)
**Profile**: General Project (Flutter / Dart)
**Integrity Mode**: Development Mode
**Verdict**: CLEAN

### Phase Results
- SharedPreferences Genuine Storage: PASS — Real persistent serialization in LocalAuthSource & LocalFavoriteSource
- SHA-256 Salted Password Hashing: PASS — Real crypto digest; zero plaintext passwords stored
- Duplicate Email Rejection: PASS — Normalized case-insensitive check against stored users
- Per-User Favorites Isolation: PASS — Key partitioned by user_favorites_<userId>; zero cross-user bleeding
- Assertion Authenticity: PASS — 153 tests with genuine deep assertions; zero tautologies
- Static Code Analysis: PASS — flutter analyze reported 0 issues
- Independent Test Execution: PASS — flutter test passed all 153 tests cleanly
```
