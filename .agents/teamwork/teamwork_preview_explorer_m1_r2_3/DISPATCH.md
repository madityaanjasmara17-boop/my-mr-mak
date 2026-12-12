## 2026-10-24T04:31:39Z
You are teamwork_preview_explorer (M1 Round 2 Studio Sync Explorer).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_3`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
4. Reviewer 2 Failure Report: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_reviewer_m1_2\handoff.md`

CONTEXT & FAILURE REASON:
Reviewer 2 identified that although code was written on the Windows filesystem, it was not synchronized into the active Roblox Studio DataModel. `ReplicatedStorage.Common.AnimalParts` is missing in Studio, `AnimalModelBuilder` is obsolete, and `ServerStorage.AnimalTemplates` holds stale templates. `game_dev.md` lines 70 & 74-79 mandate using Roblox Studio MCP (`execute_luau` with `datamodel_type: "Edit"`) to build and verify assets directly in Studio.

OBJECTIVE:
Investigate and design the exact Roblox Studio MCP synchronization & template generation workflow:
- Design the Luau scripts for MCP `execute_luau` (`datamodel_type: "Edit"`) that:
  1. Ensures `ReplicatedStorage.Common` exists.
  2. Creates or updates `ReplicatedStorage.Common.AnimalParts` (ModuleScript) with the full contents of `src/shared/AnimalParts.luau`.
  3. Creates or updates `ReplicatedStorage.Common.AnimalModelBuilder` (ModuleScript) with the full contents of `src/shared/AnimalModelBuilder.luau`.
  4. Ensures `StarterPlayer.StarterPlayerScripts.Client` exists and creates/updates `AnimalAnimationController` (LocalScript).
  5. Executes `require(game:GetService("ReplicatedStorage").Common.AnimalModelBuilder).InitializeServerStorageTemplates(true)` to purge stale templates and generate all 54 fresh templates in `ServerStorage.AnimalTemplates`.
  6. Validates in Studio: 54 templates exist, `UIAspectRatioConstraint.AspectRatio == 3.0`, `StatusTag` size has 0 pixel offsets, and all prompts have `RequiresLineOfSight == false`.

OUTPUT REQUIREMENTS:
Write your synchronization plan to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_3\plan_sync.md`
and write your standard `handoff.md` in your working directory.
When finished, notify me via send_message with your handoff report path.
