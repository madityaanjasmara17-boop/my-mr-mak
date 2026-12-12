# Handoff Report: Milestone 1 Round 2 Architecture Decoupling Plan

**Agent**: teamwork_preview_explorer (M1 Round 2 Architecture Explorer)  
**Parent**: cb8fd9a9-43ab-4a48-8c98-44adf797daec  
**Date**: 2026-10-24  
**Integrity Mode**: Development (Read-Only Investigation & Architecture Synthesis)  
**Type**: Hard Handoff  
**Deliverable File**: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_2\plan_architecture.md`  

---

## 1. Observation

1. **Server Animation Loop Violation**:
   - `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`:
     Lines 17–178 define `function AnimalAnimationController.Attach(animalModel: Model)` which connects directly to `RunService.Heartbeat`.
   - `projects/peternakan-tycoon/src/server/AnimalGrowthAndMutationService.luau`:
     - Line 122: `local AnimalAnimationController = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalAnimationController"))`
     - Line 137: `AnimalAnimationController.Attach(animalModel)`
   - `projects/peternakan-tycoon/src/server/EconomyAndShopService.luau`:
     - Line 17: `local AnimalAnimationController = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalAnimationController"))`
     - Line 75: `AnimalAnimationController.Attach(newAnimal)`
   - This causes the server to run continuous trigonometric heartbeat loops across all spawned animals, directly violating `PROJECT.md:8,133` (which specifies `src/client/AnimalAnimationController.luau` mapped to `StarterPlayer.StarterPlayerScripts.Client`) and `game_dev.md` Rule 9 & Rule 50.

2. **Template Cache Invalidation Bug**:
   - `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau:508–522`:
     ```luau
     function AnimalModelBuilder.InitializeServerStorageTemplates(): Folder
         local existingFolder = ServerStorage:FindFirstChild("AnimalTemplates")
         if existingFolder and existingFolder:IsA("Folder") then
             local hasAll = true
             for speciesName, _ in pairs(AnimalConfig.Species) do
                 local sf = existingFolder:FindFirstChild(speciesName)
                 if not sf or not sf:FindFirstChild("Baby_" .. speciesName) or not sf:FindFirstChild("Adult_" .. speciesName) or not sf:FindFirstChild("Egg_" .. speciesName) then
                     hasAll = false
                     break
                 end
             end
             if hasAll then
                 return existingFolder
             end
         end
     ```
   - The function lacks a `forceRebuild` parameter. When 54 templates exist in Studio `ServerStorage.AnimalTemplates`, calling `InitializeServerStorageTemplates()` immediately exits and does nothing, preventing bugfixes (such as `AspectRatio = 3.0`, `IncubatePrompt`, and Motor6D kinematics) from propagating to templates.

3. **CollectionService Tagging Status**:
   - `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`:
     - Line 397: `CollectionService:AddTag(model, "RanchAnimal")` in `BuildAnimalModel`.
     - Line 605: `CollectionService:AddTag(model, "RanchAnimal")` in `CreateBlockyAnimal`.
   - Every animal spawned or cloned by `AnimalModelBuilder` is already tagged with `"RanchAnimal"`.

4. **Client Entry Point & Rojo Mapping**:
   - `projects/peternakan-tycoon/default.project.json`:
     `"StarterPlayer": { "StarterPlayerScripts": { "Client": { "$path": "src/client" } } }`
   - In `nasgor-km13` (canonical reference), `src/client/init.client.luau` serves as the `LocalScript` entry point that requires child controller modules.
   - `projects/peternakan-tycoon/src/client/` currently only contains `TutorialController.luau`.

5. **GDD Build Tooling References**:
   - `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`:
     - Line 282: References server calling `AnimalAnimationController.Attach(model)`.
     - Line 937: Displays file path as `ReplicatedStorage/Common/AnimalAnimationController.luau`.
     - Line 1093: Mentions server driving animals with `AnimalAnimationController.luau`.

---

## 2. Logic Chain

1. **Separation of Concerns (Client vs Server Authority)**:
   - Because `Motor6D.C0` visual animation is cosmetic and does not affect authoritative game state (economic balance, hunger, growth timers, breeding), computing it on the server wastes server CPU frame budget and creates network replication overhead.
   - By moving `AnimalAnimationController.luau` to `src/client/` and removing calls from `AnimalGrowthAndMutationService.luau` and `EconomyAndShopService.luau`, the server performs 0 animation calculations and transmits 0 Motor6D replication packets.

2. **Event-Driven Visual Attachment via CollectionService**:
   - Since `AnimalModelBuilder` already applies tag `"RanchAnimal"` upon creation (Observation 3), the client can reactively attach procedural animation when the model replicates into Workspace using `CollectionService:GetInstanceAddedSignal("RanchAnimal")`.
   - Adding `CollectionService:GetInstanceRemovedSignal("RanchAnimal")` and `AnimalAnimationController.Detach(model)` guarantees clean lifecycle management and zero memory leaks when animals are sold, destroyed, or streamed out.

3. **Guaranteed Client-Side Bootstrapping**:
   - Creating `src/client/init.client.luau` ensures that Rojo compiles `StarterPlayer.StarterPlayerScripts.Client` as a `LocalScript` which executes upon client spawn and requires `AnimalAnimationController`, satisfying the execution model established in `nasgor-km13`.

4. **Cache Invalidation Resolution**:
   - Adding `forceRebuild: boolean?` to `InitializeServerStorageTemplates(forceRebuild)` allows callers to pass `true`.
   - When `forceRebuild == true`, executing `existingFolder:Destroy()` purges the entire stale template tree and triggers a fresh construction of all 54 templates with updated properties.

5. **Tooling & Documentation Consistency**:
   - Updating `tools/build-gdd-pages.mjs` lines 282, 937, and 1093 aligns the public technical documentation and codebase HTML view with the client-authoritative architecture.

---

## 3. Caveats

- **Network Replication Latency**: In high-latency conditions, an animal's model might replicate before its child parts (`Torso`, `Humanoid`) are fully streamed. `AnimalAnimationController.Attach` already protects against this with a 5-second `WaitForChild` timeout and a non-blocking `task.spawn` call.
- **Physics Ownership**: `AnimalModelBuilder.CreateBlockyAnimal` sets `BasePart:SetNetworkOwner(nil)` to ensure physics are server-authoritative, while Motor6Ds are animated client-side. This combination prevents stuttering.
- **Rojo Compilation vs Direct Studio Edit**: If the developer does not use Rojo and works directly in Studio, the modules must be physically synchronized via Roblox Studio MCP (`execute_luau` with `datamodel_type: "Edit"`).

---

## 4. Conclusion

The architecture decoupling plan is fully drafted in:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_2\plan_architecture.md`

### Summary of Prescribed Actions:
1. **Relocate**: Move `src/shared/AnimalAnimationController.luau` -> `src/client/AnimalAnimationController.luau`.
2. **Bootstrap**: Create `src/client/init.client.luau` requiring `AnimalAnimationController`.
3. **Decouple Server**: Remove `AnimalAnimationController` requires and `.Attach()` calls from:
   - `src/server/AnimalGrowthAndMutationService.luau:122,137`
   - `src/server/EconomyAndShopService.luau:17,75`
4. **CollectionService Lifecycle**: Implement `Init()`, `Attach()`, `Detach()`, and `GetInstanceRemovedSignal` in `AnimalAnimationController.luau`.
5. **Template Invalidation**: Add `forceRebuild: boolean?` to `AnimalModelBuilder.InitializeServerStorageTemplates()` with explicit purge when `true`.
6. **Kinematic Fix**: Ensure Motor6D joint equations adhere to $C0 \times C1^{-1} = \text{part0.CFrame:ToObjectSpace(part1.CFrame)}$.
7. **Sync Tooling**: Update `tools/build-gdd-pages.mjs` lines 282, 937, 1093.

---

## 5. Verification Method

The implementing agent and reviewers can verify the corrected architecture using the following checks:

1. **Server Decoupling Static Verification**:
   Execute grep search across `src/server/`:
   ```bash
   rg "AnimalAnimationController" projects/peternakan-tycoon/src/server/
   ```
   *Expected Result*: Zero matches.

2. **Template Rebuild Verification (Roblox Studio MCP)**:
   Run via MCP `execute_luau` (`datamodel_type: "Edit"`):
   ```luau
   local ServerStorage = game:GetService("ServerStorage")
   local ReplicatedStorage = game:GetService("ReplicatedStorage")
   local AnimalModelBuilder = require(ReplicatedStorage.Common.AnimalModelBuilder)

   -- Trigger force rebuild
   AnimalModelBuilder.InitializeServerStorageTemplates(true)

   local templates = ServerStorage:FindFirstChild("AnimalTemplates")
   assert(templates, "AnimalTemplates folder missing")
   local count = 0
   for _, folder in ipairs(templates:GetChildren()) do
       local baby = folder:FindFirstChild("Baby_" .. folder.Name)
       local adult = folder:FindFirstChild("Adult_" .. folder.Name)
       local egg = folder:FindFirstChild("Egg_" .. folder.Name)
       assert(baby and adult and egg, "Missing sub-template in " .. folder.Name)
       count += 3
   end
   assert(count == 54, "Expected 54 templates, got " .. count)
   print("SUCCESS: 54 templates freshly rebuilt and verified!")
   ```

3. **Kinematic Motor6D Alignment Verification**:
   Verify for all species in Studio:
   ```luau
   -- For each Motor6D joint in template models:
   local displacement = (motor.Part0.CFrame:ToObjectSpace(motor.Part1.CFrame).Position - (motor.C0 * motor.C1:Inverse()).Position).Magnitude
   assert(displacement < 0.001, "Joint displacement exceeds threshold")
   ```

4. **Client Animation Attachment Playtest Verification**:
   In Play mode, spawn an animal on server (`EconomyAndShopService.BuyAnimal`). Check via client console that `CollectionService:GetInstanceAddedSignal("RanchAnimal")` triggers `AnimalAnimationController.Attach()` and the animal breathes and walks without any server-side heartbeat connections.
