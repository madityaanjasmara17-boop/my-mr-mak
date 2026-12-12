# Milestone 1 Empirical Challenge Report

**Date**: 2026-11-10T05:53:30Z  
**Agent**: `challenger_m1_1` (Critic / Empirical Challenger)  
**Target Milestone**: M1 (Project Scaffold, Data Models & 35 Dishes Dataset)  
**Verdict**: **APPROVE**

---

## 1. Executive Summary

Milestone 1 deliverables in `workspace/2026-11-10_nusa-food/app` were subjected to an independent, adversarial empirical challenge. A dedicated 12-stage automated test harness (`test/unit/empirical_m1_challenge_test.dart`) was authored and executed using `flutter test`. In addition, physical file inspection and direct data parsing were performed on `assets/data/foods.json` and `assets/images/`.

All 35 authentic Nusantara dishes:
1. Parse cleanly into `FoodModel` without data loss or exceptions.
2. Have 35 unique, physically existing, high-resolution JPEG images in `assets/images/` (file sizes between 6.6 KB and 78.0 KB).
3. Have ratings strictly bounded between 1.0 and 5.0 (actual range: 4.6 to 5.0).
4. Strictly match the 6 valid island regions: Sumatera (12), Jawa (6), Bali & NT (4), Kalimantan (4), Sulawesi (5), and Maluku & Papua (4).
5. Contain non-empty ingredient lists (6 to 10 items) and non-empty, detailed 5-step recipes.

Zero failures, zero broken schema constraints, and zero missing assets were detected.

---

## 2. Empirical Verification Questions & Findings

### Question 1: Do all 35 dishes in `assets/data/foods.json` parse cleanly into `FoodModel`?
- **Finding**: **PASS**.
- **Evidence**:
  - Total dish count in `assets/data/foods.json`: exactly 35.
  - All 35 records successfully instantiated into `FoodModel` using `FoodModel.fromJson()`.
  - No deserialization exceptions, null pointer crashes, or type coercion failures occurred.
  - Every model satisfies `food.isValid == true`.
  - Round-trip serialization (`toJson()` -> `fromJson()`) preserved full value equality and hash code parity across all 35 items.

### Question 2: Do all 35 `imagePath` files physically exist in `assets/images/`?
- **Finding**: **PASS**.
- **Evidence**:
  - Exactly 35 distinct image paths are referenced in `foods.json`.
  - All 35 paths reference `assets/images/WhatsApp Image 2026-10-30 at [timestamp].jpeg`.
  - Every single referenced file was verified physically via `File.existsSync()` and `Test-Path`.
  - 100% of files have non-zero size, ranging from 6,683 bytes to 77,973 bytes.
  - No dangling image references or missing files exist. (Total images present in directory: 36, exactly matching `PROJECT.md` line 63).

### Question 3: Are all ratings between 1.0 and 5.0, island regions match 6 valid regions, and ingredients/recipe steps non-empty?
- **Finding**: **PASS**.
- **Evidence**:
  - **Ratings**: Minimum rating is 4.6 (Kolak Pisang Kepok, Sayur Batang Talas), Maximum rating is 5.0 (Rendang Daging). All are finite numbers between 1.0 and 5.0.
  - **Island Regions**: Exactly 6 valid regions represented:
    - `Sumatera`: 12 dishes
    - `Jawa`: 6 dishes
    - `Bali & NT`: 4 dishes
    - `Kalimantan`: 4 dishes
    - `Sulawesi`: 5 dishes
    - `Maluku & Papua`: 4 dishes
  - **Ingredients**: All 35 dishes have non-empty ingredient lists with 6 to 10 authentic items each (zero blank strings).
  - **Recipe Steps**: All 35 dishes have exactly 5 clear, sequential cooking instructions (zero blank strings).

### Question 4: Issue Verdict
- **Verdict**: **APPROVE**.

---

## 3. Comprehensive 35 Dishes Empirical Audit Matrix

| ID | Dish Name | Island Region | Category | Rating | Image File Status | Physical File Size | Ingr Count | Step Count |
|---|---|---|---|---|---|---|---|---|
| 1 | Mie Aceh | Sumatera | Makanan Berat | 4.9 | Valid (Exists) | 9,242 B | 9 | 5 |
| 2 | Bika Ambon | Sumatera | Kue Tradisional | 4.8 | Valid (Exists) | 6,683 B | 8 | 5 |
| 3 | Rendang Daging | Sumatera | Makanan Berat | 5.0 | Valid (Exists) | 9,634 B | 10 | 5 |
| 4 | Pempek Palembang | Sumatera | Jajanan Khas | 4.9 | Valid (Exists) | 31,413 B | 9 | 5 |
| 5 | Siput Gonggong | Sumatera | Seafood | 4.7 | Valid (Exists) | 64,104 B | 7 | 5 |
| 6 | Ikan Salai Asap | Sumatera | Makanan Berat | 4.8 | Valid (Exists) | 47,936 B | 8 | 5 |
| 7 | Pepes Ikan Tempoyak | Sumatera | Makanan Berat | 4.7 | Valid (Exists) | 50,918 B | 8 | 5 |
| 8 | Kolak Pisang Kepok | Sumatera | Kudapan Manis | 4.6 | Valid (Exists) | 41,795 B | 7 | 5 |
| 9 | Lepat Bugis | Sumatera | Kue Tradisional | 4.7 | Valid (Exists) | 40,592 B | 7 | 5 |
| 10 | Pindang Patin Kuah Asam | Sumatera | Makanan Berat | 4.8 | Valid (Exists) | 55,351 B | 9 | 5 |
| 11 | Martabak HAR Kari | Sumatera | Jajanan Khas | 4.8 | Valid (Exists) | 77,973 B | 8 | 5 |
| 12 | Serabi Kinca Solo | Jawa | Kue Tradisional | 4.8 | Valid (Exists) | 50,414 B | 7 | 5 |
| 13 | Lumpia Goreng Semarang | Jawa | Jajanan Khas | 4.9 | Valid (Exists) | 33,067 B | 9 | 5 |
| 14 | Rawon Daging Kluwek | Jawa | Makanan Berat | 4.9 | Valid (Exists) | 44,776 B | 9 | 5 |
| 15 | Gudeg Komplit Jogja | Jawa | Makanan Berat | 4.9 | Valid (Exists) | 29,833 B | 9 | 5 |
| 16 | Ayam Betutu Khas Gianyar | Bali & NT | Makanan Berat | 4.9 | Valid (Exists) | 55,460 B | 8 | 5 |
| 17 | Ayam Taliwang Pedas | Bali & NT | Makanan Berat | 4.8 | Valid (Exists) | 41,589 B | 8 | 5 |
| 18 | Se'i Sapi Asap Timor | Bali & NT | Makanan Berat | 4.9 | Valid (Exists) | 48,584 B | 6 | 5 |
| 19 | Pempek Lenggang Panggang | Sumatera | Jajanan Khas | 4.7 | Valid (Exists) | 37,266 B | 7 | 5 |
| 20 | Soto Banjar Limau Kuit | Kalimantan | Makanan Berat | 4.8 | Valid (Exists) | 66,767 B | 9 | 5 |
| 21 | Ayam Panggang Bumbu Pontianak | Kalimantan | Makanan Berat | 4.8 | Valid (Exists) | 67,456 B | 8 | 5 |
| 22 | Sayur Asam Ikan Baung Banjar | Kalimantan | Makanan Berat | 4.7 | Valid (Exists) | 28,048 B | 9 | 5 |
| 23 | Kepiting Saus Padang Makassar | Sulawesi | Seafood | 4.9 | Valid (Exists) | 30,194 B | 9 | 5 |
| 24 | Bubur Tinutuan Manado | Sulawesi | Makanan Berat | 4.8 | Valid (Exists) | 36,683 B | 8 | 5 |
| 25 | Binte Biluhuta (Sup Jagung) | Sulawesi | Makanan Tradisional | 4.7 | Valid (Exists) | 34,659 B | 8 | 5 |
| 26 | Lawar Sayur & Daging Bali | Bali & NT | Makanan Tradisional | 4.8 | Valid (Exists) | 43,369 B | 7 | 5 |
| 27 | Sop Konro Bakar Iga | Sulawesi | Makanan Berat | 4.9 | Valid (Exists) | 47,624 B | 9 | 5 |
| 28 | Coto Makassar Sapi | Sulawesi | Makanan Berat | 4.9 | Valid (Exists) | 33,781 B | 9 | 5 |
| 29 | Papeda & Ikan Kuah Kuning | Maluku & Papua | Makanan Tradisional | 4.8 | Valid (Exists) | 22,279 B | 8 | 5 |
| 30 | Ikan Tongkol Bakar Manokwari | Maluku & Papua | Seafood | 4.8 | Valid (Exists) | 73,585 B | 6 | 5 |
| 31 | Kue Lontar Susu Kenari | Maluku & Papua | Kue Tradisional | 4.8 | Valid (Exists) | 40,648 B | 7 | 5 |
| 32 | Kepiting Soka Asap Tarakan | Kalimantan | Seafood | 4.8 | Valid (Exists) | 54,856 B | 7 | 5 |
| 33 | Nagasari Pisang Wangi | Jawa | Kue Tradisional | 4.7 | Valid (Exists) | 41,928 B | 8 | 5 |
| 34 | Sayur Batang Talas (Lompong) | Jawa | Makanan Tradisional | 4.6 | Valid (Exists) | 33,148 B | 9 | 5 |
| 35 | Ikan Kuah Kuning Pala Ternate | Maluku & Papua | Makanan Berat | 4.9 | Valid (Exists) | 43,364 B | 9 | 5 |

---

## 4. Test Suite Execution Results

Command executed:
```powershell
cd "workspace\2026-11-10_nusa-food\app"; flutter test test/unit/empirical_m1_challenge_test.dart
```

Output:
```
00:00 +0: loading D:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update/workspace/2026-11-10_nusa-food/app/test/unit/empirical_m1_challenge_test.dart
00:00 +0: Empirical Challenge - Milestone 1 Verification Harness (setUpAll)
00:00 +0: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 1: Total dish count is exactly 35
00:00 +1: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 2: All 35 dishes parse cleanly into FoodModel without runtime exceptions
00:00 +2: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 3: All 35 dishes have unique IDs and unique dish names
00:00 +3: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 4: All 35 imagePath files physically exist on disk and have non-zero size
00:00 +4: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 5: Ratings are strictly bounded between 1.0 and 5.0 (inclusive)
00:00 +5: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 6: Island regions strictly match the 6 specified geographic regions
00:00 +6: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 7: Categories strictly conform to recognized valid categories
00:00 +7: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 8: Ingredients list is non-empty, contains no blank strings, and has reasonable depth
00:00 +8: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 9: Recipe steps list is non-empty, contains no blank strings, and has sequential instructions
00:00 +9: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 10: Taste characteristics list is non-empty and contains non-blank tags
00:00 +10: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 11: Text metadata (originCity, originProvince, description, history) are detailed and non-empty
00:00 +11: Empirical Challenge - Milestone 1 Verification Harness CHALLENGE 12: Full JSON round-trip serialization symmetry across all 35 models
00:00 +12: Empirical Challenge - Milestone 1 Verification Harness (tearDownAll)
00:00 +12: All tests passed!
```

Full Unit Test Suite Execution:
```powershell
cd "workspace\2026-11-10_nusa-food\app"; flutter test
```
Result: **69 tests passed, 0 failures, 0 skipped**.
