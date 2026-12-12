# Technical Analysis & Architectural Specification: Milestone 3 Design Tokens, Theme, & Interactive Components

**Project:** Nusa Food Mobile Application (Flutter & Dart)  
**Milestone:** Milestone 3 — Core UI Screens, Design Tokens & Navigation Hub  
**Author:** explorer_m3_1  
**Date:** 2026-11-10  
**Target Path:** `workspace/2026-11-10_nusa-food/app`  

---

## 1. Executive Summary

Milestone 3 establishes the visual identity, design tokens, responsive typography, theme data, and core interactive components for the Nusa Food mobile application. Based on the Product Requirements Document (`gdd.html`), Visual Catalog (`visuals.html`), and Navigation Blueprint (`map-blueprint.html`), the visual design is inspired by Indonesia's culinary heritage ("Warm Nusantara" / "Rempah Nusantara").

This specification provides concrete, type-safe, and production-ready implementations for:
1. `lib/core/constants/app_colors.dart` — Complete Rempah Nusantara color tokens, surface elevations, text contrast tokens, status colors, and linear gradients.
2. `lib/core/constants/app_typography.dart` — Cohesive dual-typeface pairing of **Playfair Display** (editorial luxury serif for headers and culinary titles) and **Plus Jakarta Sans** (clean geometric sans-serif for UI, body, labels, and inputs) via `google_fonts: ^6.2.1`.
3. `lib/core/constants/app_dimens.dart` — Metric tokens covering spacing (4dp to 48dp), border radiuses (8dp to 999dp pill), icon sizes, component heights, shadows, and micro-interaction metrics.
4. `lib/core/theme/app_theme.dart` — Complete Material 3 `ThemeData` definitions for **Dark Mode** (default battery-saving `#121318` OLED) and **Light Mode** (`#F4F1DE` Warm Sand canvas).
5. `lib/presentation/widgets/custom_button.dart` — Reusable interactive button featuring the PRD-mandated **0.96x tap scale micro-interaction**, tactile haptic feedback, 5 visual variants (primary, secondary, outline, ghost, danger), 3 sizing options, loading spinner state, leading/trailing icon support, and accessibility considerations.

---

## 2. Review of Requirements & Design Foundations

### 2.1 The "Rempah Nusantara" Palette
From PRD Section 5 and Visual Catalog Section 1, the brand color tokens embody authentic Indonesian spices and architectural legacy:
- **Primary Terracotta (`#E07A5F`)**: Derived from red candi brick and dried chili pepper; applied to primary CTA buttons, active state indicators, active favorite heart icon, and focus borders.
- **Deep Navy Slate (`#3D405B`)**: Derived from aged cloves and deep indigo; applied to secondary buttons, card headers, contrast text, and dark navigation surfaces.
- **Forest Emerald (`#81B29A`)**: Derived from fresh banana leaves and pandan; applied to freshness badges, success indicators, and region chips.
- **Kunyit Gold (`#F2CC8F`)**: Derived from fresh turmeric and star anise; applied to culinary rating stars, "Bintang 5" quality badges, and culinary highlight tags.
- **Warm Sand (`#F4F1DE`)**: Derived from traditional *kertas dluwang* (traditional Javanese tree bark paper); serves as the light theme scaffold canvas.
- **Dark Charcoal OLED (`#121318`)**: Pure midnight background optimized for modern AMOLED/OLED displays, providing deep luxury contrast and battery savings.
- **Card Obsidian (`#1A1B22`) & Elevated Obsidian (`#242631`)**: Multi-tiered dark surfaces for culinary cards, dialogs, bottom sheets, and form fields.

### 2.2 Dual-Typeface System
From GDD Section 5:
- **Playfair Display (Google Fonts)**: High-contrast transitional serif designed by Claus Eggers Sørensen. Evokes high-end culinary menus, Michelin-star dining, and cultural authenticity. Used for screen titles, dish names, and section headers.
- **Plus Jakarta Sans (Google Fonts)**: Modern geometric sans-serif designed by Gumpita Rahayu / Tokotype. Optimized for digital screens with generous x-height and open apertures, ensuring effortless readability for recipes, ingredients, and dense narrative history.

### 2.3 Interactive Micro-Interaction Contract
From GDD Section 5 ("Standar Interaktivitas & Anti-Template"):
- **Haptic & Scale Feedback**: Every button pressed MUST respond with a smooth scale reduction to **0.96x** (`buttonPressedScale = 0.96`) and a subtle haptic vibration (`HapticFeedback.lightImpact()`).
- Duration: 120ms to 150ms with `Curves.easeInOut`.
- Scale must reset cleanly on pointer release or cancellation, without getting stuck.

---

## 3. Detailed Architectural Specifications & Code Blueprints

### 3.1 `lib/core/constants/app_colors.dart`

#### Design Architecture
- Private constructor `AppColors._()` to prevent instantiation.
- Strictly immutable `static const Color` values for compile-time tree-shaking and zero runtime allocation overhead.
- Includes pre-built linear gradients matching GDD banner specifications (`heroGradient`, `primaryButtonGradient`, `goldBadgeGradient`, `shimmerDarkGradient`).

#### Complete Code Specification
```dart
import 'package:flutter/material.dart';

/// Design tokens for the "Rempah Nusantara" color palette of Nusa Food.
///
/// Derived from Indonesian heritage spices, traditional architecture, and natural ingredients:
/// - Terracotta (#E07A5F): Candi brick & chili spice, primary brand accent.
/// - Deep Navy Slate (#3D405B): Clove & deep indigo, secondary contrasting tone.
/// - Forest Emerald (#81B29A): Banana leaf & fresh herbs, accent and success badge.
/// - Kunyit Gold (#F2CC8F): Turmeric & star anise, rating and highlight accent.
/// - Warm Sand (#F4F1DE): Traditional dluwang paper, light mode background.
/// - Dark Charcoal OLED (#121318): Battery-saving midnight OLED dark background.
/// - Card Obsidian (#1A1B22): Elevated card and container background.
class AppColors {
  AppColors._();

  // --- Core Rempah Brand Palette ---
  static const Color primaryTerracotta = Color(0xFFE07A5F);
  static const Color primaryTerracottaDark = Color(0xFFC9654B);
  static const Color primaryTerracottaLight = Color(0xFFF4A28C);

  static const Color deepNavySlate = Color(0xFF3D405B);
  static const Color deepNavySlateDark = Color(0xFF2B2D42);
  static const Color deepNavySlateLight = Color(0xFF545775);

  static const Color forestEmerald = Color(0xFF81B29A);
  static const Color forestEmeraldDark = Color(0xFF679B82);
  static const Color forestEmeraldLight = Color(0xFFA5C9B7);

  static const Color kunyitGold = Color(0xFFF2CC8F);
  static const Color kunyitGoldDark = Color(0xFFD97706);
  static const Color kunyitGoldLight = Color(0xFFFDE8C4);

  // --- Canvas & Surfaces ---
  static const Color warmSand = Color(0xFFF4F1DE);
  static const Color warmSandDark = Color(0xFFEAE5C8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceLightSecondary = Color(0xFFFAF8F0);

  static const Color darkCharcoal = Color(0xFF121318);
  static const Color cardObsidian = Color(0xFF1A1B22);
  static const Color elevatedObsidian = Color(0xFF242631);
  static const Color surfaceDarkHigher = Color(0xFF2E303D);

  // --- Text Colors (Dark Mode) ---
  static const Color textDarkPrimary = Color(0xFFF3EDE2);
  static const Color textDarkSecondary = Color(0xFFA29BAA);
  static const Color textDarkTertiary = Color(0xFF6B6675);

  // --- Text Colors (Light Mode) ---
  static const Color textLightPrimary = Color(0xFF1E1B18);
  static const Color textLightSecondary = Color(0xFF5D5A60);
  static const Color textLightTertiary = Color(0xFF9E9B96);

  // --- Functional & Status Colors ---
  static const Color error = Color(0xFFE63946);
  static const Color success = Color(0xFF81B29A);
  static const Color warning = Color(0xFFF2CC8F);
  static const Color info = Color(0xFF457B9D);
  static const Color heartActive = Color(0xFFE07A5F);
  static const Color heartInactive = Color(0xFFA29BAA);

  // --- Borders & Dividers ---
  static const Color borderDark = Color(0x1AFFFFFF); // 10% white
  static const Color borderDarkFocused = Color(0x66E07A5F); // 40% Terracotta
  static const Color borderLight = Color(0x1F000000); // 12% black
  static const Color borderLightFocused = Color(0x66E07A5F);

  // --- Gradients ---
  /// Hero banner gradient pairing subtle Terracotta with Deep Slate
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x26E07A5F), // 15% Terracotta
      Color(0x333D405B), // 20% Deep Navy Slate
    ],
  );

  /// Primary action gradient for luxury CTA buttons
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFE07A5F),
      Color(0xFFC9654B),
    ],
  );

  /// Gold rating badge gradient for "Bintang 5" chips
  static const LinearGradient goldBadgeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF59E0B),
      Color(0xFFD97706),
    ],
  );

  /// Card dark gradient with subtle depth
  static const LinearGradient cardDarkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1E202A),
      Color(0xFF15161C),
    ],
  );

  /// Shimmer copper-gold gradient for skeleton loaders
  static const LinearGradient shimmerDarkGradient = LinearGradient(
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
    stops: [0.1, 0.5, 0.9],
    colors: [
      Color(0xFF1A1B22),
      Color(0xFF2C2723), // Warm copper reflection
      Color(0xFF1A1B22),
    ],
  );
}
```

---

### 3.2 `lib/core/constants/app_typography.dart`

#### Design Architecture
- Utilizes `google_fonts: ^6.2.1` to dynamically fetch or bundle `Playfair Display` and `Plus Jakarta Sans`.
- Provides static style methods with optional `color` override parameters.
- Provides comprehensive Material 3 `TextTheme` generators (`createTextTheme`, `darkTextTheme`, `lightTextTheme`) for seamless integration with `ThemeData`.
- Fallback fonts configured to guarantee graceful degradation in offline environments.

#### Complete Code Specification
```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography system for Nusa Food.
///
/// Harmonious pairing of:
/// - Playfair Display: Classical editorial serif for culinary titles, headers, and hero headlines.
/// - Plus Jakarta Sans: Highly legible modern geometric sans-serif for UI, body, buttons, and captions.
class AppTypography {
  AppTypography._();

  // --- Font Family Getters ---
  static String get headlineFontFamily =>
      GoogleFonts.playfairDisplay().fontFamily ?? 'Playfair Display';

  static String get bodyFontFamily =>
      GoogleFonts.plusJakartaSans().fontFamily ?? 'Plus Jakarta Sans';

  // --- Base Display Styles (Playfair Display) ---
  static TextStyle displayLarge({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 32.0,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle displayMedium({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 28.0,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle displaySmall({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 24.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  // --- Headline Styles ---
  static TextStyle headlineLarge({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 22.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  static TextStyle headlineMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: color,
      );

  static TextStyle headlineSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  // --- Title Styles ---
  static TextStyle titleLarge({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 20.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  static TextStyle titleMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  static TextStyle titleSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  // --- Body Styles (Plus Jakarta Sans) ---
  static TextStyle bodyLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12.0,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color,
      );

  // --- Label Styles (Buttons, Chips, Badges) ---
  static TextStyle labelLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.3,
        color: color,
      );

  static TextStyle labelMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12.0,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color,
      );

  static TextStyle labelSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 11.0,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.5,
        color: color,
      );

  // --- Material 3 TextTheme Generators ---
  static TextTheme createTextTheme({
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    return TextTheme(
      displayLarge: displayLarge(color: primaryTextColor),
      displayMedium: displayMedium(color: primaryTextColor),
      displaySmall: displaySmall(color: primaryTextColor),
      headlineLarge: headlineLarge(color: primaryTextColor),
      headlineMedium: headlineMedium(color: primaryTextColor),
      headlineSmall: headlineSmall(color: primaryTextColor),
      titleLarge: titleLarge(color: primaryTextColor),
      titleMedium: titleMedium(color: primaryTextColor),
      titleSmall: titleSmall(color: secondaryTextColor),
      bodyLarge: bodyLarge(color: primaryTextColor),
      bodyMedium: bodyMedium(color: secondaryTextColor),
      bodySmall: bodySmall(color: secondaryTextColor),
      labelLarge: labelLarge(color: primaryTextColor),
      labelMedium: labelMedium(color: secondaryTextColor),
      labelSmall: labelSmall(color: secondaryTextColor),
    );
  }

  static TextTheme get darkTextTheme => createTextTheme(
        primaryTextColor: AppColors.textDarkPrimary,
        secondaryTextColor: AppColors.textDarkSecondary,
      );

  static TextTheme get lightTextTheme => createTextTheme(
        primaryTextColor: AppColors.textLightPrimary,
        secondaryTextColor: AppColors.textLightSecondary,
      );
}
```

---

### 3.3 `lib/core/constants/app_dimens.dart`

#### Design Architecture
- Private constructor `AppDimens._()`.
- Provides numerical tokens and pre-constructed `EdgeInsets`, `BorderRadius`, and `BoxShadow` constants to eliminate duplicate allocations across widget rebuilds.
- Explicitly registers micro-interaction constants (`buttonPressedScale = 0.96`, `buttonScaleDuration = 120ms`, `heartBeatDuration = 350ms`).

#### Complete Code Specification
```dart
import 'package:flutter/material.dart';

/// Spacing, dimensions, border radii, elevations, and layout tokens for Nusa Food.
class AppDimens {
  AppDimens._();

  // --- Base Spacing Units ---
  static const double padding2xs = 2.0;
  static const double paddingXs = 4.0;
  static const double paddingSm = 8.0;
  static const double paddingMd = 16.0;
  static const double paddingLg = 24.0;
  static const double paddingXl = 32.0;
  static const double padding2xl = 48.0;

  // --- Pre-constructed EdgeInsets ---
  static const EdgeInsets edgeInsetsZero = EdgeInsets.zero;
  static const EdgeInsets edgeInsetsXs = EdgeInsets.all(paddingXs);
  static const EdgeInsets edgeInsetsSm = EdgeInsets.all(paddingSm);
  static const EdgeInsets edgeInsetsMd = EdgeInsets.all(paddingMd);
  static const EdgeInsets edgeInsetsLg = EdgeInsets.all(paddingLg);
  static const EdgeInsets edgeInsetsXl = EdgeInsets.all(paddingXl);

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: paddingMd,
    vertical: paddingSm,
  );

  static const EdgeInsets screenPaddingHorizontal = EdgeInsets.symmetric(
    horizontal: paddingMd,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(paddingMd);
  static const EdgeInsets cardPaddingSmall = EdgeInsets.all(paddingSm);

  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: 14.0,
    vertical: 8.0,
  );

  static const EdgeInsets buttonPaddingSm = EdgeInsets.symmetric(
    horizontal: 14.0,
    vertical: 8.0,
  );

  static const EdgeInsets buttonPaddingMd = EdgeInsets.symmetric(
    horizontal: 20.0,
    vertical: 12.0,
  );

  static const EdgeInsets buttonPaddingLg = EdgeInsets.symmetric(
    horizontal: 24.0,
    vertical: 16.0,
  );

  // --- Border Radii ---
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radius2xl = 28.0;
  static const double radiusPill = 999.0;

  // --- Pre-constructed BorderRadius ---
  static const BorderRadius borderRadiusXs = BorderRadius.all(Radius.circular(radiusXs));
  static const BorderRadius borderRadiusSm = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius borderRadiusMd = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius borderRadiusLg = BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius borderRadiusXl = BorderRadius.all(Radius.circular(radiusXl));
  static const BorderRadius borderRadius2xl = BorderRadius.all(Radius.circular(radius2xl));
  static const BorderRadius borderRadiusPill = BorderRadius.all(Radius.circular(radiusPill));

  // --- Component Specific Heights & Sizes ---
  static const double buttonHeightSm = 36.0;
  static const double buttonHeightMd = 48.0;
  static const double buttonHeightLg = 54.0;

  static const double inputHeight = 52.0;
  static const double navBarHeight = 72.0;
  static const double carouselHeight = 190.0;
  static const double foodCardAspectRatio = 4 / 3;
  static const double detailHeaderHeight = 340.0;
  static const double heartButtonSize = 48.0;
  static const double avatarSize = 44.0;
  static const double avatarSizeLarge = 80.0;

  // --- Icon Sizes ---
  static const double iconXs = 14.0;
  static const double iconSm = 18.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;

  // --- Micro-interaction Tokens ---
  static const double buttonPressedScale = 0.96;
  static const Duration buttonScaleDuration = Duration(milliseconds: 120);
  static const Curve buttonScaleCurve = Curves.easeInOut;

  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration heartBeatDuration = Duration(milliseconds: 350);

  // --- Shadows ---
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x1F000000), // 12% black
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> floatingNavShadow = [
    BoxShadow(
      color: Color(0x4D000000), // 30% black
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> buttonPrimaryShadow = [
    BoxShadow(
      color: Color(0x40E07A5F), // 25% Terracotta glow
      blurRadius: 14,
      offset: Offset(0, 5),
    ),
  ];

  static const List<BoxShadow> modalShadow = [
    BoxShadow(
      color: Color(0x66000000), // 40% black
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}
```

---

### 3.4 `lib/core/theme/app_theme.dart`

#### Design Architecture
- Configures comprehensive Material 3 `ThemeData` for `darkTheme` (default) and `lightTheme`.
- Integrates `SystemUiOverlayStyle` in `AppBarTheme` to ensure status bar transparency and correct icon brightness.
- Sets `scaffoldBackgroundColor`, `colorScheme`, `cardTheme`, `chipTheme`, `inputDecorationTheme`, `dialogTheme`, `bottomSheetTheme`, and `snackBarTheme`.

#### Complete Code Specification
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';
import '../constants/app_typography.dart';

/// AppTheme manages the dark (default OLED) and light theme definitions
/// tailored for Nusa Food.
class AppTheme {
  AppTheme._();

  // ==========================================
  // DARK THEME (Default Michelin-star OLED)
  // ==========================================
  static ThemeData get darkTheme {
    final textTheme = AppTypography.darkTextTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkCharcoal,
      primaryColor: AppColors.primaryTerracotta,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.primaryTerracotta,
        onPrimary: Colors.white,
        primaryContainer: Color(0x26E07A5F),
        onPrimaryContainer: AppColors.primaryTerracottaLight,
        secondary: AppColors.deepNavySlate,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.deepNavySlateDark,
        onSecondaryContainer: AppColors.deepNavySlateLight,
        tertiary: AppColors.forestEmerald,
        onTertiary: Colors.white,
        tertiaryContainer: Color(0x2681B29A),
        onTertiaryContainer: AppColors.forestEmeraldLight,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.cardObsidian,
        onSurface: AppColors.textDarkPrimary,
        surfaceContainerHighest: AppColors.elevatedObsidian,
        outline: AppColors.borderDark,
      ),
      textTheme: textTheme,
      fontFamily: AppTypography.bodyFontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkCharcoal,
        foregroundColor: AppColors.textDarkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: AppTypography.titleLarge(color: AppColors.textDarkPrimary),
        iconTheme: const IconThemeData(
          color: AppColors.textDarkPrimary,
          size: AppDimens.iconMd,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.cardObsidian,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusLg,
          side: const BorderSide(color: AppColors.borderDark, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cardObsidian,
        selectedColor: AppColors.primaryTerracotta,
        disabledColor: AppColors.cardObsidian.withOpacity(0.5),
        labelStyle: AppTypography.labelMedium(color: AppColors.textDarkSecondary),
        secondaryLabelStyle: AppTypography.labelMedium(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusPill,
          side: const BorderSide(color: AppColors.borderDark, width: 1.0),
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardObsidian,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTypography.bodyMedium(color: AppColors.textDarkTertiary),
        labelStyle: AppTypography.bodyMedium(color: AppColors.textDarkSecondary),
        border: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.primaryTerracotta, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.elevatedObsidian,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusXl,
          side: const BorderSide(color: AppColors.borderDark),
        ),
        titleTextStyle: AppTypography.headlineSmall(color: AppColors.textDarkPrimary),
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textDarkSecondary),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardObsidian,
        modalBackgroundColor: AppColors.cardObsidian,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusXl)),
        ),
        elevation: 16,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.elevatedObsidian,
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textDarkPrimary),
        actionTextColor: AppColors.primaryTerracotta,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusMd,
          side: const BorderSide(color: AppColors.borderDark),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDark,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ==========================================
  // LIGHT THEME (Warm Sand Canvas)
  // ==========================================
  static ThemeData get lightTheme {
    final textTheme = AppTypography.lightTextTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.warmSand,
      primaryColor: AppColors.primaryTerracotta,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primaryTerracotta,
        onPrimary: Colors.white,
        primaryContainer: Color(0x26E07A5F),
        onPrimaryContainer: AppColors.primaryTerracottaDark,
        secondary: AppColors.deepNavySlate,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.deepNavySlateLight,
        onSecondaryContainer: AppColors.deepNavySlateDark,
        tertiary: AppColors.forestEmerald,
        onTertiary: Colors.white,
        tertiaryContainer: Color(0x2681B29A),
        onTertiaryContainer: AppColors.forestEmeraldDark,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.surfaceLight,
        onSurface: AppColors.textLightPrimary,
        surfaceContainerHighest: AppColors.surfaceLightSecondary,
        outline: AppColors.borderLight,
      ),
      textTheme: textTheme,
      fontFamily: AppTypography.bodyFontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmSand,
        foregroundColor: AppColors.textLightPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        titleTextStyle: AppTypography.titleLarge(color: AppColors.textLightPrimary),
        iconTheme: const IconThemeData(
          color: AppColors.textLightPrimary,
          size: AppDimens.iconMd,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surfaceLight,
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusLg,
          side: const BorderSide(color: AppColors.borderLight, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceLightSecondary,
        selectedColor: AppColors.primaryTerracotta,
        disabledColor: AppColors.surfaceLight.withOpacity(0.5),
        labelStyle: AppTypography.labelMedium(color: AppColors.textLightSecondary),
        secondaryLabelStyle: AppTypography.labelMedium(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusPill,
          side: const BorderSide(color: AppColors.borderLight, width: 1.0),
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTypography.bodyMedium(color: AppColors.textLightTertiary),
        labelStyle: AppTypography.bodyMedium(color: AppColors.textLightSecondary),
        border: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.primaryTerracotta, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.surfaceLight,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusXl,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        titleTextStyle: AppTypography.headlineSmall(color: AppColors.textLightPrimary),
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textLightSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepNavySlate,
        contentTextStyle: AppTypography.bodyMedium(color: Colors.white),
        actionTextColor: AppColors.kunyitGold,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusMd,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
```

---

### 3.5 `lib/presentation/widgets/custom_button.dart`

#### Design Architecture
- Implements `AnimatedScale` wrapped around a custom `GestureDetector` to deliver the exact **0.96x tap scale micro-interaction**.
- Integrates `HapticFeedback.lightImpact()` on tap down for immediate tactile confirmation.
- Supports 5 distinct visual variants:
  * `CustomButtonVariant.primary`: Terracotta solid background with white typography and subtle ambient shadow.
  * `CustomButtonVariant.secondary`: Deep Navy Slate background with white typography.
  * `CustomButtonVariant.outline`: Transparent canvas with 1.5dp Terracotta perimeter stroke and Terracotta typography.
  * `CustomButtonVariant.ghost`: Transparent canvas with Terracotta typography.
  * `CustomButtonVariant.danger`: Coral Red `#E63946` for destructive actions (e.g., logout modal confirm).
- Supports 3 sizing tiers:
  * `CustomButtonSize.small`: 36dp height.
  * `CustomButtonSize.medium`: 48dp height.
  * `CustomButtonSize.large`: 54dp height (standard form CTA).
- Implements robust state handling:
  * `isLoading`: Replaces content with a centered, proportional `CircularProgressIndicator` and locks tap callbacks to prevent duplicate submissions.
  * `onPressed == null`: Applies 0.5 opacity and disables scale animation and gestures.
  * `icon`: Leading or trailing icon placement with proper 8dp spacing.
  * `isFullWidth`: Expands to full horizontal width (`double.infinity`) or wraps contents based on screen context.

#### Complete Code Specification
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_typography.dart';

enum CustomButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  danger,
}

enum CustomButtonSize {
  small,
  medium,
  large,
}

/// A luxury interactive button for Nusa Food adhering to PRD specifications:
/// - 0.96x tap scale micro-interaction with haptic feedback
/// - Primary, Secondary, Outline, Ghost, and Danger variants
/// - Small, Medium, and Large sizing options
/// - Loading state with spinner
/// - Leading/trailing icon support
class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final CustomButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? icon;
  final bool isIconLeading;
  final BorderRadius? borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.size = CustomButtonSize.large,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.isIconLeading = true,
    this.borderRadius,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  void _handleTapDown(TapDownDetails details) {
    if (!_isEnabled) return;
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final height = _getHeight(widget.size);
    final textStyle = _getTextStyle(widget.size);
    final foregroundColor = _getForegroundColor(widget.variant);
    final backgroundColor = _getBackgroundColor(widget.variant);
    final border = _getBorder(widget.variant);
    final boxShadow = _getBoxShadow(widget.variant);
    final effectiveRadius = widget.borderRadius ?? AppDimens.borderRadiusMd;

    Widget content = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: height * 0.38,
            height: height * 0.38,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: AppDimens.paddingSm),
        ] else if (widget.icon != null && widget.isIconLeading) ...[
          widget.icon!,
          const SizedBox(width: AppDimens.paddingSm),
        ],
        Text(
          widget.text,
          style: textStyle.copyWith(color: foregroundColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (!widget.isLoading && widget.icon != null && !widget.isIconLeading) ...[
          const SizedBox(width: AppDimens.paddingSm),
          widget.icon!,
        ],
      ],
    );

    Widget buttonBody = AnimatedContainer(
      duration: AppDimens.shortAnimationDuration,
      height: height,
      padding: _getPadding(widget.size),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: effectiveRadius,
        border: border,
        boxShadow: (_isEnabled && !_isPressed) ? boxShadow : null,
      ),
      alignment: Alignment.center,
      child: content,
    );

    return AnimatedScale(
      scale: (_isPressed && _isEnabled) ? AppDimens.buttonPressedScale : 1.0,
      duration: AppDimens.buttonScaleDuration,
      curve: AppDimens.buttonScaleCurve,
      child: Opacity(
        opacity: _isEnabled ? 1.0 : 0.5,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: widget.isFullWidth
              ? SizedBox(width: double.infinity, child: buttonBody)
              : buttonBody,
        ),
      ),
    );
  }

  double _getHeight(CustomButtonSize size) {
    switch (size) {
      case CustomButtonSize.small:
        return AppDimens.buttonHeightSm;
      case CustomButtonSize.medium:
        return AppDimens.buttonHeightMd;
      case CustomButtonSize.large:
        return AppDimens.buttonHeightLg;
    }
  }

  EdgeInsets _getPadding(CustomButtonSize size) {
    switch (size) {
      case CustomButtonSize.small:
        return AppDimens.buttonPaddingSm;
      case CustomButtonSize.medium:
        return AppDimens.buttonPaddingMd;
      case CustomButtonSize.large:
        return AppDimens.buttonPaddingLg;
    }
  }

  TextStyle _getTextStyle(CustomButtonSize size) {
    switch (size) {
      case CustomButtonSize.small:
        return AppTypography.labelMedium();
      case CustomButtonSize.medium:
        return AppTypography.labelLarge();
      case CustomButtonSize.large:
        return AppTypography.labelLarge().copyWith(fontSize: 16.0);
    }
  }

  Color _getForegroundColor(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.primary:
        return Colors.white;
      case CustomButtonVariant.secondary:
        return Colors.white;
      case CustomButtonVariant.outline:
        return AppColors.primaryTerracotta;
      case CustomButtonVariant.ghost:
        return AppColors.primaryTerracotta;
      case CustomButtonVariant.danger:
        return Colors.white;
    }
  }

  Color _getBackgroundColor(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.primary:
        return AppColors.primaryTerracotta;
      case CustomButtonVariant.secondary:
        return AppColors.deepNavySlate;
      case CustomButtonVariant.outline:
        return Colors.transparent;
      case CustomButtonVariant.ghost:
        return Colors.transparent;
      case CustomButtonVariant.danger:
        return AppColors.error;
    }
  }

  Border? _getBorder(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.outline:
        return Border.all(color: AppColors.primaryTerracotta, width: 1.5);
      default:
        return null;
    }
  }

  List<BoxShadow>? _getBoxShadow(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.primary:
        return AppDimens.buttonPrimaryShadow;
      default:
        return null;
    }
  }
}
```

---

## 4. Verification and Testing Strategy for Implementers

To guarantee 100% test coverage and flawless integration, the following automated tests must be created in `test/widget/custom_button_test.dart` and `test/unit/theme_tokens_test.dart`:

### 4.1 Unit Tests for Design Tokens (`test/unit/theme_tokens_test.dart`)
1. **AppColors verification**:
   - `AppColors.primaryTerracotta.value == 0xFFE07A5F`
   - `AppColors.deepNavySlate.value == 0xFF3D405B`
   - `AppColors.forestEmerald.value == 0xFF81B29A`
   - `AppColors.kunyitGold.value == 0xFFF2CC8F`
   - `AppColors.warmSand.value == 0xFFF4F1DE`
   - `AppColors.darkCharcoal.value == 0xFF121318`
   - `AppColors.cardObsidian.value == 0xFF1A1B22`
2. **AppDimens verification**:
   - `AppDimens.buttonPressedScale == 0.96`
   - `AppDimens.detailHeaderHeight == 340.0`
   - `AppDimens.foodCardAspectRatio == 4 / 3`
3. **AppTheme verification**:
   - `AppTheme.darkTheme.scaffoldBackgroundColor == AppColors.darkCharcoal`
   - `AppTheme.lightTheme.scaffoldBackgroundColor == AppColors.warmSand`
   - `AppTheme.darkTheme.brightness == Brightness.dark`
   - `AppTheme.lightTheme.brightness == Brightness.light`

### 4.2 Widget Tests for `CustomButton` (`test/widget/custom_button_test.dart`)
1. **Render & Label**: Button displays the designated text label.
2. **Tap Callback**: Tap invokes `onPressed` callback once.
3. **Micro-interaction Scale 0.96x**:
   - Pointer down triggers `AnimatedScale` with target `0.96`.
   - Pointer up triggers scale restoration to `1.0`.
4. **Loading State**:
   - `isLoading: true` displays `CircularProgressIndicator`.
   - Tapping while `isLoading: true` does NOT trigger `onPressed`.
5. **Disabled State**:
   - `onPressed: null` applies opacity `0.5`.
   - Tapping disabled button does NOT trigger callback or scale down.
6. **Variants & Sizing**:
   - Primary button has background `AppColors.primaryTerracotta`.
   - Outline button has transparent background and border.
   - Small, medium, and large buttons match corresponding heights (36dp, 48dp, 54dp).

---

## 5. Architectural Alignment & Downstream Impact

| Module / Screen | Token / Component Used | Downstream Benefit |
|-----------------|------------------------|-------------------|
| **Splash Screen** | `AppColors.darkCharcoal`, `AppColors.primaryTerracotta`, `AppTypography.displayLarge` | Consistent Michelin-star dark branding immediately upon app launch. |
| **Onboarding Walkthrough** | `CustomButton` (primary & ghost), `AppTypography.headlineLarge`, `AppColors.forestEmerald` | Tactile 0.96x button feel on "Lanjutkan" / "Mulai Jelajah" CTAs. |
| **Login & Register** | `CustomButton(isLoading: auth.isLoading)`, `AppTheme.darkTheme.inputDecorationTheme` | Consistent dark text field borders, loading feedback on SHA-256 submission. |
| **Bottom Navigation Bar** | `AppColors.cardObsidian` (85% alpha), `AppColors.borderDark`, `AppColors.primaryTerracotta` | Curved glassmorphism floating bottom bar adhering to map blueprint. |
| **Home & Food Grid** | `AppDimens.foodCardAspectRatio (4:3)`, `AppColors.cardObsidian`, `AppDimens.borderRadiusLg` | Standardized card geometry across all 35 dishes. |
| **Food Detail Screen** | `AppDimens.detailHeaderHeight (340.0)`, `AppColors.heartActive (#E07A5F)`, `AppTypography.displaySmall` | Parallax header height and typographic hierarchy ready for M4. |
