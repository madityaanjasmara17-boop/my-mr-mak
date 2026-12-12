# Task Assignment: challenger_m2_1

## Milestone
Milestone 2: Offline Local Auth & Per-User Favorites Isolation

## Objective
Empirically challenge authentication, cryptography, and security edge cases in `workspace/2026-11-10_nusa-food/app`:
1. Cryptographic hashing: salt uniqueness, verify wrong password fails, empty password rejection.
2. Email normalization & collision: test case-insensitive duplicate email detection (`User@Example.COM` vs `user@example.com`).
3. Offline registration and login with multiple distinct users in sequence.
4. Session persistence: verify session survives app restart / re-initialization.
5. Run full `flutter test` independently.
6. Issue verdict: APPROVE or REJECT with test evidence.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Target Codebase: workspace/2026-11-10_nusa-food/app

## Outputs
- Analysis Report: .agents/teamwork/challenger_m2_1/analysis.md
- Handoff Report: .agents/teamwork/challenger_m2_1/handoff.md


## 2026-11-10T06:26:03Z
You are challenger_m2_1. Your state folder is: .agents/teamwork/challenger_m2_1/
Read DISPATCH.md in your state folder and ORIGINAL_REQUEST.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
Also read PROJECT.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md

Empirically challenge Milestone 2 Local Auth:
1. Write and execute an adversarial test harness in workspace/2026-11-10_nusa-food/app that tests:
   - Registration with duplicate email (asserts exact error: "Email ini telah terdaftar di perangkat ini").
   - Password hashing: verify sha256 output is 64 hex characters and does not match raw password.
   - Login with incorrect password fails cleanly without exception.
   - Session persistence and session clear on logout.
2. Run `flutter test`.
3. Issue verdict: APPROVE or REJECT.

Write analysis.md and handoff.md, then send a message to orchestrator.
