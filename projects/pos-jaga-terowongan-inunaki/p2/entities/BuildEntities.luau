--!strict
-- BuildEntities.luau
-- 100% Native Roblox Studio Classic R6 Builder for all 6 Place 2 NPCs & Entities
-- Place 2: Pos Jaga: Terowongan Inunaki
--
-- Builds authentic Classic R6 Humanoid rigs (Head, Torso, Left Arm, Right Arm,
-- Left Leg, Right Leg, HumanoidRootPart + canonical 6 Motor6D joints) using
-- exclusively Roblox-native Parts, SpecialMeshes, WeldConstraints, ParticleEmitters,
-- PointLights, and ProximityPrompts matching approved concept art sheets:
--   - p2_npc_friendly_r6.jpg (NPC_KakekGenji, NPC_TurisRina)
--   - p2_entities_horror_boss_r6.jpg (Ent_PenjagaBayangan, Ent_WargaBerkabut,
--     Ent_ManifestasiSOS, Boss_SesepuhInunaki)
--
-- Places clean templates in ServerStorage.InunakiEntities and active instances in
-- Workspace.InunakiComplex.Entities.

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

-- ============================================================================
-- HELPERS
-- ============================================================================

local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function makePart(props: {
	Name: string,
	Size: Vector3,
	Color: Color3,
	Material: Enum.Material?,
	Transparency: number?,
	Shape: Enum.PartType?,
	CanCollide: boolean?,
	Massless: boolean?,
	Anchored: boolean?,
	CastShadow: boolean?,
	Reflectance: number?,
}): Part
	local p = Instance.new("Part")
	p.Name = props.Name
	p.Size = props.Size
	p.Color = props.Color
	p.Material = props.Material or Enum.Material.SmoothPlastic
	p.Transparency = props.Transparency or 0
	if props.Shape then
		p.Shape = props.Shape
	end
	p.CanCollide = if props.CanCollide ~= nil then props.CanCollide else false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = if props.Massless ~= nil then props.Massless else true
	p.Anchored = if props.Anchored ~= nil then props.Anchored else false
	p.CastShadow = if props.CastShadow ~= nil then props.CastShadow else true
	p.Reflectance = props.Reflectance or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function weldPart(part0: BasePart, part1: BasePart): WeldConstraint
	local w = Instance.new("WeldConstraint")
	w.Part0 = part0
	w.Part1 = part1
	w.Parent = part1
	return w
end

type DecorOpts = {
	Material: Enum.Material?,
	Transparency: number?,
	Shape: Enum.PartType?,
	MeshType: Enum.MeshType?,
	MeshScale: Vector3?,
	CastShadow: boolean?,
	Reflectance: number?,
	Wedge: boolean?,
}

local function addDecor(
	detailsFolder: Folder,
	parentPart: BasePart,
	name: string,
	size: Vector3,
	offsetCF: CFrame,
	color: Color3,
	opts: DecorOpts?
): BasePart
	local o: DecorOpts = opts or {}
	local p: BasePart
	if o.Wedge then
		local w = Instance.new("WedgePart")
		w.Name = name
		w.Size = size
		w.Color = color
		w.Material = o.Material or Enum.Material.SmoothPlastic
		w.Transparency = o.Transparency or 0
		w.CanCollide = false
		w.CanTouch = false
		w.CanQuery = false
		w.Massless = true
		w.Anchored = false
		w.CastShadow = if o.CastShadow ~= nil then o.CastShadow else true
		w.Reflectance = o.Reflectance or 0
		w.TopSurface = Enum.SurfaceType.Smooth
		w.BottomSurface = Enum.SurfaceType.Smooth
		p = w
	else
		p = makePart({
			Name = name,
			Size = size,
			Color = color,
			Material = o.Material,
			Transparency = o.Transparency,
			Shape = o.Shape,
			CanCollide = false,
			Massless = true,
			Anchored = false,
			CastShadow = o.CastShadow,
			Reflectance = o.Reflectance,
		})
	end

	if o.MeshType then
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = o.MeshType
		if o.MeshScale then
			sm.Scale = o.MeshScale
		end
		sm.Parent = p
	end

	p.CFrame = parentPart.CFrame * offsetCF
	p.Parent = detailsFolder
	weldPart(parentPart, p)
	return p
end

type R6Rig = {
	Model: Model,
	Details: Folder,
	Humanoid: Humanoid,
	HRP: Part,
	Torso: Part,
	Head: Part,
	LeftArm: Part,
	RightArm: Part,
	LeftLeg: Part,
	RightLeg: Part,
	Scale: number,
}

-- Builds an authentic Classic R6 Humanoid skeleton with canonical Motor6D C0/C1
local function createClassicR6(config: {
	Name: string,
	Archetype: string,
	Scale: number?,
	AnchoredRoot: boolean,
	WalkSpeed: number,
	HeadColor: Color3,
	TorsoColor: Color3,
	ArmColor: Color3,
	LegColor: Color3,
	TorsoMaterial: Enum.Material?,
	ArmMaterial: Enum.Material?,
	LegMaterial: Enum.Material?,
	HeadMaterial: Enum.Material?,
	DisplayName: string?,
}): R6Rig
	local s = config.Scale or 1.0

	local model = Instance.new("Model")
	model.Name = config.Name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:SetAttribute("Archetype", config.Archetype)
	model:SetAttribute("RigScale", s)
	model:SetAttribute("EntityState", "Idle")
	model:SetAttribute("AnimState", "Idle")

	local originCF = CFrame.new(0, 3.0 * s, 0)

	local hrp = makePart({
		Name = "HumanoidRootPart",
		Size = Vector3.new(2 * s, 2 * s, 1 * s),
		Color = Color3.fromRGB(163, 162, 165),
		Transparency = 1,
		CanCollide = false,
		Massless = false,
		Anchored = config.AnchoredRoot,
		CastShadow = false,
	})
	hrp.CanQuery = true
	hrp.CFrame = originCF
	hrp.Parent = model

	local torso = makePart({
		Name = "Torso",
		Size = Vector3.new(2 * s, 2 * s, 1 * s),
		Color = config.TorsoColor,
		Material = config.TorsoMaterial or Enum.Material.Fabric,
		CanCollide = true,
		Massless = false,
		Anchored = false,
	})
	torso.CanTouch = true
	torso.CanQuery = true
	torso.CFrame = originCF
	torso.Parent = model

	local head = makePart({
		Name = "Head",
		Size = Vector3.new(2 * s, 1 * s, 1 * s),
		Color = config.HeadColor,
		Material = config.HeadMaterial or Enum.Material.SmoothPlastic,
		CanCollide = true,
		Massless = false,
		Anchored = false,
	})
	head.CanQuery = true
	head.CFrame = originCF * CFrame.new(0, 1.5 * s, 0)
	local headMesh = Instance.new("SpecialMesh")
	headMesh.MeshType = Enum.MeshType.Head
	headMesh.Scale = Vector3.new(1.25, 1.25, 1.25)
	headMesh.Parent = head
	head.Parent = model

	local leftArm = makePart({
		Name = "Left Arm",
		Size = Vector3.new(1 * s, 2 * s, 1 * s),
		Color = config.ArmColor,
		Material = config.ArmMaterial or Enum.Material.Fabric,
		CanCollide = false,
		Massless = false,
		Anchored = false,
	})
	leftArm.CFrame = originCF * CFrame.new(-1.5 * s, 0, 0)
	leftArm.Parent = model

	local rightArm = makePart({
		Name = "Right Arm",
		Size = Vector3.new(1 * s, 2 * s, 1 * s),
		Color = config.ArmColor,
		Material = config.ArmMaterial or Enum.Material.Fabric,
		CanCollide = false,
		Massless = false,
		Anchored = false,
	})
	rightArm.CFrame = originCF * CFrame.new(1.5 * s, 0, 0)
	rightArm.Parent = model

	local leftLeg = makePart({
		Name = "Left Leg",
		Size = Vector3.new(1 * s, 2 * s, 1 * s),
		Color = config.LegColor,
		Material = config.LegMaterial or Enum.Material.Fabric,
		CanCollide = false,
		Massless = false,
		Anchored = false,
	})
	leftLeg.CFrame = originCF * CFrame.new(-0.5 * s, -2 * s, 0)
	leftLeg.Parent = model

	local rightLeg = makePart({
		Name = "Right Leg",
		Size = Vector3.new(1 * s, 2 * s, 1 * s),
		Color = config.LegColor,
		Material = config.LegMaterial or Enum.Material.Fabric,
		CanCollide = false,
		Massless = false,
		Anchored = false,
	})
	rightLeg.CFrame = originCF * CFrame.new(0.5 * s, -2 * s, 0)
	rightLeg.Parent = model

	-- Canonical Roblox Classic R6 Motor6D orientations
	local rotRoot = CFrame.Angles(-math.pi / 2, 0, math.pi)
	local rotRight = CFrame.Angles(0, math.pi / 2, 0)
	local rotLeft = CFrame.Angles(0, -math.pi / 2, 0)

	local function makeMotor(parent: BasePart, name: string, p0: BasePart, p1: BasePart, c0: CFrame, c1: CFrame)
		local m = Instance.new("Motor6D")
		m.Name = name
		m.Part0 = p0
		m.Part1 = p1
		m.C0 = c0
		m.C1 = c1
		m.Parent = parent
		return m
	end

	makeMotor(hrp, "RootJoint", hrp, torso, rotRoot, rotRoot)
	makeMotor(torso, "Neck", torso, head, CFrame.new(0, 1 * s, 0) * rotRoot, CFrame.new(0, -0.5 * s, 0) * rotRoot)
	makeMotor(torso, "Right Shoulder", torso, rightArm, CFrame.new(1 * s, 0.5 * s, 0) * rotRight, CFrame.new(-0.5 * s, 0.5 * s, 0) * rotRight)
	makeMotor(torso, "Left Shoulder", torso, leftArm, CFrame.new(-1 * s, 0.5 * s, 0) * rotLeft, CFrame.new(0.5 * s, 0.5 * s, 0) * rotLeft)
	makeMotor(torso, "Right Hip", torso, rightLeg, CFrame.new(1 * s, -1 * s, 0) * rotRight, CFrame.new(0.5 * s, 1 * s, 0) * rotRight)
	makeMotor(torso, "Left Hip", torso, leftLeg, CFrame.new(-1 * s, -1 * s, 0) * rotLeft, CFrame.new(-0.5 * s, 1 * s, 0) * rotLeft)

	-- Classic R6 Humanoid
	local hum = Instance.new("Humanoid")
	hum.Name = "Humanoid"
	hum.RigType = Enum.HumanoidRigType.R6
	-- Classic R6 HipHeight: Roblox R6 already computes (LeftLeg.Size.Y + 0.5 * HRP.Size.Y + HipHeight).
	-- For uniformly scaled R6 rigs (e.g. Boss s=1.25 -> 2.5 + 1.25 = 3.75 = 3*s), HipHeight MUST be 0 so feet sit flush on Y=0.
	hum.HipHeight = 0
	hum.WalkSpeed = config.WalkSpeed
	hum.JumpPower = 0
	hum.JumpHeight = 0
	hum.AutoRotate = true
	hum.MaxHealth = math.huge
	hum.Health = math.huge
	hum.BreakJointsOnDeath = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.DisplayName = config.DisplayName or config.Name
	hum.Parent = model

	-- Disable states that cause unwanted NPC flopping
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Flying, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)

	local animator = Instance.new("Animator")
	animator.Name = "Animator"
	animator.Parent = hum

	local bodyColors = Instance.new("BodyColors")
	bodyColors.HeadColor3 = config.HeadColor
	bodyColors.TorsoColor3 = config.TorsoColor
	bodyColors.LeftArmColor3 = config.ArmColor
	bodyColors.RightArmColor3 = config.ArmColor
	bodyColors.LeftLegColor3 = config.LegColor
	bodyColors.RightLegColor3 = config.LegColor
	bodyColors.Parent = model

	local details = Instance.new("Folder")
	details.Name = "Details"
	details.Parent = model

	model.PrimaryPart = hrp

	CollectionService:AddTag(model, "InunakiEntity")
	CollectionService:AddTag(model, "NPC")

	return {
		Model = model,
		Details = details,
		Humanoid = hum,
		HRP = hrp,
		Torso = torso,
		Head = head,
		LeftArm = leftArm,
		RightArm = rightArm,
		LeftLeg = leftLeg,
		RightLeg = rightLeg,
		Scale = s,
	}
end

-- ============================================================================
-- 1. NPC_KakekGenji — Friendly Veteran Guard (R02)
-- Reference: p2_npc_friendly_r6.jpg (left)
-- Red baseball cap, grey hair & full beard, weathered oil-stained grey coveralls,
-- white undershirt V-collar, work boots, dirty oil rag in left hand.
-- ============================================================================
local function buildKakekGenji(): Model
	local skin = Color3.fromRGB(224, 180, 144)
	local coverall = Color3.fromRGB(114, 120, 126)
	local coverallDark = Color3.fromRGB(88, 94, 100)
	local grease = Color3.fromRGB(58, 54, 48)
	local beardGrey = Color3.fromRGB(182, 184, 188)
	local capRed = Color3.fromRGB(184, 42, 36)
	local capRedDark = Color3.fromRGB(142, 30, 26)
	local bootDark = Color3.fromRGB(46, 42, 40)

	local rig = createClassicR6({
		Name = "NPC_KakekGenji",
		Archetype = "NPC_KakekGenji",
		Scale = 1.0,
		AnchoredRoot = true,
		WalkSpeed = 0,
		HeadColor = skin,
		TorsoColor = coverall,
		ArmColor = coverall,
		LegColor = coverall,
		DisplayName = "Kakek Genji",
	})
	rig.Model:SetAttribute("Faction", "Friendly")
	rig.Model:SetAttribute("IsHostile", false)
	rig.Model:SetAttribute("ActiveDays", "1-7")
	rig.Model:SetAttribute("InteractId", "NPC_KakekGenji")

	local d = rig.Details
	local head, torso = rig.Head, rig.Torso
	local lArm, rArm = rig.LeftArm, rig.RightArm
	local lLeg, rLeg = rig.LeftLeg, rig.RightLeg

	-- Warm wrinkled face (eyes, grey eyebrows, gentle nose, kind smile)
	addDecor(d, head, "EyeL", Vector3.new(0.11, 0.13, 0.05), CFrame.new(-0.20, 0.09, -0.61), Color3.fromRGB(38, 30, 26))
	addDecor(d, head, "EyeR", Vector3.new(0.11, 0.13, 0.05), CFrame.new(0.20, 0.09, -0.61), Color3.fromRGB(38, 30, 26))
	addDecor(d, head, "EyeShineL", Vector3.new(0.04, 0.04, 0.04), CFrame.new(-0.18, 0.12, -0.635), Color3.fromRGB(245, 245, 245))
	addDecor(d, head, "EyeShineR", Vector3.new(0.04, 0.04, 0.04), CFrame.new(0.22, 0.12, -0.635), Color3.fromRGB(245, 245, 245))
	addDecor(d, head, "BrowL", Vector3.new(0.22, 0.07, 0.06), CFrame.new(-0.21, 0.22, -0.61) * CFrame.Angles(0, 0, math.rad(7)), beardGrey)
	addDecor(d, head, "BrowR", Vector3.new(0.22, 0.07, 0.06), CFrame.new(0.21, 0.22, -0.61) * CFrame.Angles(0, 0, math.rad(-7)), beardGrey)
	addDecor(d, head, "Smile", Vector3.new(0.24, 0.05, 0.05), CFrame.new(0, -0.22, -0.63), Color3.fromRGB(110, 62, 52))

	-- Full trimmed grey beard, mustache & side hair tufts
	addDecor(d, head, "Mustache", Vector3.new(0.42, 0.12, 0.10), CFrame.new(0, -0.14, -0.61), beardGrey, { Material = Enum.Material.Fabric })
	addDecor(d, head, "BeardChin", Vector3.new(0.76, 0.34, 0.28), CFrame.new(0, -0.38, -0.50), beardGrey, { Material = Enum.Material.Fabric })
	addDecor(d, head, "BeardJawL", Vector3.new(0.22, 0.44, 0.62), CFrame.new(-0.56, -0.24, -0.16), beardGrey, { Material = Enum.Material.Fabric })
	addDecor(d, head, "BeardJawR", Vector3.new(0.22, 0.44, 0.62), CFrame.new(0.56, -0.24, -0.16), beardGrey, { Material = Enum.Material.Fabric })
	addDecor(d, head, "HairBack", Vector3.new(1.18, 0.52, 0.30), CFrame.new(0, -0.02, 0.50), beardGrey, { Material = Enum.Material.Fabric })

	-- Red Baseball Cap (crown + curved visor + top button)
	addDecor(d, head, "CapCrown", Vector3.new(1.34, 0.52, 1.34), CFrame.new(0, 0.44, 0.02), capRed, {
		Material = Enum.Material.Fabric,
		MeshType = Enum.MeshType.Sphere,
		MeshScale = Vector3.new(1.02, 1.15, 1.02),
	})
	addDecor(d, head, "CapBand", Vector3.new(0.16, 1.32, 1.32), CFrame.new(0, 0.30, 0.02) * CFrame.Angles(0, 0, math.pi / 2), capRedDark, {
		Material = Enum.Material.Fabric,
		Shape = Enum.PartType.Cylinder,
	})
	addDecor(d, head, "CapBrim", Vector3.new(1.12, 0.08, 0.72), CFrame.new(0, 0.28, -0.82) * CFrame.Angles(math.rad(-10), 0, 0), capRed, {
		Material = Enum.Material.Fabric,
	})
	addDecor(d, head, "CapButton", Vector3.new(0.14, 0.08, 0.14), CFrame.new(0, 0.72, 0.02), capRedDark, { Shape = Enum.PartType.Ball })

	-- Torso Coveralls details (white V-neck undershirt, collar flaps, center placket, pockets, name patch, oil stains)
	addDecor(d, torso, "WhiteUndershirt", Vector3.new(0.54, 0.34, 0.06), CFrame.new(0, 0.84, -0.505), Color3.fromRGB(228, 226, 220), { Material = Enum.Material.Fabric })
	addDecor(d, torso, "CollarL", Vector3.new(0.38, 0.26, 0.14), CFrame.new(-0.40, 0.90, -0.48) * CFrame.Angles(0, 0, math.rad(-18)), coverallDark, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "CollarR", Vector3.new(0.38, 0.26, 0.14), CFrame.new(0.40, 0.90, -0.48) * CFrame.Angles(0, 0, math.rad(18)), coverallDark, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "FrontPlacket", Vector3.new(0.14, 1.66, 0.04), CFrame.new(0, -0.14, -0.51), coverallDark, { Material = Enum.Material.Fabric })
	for i = 0, 3 do
		addDecor(d, torso, "Btn" .. tostring(i), Vector3.new(0.05, 0.08, 0.08), CFrame.new(0, 0.45 - i * 0.36, -0.525) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(48, 48, 52), { Shape = Enum.PartType.Cylinder })
	end
	addDecor(d, torso, "ChestPocketL", Vector3.new(0.48, 0.44, 0.06), CFrame.new(-0.50, 0.26, -0.515), coverallDark, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ChestPocketR", Vector3.new(0.48, 0.44, 0.06), CFrame.new(0.50, 0.26, -0.515), coverallDark, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "NamePatch", Vector3.new(0.40, 0.14, 0.05), CFrame.new(0.50, 0.56, -0.515), Color3.fromRGB(226, 222, 210))
	addDecor(d, torso, "WaistSeam", Vector3.new(2.04, 0.16, 1.05), CFrame.new(0, -0.78, 0), coverallDark, { Material = Enum.Material.Fabric })
	-- Weathered oil/grease smudges
	addDecor(d, torso, "GreaseChest", Vector3.new(0.46, 0.36, 0.03), CFrame.new(-0.34, -0.26, -0.515), grease, { Transparency = 0.28 })
	addDecor(d, torso, "GreaseHip", Vector3.new(0.52, 0.30, 0.03), CFrame.new(0.42, -0.44, -0.515), grease, { Transparency = 0.35 })

	-- Rolled sleeve cuffs + exposed peach forearms/hands
	for _, arm in ipairs({ lArm, rArm }) do
		addDecor(d, arm, "SleeveCuff", Vector3.new(1.06, 0.16, 1.06), CFrame.new(0, -0.34, 0), coverallDark, { Material = Enum.Material.Fabric })
		addDecor(d, arm, "HandSkin", Vector3.new(1.02, 0.56, 1.02), CFrame.new(0, -0.72, 0), skin)
	end
	addDecor(d, rArm, "ArmGrease", Vector3.new(0.38, 0.34, 0.04), CFrame.new(0, 0.12, -0.51), grease, { Transparency = 0.35 })

	-- Draped oil-stained beige cloth rag (KainOli) in Left Hand
	addDecor(d, lArm, "KainOliMain", Vector3.new(0.52, 0.72, 0.34), CFrame.new(-0.08, -1.04, -0.18) * CFrame.Angles(math.rad(14), math.rad(10), math.rad(-12)), Color3.fromRGB(186, 176, 154), { Material = Enum.Material.Fabric })
	addDecor(d, lArm, "KainOliTail", Vector3.new(0.36, 0.54, 0.18), CFrame.new(-0.18, -1.36, -0.24) * CFrame.Angles(math.rad(18), 0, math.rad(-20)), Color3.fromRGB(168, 158, 138), { Material = Enum.Material.Fabric })
	addDecor(d, lArm, "KainOliStain", Vector3.new(0.32, 0.34, 0.36), CFrame.new(-0.06, -1.10, -0.18), grease, { Transparency = 0.25 })

	-- Legs: grease stains on knees + dark work boots
	for _, leg in ipairs({ lLeg, rLeg }) do
		addDecor(d, leg, "WorkBoot", Vector3.new(1.06, 0.48, 1.12), CFrame.new(0, -0.76, -0.04), bootDark, { Material = Enum.Material.Leather })
		addDecor(d, leg, "BootSole", Vector3.new(1.08, 0.12, 1.16), CFrame.new(0, -0.94, -0.04), Color3.fromRGB(28, 26, 26))
	end
	addDecor(d, lLeg, "KneeGrease", Vector3.new(0.48, 0.38, 0.04), CFrame.new(0, 0.12, -0.51), grease, { Transparency = 0.32 })

	-- Dialogue ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TalkPrompt"
	prompt.ActionText = "Bicara"
	prompt.ObjectText = "Kakek Genji"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("InteractId", "NPC_KakekGenji")
	prompt.Parent = torso

	return rig.Model
end

-- ============================================================================
-- 2. NPC_TurisRina — Lost Tourist Survivor (H2 @ R02, H6 @ R12 -> R02 Escort)
-- Reference: p2_npc_friendly_r6.jpg (center)
-- Chestnut-brown hair, orange/red plaid scarf, cream double-breasted trench coat,
-- vintage silver/black camera on chest strap, folded paper map in left hand.
-- ============================================================================
local function buildTurisRina(): Model
	local skin = Color3.fromRGB(238, 198, 168)
	local hairBrown = Color3.fromRGB(88, 52, 34)
	local coatCream = Color3.fromRGB(210, 198, 174)
	local coatTrim = Color3.fromRGB(182, 168, 144)
	local scarfOrange = Color3.fromRGB(196, 84, 42)
	local scarfPlaid = Color3.fromRGB(132, 42, 28)
	local scarfGold = Color3.fromRGB(218, 162, 68)
	local pantsOlive = Color3.fromRGB(72, 66, 52)
	local shoeBrown = Color3.fromRGB(96, 62, 42)

	local rig = createClassicR6({
		Name = "NPC_TurisRina",
		Archetype = "NPC_TurisRina",
		Scale = 1.0,
		AnchoredRoot = true,
		WalkSpeed = 14,
		HeadColor = skin,
		TorsoColor = coatCream,
		ArmColor = coatCream,
		LegColor = pantsOlive,
		DisplayName = "Rina",
	})
	rig.Model:SetAttribute("Faction", "Friendly")
	rig.Model:SetAttribute("IsHostile", false)
	rig.Model:SetAttribute("ActiveDays", "2,6")
	rig.Model:SetAttribute("InteractId", "NPC_TurisRina")

	local d = rig.Details
	local head, torso = rig.Head, rig.Torso
	local lArm, rArm = rig.LeftArm, rig.RightArm
	local lLeg, rLeg = rig.LeftLeg, rig.RightLeg

	-- Friendly expressive face
	addDecor(d, head, "EyeL", Vector3.new(0.12, 0.16, 0.05), CFrame.new(-0.20, 0.06, -0.61), Color3.fromRGB(46, 30, 24))
	addDecor(d, head, "EyeR", Vector3.new(0.12, 0.16, 0.05), CFrame.new(0.20, 0.06, -0.61), Color3.fromRGB(46, 30, 24))
	addDecor(d, head, "EyeShineL", Vector3.new(0.05, 0.05, 0.04), CFrame.new(-0.18, 0.10, -0.635), Color3.fromRGB(255, 255, 255))
	addDecor(d, head, "EyeShineR", Vector3.new(0.05, 0.05, 0.04), CFrame.new(0.22, 0.10, -0.635), Color3.fromRGB(255, 255, 255))
	addDecor(d, head, "BrowL", Vector3.new(0.20, 0.04, 0.05), CFrame.new(-0.20, 0.20, -0.615), hairBrown)
	addDecor(d, head, "BrowR", Vector3.new(0.20, 0.04, 0.05), CFrame.new(0.20, 0.20, -0.615), hairBrown)
	addDecor(d, head, "Smile", Vector3.new(0.22, 0.05, 0.05), CFrame.new(0, -0.22, -0.62), Color3.fromRGB(168, 86, 82))
	addDecor(d, head, "BlushL", Vector3.new(0.14, 0.07, 0.03), CFrame.new(-0.34, -0.06, -0.60), Color3.fromRGB(232, 148, 138), { Transparency = 0.45 })
	addDecor(d, head, "BlushR", Vector3.new(0.14, 0.07, 0.03), CFrame.new(0.34, -0.06, -0.60), Color3.fromRGB(232, 148, 138), { Transparency = 0.45 })

	-- Shoulder-length chestnut-brown hair (crown, swept bangs, side locks, back fall)
	addDecor(d, head, "HairTop", Vector3.new(1.36, 0.56, 1.36), CFrame.new(0, 0.42, 0.04), hairBrown, {
		MeshType = Enum.MeshType.Sphere,
		MeshScale = Vector3.new(1.04, 1.05, 1.04),
	})
	addDecor(d, head, "HairBangsL", Vector3.new(0.74, 0.34, 0.22), CFrame.new(-0.24, 0.38, -0.56) * CFrame.Angles(0, 0, math.rad(14)), hairBrown)
	addDecor(d, head, "HairBangsR", Vector3.new(0.54, 0.28, 0.20), CFrame.new(0.36, 0.40, -0.56) * CFrame.Angles(0, 0, math.rad(-18)), hairBrown)
	addDecor(d, head, "HairBack", Vector3.new(1.36, 1.24, 0.44), CFrame.new(0, -0.18, 0.50), hairBrown)
	addDecor(d, head, "HairSideL", Vector3.new(0.30, 1.12, 0.72), CFrame.new(-0.62, -0.14, 0.08), hairBrown)
	addDecor(d, head, "HairSideR", Vector3.new(0.30, 1.12, 0.72), CFrame.new(0.62, -0.14, 0.08), hairBrown)

	-- Orange/Red/Gold Plaid Scarf around neck + hanging fringed tail
	addDecor(d, torso, "ScarfCollar", Vector3.new(1.48, 0.36, 1.22), CFrame.new(0, 0.94, -0.02), scarfOrange, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ScarfPlaidH", Vector3.new(1.50, 0.08, 1.24), CFrame.new(0, 0.94, -0.02), scarfPlaid, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ScarfGoldStripe", Vector3.new(1.50, 0.05, 1.24), CFrame.new(0, 1.04, -0.02), scarfGold, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ScarfTail", Vector3.new(0.38, 0.88, 0.14), CFrame.new(0.42, 0.46, -0.56) * CFrame.Angles(0, 0, math.rad(-5)), scarfOrange, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ScarfTailStripe", Vector3.new(0.40, 0.12, 0.16), CFrame.new(0.42, 0.32, -0.56), scarfPlaid, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ScarfTailGold", Vector3.new(0.40, 0.06, 0.16), CFrame.new(0.42, 0.14, -0.56), scarfGold, { Material = Enum.Material.Fabric })

	-- Cream Trench Coat details (lapels, double-breasted buttons, waist belt, buckle)
	addDecor(d, torso, "LapelL", Vector3.new(0.42, 0.56, 0.06), CFrame.new(-0.36, 0.56, -0.515) * CFrame.Angles(0, 0, math.rad(-14)), coatTrim, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "LapelR", Vector3.new(0.42, 0.56, 0.06), CFrame.new(0.36, 0.56, -0.515) * CFrame.Angles(0, 0, math.rad(14)), coatTrim, { Material = Enum.Material.Fabric })
	for i = 0, 2 do
		local y = 0.24 - i * 0.34
		addDecor(d, torso, "CoatBtnL" .. tostring(i), Vector3.new(0.09, 0.09, 0.05), CFrame.new(-0.26, y, -0.525), Color3.fromRGB(74, 52, 38))
		addDecor(d, torso, "CoatBtnR" .. tostring(i), Vector3.new(0.09, 0.09, 0.05), CFrame.new(0.26, y, -0.525), Color3.fromRGB(74, 52, 38))
	end
	addDecor(d, torso, "CoatBelt", Vector3.new(2.06, 0.22, 1.08), CFrame.new(0, -0.46, 0), coatTrim, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "BeltBuckle", Vector3.new(0.26, 0.26, 0.08), CFrame.new(0, -0.46, -0.54), Color3.fromRGB(92, 66, 46), { Material = Enum.Material.Metal })

	-- Vintage Silver-and-Black Camera hanging center-chest on dark neck strap
	local strapColor = Color3.fromRGB(52, 38, 30)
	addDecor(d, torso, "CamStrapL", Vector3.new(0.06, 0.82, 0.04), CFrame.new(-0.32, 0.42, -0.53) * CFrame.Angles(0, 0, math.rad(8)), strapColor)
	addDecor(d, torso, "CamStrapR", Vector3.new(0.06, 0.82, 0.04), CFrame.new(0.32, 0.42, -0.53) * CFrame.Angles(0, 0, math.rad(-8)), strapColor)
	addDecor(d, torso, "CameraBody", Vector3.new(0.68, 0.40, 0.24), CFrame.new(0, -0.02, -0.62), Color3.fromRGB(36, 36, 40), { Material = Enum.Material.Leather })
	addDecor(d, torso, "CameraSilverTop", Vector3.new(0.70, 0.14, 0.26), CFrame.new(0, 0.14, -0.62), Color3.fromRGB(196, 200, 204), { Material = Enum.Material.Metal })
	addDecor(d, torso, "CameraLensRing", Vector3.new(0.22, 0.26, 0.26), CFrame.new(0, -0.03, -0.76) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(168, 172, 176), {
		Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Metal,
	})
	addDecor(d, torso, "CameraGlass", Vector3.new(0.06, 0.18, 0.18), CFrame.new(0, -0.03, -0.87) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(28, 48, 72), {
		Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Glass,
		Reflectance = 0.4,
	})

	-- Arms: trench coat cuffed sleeves + peach hands + Folded Tourist Map (Peta1988) in Left Hand
	for _, arm in ipairs({ lArm, rArm }) do
		addDecor(d, arm, "CoatCuff", Vector3.new(1.06, 0.16, 1.06), CFrame.new(0, -0.48, 0), coatTrim, { Material = Enum.Material.Fabric })
		addDecor(d, arm, "HandSkin", Vector3.new(1.01, 0.44, 1.01), CFrame.new(0, -0.78, 0), skin)
	end
	-- Folded Cream Paper Map (Peta1988)
	addDecor(d, lArm, "Peta1988Body", Vector3.new(0.56, 0.72, 0.10), CFrame.new(-0.08, -0.96, -0.34) * CFrame.Angles(math.rad(-22), math.rad(16), math.rad(-10)), Color3.fromRGB(232, 224, 200))
	addDecor(d, lArm, "Peta1988Fold", Vector3.new(0.32, 0.70, 0.08), CFrame.new(0.18, -0.95, -0.38) * CFrame.Angles(math.rad(-22), math.rad(-14), math.rad(-10)), Color3.fromRGB(218, 210, 186))
	addDecor(d, lArm, "PetaRoadLine", Vector3.new(0.38, 0.06, 0.12), CFrame.new(-0.06, -0.92, -0.35) * CFrame.Angles(math.rad(-22), math.rad(16), math.rad(18)), Color3.fromRGB(142, 174, 138))

	-- Legs: lower trench coat skirt panels + dark olive pants + brown laced shoes
	for _, leg in ipairs({ lLeg, rLeg }) do
		addDecor(d, leg, "CoatHem", Vector3.new(1.08, 0.58, 1.08), CFrame.new(0, 0.71, 0), coatCream, { Material = Enum.Material.Fabric })
		addDecor(d, leg, "Shoe", Vector3.new(1.06, 0.42, 1.12), CFrame.new(0, -0.79, -0.04), shoeBrown, { Material = Enum.Material.Leather })
		addDecor(d, leg, "ShoeSole", Vector3.new(1.08, 0.10, 1.16), CFrame.new(0, -0.95, -0.04), Color3.fromRGB(210, 204, 192))
	end

	-- Dialogue / Escort ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TalkPrompt"
	prompt.ActionText = "Bicara"
	prompt.ObjectText = "Rina (Turis)"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("InteractId", "NPC_TurisRina")
	prompt.Parent = torso

	return rig.Model
end

-- ============================================================================
-- 3. Ent_PenjagaBayangan — Shadow Guard Stalker (Days 4–7, R12/R09)
-- Reference: p2_entities_horror_boss_r6.jpg (far left)
-- Pitch-black shadow R6 body, glowing pale-yellow oval eyes, tattered dirt-stained
-- reflective safety vest with jagged dark tears, swirling black-grey shadow mist.
-- ============================================================================
local function buildPenjagaBayangan(): Model
	local shadow = Color3.fromRGB(10, 10, 13)
	local vestRust = Color3.fromRGB(122, 66, 36)
	local vestDirt = Color3.fromRGB(78, 44, 24)
	local reflective = Color3.fromRGB(152, 154, 148)
	local eyeGlow = Color3.fromRGB(255, 242, 180)

	local rig = createClassicR6({
		Name = "Ent_PenjagaBayangan",
		Archetype = "Ent_PenjagaBayangan",
		Scale = 1.0,
		AnchoredRoot = false,
		WalkSpeed = 11,
		HeadColor = shadow,
		TorsoColor = shadow,
		ArmColor = shadow,
		LegColor = shadow,
		TorsoMaterial = Enum.Material.Slate,
		ArmMaterial = Enum.Material.Slate,
		LegMaterial = Enum.Material.Slate,
		HeadMaterial = Enum.Material.SmoothPlastic,
		DisplayName = "Penjaga Bayangan",
	})
	rig.Model:SetAttribute("Faction", "Hostile")
	rig.Model:SetAttribute("IsHostile", true)
	rig.Model:SetAttribute("ActiveDays", "4-7")
	rig.Model:SetAttribute("Damage", 35)
	rig.Model:SetAttribute("ComposureLoss", 25)

	local d = rig.Details
	local head, torso = rig.Head, rig.Torso

	-- Two eerie glowing pale-yellow oval eyes on pitch-black head
	addDecor(d, head, "GlowEyeL", Vector3.new(0.22, 0.14, 0.08), CFrame.new(-0.22, 0.08, -0.61) * CFrame.Angles(0, 0, math.rad(-10)), eyeGlow, {
		Material = Enum.Material.Neon,
		MeshType = Enum.MeshType.Sphere,
		CastShadow = false,
	})
	addDecor(d, head, "GlowEyeR", Vector3.new(0.22, 0.14, 0.08), CFrame.new(0.22, 0.08, -0.61) * CFrame.Angles(0, 0, math.rad(10)), eyeGlow, {
		Material = Enum.Material.Neon,
		MeshType = Enum.MeshType.Sphere,
		CastShadow = false,
	})

	local eyeLight = Instance.new("PointLight")
	eyeLight.Name = "ShadowEyeLight"
	eyeLight.Color = eyeGlow
	eyeLight.Brightness = 1.15
	eyeLight.Range = 7
	eyeLight.Parent = head

	-- Tattered dirt-stained safety vest panels (deliberately fragmented so black shadow shows through tears)
	addDecor(d, torso, "VestFrontL", Vector3.new(0.84, 1.62, 0.10), CFrame.new(-0.56, 0.08, -0.50), vestRust, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestFrontR", Vector3.new(0.84, 1.48, 0.10), CFrame.new(0.56, 0.14, -0.50), vestRust, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestBack", Vector3.new(1.94, 1.68, 0.10), CFrame.new(0, 0.06, 0.50), vestRust, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestShoulderL", Vector3.new(0.68, 0.12, 1.08), CFrame.new(-0.66, 0.99, 0), vestRust, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestShoulderR", Vector3.new(0.68, 0.12, 1.08), CFrame.new(0.66, 0.99, 0), vestRust, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestSideL", Vector3.new(0.10, 1.32, 0.98), CFrame.new(-1.00, 0.02, 0), vestDirt, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestSideR", Vector3.new(0.10, 1.46, 0.98), CFrame.new(1.00, 0.06, 0), vestDirt, { Material = Enum.Material.Fabric })

	-- Tattered hanging jagged vest shreds & grime patches
	addDecor(d, torso, "TatterA", Vector3.new(0.32, 0.42, 0.08), CFrame.new(-0.74, -0.86, -0.50) * CFrame.Angles(0, 0, math.pi + math.rad(14)), vestDirt, { Wedge = true, Material = Enum.Material.Fabric })
	addDecor(d, torso, "TatterB", Vector3.new(0.36, 0.38, 0.08), CFrame.new(0.62, -0.78, -0.50) * CFrame.Angles(0, 0, math.pi - math.rad(16)), vestRust, { Wedge = true, Material = Enum.Material.Fabric })
	addDecor(d, torso, "TatterC", Vector3.new(0.44, 0.34, 0.08), CFrame.new(-0.18, -0.82, 0.50) * CFrame.Angles(0, 0, math.pi), vestDirt, { Wedge = true, Material = Enum.Material.Fabric })
	addDecor(d, torso, "VestRipHole", Vector3.new(0.34, 0.28, 0.12), CFrame.new(-0.42, -0.24, -0.51), shadow)
	addDecor(d, torso, "VestGrimeR", Vector3.new(0.42, 0.36, 0.11), CFrame.new(0.46, -0.18, -0.51), vestDirt, { Transparency = 0.2 })

	-- Faded reflective vertical & horizontal safety stripes (broken at rip edges)
	addDecor(d, torso, "ReflVertFL", Vector3.new(0.20, 1.44, 0.05), CFrame.new(-0.56, 0.16, -0.55), reflective)
	addDecor(d, torso, "ReflVertFR", Vector3.new(0.20, 1.32, 0.05), CFrame.new(0.56, 0.22, -0.55), reflective)
	addDecor(d, torso, "ReflHorizF1", Vector3.new(0.84, 0.16, 0.05), CFrame.new(-0.56, -0.34, -0.555), reflective)
	addDecor(d, torso, "ReflHorizF2", Vector3.new(0.82, 0.16, 0.05), CFrame.new(0.56, -0.34, -0.555), reflective)
	addDecor(d, torso, "ReflHorizBack", Vector3.new(1.94, 0.18, 0.05), CFrame.new(0, -0.34, 0.555), reflective)
	addDecor(d, torso, "ReflVertBL", Vector3.new(0.20, 1.46, 0.05), CFrame.new(-0.56, 0.14, 0.555), reflective)
	addDecor(d, torso, "ReflVertBR", Vector3.new(0.20, 1.46, 0.05), CFrame.new(0.56, 0.14, 0.555), reflective)

	-- Swirling dark shadow mist VFX
	local mist = Instance.new("ParticleEmitter")
	mist.Name = "ShadowMist"
	mist.Color = ColorSequence.new(Color3.fromRGB(16, 16, 20), Color3.fromRGB(48, 48, 56))
	mist.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.4, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	mist.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1),
		NumberSequenceKeypoint.new(1, 2.6),
	})
	mist.Lifetime = NumberRange.new(1.1, 1.9)
	mist.Rate = 12
	mist.Speed = NumberRange.new(0.4, 1.2)
	mist.SpreadAngle = Vector2.new(180, 35)
	mist.RotSpeed = NumberRange.new(-35, 35)
	mist.Parent = torso

	return rig.Model
end

-- ============================================================================
-- 4. Ent_WargaBerkabut — Misty Villager Sound-Hunter (Days 5–7, R13/R15/R16)
-- Reference: p2_entities_horror_boss_r6.jpg (second from left)
-- Pale corpse-grey bald head with deep hollow black eye sockets, mud-stained torn
-- pale grey-beige kimono/yukata, dark grey obi sash, ragged sleeves, pale fog aura.
-- ============================================================================
local function buildWargaBerkabut(): Model
	local corpseSkin = Color3.fromRGB(182, 184, 182)
	local kimonoPale = Color3.fromRGB(186, 184, 176)
	local kimonoInner = Color3.fromRGB(206, 204, 198)
	local grimeMud = Color3.fromRGB(112, 110, 102)
	local obiGrey = Color3.fromRGB(72, 74, 76)
	local hollowBlack = Color3.fromRGB(14, 14, 16)

	local rig = createClassicR6({
		Name = "Ent_WargaBerkabut",
		Archetype = "Ent_WargaBerkabut",
		Scale = 1.0,
		AnchoredRoot = false,
		WalkSpeed = 10,
		HeadColor = corpseSkin,
		TorsoColor = kimonoPale,
		ArmColor = kimonoPale,
		LegColor = kimonoPale,
		HeadMaterial = Enum.Material.Concrete,
		DisplayName = "Warga Berkabut",
	})
	rig.Model:SetAttribute("Faction", "Hostile")
	rig.Model:SetAttribute("IsHostile", true)
	rig.Model:SetAttribute("ActiveDays", "5-7")
	rig.Model:SetAttribute("Damage", 40)
	rig.Model:SetAttribute("ComposureLoss", 20)

	local d = rig.Details
	local head, torso = rig.Head, rig.Torso
	local lArm, rArm = rig.LeftArm, rig.RightArm
	local lLeg, rLeg = rig.LeftLeg, rig.RightLeg

	-- Hollow sunken black eyes, gaunt cheek shadows, small sorrowful dark mouth
	addDecor(d, head, "HollowEyeL", Vector3.new(0.22, 0.28, 0.08), CFrame.new(-0.22, 0.08, -0.60), hollowBlack, { MeshType = Enum.MeshType.Sphere })
	addDecor(d, head, "HollowEyeR", Vector3.new(0.22, 0.28, 0.08), CFrame.new(0.22, 0.08, -0.60), hollowBlack, { MeshType = Enum.MeshType.Sphere })
	addDecor(d, head, "HollowMouth", Vector3.new(0.18, 0.14, 0.06), CFrame.new(0, -0.24, -0.61), hollowBlack, { MeshType = Enum.MeshType.Sphere })
	addDecor(d, head, "GauntCheekL", Vector3.new(0.16, 0.24, 0.04), CFrame.new(-0.34, -0.10, -0.58), grimeMud, { Transparency = 0.45 })
	addDecor(d, head, "GauntCheekR", Vector3.new(0.16, 0.24, 0.04), CFrame.new(0.34, -0.10, -0.58), grimeMud, { Transparency = 0.45 })

	-- Traditional overlapping kimono collar + dark grey obi waist sash + mud stains
	addDecor(d, torso, "KimonoCollarInner", Vector3.new(0.56, 0.46, 0.06), CFrame.new(0, 0.74, -0.505), kimonoInner, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "KimonoLapelL", Vector3.new(0.22, 1.06, 0.08), CFrame.new(-0.22, 0.44, -0.515) * CFrame.Angles(0, 0, math.rad(-28)), kimonoPale, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "KimonoLapelR", Vector3.new(0.22, 1.06, 0.08), CFrame.new(0.22, 0.44, -0.525) * CFrame.Angles(0, 0, math.rad(28)), kimonoInner, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ObiSash", Vector3.new(2.08, 0.46, 1.08), CFrame.new(0, -0.46, 0), obiGrey, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ObiKnotBack", Vector3.new(0.74, 0.52, 0.24), CFrame.new(0, -0.46, 0.58), obiGrey, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "MudStainChest", Vector3.new(0.62, 0.48, 0.04), CFrame.new(0.38, 0.10, -0.51), grimeMud, { Transparency = 0.35 })
	addDecor(d, torso, "MudStainLower", Vector3.new(0.84, 0.36, 0.04), CFrame.new(-0.34, -0.82, -0.51), grimeMud, { Transparency = 0.30 })

	-- Wide hanging tattered kimono sleeves + pale corpse hands
	for _, arm in ipairs({ lArm, rArm }) do
		addDecor(d, arm, "KimonoSleeveDrape", Vector3.new(1.06, 1.18, 1.14), CFrame.new(0, 0.06, 0.08), kimonoPale, { Material = Enum.Material.Fabric })
		addDecor(d, arm, "SleeveGrime", Vector3.new(1.08, 0.34, 1.16), CFrame.new(0, -0.38, 0.08), grimeMud, { Transparency = 0.38, Material = Enum.Material.Fabric })
		addDecor(d, arm, "CorpseHand", Vector3.new(0.96, 0.46, 0.96), CFrame.new(0, -0.77, 0), corpseSkin, { Material = Enum.Material.Concrete })
	end

	-- Torn lower kimono robe panels + pale ankles + grey zori sandals
	for _, leg in ipairs({ lLeg, rLeg }) do
		addDecor(d, leg, "RobePanel", Vector3.new(1.08, 1.44, 1.08), CFrame.new(0, 0.28, 0), kimonoPale, { Material = Enum.Material.Fabric })
		addDecor(d, leg, "RobeGrimeHem", Vector3.new(1.10, 0.34, 1.10), CFrame.new(0, -0.30, 0), grimeMud, { Transparency = 0.30, Material = Enum.Material.Fabric })
		addDecor(d, leg, "CorpseAnkle", Vector3.new(0.94, 0.44, 0.94), CFrame.new(0, -0.68, 0), corpseSkin, { Material = Enum.Material.Concrete })
		addDecor(d, leg, "ZoriSandal", Vector3.new(1.02, 0.16, 1.10), CFrame.new(0, -0.92, -0.02), obiGrey)
	end

	-- Pale creeping village fog VFX
	local fog = Instance.new("ParticleEmitter")
	fog.Name = "VillageFogAura"
	fog.Color = ColorSequence.new(Color3.fromRGB(205, 214, 218))
	fog.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.88),
		NumberSequenceKeypoint.new(0.5, 0.52),
		NumberSequenceKeypoint.new(1, 1),
	})
	fog.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.2),
		NumberSequenceKeypoint.new(1, 3.0),
	})
	fog.Lifetime = NumberRange.new(1.4, 2.4)
	fog.Rate = 10
	fog.Speed = NumberRange.new(0.3, 0.9)
	fog.SpreadAngle = Vector2.new(180, 40)
	fog.Parent = torso

	return rig.Model
end

-- ============================================================================
-- 5. Ent_ManifestasiSOS — SOS Phone Booth Glitch Trap (Days 4–7, R07)
-- Reference: p2_entities_horror_boss_r6.jpg (third from left)
-- VHS/CRT RGB static glitch blocks across entire R6 body, crisscrossed coiled
-- bright-red telephone cords, and two dangling classic red telephone handsets.
-- ============================================================================
local function buildManifestasiSOS(): Model
	local staticDark = Color3.fromRGB(40, 42, 46)
	local staticLight = Color3.fromRGB(214, 216, 222)
	local staticMid = Color3.fromRGB(118, 120, 126)
	local cordRed = Color3.fromRGB(216, 32, 32)
	local cordRedDark = Color3.fromRGB(152, 20, 22)
	local glitchCyan = Color3.fromRGB(45, 238, 255)
	local glitchMagenta = Color3.fromRGB(255, 52, 186)
	local glitchGreen = Color3.fromRGB(58, 255, 118)

	local rig = createClassicR6({
		Name = "Ent_ManifestasiSOS",
		Archetype = "Ent_ManifestasiSOS",
		Scale = 1.0,
		AnchoredRoot = true,
		WalkSpeed = 0,
		HeadColor = staticDark,
		TorsoColor = staticDark,
		ArmColor = staticDark,
		LegColor = staticDark,
		TorsoMaterial = Enum.Material.Concrete,
		ArmMaterial = Enum.Material.Concrete,
		LegMaterial = Enum.Material.Concrete,
		HeadMaterial = Enum.Material.Concrete,
		DisplayName = "Manifestasi SOS",
	})
	rig.Model:SetAttribute("Faction", "Hostile")
	rig.Model:SetAttribute("IsHostile", true)
	rig.Model:SetAttribute("ActiveDays", "4-7")
	rig.Model:SetAttribute("Damage", 20)
	rig.Model:SetAttribute("ComposureLoss", 40)

	local d = rig.Details
	local head, torso = rig.Head, rig.Torso
	local lArm, rArm = rig.LeftArm, rig.RightArm
	local lLeg, rLeg = rig.LeftLeg, rig.RightLeg

	-- Head CRT static blocks + pixelated dark eye squares & horizontal mouth bar
	addDecor(d, head, "StaticFacePlate", Vector3.new(1.22, 1.18, 1.20), CFrame.new(0, 0, 0), staticMid, { Material = Enum.Material.Concrete })
	addDecor(d, head, "HeadGlitchWhite", Vector3.new(1.30, 0.22, 1.24), CFrame.new(0.06, 0.28, 0), staticLight)
	addDecor(d, head, "HeadGlitchCyan", Vector3.new(1.34, 0.10, 1.26), CFrame.new(-0.08, -0.06, -0.02), glitchCyan, { Material = Enum.Material.Neon, CastShadow = false })
	addDecor(d, head, "HeadGlitchMag", Vector3.new(1.32, 0.08, 1.26), CFrame.new(0.10, -0.34, -0.02), glitchMagenta, { Material = Enum.Material.Neon, CastShadow = false })
	addDecor(d, head, "GlitchEyeL", Vector3.new(0.24, 0.20, 0.08), CFrame.new(-0.24, 0.12, -0.62), Color3.fromRGB(12, 12, 14))
	addDecor(d, head, "GlitchEyeR", Vector3.new(0.24, 0.20, 0.08), CFrame.new(0.24, 0.12, -0.62), Color3.fromRGB(12, 12, 14))
	addDecor(d, head, "GlitchMouth", Vector3.new(0.56, 0.12, 0.08), CFrame.new(0, -0.22, -0.62), Color3.fromRGB(14, 14, 16))

	-- Torso, Arm & Leg CRT RGB Static Scanline Bands
	local torsoBands = {
		{ y = 0.72, h = 0.18, x = 0.08, col = staticLight, neon = false },
		{ y = 0.42, h = 0.10, x = -0.10, col = glitchCyan, neon = true },
		{ y = 0.14, h = 0.24, x = 0.06, col = staticMid, neon = false },
		{ y = -0.16, h = 0.10, x = 0.12, col = glitchMagenta, neon = true },
		{ y = -0.46, h = 0.20, x = -0.08, col = staticLight, neon = false },
		{ y = -0.76, h = 0.09, x = 0.08, col = glitchGreen, neon = true },
	}
	for idx, b in ipairs(torsoBands) do
		addDecor(d, torso, "TorsoGlitch" .. tostring(idx), Vector3.new(2.08, b.h, 1.08), CFrame.new(b.x, b.y, 0), b.col, {
			Material = if b.neon then Enum.Material.Neon else Enum.Material.Concrete,
			CastShadow = not b.neon,
		})
	end

	local limbParts = { lArm, rArm, lLeg, rLeg }
	for pIdx, limb in ipairs(limbParts) do
		addDecor(d, limb, "GlitchA_" .. tostring(pIdx), Vector3.new(1.08, 0.22, 1.08), CFrame.new(0.06, 0.56, 0), staticLight)
		addDecor(d, limb, "GlitchB_" .. tostring(pIdx), Vector3.new(1.10, 0.10, 1.10), CFrame.new(-0.07, 0.14, 0), if pIdx % 2 == 0 then glitchCyan else glitchMagenta, {
			Material = Enum.Material.Neon,
			CastShadow = false,
		})
		addDecor(d, limb, "GlitchC_" .. tostring(pIdx), Vector3.new(1.08, 0.24, 1.08), CFrame.new(0.05, -0.34, 0), staticMid)
		addDecor(d, limb, "GlitchD_" .. tostring(pIdx), Vector3.new(1.10, 0.09, 1.10), CFrame.new(-0.06, -0.72, 0), if pIdx % 2 == 0 then glitchGreen else cordRed, {
			Material = Enum.Material.Neon,
			CastShadow = false,
		})
	end

	-- Bright-red coiled telephone cords crisscrossing torso in an X + wrapping limbs
	addDecor(d, torso, "CordDiagFrontA", Vector3.new(0.18, 2.38, 0.16), CFrame.new(0, 0, -0.56) * CFrame.Angles(0, 0, math.rad(42)), cordRed)
	addDecor(d, torso, "CordDiagFrontB", Vector3.new(0.18, 2.38, 0.16), CFrame.new(0, 0, -0.58) * CFrame.Angles(0, 0, math.rad(-42)), cordRed)
	addDecor(d, torso, "CordDiagBackA", Vector3.new(0.18, 2.38, 0.16), CFrame.new(0, 0, 0.56) * CFrame.Angles(0, 0, math.rad(42)), cordRed)
	addDecor(d, torso, "CordDiagBackB", Vector3.new(0.18, 2.38, 0.16), CFrame.new(0, 0, 0.58) * CFrame.Angles(0, 0, math.rad(-42)), cordRed)
	for _, yCoil in ipairs({ 0.45, -0.25, -0.78 }) do
		addDecor(d, torso, "CordWaist" .. tostring(yCoil), Vector3.new(2.16, 0.12, 1.18), CFrame.new(0, yCoil, 0), cordRed)
	end
	-- Coiled spiral telephone rings on arms & legs
	for _, limb in ipairs(limbParts) do
		for _, yOff in ipairs({ 0.42, 0.04, -0.36, -0.68 }) do
			addDecor(d, limb, "CordCoil_" .. tostring(yOff), Vector3.new(1.14, 0.10, 1.14), CFrame.new(0, yOff, 0) * CFrame.Angles(math.rad(6), 0, math.rad(8)), cordRed)
		end
	end

	-- Two Dangling Classic Red Telephone Handsets on Left & Right Sides
	local function addHandset(sideSign: number, tag: string)
		local xPos = sideSign * 1.24
		-- Hanging cord stem
		addDecor(d, torso, "HandsetCord_" .. tag, Vector3.new(0.10, 0.65, 0.10), CFrame.new(xPos, -0.82, -0.18) * CFrame.Angles(0, 0, math.rad(-sideSign * 14)), cordRed)
		-- Classic curved red handset handle + ear & mouth bells
		local baseCF = CFrame.new(xPos + sideSign * 0.16, -1.32, -0.24) * CFrame.Angles(math.rad(12), math.rad(sideSign * 20), math.rad(-sideSign * 24))
		addDecor(d, torso, "HandsetGrip_" .. tag, Vector3.new(0.18, 0.78, 0.18), baseCF, cordRed)
		addDecor(d, torso, "HandsetEar_" .. tag, Vector3.new(0.28, 0.28, 0.34), baseCF * CFrame.new(0, 0.38, -0.12), cordRed, { MeshType = Enum.MeshType.Sphere })
		addDecor(d, torso, "HandsetMouth_" .. tag, Vector3.new(0.28, 0.28, 0.34), baseCF * CFrame.new(0, -0.38, -0.12), cordRed, { MeshType = Enum.MeshType.Sphere })
		addDecor(d, torso, "HandsetGrilleA_" .. tag, Vector3.new(0.18, 0.18, 0.08), baseCF * CFrame.new(0, 0.38, -0.27), cordRedDark, { MeshType = Enum.MeshType.Sphere })
		addDecor(d, torso, "HandsetGrilleB_" .. tag, Vector3.new(0.18, 0.18, 0.08), baseCF * CFrame.new(0, -0.38, -0.27), cordRedDark, { MeshType = Enum.MeshType.Sphere })
	end
	addHandset(-1, "L")
	addHandset(1, "R")

	-- Glitch static spark emitter + eerie red glow (toggled hot during SoftScare)
	local spark = Instance.new("ParticleEmitter")
	spark.Name = "GlitchSparks"
	spark.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, cordRed),
		ColorSequenceKeypoint.new(0.5, glitchCyan),
		ColorSequenceKeypoint.new(1, glitchMagenta),
	})
	spark.Size = NumberSequence.new(0.18, 0.04)
	spark.Lifetime = NumberRange.new(0.25, 0.55)
	spark.Rate = 18
	spark.Speed = NumberRange.new(1.5, 4.0)
	spark.SpreadAngle = Vector2.new(180, 180)
	spark.LightEmission = 1
	spark.Parent = torso

	local sosLight = Instance.new("PointLight")
	sosLight.Name = "SOSGlitchLight"
	sosLight.Color = Color3.fromRGB(255, 48, 56)
	sosLight.Brightness = 1.6
	sosLight.Range = 9
	sosLight.Parent = head

	return rig.Model
end

-- ============================================================================
-- 6. Boss_SesepuhInunaki — Inunaki Village Elder Boss (Days 6–7, R17->R19)
-- Reference: p2_entities_horror_boss_r6.jpg (far right)
-- 1.25x scaled imposing Classic R6 rig (~6.25 studs tall):
-- Cracked bone-white Japanese Noh mask with glowing crimson eyes, dark crimson-maroon
-- heavy haori robe over black kimono & white inner V-collar, dark pleated hakama,
-- and tall weathered iron Shakujo monk ring staff in Right Hand.
-- ============================================================================
local function buildSesepuhInunaki(): Model
	local s = 1.25
	local shadowHead = Color3.fromRGB(22, 20, 24)
	local maskBone = Color3.fromRGB(238, 232, 220)
	local crackDark = Color3.fromRGB(36, 28, 30)
	local eyeCrimson = Color3.fromRGB(255, 24, 24)
	local haoriCrimson = Color3.fromRGB(102, 20, 26)
	local haoriDark = Color3.fromRGB(68, 14, 18)
	local kimonoBlack = Color3.fromRGB(22, 22, 26)
	local collarWhite = Color3.fromRGB(236, 234, 228)
	local paleHand = Color3.fromRGB(172, 168, 164)
	local ironDark = Color3.fromRGB(56, 54, 58)
	local ironRing = Color3.fromRGB(108, 104, 102)
	local goldTrim = Color3.fromRGB(154, 122, 62)

	local rig = createClassicR6({
		Name = "Boss_SesepuhInunaki",
		Archetype = "Boss_SesepuhInunaki",
		Scale = s,
		AnchoredRoot = false,
		WalkSpeed = 12,
		HeadColor = shadowHead,
		TorsoColor = kimonoBlack,
		ArmColor = haoriCrimson,
		LegColor = kimonoBlack,
		HeadMaterial = Enum.Material.SmoothPlastic,
		DisplayName = "Sesepuh Inunaki",
	})
	rig.Model:SetAttribute("Faction", "Boss")
	rig.Model:SetAttribute("IsHostile", true)
	rig.Model:SetAttribute("ActiveDays", "6-7")
	rig.Model:SetAttribute("BossPhase", 1)
	rig.Model:SetAttribute("Damage", 50)
	rig.Model:SetAttribute("ComposureLoss", 30)

	local d = rig.Details
	local head, torso = rig.Head, rig.Torso
	local lArm, rArm = rig.LeftArm, rig.RightArm
	local lLeg, rLeg = rig.LeftLeg, rig.RightLeg

	-- Cracked Bone-White Japanese Noh Mask (TopengNoh) with glowing red eyes
	addDecor(d, head, "NohMaskBase", Vector3.new(1.24 * s, 1.38 * s, 0.34 * s), CFrame.new(0, 0.02 * s, -0.54 * s), maskBone, {
		MeshType = Enum.MeshType.Sphere,
		MeshScale = Vector3.new(1.0, 1.05, 0.72),
	})
	addDecor(d, head, "NohMaskStrap", Vector3.new(1.30 * s, 0.14 * s, 1.32 * s), CFrame.new(0, 0.06 * s, 0.04 * s), kimonoBlack)
	-- Dark almond eye slits + glowing crimson Neon eyes
	addDecor(d, head, "NohSlitL", Vector3.new(0.30 * s, 0.12 * s, 0.06 * s), CFrame.new(-0.24 * s, 0.12 * s, -0.68 * s) * CFrame.Angles(0, 0, math.rad(-12)), crackDark)
	addDecor(d, head, "NohSlitR", Vector3.new(0.30 * s, 0.12 * s, 0.06 * s), CFrame.new(0.24 * s, 0.12 * s, -0.68 * s) * CFrame.Angles(0, 0, math.rad(12)), crackDark)
	addDecor(d, head, "BossEyeL", Vector3.new(0.14 * s, 0.08 * s, 0.08 * s), CFrame.new(-0.24 * s, 0.12 * s, -0.70 * s), eyeCrimson, {
		Material = Enum.Material.Neon,
		MeshType = Enum.MeshType.Sphere,
		CastShadow = false,
	})
	addDecor(d, head, "BossEyeR", Vector3.new(0.14 * s, 0.08 * s, 0.08 * s), CFrame.new(0.24 * s, 0.12 * s, -0.70 * s), eyeCrimson, {
		Material = Enum.Material.Neon,
		MeshType = Enum.MeshType.Sphere,
		CastShadow = false,
	})
	-- Eerie upturned Noh grin + etched forehead & cheek crack lines
	addDecor(d, head, "NohSmile", Vector3.new(0.46 * s, 0.12 * s, 0.06 * s), CFrame.new(0, -0.26 * s, -0.66 * s), crackDark)
	addDecor(d, head, "NohSmileTipL", Vector3.new(0.14 * s, 0.08 * s, 0.06 * s), CFrame.new(-0.26 * s, -0.22 * s, -0.64 * s) * CFrame.Angles(0, 0, math.rad(-28)), crackDark)
	addDecor(d, head, "NohSmileTipR", Vector3.new(0.14 * s, 0.08 * s, 0.06 * s), CFrame.new(0.26 * s, -0.22 * s, -0.64 * s) * CFrame.Angles(0, 0, math.rad(28)), crackDark)
	addDecor(d, head, "NohCrackForehead", Vector3.new(0.05 * s, 0.34 * s, 0.06 * s), CFrame.new(0.14 * s, 0.36 * s, -0.64 * s) * CFrame.Angles(0, 0, math.rad(-22)), crackDark)
	addDecor(d, head, "NohCrackCheek", Vector3.new(0.04 * s, 0.28 * s, 0.06 * s), CFrame.new(-0.32 * s, -0.06 * s, -0.63 * s) * CFrame.Angles(0, 0, math.rad(26)), crackDark)

	local bossLight = Instance.new("PointLight")
	bossLight.Name = "BossEyeLight"
	bossLight.Color = eyeCrimson
	bossLight.Brightness = 1.5
	bossLight.Range = 11
	bossLight.Parent = head

	-- Torso: Heavy dark-crimson Haori robe over jet-black kimono + crisp white inner V-collar
	addDecor(d, torso, "WhiteVCollarL", Vector3.new(0.20 * s, 0.72 * s, 0.07 * s), CFrame.new(-0.18 * s, 0.66 * s, -0.505 * s) * CFrame.Angles(0, 0, math.rad(-24)), collarWhite, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "WhiteVCollarR", Vector3.new(0.20 * s, 0.72 * s, 0.07 * s), CFrame.new(0.18 * s, 0.66 * s, -0.505 * s) * CFrame.Angles(0, 0, math.rad(24)), collarWhite, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "HaoriFrontL", Vector3.new(0.76 * s, 1.98 * s, 0.14 * s), CFrame.new(-0.66 * s, -0.02 * s, -0.50 * s), haoriCrimson, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "HaoriFrontR", Vector3.new(0.76 * s, 1.98 * s, 0.14 * s), CFrame.new(0.66 * s, -0.02 * s, -0.50 * s), haoriCrimson, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "HaoriBack", Vector3.new(2.12 * s, 2.04 * s, 0.16 * s), CFrame.new(0, -0.02 * s, 0.50 * s), haoriCrimson, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "HaoriShoulderL", Vector3.new(0.84 * s, 0.16 * s, 1.18 * s), CFrame.new(-0.68 * s, 0.99 * s, 0), haoriDark, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "HaoriShoulderR", Vector3.new(0.84 * s, 0.16 * s, 1.18 * s), CFrame.new(0.68 * s, 0.99 * s, 0), haoriDark, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "HaoriCord", Vector3.new(0.62 * s, 0.08 * s, 0.08 * s), CFrame.new(0, 0.24 * s, -0.56 * s), goldTrim)
	addDecor(d, torso, "ObiBelt", Vector3.new(2.08 * s, 0.42 * s, 1.10 * s), CFrame.new(0, -0.44 * s, 0), kimonoBlack, { Material = Enum.Material.Fabric })
	addDecor(d, torso, "ObiGoldTrim", Vector3.new(2.10 * s, 0.08 * s, 1.12 * s), CFrame.new(0, -0.44 * s, 0), goldTrim, { Material = Enum.Material.Metal })

	-- Arms: Wide crimson Haori sleeves with drooping kimono tails + aged pale grey hands
	for _, arm in ipairs({ lArm, rArm }) do
		addDecor(d, arm, "HaoriSleeveDrape", Vector3.new(1.12 * s, 1.46 * s, 1.24 * s), CFrame.new(0, 0.10 * s, 0.10 * s), haoriCrimson, { Material = Enum.Material.Fabric })
		addDecor(d, arm, "SleeveTrim", Vector3.new(1.14 * s, 0.14 * s, 1.26 * s), CFrame.new(0, -0.56 * s, 0.10 * s), haoriDark, { Material = Enum.Material.Fabric })
		addDecor(d, arm, "ElderHand", Vector3.new(0.96 * s, 0.44 * s, 0.96 * s), CFrame.new(0, -0.78 * s, 0), paleHand)
	end

	-- Tall Weathered Iron Shakujo (Monk Ring Staff) welded to Right Arm
	-- Vertical shaft extends from ground below hand up above Boss's Noh mask
	local staffHandCF = CFrame.new(0.08 * s, -0.82 * s, -0.46 * s)
	local shaftLen = 7.4
	addDecor(d, rArm, "ShakujoShaft", Vector3.new(shaftLen, 0.18, 0.18), staffHandCF * CFrame.new(0, 1.45, 0) * CFrame.Angles(0, 0, math.pi / 2), ironDark, {
		Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Metal,
	})
	-- Decorative collar rings along shaft
	addDecor(d, rArm, "ShakujoCollarTop", Vector3.new(0.24, 0.28, 0.28), staffHandCF * CFrame.new(0, 5.05, 0) * CFrame.Angles(0, 0, math.pi / 2), ironRing, { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Metal })
	addDecor(d, rArm, "ShakujoCollarMid", Vector3.new(0.20, 0.26, 0.26), staffHandCF * CFrame.new(0, 1.85, 0) * CFrame.Angles(0, 0, math.pi / 2), goldTrim, { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Metal })
	addDecor(d, rArm, "ShakujoFerrule", Vector3.new(0.40, 0.24, 0.24), staffHandCF * CFrame.new(0, -2.20, 0) * CFrame.Angles(0, 0, math.pi / 2), ironRing, { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Metal })

	-- Iconic Shakujo Top Loop Arch (large iron hoop + top spire + 4 hanging metal jingle rings)
	local headBase = staffHandCF * CFrame.new(0, 5.15, 0)
	addDecor(d, rArm, "ShakujoArchL1", Vector3.new(0.14, 0.72, 0.14), headBase * CFrame.new(-0.34, 0.28, 0) * CFrame.Angles(0, 0, math.rad(36)), ironDark, { Material = Enum.Material.Metal })
	addDecor(d, rArm, "ShakujoArchR1", Vector3.new(0.14, 0.72, 0.14), headBase * CFrame.new(0.34, 0.28, 0) * CFrame.Angles(0, 0, math.rad(-36)), ironDark, { Material = Enum.Material.Metal })
	addDecor(d, rArm, "ShakujoArchL2", Vector3.new(0.14, 0.72, 0.14), headBase * CFrame.new(-0.34, 0.86, 0) * CFrame.Angles(0, 0, math.rad(-36)), ironDark, { Material = Enum.Material.Metal })
	addDecor(d, rArm, "ShakujoArchR2", Vector3.new(0.14, 0.72, 0.14), headBase * CFrame.new(0.34, 0.86, 0) * CFrame.Angles(0, 0, math.rad(36)), ironDark, { Material = Enum.Material.Metal })
	addDecor(d, rArm, "ShakujoSpire", Vector3.new(0.16, 0.48, 0.16), headBase * CFrame.new(0, 1.32, 0), ironDark, { MeshType = Enum.MeshType.Sphere, Material = Enum.Material.Metal })
	-- 4 Hanging Jingle Rings
	for rIdx, xOff in ipairs({ -0.52, -0.34, 0.34, 0.52 }) do
		local yOff = if math.abs(xOff) > 0.4 then 0.56 else 0.78
		addDecor(d, rArm, "ShakujoRing" .. tostring(rIdx), Vector3.new(0.08, 0.26, 0.26), headBase * CFrame.new(xOff, yOff, 0) * CFrame.Angles(0, math.pi / 2, 0), ironRing, {
			Shape = Enum.PartType.Cylinder,
			Material = Enum.Material.Metal,
		})
		addDecor(d, rArm, "ShakujoRingHole" .. tostring(rIdx), Vector3.new(0.10, 0.13, 0.13), headBase * CFrame.new(xOff, yOff, 0) * CFrame.Angles(0, math.pi / 2, 0), shadowHead, {
			Shape = Enum.PartType.Cylinder,
		})
	end
	-- Phase 2 glowing crimson core orb inside Shakujo loop (hidden in Phase 1, ignited in Phase 2!)
	local p2Core = addDecor(d, rArm, "Phase2StaffCore", Vector3.new(0.38, 0.38, 0.38), headBase * CFrame.new(0, 0.58, 0), eyeCrimson, {
		Material = Enum.Material.Neon,
		MeshType = Enum.MeshType.Sphere,
		Transparency = 1,
		CastShadow = false,
	})
	local p2Light = Instance.new("PointLight")
	p2Light.Name = "Phase2Light"
	p2Light.Color = eyeCrimson
	p2Light.Brightness = 2.8
	p2Light.Range = 18
	p2Light.Enabled = false
	p2Light.Parent = p2Core

	-- Legs: Dark pleated Hakama trousers with crimson haori lower drape + white tabi + dark zori
	for _, leg in ipairs({ lLeg, rLeg }) do
		addDecor(d, leg, "HakamaSkirt", Vector3.new(1.16 * s, 1.56 * s, 1.18 * s), CFrame.new(0, 0.22 * s, 0), kimonoBlack, { Material = Enum.Material.Fabric })
		addDecor(d, leg, "HaoriLowerTrim", Vector3.new(1.18 * s, 0.48 * s, 1.20 * s), CFrame.new(0, 0.76 * s, 0), haoriDark, { Material = Enum.Material.Fabric })
		addDecor(d, leg, "WhiteTabi", Vector3.new(0.96 * s, 0.32 * s, 0.96 * s), CFrame.new(0, -0.72 * s, 0), collarWhite, { Material = Enum.Material.Fabric })
		addDecor(d, leg, "ElderZori", Vector3.new(1.04 * s, 0.16 * s, 1.14 * s), CFrame.new(0, -0.92 * s, -0.03 * s), kimonoBlack)
	end

	-- Swirling dark crimson spirit mist + Phase 2 Embers
	local bossMist = Instance.new("ParticleEmitter")
	bossMist.Name = "BossMistEmitter"
	bossMist.Color = ColorSequence.new(Color3.fromRGB(72, 12, 18), Color3.fromRGB(24, 14, 18))
	bossMist.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.45, 0.42),
		NumberSequenceKeypoint.new(1, 1),
	})
	bossMist.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.6),
		NumberSequenceKeypoint.new(1, 3.6),
	})
	bossMist.Lifetime = NumberRange.new(1.3, 2.2)
	bossMist.Rate = 14
	bossMist.Speed = NumberRange.new(0.6, 1.6)
	bossMist.SpreadAngle = Vector2.new(180, 45)
	bossMist.Parent = torso

	local p2Embers = Instance.new("ParticleEmitter")
	p2Embers.Name = "Phase2Embers"
	p2Embers.Color = ColorSequence.new(Color3.fromRGB(255, 42, 32), Color3.fromRGB(255, 160, 60))
	p2Embers.Size = NumberSequence.new(0.24, 0.04)
	p2Embers.Lifetime = NumberRange.new(0.8, 1.6)
	p2Embers.Rate = 32
	p2Embers.Speed = NumberRange.new(2.0, 5.5)
	p2Embers.SpreadAngle = Vector2.new(180, 75)
	p2Embers.LightEmission = 1
	p2Embers.Enabled = false
	p2Embers.Parent = torso

	return rig.Model
end

-- ============================================================================
-- PLACEMENT & INSTALLATION
-- ============================================================================

local SPAWN_NAMES: { [string]: string } = {
	NPC_KakekGenji = "Spawn_KakekGenji",
	NPC_TurisRina = "Spawn_TurisRina",
	Ent_PenjagaBayangan = "Spawn_PenjagaBayangan",
	Ent_WargaBerkabut = "Spawn_WargaBerkabut",
	Ent_ManifestasiSOS = "Spawn_ManifestasiSOS",
	Boss_SesepuhInunaki = "Spawn_SesepuhInunaki",
}

-- Exact WorldManifest.EntitySpawns fallback CFrames (used if Waypoints/EntitySpawns markers absent)
local FALLBACK_SPAWNS: { [string]: CFrame } = {
	NPC_KakekGenji = CFrame.lookAt(Vector3.new(-164, 3, 68), Vector3.new(-144, 3, 64)),
	NPC_TurisRina = CFrame.lookAt(Vector3.new(-178, 3, 76), Vector3.new(-164, 3, 68)),
	Ent_PenjagaBayangan = CFrame.lookAt(Vector3.new(-58, 3, 30), Vector3.new(-112, 3, 30)),
	Ent_WargaBerkabut = CFrame.lookAt(Vector3.new(16, 3, 112), Vector3.new(38, 3, 112)),
	Ent_ManifestasiSOS = CFrame.lookAt(Vector3.new(-73, 3, 6), Vector3.new(-73, 3, 20)),
	Boss_SesepuhInunaki = CFrame.lookAt(Vector3.new(122, 3.75, -88), Vector3.new(122, 3.75, -60)),
}

local function groundEntityAt(model: Model, targetCF: CFrame, entitiesFolder: Folder, waypointsFolder: Instance?)
	local s = (model:GetAttribute("RigScale") :: number?) or 1.0
	local rootHeightAboveFeet = 3.0 * s

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignoreList: { Instance } = { entitiesFolder }
	if waypointsFolder then
		table.insert(ignoreList, waypointsFolder)
	end
	params.FilterDescendantsInstances = ignoreList

	local origin = targetCF.Position + Vector3.new(0, 8, 0)
	local result = Workspace:Raycast(origin, Vector3.new(0, -32, 0), params)
	local finalPos: Vector3
	if result then
		finalPos = Vector3.new(targetCF.Position.X, result.Position.Y + rootHeightAboveFeet, targetCF.Position.Z)
	else
		finalPos = Vector3.new(targetCF.Position.X, rootHeightAboveFeet, targetCF.Position.Z)
	end

	local rotOnly = targetCF - targetCF.Position
	model:PivotTo(CFrame.new(finalPos) * rotOnly)
end

local function buildAllEntities(): { [string]: Model }
	local complex = ensureFolder(Workspace, "InunakiComplex")
	local entitiesFolder = ensureFolder(complex, "Entities")
	local templatesFolder = ensureFolder(ServerStorage, "InunakiEntities")

	local waypointsFolder = complex:FindFirstChild("Waypoints")
	local entitySpawns = if waypointsFolder then waypointsFolder:FindFirstChild("EntitySpawns") else nil

	local builders: { { name: string, fn: () -> Model } } = {
		{ name = "NPC_KakekGenji", fn = buildKakekGenji },
		{ name = "NPC_TurisRina", fn = buildTurisRina },
		{ name = "Ent_PenjagaBayangan", fn = buildPenjagaBayangan },
		{ name = "Ent_WargaBerkabut", fn = buildWargaBerkabut },
		{ name = "Ent_ManifestasiSOS", fn = buildManifestasiSOS },
		{ name = "Boss_SesepuhInunaki", fn = buildSesepuhInunaki },
	}

	local spawned: { [string]: Model } = {}

	for _, item in ipairs(builders) do
		-- Remove old versions cleanly (idempotent rebuild)
		local oldTpl = templatesFolder:FindFirstChild(item.name)
		if oldTpl then
			oldTpl:Destroy()
		end
		local oldLive = entitiesFolder:FindFirstChild(item.name)
		if oldLive then
			oldLive:Destroy()
		end

		-- Create clean template in ServerStorage.InunakiEntities
		local template = item.fn()
		template.Parent = templatesFolder

		-- Clone live instance into Workspace.InunakiComplex.Entities
		local live = template:Clone()
		live.Parent = entitiesFolder

		local spawnCF = FALLBACK_SPAWNS[item.name] or CFrame.new(0, 3, 0)
		if entitySpawns then
			local spawnPart = entitySpawns:FindFirstChild(SPAWN_NAMES[item.name])
			if spawnPart and spawnPart:IsA("BasePart") then
				spawnCF = spawnPart.CFrame
			end
		end

		groundEntityAt(live, spawnCF, entitiesFolder, waypointsFolder)
		spawned[item.name] = live
		print(string.format("[BuildEntities] Built Classic R6 %s at (%.1f, %.1f, %.1f)", item.name, live:GetPivot().Position.X, live:GetPivot().Position.Y, live:GetPivot().Position.Z))
	end

	print("[BuildEntities] All 6 Classic R6 NPCs & Entities built in Workspace.InunakiComplex.Entities + ServerStorage.InunakiEntities.")
	return spawned
end

local built = buildAllEntities()
local builtCount = 0
for _ in pairs(built) do
	builtCount += 1
end
return string.format("BuildEntities OK - built %d/6 Classic R6 NPCs & Entities", builtCount)
