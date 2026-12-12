# Task Assignment: explorer_m2_3

## Milestone
Milestone 2: Offline Local Auth & Per-User Favorites Isolation

## Objective
Design the automated unit test suite for Milestone 2:
1. `test/unit/crypto_utils_test.dart`: Test SHA-256 password hashing with salt, deterministic output, salt perturbation, empty string handling.
2. `test/unit/local_auth_test.dart`: Test offline registration, duplicate email rejection with exact error message, successful login with correct password, login rejection on bad password, session persistence and clearing on logout.
3. `test/unit/favorite_isolation_test.dart`: Test strict multi-user favorite isolation (User A favorites Rendang -> User B logs in -> User B favorites are empty -> User B favorites Pempek -> User A logs back in -> User A only sees Rendang).
4. `test/unit/food_provider_test.dart`: Test dataset loading from JSON, island filtering, recommendation selection.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Existing App: workspace/2026-11-10_nusa-food/app

## Outputs
- Analysis Report: .agents/teamwork/explorer_m2_3/analysis.md
- Handoff Report: .agents/teamwork/explorer_m2_3/handoff.md


## 2026-11-10T05:57:39Z
You are explorer_m2_3. Your state folder is: .agents/teamwork/explorer_m2_3/
Read DISPATCH.md in your state folder and ORIGINAL_REQUEST.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
Also read PROJECT.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md

Investigate Milestone 2 Test Suite:
1. Design unit tests in `test/unit/crypto_utils_test.dart` (SHA-256 + salt, consistency, salt variation).
2. Design unit tests in `test/unit/local_auth_test.dart` (mock SharedPreferences, register, unique email validation, password check, login, session persistence, logout).
3. Design unit tests in `test/unit/favorite_isolation_test.dart` asserting strict multi-user favorite isolation (User A favorites Rendang -> User B favorites are empty -> User B favorites Pempek -> User A only has Rendang).
4. Design unit tests in `test/unit/food_provider_test.dart` (loading 35 items, island category filter, recommendations).
Provide complete test code templates in your analysis report.

Write analysis.md and handoff.md, then send a message to orchestrator.
