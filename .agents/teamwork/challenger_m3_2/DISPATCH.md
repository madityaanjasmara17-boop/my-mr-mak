# Task Assignment: challenger_m3_2

## Milestone
Milestone 3: Core UI Screens, Design Tokens & Navigation Hub

## Objective
Empirically stress-test offline authentication screens, duplicate email detection, navigation state preservation, and session termination in `workspace/2026-11-10_nusa-food/app`:
1. Challenge Registration & Login screens:
   - Verify duplicate registration with identical or case-insensitive email triggers the exact localized error: `"Email ini telah terdaftar di perangkat ini"`.
   - Verify successful registration automatically logs in the user and routes to `/main`.
   - Verify password show/hide toggle toggles `obscureText` properly.
   - Verify RFC 5322 email regex and password validation error messages.
2. Challenge `MainNavigationBar`:
   - Verify switching between tabs (Beranda, Cari, Favorit, Profil) preserves screen widget state using `IndexedStack`.
   - Verify active tab highlights in Terracotta `#E07A5F`.
3. Challenge `ProfileScreen` & Logout:
   - Verify user information and catalog statistics are reactive.
   - Verify tapping logout opens confirmation dialog with exact strings ("Keluar dari Nusa Food?", "Apakah Anda yakin ingin keluar?", "Batal", "Keluar").
   - Verify tapping "Batal" dismisses dialog without logging out.
   - Verify tapping "Keluar" resets session, clears favorites cache, and navigates to `/login`.
4. Run `flutter test` independently.
5. Issue verdict: APPROVE or REJECT with empirical test evidence.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Target Codebase: workspace/2026-11-10_nusa-food/app

## Outputs
- Analysis Report: .agents/teamwork/challenger_m3_2/analysis.md
- Handoff Report: .agents/teamwork/challenger_m3_2/handoff.md


## 2026-11-10T07:17:00Z
Sender: f28a9d5c-52f6-44ec-8345-eeeef8029eb1
Content:
You are challenger_m3_2. Your state folder is: .agents/teamwork/challenger_m3_2/

MANDATORY FIRST STEP:
Read ORIGINAL_REQUEST.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
Also read PROJECT.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
Also read DISPATCH.md in your state folder:
.agents/teamwork/challenger_m3_2/DISPATCH.md

Empirically challenge Milestone 3 in `workspace/2026-11-10_nusa-food/app`:
1. Challenge Registration & Login screens:
   - Duplicate email rejection with exact error string: "Email ini telah terdaftar di perangkat ini".
   - Case-insensitive duplicate email detection.
   - Successful registration auto-logins user and navigates to /main.
   - Password visibility toggle.
2. Challenge MainNavigationBar & ProfileScreen:
   - Tab switching preserves screen state via IndexedStack.
   - Active tab highlight in Terracotta #E07A5F.
   - Profile screen stats cards.
   - Logout confirmation modal dialog ("Keluar dari Nusa Food?", "Apakah Anda yakin ingin keluar?", "Batal", "Keluar"), session reset, redirection to /login.
3. Run `flutter test` independently.
4. Issue verdict: APPROVE or REJECT with test evidence.
5. Write analysis.md and handoff.md in your state folder, then send a message to orchestrator.
