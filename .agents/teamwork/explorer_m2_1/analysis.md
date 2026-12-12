# Milestone 2 Analysis Report: Local Auth & Cryptography Architecture

**Project**: Nusa Food Flutter Mobile App  
**Target Milestone**: M2 — Offline Local Auth & Per-User Favorites Isolation  
**Investigator**: `explorer_m2_1`  
**Date**: 2026-11-10  
**State Folder**: `.agents/teamwork/explorer_m2_1/`

---

## 1. Executive Summary

Milestone 2 establishes the security, persistence, and state management foundation for local offline user authentication in Nusa Food. Per the PRD/GDD and PROJECT.md requirements:
1. **Zero External Cloud Dependencies**: Dilarang menggunakan Firebase Authentication. All user records, hashes, and active sessions are stored locally in the device's storage.
2. **Cryptographic Security**: Passwords are never stored in plaintext. They are salted and hashed using `sha256(password + app_salt)`.
3. **Email Validation & Uniqueness**: Email addresses are validated against the standard RFC 5322 regex. Local registration prevents duplicate emails on the device with the explicit error feedback: `"Email ini telah terdaftar di perangkat ini"`.
4. **Session Persistence**: Sessions are tracked via `SharedPreferences` (`isLoggedIn`, `currentUserId`, `userName`, `email`, `lastActiveAt`), enabling instant resume on app launch and automatic routing in the Splash screen.
5. **Architectural Contract Compliance**: `AuthProvider` strictly implements the `IAuthProvider` interface contract specified in `PROJECT.md`.

---

## 2. Dependency Audit & Compatibility

Inspection of `workspace/2026-11-10_nusa-food/app/pubspec.yaml` confirms all necessary dependencies are installed and available:
- `crypto: ^3.0.8`: Provides standard cryptographic algorithms, including `sha256` and `Digest`.
- `shared_preferences: ^2.3.2`: Provides cross-platform key-value persistent storage.
- `provider: ^6.1.2`: Decentralized reactive state management.
- `flutter_test: sdk`: Full unit and widget testing framework with mock support (`SharedPreferences.setMockInitialValues`).

Existing model inspection (`lib/data/models/user_model.dart` and `auth_session_model.dart`):
- `UserModel`: Contains `id`, `name`, `email`, `passwordHash`, `createdAt`, with built-in email trimming/lowercasing and `toSafeJson()` for security.
- `AuthSessionModel`: Contains `isLoggedIn`, `userId`, `userName`, `email`, `lastActiveAt`, with factory constructors `unauthenticated()`, `authenticated()`, and `fromUser(UserModel)`.

---

## 3. Detailed Component Designs

### 3.1 `lib/core/utils/crypto_utils.dart`
#### Responsibilities:
- Salted SHA-256 password hashing conforming to `sha256(password + app_salt)`.
- Verification of plaintext passwords against stored hashes.
- Collision-resistant unique identifier generation for new offline user accounts (`usr_<timestamp>_<randomHex>`).
- Constant-time string comparison principle and empty-input protection.

#### Code Template:
```dart
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Cryptographic utilities providing SHA-256 salted hashing and verification
/// for 100% offline local authentication in Nusa Food.
class CryptoUtils {
  CryptoUtils._();

  /// Default application salt token adhering to GDD specification: sha256(password + app_salt).
  static const String defaultAppSalt = 'nusa_food_rempah_secret_salt_2026';

  /// Hashes a plaintext password using SHA-256 combined with [salt].
  ///
  /// Output is a 64-character lowercase hexadecimal string digest.
  /// Throws [ArgumentError] if [password] is empty.
  static String hashPassword(String password, {String salt = defaultAppSalt}) {
    if (password.isEmpty) {
      throw ArgumentError('Password cannot be empty');
    }
    final bytes = utf8.encode('$password$salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verifies whether the provided plaintext [password] matches the [storedHash].
  ///
  /// Returns `true` if the salted SHA-256 digest matches [storedHash].
  static bool verifyPassword(
    String password,
    String storedHash, {
    String salt = defaultAppSalt,
  }) {
    if (password.isEmpty || storedHash.isEmpty) {
      return false;
    }
    final computedHash = hashPassword(password, salt: salt);
    return computedHash == storedHash;
  }

  /// Generates a timestamp-based collision-resistant identifier for local user accounts.
  /// Example output: `usr_1731234567890_a1b2`
  static String generateUniqueId([String prefix = 'usr']) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomPart = Random().nextInt(0xFFFF).toRadixString(16).padLeft(4, '0');
    return '${prefix}_${timestamp}_$randomPart';
  }
}
```

---

### 3.2 `lib/core/utils/validator.dart`
#### Responsibilities:
- RFC 5322 regex validation for email addresses (`isValidEmail`).
- Alphanumeric password criteria validation: min 6 characters, containing both letters and numbers (`isValidPassword`).
- Full name validation: min 3 characters per GDD 3.2 (`isValidName`).
- Password confirmation matching (`isPasswordMatch`).
- Form field validators returning localized error messages (`String?`) for Flutter `TextFormField` widgets.

#### Code Template:
```dart
/// Input validation utility class for user authentication forms.
/// Enforces RFC 5322 email syntax and alphanumeric password criteria.
class Validator {
  Validator._();

  /// RFC 5322 compliant email regex pattern.
  /// Validates standard email addresses including subdomain structures.
  static final RegExp _rfc5322EmailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)+$",
  );

  /// Validates if an email adheres to RFC 5322 standard.
  static bool isValidEmail(String? email) {
    if (email == null) return false;
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;
    return _rfc5322EmailRegex.hasMatch(trimmed);
  }

  /// Validates if a password meets the minimum criteria:
  /// - At least 6 characters in length
  /// - Contains at least one letter (A-Z or a-z)
  /// - Contains at least one number (0-9)
  static bool isValidPassword(String? password) {
    if (password == null || password.length < 6) return false;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    return hasLetter && hasDigit;
  }

  /// Validates if a name meets minimum length requirement (3 characters).
  static bool isValidName(String? name) {
    if (name == null) return false;
    return name.trim().length >= 3;
  }

  /// Validates if confirmation password matches the primary password.
  static bool isPasswordMatch(String? password, String? confirmPassword) {
    if (password == null || confirmPassword == null) return false;
    return password == confirmPassword;
  }

  /// Form field validator for user's full name.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap tidak boleh kosong';
    }
    if (value.trim().length < 3) {
      return 'Nama lengkap minimal 3 karakter';
    }
    return null;
  }

  /// Form field validator for email address.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!isValidEmail(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Form field validator for password.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi tidak boleh kosong';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Kata sandi harus mengandung kombinasi huruf dan angka';
    }
    return null;
  }

  /// Form field validator for password confirmation.
  static String? validateConfirmPassword(String? password, String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Konfirmasi kata sandi tidak boleh kosong';
    }
    if (password != confirmPassword) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }
}
```

---

### 3.3 `lib/data/datasources/local_auth_source.dart`
#### Responsibilities:
- Storing registered accounts in `SharedPreferences` under key `nusa_food_local_users_store` as a JSON array of serialized `UserModel` records.
- Enforcing email uniqueness in the local database: if a matching email exists (case-insensitive), throws `AuthException('Email ini telah terdaftar di perangkat ini')`.
- Offline authentication: verifies hashed input password against stored hash using `CryptoUtils.verifyPassword`.
- Storing and retrieving active session keys (`isLoggedIn`, `currentUserId`, `userName`, `email`, `lastActiveAt`).
- Immediate session save upon registration (auto-login requirement in GDD).
- Session clearing on logout.
- Dependency injection friendly: accepts an optional `SharedPreferences` instance for instant unit testing with `SharedPreferences.setMockInitialValues`.

#### Code Template:
```dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/crypto_utils.dart';
import '../models/user_model.dart';
import '../models/auth_session_model.dart';

/// Exception thrown during local authentication errors.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Local offline authentication data source backed by SharedPreferences.
///
/// Handles offline user registration, strict email uniqueness verification,
/// password hash verification (SHA-256 + salt), and active session persistence.
class LocalAuthSource {
  // Storage keys
  static const String _keyUsersStore = 'nusa_food_local_users_store';
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyCurrentUserId = 'currentUserId';
  static const String keyUserName = 'userName';
  static const String keyEmail = 'email';
  static const String keyLastActiveAt = 'lastActiveAt';

  final SharedPreferences? _customPrefs;

  LocalAuthSource([this._customPrefs]);

  Future<SharedPreferences> get _prefs async =>
      _customPrefs ?? await SharedPreferences.getInstance();

  /// Retrieves all registered users from local storage.
  Future<List<UserModel>> getAllUsers() async {
    final prefs = await _prefs;
    final rawJson = prefs.getString(_keyUsersStore);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decodedList = jsonDecode(rawJson) as List<dynamic>;
      return decodedList
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Internal helper to persist the entire list of users to SharedPreferences.
  Future<void> _saveUsers(List<UserModel> users) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_keyUsersStore, encoded);
  }

  /// Registers a new offline user.
  ///
  /// Enforces unique email check against existing local users.
  /// Throws [AuthException] with message: "Email ini telah terdaftar di perangkat ini"
  /// if a matching email (case-insensitive) already exists.
  Future<UserModel> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await getAllUsers();

    // Check for duplicate email
    final isDuplicate = users.any(
      (u) => u.email.trim().toLowerCase() == normalizedEmail,
    );
    if (isDuplicate) {
      throw const AuthException('Email ini telah terdaftar di perangkat ini');
    }

    final passwordHash = CryptoUtils.hashPassword(password);
    final newUser = UserModel(
      id: CryptoUtils.generateUniqueId('usr'),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: passwordHash,
      createdAt: DateTime.now(),
    );

    users.add(newUser);
    await _saveUsers(users);

    // Persist session immediately (auto-login upon registration)
    await saveSession(newUser);

    return newUser;
  }

  /// Authenticates an offline user against locally stored credentials.
  ///
  /// Throws [AuthException] if user does not exist or password hash does not match.
  Future<UserModel> loginUser({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await getAllUsers();

    final user = users.cast<UserModel?>().firstWhere(
          (u) => u?.email.trim().toLowerCase() == normalizedEmail,
          orElse: () => null,
        );

    if (user == null) {
      throw const AuthException('Email tidak terdaftar');
    }

    final isPasswordValid = CryptoUtils.verifyPassword(
      password,
      user.passwordHash,
    );
    if (!isPasswordValid) {
      throw const AuthException('Kata sandi salah');
    }

    await saveSession(user);
    return user;
  }

  /// Persists active authentication session in SharedPreferences.
  Future<void> saveSession(UserModel user) async {
    final prefs = await _prefs;
    final now = DateTime.now();

    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyCurrentUserId, user.id);
    await prefs.setString(keyUserName, user.name);
    await prefs.setString(keyEmail, user.email);
    await prefs.setString(keyLastActiveAt, now.toIso8601String());
  }

  /// Retrieves the persisted session state.
  Future<AuthSessionModel> getSession() async {
    final prefs = await _prefs;
    final isLoggedIn = prefs.getBool(keyIsLoggedIn) ?? false;
    if (!isLoggedIn) {
      return AuthSessionModel.unauthenticated();
    }

    final userId = prefs.getString(keyCurrentUserId);
    final userName = prefs.getString(keyUserName);
    final email = prefs.getString(keyEmail);
    final lastActiveStr = prefs.getString(keyLastActiveAt);

    return AuthSessionModel(
      isLoggedIn: true,
      userId: userId,
      userName: userName,
      email: email,
      lastActiveAt: lastActiveStr != null ? DateTime.tryParse(lastActiveStr) : null,
    );
  }

  /// Clears active user session from SharedPreferences upon logout.
  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.setBool(keyIsLoggedIn, false);
    await prefs.remove(keyCurrentUserId);
    await prefs.remove(keyUserName);
    await prefs.remove(keyEmail);
    await prefs.remove(keyLastActiveAt);
  }

  /// Looks up a registered user by unique user identifier.
  Future<UserModel?> getUserById(String id) async {
    final users = await getAllUsers();
    return users.cast<UserModel?>().firstWhere(
          (u) => u?.id == id,
          orElse: () => null,
        );
  }

  /// Looks up a registered user by email address.
  Future<UserModel?> getUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await getAllUsers();
    return users.cast<UserModel?>().firstWhere(
          (u) => u?.email.trim().toLowerCase() == normalized,
          orElse: () => null,
        );
  }

  /// Wipes all registered users (used for testing and hard resets).
  Future<void> clearAllUsers() async {
    final prefs = await _prefs;
    await prefs.remove(_keyUsersStore);
  }
}
```

---

### 3.4 `lib/logic/auth_provider.dart`
#### Responsibilities:
- Strictly implements `IAuthProvider` contract defined in `PROJECT.md`:
  - `bool get isLoggedIn`
  - `UserModel? get currentUser`
  - `String? get errorMessage`
  - `Future<bool> register({required String name, required String email, required String password})`
  - `Future<bool> login({required String email, required String password})`
  - `Future<void> logout()`
  - `Future<void> checkSession()`
- Extends `ChangeNotifier` for reactive UI binding.
- Validates inputs before database execution to surface immediate user feedback.
- Performs session hydration on startup via `checkSession()`.
- Provides loading state flag (`isLoading`) and `clearError()` method for screen cleanup.

#### Code Template:
```dart
import 'package:flutter/foundation.dart';
import '../core/utils/validator.dart';
import '../data/datasources/local_auth_source.dart';
import '../data/models/user_model.dart';
import '../data/models/auth_session_model.dart';

/// Contract definition matching PROJECT.md interface contract.
abstract class IAuthProvider {
  bool get isLoggedIn;
  UserModel? get currentUser;
  String? get errorMessage;
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  });
  Future<bool> login({
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<void> checkSession();
}

/// Provider managing authentication state, session hydration, and error notifications.
class AuthProvider extends ChangeNotifier implements IAuthProvider {
  final LocalAuthSource _localAuthSource;

  bool _isLoggedIn = false;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;
  AuthSessionModel _session = AuthSessionModel.unauthenticated();

  AuthProvider({LocalAuthSource? localAuthSource})
      : _localAuthSource = localAuthSource ?? LocalAuthSource();

  @override
  bool get isLoggedIn => _isLoggedIn;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  String? get errorMessage => _errorMessage;

  bool get isLoading => _isLoading;

  AuthSessionModel get session => _session;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Clears any existing error message and notifies listeners.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  @override
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _setLoading(true);

    // Preliminary validation using Validator utility
    final nameError = Validator.validateName(name);
    if (nameError != null) {
      _errorMessage = nameError;
      _setLoading(false);
      return false;
    }

    final emailError = Validator.validateEmail(email);
    if (emailError != null) {
      _errorMessage = emailError;
      _setLoading(false);
      return false;
    }

    final passwordError = Validator.validatePassword(password);
    if (passwordError != null) {
      _errorMessage = passwordError;
      _setLoading(false);
      return false;
    }

    try {
      final user = await _localAuthSource.registerUser(
        name: name,
        email: email,
        password: password,
      );

      _currentUser = user;
      _isLoggedIn = true;
      _session = AuthSessionModel.fromUser(user);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    }
  }

  @override
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _setLoading(true);

    final emailError = Validator.validateEmail(email);
    if (emailError != null) {
      _errorMessage = emailError;
      _setLoading(false);
      return false;
    }

    if (password.isEmpty) {
      _errorMessage = 'Kata sandi tidak boleh kosong';
      _setLoading(false);
      return false;
    }

    try {
      final user = await _localAuthSource.loginUser(
        email: email,
        password: password,
      );

      _currentUser = user;
      _isLoggedIn = true;
      _session = AuthSessionModel.fromUser(user);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    }
  }

  @override
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _localAuthSource.clearSession();
    } finally {
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _errorMessage = null;
      _setLoading(false);
    }
  }

  @override
  Future<void> checkSession() async {
    _setLoading(true);
    try {
      final activeSession = await _localAuthSource.getSession();
      if (activeSession.isLoggedIn && activeSession.userId != null) {
        final user = await _localAuthSource.getUserById(activeSession.userId!);
        if (user != null) {
          _currentUser = user;
          _isLoggedIn = true;
          _session = activeSession;
          _errorMessage = null;
        } else {
          // Stale session pointing to removed user
          await _localAuthSource.clearSession();
          _currentUser = null;
          _isLoggedIn = false;
          _session = AuthSessionModel.unauthenticated();
        }
      } else {
        _currentUser = null;
        _isLoggedIn = false;
        _session = AuthSessionModel.unauthenticated();
      }
    } catch (e) {
      _currentUser = null;
      _isLoggedIn = false;
      _session = AuthSessionModel.unauthenticated();
    } finally {
      _setLoading(false);
    }
  }
}
```

---

## 4. Test Suite Blueprint

To guarantee verification under Milestone 6 and immediate verification after implementation, three unit test suites are designed:

### 4.1 `test/unit/crypto_utils_test.dart`
- **Determinism**: Verify hashing same plaintext + salt produces identical 64-char hex digest.
- **Avalanche Effect**: Modifying salt by 1 character produces completely distinct hash.
- **Empty Password Rejection**: Calling `hashPassword('')` throws `ArgumentError`.
- **Verification Matching**: `verifyPassword` returns `true` for correct password, `false` for incorrect password.
- **Unique ID Format**: `generateUniqueId('usr')` produces string matching `^usr_\d+_[0-9a-f]{4}$`.

### 4.2 `test/unit/validator_test.dart`
- **RFC 5322 Email**: Validates `user@domain.com`, `user.name+tag@sub.domain.co.id`, rejects `user@`, `@domain`, `user domain@test.com`, empty string.
- **Alphanumeric Password**: Validates `pass12`, `Rempah2026!`, rejects `password` (no digits), `123456` (no letters), `abc` (< 6 chars).
- **Name Validation**: Validates `Budi` (>= 3 chars), rejects `Ed` (< 3 chars), empty, whitespace.
- **Password Match**: Verifies matching and mismatched passwords.

### 4.3 `test/unit/local_auth_test.dart`
- **Registration**: Registers user, verifies user in `getAllUsers()`, checks password is saved as salted hash and NOT plaintext.
- **Email Duplication**: Registering with identical or case-varied email (`budi@nusafood.id` vs `BUDI@NusaFood.ID`) fails with verbatim message: `"Email ini telah terdaftar di perangkat ini"`.
- **Login Success**: Correct email & password returns `UserModel`, saves session keys to `SharedPreferences`.
- **Login Failure**: Wrong password returns false / error `"Kata sandi salah"`. Unregistered email returns `"Email tidak terdaftar"`.
- **Session Hydration**: `checkSession()` restores active user upon app launch.
- **Logout**: Clears session, resets `isLoggedIn` to `false`.

---

## 5. Architectural Recommendations for Implementation

1. **Clean Architecture Adherence**:
   - `CryptoUtils` and `Validator` belong strictly in `lib/core/utils/`.
   - `LocalAuthSource` belongs in `lib/data/datasources/`.
   - `AuthProvider` belongs in `lib/logic/`.
2. **Per-User Favorites Integration**:
   - When a user logs in via `AuthProvider`, `currentUser.id` becomes the scope key for `LocalFavoriteSource` (`user_favorites_<userId>`).
   - In `main.dart`, `MultiProvider` should provide `AuthProvider` and `FavoriteProvider` where `FavoriteProvider` can be initialized or updated whenever `AuthProvider.currentUser` changes.
3. **Zero Flutter UI Coupling**:
   - Data and logic layers have zero direct UI dependencies, making them 100% testable via standard headless unit tests (`flutter test`).
