-- Gudang Lelang Sentosa: the crew's hub between nights (appraisal table, tool shop,
-- crew board, lockers, the Buku Penunggu) and, in public servers, the lobby yard in front
-- of it with four party trucks.

local CollectionService = game:GetService("CollectionService")

local Furniture = require(script.Parent.Furniture)
local Exterior = require(script.Parent.Exterior)
local Truck = require(script.Parent.Truck)

local Warehouse = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB

Warehouse.ORIGIN = V(0, 0, -400)
Warehouse.SIZE = V(64, 16, 44)

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, extra: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in extra do
			(p :: any)[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function sign(parent: Instance, name: string, size: Vector3, cf: CFrame, text: string, bg: Color3, fg: Color3, font: Enum.Font?)
	local p = part(parent, name, size, cf, bg, Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0.2
	gui.CanvasSize = Vector2.new(size.X * 40, size.Y * 40)
	gui.Parent = p
	local t = Instance.new("TextLabel")
	t.Name = "Text"
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextScaled = true
	t.Font = font or Enum.Font.Bodoni
	t.Text = text
	t.TextColor3 = fg
	t.Parent = gui
	return p
end

local function hangingLamp(parent: Instance, pos: Vector3, range: number?, brightness: number?)
	part(parent, "KabelLampu", V(0.1, 3, 0.1), CF(pos + V(0, 1.5, 0)), C(20, 20, 20))
	part(parent, "Kap", V(2.4, 0.6, 2.4), CF(pos), C(60, 70, 60), Enum.Material.Metal)
	local bulb = part(parent, "Bohlam", V(0.7, 0.7, 0.7), CF(pos - V(0, 0.5, 0)), C(255, 236, 190), Enum.Material.Neon, { Shape = Enum.PartType.Ball, CastShadow = false })
	local light = Instance.new("PointLight")
	light.Range = range or 30
	light.Brightness = brightness or 1.3
	light.Color = C(255, 214, 160)
	light.Shadows = true
	light.Parent = bulb
	CollectionService:AddTag(bulb, "WarehouseLamp")
	return bulb
end

-- A shelf rack with sheet-covered auction goods.
local function rack(parent: Instance, cf: CFrame, rng: Random)
	local metal = C(70, 80, 90)
	local m = Instance.new("Model")
	m.Name = "RakGudang"
	for _, x in { -5.8, 5.8 } do
		for _, z in { -1.4, 1.4 } do
			part(m, "Tiang", V(0.3, 11, 0.3), cf * CF(x, 5.5, z), metal, Enum.Material.Metal)
		end
	end
	for _, y in { 0.5, 4, 7.5, 10.8 } do
		part(m, "Papan", V(12, 0.3, 3), cf * CF(0, y, 0), C(110, 90, 66), Enum.Material.WoodPlanks)
		local x = -5
		while x < 5 do
			local w = rng:NextNumber(1.4, 3.2)
			local h = rng:NextNumber(1.2, 2.8)
			if y < 10 then
				local covered = rng:NextNumber() < 0.5
				part(m, if covered then "Selubung" else "Peti", V(w, h, rng:NextNumber(1.6, 2.6)), cf * CF(x + w / 2, y + 0.15 + h / 2, rng:NextNumber(-0.2, 0.2)),
					if covered then C(220, 216, 204) else C(150, 116, 76), if covered then Enum.Material.Fabric else Enum.Material.WoodPlanks)
				local tag = part(m, "Label", V(0.5, 0.35, 0.05), cf * CF(x + w / 2, y + 0.6, -1.4), C(236, 210, 120), nil, { CanCollide = false })
				local _ = tag
			end
			x += w + rng:NextNumber(0.2, 0.8)
		end
	end
	m.Parent = parent
end

function Warehouse.build(parent: Instance): Model
	local o = Warehouse.ORIGIN
	local size = Warehouse.SIZE
	local model = Instance.new("Model")
	model.Name = "Gudang"
	local shell = Instance.new("Folder")
	shell.Name = "Shell"
	shell.Parent = model
	local wallColor = C(96, 104, 100)
	local W, H, D = size.X, size.Y, size.Z
	-- floor, roof, walls (gate opening on the south wall)
	part(shell, "Lantai", V(W, 1, D), CF(o + V(W / 2, -0.5, D / 2)), C(110, 108, 102), Enum.Material.Concrete)
	part(shell, "Atap", V(W + 2, 0.6, D + 2), CF(o + V(W / 2, H + 0.3, D / 2)), C(80, 86, 84), Enum.Material.CorrodedMetal)
	part(shell, "DindingUtara", V(W, H, 0.6), CF(o + V(W / 2, H / 2, -0.3)), wallColor, Enum.Material.CorrodedMetal)
	part(shell, "DindingBarat", V(0.6, H, D), CF(o + V(-0.3, H / 2, D / 2)), wallColor, Enum.Material.CorrodedMetal)
	part(shell, "DindingTimur", V(0.6, H, D), CF(o + V(W + 0.3, H / 2, D / 2)), wallColor, Enum.Material.CorrodedMetal)
	local gate0, gate1 = 24, 40
	part(shell, "DindingSelatan", V(gate0, H, 0.6), CF(o + V(gate0 / 2, H / 2, D + 0.3)), wallColor, Enum.Material.CorrodedMetal)
	part(shell, "DindingSelatan", V(W - gate1, H, 0.6), CF(o + V((gate1 + W) / 2, H / 2, D + 0.3)), wallColor, Enum.Material.CorrodedMetal)
	part(shell, "AtasGerbang", V(gate1 - gate0, H - 11, 0.6), CF(o + V((gate0 + gate1) / 2, 11 + (H - 11) / 2, D + 0.3)), wallColor, Enum.Material.CorrodedMetal)
	-- roller shutter rolled up
	part(shell, "Rolling", V(gate1 - gate0, 1.6, 1.6), CF(o + V((gate0 + gate1) / 2, 11.2, D + 0.4)), C(140, 140, 136), Enum.Material.CorrodedMetal)
	for i = 0, 5 do
		part(shell, "Kuda", V(0.5, 0.5, D), CF(o + V(6 + i * 10.4, H - 1, D / 2)), C(60, 60, 64), Enum.Material.Metal)
	end
	sign(model, "PapanNama", V(22, 3.2, 0.3), CF(o + V(32, 13.6, D + 0.8)), "BALAI LELANG SENTOSA", C(30, 26, 22), C(220, 180, 90))

	-- racks of goods at the north side
	local rng = Random.new(1984)
	for row = 0, 1 do
		for col = 0, 2 do
			rack(model, CF(o + V(8 + col * 15, 0, 5 + row * 7)), rng)
		end
	end

	-- crew board (north wall, centre): contract, night, target, cash
	local board = sign(model, "PapanKru", V(14, 7, 0.3), CF(o + V(32, 6.5, 18.7)) * CFrame.Angles(0, math.pi, 0), "", C(28, 38, 32), C(236, 236, 226), Enum.Font.PatrickHand)
	board.Material = Enum.Material.Slate
	part(model, "BingkaiPapan", V(14.8, 7.8, 0.2), CF(o + V(32, 6.5, 18.9)), C(110, 80, 50), Enum.Material.Wood)
	part(model, "KakiPapan", V(0.4, 3, 0.4), CF(o + V(26, 1.5, 18.8)), C(110, 80, 50), Enum.Material.Wood)
	part(model, "KakiPapan", V(0.4, 3, 0.4), CF(o + V(38, 1.5, 18.8)), C(110, 80, 50), Enum.Material.Wood)
	Furniture.interact(board, "Board", "Papan kru: pilih rumah & siap")

	-- appraisal table (west of centre) with its bright lamp
	local table0 = o + V(14, 0, 28)
	part(model, "MejaTaksir", V(10, 0.4, 4), CF(table0 + V(0, 3.0, 0)), C(120, 84, 50), Enum.Material.Wood)
	part(model, "KakiMeja", V(9.4, 2.8, 3.4), CF(table0 + V(0, 1.4, 0)), C(80, 56, 34), Enum.Material.Wood)
	part(model, "Kain", V(4, 0.05, 3), CF(table0 + V(0, 3.23, 0)), C(40, 70, 50), Enum.Material.Fabric)
	part(model, "BukuBesar", V(1.6, 0.3, 1.2), CF(table0 + V(3.5, 3.35, 0.6)), C(90, 30, 30), Enum.Material.Leather)
	local stage = part(model, "Panggung", V(3, 0.2, 2.4), CF(table0 + V(0, 3.3, 0)), C(40, 70, 50), Enum.Material.Fabric)
	stage.Transparency = 1
	stage:SetAttribute("AppraiseStage", true)
	hangingLamp(model, table0 + V(0, 9, 0), 22, 2)
	sign(model, "LabelTaksir", V(6, 1.2, 0.2), CF(table0 + V(0, 4.6, 2.1)) * CFrame.Angles(0, math.pi, 0), "MEJA TAKSIR", C(30, 26, 22), C(230, 200, 120))
	local tableHit = part(model, "TaksirHit", V(10, 3, 4), CF(table0 + V(0, 2, 0)), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false })
	Furniture.interact(tableHit, "Appraise", "Meja taksir")

	-- the Buku Penunggu on a lectern beside the table
	local lectern = o + V(22, 0, 31)
	part(model, "Mimbar", V(1.4, 3.6, 1.2), CF(lectern + V(0, 1.8, 0)), C(80, 56, 34), Enum.Material.Wood)
	local book = part(model, "BukuPenunggu", V(1.8, 0.3, 1.3), CF(lectern + V(0, 3.75, 0)) * CFrame.Angles(math.rad(-15), 0, 0), C(60, 24, 20), Enum.Material.Leather)
	Furniture.interact(book, "Book", "Buku Penunggu")

	-- tool shop counter (east)
	local shop = o + V(54, 0, 26)
	part(model, "Konter", V(3, 3.4, 12), CF(shop + V(0, 1.7, 0)), C(110, 80, 50), Enum.Material.Wood)
	part(model, "PapanAlat", V(0.3, 7, 12), CF(shop + V(5.6, 5.5, 0)), C(150, 120, 80), Enum.Material.WoodPlanks)
	local icons = { C(240, 200, 60), C(200, 200, 200), C(240, 240, 230), C(181, 148, 72), C(40, 40, 40), C(60, 60, 60), C(120, 120, 120), C(160, 180, 200), C(230, 230, 220), C(200, 40, 40) }
	for i, color in icons do
		local row = math.floor((i - 1) / 5)
		local col = (i - 1) % 5
		part(model, "Alat" .. i, V(0.4, 1.2, 1.2), CF(shop + V(5.3, 7 - row * 2.4, -4.4 + col * 2.2)), color, Enum.Material.Metal)
	end
	sign(model, "LabelToko", V(8, 1.4, 0.2), CF(shop + V(5.4, 9.8, 0)) * CFrame.Angles(0, -math.pi / 2, 0), "TOKO ALAT", C(30, 26, 22), C(230, 200, 120))
	hangingLamp(model, shop + V(2, 9, 0), 20, 1.2)
	local shopHit = part(model, "TokoHit", V(3, 4, 12), CF(shop + V(0, 2, 0)), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false })
	Furniture.interact(shopHit, "Shop", "Toko alat")

	-- crew lockers (west wall): Simpan items are shown here
	local lockers = o + V(1.2, 0, 30)
	for i = 1, 4 do
		local z = (i - 2.5) * 2.6
		part(model, "Loker" .. i, V(1.8, 7, 2.4), CF(lockers + V(0.6, 3.5, z)), C(80, 100, 90), Enum.Material.Metal)
		part(model, "Pintu" .. i, V(0.1, 6.4, 2.1), CF(lockers + V(1.55, 3.6, z)), C(96, 120, 108), Enum.Material.Metal)
	end
	local lockerSign = sign(model, "LabelLoker", V(10, 1.2, 0.2), CF(lockers + V(1.7, 8.0, 0)) * CFrame.Angles(0, -math.pi / 2, 0), "LOKER KRU · BARANG DISIMPAN: 0", C(30, 26, 22), C(230, 200, 120))
	lockerSign:SetAttribute("LockerSign", true)
	local lockerHit = part(model, "LokerHit", V(2, 7, 10.4), CF(lockers + V(0.8, 3.5, 0)), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false })
	Furniture.interact(lockerHit, "Locker", "Loker kru")

	-- the basement door to the furnace (locked until Malam Pelunasan)
	part(model, "PintuBawah", V(0.3, 7.6, 4), CF(o + V(63.6, 3.8, 38)), C(60, 40, 30), Enum.Material.WoodPlanks)
	sign(model, "LabelBawah", V(4, 0.8, 0.1), CF(o + V(63.4, 8.4, 38)) * CFrame.Angles(0, math.pi / 2, 0), "DILARANG MASUK", C(140, 30, 30), C(240, 230, 220), Enum.Font.GothamBold)

	-- office of Juragan Sentosa (dark glass) in the north-east corner
	part(model, "Kantor", V(10, 9, 0.3), CF(o + V(57, 4.5, 14)), C(50, 50, 50), Enum.Material.Glass, { Transparency = 0.3, Reflectance = 0.2 })
	part(model, "KantorSisi", V(0.3, 9, 13.6), CF(o + V(52, 4.5, 7)), C(80, 86, 84), Enum.Material.CorrodedMetal)
	sign(model, "LabelKantor", V(5, 1, 0.1), CF(o + V(57, 9.6, 14.2)) * CFrame.Angles(0, math.pi, 0), "J. SENTOSA", C(30, 26, 22), C(220, 180, 90))

	for x = 12, 52, 20 do
		hangingLamp(model, o + V(x, 13, 22), 34, 0.9)
	end

	-- the crew's own pick-up inside the gate, nose out
	local truck = Truck.build(CF(o + V(32, 0, 34)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp", headlights = false })
	truck.Parent = model

	-- spawn spots in front of the board
	local points = Instance.new("Folder")
	points.Name = "Points"
	points.Parent = model
	for i = 1, 4 do
		local s = part(points, "Spawn" .. i, V(2, 0.2, 2), CF(o + V(26 + i * 2.4, 0.1, 23)), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false, CanQuery = false })
		s:SetAttribute("Spawn", i)
	end

	-- the lobby yard in front (public servers): four party trucks in marked bays
	local yard = Instance.new("Folder")
	yard.Name = "Halaman"
	yard.Parent = model
	Exterior.box(yard, o, "Aspal", -30, D + 1, W + 30, D + 60, -1, 0, C(48, 48, 50), Enum.Material.Asphalt)
	Exterior.box(yard, o, "Pagar", -30, D + 60, W + 30, D + 61, 0, 6, C(150, 146, 136), Enum.Material.Concrete)
	Exterior.box(yard, o, "PagarB", -31, D, -30, D + 61, 0, 6, C(150, 146, 136), Enum.Material.Concrete)
	Exterior.box(yard, o, "PagarT", W + 30, D, W + 31, D + 61, 0, 6, C(150, 146, 136), Enum.Material.Concrete)
	Exterior.box(yard, o, "PagarU1", -30, D, 0, D + 1, 0, 6, C(150, 146, 136), Enum.Material.Concrete)
	Exterior.box(yard, o, "PagarU2", W, D, W + 30, D + 1, 0, 6, C(150, 146, 136), Enum.Material.Concrete)
	local bays = Instance.new("Folder")
	bays.Name = "Bays"
	bays.Parent = yard
	for i = 1, 4 do
		local x = -14 + (i - 1) * 30
		local bayCf = CF(o + V(x, 0, D + 32))
		local t = Truck.build(bayCf * CFrame.Angles(0, math.pi, 0) * CF(0, 0, -6), { name = "TrukParty" .. i, paint = ({ "Biru", "Toska", "Marun", "Putih" })[i], headlights = false })
		t.Parent = bays
		local pad = part(bays, "Bay" .. i, V(12, 0.1, 10), bayCf * CF(0, 0.05, -8), C(220, 200, 80), Enum.Material.SmoothPlastic, { CanCollide = false, Transparency = 0.6 })
		pad:SetAttribute("Bay", i)
		CollectionService:AddTag(pad, "PartyBay")
		local zone = part(bays, "Zona" .. i, V(12, 8, 10), bayCf * CF(0, 4, -8), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false, CanQuery = false })
		zone:SetAttribute("Bay", i)
		local s = sign(bays, "PapanParty" .. i, V(8, 4, 0.3), bayCf * CF(0, 6.5, -14.5), "KRU " .. i .. "\nKosong", C(28, 26, 24), C(236, 232, 210), Enum.Font.GothamBold)
		s:SetAttribute("Bay", i)
		part(bays, "TiangPapan", V(0.4, 4.5, 0.4), bayCf * CF(-3.6, 2.25, -14.4), C(80, 80, 84), Enum.Material.Metal)
		part(bays, "TiangPapan", V(0.4, 4.5, 0.4), bayCf * CF(3.6, 2.25, -14.4), C(80, 80, 84), Enum.Material.Metal)
	end
	for i = 0, 3 do
		Furniture.TiangLampu(CF(o + V(-16 + i * 32, 0, D + 58)) * CFrame.Angles(0, math.pi, 0), { brightness = 1.6 }).Parent = yard
	end
	local lobbySpawn = part(points, "LobbySpawn", V(4, 0.2, 4), CF(o + V(32, 0.1, D + 10)) * CFrame.Angles(0, math.pi, 0), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false, CanQuery = false })
	local _ = lobbySpawn

	model.Parent = parent
	return model
end

return Warehouse
