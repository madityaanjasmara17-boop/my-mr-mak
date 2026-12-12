-- SULUR first-person viewmodel: procedural parts parented to the camera.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Data = require(Shared.GameData)

local Viewmodel = {}

local player = Players.LocalPlayer
local folder
local camera
local parts = {}
local muzzleOffset = CFrame.new(0, 0, -1)
local flash
local flashLight

Viewmodel.weaponId = nil
Viewmodel.def = nil
Viewmodel.base = CFrame.new(0.52, -0.5, -1.05)
Viewmodel.kick = 0
Viewmodel.swing = 0
Viewmodel.reloadLeft = 0
Viewmodel.reloadTotal = 0
Viewmodel.bobPhase = 0
Viewmodel.sway = Vector2.new()
Viewmodel.swayTarget = Vector2.new()
Viewmodel.visible = true
Viewmodel.sprinting = false
Viewmodel.moving = false
Viewmodel.lastCamera = nil

local HOLD = {
	gun = CFrame.new(0.52, -0.5, -1.05) * CFrame.Angles(math.rad(-1), math.rad(-3), 0),
	melee = CFrame.new(0.58, -0.62, -0.95) * CFrame.Angles(math.rad(-12), math.rad(-16), math.rad(8)),
	bow = CFrame.new(0.42, -0.5, -1.0) * CFrame.Angles(math.rad(-2), math.rad(-8), 0),
	heavy = CFrame.new(0.58, -0.55, -1.1) * CFrame.Angles(math.rad(-1), math.rad(-4), 0),
}

local function newFolder()
	if folder then folder:Destroy() end
	folder = Instance.new("Folder")
	folder.Name = "SulurViewmodel"
	folder.Parent = camera
	parts = {}
	flash = nil
	flashLight = nil
end

local function add(size, offset, color, material, shape)
	local part = Instance.new("Part")
	part.Name = "VM"
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color or Color3.fromRGB(60, 60, 65)
	part.Shape = shape or Enum.PartType.Block
	part.CFrame = (camera and camera.CFrame or CFrame.new()) * Viewmodel.base * offset
	part.Parent = folder
	table.insert(parts, { part = part, offset = offset })
	return part
end

local function darkMetal()
	return Color3.fromRGB(46, 49, 48)
end

local function gunMetal()
	return Color3.fromRGB(62, 66, 64)
end

local function buildGun(def)
	local accent = def.color or Color3.fromRGB(80, 80, 90)
	local model = def.model or "pistol"

	if model == "pistol" then
		add(Vector3.new(0.13, 0.17, 0.44), CFrame.new(0, 0.03, -0.2), gunMetal(), Enum.Material.Metal)
		add(Vector3.new(0.15, 0.07, 0.4), CFrame.new(0, 0.13, -0.2), accent, Enum.Material.Metal)
		add(Vector3.new(0.11, 0.26, 0.16), CFrame.new(0, -0.14, 0.02) * CFrame.Angles(math.rad(-14), 0, 0), accent, Enum.Material.SmoothPlastic)
		add(Vector3.new(0.06, 0.06, 0.14), CFrame.new(0, 0.05, -0.46), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.03, 0.03, 0.03), CFrame.new(0, 0.16, -0.38), Color3.fromRGB(210, 210, 190), Enum.Material.Neon)
		muzzleOffset = CFrame.new(0, 0.05, -0.54)
	elseif model == "shotgun" then
		add(Vector3.new(0.16, 0.19, 0.5), CFrame.new(0, 0.02, -0.25), accent, Enum.Material.Metal)
		add(Vector3.new(0.09, 0.09, 0.78), CFrame.new(0, 0.08, -0.82), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.15, 0.14, 0.26), CFrame.new(0, -0.05, -0.62), Color3.fromRGB(96, 70, 48), Enum.Material.Wood)
		add(Vector3.new(0.12, 0.2, 0.4), CFrame.new(0, -0.06, 0.14) * CFrame.Angles(math.rad(-8), 0, 0), Color3.fromRGB(96, 70, 48), Enum.Material.Wood)
		add(Vector3.new(0.05, 0.05, 0.05), CFrame.new(0, 0.15, -1.16), Color3.fromRGB(210, 210, 190), Enum.Material.Neon)
		muzzleOffset = CFrame.new(0, 0.08, -1.2)
	elseif model == "smg" then
		add(Vector3.new(0.16, 0.2, 0.5), CFrame.new(0, 0.02, -0.2), accent, Enum.Material.Metal)
		add(Vector3.new(0.06, 0.06, 0.24), CFrame.new(0, 0.06, -0.56), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.1, 0.28, 0.14), CFrame.new(0, -0.2, -0.2) * CFrame.Angles(math.rad(6), 0, 0), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.07, 0.12, 0.32), CFrame.new(0, -0.01, 0.18), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.11, 0.2, 0.14), CFrame.new(0, -0.14, 0.03), accent, Enum.Material.SmoothPlastic)
		muzzleOffset = CFrame.new(0, 0.06, -0.7)
	elseif model == "rifle" then
		add(Vector3.new(0.15, 0.18, 0.72), CFrame.new(0, 0.02, -0.3), accent, Enum.Material.Metal)
		add(Vector3.new(0.06, 0.06, 0.42), CFrame.new(0, 0.05, -0.88), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.1, 0.26, 0.16), CFrame.new(0, -0.18, -0.22) * CFrame.Angles(math.rad(10), 0, 0), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.09, 0.16, 0.4), CFrame.new(0, -0.02, 0.24), Color3.fromRGB(96, 70, 48), Enum.Material.Wood)
		add(Vector3.new(0.07, 0.2, 0.14), CFrame.new(0, -0.13, 0.1), accent, Enum.Material.SmoothPlastic)
		add(Vector3.new(0.12, 0.05, 0.2), CFrame.new(0, 0.13, -0.2), darkMetal(), Enum.Material.Metal)
		muzzleOffset = CFrame.new(0, 0.05, -1.1)
	elseif model == "sniper" then
		add(Vector3.new(0.14, 0.17, 0.8), CFrame.new(0, 0.02, -0.35), accent, Enum.Material.Metal)
		add(Vector3.new(0.05, 0.05, 0.55), CFrame.new(0, 0.05, -1.02), darkMetal(), Enum.Material.Metal)
		local scope = add(Vector3.new(0.11, 0.11, 0.36), CFrame.new(0, 0.18, -0.28) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(30, 34, 32), Enum.Material.Metal, Enum.PartType.Cylinder)
		add(Vector3.new(0.13, 0.13, 0.03), CFrame.new(0, 0.18, -0.46), Color3.fromRGB(120, 240, 220), Enum.Material.Neon, Enum.PartType.Cylinder)
		add(Vector3.new(0.09, 0.18, 0.42), CFrame.new(0, -0.03, 0.26), Color3.fromRGB(70, 78, 70), Enum.Material.Metal)
		add(Vector3.new(0.1, 0.26, 0.14), CFrame.new(0, -0.17, -0.12) * CFrame.Angles(math.rad(8), 0, 0), darkMetal(), Enum.Material.Metal)
		muzzleOffset = CFrame.new(0, 0.05, -1.3)
	elseif model == "lmg" then
		add(Vector3.new(0.22, 0.24, 0.72), CFrame.new(0, 0.02, -0.3), accent, Enum.Material.Metal)
		add(Vector3.new(0.07, 0.07, 0.4), CFrame.new(0, 0.06, -0.88), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.28, 0.28, 0.14), CFrame.new(0, -0.2, -0.24) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(48, 52, 50), Enum.Material.Metal, Enum.PartType.Cylinder)
		add(Vector3.new(0.08, 0.14, 0.4), CFrame.new(0, -0.03, 0.26), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.04, 0.22, 0.04), CFrame.new(-0.06, -0.28, -0.7), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.04, 0.22, 0.04), CFrame.new(0.06, -0.28, -0.7), darkMetal(), Enum.Material.Metal)
		muzzleOffset = CFrame.new(0, 0.06, -1.1)
	elseif model == "rpg" then
		add(Vector3.new(0.2, 0.2, 1.3), CFrame.new(0, 0.02, -0.5) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(74, 82, 66), Enum.Material.Metal, Enum.PartType.Cylinder)
		add(Vector3.new(0.3, 0.3, 0.36), CFrame.new(0, 0.02, -1.22) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(90, 96, 74), Enum.Material.Metal)
		add(Vector3.new(0.08, 0.22, 0.08), CFrame.new(0, -0.22, -0.42), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.07, 0.16, 0.16), CFrame.new(0, -0.12, 0.02) * CFrame.Angles(math.rad(-12), 0, 0), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.06, 0.14, 0.2), CFrame.new(0.14, 0.08, -0.2), Color3.fromRGB(60, 64, 60), Enum.Material.Metal)
		muzzleOffset = CFrame.new(0, 0.02, -1.4)
	elseif model == "laser" then
		add(Vector3.new(0.18, 0.2, 0.62), CFrame.new(0, 0.02, -0.28), Color3.fromRGB(54, 66, 66), Enum.Material.Metal)
		add(Vector3.new(0.14, 0.14, 0.1), CFrame.new(0, 0.02, -0.62), Color3.fromRGB(90, 240, 220), Enum.Material.Neon, Enum.PartType.Cylinder)
		add(Vector3.new(0.2, 0.05, 0.24), CFrame.new(0, 0.15, -0.18), Color3.fromRGB(90, 240, 220), Enum.Material.Neon)
		add(Vector3.new(0.1, 0.22, 0.14), CFrame.new(0, -0.16, 0.0), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.04, 0.04, 0.3), CFrame.new(0, 0.02, -0.78), Color3.fromRGB(150, 255, 235), Enum.Material.Neon)
		muzzleOffset = CFrame.new(0, 0.02, -0.92)
	end
end

local function buildBow(def)
	local wood = Color3.fromRGB(122, 92, 60)
	local model = def.model or "bow"
	if model == "crossbow" then
		add(Vector3.new(0.12, 0.12, 0.7), CFrame.new(0, 0, -0.3), Color3.fromRGB(110, 110, 120), Enum.Material.Metal)
		add(Vector3.new(0.7, 0.05, 0.06), CFrame.new(0, 0.05, -0.62), Color3.fromRGB(80, 84, 88), Enum.Material.Metal)
		add(Vector3.new(0.06, 0.05, 0.6), CFrame.new(0, 0.05, -0.34), Color3.fromRGB(210, 205, 185), Enum.Material.SmoothPlastic)
		add(Vector3.new(0.1, 0.16, 0.2), CFrame.new(0, -0.1, -0.02), darkMetal(), Enum.Material.Metal)
		add(Vector3.new(0.05, 0.05, 0.6), CFrame.new(0, 0.06, -0.3), Color3.fromRGB(170, 150, 100), Enum.Material.Wood)
		muzzleOffset = CFrame.new(0, 0.05, -0.75)
	elseif model == "sling" then
		add(Vector3.new(0.06, 0.3, 0.06), CFrame.new(0, -0.06, -0.3), wood, Enum.Material.Wood)
		add(Vector3.new(0.06, 0.2, 0.06), CFrame.new(-0.1, 0.12, -0.3) * CFrame.Angles(0, 0, math.rad(32)), wood, Enum.Material.Wood)
		add(Vector3.new(0.06, 0.2, 0.06), CFrame.new(0.1, 0.12, -0.3) * CFrame.Angles(0, 0, math.rad(-32)), wood, Enum.Material.Wood)
		add(Vector3.new(0.02, 0.02, 0.4), CFrame.new(0, 0.16, -0.36), Color3.fromRGB(190, 180, 160), Enum.Material.SmoothPlastic)
		muzzleOffset = CFrame.new(0, 0.12, -0.5)
	else
		add(Vector3.new(0.07, 0.42, 0.08), CFrame.new(0, -0.05, -0.32), wood, Enum.Material.Wood)
		add(Vector3.new(0.06, 0.3, 0.06), CFrame.new(-0.04, 0.28, -0.36) * CFrame.Angles(0, 0, math.rad(18)), wood, Enum.Material.Wood)
		add(Vector3.new(0.06, 0.3, 0.06), CFrame.new(0.04, 0.28, -0.36) * CFrame.Angles(0, 0, math.rad(-18)), wood, Enum.Material.Wood)
		add(Vector3.new(0.06, 0.24, 0.06), CFrame.new(-0.14, 0.42, -0.38) * CFrame.Angles(0, 0, math.rad(48)), wood, Enum.Material.Wood)
		add(Vector3.new(0.06, 0.24, 0.06), CFrame.new(0.14, 0.42, -0.38) * CFrame.Angles(0, 0, math.rad(-48)), wood, Enum.Material.Wood)
		add(Vector3.new(0.015, 0.02, 0.86), CFrame.new(0, 0.34, -0.38), Color3.fromRGB(215, 210, 190), Enum.Material.SmoothPlastic)
		add(Vector3.new(0.02, 0.02, 0.8), CFrame.new(0, 0.05, -0.4), Color3.fromRGB(190, 170, 120), Enum.Material.Wood)
		muzzleOffset = CFrame.new(0, 0.05, -0.85)
	end
end

local function buildMelee(def)
	local model = def.model or "axe"
	local handle = Color3.fromRGB(102, 76, 48)
	if model == "axe" then
		add(Vector3.new(0.07, 0.72, 0.07), CFrame.new(0, -0.16, -0.18) * CFrame.Angles(math.rad(12), 0, 0), handle, Enum.Material.Wood)
		add(Vector3.new(0.07, 0.24, 0.28), CFrame.new(0, 0.2, -0.24), Color3.fromRGB(150, 150, 158), Enum.Material.Metal)
		add(Vector3.new(0.06, 0.3, 0.1), CFrame.new(0, 0.2, -0.4), Color3.fromRGB(180, 180, 188), Enum.Material.Metal)
	elseif model == "pick" then
		add(Vector3.new(0.07, 0.72, 0.07), CFrame.new(0, -0.16, -0.18) * CFrame.Angles(math.rad(12), 0, 0), handle, Enum.Material.Wood)
		add(Vector3.new(0.55, 0.07, 0.07), CFrame.new(0, 0.22, -0.24), Color3.fromRGB(140, 140, 150), Enum.Material.Metal)
		add(Vector3.new(0.1, 0.14, 0.1), CFrame.new(0, 0.22, -0.24), Color3.fromRGB(110, 110, 120), Enum.Material.Metal)
	elseif model == "machete" then
		add(Vector3.new(0.05, 0.18, 0.68), CFrame.new(0, 0.06, -0.5) * CFrame.Angles(math.rad(-4), 0, 0), Color3.fromRGB(176, 176, 186), Enum.Material.Metal)
		add(Vector3.new(0.07, 0.12, 0.2), CFrame.new(0, 0.02, -0.08), Color3.fromRGB(70, 52, 36), Enum.Material.Wood)
	elseif model == "katana" then
		add(Vector3.new(0.035, 0.12, 0.95), CFrame.new(0, 0.1, -0.62), Color3.fromRGB(225, 225, 235), Enum.Material.Metal)
		add(Vector3.new(0.16, 0.03, 0.16), CFrame.new(0, 0.02, -0.14), Color3.fromRGB(60, 60, 66), Enum.Material.Metal)
		add(Vector3.new(0.06, 0.2, 0.06), CFrame.new(0, -0.08, -0.08) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(40, 34, 30), Enum.Material.SmoothPlastic)
	elseif model == "sledge" then
		add(Vector3.new(0.08, 0.9, 0.08), CFrame.new(0, -0.2, -0.16) * CFrame.Angles(math.rad(12), 0, 0), handle, Enum.Material.Wood)
		add(Vector3.new(0.16, 0.24, 0.4), CFrame.new(0, 0.28, -0.2), Color3.fromRGB(110, 112, 120), Enum.Material.Metal)
	else
		add(Vector3.new(0.07, 0.7, 0.07), CFrame.new(0, -0.16, -0.18), handle, Enum.Material.Wood)
		add(Vector3.new(0.2, 0.1, 0.12), CFrame.new(0, 0.2, -0.24), Color3.fromRGB(140, 140, 150), Enum.Material.Metal)
	end
end

function Viewmodel.init()
	camera = Workspace.CurrentCamera
	newFolder()
	Viewmodel.weaponId = nil
end

function Viewmodel.equip(weaponId)
	local def = Data.Weapons[weaponId]
	if not def then return end
	camera = Workspace.CurrentCamera
	if not camera then return end
	newFolder()
	Viewmodel.weaponId = weaponId
	Viewmodel.def = def
	Viewmodel.kick = 0
	Viewmodel.swing = 0
	Viewmodel.reloadLeft = 0
	Viewmodel.reloadTotal = 0

	if def.kind == "melee" then
		Viewmodel.base = HOLD.melee
		buildMelee(def)
	elseif def.kind == "bow" then
		Viewmodel.base = HOLD.bow
		buildBow(def)
	elseif def.kind == "launcher" then
		Viewmodel.base = HOLD.heavy
		buildGun(def)
	else
		Viewmodel.base = HOLD.gun
		buildGun(def)
	end

	-- muzzle flash for ranged weapons
	if def.kind ~= "melee" then
		flash = Instance.new("Part")
		flash.Name = "MuzzleFlash"
		flash.Size = Vector3.new(0.28, 0.28, 0.28)
		flash.Shape = Enum.PartType.Ball
		flash.Material = Enum.Material.Neon
		flash.Color = def.kind == "laser" and Color3.fromRGB(130, 255, 230) or Color3.fromRGB(255, 196, 96)
		flash.Anchored = true
		flash.CanCollide = false
		flash.CanQuery = false
		flash.CanTouch = false
		flash.CastShadow = false
		flash.Transparency = 1
		flash.Parent = folder
		flashLight = Instance.new("PointLight")
		flashLight.Color = flash.Color
		flashLight.Brightness = 3
		flashLight.Range = 10
		flashLight.Enabled = false
		flashLight.Parent = flash
	end
	Viewmodel.setVisible(Viewmodel.visible)
end

function Viewmodel.setVisible(visible)
	Viewmodel.visible = visible
	if not folder then return end
	for _, entry in ipairs(parts) do
		entry.part.Transparency = visible and 0 or 1
	end
	if flash and flash.Transparency < 1 then
		flash.Transparency = visible and flash.Transparency or 1
	end
end

function Viewmodel.fire()
	Viewmodel.kick = 1
	if flash then
		flash.Transparency = 0
		flashLight.Enabled = true
		task.delay(0.05, function()
			if flash then
				flash.Transparency = 1
				flashLight.Enabled = false
			end
		end)
	end
end

function Viewmodel.melee()
	Viewmodel.swing = 0.0001
end

function Viewmodel.reload(duration)
	Viewmodel.reloadTotal = duration or 1.5
	Viewmodel.reloadLeft = Viewmodel.reloadTotal
end

function Viewmodel.setSprint(on)
	Viewmodel.sprinting = on and true or false
end

function Viewmodel.muzzleWorld()
	if not camera then return Vector3.new() end
	return (camera.CFrame * Viewmodel.base * muzzleOffset).Position
end

local function applyAnimation(dt)
	local bobAmp = Viewmodel.moving and 0.028 or 0.006
	local bobSpeed = Viewmodel.sprinting and 13 or 8
	Viewmodel.bobPhase += dt * bobSpeed
	local bobX = math.cos(Viewmodel.bobPhase) * bobAmp
	local bobY = math.sin(Viewmodel.bobPhase * 2) * bobAmp * 0.7

	local sway = Viewmodel.sway
	local kick = Viewmodel.kick
	local swingAngle = 0
	if Viewmodel.swing > 0 then
		Viewmodel.swing += dt / 0.3
		if Viewmodel.swing >= 1 then
			Viewmodel.swing = 0
		else
			swingAngle = math.sin(Viewmodel.swing * math.pi)
		end
	end
	local reloadDip = 0
	if Viewmodel.reloadLeft > 0 then
		Viewmodel.reloadLeft = math.max(0, Viewmodel.reloadLeft - dt)
		local progress = 1 - Viewmodel.reloadLeft / math.max(0.01, Viewmodel.reloadTotal)
		reloadDip = math.sin(math.clamp(progress, 0, 1) * math.pi)
	end

	local transform = CFrame.new(bobX + sway.X, bobY + sway.Y - reloadDip * 0.2, kick * 0.1)
		* CFrame.Angles(
			math.rad(-6 * kick) + math.rad(-26 * reloadDip) + sway.Y * 0.8,
			math.rad(1.5 * kick) + sway.X * 0.8 + math.rad(62 * swingAngle),
			math.rad(16 * swingAngle) + math.rad(18 * reloadDip)
		)
	if Viewmodel.sprinting then
		transform = transform * CFrame.new(0.04, -0.06, 0.06) * CFrame.Angles(math.rad(7), math.rad(12), math.rad(-8))
	end
	return transform
end

function Viewmodel.update(dt)
	camera = Workspace.CurrentCamera
	if not camera or not folder then return end
	if folder.Parent ~= camera then folder.Parent = camera end

	local delta = UserInputService:GetMouseDelta()
	Viewmodel.swayTarget = Vector2.new(
		math.clamp(-delta.X * 0.0012, -0.035, 0.035),
		math.clamp(delta.Y * 0.0012, -0.035, 0.035)
	)
	Viewmodel.sway += (Viewmodel.swayTarget - Viewmodel.sway) * math.min(1, dt * 9)
	Viewmodel.kick = math.max(0, Viewmodel.kick - dt * 9)

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	Viewmodel.moving = hum and hum.MoveDirection.Magnitude > 0.1 or false

	local base = camera.CFrame * Viewmodel.base * applyAnimation(dt)
	for _, entry in ipairs(parts) do
		entry.part.CFrame = base * entry.offset
	end
	if flash and flash.Transparency < 1 then
		flash.CFrame = base * muzzleOffset
	end
end

function Viewmodel.tracer(from, to, color)
	local distance = (to - from).Magnitude
	if distance < 0.5 then return end
	local part = Instance.new("Part")
	part.Name = "Tracer"
	part.Size = Vector3.new(0.06, 0.06, distance)
	part.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -distance / 2)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color or Color3.fromRGB(255, 214, 150)
	part.Transparency = 0.15
	part.Parent = Workspace
	task.delay(0.06, function()
		if part.Parent then part:Destroy() end
	end)
end

return Viewmodel
