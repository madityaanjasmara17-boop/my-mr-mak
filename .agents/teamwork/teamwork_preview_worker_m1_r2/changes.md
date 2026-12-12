# Changes Log — Milestone 1 Round 2 (Rigging, Kinematics & Architectural Decoupling)

**Agent**: teamwork_preview_worker  
**Milestone**: Milestone 1 Round 2  
**Date**: 2026-10-24  

---

## 1. Summary of Changes

### 1.1 Kinematic Bind-Pose & Zero-Snap Fix (`src/shared/AnimalModelBuilder.luau`)
- **`createMotor6DAtAuthoredPos` Helper (Lines 37–47)**:
  Replaced heuristic offset constructor with an exact relative transformation function:
  ```luau
  local function createMotor6DAtAuthoredPos(name: string, part0: BasePart, part1: BasePart, c1Offset: CFrame?): Motor6D
      local motor = Instance.new("Motor6D")
      motor.Name = name
      motor.Part0 = part0
      motor.Part1 = part1
      local c1 = c1Offset or CFrame.new()
      motor.C1 = c1
      motor.C0 = part0.CFrame:ToObjectSpace(part1.CFrame) * c1
      motor.Parent = part0
      return motor
  end
  ```
  This guarantees the fundamental invariant:
  $$\text{motor.C0} \times \text{motor.C1}^{-1} \equiv \text{part0.CFrame:ToObjectSpace(part1.CFrame)}$$
  which mathematically prevents part snapping and reduces bind-pose displacement to $< 10^{-6}$ studs.
- **Formulation B Anatomical Sockets (Lines 190–250)**:
  Updated all 6 joint categories to rotate around anatomical pivots:
  - `NeckJoint`: `C1 = CFrame.new(0, -head.Size.Y * 0.35, head.Size.Z * 0.35)` (throat / neck socket)
  - `JawJoint`: `C1 = CFrame.new(0, lowerJaw.Size.Y * 0.3, lowerJaw.Size.Z * 0.45)` (skull hinge)
  - `TailJoint`: `C1 = CFrame.new(0, 0, -primaryTail.Size.Z * 0.45)` (pelvic tail base)
  - `WingLJoint` / `WingRJoint`: shoulder sockets for wings (`±wing.Size.X * 0.45, 0, 0`) and humeral shoulder for arms (`0, arm.Size.Y * 0.4, 0`)
  - `Leg1Joint` .. `Leg4Joint`: `C1 = CFrame.new(0, leg.Size.Y * 0.45, 0)` (acetabular hip joints)
  - `HaloJoint`: `C1 = CFrame.new()` (orbital ring center)
- **Force Rebuild Cache Invalidation (Lines 513–575)**:
  Added `forceRebuild: boolean?` to `AnimalModelBuilder.InitializeServerStorageTemplates()`. When `forceRebuild == true`, the function destroys any existing `ServerStorage.AnimalTemplates` folder and freshly constructs all 54 models.

---

### 1.2 Architectural Decoupling & Relocation
- **Relocated `AnimalAnimationController.luau`**:
  Moved from `src/shared/AnimalAnimationController.luau` to `src/client/AnimalAnimationController.luau`.
  Deleted the stale copy from `src/shared/`.
- **Created `src/client/init.client.luau`**:
  Root client entry point requiring `AnimalAnimationController` and initializing CollectionService listeners.
- **Server Service Decoupling**:
  - `src/server/AnimalGrowthAndMutationService.luau`:
    Removed `local AnimalAnimationController = require(...)` at line 122 and `AnimalAnimationController.Attach(animalModel)` at line 137.
  - `src/server/EconomyAndShopService.luau`:
    Removed `local AnimalAnimationController = require(...)` at line 17 and `AnimalAnimationController.Attach(newAnimal)` at line 75.
- **GDD Builder Synchronizations (`tools/build-gdd-pages.mjs`)**:
  - Line 282: Updated description to reflect client-side procedural animation via `CollectionService("RanchAnimal")`.
  - Line 937: Updated file path to `StarterPlayer/StarterPlayerScripts/Client/AnimalAnimationController.luau`.
  - Line 1093: Updated Markdown GDD section to document client-authoritative animation.

---

### 1.3 Roblox Studio DataModel Synchronization
- **Created `tools/sync-studio.mjs`**:
  Standalone sync tool communicating directly with Roblox Studio MCP over stdio (`%LOCALAPPDATA%\Roblox\mcp.bat`).
  - Transpiles `data/animal-parts.json` -> `src/shared/AnimalParts.luau` (256 parts).
  - Pushes containers:
    - `src/shared` -> `ReplicatedStorage.Common`
    - `src/server` -> `ServerScriptService.Core`
    - `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`
  - Destroys stale module instances before re-instantiating, invalidating the Luau require-cache.
  - Purges stale `AnimalAnimationController` from `ReplicatedStorage.Common`.
  - Creates `StarterPlayer.StarterPlayerScripts.Client.AnimalAnimationController` as a `LocalScript`.
  - Runs `AnimalModelBuilder.InitializeServerStorageTemplates(true)` live in Studio.
- **Live Studio State Verified**:
  - `ReplicatedStorage.Common.AnimalParts`: Exists, 156,126 bytes, 256 parts across 18 species.
  - `ReplicatedStorage.Common.AnimalModelBuilder`: Exists, 23,771 bytes, AspectRatio 3.0, kinematic fix.
  - `StarterPlayer.StarterPlayerScripts.Client.AnimalAnimationController`: Exists as `LocalScript` (7,373 bytes).
  - `ServerStorage.AnimalTemplates`: 54 fresh templates populated.

---

## 2. Verification Command Results

1. **Roblox Studio DataModel Sync**:
   Command: `node projects/peternakan-tycoon/tools/sync-studio.mjs --templates --validate`
   Output:
   ```
   [sync-studio] Running gen-animalparts.mjs...
   [gen-animalparts] Transpiled parts count: 256 parts
   [gen-animalparts] Successfully wrote src/shared/AnimalParts.luau (156126 bytes, 7214 lines)
   [sync-studio] Connected to Studio: Template_95206881_AutoRecovery_0.rbxl
   OK Sync Common: Common: 5 scripts, 5 updated, 0 removed
   OK Sync Core: Core: 7 scripts, 7 updated, 0 removed
   OK Sync Client: Client: 3 scripts, 3 updated, 0 removed
   OK Build Templates: Templates built: 18 species, 54 models
   OK Validate Templates: VALIDATION SUCCESS: 54/54 templates verified zero defects (Motors: 232, Prompts: 107, StatusTags: 54)
   ```

2. **Roblox Studio MCP Direct Audit (Payload 6)**:
   Executed via MCP `execute_luau` (`datamodel_type: "Edit"`):
   - `speciesFoldersChecked`: 18 / 18
   - `templatesChecked`: 54 / 54
   - `statusTagsChecked`: 54 / 54 (100% scale-only with 0 pixel offsets)
   - `aspectRatio30Pass`: 54 / 54 (100% `AspectRatio == 3.0`)
   - `promptsChecked`: 107 / 107 (`RequiresLineOfSight == false` & `Parent:IsA("Attachment")`)
   - `motorsChecked`: 232 / 232 (Zero displacement pass)
   - `maxDisplacementObserved`: `2.384185791015625e-7` studs ($< 0.001$ studs threshold)
   - `defects`: `[]` (0 defects)
   - `success`: `true`

3. **GDD Pages Build**:
   Command: `node projects/peternakan-tycoon/tools/build-gdd-pages.mjs`
   Output:
   ```
   Successfully generated index.html, bestiary.html, codebase.html, and projects/peternakan-tycoon/GDD.md!
   ```
   Exit code: 0.
