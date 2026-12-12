# Technical Analysis & Architecture Specification: Milestone 3.3
**Agent:** `explorer_m3_3`  
**Scope:** Navigation Hub, Curved Glassmorphic Bottom Bar, Profile Screen, Root App Entrypoint (`main.dart`), and Widget Test Suite Harness.  
**Target Workspace:** `workspace/2026-11-10_nusa-food/app`  
**Date:** 2026-11-10  

---

## 1. Executive Summary & Problem Boundary

Milestone 3 establishes the visual interface framework, navigation shell, local authentication screens, and design tokens for the Nusa Food mobile application. As designated in `DISPATCH.md`, this specification defines the technical architecture, widget tree hierarchy, state propagation model, and test harness for the following core deliverables:

1. **`lib/presentation/navigation/main_navigation_bar.dart`**: Floating curved bottom navigation bar with rounded corners (`BorderRadius.circular(24)`), `BackdropFilter` blur effect (`ImageFilter.blur(sigmaX: 15, sigmaY: 15)`), 4 destinations (Home, Search, Favorites, Profile) with Terracotta `#E07A5F` active states and tab state preservation via `IndexedStack`.
2. **`lib/presentation/screens/profile/profile_screen.dart`**: User profile displaying active credentials (`name`, `email`) from `AuthProvider.currentUser`, reactive statistics cards (favorited count reactive from `FavoriteProvider.favoriteFoodIds.length`, total traditional culinary catalog count of 35), and an aesthetic logout confirmation modal dialog ("Keluar dari Nusa Food?", "Apakah Anda yakin ingin keluar?", "Batal", "Keluar") executing `AuthProvider.logout()`, `FavoriteProvider.clear()`, and routing to `/login`.
3. **`lib/main.dart`**: Root application widget registering `MultiProvider` (`AuthProvider`, `FoodProvider`, `FavoriteProvider`, and `SearchProvider`), configuring default Dark OLED theme (`#121318`), and defining route tables (`/splash`, `/onboarding`, `/login`, `/register`, `/main`, `/detail`).
4. **Widget Testing Harness**: Automated widget test specifications in `test/widget/splash_routing_test.dart`, `test/widget/login_screen_test.dart`, and `test/widget/onboarding_screen_test.dart` asserting session-based routing, input validation, password toggle, and slide navigation.

All specifications adhere strictly to the GDD/PRD (`gdd.html`), screen blueprint (`map-blueprint.html`), and `PROJECT.md` contracts with zero unauthorized feature injections.

---

## 2. Navigation Hub Architecture (`main_navigation_bar.dart`)

### 2.1 Design & Ergonomic Requirements
- **Positioning**: Floating navigation bar overlaid above the body content with an ambient drop shadow, allowing content to scroll smoothly behind the translucent frosted glass.
- **Scaffold Configuration**: `extendBody: true` on `Scaffold` is mandatory so that list content renders beneath the navigation bar, coupled with bottom scroll padding on screen bodies (minimum 90–100dp) to prevent permanent occlusion of interactable elements.
- **Glassmorphism Tokens**:
  - `ClipRRect(borderRadius: BorderRadius.circular(24.0))`
  - `BackdropFilter(filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0))`
  - Background color: `AppColors.cardDark.withOpacity(0.85)` (Translucent Dark Obsidian)
  - Perimeter border: `Border.all(color: Colors.white.withOpacity(0.08), width: 1.0)`
  - Elevation shadow: `BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 20, offset: Offset(0, 8))`
- **Destinations (4 Items)**:
  1. `Index 0`: **Beranda** (Home) — Active: `Icons.home_rounded`, Inactive: `Icons.home_outlined`
  2. `Index 1`: **Cari** (Search) — Active: `Icons.search_rounded`, Inactive: `Icons.search_outlined`
  3. `Index 2`: **Favorit** (Favorites) — Active: `Icons.favorite_rounded`, Inactive: `Icons.favorite_border_rounded`
  4. `Index 3`: **Profil** (Profile) — Active: `Icons.person_rounded`, Inactive: `Icons.person_outline_rounded`
- **State Preservation**: Tab switches must maintain scroll position, text input state, and filter selections. This is achieved via `IndexedStack(index: _currentIndex, children: _screens)`.

### 2.2 Complete Code Specification: `lib/presentation/navigation/main_navigation_bar.dart`

```dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/profile/profile_screen.dart';

/// Navigation destination data model.
class NavigationDestinationItem {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;

  const NavigationDestinationItem({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
  });
}

/// Root navigation scaffold maintaining tab state via [IndexedStack]
/// and hosting the floating curved glassmorphic bottom bar.
class MainNavigationScaffold extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScaffold({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScaffold> createState() => _MainNavigationScaffoldState();
}

class _MainNavigationScaffoldState extends State<MainNavigationScaffold> {
  late int _currentIndex;

  static const List<NavigationDestinationItem> _destinations = [
    NavigationDestinationItem(
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
      label: 'Beranda',
    ),
    NavigationDestinationItem(
      activeIcon: Icons.search_rounded,
      inactiveIcon: Icons.search_outlined,
      label: 'Cari',
    ),
    NavigationDestinationItem(
      activeIcon: Icons.favorite_rounded,
      inactiveIcon: Icons.favorite_border_rounded,
      label: 'Favorit',
    ),
    NavigationDestinationItem(
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
      label: 'Profil',
    ),
  ];

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _destinations.length - 1);
  }

  void _onDestinationSelected(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.lightImpact();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Enables fluid scrolling behind translucent bottom bar
      backgroundColor: AppColors.darkOled,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: MainNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onDestinationSelected,
        destinations: _destinations,
      ),
    );
  }
}

/// Curved floating glassmorphic bottom navigation bar with BackdropFilter blur.
class MainNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavigationDestinationItem> destinations;

  const MainNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.destinations = const [
      NavigationDestinationItem(
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
        label: 'Beranda',
      ),
      NavigationDestinationItem(
        activeIcon: Icons.search_rounded,
        inactiveIcon: Icons.search_outlined,
        label: 'Cari',
      ),
      NavigationDestinationItem(
        activeIcon: Icons.favorite_rounded,
        inactiveIcon: Icons.favorite_border_rounded,
        label: 'Favorit',
      ),
      NavigationDestinationItem(
        activeIcon: Icons.person_rounded,
        inactiveIcon: Icons.person_outline_rounded,
        label: 'Profil',
      ),
    ],
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.paddingMd, // 16.0
        0,
        AppDimens.paddingMd,
        (bottomInset > 0 ? bottomInset : AppDimens.paddingSm) + 8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg), // 24dp
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.cardDark.withOpacity(0.85),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(destinations.length, (index) {
                final item = destinations[index];
                final isSelected = currentIndex == index;
                return Expanded(
                  child: _NavBarItem(
                    key: Key('nav_destination_$index'),
                    item: item,
                    isSelected: isSelected,
                    onTap: () => onTap(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final NavigationDestinationItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? AppColors.primaryTerracotta // #E07A5F
        : AppColors.textSecondaryDark;

    return Semantics(
      label: item.label,
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primaryTerracotta.withOpacity(0.12),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryTerracotta.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Icon(
                  isSelected ? item.activeIcon : item.inactiveIcon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                  letterSpacing: 0.2,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 3. User Profile Screen Architecture (`profile_screen.dart`)

### 3.1 Requirements Breakdown
1. **User Identity**: Read `currentUser` reactively from `AuthProvider`. Display full name (`UserModel.name`), formatted email (`UserModel.email`), member badge ("Penjelajah Nusantara"), and initial avatar with Terracotta-to-Kunyit gradient.
2. **Catalog & Activity Statistics**:
   - `Favorit Tersimpan`: Read dynamically from `context.watch<FavoriteProvider>().favoriteFoodIds.length`.
   - `Katalog Kuliner`: Display total count (35 authentic dishes) from `FoodProvider.allFoods.length` (fallback 35).
   - `Kepulauan Indonesia`: Display "7 Wilayah" corresponding to the island filter regions.
   - `Enkripsi SHA-256`: Display "100% Offline" local security status.
3. **Aesthetic Logout Modal Dialog**:
   - Title: `"Keluar dari Nusa Food?"`
   - Content: `"Apakah Anda yakin ingin keluar? Sesi akun lokal Anda akan diakhiri."`
   - Cancel Action: `"Batal"` (dismisses dialog without state change).
   - Confirm Action: `"Keluar"` (calls `AuthProvider.logout()`, `FavoriteProvider.clear()`, and executes `Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false)`).

### 3.2 Complete Code Specification: `lib/presentation/screens/profile/profile_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_typography.dart';
import '../../logic/auth_provider.dart';
import '../../logic/favorite_provider.dart';
import '../../logic/food_provider.dart';
import '../../presentation/widgets/custom_button.dart';

/// User profile screen displaying active account details, catalog statistics,
/// and secure local session termination.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(AppDimens.paddingLg),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg), // 24dp
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTerracotta.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.primaryTerracotta,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppDimens.paddingMd),
                Text(
                  'Keluar dari Nusa Food?',
                  key: const Key('logout_dialog_title'),
                  style: AppTypography.heading3.copyWith(
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.paddingSm),
                Text(
                  'Apakah Anda yakin ingin keluar? Sesi akun lokal Anda akan diakhiri.',
                  key: const Key('logout_dialog_message'),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondaryDark,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.paddingLg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('logout_cancel_button'),
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.15),
                            width: 1.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: AppTypography.button.copyWith(
                            color: AppColors.textPrimaryDark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingSm),
                    Expanded(
                      child: ElevatedButton(
                        key: const Key('logout_confirm_button'),
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: AppColors.primaryTerracotta,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                          ),
                        ),
                        child: Text(
                          'Keluar',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      final authProvider = context.read<AuthProvider>();
      final favoriteProvider = context.read<FavoriteProvider>();

      // Perform local session logout & clear user-specific in-memory bookmarks
      await authProvider.logout();
      favoriteProvider.clear();

      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final userName = user?.name.isNotEmpty == true ? user!.name : 'Penikmat Kuliner';
    final userEmail = user?.email.isNotEmpty == true ? user!.email : 'tamu@nusafood.id';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'N';

    final favoriteProvider = context.watch<FavoriteProvider>();
    final foodProvider = context.watch<FoodProvider>();

    final totalFavorites = favoriteProvider.favoriteFoodIds.length;
    final totalDishes = foodProvider.allFoods.isNotEmpty ? foodProvider.allFoods.length : 35;

    return Scaffold(
      backgroundColor: AppColors.darkOled,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.paddingLg,
            AppDimens.paddingLg,
            AppDimens.paddingLg,
            100, // Safe clearance for floating glassmorphic navigation bar
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Header
              Text(
                'Profil Pengguna',
                style: AppTypography.heading1.copyWith(
                  color: AppColors.textPrimaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola akun lokal dan catatan jelajah rasa Nusantara',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondaryDark,
                ),
              ),
              const SizedBox(height: AppDimens.paddingLg),

              // User Info Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.paddingLg),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    // Avatar circle with Terracotta -> Kunyit gradient
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryTerracotta,
                            AppColors.kunyitGold,
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTerracotta.withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          initial,
                          style: AppTypography.heading2.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingMd),
                    // Name & Email Column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            key: const Key('profile_user_name'),
                            style: AppTypography.heading3.copyWith(
                              color: AppColors.textPrimaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userEmail,
                            key: const Key('profile_user_email'),
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondaryDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.forestEmerald.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.forestEmerald,
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Penjelajah Nusantara',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.forestEmerald,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimens.paddingLg),

              // Statistics Section Header
              Text(
                'Statistik Aktivitas',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.textPrimaryDark,
                ),
              ),
              const SizedBox(height: AppDimens.paddingSm),

              // Statistics 2x2 Grid
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      key: const Key('profile_stat_favorites'),
                      icon: Icons.favorite_rounded,
                      iconColor: AppColors.primaryTerracotta,
                      value: '$totalFavorites',
                      label: 'Favorit Tersimpan',
                    ),
                  ),
                  const SizedBox(width: AppDimens.paddingSm),
                  Expanded(
                    child: _StatCard(
                      key: const Key('profile_stat_catalog'),
                      icon: Icons.restaurant_menu_rounded,
                      iconColor: AppColors.kunyitGold,
                      value: '$totalDishes',
                      label: 'Katalog Kuliner',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.paddingSm),
              Row(
                children: [
                  const Expanded(
                    child: _StatCard(
                      key: Key('profile_stat_regions'),
                      icon: Icons.explore_rounded,
                      iconColor: AppColors.forestEmerald,
                      value: '7 Wilayah',
                      label: 'Kepulauan Indonesia',
                    ),
                  ),
                  const SizedBox(width: AppDimens.paddingSm),
                  const Expanded(
                    child: _StatCard(
                      key: Key('profile_stat_storage'),
                      icon: Icons.security_rounded,
                      iconColor: AppColors.warmSand,
                      value: '100% Offline',
                      label: 'Enkripsi SHA-256',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimens.paddingXl),

              // Settings & Info Section
              Text(
                'Pengaturan & Informasi',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.textPrimaryDark,
                ),
              ),
              const SizedBox(height: AppDimens.paddingSm),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08),
                    width: 1.0,
                  ),
                ),
                child: Column(
                  children: [
                    const _SettingRow(
                      icon: Icons.dark_mode_rounded,
                      title: 'Tema Visual',
                      subtitle: 'Dark Charcoal OLED (Aktif)',
                      trailing: Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.forestEmerald,
                        size: 20,
                      ),
                    ),
                    Divider(color: Colors.white.withOpacity(0.06), height: 1),
                    const _SettingRow(
                      icon: Icons.info_outline_rounded,
                      title: 'Versi Aplikasi',
                      subtitle: 'Nusa Food v1.0.0 (Build Produksi)',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimens.paddingXl),

              // Logout Button
              CustomButton(
                key: const Key('profile_logout_button'),
                text: 'Keluar dari Akun',
                icon: Icons.logout_rounded,
                variant: CustomButtonVariant.outline,
                textColor: AppColors.primaryTerracotta,
                borderColor: AppColors.primaryTerracotta.withOpacity(0.5),
                onPressed: () => _showLogoutConfirmationDialog(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingMd),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.heading3.copyWith(
              color: AppColors.textPrimaryDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondaryDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingMd,
        vertical: 14,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondaryDark, size: 22),
          const SizedBox(width: AppDimens.paddingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondaryDark,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
```

---

## 4. Root Application Architecture (`lib/main.dart`)

### 4.1 MultiProvider Hierarchy
The application entrypoint instantiates a unified `MultiProvider` tree to register the four foundational providers:
1. `AuthProvider`: Handles offline authentication, SHA-256 password verification, session hydration, and logout.
2. `FoodProvider`: Manages loading and caching of all 35 authentic culinary items from `assets/data/foods.json`, island filter state, and curated recommendations. Calls `loadFoods()` upon instantiation.
3. `FavoriteProvider`: Manages isolated bookmarks keyed by active `userId`, optimistic heart-beat toggling, and undo cache.
4. `SearchProvider`: Manages multi-criteria debounced search (300ms) across name, city, province, island, and ingredients.

### 4.2 Route Definitions
- `'/splash'`: `(context) => const SplashScreen()` (Initial route)
- `'/onboarding'`: `(context) => const OnboardingScreen()`
- `'/login'`: `(context) => const LoginScreen()`
- `'/register'`: `(context) => const RegisterScreen()`
- `'/main'`: `(context) => const MainNavigationScaffold()`
- `'/home'`: `(context) => const MainNavigationScaffold()` (Alias for callers)
- `'/detail'`: Handled via `onGenerateRoute` accepting a `FoodModel` argument.

### 4.3 Complete Code Specification: `lib/main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_auth_source.dart';
import 'data/datasources/local_favorite_source.dart';
import 'data/datasources/local_food_source.dart';
import 'data/models/food_model.dart';
import 'logic/auth_provider.dart';
import 'logic/favorite_provider.dart';
import 'logic/food_provider.dart';
import 'logic/search_provider.dart';
import 'presentation/navigation/main_navigation_bar.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/detail/food_detail_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NusaFoodApp());
}

/// Root widget configuring providers, dark OLED theme, and static route definitions.
class NusaFoodApp extends StatelessWidget {
  final AuthProvider? authProvider;
  final FoodProvider? foodProvider;
  final FavoriteProvider? favoriteProvider;
  final SearchProvider? searchProvider;

  const NusaFoodApp({
    super.key,
    this.authProvider,
    this.foodProvider,
    this.favoriteProvider,
    this.searchProvider,
  });

  @override
  Widget build(BuildContext context) {
    final foodSource = LocalFoodSource();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(
            localAuthSource: LocalAuthSource(),
          ),
        ),
        ChangeNotifierProvider<FoodProvider>(
          create: (_) => foodProvider ?? (FoodProvider(
            foodSource: foodSource,
          )..loadFoods()),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (_) => favoriteProvider ?? FavoriteProvider(
            favoriteSource: LocalFavoriteSource(),
            foodSource: foodSource,
          ),
        ),
        ChangeNotifierProvider<SearchProvider>(
          create: (_) => searchProvider ?? SearchProvider(
            foodSource: foodSource,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Nusa Food',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark, // Default Dark Charcoal OLED (#121318)
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/main': (context) => const MainNavigationScaffold(),
          '/home': (context) => const MainNavigationScaffold(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/detail') {
            final food = settings.arguments as FoodModel?;
            return MaterialPageRoute(
              builder: (context) => FoodDetailScreen(food: food),
            );
          }
          return null;
        },
      ),
    );
  }
}
```

---

## 5. Supporting Logic Provider: `SearchProvider` (`lib/logic/search_provider.dart`)

To guarantee that `lib/main.dart` compiles cleanly without missing class definitions, `SearchProvider` is specified here:

```dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/datasources/local_food_source.dart';
import '../data/models/food_model.dart';

/// State management provider for debounced multi-parameter culinary search.
class SearchProvider extends ChangeNotifier {
  final LocalFoodSource _foodSource;
  Timer? _debounceTimer;

  String _query = '';
  List<FoodModel> _searchResults = const [];
  bool _isSearching = false;
  bool _hasSearched = false;

  /// Popular search suggestion chips defined in GDD 3.4.
  static const List<String> popularSuggestions = [
    'Rendang',
    'Rawon',
    'Gudeg',
    'Pempek',
    'Coto Makassar',
  ];

  SearchProvider({required LocalFoodSource foodSource})
      : _foodSource = foodSource;

  // --- Getters ---
  String get query => _query;
  List<FoodModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  bool get hasSearched => _hasSearched;

  /// Updates the query and schedules debounced execution (300ms).
  void onQueryChanged(String newQuery) {
    _query = newQuery;
    _debounceTimer?.cancel();

    final clean = newQuery.trim();
    if (clean.isEmpty) {
      _searchResults = const [];
      _isSearching = false;
      _hasSearched = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await searchImmediate(clean);
    });
  }

  /// Executes immediate filtering without debounce delay.
  Future<void> searchImmediate(String query) async {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) {
      _searchResults = const [];
      _isSearching = false;
      _hasSearched = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _hasSearched = true;
    notifyListeners();

    try {
      final allFoods = await _foodSource.loadFoods();
      _searchResults = allFoods.where((food) {
        final nameMatch = food.name.toLowerCase().contains(clean);
        final cityMatch = food.originCity.toLowerCase().contains(clean);
        final provinceMatch = food.originProvince.toLowerCase().contains(clean);
        final islandMatch = food.islandRegion.toLowerCase().contains(clean);
        final ingredientsMatch = food.ingredients.any(
          (ing) => ing.toLowerCase().contains(clean),
        );
        return nameMatch || cityMatch || provinceMatch || islandMatch || ingredientsMatch;
      }).toList(growable: false);
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Resets search state and clears active query.
  void clearQuery() {
    _query = '';
    _searchResults = const [];
    _isSearching = false;
    _hasSearched = false;
    _debounceTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
```

---

## 6. Skeletons for Pending Milestone 4/5 Screens

To ensure that `main_navigation_bar.dart` and `main.dart` compile without missing import errors during Milestone 3, minimal compilable screen skeletons are established:

```dart
// lib/presentation/screens/home/home_screen.dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Beranda Nusantara')),
    );
  }
}
```

```dart
// lib/presentation/screens/search/search_screen.dart
import 'package:flutter/material.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Pencarian Kuliner')),
    );
  }
}
```

```dart
// lib/presentation/screens/favorites/favorites_screen.dart
import 'package:flutter/material.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Koleksi Favorit')),
    );
  }
}
```

```dart
// lib/presentation/screens/detail/food_detail_screen.dart
import 'package:flutter/material.dart';
import '../../data/models/food_model.dart';

class FoodDetailScreen extends StatelessWidget {
  final FoodModel? food;
  const FoodDetailScreen({super.key, this.food});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(food?.name ?? 'Detail Kuliner')),
      body: Center(child: Text(food?.name ?? 'Detail Makanan')),
    );
  }
}
```

---

## 7. Widget Testing Harness Architecture

### 7.1 Test 1: `test/widget/splash_routing_test.dart`
Tests session verification and initial route redirection from `SplashScreen`:
1. First-time launch (`onboarding_completed == false`) -> redirects to `/onboarding`.
2. Returning unauthenticated user (`onboarding_completed == true`, `isLoggedIn == false`) -> redirects to `/login`.
3. Returning authenticated user (`isLoggedIn == true`) -> redirects directly to `/main`.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/presentation/screens/splash/splash_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableApp({
    required AuthProvider authProvider,
  }) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: authProvider,
      child: MaterialApp(
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/onboarding': (context) => const Scaffold(body: Text('ONBOARDING_SCREEN')),
          '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
          '/main': (context) => const Scaffold(body: Text('MAIN_SCREEN')),
        },
      ),
    );
  }

  group('SplashScreen Session & Onboarding Routing Widget Tests', () {
    testWidgets('1. First-time launch routes to /onboarding when onboarding_completed is false', (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': false});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableApp(authProvider: authProvider));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('ONBOARDING_SCREEN'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('2. Unauthenticated user with completed onboarding routes to /login', (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableApp(authProvider: authProvider));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('3. Authenticated session routes directly to /main', (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'isLoggedIn': true,
        'currentUserId': 'user_budi_01',
        'userName': 'Budi Santoso',
        'email': 'budi@nusafood.id',
        'nusa_food_local_users_store': '[{"id":"user_budi_01","name":"Budi Santoso","email":"budi@nusafood.id","passwordHash":"hash123","createdAt":"2026-11-10T12:00:00.000"}]',
      });
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableApp(authProvider: authProvider));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('MAIN_SCREEN'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });
  });
}
```

### 7.2 Test 2: `test/widget/login_screen_test.dart`
Tests user interaction, input validation, password toggle, credential verification, and navigation:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/presentation/screens/auth/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableLoginScreen({
    required AuthProvider authProvider,
  }) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: authProvider,
      child: MaterialApp(
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const Scaffold(body: Text('REGISTER_SCREEN')),
          '/main': (context) => const Scaffold(body: Text('MAIN_SCREEN')),
        },
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('1. Renders all key visual elements and form fields', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login_email_field')), findsOneWidget);
      expect(find.byKey(const Key('login_password_field')), findsOneWidget);
      expect(find.byKey(const Key('login_submit_button')), findsOneWidget);
      expect(find.byKey(const Key('login_toggle_password')), findsOneWidget);
      expect(find.text('Masuk'), findsWidgets);
    });

    testWidgets('2. Form input validation rejects empty or invalid email', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      // Submit with empty fields
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email tidak boleh kosong'), findsOneWidget);

      // Enter invalid email format
      await tester.enterText(find.byKey(const Key('login_email_field')), 'invalid-email-format');
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Format email tidak valid (contoh: user@mail.com)'), findsOneWidget);
    });

    testWidgets('3. Password visibility toggle switches obscureText between true and false', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final passwordFieldFinder = find.byKey(const Key('login_password_field'));
      TextField textField = tester.widget<TextField>(
        find.descendant(of: passwordFieldFinder, matching: find.byType(TextField)),
      );
      expect(textField.obscureText, isTrue);

      await tester.tap(find.byKey(const Key('login_toggle_password')));
      await tester.pumpAndSettle();

      textField = tester.widget<TextField>(
        find.descendant(of: passwordFieldFinder, matching: find.byType(TextField)),
      );
      expect(textField.obscureText, isFalse);
    });

    testWidgets('4. Successful login navigates to /main', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Budi Santoso',
        email: 'budi@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('login_email_field')), 'budi@nusafood.id');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'Password123');

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('MAIN_SCREEN'), findsOneWidget);
    });

    testWidgets('5. Invalid credentials display error feedback banner', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('login_email_field')), 'unregistered@nusafood.id');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'WrongPass123');

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Akun tidak ditemukan. Silakan daftar terlebih dahulu.'), findsOneWidget);
    });

    testWidgets('6. Tapping register navigation link routes to /register', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('login_to_register_button')));
      await tester.pumpAndSettle();

      expect(find.text('REGISTER_SCREEN'), findsOneWidget);
    });
  });
}
```

### 7.3 Test 3: `test/widget/onboarding_screen_test.dart`
Tests 3-slide visual onboarding walkthrough, gestures, page indicator, and skip/complete persistence:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/presentation/screens/onboarding/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableOnboarding() {
    return MaterialApp(
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
      },
    );
  }

  group('OnboardingScreen Widget Tests', () {
    testWidgets('1. Displays initial slide (Slide 1: 35+ Kuliner Tradisional Nusantara)', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      expect(find.text('35+ Kuliner Tradisional Nusantara'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);
    });

    testWidgets('2. Swiping PageView advances through all 3 slides', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      // Swipe to slide 2
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Kisah Sejarah & Filosofi Rempah'), findsOneWidget);

      // Swipe to slide 3
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Resep & Favorit 100% Offline'), findsOneWidget);
      expect(find.text('Mulai Jelajah'), findsOneWidget);
    });

    testWidgets('3. Tapping Skip ("Lewati") saves onboarding_completed and navigates to /login', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('onboarding_skip_button')));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_completed'), isTrue);
      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
    });

    testWidgets('4. Tapping Next on Slide 3 ("Mulai Jelajah") saves onboarding_completed and navigates to /login', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      // Slide 1 -> 2
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('Kisah Sejarah & Filosofi Rempah'), findsOneWidget);

      // Slide 2 -> 3
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Resep & Favorit 100% Offline'), findsOneWidget);

      // Slide 3 -> Finish
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_completed'), isTrue);
      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
    });
  });
}
```

---

## 8. Alignment & Integration Matrix

| Component | Upstream / Peer Dependency | Verification Method |
|---|---|---|
| `MainNavigationScaffold` | `IndexedStack` preservation across `HomeScreen`, `SearchScreen`, `FavoritesScreen`, `ProfileScreen` | Tab switch retains state without widget rebuilding |
| `MainNavigationBar` | `AppColors.primaryTerracotta` (`#E07A5F`), `AppDimens.radiusLg` (`24dp`), `ImageFilter.blur(15, 15)` | Visual inspect & Semantics tree matching |
| `ProfileScreen` | `AuthProvider.currentUser`, `FavoriteProvider.favoriteFoodIds`, `FoodProvider.allFoods` | Reactivity verified on favorite toggle / logout |
| `Logout Confirmation Modal` | `AuthProvider.logout()`, `FavoriteProvider.clear()` | Dialog confirm resets session and pushes `/login` |
| `NusaFoodApp` (`main.dart`) | `MultiProvider` registration, routes table, Dark OLED default theme | App launches without missing provider or route errors |
| `SearchProvider` | 300ms debounced multi-criteria query | Timer cancellation and result emission tested |
| Widget Tests | Flutter test harness with `SharedPreferences.setMockInitialValues` | `flutter test` executes all unit and widget tests with 100% pass |

---

## 9. Verification & Quality Gates

The implementer/worker must verify:
1. `flutter analyze` passes with **0 errors and 0 warnings**.
2. All 165 existing M1/M2 tests continue to pass without regression.
3. All new widget tests (`splash_routing_test.dart`, `login_screen_test.dart`, `onboarding_screen_test.dart`) pass 100%.
4. Zero unauthorized features or external cloud calls (No Firebase).
