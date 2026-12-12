# Task Assignment: worker_m2

## Milestone
Milestone 2: Offline Local Auth & Per-User Favorites Isolation

## Objective
Implement Milestone 2 end-to-end:
1. `lib/core/utils/crypto_utils.dart`: SHA-256 password hashing with salt (`sha256(password + app_salt)`), password verification, and unique ID generator.
2. `lib/core/utils/validator.dart`: RFC 5322 regex email validation, password alphanumeric validation (min 6 chars), name validation.
3. `lib/data/datasources/local_auth_source.dart`: Local offline SharedPreferences storage of user accounts, unique email check with error message "Email ini telah terdaftar di perangkat ini", credential verification, and session persistence.
4. `lib/data/datasources/local_favorite_source.dart`: Local SharedPreferences favorite storage strictly isolated by `user_favorites_${userId}`.
5. `lib/data/datasources/local_food_source.dart`: Local food dataset loader from `assets/data/foods.json` with in-memory caching and fallback for unit tests.
6. `lib/logic/auth_provider.dart`: Provider managing registration, login, session hydration, and logout conforming to `IAuthProvider`.
7. `lib/logic/favorite_provider.dart`: Provider managing user-specific favorites, optimistic toggles, SnackBar undo, and clearing on logout conforming to `IFavoriteProvider`.
8. `lib/logic/food_provider.dart`: Provider managing 35 dishes, 7 island category filtering (<50ms), and top 5 recommendation carousel curation.
9. Implement unit tests:
   - `test/unit/crypto_utils_test.dart` (10 tests)
   - `test/unit/local_auth_test.dart` (12 tests)
   - `test/unit/favorite_isolation_test.dart` (11 tests, verifying QA-05)
   - `test/unit/food_provider_test.dart` (11 tests, verifying QA-03)
10. Run `flutter pub get`, `flutter test`, and `flutter analyze`. Ensure all tests pass.

## Write Ownership
You exclusively own:
- `workspace/2026-11-10_nusa-food/app/lib/core/utils/`
- `workspace/2026-11-10_nusa-food/app/lib/data/datasources/`
- `workspace/2026-11-10_nusa-food/app/lib/logic/`
- `workspace/2026-11-10_nusa-food/app/test/unit/`

## Mandatory Integrity Warning
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

## Inputs & Specifications
- ORIGINAL_REQUEST.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Auth & Crypto Design: .agents/teamwork/explorer_m2_1/analysis.md
- Favorites & Food Logic Design: .agents/teamwork/explorer_m2_2/analysis.md
- Test Suite Architecture: .agents/teamwork/explorer_m2_3/analysis.md

## Outputs
- Implementation Log: .agents/teamwork/worker_m2/changes.md
- Handoff Report: .agents/teamwork/worker_m2/handoff.md
