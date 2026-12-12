-- Models of the Penunggu: real R6 rigs (so the walk animation works) dressed with parts.
-- Built once per server and kept in ServerStorage.RSGhosts; the night clones them.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local GhostModels = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB

local function describe(skin: Color3, shirt: Color3, arms: Color3, pants: Color3): HumanoidDescription
	local d = Instance.new("HumanoidDescription")
	d.HeadColor = skin
	d.TorsoColor = shirt
	d.LeftArmColor = arms
	d.RightArmColor = arms
	d.LeftLegColor = pants
	d.RightLegColor = pants
	return d
end

local function r6(desc: HumanoidDescription, name: string): Model
	local ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R6)
	if not ok then
		warn("[RumahSitaan] rig failed, using a blank one:", rig)
		ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R6)
		assert(ok, rig)
	end
	local model = rig :: Model
	model.Name = name
	local hrp = model:FindFirstChild("HumanoidRootPart") :: BasePart
	model.PrimaryPart = hrp
	hrp.PivotOffset = CFrame.identity
	model:PivotTo(CF(0, 3, 0))
	local hum = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.BreakJointsOnDeath = false
	hum.RequiresNeck = false
	hum.MaxHealth = math.huge
	hum.Health = math.huge
	local animate = model:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	if not hum:FindFirstChildOfClass("Animator") then
		Instance.new("Animator").Parent = hum
	end
	local head = model:FindFirstChild("Head") :: BasePart
	local face = head and head:FindFirstChild("face")
	if face then
		face:Destroy()
	end
	for _, child in model:GetChildren() do
		if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") then
			child:Destroy()
		end
	end
	return model
end

-- Adds a part welded to a limb. `pos` is in rig space with the rig standing at the origin
-- (HumanoidRootPart at y = 3, feet at y = 0, facing -Z).
local function add(rig: Model, limb: string, name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material?, extra: { [string]: any }?): Part
	local target = rig:FindFirstChild(limb) :: BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CF(pos)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in extra do
			(p :: any)[k] = v
		end
	end
	p.Parent = rig
	local w = Instance.new("WeldConstraint")
	w.Part0 = target
	w.Part1 = p
	w.Parent = p
	return p
end

local function eyes(rig: Model, color: Color3, glow: boolean?)
	for _, x in { -0.22, 0.22 } do
		add(rig, "Head", "Mata", V(0.22, 0.2, 0.05), V(x, 4.62, -0.6), color, if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic)
	end
end

local function sockets(rig: Model)
	for _, x in { -0.22, 0.22 } do
		add(rig, "Head", "Rongga", V(0.3, 0.3, 0.04), V(x, 4.6, -0.59), C(20, 16, 16))
		add(rig, "Head", "Pupil", V(0.08, 0.08, 0.05), V(x, 4.58, -0.61), C(230, 230, 210), Enum.Material.Neon)
	end
	add(rig, "Head", "Mulut", V(0.5, 0.12, 0.04), V(0, 4.15, -0.59), C(30, 20, 20))
end

local function emitter(parent: Instance, props: { [string]: any })
	local e = Instance.new("ParticleEmitter")
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

local function sound(parent: Instance, name: string, id: string, volume: number, rolloff: number, speed: number?): Sound
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = id
	s.Volume = volume
	s.Looped = true
	s.RollOffMaxDistance = rolloff
	s.RollOffMinDistance = 4
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.PlaybackSpeed = speed or 1
	s.Parent = parent
	return s
end

local BUILD: { [string]: () -> Model } = {}

-- Bu Kos: the landlady in a kebaya with a bun and a ring of keys.
BUILD.BuKos = function()
	local skin = C(206, 196, 176)
	local kebaya = C(64, 110, 84)
	local batik = C(110, 70, 40)
	local rig = r6(describe(skin, kebaya, kebaya, batik), "BuKos")
	add(rig, "Head", "Sanggul", V(0.9, 0.8, 0.8), V(0, 5.1, 0.55), C(60, 56, 54), Enum.Material.Fabric, { Shape = Enum.PartType.Ball })
	add(rig, "Head", "Rambut", V(1.24, 0.5, 1.24), V(0, 5.18, 0.04), C(140, 136, 130), Enum.Material.Fabric)
	add(rig, "Head", "Kacamata", V(1.0, 0.18, 0.05), V(0, 4.62, -0.62), C(40, 30, 20))
	sockets(rig)
	add(rig, "Torso", "Selendang", V(2.1, 0.5, 1.1), V(0, 3.8, 0), C(180, 60, 60), Enum.Material.Fabric)
	add(rig, "Torso", "Kancing", V(0.2, 1.4, 0.05), V(0, 3.0, -0.53), C(212, 170, 70), Enum.Material.Metal)
	for i, y in { 1.4, 1.0, 0.6 } do
		add(rig, "Left Leg", "Batik" .. i, V(1.05, 0.12, 1.05), V(-0.5, y, 0), C(200, 160, 80), Enum.Material.Fabric)
		add(rig, "Right Leg", "BatikK" .. i, V(1.05, 0.12, 1.05), V(0.5, y, 0), C(200, 160, 80), Enum.Material.Fabric)
	end
	local ring = add(rig, "Torso", "Kunci", V(0.5, 0.5, 0.1), V(0.9, 2.15, -0.45), C(181, 148, 72), Enum.Material.Metal)
	for i = 1, 4 do
		add(rig, "Torso", "AnakKunci" .. i, V(0.08, 0.35, 0.05), V(0.75 + i * 0.07, 1.85, -0.48), C(200, 190, 150), Enum.Material.Metal)
	end
	emitter(rig.Torso, {
		Name = "Uap",
		Color = ColorSequence.new(C(150, 220, 170)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(1, 1) }),
		Size = NumberSequence.new(1.5, 3),
		Lifetime = NumberRange.new(2, 3),
		Rate = 6,
		Speed = NumberRange.new(0.5, 1),
		LightEmission = 0.2,
		SpreadAngle = Vector2.new(180, 180),
	})
	sound(ring, "Kunci", "rbxassetid://9113849375", 0.5, 34)
	return rig
end

-- Pak Darsa: thin, blindfolded, a tape measure round the neck, red thread.
BUILD.Penjahit = function()
	local skin = C(170, 130, 100)
	local rig = r6(describe(skin, C(220, 216, 200), skin, C(50, 46, 44)), "Penjahit")
	add(rig, "Head", "PenutupMata", V(1.26, 0.35, 1.26), V(0, 4.62, 0), C(236, 230, 214), Enum.Material.Fabric)
	add(rig, "Head", "Peci", V(1.3, 0.5, 1.3), V(0, 5.4, 0), C(36, 34, 36), Enum.Material.Fabric)
	add(rig, "Head", "Mulut", V(0.5, 0.1, 0.04), V(0, 4.15, -0.59), C(60, 30, 30))
	add(rig, "Torso", "Meteran", V(0.3, 2.0, 0.08), V(-0.5, 3.2, -0.55), C(230, 200, 60), Enum.Material.Fabric)
	add(rig, "Torso", "Meteran2", V(0.3, 2.0, 0.08), V(0.5, 3.2, -0.55), C(230, 200, 60), Enum.Material.Fabric)
	add(rig, "Right Arm", "Benang", V(0.06, 2.6, 0.06), V(1.5, 1.2, -0.3), C(200, 30, 30), Enum.Material.Fabric)
	add(rig, "Right Arm", "Gunting", V(0.15, 0.6, 0.3), V(1.5, 0.75, -0.2), C(180, 180, 186), Enum.Material.Metal)
	sound(rig.Torso, "Langkah", "rbxasset://sounds/action_footsteps_plastic.mp3", 0.4, 30, 0.7)
	return rig
end

-- Anak di Plafon: a small grey child with hollow eyes (moved on the ceiling, anchored).
BUILD.Plafon = function()
	local skin = C(170, 172, 168)
	local rig = r6(describe(skin, C(120, 60, 60), skin, C(60, 64, 80)), "Plafon")
	add(rig, "Head", "Rambut", V(1.24, 0.4, 1.24), V(0, 5.2, 0.04), C(30, 26, 24), Enum.Material.Fabric)
	for i, y in { 3.6, 3.1, 2.6 } do
		add(rig, "Torso", "Garis" .. i, V(2.04, 0.15, 1.04), V(0, y, 0), C(230, 220, 200), Enum.Material.Fabric)
	end
	for _, x in { -0.22, 0.22 } do
		add(rig, "Head", "Rongga", V(0.32, 0.34, 0.04), V(x, 4.6, -0.59), C(8, 8, 8))
	end
	add(rig, "Head", "Mulut", V(0.3, 0.3, 0.04), V(0, 4.1, -0.59), C(8, 8, 8))
	rig:ScaleTo(0.62)
	return rig
end

-- Nyonya di Cermin: white kebaya, very long black hair over the face.
BUILD.Cermin = function()
	local skin = C(226, 222, 214)
	local dress = C(232, 228, 216)
	local rig = r6(describe(skin, dress, skin, dress), "Cermin")
	add(rig, "Head", "Rambut", V(1.3, 1.3, 1.3), V(0, 4.7, 0.05), C(14, 12, 12), Enum.Material.Fabric)
	add(rig, "Head", "RambutDepan", V(1.1, 2.6, 0.12), V(0, 3.9, -0.66), C(14, 12, 12), Enum.Material.Fabric)
	add(rig, "Torso", "RambutBelakang", V(1.6, 3.4, 0.2), V(0, 3.3, 0.62), C(14, 12, 12), Enum.Material.Fabric)
	add(rig, "Torso", "Kain", V(2.2, 3.4, 1.4), V(0, 0.9, 0), dress, Enum.Material.Fabric)
	add(rig, "Head", "Mata", V(0.12, 0.12, 0.05), V(0.18, 4.6, -0.73), C(200, 30, 30), Enum.Material.Neon)
	return rig
end

-- Si Hitam: a tall faceless shadow.
BUILD.Hitam = function()
	local black = C(6, 6, 8)
	local rig = r6(describe(black, black, black, black), "Hitam")
	add(rig, "Torso", "Jubah", V(2.4, 3.6, 1.6), V(0, 1.6, 0), black, Enum.Material.Fabric)
	add(rig, "Head", "Tudung", V(1.4, 1.4, 1.4), V(0, 4.6, 0.05), black, Enum.Material.Fabric)
	eyes(rig, C(120, 120, 140), true)
	for _, p in rig:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "Mata" then
			p.Material = Enum.Material.SmoothPlastic
			p.Color = black
			p.Reflectance = 0
		end
	end
	emitter(rig.Torso, {
		Name = "Asap",
		Color = ColorSequence.new(C(0, 0, 0)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }),
		Size = NumberSequence.new(2, 4),
		Lifetime = NumberRange.new(1.5, 2.5),
		Rate = 14,
		Speed = NumberRange.new(0.3, 0.8),
		LightEmission = 0,
		LightInfluence = 0,
		SpreadAngle = Vector2.new(180, 180),
	})
	rig:ScaleTo(1.25)
	return rig
end

-- Juragan Tanah: a big man in batik and blangkon with a walking stick.
BUILD.Juragan = function()
	local skin = C(160, 112, 80)
	local batik = C(120, 70, 30)
	local rig = r6(describe(skin, batik, batik, C(50, 40, 34)), "Juragan")
	add(rig, "Head", "Blangkon", V(1.3, 0.6, 1.3), V(0, 5.35, 0), C(80, 50, 26), Enum.Material.Fabric)
	add(rig, "Head", "Mondolan", V(0.6, 0.5, 0.4), V(0, 5.1, 0.7), C(80, 50, 26), Enum.Material.Fabric)
	add(rig, "Head", "Kumis", V(0.7, 0.14, 0.05), V(0, 4.32, -0.61), C(30, 24, 20))
	sockets(rig)
	add(rig, "Torso", "Perut", V(2.2, 1.6, 1.4), V(0, 2.4, -0.1), batik, Enum.Material.Fabric)
	for i, y in { 3.6, 3.0, 2.4 } do
		add(rig, "Torso", "Motif" .. i, V(2.25, 0.15, 1.45), V(0, y, -0.1), C(210, 170, 90), Enum.Material.Fabric)
	end
	add(rig, "Right Arm", "Tongkat", V(0.2, 3.6, 0.2), V(1.5, 0.6, -0.4), C(60, 40, 24), Enum.Material.Wood)
	add(rig, "Right Arm", "Cincin", V(0.25, 0.1, 0.25), V(1.5, 1.2, -0.1), C(212, 170, 70), Enum.Material.Metal)
	rig:ScaleTo(1.25)
	return rig
end

-- Juragan Sentosa (Malam Pelunasan).
BUILD.Sentosa = function()
	local skin = C(180, 140, 110)
	local safari = C(226, 220, 200)
	local rig = r6(describe(skin, safari, safari, safari), "Sentosa")
	add(rig, "Head", "Peci", V(1.3, 0.55, 1.3), V(0, 5.4, 0), C(20, 20, 22), Enum.Material.Fabric)
	add(rig, "Head", "Bayang", V(1.22, 0.9, 0.05), V(0, 4.55, -0.6), C(10, 10, 12))
	eyes(rig, C(230, 200, 120), true)
	add(rig, "Torso", "Saku", V(0.5, 0.4, 0.05), V(-0.5, 3.4, -0.52), C(200, 194, 176))
	add(rig, "Torso", "Saku2", V(0.5, 0.4, 0.05), V(0.5, 3.4, -0.52), C(200, 194, 176))
	add(rig, "Left Arm", "Cincin", V(0.25, 0.12, 0.25), V(-1.5, 1.15, -0.1), C(212, 170, 70), Enum.Material.Metal)
	add(rig, "Right Arm", "Cincin", V(0.25, 0.12, 0.25), V(1.5, 1.15, -0.1), C(212, 170, 70), Enum.Material.Metal)
	rig:ScaleTo(1.15)
	return rig
end

local function store(): Folder
	local f = ServerStorage:FindFirstChild("RSGhosts")
	if not f then
		f = Instance.new("Folder")
		f.Name = "RSGhosts"
		f.Parent = ServerStorage
	end
	return f :: Folder
end

function GhostModels.get(id: string): Model
	local folder = store()
	local template = folder:FindFirstChild(id) :: Model?
	if not template then
		local builder = BUILD[id]
		assert(builder, "no ghost model " .. id)
		template = builder()
		local t = template :: Model
		t.Parent = folder
	end
	local clone = (template :: Model):Clone()
	CollectionService:AddTag(clone, "Ghost")
	for _, p in clone:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanQuery = p.Name == "HumanoidRootPart" or p.Name == "Head" or p.Name == "Torso"
			p.CanTouch = false
			p.CastShadow = true
		end
	end
	local root = clone:FindFirstChild("HumanoidRootPart") :: BasePart
	root.CanCollide = true
	local torso = clone:FindFirstChild("Torso") :: BasePart?
	if torso then
		torso.CanCollide = true
	end
	return clone
end

function GhostModels.prebuild()
	for id in BUILD do
		local ok, err = pcall(function()
			local m = GhostModels.get(id)
			m:Destroy()
		end)
		if not ok then
			warn("[RumahSitaan] ghost model", id, err)
		end
	end
end

return GhostModels
