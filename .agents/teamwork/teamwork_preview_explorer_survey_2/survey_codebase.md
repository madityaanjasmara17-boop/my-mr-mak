# Comprehensive Codebase & Architecture Survey Report
**Project:** Ranch Masters: From Farmstead to Dino & Dragon Sanctuary (`projects/peternakan-tycoon/`)  
**Survey Agent:** `teamwork_preview_explorer` (Codebase Explorer)  
**Date:** 2026-10-24  
**Working Directory:** `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_2`

---

## Executive Summary

An exhaustive read-only inspection of the `peternakan-tycoon` codebase, data files, build scripts, workspace deliverables, and reference sibling (`nasgor-km13`) was conducted. 

Key high-level findings:
1. **Data Files (`data/animal-parts.json`):** 18 complete species specifications across 4 Eras with 12–17 parts each (247 parts total), complete with 3D model space coordinates, dimensions, RGB colors, rotation angles, materials, highlights, and Motor6D group assignments. However, this JSON data is currently **not compiled into a Luau data module**, leaving `AnimalModelBuilder.luau` using incomplete hand-coded part blocks instead of full data-driven generation.
2. **Luau Modules State (`src/`):** 13 `.luau` files currently exist in a single flat folder `src/`. Subdirectories `src/shared/`, `src/server/`, and `src/client/` do not yet exist.
3. **Critical Broken Reference:** `PlotManager.luau` line 213 explicitly calls `AnimalModelBuilder.Build("Pig", true)`, but `AnimalModelBuilder` exports **no** `Build` method (only `BuildAnimalModel`, `BuildEggModel`, `InitializeServerStorageTemplates`, and `CreateBlockyAnimal`), which causes a fatal runtime crash.
4. **Missing Files:** 
   - `projects/peternakan-tycoon/default.project.json` is missing.
   - `projects/peternakan-tycoon/tools/verify-ranch.mjs` is missing.
   - Client UI controllers and physical `StarterGui` templates are missing.
5. **Node.js Environment:** System Node is located at `C:\laragon\bin\nodejs\node-v22\node.exe` (Node v22.22.0).
6. **Workspace Tool Dependency:** `tools/build-gdd-pages.mjs` directly reads Luau source files at line 815 via `path.join(projDir, 'src', name)`. Any restructuring of `src/` must preserve or redirect these reads so Workspace deliverables stay synchronized.

---

## 1. Structure and Contents of `data/animal-parts.json`

### 1.1 Metadata and Coordinate System
- **File Path:** `projects/peternakan-tycoon/data/animal-parts.json` (706 lines, 49,203 bytes)
- **Units:** Studs.
- **Convention:** Origin at ground level (`Y = 0`) centered between the feet. The model faces `-Z` (Roblox default `LookVector`).
- **All templates:** Procedurally constructed and stored in `ServerStorage.AnimalTemplates`.

### 1.2 Enumeration of the 18 Species
The bestiary defines 18 species across 4 distinct Eras:

| # | Species ID | Display Name (ID) | Era | Tier | Rank Req | Rig Style | Parts | Mountable | Flyable | Ride Speed |
|---|------------|-------------------|-----|------|----------|-----------|-------|-----------|---------|------------|
| 1 | `Chicken` | Ayam Peternak Emas | Era 1 · Ternak Desa | 0 | 1 | `BipedalDino` | 14 | false | false | 0 |
| 2 | `Pig` | Babi Lumpur Pink | Era 1 · Ternak Desa | 1 | 1 | `Quadruped` | 13 | true | false | 16 |
| 3 | `Sheep` | Domba Wol Awan | Era 1 · Ternak Desa | 2 | 2 | `Quadruped` | 12 | true | false | 17 |
| 4 | `Cow` | Sapi Perah Holstina | Era 1 · Ternak Desa | 2 | 2 | `Quadruped` | 15 | true | false | 20 |
| 5 | `Goat` | Kambing Gunung Tanduk Baja | Era 2 · Satwa Rimba & Eksotis | 3 | 3 | `Quadruped` | 12 | true | false | 23 |
| 6 | `Alpaca` | Alpaka Sutra Andes | Era 2 · Satwa Rimba & Eksotis | 3 | 3 | `Quadruped` | 12 | true | false | 22 |
| 7 | `DireWolf` | Serigala Belantara (Dire Wolf) | Era 2 · Satwa Rimba & Eksotis | 4 | 3 | `Quadruped` | 14 | true | false | 28 |
| 8 | `SaberTiger` | Harimau Taring Pedang | Era 2 · Satwa Rimba & Eksotis | 4 | 4 | `Quadruped` | 16 | true | false | 34 |
| 9 | `Velociraptor` | Pyro-Raptor Jambul Api | Era 3 · Lembah Dinosaurus | 5 | 5 | `BipedalDino` | 15 | true | false | 38 |
| 10 | `Triceratops` | Triceratops Perisai Tiga Tanduk | Era 3 · Lembah Dinosaurus | 5 | 5 | `Quadruped` | 13 | true | false | 24 |
| 11 | `Stegosaurus` | Stegosaurus Lempeng Kristal | Era 3 · Lembah Dinosaurus | 6 | 6 | `Quadruped` | 13 | true | false | 22 |
| 12 | `TRex` | Tyrannosaurus Rex Raja Purba | Era 3 · Lembah Dinosaurus | 6 | 6 | `BipedalDino` | 17 | true | false | 32 |
| 13 | `Unicorn` | Unicorn Cahaya Bintang | Era 4 · Alam Mitologi & Naga | 7 | 7 | `Quadruped` | 13 | true | false | 36 |
| 14 | `Griffin` | Griffin Sayap Elang Emas | Era 4 · Alam Mitologi & Naga | 7 | 7 | `WingedQuadruped` | 13 | true | true | 42 |
| 15 | `Phoenix` | Phoenix Api Abadi | Era 4 · Alam Mitologi & Naga | 8 | 8 | `WingedWyvern` | 13 | true | true | 45 |
| 16 | `IceWyvern` | Wyvern Es Kutub | Era 4 · Alam Mitologi & Naga | 8 | 8 | `WingedWyvern` | 12 | true | true | 46 |
| 17 | `InfernoDragon` | Naga Kaisar Api | Era 4 · Alam Mitologi & Naga | 9 | 9 | `WingedQuadruped` | 17 | true | true | 52 |
| 18 | `CosmicDragon` | Naga Kosmik Bintang | Era 4 · Alam Mitologi & Naga | 9 | 10 | `WingedQuadruped` | 15 | true | true | 60 |

### 1.3 Part Structure & Motor6D Hierarchy Groups
Each individual part specification contains:
- `name` (string): Part identifier (e.g. `Torso`, `Head`, `Snout`, `Leg1`, `EyeLeft`, `SaddleSeat`).
- `group` (string): Rigging group for kinematic hierarchy:
  - `root`: Torso BasePart. Direct root of the model and attachment point for HumanoidRootPart.
  - `head`: Connects to `Torso` via `NeckJoint` (Motor6D).
  - `jaw`: Connects to `Head` via `JawJoint` (Motor6D).
  - `tail`: Connects to `Torso` via `TailJoint` (Motor6D).
  - `leg1` / `leg2`: Front legs (or 2 main legs for biped/wyvern) connected to `Torso` via `Leg1Joint` / `Leg2Joint`.
  - `leg3` / `leg4`: Rear legs for quadrupeds connected to `Torso` via `Leg3Joint` / `Leg4Joint`.
  - `wingL` / `wingR`: Wings or biped arms connected to `Torso` via `WingLJoint` / `WingRJoint`.
- `size` ([number, number, number]): Part dimensions in studs `[X, Y, Z]`.
- `pos` ([number, number, number]): Position in model space `[X, Y, Z]`.
- `rot` ([number, number, number], optional): Euler angles in degrees `[X, Y, Z]`.
- `color` ([number, number, number]): 8-bit RGB color `[R, G, B]`.
- `material` (string, optional): Roblox Material (e.g. `"Fabric"`, default `"SmoothPlastic"`).
- `highlight` (boolean, optional): Indicates accent part.

### 1.4 Mountable vs SaddleSeat Audit
- 10 species include explicit `SaddleSeat` in `parts`:
  `Pig`, `Cow`, `Goat`, `DireWolf`, `SaberTiger`, `Velociraptor`, `Triceratops`, `TRex`, `Unicorn`, `InfernoDragon`.
- 7 species are `mountable: true` but omit explicit `SaddleSeat` parts in `animal-parts.json`:
  `Sheep`, `Alpaca`, `Stegosaurus`, `Griffin`, `Phoenix`, `IceWyvern`, `CosmicDragon`.
- **Architectural Requirement:** `AnimalModelBuilder` must ensure that for ANY adult mountable species, if a `SaddleSeat` part is not defined in `parts`, a procedural `VehicleSeat` is created at `Vector3.new(0, (torsoSize.Y * 0.5) + 0.18, 0.1 * scale)` with proper `MaxSpeed`, `Torque`, and `TurnSpeed`.

---

## 2. Audit of Existing Luau Modules (`src/`)

Currently, all 13 modules reside in `projects/peternakan-tycoon/src/` directly. Below is the detailed inspection of each module:

### 2.1 Shared Candidates
1. **`AnimalConfig.luau`** (811 lines)
   - *Status:* Complete and comprehensive.
   - *Exports:* Full stats for 18 species (`Species`), 10 Tamer Ranks (`Ranks`), 4 Skill Tree branches × 5 levels (`SkillTree`), 9 Adult Mutation tiers (`Mutations`), 8 Food Machine tiers (`FoodMachines`).
   - *Requires:* None. Self-contained.
   - *Target Location:* `src/shared/AnimalConfig.luau` -> `ReplicatedStorage.Common.AnimalConfig`.

2. **`AnimalModelBuilder.luau`** (545 lines)
   - *Status:* Incomplete data integration.
   - *Exports:* 
     - `AnimalModelBuilder.BuildAnimalModel(speciesName: string, isBaby: boolean): Model`
     - `AnimalModelBuilder.BuildEggModel(speciesName: string): Model`
     - `AnimalModelBuilder.InitializeServerStorageTemplates(): Folder`
     - `AnimalModelBuilder.CreateBlockyAnimal(params: CreateAnimalParams): Model`
   - *Defects:* 
     - **Missing `Build` method:** Does not export `AnimalModelBuilder.Build(species, isBaby)` which is called in `PlotManager.luau:213`.
     - **Hardcoded geometry:** Only builds hand-coded blocks for a few animals (Sheep coat, Cow spots, Alpaca rug, Wolf mane, Stego plates) instead of iterating over the 247 parts in `data/animal-parts.json`.
   - *Target Location:* `src/shared/AnimalModelBuilder.luau` -> `ReplicatedStorage.Common.AnimalModelBuilder`.

3. **`AnimalAnimationController.luau`** (161 lines)
   - *Status:* Well-implemented trigonometric procedural animation engine.
   - *Exports:* `AnimalAnimationController.Attach(animalModel: Model)`
   - *Rig styles supported:* `Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`.
   - *Features:* Heartbeat procedural motion for breathing, walking, flying wing flaps, jaw opening, tail sway, astral halo rotation.
   - *Target Location:* `src/shared/AnimalAnimationController.luau` -> `ReplicatedStorage.Common.AnimalAnimationController`.

4. **`HerdingToolController.luau`** (102 lines)
   - *Status:* Functional leash system using `RopeConstraint` and `Humanoid:MoveTo()`.
   - *Exports:* `HerdingToolController.AttachLeash(player, animalModel)`, `DetachLeash(animalModel)`.
   - *Target Location:* `src/shared/HerdingToolController.luau` -> `ReplicatedStorage.Common.HerdingToolController`.

5. **`MountAndRidingController.luau`** (161 lines)
   - *Status:* Working ground riding & 3D aerial flight mechanics.
   - *Exports:* `MountAnimal(player, animalModel)`, `DismountAnimal(player, animalModel)`, `ToggleWalkCompanion(player, animalModel)`.
   - *Defect:* Line 128 accesses `workspace.CurrentCamera`, which is invalid/nil on the server where this module is currently invoked. Camera resetting belongs on the client.
   - *Target Location:* `src/shared/MountAndRidingController.luau` -> `ReplicatedStorage.Common.MountAndRidingController`.

### 2.2 Server Candidates
1. **`MainServerController.luau`** (229 lines)
   - *Status:* Main server orchestrator, connects remotes, event loops, plot assignments, and auto-save.
   - *Exports:* Executable script (`initServer()`).
   - *Dependencies:* Requires `PlotManager`, `DataStoreManager`, `AnimalGrowthAndMutationService`, `EconomyAndShopService`, `SkillAndRankService`, `EventManager`, `AnimalModelBuilder`, `HerdingToolController`, `MountAndRidingController`.
   - *Target Location:* `src/server/MainServerController.server.luau` or `src/server/init.server.luau` -> `ServerScriptService.Core`.

2. **`PlotManager.luau`** (257 lines)
   - *Status:* Plot allocator for 8 plots.
   - *Critical Bug:* Line 213: `local starterPig = AnimalModelBuilder.Build("Pig", true)` crashes immediately because `Build` does not exist. Must be `AnimalModelBuilder.BuildAnimalModel("Pig", true)` or `AnimalModelBuilder.CreateBlockyAnimal(...)`.
   - *Incomplete World Generation:* Plots are placed at radius `R = 160 studs` with size `100x100` instead of the GDD blueprint specification: `R = 360 studs`, size `140x140x65` with 4 Era enclosures, Incubator, Dragon Altar, and Breeding Lab. Central Grand Plaza (`BP-01` to `BP-04`) and 4 outer biomes are completely absent.
   - *Target Location:* `src/server/PlotManager.luau` -> `ServerScriptService.Core.PlotManager`.

3. **`AnimalGrowthAndMutationService.luau`** (345 lines)
   - *Status:* Handles hunger decay, growth progression, adult mutation roll, and adult metamorphosis.
   - *Defects:* 
     - Local variable shadowing on line 114/146 (`local happiness`) and line 115/142 (`local inheritedMut`).
     - Line 182 overrides `FeedPrompt.ActionText` to `"Tuntun ke Pasar (Leash)"` instead of utilizing the separate `WalkPrompt`.
     - Lacks egg incubation countdown handling for Dino Eggs and Dragon Altars.
   - *Target Location:* `src/server/AnimalGrowthAndMutationService.luau` -> `ServerScriptService.Core.AnimalGrowthAndMutationService`.

4. **`EconomyAndShopService.luau`** (230 lines)
   - *Status:* Core tycoon economy.
   - *Exports:* `BuyAnimal`, `CalculateSellPayout`, `ProcessAnimalSale`, `HarvestByproduct`, `UpgradeFoodMachine`.
   - *Defect:* `BuyAnimal` immediately spawns a `Baby_<Species>` for all 18 species. It does not handle `BuyMethod = "DinoIncubator"` (placing egg in incubator with 60–150s timer) or `BuyMethod = "DragonAltar"` (placing egg on altar with 180–360s ritual timer).
   - *Target Location:* `src/server/EconomyAndShopService.luau` -> `ServerScriptService.Core.EconomyAndShopService`.

5. **`SkillAndRankService.luau`** (138 lines)
   - *Status:* Complete. Handles 10 Tamer Ranks, XP rewards, rank-up triggers, SP grants, and 4 skill trees.
   - *Target Location:* `src/server/SkillAndRankService.luau` -> `ServerScriptService.Core.SkillAndRankService`.

6. **`EventManager.luau`** (151 lines)
   - *Status:* Complete. Cycles 10-minute dynamic server events (`GoldenRush`, `TravelingSultan`, `MutagenicFog`, `SacredBeastRodeo`).
   - *Target Location:* `src/server/EventManager.luau` -> `ServerScriptService.Core.EventManager`.

7. **`DataStoreManager.luau`** (192 lines)
   - *Status:* Complete persistence framework with `pcall`, retry loops, auto-save 5m, and `BindToClose`.
   - *Target Location:* `src/server/DataStoreManager.luau` -> `ServerScriptService.Core.DataStoreManager`.

### 2.3 Client Candidates
1. **`TutorialController.luau`** (188 lines)
   - *Status:* Client FTUE controller.
   - *Defects:* 
     - Only implements 5 steps instead of the 8 steps required by the GDD.
     - Missing fast-tracked 10-second `SpottedGold` starter pig growth.
     - Missing first sale & Rank 1 skill unlock step.
     - Missing Step 8's 60-second Guest Trial Mount (`InfernoDragon`) landing at the plot.
     - Violates `game_dev.md` rule 26 by creating UI via `Instance.new("ScreenGui")` in script rather than using physical `StarterGui` assets.
   - *Target Location:* `src/client/TutorialController.luau` -> `StarterPlayer.StarterPlayerScripts.Client.TutorialController`.

2. **Missing Client Controllers:**
   - `HUDController.luau`: Real-time HUD displaying Cash, Rank, XP progress, SP, carried feed, and active event/bounty banners.
   - `ModalUIController.luau`: Handlers for Beast & Egg Emporium, Tamer's Guild Skill Tree, Breeding Lab, Food Machine Upgrader, and Weighbridge confirmation.
   - `FlightController.luau`: Local user input handler for flight pitch/yaw, ring pass detection, and mount camera management.

---

## 3. Rojo Configuration & Studio Service Mapping

### 3.1 Analysis of Reference Sibling (`nasgor-km13`)
In `projects/nasgor-km13/default.project.json`:
```json
{
  "name": "NasgorKM13",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "Shared": {
        "$path": "src/shared"
      }
    },
    "ServerScriptService": {
      "Server": {
        "$path": "src/server"
      }
    },
    "StarterPlayer": {
      "StarterPlayerScripts": {
        "Client": {
          "$path": "src/client"
        }
      }
    }
  }
}
```

### 3.2 Exact Mapping Requirement for `peternakan-tycoon`
Crucially, all existing `.luau` files in `peternakan-tycoon` look for `ReplicatedStorage.Common`, not `ReplicatedStorage.Shared`:
- `AnimalGrowthAndMutationService.luau:11`: `ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalConfig")`
- `EconomyAndShopService.luau:15`: `ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalConfig")`
- `MainServerController.luau:17`: `ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalModelBuilder")`

Furthermore, `MainServerController.luau` lines 11–16 require sibling modules using `script.Parent:WaitForChild("PlotManager")`, which implies that `MainServerController` is a child of the server folder (e.g. `ServerScriptService.Core`), sitting alongside `PlotManager`, `EconomyAndShopService`, etc.

Therefore, the exact `default.project.json` layout for `peternakan-tycoon` must be:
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
    }
  }
}
```

---

## 4. `ServerStorage.AnimalTemplates` Architecture

To meet Acceptance Criteria R1, exactly 54 models must be organized within `ServerStorage.AnimalTemplates`:

```
ServerStorage/
└── AnimalTemplates/
    ├── Chicken/
    │   ├── Baby_Chicken
    │   ├── Adult_Chicken
    │   └── Egg_Chicken
    ├── Pig/
    │   ├── Baby_Pig
    │   ├── Adult_Pig
    │   └── Egg_Pig
    ├── Sheep/ ...
    ├── Cow/ ...
    ├── Goat/ ...
    ├── Alpaca/ ...
    ├── DireWolf/ ...
    ├── SaberTiger/ ...
    ├── Velociraptor/ ...
    ├── Triceratops/ ...
    ├── Stegosaurus/ ...
    ├── TRex/ ...
    ├── Unicorn/ ...
    ├── Griffin/ ...
    ├── Phoenix/ ...
    ├── IceWyvern/ ...
    ├── InfernoDragon/ ...
    └── CosmicDragon/
        ├── Baby_CosmicDragon
        ├── Adult_CosmicDragon
        └── Egg_CosmicDragon
```

### 4.1 Template Requirements per Type
1. **`Adult_<Species>` (18 Models):**
   - Exact part breakdown from `data/animal-parts.json` (12 to 17 parts per model).
   - Motor6D rigging linking `Torso` to `Head`, `Jaw`, `Tail`, `Leg1..4`, `WingL..R`, and `AstralHalo`.
   - `Humanoid` + `HumanoidRootPart`.
   - `SaddleSeat` (VehicleSeat) on all 17 mountable species with `MaxSpeed = RideSpeed`, `Torque = 18000`, `TurnSpeed = 3.2`.
   - `PromptAttachment` at chest height on `Torso` with `FeedPrompt`, `WalkPrompt`, and `RidePrompt`.
   - Responsive `StatusTag` BillboardGui (`UIAspectRatioConstraint` 3.0, FredokaOne title, SourceSansBold status).
2. **`Baby_<Species>` (18 Models):**
   - Scaled at `ScaleMultiplier * 0.52`.
   - `IsBaby = true`, `GrowthProgress = 0`.
   - No `SaddleSeat` and no `RidePrompt`.
   - `FeedPrompt` and `WalkPrompt` attached.
3. **`Egg_<Species>` (18 Models):**
   - Oval `EggShell` BasePart with Neon `RuneBand` welded.
   - Attributes: `Species`, `IncubationProgress = 0`, `IncubationDuration = config.IncubationDuration`.

---

## 5. Tools & Verification Scripts Audit

### 5.1 Existing Tools
1. **`projects/peternakan-tycoon/tools/build-gdd-pages.mjs`** (1,102 lines):
   - Generates `workspace/2026-10-20_peternakan-tycoon/` files: `index.html`, `bestiary.html`, `codebase.html`, and `projects/peternakan-tycoon/GDD.md`.
   - Verified executable with Node v22: `& "C:\laragon\bin\nodejs\node-v22\node.exe" projects/peternakan-tycoon/tools/build-gdd-pages.mjs`.
   - **Crucial Note:** Line 815 defines `const readSrc = name => esc(fs.readFileSync(path.join(projDir, 'src', name), 'utf8'))`. If files are relocated to `src/shared/`, `src/server/`, etc., line 815 must check the subdirectories so it does not fail.
2. **`projects/peternakan-tycoon/tools/render-ranch-assets.mjs`** (876 lines):
   - Generates all 18 animal SVG model sheets, era lineups, mutation showcases, and 3 CAD/isometric blueprints (`map-blueprint.svg`, `blueprint-central-plaza-3d.svg`, `blueprint-player-ranch-3d.svg`) into `workspace/2026-10-20_peternakan-tycoon/assets/`.

### 5.2 Missing Tools & Deliverables
1. **`projects/peternakan-tycoon/tools/verify-ranch.mjs`** (MISSING):
   - Referenced in `ORIGINAL_REQUEST.md` line 59: `node projects/peternakan-tycoon/tools/verify-ranch.mjs`.
   - Must be created to validate 100% of:
     - 18 species configurations & data matching between JSON and Luau.
     - 54 templates structure and Motor6D naming.
     - Luau module export signatures & lack of syntax/reference errors.
     - Rojo layout mapping compliance.
     - UI scale, textScaled, and constraint compliance.
     - Math formulas (Weighbridge sale formula, bounty 3.0x + 2 SP, skill modifiers).
     - Workspace deliverable HTML synchronization.
2. **`projects/peternakan-tycoon/tools/gen-animalparts.mjs`** (RECOMMENDED):
   - Modeled after `projects/nasgor-km13/tools/gen-ghostparts.mjs`.
   - Compiles `data/animal-parts.json` into `src/shared/AnimalParts.luau` so that `AnimalModelBuilder.luau` can procedurally build all 18 multi-part animals directly from pure Luau data without manual hardcoding or runtime JSON parsing.

---

## 6. Synthesis and Actionable Recommendations for Implementation

1. **Phase 1: Rojo & Directory Layout:**
   - Create `projects/peternakan-tycoon/default.project.json` mapping `src/shared` -> `ReplicatedStorage.Common`, `src/server` -> `ServerScriptService.Core`, `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`.
   - Organize files into `src/shared/`, `src/server/`, and `src/client/`.
   - Update `tools/build-gdd-pages.mjs` line 815 to search `src/shared/`, `src/server/`, and `src/client/`.
2. **Phase 2: Data Compilation & Model Generation:**
   - Create `tools/gen-animalparts.mjs` and generate `src/shared/AnimalParts.luau`.
   - Refactor `AnimalModelBuilder.luau` to construct exact parts from `AnimalParts.luau` across all 54 templates in `ServerStorage.AnimalTemplates`.
   - Fix `PlotManager.luau:213` by calling `AnimalModelBuilder.BuildAnimalModel` or `CreateBlockyAnimal`.
3. **Phase 3: World & Plot Construction:**
   - Build procedural generator for Central Grand Plaza (`BP-01` to `BP-04`), 8 Player Plots (`BP-05` with 4 Era pens, Incubator, Altar, Breeding Lab, Food Machine), and 4 Outer Biomes with proximity buffs.
4. **Phase 4: Gameplay Loops & Client UI:**
   - Wire incubation countdowns (Dino Incubator 60–150s, Dragon Altar 180–360s) in `EconomyAndShopService.luau` and `AnimalGrowthAndMutationService.luau`.
   - Expand `TutorialController.luau` to 8 steps including fast-track `SpottedGold` starter pig and Step 8 `InfernoDragon` Guest Mount.
   - Build client HUD and modal controllers adhering strictly to `game_dev.md` rules.
5. **Phase 5: Verification Harness & Workspace Sync:**
   - Implement `tools/verify-ranch.mjs`.
   - Run `build-gdd-pages.mjs` and `verify-ranch.mjs` ensuring 100% pass rate.
