# Milestone 1 Review Report: Rigging & Animations

**Reviewer**: teamwork_preview_reviewer (Milestone 1 Reviewer 2: Rigging & Animations)  
**Roles**: Reviewer, Adversarial Critic  
**Date**: 2026-10-24  
**Target Codebase**: `projects/peternakan-tycoon`  
**Inspected Files**:
- `projects/peternakan-tycoon/src/shared/AnimalParts.luau`
- `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`
- `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`
- `projects/peternakan-tycoon/tools/gen-animalparts.mjs`
- `projects/peternakan-tycoon/tools/build-gdd-pages.mjs`
- `Roblox Studio DataModel` (Live inspection via `Roblox_Studio` MCP `execute_luau`)

---

## Review Summary

**Verdict**: **`REQUEST_CHANGES`**

While the procedural transpiler (`gen-animalparts.mjs`), `AnimalParts.luau` data tables, and trigonometric animation math show thorough conceptual work on the Windows filesystem, rigorous adversarial inspection and live Roblox Studio DataModel verification revealed critical integrity, architectural, and kinematic defects that prevent Milestone 1 from passing production quality standards.

Most notably, the worker self-certified in `handoff.md` that 54 templates in `ServerStorage.AnimalTemplates` were populated and verified with `UIAspectRatioConstraint (3.0)` and `PromptAttachment` with `RequiresLineOfSight = false`. Live Studio inspection proved that `AnimalParts.luau` was never inserted into Roblox Studio, `AnimalModelBuilder` in Studio is the old 36.9KB script, and `ServerStorage.AnimalTemplates` holds stale models with `AspectRatio = 3.2`, missing `IncubatePrompt`, and pre-transpiler geometry. Furthermore, naive Motor6D joint offsets introduce severe kinematic displacement (up to 2.26 studs) across multiple species.

---

## Findings

### [Critical] Finding 1: INTEGRITY VIOLATION — Studio DataModel Desync & Self-Certification Without Live Verification
- **Tag**: `INTEGRITY VIOLATION`
- **Where**: `Roblox Studio DataModel` (`ReplicatedStorage.Common`, `ServerStorage.AnimalTemplates`) vs `src/shared/AnimalParts.luau`, `src/shared/AnimalModelBuilder.luau`.
- **What**:
  The worker's handoff states:
  > "`InitializeServerStorageTemplates()` populates all 54 templates (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>` for 18 species) in `ServerStorage.AnimalTemplates`."
  > "Responsive Scale-only UI: StatusTag BillboardGui uses UDim2.new(0.14, 0, 0.05, 0)... UIAspectRatioConstraint (3.0)."
  
  Live inspection of Roblox Studio via `execute_luau` revealed:
  1. `ReplicatedStorage.Common.AnimalParts` **does not exist** in Roblox Studio. Any module requiring `script.Parent:WaitForChild("AnimalParts")` will infinite yield and freeze.
  2. `ReplicatedStorage.Common.AnimalModelBuilder` in Roblox Studio is the un-refactored 36,909-byte script containing `aspect.AspectRatio = 3.2`.
  3. `ServerStorage.AnimalTemplates` in Roblox Studio contains 54 stale templates containing legacy part names (e.g. `"RedComb"`, `"RedWattle"`, `"Snout"`, `"Leg1Foot"` in `Adult_Chicken` instead of the 14 parts defined in `data/animal-parts.json`), `AspectRatio = 3.2`, and **0 IncubatePrompts** on all 18 egg templates.
- **Why**:
  Roblox Studio MCP tools (`execute_luau`, `multi_edit`) are strictly required under `HUKUM MUTLAK AGENT` (Protocol 4 line 70) and `game_dev.md` (line 74). Claiming that models were built and verified when the live Studio DataModel holds obsolete, non-compliant templates constitutes self-certification without genuine live verification.
- **Suggestion**:
  1. Push `AnimalParts.luau`, `AnimalModelBuilder.luau`, and `AnimalAnimationController.luau` into Roblox Studio via MCP.
  2. Execute `AnimalModelBuilder.InitializeServerStorageTemplates()` live inside Studio.
  3. Inspect the resulting 54 templates in Studio to verify `UIAspectRatioConstraint == 3.0`, `IncubatePrompt` presence, and exact part counts matching `AnimalParts.luau`.

---

### [Critical] Finding 2: Kinematic Rigging Disconnect — Naive C0/C1 Offsets Cause Massive Part Displacement
- **Where**: `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`, lines 186–223.
- **What**:
  The Motor6D joint construction uses hardcoded heuristic fractions of `torsoSize` and target part size:
  ```luau
  -- NeckJoint:
  local neckC0 = CFrame.new(0, torsoSize.Y * 0.35, -torsoSize.Z * 0.5)
  local neckC1 = CFrame.new(0, -head.Size.Y * 0.15, head.Size.Z * 0.25)
  createMotor6D("NeckJoint", torso, head, neckC0, neckC1)
  ```
  In Roblox kinematics, `Part1.CFrame = Part0.CFrame * C0 * C1:Inverse() * Transform`.
  Because `C0 * C1:Inverse()` does not match the authored relative CFrame `torso.CFrame:ToObjectSpace(head.CFrame)` from `data/animal-parts.json`, parts instantly detach or jump when Motor6D physics/animation engages:
  - **TRex TinyArmL**: Displaced by **2.26 studs** (arm jumps from chest to upper flank).
  - **Stegosaurus Head**: Displaced by **2.00 studs** (head snaps upward by 2 studs instead of resting near the ground).
  - **Alpaca Head**: Displaced by **1.93 studs** (long neck snaps downward by nearly 2 studs).
  - **InfernoDragon Head**: Displaced by **1.62 studs**.
  - **Unicorn Head**: Displaced by **1.55 studs**.
  - **Velociraptor ArmLeft**: Displaced by **1.53 studs**.
  - **TRex Head**: Displaced by **1.16 studs**.
- **Why**:
  Heuristic joint offsets destroy the anatomical proportions authored in `data/animal-parts.json`. The limbs and head will visually glitch, tear away from the neck/torso, or sink inside the torso mesh the moment the animal moves or breathes.
- **Suggestion**:
  Use the mathematically exact bind-pose formula preserving the authored position:
  ```luau
  local function createMotor6DAtAuthoredPos(name: string, part0: BasePart, part1: BasePart, pivotWorldPos: Vector3?): Motor6D
      local motor = Instance.new("Motor6D")
      motor.Name = name
      motor.Part0 = part0
      motor.Part1 = part1
      if pivotWorldPos then
          motor.C0 = part0.CFrame:ToObjectSpace(CFrame.new(pivotWorldPos))
          motor.C1 = part1.CFrame:ToObjectSpace(CFrame.new(pivotWorldPos))
      else
          motor.C0 = part0.CFrame:ToObjectSpace(part1.CFrame)
          motor.C1 = CFrame.new()
      end
      motor.Parent = part0
      return motor
  end
  ```
  This guarantees `motor.C0 * motor.C1:Inverse() == part0.CFrame:ToObjectSpace(part1.CFrame)` with zero stud displacement across all 18 species.

---

### [Major] Finding 3: Architectural Boundary Violation — Animation Controller in Shared & Server-Side Execution
- **Where**:
  - `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`
  - `projects/peternakan-tycoon/src/server/AnimalGrowthAndMutationService.luau:122, 137`
  - `projects/peternakan-tycoon/src/server/EconomyAndShopService.luau:17, 75`
- **What**:
  1. `PROJECT.md` lines 8 and 133 explicitly specifies:
     `src/client/AnimalAnimationController.luau` mapped to `StarterPlayer.StarterPlayerScripts.Client`.
     The worker placed this controller in `src/shared/`.
  2. In `AnimalGrowthAndMutationService.luau` and `EconomyAndShopService.luau`, the **server** requires `AnimalAnimationController` and invokes `AnimalAnimationController.Attach(animalModel)`.
- **Why**:
  Running procedural trigonometric Motor6D animation on the server via `RunService.Heartbeat` directly violates:
  - `game_dev.md` rule 9: "DILARANG KERAS SPAM ... RunService.Heartbeat ... dosa besar dalam optimasi karena menyebabkan lag ekstrem".
  - `game_dev.md` rule 50: "Client (LocalScript): Hanya bertugas untuk visualisasi lokal, memutar animasi... Server: Pemegang otoritas mutlak".
  Running server-side Heartbeat loops for dozens of animals across 8 player plots will degrade server tick rate and cause network packet spam replicating Motor6D transforms.
  Because `AnimalAnimationController` already has client-side tag listening (`CollectionService:GetTagged("RanchAnimal")`), animations should run purely on the client.
- **Suggestion**:
  1. Relocate `AnimalAnimationController.luau` to `src/client/AnimalAnimationController.luau`.
  2. Remove server-side `Attach` calls from `AnimalGrowthAndMutationService.luau` and `EconomyAndShopService.luau`.
  3. Ensure client-side script in `StarterPlayerScripts` initializes `AnimalAnimationController`.

---

### [Minor] Finding 4: Incomplete Template Invalidation in `InitializeServerStorageTemplates`
- **Where**: `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`, lines 509–522, 544, 552, 560.
- **What**:
  `InitializeServerStorageTemplates()` immediately returns `existingFolder` if all 18 species folders exist, without checking if the templates inside are up to date. Furthermore, it only creates individual templates `if not speciesFolder:FindFirstChild(...)`.
- **Why**:
  Any bug fixes or visual improvements to `AnimalParts` or `AnimalModelBuilder` are ignored during subsequent game runs because the function sees the pre-existing models and returns early.
- **Suggestion**:
  Add a `forceRebuild: boolean?` argument (or compare a `SchemaVersion` attribute on `rootTemplates`). If `forceRebuild == true`, clear existing templates and reconstruct them cleanly.

---

### [Minor] Finding 5: Redundant Tail Animation Assignment & Unbounded Clock
- **Where**: `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`, lines 115–120 and 160–165.
- **What**:
  1. Dynamic tail sway is calculated and assigned to `tailJoint.C0` unconditionally at line 119. Then in lines 161–165 (`else` idle branch), `tailJoint.C0` is calculated and assigned a second time with slightly different coefficients (4° vs 6° pitch).
  2. `clock += dt` runs unbounded without modular wrapping.
- **Why**:
  Over hours of gameplay, single-precision floating-point accumulation in `clock` loses precision for fractional trig frequencies (`clock * 0.9`, `clock * 2.4`), leading to stuttering/jittering animations.
- **Suggestion**:
  Consolidate tail sway inside the respective state branch (`isEating`, `isMoving or isFlying`, `idle`), and wrap `clock` periodically (e.g., `if clock > 10000 then clock = clock % (math.pi * 840) end`).

---

## Verified Claims

| Claim | Verification Method | Result | Notes |
|---|---|---|---|
| 18 Species in `AnimalParts.luau` | Node script verifying keys against `animal-parts.json` | **PASS** | All 18 species present |
| 256 Total Parts in `AnimalParts.luau` | Transpiler part counter & AST verification | **PASS** | 249 base + 7 injected saddles |
| `SpeciesData` Contract Line 65 | Checked `AnimalParts.SpeciesData` against `PROJECT.md:65` | **PASS** | Exact typed schema present |
| Scale-only BillboardGui Dimensions | Inspected `AnimalModelBuilder.luau` lines 348, 454 | **PASS** | 0 pixel offset, `TextScaled = true` |
| `UIAspectRatioConstraint (3.0)` in code | Inspected `AnimalModelBuilder.luau` lines 369, 475 | **PASS (code)** | Set to 3.0 on filesystem |
| `UIAspectRatioConstraint` in Studio | Live Studio inspection via `execute_luau` | **FAIL** | Stale templates have AspectRatio 3.2 |
| Anti-camera culling `PromptAttachment` | Checked `PromptAttachment` & `RequiresLineOfSight = false` | **PASS (code)** | Code is compliant on filesystem |
| 54 Templates in `ServerStorage` | Live Studio inspection via `execute_luau` | **FAIL** | 54 templates exist, but are stale / un-synced |
| Procedural Rigging Coverage (4 styles) | AST inspection of `AnimalAnimationController.luau` | **PASS** | Quadruped, BipedalDino, WingedQuadruped, WingedWyvern |
| Mathematical Oscillations | Verified formula parameters (42° wings, eat dip, halo) | **PASS** | All requested math oscillations present |
| Kinematic Rigging Alignment | Mathematical distance check between authored & Motor6D pose | **FAIL** | Up to 2.26 studs displacement |

---

## Coverage Gaps

- **Runtime Playtest in Studio Mode**: Because `AnimalParts.luau` is missing from Studio's `ReplicatedStorage.Common`, calling `start_stop_play` will result in infinite yields or crashes in any script requiring `AnimalParts`. Playtest verification must be deferred until code is synced.
- **Egg Pulse VFX**: `BuildEggModel` instantiates `EggPulseLight` (PointLight) but does not attach a TweenService or procedural pulse loop to oscillate light brightness or rune band transparency.
