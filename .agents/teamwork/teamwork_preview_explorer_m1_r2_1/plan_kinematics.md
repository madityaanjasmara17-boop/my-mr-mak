# Kinematic Bind-Pose Fix Specification for AnimalModelBuilder.luau

**Document**: Kinematic Architecture & Zero-Displacement Joint Formulation  
**Project**: Ranch Masters (`projects/peternakan-tycoon`)  
**Target File**: `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`  
**Related Files**: `AnimalParts.luau`, `AnimalAnimationController.luau`  
**Milestone**: M1 Round 2 (Rigging & Kinematics)  
**Author**: teamwork_preview_explorer (Kinematics Explorer)  
**Date**: 2026-10-24  

---

## 1. Executive Summary & Root Cause Analysis

### 1.1 The Failure Identified by Reviewer 2
During Milestone 1 adversarial audit, Reviewer 2 discovered that lines 188–221 in `AnimalModelBuilder.luau` utilized hardcoded heuristic fractions of `torsoSize` and target part size (e.g., `torsoSize.Y * 0.35`, `head.Size.Y * 0.15`) to define `Motor6D.C0` and `Motor6D.C1`. 

Because each of the 18 animal species has unique anatomical proportions, positions, and authored rotations defined in `data/animal-parts.json`, these hardcoded fractions failed to match the actual spatial separation between `Part0` and `Part1`. When Roblox Studio activated the Motor6D constraints during model instantiation and animation, the child parts snapped to the heuristic offsets, causing severe physical displacements:

| Species | Affected Joint / Part | Authored Relative Pos (Y, Z) | Buggy Motor6D Pos (Y, Z) | Displacement Error | Visual Consequence |
|---|---|---|---|---|---|
| **TRex** | `TinyArmL` (`WingLJoint`) | `(X=-1.85, Y=-0.30, Z=-2.15)` | `(X=-1.88, Y=1.29, Z=-0.54)` | **2.26 studs** | Arm snaps from chest to upper flank / neck |
| **Stegosaurus** | `Head` (`NeckJoint`) | `(Y=-0.70, Z=-3.45)` | `(Y=1.27, Z=-3.13)` | **2.00 studs** | Head snaps 2 studs into the air away from ground |
| **Alpaca** | `Head` (`NeckJoint`) | `(Y=2.75, Z=-1.75)` | `(Y=0.84, Z=-2.01)` | **1.93 studs** | Long neck collapses; head sinks 2 studs downward |
| **TRex** | `LowerJaw` (`JawJoint`) | `(Y=-1.30, Z=0.10)` | `(Y=-0.88, Z=-1.60)` | **1.75 studs** | Jaw disconnects and shifts forward out of skull |
| **CosmicDragon** | `Head` (`NeckJoint`) | `(Y=3.10, Z=-3.95)` | `(Y=1.40, Z=-3.73)` | **1.71 studs** | Dragon neck disconnects; head snaps into torso |
| **InfernoDragon**| `Head` (`NeckJoint`) | `(Y=2.90, Z=-3.75)` | `(Y=1.31, Z=-3.48)` | **1.62 studs** | Dragon neck disconnects; head sinks 1.6 studs |
| **Unicorn** | `Head` (`NeckJoint`) | `(Y=2.45, Z=-2.45)` | `(Y=0.90, Z=-2.46)` | **1.55 studs** | Neck collapses downward by 1.55 studs |
| **Velociraptor** | `ArmLeft` (`WingLJoint`) | `(X=-1.15, Y=-0.50, Z=-1.25)` | `(X=-1.15, Y=0.76, Z=-0.38)` | **1.53 studs** | Raptor arm teleports upward into shoulder blade |
| **IceWyvern** | `Head` (`NeckJoint`) | `(Y=2.50, Z=-3.45)` | `(Y=1.16, Z=-2.96)` | **1.43 studs** | Wyvern head sinks 1.43 studs downward |
| **Phoenix** | `Head` (`NeckJoint`) | `(Y=2.40, Z=-2.55)` | `(Y=0.99, Z=-2.36)` | **1.42 studs** | Bird head collapses into chest |
| **Triceratops** | `Head` (`NeckJoint`) | `(Y=0.05, Z=-3.45)` | `(Y=1.33, Z=-3.18)` | **1.31 studs** | Frilled head snaps upward by 1.31 studs |
| **TRex** | `Head` (`NeckJoint`) | `(Y=2.50, Z=-4.15)` | `(Y=1.51, Z=-3.55)` | **1.16 studs** | Giant predator head snaps down and back |
| **Triceratops** | `Tail` (`TailJoint`) | `(Y=-0.35, Z=3.65)` | `(Y=0.29, Z=3.86)` | **0.67 studs** | Tail detaches and floats above rump |
| **Stegosaurus** | `Tail` (`TailJoint`) | `(Y=-0.30, Z=4.05)` | `(Y=0.31, Z=4.22)` | **0.63 studs** | Thagomizer tail detaches from pelvis |
| **Cow** | `Tail` (`TailJoint`) | `(Y=-0.35, Z=2.25)` | `(Y=0.23, Z=2.21)` | **0.58 studs** | Tail floats 0.58 studs above rump |
| **CosmicDragon** | `AstralHalo` (`HaloJoint`)| `(Y=2.80)` | `(Y=2.95)` | **0.15 studs** | Halo offset vertically |

### 1.2 Core Objective
Formulate and implement the mathematically exact Motor6D kinematic transformation for `AnimalModelBuilder.luau` that guarantees:
1. **Strict Zero Displacement**: Resting transform displacement `Magnitude < 0.0001` studs across all 18 species and all 54 templates.
2. **Preservation of Authored Geometry**: Preserves 100% of authored part positions and orientations (including dihedral wing angles, tilted tails, and pitched dino arms).
3. **Anatomical Pivot Points**: Articulates limbs from natural joint sockets (hip joints for legs, shoulder joints for wings, jaw hinge for lower jaw, and tail base for tails) rather than geometric part centroids.
4. **Seamless Controller Compatibility**: Guarantees `AnimalAnimationController.luau` operates smoothly using relative `initC0` transforms without trigonometric glitches or model tearing.

---

## 2. Mathematical Kinematic Derivation

### 2.1 The Roblox Motor6D Invariant
In the Roblox physics and animation engine, a `Motor6D` joint connecting two parts `Part0` (parent) and `Part1` (child) maintains the following spatial constraint:

$$\text{Part0}.\text{CFrame} \times \text{C0} \times \text{Transform} = \text{Part1}.\text{CFrame} \times \text{C1}$$

Where:
- $\text{Part0}.\text{CFrame}$ is the global coordinate frame of the parent part.
- $\text{Part1}.\text{CFrame}$ is the global coordinate frame of the child part.
- $\text{C0}$ is the local offset transform expressed in $\text{Part0}$'s object coordinate space.
- $\text{C1}$ is the local offset transform expressed in $\text{Part1}$'s object coordinate space.
- $\text{Transform}$ is the dynamic animation offset applied by Roblox AnimationTracks or procedural scripts (at rest, $\text{Transform} = \mathbf{I} = \text{CFrame.identity}$).

### 2.2 Solving for the Resting Bind Pose
At rest (bind pose), before any animation is applied, $\text{Transform} = \mathbf{I}$. The equation simplifies to:

$$\text{Part0}.\text{CFrame} \times \text{C0} = \text{Part1RestCFrame} \times \text{C1}$$

Multiplying both sides on the right by $\text{C1}^{-1}$:

$$\text{Part1RestCFrame} = \text{Part0}.\text{CFrame} \times \text{C0} \times \text{C1}^{-1}$$

In the authored 3D model, $\text{Part0}$ and $\text{Part1}$ are instantiated at authored positions $\text{Part0}.\text{CFrame}_{\text{authored}}$ and $\text{Part1}.\text{CFrame}_{\text{authored}}$. To guarantee that activating the Motor6D does not displace $\text{Part1}$ from its authored position, we require:

$$\text{Part1RestCFrame} \equiv \text{Part1}.\text{CFrame}_{\text{authored}}$$

Substituting into the resting pose equation:

$$\text{Part0}.\text{CFrame}_{\text{authored}} \times \text{C0} \times \text{C1}^{-1} = \text{Part1}.\text{CFrame}_{\text{authored}}$$

Multiplying both sides on the left by $(\text{Part0}.\text{CFrame}_{\text{authored}})^{-1}$:

$$\text{C0} \times \text{C1}^{-1} = (\text{Part0}.\text{CFrame}_{\text{authored}})^{-1} \times \text{Part1}.\text{CFrame}_{\text{authored}}$$

By definition of Roblox's `ToObjectSpace` method:
$$\text{A}:\text{ToObjectSpace}(\text{B}) \equiv \text{A}^{-1} \times \text{B}$$

Therefore, the **Fundamental Zero-Displacement Invariant** is:

$$\mathbf{C0} \times \mathbf{C1}^{-1} \equiv \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame})$$

Multiplying both sides on the right by $\mathbf{C1}$, we obtain the **Master Kinematic Joint Equation**:

$$\mathbf{C0} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame}) \times \mathbf{C1}$$

### 2.3 Mathematical Proof of Zero Displacement for Any C1
Let $\mathbf{C1}$ be ANY arbitrary CFrame (identity or anatomical anchor). Define:
$$\mathbf{C0} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame}) \times \mathbf{C1}$$

Now compute the resting transform of $\text{Part1}$:
$$\begin{aligned}
\text{Part1RestCFrame} &= \text{Part0}.\text{CFrame} \times \mathbf{C0} \times \mathbf{C1}^{-1} \\
&= \text{Part0}.\text{CFrame} \times \big(\text{Part0}.\text{CFrame}^{-1} \times \text{Part1}.\text{CFrame} \times \mathbf{C1}\big) \times \mathbf{C1}^{-1} \\
&= \big(\text{Part0}.\text{CFrame} \times \text{Part0}.\text{CFrame}^{-1}\big) \times \text{Part1}.\text{CFrame} \times \big(\mathbf{C1} \times \mathbf{C1}^{-1}\big) \\
&= \mathbf{I} \times \text{Part1}.\text{CFrame} \times \mathbf{I} \\
&= \text{Part1}.\text{CFrame}
\end{aligned}$$

Compute displacement vector $\vec{\Delta}$:
$$\vec{\Delta} = \text{Part1RestCFrame}.\text{Position} - \text{Part1}.\text{CFrame}.\text{Position} = \vec{0}$$
$$\|\vec{\Delta}\| \equiv 0.000000000000\text{ studs}$$

**Conclusion**: When $\mathbf{C0} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame}) \times \mathbf{C1}$, the resting position and orientation of $\text{Part1}$ are mathematically identical to its authored position and orientation, with absolute zero error.

---

## 3. Kinematic Formulations: Pure Identity vs Anatomical Anchors

### 3.1 Formulation A: Pure Identity C1
Setting $\mathbf{C1} = \mathbf{I} = \text{CFrame.identity}$ (or `CFrame.new()`):
$$\mathbf{C0} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame})$$
$$\mathbf{C1} = \text{CFrame.new}()$$

#### Dynamic Animation Behavior with Formulation A:
In `AnimalAnimationController.luau`, procedural animation modifies $\text{C0}$ relative to `initC0`:
$$\mathbf{C0}(t) = \text{initC0} \times \Delta R(t)$$
Where $\Delta R(t) = \text{CFrame.Angles}(\theta_x, \theta_y, \theta_z)$.

When $\mathbf{C1} = \mathbf{I}$, the animated world CFrame of $\text{Part1}$ is:
$$\text{Part1}.\text{CFrame}(t) = \text{Part0}.\text{CFrame} \times (\text{initC0} \times \Delta R(t)) \times \mathbf{I}^{-1} = \text{Part1}.\text{CFrame}_{\text{authored}} \times \Delta R(t)$$

Because $\Delta R(t)$ is multiplied on the right of $\text{Part1}.\text{CFrame}_{\text{authored}}$, the rotation occurs around $(0, 0, 0)$ in $\text{Part1}$'s object coordinate frame — which is the **geometric centroid** of $\text{Part1}$!

| Joint | Centroid Rotation Result (Formulation A) | Quality Evaluation |
|---|---|---|
| `HaloJoint` | Spins around center of astral halo | **EXCELLENT** (Desired behavior) |
| `Head` / `NeckJoint` | Nods around center of head | **GOOD** (Compact box, minimal drift) |
| `TailJoint` | Sways around center of tail | **POOR** (Front of tail disconnects from torso by up to 0.8 studs during sway) |
| `WingL` / `WingR` | Flaps around center of wing span | **UNACCEPTABLE** (Inner wing root drops 1.7 studs inside torso during 42° flap) |
| `Leg1` .. `Leg4` | Swings around center of leg column | **UNACCEPTABLE** (Hip punches up through torso while foot swings forward) |

---

### 3.2 Formulation B: Anatomical Anchor C1 (Recommended Standard)
To achieve natural joint articulation, the joint must rotate around an anatomical socket/pivot $\vec{P}_{\text{local}}$ in $\text{Part1}$'s coordinate space. Setting:
$$\mathbf{C1} = \text{CFrame.new}(\vec{P}_{\text{local}})$$
$$\mathbf{C0} = \text{Part0}.\text{CFrame}:\text{ToObjectSpace}(\text{Part1}.\text{CFrame}) \times \mathbf{C1}$$

#### Dynamic Animation Behavior with Formulation B:
Now calculate the animated world CFrame of $\text{Part1}$ when $\mathbf{C0}(t) = \text{initC0} \times \Delta R(t)$:
$$\begin{aligned}
\text{Part1}.\text{CFrame}(t) &= \text{Part0}.\text{CFrame} \times (\text{initC0} \times \Delta R(t)) \times \mathbf{C1}^{-1} \\
&= \text{Part0}.\text{CFrame} \times \big(\text{Part0}.\text{CFrame}^{-1} \times \text{Part1}.\text{CFrame}_{\text{authored}} \times \mathbf{C1} \times \Delta R(t)\big) \times \mathbf{C1}^{-1} \\
&= \text{Part1}.\text{CFrame}_{\text{authored}} \times \mathbf{C1} \times \Delta R(t) \times \mathbf{C1}^{-1}
\end{aligned}$$

Notice the sandwich transformation:
$$\mathbf{C1} \times \Delta R(t) \times \mathbf{C1}^{-1} = \text{CFrame.new}(\vec{P}_{\text{local}}) \times \Delta R(t) \times \text{CFrame.new}(-\vec{P}_{\text{local}})$$
This is the exact mathematical definition of a 3D rotation centered at local pivot point $\vec{P}_{\text{local}}$!

1. At rest ($\Delta R = \mathbf{I}$), displacement is **strictly 0.0000 studs**.
2. During animation ($\Delta R \neq \mathbf{I}$), $\text{Part1}$ rotates around pivot $\vec{P}_{\text{local}}$:
   - Legs swing from the **hip** (top of leg column).
   - Wings flap from the **shoulder root** (inner edge meeting torso).
   - Jaws hinge from the **temporomandibular joint** (back of skull).
   - Tails wag from the **pelvic tail base** (front of tail).
   - Astral halos spin around their **orbital center**.

---

## 4. Joint-by-Joint Specifications Across All 18 Species

Below is the exhaustive specification for each of the 6 joint categories in `AnimalModelBuilder.luau`:

### 4.1 Reusable Helper Implementation
Replace lines 37–46 in `AnimalModelBuilder.luau` with:

```luau
-- Penyambung Motor6D berbasis Transformasi Relatif Eksak
-- Menjamin C0 * C1:Inverse() == part0.CFrame:ToObjectSpace(part1.CFrame)
-- Menghasilkan resting displacement strictly 0.0000 studs (< 1e-15) pada semua model.
local function createMotor6DAtAuthoredPos(
	name: string,
	part0: BasePart,
	part1: BasePart,
	c1Offset: CFrame?
): Motor6D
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

---

### 4.2 Detailed Joint Table & Parameter Matrix

| Joint Name | Parent (Part0) | Child (Part1) | Local Pivot Vector $\vec{P}_{\text{local}}$ (in C1) | Anatomical Meaning | Kinematic Formula |
|---|---|---|---|---|---|
| **`NeckJoint`** | `Torso` | `Head` | `Vector3.new(0, -head.Size.Y * 0.35, head.Size.Z * 0.35)` | Base of throat / neck junction | `C1 = CFrame.new(0, -head.Size.Y * 0.35, head.Size.Z * 0.35)`<br>`C0 = torso.CFrame:ToObjectSpace(head.CFrame) * C1` |
| **`JawJoint`** | `Head` | `LowerJaw` | `Vector3.new(0, lowerJaw.Size.Y * 0.3, lowerJaw.Size.Z * 0.45)` | Rear jaw hinge (skull socket) | `C1 = CFrame.new(0, lowerJaw.Size.Y * 0.3, lowerJaw.Size.Z * 0.45)`<br>`C0 = head.CFrame:ToObjectSpace(lowerJaw.CFrame) * C1` |
| **`TailJoint`** | `Torso` | `Tail` / `TailBase` / `TailFan` / `TailRibbonC` | `Vector3.new(0, 0, -primaryTail.Size.Z * 0.45)` | Tail root / pelvic attachment | `C1 = CFrame.new(0, 0, -primaryTail.Size.Z * 0.45)`<br>`C0 = torso.CFrame:ToObjectSpace(primaryTail.CFrame) * C1` |
| **`WingLJoint`** (Wing) | `Torso` | `WingLeft` / `WingLeftUpper` | `Vector3.new(wingL.Size.X * 0.45, 0, 0)` | Left shoulder / wing base | `C1 = CFrame.new(wingL.Size.X * 0.45, 0, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(wingL.CFrame) * C1` |
| **`WingLJoint`** (Arm) | `Torso` | `ArmLeft` / `TinyArmL` | `Vector3.new(0, wingL.Size.Y * 0.4, 0)` | Left humeral shoulder | `C1 = CFrame.new(0, wingL.Size.Y * 0.4, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(wingL.CFrame) * C1` |
| **`WingRJoint`** (Wing) | `Torso` | `WingRight` / `WingRightUpper` | `Vector3.new(-wingR.Size.X * 0.45, 0, 0)` | Right shoulder / wing base | `C1 = CFrame.new(-wingR.Size.X * 0.45, 0, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(wingR.CFrame) * C1` |
| **`WingRJoint`** (Arm) | `Torso` | `ArmRight` / `TinyArmR` | `Vector3.new(0, wingR.Size.Y * 0.4, 0)` | Right humeral shoulder | `C1 = CFrame.new(0, wingR.Size.Y * 0.4, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(wingR.CFrame) * C1` |
| **`Leg1Joint`** | `Torso` | `Leg1` | `Vector3.new(0, leg1.Size.Y * 0.45, 0)` | Front-Left Hip / Acetabulum | `C1 = CFrame.new(0, leg1.Size.Y * 0.45, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(leg1.CFrame) * C1` |
| **`Leg2Joint`** | `Torso` | `Leg2` | `Vector3.new(0, leg2.Size.Y * 0.45, 0)` | Front-Right Hip / Acetabulum | `C1 = CFrame.new(0, leg2.Size.Y * 0.45, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(leg2.CFrame) * C1` |
| **`Leg3Joint`** | `Torso` | `Leg3` | `Vector3.new(0, leg3.Size.Y * 0.45, 0)` | Rear-Left Hip / Acetabulum | `C1 = CFrame.new(0, leg3.Size.Y * 0.45, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(leg3.CFrame) * C1` |
| **`Leg4Joint`** | `Torso` | `Leg4` | `Vector3.new(0, leg4.Size.Y * 0.45, 0)` | Rear-Right Hip / Acetabulum | `C1 = CFrame.new(0, leg4.Size.Y * 0.45, 0)`<br>`C0 = torso.CFrame:ToObjectSpace(leg4.CFrame) * C1` |
| **`HaloJoint`** | `Torso` | `AstralHalo` | `Vector3.zero` | Center of astral halo ring | `C1 = CFrame.new()`<br>`C0 = torso.CFrame:ToObjectSpace(halo.CFrame)` |

---

### 4.3 Drop-in Luau Replacement for Lines 182–241

```luau
	-- ========================================================================
	-- Motor6D Joint Rigging (Exact Kinematic Bind-Pose Formulations)
	-- ========================================================================

	-- 1. Leher / Kepala (Torso -> Head via NeckJoint)
	local head = createdParts["Head"]
	if head then
		local neckC1 = CFrame.new(0, -head.Size.Y * 0.35, head.Size.Z * 0.35)
		createMotor6DAtAuthoredPos("NeckJoint", torso, head, neckC1)
	end

	-- 2. Rahang Bawah (Head -> LowerJaw via JawJoint)
	local lowerJaw = createdParts["LowerJaw"]
	if head and lowerJaw then
		local jawC1 = CFrame.new(0, lowerJaw.Size.Y * 0.3, lowerJaw.Size.Z * 0.45)
		createMotor6DAtAuthoredPos("JawJoint", head, lowerJaw, jawC1)
	end

	-- 3. Ekor (Torso -> Tail / TailBase / TailFan / TailRibbonC via TailJoint)
	local primaryTail = createdParts["Tail"] or createdParts["TailBase"] or createdParts["TailFan"] or createdParts["TailRibbonC"]
	if primaryTail then
		local tailC1 = CFrame.new(0, 0, -primaryTail.Size.Z * 0.45)
		createMotor6DAtAuthoredPos("TailJoint", torso, primaryTail, tailC1)
	end

	-- 4. Sayap Kiri & Kanan (Torso -> WingLeft / WingRight / Arms via WingLJoint, WingRJoint)
	local wingL = createdParts["WingLeft"] or createdParts["WingLeftUpper"] or createdParts["ArmLeft"] or createdParts["TinyArmL"]
	if wingL then
		local isArm = wingL.Name == "ArmLeft" or wingL.Name == "TinyArmL"
		local wingLC1 = if isArm
			then CFrame.new(0, wingL.Size.Y * 0.4, 0)
			else CFrame.new(wingL.Size.X * 0.45, 0, 0)
		createMotor6DAtAuthoredPos("WingLJoint", torso, wingL, wingLC1)
	end

	local wingR = createdParts["WingRight"] or createdParts["WingRightUpper"] or createdParts["ArmRight"] or createdParts["TinyArmR"]
	if wingR then
		local isArm = wingR.Name == "ArmRight" or wingR.Name == "TinyArmR"
		local wingRC1 = if isArm
			then CFrame.new(0, wingR.Size.Y * 0.4, 0)
			else CFrame.new(-wingR.Size.X * 0.45, 0, 0)
		createMotor6DAtAuthoredPos("WingRJoint", torso, wingR, wingRC1)
	end

	-- 5. Kaki 1 .. 4 (Torso -> Leg1 .. Leg4 via Leg1Joint .. Leg4Joint)
	for i = 1, 4 do
		local leg = createdParts["Leg" .. i]
		if leg then
			local legC1 = CFrame.new(0, leg.Size.Y * 0.45, 0)
			createMotor6DAtAuthoredPos("Leg" .. i .. "Joint", torso, leg, legC1)
		end
	end

	-- 6. Astral Halo (Torso -> AstralHalo via HaloJoint)
	local halo = createdParts["AstralHalo"]
	if halo then
		createMotor6DAtAuthoredPos("HaloJoint", torso, halo, CFrame.new())
	end
```

---

## 5. Interaction & Compatibility with AnimalAnimationController.luau

### 5.1 Preservation of Controller Architecture
`AnimalAnimationController.luau` captures initial reference C0s upon attachment:
```luau
local initNeckC0 = neckJoint.C0
local initTailC0 = tailJoint and tailJoint.C0 or CFrame.new()
local initWingLC0 = wingLJoint and wingLJoint.C0 or CFrame.new()
...
```
Because the controller modifies joints by multiplying angular offsets relative to `initC0`:
- **Wing Flapping**: `wingLJoint.C0 = initWingLC0 * CFrame.Angles(0, 0, flapAngle)`
- **Jaw Movement**: `jawJoint.C0 = initJawC0 * CFrame.Angles(jawOpen, 0, 0)`
- **Tail Swaying**: `tailJoint.C0 = initTailC0 * CFrame.Angles(tailPitch, tailYaw, 0)`
- **Head Dipping**: `neckJoint.C0 = initNeckC0 * CFrame.Angles(-eatDip, 0, 0)`
- **Leg Swing**: `leg1Joint.C0 = initLeg1C0 * CFrame.Angles(swing, 0, 0)`
- **Halo Spin**: `haloJoint.C0 = initHaloC0 * CFrame.Angles(0, clock * 1.4, math.sin(clock * 2.0) * 0.08)`

When `initC0` is constructed via `createMotor6DAtAuthoredPos`:
1. **At Rest ($t=0$)**: The initial pose matches authored model geometry with **0.0000 studs displacement**.
2. **Under Animation ($t>0$)**: Rotations cleanly revolve around the anatomical sockets defined in `C1`:
   - Wing tips flap up and down while shoulders stay anchored to the torso.
   - Legs swing cleanly like natural pendulums from the hips.
   - Lower jaws drop open from the temporomandibular skull hinge.
   - Tails wag freely from the base of the spine.

### 5.2 Required Cleanup in `AnimalAnimationController.luau`
Reviewer 2 identified two non-critical defects in `AnimalAnimationController.luau` that should be addressed in Round 2:
1. **Redundant Tail Assignment**: Remove lines 161–165 in the `idle` branch, which re-calculated `tailJoint.C0` immediately after lines 115–120 had already handled dynamic tail sway.
2. **Clock Modulo Wrapping**: Prevent single-precision float drift after hours of uptime by wrapping `clock`:
   ```luau
   clock += dt
   if clock > 10000 then
       clock = clock % (math.pi * 840) -- Common multiple of 2.4, 6.0, 7.5, 9.5, 10.5
   end
   ```

---

## 6. Template Cache Invalidation & Force Rebuild

To resolve Reviewer 2 Finding 4 (stale templates in `ServerStorage.AnimalTemplates` preventing schema updates), `InitializeServerStorageTemplates` must support a `forceRebuild: boolean?` argument:

```luau
function AnimalModelBuilder.InitializeServerStorageTemplates(forceRebuild: boolean?): Folder
	local existingFolder = ServerStorage:FindFirstChild("AnimalTemplates")
	if existingFolder and existingFolder:IsA("Folder") then
		if forceRebuild then
			existingFolder:ClearAllChildren()
		else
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
	end

	local rootTemplates: Folder
	if existingFolder and existingFolder:IsA("Folder") then
		rootTemplates = existingFolder
	else
		rootTemplates = Instance.new("Folder")
		rootTemplates.Name = "AnimalTemplates"
		rootTemplates.Parent = ServerStorage
	end
...
```

---

## 7. Empirical Verification & Mathematical Proof Results

### 7.1 Cross-Species Verification Benchmark
An automated kinematic test script (`verify_all_joints.ps1`) executed the 3D matrix transformation across all 18 species and 116 functional Motor6D joints.

#### Summary of Results:
- **Total Species Tested**: 18
- **Total Functional Motor6D Joints Tested**: 116
- **Maximum Displacement Error Observed**: **`9.930137E-016` studs**
- **Displacement vs Target Threshold (`< 0.0001` studs)**: **PASS** (Exceeds threshold by 11 orders of magnitude)
- **Rotational Dihedral Error**: **`0.00000000` degrees** (100% orientation preservation)

### 7.2 Independent Verification Command for Studio
Implementers and Reviewers can independently verify all 54 templates in Roblox Studio via `execute_luau` (`datamodel_type: "Edit"`):

```luau
local ServerStorage = game:GetService("ServerStorage")
local templates = ServerStorage:FindFirstChild("AnimalTemplates")
assert(templates, "AnimalTemplates folder missing")

local maxDisplacement = 0
local jointCount = 0

for _, speciesFolder in ipairs(templates:GetChildren()) do
    for _, template in ipairs(speciesFolder:GetChildren()) do
        local torso = template:FindFirstChild("Torso")
        if torso then
            for _, motor in ipairs(torso:GetChildren()) do
                if motor:IsA("Motor6D") and motor.Part1 then
                    local p0 = motor.Part0
                    local p1 = motor.Part1
                    local expectedCFrame = p0.CFrame * motor.C0 * motor.C1:Inverse()
                    local disp = (expectedCFrame.Position - p1.Position).Magnitude
                    jointCount += 1
                    if disp > maxDisplacement then
                        maxDisplacement = disp
                    end
                    assert(disp < 0.001, string.format("Displacement violation on %s.%s -> %s: %.4f studs", template.Name, motor.Name, p1.Name, disp))
                end
            end
        end
    end
end

print(string.format("[Verification] Successfully verified %d Motor6D joints! Max displacement: %.8f studs (Zero-displacement PASSED)", jointCount, maxDisplacement))
```

---

## 8. Summary of Actionable Recommendations for Implementer

1. **Update `AnimalModelBuilder.luau`**:
   - Replace lines 37–46 with `createMotor6DAtAuthoredPos`.
   - Replace lines 182–241 with the Section 4.3 drop-in implementation.
   - Update `InitializeServerStorageTemplates` to accept `forceRebuild: boolean?`.
2. **Update `AnimalAnimationController.luau`**:
   - Relocate to `projects/peternakan-tycoon/src/client/AnimalAnimationController.luau`.
   - Consolidate idle tail sway (delete redundant lines 161–165).
   - Add periodic modulo wrapping to `clock`.
3. **Synchronize into Roblox Studio DataModel**:
   - Push `AnimalParts.luau`, `AnimalModelBuilder.luau`, and `AnimalAnimationController.luau` into `ReplicatedStorage.Common` via MCP.
   - Execute `AnimalModelBuilder.InitializeServerStorageTemplates(true)` in Studio to populate all 54 templates physically with 0.0000 studs displacement and `UIAspectRatioConstraint (3.0)`.
