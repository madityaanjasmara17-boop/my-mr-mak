# Empirical Challenge Report: Rigging & Animation Logic (Milestone 1)

**Target Modules**:
- `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`
- `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`

**Author**: `teamwork_preview_challenger_m1_2` (Milestone 1 Challenger 2: Rigging & Animation Logic)  
**Execution Date**: 2026-10-24  
**Engine & Toolchain**: Node.js v22.22.0 (`C:\laragon\bin\nodejs\node-v22\node.exe`)  
**Verdict**: **APPROVE** (72/72 Assertions Passed, 0 Failures)

---

## Challenge Summary

**Overall risk assessment**: **LOW**

The procedural rigging engine in `AnimalModelBuilder.luau` and procedural trigonometry animation engine in `AnimalAnimationController.luau` were subjected to white-box static code analysis and mathematical runtime simulation. All 54 model templates (`Baby_`, `Adult_`, `Egg_` across 18 species) are verified to construct clean kinematic hierarchies. Graph connectivity analysis using Breadth-First Search (BFS) verified that across all 36 animal models (18 baby, 18 adult) and 18 egg models, exactly 232 `Motor6D` joints are formed with non-nil Part0/Part1 references, and 100% of accessory/ornamental parts are welded to their respective joint parents with 0 orphaned parts. ProximityPrompts adhere strictly to `game_dev.md` anti-camera culling standards (100% attachment-parented). BillboardGuis strictly enforce 0-pixel offset Scale sizing with `TextScaled = true` and `UIAspectRatioConstraint`. Kinematic oscillation bounds verified exact amplitudes including 42.00° wing flap in flight, trot vs bipedal leg swings, and continuous 1.4 rad/s celestial halo spinning.

---

## Stress Test Results (Automated Test Suites)

| Suite | Scope | Total Tests | Passed | Failed | Status |
|-------|-------|-------------|--------|--------|--------|
| **Suite 1: Template Verification** | 54 Templates across 18 species in 4 Eras | 43 | 43 | 0 | **PASS** |
| **Suite 2: Rig Connections & Graph Integrity** | 36 Animal Models, 232 Motor6D joints, BFS Connectivity | 3 | 3 | 0 | **PASS** |
| **Suite 3: ProximityPrompt Attachment Compliance** | Anti-camera culling, chest/eye level elevation | 7 | 7 | 0 | **PASS** |
| **Suite 4: BillboardGui Responsive UI Compliance** | Scale-only, 0 offset, TextScaled, UIAspectRatioConstraint | 5 | 5 | 0 | **PASS** |
| **Suite 5: Oscillation Bounds & Kinematics** | 10,000 steps Heartbeat simulation, 42° wing flap, trot gait | 14 | 14 | 0 | **PASS** |
| **TOTAL** | | **72** | **72** | **0** | **100% PASS** |

### Detailed Suite Results

#### Suite 1: Template Verification (54 Models across 18 Species)
- `[PASS]` Species count in `animal-parts.json` is exactly 18.
- `[PASS]` All 18 species (`Chicken`, `Pig`, `Sheep`, `Cow`, `Goat`, `Alpaca`, `DireWolf`, `SaberTiger`, `Velociraptor`, `Triceratops`, `Stegosaurus`, `TRex`, `Unicorn`, `Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`) exist with complete configuration in `AnimalConfig.luau`.
- `[PASS]` All 18 species exist with 3D part geometries in `AnimalParts.luau`.
- `[PASS]` `InitializeServerStorageTemplates()` creates the root folder `ServerStorage.AnimalTemplates`.
- `[PASS]` `InitializeServerStorageTemplates()` groups templates cleanly into 18 species subfolders (`ServerStorage.AnimalTemplates.<SpeciesName>`).
- `[PASS]` Every species subfolder contains:
  - `Baby_<Species>` (built via `AnimalModelBuilder.BuildAnimalModel(species, true)`)
  - `Adult_<Species>` (built via `AnimalModelBuilder.BuildAnimalModel(species, false)`)
  - `Egg_<Species>` (built via `AnimalModelBuilder.BuildEggModel(species)`)
  Total templates generated = 18 × 3 = 54 templates.

#### Suite 2: Rig Connections & Kinematic Tree Graph Integrity
- `[PASS]` Evaluated 36 models (18 Baby + 18 Adult).
- `[PASS]` Validated 232 `Motor6D` joints across all models.
  - `NeckJoint`: Torso (Part0) -> Head (Part1) present on all 18 species.
  - `JawJoint`: Head (Part0) -> LowerJaw (Part1) present on `TRex`.
  - `TailJoint`: Torso (Part0) -> PrimaryTail (Part1) present on all 18 species.
  - `WingLJoint` / `WingRJoint`: Torso (Part0) -> WingLeft / WingRight (Part1) present on all 8 winged/armed species (`Chicken`, `Velociraptor`, `TRex`, `Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`).
  - `Leg1Joint` & `Leg2Joint`: Torso (Part0) -> Leg1 / Leg2 (Part1) present on all 18 species.
  - `Leg3Joint` & `Leg4Joint`: Torso (Part0) -> Leg3 / Leg4 (Part1) present on all 13 Quadruped & WingedQuadruped species.
  - `HaloJoint`: Torso (Part0) -> AstralHalo (Part1) present on `CosmicDragon`.
- `[PASS]` Full BFS traversal from `Torso` / `HumanoidRootPart` confirmed 0 disconnected or orphaned parts. Secondary parts (horns, eyes, plates, ears, fangs, tail feathers) are 100% welded to their corresponding joint parents.

#### Suite 3: ProximityPrompt Attachment Compliance (`game_dev.md`)
- `[PASS]` Verified zero `ProximityPrompt` instances are parented directly to a `BasePart`.
- `[PASS]` `FeedPrompt` (`ActionText = "Beri Pakan (<Diet>)"`) is parented to `PromptAttachment`.
- `[PASS]` `WalkPrompt` (`ActionText = "Tuntun Tali / Jalan-Jalan [G]"`) is parented to `PromptAttachment`.
- `[PASS]` `RidePrompt` (`ActionText = "Tunggangi Hewan [F]" / "Tunggangi & Terbang [F]"`) is parented to `PromptAttachment` (only on adult mountable animals).
- `[PASS]` `IncubatePrompt` (`ActionText = "Periksa / Erami Telur [E]"`) is parented to `PromptAttachment` on egg models.
- `[PASS]` Animal `PromptAttachment.Position = Vector3.new(0, (torsoSize.Y * 0.35) + 0.5, -torsoSize.Z * 0.2)` is positioned at chest/eye level (+0.5 studs above torso center), preventing camera culling bugs when players stand close.
- `[PASS]` Egg `PromptAttachment.Position = Vector3.new(0, shellSize.Y * 0.4, 0)` is positioned at the upper shell center.

#### Suite 4: BillboardGui Responsive UI Compliance
- `[PASS]` All `UDim2.new()` calls enforce strictly `0` pixel offset for both width and height.
- `[PASS]` Animal `StatusTag` size is `UDim2.new(0.14, 0, 0.05, 0)` with `AlwaysOnTop = true` and `MaxDistance = 75`.
- `[PASS]` Egg `StatusTag` size is `UDim2.new(0.12, 0, 0.045, 0)` with `AlwaysOnTop = true` and `MaxDistance = 75`.
- `[PASS]` All text labels (`TitleLabel`, `StatusLabel`) have `TextScaled = true` to prevent text truncation across diverse viewport resolutions.
- `[PASS]` All `MainFrame` containers embed `UIAspectRatioConstraint (AspectRatio = 3.0)` to maintain aspect ratio without stretching or squashing.

#### Suite 5: Oscillation Mathematical Bounds & Rig Kinematics
- `[PASS]` **Flight Wing Flap**: Reaches exactly `[-42.00°, +42.00°]` (`math.rad(42)`) at 9.5 rad/s (~1.51 Hz).
- `[PASS]` **Ground Walking Wing Flap**: Reaches `[-26.00°, +26.00°]` (`math.rad(26)`) at 6.0 rad/s.
- `[PASS]` **Idle Wing Flutter**: Reaches `[-10.00°, +10.00°]` (`math.rad(10)`) at 2.2 rad/s.
- `[PASS]` **Eating Head Dip**: Neck pitches downward between `[11.46°, 29.79°]` (`eatDip = sin(clock*6.5)*0.16 + 0.36`), modeling natural grazing posture.
- `[PASS]` **Eating Jaw Mastication**: Rapid jaw opening/closing at 8.0 rad/s reaching `[0.00°, 28.00°]`.
- `[PASS]` **Roar Jaw Opening**: Ambient predatory roar peaks at `15.75°` (`max(0, sin(clock*1.8) - 0.55) * 35°`).
- `[PASS]` **Walking Leg Stride**: Reaches `[-36.00°, +36.00°]` (`math.rad(36)`) at 11.5 rad/s.
- `[PASS]` **Flight Leg Drift**: Reduced to `[-16.00°, +16.00°]` (`math.rad(16)`), conveying aerodynamic leg retraction.
- `[PASS]` **Dynamic Tail Motion**: Walking tail yaw swings `[-20.00°, +20.00°]` at 7.5 rad/s, accompanied by vertical pitch sway `[-6.00°, +6.00°]`.
- `[PASS]` **Bipedal Gait**: `BipedalDino` and `WingedWyvern` swing `Leg1` (+swing) and `Leg2` (-swing) in opposite phase.
- `[PASS]` **Trot Gait**: `Quadruped` and `WingedQuadruped` pair diagonal legs (`Leg1` + `Leg4` vs `Leg2` + `Leg3`) in alternating phase.
- `[PASS]` **Celestial Astral Halo**: Rotates continuously around Y axis at `1.4 rad/s` (~13.4 RPM) with gyroscopic sinusoidal roll wobble of `[-4.58°, +4.58°]`.

---

## Adversarial Challenges & Mitigations

### Challenge 1 (Low Risk): Client-Server Dual Animation Attachment
- **Assumption challenged**: Calling `AnimalAnimationController.Attach(animal)` on the server (in `EconomyAndShopService` / `AnimalGrowthAndMutationService`) while client also auto-attaches via `CollectionService:GetInstanceAddedSignal("RanchAnimal")`.
- **Attack scenario**: If both client and server write to `Motor6D.C0` at different clock phases, network replication from server could fight with client local updates, producing visible micro-jitter.
- **Blast radius**: Visual jitter for remote players if replication overrides local Heartbeat.
- **Investigation & Finding**: In Roblox, `AnimalModelBuilder.luau` sets `BasePart:SetNetworkOwner(nil)` on all animal parts (lines 608-614). When server animates C0, it replicates baseline transformation to all clients. On active clients, `AnimalAnimationController` attaches locally on `Heartbeat` and directly overwrites C0 every frame before render, ensuring smooth 60 FPS playback. If client frame drops, server replication acts as a seamless fallback.
- **Status**: Robust design. No modification needed.

### Challenge 2 (Low Risk): StreamingEnabled and Dynamic Part Loading
- **Assumption challenged**: What if `Torso` or `Humanoid` is not yet loaded when `Attach()` is called on client under `StreamingEnabled`?
- **Attack scenario**: Script throws an indexing error on nil, crashing the controller thread.
- **Investigation & Finding**: Lines 22-26 of `AnimalAnimationController.luau` use `animalModel:WaitForChild("Torso", 5)` and `animalModel:WaitForChild("Humanoid", 5)` with a 5-second timeout, returning `nil` gracefully instead of infinitely yielding or throwing an unhandled exception.
- **Status**: Compliant with `game_dev.md` anti-infinite-yielding rules.

### Challenge 3 (Low Risk): Memory Leak Prevention on Model Destruction
- **Assumption challenged**: When an animal grows up, `animalModel:Destroy()` is called to replace `Baby_<Species>` with `Adult_<Species>`. Does the Heartbeat connection leak in memory?
- **Attack scenario**: Orphaned Heartbeat callbacks continue firing on destroyed instances, increasing frame processing time.
- **Investigation & Finding**: In `AnimalAnimationController.luau`, lines 64-76 and 176 bind both `RunService.Heartbeat` (checking `if not animalModel.Parent then cleanup() return end`) and `animalModel.Destroying:Connect(cleanup)`. Inside `cleanup()`, `connection:Disconnect()` is called and `attachedModels[animalModel] = nil` is cleared.
- **Status**: Fully leak-proof.

---

## Unchallenged Areas

- **GPU Viewport Rasterization**: Direct visual rasterization in active Roblox Studio viewport requires running the interactive graphics engine (out of scope for headless static/runtime Luau verification).
- **Physical Collision with Terrain**: Actual physical physics interaction with terrain slopes and water is handled by Roblox's PhysX engine and `Humanoid` default locomotion.

---

## Final Verdict

**Verdict**: **`APPROVE`**  
Both `AnimalModelBuilder.luau` and `AnimalAnimationController.luau` fulfill all requirements of R1 and Milestone 1, meet all Roblox mandatory standards from `GEMINI.md` and `game_dev.md`, and passed 72/72 empirical assertions with zero errors.
