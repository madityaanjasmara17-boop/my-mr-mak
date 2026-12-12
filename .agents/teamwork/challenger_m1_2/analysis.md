# Milestone 1 Empirical Challenge Report: Models, Serialization & Equality

**Challenger**: `challenger_m1_2`  
**Milestone**: Milestone 1 (Project Scaffold, Data Models & 35 Dishes Dataset)  
**Date**: 2026-11-10  
**Overall Risk Assessment**: LOW  
**Empirical Verdict**: **APPROVE**

---

## 1. Challenge Summary

An adversarial verification suite consisting of 20 empirical stress tests was authored and executed in Dart (`test/unit/challenger_m1_test.dart`) to stress-test data models implemented for Milestone 1:
- `FoodModel` (`lib/data/models/food_model.dart`)
- `UserModel` (`lib/data/models/user_model.dart`)
- `AuthSessionModel` (`lib/data/models/auth_session_model.dart`)

The empirical challenge targeted four core attack surfaces:
1. Deep value equality and `hashCode` consistency across distinct heap allocations.
2. Deep inequality when mutating collections (`ingredients`, `recipeSteps`, `tasteCharacteristics`).
3. Security boundary of `UserModel.toSafeJson()` preventing leakage of sensitive credentials (`passwordHash`).
4. `AuthSessionModel` lifecycle state transitions, defensive deserialization, and JSON roundtrip symmetry.

All 20 challenge tests passed (total test suite pass rate: 69/69 tests, 100%).

---

## 2. Adversarial Challenges & Stress Testing

### [Low] Challenge 1: Collection Mutation & Equality Drift in FoodModel
- **Assumption challenged**: Collections (`ingredients`, `recipeSteps`, `tasteCharacteristics`) maintain strict equality and distinct hashing in hashing collections (`Set`, `Map`).
- **Attack scenario**:
  1. Construct two identical `FoodModel` instances in distinct heap memory locations (`identical == false`).
  2. Mutate a single string inside `ingredients` (e.g. `'Daging Sapi'` -> `'Daging Kerbau'`).
  3. Reorder list items (e.g. reverse `ingredients` list).
  4. Mutate recipe step description and append extra recipe steps.
  5. Add both original and mutated instances to `Set<FoodModel>` and lookup via `Map<FoodModel, String>`.
- **Blast radius**: If equality ignores collection changes or relies on reference identity, state management providers (`FoodProvider`, `FavoriteProvider`) could fail to detect updates or cause stale UI renders.
- **Empirical result**: **PASS**.
  - Distinct identical instances evaluate to `food1 == food2` (`true`) with equal `hashCode`.
  - Mutating any collection element or reordering immediately evaluates to `food1 == food2` (`false`), with distinct hash codes.
  - `Set<FoodModel>{food1, food2}` collapses to length 1 for identical content, and expands to length 2 upon mutation.
  - `Map<FoodModel, String>` lookup with an equal distinct instance succeeds seamlessly.

### [Low] Challenge 2: UserModel DateTime Timezone Divergence vs HashCode Contract
- **Assumption challenged**: `UserModel.createdAt` comparison across UTC and Local timestamps preserves Dart's fundamental equality contract: `If a == b, then a.hashCode == b.hashCode`.
- **Attack scenario**:
  1. Instantiate `userUtc` with `DateTime.utc(2026, 11, 10, 14, 30, 0)`.
  2. Instantiate `userLocal` with `DateTime.utc(...).toLocal()`.
  3. Check `userUtc == userLocal` (uses `isAtSameMomentAs`).
  4. Verify whether `userUtc.hashCode == userLocal.hashCode` holds and whether `Set<UserModel>{userUtc, userLocal}` deduplicates to length 1.
- **Blast radius**: If `==` returns `true` but hash codes diverge, `Set<UserModel>` and `Map<UserModel, ...>` would corrupt (duplicate keys, failed lookups).
- **Empirical result**: **PASS**.
  - In the target Dart runtime, `dtUtc.hashCode` equals `dtLocal.hashCode` (`700978611`), resulting in identical `UserModel` hash codes (`419639063`).
  - `userUtc == userLocal` is `true`.
  - `Set<UserModel>{userUtc, userLocal}` correctly collapses to length 1.

### [Critical] Challenge 3: Credential Leakage via UserModel Serialization
- **Assumption challenged**: `UserModel.toSafeJson()` strictly omits `passwordHash` under all conditions, preventing credential exposure to UI, logs, and external consumers.
- **Attack scenario**:
  1. Create a `UserModel` with a high-entropy SHA-256 hash (`8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918`).
  2. Inspect `toSafeJson()` key set and nullability.
  3. Execute `jsonEncode(user.toSafeJson())` and perform substring search for `'passwordHash'` and the raw hash string.
  4. Compare with `toJson()`.
- **Blast radius**: If `passwordHash` is exposed in safe JSON, sensitive hashes could leak into debug logs, UI view models, analytics, or unauthorized client payloads.
- **Empirical result**: **PASS**.
  - `safeJson.containsKey('passwordHash')` is strictly `false`.
  - `safeJson['passwordHash']` is `null`.
  - Serialized string `jsonEncode(user.toSafeJson())` contains neither the substring `"passwordHash"` nor the raw hash value.
  - Safe JSON map length is exactly 4 (`id`, `name`, `email`, `createdAt`).
  - In contrast, `toJson()` preserves `passwordHash` for local persistence.

### [Medium] Challenge 4: AuthSessionModel Lifecycle Transitions and Malformed JSON Deserialization
- **Assumption challenged**: `AuthSessionModel` transitions correctly between guest and authenticated states, and handles corrupted or missing JSON fields defensively.
- **Attack scenario**:
  1. Test initial guest state via `AuthSessionModel.unauthenticated()`.
  2. Transition to authenticated state via `AuthSessionModel.authenticated(...)` and `AuthSessionModel.fromUser(...)`.
  3. Transition from authenticated back to unauthenticated via `copyWith(clearUserData: true)`.
  4. Deserialize empty JSON `{}` and malformed date strings (`'lastActiveAt': 'invalid-date'`).
  5. Test `toJson() -> jsonEncode() -> jsonDecode() -> fromJson()` roundtrip symmetry.
- **Blast radius**: Corrupted local session data in SharedPreferences could cause unhandled exceptions during app startup (Splash screen crash) or leave ghost user data active after logout.
- **Empirical result**: **PASS**.
  - `copyWith(clearUserData: true)` strictly resets to `AuthSessionModel.unauthenticated()`.
  - Empty JSON `{}` defaults safely to guest session (`isLoggedIn: false`, null values).
  - Malformed date string gracefully parses to `null` via `DateTime.tryParse` without throwing `FormatException`.
  - Full serialization roundtrip preserves exact equality and hash code.

---

## 3. Stress Test Results Summary

| Test Case | Scenario | Expected Behavior | Actual Behavior | Verdict |
|---|---|---|---|---|
| TC-01 | Distinct identical FoodModel instances | `food1 == food2 && hash1 == hash2 && Set.len == 1` | Verified identical hash and set length 1 | PASS |
| TC-02 | Modify ingredients element | `food1 != food2 && hash1 != hash2 && Set.len == 2` | Disjoint equality and hash confirmed | PASS |
| TC-03 | Reorder ingredients list | `food1 != food2 && Set.len == 2` | Order-sensitive inequality confirmed | PASS |
| TC-04 | Modify recipeSteps element | `food1 != food2 && Set.len == 2` | Inequality confirmed | PASS |
| TC-05 | Add extra recipe step | `food1 != food2 && Set.len == 2` | Inequality confirmed | PASS |
| TC-06 | Modify tasteCharacteristics | `food1 != food2 && Set.len == 2` | Inequality confirmed | PASS |
| TC-07 | Null vs non-null funFact | Clear distinction in equality and hash | Verified | PASS |
| TC-08 | copyWith list mutation protection | External list mutation does not mutate FoodModel | Verified defensive copy | PASS |
| TC-09 | Distinct identical UserModel instances | `user1 == user2 && hash1 == hash2 && Set.len == 1` | Verified identical hash and set length 1 | PASS |
| TC-10 | Modify UserModel id / name / email / hash / date | All variations break equality and separate in Set | All 5 variants produce inequality | PASS |
| TC-11 | UserModel UTC vs Local DateTime equality | `userUtc == userLocal && hashUtc == hashLocal` | Equal moment and equal hash code | PASS |
| TC-12 | UserModel.toSafeJson() key omission | `'passwordHash'` key not present in Map | `containsKey('passwordHash') == false` | PASS |
| TC-13 | UserModel.toSafeJson() stringified payload | String does not contain `'passwordHash'` or hash value | Zero occurrences found | PASS |
| TC-14 | UserModel.toSafeJson() field retention | Retains `id`, `name`, `email`, `createdAt` intact | Exactly 4 fields retained | PASS |
| TC-15 | AuthSession unauthenticated -> authenticated | Factories set all properties accurately | Properties populated correctly | PASS |
| TC-16 | AuthSession authenticated -> unauthenticated | `copyWith(clearUserData: true)` resets completely | Equals `unauthenticated()` | PASS |
| TC-17 | AuthSession unauthenticated roundtrip | `toJson() -> fromJson()` preserves state | Equals original session | PASS |
| TC-18 | AuthSession authenticated roundtrip | JSON roundtrip preserves all timestamps and IDs | Equals original session | PASS |
| TC-19 | AuthSession defensive deserialization | Empty JSON `{}` and invalid date format | No exception; defaults safely | PASS |
| TC-20 | AuthSession equality & hash consistency | Two distinct authenticated sessions match | `session1 == session2 && hash1 == hash2` | PASS |

---

## 4. Unchallenged Areas

- **UI Widget Rendering and Navigation Flows**: Assigned to Milestone 3 / Milestone 4.
- **SharedPreferences physical I/O disk writes**: Assigned to Milestone 2 (`LocalAuthSource` and `LocalFavoriteSource`).
- **35 Dishes Dataset completeness and image files validation**: Independently covered by peer challenger `challenger_m1_1`.

---

## 5. Final Verdict

**Verdict**: **APPROVE**  
All core data models (`FoodModel`, `UserModel`, `AuthSessionModel`) exhibit deterministic deep value equality, robust hash code consistency, complete credential isolation via `toSafeJson()`, and defensive session state handling. Milestone 1 data modeling specifications are verified and ready for Milestone 2 integration.
