-- Builds Workspace.Lobby: a roadside plaza at night with Pak Karto's cart, the big
-- NASI GORENG KM 13 sign and four party tents. Everything is plain parts with built-in
-- materials. The client fills in the tent signs and floor strips (Client.Tents).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Level = {}

local V = Vector3.new
local C = Color3.fromRGB
local M = Enum.Material

local function P(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: { [string]: any }?): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material or M.SmoothPlastic
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in props do
			(part :: any)[k] = v
		end
	end
	part.Parent = parent
	return part
end

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function surface(part: BasePart, face: Enum.NormalId, name: string?, pps: number?): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = name or ("Gui" .. face.Name)
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps or 50
	gui.LightInfluence = 0
	gui.Brightness = 1.4
	gui.Parent = part
	return gui
end

local function text(parent: Instance, name: string, value: string, props: { [string]: any }?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = value
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = C(30, 30, 30)
	if props then
		for k, v in props do
			(t :: any)[k] = v
		end
	end
	t.Parent = parent
	return t
end

local function label(part: BasePart, face: Enum.NormalId, value: string, props: { [string]: any }?): TextLabel
	return text(surface(part, face, nil, 60), "Text", value, props)
end

-------------------------------------------------------------------------------------------
-- Ground, road, plaza
-------------------------------------------------------------------------------------------
local function buildGround(root: Folder)
	local g = folder(root, "Tanah")
	P(g, "Rumput", V(180, 2, 140), at(0, -1, 10), C(38, 52, 33), M.Grass)
	P(g, "Aspal", V(180, 1, 20), at(0, -0.45, -36), C(43, 45, 51), M.Asphalt)
	P(g, "BahuJalan", V(180, 1, 4), at(0, -0.46, -24), C(84, 76, 60), M.Pebble)
	for x = -88, 88, 7 do
		P(g, "GarisTengah", V(4, 0.06, 0.35), at(x, 0.06, -36), C(222, 216, 196), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end
	for _, z in { -26.4, -45.6 } do
		P(g, "GarisTepi", V(180, 0.06, 0.25), at(0, 0.06, z), C(222, 216, 196), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end
	P(g, "Pelataran", V(104, 0.2, 58), at(0, 0, 11), C(92, 90, 86), M.Pavement)
	P(g, "Trotoar", V(104, 0.4, 1), at(0, 0.1, -18.5), C(150, 146, 136), M.Concrete)

	-- Invisible walls keep players on the plaza and the near side of the road.
	local walls = folder(root, "Batas")
	for _, w in {
		{ V(2, 40, 116), at(-73, 20, 12) },
		{ V(2, 40, 116), at(73, 20, 12) },
		{ V(148, 40, 2), at(0, 20, -47) },
		{ V(148, 40, 2), at(0, 20, 69) },
	} do
		P(walls, "Dinding", w[1], w[2], C(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanQuery = false })
	end
end

-------------------------------------------------------------------------------------------
-- Party tents
-------------------------------------------------------------------------------------------
local function buildTent(root: Instance, index: number)
	local c = Config.TENTS[index]
	local tarp = Config.TENT_COLORS[index]
	local half = Config.TENT_SIZE / 2
	local tent = model(root, "Tenda" .. index)
	tent:SetAttribute("Party", index)

	local floor = P(tent, "Lantai", V(Config.TENT_SIZE, 0.3, Config.TENT_SIZE), at(c.X, 0.25, c.Z), C(58, 58, 64), M.Concrete)
	local number = surface(floor, Enum.NormalId.Top, "Nomor", 20)
	-- rotated so it reads upright for someone walking in from the spawn
	text(number, "Text", tostring(index), { TextColor3 = C(255, 255, 255), TextTransparency = 0.82, Rotation = -90 })

	-- Floor strips: the client colours them by the party's state.
	local strips = folder(tent, "Garis")
	for _, s in {
		{ V(Config.TENT_SIZE + 0.4, 0.12, 0.4), at(c.X, 0.42, c.Z - half) },
		{ V(Config.TENT_SIZE + 0.4, 0.12, 0.4), at(c.X, 0.42, c.Z + half) },
		{ V(0.4, 0.12, Config.TENT_SIZE), at(c.X - half, 0.42, c.Z) },
		{ V(0.4, 0.12, Config.TENT_SIZE), at(c.X + half, 0.42, c.Z) },
	} do
		P(strips, "Garis", s[1], s[2], C(210, 210, 220), M.Neon, { CanCollide = false, CastShadow = false })
	end

	for _, dx in { -1, 1 } do
		for _, dz in { -1, 1 } do
			P(tent, "Tiang", V(0.35, 9, 0.35), at(c.X + dx * (half - 0.2), 4.9, c.Z + dz * (half - 0.2)), C(120, 124, 130), M.Metal)
		end
	end
	P(tent, "Atap", V(Config.TENT_SIZE + 1, 0.25, Config.TENT_SIZE + 1), at(c.X, 9.5, c.Z), tarp, M.Fabric)
	for _, v in {
		{ V(Config.TENT_SIZE + 1, 1, 0.1), at(c.X, 8.9, c.Z - half - 0.5) },
		{ V(Config.TENT_SIZE + 1, 1, 0.1), at(c.X, 8.9, c.Z + half + 0.5) },
		{ V(0.1, 1, Config.TENT_SIZE + 1), at(c.X - half - 0.5, 8.9, c.Z) },
		{ V(0.1, 1, Config.TENT_SIZE + 1), at(c.X + half + 0.5, 8.9, c.Z) },
	} do
		P(tent, "List", v[1], v[2], tarp, M.Fabric, { CanCollide = false })
	end

	-- Tarp walls on all four sides, rolled up under the roof edge. Each client lowers them
	-- (and makes them solid for its own character) when its player may not join the tent.
	-- Seen from the spawn, +X is on the left.
	local walls = folder(tent, "Dinding")
	local span = Config.TENT_SIZE + 0.7
	local edge = half + 0.35
	local bottom, top = 0.1, 8.35
	for _, side in {
		{ "Depan", V(0, 0, -edge), false },
		{ "Belakang", V(0, 0, edge), false },
		{ "Kiri", V(edge, 0, 0), true },
		{ "Kanan", V(-edge, 0, 0), true },
	} do
		local alongZ = side[3]
		local downSize = if alongZ then V(0.15, top - bottom, span) else V(span, top - bottom, 0.15)
		local upSize = if alongZ then V(0.45, 0.4, span) else V(span, 0.4, 0.45)
		local downPos = V(c.X + side[2].X, (top + bottom) / 2, c.Z + side[2].Z)
		local upPos = V(c.X + side[2].X, top - 0.2, c.Z + side[2].Z)
		local wall = P(walls, side[1], upSize, CFrame.new(upPos), tarp, M.Fabric, { CanCollide = false, CastShadow = false })
		wall:SetAttribute("UpSize", upSize)
		wall:SetAttribute("UpPos", upPos)
		wall:SetAttribute("DownSize", downSize)
		wall:SetAttribute("DownPos", downPos)
	end
	-- Why the tent is closed to you, shown on the lowered front tarp.
	local front = walls:FindFirstChild("Depan") :: BasePart
	local reason = surface(front, Enum.NormalId.Front, "Alasan", 30)
	reason.Enabled = false
	text(reason, "Text", "", {
		Size = UDim2.fromScale(0.8, 0.14),
		Position = UDim2.fromScale(0.1, 0.43),
		TextColor3 = C(255, 255, 255),
		TextStrokeTransparency = 0.4,
	})

	local cord = P(tent, "Kabel", V(0.05, 0.8, 0.05), at(c.X, 9, c.Z), C(20, 20, 20), M.SmoothPlastic, { CanCollide = false })
	cord.CastShadow = false
	local bulb = P(tent, "Bohlam", V(0.5, 0.65, 0.5), at(c.X, 8.4, c.Z), C(255, 226, 170), M.Neon, { CanCollide = false, CastShadow = false })
	bulb.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Name = "Cahaya"
	light.Range = Config.TENT_LIGHT.Range
	light.Brightness = Config.TENT_LIGHT.Brightness
	light.Color = Config.TENT_LIGHT.Color
	light.Shadows = true
	light.Parent = bulb

	-- The sign on the front edge of the roof, facing the spawn (-Z).
	local board = P(tent, "Papan", V(10, 3.6, 0.3), at(c.X, 11.45, c.Z - half - 0.3), C(24, 26, 34), M.SmoothPlastic)
	P(tent, "BingkaiPapan", V(10.4, 4, 0.2), at(c.X, 11.45, c.Z - half - 0.15), tarp, M.SmoothPlastic)
	local gui = surface(board, Enum.NormalId.Front, "Papan", 40)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = gui
	text(gui, "Judul", "PARTY " .. index, { Size = UDim2.fromScale(1, 0.4), TextColor3 = C(255, 214, 150) })
	text(gui, "Status", "MASUK UNTUK BUAT PARTY", { Size = UDim2.fromScale(1, 0.3), Position = UDim2.fromScale(0, 0.4), Font = Enum.Font.GothamBold, TextColor3 = C(242, 236, 222) })
	text(gui, "Info", "1–4 pemain", { Size = UDim2.fromScale(1, 0.26), Position = UDim2.fromScale(0, 0.72), Font = Enum.Font.GothamMedium, TextColor3 = C(150, 156, 172) })

	-- Two plastic stools at the back, out of the way.
	for _, dx in { -4.2, 4.2 } do
		local stool = model(tent, "Kursi")
		P(stool, "Dudukan", V(1.4, 0.2, 1.4), at(c.X + dx, 1.9, c.Z + half - 1.6), C(200, 40, 40), M.Plastic)
		for _, o in { V(-0.55, 0, -0.55), V(0.55, 0, -0.55), V(-0.55, 0, 0.55), V(0.55, 0, 0.55) } do
			P(stool, "Kaki", V(0.18, 1.5, 0.18), at(c.X + dx + o.X, 1.1, c.Z + half - 1.6 + o.Z), C(180, 34, 34), M.Plastic)
		end
	end
end

-------------------------------------------------------------------------------------------
-- Centerpiece: Pak Karto's cart and the big sign
-------------------------------------------------------------------------------------------
local function buildCart(root: Instance, origin: CFrame)
	local cart = model(root, "Gerobak")
	local wood = C(138, 90, 43)
	local dark = C(96, 60, 30)
	local function at2(x: number, y: number, z: number): CFrame
		return origin * CFrame.new(x, y, z)
	end
	P(cart, "Badan", V(7, 1.8, 3), at2(0, 1.6, 0), wood, M.WoodPlanks)
	P(cart, "Meja", V(7.4, 0.2, 3.4), at2(0, 2.5, 0), C(170, 120, 70), M.Wood)
	local front = P(cart, "PapanDepan", V(7, 1.6, 0.1), at2(0, 1.6, -1.55), C(190, 60, 50))
	label(front, Enum.NormalId.Front, "NASI GORENG\nPAK KARTO", { TextColor3 = C(250, 230, 160) })
	for _, x in { -3.75, 3.75 } do
		local wheel = P(cart, "Roda", V(0.35, 1.6, 1.6), at2(x, 0.8, 0), C(35, 35, 35), M.Rubber)
		wheel.Shape = Enum.PartType.Cylinder
		P(cart, "Jari", V(0.4, 0.6, 0.6), at2(x, 0.8, 0), C(170, 170, 175), M.Metal).Shape = Enum.PartType.Cylinder
	end
	for _, x in { -3.2, 3.2 } do
		P(cart, "Kaki", V(0.25, 0.7, 0.25), at2(x, 0.35, 1.2), dark, M.Wood)
	end
	P(cart, "Etalase", V(1.9, 1.1, 1.3), at2(-2.35, 3.15, -0.55), C(210, 235, 245), M.Glass, { Transparency = 0.55 })
	P(cart, "RangkaEtalase", V(2.0, 0.1, 1.4), at2(-2.35, 3.74, -0.55), C(200, 200, 205), M.Metal)
	for i = 0, 4 do
		local egg = P(cart, "Telur", V(0.28, 0.34, 0.28), at2(-3.05 + i * 0.3, 2.8, -0.75), C(240, 230, 210))
		egg.Shape = Enum.PartType.Ball
		egg.CanCollide = false
	end
	P(cart, "Kompor", V(1.3, 0.25, 1.3), at2(1.6, 2.72, 0), C(40, 40, 42), M.Metal)
	local flame = P(cart, "Api", V(0.25, 0.9, 0.9), at2(1.6, 2.88, 0) * CFrame.Angles(0, 0, math.rad(90)), C(80, 140, 255), M.Neon, { CanCollide = false, CastShadow = false })
	flame.Shape = Enum.PartType.Cylinder
	local fireLight = Instance.new("PointLight")
	fireLight.Range = 6
	fireLight.Brightness = 1.2
	fireLight.Color = C(120, 160, 255)
	fireLight.Parent = flame
	local wok = P(cart, "Wajan", V(0.3, 1.9, 1.9), at2(1.6, 3.0, 0) * CFrame.Angles(0, 0, math.rad(90)), C(45, 45, 48), M.Metal)
	wok.Shape = Enum.PartType.Cylinder
	P(cart, "TiangMenu", V(0.15, 2.0, 0.15), at2(3.3, 3.6, -1.3), C(150, 150, 155), M.Metal)
	local board = P(cart, "PapanMenu", V(1.8, 1.35, 0.1), at2(3.3, 4.75, -1.3), C(245, 240, 225))
	label(board, Enum.NormalId.Front, "NASI GORENG\nBiasa 15.000\nSpesial 20.000\n+Telur 3.000", { Font = Enum.Font.GothamBold, TextColor3 = C(150, 30, 30) })
	-- The lit bulb on a pole: the cart is the warm heart of the plaza.
	P(cart, "TiangLampu", V(0.15, 4.2, 0.15), at2(-3.4, 4.6, 1.3), C(150, 150, 155), M.Metal)
	local bulb = P(cart, "Bohlam", V(0.5, 0.6, 0.5), at2(-3.4, 6.6, 0.9), C(255, 226, 170), M.Neon, { CanCollide = false, CastShadow = false })
	bulb.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Range = 18
	light.Brightness = 2
	light.Color = Config.TENT_LIGHT.Color
	light.Shadows = true
	light.Parent = bulb
	-- Plastic stools for the customers.
	for _, o in { V(-4.5, 0, -4), V(0, 0, -4.6), V(4.5, 0, -4) } do
		local stool = model(cart, "Kursi")
		local base = origin * CFrame.new(o)
		P(stool, "Dudukan", V(1.4, 0.2, 1.4), base * CFrame.new(0, 1.6, 0), C(200, 40, 40), M.Plastic)
		for _, l in { V(-0.55, 0, -0.55), V(0.55, 0, -0.55), V(-0.55, 0, 0.55), V(0.55, 0, 0.55) } do
			P(stool, "Kaki", V(0.18, 1.5, 0.18), base * CFrame.new(l.X, 0.8, l.Z), C(180, 34, 34), M.Plastic)
		end
	end
end

local function buildSign(root: Instance)
	local sign = model(root, "PapanNama")
	local z = 44
	local y = 15
	for _, x in { -13, 13 } do
		P(sign, "Tiang", V(0.8, y + 3, 0.8), at(x, (y + 3) / 2, z + 0.6), C(90, 94, 100), M.Metal)
	end
	local board = P(sign, "Papan", V(30, 7, 0.5), at(0, y, z), C(26, 18, 20), M.SmoothPlastic)
	for _, s in {
		{ V(30.6, 0.3, 0.3), at(0, y + 3.6, z - 0.3) },
		{ V(30.6, 0.3, 0.3), at(0, y - 3.6, z - 0.3) },
		{ V(0.3, 7.5, 0.3), at(-15.2, y, z - 0.3) },
		{ V(0.3, 7.5, 0.3), at(15.2, y, z - 0.3) },
	} do
		P(sign, "Neon", s[1], s[2], C(220, 50, 40), M.Neon, { CanCollide = false, CastShadow = false })
	end
	local gui = surface(board, Enum.NormalId.Front, "Gui", 30)
	text(gui, "Judul", "NASI GORENG KM 13", { Size = UDim2.fromScale(0.92, 0.6), Position = UDim2.fromScale(0.04, 0.08), TextColor3 = C(255, 214, 90) })
	text(gui, "Sub", "PILIH TENDA · AJAK TEMAN · BUKA WARUNG", { Size = UDim2.fromScale(0.8, 0.18), Position = UDim2.fromScale(0.1, 0.72), Font = Enum.Font.GothamBold, TextColor3 = C(242, 236, 222) })
	local glow = Instance.new("SurfaceLight")
	glow.Face = Enum.NormalId.Front
	glow.Range = 16
	glow.Brightness = 1.2
	glow.Angle = 80
	glow.Color = C(255, 150, 110)
	glow.Parent = board
end

-------------------------------------------------------------------------------------------
-- Roadside props
-------------------------------------------------------------------------------------------
local function buildLamp(root: Instance, x: number)
	local lamp = model(root, "LampuJalan")
	local z = -21
	P(lamp, "Tiang", V(0.45, 14, 0.45), at(x, 7, z), C(110, 115, 120), M.Metal)
	P(lamp, "Lengan", V(0.3, 0.3, 4.2), at(x, 13.9, z - 2), C(110, 115, 120), M.Metal)
	local head = P(lamp, "KepalaLampu", V(1.2, 0.4, 1.8), at(x, 13.7, z - 4), C(80, 80, 85), M.Metal)
	P(lamp, "Bohlam", V(0.9, 0.12, 1.4), at(x, 13.45, z - 4), C(255, 214, 150), M.Neon, { CanCollide = false, CastShadow = false })
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Bottom
	light.Range = Config.STREET_LIGHT.Range
	light.Angle = Config.STREET_LIGHT.Angle
	light.Brightness = Config.STREET_LIGHT.Brightness
	light.Color = Config.STREET_LIGHT.Color
	light.Shadows = true
	light.Parent = head
end

local function buildPatok(root: Instance)
	local patok = model(root, "Patok")
	local x, z = -24, -22.5
	local body = P(patok, "Badan", V(1.4, 2.2, 0.7), at(x, 1.1, z), C(240, 240, 236), M.Concrete)
	local top = P(patok, "Kepala", V(0.7, 1.4, 1.4), at(x, 2.2, z) * CFrame.Angles(0, math.rad(90), math.rad(90)), C(190, 40, 40), M.Concrete)
	top.Shape = Enum.PartType.Cylinder
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		label(body, face, "KM\n13", { TextColor3 = C(30, 30, 30) })
	end
end

local function tree(root: Instance, x: number, z: number, scale: number)
	local t = model(root, "Pohon")
	local h = 10 * scale
	P(t, "Batang", V(1.4 * scale, h, 1.4 * scale), at(x, h / 2, z), C(70, 52, 36), M.Wood)
	for i, o in { V(0, 0, 0), V(-2.2, -1.5, 1), V(2, -1.2, -1.4) } do
		local s = (7 - i) * scale
		local leaf = P(t, "Daun", V(s, s * 0.8, s), at(x + o.X * scale, h + o.Y * scale, z + o.Z * scale), C(28, 48, 30), M.Grass, { CanCollide = false })
		leaf.Shape = Enum.PartType.Ball
	end
end

-- The banyan of KM 13 watches the lobby from the back corner.
local function buildBanyan(root: Instance)
	local b = V(60, 0, 54)
	local beringin = model(root, "Beringin")
	local trunk = P(beringin, "Batang", V(16, 6.4, 6.4), at(b.X, 8, b.Z) * CFrame.Angles(0, 0, math.rad(90)), C(75, 56, 38), M.Wood)
	trunk.Shape = Enum.PartType.Cylinder
	for i = 0, 5 do
		local a = math.rad(i * 60 + 15)
		P(beringin, "AkarBanir", V(1.2, 2.6, 4.2), CFrame.new(b.X + math.cos(a) * 3.6, 1.2, b.Z + math.sin(a) * 3.6) * CFrame.Angles(0, -a + math.rad(90), 0) * CFrame.Angles(math.rad(25), 0, 0), C(66, 50, 34), M.Wood)
	end
	for i, o in { V(0, 17, 0), V(-7, 15.5, 2), V(7, 15.5, -1), V(-3, 16, -7), V(4, 16.5, 6), V(0, 20, 2), V(-5, 19, 5), V(5, 19, -4) } do
		local s = 9 + (i % 3) * 2.5
		local leaf = P(beringin, "Daun", V(s, s * 0.7, s), at(b.X + o.X, o.Y, b.Z + o.Z), C(30, 54, 30), M.Grass, { CanCollide = false })
		leaf.Shape = Enum.PartType.Ball
	end
	for i, o in { V(-3, 0, -5), V(2.5, 0, -5.5), V(-6, 0, -1), V(6, 0, 1), V(-1, 0, -7), V(4, 0, -3) } do
		local len = 6 + (i % 3) * 1.6
		P(beringin, "AkarGantung", V(0.14, len, 0.14), at(b.X + o.X, 13 - len / 2, b.Z + o.Z), C(90, 70, 50), M.Wood, { CanCollide = false, CastShadow = false })
	end
	-- Two faint eyes in the leaves, only noticed by those who look.
	for _, dx in { -0.6, 0.6 } do
		P(beringin, "Mata", V(0.45, 0.3, 0.1), at(b.X - 2 + dx, 14.2, b.Z - 6.4), C(255, 210, 40), M.Neon, { Transparency = 0.55, CanCollide = false, CastShadow = false })
	end
end

local function buildForest(root: Folder)
	local f = folder(root, "Hutan")
	local rng = Random.new(13)
	for x = -66, 40, 13 do
		tree(f, x + rng:NextNumber(-3, 3), 60 + rng:NextNumber(-3, 3), rng:NextNumber(0.9, 1.3))
	end
	for z = -8, 52, 14 do
		tree(f, -64 + rng:NextNumber(-2, 2), z + rng:NextNumber(-3, 3), rng:NextNumber(0.9, 1.25))
		tree(f, 64 + rng:NextNumber(-2, 2), z + rng:NextNumber(-3, 3), rng:NextNumber(0.9, 1.25))
	end
end

-------------------------------------------------------------------------------------------
function Level.applyLighting()
	for k, v in Config.LIGHTING do
		pcall(function()
			(Lighting :: any)[k] = v
		end)
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	for k, v in Config.ATMOSPHERE do
		(atmosphere :: any)[k] = v
	end
	atmosphere.Parent = Lighting
	local cc = Lighting:FindFirstChild("LobbyColor") :: ColorCorrectionEffect? or Instance.new("ColorCorrectionEffect")
	cc.Name = "LobbyColor"
	cc.Saturation = -0.15
	cc.Contrast = 0.08
	cc.TintColor = Color3.fromRGB(225, 228, 255)
	cc.Parent = Lighting
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.6
	bloom.Size = 24
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
	for _, name in { "SunRays", "DepthOfField" } do
		local e = Lighting:FindFirstChild(name)
		if e and e:IsA("PostEffect") then
			e.Enabled = false
		end
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		sky.StarCount = 1500
		sky.MoonAngularSize = 9
	end
end

function Level.build(force: boolean?): Folder
	local existing = Workspace:FindFirstChild("Lobby")
	if existing and not force and existing:GetAttribute("Version") == Config.LEVEL_VERSION then
		return existing :: Folder
	end
	if existing then
		existing:Destroy()
	end
	for _, name in { "Baseplate", "SpawnLocation" } do
		local old = Workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end

	local root = Instance.new("Folder")
	root.Name = "Lobby"
	root:SetAttribute("Version", Config.LEVEL_VERSION)

	buildGround(root)
	local tents = folder(root, "Tenda")
	for i = 1, #Config.TENTS do
		buildTent(tents, i)
	end
	buildCart(root, CFrame.new(0, 0.1, 31))
	buildSign(root)
	local lamps = folder(root, "Lampu")
	for _, x in { -48, -16, 16, 48 } do
		buildLamp(lamps, x)
	end
	buildPatok(root)
	buildBanyan(root)
	buildForest(root)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnLobi"
	spawn.Size = V(6, 0.1, 6)
	spawn.CFrame = CFrame.lookAt(Config.SPAWN + V(0, 0.15, 0), Config.SPAWN + V(0, 0.15, 1))
	spawn.Anchored = true
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	spawn.Parent = root

	root.Parent = Workspace
	Level.applyLighting()
	return root
end

return Level
