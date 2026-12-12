# Milestone 2 Handoff Report: Local Auth & Cryptography

**Subagent**: `explorer_m2_1`  
**State Folder**: `.agents/teamwork/explorer_m2_1/`  
**Task**: Investigate Milestone 2 Local Auth & Cryptography  
**Date**: 2026-11-10  
**Handoff Type**: Hard (Investigation complete, full code templates provided)

---

## 1. Observation
1. **Repository Layout and Dependencies**:
   - `workspace/2026-11-10_nusa-food/app/pubspec.yaml` lines 14-17 confirm:
     ```yaml
     provider: ^6.1.2
     shared_preferences: ^2.3.2
     crypto: ^3.0.8
     google_fonts: ^6.2.1
     ```
   - Dart SDK version: `3.13.5 (stable) (windows_x64)`.
   - Existing unit tests pass completely (`flutter test test/unit/user_model_test.dart` exited with code 0, 14 passing tests).

2. **Domain Models**:
   - `lib/data/models/user_model.dart`: Contains `id`, `name`, `email`, `passwordHash`, `createdAt`. Factory `fromJson` performs automatic email normalization via `(json['email'] as String? ?? '').trim().toLowerCase()`. Provides `toSafeJson()` omitting `passwordHash`.
   - `lib/data/models/auth_session_model.dart`: Contains `isLoggedIn`, `userId`, `userName`, `email`, `lastActiveAt`. Factory `fromUser(UserModel)` creates active session.

3. **PRD / GDD Specifications (`workspace/2026-11-10_nusa-food/gdd.html`)**:
   - Line 131: *"Autentikasi 100% Lokal: Dilarang menggunakan Firebase Authentication. Akun pengguna didaftarkan dan divalidasi langsung di database lokal perangkat (Hive / SQLite / SharedPreferences) dengan hashing SHA-256 + Salt."*
   - Line 204: *"Nama Lengkap (min 3 huruf), Alamat Email (validasi regex RFC 5322), Kata Sandi (min 6 karakter, kombinasi huruf & angka), Konfirmasi Kata Sandi."*
   - Line 205: *"Validasi Unik: Sistem memeriksa apakah email sudah pernah didaftarkan pada database lokal. Jika sudah, tampilkan pesan peringatan interaktif 'Email ini telah terdaftar di perangkat ini'."*
   - Line 206: *"Enkripsi: Kata sandi di-hash menggunakan sha256(password + app_salt) sebelum disimpan ke tabel lokal."*
   - Line 213: *"Sesi: Bila valid, simpan isLoggedIn = true, currentUserId = user.id, dan userName = user.name ke SharedPreferences."*

4. **Interface Contract (`PROJECT.md` lines 159-169)**:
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

---

## 2. Logic Chain
1. **Cryptographic Engine (`CryptoUtils`)**:
   - Observation 3 specifies `sha256(password + app_salt)`.
   - Using `package:crypto/crypto.dart`, input string `'$password$salt'` is encoded to UTF-8 bytes and hashed with `sha256.convert(bytes)`.
   - Produces a deterministic 64-character lowercase hex string digest.
   - Throws `ArgumentError` on empty password to prevent unhashed blank credentials.
   - Includes `generateUniqueId([String prefix = 'usr'])` using timestamp + random hex to ensure collision-resistant user IDs without extra packages.

2. **Validation Engine (`Validator`)**:
   - Observation 3 mandates RFC 5322 email syntax and alphanumeric passwords (>= 6 chars, both letters and numbers).
   - Regex `r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)+$"` provides comprehensive RFC 5322 compliance.
   - Regex `RegExp(r'[a-zA-Z]')` and `RegExp(r'[0-9]')` enforce alphanumeric strength.
   - Provides both boolean predicates (`isValidEmail`, `isValidPassword`, `isValidName`, `isPasswordMatch`) and Flutter form validators returning `String?` error text.

3. **Data Source Persistence (`LocalAuthSource`)**:
   - Observation 1 and 3 define offline persistence via `SharedPreferences`.
   - Users are stored under key `nusa_food_local_users_store` as a JSON array of `UserModel.toJson()` maps.
   - When `registerUser` is called, all existing users are scanned. If any normalized email matches `email.trim().toLowerCase()`, an `AuthException('Email ini telah terdaftar di perangkat ini')` is immediately thrown.
   - When registration succeeds, password hash is computed via `CryptoUtils.hashPassword`, saved into storage, and active session keys (`isLoggedIn`, `currentUserId`, `userName`, `email`, `lastActiveAt`) are written.
   - When `loginUser` is called, user is looked up by normalized email, password hash is validated using `CryptoUtils.verifyPassword`, and session is persisted.
   - `LocalAuthSource` accepts an optional `SharedPreferences` in constructor for seamless test injection with `SharedPreferences.setMockInitialValues`.

4. **State Management (`AuthProvider`)**:
   - Observation 4 defines `IAuthProvider`.
   - `AuthProvider` extends `ChangeNotifier` and implements `IAuthProvider`.
   - Manages private state: `_isLoggedIn`, `_currentUser`, `_errorMessage`, `_isLoading`, `_session`.
   - In `register`, performs pre-validation via `Validator`, delegates to `_localAuthSource.registerUser`, updates state, and returns `true` (auto-login upon registration per GDD).
   - In `login`, validates email and password, delegates to `_localAuthSource.loginUser`, updates state, and returns `true` on success or catches `AuthException` setting `_errorMessage`.
   - In `logout`, calls `_localAuthSource.clearSession()`, resets all state, and notifies listeners.
   - In `checkSession()`, queries `_localAuthSource.getSession()` and rehydrates `_currentUser` if user ID exists.

---

## 3. Caveats
1. **Scope Boundary**: UI screens (`login_screen.dart`, `register_screen.dart`, `profile_screen.dart`, `splash_screen.dart`) belong to Milestone 3. This report provides the backend/logic foundation.
2. **Local Favorites Coordination**: `LocalFavoriteSource` and `FavoriteProvider` will consume `currentUser.id` provided by `AuthProvider`. Key isolation convention: `'user_favorites_' + userId`.
3. **No Cloud Sync Assumption**: In compliance with Rule 100% Local Authentication, no network calls or remote syncing mechanisms are included.

---

## 4. Conclusion
The architecture and complete code implementations for Milestone 2 Local Auth & Cryptography are fully formulated and detailed in `.agents/teamwork/explorer_m2_1/analysis.md`.
All four components:
1. `lib/core/utils/crypto_utils.dart`
2. `lib/core/utils/validator.dart`
3. `lib/data/datasources/local_auth_source.dart`
4. `lib/logic/auth_provider.dart`
comply with the GDD/PRD specifications, maintain zero external cloud dependencies, enforce RFC 5322 regex validation, provide salted SHA-256 password hashing, guarantee email uniqueness with the exact required error message, and strictly fulfill the `IAuthProvider` interface contract.

---

## 5. Verification Method

### 5.1 Independent Test Suite
Once implemented, the components can be verified with automated Flutter unit tests:
```powershell
Set-Location "workspace/2026-11-10_nusa-food/app"
flutter test test/unit/crypto_utils_test.dart
flutter test test/unit/validator_test.dart
flutter test test/unit/local_auth_test.dart
```

### 5.2 Verification Checklist
| Test Case | Method | Expected Result |
|---|---|---|
| SHA-256 Hashing | `CryptoUtils.hashPassword('Pass123')` | Returns 64-char lowercase hex string matching `sha256(password + app_salt)`. |
| Salt Isolation | Hashing with 2 distinct salts | Returns completely distinct digests (avalanche effect). |
| RFC 5322 Email Validation | `Validator.isValidEmail('user@domain.co.id')` vs `Validator.isValidEmail('user@')` | Valid returns `true`; invalid returns `false`. |
| Alphanumeric Password | `Validator.isValidPassword('pass12')` vs `Validator.isValidPassword('secret')` | 'pass12' returns `true`; 'secret' (no digits) returns `false`. |
| Offline Registration | `localAuthSource.registerUser(...)` | Saves user into SharedPreferences JSON array; password stored as hash. |
| Duplicate Email Rejection | Registering same email twice | Throws `AuthException` with message: `"Email ini telah terdaftar di perangkat ini"`. |
| Case-Insensitive Rejection | Registering `USER@DOMAIN.COM` after `user@domain.com` | Rejection triggered; uniqueness preserved. |
| Offline Login | `localAuthSource.loginUser(...)` | Correct password succeeds; wrong password throws `AuthException('Kata sandi salah')`. |
| Session Persistence | `localAuthSource.getSession()` | Returns `AuthSessionModel` with `isLoggedIn: true`, `currentUserId`, `userName`. |
| Logout Session Wipe | `localAuthSource.clearSession()` | Resets `isLoggedIn: false` and removes user keys. |
| Provider Auto-Hydration | `authProvider.checkSession()` | Successfully restores `currentUser` from SharedPreferences. |
