# Specification: Procedural Animal Models & Real-Time Motor6D Animation Engine
**Project**: Ranch Masters — From Farmstead to Dino & Dragon Sanctuary  
**Target Modules**: `src/shared/AnimalModelBuilder.luau`, `src/client/AnimalAnimationController.luau`, and `src/shared/AnimalParts.luau`  
**Author**: teamwork_preview_spec_miner (M1 Spec Miner: Model Builder & Animations)  
**Date**: 2026-10-24  
**Status**: Authoritative Technical Specification  

---

## 1. Executive Summary & System Overview

Roblox *Ranch Masters* requires 54 distinct animal and egg templates (18 species × 3 variants: `Baby_<Species>`, `Adult_<Species>`, and `Egg_<Species>`) stored inside `ServerStorage.AnimalTemplates`. All models must be procedurally assembled via Luau scripts from granular block parts adhering strictly to `data/animal-parts.json` (Separation of Parts), without relying on external 3D mesh assets.

Key architectural imperatives:
1. **Dynamic Data-Driven Construction**: Rather than hundreds of lines of fragile procedural `if/else` checks, `AnimalModelBuilder.BuildAnimalModel(speciesName, isBaby)` must systematically consume `AnimalParts.luau` (transpiled from `animal-parts.json`) to instantiate parts, weld sub-ornaments, and rig moveable limbs to the root `Torso` via `Motor6D` joints.
2. **Anti-Camera Culling ProximityPrompts**: Conforming to `game_dev.md`, all interactive prompts (`FeedPrompt`, `WalkPrompt`, `RidePrompt`, `IncubatePrompt`) are strictly parented to a dedicated `Attachment` (`PromptAttachment`) placed at character chest/eye height rather than inside large part centers, preventing prompts from being culled when players stand close to large Dinosaurs or Dragons.
3. **Responsive Scale-Only UI (`StatusTag`)**: Conforming to `game_dev.md` Core Protocol 4 and UI rules, the animal overhead `BillboardGui` (`StatusTag`) and all child labels must use `UDim2` Scale-only sizing/positioning (`0` pixel offset), `TextScaled = true`, and `UIAspectRatioConstraint`.
4. **4 Rig Procedural Animation Engine**: `AnimalAnimationController.luau` executes trigonometric `Motor6D` joint transformations across 4 rig architectures (`Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`), driving idle breathing, diagonal/bipedal gait, eating head dips, jaw movement, 42° wing flapping, and rotating astral halos.

---

## 2. Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| 1 | Model Building | `AnimalParts.luau` Consumption | Transpiled bestiary part tables supplying 18 species geometry, groups, colors, and materials. | `speciesName: string` | `SpeciesPartsData` table | Fallback to `AnimalConfig.Species[speciesName]` if missing. | `PROJECT.md`, `animal-parts.json` |
| 2 | Model Building | `BuildAnimalModel` | Constructs complete blocky animal model with Motor6D rig, Humanoid, attributes, prompts, and name tag. | `speciesName: string, isBaby: boolean` | `Model` (`Baby_<Species>` or `Adult_<Species>`) | Throws descriptive error if species is unknown. | `PROJECT.md`, `AnimalModelBuilder.luau` |
| 3 | Model Building | `BuildEggModel` | Constructs egg model with scaling shell, Neon rune band, point light, and `IncubatePrompt`. | `speciesName: string` | `Model` (`Egg_<Species>`) | Falls back to Velociraptor template. | `ORIGINAL_REQUEST.md`, `AnimalModelBuilder.luau` |
| 4 | Storage Persistence | `InitializeServerStorageTemplates` | Idempotently populates 18 folders and 54 model templates inside `ServerStorage.AnimalTemplates`. | none | `Folder` (`ServerStorage.AnimalTemplates`) | Checks existing folder to avoid duplicate cloning. | `PROJECT.md`, `AnimalModelBuilder.luau` |
| 5 | Model Spawning | `CreateBlockyAnimal` | Clones template from `ServerStorage`, applies CFrame pivot, owner UserId, and server network ownership. | `params: CreateAnimalParams` | `Model` | Builds fallback on-the-fly if template missing. | `AnimalModelBuilder.luau` |
| 6 | Interactive UX | Attachment-Parented Prompts | Anti-camera culling interactive prompts parented to `PromptAttachment` at chest/eye level. | `torso: BasePart, config: AnimalData` | `Attachment` containing `ProximityPrompt`s | `RequiresLineOfSight = false` prevents clipping loss. | `game_dev.md`, `AnimalModelBuilder.luau` |
| 7 | UI Compliance | Scale-Only `BillboardGui` | Overhead name and status tag with `TextScaled = true` and `UIAspectRatioConstraint`. | `torso: BasePart, config: AnimalData` | `BillboardGui` (`StatusTag`) | Prevents squashed UI on mobile/tablet viewports. | `game_dev.md`, `AnimalModelBuilder.luau` |
| 8 | Procedural Animation | `AnimalAnimationController.Attach` | Heartbeat-driven procedural Motor6D animator for 4 rig architectures. | `animalModel: Model` | `RBXScriptConnection` | Auto-disconnects on `animalModel.Destroying`. | `AnimalAnimationController.luau` |
| 9 | Rig Architecture | `Quadruped` Trot Rig | 4-leg diagonal gait (`Leg1`/`Leg4` vs `Leg2`/`Leg3`), neck bob, tail yaw/pitch. | `dt: number, humanoid.MoveDirection` | `Motor6D.C0` updates | Gracefully ignores missing non-essential limbs. | `AnimalAnimationController.luau` |
| 10 | Rig Architecture | `BipedalDino` Striding Rig | 2-leg alternating stride, forward balance, arm twitch/flutter, jaw gaping. | `dt: number, humanoid.MoveDirection` | `Motor6D.C0` updates | Clamps jaw angle to positive range. | `AnimalAnimationController.luau` |
| 11 | Rig Architecture | `WingedQuadruped` Rig | 4-leg gait, 42° wing flapping, and rotating astral halo (`CosmicDragon`). | `dt: number, isFlying: boolean` | `Motor6D.C0` updates | Preserves initial joint rest transform `initC0`. | `AnimalAnimationController.luau` |
| 12 | Rig Architecture | `WingedWyvern` Rig | 2 hind legs + massive 42° wing flapping + neck banking. | `dt: number, isFlying: boolean` | `Motor6D.C0` updates | Smooth transitions between moving & flying. | `AnimalAnimationController.luau` |
| 13 | Animation Behavior | Idle Respiration | Gentle sinusoidal breathing pitch on `NeckJoint` (0.045 rad) + look yaw (0.06 rad). | `dt: number` | `neckJoint.C0` oscillation | Stays centered around rest C0. | `AnimalAnimationController.luau` |
| 14 | Animation Behavior | Eating Head Dip & Chew | Lower neck dip (0.36-0.52 rad) + rapid 28° jaw chewing when `IsEating == true`. | `IsEating` model attribute | `neckJoint.C0` & `jawJoint.C0` | Automatically recovers when `IsEating` is false. | `AnimalAnimationController.luau` |
| 15 | Animation Behavior | 42° Flight Wing Flap | Sinusoidal wing flap with `flapAmp = math.rad(42)` and `flapFreq = 9.5 rad/s`. | `IsFlying` model attribute | `wingLJoint.C0` & `wingRJoint.C0` | Flap amp scales smoothly across idle/move/fly. | `ORIGINAL_REQUEST.md`, `AnimalAnimationController.luau` |
| 16 | Animation Behavior | Astral Halo Rotation | Continuous 360° yaw spin (1.4 rad/s) with 0.08 rad axial wobble. | `dt: number` | `haloJoint.C0` update | Safely skips if animal has no `HaloJoint`. | `AnimalAnimationController.luau` |

---

## 3. Edge Cases Discovered

| # | Feature | Input | Observed / Specified Behavior |
|---|---------|-------|-------------------------------|
| 1 | Chicken Model Rig | `speciesName = "Chicken", rig = "BipedalDino"` | Only 2 legs (`Leg1`, `Leg2`); no `Leg3` or `Leg4`. Wings are `WingLeft`/`WingRight` rather than arms. Tail is `TailFan`. `mountable = false`, so no `SaddleSeat` is created. Smallest scale (0.65). |
| 2 | T-Rex Model Rig | `speciesName = "TRex", rig = "BipedalDino"` | Bipedal predator with `LowerJaw` in `jaw` group (`JawJoint` attached to `Head`). Arms are `TinyArmL`/`TinyArmR`. Massive torso height (4.35 studs). Requires `PromptAttachment` offset to chest level so player can interact without clipping into torso center. |
| 3 | Cosmic Dragon Model Rig | `speciesName = "CosmicDragon", rig = "WingedQuadruped"` | Features `AstralHalo` above torso. `AstralHalo` must be rigged with a `Motor6D` named `HaloJoint` attached to `Torso` (NOT welded), enabling continuous 360° rotation. Has `StarCore` on torso with `Neon` material. |
| 4 | Stegosaurus Plates | `speciesName = "Stegosaurus", rig = "Quadruped"` | Features 4 backplates (`Plate1`..`Plate4`) alternating on torso, and 2 tail spikes (`TailSpikeL`, `TailSpikeR`) on tail. Plates are welded to `Torso`; tail spikes are welded to `Tail` so they sway with the tail joint. |
| 5 | Phoenix Tail Feathers | `speciesName = "Phoenix", rig = "WingedWyvern"` | Tail group contains 3 ribbon feathers: `TailRibbonC` (center), `TailRibbonL`, and `TailRibbonR`. `TailJoint` connects `Torso` to `TailRibbonC`; left and right ribbons are welded to `TailRibbonC`. |
| 6 | Baby Scaling | `isBaby = true` | All part dimensions and relative positions scale by `0.52 * ScaleMultiplier`. `SaddleSeat` is completely omitted. Name tag shows baby emoji `👶` and status text indicates growth percentage. |
| 7 | Mountable Species | `config.IsMountable == true and not isBaby` | Instantiates `VehicleSeat` named `SaddleSeat` positioned on top of `Torso` (`(torsoSize.Y * 0.5) + 0.18`), welded to `Torso`. Adds `RidePrompt` to `PromptAttachment`. 17 of 18 species are mountable (all except Chicken). |
| 8 | Flying Species | `config.CanFly == true and not isBaby` | 5 species (`Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`). `RidePrompt` action text specifies `"Tunggangi & Terbang [F]"`. Animation controller activates 42° wing flapping and leg tuck when `IsFlying == true`. |
| 9 | Egg Model Creation | `BuildEggModel(speciesName)` | Creates `EggShell` with size scaled to species. Adds `RuneBand` (Neon) with `AccentColor`. Adds `PointLight` and `IncubatePrompt` in `PromptAttachment` at egg midpoint. Works for all 18 species (including Era 1 farm animals for hatching consistency). |
| 10 | Large Dinosaur ProximityPrompt Culling | Huge torso bounding boxes (T-Rex, Triceratops, Dragons) | Placing `ProximityPrompt` directly inside `Torso` causes Roblox camera frustum culling when the player is close to the head/feet. Placing the prompt inside `PromptAttachment` at chest level (Y = 2.5–5.0 studs) with `RequiresLineOfSight = false` guarantees prompt visibility. |
| 11 | Screen Resizing / Mobile UI | Viewport aspect ratio change | BillboardGui using pixel offsets can clip or distort text on mobile screens. Using Scale-only `UDim2` with `TextScaled = true` and `UIAspectRatioConstraint (3.0)` ensures identical proportions across all devices. |
| 12 | Network Ownership on Spawn | `CreateBlockyAnimal` | Server sets `part:SetNetworkOwner(nil)` on all `BasePart`s inside a `pcall`. Prevents physics ownership stutter between client and server when animals roam or are leashed. |

---

## 4. Specification 1: `AnimalParts.luau` Contract & Data Architecture

### 4.1 Transpilation from `data/animal-parts.json`
The code generation tool `tools/gen-animalparts.mjs` transpiles `data/animal-parts.json` into `src/shared/AnimalParts.luau`.

```lua
--!strict
-- src/shared/AnimalParts.luau
-- Transpiled automatically by tools/gen-animalparts.mjs from data/animal-parts.json
-- DO NOT EDIT DIRECTLY

local AnimalParts = {}

export type PartSpec = {
	Name: string,
	Group: "root" | "head" | "jaw" | "tail" | "wingL" | "wingR" | "leg1" | "leg2" | "leg3" | "leg4" | "halo",
	Size: Vector3,
	Pos: Vector3,
	Rot: Vector3?, -- Degrees (rx, ry, rz)
	Color: Color3,
	Material: Enum.Material?,
	Highlight: boolean?,
}

export type SpeciesPartsData = {
	Id: string,
	Name: string,
	Alias: string,
	Era: string,
	Tier: number,
	RankReq: number,
	BuyMethod: string,
	Diet: string,
	Rig: "Quadruped" | "BipedalDino" | "WingedQuadruped" | "WingedWyvern",
	Motion: string,
	BuyPrice: number,
	SellPrice: number,
	GrowthSec: number,
	IncubationSec: number,
	FeedCount: number,
	WeightKg: number,
	Byproduct: string,
	Mountable: boolean,
	Flyable: boolean,
	RideSpeed: number,
	Parts: { PartSpec },
}

AnimalParts.SpeciesData = {} :: { [string]: SpeciesPartsData }

-- Populated with all 18 species: Chicken, Pig, Sheep, Cow, Goat, Alpaca, DireWolf,
-- SaberTiger, Velociraptor, Triceratops, Stegosaurus, TRex, Unicorn, Griffin,
-- Phoenix, IceWyvern, InfernoDragon, CosmicDragon.

return AnimalParts
```

### 4.2 Group Hierarchy & Primary Parts
Every part in `animal-parts.json` belongs to a defined functional group. For each group, one part serves as the **Primary Part** (connected to `Torso` via `Motor6D`), while all other parts in that group are secondary ornaments (connected to the primary part via `WeldConstraint`):

| Group | Primary Part Identifier | Motor6D Joint Name | Parent Bone | Secondary Parts (Welded to Primary Part) |
|---|---|---|---|---|
| `root` | `Torso` | N/A (Root Body) | `HumanoidRootPart` | `Belly`, `WoolCoat`, `SpotPatch1/2`, `Udder`, `RoyalRug`, `Mane`, `Stripe1/2/3`, `Plate1..4`, `EagleChest`, `SolarBreast`, `FrostCore`, `MagmaChest`, `StarCore` |
| `head` | `Head` | `NeckJoint` | `Torso` | `Neck`, `Snout`, `Beak`, `Comb`, `Wattle`, `WoolCrown`, `EarLeft/Right`, `HornLeft/Right`, `EyeLeft/Right`, `Bell`, `Beard`, `SaberFangLeft/Right`, `FeatherCrest`, `ShieldFrill`, `BrowHornLeft/Right`, `NoseHorn`, `TeethRow`, `RainbowMane`, `SpiralHorn`, `SolarCrest`, `IceHornL/R`, `CrownHornL/R`, `AstralHornL/R` |
| `jaw` | `LowerJaw` | `JawJoint` | `Head` | Teeth, jaw armor |
| `tail` | `Tail` or `TailBase` or `TailFan` or `TailRibbonC` | `TailJoint` | `Torso` | `TailTip`, `TailTipFeather`, `TailSpikeL/R`, `TailFlame`, `TailNebula`, `TailSpear`, `TailRibbonL/R`, `TailTipFlare` |
| `wingL` | `WingLeft` or `WingLeftUpper` or `ArmLeft` or `TinyArmL` | `WingLJoint` | `Torso` | Wing feathers, wing claws |
| `wingR` | `WingRight` or `WingRightUpper` or `ArmRight` or `TinyArmR` | `WingRJoint` | `Torso` | Wing feathers, wing claws |
| `leg1` | `Leg1` (Left Front / Left Biped) | `Leg1Joint` | `Torso` | `Foot1`, `SickleClaw1`, `Hoof1` |
| `leg2` | `Leg2` (Right Front / Right Biped) | `Leg2Joint` | `Torso` | `Foot2`, `SickleClaw2`, `Hoof2` |
| `leg3` | `Leg3` (Left Rear Quadruped) | `Leg3Joint` | `Torso` | `Hoof3`, rear claws |
| `leg4` | `Leg4` (Right Rear Quadruped) | `Leg4Joint` | `Torso` | `Hoof4`, rear claws |
| `halo` | `AstralHalo` | `HaloJoint` | `Torso` | Halo gems/runes |

---

## 5. Specification 2: `AnimalModelBuilder.luau` Complete System Logic

### 5.1 `BuildAnimalModel(speciesName: string, isBaby: boolean): Model`
The exact algorithm for procedural model instantiation:

1. **Config & Scaling**:
   - Query `speciesData = AnimalParts.SpeciesData[speciesName]` and `config = AnimalConfig.Species[speciesName]`.
   - Compute `scale = if isBaby then (config.ScaleMultiplier * 0.52) else config.ScaleMultiplier`.
   - Create `Model` named `(if isBaby then "Baby_" else "Adult_") .. speciesName`.
   - Set standard attributes: `Species`, `Era`, `Tier`, `RigStyle`, `IsBaby`, `GrowthProgress` (`0` or `100`), `Hunger` (`100`), `Happiness` (`100`), `Mutation` (`"None"`), `Scale` (`scale`), `IsWild`, `IsMountable` (`config.IsMountable and not isBaby`), `CanFly` (`config.CanFly and not isBaby`).

2. **Locate Torso Spec**:
   - Find the part with `Name == "Torso"` in `speciesData.Parts`.
   - Its original pos is `torsoOriginPos = torsoSpec.Pos`.
   - Calculate world torso height: `torsoWorldY = (torsoSpec.Size.Y * 0.5 + (torsoSpec.Pos.Y - torsoSpec.Size.Y * 0.5)) * scale`.
   - Instantiate `Torso` Part:
     - `Size = torsoSpec.Size * scale`
     - `Position = Vector3.new(0, torsoWorldY, 0)`
     - `Color = torsoSpec.Color`
     - `Material = torsoSpec.Material or Enum.Material.SmoothPlastic`
     - `CanCollide = true`
     - `CastShadow = true`
     - Parent to `model`, assign `model.PrimaryPart = torso`.

3. **Instantiate Humanoid & HumanoidRootPart**:
   - Instantiate `HumanoidRootPart`: invisible (`Transparency = 1`), `CanCollide = false`, `Size = torso.Size`, `CFrame = torso.CFrame`, parent to `model`.
   - Weld `HumanoidRootPart` to `Torso` via `WeldConstraint`.
   - Instantiate `Humanoid`: `MaxHealth = 100`, `Health = 100`, `WalkSpeed = if isBaby then 11 else math.max(14, config.RideSpeed or 16)`, `DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None`.

4. **Instantiate All Other Parts**:
   - For every `partSpec` in `speciesData.Parts` where `partSpec.Name ~= "Torso"`:
     - If `partSpec.Name == "SaddleSeat"`: skip here (handled in Step 7).
     - Calculate relative model offset: `relOffset = (partSpec.Pos - torsoOriginPos) * scale`.
     - Calculate part rotation: `rotCFrame = if partSpec.Rot then CFrame.Angles(math.rad(partSpec.Rot.X), math.rad(partSpec.Rot.Y), math.rad(partSpec.Rot.Z)) else CFrame.new()`.
     - Instantiate `Part`:
       - `Name = partSpec.Name`
       - `Size = partSpec.Size * scale`
       - `CFrame = torso.CFrame * CFrame.new(relOffset) * rotCFrame`
       - `Color = partSpec.Color`
       - `Material = partSpec.Material or Enum.Material.SmoothPlastic`
       - `CanCollide = false`
       - `CastShadow = true`
       - Parent to `model`.

5. **Rig Moveable Limbs via Motor6D**:
   Connect the identified primary part of each group to `Torso` (or `Head` for `LowerJaw`):
   
   - **`NeckJoint`** (`Torso` -> `Head`):
     - `c0 = CFrame.new(0, torso.Size.Y * 0.35, -torso.Size.Z * 0.5)`
     - `c1 = CFrame.new(0, -head.Size.Y * 0.15, head.Size.Z * 0.25)`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = torso`.
   
   - **`JawJoint`** (`Head` -> `LowerJaw`, if jaw exists):
     - `c0 = CFrame.new(0, -head.Size.Y * 0.42, -head.Size.Z * 0.15)`
     - `c1 = CFrame.new(0, 0, lowerJaw.Size.Z * 0.35)`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = head`.
   
   - **`TailJoint`** (`Torso` -> primary tail part):
     - `c0 = CFrame.new(0, torso.Size.Y * 0.1, torso.Size.Z * 0.5)`
     - `c1 = CFrame.new(0, 0, -primaryTail.Size.Z * 0.45) * CFrame.Angles(math.rad(-14), 0, 0)`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = torso`.
   
   - **`WingLJoint`** (`Torso` -> left wing/arm):
     - `c0 = CFrame.new(-torso.Size.X * 0.48, torso.Size.Y * 0.38, -torso.Size.Z * 0.1)`
     - `c1 = CFrame.new(leftWing.Size.X * 0.45, 0, 0)`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = torso`.
   
   - **`WingRJoint`** (`Torso` -> right wing/arm):
     - `c0 = CFrame.new(torso.Size.X * 0.48, torso.Size.Y * 0.38, -torso.Size.Z * 0.1)`
     - `c1 = CFrame.new(-rightWing.Size.X * 0.45, 0, 0)`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = torso`.
   
   - **`Leg1Joint`..`Leg4Joint`** (`Torso` -> `Leg1`..`Leg4`):
     - For each leg, compute hip attachment point on `torso`:
       `local hipRel = (leg.Position - torso.Position) + Vector3.new(0, leg.Size.Y * 0.45, 0)`
     - `c0 = CFrame.new(hipRel)`
     - `c1 = CFrame.new(0, leg.Size.Y * 0.45, 0)`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = torso`.
   
   - **`HaloJoint`** (`Torso` -> `AstralHalo`, if halo exists):
     - `c0 = CFrame.new(0, torso.Size.Y * 0.95, 0)`
     - `c1 = CFrame.new()`
     - `motor.C0 = c0; motor.C1 = c1; motor.Parent = torso`.

6. **Weld Secondary Ornaments via WeldConstraint**:
   - All secondary parts in `root` -> welded to `Torso`.
   - All secondary parts in `head` -> welded to `Head`.
   - All secondary parts in `tail` -> welded to primary tail part.
   - All secondary parts in `leg1`..`leg4` -> welded to respective `Leg1`..`Leg4`.
   - All secondary parts in `wingL` / `wingR` -> welded to respective wing part.

7. **Instantiate SaddleSeat (Mountable Adults Only)**:
   - If `config.IsMountable and not isBaby`:
     - Instantiate `VehicleSeat` named `"SaddleSeat"`.
     - `Size = Vector3.new(1.75, 0.35, 1.75) * math.min(scale, 1.6)`.
     - `Color = Color3.fromRGB(85, 50, 30)`, `Material = Enum.Material.Fabric`.
     - `MaxSpeed = config.RideSpeed or 22`, `Torque = 18000`, `TurnSpeed = 3.2`.
     - `Position = torso.Position + Vector3.new(0, (torso.Size.Y * 0.5) + 0.18, 0.1 * scale)`.
     - Parent to `model`, weld to `Torso` via `WeldConstraint`.

8. **Instantiate Anti-Camera Culling ProximityPrompts**:
   - Create `Attachment` named `"PromptAttachment"`.
   - Set position to chest/eye level on the forward flank:
     `promptAttachment.Position = Vector3.new(0, (torso.Size.Y * 0.35) + 0.5, -torso.Size.Z * 0.2)`
   - Parent `PromptAttachment` to `Torso`.
   - Add `FeedPrompt`:
     - `ActionText = "Beri Pakan (" .. config.Diet .. ")"`
     - `ObjectText = config.DisplayName`
     - `KeyboardKeyCode = Enum.KeyCode.E`
     - `HoldDuration = 0.15`
     - `MaxActivationDistance = 14`
     - `RequiresLineOfSight = false`
     - Parent to `PromptAttachment`.
   - Add `WalkPrompt`:
     - `ActionText = "Tuntun Tali / Jalan-Jalan [G]"`
     - `ObjectText = config.DisplayName`
     - `KeyboardKeyCode = Enum.KeyCode.G`
     - `HoldDuration = 0.1`
     - `MaxActivationDistance = 14`
     - `RequiresLineOfSight = false`
     - Parent to `PromptAttachment`.
   - If `config.IsMountable and not isBaby`, add `RidePrompt`:
     - `ActionText = if config.CanFly then "Tunggangi & Terbang [F]" else "Tunggangi Hewan [F]"`
     - `ObjectText = config.DisplayName`
     - `KeyboardKeyCode = Enum.KeyCode.F`
     - `HoldDuration = 0.1`
     - `MaxActivationDistance = 14`
     - `RequiresLineOfSight = false`
     - Parent to `PromptAttachment`.

9. **Instantiate Scale-Only `BillboardGui` (`StatusTag`)**:
   - Instantiate `BillboardGui` named `"StatusTag"`:
     - `Size = UDim2.new(0.14, 0, 0.05, 0)` (Scale-only, 0 pixel offset!)
     - `StudsOffset = Vector3.new(0, (torso.Size.Y * 1.3) + (head.Size.Y * 0.9), 0)`
     - `AlwaysOnTop = true`
     - `MaxDistance = 75`
     - `Adornee = torso`
     - Parent to `torso`.
   - Inside `StatusTag`, instantiate `Frame` named `"MainFrame"`:
     - `Size = UDim2.new(1, 0, 1, 0)`
     - `Position = UDim2.new(0, 0, 0, 0)`
     - `BackgroundColor3 = Color3.fromRGB(16, 18, 28)`
     - `BackgroundTransparency = 0.25`
     - `BorderSizePixel = 0`
   - Add `UICorner`: `CornerRadius = UDim.new(0.2, 0)`.
   - Add `UIAspectRatioConstraint`: `AspectRatio = 3.0`.
   - Add `TextLabel` named `"TitleLabel"`:
     - `Size = UDim2.new(0.92, 0, 0.46, 0)`
     - `Position = UDim2.new(0.04, 0, 0.05, 0)`
     - `BackgroundTransparency = 1`
     - `Font = Enum.Font.FredokaOne`
     - `TextScaled = true`
     - Text = `(if isBaby then "👶 " elseif config.Era == "MythicDragon" then "🐉 " elseif config.Era == "Jurassic" then "🦖 " else "👑 ") .. config.DisplayName`
   - Add `TextLabel` named `"StatusLabel"`:
     - `Size = UDim2.new(0.92, 0, 0.42, 0)`
     - `Position = UDim2.new(0.04, 0, 0.52, 0)`
     - `BackgroundTransparency = 1`
     - `Font = Enum.Font.SourceSansBold`
     - `TextColor3 = Color3.fromRGB(110, 255, 135)`
     - `TextScaled = true`
     - Text = `if isBaby then "Tumbuh: 0% | Kenyang: 100%" else "Dewasa (Siap Panen / Jual / Tunggang)"`

---

### 5.2 `BuildEggModel(speciesName: string): Model`
Specification for all 18 species eggs:

1. **Egg Model Structure**:
   - Name: `"Egg_" .. speciesName`
   - Attributes:
     - `Species = speciesName`
     - `Era = config.Era`
     - `IncubationProgress = 0`
     - `IncubationDuration = config.IncubationDuration`
     - `IsIncubating = false`
     - `EggState = "ReadyToIncubate"`

2. **Egg Shell**:
   - `shellScale = math.clamp(config.ScaleMultiplier * 0.7, 0.8, 1.8)`
   - `shellSize = Vector3.new(1.8, 2.4, 1.8) * shellScale`
   - Instantiate `EggShell` Part:
     - `Size = shellSize`
     - `Position = Vector3.new(0, shellSize.Y * 0.5, 0)`
     - `Color = config.PrimaryColor`
     - `Material = Enum.Material.SmoothPlastic`
     - `CanCollide = true`
     - `PrimaryPart = eggShell`

3. **Pulsing Neon RuneBand**:
   - `band = createBlock("RuneBand", shellSize * Vector3.new(1.06, 0.35, 1.06), config.AccentColor, Enum.Material.Neon, false)`
   - Welded to `EggShell` with `WeldConstraint`.

4. **Pulsing Light Source**:
   - Instantiate `PointLight` parented to `EggShell`:
     - `Name = "EggPulseLight"`
     - `Color = config.AccentColor`
     - `Brightness = 1.6`
     - `Range = 8 * shellScale`

5. **Egg Interactive Prompt (`PromptAttachment`)**:
   - Instantiate `Attachment` named `"PromptAttachment"` on `EggShell`:
     - `Position = Vector3.new(0, shellSize.Y * 0.4, 0)`
   - Add `ProximityPrompt` named `"IncubatePrompt"`:
     - `ActionText = "Periksa / Erami Telur [E]"`
     - `ObjectText = "Telur " .. config.DisplayName`
     - `KeyboardKeyCode = Enum.KeyCode.E`
     - `HoldDuration = 0.2`
     - `MaxActivationDistance = 12`
     - `RequiresLineOfSight = false`
     - Parent to `PromptAttachment`.

6. **Egg Overhead StatusTag (`BillboardGui`)**:
   - Scale-only: `Size = UDim2.new(0.12, 0, 0.045, 0)`
   - `StudsOffset = Vector3.new(0, shellSize.Y * 1.35, 0)`
   - `TitleLabel.Text = "🥚 Telur " .. config.DisplayName` with `TextScaled = true`.
   - `StatusLabel.Text = if config.IncubationDuration > 0 then string.format("Inkubasi: %ds", config.IncubationDuration) else "Siap Tetas"` with `TextScaled = true`.

---

### 5.3 `InitializeServerStorageTemplates(): Folder`
Specification for complete 54-template persistence:

1. **Idempotence Check**:
   - Look for `ServerStorage:FindFirstChild("AnimalTemplates")`.
   - If folder exists and contains all 18 species folders with all 3 models (`Baby_*`, `Adult_*`, `Egg_*`), return folder immediately without rebuilding.
2. **Folder Architecture**:
   ```
   ServerStorage
   └── AnimalTemplates (Folder)
        ├── Chicken (Folder)
        │    ├── Baby_Chicken (Model)
        │    ├── Adult_Chicken (Model)
        │    └── Egg_Chicken (Model)
        ├── Pig (Folder)
        │    ├── Baby_Pig (Model)
        │    ├── Adult_Pig (Model)
        │    └── Egg_Pig (Model)
        ... [18 Species Total] ...
        └── CosmicDragon (Folder)
             ├── Baby_CosmicDragon (Model)
             ├── Adult_CosmicDragon (Model)
             └── Egg_CosmicDragon (Model)
   ```
3. **Execution**:
   - Loop over all 18 species from `AnimalConfig.Species`.
   - For each species, generate `Baby_<Species>`, `Adult_<Species>`, and `Egg_<Species>`.
   - Total created templates = `18 × 3 = 54`.
   - Returns the root `Folder`.

---

### 5.4 `CreateBlockyAnimal(params: CreateAnimalParams): Model`
Specification for server runtime spawning:

```lua
export type CreateAnimalParams = {
	Species: string,
	IsBaby: boolean,
	SpawnCFrame: CFrame,
	OwnerUserId: number?,
	ParentFolder: Folder?,
}
```

1. Retrieve template from `ServerStorage.AnimalTemplates[params.Species][targetTemplateName]`.
2. Clone the template: `local model = templateModel:Clone()`.
3. Set `OwnerUserId` attribute if supplied.
4. Position model via `model:PivotTo(params.SpawnCFrame)`.
5. Parent model to `params.ParentFolder` (or `Workspace.Animals`).
6. Enforce server network ownership across all parts:
   ```lua
   for _, part in ipairs(model:GetDescendants()) do
       if part:IsA("BasePart") then
           pcall(function()
               part:SetNetworkOwner(nil)
           end)
       end
   end
   ```
7. Return `model`.

---

## 6. Specification 3: `AnimalAnimationController.luau` Procedural Animation Engine

### 6.1 Motor6D Joint Binding & Rest State Capture
When `AnimalAnimationController.Attach(animalModel: Model)` is called:

1. Locate essential parts with safe timeouts:
   - `Torso = animalModel:WaitForChild("Torso", 5) :: BasePart?`
   - `Humanoid = animalModel:WaitForChild("Humanoid", 5) :: Humanoid?`
   - Exit cleanly if not found.
2. Resolve RigStyle: `rigStyle = animalModel:GetAttribute("RigStyle") or "Quadruped"`.
3. Locate all Motor6Ds in `Torso`:
   - `NeckJoint` (Torso -> Head)
   - `TailJoint` (Torso -> primary tail part)
   - `WingLJoint` (Torso -> left wing/arm)
   - `WingRJoint` (Torso -> right wing/arm)
   - `HaloJoint` (Torso -> AstralHalo)
   - `Leg1Joint`, `Leg2Joint`, `Leg3Joint`, `Leg4Joint` (Torso -> legs)
4. Locate `JawJoint` in `Head` (Head -> LowerJaw).
5. Capture Rest Transforms (`initC0`):
   ```lua
   local initNeckC0 = neckJoint.C0
   local initTailC0 = tailJoint and tailJoint.C0 or CFrame.new()
   local initWingLC0 = wingLJoint and wingLJoint.C0 or CFrame.new()
   local initWingRC0 = wingRJoint and wingRJoint.C0 or CFrame.new()
   local initHaloC0 = haloJoint and haloJoint.C0 or CFrame.new()
   local initJawC0 = jawJoint and jawJoint.C0 or CFrame.new()
   local initLeg1C0 = leg1Joint.C0
   local initLeg2C0 = leg2Joint.C0
   local initLeg3C0 = leg3Joint and leg3Joint.C0 or CFrame.new()
   local initLeg4C0 = leg4Joint and leg4Joint.C0 or CFrame.new()
   ```
6. Bind to `RunService.Heartbeat` (or `RenderStepped` if client-only). Automatically disconnect on `animalModel.Destroying`.

---

### 6.2 Mathematical Oscillation Formulas by Behavioral State

Let `clock` advance by `dt` on each frame, initialized to a random phase offset `math.random() * 6.28` to prevent synchronized robotic movement across multiple herd animals.

#### State 1: Idle Breathing & Ambient Scanning
Active when `isMoving == false` and `isEating == false` and `isFlying == false`:

$$\theta_{breath} = \sin(\text{clock} \times 2.4) \times 0.045 \text{ rad } (\approx 2.6^\circ)$$
$$\psi_{look} = \sin(\text{clock} \times 0.9) \times 0.06 \text{ rad } (\approx 3.4^\circ)$$
$$\text{NeckJoint.C0} = \text{initNeckC0} \times \text{CFrame.Angles}(\theta_{breath}, \psi_{look}, 0)$$

- **Idle Tail Sway**:
  $$\psi_{tail} = \sin(\text{clock} \times 2.4) \times \text{rad}(8)$$
  $$\theta_{tail} = \cos(\text{clock} \times 1.2) \times \text{rad}(4)$$
  $$\text{TailJoint.C0} = \text{initTailC0} \times \text{CFrame.Angles}(\theta_{tail}, \psi_{tail}, 0)$$
- **Idle Wing Flutter**:
  $$\phi_{wing} = \sin(\text{clock} \times 2.2) \times \text{rad}(10)$$
  $$\text{WingLJoint.C0} = \text{initWingLC0} \times \text{CFrame.Angles}(0, 0, \phi_{wing})$$
  $$\text{WingRJoint.C0} = \text{initWingRC0} \times \text{CFrame.Angles}(0, 0, -\phi_{wing})$$
- **Leg Rest**: All legs clamped to `initLegC0`.

---

#### State 2: Locomotion / Gait Dynamics
Active when `humanoid.MoveDirection.Magnitude > 0.05` and `isEating == false`:

- **Gait Frequency**:
  - `BipedalDino`: $\omega_{walk} = 10.5 \text{ rad/s}$
  - `Quadruped` / `WingedQuadruped` / `WingedWyvern`: $\omega_{walk} = 11.5 \text{ rad/s}$
- **Leg Swing Amplitude**:
  - Ground Walking: $A_{swing} = \text{rad}(36) = 0.628 \text{ rad}$
  - Aerial Flight: $A_{swing} = \text{rad}(16) = 0.279 \text{ rad}$ (tucked backward posture)
  $$\text{swing} = \sin(\text{clock} \times \omega_{walk}) \times A_{swing}$$

- **Leg Swing Coordination by Rig Style**:
  - **Bipedal Gait** (`BipedalDino` & `WingedWyvern`):
    $$\text{Leg1Joint.C0} = \text{initLeg1C0} \times \text{CFrame.Angles}(\text{swing}, 0, 0)$$
    $$\text{Leg2Joint.C0} = \text{initLeg2C0} \times \text{CFrame.Angles}(-\text{swing}, 0, 0)$$
  - **Quadruped Diagonal Trot** (`Quadruped` & `WingedQuadruped`):
    $$\text{Leg1Joint.C0 (Left Front)} = \text{initLeg1C0} \times \text{CFrame.Angles}(\text{swing}, 0, 0)$$
    $$\text{Leg2Joint.C0 (Right Front)} = \text{initLeg2C0} \times \text{CFrame.Angles}(-\text{swing}, 0, 0)$$
    $$\text{Leg3Joint.C0 (Left Rear)} = \text{initLeg3C0} \times \text{CFrame.Angles}(-\text{swing}, 0, 0)$$
    $$\text{Leg4Joint.C0 (Right Rear)} = \text{initLeg4C0} \times \text{CFrame.Angles}(\text{swing}, 0, 0)$$

- **Head Bobbing**:
  $$\text{headBob} = \sin(\text{clock} \times (\omega_{walk} \times 0.5)) \times 0.09 \text{ rad}$$
  $$\text{NeckJoint.C0} = \text{initNeckC0} \times \text{CFrame.Angles}(\text{headBob}, 0, 0)$$

- **Locomotion Tail Sway**:
  $$\psi_{tail} = \sin(\text{clock} \times 7.5) \times \text{rad}(20)$$
  $$\theta_{tail} = \cos(\text{clock} \times 3.75) \times \text{rad}(6)$$
  $$\text{TailJoint.C0} = \text{initTailC0} \times \text{CFrame.Angles}(\theta_{tail}, \psi_{tail}, 0)$$

---

#### State 3: Eating / Head Dips & Chewing
Active when `animalModel:GetAttribute("IsEating") == true`:

- **Neck Downward Dip**:
  $$\theta_{eatDip} = \sin(\text{clock} \times 6.5) \times 0.16 + 0.36 \text{ rad } (20.6^\circ \text{ to } 29.8^\circ \text{ downward pitch})$$
  $$\text{NeckJoint.C0} = \text{initNeckC0} \times \text{CFrame.Angles}(-\theta_{eatDip}, 0, 0)$$
- **Chewing Jaw Movement**:
  $$\theta_{chew} = |\sin(\text{clock} \times 8.0)| \times \text{rad}(28)$$
  $$\text{JawJoint.C0} = \text{initJawC0} \times \text{CFrame.Angles}(\theta_{chew}, 0, 0)$$
- **Stationary Stance**: All leg joints remain clamped at rest `initLegC0`.

---

#### State 4: Jaw Roar / Semburan Naga (Thresholded Periodic Gaping)
Active during non-eating idle or locomotion for species possessing `JawJoint`:

$$\theta_{roar} = \max(0, \sin(\text{clock} \times 1.8) - 0.55) \times \text{rad}(35)$$
$$\text{JawJoint.C0} = \text{initJawC0} \times \text{CFrame.Angles}(\theta_{roar}, 0, 0)$$

*Note*: Because $\sin(x) > 0.55$ occurs only ~30% of each wave period, the jaw stays firmly shut most of the time and opens into an organic roar once every ~3.5 seconds.

---

#### State 5: Wing Flapping (Ground Walk vs 42° Aerial Flight)
Active for `WingedQuadruped` and `WingedWyvern` rigs:

| Flight State | Flap Frequency ($\omega_{flap}$) | Flap Amplitude ($A_{flap}$) | Physical Visual |
|---|---|---|---|
| Idle | $2.2 \text{ rad/s}$ | $\text{rad}(10) \approx 0.175 \text{ rad}$ | Subtle resting shoulder breath |
| Ground Moving | $6.0 \text{ rad/s}$ | $\text{rad}(26) \approx 0.454 \text{ rad}$ | Alert balance spread |
| Aerial Flight (`IsFlying == true`) | $9.5 \text{ rad/s}$ | $\text{rad}(42) \approx 0.733 \text{ rad}$ | **Full 42° majestic flight power flap** |

Formula:
$$\phi_{flap} = \sin(\text{clock} \times \omega_{flap}) \times A_{flap}$$
$$\text{WingLJoint.C0} = \text{initWingLC0} \times \text{CFrame.Angles}(0, 0, \phi_{flap})$$
$$\text{WingRJoint.C0} = \text{initWingRC0} \times \text{CFrame.Angles}(0, 0, -\phi_{flap})$$

For `BipedalDino` tiny arms / chicken wings:
$$\text{armTwitch} = \sin(\text{clock} \times 5.0) \times \text{rad}(12)$$
$$\text{WingLJoint.C0} = \text{initWingLC0} \times \text{CFrame.Angles}(\text{armTwitch}, 0, 0)$$
$$\text{WingRJoint.C0} = \text{initWingRC0} \times \text{CFrame.Angles}(-\text{armTwitch}, 0, 0)$$

---

#### State 6: Cosmic Astral Halo Rotation (`CosmicDragon`)
Active continuously on `HaloJoint`:

$$\psi_{halo} = \text{clock} \times 1.4 \text{ rad/s } (\approx 13.4 \text{ seconds per full } 360^\circ \text{ revolution})$$
$$\theta_{wobble} = \sin(\text{clock} \times 2.0) \times 0.08 \text{ rad } (\approx 4.6^\circ \text{ celestial axial wobble})$$
$$\text{HaloJoint.C0} = \text{initHaloC0} \times \text{CFrame.Angles}(0, \psi_{halo}, \theta_{wobble})$$

---

## 7. Client vs Server Performance & CollectionService Integration

To guarantee zero server performance degradation (preventing CPU spikes on 50+ roaming animals):

1. **Client-Side Execution**:
   - `AnimalAnimationController.luau` must reside in `src/client/` (mapped to `StarterPlayer.StarterPlayerScripts.Client`).
   - Use `CollectionService` with tag `"RanchAnimal"`.
   - When any animal streams into client view (`CollectionService:GetInstanceAddedSignal("RanchAnimal")`), invoke `AnimalAnimationController.Attach(animalModel)`.
   - When animal streams out or is destroyed (`CollectionService:GetInstanceRemovedSignal("RanchAnimal")`), the connection disconnects automatically.
2. **Server-Side Safety**:
   - In `AnimalModelBuilder.CreateBlockyAnimal`, tag every instantiated model:
     `CollectionService:AddTag(model, "RanchAnimal")`.
   - If server scripts (like test harnesses or simulation runners) require animation inspection, `Attach` can safely be run in test mode without breaking.

---

## 8. Implementation Checklist for M1 Developers

- [ ] **1. Code-Gen Tool (`tools/gen-animalparts.mjs`)**:
  - Read `data/animal-parts.json`.
  - Transpile 18 species into `src/shared/AnimalParts.luau`.
  - Verify every part has valid `Size`, `Pos`, `Color`, `Group`, and `Material`.
- [ ] **2. Data Module (`src/shared/AnimalParts.luau`)**:
  - Confirm Luau `--!strict` compliance.
  - Export `SpeciesData` and `PartSpec` type definitions.
- [ ] **3. Refactor `AnimalModelBuilder.luau` (`src/shared/`)**:
  - Replace hardcoded part loops with generic `AnimalParts.SpeciesData` part instantiator.
  - Implement group primary part resolver and Motor6D rigging logic.
  - Implement `WeldConstraint` hierarchy for all secondary parts.
  - Implement `SaddleSeat` (`VehicleSeat`) for adult mountables.
  - Implement eye-level `PromptAttachment` anti-camera culling prompts.
  - Implement Scale-only `BillboardGui` (`StatusTag`) with `TextScaled = true` and `UIAspectRatioConstraint`.
  - Implement `BuildEggModel(speciesName)` with pulsing Neon rune band, PointLight, and `IncubatePrompt`.
  - Implement `InitializeServerStorageTemplates()` generating all 54 templates.
  - Implement `CreateBlockyAnimal(params)`.
- [ ] **4. Refactor `AnimalAnimationController.luau` (`src/client/`)**:
  - Implement 4 rig architectures (`Quadruped`, `BipedalDino`, `WingedQuadruped`, `WingedWyvern`).
  - Implement trigonometric oscillation math for idle breathing, diagonal/bipedal gait, eating head dips, jaw movement, 42° flight flapping, and rotating astral halo.
  - Integrate with `CollectionService` (`"RanchAnimal"` tag).
  - Test disconnect cleanup on `Destroying`.
- [ ] **5. Verification Gate**:
  - Run verification script `node tools/verify-ranch.mjs` to ensure 100% test pass on all 18 species, 54 templates, and UI constraints.
