# Handoff Report: Milestone 1 Round 2 Kinematics Fix Specification

**Agent**: teamwork_preview_explorer (M1 Round 2 Kinematics Explorer)  
**Parent**: cb8fd9a9-43ab-4a48-8c98-44adf797daec  
**Date**: 2026-10-24  
**Integrity Mode**: Development (Read-only Investigation & Kinematic Synthesis)  
**Type**: Hard Handoff  
**Deliverable Document**: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_1\plan_kinematics.md`  

---

## 1. Observation

1. **Root Cause in `AnimalModelBuilder.luau`**:
   - Location: `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`, lines 186–222.
   - Code inspection reveals Motor6D construction using naive hardcoded heuristic fractions:
     ```luau
     local neckC0 = CFrame.new(0, torsoSize.Y * 0.35, -torsoSize.Z * 0.5)
     local neckC1 = CFrame.new(0, -head.Size.Y * 0.15, head.Size.Z * 0.25)
     createMotor6D("NeckJoint", torso, head, neckC0, neckC1)
     ```
   - These heuristic offsets completely ignore the authored relative positions `torso.CFrame:ToObjectSpace(part.CFrame)` authored in `data/animal-parts.json`.

2. **Empirical Measurement of Resulting Part Displacement**:
   - Running exact 3D displacement calculation against all 18 species (`scratch_kinematics.ps1`) confirmed Reviewer 2's failure findings:
     - `TRex.TinyArmL`: **2.26 studs** displacement (`actual Y=-0.30, Z=-2.15` vs `motor Y=1.29, Z=-0.54`).
     - `Stegosaurus.Head`: **2.00 studs** displacement (`actual Y=-0.70, Z=-3.45` vs `motor Y=1.27, Z=-3.13`).
     - `Alpaca.Head`: **1.93 studs** displacement (`actual Y=2.75, Z=-1.75` vs `motor Y=0.84, Z=-2.01`).
     - `TRex.LowerJaw`: **1.75 studs** displacement (`actual Y=-1.30, Z=0.10` vs `motor Y=-0.88, Z=-1.60`).
     - `CosmicDragon.Head`: **1.71 studs** displacement.
     - `InfernoDragon.Head`: **1.62 studs** displacement.
     - `Unicorn.Head`: **1.55 studs** displacement.
     - `Velociraptor.ArmLeft`: **1.53 studs** displacement.
     - `TRex.Head`: **1.16 studs** displacement.
     - Tail displacement across species: `Triceratops` (0.67 studs), `Stegosaurus` (0.63 studs), `Cow` (0.58 studs), `CosmicDragon` (0.58 studs), `InfernoDragon` (0.50 studs).

3. **Controller Invariant in `AnimalAnimationController.luau`**:
   - Location: lines 49–60 and lines 86–174.
   - The controller captures initial C0 transforms upon attachment:
     ```luau
     local initNeckC0 = neckJoint.C0
     local initTailC0 = tailJoint and tailJoint.C0 or CFrame.new()
     local initWingLC0 = wingLJoint and wingLJoint.C0 or CFrame.new()
     ...
     ```
   - All animations apply relative angular offsets: `joint.C0 = initC0 * deltaRotation`.
   - The controller does not hardcode C0 positions, meaning any fix that provides accurate bind poses to `joint.C0` will automatically propagate without altering procedural animation wave math.

4. **Template Cache Invalidation in `AnimalModelBuilder.luau`**:
   - Location: lines 509–522.
   - `InitializeServerStorageTemplates()` immediately returns `existingFolder` if all 18 species folders exist, ignoring code and schema updates.

---

## 2. Logic Chain

1. **Roblox Motor6D Constraint Law**:
   - In Roblox, `Part0.CFrame * C0 * Transform = Part1.CFrame * C1`.
   - At resting bind pose ($\text{Transform} = \mathbf{I}$), $\text{Part1RestCFrame} = \text{Part0}.\text{CFrame} \times \mathbf{C0} \times \mathbf{C1}^{-1}$.
   - To prevent any physical jumping or tearing upon instantiation, $\text{Part1RestCFrame}$ must be identically equal to $\text{Part1}.\text{CFrame}_{\text{authored}}$.
   - Therefore:
     $$\mathbf{C0} \times \mathbf{C1}^{-1} = \text{Part0}.\text{CFrame}^{-1} \times \text{Part1}.\text{CFrame} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame})$$

2. **Master Joint Equation**:
   - Multiplying on the right by $\mathbf{C1}$:
     $$\mathbf{C0} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame}) \times \mathbf{C1}$$
   - This holds true for **any** choice of $\mathbf{C1}$:
     $$\text{Part1RestCFrame} = \text{Part0}.\text{CFrame} \times \big(\text{Part0}.\text{CFrame}^{-1} \times \text{Part1}.\text{CFrame} \times \mathbf{C1}\big) \times \mathbf{C1}^{-1} = \text{Part1}.\text{CFrame}$$
   - Resulting resting displacement is identically zero ($\|\vec{\Delta}\| \equiv 0.00000000\text{ studs}$).

3. **Anatomical Pivot Selection (Formulation B vs Formulation A)**:
   - When dynamic animation applies $\mathbf{C0}(t) = \text{initC0} \times \Delta R(t)$, the animated transform is:
     $$\text{Part1}.\text{CFrame}(t) = \text{Part1}.\text{CFrame}_{\text{authored}} \times \mathbf{C1} \times \Delta R(t) \times \mathbf{C1}^{-1}$$
   - If $\mathbf{C1} = \mathbf{I}$ (Formulation A), $\text{Part1}$ rotates around its own geometric centroid. For a 5.2-stud dragon wing flapping at 42°, rotating around centroid causes the shoulder root to plunge 1.74 studs inside the torso ribcage.
   - If $\mathbf{C1} = \text{CFrame.new}(\vec{P}_{\text{local}})$ (Formulation B), $\text{Part1}$ rotates around anatomical socket $\vec{P}_{\text{local}}$:
     - Wings pivot at shoulder roots (`C1 = CFrame.new(wingL.Size.X * 0.45, 0, 0)`).
     - Legs swing from hips (`C1 = CFrame.new(0, leg.Size.Y * 0.45, 0)`).
     - Jaws hinge at temporomandibular joint (`C1 = CFrame.new(0, lowerJaw.Size.Y * 0.3, lowerJaw.Size.Z * 0.45)`).
     - Tails wag from pelvic base (`C1 = CFrame.new(0, 0, -primaryTail.Size.Z * 0.45)`).
     - Halos spin around orbital center (`C1 = CFrame.new()`).
   - Formulation B preserves **both** strict zero resting displacement AND natural socket-based motion.

4. **Empirical Benchmark Verification**:
   - `verify_all_joints.ps1` evaluated all 116 functional Motor6D joints across all 18 species.
   - Result: Maximum displacement error is **`9.930137E-016` studs** (machine precision).
   - Zero-displacement condition ($\|\vec{\Delta}\| < 0.0001\text{ studs}$) is 100% verified.

---

## 3. Caveats

- **No Source Code Modified Directly**: In accordance with the Explorer archetype read-only mandate, source files in `projects/peternakan-tycoon/src/` were NOT directly edited. Complete drop-in code chunks and architecture are authored in `plan_kinematics.md` for the Implementer.
- **R6/R15 Player Character Kinematics**: This investigation strictly covers the 18 quadruped/dino/dragon animal rigs (`AnimalModelBuilder.luau`), not Roblox player humanoid rigs.
- **WeldConstraint Secondary Parts**: Ornaments and secondary parts (`Snout`, `Ears`, `Beak`, `Comb`, `Wattle`, `Foot1/2`, etc.) remain welded via `WeldConstraint` to their parent limb segment, which move rigidly as intended.

---

## 4. Conclusion

1. **Formulation Approved**: The universal helper:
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
   completely eliminates part displacement errors while maintaining natural joint socket articulation.

2. **Full Drop-in Specification Ready**: `plan_kinematics.md` provides:
   - Mathematical proof and parameter table for all 6 joint categories across all 18 species.
   - Drop-in Luau code for `AnimalModelBuilder.luau` lines 37–46 and lines 182–241.
   - Drop-in Luau code for `InitializeServerStorageTemplates(forceRebuild: boolean?)`.
   - Architectural guidance for moving `AnimalAnimationController.luau` to `src/client/`.

---

## 5. Verification Method

To independently verify the implementation after the Implementer applies the code changes:

1. **Cross-Species Mathematical Unit Test**:
   Run the PowerShell verification script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File ".agents\teamwork\teamwork_preview_explorer_m1_r2_1\verify_all_joints.ps1"
   ```
   *Expected output*: `Maximum displacement error across ALL joints: 9.930137E-016 studs. RESULT: 100% PASS!`

2. **Roblox Studio DataModel Verification via MCP (`execute_luau`)**:
   Execute the following Luau script in Studio (`datamodel_type: "Edit"`):
   ```luau
   local ServerStorage = game:GetService("ServerStorage")
   local templates = ServerStorage:FindFirstChild("AnimalTemplates")
   assert(templates, "AnimalTemplates folder missing")

   local maxDisp = 0
   local checked = 0
   for _, sf in ipairs(templates:GetChildren()) do
       for _, model in ipairs(sf:GetChildren()) do
           local torso = model:FindFirstChild("Torso")
           if torso then
               for _, motor in ipairs(torso:GetChildren()) do
                   if motor:IsA("Motor6D") and motor.Part1 then
                       local restPart1 = motor.Part0.CFrame * motor.C0 * motor.C1:Inverse()
                       local disp = (restPart1.Position - motor.Part1.Position).Magnitude
                       checked += 1
                       if disp > maxDisp then maxDisp = disp end
                       assert(disp < 0.001, string.format("Displacement violation on %s.%s: %.4f", model.Name, motor.Name, disp))
                   end
               end
           end
       end
   end
   print(string.format("[Verified] %d Motor6D joints checked. Max displacement: %.8f studs", checked, maxDisp))
   ```
   *Pass Condition*: `maxDisp < 0.0001 studs` across all joints.
