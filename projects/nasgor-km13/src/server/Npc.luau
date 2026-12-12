-- Builds every character (regulars, random buyers, ghosts, cutscene actors) and moves
-- them. R6 characters walk with Roblox's own R6 animations; "Parts" ghosts are moved by
-- sliding their anchored Root (the client adds hop/float/sway).

local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostBuilder = require(ReplicatedStorage.Shared.GhostBuilder)
local Util = require(ReplicatedStorage.Shared.Util)

local Npc = {}

local V = Vector3.new
local C = Color3.fromRGB

local SKIN = {
	C(234, 192, 160), C(222, 170, 130), C(204, 142, 105), C(190, 128, 92), C(176, 116, 82), C(160, 104, 72),
	C(150, 98, 66), C(138, 88, 60), C(124, 80, 54), C(214, 160, 120), C(196, 140, 100), C(168, 112, 78),
}
local SHIRTS = {
	C(60, 90, 140), C(140, 40, 40), C(40, 110, 70), C(200, 180, 120), C(90, 90, 95), C(230, 230, 225),
	C(120, 70, 120), C(200, 120, 40), C(40, 60, 90), C(150, 150, 60), C(70, 130, 150), C(170, 90, 80),
}
local PANTS = { C(40, 45, 60), C(30, 30, 32), C(80, 70, 55), C(55, 75, 110), C(70, 70, 70), C(100, 85, 60) }

-------------------------------------------------------------------------------------------
-- Appearance helpers
-------------------------------------------------------------------------------------------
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

local function spec(name: string, size: { number }, pos: { number }, color: Color3, group: string?, material: string?, extra: { [string]: any }?)
	local s: { [string]: any } = {
		name = name,
		size = size,
		pos = pos,
		color = { math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5) },
		group = group,
		material = material,
	}
	if extra then
		for k, v in extra do
			s[k] = v
		end
	end
	return s
end

local SANDALS = function(color: Color3)
	return {
		spec("SandalKiri", { 1.02, 0.15, 1.15 }, { -0.5, 0.08, -0.05 }, color),
		spec("SandalKanan", { 1.02, 0.15, 1.15 }, { 0.5, 0.08, -0.05 }, color),
	}
end

local function concat(...): { any }
	local out = {}
	for _, list in { ... } do
		for _, v in list do
			table.insert(out, v)
		end
	end
	return out
end

local function human(desc: HumanoidDescription, parts: { any }, name: string): Model
	local rig = GhostBuilder.r6(desc)
	rig.Name = name
	GhostBuilder.dress(rig, parts, { groups = {} })
	return rig
end

-- Regular customers and cutscene people. Each returns an R6 model.
local LOOKS: { [string]: (rng: Random?) -> Model } = {}

LOOKS.PakRT = function()
	local batik = C(130, 82, 44)
	return human(describe(C(196, 140, 100), batik, batik, C(36, 36, 40)), concat({
		spec("Peci", { 1.3, 0.5, 1.3 }, { 0, 5.42, 0 }, C(52, 48, 50), "head", "Fabric"),
		spec("Batik1", { 2.03, 0.14, 1.03 }, { 0, 2.4, 0 }, C(90, 52, 26), nil, "Fabric"),
		spec("Batik2", { 2.03, 0.14, 1.03 }, { 0, 3.0, 0 }, C(214, 170, 90), nil, "Fabric"),
		spec("Batik3", { 2.03, 0.14, 1.03 }, { 0, 3.6, 0 }, C(90, 52, 26), nil, "Fabric"),
		spec("Kumis", { 0.6, 0.12, 0.04 }, { 0, 4.45, -0.64 }, C(40, 30, 25), "head"),
	}, SANDALS(C(60, 40, 30))), "PakRT")
end

LOOKS.BangUcok = function()
	local skin = C(150, 100, 70)
	return human(describe(skin, C(236, 236, 230), skin, C(50, 70, 110)), concat({
		spec("Handuk", { 2.1, 0.35, 1.15 }, { 0, 3.88, 0 }, C(60, 140, 90), nil, "Fabric"),
		spec("HandukUjung", { 0.5, 1.0, 0.08 }, { -0.55, 3.35, -0.56 }, C(60, 140, 90), nil, "Fabric"),
		spec("Topi", { 1.3, 0.35, 1.5 }, { 0, 5.3, -0.12 }, C(200, 60, 40), "head", "Fabric"),
	}, SANDALS(C(30, 30, 30))), "BangUcok")
end

LOOKS.Rendi = function()
	local jacket = C(28, 150, 138)
	local parts = {
		spec("StripReflektif", { 2.04, 0.16, 1.04 }, { 0, 2.55, 0 }, C(225, 225, 215)),
		spec("LogoJaket", { 0.6, 0.35, 0.05 }, { -0.5, 3.5, -0.53 }, C(245, 245, 240)),
		spec("Helm", { 1.6, 1.45, 1.6 }, { 0, 5.2, 0 }, C(28, 150, 138), "head"),
		spec("Visor", { 1.32, 0.62, 0.08 }, { 0, 5.15, -0.82 }, C(40, 50, 60), "head", "Glass", { transparency = 0.3 }),
		spec("HelmTangan", { 1.2, 1.1, 1.2 }, { -1.6, 1.7, -0.3 }, C(28, 150, 138), "armL", nil, { transparency = 1 }),
		spec("SepatuKiri", { 1.04, 0.35, 1.15 }, { -0.5, 0.17, -0.05 }, C(25, 25, 28)),
		spec("SepatuKanan", { 1.04, 0.35, 1.15 }, { 0.5, 0.17, -0.05 }, C(25, 25, 28)),
	}
	local rig = human(describe(C(190, 128, 92), jacket, jacket, C(42, 56, 86)), parts, "Rendi")
	local logo = rig:FindFirstChild("LogoJaket")
	if logo then
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.Parent = logo
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.TextScaled = true
		t.Text = "JekNesia"
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = C(28, 150, 138)
		t.Parent = gui
	end
	return rig
end

local function tioParts(hoodUp: boolean)
	local hoodie = C(120, 120, 126)
	local parts = {
		spec("Ransel", { 1.6, 1.8, 0.8 }, { 0, 3.0, 0.9 }, C(40, 60, 90), nil, "Fabric"),
		spec("SakuHoodie", { 1.2, 0.5, 0.05 }, { 0, 2.4, -0.53 }, C(105, 105, 110), nil, "Fabric"),
	}
	if hoodUp then
		table.insert(parts, spec("Tudung", { 1.45, 1.45, 1.45 }, { 0, 4.72, 0.05 }, hoodie, "head", "Fabric"))
		table.insert(parts, spec("TudungDepan", { 1.2, 1.1, 0.1 }, { 0, 4.62, -0.66 }, C(14, 14, 16), "head"))
	else
		table.insert(parts, spec("TudungTurun", { 1.4, 0.6, 0.6 }, { 0, 4.1, 0.6 }, hoodie, nil, "Fabric"))
		table.insert(parts, spec("Rambut", { 1.3, 0.35, 1.3 }, { 0, 5.18, 0.05 }, C(30, 25, 22), "head", "Fabric"))
	end
	return concat(parts, SANDALS(C(80, 80, 80)))
end

LOOKS.Tio = function()
	local hoodie = C(120, 120, 126)
	return human(describe(C(214, 160, 120), hoodie, hoodie, C(50, 64, 96)), tioParts(false), "Tio")
end

LOOKS.PakDarto = function()
	local shirt = C(228, 228, 222)
	return human(describe(C(176, 116, 82), shirt, shirt, C(30, 40, 70)), {
		spec("TopiSatpam", { 1.35, 0.4, 1.5 }, { 0, 5.35, -0.1 }, C(30, 40, 70), "head", "Fabric"),
		spec("Lencana", { 0.35, 0.35, 0.05 }, { -0.5, 3.55, -0.53 }, C(220, 180, 60), nil, "Metal"),
		spec("Sabuk", { 2.03, 0.22, 1.03 }, { 0, 2.1, 0 }, C(20, 20, 20)),
		spec("SepatuKiri", { 1.04, 0.3, 1.15 }, { -0.5, 0.15, -0.05 }, C(20, 20, 20)),
		spec("SepatuKanan", { 1.04, 0.3, 1.15 }, { 0.5, 0.15, -0.05 }, C(20, 20, 20)),
	}, "PakDarto")
end

LOOKS.BangJago = function()
	local leather = C(24, 22, 22)
	return human(describe(C(160, 104, 72), leather, leather, C(40, 45, 60)), {
		spec("Kacamata", { 1.1, 0.25, 0.06 }, { 0, 4.75, -0.65 }, C(10, 10, 10), "head", "Glass"),
		spec("Kalung", { 1.0, 0.12, 0.06 }, { 0, 3.85, -0.53 }, C(230, 190, 60), nil, "Metal"),
		spec("Rambut", { 1.3, 0.3, 1.3 }, { 0, 5.15, 0.05 }, C(20, 18, 16), "head", "Fabric"),
		spec("SepatuKiri", { 1.04, 0.3, 1.15 }, { -0.5, 0.15, -0.05 }, C(60, 40, 25)),
		spec("SepatuKanan", { 1.04, 0.3, 1.15 }, { 0.5, 0.15, -0.05 }, C(60, 40, 25)),
	}, "BangJago")
end

LOOKS.AnakBuah = function()
	local shirt = C(50, 50, 55)
	return human(describe(C(150, 98, 66), shirt, C(150, 98, 66), C(30, 30, 32)), SANDALS(C(30, 30, 30)), "AnakBuah")
end

LOOKS.Ibu = function()
	local daster = C(150, 70, 110)
	return human(describe(C(204, 142, 105), daster, daster, daster), {
		-- set back so the face shows in front of it (a centred box hid the whole head)
		spec("Kerudung", { 1.5, 1.4, 1.15 }, { 0, 4.75, 0.25 }, C(230, 220, 200), "head", "Fabric"),
		spec("KerudungBahu", { 2.2, 0.6, 1.2 }, { 0, 3.8, 0 }, C(230, 220, 200), nil, "Fabric"),
		spec("Daster", { 2.1, 2.0, 1.1 }, { 0, 1.1, 0 }, daster, nil, "Fabric"),
	}, "Ibu")
end

LOOKS.PakMin = function()
	local shirt = C(110, 96, 70)
	return human(describe(C(160, 104, 72), shirt, C(160, 104, 72), C(90, 60, 110)), concat({
		spec("Peci", { 1.3, 0.45, 1.3 }, { 0, 5.4, 0 }, C(30, 30, 30), "head", "Fabric"),
		spec("Sarung", { 2.1, 1.6, 1.1 }, { 0, 1.3, 0 }, C(90, 60, 110), nil, "Fabric"),
	}, SANDALS(C(40, 40, 40))), "PakMin")
end

LOOKS.Acak = function(rng: Random?)
	local r = rng or Random.new()
	local skin = SKIN[r:NextInteger(1, #SKIN)]
	local shirt = SHIRTS[r:NextInteger(1, #SHIRTS)]
	local short = r:NextNumber() < 0.4
	local pants = PANTS[r:NextInteger(1, #PANTS)]
	local parts = SANDALS(C(40 + r:NextInteger(0, 60), 40, 30))
	local extra = r:NextInteger(1, 5)
	if extra == 1 then
		table.insert(parts, spec("Topi", { 1.3, 0.35, 1.5 }, { 0, 5.3, -0.12 }, SHIRTS[r:NextInteger(1, #SHIRTS)], "head", "Fabric"))
	elseif extra == 2 then
		table.insert(parts, spec("Tas", { 1.4, 1.6, 0.7 }, { 0, 3.0, 0.85 }, C(60, 50, 40), nil, "Fabric"))
	elseif extra == 3 then
		table.insert(parts, spec("Peci", { 1.3, 0.5, 1.3 }, { 0, 5.42, 0 }, C(25, 25, 28), "head", "Fabric"))
	elseif extra == 4 then
		table.insert(parts, spec("Rambut", { 1.3, 0.35, 1.3 }, { 0, 5.18, 0.05 }, C(25, 20, 18), "head", "Fabric"))
	end
	return human(describe(skin, shirt, if short then skin else shirt, pants), parts, "Pembeli")
end

LOOKS.Bima = function()
	local rig = human(describe(C(214, 160, 120), C(240, 200, 60), C(214, 160, 120), C(60, 80, 140)), {
		spec("Rambut", { 1.3, 0.35, 1.3 }, { 0, 5.18, 0.05 }, C(25, 20, 18), "head", "Fabric"),
	}, "Bima")
	pcall(function()
		rig:ScaleTo(0.65)
	end)
	rig:SetAttribute("Scale", 0.65) -- cutscenes lift R6 actors by 3 × Scale
	return rig
end

-------------------------------------------------------------------------------------------
-- Ghost and special models
-------------------------------------------------------------------------------------------
local UCUP_GROUPS = {
	head = { pivot = { 0, 2.75, 0 } },
	legL = { pivot = { -0.35, 1.4, 0 } },
	legR = { pivot = { 0.35, 1.4, 0 } },
	armL = { pivot = { -1.05, 2.7, 0 } },
	armR = { pivot = { 1.05, 2.7, 0 } },
}
local UCUP_PART_GROUP = {
	KakiKiri = "legL", SandalKiri = "legL", KakiKanan = "legR", SandalKanan = "legR",
	LenganKiri = "armL", LenganKaosKiri = "armL", LenganKanan = "armR", LenganKaosKanan = "armR",
	Kepala = "head", Rambut = "head", Poni = "head", MataKiri = "head", MataKanan = "head", Mulut = "head",
}

function Npc.buildUcup(): Model
	local def = table.clone(GhostBuilder.resolve("ucup"))
	def.parts = {}
	for _, p in GhostBuilder.resolve("ucup").parts do
		local copy = table.clone(p)
		copy.group = UCUP_PART_GROUP[p.name]
		table.insert(def.parts, copy)
	end
	def.groups = UCUP_GROUPS
	def.motion = "kidWalk"
	local m = GhostBuilder.build(def)
	m.Name = "Ucup"
	return m
end

local function emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

local function petals(model: Model)
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then
		return
	end
	local att = Instance.new("Attachment")
	att.Position = V(0, 5, 0)
	att.Parent = root
	emitter(att, {
		Name = "Kamboja",
		Color = ColorSequence.new(C(255, 252, 240), C(250, 220, 120)),
		Size = NumberSequence.new(0.18),
		Rate = 3,
		Lifetime = NumberRange.new(3),
		Speed = NumberRange.new(0.3),
		Acceleration = V(0, -2, 0),
		SpreadAngle = Vector2.new(180, 180),
		RotSpeed = NumberRange.new(-60, 60),
		LightEmission = 0.2,
	})
end

local function smoke(model: Model, height: number, color: Color3, rate: number)
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then
		return
	end
	local att = Instance.new("Attachment")
	att.Position = V(0, height, 0)
	att.Parent = root
	emitter(att, {
		Name = "Asap",
		Color = ColorSequence.new(color),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1.6) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) }),
		Rate = rate,
		Lifetime = NumberRange.new(2.5),
		Speed = NumberRange.new(0.4),
		Acceleration = V(0, 0.6, 0),
		SpreadAngle = Vector2.new(25, 25),
	})
end

local function drips(model: Model)
	for _, name in { "Torso", "Left Arm", "Right Arm" } do
		local part = model:FindFirstChild(name)
		if part then
			emitter(part, {
				Name = "Tetes",
				Color = ColorSequence.new(C(170, 200, 230)),
				Size = NumberSequence.new(0.07),
				Transparency = NumberSequence.new(0.3),
				Rate = 8,
				Lifetime = NumberRange.new(0.6),
				Speed = NumberRange.new(0),
				Acceleration = V(0, -20, 0),
				EmissionDirection = Enum.NormalId.Bottom,
			})
		end
	end
end

local function eyesGlow(model: Model, names: { string }, color: Color3)
	for _, n in names do
		local p = model:FindFirstChild(n, true)
		if p and p:IsA("BasePart") then
			local light = Instance.new("PointLight")
			light.Range = 4
			light.Brightness = 0.8
			light.Color = color
			light.Parent = p
		end
	end
end

local PASSENGER_STYLES = {
	{ shirt = nil, legs = nil }, -- blue checked shirt (data)
	{ shirt = C(70, 120, 80), legs = C(90, 70, 50), noChecks = true }, -- green kebaya
	{ shirt = C(236, 236, 230), legs = C(110, 110, 115), noChecks = true }, -- school uniform
}

local function generatePassenger(style: number): Model
	local m = GhostBuilder.buildR6("penumpang98")
	local s = PASSENGER_STYLES[style] or PASSENGER_STYLES[1]
	if s.shirt then
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") then
				if d.Name == "Torso" or d.Name == "Kerah" then
					d.Color = s.shirt
				elseif d.Name:match("^Kotak") and s.noChecks then
					d:Destroy()
				elseif d.Name == "Left Leg" or d.Name == "Right Leg" then
					d.Color = s.legs
				end
			end
		end
		local bc = m:FindFirstChildOfClass("BodyColors")
		if bc then
			bc.TorsoColor3 = s.shirt
			bc.LeftLegColor3 = s.legs
			bc.RightLegColor3 = s.legs
		end
	end
	drips(m)
	return m
end

local avatarCache: { [number]: HumanoidDescription } = {}

function Npc.avatarDescription(player: Player?): HumanoidDescription?
	if not player then
		return nil
	end
	local cached = avatarCache[player.UserId]
	if cached then
		return cached:Clone()
	end
	local ok, result = pcall(Players.GetHumanoidDescriptionFromUserId, Players, math.max(1, player.UserId))
	if ok and result then
		avatarCache[player.UserId] = result
		return result:Clone()
	end
	return nil
end

-- The player's own avatar as an R6 rig wearing Dimas's dark green apron.
function Npc.buildDimas(player: Player?, opts: { [string]: any }?): Model
	local rig = GhostBuilder.r6(Npc.avatarDescription(player))
	rig.Name = "Dimas"
	local o = opts or {}
	local apron = if o.batik then C(120, 72, 36) else C(30, 80, 50)
	local parts = {
		spec("Celemek", { 1.7, 2.1, 0.08 }, { 0, 2.6, -0.56 }, apron, nil, "Fabric"),
		spec("TaliCelemek", { 1.8, 0.12, 0.06 }, { 0, 3.55, -0.6 }, C(25, 65, 40), nil, "Fabric"),
	}
	if o.batik then
		-- simple batik bands (cosmetic game pass)
		for i, y in { 2.0, 2.6, 3.2 } do
			table.insert(parts, spec("Batik" .. i, { 1.72, 0.12, 0.09 }, { 0, y, -0.57 }, C(220, 170, 80), nil, "Fabric"))
		end
	end
	GhostBuilder.dress(rig, parts, { groups = {} })
	if o.old then
		-- grey the avatar's own hair (a cap on top of it looked like a white slab); the cap
		-- is only for avatars without hair
		local greyed = false
		for _, acc in rig:GetChildren() do
			local handle = acc:FindFirstChild("Handle")
			if acc:IsA("Accessory") and handle and handle:IsA("BasePart")
				and (acc.AccessoryType == Enum.AccessoryType.Hair or string.find(string.lower(acc.Name), "hair") ~= nil) then
				local mesh = handle:FindFirstChildOfClass("SpecialMesh")
				if mesh then
					mesh.TextureId = ""
				elseif handle:IsA("MeshPart") then
					handle.TextureID = ""
				end
				local look = handle:FindFirstChildOfClass("SurfaceAppearance")
				if look then
					look:Destroy()
				end
				handle.Color = C(190, 190, 190)
				greyed = true
			end
		end
		if not greyed then
			GhostBuilder.dress(rig, { spec("UbanTua", { 1.32, 0.3, 1.32 }, { 0, 5.18, 0.04 }, C(190, 190, 190), "head", "Fabric") }, { groups = {} })
		end
	end
	return rig
end

-- Customer models by kind, built from parts and the ghost data (see Npc.build).
local function generate(kind: string, entry: { [string]: any }, player: Player?): Model
	local rng = Random.new(entry.seed or 1)
	local m: Model
	if kind == "Acak" then
		m = LOOKS.Acak(rng)
	elseif LOOKS[kind] then
		m = LOOKS[kind](rng)
	elseif kind == "Ucup" then
		m = Npc.buildUcup()
	elseif kind == "MbakSari" then
		m = GhostBuilder.buildR6("sari_asli")
		local tag = m:FindFirstChild("PapanNama")
		if tag then
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Front
			gui.Parent = tag
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.TextScaled = true
			t.Text = "SARI"
			t.Font = Enum.Font.GothamBold
			t.TextColor3 = C(40, 80, 170)
			t.Parent = gui
		end
		m.Name = "MbakSari"
	elseif kind == "pakrt_palsu" then
		m = LOOKS.PakRT()
		GhostBuilder.setShadows(m, false)
	elseif kind == "tio_palsu" then
		local hoodie = C(120, 120, 126)
		m = human(describe(C(214, 160, 120), hoodie, hoodie, C(50, 64, 96)), tioParts(true), "Tio")
	elseif kind == "kembaran" then
		local desc = Npc.avatarDescription(player)
		m = GhostBuilder.buildR6("kembaran", desc)
	elseif kind == "penumpang98" then
		m = generatePassenger(entry.style or 1)
	elseif kind == "bapak_palsu" or kind == "ojol" or kind == "nenek" or kind == "sari_palsu" then
		m = GhostBuilder.buildR6(kind)
		if kind == "nenek" then
			smoke(m, 2.5, C(210, 210, 200), 3)
		end
	elseif kind == "kuntilanak" then
		local def = GhostBuilder.resolve("kuntilanak")
		if not entry.intro then
			-- the subtler version has no frangipani
			def = table.clone(def)
			def.parts = {}
			for _, p in GhostBuilder.resolve("kuntilanak").parts do
				if p.name ~= "KelopakKamboja" and p.name ~= "PutikKamboja" then
					table.insert(def.parts, p)
				end
			end
		end
		m = GhostBuilder.build(def)
		if entry.intro then
			petals(m)
		end
		eyesGlow(m, { "MataMerah" }, C(255, 40, 40))
	elseif kind == "genderuwo" then
		m = GhostBuilder.build("genderuwo")
		smoke(m, 6, C(120, 120, 120), 4)
		eyesGlow(m, { "MataKiri", "MataKanan" }, C(255, 50, 30))
	elseif kind == "tuyul" then
		m = GhostBuilder.build("tuyul")
	elseif kind == "pocong" then
		m = GhostBuilder.build("pocong")
	elseif kind == "mbah_beringin" then
		m = GhostBuilder.build("mbah_beringin")
		eyesGlow(m, { "MataKiri", "MataKanan" }, C(255, 210, 40))
	else
		m = LOOKS.Acak(rng)
	end
	return m
end

-------------------------------------------------------------------------------------------
-- Stored models: ServerStorage.KM13Models holds every NPC as a plain Model, to edit in
-- Studio like any other model; customers and cutscene actors are cloned from it.
-- Npc.exportModels (sync-studio --models) writes the folder from the builders above, which
-- also stand in for a model missing from it. Models made from the player's own avatar
-- (Dimas, kembaran) are always built at runtime.
-------------------------------------------------------------------------------------------
Npc.MODELS = "KM13Models"
local RANDOM_LOOKS = 12 -- stored variants of the random buyer

-- The stored model for a customer kind and its schedule entry.
local function modelName(kind: string, entry: { [string]: any }): string?
	if kind == "kembaran" then
		return nil
	elseif kind == "Acak" then
		return "Acak" .. ((entry.seed or 1) % RANDOM_LOOKS + 1)
	elseif kind == "kuntilanak" then
		return if entry.intro then "kuntilanak_intro" else "kuntilanak"
	elseif kind == "penumpang98" then
		return "Penumpang" .. math.clamp(entry.style or 1, 1, 3)
	end
	return kind
end

-- A copy of a stored model, or nil when the folder has no model by that name.
function Npc.stored(name: string): Model?
	local folder = ServerStorage:FindFirstChild(Npc.MODELS)
	local m = folder and folder:FindFirstChild(name)
	if m and m:IsA("Model") then
		return m:Clone()
	end
	return nil
end

function Npc.build(kind: string, entry: { [string]: any }, player: Player?): Model
	local name = modelName(kind, entry)
	return (name and Npc.stored(name)) or generate(kind, entry, player)
end

function Npc.buildPassenger(style: number): Model
	return Npc.stored("Penumpang" .. math.clamp(style, 1, 3)) or generatePassenger(style)
end

-- (Re)writes ServerStorage.KM13Models from the builders; run in Edit mode and save the
-- place. Returns the number of models written.
function Npc.exportModels(): number
	local old = ServerStorage:FindFirstChild(Npc.MODELS)
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = Npc.MODELS
	local count = 0
	local function put(name: string, build: () -> Model)
		local ok, m = pcall(build)
		if ok and m then
			m.Name = name
			m.Parent = folder
			count += 1
		else
			warn("[KM13] model", name, m)
		end
	end
	for _, kind in {
		"PakRT", "BangUcok", "MbakSari", "Rendi", "Tio", "PakDarto", "Ucup", "BangJago", "AnakBuah", "Ibu", "PakMin", "Bima",
		"pocong", "kuntilanak", "tuyul", "genderuwo", "ojol", "nenek", "sari_palsu", "pakrt_palsu", "tio_palsu", "bapak_palsu", "mbah_beringin",
	} do
		put(kind, function()
			return generate(kind, { seed = 1 }, nil)
		end)
	end
	put("kuntilanak_intro", function()
		return generate("kuntilanak", { intro = true }, nil)
	end)
	for i = 1, RANDOM_LOOKS do
		put("Acak" .. i, function()
			return generate("Acak", { seed = i * 7919 }, nil)
		end)
	end
	for i = 1, 3 do
		put("Penumpang" .. i, function()
			return generatePassenger(i)
		end)
	end
	put("PakKarto", function()
		return GhostBuilder.buildR6("bapak_asli")
	end)
	folder.Parent = ServerStorage
	return count
end

-------------------------------------------------------------------------------------------
-- Placement, animation and movement
-------------------------------------------------------------------------------------------
local function setupCollision(model: Model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "NPC"
			d.CanTouch = false
		end
	end
end

function Npc.place(model: Model, cf: CFrame, parent: Instance)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		-- R6 pivot is the HumanoidRootPart, 3 studs above the feet.
		model:PivotTo(cf * CFrame.new(0, 3 * (model:GetAttribute("Scale") or 1), 0))
		humanoid.WalkSpeed = Config.WALK_SPEED
		humanoid.AutoRotate = true
	else
		model:PivotTo(cf)
	end
	setupCollision(model)
	model.Parent = parent
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and not root.Anchored then
		pcall(function()
			root:SetNetworkOwner(nil)
		end)
	end
	CollectionService:AddTag(model, "Ghost")
end

local function animator(model: Model): Animator?
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid:FindFirstChildOfClass("Animator")
end

local tracks: { [Model]: { [string]: AnimationTrack } } = setmetatable({}, { __mode = "k" }) :: any

function Npc.play(model: Model, name: string, speed: number?, fade: number?): AnimationTrack?
	local anim = animator(model)
	if not anim then
		return nil
	end
	local cache = tracks[model]
	if not cache then
		cache = {}
		tracks[model] = cache
	end
	local track = cache[name]
	if not track then
		local animation = Instance.new("Animation")
		animation.AnimationId = (Config.ANIM :: any)[name]
		local ok, loaded = pcall(anim.LoadAnimation, anim, animation)
		if not ok then
			return nil
		end
		track = loaded
		cache[name] = track
		if name == "walk" or name == "idle" or name == "sit" then
			track.Looped = true
		end
	end
	if name == "walk" or name == "idle" or name == "sit" then
		for other, t in cache do
			if other ~= name and (other == "walk" or other == "idle" or other == "sit") and t.IsPlaying then
				t:Stop(fade or 0.2)
			end
		end
	end
	if not track.IsPlaying then
		track:Play(fade or 0.2, 1, speed or 1)
	else
		track:AdjustSpeed(speed or 1)
	end
	return track
end

function Npc.stop(model: Model, name: string)
	local cache = tracks[model]
	if cache and cache[name] then
		cache[name]:Stop(0.2)
	end
end

function Npc.root(model: Model): BasePart?
	return (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart) :: BasePart?
end

function Npc.position(model: Model): Vector3
	local root = Npc.root(model)
	if not root then
		return model:GetPivot().Position
	end
	if model:FindFirstChildOfClass("Humanoid") then
		return root.Position - V(0, 3 * (model:GetAttribute("Scale") or 1), 0)
	end
	return root.Position
end

-- Turns the model to face a world point (flat).
function Npc.face(model: Model, target: Vector3)
	local pos = Npc.position(model)
	local look = V(target.X, pos.Y, target.Z)
	if (look - pos).Magnitude < 0.01 then
		return
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local root = Npc.root(model) :: BasePart
		root.CFrame = CFrame.lookAt(root.Position, V(look.X, root.Position.Y, look.Z))
	else
		model:PivotTo(CFrame.lookAt(pos, look))
	end
end

-- Pathfinding agent, used only when the straight line is blocked: an R6 body is 4 studs
-- wide with its arms, so posts (tent, street lamp, halte, patok) are passed with room.
-- Pathfinding works on 4-stud voxels, too coarse for the stall (the counter spot is under
-- 2 studs from the cart), so the open ground around it is walked in straight lines.
local AGENT = { AgentRadius = 1.6, AgentHeight = 5.5, AgentCanJump = false, WaypointSpacing = 3 }

-- Whether a body can walk the straight line on flat ground: the upper body with its arms
-- (posts, the cart top, chair backs) and the legs (bench, basin, chair seats) are swept
-- along it against the level's solid parts.
local function clearLine(from: Vector3, to: Vector3): boolean
	local level = workspace:FindFirstChild("KM13")
	local a, b = V(from.X, 0, from.Z), V(to.X, 0, to.Z)
	local dir = b - a
	if not level or dir.Magnitude < 0.1 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { level }
	params.RespectCanCollide = true
	local look = CFrame.lookAt(a, b)
	return workspace:Blockcast(look + V(0, 3.5, 0), V(2.6, 3, 0.8), dir, params) == nil
		and workspace:Blockcast(look + V(0, 1.15, 0), V(1.4, 1.4, 0.8), dir, params) == nil
end

-- Points from `from` to `to`: the straight line when it is clear, otherwise a path around
-- the obstacles, unless that path is missing or a long detour (then the straight line).
local function route(from: Vector3, to: Vector3): { Vector3 }
	local straight = Util.flat(from, to)
	if straight < 2.5 or clearLine(from, to) then
		return { to }
	end
	local path = PathfindingService:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return { to }
	end
	local out = {}
	local length, last = 0, from
	for i, w in path:GetWaypoints() do
		if i > 1 then
			table.insert(out, w.Position)
			length += Util.flat(last, w.Position)
			last = w.Position
		end
	end
	if length > straight * 1.8 + 12 then
		return { to }
	end
	if #out == 0 or Util.flat(out[#out], to) > 0.5 then
		table.insert(out, to)
	end
	return out
end
Npc.route = route

-- Walks along waypoints, finding a way around obstacles between them. `opts.backward`
-- keeps the body facing `opts.faceTo` and plays the walk animation in reverse (Nenek,
-- Mbak Sari Palsu). `opts.shouldPause()` freezes the walker while it returns true (Pocong
-- that moves only when unseen).
function Npc.walk(model: Model, points: { Vector3 }, opts: { [string]: any }?)
	local o = opts or {}
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local speed = o.speed or (humanoid and humanoid.WalkSpeed) or Config.WALK_SPEED
	model:SetAttribute("Moving", true)
	if humanoid then
		humanoid.WalkSpeed = speed
		humanoid.AutoRotate = not o.backward
		local animSpeed = speed / 14.5 * (if o.backward or o.reverseAnim then -1 else 1) * (o.animScale or 1)
		Npc.play(model, "walk", animSpeed)
		for _, target in points do
			local root = Npc.root(model) :: BasePart
			local started = os.clock()
			local legs = route(Npc.position(model), target)
			local i = 1
			local rerouted = false
			local lastPos, lastMove = root.Position, os.clock()
			while i <= #legs and model.Parent and os.clock() - started < 40 do
				if o.shouldPause and o.shouldPause() then
					humanoid:Move(Vector3.zero)
					Npc.play(model, "idle")
					repeat
						task.wait(0.1)
					until not o.shouldPause()
					Npc.play(model, "walk", animSpeed)
					lastMove = os.clock()
				end
				local step = legs[i]
				-- MoveTo halts up to about a stud short of its point
				local reach = if i == #legs then 1.1 else 1.4
				local dist = (V(step.X, root.Position.Y, step.Z) - root.Position).Magnitude
				if dist < reach then
					i += 1
					continue
				end
				humanoid:MoveTo(step)
				if o.backward and o.faceTo then
					root.CFrame = CFrame.lookAt(root.Position, V(o.faceTo.X, root.Position.Y, o.faceTo.Z))
				end
				task.wait(0.15)
				-- stopped just short of the point: arrived. Blocked further away: find a new
				-- way once, then give up on this leg rather than walking into it forever
				if (root.Position - lastPos).Magnitude > 0.4 then
					lastPos, lastMove = root.Position, os.clock()
				elseif os.clock() - lastMove > 0.6 and dist < 1.8 then
					i += 1
					lastMove = os.clock()
				elseif os.clock() - lastMove > 2.5 then
					if rerouted then
						i += 1
					else
						rerouted = true
						legs = route(Npc.position(model), target)
						i = 1
					end
					lastMove = os.clock()
				end
			end
		end
		humanoid:Move(Vector3.zero)
		humanoid.AutoRotate = true
		Npc.play(model, "idle")
	else
		local root = model.PrimaryPart :: BasePart
		local legs = {}
		local from = Npc.position(model)
		for _, target in points do
			for _, step in route(from, target) do
				table.insert(legs, step)
			end
			from = target
		end
		for _, target in legs do
			local started = os.clock()
			-- step from wherever the root is now, so teleports and interruptions are safe
			while root.Parent and os.clock() - started < 60 do
				local dt = task.wait()
				if o.shouldPause and o.shouldPause() then
					model:SetAttribute("Moving", false)
					repeat
						task.wait(0.1)
					until not o.shouldPause()
					model:SetAttribute("Moving", true)
				end
				-- read the position after waiting, so a teleport in between is kept
				local cur = root.Position
				local delta = V(target.X, cur.Y, target.Z) - cur
				local dist = delta.Magnitude
				if dist < 0.05 then
					break
				end
				local dir = delta.Unit
				local facing = if o.backward and o.faceTo then V(o.faceTo.X, cur.Y, o.faceTo.Z) - cur else dir
				if facing.Magnitude < 0.01 then
					facing = dir
				end
				local p = cur + dir * math.min(dist, speed * dt)
				root.CFrame = CFrame.lookAt(p, p + V(facing.X, 0, facing.Z))
			end
		end
	end
	model:SetAttribute("Moving", false)
end

-------------------------------------------------------------------------------------------
-- Served food: a plate for eating here, a wrapped parcel in a kresek bag to take away
-------------------------------------------------------------------------------------------
local function foodPart(parent: Instance, props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

-- Builds the order as made (`extras` are the toppings the player chose), standing on the
-- origin: a plate when `takeaway` is false, otherwise a kresek bag with `qty` parcels.
function Npc.food(extras: { [string]: boolean }?, takeaway: boolean, qty: number?): Model
	local m = Instance.new("Model")
	local rice = if extras and extras.pedas then C(170, 84, 44) else C(176, 110, 52)
	local base: Part
	if takeaway then
		m.Name = "Bungkus"
		local n = math.clamp(qty or 1, 1, 3)
		local bag = foodPart(m, { Name = "Kresek", Size = V(1.1, 0.5 + 0.32 * n, 0.8), CFrame = CFrame.new(0, (0.5 + 0.32 * n) / 2, 0), Color = C(235, 235, 230), Material = Enum.Material.SmoothPlastic, Transparency = 0.35 })
		base = bag
		for i = 1, n do
			foodPart(m, { Name = "Nasi", Size = V(0.85, 0.28, 0.6), CFrame = CFrame.new(0, 0.18 + (i - 1) * 0.32, 0), Color = C(196, 160, 110), Material = Enum.Material.Fabric })
		end
		for _, x in { -0.32, 0.32 } do
			foodPart(m, { Name = "Tali", Size = V(0.08, 0.4, 0.5), CFrame = CFrame.new(x, bag.Size.Y + 0.15, 0), Color = C(235, 235, 230), Material = Enum.Material.SmoothPlastic, Transparency = 0.2 })
		end
		m:SetAttribute("Height", bag.Size.Y)
	else
		m.Name = "Piring"
		base = foodPart(m, { Name = "Piring", Shape = Enum.PartType.Cylinder, Size = V(0.12, 1.2, 1.2), CFrame = CFrame.new(0, 0.06, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = C(245, 245, 240) })
		foodPart(m, { Name = "Nasi", Size = V(0.7, 0.35, 0.7), CFrame = CFrame.new(0, 0.29, 0), Color = rice, Material = Enum.Material.Sand })
		if not (extras and extras.sayur) then
			foodPart(m, { Name = "Sayur", Size = V(0.22, 0.06, 0.22), CFrame = CFrame.new(0.3, 0.16, 0.32), Color = C(70, 140, 60) })
		end
		if extras and extras.telur then
			foodPart(m, { Name = "Telur", Shape = Enum.PartType.Cylinder, Size = V(0.05, 0.6, 0.6), CFrame = CFrame.new(0, 0.48, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = C(250, 250, 245) })
			foodPart(m, { Name = "Kuning", Shape = Enum.PartType.Ball, Size = V(0.22, 0.22, 0.22), CFrame = CFrame.new(0.04, 0.52, 0.04), Color = C(250, 190, 40) })
		end
	end
	-- pivot at the bottom centre, upright (a plate cylinder's own rotation lies on its side),
	-- carried by the plate or the bag: without a PrimaryPart the pivot would stay where the
	-- food was picked up, and setting it down later would shift it by the walk
	m.PrimaryPart = base
	base.PivotOffset = base.CFrame:ToObjectSpace(CFrame.new())
	return m
end

-- Puts a food model into a customer's hands, welded so it follows every step: a bag hangs
-- from the right hand; a plate is held in front of the chest with both arms forward.
-- Ghosts made of parts carry it in front of their body.
function Npc.carry(model: Model, item: Model)
	local takeaway = item.Name == "Bungkus"
	local torso = model:FindFirstChild("Torso") :: BasePart?
	local arm = model:FindFirstChild("Right Arm") :: BasePart?
	local anchor: BasePart?
	local cf: CFrame
	if takeaway and arm then
		anchor = arm
		-- handles in the fist at the end of the arm, the bag below them
		cf = arm.CFrame * CFrame.new(0, -1.3 - (item:GetAttribute("Height") or 1), 0)
	elseif torso then
		anchor = torso
		for _, name in { "Right Shoulder", "Left Shoulder" } do
			local joint = torso:FindFirstChild(name)
			if joint and joint:IsA("Motor6D") and not joint:GetAttribute("BaseC0") then
				joint:SetAttribute("BaseC0", joint.C0)
				joint.C0 = joint.C0 * CFrame.Angles(0, 0, math.rad(if name == "Right Shoulder" then 70 else -70))
			end
		end
		cf = torso.CFrame * CFrame.new(0, -0.35, -1.5)
	else
		anchor = Npc.root(model)
		local _, size = model:GetBoundingBox()
		local pivot = model:GetPivot()
		cf = pivot * CFrame.new(0, math.max(size.Y * 0.45, 1.2) - (if anchor and anchor.Name == "HumanoidRootPart" then 3 else 0), -1.2)
	end
	if not anchor then
		return
	end
	item:PivotTo(cf)
	for _, p in item:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = false
			p.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = anchor
			weld.Part1 = p
			weld.Parent = p
		end
	end
	item.Parent = model
end

-- Takes the food back out of a customer's hands (to set it down) and lowers the arms.
function Npc.drop(model: Model, item: Model, cf: CFrame)
	for _, p in item:GetDescendants() do
		if p:IsA("WeldConstraint") then
			p:Destroy()
		elseif p:IsA("BasePart") then
			p.Anchored = true
		end
	end
	item:PivotTo(cf)
	local torso = model:FindFirstChild("Torso")
	for _, name in { "Right Shoulder", "Left Shoulder" } do
		local joint = torso and torso:FindFirstChild(name)
		local base = joint and joint:GetAttribute("BaseC0")
		if joint and joint:IsA("Motor6D") and typeof(base) == "CFrame" then
			joint.C0 = base
			joint:SetAttribute("BaseC0", nil)
		end
	end
end

-- Instantly removes a model with a short fade (client-visible).
function Npc.vanish(model: Model, seconds: number?)
	if not model.Parent then
		return
	end
	local t = seconds or 0.6
	local parts = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(parts, { d, d.Transparency })
		elseif d:IsA("Decal") or d:IsA("ParticleEmitter") or d:IsA("BillboardGui") then
			if d:IsA("ParticleEmitter") then
				d.Enabled = false
			elseif d:IsA("BillboardGui") then
				d.Enabled = false
			else
				d.Transparency = 1
			end
		end
	end
	local steps = 8
	for i = 1, steps do
		for _, pair in parts do
			pair[1].Transparency = pair[2] + (1 - pair[2]) * i / steps
		end
		task.wait(t / steps)
	end
	model:Destroy()
end

-------------------------------------------------------------------------------------------
-- Speech bubble and patience bar
-------------------------------------------------------------------------------------------
function Npc.billboard(model: Model): BillboardGui
	local existing = model:FindFirstChild("Bubble")
	if existing then
		return existing :: BillboardGui
	end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("Kepala") or model:FindFirstChild("Helm") or Npc.root(model)
	local height = 0
	if head and head:IsA("BasePart") then
		height = head.Size.Y / 2 + 1.1
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Bubble"
	gui.Adornee = head :: BasePart
	gui.Size = UDim2.fromOffset(300, 110)
	gui.StudsOffset = V(0, height + 1.2, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 40
	gui.LightInfluence = 0
	gui.ResetOnSpawn = false
	local bubble = Instance.new("TextLabel")
	bubble.Name = "Text"
	bubble.AnchorPoint = Vector2.new(0.5, 1)
	bubble.Position = UDim2.new(0.5, 0, 1, -16)
	bubble.Size = UDim2.new(1, 0, 1, -18)
	bubble.BackgroundColor3 = C(14, 16, 22)
	bubble.BackgroundTransparency = 0.12
	bubble.TextColor3 = C(245, 238, 220)
	bubble.Font = Enum.Font.GothamMedium
	bubble.TextScaled = true
	bubble.TextWrapped = true
	bubble.Text = ""
	bubble.Visible = false
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = bubble
	local size = Instance.new("UITextSizeConstraint")
	size.MaxTextSize = 20
	size.MinTextSize = 11
	size.Parent = bubble
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = bubble
	bubble.Parent = gui
	local barBack = Instance.new("Frame")
	barBack.Name = "Patience"
	barBack.AnchorPoint = Vector2.new(0.5, 1)
	barBack.Position = UDim2.new(0.5, 0, 1, -2)
	barBack.Size = UDim2.new(0.6, 0, 0, 8)
	barBack.BackgroundColor3 = C(20, 20, 24)
	barBack.BorderSizePixel = 0
	barBack.Visible = false
	Instance.new("UICorner").Parent = barBack
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = C(120, 210, 120)
	fill.BorderSizePixel = 0
	Instance.new("UICorner").Parent = fill
	fill.Parent = barBack
	barBack.Parent = gui
	gui.Parent = model
	return gui
end

function Npc.say(model: Model, text: string?, persist: boolean?)
	local gui = Npc.billboard(model)
	local label = gui:FindFirstChild("Text") :: TextLabel
	if not text or text == "" then
		label.Visible = false
		return
	end
	label.Text = text
	label.Visible = true
	if not persist then
		local token = (gui:GetAttribute("Token") or 0) + 1
		gui:SetAttribute("Token", token)
		task.delay(math.clamp(#text / 14, 3.5, 8), function()
			if gui.Parent and gui:GetAttribute("Token") == token then
				local keep = gui:GetAttribute("Keep")
				if keep then
					label.Text = keep
				else
					label.Visible = false
				end
			end
		end)
	else
		gui:SetAttribute("Keep", text)
	end
end

function Npc.patience(model: Model, frac: number?)
	local gui = Npc.billboard(model)
	local bar = gui:FindFirstChild("Patience") :: Frame
	if frac == nil then
		bar.Visible = false
		return
	end
	bar.Visible = true
	local fill = bar:FindFirstChild("Fill") :: Frame
	local f = math.clamp(frac, 0, 1)
	fill.Size = UDim2.fromScale(f, 1)
	fill.BackgroundColor3 = C(220, 70, 60):Lerp(C(120, 210, 120), f)
end

return Npc
