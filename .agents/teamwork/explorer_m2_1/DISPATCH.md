# Task Assignment: explorer_m2_1

## Milestone
Milestone 2: Offline Local Auth & Per-User Favorites Isolation

## Objective
Investigate and design:
1. `lib/core/utils/crypto_utils.dart`: SHA-256 password hashing with salt (`sha256(password + app_salt)`).
2. `lib/core/utils/validator.dart`: RFC 5322 regex validation, password strength validation (min 6 characters, alphanumeric).
3. `lib/data/datasources/local_auth_source.dart`: Local offline storage of user accounts in `SharedPreferences` (JSON serialized UserModels), unique email duplicate detection (*"Email ini telah terdaftar di perangkat ini"*), session storage (`isLoggedIn`, `currentUserId`, `userName`).
4. `lib/logic/auth_provider.dart`: Provider managing registration, login, session hydration, and logout.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Existing App: workspace/2026-11-10_nusa-food/app

## Outputs
- Analysis Report: .agents/teamwork/explorer_m2_1/analysis.md
- Handoff Report: .agents/teamwork/explorer_m2_1/handoff.md

## 2026-11-10T05:57:28Z
Investigate Milestone 2 Local Auth & Cryptography:
1. Design `lib/core/utils/crypto_utils.dart` (SHA-256 with salt).
2. Design `lib/core/utils/validator.dart` (RFC 5322 regex and password validator).
3. Design `lib/data/datasources/local_auth_source.dart` using SharedPreferences for local offline account storage, email duplicate rejection with message "Email ini telah terdaftar di perangkat ini", password verification, and session persistence.
4. Design `lib/logic/auth_provider.dart` conforming to `IAuthProvider` in PROJECT.md.
Provide complete code templates in your analysis report.

Write analysis.md and handoff.md, then send a message to orchestrator.
