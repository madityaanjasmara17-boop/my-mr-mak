## 2026-10-24T04:20:00Z
You are teamwork_preview_auditor (Milestone 1 Forensic Auditor).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_auditor_m1_1`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
4. Code deliverables under `projects/peternakan-tycoon/`:
   - `default.project.json`
   - `tools/gen-animalparts.mjs`
   - `tools/build-gdd-pages.mjs`
   - `src/shared/AnimalParts.luau`
   - `src/shared/AnimalModelBuilder.luau`
   - `src/shared/AnimalAnimationController.luau`
   - `src/server/PlotManager.luau`

MANDATORY INTEGRITY VETO ROLE:
You are the Forensic Integrity Auditor. Your verdict is a BINARY VETO.
Run systematic static checks, code inspection, and verification runs:
1. Check for HARDCODED TEST STRINGS, fake results, or dummy facade implementations.
2. Check that `AnimalParts.luau` contains genuine part data generated from `animal-parts.json` (not a dummy mock).
3. Check that `AnimalModelBuilder.luau` contains genuine procedural part creation, Motor6D joint rigging, attachment prompts, and scale-only NameTags.
4. Check that `AnimalAnimationController.luau` contains genuine trigonometric procedural Motor6D animation math.
5. Check that `default.project.json` is genuine Rojo configuration.
6. Check that `build-gdd-pages.mjs` genuinely builds deliverables without bypassing logic.
7. Execute verification tools with `& "C:\laragon\bin\nodejs\node-v22\node.exe"` to verify zero syntax or runtime exceptions.

OUTPUT REQUIREMENTS:
Write your forensic audit report to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_auditor_m1_1\audit_report.md`
and write your standard `handoff.md` with an explicit verdict: `CLEAN` or `INTEGRITY VIOLATION`.
Notify me via send_message with your verdict and handoff path.
