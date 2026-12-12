## 2026-10-24T03:59:44Z
You are teamwork_preview_explorer (M1 Layout & Reorganization Explorer).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_1`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
4. Sibling reference: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\projects\nasgor-km13\default.project.json`
5. Survey reports: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_2\survey_codebase.md` and `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_3\survey_architecture.md`

OBJECTIVE:
Investigate and design the exact implementation plan for Milestone 1 Layout & Structure:
- Precise JSON definition for `projects/peternakan-tycoon/default.project.json` mapping `src/shared` to `ReplicatedStorage.Common`, `src/server` to `ServerScriptService.Core`, `src/client` to `StarterPlayer.StarterPlayerScripts.Client`, and `StarterGui`.
- File relocation mapping for the 13 flat files under `src/` into their respective subdirectories (`src/shared/`, `src/server/`, `src/client/`).
- Audit all `require()` statements across all modules and specify any path updates needed so no script breaks.
- Detail the exact fix for the fatal bug in `PlotManager.luau:213` (which erroneously calls `AnimalModelBuilder.Build("Pig", true)`).
- Specify how `tools/build-gdd-pages.mjs` line 815 must be updated to search modular subdirectories (`src/shared/`, `src/server/`, `src/client/`) when embedding files into `codebase.html`.

SCOPE BOUNDARIES:
- Read-only investigation. DO NOT write or modify source code files or tests.

OUTPUT REQUIREMENTS:
Write your implementation recommendations to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_1\plan_layout.md`
and write your standard `handoff.md` in your working directory.
When finished, notify me via send_message with your handoff report path.
