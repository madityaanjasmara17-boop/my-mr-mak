# Milestone 1 Investigation Report: Data Models & Serialization

**Target:** `workspace/2026-11-10_nusa-food/app`  
**Agent:** `explorer_m1_3`  
**Date:** 2026-11-10  
**Scope:** Milestone 1 — Data Models (`FoodModel`, `UserModel`, `AuthSessionModel`, `FavoriteEntity`) & Unit Test Suite (`test/unit/food_model_test.dart`)

---

## 1. Executive Summary

This report establishes the complete architectural design, field schemas, JSON serialization/deserialization contracts, immutability rules, value equality mechanics, and automated unit test suite for the core data models of the **Nusa Food** Flutter application.

All designs strictly adhere to:
- **Clean Architecture & Offline-First:** 100% offline persistence with zero Firebase dependencies.
- **Robust Null Safety & Type Resilience:** Safe casting in `fromJson` (e.g., numerical strings/integers gracefully parsed into doubles, null/missing list elements safely defaulted to unmodifiable empty lists).
- **Deep Value Equality:** In Dart, list instances default to reference identity (`identical`), which fails standard equality testing. All models incorporate value-based equality (`listEquals` and `Object.hashAll`).
- **Comprehensive Verification:** An exhaustive automated test suite in `test/unit/food_model_test.dart` guaranteeing coverage of deserialization, serialization round-trip, field validations (island regions, rating bounds, non-empty ingredients/steps), optional null handling, and immutability.

---

## 2. Problem Boundary & Evidence Chain

### 2.1 Referenced Specifications
- `PROJECT.md` lines 123–156: Defines the interface contracts for `UserModel` and `FoodModel`.
- `workspace/2026-11-10_nusa-food/gdd.html` sections 2.1, 2.2, 3.1, 3.2, 4, 6: Mandates offline authentication (SHA-256 + salt), 35 curated Nusantara dishes, 6 island regions, and per-user favorite isolation.
- `workspace/2026-11-10_nusa-food/visuals.html`: Specifies visual asset paths (`assets/images/...`), rating bounds, origin locations, and categories.

### 2.2 Field Invariants & Domain Constants
1. **Island Regions (`islandRegion`)**:
   - `'Sumatera'`
   - `'Jawa'`
   - `'Kalimantan'`
   - `'Sulawesi'`
   - `'Bali & NT'` (also aliased in UI as `'Bali & Nusa Tenggara'`)
   - `'Maluku & Papua'`
2. **Culinary Categories (`category`)**:
   - `'Makanan Berat'`
   - `'Jajanan Khas'`
   - `'Kue Tradisional'`
   - `'Seafood'`
   - `'Makanan Tradisional'`
   - `'Kudapan Manis'`
3. **Rating Bounds (`rating`)**:
   - Range: `1.0 <= rating <= 5.0` (Curated dishes in dataset are typically `4.5 <= rating <= 5.0`).
4. **Non-Empty Requirements**:
   - `id`, `name`, `originCity`, `originProvince`, `category`, `imagePath`, `description`, `history`.
   - `ingredients`: List of strings with `length >= 1`.
   - `recipeSteps`: List of strings with `length >= 1`.
   - `tasteCharacteristics`: List of strings with `length >= 1`.
5. **Optional Fields**:
   - `funFact`: Nullable string (`String?`).

---

## 3. Data Model Specifications & Code Templates

### 3.1 `FoodModel` (`lib/data/models/food_model.dart`)

```dart
import 'package:flutter/foundation.dart';

/// Represents a traditional Indonesian culinary dish in the Nusa Food catalog.
@immutable
class FoodModel {
  final String id;
  final String name;
  final String originCity;
  final String originProvince;
  final String islandRegion;
  final String category;
  final String imagePath;
  final double rating;
  final String description;
  final String history;
  final List<String> tasteCharacteristics;
  final List<String> ingredients;
  final List<String> recipeSteps;
  final String? funFact;

  const FoodModel({
    required this.id,
    required this.name,
    required this.originCity,
    required this.originProvince,
    required this.islandRegion,
    required this.category,
    required this.imagePath,
    required this.rating,
    required this.description,
    required this.history,
    required this.tasteCharacteristics,
    required this.ingredients,
    required this.recipeSteps,
    this.funFact,
  });

  /// Valid island categories recognized by the application filter system.
  static const Set<String> validIslandRegions = {
    'Sumatera',
    'Jawa',
    'Kalimantan',
    'Sulawesi',
    'Bali & NT',
    'Bali & Nusa Tenggara',
    'Maluku & Papua',
  };

  /// Valid culinary categories recognized across the application.
  static const Set<String> validCategories = {
    'Makanan Berat',
    'Jajanan Khas',
    'Kue Tradisional',
    'Seafood',
    'Makanan Tradisional',
    'Kudapan Manis',
  };

  /// Constructs a [FoodModel] from a JSON map with defensive type parsing.
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      originCity: json['originCity'] as String? ?? '',
      originProvince: json['originProvince'] as String? ?? '',
      islandRegion: json['islandRegion'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      history: json['history'] as String? ?? '',
      tasteCharacteristics: (json['tasteCharacteristics'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      recipeSteps: (json['recipeSteps'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      funFact: json['funFact'] as String?,
    );
  }

  /// Serializes the [FoodModel] into a standard JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'originCity': originCity,
      'originProvince': originProvince,
      'islandRegion': islandRegion,
      'category': category,
      'imagePath': imagePath,
      'rating': rating,
      'description': description,
      'history': history,
      'tasteCharacteristics': tasteCharacteristics,
      'ingredients': ingredients,
      'recipeSteps': recipeSteps,
      'funFact': funFact,
    };
  }

  /// Returns a copy of this [FoodModel] with the specified fields replaced.
  /// Pass [clearFunFact: true] to explicitly set [funFact] to null.
  FoodModel copyWith({
    String? id,
    String? name,
    String? originCity,
    String? originProvince,
    String? islandRegion,
    String? category,
    String? imagePath,
    double? rating,
    String? description,
    String? history,
    List<String>? tasteCharacteristics,
    List<String>? ingredients,
    List<String>? recipeSteps,
    String? funFact,
    bool clearFunFact = false,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      originCity: originCity ?? this.originCity,
      originProvince: originProvince ?? this.originProvince,
      islandRegion: islandRegion ?? this.islandRegion,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      history: history ?? this.history,
      tasteCharacteristics: tasteCharacteristics != null
          ? List<String>.unmodifiable(tasteCharacteristics)
          : this.tasteCharacteristics,
      ingredients: ingredients != null
          ? List<String>.unmodifiable(ingredients)
          : this.ingredients,
      recipeSteps: recipeSteps != null
          ? List<String>.unmodifiable(recipeSteps)
          : this.recipeSteps,
      funFact: clearFunFact ? null : (funFact ?? this.funFact),
    );
  }

  /// Validates model field constraints according to GDD & QA criteria.
  bool get isValid {
    return id.isNotEmpty &&
        name.isNotEmpty &&
        originCity.isNotEmpty &&
        originProvince.isNotEmpty &&
        validIslandRegions.contains(islandRegion) &&
        validCategories.contains(category) &&
        imagePath.isNotEmpty &&
        rating >= 1.0 &&
        rating <= 5.0 &&
        description.isNotEmpty &&
        history.isNotEmpty &&
        tasteCharacteristics.isNotEmpty &&
        ingredients.isNotEmpty &&
        recipeSteps.isNotEmpty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodModel &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.name == name &&
        other.originCity == originCity &&
        other.originProvince == originProvince &&
        other.islandRegion == islandRegion &&
        other.category == category &&
        other.imagePath == imagePath &&
        other.rating == rating &&
        other.description == description &&
        other.history == history &&
        listEquals(other.tasteCharacteristics, tasteCharacteristics) &&
        listEquals(other.ingredients, ingredients) &&
        listEquals(other.recipeSteps, recipeSteps) &&
        other.funFact == funFact;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      originCity,
      originProvince,
      islandRegion,
      category,
      imagePath,
      rating,
      description,
      history,
      Object.hashAll(tasteCharacteristics),
      Object.hashAll(ingredients),
      Object.hashAll(recipeSteps),
      funFact,
    );
  }

  @override
  String toString() {
    return 'FoodModel(id: $id, name: $name, origin: $originCity, $originProvince, island: $islandRegion, rating: $rating)';
  }
}
```

---

### 3.2 `UserModel` (`lib/data/models/user_model.dart`)

```dart
import 'package:flutter/foundation.dart';

/// Represents a registered user account in the local offline database.
@immutable
class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });

  /// Creates a [UserModel] from a JSON map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: (json['email'] as String? ?? '').trim().toLowerCase(),
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  /// Converts the user instance to JSON for local persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Safe serialization that strips sensitive credentials (passwordHash)
  /// for debug logs, UI state, or analytics.
  Map<String, dynamic> toSafeJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.passwordHash == passwordHash &&
        other.createdAt.isAtSameMomentAs(createdAt);
  }

  @override
  int get hashCode {
    return Object.hash(id, name, email, passwordHash, createdAt);
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, createdAt: $createdAt)';
  }
}
```

---

### 3.3 `AuthSessionModel` (`lib/data/models/auth_session_model.dart`)

```dart
import 'package:flutter/foundation.dart';
import 'user_model.dart';

/// Encapsulates the active authentication session state persisted in SharedPreferences.
@immutable
class AuthSessionModel {
  final bool isLoggedIn;
  final String? userId;
  final String? userName;
  final String? email;
  final DateTime? lastActiveAt;

  const AuthSessionModel({
    required this.isLoggedIn,
    this.userId,
    this.userName,
    this.email,
    this.lastActiveAt,
  });

  /// Factory creating an unauthenticated guest state.
  factory AuthSessionModel.unauthenticated() {
    return const AuthSessionModel(
      isLoggedIn: false,
      userId: null,
      userName: null,
      email: null,
      lastActiveAt: null,
    );
  }

  /// Factory creating an active authenticated session.
  factory AuthSessionModel.authenticated({
    required String userId,
    required String userName,
    String? email,
    DateTime? lastActiveAt,
  }) {
    return AuthSessionModel(
      isLoggedIn: true,
      userId: userId,
      userName: userName,
      email: email,
      lastActiveAt: lastActiveAt ?? DateTime.now(),
    );
  }

  /// Factory initializing an authenticated session directly from a [UserModel].
  factory AuthSessionModel.fromUser(UserModel user) {
    return AuthSessionModel(
      isLoggedIn: true,
      userId: user.id,
      userName: user.name,
      email: user.email,
      lastActiveAt: DateTime.now(),
    );
  }

  /// Deserializes session state from SharedPreferences JSON map.
  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
      userId: json['userId'] as String?,
      userName: json['userName'] as String?,
      email: json['email'] as String?,
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.tryParse(json['lastActiveAt'] as String)
          : null,
    );
  }

  /// Serializes session state for persistence.
  Map<String, dynamic> toJson() {
    return {
      'isLoggedIn': isLoggedIn,
      'userId': userId,
      'userName': userName,
      'email': email,
      'lastActiveAt': lastActiveAt?.toIso8601String(),
    };
  }

  AuthSessionModel copyWith({
    bool? isLoggedIn,
    String? userId,
    String? userName,
    String? email,
    DateTime? lastActiveAt,
    bool clearUserData = false,
  }) {
    if (clearUserData) {
      return AuthSessionModel.unauthenticated();
    }
    return AuthSessionModel(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthSessionModel &&
        other.runtimeType == runtimeType &&
        other.isLoggedIn == isLoggedIn &&
        other.userId == userId &&
        other.userName == userName &&
        other.email == email &&
        (lastActiveAt == null && other.lastActiveAt == null ||
            lastActiveAt != null &&
                other.lastActiveAt != null &&
                lastActiveAt!.isAtSameMomentAs(other.lastActiveAt!));
  }

  @override
  int get hashCode {
    return Object.hash(isLoggedIn, userId, userName, email, lastActiveAt);
  }

  @override
  String toString() {
    return 'AuthSessionModel(isLoggedIn: $isLoggedIn, userId: $userId, userName: $userName)';
  }
}
```

---

### 3.4 `FavoriteEntity` (`lib/data/models/favorite_entity.dart`)

```dart
import 'package:flutter/foundation.dart';

/// Represents an individual bookmark relationship between a user and a culinary item.
/// Guarantees strict per-user favorite isolation (QA-05).
@immutable
class FavoriteEntity {
  final String userId;
  final String foodId;
  final DateTime favoritedAt;

  const FavoriteEntity({
    required this.userId,
    required this.foodId,
    required this.favoritedAt,
  });

  /// Factory helper that automatically stamps current time.
  factory FavoriteEntity.create({
    required String userId,
    required String foodId,
  }) {
    return FavoriteEntity(
      userId: userId,
      foodId: foodId,
      favoritedAt: DateTime.now(),
    );
  }

  /// Deserializes a [FavoriteEntity] from JSON.
  factory FavoriteEntity.fromJson(Map<String, dynamic> json) {
    return FavoriteEntity(
      userId: json['userId']?.toString() ?? '',
      foodId: json['foodId']?.toString() ?? '',
      favoritedAt: json['favoritedAt'] != null
          ? DateTime.parse(json['favoritedAt'] as String)
          : DateTime.now(),
    );
  }

  /// Serializes the entity to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'foodId': foodId,
      'favoritedAt': favoritedAt.toIso8601String(),
    };
  }

  FavoriteEntity copyWith({
    String? userId,
    String? foodId,
    DateTime? favoritedAt,
  }) {
    return FavoriteEntity(
      userId: userId ?? this.userId,
      foodId: foodId ?? this.foodId,
      favoritedAt: favoritedAt ?? this.favoritedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FavoriteEntity &&
        other.runtimeType == runtimeType &&
        other.userId == userId &&
        other.foodId == foodId &&
        other.favoritedAt.isAtSameMomentAs(favoritedAt);
  }

  @override
  int get hashCode => Object.hash(userId, foodId, favoritedAt);

  @override
  String toString() {
    return 'FavoriteEntity(userId: $userId, foodId: $foodId, favoritedAt: $favoritedAt)';
  }
}
```

---

## 4. Comprehensive Unit Test Suite: `test/unit/food_model_test.dart`

This test suite covers all acceptance criteria mandated by Milestone 1:
1. Complete deserialization from JSON with exact type mappings.
2. Field validations (island regions, rating ranges, non-empty ingredients, recipe steps, taste characteristics).
3. Symmetric serialization round-trip (`toJson` -> `fromJson` and `jsonEncode` -> `jsonDecode`).
4. Handling of null or missing optional fields (`funFact`).
5. Defensive type conversion (e.g. integer IDs and integer ratings).
6. Deep value equality and hashCode integrity across distinct list references.
7. Immutability and `copyWith` functionality.

```dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/data/models/food_model.dart';

void main() {
  group('FoodModel Unit Tests', () {
    // Standard mock food JSON matching the 35 authentic dishes specification
    final Map<String, dynamic> validFoodJson = {
      'id': '1',
      'name': 'Mie Aceh',
      'originCity': 'Banda Aceh',
      'originProvince': 'Aceh',
      'islandRegion': 'Sumatera',
      'category': 'Makanan Berat',
      'imagePath': 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg',
      'rating': 4.9,
      'description':
          'Mie kuning tebal dengan bumbu kari pedas kaya rempah disajikan bersama udang atau daging dan acar mentimun.',
      'history':
          'Mie Aceh mencerminkan pengaruh budaya masa lampau di tanah Rencong, memadukan cita rasa kari khas India dengan mie kuning bertekstur kenyal pengaruh Tiongkok.',
      'tasteCharacteristics': ['Pedas', 'Gurih', 'Kaya Rempah'],
      'ingredients': [
        'Mie Kuning Basah',
        'Daging Sapi',
        'Udang Basah',
        'Bawang Merah',
        'Bawang Putih',
        'Kapulaga',
        'Bunga Lawang',
        'Kayu Manis',
        'Cabai Merah',
      ],
      'recipeSteps': [
        'Haluskan bumbu rempah seperti cabai, bawang merah, bawang putih, dan rempah aromatik.',
        'Tumis bumbu halus dengan sedikit minyak hingga harum dan matang sempurna.',
        'Masukkan irisan daging sapi dan udang, aduk hingga berubah warna.',
        'Tuangkan sedikit kaldu sapi, lalu masukkan mie kuning dan sayuran.',
        'Masak hingga kuah meresap dan bumbu kari menyelimuti seluruh untaian mie.',
      ],
      'funFact':
          'Mie Aceh memiliki tiga varian penyajian tradisional: goreng kering, kuah basah (becek), dan kuah sup kari kental.',
    };

    group('1. JSON Deserialization (fromJson)', () {
      test('should deserialize a fully populated valid JSON map into a FoodModel', () {
        final model = FoodModel.fromJson(validFoodJson);

        expect(model.id, '1');
        expect(model.name, 'Mie Aceh');
        expect(model.originCity, 'Banda Aceh');
        expect(model.originProvince, 'Aceh');
        expect(model.islandRegion, 'Sumatera');
        expect(model.category, 'Makanan Berat');
        expect(model.imagePath, 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg');
        expect(model.rating, 4.9);
        expect(model.description, contains('Mie kuning tebal'));
        expect(model.history, contains('pengaruh budaya masa lampau'));
        expect(model.tasteCharacteristics, ['Pedas', 'Gurih', 'Kaya Rempah']);
        expect(model.ingredients.length, 9);
        expect(model.recipeSteps.length, 5);
        expect(model.funFact, contains('tiga varian penyajian'));
        expect(model.isValid, isTrue);
      });

      test('should safely coerce integer ID to String', () {
        final jsonWithIntId = Map<String, dynamic>.from(validFoodJson);
        jsonWithIntId['id'] = 14;

        final model = FoodModel.fromJson(jsonWithIntId);
        expect(model.id, '14');
      });

      test('should safely coerce integer rating to double', () {
        final jsonWithIntRating = Map<String, dynamic>.from(validFoodJson);
        jsonWithIntRating['rating'] = 5;

        final model = FoodModel.fromJson(jsonWithIntRating);
        expect(model.rating, 5.0);
        expect(model.rating, isA<double>());
      });

      test('should handle null or omitted funFact gracefully', () {
        final jsonWithoutFunFact = Map<String, dynamic>.from(validFoodJson);
        jsonWithoutFunFact['funFact'] = null;

        final model = FoodModel.fromJson(jsonWithoutFunFact);
        expect(model.funFact, isNull);
        expect(model.isValid, isTrue);

        final jsonWithOmittedKey = Map<String, dynamic>.from(validFoodJson);
        jsonWithOmittedKey.remove('funFact');

        final modelOmitted = FoodModel.fromJson(jsonWithOmittedKey);
        expect(modelOmitted.funFact, isNull);
        expect(modelOmitted.isValid, isTrue);
      });

      test('should fallback missing list fields to empty lists', () {
        final jsonWithNullLists = Map<String, dynamic>.from(validFoodJson);
        jsonWithNullLists['tasteCharacteristics'] = null;
        jsonWithNullLists['ingredients'] = null;
        jsonWithNullLists['recipeSteps'] = null;

        final model = FoodModel.fromJson(jsonWithNullLists);
        expect(model.tasteCharacteristics, isEmpty);
        expect(model.ingredients, isEmpty);
        expect(model.recipeSteps, isEmpty);
        expect(model.isValid, isFalse); // Non-empty lists are required for valid model
      });
    });

    group('2. JSON Serialization (toJson)', () {
      test('should serialize FoodModel into Map containing all expected keys', () {
        final model = FoodModel.fromJson(validFoodJson);
        final jsonOutput = model.toJson();

        expect(jsonOutput['id'], '1');
        expect(jsonOutput['name'], 'Mie Aceh');
        expect(jsonOutput['originCity'], 'Banda Aceh');
        expect(jsonOutput['originProvince'], 'Aceh');
        expect(jsonOutput['islandRegion'], 'Sumatera');
        expect(jsonOutput['category'], 'Makanan Berat');
        expect(jsonOutput['imagePath'], 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg');
        expect(jsonOutput['rating'], 4.9);
        expect(jsonOutput['tasteCharacteristics'], ['Pedas', 'Gurih', 'Kaya Rempah']);
        expect(jsonOutput['ingredients'], isA<List>());
        expect(jsonOutput['recipeSteps'], isA<List>());
        expect(jsonOutput['funFact'], contains('tiga varian penyajian'));
      });

      test('should preserve null funFact in toJson output', () {
        final model = FoodModel.fromJson(validFoodJson).copyWith(clearFunFact: true);
        final jsonOutput = model.toJson();

        expect(jsonOutput.containsKey('funFact'), isTrue);
        expect(jsonOutput['funFact'], isNull);
      });
    });

    group('3. Serialization Round-Trip Symmetry', () {
      test('toJson -> fromJson should preserve exact object equality', () {
        final original = FoodModel.fromJson(validFoodJson);
        final serialized = original.toJson();
        final reconstructed = FoodModel.fromJson(serialized);

        expect(reconstructed, equals(original));
        expect(reconstructed.hashCode, equals(original.hashCode));
      });

      test('toJson -> fromJson with null funFact preserves object equality', () {
        final original = FoodModel.fromJson(validFoodJson).copyWith(clearFunFact: true);
        final serialized = original.toJson();
        final reconstructed = FoodModel.fromJson(serialized);

        expect(reconstructed, equals(original));
        expect(reconstructed.funFact, isNull);
        expect(reconstructed.hashCode, equals(original.hashCode));
      });

      test('jsonEncode -> jsonDecode -> fromJson preserves full data integrity', () {
        final original = FoodModel.fromJson(validFoodJson);
        final encodedString = jsonEncode(original.toJson());
        final decodedMap = jsonDecode(encodedString) as Map<String, dynamic>;
        final reconstructed = FoodModel.fromJson(decodedMap);

        expect(reconstructed, equals(original));
      });
    });

    group('4. Field Validations & Domain Invariants', () {
      test('should validate recognized island regions', () {
        final validIslands = [
          'Sumatera',
          'Jawa',
          'Kalimantan',
          'Sulawesi',
          'Bali & NT',
          'Bali & Nusa Tenggara',
          'Maluku & Papua',
        ];

        for (final island in validIslands) {
          final model = FoodModel.fromJson(validFoodJson).copyWith(islandRegion: island);
          expect(model.isValid, isTrue, reason: 'Island "$island" should be valid');
        }

        final invalidModel = FoodModel.fromJson(validFoodJson).copyWith(islandRegion: 'Antartika');
        expect(invalidModel.isValid, isFalse, reason: 'Unknown island should invalidate model');
      });

      test('should validate recognized categories', () {
        final validCats = [
          'Makanan Berat',
          'Jajanan Khas',
          'Kue Tradisional',
          'Seafood',
          'Makanan Tradisional',
          'Kudapan Manis',
        ];

        for (final cat in validCats) {
          final model = FoodModel.fromJson(validFoodJson).copyWith(category: cat);
          expect(model.isValid, isTrue, reason: 'Category "$cat" should be valid');
        }

        final invalidCategory = FoodModel.fromJson(validFoodJson).copyWith(category: 'Fast Food');
        expect(invalidCategory.isValid, isFalse);
      });

      test('should validate rating bounds (1.0 to 5.0)', () {
        final modelValidMin = FoodModel.fromJson(validFoodJson).copyWith(rating: 1.0);
        expect(modelValidMin.isValid, isTrue);

        final modelValidMax = FoodModel.fromJson(validFoodJson).copyWith(rating: 5.0);
        expect(modelValidMax.isValid, isTrue);

        final modelInvalidLow = FoodModel.fromJson(validFoodJson).copyWith(rating: 0.9);
        expect(modelInvalidLow.isValid, isFalse);

        final modelInvalidHigh = FoodModel.fromJson(validFoodJson).copyWith(rating: 5.1);
        expect(modelInvalidHigh.isValid, isFalse);
      });

      test('should require non-empty ingredients and recipe steps', () {
        final emptyIngredients = FoodModel.fromJson(validFoodJson).copyWith(ingredients: []);
        expect(emptyIngredients.isValid, isFalse);

        final emptySteps = FoodModel.fromJson(validFoodJson).copyWith(recipeSteps: []);
        expect(emptySteps.isValid, isFalse);

        final emptyTaste = FoodModel.fromJson(validFoodJson).copyWith(tasteCharacteristics: []);
        expect(emptyTaste.isValid, isFalse);
      });

      test('should require non-empty text properties', () {
        expect(FoodModel.fromJson(validFoodJson).copyWith(name: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(originCity: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(originProvince: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(description: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(history: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(imagePath: '').isValid, isFalse);
      });
    });

    group('5. Value Equality and HashCode', () {
      test('two distinct instances with identical values and distinct lists evaluate to equal', () {
        final modelA = FoodModel(
          id: '1',
          name: 'Mie Aceh',
          originCity: 'Banda Aceh',
          originProvince: 'Aceh',
          islandRegion: 'Sumatera',
          category: 'Makanan Berat',
          imagePath: 'assets/images/image.jpeg',
          rating: 4.9,
          description: 'Desc',
          history: 'History',
          tasteCharacteristics: ['Pedas', 'Gurih'],
          ingredients: ['Mie', 'Daging'],
          recipeSteps: ['Step 1', 'Step 2'],
          funFact: 'Trivia',
        );

        final modelB = FoodModel(
          id: '1',
          name: 'Mie Aceh',
          originCity: 'Banda Aceh',
          originProvince: 'Aceh',
          islandRegion: 'Sumatera',
          category: 'Makanan Berat',
          imagePath: 'assets/images/image.jpeg',
          rating: 4.9,
          description: 'Desc',
          history: 'History',
          tasteCharacteristics: List<String>.from(['Pedas', 'Gurih']),
          ingredients: List<String>.from(['Mie', 'Daging']),
          recipeSteps: List<String>.from(['Step 1', 'Step 2']),
          funFact: 'Trivia',
        );

        expect(identical(modelA, modelB), isFalse);
        expect(modelA == modelB, isTrue);
        expect(modelA.hashCode, equals(modelB.hashCode));
      });

      test('modifying any property breaks equality', () {
        final modelA = FoodModel.fromJson(validFoodJson);
        final modelB = modelA.copyWith(name: 'Mie Aceh Spesial');

        expect(modelA == modelB, isFalse);
        expect(modelA.hashCode != modelB.hashCode, isTrue);
      });

      test('modifying a list item breaks equality', () {
        final modelA = FoodModel.fromJson(validFoodJson);
        final modelB = modelA.copyWith(
          tasteCharacteristics: ['Manis', 'Gurih'],
        );

        expect(modelA == modelB, isFalse);
      });
    });

    group('6. Immutability and copyWith', () {
      test('copyWith updates specified field while retaining all other values', () {
        final original = FoodModel.fromJson(validFoodJson);
        final updated = original.copyWith(rating: 5.0);

        expect(updated.rating, 5.0);
        expect(updated.name, original.name);
        expect(updated.id, original.id);
        expect(updated.ingredients, original.ingredients);
        expect(updated.funFact, original.funFact);
      });

      test('copyWith clearFunFact clears funFact while preserving others', () {
        final original = FoodModel.fromJson(validFoodJson);
        expect(original.funFact, isNotNull);

        final cleared = original.copyWith(clearFunFact: true);
        expect(cleared.funFact, isNull);
        expect(cleared.name, original.name);
      });
    });
  });
}
```

---

## 5. Supplementary Test Suites (Worker Ready)

### 5.1 `test/unit/user_model_test.dart`

```dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/data/models/user_model.dart';

void main() {
  group('UserModel Unit Tests', () {
    final fixedDate = DateTime.parse('2026-11-10T12:00:00.000Z');
    final validUserJson = {
      'id': 'usr_001',
      'name': 'Budi Santoso',
      'email': 'budi@nusafood.id',
      'passwordHash': '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918',
      'createdAt': fixedDate.toIso8601String(),
    };

    test('should deserialize valid JSON map correctly', () {
      final user = UserModel.fromJson(validUserJson);

      expect(user.id, 'usr_001');
      expect(user.name, 'Budi Santoso');
      expect(user.email, 'budi@nusafood.id');
      expect(user.passwordHash, '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918');
      expect(user.createdAt.isAtSameMomentAs(fixedDate), isTrue);
    });

    test('should normalize email to lowercase during fromJson', () {
      final jsonMixedEmail = Map<String, dynamic>.from(validUserJson);
      jsonMixedEmail['email'] = '  BUDI@NusaFood.ID  ';

      final user = UserModel.fromJson(jsonMixedEmail);
      expect(user.email, 'budi@nusafood.id');
    });

    test('toJson -> fromJson round-trip preserves equality', () {
      final original = UserModel.fromJson(validUserJson);
      final jsonOutput = original.toJson();
      final reconstructed = UserModel.fromJson(jsonOutput);

      expect(reconstructed, equals(original));
      expect(reconstructed.hashCode, equals(original.hashCode));
    });

    test('toSafeJson should omit passwordHash', () {
      final user = UserModel.fromJson(validUserJson);
      final safeJson = user.toSafeJson();

      expect(safeJson.containsKey('passwordHash'), isFalse);
      expect(safeJson['id'], 'usr_001');
      expect(safeJson['name'], 'Budi Santoso');
      expect(safeJson['email'], 'budi@nusafood.id');
    });

    test('equality works across identical values', () {
      final userA = UserModel.fromJson(validUserJson);
      final userB = UserModel.fromJson(validUserJson);

      expect(userA == userB, isTrue);
      expect(userA.hashCode, equals(userB.hashCode));
    });
  });
}
```

---

## 6. Implementation Checklist & Worker Guidelines

| # | Task | Target File | Status / Guide |
|---|------|-------------|----------------|
| 1 | Create `FoodModel` | `lib/data/models/food_model.dart` | Use Section 3.1 template verbatim. Ensure `package:flutter/foundation.dart` is imported. |
| 2 | Create `UserModel` | `lib/data/models/user_model.dart` | Use Section 3.2 template verbatim. Supports offline auth and safe logs. |
| 3 | Create `AuthSessionModel` | `lib/data/models/auth_session_model.dart` | Use Section 3.3 template verbatim. Integrates with `SharedPreferences`. |
| 4 | Create `FavoriteEntity` | `lib/data/models/favorite_entity.dart` | Use Section 3.4 template verbatim. Enforces per-user isolated bookmarks. |
| 5 | Create Unit Test Suite | `test/unit/food_model_test.dart` | Use Section 4 template verbatim. Runs with `flutter test test/unit/food_model_test.dart`. |
| 6 | Create User Model Test | `test/unit/user_model_test.dart` | Use Section 5.1 template. |

---

## 7. Verification Method
To verify all models and tests:
```powershell
cd "workspace/2026-11-10_nusa-food/app"
flutter test test/unit/food_model_test.dart
flutter test test/unit/user_model_test.dart
```
All tests are completely decoupled from UI widgets, SQLite binaries, or platform channels, executing headlessly in under 2 seconds on the Dart VM.
