# Handoff Report: Codebase & Architecture Survey

## 1. Observation
1. **Broken Method Call in `PlotManager.luau`:**
   - File: `projects/peternakan-tycoon/src/PlotManager.luau:213`
   - Verbatim line: `local starterPig = AnimalModelBuilder.Build("Pig", true)`
   - File: `projects/peternakan-tycoon/src/AnimalModelBuilder.luau`
   - Inspection of `AnimalModelBuilder.luau` exports lines 58, 439, 463, 509 reveals:
     - `AnimalModelBuilder.BuildAnimalModel(speciesName: string, isBaby: boolean): Model`
     - `AnimalModelBuilder.BuildEggModel(speciesName: string): Model`
     - `AnimalModelBuilder.InitializeServerStorageTemplates(): Folder`
     - `AnimalModelBuilder.CreateBlockyAnimal(params: CreateAnimalParams): Model`
     - No function named `Build` exists in `AnimalModelBuilder`.
2. **Lack of Rojo Configuration & Flat Directory Structure:**
   - `projects/peternakan-tycoon/default.project.json` does not exist on disk (`The system cannot find the file specified`).
   - `projects/peternakan-tycoon/src/` contains 13 files directly; subdirectories `src/shared/`, `src/server/`, and `src/client/` do not exist.
   - Reference sibling `projects/nasgor-km13/default.project.json` maps `src/shared` to `ReplicatedStorage.Shared`, `src/server` to `ServerScriptService.Server`, and `src/client` to `StarterPlayer.StarterPlayerScripts.Client`.
   - Existing modules in `projects/peternakan-tycoon/src/` expect `ReplicatedStorage:WaitForChild("Common")` (e.g. `AnimalGrowthAndMutationService.luau:11`, `EconomyAndShopService.luau:15`, `MainServerController.luau:17`).
3. **Part Specification vs Code Implementation:**
   - `data/animal-parts.json` contains 18 species and 247 parts with exact `pos`, `size`, `rot`, `color`, `material`, and `group` definitions.
   - `AnimalModelBuilder.luau` does not load `data/animal-parts.json` and has no compiled Luau data module (e.g. `AnimalParts.luau`). It builds only a handful of hardcoded parts in lines 115–159 and generic blocks for the rest.
4. **Missing Verification Tool & Node Environment:**
   - `projects/peternakan-tycoon/tools/verify-ranch.mjs` is missing on disk.
   - Node runtime is present at `C:\laragon\bin\nodejs\node-v22\node.exe` (Node v22.22.0).
   - Running `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs` succeeded with output: `Successfully generated index.html, bestiary.html, codebase.html, and projects/peternakan-tycoon/GDD.md!`.
   - `build-gdd-pages.mjs` line 815 hardcodes `fs.readFileSync(path.join(projDir, 'src', name), 'utf8')`.
5. **Gameplay & Tutorial Gaps:**
   - `TutorialController.luau:107` has 5 steps (`LANGKAH 1 DARI 5`), missing the 8 steps specified in GDD (no fast-track 10-second `SpottedGold` pig, no Rank 1 skill unlock, no Step 8 60-second `InfernoDragon` Guest Mount).
   - `EconomyAndShopService.luau:68` immediately spawns baby models for all purchases, bypassing egg incubation and altar ritual countdowns.
   - `PlotManager.luau` lines 122–175 only creates basic 100x100 grass plots at `R = 160 studs`, missing Central Grand Plaza (`BP-01` to `BP-04`), 4 Era enclosures (`BP-05` at `R = 360 studs`), and 4 outer exploration biomes.

## 2. Logic Chain
1. From Observation 1, calling `PlotManager.AssignRandomPlot` invokes `AnimalModelBuilder.Build`, which causes a runtime error in Luau because `Build` is nil. Therefore, any attempt to run the game or spawn a player fails at initialization.
2. From Observation 2, without `default.project.json`, Rojo cannot sync files into Roblox Studio. Furthermore, the existing modules require `ReplicatedStorage.Common`, meaning Rojo must map `src/shared` to `ReplicatedStorage.Common` (or module require paths must be harmonized).
3. From Observation 3, because `animal-parts.json` is not compiled into a Luau data module, `AnimalModelBuilder.luau` cannot procedurally construct the exact 247 parts for all 18 species. Following the sibling pattern `nasgor-km13/tools/gen-ghostparts.mjs`, a compiler tool (`gen-animalparts.mjs`) is needed to produce `src/shared/AnimalParts.luau`.
4. From Observation 4, `build-gdd-pages.mjs` line 815 expects `.luau` files in `src/`. If files are moved to `src/shared/`, `src/server/`, and `src/client/`, `build-gdd-pages.mjs` will throw `ENOENT` unless line 815 is updated to check subdirectories.
5. From Observation 5, the core gameplay loop (acquisition, world layout, tutorial) currently has significant stubbing and missing features that must be completed to satisfy GDD requirements R1–R5.

## 3. Caveats
- No Roblox Studio live edit was executed during this survey, as this task was strictly a read-only investigation of local project files and Luau architecture.
- Network bandwidth or remote asset loading for external audio/particle IDs was not tested live in Studio, though all IDs were verified in the script sources.

## 4. Conclusion
The codebase contains a solid foundation of formulas, configs, and math, but is in an unorganized pre-build state:
- Flat directory structure without `default.project.json`.
- A fatal broken call in `PlotManager.luau:213`.
- `animal-parts.json` not compiled into Luau.
- Missing `verify-ranch.mjs`.
- World generation, acquisition timers, and tutorial steps are stubbed or incomplete.
All observations, code locations, and required architectural changes have been thoroughly documented in `survey_codebase.md`.

## 5. Verification Method
1. **Broken reference check:**
   Run in PowerShell:
   ```powershell
   Select-String -Path "projects/peternakan-tycoon/src/PlotManager.luau" -Pattern "AnimalModelBuilder"
   Select-String -Path "projects/peternakan-tycoon/src/AnimalModelBuilder.luau" -Pattern "function AnimalModelBuilder\."
   ```
   Confirm that line 213 in `PlotManager.luau` calls `.Build`, whereas `AnimalModelBuilder.luau` exports only `.BuildAnimalModel`, `.BuildEggModel`, `.InitializeServerStorageTemplates`, and `.CreateBlockyAnimal`.
2. **Missing files check:**
   ```powershell
   Test-Path "projects/peternakan-tycoon/default.project.json" # Returns False
   Test-Path "projects/peternakan-tycoon/tools/verify-ranch.mjs" # Returns False
   ```
3. **Build tool execution check:**
   ```powershell
   & "C:\laragon\bin\nodejs\node-v22\node.exe" "projects/peternakan-tycoon/tools/build-gdd-pages.mjs"
   ```
   Confirm it succeeds and generates deliverables.
