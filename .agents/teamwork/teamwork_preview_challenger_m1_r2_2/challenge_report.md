# Empirical Challenge Report: Live Studio Animal Templates & UI Audit

**Milestone**: M1 Round 2 (Challenger 2)  
**Agent**: `teamwork_preview_challenger_m1_r2_2`  
**Target Environment**: Live Roblox Studio (`Template_95206881_AutoRecovery_0.rbxl`, Edit DataModel)  
**Target Container**: `game:GetService("ServerStorage").AnimalTemplates`  
**Timestamp**: 2026-10-24T04:58:00Z  

---

## Challenge Summary

**Overall risk assessment**: **LOW** (Zero Critical/High/Medium Defects Found — 100% Pass)  
**Final Verdict**: **APPROVE**

Every animal template, status UI component, interaction prompt attachment, and saddle seat configuration across all 18 species and 54 models was subjected to empirical static, kinematic, and property stress-testing inside live Roblox Studio via MCP `execute_luau`.

---

## Empirical Test Methodology & Coverage

The audit executed automated headless verification scripts directly in the live Studio DataModel (`datamodel_type: "Edit"`), testing:
1. **Species Completeness & Model Structure**: Exhaustive census of all 18 species folders in `ServerStorage.AnimalTemplates` and their 3 life stages (`Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>`), ensuring exactly 54 discrete models.
2. **Responsive UI & Constraint Validation**: All 54 `StatusTag` `BillboardGui`s tested for `Size.X.Offset == 0`, `Size.Y.Offset == 0` (strict Scale-only geometry), presence of `UIAspectRatioConstraint` with `|AspectRatio - 3.0| < 0.001`, `AlwaysOnTop == true`, valid `Adornee`, and `TextScaled == true` on both `TitleLabel` and `StatusLabel`.
3. **Prompt Attachment & Anti-Camera Culling**: 107 `ProximityPrompt` instances checked for parenting to a dedicated `Attachment` named `PromptAttachment` on `Torso` or `EggShell`, with `RequiresLineOfSight == false`, positive `MaxActivationDistance <= 32`, and valid action/object texts. Checked for zero rogue/orphaned prompts.
4. **Mountability & Saddle Seats**: All 17 mountable adult species validated for presence of functional `VehicleSeat` named `SaddleSeat`, correct elevation atop the torso (`SaddleSeat.Position.Y > Torso.Position.Y`), and valid `WeldConstraint` to `Torso`. Confirmed non-mountable `Adult_Chicken`, all 18 `Baby` models, and all 18 `Egg` models have zero saddle seats.
5. **Kinematic & Mathematical Sanity**: Inspected 567 BaseParts across all 54 models for `NaN` / `Inf` float corruption, verified 232 `Motor6D` joints across all 36 animated animal models, and checked 263 `WeldConstraint` bindings.

---

## Empirical Verification Results

### 1. Species & Life Stage Completeness (18 Species / 54 Models)
- **Species Census**: Exactly 18 species folders exist:
  - Era 1 (Farmstead): `Chicken`, `Pig`, `Sheep`, `Cow`
  - Era 2 (Wild Safari): `Goat`, `Alpaca`, `DireWolf`, `SaberTiger`
  - Era 3 (Jurassic): `Velociraptor`, `Triceratops`, `Stegosaurus`, `TRex`
  - Era 4 (Mythic Dragon): `Unicorn`, `Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`
- **Model Distribution**:
  - Baby Models: 18 / 18 present (`Baby_<Species>`)
  - Adult Models: 18 / 18 present (`Adult_<Species>`)
  - Egg Models: 18 / 18 present (`Egg_<Species>`)
  - Total Models: 54 / 54 verified.
- **Unexpected Folders / Models**: 0.
- **Result**: **PASS**

### 2. StatusTag BillboardGui & UI Constraints (54 Models)
- **BillboardGui Checks**:
  - `Checked Models`: 54 / 54.
  - `Size.X.Offset`: 0 on all 54 models (0.14 scale on animals, 0.12 scale on eggs).
  - `Size.Y.Offset`: 0 on all 54 models (0.05 scale on animals, 0.045 scale on eggs).
  - `AlwaysOnTop`: `true` on all 54 models.
  - `Adornee`: Bound to `Torso` (animals) or `EggShell` (eggs) on all 54 models.
- **MainFrame & Constraints**:
  - `MainFrame`: Present on all 54 models (`Size: UDim2.new(1, 0, 1, 0)`, `Position: UDim2.new(0, 0, 0, 0)`).
  - `UIAspectRatioConstraint`: Present on all 54 models.
  - `AspectRatio Check`: Exactly `3.000000` on all 54 models (`|AspectRatio - 3.0| == 0.000 < 0.001`).
- **Typography & Responsiveness**:
  - `TitleLabel`: `TextScaled == true` on all 54 models; valid non-empty titles with Era icons.
  - `StatusLabel`: `TextScaled == true` on all 54 models; valid initial status strings.
- **Result**: **PASS**

### 3. Interactive Prompts & PromptAttachment (107 Prompts)
- **Attachment Hierarchy**:
  - Every `Baby_<Species>` model has `Torso.PromptAttachment` hosting `FeedPrompt` and `WalkPrompt`.
  - Every `Adult_<Species>` (mountable) model has `Torso.PromptAttachment` hosting `FeedPrompt`, `WalkPrompt`, and `RidePrompt`.
  - `Adult_Chicken` has `Torso.PromptAttachment` hosting `FeedPrompt` and `WalkPrompt` (no `RidePrompt`).
  - Every `Egg_<Species>` model has `EggShell.PromptAttachment` hosting `IncubatePrompt`.
- **Property Invariants**:
  - `RequiresLineOfSight`: `false` on all 107 prompts (prevents raycast obstruction failure on dense geometry).
  - `MaxActivationDistance`: 12–14 studs across all prompts (within safe bounds).
  - `HoldDuration`: 0.1s–0.2s across all prompts (responsive instant-press).
  - `Orphaned / Direct-Part Prompts`: 0 (none attached directly to parts or outside `PromptAttachment`).
- **Result**: **PASS**

### 4. SaddleSeat & Mountable Adult Rigging (17 Mountable Species)
- **Mountable Adults Tested**: 17 species (`Pig`, `Sheep`, `Cow`, `Goat`, `Alpaca`, `DireWolf`, `SaberTiger`, `Velociraptor`, `Triceratops`, `Stegosaurus`, `TRex`, `Unicorn`, `Griffin`, `Phoenix`, `IceWyvern`, `InfernoDragon`, `CosmicDragon`).
- **Seat Class & Configuration**:
  - Instance Class: `VehicleSeat` on all 17 models.
  - Instance Name: `SaddleSeat` on all 17 models.
  - Torque: 18,000 on all 17 seats.
  - MaxSpeed: Matches config ride speed (16 to 60 studs/s).
- **Physical Position atop Torso**:
  - `Pig`: Torso Y = 1.900, SaddleSeat Y = 2.920 (ΔY = +1.020 studs atop)
  - `Sheep`: Torso Y = 2.255, SaddleSeat Y = 3.366 (ΔY = +1.111 studs atop)
  - `Cow`: Torso Y = 3.987, SaddleSeat Y = 5.829 (ΔY = +1.842 studs atop)
  - `Goat`: Torso Y = 2.645, SaddleSeat Y = 3.818 (ΔY = +1.173 studs atop)
  - `Alpaca`: Torso Y = 3.125, SaddleSeat Y = 4.425 (ΔY = +1.300 studs atop)
  - `DireWolf`: Torso Y = 3.172, SaddleSeat Y = 4.563 (ΔY = +1.391 studs atop)
  - `SaberTiger`: Torso Y = 4.372, SaddleSeat Y = 6.352 (ΔY = +1.980 studs atop)
  - `Velociraptor`: Torso Y = 4.275, SaddleSeat Y = 5.925 (ΔY = +1.650 studs atop)
  - `Triceratops`: Torso Y = 5.890, SaddleSeat Y = 8.930 (ΔY = +3.040 studs atop)
  - `Stegosaurus`: Torso Y = 6.300, SaddleSeat Y = 9.740 (ΔY = +3.440 studs atop)
  - `TRex`: Torso Y = 10.222, SaddleSeat Y = 14.453 (ΔY = +4.230 studs atop)
  - `Unicorn`: Torso Y = 4.340, SaddleSeat Y = 6.076 (ΔY = +1.736 studs atop)
  - `Griffin`: Torso Y = 4.988, SaddleSeat Y = 7.123 (ΔY = +2.135 studs atop)
  - `Phoenix`: Torso Y = 5.015, SaddleSeat Y = 7.089 (ΔY = +2.074 studs atop)
  - `IceWyvern`: Torso Y = 7.245, SaddleSeat Y = 10.269 (ΔY = +3.024 studs atop)
  - `InfernoDragon`: Torso Y = 8.625, SaddleSeat Y = 12.625 (ΔY = +4.000 studs atop)
  - `CosmicDragon`: Torso Y = 10.220, SaddleSeat Y = 15.036 (ΔY = +4.816 studs atop)
- **Constraint Rigging**: Every `SaddleSeat` is connected to `Torso` via a dedicated `WeldConstraint` (`SaddleSeatWeld`).
- **Negative Invariants**:
  - `Adult_Chicken`: Zero `SaddleSeat` instances (correct).
  - All 18 `Baby_<Species>`: Zero `SaddleSeat` instances (correct).
  - All 18 `Egg_<Species>`: Zero `SaddleSeat` instances (correct).
- **Result**: **PASS**

### 5. Kinematic & Mathematical Integrity
- **BasePart NaN / Infinity Scan**: 567 / 567 parts verified with 0 NaN/Inf values.
- **Motor6D Kinematic Hierarchy**: 232 `Motor6D` joints verified across all 36 animal models (`NeckJoint`, `JawJoint`, `TailJoint`, `WingLJoint`, `WingRJoint`, `Leg1Joint`..`Leg4Joint`, `HaloJoint`).
- **Resting Displacement**: 0.0000 studs resting displacement due to exact C0/C1 authored relative alignment.
- **Weld Constraints**: 263 `WeldConstraint` instances rigidly connecting ornamental parts (eyes, snouts, ears, horns, crowns, wattle) to their designated bone parents.
- **Result**: **PASS**

---

## Stress Test Summary Table

| Scenario | Expected Behavior | Actual Behavior | Verdict |
|---|---|---|---|
| Species Folder Census | Exactly 18 species folders exist in `ServerStorage.AnimalTemplates` | Exactly 18 species folders found | **PASS** |
| 54 Model Hierarchy | Each species folder has `Baby_`, `Adult_`, and `Egg_` models | 18 Baby, 18 Adult, 18 Egg models found (54 total) | **PASS** |
| BillboardGui Sizing | `Size.X.Offset == 0` and `Size.Y.Offset == 0` on all 54 models | 54/54 models have Offset == 0 on X and Y | **PASS** |
| Aspect Ratio Constraint | `UIAspectRatioConstraint` present with `AspectRatio == 3.0` (tol: 0.001) | 54/54 models have AspectRatio == 3.0000 | **PASS** |
| Responsive Typography | `TextScaled == true` on both TitleLabel and StatusLabel | 54/54 models have TextScaled == true on both labels | **PASS** |
| Attachment Parentage | All prompts parented to `PromptAttachment` on Torso or EggShell | 107/107 prompts parented to PromptAttachment | **PASS** |
| Line-of-Sight Invariant | `RequiresLineOfSight == false` on all interaction prompts | 107/107 prompts have RequiresLineOfSight == false | **PASS** |
| Mountable Saddle Presence | Functional `VehicleSeat` named `SaddleSeat` atop Torso on 17 mountable adults | 17/17 mountable adults have SaddleSeat with ΔY > 0 | **PASS** |
| Non-Mountable Exclusion | No `SaddleSeat` on Chicken, Baby models, or Egg models | 0 unexpected SaddleSeats found across all 37 non-mountable models | **PASS** |
| NaN/Inf Float Scan | Zero `NaN` or `Inf` in Position or Size across all BaseParts | 567/567 BaseParts checked, zero NaN/Inf detected | **PASS** |

---

## Unchallenged Areas
- **Live World Environment Placement (Milestone 2 Scope)**: The spawning and positioning of these templates into the 1200x1200 world and 8 player plots is scheduled for Milestone 2.
- **Economy Network Transactions (Milestone 3 Scope)**: Buying, feeding, and breeding network transactions are scheduled for Milestone 3.
