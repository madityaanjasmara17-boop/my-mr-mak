# Nusa Food · UI/UX & Interaction Specification Analysis

## Executive Summary
This document provides the authoritative UI/UX specification, screen architecture, interaction models, and design token definitions for the **Nusa Food** mobile application built with Flutter & Dart. The specifications are mined directly from authoritative project documents: `gdd.html` (PRD), `map-blueprint.html` (Navigation Blueprint & Wireframes), `visuals.html` (Visual Catalog & Asset Registry), and `ORIGINAL_REQUEST.md`.

---

## Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| 1 | Navigation & Auth | Splash Screen & Auto-Routing | Displays app branding and checks local session via SharedPreferences | App startup event, persistent session key `isLoggedIn` | Direct route to `HomeScreen` if valid session exists; otherwise routes to `OnboardingScreen` / `LoginScreen` | Corrupted session falls back to Login screen gracefully | `map-blueprint.html` §1, `gdd.html` §3.1 |
| 2 | Onboarding | 3-Slide Visual Onboarding | Interactive walkthrough introducing 35+ culinary dishes, cultural history, and offline favorites | Swipe gestures, "Lanjut" (Next) tap, "Lewati" (Skip) tap | Page indicator updates; transitions to `LoginScreen` upon completion | None; resilient linear slide controller | `gdd.html` §2.2, `map-blueprint.html` §1 |
| 3 | Authentication | Offline User Registration | Creates a local account without external cloud dependencies (No Firebase) | Full Name (≥3 chars), Email (RFC 5322 regex), Password (≥6 chars), Confirm Password | Hashed user record stored in Hive/SQLite (`SHA-256 + salt`), session created | Returns inline error if email exists ("Email ini telah terdaftar di perangkat ini") or validation fails | `gdd.html` §3.1, `map-blueprint.html` §2.1 |
| 4 | Authentication | Offline User Login | Authenticates existing local users via offline SHA-256 password hash comparison | Email address, Password, Show/Hide password toggle | Session keys `isLoggedIn=true`, `currentUserId`, `userName` saved; routes to Home | Displays warning SnackBar if email or password mismatch | `gdd.html` §3.1, `map-blueprint.html` §2.1 |
| 5 | Home & Discovery | Dynamic Time-Based Greeting | Displays personalized greeting based on device local time | System local clock, `userName` from auth provider | Displays "Selamat Pagi/Siang/Sore/Malam, [Nama User]! 👋" + subtitle | Defaults to "Selamat Datang, Penikmat Rasa! 👋" if username null | `gdd.html` §3.2, `map-blueprint.html` §2.2 |
| 6 | Home & Discovery | Quick Search Launcher | Prominent search bar triggering smooth transition to smart search | Tap gesture on search input container | Navigates to `SearchScreen` with active keyboard focus | None | `gdd.html` §3.2, `map-blueprint.html` §2.2 |
| 7 | Home & Discovery | Curated Recommendation Carousel | Auto-scrolling carousel showcasing 3-5 featured dishes with ratings and badges | Auto-timer tick (every 4-5s) or horizontal drag gesture | Animated carousel banner with photo, rating badge, origin tag | Pauses timer on user drag to avoid jerky jumps | `gdd.html` §3.2, `map-blueprint.html` §2.2 |
| 8 | Home & Discovery | Horizontal Island Filter Chips | Real-time filtering chips for Nusantara archipelago regions | Tap on chip: Semua, Sumatera, Jawa, Kalimantan, Sulawesi, Bali/NT, Maluku/Papua | Instant filtered food list (<50ms) with layout animation | Shows empty placeholder if region has no items (all current regions populated) | `gdd.html` §3.2, `map-blueprint.html` §2.2 |
| 9 | Home & Discovery | Staggered 2-Column Food Grid | Card grid displaying dishes with 4:3 photo, category badge, origin pin, and favorite heart | Tap on card (detail navigation), tap on heart (toggle favorite) | Renders food cards with soft drop shadows; hero photo tag | Smooth placeholder shown during asset image load | `gdd.html` §3.2, `map-blueprint.html` §2.2 |
| 10 | Food Detail | Parallax SliverAppBar Header | Immersive header displaying high-resolution dish photo with parallax collapse | Vertical scroll offset | Image translates at 0.5x scroll rate; collapses into compact pinned app bar | Clamped bounds prevent negative scroll artifact | `gdd.html` §3.3, `map-blueprint.html` §2.3 |
| 11 | Food Detail | Hero Transition Animation | Seamless shared element transition of food photo between card and detail header | Route transition trigger (card tap) | Smooth geometry and position morphing using `Curves.easeInOutCubic` | Clamped to card bounds during transition | `gdd.html` §3.3, `ORIGINAL_REQUEST.md` R4 |
| 12 | Food Detail | Floating Heart-Beat Favorite | Floating love icon button with pulse/detak jantung micro-animation | Tap on favorite icon button | Scale bounce (1.0 -> 1.35 -> 0.90 -> 1.0) and color shift to `#E07A5F`; updates user favorite list | Prevents duplicate toggle spam during active animation | `gdd.html` §3.3, §3.5 |
| 13 | Food Detail | Culinary Metadata & Badges | Displays Michelin-star curation metadata: dish name, rating, province, category | Selected `FoodItem` data model | Large typography title, origin pin, 5-star rating, island pill | Graceful text wrapping for long dish names | `gdd.html` §3.3 |
| 14 | Food Detail | History & Philosophy Section | Long-form narrative on dish origins, kingdom eras, and spice trade influence | Selected `FoodItem.history` string | Styled antique typography card with high-readability line height | Fallback default description if history text missing | `gdd.html` §3.3, `map-blueprint.html` §2.3 |
| 15 | Food Detail | Taste & Sensory Experience | Sensory profile covering textures, aromas, flavor balance, and serving customs | Selected `FoodItem.tasteCharacteristics` | Formatted descriptive section with flavor indicator tags | Render default taste overview | `gdd.html` §3.3 |
| 16 | Food Detail | Key Ingredients & Spice Tags | Bulleted chip tags listing authentic local spices and primary ingredients | Selected `FoodItem.ingredients` list | Wrap/flow layout of spice chips with subtle borders | Horizontal/wrap layout wraps gracefully on narrow screens | `gdd.html` §3.3 |
| 17 | Food Detail | Traditional Recipe & Cooking Steps | Numbered step-by-step culinary preparation guide | Selected `FoodItem.recipeSteps` list | Step cards with circular sequence numbers and instructions | None | `gdd.html` §3.3 |
| 18 | Food Detail | Antique Fun Fact Card | Highlighted quote box containing unique cultural and culinary trivia | Selected `FoodItem.funFact` string | Gold-bordered callout box with antique quill/lightbulb iconography | Section hidden if trivia empty | `gdd.html` §3.3 |
| 19 | Favorites | User-Isolated Favorites Collection | Displays grid of dishes favorited by the active user only | Logged-in `currentUserId`, favorite provider state | Filtered list of favorite foods in 2-column grid | Completely empty for a newly registered user or user without bookmarks | `gdd.html` §3.5, `map-blueprint.html` §2.5 |
| 20 | Favorites | Instant Toggle Unfavorite | Allows quick unfavoriting directly from the collection screen | Tap favorite heart or swipe card | Item removed with animated layout collapse; SnackBar undo option | Database sync error triggers state rollback | `gdd.html` §3.5 |
| 21 | Favorites | Elegant Empty State | Informative and aesthetic placeholder when user has no favorited dishes | Empty list condition in favorite provider | Illustration of empty plate/bowl, helpful prompt, and "Jelajah Sekarang" button | Directs user back to Beranda | `gdd.html` §3.5 |
| 22 | Search | Debounced Smart Search | Real-time multi-parameter search querying dish name, city, province, and spices | Search query string (TextInput), 300ms debounce timer | Filtered list of matching dishes updated at 60 FPS | Displays empty bowl illustration with popular search suggestions | `gdd.html` §3.4, `map-blueprint.html` §2.4 |
| 23 | Navigation | Curved Glassmorphism Bottom Nav | Floating bottom navigation bar with frosted glass blur effect | Bottom navigation tab taps | Active tab indicator morphing; smooth page switching | Constrained padding ensures fab/nav doesn't clip content | `gdd.html` §5, `map-blueprint.html` §1 |
| 24 | Profile | User Profile & Logout Management | Shows user info, favorite count, explored stats, and confirmation modal | User session data, tap "Keluar" | Opens modal dialog: "Keluar dari Nusa Food?"; clears session on confirm | Cancelling modal keeps session intact | `gdd.html` §3.6, `map-blueprint.html` §2.6 |

---

## Edge Cases

| # | Feature | Input | Observed Behavior |
|---|---------|-------|-------------------|
| 1 | Offline Authentication | Registering email that already exists locally | System displays error alert: *"Email ini telah terdaftar di perangkat ini"*; stops registration and retains user input in other fields. |
| 2 | Offline Authentication | Login with wrong password | System performs constant-time hash comparison, fails verification, and displays *"Email atau kata sandi tidak cocok"*; password field is cleared. |
| 3 | Per-User Favorites Isolation | User A favorites Rendang and Rawon -> logs out -> User B registers and logs in | User B's Favorites Collection is completely empty (0 items). User B favorites Pempek -> logs out -> User A logs in -> User A sees only Rendang and Rawon. No data leakage occurs. |
| 4 | Food Detail Parallax | User performs aggressive fast scrolling on Food Detail screen | Parallax offset is clamped between 0 and maximum expanded header height; prevents negative translation, visual popping, or black gaps. |
| 5 | Hero Animation | Rapidly tapping back button immediately after opening detail | Flutter Hero flight controller cleanly reverses animation mid-flight without throwing assertion errors or crashing. |
| 6 | Category Filtering | Rapid toggling between island chips ("Sumatera" -> "Jawa" -> "Semua") | List items animate smoothly with `AnimatedSwitcher` or `ImplicitlyAnimatedList`; no UI stutter or race condition. |
| 7 | Search Debouncing | Typing rapid random characters e.g. "s-o-t-o-b-a-n" | Search query does not trigger database/list filters on every keystroke; waits exactly 300ms after typing halts, maintaining 60 FPS. |
| 8 | Search No Results | Typing non-existent food e.g. "Pizza Margherita" | Displays elegant empty state illustration ("Kuliner Tidak Ditemukan") with clickable quick-suggestion chips (Rendang, Pempek, Rawon, Gudeg). |
| 9 | Long Food Titles | Dish with 30+ characters e.g. "Sayur Asam Ikan Baung Banjar" or "Ayam Panggang Bumbu Pontianak" | Card title wraps up to 2 lines with proper font sizing (14-16sp) and `TextOverflow.ellipsis`; no card overflow errors (RenderFlex overflow). |
| 10 | Session Persistence | Force killing app while browsing detail screen and relaunching | App starts on Splash, detects `isLoggedIn == true`, and immediately restores user to Home screen without asking for credentials again. |

---

## Core Screens Detailed Specification

### 1. Splash & Onboarding Screen
- **Screen ID / Route:** `/splash` and `/onboarding`
- **Purpose:** Brand establishment, initial system state hydration, and introductory walkthrough for first-time users.
- **Visual Branding & Logo:**
  - Centerpiece vector emblem representing Indonesian culinary heritage (stylized spice blossom / heritage wok motif).
  - Main Title: **NUSA FOOD** (Playfair Display / Plus Jakarta Sans Bold, 32sp, `#F3EDE2`).
  - Tagline: *"Jelajah Rasa Nusantara"* (`#E07A5F`, 14sp, letter-spacing 0.12em).
  - Background: Deep Dark Charcoal OLED (`#121318`) with subtle radial gradient glow in Primary Terracotta (`#E07A5F`) at 15% opacity.
- **Onboarding Walkthrough (3 Slides):**
  - **Slide 1:** *"35+ Kuliner Autentik Nusantara"* — Menjelajahi keanekaragaman masakan legendaris dari Sabang sampai Merauke dalam genggaman.
  - **Slide 2:** *"Kisah Sejarah & Filosofi Rasa"* — Mengenal akar sejarah, pengaruh rempah kuno, dan rahasia bumbu tradisional warisan leluhur.
  - **Slide 3:** *"Koleksi Favorit Offline 100%"* — Simpan hidangan kesukaan Anda dan akses resep lengkap tanpa perlu koneksi internet.
  - **Slide Controls:**
    - Dot Indicators: Active dot expands into a 24dp pill (`#E07A5F`), inactive dots remain 8dp circles (`rgba(255,255,255,0.2)`).
    - "Lewati" (Skip) button at top right.
    - "Lanjut" (Next) on Slide 1 & 2; "Mulai Jelajah" (Primary Terracotta Button, 52dp height) on Slide 3.
- **Routing & State Hydration Logic:**
  - On launch, `SplashController` reads `SharedPreferences`:
    - `isLoggedIn` (bool)
    - `currentUserId` (string)
    - `hasSeenOnboarding` (bool)
  - Decision Matrix:
    - If `isLoggedIn == true` -> Navigate via `Navigator.pushReplacementNamed(context, '/home')`.
    - If `isLoggedIn == false` and `hasSeenOnboarding == false` -> Navigate to `/onboarding`.
    - If `isLoggedIn == false` and `hasSeenOnboarding == true` -> Navigate to `/login`.

---

### 2. Login Screen
- **Screen ID / Route:** `/login`
- **Purpose:** Secure local offline authentication into existing accounts.
- **Visual Structure & Components:**
  - Header: Compact Nusa Food Logo and welcome-back headline (*"Selamat Datang Kembali"* in 24sp Bold).
  - Subtitle: *"Masuk untuk mengakses koleksi kuliner favorit Anda."* (`#A49BA8`, 13sp).
- **Form Controls:**
  - **Email Field:**
    - Container: Card Obsidian (`#1A1B22`), border 1px `rgba(255,255,255,0.08)`, focused border 1.5px `#E07A5F`.
    - Prefix Icon: `Icons.alternate_email_rounded` (`#A49BA8`).
    - Input type: `TextInputType.emailAddress`.
    - Validation: Required, valid email pattern (`r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'`).
  - **Password Field:**
    - Prefix Icon: `Icons.lock_outline_rounded`.
    - Obscure Text: Toggleable via suffix icon button (`Icons.visibility` / `Icons.visibility_off`).
    - Validation: Required, min length 6 characters.
- **Actions & Buttons:**
  - **Primary CTA: "MASUK" Button**
    - Height: 52dp, border radius: 14dp, background: `#E07A5F`.
    - Text: 15sp, FontWeight.bold, `#FFFFFF`.
    - Feedback: Scale down to 0.96x on tap with subtle haptic tick.
  - **Secondary CTA: Register Redirect**
    - RichText: *"Belum punya akun? "* + *"Daftar Sekarang"* (bold, `#E07A5F`).
    - Tap pushes `/register`.
- **Session Management:**
  - Hashes input password with `sha256(password + appSalt)`.
  - Compares with stored user in Hive/SQLite.
  - On match: saves session to `SharedPreferences`, updates `AuthProvider.currentUser`, routes to `/home`.
  - On failure: displays customized SnackBar with error icon.

---

### 3. Register Screen
- **Screen ID / Route:** `/register`
- **Purpose:** Registration of a new local profile with duplicate email prevention.
- **Visual Structure & Components:**
  - Back button at top left to return to `/login`.
  - Header: *"Buat Akun Nusa Food"* (24sp Bold), Subtitle: *"Daftarkan profil lokal Anda di perangkat ini."*
- **Form Fields:**
  - **Nama Lengkap (Full Name):** min 3 chars, text capitalization words, prefix `Icons.person_outline_rounded`.
  - **Email Address:** validated RFC 5322 regex, prefix `Icons.email_outlined`.
  - **Kata Sandi (Password):** min 6 chars, prefix `Icons.lock_outline_rounded`, visibility toggle.
  - **Konfirmasi Kata Sandi (Confirm Password):** must match password field, prefix `Icons.lock_reset_rounded`.
- **Validation Rules & Duplicate Prevention:**
  - Asynchronous check against local database: `await LocalAuthSource.isEmailRegistered(email)`.
  - If registered: form validation returns *"Email ini telah terdaftar di perangkat ini"*.
  - If password != confirmPassword: form validation returns *"Konfirmasi kata sandi tidak cocok"*.
- **Account Creation & Auto-Login Flow:**
  - Generates `User(id: uuid.v4(), name: name, email: email, passwordHash: sha256(password + salt), createdAt: DateTime.now())`.
  - Persists record in Hive/SQLite user box.
  - Automatically initializes session: `isLoggedIn = true`, `currentUserId = user.id`, `userName = user.name`.
  - Navigates immediately to `/home` with welcome toast (*"Selamat datang di Nusa Food, [Name]!"*).

---

### 4. Home Screen (Beranda)
- **Screen ID / Route:** `/home`
- **Purpose:** Primary hub for culinary discovery, category filtering, and searching.
- **Header & App Bar:**
  - Left Column: Dynamic greeting:
    - *05:00 - 11:59:* "Selamat Pagi, [User Name]! ☀️"
    - *12:00 - 15:59:* "Selamat Siang, [User Name]! 🌤️"
    - *16:00 - 18:59:* "Selamat Sore, [User Name]! 🌇"
    - *19:00 - 04:59:* "Selamat Malam, [User Name]! 🌙"
    - Subtitle: *"Mau santap apa hari ini?"* (12sp, `#A49BA8`).
  - Right Column: Avatar widget with two-letter initials and Terracotta-Slate gradient border.
- **Search Bar Launcher:**
  - Rounded container (height 48dp, background `#1A1B22`, border 1px `rgba(255,255,255,0.08)`).
  - Prefix icon: `Icons.search_rounded` (`#E07A5F`).
  - Placeholder: *"Cari kuliner, daerah, atau bumbu..."* (`#A49BA8`, 13sp).
  - Tapping launches `/search` with instant keyboard appearance.
- **Curated Recommendation Carousel:**
  - Height: 180dp.
  - Displays top 4 featured culinary specialties (e.g., Rendang Daging, Pempek Palembang, Rawon Daging Kluwek, Ayam Betutu).
  - Banner includes:
    - Full-bleed 16:9 photo with dark gradient overlay (`rgba(18,19,24,0.0)` top to `rgba(18,19,24,0.9)` bottom).
    - Gold rating badge: "★ 4.9 · Legendaris" (Kunyit Gold `#F2CC8F`).
    - Dish name in Bold 18sp.
    - Province origin chip.
  - Auto-scroll timer: 4.5 seconds with page dots indicator.
- **Category Island Filter Chips (Horizontal ListView):**
  - Horizontal list with 8dp spacing and edge padding 16dp.
  - Chips:
    1. `Semua` (All)
    2. `Sumatera`
    3. `Jawa`
    4. `Kalimantan`
    5. `Sulawesi`
    6. `Bali & Nusa Tenggara`
    7. `Maluku & Papua`
  - Chip Styling:
    - Active: Background `#E07A5F`, text `#FFFFFF`, elevation 2, border none.
    - Inactive: Background `rgba(255,255,255,0.06)`, text `#A49BA8`, border 1px `rgba(255,255,255,0.1)`.
  - Filter logic: Updates `FoodProvider.selectedRegion` in real-time without reloading the page.
- **Staggered 2-Column Food Grid:**
  - Implemented via `SliverGrid` with `crossAxisCount: 2`, `childAspectRatio: 0.72`, `crossAxisSpacing: 12`, `mainAxisSpacing: 14`.
  - **Food Card Layout:**
    - Container: Card Obsidian (`#1A1B22`), border radius 14dp, clipBehavior `Clip.antiAlias`.
    - Photo Header (Aspect Ratio 4:3):
      - Hero widget tagged `food-hero-${food.id}`.
      - Image with `BoxFit.cover`.
      - Island badge at top-left: e.g. "Sumatera" (translucent Terracotta pill).
      - Category badge at bottom-left: e.g. "Makanan Berat" (translucent black pill).
      - Floating Love Button at top-right: circular blur background with heart icon.
    - Body Info:
      - Dish Name: 14sp Bold (`#F3EDE2`), max 2 lines, overflow ellipsis.
      - Location: `📍 [Kota], [Provinsi]` in 11sp (`#E07A5F`, FontWeight.w600).
      - Flavor notes / teaser text in 11sp (`#A49BA8`).
- **Floating Curved Glassmorphic Bottom Navigation:**
  - Positioned floating at the bottom with 16dp horizontal margin and 12dp bottom margin.
  - Height: 64dp, border radius: 28dp.
  - Background: `BackdropFilter` (blur sigma 16), color `rgba(26,27,34,0.85)`, border 1px `rgba(255,255,255,0.08)`.
  - Items:
    1. `Beranda` (`Icons.home_rounded`)
    2. `Pencarian` (`Icons.search_rounded`)
    3. `Favorit` (`Icons.favorite_rounded`)
    4. `Profil` (`Icons.person_rounded`)
  - Active color: `#E07A5F`, Inactive color: `#A49BA8`.

---

### 5. Food Detail Screen (Michelin-Star Presentation)
- **Screen ID / Route:** `/food-detail`
- **Arguments:** `FoodItem food`
- **Structure:** `CustomScrollView` with `SliverAppBar` and flexible body slivers.
- **Parallax SliverAppBar Header:**
  - Expanded Height: 340dp.
  - Pinned: `true`, Stretch: `true`.
  - FlexibleSpaceBar:
    - Background: `Hero(tag: 'food-hero-${food.id}', child: Image.asset(food.assetPath, fit: BoxFit.cover))`.
    - Gradient Scrim: Top dark gradient for back button visibility; bottom dark gradient for seamless blend into page body.
  - Top Actions:
    - Leading: Circular blur back button (`Icons.arrow_back_ios_new_rounded`, `#FFFFFF`).
    - Trailing: Floating Heart Action Button with pulse micro-animation.
- **Body Information Sections:**
  1. **Title & Headline Meta:**
     - Dish Name: Playfair Display / Plus Jakarta Sans ExtraBold, 26sp, `#F3EDE2`.
     - Origin Row: `📍 [Kota], [Provinsi]` · Island Chip (e.g. `Sumatera`) · Category Chip.
     - Rating & Status: ★★★★★ `4.9 / 5.0 (Kuliner Legendaris)`.
     - Taste Characteristic Badges: Row of chips (e.g. `Pedas Menggigit`, `Gurih Pekat`, `Rempah Hangat`, `Manis Legit`).
  2. **Section 1: Sejarah & Filosofi (History & Cultural Narrative):**
     - Section Header: `📖 Sejarah & Filosofi` (16sp Bold, `#E07A5F`).
     - Card Container: Card Obsidian with antique warm gold accent border.
     - Body: Rich historical text documenting the heritage, royal roots (e.g. Kesultanan Palembang, Kerajaan Mataram), and centuries-old spice routes.
  3. **Section 2: Cita Rasa & Karakteristik:**
     - Section Header: `🍽️ Profil Cita Rasa`.
     - Text describing authentic textures, broth richness, herbal undertones, and serving etiquette.
  4. **Section 3: Bahan Utama & Bumbu Rempah Tradisional:**
     - Section Header: `🧂 Bahan Pokok & Rempah Otentik`.
     - Layout: `Wrap` of ingredient chips with icon dots (e.g., `[• Ikan Tenggiri]`, `[• Sagu Aren]`, `[• Gula Merah Batok]`, `[• Asam Jawa]`, `[• Cabai Rawit]`, `[• Ebi Kering]`).
  5. **Section 4: Panduan Resep & Pengolahan:**
     - Section Header: `👩‍🍳 Langkah Pembuatan Otentik`.
     - Numbered step cards (Step 1 to Step 5) guiding user through traditional culinary preparation.
  6. **Section 5: Kotak Fakta Menarik (Antique Trivia Box):**
     - Section Header: `💡 Tahukah Anda?`.
     - Antique styled callout card with `#F2CC8F` border containing unique trivia (e.g. why Pempek was originally named *Kelesan*, or how Kluwek in Rawon requires fermentation to neutralize toxins).

---

### 6. Favorites Collection Screen
- **Screen ID / Route:** `/favorites`
- **Purpose:** Personal collection of favorited dishes strictly isolated per user account.
- **Header:**
  - Title: *"Koleksi Favorit"* (22sp Bold).
  - Subtitle: Dynamic counter e.g. `"${favoriteList.length} Kuliner Tersimpan"` in `#E07A5F`.
- **Per-User Isolation Mechanism:**
  - Queries `FavoriteProvider` which reads `userId -> Set<String> foodIds` from local Hive/SQLite box.
  - If current user has favorited 3 items, exactly those 3 items render.
  - If another user logs in on the same device, their favorites are completely isolated.
- **Card Grid Layout:**
  - Identical 2-column aesthetic to Home grid.
  - Each card displays dish image, name, region, and an active solid red Terracotta heart icon.
  - Tapping heart instantly toggles the item off the favorites list with smooth fade-out animation and SnackBar prompt: *"Dihapus dari favorit"* with an "URUNGKAN" (Undo) action.
  - Tapping card opens Food Detail via Hero transition.
- **Empty State Design:**
  - Rendered when `favoriteList.isEmpty`.
  - Centered layout:
    - Empty plate / bowl graphic or vector icon in `#A49BA8` (80dp).
    - Title: *"Belum Ada Kuliner Favorit"* (18sp Bold, `#F3EDE2`).
    - Description: *"Jelajahi kelezatan Nusantara di Beranda dan tekan tombol hati untuk menyimpannya di sini."* (13sp, `#A49BA8`, centered, max-width 260dp).
    - CTA Button: *"Jelajah Sekarang"* (`#E07A5F` background, navigates back to Home Tab).

---

## Interactive Animations & Micro-Interactions

### 1. Hero Transition (Home Card -> Food Detail)
- **Shared Element Tag:** Unique string identifier `food-hero-${food.id}`.
- **Widget Setup:**
  - Card Widget: Wrapped in `Hero(tag: 'food-hero-${food.id}', child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(food.assetPath, fit: BoxFit.cover)))`.
  - Detail SliverAppBar: Wrapped in `Hero(tag: 'food-hero-${food.id}', child: Image.asset(food.assetPath, fit: BoxFit.cover))`.
- **Motion Curve:** `Curves.easeInOutCubic` over 400ms duration.
- **Visual Effect:** Smoothly morphs the card's 4:3 rounded thumbnail into the 340dp high-bleed parallax header.

### 2. SliverAppBar Parallax Scrolling
- **Implementation:** Custom `FlexibleSpaceBar` with parallax transform factor `0.5`.
- **Scroll Math:** As scroll offset `deltaY` increases from 0 to 240dp:
  - Header image translates vertically by `deltaY * 0.4` to generate depth perception.
  - Opacity scrim transitions from `0.0` to `0.8` to guarantee text contrast when pinned.
  - Compact title fades in when AppBar collapses past threshold (scroll offset > 200dp).

### 3. Floating Favorite Heart-Beat / Pulse Animation
- **Trigger:** Tapping the heart icon on Home card or Food Detail header.
- **Animation Architecture:**
  - `AnimationController` with duration `350ms`.
  - Keyframe Tween Sequence:
    - `0.0 -> 0.4` of duration: Scale `1.0 -> 1.35` (anticipation / expansion).
    - `0.4 -> 0.7` of duration: Scale `1.35 -> 0.88` (contraction bounce).
    - `0.7 -> 1.0` of duration: Scale `0.88 -> 1.0` (settle).
  - Color Tween: Interpolates smoothly between Inactive Slate Grey (`#A49BA8`) and Active Terracotta Red (`#E07A5F`).
  - Haptic feedback: `HapticFeedback.lightImpact()` triggered at keyframe peak.

### 4. Category Filter Chip Transition & List Filtering
- **Chip Transition:**
  - When user selects a new island chip, the active chip expands width slightly using `AnimatedContainer` (duration 250ms, `Curves.fastOutSlowIn`).
  - Background color animates from translucent grey (`rgba(255,255,255,0.06)`) to solid Terracotta (`#E07A5F`).
- **Grid Re-filtering Motion:**
  - The culinary grid uses `AnimatedSwitcher` with a `FadeTransition` and gentle vertical `SlideTransition` (slide up by 15dp).
  - Transition duration: `250ms`, eliminating abrupt popping or screen flickering.

### 5. Button Press Feedback (Anti-Slop Standard)
- All custom buttons implement a scale feedback micro-interaction:
  - On `onTapDown`: scale down to `0.96x`.
  - On `onTapUp` / `onTapCancel`: spring back to `1.0x` via `Curves.easeOutBack`.

---

## Design System Tokens & Asset Catalog

### 1. Color Palette Tokens ("Rempah Nusantara")

| Token Name | Hex Code | RGB | Role / Usage |
|---|---|---|---|
| `primaryTerracotta` | `#E07A5F` | `rgb(224, 122, 95)` | Primary brand color, primary CTA buttons, active chips, active heart icon, focused text borders |
| `secondaryDeepSlate` | `#3D405B` | `rgb(61, 64, 91)` | Secondary headers, high-contrast title cards, dark navigation elements |
| `accentForestEmerald` | `#81B29A` | `rgb(129, 178, 154)` | Fresh culinary indicators, success badges, healthy/traditional category tags |
| `highlightKunyitGold`| `#F2CC8F` | `rgb(242, 204, 143)` | 5-star ratings, legendary curation badges, carousel highlight borders |
| `backgroundDarkOLED` | `#121318` | `rgb(18, 19, 24)` | Primary app background (Dark Mode), battery-saving, deep aesthetic backdrop |
| `backgroundWarmSand` | `#F4F1DE` | `rgb(244, 241, 222)` | Optional Light Mode canvas, antique Indonesian parchment tone |
| `surfaceCardObsidian`| `#1A1B22` | `rgb(26, 27, 34)` | Surface container for food cards, text fields, bottom sheets, dialogs |
| `surfaceBorderSubtle`| `rgba(255, 255, 255, 0.08)` | `rgba(255,255,255,0.08)` | Fine architectural card outlines and divider lines |
| `textPrimary` | `#F3EDE2` | `rgb(243, 237, 226)` | Primary headings and dish titles in dark mode |
| `textSecondary` | `#A49BA8` | `rgb(164, 155, 168)` | Subtitles, origin locations, body description paragraphs |
| `textMuted` | `#746E78` | `rgb(116, 110, 120)` | Captions, timestamps, disabled indicators |

#### Island Category Color Mapping:
- **Sumatera:** `#E07A5F` (Terracotta Rempah)
- **Jawa:** `#81B29A` (Emerald Daun)
- **Kalimantan:** `#F2CC8F` (Kunyit Gold / Pesisir Kapuas)
- **Sulawesi:** `#5C6479` (Deep Slate Bugis)
- **Bali & Nusa Tenggara:** `#D97706` (Sunset Ochre)
- **Maluku & Papua:** `#9C6644` (Pala Cengkeh / Sagu Earth)

---

### 2. Typography System
- **Font Families:**
  - **Primary Body & UI:** `Plus Jakarta Sans` (Google Fonts)
  - **Display & Gourmet Headings:** `Playfair Display` or `Plus Jakarta Sans ExtraBold`
- **Typographic Scale:**

| Style Name | Font Family | Size | Weight | Line Height | Letter Spacing |
|---|---|---|---|---|---|
| `displayLarge` | Playfair / Plus Jakarta | 32sp | Bold (700) | 1.2 | -0.02em |
| `displayMedium` | Playfair / Plus Jakarta | 26sp | ExtraBold (800) | 1.25 | -0.01em |
| `headlineLarge` | Plus Jakarta Sans | 22sp | Bold (700) | 1.3 | 0.0 |
| `headlineMedium` | Plus Jakarta Sans | 18sp | SemiBold (600) | 1.35 | 0.0 |
| `titleMedium` | Plus Jakarta Sans | 15sp | Bold (700) | 1.4 | 0.01em |
| `bodyLarge` | Plus Jakarta Sans | 14sp | Regular (400) | 1.6 | 0.01em |
| `bodyMedium` | Plus Jakarta Sans | 13sp | Regular (400) | 1.5 | 0.01em |
| `labelLarge` | Plus Jakarta Sans | 14sp | SemiBold (600) | 1.2 | 0.02em |
| `labelSmall` (Badges) | Plus Jakarta Sans | 11sp | Bold (700) | 1.2 | 0.04em |

---

### 3. Spacing, Shapes & Elevation Tokens
- **Spacing Scale:**
  - `space4` = 4dp
  - `space8` = 8dp
  - `space12` = 12dp
  - `space16` = 16dp
  - `space20` = 20dp
  - `space24` = 24dp
  - `space32` = 32dp
- **Border Radius Tokens:**
  - `radiusPill`: 24dp - 28dp (Island chips, category badges, bottom navigation)
  - `radiusCard`: 14dp - 16dp (Food grid cards, dialog modals, recipe step cards)
  - `radiusControl`: 12dp - 14dp (Buttons, text fields, search bar)
  - `radiusSubtle`: 8dp (Inner tags, fun fact callout)
- **Shadow Tokens:**
  - `cardShadow`: `BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 6))`
  - `navBarShadow`: `BoxShadow(color: Color(0x55000000), blurRadius: 24, offset: Offset(0, 8))`
  - `glowTerracotta`: `BoxShadow(color: Color(0x40E07A5F), blurRadius: 12, offset: Offset(0, 4))`

---

### 4. Photographic Asset Registry (35 Authentic Dishes)

All high-resolution culinary photographs are sourced directly from `workspace/2026-11-10_nusa-food/visuals/`:

| # | Dish Name | Origin City & Province | Island Region | Category | Visual Asset Filename |
|---|---|---|---|---|---|
| 1 | Mie Aceh | Banda Aceh, Aceh | Sumatera | Makanan Berat | `WhatsApp Image 2026-10-30 at 18.46.39.jpeg` |
| 2 | Bika Ambon | Medan, Sumatera Utara | Sumatera | Kue Tradisional | `WhatsApp Image 2026-10-30 at 18.48.31.jpeg` |
| 3 | Rendang Daging | Padang, Sumatera Barat | Sumatera | Makanan Berat | `WhatsApp Image 2026-10-30 at 18.50.19.jpeg` |
| 4 | Pempek Palembang | Palembang, Sumatera Selatan | Sumatera | Jajanan Khas | `WhatsApp Image 2026-10-30 at 18.53.00.jpeg` |
| 5 | Siput Gonggong | Tanjung Pinang, Kep. Riau | Sumatera | Seafood | `WhatsApp Image 2026-10-30 at 18.58.19.jpeg` |
| 6 | Ikan Salai Asap | Pekanbaru, Riau | Sumatera | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.01.27.jpeg` |
| 7 | Pepes Ikan Tempoyak | Bandar Lampung, Lampung | Sumatera | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.09.51.jpeg` |
| 8 | Kolak Pisang Kepok | Bengkulu, Bengkulu | Sumatera | Kudapan Manis | `WhatsApp Image 2026-10-30 at 19.13.34.jpeg` |
| 9 | Lepat Bugis | Jambi, Jambi | Sumatera | Kue Tradisional | `WhatsApp Image 2026-10-30 at 19.18.52.jpeg` |
| 10 | Pindang Patin Kuah Asam | Palembang, Sumatera Selatan | Sumatera | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.21.32.jpeg` |
| 11 | Martabak HAR Kari | Pangkal Pinang, Bangka Belitung | Sumatera | Jajanan Khas | `WhatsApp Image 2026-10-30 at 19.23.22.jpeg` |
| 12 | Serabi Kinca Solo | Surakarta, Jawa Tengah | Jawa | Kue Tradisional | `WhatsApp Image 2026-10-30 at 19.25.05.jpeg` |
| 13 | Lumpia Goreng Semarang | Semarang, Jawa Tengah | Jawa | Jajanan Khas | `WhatsApp Image 2026-10-30 at 19.27.02.jpeg` |
| 14 | Rawon Daging Kluwek | Surabaya, Jawa Timur | Jawa | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.29.22.jpeg` |
| 15 | Gudeg Komplit Jogja | Yogyakarta, DI Yogyakarta | Jawa | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.31.50.jpeg` |
| 16 | Ayam Betutu Khas Gianyar | Gianyar, Bali | Bali & Nusa Tenggara | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.33.38.jpeg` |
| 17 | Ayam Taliwang Pedas | Mataram, NTB | Bali & Nusa Tenggara | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.35.38.jpeg` |
| 18 | Se'i Sapi Asap Timor | Kupang, NTT | Bali & Nusa Tenggara | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.37.29.jpeg` |
| 19 | Pempek Lenggang Panggang | Palembang, Sumatera Selatan | Sumatera | Jajanan Khas | `WhatsApp Image 2026-10-30 at 19.39.19.jpeg` |
| 20 | Soto Banjar Limau Kuit | Banjarmasin, Kalimantan Selatan | Kalimantan | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.40.31.jpeg` |
| 21 | Ayam Panggang Bumbu Pontianak | Pontianak, Kalimantan Barat | Kalimantan | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.44.37.jpeg` |
| 22 | Sayur Asam Ikan Baung Banjar | Banjarmasin, Kalimantan Selatan | Kalimantan | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.47.56.jpeg` |
| 23 | Kepiting Saus Padang Makassar | Makassar, Sulawesi Selatan | Sulawesi | Seafood | `WhatsApp Image 2026-10-30 at 19.54.08.jpeg` |
| 24 | Bubur Tinutuan Manado | Manado, Sulawesi Utara | Sulawesi | Makanan Berat | `WhatsApp Image 2026-10-30 at 19.58.42.jpeg` |
| 25 | Binte Biluhuta (Sup Jagung) | Gorontalo, Gorontalo | Sulawesi | Makanan Tradisional | `WhatsApp Image 2026-10-30 at 20.00.35.jpeg` |
| 26 | Lawar Sayur & Daging Bali | Denpasar, Bali | Bali & Nusa Tenggara | Makanan Tradisional | `WhatsApp Image 2026-10-30 at 20.02.46.jpeg` |
| 27 | Sop Konro Bakar Iga | Makassar, Sulawesi Selatan | Sulawesi | Makanan Berat | `WhatsApp Image 2026-10-30 at 20.05.01.jpeg` |
| 28 | Coto Makassar Sapi | Makassar, Sulawesi Selatan | Sulawesi | Makanan Berat | `WhatsApp Image 2026-10-30 at 20.09.08.jpeg` |
| 29 | Papeda & Ikan Kuah Kuning | Ambon, Maluku | Maluku & Papua | Makanan Tradisional | `WhatsApp Image 2026-10-30 at 20.12.35.jpeg` |
| 30 | Ikan Tongkol Bakar Manokwari | Manokwari, Papua Barat | Maluku & Papua | Seafood | `WhatsApp Image 2026-10-30 at 20.16.33.jpeg` |
| 31 | Kue Lontar Susu Kenari | Jayapura, Papua | Maluku & Papua | Kue Tradisional | `WhatsApp Image 2026-10-30 at 20.17.56.jpeg` |
| 32 | Kepiting Soka Asap Tarakan | Tarakan, Kalimantan Utara | Kalimantan | Seafood | `WhatsApp Image 2026-10-30 at 20.20.22.jpeg` |
| 33 | Nagasari Pisang Wangi | Surakarta, Jawa Tengah | Jawa | Kue Tradisional | `WhatsApp Image 2026-10-30 at 20.20.55.jpeg` |
| 34 | Sayur Batang Talas (Lompong) | Sleman, DI Yogyakarta | Jawa | Makanan Tradisional | `WhatsApp Image 2026-10-30 at 20.22.13.jpeg` |
| 35 | Ikan Kuah Kuning Pala Ternate | Ternate, Maluku Utara | Maluku & Papua | Makanan Berat | `WhatsApp Image 2026-10-30 at 20.26.30.jpeg` |
| * | Alt Asset (Sayur Talas Variant) | Sleman, DI Yogyakarta | Jawa | Makanan Tradisional | `WhatsApp Image 2026-10-30 at 20.23.07.jpeg` |

---

## Conclusion & Architectural Readiness
All 6 core screens, 4 interactive animations, full design tokens, and photographic asset paths have been exhaustively probed, reconciled with `ORIGINAL_REQUEST.md`, and documented with zero unauthorized feature injections. The implementation team has unambiguous specifications for building the production Flutter application.
