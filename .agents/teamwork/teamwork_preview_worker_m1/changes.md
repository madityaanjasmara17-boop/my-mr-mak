# Milestone 1 Implementation Changes Log

**Agent**: teamwork_preview_worker (Milestone 1 Implementation Worker)  
**Date**: 2026-10-24  
**Project**: Ranch Masters: From Farmstead to Dino & Dragon Sanctuary (`projects/peternakan-tycoon`)  

---

## 1. Files Created and Modified

### Created Files
1. `projects/peternakan-tycoon/default.project.json`
   - Configured Rojo 7+ project mapping:
     - `src/shared` -> `ReplicatedStorage.Common`
     - `src/server` -> `ServerScriptService.Core`
     - `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`
     - `StarterGui` -> `StarterGui`
   - Guarantees runtime compatibility with all existing `ReplicatedStorage:WaitForChild("Common")` and `script.Parent` requires.

2. `projects/peternakan-tycoon/tools/gen-animalparts.mjs`
   - Canonical ESM transpiler for `data/animal-parts.json` -> `src/shared/AnimalParts.luau`.
   - Injects calibrated `SaddleSeat` parts for the 7 mountable species lacking explicit saddles in JSON (`Sheep`, `Alpaca`, `Stegosaurus`, `Griffin`, `Phoenix`, `IceWyvern`, `CosmicDragon`), bringing total mountable species with saddles to 17/17 (Chicken non-mountable) and total parts to 256.
   - Emits `--!strict` Luau module exporting `AnimalParts.Species`, `AnimalParts.SpeciesData`, `AnimalParts.List`, and helper conversion functions.

3. `projects/peternakan-tycoon/src/shared/AnimalParts.luau`
   - Transpiled strictly-typed Luau database containing all 18 species and 256 physical parts.
   - Satisfies `PROJECT.md` line 65 interface contract (`SpeciesDataContract`).
   - Exports typed helper methods: `GetPartSize`, `GetPartPos`, `GetPartCFrame`, `GetPartColor`, `GetPartMaterial`, `GetSaddle`, `GetTorso`, `GetPartsByGroup`.

### Relocated Files (Migrated from flat `src/` into modular subdirectories)
1. `src/AnimalConfig.luau` -> `src/shared/AnimalConfig.luau`
2. `src/AnimalModelBuilder.luau` -> `src/shared/AnimalModelBuilder.luau`
3. `src/AnimalAnimationController.luau` -> `src/shared/AnimalAnimationController.luau`
4. `src/HerdingToolController.luau` -> `src/shared/HerdingToolController.luau`
5. `src/MountAndRidingController.luau` -> `src/shared/MountAndRidingController.luau`
6. `src/MainServerController.luau` -> `src/server/MainServerController.luau`
7. `src/PlotManager.luau` -> `src/server/PlotManager.luau`
8. `src/AnimalGrowthAndMutationService.luau` -> `src/server/AnimalGrowthAndMutationService.luau`
9. `src/EconomyAndShopService.luau` -> `src/server/EconomyAndShopService.luau`
10. `src/SkillAndRankService.luau` -> `src/server/SkillAndRankService.luau`
11. `src/EventManager.luau` -> `src/server/EventManager.luau`
12. `src/DataStoreManager.luau` -> `src/server/DataStoreManager.luau`
13. `src/TutorialController.luau` -> `src/client/TutorialController.luau`

### Modified Files
1. `projects/peternakan-tycoon/src/server/PlotManager.luau`
   - Line 213: Fixed fatal crash where `AnimalModelBuilder.Build("Pig", true)` was called on non-existent method.
   - Replaced lines 212–224 with `AnimalModelBuilder.CreateBlockyAnimal(...)` passing parameters: `Species = "Pig"`, `IsBaby = true`, `SpawnCFrame`, `OwnerUserId`, and `ParentFolder`.

2. `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`
   - Refactored to systematically consume `AnimalParts.luau` for all 18 species.
   - Implemented two-tier rigging: primary bone per group connects to `Torso` (or `Head` for jaw) via `Motor6D`; decorative parts connect via `WeldConstraint`.
   - Implemented `BuildEggModel(speciesName)` with scaling shell, Neon `RuneBand`, `PointLight`, `PromptAttachment`, and `StatusTag`.
   - Implemented `InitializeServerStorageTemplates()` creating all 54 templates (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>` across 18 species) idempotently in `ServerStorage.AnimalTemplates`.
   - Conformed to `game_dev.md` anti-camera culling rules: all prompts (`FeedPrompt`, `WalkPrompt`, `RidePrompt`, `IncubatePrompt`) are inside eye-level `PromptAttachment` on Torso / EggShell with `RequiresLineOfSight = false`.
   - Conformed to `game_dev.md` UI rules: overhead `StatusTag` `BillboardGui` uses Scale-only dimensions (`UDim2.new(0.14, 0, 0.05, 0)` for animals, `UDim2.new(0.12, 0, 0.045, 0)` for eggs), 0 pixel offsets, `TextScaled = true`, and `UIAspectRatioConstraint (3.0)`.
   - Added backward compatibility alias: `AnimalModelBuilder.Build = AnimalModelBuilder.BuildAnimalModel`.
   - Added `CollectionService:AddTag(model, "RanchAnimal")` for client animation streaming.

3. `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`
   - Refactored procedural Motor6D animation engine across 4 rig architectures (`Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`).
   - Implemented trigonometric math for idle breathing & look yaw, idle tail sway, diagonal trot / bipedal stride gait, eating head dip & chew, lower jaw roaring/gaping, 42° aerial flight wing flapping (26° ground walk, 10° idle), and rotating astral halos (`CosmicDragon`).
   - Added safe disconnection on `Destroying` and client-side `CollectionService` tag auto-attachment.

4. `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`
   - Updated line 815 `readSrc` to search candidate subdirectories `['', 'shared', 'server', 'client']` with fallback extensions (`.server.luau`, `.client.luau`, `.luau`).
   - Added code cards for all 14 Luau modules in `codebase.html`.
