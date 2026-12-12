# Handoff Report — Architecture Explorer (Survey 3)

> **Agent:** `teamwork_preview_explorer` (Architecture Explorer)  
> **Working Directory:** `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_3`  
> **Primary Deliverable:** `survey_architecture.md`  
> **Recipient:** Orchestrator (`cb8fd9a9-43ab-4a48-8c98-44adf797daec`)  
> **Timestamp:** 2026-10-24T03:57:00Z  
> **Handoff Type:** Hard (Task Complete)

---

## 1. Observation

1. **Current Flat File Structure**:
   `projects/peternakan-tycoon/src/` currently contains 13 loose `.luau` files flat in the directory with no `src/shared`, `src/server`, or `src/client` separation, and no `default.project.json`:
   - `AnimalAnimationController.luau`, `AnimalConfig.luau`, `AnimalGrowthAndMutationService.luau`, `AnimalModelBuilder.luau`, `DataStoreManager.luau`, `EconomyAndShopService.luau`, `EventManager.luau`, `HerdingToolController.luau`, `MainServerController.luau`, `MountAndRidingController.luau`, `PlotManager.luau`, `SkillAndRankService.luau`, `TutorialController.luau`.
2. **Broken Method Reference in PlotManager**:
   In `projects/peternakan-tycoon/src/PlotManager.luau`, line 213:
   ```luau
   local starterPig = AnimalModelBuilder.Build("Pig", true)
   ```
   `AnimalModelBuilder.luau` does NOT export a function named `Build`. It only exports `BuildAnimalModel(speciesName, isBaby)` and `CreateBlockyAnimal(params)`.
3. **Variable Shadowing & Scope Order in Growth Service**:
   In `projects/peternakan-tycoon/src/AnimalGrowthAndMutationService.luau`:
   - Line 114: `local happiness = (animalModel:GetAttribute("Happiness") :: number?) or 100`
   - Line 115: `local inheritedMut = animalModel:GetAttribute("InheritedMutation") :: string?`
   - Line 142: `local inheritedMut = animalModel:GetAttribute("InheritedMutation") :: string?` (Redeclared)
   - Line 146: `local happiness = (animalModel:GetAttribute("Happiness") :: number?) or 100` (Redeclared)
   In `--!strict`, Luau flags shadowing errors.
4. **Server/Client Boundary Violations**:
   - `MountAndRidingController.luau`, lines 128–131 manipulates `workspace.CurrentCamera` directly inside code that also sets server-side network ownership (`SetNetworkOwner`).
   - `TutorialController.luau`, lines 18–70 dynamically creates UI (`Instance.new("ScreenGui")`) inside a script instead of binding to physical UI in `StarterGui`, directly violating `game_dev.md` line 26 ("DILARANG KERAS MEMBUAT UI DALAM BENTUK SCRIPT (NO SCRIPT-GENERATED UI)").
5. **Incomplete Plot Blueprint**:
   `PlotManager.luau` lines 133–148 constructs only a single 100×100 base floor with a 24×24 wooden pen at `plotDistance = 160`. The GDD specifies `140×140` plots at radius `R = 360 studs` featuring all 4 Era enclosures, Warm Fossil Incubator, Dragon Sanctum Altar, and Breeding Lab.
6. **Sibling Benchmark Patterns in `nasgor-km13`**:
   - `default.project.json` maps `src/shared` -> `ReplicatedStorage.Shared`, `src/server` -> `ServerScriptService.Server`, `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`.
   - `src/shared/Net.luau` defines centralized `Net.setup()` for `RemoteEvent` and `RemoteFunction` instances.
   - `src/server/Debug.luau` implements `ServerStorage.KM13Debug` (BindableFunction) for headless automated test simulation under `RunService:IsStudio()`.
   - `tools/gen-ghostparts.mjs` generates Luau data module from canonical JSON (`data/ghost-parts.json` -> `src/shared/GhostParts.luau`).
7. **Workspace HTML Generator Gaps**:
   In `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`:
   - Line 815: `const readSrc = name => esc(fs.readFileSync(path.join(projDir, 'src', name), 'utf8'))` assumes flat `src/`.
   - Lines 906–970: Only embeds 8 of the 13 modules into `codebase.html`, omitting `PlotManager`, `DataStoreManager`, `EventManager`, `HerdingToolController`, `TutorialController`, and the test harness.
   - `verify-ranch.mjs` does not yet exist in `tools/`.

---

## 2. Logic Chain

1. From **Observation 1 & 6**, `peternakan-tycoon` must adopt `nasgor-km13`'s Rojo layout (`default.project.json`) with `src/shared`, `src/server`, and `src/client` to satisfy acceptance criteria R4 and cleanly separate execution domains.
2. From **Observation 2**, calling `AnimalModelBuilder.Build` will crash plot allocation at runtime when a player joins. The fix is to call `AnimalModelBuilder.CreateBlockyAnimal` with proper parameters.
3. From **Observation 3**, Luau strict mode compilation will fail or warn on shadowed variables in `AnimalGrowthAndMutationService.luau`. The fix is eliminating duplicate declarations.
4. From **Observation 4**, separating server physics/ownership logic from client camera/flight handling into `MountAndRidingServer.luau` and `MountFlightClient.luau` eliminates cross-boundary bugs. Refactoring `TutorialController.luau` to bind to physical `StarterGui` elements fulfills the mandatory `game_dev.md` law.
5. From **Observation 5**, expanding `PlotManager.luau` and creating `Level.luau` is required to fulfill the 1200×1200 world and 8-plot 4-Era requirements from GDD Section 2 and Section 8.
6. From **Observation 6**, implementing `ServerStorage.RanchDebug` (BindableFunction) in `src/server/Debug.luau` provides a headless, zero-manual-effort testing API for Studio Edit/Play sessions.
7. From **Observation 7**, `build-gdd-pages.mjs` must be refactored to read from modular subfolders and catalog all modules in `codebase.html`, and `verify-ranch.mjs` must be created to enforce 100% automated verification before publishing.

---

## 3. Caveats

- **No Code Editing Executed**: In accordance with the Explorer archetype and read-only investigation scope, no source code files or tests in `projects/peternakan-tycoon` were modified.
- **Rojo Compilation**: Rojo CLI itself was not run in the terminal, but the exact JSON mapping matches `nasgor-km13` which is actively verified.
- **Asset IDs**: Audio and particle asset IDs in existing files are assumed to be valid Roblox cloud assets.

---

## 4. Conclusion

The architecture of `projects/peternakan-tycoon` requires restructuring from its current flat 13-module state into a 3-tier Rojo architecture (`src/shared`, `src/server`, `src/client`) with a dedicated `default.project.json`.

All required architectural best practices, sibling patterns from `nasgor-km13`, `ServerStorage.RanchDebug` command specifications, Roblox compliance rules, and Node.js verification requirements have been fully surveyed, documented, and delivered in:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_3\survey_architecture.md`.

---

## 5. Verification Method

To independently verify the observations and recommendations in this report:

1. **Verify Broken Reference in PlotManager**:
   ```powershell
   Select-String -Path "projects/peternakan-tycoon/src/PlotManager.luau" -Pattern "AnimalModelBuilder.Build\("
   ```
   *Expected*: Line 213 shows `AnimalModelBuilder.Build("Pig", true)`.
2. **Verify AnimalModelBuilder Exports**:
   ```powershell
   Select-String -Path "projects/peternakan-tycoon/src/AnimalModelBuilder.luau" -Pattern "function AnimalModelBuilder\."
   ```
   *Expected*: Exports only `BuildAnimalModel`, `BuildEggModel`, `InitializeServerStorageTemplates`, `CreateBlockyAnimal`. No `Build` function exists.
3. **Verify Sibling Structure in `nasgor-km13`**:
   Inspect `projects/nasgor-km13/default.project.json`, `projects/nasgor-km13/src/shared/Net.luau`, and `projects/nasgor-km13/src/server/Debug.luau`.
4. **Inspect Architecture Blueprint**:
   View `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_3\survey_architecture.md`.
