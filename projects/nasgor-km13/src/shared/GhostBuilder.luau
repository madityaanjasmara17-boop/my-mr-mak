-- Builds ghost and character models from GhostParts data.
--   build(def)            "Parts" rig: every part is joined to an anchored Root with Motor6D,
--                         so client code can pose groups (head, arms, roots) by editing C0.
--   buildR6(def, desc)    real R6 rig (server only) so Roblox walk animations work; the
--                         remaining parts are welded to Head, an arm or Torso.
-- Model space: origin on the ground between the feet, facing -Z.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GhostParts = require(script.Parent.GhostParts)

local GhostBuilder = {}

local byId: { [string]: any } = {}
for _, def in GhostParts.models do
	byId[def.id] = def
end

local function vec(t): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

local function rotation(t): CFrame
	if not t then
		return CFrame.identity
	end
	return CFrame.Angles(math.rad(t[1]), math.rad(t[2]), math.rad(t[3]))
end

-- Applies variantOf / removeTells / overrides / add, returning a self-contained def.
function GhostBuilder.resolve(idOrDef: any): any
	local def = if type(idOrDef) == "string" then byId[idOrDef] else idOrDef
	assert(def, `unknown ghost model {tostring(idOrDef)}`)
	if not def.variantOf then
		return def
	end
	local base = GhostBuilder.resolve(def.variantOf)
	local out = table.clone(base)
	out.id = def.id
	out.name = def.name
	out.parts = {}
	for _, part in base.parts do
		if def.removeTells and part.tell then
			continue
		end
		local copy = table.clone(part)
		local override = def.overrides and def.overrides[part.name]
		if override then
			for k, v in override do
				copy[k] = v
			end
		end
		table.insert(out.parts, copy)
	end
	for _, part in def.add or {} do
		table.insert(out.parts, table.clone(part))
	end
	return out
end

function GhostBuilder.get(id: string): any
	return byId[id]
end

local function makePart(spec, def): BasePart
	local part = Instance.new("Part")
	part.Name = spec.name
	part.Size = vec(spec.size)
	part.Color = Color3.fromRGB(spec.color[1], spec.color[2], spec.color[3])
	part.Material = (Enum.Material :: any)[spec.material or "SmoothPlastic"]
	part.Transparency = spec.transparency or 0
	part.CastShadow = not def.noShadow and part.Size.Magnitude > 0.6
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if spec.shape then
		part.Shape = (Enum.PartType :: any)[spec.shape]
	end
	if spec.tell then
		part:SetAttribute("Tell", true)
	end
	return part
end

-- Joins `part` to `part0`, storing the motion group and its pivot in part0 space.
local function join(part0: BasePart, part: BasePart, world: CFrame, spec, def)
	local group = spec.group or "body"
	local pivot = def.groups and def.groups[group]
	local motor = Instance.new("Motor6D")
	motor.Name = spec.name
	motor.Part0 = part0
	motor.Part1 = part
	motor.C0 = part0.CFrame:ToObjectSpace(world)
	motor:SetAttribute("Group", group)
	motor:SetAttribute("Pivot", if pivot then part0.CFrame:PointToObjectSpace(vec(pivot.pivot)) else Vector3.zero)
	motor.Parent = part0
end

function GhostBuilder.build(idOrDef: any, extraGroups: { [string]: any }?): Model
	local def = GhostBuilder.resolve(idOrDef)
	if extraGroups then
		def = table.clone(def)
		def.groups = table.clone(def.groups or {})
		for k, v in extraGroups do
			def.groups[k] = v
		end
	end
	local model = Instance.new("Model")
	model.Name = def.id
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.identity
	root.Parent = model
	model.PrimaryPart = root

	for _, spec in def.parts do
		local world = CFrame.new(vec(spec.pos)) * rotation(spec.rot)
		local part = makePart(spec, def)
		part.CFrame = world
		part.Parent = model
		join(root, part, world, spec, def)
	end
	model:SetAttribute("Motion", def.motion)
	model:SetAttribute("Rig", "Parts")
	return model
end

-- R6 ghosts: limbs come from a real R6 rig; every other part is welded to it.
local LIMBS = { KakiKiri = "Left Leg", KakiKanan = "Right Leg", LenganKiri = "Left Arm", LenganKanan = "Right Arm", Kepala = "Head" }
local COLOR_FIELD = {
	["Left Leg"] = "LeftLegColor",
	["Right Leg"] = "RightLegColor",
	["Left Arm"] = "LeftArmColor",
	["Right Arm"] = "RightArmColor",
	Head = "HeadColor",
	Torso = "TorsoColor",
}
local ATTACH = { head = "Head", armL = "Left Arm", armR = "Right Arm" }

local function limbOf(spec): string?
	if LIMBS[spec.name] then
		return LIMBS[spec.name]
	end
	local s, p = spec.size, spec.pos
	if s[1] == 2 and s[2] == 2 and s[3] == 1 and p[1] == 0 then
		return "Torso"
	end
	return nil
end

GhostBuilder.limbOf = limbOf

-- Creates a plain R6 rig (server only). Falls back to a hand-made rig if the avatar
-- service is unavailable.
function GhostBuilder.r6(description: HumanoidDescription?): Model
	-- (or in Edit mode, when Npc.exportModels writes ServerStorage.KM13Models)
	assert(RunService:IsServer() or RunService:IsEdit(), "R6 rigs are built on the server")
	local desc = description or Instance.new("HumanoidDescription")
	local ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R6)
	if not ok then
		warn("[KM13] CreateHumanoidModelFromDescription failed:", rig)
		ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R6)
		assert(ok, rig)
	end
	local model = rig :: Model
	-- Classic R6 rigs pivot on the Head; everything here assumes the HumanoidRootPart
	-- (3 studs above the feet), so make it the pivot.
	local hrp = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		model.PrimaryPart = hrp
		hrp.PivotOffset = CFrame.identity
	end
	model:PivotTo(CFrame.new(0, 3, 0))
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	local animate = model:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	if not humanoid:FindFirstChildOfClass("Animator") then
		Instance.new("Animator").Parent = humanoid
	end
	return model
end

-- Adds a list of part specs to an R6 rig (positions in model space, rig at origin).
function GhostBuilder.dress(rig: Model, parts: { any }, def: any)
	local pivot = rig:GetPivot()
	rig:PivotTo(CFrame.new(0, 3, 0))
	for _, spec in parts do
		local world = CFrame.new(vec(spec.pos)) * rotation(spec.rot)
		local part = makePart(spec, def)
		part.CFrame = world
		part.Parent = rig
		local target = rig:FindFirstChild(spec.attach or ATTACH[spec.group or ""] or "Torso") :: BasePart
		join(target, part, world, spec, def)
	end
	rig:PivotTo(pivot)
end

function GhostBuilder.buildR6(idOrDef: any, description: HumanoidDescription?): Model
	local def = GhostBuilder.resolve(idOrDef)
	local desc = description
	if not desc then
		local made = Instance.new("HumanoidDescription")
		for _, spec in def.parts do
			local limb = limbOf(spec)
			if limb then
				(made :: any)[COLOR_FIELD[limb]] = Color3.fromRGB(spec.color[1], spec.color[2], spec.color[3])
			end
		end
		desc = made
	end
	local rig = GhostBuilder.r6(desc)
	rig.Name = def.id

	local hasHead = false
	for _, spec in def.parts do
		if spec.name == "Kepala" then
			hasHead = true
		end
	end
	local head = rig:FindFirstChild("Head") :: BasePart
	local face = head:FindFirstChild("face")
	if face then
		face:Destroy()
	end
	if not hasHead then
		head.Transparency = 1
		head.CanCollide = false
	end
	-- Accessories from a player's avatar would cover the hand-made face.
	if not description then
		for _, child in rig:GetChildren() do
			if child:IsA("Accessory") then
				child:Destroy()
			end
		end
	end

	local extras = {}
	for _, spec in def.parts do
		if not limbOf(spec) then
			local copy = table.clone(spec)
			if spec.group == "helmet" then
				copy.attach = "Torso"
			end
			table.insert(extras, copy)
		end
	end
	GhostBuilder.dress(rig, extras, def)
	rig:SetAttribute("Motion", def.motion)
	rig:SetAttribute("Rig", "R6")
	return rig
end

function GhostBuilder.setShadows(model: Instance, enabled: boolean)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CastShadow = enabled and d.Transparency < 1
		end
	end
end

-- Paints every visible part (silhouettes, ghosts in cutscenes).
function GhostBuilder.paint(model: Instance, color: Color3, transparency: number?, material: Enum.Material?)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			d.Color = color
			d.Material = material or Enum.Material.SmoothPlastic
			if transparency then
				d.Transparency = math.max(d.Transparency, transparency)
			end
		elseif d:IsA("Decal") then
			d.Transparency = 1
		end
	end
end

return GhostBuilder
