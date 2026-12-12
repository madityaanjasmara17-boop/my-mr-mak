-- Builds Workspace.KM13: Jalan Lintas Kemuning around the nasi goreng cart, following the
-- map in the GDD. Everything is plain parts with built-in materials.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Notes = require(ReplicatedStorage.Shared.Notes)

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

local function label(part: BasePart, face: Enum.NormalId, text: string, props: { [string]: any }?): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 1
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.Name = "Text"
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = C(30, 30, 30)
	t.Parent = gui
	if props then
		for k, v in props do
			(t :: any)[k] = v
		end
	end
	return t
end

local function prompt(part: BasePart, name: string, action: string, object: string, hold: number, distance: number?): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = hold
	p.MaxActivationDistance = distance or 6
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.GamepadKeyCode = Enum.KeyCode.ButtonX
	p.Enabled = false
	p.Parent = part
	return p
end

-- A folded page of Catatan Bapak.
local function notePage(parent: Instance, n: number, cf: CFrame)
	local paper = P(parent, "Catatan" .. n, V(0.7, 0.06, 0.9), cf, C(236, 226, 196), M.SmoothPlastic, { CanCollide = false, Transparency = 1, CastShadow = false })
	paper:SetAttribute("Note", n)
	local light = Instance.new("PointLight")
	light.Range = 3
	light.Brightness = 0.6
	light.Color = C(255, 236, 190)
	light.Enabled = false
	light.Parent = paper
	prompt(paper, "Prompt", "Ambil catatan", Notes.PAGES[n].title, 0.4, 6)
end

-------------------------------------------------------------------------------------------
-- Ground, road, ravine
-------------------------------------------------------------------------------------------
local function buildGround(root: Folder)
	local g = folder(root, "Tanah")
	P(g, "Rumput", V(360, 2, 96), at(0, -1, 43), C(38, 52, 33), M.Grass)
	P(g, "Aspal", V(360, 1, 24), at(0, -0.45, -22), C(43, 45, 51), M.Asphalt)
	P(g, "BahuJalan", V(360, 1, 5), at(0, -0.46, -7.5), C(84, 76, 60), M.Pebble)
	P(g, "TepiJurang", V(360, 1, 2.6), at(0, -0.48, -35.3), C(52, 58, 40), M.Ground)
	-- Road markings
	for x = -178, 178, 7 do
		P(g, "GarisTengah", V(4, 0.06, 0.35), at(x, 0.06, -22), C(222, 216, 196), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end
	P(g, "GarisTepiUtara", V(360, 0.06, 0.25), at(0, 0.06, -33.6), C(222, 216, 196), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
	P(g, "GarisTepiSelatan", V(360, 0.06, 0.25), at(0, 0.06, -10.4), C(222, 216, 196), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
	-- Ravine
	P(g, "DasarJurang", V(360, 1, 14), at(0, -38, -43.5), C(10, 13, 12), M.Rock)
	P(g, "DindingJurang", V(360, 38, 1), at(0, -19, -36.6), C(30, 32, 28), M.Rock)
	P(g, "DindingSeberang", V(360, 50, 1), at(0, -14, -50.5), C(26, 30, 24), M.Rock)
	P(g, "TanahSeberang", V(360, 2, 40), at(0, 10, -70), C(30, 40, 28), M.Grass)
	-- Guardrail with a dented section where the bus went through in 1998.
	local rail = folder(root, "Pagar")
	for x = -176, 176, 4 do
		P(rail, "Tiang", V(0.3, 2.2, 0.3), at(x, 1.1, -36.4), C(150, 155, 160), M.Metal)
	end
	P(rail, "RelBarat", V(162, 0.7, 0.2), at(-96, 1.8, -36.2), C(170, 175, 180), M.Metal)
	P(rail, "RelTimur", V(170, 0.7, 0.2), at(91, 1.8, -36.2), C(170, 175, 180), M.Metal)
	P(rail, "RelPenyok", V(9.5, 0.7, 0.2), at(-10.5, 1.2, -37) * CFrame.Angles(math.rad(-25), math.rad(8), math.rad(6)), C(150, 70, 60), M.Metal)
	-- Invisible bounds
	local walls = folder(root, "Batas")
	local props = { Transparency = 1, CanQuery = false, CastShadow = false }
	P(walls, "BatasJurang", V(360, 30, 1), at(0, 15, -36.0), C(0, 0, 0), M.SmoothPlastic, props)
	P(walls, "BatasSelatan", V(360, 30, 1), at(0, 15, 90), C(0, 0, 0), M.SmoothPlastic, props)
	P(walls, "BatasTimur", V(1, 30, 130), at(177, 15, 25), C(0, 0, 0), M.SmoothPlastic, props)
	P(walls, "BatasBarat", V(1, 30, 130), at(-177, 15, 25), C(0, 0, 0), M.SmoothPlastic, props)
end

-------------------------------------------------------------------------------------------
-- The stall: tent, tarps, cart, furniture
-------------------------------------------------------------------------------------------
local TARP = C(36, 92, 170)

local function buildTent(stall: Model)
	local poles = folder(stall, "Tiang")
	for _, p in { V(-7.8, 0, -4.8), V(7.8, 0, -4.8), V(-7.8, 0, 6.8), V(7.8, 0, 6.8), V(-7.8, 0, -2.1), V(7.8, 0, -2.1) } do
		P(poles, "Tiang", V(0.3, 8.2, 0.3), at(p.X, 4.1, p.Z), C(120, 124, 130), M.Metal)
	end
	P(stall, "Atap", V(16.8, 0.2, 12.6), at(0, 8.3, 1) * CFrame.Angles(math.rad(-3), 0, 0), TARP, M.Fabric)
	-- Valances so the roof reads as a tent from the inside.
	P(stall, "ListDepan", V(16.8, 1.0, 0.1), at(0, 7.7, -5.25), TARP, M.Fabric)
	P(stall, "ListKiri", V(0.1, 1.0, 12.6), at(-8.35, 7.75, 1), TARP, M.Fabric)
	P(stall, "ListKanan", V(0.1, 1.0, 12.6), at(8.35, 7.75, 1), TARP, M.Fabric)
	local banner = P(stall, "Spanduk", V(10, 1.6, 0.12), at(0, 7.2, -5.35), C(240, 200, 60), M.Fabric)
	label(banner, Enum.NormalId.Front, "NASI GORENG KM 13", { TextColor3 = C(160, 30, 30) })
	label(banner, Enum.NormalId.Back, "NASI GORENG KM 13", { TextColor3 = C(160, 30, 30) })

	-- Roll-down tarps (front and both sides). Each stores its up/down size & position.
	local tarps = folder(stall, "Terpal")
	local function tarp(name: string, size: Vector3, center: Vector3)
		local rolledSize = V(size.X, 0.35, size.Z)
		local rolledCenter = V(center.X, 7.95, center.Z)
		local t = P(tarps, name, rolledSize, CFrame.new(rolledCenter), C(32, 84, 160), M.Fabric, { CanCollide = false })
		t:SetAttribute("UpSize", rolledSize)
		t:SetAttribute("UpPos", rolledCenter)
		t:SetAttribute("DownSize", size)
		t:SetAttribute("DownPos", center)
		local roller = P(tarps, name .. "Gulung", V(math.max(size.X, size.Z), 0.45, 0.45), CFrame.new(rolledCenter + V(0, 0.15, 0)) * (if size.Z > size.X then CFrame.Angles(0, math.rad(90), 0) else CFrame.identity), C(28, 72, 140), M.Fabric, { CanCollide = false })
		roller.Shape = Enum.PartType.Cylinder
	end
	tarp("Depan", V(16.4, 7.9, 0.12), V(0, 4.0, Config.POS.tarpZ))
	tarp("Kiri", V(0.12, 7.9, 9.0), V(-8.05, 4.0, 2.4))
	tarp("Kanan", V(0.12, 7.9, 9.0), V(8.05, 4.0, 2.4))
	-- Blocks the counter while closed (CanCollide toggled by the server).
	P(tarps, "PenghalangDepan", V(16.4, 8, 0.4), at(0, 4, Config.POS.tarpZ), C(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })

	-- Bulb
	local cord = P(stall, "Kabel", V(0.05, 0.9, 0.05), at(0, 7.75, 0.6), C(20, 20, 20))
	cord.CanCollide = false
	local bulb = P(stall, "Bohlam", V(0.45, 0.6, 0.45), at(0, 7.1, 0.6), C(255, 226, 170), M.Neon, { CanCollide = false, CastShadow = false })
	bulb.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Name = "Cahaya"
	light.Range = Config.STALL_LIGHT.Range
	light.Brightness = Config.STALL_LIGHT.Brightness
	light.Color = Config.STALL_LIGHT.Color
	light.Shadows = true
	light.Parent = bulb
end

local function buildCart(stall: Model)
	local cart = model(stall, "Gerobak")
	local wood = C(138, 90, 43)
	local dark = C(96, 60, 30)
	P(cart, "Badan", V(7, 1.8, 3), at(0, 1.6, 0), wood, M.WoodPlanks)
	P(cart, "Meja", V(7.4, 0.2, 3.4), at(0, 2.5, 0), C(170, 120, 70), M.Wood)
	P(cart, "PapanDepan", V(7, 1.6, 0.1), at(0, 1.6, -1.55), C(190, 60, 50), M.SmoothPlastic)
	local front = cart:FindFirstChild("PapanDepan") :: BasePart
	label(front, Enum.NormalId.Front, "NASI GORENG\nPAK KARTO", { TextColor3 = C(250, 230, 160) })
	P(cart, "LaciBelakang", V(2.4, 0.6, 0.12), at(-1.6, 2.0, 1.56), dark, M.Wood)
	P(cart, "GagangLaci", V(0.6, 0.12, 0.12), at(-1.6, 2.0, 1.66), C(200, 200, 200), M.Metal)
	for _, x in { -3.75, 3.75 } do
		local wheel = P(cart, "Roda", V(0.35, 1.6, 1.6), at(x, 0.8, 0), C(35, 35, 35), M.Rubber)
		wheel.Shape = Enum.PartType.Cylinder
		P(cart, "Jari", V(0.4, 0.6, 0.6), at(x, 0.8, 0), C(170, 170, 175), M.Metal).Shape = Enum.PartType.Cylinder
	end
	for _, x in { -3.2, 3.2 } do
		P(cart, "Kaki", V(0.25, 0.7, 0.25), at(x, 0.35, 1.2), dark, M.Wood)
	end
	-- Glass display (etalase); the client draws Tanda handprints on its back face.
	local etalase = P(cart, "Etalase", V(1.9, 1.1, 1.3), at(-2.35, 3.15, -0.55), C(210, 235, 245), M.Glass, { Transparency = 0.55, CanCollide = true })
	etalase:SetAttribute("Handprints", true)
	P(cart, "RangkaEtalase", V(2.0, 0.1, 1.4), at(-2.35, 3.74, -0.55), C(200, 200, 205), M.Metal)
	for i = 0, 4 do
		local egg = P(cart, "Telur", V(0.28, 0.34, 0.28), at(-3.05 + i * 0.3, 2.8, -0.75), C(240, 230, 210))
		egg.Shape = Enum.PartType.Ball
		egg.CanCollide = false
	end
	P(cart, "Kerupuk", V(0.7, 0.6, 0.6), at(-2.0, 3.0, -0.4), C(230, 200, 140), M.Sand, { CanCollide = false })
	-- Mirror on the left pole (true forms show here).
	P(cart, "TiangCermin", V(0.18, 3.0, 0.18), at(-3.65, 4.1, -1.25), C(150, 150, 155), M.Metal)
	local mirror = P(cart, "Cermin", V(0.12, 1.7, 1.1), CFrame.lookAt(Config.POS.mirror, Config.POS.mirror + V(1, 0, 0.35)), C(180, 200, 215), M.Glass, { Reflectance = 0.6, Transparency = 0.1 })
	mirror:SetAttribute("Mirror", true)
	P(cart, "BingkaiCermin", V(0.1, 1.85, 1.25), mirror.CFrame * CFrame.new(0, 0, 0.02), C(120, 70, 35), M.Wood)
	-- Note 6 is tucked behind the mirror. Short prompt range so it never steals E while serving.
	notePage(cart, 6, mirror.CFrame * CFrame.new(0, -0.35, 0.16) * CFrame.Angles(math.rad(90), 0, 0))
	local note6 = cart:FindFirstChild("Catatan6")
	local note6Prompt = note6 and note6:FindFirstChild("Prompt") :: ProximityPrompt?
	if note6Prompt then
		note6Prompt.MaxActivationDistance = 3.6
	end
	-- Biscuit-tin cash box, wok, stove, radio
	local tin = P(cart, "Kaleng", V(0.6, 0.55, 0.55), at(Config.POS.tin.X, Config.POS.tin.Y, Config.POS.tin.Z) * CFrame.Angles(0, 0, math.rad(90)), C(40, 70, 150), M.Metal)
	tin.Shape = Enum.PartType.Cylinder
	local stove = P(cart, "Kompor", V(1.3, 0.25, 1.3), at(1.6, 2.72, 0), C(40, 40, 42), M.Metal)
	local flame = P(cart, "Api", V(0.25, 0.9, 0.9), at(1.6, 2.88, 0) * CFrame.Angles(0, 0, math.rad(90)), C(80, 140, 255), M.Neon, { CanCollide = false, CastShadow = false })
	flame.Shape = Enum.PartType.Cylinder
	local fireLight = Instance.new("PointLight")
	fireLight.Name = "Cahaya"
	fireLight.Range = 5
	fireLight.Brightness = 1.2
	fireLight.Color = C(120, 160, 255)
	fireLight.Parent = flame
	local wok = P(cart, "Wajan", V(0.3, 1.9, 1.9), at(Config.POS.wok.X, Config.POS.wok.Y, Config.POS.wok.Z) * CFrame.Angles(0, 0, math.rad(90)), C(45, 45, 48), M.Metal)
	wok.Shape = Enum.PartType.Cylinder
	P(cart, "GagangWajan", V(1.2, 0.12, 0.15), at(Config.POS.wok.X + 1.4, Config.POS.wok.Y + 0.1, Config.POS.wok.Z), C(60, 40, 25), M.Wood)
	P(cart, "Sutil", V(0.15, 0.08, 1.6), at(2.5, 2.65, 0.9) * CFrame.Angles(0, math.rad(25), 0), C(170, 170, 175), M.Metal)
	prompt(stove, "Prompt", "Jaga api", "Kompor", 1, 7)
	local radio = P(cart, "Radio", V(0.9, 0.6, 0.4), at(3.0, 2.9, 0.9), C(90, 70, 50), M.Wood)
	P(cart, "Antena", V(0.05, 1.0, 0.05), at(3.3, 3.6, 0.9) * CFrame.Angles(0, 0, math.rad(-20)), C(180, 180, 180), M.Metal)
	label(radio, Enum.NormalId.Back, "◉ ▭▭ ◉", { TextColor3 = C(230, 220, 180) })
	-- Menu board on the right front corner, readable from both sides.
	P(cart, "TiangMenu", V(0.15, 2.0, 0.15), at(3.3, 3.6, -1.3), C(150, 150, 155), M.Metal)
	local board = P(cart, "PapanMenu", V(1.8, 1.35, 0.1), at(3.3, 4.75, -1.3), C(245, 240, 225), M.SmoothPlastic)
	local menuText = "NASI GORENG\nBiasa 15.000\nSpesial 20.000\n+Telur 3.000"
	label(board, Enum.NormalId.Front, menuText, { Font = Enum.Font.GothamBold, TextColor3 = C(150, 30, 30) })
	label(board, Enum.NormalId.Back, menuText, { Font = Enum.Font.GothamBold, TextColor3 = C(150, 30, 30) })
	board:SetAttribute("MenuText", menuText)
	-- Secret drawer under the left board (Surat Perjanjian, night 7).
	local secret = P(cart, "LaciRahasia", V(0.12, 0.6, 1.4), at(-3.56, 1.3, 0.4), dark, M.Wood)
	prompt(secret, "Prompt", "Buka laci rahasia", "Papan kiri gerobak", 0.8, 5)
	-- Note 1 lives in the back drawer.
	notePage(cart, 1, at(-1.6, 2.65, 1.2))
end

local function chair(parent: Instance, name: string, cf: CFrame): Model
	local m = model(parent, name)
	local red = C(200, 40, 40)
	P(m, "Dudukan", V(1.4, 0.15, 1.4), cf * CFrame.new(0, 1.45, 0), red, M.Plastic)
	P(m, "Sandaran", V(1.4, 1.4, 0.15), cf * CFrame.new(0, 2.15, 0.65), red, M.Plastic)
	for _, o in { V(-0.6, 0, -0.6), V(0.6, 0, -0.6), V(-0.6, 0, 0.6), V(0.6, 0, 0.6) } do
		P(m, "Kaki", V(0.15, 1.4, 0.15), cf * CFrame.new(o.X, 0.7, o.Z), red, M.Plastic)
	end
	m.PrimaryPart = m:FindFirstChild("Dudukan") :: BasePart
	m:SetAttribute("Home", cf)
	return m
end

local function buildFurniture(stall: Model)
	local wood = C(118, 78, 42)
	local bench = model(stall, "Bangku")
	-- 2 studs clear of the basin, so diners walk to their seat between the two
	P(bench, "Papan", V(3.8, 0.25, 1.0), at(-5.6, 1.5, -4.2), wood, M.WoodPlanks)
	for _, x in { -7.2, -4.0 } do
		P(bench, "Kaki", V(0.25, 1.4, 0.8), at(x, 0.7, -4.2), wood, M.Wood)
	end
	notePage(bench, 2, at(-5.4, 0.08, -4.2))
	local chairs = folder(stall, "Kursi")
	-- Chairs face west, toward the counter and the bench (a chair faces its -Z, away from the
	-- back); anomaly L08 turns them to the banyan.
	chair(chairs, "Kursi1", CFrame.new(4.5, 0, -3.6) * CFrame.Angles(0, math.rad(90), 0))
	chair(chairs, "Kursi2", CFrame.new(6.3, 0, -3.6) * CFrame.Angles(0, math.rad(90), 0))
	-- Wash basin where dine-in customers leave their empty plates (Director), just inside
	-- the tarp line.
	local ember = model(stall, "EmberCuci")
	local tub = P(ember, "Ember", V(0.6, 1.8, 1.8), at(-5.6, 0.3, -0.9) * CFrame.Angles(0, 0, math.rad(90)), C(40, 110, 190), M.Plastic)
	tub.Shape = Enum.PartType.Cylinder
	local water = P(ember, "Air", V(0.04, 1.55, 1.55), at(-5.6, 0.58, -0.9) * CFrame.Angles(0, 0, math.rad(90)), C(110, 140, 150), M.Glass, { Transparency = 0.25, CanCollide = false })
	water.Shape = Enum.PartType.Cylinder
	-- Gas cylinder (3 kg "melon") behind the cart.
	local gas = P(stall, "TabungGas", V(1.4, 1.0, 1.0), at(Config.POS.gas.X, 0.7, Config.POS.gas.Z) * CFrame.Angles(0, 0, math.rad(90)), C(46, 139, 87), M.SmoothPlastic)
	gas.Shape = Enum.PartType.Cylinder
	P(stall, "KatupGas", V(0.3, 0.3, 0.3), at(Config.POS.gas.X, 1.5, Config.POS.gas.Z), C(200, 200, 200), M.Metal)
	prompt(gas, "Prompt", "Ganti tabung gas", "Tabung 3 kg", Config.GAS_SWAP_SECONDS, 6)
	-- Ingredient box (with spare rice, eggs).
	P(stall, "KotakBahan", V(2.6, 1.4, 1.6), at(Config.POS.bahan.X, 0.7, Config.POS.bahan.Z), C(150, 110, 70), M.WoodPlanks)
	P(stall, "Karung", V(1.2, 1.2, 1.0), at(-6.6, 0.6, 5.6), C(220, 210, 180), M.Fabric)
	P(stall, "Ember", V(0.9, 0.9, 0.9), at(6.3, 0.45, 5.8), C(60, 120, 200), M.Plastic).Shape = Enum.PartType.Cylinder
end

-- Si Belang, the cat. Two poses: sitting and (anomaly L06) standing on two legs.
local function buildCat(root: Instance)
	local cat = model(root, "Kucing")
	local orange, white = C(214, 132, 52), C(240, 234, 222)
	local base = CFrame.new(Config.POS.cat) * CFrame.Angles(0, math.rad(-135), 0)
	local sit = model(cat, "Duduk")
	P(sit, "Badan", V(0.8, 0.9, 1.2), base * CFrame.new(0, 0.45, 0.1) * CFrame.Angles(math.rad(-20), 0, 0), orange)
	P(sit, "Dada", V(0.6, 0.6, 0.1), base * CFrame.new(0, 0.6, -0.5), white)
	P(sit, "Kepala", V(0.7, 0.6, 0.6), base * CFrame.new(0, 1.15, -0.35), orange)
	P(sit, "TelingaKiri", V(0.15, 0.25, 0.1), base * CFrame.new(-0.22, 1.5, -0.35), orange)
	P(sit, "TelingaKanan", V(0.15, 0.25, 0.1), base * CFrame.new(0.22, 1.5, -0.35), orange)
	P(sit, "MataKiri", V(0.1, 0.08, 0.02), base * CFrame.new(-0.15, 1.2, -0.66), C(120, 200, 80), M.Neon)
	P(sit, "MataKanan", V(0.1, 0.08, 0.02), base * CFrame.new(0.15, 1.2, -0.66), C(120, 200, 80), M.Neon)
	P(sit, "Ekor", V(0.15, 0.15, 1.0), base * CFrame.new(0.3, 0.1, 0.7) * CFrame.Angles(0, math.rad(30), 0), orange)
	local stand = model(cat, "Berdiri")
	local up = base * CFrame.Angles(0, math.rad(25), 0)
	P(stand, "Badan", V(0.7, 1.3, 0.6), up * CFrame.new(0, 1.05, 0), orange)
	P(stand, "Dada", V(0.5, 0.8, 0.1), up * CFrame.new(0, 1.1, -0.32), white)
	P(stand, "Kepala", V(0.7, 0.6, 0.6), up * CFrame.new(0, 2.0, 0), orange)
	P(stand, "TelingaKiri", V(0.15, 0.25, 0.1), up * CFrame.new(-0.22, 2.4, 0), orange)
	P(stand, "TelingaKanan", V(0.15, 0.25, 0.1), up * CFrame.new(0.22, 2.4, 0), orange)
	P(stand, "MataKiri", V(0.1, 0.1, 0.02), up * CFrame.new(-0.15, 2.05, -0.31), C(255, 210, 60), M.Neon)
	P(stand, "MataKanan", V(0.1, 0.1, 0.02), up * CFrame.new(0.15, 2.05, -0.31), C(255, 210, 60), M.Neon)
	P(stand, "KakiKiri", V(0.2, 0.45, 0.2), up * CFrame.new(-0.2, 0.22, 0), orange)
	P(stand, "KakiKanan", V(0.2, 0.45, 0.2), up * CFrame.new(0.2, 0.22, 0), orange)
	P(stand, "Ekor", V(0.15, 1.1, 0.15), up * CFrame.new(0, 1.0, 0.45) * CFrame.Angles(math.rad(-30), 0, 0), orange)
	for _, d in stand:GetDescendants() do
		if d:IsA("BasePart") then
			d.Transparency = 1
			d.CanCollide = false
		end
	end
	for _, d in cat:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
end

-------------------------------------------------------------------------------------------
-- Landmarks
-------------------------------------------------------------------------------------------
local function buildLamp(root: Folder)
	local lamp = model(root, "LampuJalan")
	local p = Config.POS.lamp
	P(lamp, "Tiang", V(0.45, 14, 0.45), at(p.X, 7, p.Z), C(110, 115, 120), M.Metal)
	P(lamp, "Lengan", V(0.3, 0.3, 4.2), at(p.X, 13.9, p.Z - 2), C(110, 115, 120), M.Metal)
	local head = P(lamp, "KepalaLampu", V(1.2, 0.4, 1.8), at(p.X, 13.7, p.Z - 4), C(80, 80, 85), M.Metal)
	local bulb = P(lamp, "Bohlam", V(0.9, 0.12, 1.4), at(p.X, 13.45, p.Z - 4), C(255, 214, 150), M.Neon, { CanCollide = false, CastShadow = false })
	bulb:SetAttribute("BaseColor", bulb.Color)
	local light = Instance.new("SpotLight")
	light.Name = "Cahaya"
	light.Face = Enum.NormalId.Bottom
	light.Range = Config.STREET_LIGHT.Range
	light.Angle = Config.STREET_LIGHT.Angle
	light.Brightness = Config.STREET_LIGHT.Brightness
	light.Color = Config.STREET_LIGHT.Color
	light.Shadows = true
	light.Parent = head
	notePage(lamp, 3, at(p.X - 0.3, 3.2, p.Z + 0.1) * CFrame.Angles(0, 0, math.rad(90)))
end

local function buildPatok(root: Folder)
	local patok = model(root, "Patok")
	local p = Config.POS.patok
	local body = P(patok, "Badan", V(1.4, 2.2, 0.7), at(p.X, 1.1, p.Z), C(240, 240, 236), M.Concrete)
	local top = P(patok, "Kepala", V(0.7, 1.4, 1.4), at(p.X, 2.2, p.Z) * CFrame.Angles(0, math.rad(90), math.rad(90)), C(190, 40, 40), M.Concrete)
	top.Shape = Enum.PartType.Cylinder
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local t = label(body, face, "KM\n13", { TextColor3 = C(30, 30, 30) })
		t:AddTag("PatokText")
	end
	local side = P(patok, "Sisi", V(0.72, 1.6, 0.05), at(p.X - 0.72, 1.0, p.Z) * CFrame.Angles(0, math.rad(90), 0), C(240, 240, 236), M.Concrete, { CanCollide = false })
	local t = label(side, Enum.NormalId.Front, "13", { TextColor3 = C(30, 30, 30) })
	t:AddTag("PatokText")
	notePage(patok, 5, at(p.X + 0.2, 0.06, p.Z + 0.6))
end

local function buildHalte(root: Folder)
	local halte = model(root, "Halte")
	local cx, cz = -29.5, -6.5
	local grey = C(90, 95, 102)
	P(halte, "Lantai", V(13, 0.3, 5), at(cx, 0.15, cz), C(110, 110, 105), M.Concrete)
	P(halte, "Atap", V(14, 0.4, 6), at(cx, 7.6, cz), C(138, 59, 44), M.CorrodedMetal)
	P(halte, "Dinding", V(13, 7, 0.3), at(cx, 3.8, cz + 2.4), grey, M.Concrete)
	for _, x in { cx - 6.3, cx + 6.3 } do
		P(halte, "Tiang", V(0.3, 7.4, 0.3), at(x, 3.7, cz - 2.3), grey, M.Metal)
	end
	P(halte, "Bangku", V(10, 0.3, 1.2), at(cx, 1.6, cz + 1.6), C(120, 120, 120), M.Metal)
	P(halte, "KakiBangku", V(9, 1.4, 0.2), at(cx, 0.8, cz + 1.9), C(100, 100, 100), M.Metal)
	local sign = P(halte, "PapanHalte", V(3, 0.9, 0.1), at(cx, 8.3, cz - 2.9), C(30, 90, 50))
	label(sign, Enum.NormalId.Front, "HALTE KM 13", { TextColor3 = C(240, 240, 240) })
	-- 1998 newspaper clipping, readable with the flashlight.
	local clip = P(halte, "Kliping", V(2.4, 1.8, 0.05), at(cx + 3, 4.2, cz + 2.22), C(220, 212, 186), M.SmoothPlastic, { CanCollide = false })
	label(clip, Enum.NormalId.Front, Notes.KLIPING, { Font = Enum.Font.Merriweather, TextColor3 = C(40, 35, 30), TextWrapped = true })
	-- Pak Min asleep on the bench.
	local min = model(halte, "PakMin")
	P(min, "Badan", V(3.2, 0.9, 1.0), at(cx - 2.5, 2.2, cz + 1.6), C(110, 96, 70), M.Fabric)
	P(min, "Sarung", V(2.0, 0.85, 1.0), at(cx - 5.0, 2.2, cz + 1.6), C(90, 60, 110), M.Fabric)
	P(min, "Kepala", V(0.9, 0.9, 0.9), at(cx - 0.4, 2.3, cz + 1.6), C(150, 110, 80))
	P(min, "Peci", V(0.92, 0.35, 0.92), at(cx - 0.05, 2.35, cz + 1.6) * CFrame.Angles(0, 0, math.rad(90)), C(30, 30, 30), M.Fabric)
	-- Note 4 in a biscuit tin on the bench.
	P(halte, "KalengHalte", V(0.6, 0.7, 0.6), at(cx + 3.6, 2.1, cz + 1.6), C(170, 40, 40), M.Metal)
	notePage(halte, 4, at(cx + 3.6, 2.5, cz + 1.6))
end

local function buildMotor(root: Folder)
	local motor = model(root, "MotorDimas")
	local x, z = -14, 3
	for _, dz in { -1.6, 1.6 } do
		local w = P(motor, "Roda", V(0.35, 1.8, 1.8), at(x, 0.9, z + dz), C(25, 25, 25), M.Rubber)
		w.Shape = Enum.PartType.Cylinder
	end
	P(motor, "Badan", V(0.8, 0.9, 2.6), at(x, 1.6, z), C(122, 47, 47), M.SmoothPlastic)
	P(motor, "Jok", V(0.75, 0.25, 1.4), at(x, 2.15, z + 0.4), C(20, 20, 20), M.Fabric)
	P(motor, "Setang", V(1.6, 0.15, 0.15), at(x, 2.6, z - 1.2), C(140, 140, 140), M.Metal)
	P(motor, "Lampu", V(0.4, 0.4, 0.2), at(x, 2.3, z - 1.5), C(230, 230, 200), M.Glass)
end

local function buildBanyan(root: Folder)
	local tree = model(root, "Beringin")
	local b = Config.POS.banyan
	local bark = C(75, 56, 38)
	local trunk = P(tree, "Batang", V(16, 6.4, 6.4), at(b.X, 8, b.Z) * CFrame.Angles(0, 0, math.rad(90)), bark, M.Wood)
	trunk.Shape = Enum.PartType.Cylinder
	for i = 0, 5 do
		local a = math.rad(i * 60 + 15)
		P(tree, "AkarBanir", V(1.2, 2.6, 4.2), CFrame.new(b.X + math.cos(a) * 3.6, 1.2, b.Z + math.sin(a) * 3.6) * CFrame.Angles(0, -a + math.rad(90), 0) * CFrame.Angles(math.rad(25), 0, 0), C(66, 50, 34), M.Wood)
	end
	P(tree, "Lubang", V(1.4, 1.9, 0.5), at(b.X, 2.6, b.Z - 3.05), C(10, 7, 5), M.SmoothPlastic, { CanCollide = false })
	local leaves = C(30, 54, 30)
	local blobs = {
		V(0, 17, 0), V(-7, 15.5, 2), V(7, 15.5, -1), V(-3, 16, -7), V(4, 16.5, 6), V(-8, 14, -5), V(8, 14.5, 6),
		V(0, 20, 2), V(-5, 19, 5), V(5, 19, -4),
	}
	for i, o in blobs do
		local s = 9 + (i % 3) * 2.5
		local leaf = P(tree, "Daun", V(s, s * 0.7, s), at(b.X + o.X, o.Y, b.Z + o.Z), leaves, M.Grass, { CanCollide = false, CastShadow = true })
		leaf.Shape = Enum.PartType.Ball
	end
	for i, o in { V(-3, 0, -5), V(2.5, 0, -5.5), V(-6, 0, -1), V(6, 0, 1), V(-1, 0, -7), V(4, 0, -3), V(-5, 0, 4), V(5, 0, 5) } do
		local len = 6 + (i % 3) * 1.6
		P(tree, "AkarGantung", V(0.14, len, 0.14), at(b.X + o.X, 13 - len / 2, b.Z + o.Z), C(90, 70, 50), M.Wood, { CanCollide = false, CastShadow = false })
	end
	for _, dx in { -0.6, 0.6 } do
		P(tree, "Mata", V(0.45, 0.3, 0.1), at(Config.POS.banyanEyes.X + dx, Config.POS.banyanEyes.Y, Config.POS.banyanEyes.Z), C(255, 210, 40), M.Neon, { Transparency = 1, CanCollide = false, CastShadow = false })
	end
	notePage(tree, 7, at(b.X, 2.3, b.Z - 2.85))
end

local function buildMakam(root: Folder)
	local makam = model(root, "Makam")
	local x0, x1, z0, z1 = 38, 64, 4, 32
	local post = C(110, 110, 110)
	for x = x0, x1, 4 do
		P(makam, "Pagar", V(0.25, 1.4, 0.25), at(x, 0.7, z0), post, M.Concrete)
		P(makam, "Pagar", V(0.25, 1.4, 0.25), at(x, 0.7, z1), post, M.Concrete)
	end
	for z = z0, z1, 4 do
		P(makam, "Pagar", V(0.25, 1.4, 0.25), at(x1, 0.7, z), post, M.Concrete)
		if z > 10 then
			P(makam, "Pagar", V(0.25, 1.4, 0.25), at(x0, 0.7, z), post, M.Concrete)
		end
	end
	local sign = P(makam, "PapanMakam", V(3.4, 1.1, 0.12), at(x0 + 1, 2.4, z0 - 0.3), C(70, 70, 70))
	label(sign, Enum.NormalId.Front, "MAKAM KEMUNING\nBLOK C", { TextColor3 = C(230, 230, 230) })
	P(makam, "TiangPapan", V(0.2, 2.0, 0.2), at(x0 + 1, 1.0, z0 - 0.3), post, M.Metal)
	local n = 0
	for gx = x0 + 4, x1 - 3, 5 do
		for gz = z0 + 5, z1 - 3, 6 do
			n += 1
			local tilt = math.rad(((n * 37) % 11) - 5)
			P(makam, "Gundukan", V(1.8, 0.45, 3.2), at(gx, 0.22, gz + 1.2), C(80, 64, 46), M.Ground)
			P(makam, "Nisan", V(1.2, 2.0, 0.35), at(gx, 1.0, gz) * CFrame.Angles(0, 0, tilt), C(200, 200, 195), M.Concrete)
		end
	end
end

local function buildForest(root: Folder)
	local forest = folder(root, "Hutan")
	local rng = Random.new(13)
	local function tree(x: number, z: number)
		local h = rng:NextNumber(10, 18)
		P(forest, "Batang", V(1.1, h, 1.1), at(x, h / 2, z), C(58, 44, 32), M.Wood)
		local s = rng:NextNumber(7, 11)
		local leaf = P(forest, "Daun", V(s, s * 0.8, s), at(x, h, z), C(26 + rng:NextInteger(0, 10), 44 + rng:NextInteger(0, 12), 26), M.Grass, { CanCollide = false })
		leaf.Shape = Enum.PartType.Ball
	end
	-- South side, mirrored so the endless road looks the same in both directions.
	for i = 1, 26 do
		local x = rng:NextNumber(30, 172)
		local z = rng:NextNumber(36, 86)
		tree(x, z)
		tree(-x, z)
	end
	for i = 1, 12 do
		local x = rng:NextNumber(70, 172)
		local z = rng:NextNumber(2, 34)
		tree(x, z)
		tree(-x, z)
	end
	for i = 1, 18 do
		tree(rng:NextNumber(-172, 172), rng:NextNumber(-86, -56))
	end
end

-------------------------------------------------------------------------------------------
-- Vehicles kept in ServerStorage and cloned when needed.
-------------------------------------------------------------------------------------------
function Level.buildBus(): Model
	local bus = Instance.new("Model")
	bus.Name = "BusSinarKemuning"
	local body = P(bus, "Badan", V(7, 7.5, 24), at(0, 4.6, 0), C(196, 186, 120), M.SmoothPlastic)
	P(bus, "Atap", V(7.1, 0.4, 24.1), at(0, 8.5, 0), C(160, 150, 96))
	P(bus, "Strip", V(7.05, 0.8, 24.05), at(0, 3.0, 0), C(40, 110, 60))
	for _, side in { -1, 1 } do
		for i = -4, 4 do
			local w = P(bus, "Jendela", V(0.1, 2.2, 2.2), at(side * 3.52, 5.9, i * 2.5), C(60, 90, 70), M.Glass, { Transparency = 0.3 })
			w:AddTag("BusWindow")
		end
		for _, z in { -8, 8 } do
			local wheel = P(bus, "Roda", V(1.0, 2.6, 2.6), at(side * 3.3, 1.3, z), C(25, 25, 25), M.Rubber)
			wheel.Shape = Enum.PartType.Cylinder
		end
	end
	P(bus, "KacaDepan", V(6.4, 3.0, 0.1), at(0, 6.0, -12.02), C(40, 60, 50), M.Glass, { Transparency = 0.25 })
	local sign = P(bus, "Papan", V(5, 0.8, 0.1), at(0, 7.9, -12.06), C(20, 20, 20))
	label(sign, Enum.NormalId.Front, "SINAR KEMUNING", { TextColor3 = C(240, 200, 80) })
	local cabin = Instance.new("PointLight")
	cabin.Name = "LampuKabin"
	cabin.Color = C(90, 255, 140)
	cabin.Range = 12
	cabin.Brightness = 1.5
	cabin.Enabled = false
	cabin.Parent = body
	for _, d in bus:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	bus.PrimaryPart = body
	-- pivot on the ground under the middle of the bus
	body.PivotOffset = body.CFrame:Inverse()
	return bus
end

function Level.buildPickup(): Model
	local car = Instance.new("Model")
	car.Name = "PikapJago"
	P(car, "Kabin", V(6, 3.2, 5), at(0, 2.8, -3.5), C(20, 20, 22))
	P(car, "Bak", V(6, 1.6, 8), at(0, 2.0, 3), C(26, 26, 28))
	for _, x in { -3, 3 } do
		for _, z in { -4, 4 } do
			local w = P(car, "Roda", V(0.8, 2.2, 2.2), at(x, 1.1, z), C(15, 15, 15), M.Rubber)
			w.Shape = Enum.PartType.Cylinder
		end
	end
	P(car, "Kaca", V(5, 1.3, 0.1), at(0, 3.6, -6.02), C(50, 60, 70), M.Glass, { Transparency = 0.3 })
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	local cabin = car:FindFirstChild("Kabin") :: BasePart
	car.PrimaryPart = cabin
	cabin.PivotOffset = cabin.CFrame:Inverse()
	return car
end

-------------------------------------------------------------------------------------------
-- Camera points, spawn, lighting
-------------------------------------------------------------------------------------------
local function buildCameraPoints()
	local old = Workspace:FindFirstChild("CameraPoints")
	if old then
		old:Destroy()
	end
	local points = Instance.new("Folder")
	points.Name = "CameraPoints"
	for name, pair in Config.CAMERA do
		P(points, name, V(0.5, 0.5, 0.5), CFrame.lookAt(pair[1], pair[2]), C(127, 211, 255), M.SmoothPlastic, {
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
		})
	end
	points.Parent = Workspace
end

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
	local cc = Lighting:FindFirstChild("KM13Color") :: ColorCorrectionEffect? or Instance.new("ColorCorrectionEffect")
	cc.Name = "KM13Color"
	cc.Saturation = -0.25
	cc.Contrast = 0.1
	cc.TintColor = Color3.fromRGB(220, 225, 255)
	cc.Brightness = 0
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
	local existing = Workspace:FindFirstChild("KM13")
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
	root.Name = "KM13"
	root:SetAttribute("Version", Config.LEVEL_VERSION)

	buildGround(root)
	local stall = model(root, "Warung")
	buildTent(stall)
	buildCart(stall)
	buildFurniture(stall)
	buildCat(root)
	buildLamp(root)
	buildPatok(root)
	buildHalte(root)
	buildMotor(root)
	buildBanyan(root)
	buildMakam(root)
	buildForest(root)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnDimas"
	spawn.Size = V(2, 0.1, 2)
	spawn.CFrame = CFrame.new(Config.POS.player + V(0, 0.05, 0))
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
	for _, name in { "Customers", "CutsceneStage", "Effects" } do
		if not Workspace:FindFirstChild(name) then
			local f = Instance.new("Folder")
			f.Name = name
			f.Parent = Workspace
		end
	end
	buildCameraPoints()
	Level.applyLighting()
	return root
end

return Level
