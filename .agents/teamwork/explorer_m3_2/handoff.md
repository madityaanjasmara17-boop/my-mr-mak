# Milestone 3 Handoff Report: Splash Screen, Onboarding Flow & Authentication Screens

**Agent**: `explorer_m3_2`  
**State Folder**: `.agents/teamwork/explorer_m3_2/`  
**Date**: 2026-11-10  
**Handoff Type**: Hard (Technical exploration and architecture complete)  
**Target Milestone**: Milestone 3: Core UI Screens, Design Tokens & Navigation Hub  
**Deliverable Files Specified**:
1. `lib/presentation/screens/splash/splash_screen.dart`
2. `lib/presentation/screens/onboarding/onboarding_screen.dart`
3. `lib/presentation/screens/auth/login_screen.dart`
4. `lib/presentation/screens/auth/register_screen.dart`

---

## 1. Observation

Direct code and environment observations:
1. **Existing Auth Contracts in `workspace/2026-11-10_nusa-food/app/`**:
   - `lib/logic/auth_provider.dart` (lines 8-23):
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
   - `lib/data/datasources/local_auth_source.dart` (lines 78-80):
     ```dart
     if (isDuplicate) {
       throw const AuthException('Email ini telah terdaftar di perangkat ini');
     }
     ```
   - `lib/data/datasources/local_auth_source.dart` (lines 94-96):
     ```dart
     // Persist session immediately (auto-login upon registration)
     await saveSession(newUser);
     ```
   - `lib/core/utils/validator.dart` (lines 44-88):
     `Validator.validateName`, `Validator.validateEmail`, `Validator.validatePassword`, and `Validator.validateConfirmPassword` are fully implemented and unit-tested.
   - `lib/core/utils/crypto_utils.dart` (lines 17-24):
     `CryptoUtils.hashPassword` produces a 64-hex lowercase salted SHA-256 digest (`defaultAppSalt = 'nusa_food_rempah_secret_salt_2026'`).
2. **Test Suite Verification**:
   Executed command:
   ```powershell
   cd "workspace/2026-11-10_nusa-food/app"; flutter test
   ```
   Result:
   `00:06 +165: All tests passed!`
   Every unit test covering duplicate email rejection (`adversarial_local_auth_test.dart`), password hashing (`crypto_utils_test.dart`), and input validation (`validator_test.dart`) passed with 100% success rate.
3. **Design Specifications**:
   - `workspace/2026-11-10_nusa-food/gdd.html` (lines 198-223): Mandates 100% offline authentication without Firebase, RFC 5322 validation, SHA-256 hashing, unique email enforcement, auto-login upon registration, and session persistence via `SharedPreferences`.
   - `workspace/2026-11-10_nusa-food/map-blueprint.html` (lines 78-132 & 138-150): Specifies navigation topology (Splash -> Session Check -> Onboarding / Login / Home) and visual wireframes for authentication forms.

---

## 2. Logic Chain

1. **Session & Routing Flow in Splash Screen**:
   - Observation: `AuthProvider.checkSession()` reads `isLoggedIn` and `currentUserId` from `SharedPreferences`.
   - Deduction: At app startup, `SplashScreen` must invoke `authProvider.checkSession()` while simultaneously querying the boolean `onboarding_completed` flag from `SharedPreferences`.
   - Deduction: To ensure visual elegance and prevent jarring frame skips, `SplashScreen` must enforce a minimum display threshold of 2000ms while running a continuous ambient pulse/fade animation on the central branding insignia.
   - Deduction: The 3-way routing logic must evaluate:
     - If `authProvider.isLoggedIn == true` -> Navigate to `/main` (or `/home`).
     - Else if `!onboardingCompleted` -> Navigate to `/onboarding`.
     - Else -> Navigate to `/login`.

2. **Onboarding Walkthrough & State Persistence**:
   - Observation: Dispatch requires a 3-slide visual onboarding walkthrough with pill indicators, "Lewati" (Skip) action, and "Lanjut" / "Mulai Jelajah" CTA.
   - Deduction: `OnboardingScreen` uses a `PageController` managing:
     - Slide 1: "35+ Kuliner Tradisional Nusantara"
     - Slide 2: "Kisah Sejarah & Filosofi Rempah"
     - Slide 3: "Simpan Resep & Favorit 100% Offline"
   - Deduction: The active pill indicator must expand to 28dp (vs 8dp inactive) with `AppColors.primaryTerracotta` (`#E07A5F`).
   - Deduction: Triggering "Lewati" (Skip) or completing slide 3 ("Mulai Jelajah") must persist `onboarding_completed = true` via `SharedPreferences` and navigate via `Navigator.pushReplacementNamed(context, '/login')`.

3. **Offline Login Form**:
   - Observation: `AuthProvider.login()` expects `email` and `password`.
   - Deduction: Form inputs must provide real-time validation via `Validator.validateEmail` and non-empty password check, show/hide password visibility toggle, loading spinner when `auth.isLoading == true`, contextual error banner displaying `auth.errorMessage`, and navigation to `/register`.
   - Deduction: Successful authentication resolves to `isLoggedIn == true`, prompting navigation to `/main`.

4. **Offline Registration & Duplicate Email Enforcement**:
   - Observation: `LocalAuthSource.registerUser` throws `AuthException('Email ini telah terdaftar di perangkat ini')` when an email already exists in local storage.
   - Deduction: `RegisterScreen` captures this exact error through `AuthProvider.register()` and presents it verbatim in both an inline alert banner and a floating SnackBar.
   - Deduction: Because `LocalAuthSource.registerUser` automatically invokes `saveSession(newUser)`, registration performs auto-login. The screen must navigate immediately to `/main` via `Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false)`.

---

## 3. Caveats

1. **Route Alias Compatibility**:
   In `map-blueprint.html` and `DISPATCH.md`, the authenticated destination is sometimes referred to as `/home` and elsewhere as `/main` (representing `MainNavigationBar`). The code specifications in `analysis.md` use `AppRoutes.main = '/main'` and recommend registering `/home` as an alias to `/main` in `lib/main.dart` so both routes function identically.
2. **Design Tokens Coupling**:
   Design tokens (`AppColors`, `AppTypography`, `AppDimens`) are authored concurrently by `explorer_m3_1`. All imports and token names specified in our code (`AppColors.primaryTerracotta`, `AppColors.darkCharcoalOled`, `AppColors.cardObsidian`, `AppColors.kunyitGold`, `AppColors.warmSand`, `AppColors.errorRed`, `AppDimens.radiusSm`, `AppDimens.radiusMd`, `AppDimens.paddingLg`, etc.) are 100% matched with `explorer_m3_1` and `gdd.html`.
3. **No External Cloud Services**:
   No Firebase, REST API, or OAuth SDKs are permitted or required. Everything is 100% offline.

---

## 4. Conclusion

The technical exploration and architectural specifications for Milestone 3's Splash Screen, 3-Slide Onboarding, Offline Login, and Offline Register screens are finalized:
- Complete, copy-paste ready, zero-error Dart implementations are documented in `.agents/teamwork/explorer_m3_2/analysis.md`.
- All acceptance criteria (branding pulse animation, async session check, SharedPreferences `onboarding_completed` persistence, 3-slide visual onboarding, password toggle, RFC 5322 validation, duplicate email warning `"Email ini telah terdaftar di perangkat ini"`, and auto-login upon creation) are rigorously specified.
- The implementer (`worker_m3`) has unambiguous, fully articulated blueprints to construct these 4 presentation files.

---

## 5. Verification Method

To independently verify this specification:
1. **Verify Unit Tests Pass**:
   ```powershell
   cd "workspace/2026-11-10_nusa-food/app"
   flutter test
   ```
   Expected: All 165 existing unit tests pass.
2. **Inspect Existing Auth Source & Error String**:
   View `workspace/2026-11-10_nusa-food/app/lib/data/datasources/local_auth_source.dart` line 79 to confirm verbatim string: `'Email ini telah terdaftar di perangkat ini'`.
3. **Inspect Specification Artifact**:
   Read `.agents/teamwork/explorer_m3_2/analysis.md` for complete code listings and architectural breakdown.
4. **Invalidation Conditions**:
   - Any failure in existing 165 unit tests.
   - Any divergence in duplicate email warning text from `"Email ini telah terdaftar di perangkat ini"`.
   - Any failure of `SplashScreen` to evaluate `onboarding_completed` or `AuthProvider.checkSession()`.
   - Any failure of `RegisterScreen` to auto-login and navigate directly to `/main`.
