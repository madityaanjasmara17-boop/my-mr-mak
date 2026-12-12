# Handoff Report: Milestone 1 Layout & Reorganization
**Author:** `teamwork_preview_explorer` (M1 Layout & Reorganization Explorer)  
**Recipient:** `teamwork_orchestrator` (`cb8fd9a9-43ab-4a48-8c98-44adf797daec`)  
**Working Directory:** `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_1`  
**Date:** 2026-10-24  
**Type:** Hard Handoff (Investigation & Architecture Design Complete)

---

## 1. Observation

1. **Flat File Layout in `src/`**:
   - Tool `list_dir` on `projects/peternakan-tycoon/src/` returned exactly 13 files and 0 subdirectories:
     - `AnimalAnimationController.luau` (6,357 bytes)
     - `AnimalConfig.luau` (25,155 bytes)
     - `AnimalGrowthAndMutationService.luau` (13,532 bytes)
     - `AnimalModelBuilder.luau` (26,376 bytes)
     - `DataStoreManager.luau` (5,691 bytes)
     - `EconomyAndShopService.luau` (10,306 bytes)
     - `EventManager.luau` (5,169 bytes)
     - `HerdingToolController.luau` (3,709 bytes)
     - `MainServerController.luau` (8,928 bytes)
     - `MountAndRidingController.luau` (5,297 bytes)
     - `PlotManager.luau` (8,342 bytes)
     - `SkillAndRankService.luau` (5,427 bytes)
     - `TutorialController.luau` (7,110 bytes)
   - Subdirectories `src/shared/`, `src/server/`, and `src/client/` do not yet exist.

2. **In-Code Destination Header Annotations**:
   - `AnimalAnimationController.luau:2`: `-- ReplicatedStorage/Common/AnimalAnimationController.luau`
   - `AnimalConfig.luau:2`: `-- ReplicatedStorage/Common/AnimalConfig.luau`
   - `AnimalGrowthAndMutationService.luau:2`: `-- ServerScriptService/Core/AnimalGrowthAndMutationService.luau`
   - `AnimalModelBuilder.luau:2`: `-- ReplicatedStorage/Common/AnimalModelBuilder.luau`
   - `DataStoreManager.luau:2`: `-- ServerScriptService/Core/DataStoreManager.luau`
   - `EconomyAndShopService.luau:2`: `-- ServerScriptService/Core/EconomyAndShopService.luau`
   - `EventManager.luau:2`: `-- ServerScriptService/Core/EventManager.luau`
   - `HerdingToolController.luau:2`: `-- ReplicatedStorage/Common/HerdingToolController.luau`
   - `MainServerController.luau:2`: `-- ServerScriptService/Core/MainServerController.luau`
   - `MountAndRidingController.luau:2`: `-- ReplicatedStorage/Common/MountAndRidingController.luau`
   - `PlotManager.luau:2`: `-- ServerScriptService/Core/PlotManager.luau`
   - `SkillAndRankService.luau:2`: `-- ServerScriptService/Core/SkillAndRankService.luau`
   - `TutorialController.luau:2`: `-- StarterPlayerScripts/TutorialController.luau`

3. **Existing `require()` Statements**:
   - Ripgrep for `require(` across `projects/peternakan-tycoon/src/` revealed 24 calls.
   - Sibling calls use `script.Parent:WaitForChild(...)` (e.g. `MainServerController.luau:11-16`, `EconomyAndShopService.luau:18`, `EventManager.luau:12-13`, `AnimalModelBuilder.luau:11`, `MountAndRidingController.luau:8-9`).
   - Shared calls use `ReplicatedStorage:WaitForChild("Common"):WaitForChild(...)` (e.g. `EconomyAndShopService.luau:15-17`, `AnimalGrowthAndMutationService.luau:11,121,122,324`, `MainServerController.luau:17-19`, `PlotManager.luau:11`, `SkillAndRankService.luau:9`).

4. **Fatal Crash at `PlotManager.luau:213`**:
   - In `PlotManager.luau` line 213:
     ```luau
     local starterPig = AnimalModelBuilder.Build("Pig", true)
     ```
   - In `AnimalModelBuilder.luau`:
     - Line 58: `function AnimalModelBuilder.BuildAnimalModel(speciesName: string, isBaby: boolean): Model`
     - Line 439: `function AnimalModelBuilder.BuildEggModel(speciesName: string): Model`
     - Line 463: `function AnimalModelBuilder.InitializeServerStorageTemplates(): Folder`
     - Line 509: `function AnimalModelBuilder.CreateBlockyAnimal(params: CreateAnimalParams): Model`
     - Field `Build` is `nil`. Calling `AnimalModelBuilder.Build(...)` results in a fatal runtime error: `attempt to call a nil value (field 'Build')`.

5. **`build-gdd-pages.mjs` Line 815**:
   - `projects/peternakan-tycoon/tools/build-gdd-pages.mjs` line 815:
     ```javascript
     const readSrc = name => esc(fs.readFileSync(path.join(projDir, 'src', name), 'utf8'))
     ```
   - Running `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs` currently succeeds with exit code 0 because files currently reside directly in `src/`. Moving files to subdirectories will break this line with `ENOENT`.

6. **Sibling Reference (`projects/nasgor-km13/default.project.json`)**:
   - Uses Rojo DataModel mapping:
     - `ReplicatedStorage.Shared` -> `src/shared`
     - `ServerScriptService.Server` -> `src/server`
     - `StarterPlayer.StarterPlayerScripts.Client` -> `src/client`

---

## 2. Logic Chain

1. **Mapping Rationale**:
   - From Observation 3, all shared module requirements in the existing code expect `ReplicatedStorage.Common` (e.g. `ReplicatedStorage:WaitForChild("Common"):WaitForChild(...)`).
   - Therefore, in `projects/peternakan-tycoon/default.project.json`, `src/shared` must map to `ReplicatedStorage.Common` (not `Shared`), ensuring zero breaking changes across all 24 existing require calls.
   - Server scripts expect siblings in `script.Parent` (e.g. `MainServerController` requiring `PlotManager`, `EconomyAndShopService`, etc.). Mapping `src/server` to `ServerScriptService.Core` places all 7 server modules into `Core`, making `script.Parent:WaitForChild(...)` resolve directly to siblings.
   - Client scripts require placement in `StarterPlayer.StarterPlayerScripts.Client`.
   - `StarterGui` is mapped as an explicit DataModel service to host physical Scale-only UI templates in M4.

2. **File Classification Rationale**:
   - From Observation 2, every single file contains an author header indicating its designed destination.
   - `AnimalAnimationController.luau` has `-- ReplicatedStorage/Common/...` and is required by server scripts (`EconomyAndShopService:17` and `AnimalGrowthAndMutationService:122`). Although `PROJECT.md` line 133 had listed it under client, placing it in `src/shared` is necessary to avoid severing server-side access.
   - Resulting partition: 5 shared files, 7 server files, 1 client file = 13 files.

3. **Zero Require Breakage**:
   - From Observation 3 and the matrix in `plan_layout.md` Section 4.1, all 24 require statements map either to `ReplicatedStorage.Common` or `script.Parent`.
   - Because `src/shared` -> `ReplicatedStorage.Common` and `src/server` -> `ServerScriptService.Core`, every single require remains valid without changing a single line of require code.

4. **PlotManager Bug Resolution**:
   - From Observation 4, `AnimalModelBuilder.Build` does not exist.
   - `AnimalModelBuilder.CreateBlockyAnimal` already accepts `{ Species = "Pig", IsBaby = true, SpawnCFrame = ..., OwnerUserId = ..., ParentFolder = ... }` and handles cloning, attributes, pivot, and network ownership.
   - Replacing lines 212–224 with `CreateBlockyAnimal` cleanly resolves the fatal crash.
   - Defining `AnimalModelBuilder.Build = AnimalModelBuilder.BuildAnimalModel` in `AnimalModelBuilder.luau` provides secondary backward-compatibility defense.

5. **Build Script Preservation**:
   - From Observation 5, line 815 in `build-gdd-pages.mjs` only searches `src/`.
   - Updating `readSrc` to iterate candidate subdirectories (`['', 'shared', 'server', 'client']`) enables seamless resolution whether files are flat or modular.

---

## 3. Caveats

1. **Read-Only Investigation**:
   - Per role constraints, no source files or test scripts were modified during this investigation.
2. **`MainServerController.luau` Script Type**:
   - `MainServerController.luau` executes `initServer()` at the top level and does not return a table. In standard Rojo, files inside directories default to `ModuleScript` unless given a `.server.luau` extension or managed via `init.server.luau`. The implementer should ensure it is created as a `Script` in Studio.
3. **Workspace Card Registration**:
   - `workspace/2026-10-20_peternakan-tycoon` exists on disk with HTML reports, but has not yet been registered in `workspace/workspace.json`. This should be registered when workspace deliverables are updated.

---

## 4. Conclusion

Milestone 1 Layout & Reorganization is fully designed and ready for immediate, risk-free implementation:
1. `projects/peternakan-tycoon/default.project.json` must be created with DataModel mappings for `ReplicatedStorage.Common` (`src/shared`), `ServerScriptService.Core` (`src/server`), `StarterPlayer.StarterPlayerScripts.Client` (`src/client`), and `StarterGui`.
2. The 13 files partition into:
   - 5 Shared files in `src/shared/`
   - 7 Server files in `src/server/`
   - 1 Client file in `src/client/`
3. Zero require statements need path edits.
4. `PlotManager.luau:213` must be replaced with `AnimalModelBuilder.CreateBlockyAnimal` (and aliased in `AnimalModelBuilder.luau`).
5. `tools/build-gdd-pages.mjs` line 815 must be updated to search candidate subdirectories.

The complete implementation plan is written in:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_1\plan_layout.md`

---

## 5. Verification Method

To independently verify the recommendations in `plan_layout.md`:

1. **Verify File Inventory (13 files)**:
   ```powershell
   Get-ChildItem -Path "projects/peternakan-tycoon/src" -File | Measure-Object
   ```
   Must count exactly 13 files.

2. **Verify Require Consistency**:
   Inspect `grep_search` results for `require(` in `projects/peternakan-tycoon/src/` and compare with Section 4 of `plan_layout.md`.

3. **Verify Bug at `PlotManager.luau:213`**:
   Inspect lines 212–215 of `projects/peternakan-tycoon/src/PlotManager.luau` and lines 55–65 of `projects/peternakan-tycoon/src/AnimalModelBuilder.luau` to confirm `Build` does not exist.

4. **Verify Build Tool Execution**:
   Run:
   ```powershell
   & "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs
   ```
   Must exit with code 0.
