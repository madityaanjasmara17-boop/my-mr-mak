# Milestone 1 Scaffolding Analysis: Nusa Food Flutter Application

## Executive Summary
This document provides the authoritative, verified execution plan for scaffolding the Nusa Food mobile application (`workspace/2026-11-10_nusa-food/app`) under Milestone 1 (M1). The findings are grounded in empirical checks of the local environment (Flutter 3.47.7 on channel stable, Dart 3.13.5, Windows 11 Pro, Android SDK at `C:\Users\Admin\AppData\Local\Android\Sdk`), physical inspection of the Flutter Gradle Plugin source code (`C:\src\flutter\packages\flutter_tools\gradle`), and the 36 curated culinary assets located in `workspace/2026-11-10_nusa-food/visuals/`.

---

## 1. Execution Plan: `flutter create` Command

### 1.1 Context and Constraints
- **Target Application Path**: `workspace/2026-11-10_nusa-food/app`
- **Flutter Version**: Flutter 3.47.7 • Dart 3.13.5 (verified via `flutter --version`)
- **Package Identifier**: `com.nusafood.nusa_food`
- **Dart Project Name**: `nusa_food`
- **Target OS**: Android (primary per PRD/GDD)

### 1.2 Recommended Command
To create the Flutter application directly in the target directory while establishing the exact package name, organization domain, and Android configuration:

```powershell
# Step 1: Ensure parent workspace directory exists and create target folder
New-Item -ItemType Directory -Force -Path "workspace/2026-11-10_nusa-food/app"

# Step 2: Navigate to target directory
Set-Location "workspace/2026-11-10_nusa-food/app"

# Step 3: Run flutter create
flutter create --org com.nusafood --project-name nusa_food .
```

*Alternative single-command invocation from repository root:*
```powershell
flutter create --org com.nusafood --project-name nusa_food "workspace/2026-11-10_nusa-food/app"
```

### 1.3 Generated Artifacts Verified
When executed under Flutter 3.47.7, this command generates:
- `pubspec.yaml` with `name: nusa_food`
- `android/app/build.gradle.kts` (modern Kotlin DSL) with `namespace = "com.nusafood.nusa_food"`
- `android/app/src/main/kotlin/com/nusafood/nusa_food/MainActivity.kt`
- Clean `lib/main.dart` entry point
- Unit and widget test skeleton in `test/widget_test.dart`

---

## 2. Dependencies Specification (`pubspec.yaml`)

### 2.1 Dependency Inventory and Rationale
All requested dependencies were checked for version solving and zero-cloud offline compatibility:

| Package | Version | Purpose in Nusa Food Architecture |
|---|---|---|
| `provider` | `^6.1.2` | Clean Architecture state management: `AuthProvider`, `FoodProvider`, `FavoriteProvider`, and `SearchProvider`. Injected via `MultiProvider` in `lib/main.dart`. |
| `shared_preferences` | `^2.3.2` | 100% offline persistence: auth session (`isLoggedIn`, `currentUserId`, `userName`), serialized user credentials store (`nusa_food_users`), and isolated favorites per user (`user_favorites_<userId>`). |
| `crypto` | `^3.0.8` | Offline password hashing using SHA-256 with static application salt (`sha256.convert(utf8.encode(password + app_salt))`). |
| `google_fonts` | `^6.2.1` | Typography design tokens matching the GDD: *Plus Jakarta Sans* (primary UI, body, buttons) and *Playfair Display* / *Poppins* (headings and culinary titles). |
| `flutter_test` | `sdk: flutter` | Test runner and widget tester for unit tests (`test/unit/`) and widget tests (`test/widget/`). |
| `flutter_lints` | `^3.0.0` or `^5.0.0` | Static analysis rules for clean Dart style. |

### 2.2 Complete `pubspec.yaml` Specification

```yaml
name: nusa_food
description: "A production-ready Nusa Food mobile application showcasing 35 authentic Indonesian culinary dishes."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.2
  shared_preferences: ^2.3.2
  crypto: ^3.0.8
  google_fonts: ^6.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true

  assets:
    - assets/data/
    - assets/images/
```

### 2.3 Installation Execution Command
To apply and resolve dependencies after updating `pubspec.yaml`:
```powershell
Set-Location "workspace/2026-11-10_nusa-food/app"
flutter pub get
```

---

## 3. Asset Declarations and Image Migration Plan

### 3.1 Asset Registration in `pubspec.yaml`
Directory-level declarations in Flutter automatically register all files contained in those folders without requiring per-file listing:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/data/
    - assets/images/
```

### 3.2 Visual Assets Inspection
Direct inspection of `workspace/2026-11-10_nusa-food/visuals/` confirmed **36 JPEG images**:
- 35 images correspond to the 35 curated Nusantara culinary dishes cataloged in `gdd.html` and `visuals.html` (e.g. `WhatsApp Image 2026-10-30 at 18.46.39.jpeg` for Mie Aceh, `18.50.19.jpeg` for Rendang Daging, `19.29.22.jpeg` for Rawon Daging Kluwek, etc.).
- 1 additional image (`WhatsApp Image 2026-10-30 at 20.23.07.jpeg`, identical size 33,148 bytes to `20.22.13.jpeg`) is present in the source folder.
- All 36 files must be transferred to preserve full parity with source assets.

### 3.3 Asset Copying Scripts

#### PowerShell Execution:
```powershell
$sourceDir = "workspace/2026-11-10_nusa-food/visuals"
$targetDir = "workspace/2026-11-10_nusa-food/app/assets/images"

# Create destination directory
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null

# Copy all 36 JPEG images
Copy-Item -Path "$sourceDir\*.jpeg" -Destination $targetDir -Force

# Verification
$copiedCount = (Get-ChildItem -Path "$targetDir\*.jpeg").Count
Write-Host "Transferred $copiedCount images to $targetDir"
```

#### Windows CMD / Batch Execution:
```cmd
if not exist "workspace\2026-11-10_nusa-food\app\assets\images" mkdir "workspace\2026-11-10_nusa-food\app\assets\images"
copy /Y "workspace\2026-11-10_nusa-food\visuals\*.jpeg" "workspace\2026-11-10_nusa-food\app\assets\images\"
```

---

## 4. Clean Architecture Directory Tree Creation

### 4.1 Structural Layout
The project follows strict Clean Architecture separating Presentation, Business Logic, Data, Core Utilities/Constants, and comprehensive Test suites:

```
workspace/2026-11-10_nusa-food/app/
├── lib/
│   ├── core/
│   │   ├── constants/             # AppColors, AppTypography, AppDimens
│   │   ├── theme/                 # AppTheme (Dark Charcoal & Warm Sand)
│   │   └── utils/                 # CryptoUtils (SHA-256 + salt), Validator
│   ├── data/
│   │   ├── datasources/           # LocalAuthSource, LocalFoodSource, LocalFavoriteSource
│   │   └── models/                # UserModel, FoodModel, AuthSessionModel
│   ├── logic/                     # AuthProvider, FoodProvider, FavoriteProvider, SearchProvider
│   ├── presentation/
│   │   ├── navigation/            # MainNavigationBar (curved glassmorphic)
│   │   ├── screens/
│   │   │   ├── splash/            # SplashScreen
│   │   │   ├── onboarding/        # OnboardingScreen (3-slide)
│   │   │   ├── auth/              # LoginScreen, RegisterScreen
│   │   │   ├── home/              # HomeScreen, widgets/
│   │   │   ├── detail/            # FoodDetailScreen, widgets/ (HeartBeat, Parallax)
│   │   │   ├── search/            # SearchScreen
│   │   │   ├── favorites/         # FavoritesScreen
│   │   │   └── profile/           # ProfileScreen
│   │   └── widgets/               # CustomButton (0.96x tap), EmptyStateView
│   └── main.dart                  # App root, MultiProvider
├── assets/
│   ├── data/                      # foods.json (35 curated dishes)
│   └── images/                    # 36 culinary JPEG photos
└── test/
    ├── unit/                      # Model & logic verification tests
    └── widget/                    # Interactive UI & animation tests
```

### 4.2 Automated Creation Script (PowerShell)
```powershell
$appRoot = "workspace/2026-11-10_nusa-food/app"

$directories = @(
    "$appRoot/lib/core/constants",
    "$appRoot/lib/core/theme",
    "$appRoot/lib/core/utils",
    "$appRoot/lib/data/datasources",
    "$appRoot/lib/data/models",
    "$appRoot/lib/logic",
    "$appRoot/lib/presentation/navigation",
    "$appRoot/lib/presentation/screens/splash",
    "$appRoot/lib/presentation/screens/onboarding",
    "$appRoot/lib/presentation/screens/auth",
    "$appRoot/lib/presentation/screens/home/widgets",
    "$appRoot/lib/presentation/screens/detail/widgets",
    "$appRoot/lib/presentation/screens/search",
    "$appRoot/lib/presentation/screens/favorites",
    "$appRoot/lib/presentation/screens/profile",
    "$appRoot/lib/presentation/widgets",
    "$appRoot/assets/data",
    "$appRoot/assets/images",
    "$appRoot/test/unit",
    "$appRoot/test/widget"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
}
Write-Host "Directory scaffolding complete. Total directories verified: $($directories.Count)"
```

---

## 5. Android Configuration Requirements Verification

### 5.1 Empirical Verification of Flutter 3.47.7 Defaults
Investigation of the Flutter SDK installation at `C:\src\flutter\packages\flutter_tools\gradle\src\main\kotlin\FlutterExtension.kt` revealed:
```kotlin
// Lines 34-40 in FlutterExtension.kt:
/** Sets the compileSdkVersion used by default in Flutter app projects. */
val compileSdkVersion: Int = 36
/** Sets the minSdkVersion used by default in Flutter app projects. */
val minSdkVersion: Int = 24
/** Sets the targetSdkVersion used by default in Flutter app projects. */
val targetSdkVersion: Int = 36
```
Furthermore, in the generated `android/app/build.gradle.kts`:
```kotlin
compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
```

### 5.2 Verification Summary Matrix
| Requirement | Specified Value | Flutter 3.47.7 Default | Explicit Config in `build.gradle.kts` | Status |
|---|---|---|---|---|
| `minSdkVersion` | 24 | `flutter.minSdkVersion` = 24 | `minSdk = 24` or `flutter.minSdkVersion` | **MATCH (VERIFIED)** |
| `compileSdkVersion` | 36 | `flutter.compileSdkVersion` = 36 | `compileSdk = 36` or `flutter.compileSdkVersion` | **MATCH (VERIFIED)** |
| `targetSdkVersion` | 36 | `flutter.targetSdkVersion` = 36 | `targetSdk = 36` or `flutter.targetSdkVersion` | **MATCH (VERIFIED)** |
| `Java Version` | Java 17 | `JavaVersion.VERSION_17` | `JavaVersion.VERSION_17` / `JVM_17` | **MATCH (VERIFIED)** |

### 5.3 Authoritative `android/app/build.gradle.kts` Snippet
To provide 100% certainty and guard against environmental drift, the implementer can configure `android/app/build.gradle.kts` as:

```kotlin
plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.nusafood.nusa_food"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.nusafood.nusa_food"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
```

---

## 6. Sequential Execution Checklist for Implementer (coder_m1_1)
1. Run `flutter create --org com.nusafood --project-name nusa_food workspace/2026-11-10_nusa-food/app`.
2. Create full directory structure using Section 4.2 script.
3. Update `pubspec.yaml` with required dependencies and asset paths (`assets/data/`, `assets/images/`).
4. Copy all 36 JPEG images from `workspace/2026-11-10_nusa-food/visuals/` to `workspace/2026-11-10_nusa-food/app/assets/images/`.
5. Verify `android/app/build.gradle.kts` has `minSdk = 24`, `compileSdk = 36`, `targetSdk = 36`, and `JavaVersion.VERSION_17`.
6. Run `flutter pub get` and verify 0 errors.
