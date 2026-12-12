# Architectural Decoupling Plan: Client-Side Procedural Animal Animations & Template Invalidation
**Project**: Ranch Masters — From Farmstead to Dino & Dragon Sanctuary  
**Author**: teamwork_preview_explorer (M1 Round 2 Architecture Explorer)  
**Date**: 2026-10-24  
**Target Milestone**: Milestone 1 Round 2 (M1-R2)  

---

## 1. Executive Summary & Root Cause Analysis

### 1.1 The Failure in Milestone 1
In Milestone 1 Review, Reviewer 2 identified an architectural and performance violation:
1. `AnimalAnimationController.luau` was authored inside `src/shared/`, mapped to `ReplicatedStorage.Common.AnimalAnimationController`.
2. Server services (`AnimalGrowthAndMutationService.luau:122,137` and `EconomyAndShopService.luau:17,75`) directly required `AnimalAnimationController` and invoked `AnimalAnimationController.Attach(animalModel)` on the server.
3. Because `Attach()` connects to `RunService.Heartbeat`, the server was running tight 60 Hz trigonometric calculation loops across all spawned animals. This violates `PROJECT.md:8,133` (which mandates `AnimalAnimationController` in `src/client/`) and `game_dev.md` Rule 9 & Rule 50 (strict prohibition of server-side animation loops and non-authoritative visual computation).
4. Furthermore, `AnimalModelBuilder.InitializeServerStorageTemplates()` lacked a force-rebuild parameter, locking stale templates inside `ServerStorage.AnimalTemplates` and blocking schema and kinematic bugfixes.

### 1.2 Core Architectural Principles for Round 2
1. **Server Authority**: The server is solely responsible for entity lifecycle (instantiating models, managing health/hunger/growth, updating attributes, setting network ownership to `nil`). The server NEVER computes visual animation loops.
2. **Client-Authoritative Visualization**: Procedural Motor6D animations (`RunService.Heartbeat`) run 100% locally on clients. Each client listens to `CollectionService` tag `"RanchAnimal"`.
3. **Decoupled Event-Driven Lifecycle**: When an animal model is parented to Workspace by the server, `CollectionService:GetInstanceAddedSignal("RanchAnimal")` triggers local attachment on every client. When destroyed or untagged, `GetInstanceRemovedSignal` or `Destroying` safely detaches and unbinds heartbeat connections.
4. **Clean Template Invalidation**: `AnimalModelBuilder.InitializeServerStorageTemplates(forceRebuild: boolean?)` allows physical destruction and fresh rebuilding of all 54 templates in `ServerStorage.AnimalTemplates`.

---

## 2. Component Decoupling & Relocation Blueprint

### 2.1 Relocating `AnimalAnimationController.luau`
- **Source**: `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau`
- **Destination**: `projects/peternakan-tycoon/src/client/AnimalAnimationController.luau`
- **Rojo Mapping**: Mapped to `StarterPlayer.StarterPlayerScripts.Client.AnimalAnimationController`.
- **Module Structure**:
  - `AnimalAnimationController.luau` will remain a `--!strict` Luau module exporting:
    ```luau
    function AnimalAnimationController.Attach(animalModel: Model): RBXScriptConnection?
    function AnimalAnimationController.Detach(animalModel: Model): ()
    function AnimalAnimationController.Init(): ()
    ```
  - At the bottom of `src/client/AnimalAnimationController.luau`, top-level auto-initialization executes when required:
    ```luau
    if RunService:IsClient() then
        AnimalAnimationController.Init()
    end
    ```

### 2.2 Client Entry Point Wiring (`src/client/init.client.luau`)
In accordance with the reference project `nasgor-km13` (where `src/client/init.client.luau` acts as the root `LocalScript` client entry point for Rojo):
- Create `src/client/init.client.luau`:
  ```luau
  --!strict
  -- StarterPlayerScripts/Client/init.client.luau
  -- Root client entry point for Ranch Masters: Dino & Dragon Sanctuary Tycoon.

  local RunService = game:GetService("RunService")
  if not RunService:IsClient() then return end

  -- Initialize Procedural Animal Animation Controller
  local AnimalAnimationController = require(script:WaitForChild("AnimalAnimationController"))
  AnimalAnimationController.Init()

  print("[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.")
  ```
- **Rojo Effect**:
  With `default.project.json` containing:
  ```json
  "StarterPlayer": {
    "StarterPlayerScripts": {
      "Client": {
        "$path": "src/client"
      }
    }
  }
  ```
  Rojo automatically compiles `StarterPlayer.StarterPlayerScripts.Client` as a `LocalScript` whose source is `init.client.luau` and whose children are the client modules (`AnimalAnimationController`, `TutorialController`, etc.).

---

## 3. Server-Side Service Decoupling

### 3.1 Changes in `src/server/AnimalGrowthAndMutationService.luau`
Remove all imports and invocations of `AnimalAnimationController`.

#### A. Diff for `TriggerAdulthood` (Lines 120–138):
**Before**:
```luau
	-- Clone Model Dewasa (Adult_<Species>) langsung dari ServerStorage.AnimalTemplates
	local AnimalModelBuilder = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))
	local AnimalAnimationController = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalAnimationController"))

	local adultModel = AnimalModelBuilder.CreateBlockyAnimal({
		Species = species,
		IsBaby = false,
		SpawnCFrame = currentPivot,
		OwnerUserId = ownerId,
		ParentFolder = parentFolder,
	})
	adultModel:SetAttribute("Happiness", happiness)
	adultModel:SetAttribute("Weight", customWeight or config.BaseWeight)

	-- Hapus model anakan lama dan ganti dengan model dewasa yang lengkap dengan SaddleSeat & RidePrompt
	animalModel:Destroy()
	animalModel = adultModel
	AnimalAnimationController.Attach(animalModel)
```

**After**:
```luau
	-- Clone Model Dewasa (Adult_<Species>) langsung dari ServerStorage.AnimalTemplates
	local AnimalModelBuilder = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))

	local adultModel = AnimalModelBuilder.CreateBlockyAnimal({
		Species = species,
		IsBaby = false,
		SpawnCFrame = currentPivot,
		OwnerUserId = ownerId,
		ParentFolder = parentFolder,
	})
	adultModel:SetAttribute("Happiness", happiness)
	adultModel:SetAttribute("Weight", customWeight or config.BaseWeight)

	-- Hapus model anakan lama dan ganti dengan model dewasa yang lengkap dengan SaddleSeat & RidePrompt
	-- Catatan: Animasi prosedural ditangani otomatis secara lokal di sisi client via CollectionService("RanchAnimal")
	animalModel:Destroy()
	animalModel = adultModel
```

### 3.2 Changes in `src/server/EconomyAndShopService.luau`
Remove import at line 17 and invocation at line 75.

#### A. Diff for Imports (Lines 15–18):
**Before**:
```luau
local AnimalConfig = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalConfig"))
local AnimalModelBuilder = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))
local AnimalAnimationController = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalAnimationController"))
local SkillAndRankService = require(script.Parent:WaitForChild("SkillAndRankService"))
```

**After**:
```luau
local AnimalConfig = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalConfig"))
local AnimalModelBuilder = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("AnimalModelBuilder"))
local SkillAndRankService = require(script.Parent:WaitForChild("SkillAndRankService"))
```

#### B. Diff for `BuyAnimal` (Lines 67–76):
**Before**:
```luau
	-- Clone Model dari ServerStorage.AnimalTemplates dan pasang Animasi Prosedural
	local newAnimal = AnimalModelBuilder.CreateBlockyAnimal({
		Species = speciesName,
		IsBaby = true,
		SpawnCFrame = spawnCFrame,
		OwnerUserId = player.UserId,
		ParentFolder = targetPenFolder,
	})
	AnimalAnimationController.Attach(newAnimal)
```

**After**:
```luau
	-- Clone Model dari ServerStorage.AnimalTemplates (otomatis diberi tag "RanchAnimal" untuk client visualizer)
	local newAnimal = AnimalModelBuilder.CreateBlockyAnimal({
		Species = speciesName,
		IsBaby = true,
		SpawnCFrame = spawnCFrame,
		OwnerUserId = player.UserId,
		ParentFolder = targetPenFolder,
	})
```

---

## 4. Client Animation Architecture & CollectionService Lifecycle

### 4.1 CollectionService Binding Architecture
`AnimalModelBuilder.CreateBlockyAnimal` applies `CollectionService:AddTag(model, "RanchAnimal")`. When replicated to clients, `CollectionService` manages the visual lifecycle:

```
[Server]
  AnimalModelBuilder.CreateBlockyAnimal()
    -> Adds Tag "RanchAnimal"
    -> Parents model to plot.AnimalsFolder in Workspace
           │
           │ (Roblox Network Replication)
           ▼
[Each Connected Client]
  CollectionService:GetInstanceAddedSignal("RanchAnimal") fires
           │
           ▼
  AnimalAnimationController.Attach(model)
    ├── Waits for Torso & Humanoid (with 5s safe timeout)
    ├── Resolves RigStyle attribute ("Quadruped", "BipedalDino", etc.)
    ├── Caches initial Motor6D rest poses (initC0)
    ├── Binds RunService.Heartbeat connection (dt)
    └── Connects Destroying event -> Detach()
```

### 4.2 Comprehensive Implementation of `AnimalAnimationController.luau`
```luau
--!strict
-- StarterPlayerScripts/Client/AnimalAnimationController.luau
-- Engine animasi prosedural murni client (trigonometri sin/cos pada Motor6D)
-- Menggunakan CollectionService tag "RanchAnimal" untuk zero-overhead server decoupling.

local AnimalAnimationController = {}

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local attachedModels: { [Model]: boolean } = {}
local activeConnections: { [Model]: RBXScriptConnection } = {}

function AnimalAnimationController.Detach(animalModel: Model): ()
	local conn = activeConnections[animalModel]
	if conn then
		conn:Disconnect()
		activeConnections[animalModel] = nil
	end
	attachedModels[animalModel] = nil
end

function AnimalAnimationController.Attach(animalModel: Model): RBXScriptConnection?
	if attachedModels[animalModel] then
		return activeConnections[animalModel]
	end

	local torso = animalModel:WaitForChild("Torso", 5) :: BasePart?
	local humanoid = animalModel:WaitForChild("Humanoid", 5) :: Humanoid?
	if not torso or not humanoid then
		return nil
	end

	attachedModels[animalModel] = true

	local rigStyle = (animalModel:GetAttribute("RigStyle") :: string?) or "Quadruped"
	local neckJoint = torso:FindFirstChild("NeckJoint") :: Motor6D?
	local tailJoint = torso:FindFirstChild("TailJoint") :: Motor6D?
	local wingLJoint = torso:FindFirstChild("WingLJoint") :: Motor6D?
	local wingRJoint = torso:FindFirstChild("WingRJoint") :: Motor6D?
	local haloJoint = torso:FindFirstChild("HaloJoint") :: Motor6D?
	local leg1Joint = torso:FindFirstChild("Leg1Joint") :: Motor6D?
	local leg2Joint = torso:FindFirstChild("Leg2Joint") :: Motor6D?
	local leg3Joint = torso:FindFirstChild("Leg3Joint") :: Motor6D?
	local leg4Joint = torso:FindFirstChild("Leg4Joint") :: Motor6D?

	local headPart = animalModel:FindFirstChild("Head") :: BasePart?
	local jawJoint = headPart and (headPart:FindFirstChild("JawJoint") :: Motor6D?) or nil

	if not (neckJoint and leg1Joint and leg2Joint) then
		attachedModels[animalModel] = nil
		return nil
	end

	-- Simpan C0 awal seluruh sendi Motor6D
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

	local clock = math.random() * 6.28
	local connection: RBXScriptConnection? = nil

	connection = RunService.Heartbeat:Connect(function(dt: number)
		if not animalModel.Parent then
			AnimalAnimationController.Detach(animalModel)
			return
		end

		clock += dt

		local moveSpeed = humanoid.MoveDirection.Magnitude
		local isMoving = moveSpeed > 0.05
		local isEating = animalModel:GetAttribute("IsEating") == true
		local isFlying = animalModel:GetAttribute("IsFlying") == true

		-- 1. Rotasi Cincin Halo Bintang (Khusus Cosmic Astral Dragon)
		if haloJoint then
			haloJoint.C0 = initHaloC0 * CFrame.Angles(0, clock * 1.4, math.sin(clock * 2.0) * 0.08)
		end

		-- 2. Kepakan Sayap (Khusus Naga, Wyvern, Griffin, Phoenix)
		if wingLJoint and wingRJoint then
			if rigStyle == "WingedQuadruped" or rigStyle == "WingedWyvern" then
				local flapFreq = if isFlying then 9.5 elseif isMoving then 6.0 else 2.2
				local flapAmp = if isFlying then math.rad(42) elseif isMoving then math.rad(26) else math.rad(10)
				local flapAngle = math.sin(clock * flapFreq) * flapAmp
				wingLJoint.C0 = initWingLC0 * CFrame.Angles(0, 0, flapAngle)
				wingRJoint.C0 = initWingRC0 * CFrame.Angles(0, 0, -flapAngle)
			else
				-- Lengan kecil BipedalDino atau sayap Ayam
				local armTwitch = math.sin(clock * 5.0) * math.rad(12)
				wingLJoint.C0 = initWingLC0 * CFrame.Angles(armTwitch, 0, 0)
				wingRJoint.C0 = initWingRC0 * CFrame.Angles(-armTwitch, 0, 0)
			end
		end

		-- 3. Gerakan Rahang Bawah (Auman Dino & Semburan Naga)
		if jawJoint then
			local jawOpen = if isEating
				then math.abs(math.sin(clock * 8.0)) * math.rad(28)
				else math.max(0, math.sin(clock * 1.8) - 0.55) * math.rad(35)
			jawJoint.C0 = initJawC0 * CFrame.Angles(jawOpen, 0, 0)
		end

		-- 4. Goyangan Ekor Dinamis
		if tailJoint then
			local tailFreq = if isMoving or isFlying then 7.5 else 2.4
			local tailYaw = math.sin(clock * tailFreq) * (if isMoving then math.rad(20) else math.rad(8))
			local tailPitch = math.cos(clock * (tailFreq * 0.5)) * math.rad(6)
			tailJoint.C0 = initTailC0 * CFrame.Angles(tailPitch, tailYaw, 0)
		end

		-- 5. State Utama: Makan vs Berjalan/Terbang vs Idle
		if isEating then
			local eatDip = math.sin(clock * 6.5) * 0.16 + 0.36
			neckJoint.C0 = initNeckC0 * CFrame.Angles(-eatDip, 0, 0)

			leg1Joint.C0 = initLeg1C0
			leg2Joint.C0 = initLeg2C0
			if leg3Joint and leg4Joint then
				leg3Joint.C0 = initLeg3C0
				leg4Joint.C0 = initLeg4C0
			end
		elseif isMoving or isFlying then
			local walkFreq = if rigStyle == "BipedalDino" then 10.5 else 11.5
			local swingAmp = if isFlying then math.rad(16) else math.rad(36)
			local swing = math.sin(clock * walkFreq) * swingAmp

			if rigStyle == "BipedalDino" or rigStyle == "WingedWyvern" then
				leg1Joint.C0 = initLeg1C0 * CFrame.Angles(swing, 0, 0)
				leg2Joint.C0 = initLeg2C0 * CFrame.Angles(-swing, 0, 0)
			else
				leg1Joint.C0 = initLeg1C0 * CFrame.Angles(swing, 0, 0)
				leg2Joint.C0 = initLeg2C0 * CFrame.Angles(-swing, 0, 0)
				if leg3Joint and leg4Joint then
					leg3Joint.C0 = initLeg3C0 * CFrame.Angles(-swing, 0, 0)
					leg4Joint.C0 = initLeg4C0 * CFrame.Angles(swing, 0, 0)
				end
			end

			local headBob = math.sin(clock * (walkFreq * 0.5)) * 0.09
			neckJoint.C0 = initNeckC0 * CFrame.Angles(headBob, 0, 0)
		else
			local breath = math.sin(clock * 2.4) * 0.045
			local lookYaw = math.sin(clock * 0.9) * 0.06
			neckJoint.C0 = initNeckC0 * CFrame.Angles(breath, lookYaw, 0)

			if tailJoint then
				local idleTailYaw = math.sin(clock * 2.4) * math.rad(8)
				local idleTailPitch = math.cos(clock * 1.2) * math.rad(4)
				tailJoint.C0 = initTailC0 * CFrame.Angles(idleTailPitch, idleTailYaw, 0)
			end

			leg1Joint.C0 = initLeg1C0
			leg2Joint.C0 = initLeg2C0
			if leg3Joint and leg4Joint then
				leg3Joint.C0 = initLeg3C0
				leg4Joint.C0 = initLeg4C0
			end
		end
	end)

	activeConnections[animalModel] = connection
	animalModel.Destroying:Connect(function()
		AnimalAnimationController.Detach(animalModel)
	end)

	return connection
end

local isInitialized = false
function AnimalAnimationController.Init(): ()
	if isInitialized then return end
	isInitialized = true

	local function onInstanceAdded(inst: Instance)
		if inst:IsA("Model") then
			task.spawn(AnimalAnimationController.Attach, inst)
		end
	end

	local function onInstanceRemoved(inst: Instance)
		if inst:IsA("Model") then
			AnimalAnimationController.Detach(inst)
		end
	end

	for _, inst in ipairs(CollectionService:GetTagged("RanchAnimal")) do
		onInstanceAdded(inst)
	end
	CollectionService:GetInstanceAddedSignal("RanchAnimal"):Connect(onInstanceAdded)
	CollectionService:GetInstanceRemovedSignal("RanchAnimal"):Connect(onInstanceRemoved)
end

if RunService:IsClient() then
	AnimalAnimationController.Init()
end

return AnimalAnimationController
```

---

## 5. Template Invalidation Architecture in `AnimalModelBuilder.luau`

### 5.1 Root Cause of Stale Template Retention
In `AnimalModelBuilder.luau` lines 509–522:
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
			return existingFolder -- SHORT CIRCUITS: Never updates stale models
		end
	end
```
Because `ServerStorage.AnimalTemplates` contained 54 legacy models (with `AspectRatio = 3.2`, missing `IncubatePrompt`, and displaced Motor6D joints), `hasAll` evaluated to `true`, instantly returning the stale models without applying any updates.

### 5.2 Corrected Signature and Purge Logic
Add `forceRebuild: boolean?` to `InitializeServerStorageTemplates`. When `forceRebuild == true`, explicitly destroy `existingFolder` and rebuild all 54 templates from the ground up:

```luau
function AnimalModelBuilder.InitializeServerStorageTemplates(forceRebuild: boolean?): Folder
	local existingFolder = ServerStorage:FindFirstChild("AnimalTemplates")
	
	-- FORCE REBUILD PURGE: If forceRebuild is requested and existing folder exists, destroy it completely
	if forceRebuild and existingFolder then
		existingFolder:Destroy()
		existingFolder = nil
	end

	if not forceRebuild and existingFolder and existingFolder:IsA("Folder") then
		local hasAll = true
		for speciesName, _ in pairs(AnimalConfig.Species) do
			local sf = existingFolder:FindFirstChild(speciesName)
			if not sf 
				or not sf:FindFirstChild("Baby_" .. speciesName) 
				or not sf:FindFirstChild("Adult_" .. speciesName) 
				or not sf:FindFirstChild("Egg_" .. speciesName) 
			then
				hasAll = false
				break
			end
		end
		if hasAll then
			return existingFolder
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

	local count = 0
	for speciesName, _ in pairs(AnimalConfig.Species) do
		local speciesFolder = rootTemplates:FindFirstChild(speciesName) :: Folder?
		if not speciesFolder then
			speciesFolder = Instance.new("Folder")
			speciesFolder.Name = speciesName
			speciesFolder.Parent = rootTemplates
		end

		-- 1. Template Anakan (Baby_<Species>)
		local babyName = "Baby_" .. speciesName
		local existingBaby = speciesFolder:FindFirstChild(babyName)
		if existingBaby and forceRebuild then
			existingBaby:Destroy()
			existingBaby = nil
		end
		if not existingBaby then
			local babyTemplate = AnimalModelBuilder.BuildAnimalModel(speciesName, true)
			babyTemplate.Parent = speciesFolder
			count += 1
		end

		-- 2. Template Dewasa (Adult_<Species>)
		local adultName = "Adult_" .. speciesName
		local existingAdult = speciesFolder:FindFirstChild(adultName)
		if existingAdult and forceRebuild then
			existingAdult:Destroy()
			existingAdult = nil
		end
		if not existingAdult then
			local adultTemplate = AnimalModelBuilder.BuildAnimalModel(speciesName, false)
			adultTemplate.Parent = speciesFolder
			count += 1
		end

		-- 3. Template Telur / Fosil (Egg_<Species>)
		local eggName = "Egg_" .. speciesName
		local existingEgg = speciesFolder:FindFirstChild(eggName)
		if existingEgg and forceRebuild then
			existingEgg:Destroy()
			existingEgg = nil
		end
		if not existingEgg then
			local eggTemplate = AnimalModelBuilder.BuildEggModel(speciesName)
			eggTemplate.Parent = speciesFolder
			count += 1
		end
	end

	print(string.format("[AnimalModelBuilder] Sukses menginisialisasi 54 Model Template (18 Spesies) di ServerStorage.AnimalTemplates! (Baru dibuat: %d)", count))
	return rootTemplates
end
```

---

## 6. Kinematic Rigging Bind Pose Mathematical Specification

### 6.1 Mathematical Theorem for Motor6D Alignment
In Roblox Motor6D kinematics:
$$\text{Part1.CFrame} = \text{Part0.CFrame} \times C0 \times C1^{-1} \times \text{Transform}$$
At rest pose ($\text{Transform} = \text{CFrame.identity}$):
$$\text{Part1.CFrame} = \text{Part0.CFrame} \times C0 \times C1^{-1}$$
Therefore, to prevent part snapping/displacement:
$$C0 \times C1^{-1} \equiv \text{Part0.CFrame}^{-1} \times \text{Part1.CFrame} \equiv \text{Part0.CFrame:ToObjectSpace(Part1.CFrame)}$$

If a joint pivot frame $J$ in world coordinates is chosen:
$$C0 = \text{Part0.CFrame:ToObjectSpace}(J)$$
$$C1 = \text{Part1.CFrame:ToObjectSpace}(J)$$
Then:
$$C0 \times C1^{-1} = (\text{Part0}^{-1} \cdot J) \cdot (J^{-1} \cdot \text{Part1}) = \text{Part0}^{-1} \cdot \text{Part1} = \text{Part0.CFrame:ToObjectSpace(Part1.CFrame)}$$
This holds true with **zero mathematical displacement ($< 0.0001\text{ studs}$)** regardless of part size or aspect ratio.

### 6.2 Formula Definitions for `AnimalModelBuilder.luau`

| Joint Name | Part0 | Part1 | Joint World Pivot $J$ | Resulting Invariant |
|---|---|---|---|---|
| `NeckJoint` | `Torso` | `Head` | `head.CFrame * CFrame.new(0, -head.Size.Y * 0.35, head.Size.Z * 0.25)` | $C0 \times C1^{-1} = \text{Torso:ToObjectSpace(Head)}$ |
| `JawJoint` | `Head` | `LowerJaw` | `lowerJaw.CFrame * CFrame.new(0, lowerJaw.Size.Y * 0.3, lowerJaw.Size.Z * 0.35)` | $C0 \times C1^{-1} = \text{Head:ToObjectSpace(LowerJaw)}$ |
| `TailJoint` | `Torso` | `Tail` | `primaryTail.CFrame * CFrame.new(0, 0, -primaryTail.Size.Z * 0.45)` | $C0 \times C1^{-1} = \text{Torso:ToObjectSpace(Tail)}$ |
| `WingLJoint` | `Torso` | `WingL` | `wingL.CFrame * CFrame.new(wingL.Size.X * 0.45, 0, 0)` | $C0 \times C1^{-1} = \text{Torso:ToObjectSpace(WingL)}$ |
| `WingRJoint` | `Torso` | `WingR` | `wingR.CFrame * CFrame.new(-wingR.Size.X * 0.45, 0, 0)` | $C0 \times C1^{-1} = \text{Torso:ToObjectSpace(WingR)}$ |
| `Leg[1..4]Joint` | `Torso` | `Leg[1..4]` | `leg.CFrame * CFrame.new(0, leg.Size.Y * 0.45, 0)` | $C0 \times C1^{-1} = \text{Torso:ToObjectSpace(Leg)}$ |
| `HaloJoint` | `Torso` | `AstralHalo` | `halo.CFrame` | $C0 \times C1^{-1} = \text{Torso:ToObjectSpace(Halo)}$ |

---

## 7. Configuration & Tooling Updates

### 7.1 `tools/build-gdd-pages.mjs`
Update documentation reflections to match decoupled architecture:
1. **Line 282**:
   - Change:
     ```html
     <li><strong>Spawn Cepat via <code>:Clone()</code>:</strong> Ketika pemain membeli hewan, menetaskan telur, atau hewan bertumbuh dewasa, server langsung meng-clone (<code>:Clone()</code>) objek <code>Model</code> dari <code>ServerStorage.AnimalTemplates</code> ke <code>Workspace</code> dan menempelkan <code>AnimalAnimationController.Attach(model)</code>.</li>
     ```
   - To:
     ```html
     <li><strong>Spawn Cepat via <code>:Clone()</code>:</strong> Ketika pemain membeli hewan, menetaskan telur, atau hewan bertumbuh dewasa, server meng-clone (<code>:Clone()</code>) objek <code>Model</code> dari <code>ServerStorage.AnimalTemplates</code> ke <code>Workspace</code> dengan tag <code>CollectionService("RanchAnimal")</code>. Seluruh animasi prosedural (gerak, napas, kepakan sayap, rahang) digerakkan secara lokal di sisi client oleh <code>AnimalAnimationController.luau</code> tanpa membebani CPU server.</li>
     ```
2. **Line 937**:
   - Change:
     ```html
     <span class="file-path">ReplicatedStorage/Common/AnimalAnimationController.luau</span>
     ```
   - To:
     ```html
     <span class="file-path">StarterPlayer/StarterPlayerScripts/Client/AnimalAnimationController.luau</span>
     ```
3. **Line 1093**:
   - Change:
     ```markdown
     - Saat hewan dibeli, menetas, atau tumbuh dewasa, server melakukan `:Clone()` langsung dari `ServerStorage.AnimalTemplates` dan menggerakkannya dengan `AnimalAnimationController.luau`.
     ```
   - To:
     ```markdown
     - Saat hewan dibeli, menetas, atau tumbuh dewasa, server melakukan `:Clone()` langsung dari `ServerStorage.AnimalTemplates` ke `Workspace` dengan tag `CollectionService("RanchAnimal")`, dan client menjalankan animasi prosedural lokal via `AnimalAnimationController.luau`.
     ```

### 7.2 `default.project.json`
- `default.project.json` already contains:
  ```json
  "StarterPlayer": {
    "StarterPlayerScripts": {
      "Client": {
        "$path": "src/client"
      }
    }
  }
  ```
- Placing `init.client.luau` and `AnimalAnimationController.luau` inside `src/client/` is completely compatible with this configuration and requires no schema modifications to `default.project.json`.

---

## 8. Implementation & Verification Roadmap for Round 2

### 8.1 Action Steps for Implementation Worker:
1. **Filesystem Refactoring**:
   - Move `projects/peternakan-tycoon/src/shared/AnimalAnimationController.luau` to `projects/peternakan-tycoon/src/client/AnimalAnimationController.luau`.
   - Create `projects/peternakan-tycoon/src/client/init.client.luau`.
   - Update `src/server/AnimalGrowthAndMutationService.luau` (remove `AnimalAnimationController` require & call).
   - Update `src/server/EconomyAndShopService.luau` (remove `AnimalAnimationController` require & call).
   - Update `src/shared/AnimalModelBuilder.luau`:
     - Add `forceRebuild: boolean?` to `InitializeServerStorageTemplates`.
     - Implement exact $C0, C1$ kinematics matching `part0.CFrame:ToObjectSpace(jointWorldCFrame)`.
     - Ensure `UIAspectRatioConstraint.AspectRatio == 3.0` and `PromptAttachment.RequiresLineOfSight = false`.
   - Update `tools/build-gdd-pages.mjs` lines 282, 937, 1093.

2. **Roblox Studio DataModel Synchronization via MCP (`execute_luau`, `datamodel_type: "Edit"`)**:
   - Sync `src/shared/AnimalParts.luau` into `ReplicatedStorage.Common.AnimalParts`.
   - Sync `src/shared/AnimalModelBuilder.luau` into `ReplicatedStorage.Common.AnimalModelBuilder`.
   - Sync `src/client/AnimalAnimationController.luau` into `StarterPlayer.StarterPlayerScripts.Client.AnimalAnimationController`.
   - Sync `src/client/init.client.luau` into `StarterPlayer.StarterPlayerScripts.Client.init` (or update `Client` LocalScript).
   - Execute Luau migration script in Studio Edit mode:
     ```luau
     local AnimalModelBuilder = require(game:GetService("ReplicatedStorage").Common.AnimalModelBuilder)
     AnimalModelBuilder.InitializeServerStorageTemplates(true)
     ```

3. **Validation & Quality Gate**:
   - Verify 54 templates in `ServerStorage.AnimalTemplates`:
     - Count = 54 (18 Baby, 18 Adult, 18 Egg).
     - Every model has tag `"RanchAnimal"`.
     - Every Adult/Baby has `UIAspectRatioConstraint.AspectRatio == 3.0`.
     - Every Egg has `PromptAttachment` with `IncubatePrompt`.
     - Joint displacement $\Delta < 0.001\text{ studs}$.
   - Verify server scripts have 0 references to `AnimalAnimationController`.
   - Verify client receives and animates animals via `CollectionService`.
