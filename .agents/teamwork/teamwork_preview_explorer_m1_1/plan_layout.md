# Implementation Plan: Milestone 1 Layout & Reorganization
**Project:** Ranch Masters: From Farmstead to Dino & Dragon Sanctuary (`projects/peternakan-tycoon/`)  
**Author:** `teamwork_preview_explorer` (M1 Layout & Reorganization Explorer)  
**Date:** 2026-10-24  
**Integrity Mode:** Development  
**Standards:** `GEMINI.md`, `role/game_dev.md`, `ORIGINAL_REQUEST.md`, `PROJECT.md`

---

## 1. Executive Summary & Objective

The objective of Milestone 1 Layout & Reorganization is to establish a robust, Rojo 7+ compatible modular directory structure for `projects/peternakan-tycoon/`, transitioning the project from an unorganized flat 13-file directory into clean architectural boundaries:
- `src/shared/` -> mapped to `ReplicatedStorage.Common`
- `src/server/` -> mapped to `ServerScriptService.Core`
- `src/client/` -> mapped to `StarterPlayer.StarterPlayerScripts.Client`
- `StarterGui` -> mapped to the physical Roblox `StarterGui` service container

This plan specifies:
1. The exact JSON definition for `projects/peternakan-tycoon/default.project.json`.
2. The relocation mapping for all 13 `.luau` files currently under `src/`.
3. An exhaustive audit of all 24 `require()` calls across all modules, proving zero path breakage.
4. The exact fix for the fatal crash in `PlotManager.luau:213` (`AnimalModelBuilder.Build("Pig", true)`).
5. The exact update for `tools/build-gdd-pages.mjs` line 815 so that Workspace deliverables remain synchronized.
6. A step-by-step, idempotent execution sequence for the implementer agent.

---

## 2. Precise JSON Definition for `default.project.json`

### 2.1 File Location
Target File: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\projects\peternakan-tycoon\default.project.json`

### 2.2 Exact JSON Content
```json
{
  "name": "PeternakanTycoon",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "Common": {
        "$path": "src/shared"
      }
    },
    "ServerScriptService": {
      "Core": {
        "$path": "src/server"
      }
    },
    "StarterPlayer": {
      "StarterPlayerScripts": {
        "Client": {
          "$path": "src/client"
        }
      }
    },
    "StarterGui": {
      "$className": "StarterGui"
    }
  }
}
```

### 2.3 Architectural Comparison with Sibling Reference (`projects/nasgor-km13`)
In the sibling reference `projects/nasgor-km13/default.project.json`:
- `ReplicatedStorage.Shared` points to `src/shared`.
- `ServerScriptService.Server` points to `src/server`.
- `StarterPlayer.StarterPlayerScripts.Client` points to `src/client`.

In `peternakan-tycoon`:
- **`ReplicatedStorage.Common`**: All existing Luau scripts (`AnimalGrowthAndMutationService.luau:11`, `EconomyAndShopService.luau:15-17`, `MainServerController.luau:17-19`, `PlotManager.luau:11`, `SkillAndRankService.luau:9`) explicitly require modules from `ReplicatedStorage:WaitForChild("Common")`. Therefore, `src/shared` MUST map to `Common` (not `Shared`), guaranteeing that zero require paths break at runtime.
- **`ServerScriptService.Core`**: Server scripts and services reside in `ServerScriptService.Core`. Modules require their peers via `script.Parent:WaitForChild(...)`.
- **`StarterPlayer.StarterPlayerScripts.Client`**: Client controllers (`TutorialController`, and future `HUDController`, `MountFlightClient`) reside in `Client`.
- **`StarterGui`**: Configured as an explicit top-level service in the DataModel tree. In M4, physical ScreenGuis adhering to `game_dev.md` (Scale-only, `TextScaled=true`, `UIAspectRatioConstraint`, Close buttons) will reside here.

---

## 3. Master Relocation Mapping for the 13 Flat Files

Currently, exactly 13 `.luau` files exist flat inside `projects/peternakan-tycoon/src/`. Below is their authoritative classification and target directory mapping.

### 3.1 Relocation Table

| # | Existing File (`src/`) | Target Subdirectory Path | Roblox Studio In-Game Destination | Class | Role / Architectural Boundary |
|---|------------------------|--------------------------|------------------------------------|-------|-------------------------------|
| 1 | `AnimalAnimationController.luau` | `src/shared/AnimalAnimationController.luau` | `ReplicatedStorage.Common.AnimalAnimationController` | ModuleScript | Procedural Motor6D animation engine (4 rig styles) shared by client & server |
| 2 | `AnimalConfig.luau` | `src/shared/AnimalConfig.luau` | `ReplicatedStorage.Common.AnimalConfig` | ModuleScript | Canonical stats for 18 species, 10 ranks, 4 skill trees, 9 mutations, 8 machines |
| 3 | `AnimalModelBuilder.luau` | `src/shared/AnimalModelBuilder.luau` | `ReplicatedStorage.Common.AnimalModelBuilder` | ModuleScript | 3D procedural animal/egg model generator & ServerStorage template initializer |
| 4 | `HerdingToolController.luau` | `src/shared/HerdingToolController.luau` | `ReplicatedStorage.Common.HerdingToolController` | ModuleScript | Leash mechanics, RopeConstraint attachment, and companion tethering |
| 5 | `MountAndRidingController.luau` | `src/shared/MountAndRidingController.luau` | `ReplicatedStorage.Common.MountAndRidingController` | ModuleScript | Ground riding VehicleSeat management and companion walk toggle |
| 6 | `AnimalGrowthAndMutationService.luau` | `src/server/AnimalGrowthAndMutationService.luau` | `ServerScriptService.Core.AnimalGrowthAndMutationService` | ModuleScript | Hunger loop, growth progression, adult metamorphosis, 9 mutations, breeding |
| 7 | `DataStoreManager.luau` | `src/server/DataStoreManager.luau` | `ServerScriptService.Core.DataStoreManager` | ModuleScript | Persistent player data management with pcall recovery, session cache, auto-save |
| 8 | `EconomyAndShopService.luau` | `src/server/EconomyAndShopService.luau` | `ServerScriptService.Core.EconomyAndShopService` | ModuleScript | 3 buy methods, Grand Weighbridge formula, Byproducts, Royal Bounty, food upgrades |
| 9 | `EventManager.luau` | `src/server/EventManager.luau` | `ServerScriptService.Core.EventManager` | ModuleScript | 10-minute dynamic server event scheduler, global multipliers, broadcast alerts |
| 10 | `MainServerController.luau` | `src/server/MainServerController.luau` | `ServerScriptService.Core.MainServerController` | Script / Entry Point | Server orchestrator: boot sequence, remote initialization, plot setup, event loop |
| 11 | `PlotManager.luau` | `src/server/PlotManager.luau` | `ServerScriptService.Core.PlotManager` | ModuleScript | 8 Player ranch plots allocation, starter fence, food machine, starter animal |
| 12 | `SkillAndRankService.luau` | `src/server/SkillAndRankService.luau` | `ServerScriptService.Core.SkillAndRankService` | ModuleScript | Tamer XP calculation, 10 Rank progression, SP distribution, 4 skill tree modifiers |
| 13 | `TutorialController.luau` | `src/client/TutorialController.luau` | `StarterPlayer.StarterPlayerScripts.Client.TutorialController` | ModuleScript | Client-side FTUE tutorial manager, 3D waypoint beams, guidance HUD |

### 3.2 Category Distribution Breakdown
- **`src/shared/`**: 5 files (`AnimalAnimationController`, `AnimalConfig`, `AnimalModelBuilder`, `HerdingToolController`, `MountAndRidingController`).
- **`src/server/`**: 7 files (`AnimalGrowthAndMutationService`, `DataStoreManager`, `EconomyAndShopService`, `EventManager`, `MainServerController`, `PlotManager`, `SkillAndRankService`).
- **`src/client/`**: 1 file (`TutorialController`).
- **Total:** 5 + 7 + 1 = 13 files.

### 3.3 Critical Analysis: `AnimalAnimationController.luau` Placement
`PROJECT.md` line 133 lists `AnimalAnimationController.luau` under `src/client/`. However, rigorous static analysis of the codebase reveals that:
1. `AnimalAnimationController.luau` line 2 declares: `-- ReplicatedStorage/Common/AnimalAnimationController.luau`.
2. `src/server/EconomyAndShopService.luau` line 17 explicitly requires:
   `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalAnimationController"))`.
3. `src/server/AnimalGrowthAndMutationService.luau` line 122 explicitly requires:
   `require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalAnimationController"))`.
4. If `AnimalAnimationController.luau` were placed in `src/client/` (mapped to `StarterPlayerScripts`), the server would encounter an infinite yield or permission error trying to require client-only scripts from `ReplicatedStorage.Common`.
5. Therefore, `AnimalAnimationController.luau` **MUST be placed in `src/shared/`** (mapped to `ReplicatedStorage.Common`).

### 3.4 Critical Analysis: `MainServerController` Execution Model
`MainServerController.luau` line 228 ends with a direct top-level function invocation: `initServer()`, and does NOT return a module table.
In Rojo:
- Standard `.luau` files inside folders become `ModuleScript`s.
- To execute automatically on server boot, a file in `ServerScriptService` should be a `Script`. In Rojo conventions, this is achieved by either naming it `MainServerController.server.luau` or having `src/server/init.server.luau`.
- **Recommendation for M1**: Relocate as `src/server/MainServerController.luau` (or `MainServerController.server.luau`). When syncing to Studio via MCP or Rojo, ensure it is treated as a `Script` so `initServer()` executes on server start.

---

## 4. Comprehensive Audit of `require()` Statements & Path Safety

There are exactly **24 `require()` calls** across the 13 files. Below is the complete audit confirming that every call resolves cleanly following the relocation.

### 4.1 Master Require Cross-Reference Matrix

| # | Calling File | Line | Require Statement | Target Module | Resolution Mechanism Post-Relocation | Safety Status |
|---|--------------|------|-------------------|---------------|--------------------------------------|---------------|
| 1 | `EconomyAndShopService.luau` | 15 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalConfig"))` | `AnimalConfig` | `src/shared/AnimalConfig.luau` is mapped to `ReplicatedStorage.Common.AnimalConfig` | ✅ 100% Valid |
| 2 | `EconomyAndShopService.luau` | 16 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))` | `AnimalModelBuilder` | `src/shared/AnimalModelBuilder.luau` is mapped to `ReplicatedStorage.Common.AnimalModelBuilder` | ✅ 100% Valid |
| 3 | `EconomyAndShopService.luau` | 17 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalAnimationController"))` | `AnimalAnimationController` | `src/shared/AnimalAnimationController.luau` is mapped to `ReplicatedStorage.Common.AnimalAnimationController` | ✅ 100% Valid |
| 4 | `EconomyAndShopService.luau` | 18 | `require(script.Parent:WaitForChild("SkillAndRankService"))` | `SkillAndRankService` | Both files reside in `src/server/` (`ServerScriptService.Core`); `script.Parent` is `Core` | ✅ 100% Valid |
| 5 | `AnimalGrowthAndMutationService.luau` | 11 | `require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalConfig"))` | `AnimalConfig` | Resolves to `ReplicatedStorage.Common.AnimalConfig` | ✅ 100% Valid |
| 6 | `AnimalGrowthAndMutationService.luau` | 121 | `require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))` | `AnimalModelBuilder` | Resolves to `ReplicatedStorage.Common.AnimalModelBuilder` | ✅ 100% Valid |
| 7 | `AnimalGrowthAndMutationService.luau` | 122 | `require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalAnimationController"))` | `AnimalAnimationController` | Resolves to `ReplicatedStorage.Common.AnimalAnimationController` | ✅ 100% Valid |
| 8 | `AnimalGrowthAndMutationService.luau` | 324 | `require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))` | `AnimalModelBuilder` | Resolves to `ReplicatedStorage.Common.AnimalModelBuilder` | ✅ 100% Valid |
| 9 | `AnimalModelBuilder.luau` | 11 | `require(script.Parent:WaitForChild("AnimalConfig"))` | `AnimalConfig` | Both files reside in `src/shared/` (`ReplicatedStorage.Common`); `script.Parent` is `Common` | ✅ 100% Valid |
| 10 | `EventManager.luau` | 12 | `require(script.Parent:WaitForChild("EconomyAndShopService"))` | `EconomyAndShopService` | Both files reside in `src/server/` (`ServerScriptService.Core`); `script.Parent` is `Core` | ✅ 100% Valid |
| 11 | `EventManager.luau` | 13 | `require(script.Parent:WaitForChild("AnimalGrowthAndMutationService"))` | `AnimalGrowthAndMutationService` | Both files reside in `src/server/` (`ServerScriptService.Core`); `script.Parent` is `Core` | ✅ 100% Valid |
| 12 | `MainServerController.luau` | 11 | `require(script.Parent:WaitForChild("PlotManager"))` | `PlotManager` | Sibling in `src/server/` (`ServerScriptService.Core`) | ✅ 100% Valid |
| 13 | `MainServerController.luau` | 12 | `require(script.Parent:WaitForChild("DataStoreManager"))` | `DataStoreManager` | Sibling in `src/server/` (`ServerScriptService.Core`) | ✅ 100% Valid |
| 14 | `MainServerController.luau` | 13 | `require(script.Parent:WaitForChild("AnimalGrowthAndMutationService"))` | `AnimalGrowthAndMutationService` | Sibling in `src/server/` (`ServerScriptService.Core`) | ✅ 100% Valid |
| 15 | `MainServerController.luau` | 14 | `require(script.Parent:WaitForChild("EconomyAndShopService"))` | `EconomyAndShopService` | Sibling in `src/server/` (`ServerScriptService.Core`) | ✅ 100% Valid |
| 16 | `MainServerController.luau` | 15 | `require(script.Parent:WaitForChild("SkillAndRankService"))` | `SkillAndRankService` | Sibling in `src/server/` (`ServerScriptService.Core`) | ✅ 100% Valid |
| 17 | `MainServerController.luau` | 16 | `require(script.Parent:WaitForChild("EventManager"))` | `EventManager` | Sibling in `src/server/` (`ServerScriptService.Core`) | ✅ 100% Valid |
| 18 | `MainServerController.luau` | 17 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))` | `AnimalModelBuilder` | Resolves to `ReplicatedStorage.Common.AnimalModelBuilder` | ✅ 100% Valid |
| 19 | `MainServerController.luau` | 18 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("HerdingToolController"))` | `HerdingToolController` | Resolves to `ReplicatedStorage.Common.HerdingToolController` | ✅ 100% Valid |
| 20 | `MainServerController.luau` | 19 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("MountAndRidingController"))` | `MountAndRidingController` | Resolves to `ReplicatedStorage.Common.MountAndRidingController` | ✅ 100% Valid |
| 21 | `MountAndRidingController.luau` | 8 | `require(script.Parent:WaitForChild("HerdingToolController"))` | `HerdingToolController` | Both files reside in `src/shared/` (`ReplicatedStorage.Common`); `script.Parent` is `Common` | ✅ 100% Valid |
| 22 | `MountAndRidingController.luau` | 9 | `require(script.Parent:WaitForChild("AnimalConfig"))` | `AnimalConfig` | Both files reside in `src/shared/` (`ReplicatedStorage.Common`); `script.Parent` is `Common` | ✅ 100% Valid |
| 23 | `PlotManager.luau` | 11 | `require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))` | `AnimalModelBuilder` | Resolves to `ReplicatedStorage.Common.AnimalModelBuilder` | ✅ 100% Valid |
| 24 | `SkillAndRankService.luau` | 9 | `require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalConfig"))` | `AnimalConfig` | Resolves to `ReplicatedStorage.Common.AnimalConfig` | ✅ 100% Valid |

### 4.2 Audit Conclusion on Requires
Every single `require()` in the codebase already uses either:
1. `ReplicatedStorage:WaitForChild("Common"):WaitForChild(...)` for shared modules.
2. `script.Parent:WaitForChild(...)` for siblings within the same container.

Because our `default.project.json` maps `src/shared` to `ReplicatedStorage.Common` and `src/server` to `ServerScriptService.Core`, **NOT A SINGLE REQUIRE PATH NEEDS TO BE EDITED**. The existing requires will work 100% out-of-the-box post-relocation.

---

## 5. Detailed Fatal Bug Analysis & Fix for `PlotManager.luau:213`

### 5.1 Root Cause & Failure Mechanism
In `PlotManager.luau` line 213, during player plot allocation:
```luau
-- Line 212-217 in PlotManager.luau
-- Spawn 1 Ekor Starter Baby Piglet di dalam Kandang
local starterPig = AnimalModelBuilder.Build("Pig", true)
starterPig:SetAttribute("OwnerUserId", player.UserId)
starterPig:PivotTo(CFrame.new(plotCenter + Vector3.new(0, 3, 0)))
starterPig.Parent = selectedPlot.AnimalsFolder
```

In `AnimalModelBuilder.luau`, the exported public API consists of:
- `AnimalModelBuilder.BuildAnimalModel(speciesName: string, isBaby: boolean): Model` (line 58)
- `AnimalModelBuilder.BuildEggModel(speciesName: string): Model` (line 439)
- `AnimalModelBuilder.InitializeServerStorageTemplates(): Folder` (line 463)
- `AnimalModelBuilder.CreateBlockyAnimal(params: CreateAnimalParams): Model` (line 509)

There is **NO `AnimalModelBuilder.Build` function**.  
When `PlotManager.AllocatePlotForPlayer(player)` executes, Lua throws a fatal runtime exception:
```
attempt to call a nil value (field 'Build')
Stack Begin
Script 'ServerScriptService.Core.PlotManager', Line 213 - function AllocatePlotForPlayer
Script 'ServerScriptService.Core.MainServerController', Line 88
Stack End
```
This halts plot allocation, preventing any player from receiving a plot, spawning a starter animal, or starting the tutorial.

### 5.2 Recommended Solution (Primary Fix)
Replace `PlotManager.luau` lines 212–223 with a call to `AnimalModelBuilder.CreateBlockyAnimal`.  
`CreateBlockyAnimal` is the standard factory function utilized by `AnimalGrowthAndMutationService.luau` (lines 124, 325) and `EconomyAndShopService.luau` (line 68). It handles cloning from `ServerStorage.AnimalTemplates`, setting attributes, positioning via `PivotTo`, parenting, and setting server network ownership to prevent stuttering.

#### Exact Code Replacement for `PlotManager.luau`:
**Target Range:** Lines 212–224
**Before:**
```luau
	-- Spawn 1 Ekor Starter Baby Piglet di dalam Kandang
	local starterPig = AnimalModelBuilder.Build("Pig", true)
	starterPig:SetAttribute("OwnerUserId", player.UserId)
	starterPig:PivotTo(CFrame.new(plotCenter + Vector3.new(0, 3, 0)))
	starterPig.Parent = selectedPlot.AnimalsFolder

	-- Mematuhi Hukum Anti-Lag: Berikan Network Ownership ke Server
	for _, part in ipairs(starterPig:GetDescendants()) do
		if part:IsA("BasePart") then
			part:SetNetworkOwner(nil)
		end
	end
```

**After (Recommended):**
```luau
	-- Spawn 1 Ekor Starter Baby Piglet di dalam Kandang
	local starterPig = AnimalModelBuilder.CreateBlockyAnimal({
		Species = "Pig",
		IsBaby = true,
		SpawnCFrame = CFrame.new(plotCenter + Vector3.new(0, 3, 0)),
		OwnerUserId = player.UserId,
		ParentFolder = selectedPlot.AnimalsFolder,
	})
```

#### Alternative Direct Replacement (Preserving manual pivot/ownership):
If retaining the existing lines 214–223 is preferred:
```luau
	-- Spawn 1 Ekor Starter Baby Piglet di dalam Kandang
	local starterPig = AnimalModelBuilder.BuildAnimalModel("Pig", true)
	starterPig:SetAttribute("OwnerUserId", player.UserId)
	starterPig:PivotTo(CFrame.new(plotCenter + Vector3.new(0, 3, 0)))
	starterPig.Parent = selectedPlot.AnimalsFolder

	-- Mematuhi Hukum Anti-Lag: Berikan Network Ownership ke Server
	for _, part in ipairs(starterPig:GetDescendants()) do
		if part:IsA("BasePart") then
			part:SetNetworkOwner(nil)
		end
	end
```

### 5.3 Defensive Backward-Compatibility Alias
In addition to fixing `PlotManager.luau:213`, add an explicit backward-compatibility alias in `src/shared/AnimalModelBuilder.luau` right before the return statement (around line 543):
```luau
-- Backward-compatibility alias
AnimalModelBuilder.Build = AnimalModelBuilder.BuildAnimalModel
```
This ensures that any legacy, external, or test scripts calling `.Build(...)` will safely resolve to `.BuildAnimalModel(...)` without throwing a nil reference error.

---

## 6. Detailed Specification for `tools/build-gdd-pages.mjs` Line 815

### 6.1 Current Line 815 Implementation & Failure Mode
In `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`:
```javascript
// Line 815
const readSrc = name => esc(fs.readFileSync(path.join(projDir, 'src', name), 'utf8'))
```
When files are moved into `src/shared/`, `src/server/`, and `src/client/`, `path.join(projDir, 'src', name)` will look for files at the root of `src/` (e.g. `src/AnimalModelBuilder.luau`). Because the files have moved into subdirectories, `fs.readFileSync` will throw:
```
ENOENT: no such file or directory, open 'D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\projects\peternakan-tycoon\src\AnimalModelBuilder.luau'
```
This breaks `node projects/peternakan-tycoon/tools/build-gdd-pages.mjs`, causing Workspace report generation to fail.

### 6.2 Exact Replacement Implementation
Update `readSrc` at line 815 to perform a multi-directory fallback search across `src/`, `src/shared/`, `src/server/`, and `src/client/`, with support for optional `.server.luau` and `.client.luau` extensions:

```javascript
// ============================================================================
// 3. BUILD codebase.html (ARSITEKTUR SCRIPT MODEL SERVERSTORAGE & ANIMASI)
// ============================================================================
const readSrc = name => {
  const candidateSubdirs = ['', 'shared', 'server', 'client']
  for (const sub of candidateSubdirs) {
    const candidatePath = path.join(projDir, 'src', sub, name)
    if (fs.existsSync(candidatePath)) {
      return esc(fs.readFileSync(candidatePath, 'utf8'))
    }
  }
  // Fallback: check if .server.luau or .client.luau extension was used
  const baseName = name.replace(/\.luau$/, '')
  for (const sub of candidateSubdirs) {
    for (const ext of ['.server.luau', '.client.luau', '.luau']) {
      const candidatePath = path.join(projDir, 'src', sub, `${baseName}${ext}`)
      if (fs.existsSync(candidatePath)) {
        return esc(fs.readFileSync(candidatePath, 'utf8'))
      }
    }
  }
  throw new Error(`Source file not found: ${name} in src/ or subdirectories (shared, server, client)`)
}
```

### 6.3 Expanding `codebase.html` Code Cards
Currently, lines 906–970 of `build-gdd-pages.mjs` only embed 8 of the 13 files (`AnimalModelBuilder`, `AnimalAnimationController`, `AnimalConfig`, `SkillAndRankService`, `EconomyAndShopService`, `AnimalGrowthAndMutationService`, `MountAndRidingController`, `MainServerController`).  
To provide a complete code catalog in `codebase.html`, the implementer should also add code cards for the remaining 5 modules:
9. `PlotManager.luau` (`ServerScriptService/Core/PlotManager.luau`)
10. `DataStoreManager.luau` (`ServerScriptService/Core/DataStoreManager.luau`)
11. `EventManager.luau` (`ServerScriptService/Core/EventManager.luau`)
12. `HerdingToolController.luau` (`ReplicatedStorage/Common/HerdingToolController.luau`)
13. `TutorialController.luau` (`StarterPlayer/StarterPlayerScripts/Client/TutorialController.luau`)

---

## 7. Step-by-Step Execution Sequence for the Implementer

The implementer agent should execute the reorganization in this exact, ordered sequence:

```
[Phase 1: Project Configuration]
1. Create `projects/peternakan-tycoon/default.project.json` with the exact JSON from Section 2.2.

[Phase 2: Subdirectory Creation & Relocation]
2. Create directories:
   - `projects/peternakan-tycoon/src/shared/`
   - `projects/peternakan-tycoon/src/server/`
   - `projects/peternakan-tycoon/src/client/`
3. Move the 5 Shared files to `src/shared/`:
   - `src/AnimalAnimationController.luau` -> `src/shared/AnimalAnimationController.luau`
   - `src/AnimalConfig.luau`              -> `src/shared/AnimalConfig.luau`
   - `src/AnimalModelBuilder.luau`        -> `src/shared/AnimalModelBuilder.luau`
   - `src/HerdingToolController.luau`     -> `src/shared/HerdingToolController.luau`
   - `src/MountAndRidingController.luau`  -> `src/shared/MountAndRidingController.luau`
4. Move the 7 Server files to `src/server/`:
   - `src/AnimalGrowthAndMutationService.luau` -> `src/server/AnimalGrowthAndMutationService.luau`
   - `src/DataStoreManager.luau`               -> `src/server/DataStoreManager.luau`
   - `src/EconomyAndShopService.luau`          -> `src/server/EconomyAndShopService.luau`
   - `src/EventManager.luau`                   -> `src/server/EventManager.luau`
   - `src/MainServerController.luau`           -> `src/server/MainServerController.luau`
   - `src/PlotManager.luau`                    -> `src/server/PlotManager.luau`
   - `src/SkillAndRankService.luau`            -> `src/server/SkillAndRankService.luau`
5. Move the 1 Client file to `src/client/`:
   - `src/TutorialController.luau`             -> `src/client/TutorialController.luau`

[Phase 3: Bug Fix & Alias]
6. In `src/server/PlotManager.luau`, replace lines 212-224 to call `AnimalModelBuilder.CreateBlockyAnimal(...)`.
7. In `src/shared/AnimalModelBuilder.luau`, add `AnimalModelBuilder.Build = AnimalModelBuilder.BuildAnimalModel` alias before `return AnimalModelBuilder`.

[Phase 4: Build Script & Workspace Deliverables Synchronization]
8. In `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`, update line 815 with the multi-directory `readSrc` implementation.
9. Execute: `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs`.
10. Confirm exit code 0 and successful generation of `index.html`, `bestiary.html`, `codebase.html`, and `GDD.md`.
```

---

## 8. Verification & Acceptance Gate

The implementer can verify success against these concrete criteria:
- [ ] `default.project.json` exists and is valid JSON.
- [ ] Exactly 0 `.luau` files remain loose in `projects/peternakan-tycoon/src/` root.
- [ ] `src/shared/` contains exactly 5 files.
- [ ] `src/server/` contains exactly 7 files.
- [ ] `src/client/` contains exactly 1 file.
- [ ] `PlotManager.luau` contains no call to `.Build("Pig", true)`.
- [ ] `build-gdd-pages.mjs` executes cleanly with Node v22 and exits code 0.
- [ ] `workspace/2026-10-20_peternakan-tycoon/codebase.html` embeds the full Luau source code without errors.
