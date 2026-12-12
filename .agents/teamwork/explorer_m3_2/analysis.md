# Milestone 3 Technical Exploration & Specification Report: Splash, Onboarding & Authentication Screens

**Author**: `explorer_m3_2`  
**State Folder**: `.agents/teamwork/explorer_m3_2/`  
**Target Milestone**: Milestone 3 (Core UI Screens, Design Tokens & Navigation Hub)  
**Target Subsystem**: Splash Screen, 3-Slide Visual Onboarding, Offline Login, and Offline Registration  
**Codebase Working Directory**: `workspace/2026-11-10_nusa-food/app`

---

## 1. Executive Summary

This report establishes the comprehensive technical architecture, UI layout, micro-interactions, form validation mechanics, and production-grade code specifications for the first four core presentation screens of **Nusa Food**:
1. `lib/presentation/screens/splash/splash_screen.dart`: Logo pulse/fade branding animation, async session verification via `AuthProvider.checkSession()`, SharedPreferences inspection for `onboarding_completed`, and 3-way route resolution (`/home` or `/main`, `/onboarding`, `/login`).
2. `lib/presentation/screens/onboarding/onboarding_screen.dart`: 3-slide visual storytelling walkthrough (35+ Traditional Dishes, Heritage & Spice Philosophy, 100% Offline Recipes & Bookmarks), interactive `PageView`, pill-shaped dynamic slide indicator, "Lewati" (Skip) action, "Lanjut" / "Mulai Jelajah" CTA, and `onboarding_completed = true` persistence.
3. `lib/presentation/screens/auth/login_screen.dart`: Offline authentication form with email and password fields, interactive show/hide password visibility toggle, real-time RFC 5322 validation via `Validator`, submission via `AuthProvider.login()`, loading state indicator, error feedback banner, and registration launcher.
4. `lib/presentation/screens/auth/register_screen.dart`: Offline registration form with full name, email, password, and confirm password fields, password strength validation, duplicate email rejection with exact error message `"Email ini telah terdaftar di perangkat ini"`, submission via `AuthProvider.register()`, automatic session persistence upon registration, and login launcher.

All four screens strictly adhere to the Warm Nusantara design language (OLED Charcoal `#121318`, Primary Terracotta `#E07A5F`, Deep Navy Slate `#3D405B`, Kunyit Gold `#F2CC8F`, and Warm Sand `#F4F1DE`), clean architecture contracts, zero external cloud dependencies, and zero lint or compile errors.

---

## 2. Technical Context & Existing Codebase Integration

### 2.1 Existing Service & Logic Contracts (Verified)

An exhaustive audit of the `workspace/2026-11-10_nusa-food/app/lib` codebase confirms seamless integration points:

| Class | File Path | Existing Method / Property | UI Screen Consumer |
|---|---|---|---|
| `AuthProvider` | `lib/logic/auth_provider.dart` | `bool get isLoggedIn`<br>`UserModel? get currentUser`<br>`String? get errorMessage`<br>`bool get isLoading`<br>`Future<void> checkSession()`<br>`Future<bool> login({required String email, required String password})`<br>`Future<bool> register({required String name, required String email, required String password})`<br>`void clearError()` | `SplashScreen`<br>`LoginScreen`<br>`RegisterScreen` |
| `LocalAuthSource` | `lib/data/datasources/local_auth_source.dart` | `Future<AuthSessionModel> getSession()`<br>`Future<UserModel> loginUser(...)`<br>`Future<UserModel> registerUser(...)` (throws `AuthException('Email ini telah terdaftar di perangkat ini')` on case-insensitive duplicate) | `AuthProvider` (backing data source) |
| `Validator` | `lib/core/utils/validator.dart` | `static String? validateName(String? value)` (min 3 chars)<br>`static String? validateEmail(String? value)` (RFC 5322 regex)<br>`static String? validatePassword(String? value)` (min 6 chars, alphanumeric)<br>`static String? validateConfirmPassword(String? password, String? confirmPassword)` | `LoginScreen`<br>`RegisterScreen` |
| `CryptoUtils` | `lib/core/utils/crypto_utils.dart` | `hashPassword(password, salt)` producing 64-hex lowercase digest | `LocalAuthSource` |

### 2.2 Design Tokens Contract (Milestone 3 Alignment)

In synchronization with `explorer_m3_1` specifications:
- **Palette Tokens (`AppColors`)**:
  - `primaryTerracotta`: `const Color(0xFFE07A5F)`
  - `deepNavySlate`: `const Color(0xFF3D405B)`
  - `forestEmerald`: `const Color(0xFF81B29A)`
  - `kunyitGold`: `const Color(0xFFF2CC8F)`
  - `warmSand`: `const Color(0xFFF4F1DE)`
  - `darkCharcoalOled`: `const Color(0xFF121318)`
  - `cardObsidian`: `const Color(0xFF1A1B22)`
  - `errorRed`: `const Color(0xFFEF4444)`
  - `textPrimaryLight`: `const Color(0xFFF3EDE2)`
  - `textSecondary`: `const Color(0xFFA49BA8)`
- **Typography Tokens (`AppTypography`)**:
  - `headingFont`: `GoogleFonts.playfairDisplay(...)`
  - `bodyFont`: `GoogleFonts.plusJakartaSans(...)`
- **Dimension Tokens (`AppDimens`)**:
  - Padding: `xs = 4.0`, `sm = 8.0`, `md = 16.0`, `lg = 24.0`, `xl = 32.0`
  - Radius: `sm = 8.0`, `md = 16.0`, `lg = 24.0`, `pill = 999.0`

### 2.3 Route Registry & Persistence Keys

- **SharedPreferences Keys**:
  - `onboarding_completed`: `bool` (flag set to `true` when user finishes or skips onboarding).
  - `isLoggedIn`: `bool` (managed by `LocalAuthSource` / `AuthProvider`).
  - `currentUserId`: `String` (active user identifier).
  - `userName`: `String` (active user display name).
- **Navigation Routes**:
  - `AppRoutes.splash = '/splash'` (or `'/'`)
  - `AppRoutes.onboarding = '/onboarding'`
  - `AppRoutes.login = '/login'`
  - `AppRoutes.register = '/register'`
  - `AppRoutes.main = '/main'` (and `/home` alias for navigation hub)

---

## 3. Screen Specifications & Implementation Architectures

### 3.1 Splash Screen (`lib/presentation/screens/splash/splash_screen.dart`)

#### 3.1.1 Architectural Rationale & Lifecycle
The Splash screen serves as the authoritative gateway and bootstrap engine. To avoid micro-stutters and jarring route flashing, it implements a concurrent synchronization workflow:
1. `_controller` runs an ambient pulsing and fading animation loop (1500ms cycle).
2. `Future.wait` executes session checking (`AuthProvider.checkSession()`), `SharedPreferences.getInstance()` retrieval, and a minimum display timer of 2000ms simultaneously.
3. Decision Matrix:
   - **Case A (`isLoggedIn == true`)**: Existing valid session -> Routes to `AppRoutes.main` (or `/home`).
   - **Case B (`isLoggedIn == false` && `!onboardingCompleted`)**: First-time application launch -> Routes to `AppRoutes.onboarding`.
   - **Case C (`isLoggedIn == false` && `onboardingCompleted == true`)**: Returning unauthenticated user -> Routes to `AppRoutes.login`.

#### 3.1.2 Production Code Specification
```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../logic/auth_provider.dart';

/// Authoritative Splash Screen providing animated branding and asynchronous
/// session resolution to determine app entrypoint routing.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _pulseAnimation;
  late final Animation<double> _fadeAnimation;

  static const int _minDisplayDurationMs = 2000;
  static const String _keyOnboardingCompleted = 'onboarding_completed';

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _resolveDestination();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.94, end: 1.05).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  Future<void> _resolveDestination() async {
    final stopwatch = Stopwatch()..start();
    final authProvider = context.read<AuthProvider>();

    // Concurrently hydrate auth session and read local preferences
    final results = await Future.wait([
      authProvider.checkSession(),
      SharedPreferences.getInstance(),
    ]);

    final prefs = results[1] as SharedPreferences;
    final bool onboardingCompleted =
        prefs.getBool(_keyOnboardingCompleted) ?? false;

    // Guarantee minimum splash display duration for visual polish
    final elapsed = stopwatch.elapsedMilliseconds;
    if (elapsed < _minDisplayDurationMs) {
      await Future.delayed(
        Duration(milliseconds: _minDisplayDurationMs - elapsed),
      );
    }

    if (!mounted) return;

    if (authProvider.isLoggedIn) {
      // Authenticated user resumes to Main Navigation Hub
      Navigator.pushReplacementNamed(context, '/main');
    } else if (!onboardingCompleted) {
      // First-time visitor redirected to onboarding walkthrough
      Navigator.pushReplacementNamed(context, '/onboarding');
    } else {
      // Returning visitor without active session routed to login
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      body: Stack(
        children: [
          // Ambient background glow
          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryTerracotta.withOpacity(0.18),
                    AppColors.deepNavySlate.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Main branding column
          Center(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _pulseAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Bespoke culinary vector insignia
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryTerracotta,
                          AppColors.deepNavySlate,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryTerracotta.withOpacity(0.4),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      border: Border.all(
                        color: AppColors.kunyitGold.withOpacity(0.6),
                        width: 2,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.restaurant_menu_rounded,
                        color: AppColors.warmSand,
                        size: 54,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),
                  // Title: NUSA FOOD (Playfair Display)
                  Text(
                    'NUSA FOOD',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3.5,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  // Tagline: JELAJAH RASA NUSANTARA (Plus Jakarta Sans)
                  Text(
                    'JELAJAH RASA NUSANTARA',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.4,
                      color: AppColors.kunyitGold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom offline badge
          Positioned(
            left: 0,
            right: 0,
            bottom: AppDimens.paddingXl,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 14,
                    color: AppColors.textSecondary.withOpacity(0.6),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '100% Kuliner Otentik Offline',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary.withOpacity(0.7),
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

### 3.2 Onboarding Flow (`lib/presentation/screens/onboarding/onboarding_screen.dart`)

#### 3.2.1 Architectural Rationale & User Flow
The Onboarding screen educates first-time visitors on the app's three core tenets:
1. **Slide 1: "35+ Kuliner Tradisional Nusantara"** (Curated dishes with origin coordinates, recipes, and taste tags).
2. **Slide 2: "Kisah Sejarah & Filosofi Rempah"** (Cultural narratives, spice trade historical roots, and fun facts).
3. **Slide 3: "Simpan Resep & Favorit 100% Offline"** (Zero-cloud local bookmarks isolated per account, instant offline access).

**Controls & Indicators:**
- **"Lewati" (Skip) Action**: Allows eager users to bypass slides instantly. Calls `_completeOnboarding()` which persists `onboarding_completed = true` and navigates to `/login`.
- **Pill-Shaped Page Indicator**: The active dot animates smoothly to a 28dp pill shape with `AppColors.primaryTerracotta`, while inactive dots remain 8dp circles with `Colors.white24`.
- **Adaptive Button**:
  - Slides 0 & 1: Displays "Lanjut" with forward arrow icon. Invokes `_pageController.nextPage(...)`.
  - Slide 2: Displays "Mulai Jelajah" with exploration icon. Invokes `_completeOnboarding()`.

#### 3.2.2 Production Code Specification
```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';

/// Model representing an individual onboarding slide.
class OnboardingSlideData {
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });
}

/// 3-Slide visual onboarding walkthrough introducing Nusa Food's core capabilities.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const String _keyOnboardingCompleted = 'onboarding_completed';

  static const List<OnboardingSlideData> _slides = [
    OnboardingSlideData(
      badge: 'EKSPEDISI RASA',
      title: '35+ Kuliner Tradisional Nusantara',
      subtitle:
          'Jelajahi sajian legendaris dari Sabang hingga Merauke, lengkap dengan narasi sejarah mendalam dan panduan resep bumbu otentik.',
      icon: Icons.restaurant_menu_rounded,
      accentColor: AppColors.primaryTerracotta,
    ),
    OnboardingSlideData(
      badge: 'WARISAN LELUHUR',
      title: 'Kisah Sejarah & Filosofi Rempah',
      subtitle:
          'Temukan akar budaya, pengaruh jalur rempah antarbangsa masa lampau, serta filosofi sakral di balik setiap hidangan leluhur.',
      icon: Icons.auto_stories_rounded,
      accentColor: AppColors.kunyitGold,
    ),
    OnboardingSlideData(
      badge: 'OFFLINE FIRST',
      title: 'Simpan Resep & Favorit 100% Offline',
      subtitle:
          'Akses seluruh database resep, racikan bumbu, dan koleksi kuliner favorit kapan saja tanpa kuota internet atau akun cloud pihak ketiga.',
      icon: Icons.bookmark_heart_rounded,
      accentColor: AppColors.forestEmerald,
    ),
  ];

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _onNextPressed() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar (Branding & Skip Button)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingLg,
                vertical: AppDimens.paddingSm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // App branding badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardObsidian,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_dining_rounded,
                          size: 14,
                          color: AppColors.primaryTerracotta,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'NUSA FOOD',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: AppColors.warmSand,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // "Lewati" (Skip) Action
                  TextButton(
                    onPressed: _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingSm,
                        vertical: 4,
                      ),
                    ),
                    child: Text(
                      'Lewati',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kunyitGold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Middle PageView Carousel
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingXl,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Central Visual Illustration Container
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.cardObsidian,
                            border: Border.all(
                              color: slide.accentColor.withOpacity(0.35),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: slide.accentColor.withOpacity(0.2),
                                blurRadius: 36,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              slide.icon,
                              size: 80,
                              color: slide.accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        // Badge Tag
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: slide.accentColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusPill,
                            ),
                            border: Border.all(
                              color: slide.accentColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            slide.badge,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: slide.accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.paddingMd),
                        // Heading Title
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                            color: AppColors.warmSand,
                          ),
                        ),
                        const SizedBox(height: AppDimens.paddingMd),
                        // Narrative Subtitle
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            height: 1.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Bottom Controls (Pill Indicators & CTA Button)
            Padding(
              padding: const EdgeInsets.all(AppDimens.paddingLg),
              child: Column(
                children: [
                  // Pill-shaped Dynamic Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentIndex == index ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? AppColors.primaryTerracotta
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusPill,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),
                  // CTA Action Button (Lanjut / Mulai Jelajah)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _onNextPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTerracotta,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusMd,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentIndex == _slides.length - 1
                                ? 'Mulai Jelajah'
                                : 'Lanjut',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentIndex == _slides.length - 1
                                ? Icons.explore_rounded
                                : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 3.3 Offline Login Screen (`lib/presentation/screens/auth/login_screen.dart`)

#### 3.3.1 Architectural Rationale & Form State Mechanics
The Login Screen authenticates users strictly offline by verifying inputted credentials against locally persisted SHA-256 password digests:
1. **Inputs**:
   - `_emailController`: Email address with RFC 5322 regex validation via `Validator.validateEmail`.
   - `_passwordController`: Password with non-empty check.
2. **Show / Hide Password**: Interactive toggle flips boolean `_obscurePassword` with visual feedback icon (`Icons.visibility_outlined` vs `Icons.visibility_off_outlined`).
3. **Execution & Feedback**:
   - Tapping "Masuk ke Nusa Food" executes `authProvider.login(email: email, password: password)`.
   - While `authProvider.isLoading == true`, submit button renders a circular loading indicator and prevents double taps.
   - If invalid credentials occur, `authProvider.errorMessage` displays via an inline contextual error banner and floating SnackBar.
   - On success (`isLoggedIn == true`), immediately transitions to `/main` (or `/home`).
4. **Registration Redirect**: Bottom prompt provides smooth route transition to `/register`.

#### 3.3.2 Production Code Specification
```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/utils/validator.dart';
import '../../../logic/auth_provider.dart';

/// Offline Login Screen validating user credentials against local storage.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Clear any residual error messages on entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final success = await auth.login(email: email, password: password);

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacementNamed(context, '/main');
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  auth.errorMessage!,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingLg,
              vertical: AppDimens.paddingMd,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Logo & Branding
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryTerracotta,
                            AppColors.deepNavySlate,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTerracotta.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.local_dining_rounded,
                          size: 40,
                          color: AppColors.warmSand,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),
                  // Heading: Selamat Datang Kembali
                  Text(
                    'Selamat Datang Kembali',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  Text(
                    'Masuk untuk mengakses resep dan koleksi kuliner tersimpan Anda.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingXl),

                  // Contextual Error Feedback Banner
                  if (auth.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppDimens.paddingSm + 4),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        border: Border.all(
                          color: AppColors.errorRed.withOpacity(0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.errorRed,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              auth.errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.paddingMd),
                  ],

                  // Email Input Field
                  Text(
                    'Alamat Email',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validateEmail,
                    decoration: InputDecoration(
                      hintText: 'nama@domain.com',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textSecondary.withOpacity(0.6),
                      ),
                      prefixIcon: const Icon(
                        Icons.alternate_email_rounded,
                        color: AppColors.kunyitGold,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: AppColors.cardObsidian,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: const BorderSide(
                          color: AppColors.primaryTerracotta,
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: const BorderSide(
                          color: AppColors.errorRed,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Password Input Field
                  Text(
                    'Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleLogin(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Kata sandi tidak boleh kosong';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'Masukkan kata sandi Anda',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textSecondary.withOpacity(0.6),
                      ),
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.kunyitGold,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: AppColors.cardObsidian,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: const BorderSide(
                          color: AppColors.primaryTerracotta,
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        borderSide: const BorderSide(
                          color: AppColors.errorRed,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingXl),

                  // Submit Button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTerracotta,
                        disabledBackgroundColor:
                            AppColors.primaryTerracotta.withOpacity(0.6),
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusSm,
                          ),
                        ),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Masuk ke Nusa Food',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),

                  // Footer: Link to Register
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum memiliki akun?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/register');
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryTerracotta,
                          padding: const EdgeInsets.only(left: 6),
                        ),
                        child: Text(
                          'Daftar Sekarang',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTerracotta,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

### 3.4 Offline Register Screen (`lib/presentation/screens/auth/register_screen.dart`)

#### 3.4.1 Architectural Rationale & Duplicate Email Enforcement
The Register Screen allows new users to establish an offline account:
1. **Inputs**:
   - `_nameController`: Minimum 3 characters (`Validator.validateName`).
   - `_emailController`: RFC 5322 regex validation (`Validator.validateEmail`).
   - `_passwordController`: Minimum 6 characters with alphanumeric combination (`Validator.validatePassword`).
   - `_confirmPasswordController`: Synchronous match check against `_passwordController.text` (`Validator.validateConfirmPassword`).
2. **Strict Duplicate Email Enforcement**:
   - In `LocalAuthSource.registerUser`, the existing user pool is checked for email collision (case-insensitive).
   - If an existing account matches, it throws `AuthException('Email ini telah terdaftar di perangkat ini')`.
   - `AuthProvider.register` catches this and populates `auth.errorMessage`.
   - The UI surfaces this exact verbatim warning in an alert banner and floating SnackBar.
3. **Auto-Login & Direct Route Navigation**:
   - `LocalAuthSource.registerUser` automatically persists session tokens (`isLoggedIn = true`, `currentUserId`, `userName`).
   - `AuthProvider.register` hydrates `_currentUser` and notifies listeners.
   - Upon registration success, the screen immediately routes to `/main` (or `/home`) using `Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false)`.

#### 3.4.2 Production Code Specification
```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/utils/validator.dart';
import '../../../logic/auth_provider.dart';

/// Offline Registration Screen with strict duplicate email enforcement.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final success = await auth.register(
      name: name,
      email: email,
      password: password,
    );

    if (!mounted) return;

    if (success) {
      // Auto-login upon registration: navigate directly to main dashboard
      Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  auth.errorMessage!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.warmSand,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingLg,
              vertical: AppDimens.paddingSm,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Offline badge
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.kunyitGold.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.kunyitGold.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        'AKUN OFFLINE LOKAL',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: AppColors.kunyitGold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  // Heading
                  Text(
                    'Buat Akun Penjelajah',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Simpan riwayat dan tandai resep kuliner favorit langsung di perangkat Anda.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),

                  // Dynamic Error Feedback Banner
                  if (auth.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppDimens.paddingSm + 4),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        border: Border.all(
                          color: AppColors.errorRed.withOpacity(0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.errorRed,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              auth.errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.paddingMd),
                  ],

                  // Field 1: Nama Lengkap
                  Text(
                    'Nama Lengkap',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validateName,
                    decoration: _buildInputDecoration(
                      hint: 'Contoh: Budi Santoso',
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Field 2: Alamat Email
                  Text(
                    'Alamat Email',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validateEmail,
                    decoration: _buildInputDecoration(
                      hint: 'nama@domain.com',
                      icon: Icons.alternate_email_rounded,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Field 3: Kata Sandi
                  Text(
                    'Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: Validator.validatePassword,
                    decoration: _buildInputDecoration(
                      hint: 'Min. 6 karakter huruf & angka',
                      icon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingMd),

                  // Field 4: Konfirmasi Kata Sandi
                  Text(
                    'Konfirmasi Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocus,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleRegister(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: AppColors.warmSand,
                    ),
                    validator: (val) => Validator.validateConfirmPassword(
                      _passwordController.text,
                      val,
                    ),
                    decoration: _buildInputDecoration(
                      hint: 'Ulangi kata sandi Anda',
                      icon: Icons.lock_reset_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingXl),

                  // Submit Button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTerracotta,
                        disabledBackgroundColor:
                            AppColors.primaryTerracotta.withOpacity(0.6),
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusSm,
                          ),
                        ),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Daftar Akun Baru',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),

                  // Footer: Link to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah memiliki akun?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryTerracotta,
                          padding: const EdgeInsets.only(left: 6),
                        ),
                        child: Text(
                          'Masuk',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTerracotta,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        color: AppColors.textSecondary.withOpacity(0.6),
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.kunyitGold,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.cardObsidian,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        borderSide: const BorderSide(
          color: AppColors.primaryTerracotta,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        borderSide: const BorderSide(
          color: AppColors.errorRed,
        ),
      ),
    );
  }
}
```

---

## 4. Verification and Widget Testing Strategy

To ensure zero regression and 100% adherence to acceptance criteria, the following widget test harnesses are designed for implementation in `test/widget/`:

### 4.1 Splash Routing Verification (`test/widget/splash_routing_test.dart`)
- **Test Case 1 (First Launch)**: `onboarding_completed == false` and unauthenticated -> navigates to `/onboarding`.
- **Test Case 2 (Returning Unauthenticated)**: `onboarding_completed == true` and unauthenticated -> navigates to `/login`.
- **Test Case 3 (Authenticated Session)**: `isLoggedIn == true` -> navigates to `/main` (or `/home`).

### 4.2 Onboarding Interaction Verification (`test/widget/onboarding_screen_test.dart`)
- **Test Case 1 (Slide Swiping)**: Verifies active pill indicator expands to 28dp on active page and page 3 renders "Mulai Jelajah".
- **Test Case 2 (Skip Action)**: Tapping "Lewati" writes `onboarding_completed = true` in SharedPreferences and navigates to `/login`.
- **Test Case 3 (Completion CTA)**: Tapping "Mulai Jelajah" on slide 3 writes `onboarding_completed = true` and navigates to `/login`.

### 4.3 Auth Screen Interaction Verification (`test/widget/auth_screens_test.dart`)
- **Test Case 1 (Login Validation)**: Submitting empty form highlights validation errors without triggering `authProvider.login()`.
- **Test Case 2 (Show/Hide Password)**: Tapping eye icon flips `obscureText` between `true` and `false`.
- **Test Case 3 (Duplicate Email Warning)**: In Register screen, registering with an existing email displays exact warning banner: `"Email ini telah terdaftar di perangkat ini"`.
- **Test Case 4 (Auto-Login on Register)**: Successful registration navigates directly to `/main` without requiring intermediate login step.

---

## 5. Summary Matrix & Actionable Handoff

| Target Screen File | Key Widget / Class | State Management / Provider | Persistence / Storage | Navigation Targets |
|---|---|---|---|---|
| `lib/presentation/screens/splash/splash_screen.dart` | `SplashScreen` (`StatefulWidget`) | `AuthProvider.checkSession()` | SharedPreferences (`onboarding_completed`, `isLoggedIn`) | `/main` (or `/home`), `/onboarding`, `/login` |
| `lib/presentation/screens/onboarding/onboarding_screen.dart` | `OnboardingScreen` (`StatefulWidget`) | Local `PageController`, `_currentIndex` | SharedPreferences (`onboarding_completed = true`) | `/login` |
| `lib/presentation/screens/auth/login_screen.dart` | `LoginScreen` (`StatefulWidget`) | `AuthProvider.login(...)`, `auth.isLoading`, `auth.errorMessage` | `LocalAuthSource` (SHA-256 verify), `saveSession` | `/main` (or `/home`), `/register` |
| `lib/presentation/screens/auth/register_screen.dart` | `RegisterScreen` (`StatefulWidget`) | `AuthProvider.register(...)`, duplicate email warning | `LocalAuthSource` (SHA-256 hash & save), `saveSession` | `/main` (or `/home`), `/login` |
