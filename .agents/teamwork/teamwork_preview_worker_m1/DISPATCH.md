## 2026-10-24T04:09:21Z
You are teamwork_preview_worker (Milestone 1 Implementation Worker).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_worker_m1`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
4. Explorer blueprints:
   - `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_1\plan_layout.md`
   - `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_2\plan_transpiler.md`
   - `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_spec_miner_m1_3\spec_models_anim.md`

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

EXCLUSIVE WRITE OWNERSHIP:
You own and have exclusive write permission to:
- `projects/peternakan-tycoon/default.project.json`
- `projects/peternakan-tycoon/tools/gen-animalparts.mjs`
- `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`
- `projects/peternakan-tycoon/src/shared/*`
- `projects/peternakan-tycoon/src/server/*`
- `projects/peternakan-tycoon/src/client/*`

OBJECTIVE & DELIVERABLES:
1. Create `projects/peternakan-tycoon/default.project.json` mapping:
   - `src/shared` -> `ReplicatedStorage.Common`
   - `src/server` -> `ServerScriptService.Core`
   - `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`
   - `StarterGui` -> `StarterGui`
2. Migrate all 13 existing flat files in `projects/peternakan-tycoon/src/` into their respective subfolders:
   - `src/shared/`: `AnimalConfig.luau`, `AnimalModelBuilder.luau`, `AnimalAnimationController.luau`, `HerdingToolController.luau`, `MountAndRidingController.luau`
   - `src/server/`: `MainServerController.luau`, `PlotManager.luau`, `AnimalGrowthAndMutationService.luau`, `EconomyAndShopService.luau`, `SkillAndRankService.luau`, `EventManager.luau`, `DataStoreManager.luau`
   - `src/client/`: `TutorialController.luau`
3. Create `projects/peternakan-tycoon/tools/gen-animalparts.mjs` per `plan_transpiler.md`:
   - Parse `data/animal-parts.json` (all 18 species, 249 base parts).
   - Procedurally inject calibrated `SaddleSeat` parts for the 7 mountable species lacking explicit saddles (`Sheep`, `Alpaca`, `Stegosaurus`, `Griffin`, `Phoenix`, `IceWyvern`, `CosmicDragon`), bringing total parts to 256.
   - Emit `--!strict` `src/shared/AnimalParts.luau` exporting typed `Species` metadata, the `SpeciesData` interface contract matching `PROJECT.md`, and helper conversion functions.
   - Execute the transpiler using Node (`& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/gen-animalparts.mjs`) to produce `src/shared/AnimalParts.luau`.
4. Fix the fatal crash in `PlotManager.luau:213`:
   - Replace `AnimalModelBuilder.Build("Pig", true)` with `AnimalModelBuilder.CreateBlockyAnimal(...)` per `plan_layout.md`.
   - Also add alias `AnimalModelBuilder.Build = AnimalModelBuilder.BuildAnimalModel` in `AnimalModelBuilder.luau` as backward compatibility.
5. Refactor `src/shared/AnimalModelBuilder.luau` per `spec_models_anim.md`:
   - Consume `AnimalParts.luau` data for all 18 species.
   - Build multi-part models with two-tier rigging: primary bone per group connects to Torso (or Head for jaw) via `Motor6D`; decorative parts connect via `WeldConstraint`.
   - Implement `BuildAnimalModel(speciesName, isBaby)` and `BuildEggModel(speciesName)`.
   - Implement `InitializeServerStorageTemplates()` creating all 54 templates (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>` for 18 species) in `ServerStorage.AnimalTemplates`.
   - Ensure all prompts (`FeedPrompt`, `WalkPrompt`, `RidePrompt`, `IncubatePrompt`) are inside eye-level `PromptAttachment` on Torso (anti-camera culling per `game_dev.md`).
   - Fix `BillboardGui` NameTags to use Scale-only dimensions (`UDim2.new(0.14, 0, 0.05, 0)`), 0 pixel offsets, `TextScaled = true`, and `UIAspectRatioConstraint (3.0)`.
6. Refactor `src/shared/AnimalAnimationController.luau` per `spec_models_anim.md`:
   - Implement procedural Motor6D animation across all 4 rig styles (`Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`).
   - Oscillations for idle breathing, diagonal/bipedal gait, eating head dips, jaw movement, 42° wing flapping, and rotating astral halos.
7. Update `projects/peternakan-tycoon/tools/build-gdd-pages.mjs` line 815:
   - Support searching candidate subdirectories (`['', 'shared', 'server', 'client']`) so `codebase.html` generation succeeds with modular layout.
   - Run `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs` to verify.

VERIFICATION REQUIREMENTS:
Run builds and verification commands:
- Transpiler execution: `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/gen-animalparts.mjs`
- GDD generator execution: `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs`
- Verify that `src/shared/AnimalParts.luau` exists and contains 18 species and 256 parts.
- Verify `default.project.json` exists and is valid JSON.

OUTPUT REQUIREMENTS:
Write your changes log to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_worker_m1\changes.md`
and write your standard `handoff.md` in your working directory.
When finished, notify me via send_message with your handoff report path and verification results.
