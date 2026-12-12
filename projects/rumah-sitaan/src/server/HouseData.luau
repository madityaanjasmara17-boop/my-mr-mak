-- Layout of every house (GDD 7.1). Local studs: x east, z south; the street is to +z.
-- Rooms are rectangles on whole studs. Furniture `face` is the way its front looks.
-- The layout is fixed so crews can learn it; loot, active hiding places, locked doors,
-- the Pusaka spot and the Penunggu are drawn per night from these lists.

local Exterior = require(script.Parent.Exterior)
local Truck = require(script.Parent.Truck)

local V = Vector3.new
local CF = CFrame.new

local HouseData = {}

-------------------------------------------------------------------------------------------
-- 1. Rumah Petak Gang Mawar: small, one floor, seven rooms off a straight corridor.
--    Tutorial house; Bu Kos.
-------------------------------------------------------------------------------------------
HouseData.Petak = {
	id = "Petak",
	origin = V(0, 0, 0),
	height = 10,
	wall = "Krem",
	exterior = "Kusam",
	rooms = {
		{ id = "D", name = "Dapur", rect = { 0, 0, 16, 10 }, floor = "Semen", wall = "Kuning" },
		{ id = "B", name = "Kamar 2", rect = { 0, 10, 16, 22 }, floor = "Ubin", wall = "Biru" },
		{ id = "T", name = "Ruang Tamu", rect = { 0, 22, 16, 34 }, floor = "Teraso", wall = "Krem" },
		{ id = "L", name = "Lorong", rect = { 16, 0, 22, 34 }, floor = "Ubin", wall = "Krem" },
		{ id = "M", name = "Kamar Mandi", rect = { 22, 0, 30, 10 }, floor = "KamarMandi", wall = "Ubin" },
		{ id = "P", name = "Kamar Kosong", rect = { 30, 0, 44, 10 }, floor = "Semen", wall = "Kusam" },
		{ id = "C", name = "Kamar 3", rect = { 22, 10, 44, 22 }, floor = "Ubin", wall = "Hijau" },
		{ id = "A", name = "Kamar 1", rect = { 22, 22, 44, 34 }, floor = "Ubin", wall = "Merah" },
	},
	doors = {
		{ a = "L", b = "out", side = "S", main = true, number = "7" },
		{ a = "D", b = "out", side = "N", at = 3 },
		{ a = "T", b = "L", at = 28 },
		{ a = "B", b = "L", at = 16, number = "2", lockable = true },
		{ a = "D", b = "L", at = 5 },
		{ a = "M", b = "L", at = 5 },
		{ a = "C", b = "L", at = 16, number = "3", lockable = true },
		{ a = "A", b = "L", at = 28, number = "1", lockable = true },
		{ a = "P", b = "C", at = 37, cage = true },
	},
	windows = {
		{ room = "T", side = "S", at = 8, width = 4 },
		{ room = "A", side = "S", at = 34, width = 4 },
		{ room = "A", side = "E", at = 31.5 },
		{ room = "C", side = "E", at = 16 },
		{ room = "B", side = "W", at = 20 },
		{ room = "D", side = "W", at = 2.2 },
		{ room = "P", side = "E", at = 5, bars = true },
		{ room = "M", side = "N", at = 26, width = 2, sill = 5.5, top = 7.2 },
	},
	furniture = {
		-- Ruang Tamu
		{ kind = "Sofa", room = "T", at = { 8, 23.9 }, face = "S" },
		{ kind = "Meja", room = "T", at = { 8, 28.4 }, opts = { w = 3.6, d = 2.2, cloth = Color3.fromRGB(236, 230, 214) } },
		{ kind = "KursiRotan", room = "T", at = { 2.6, 27.4 }, face = "E" },
		{ kind = "KursiRotan", room = "T", at = { 2.6, 30.8 }, face = "E" },
		{ kind = "Pajangan", room = "T", at = { 13.4, 23.1 }, face = "S" },
		{ kind = "Gorden", room = "T", at = { 8, 32.5 }, face = "N", opts = { width = 4 } },
		{ kind = "Karpet", room = "T", at = { 8, 28.4 }, opts = { w = 7, d = 5 } },
		-- Lorong
		{ kind = "Rak", room = "L", at = { 16.95, 10.5 }, face = "E", opts = { w = 3.6 } },
		-- Kamar 1 (owner's room, the Pusaka)
		{ kind = "Kasur", room = "A", at = { 39.9, 26.1 }, face = "W" },
		{ kind = "Lemari", room = "A", at = { 27, 23.5 }, face = "S" },
		{ kind = "MejaRias", room = "A", at = { 26.5, 33.0 }, face = "N" },
		{ kind = "Meja", room = "A", at = { 40.6, 32.6 }, face = "N", opts = { w = 3.4, d = 1.8 } },
		{ kind = "Karpet", room = "A", at = { 33, 28 }, opts = { w = 6, d = 4, color = Color3.fromRGB(70, 60, 110) } },
		-- Kamar 3
		{ kind = "Kasur", room = "C", at = { 39.9, 17.2 }, face = "W", opts = { blanket = Color3.fromRGB(60, 100, 80) } },
		{ kind = "Lemari", room = "C", at = { 26, 11.5 }, face = "S" },
		{ kind = "Rak", room = "C", at = { 29, 21.0 }, face = "N" },
		{ kind = "MejaJahit", room = "C", at = { 34, 20.6 }, face = "N" },
		{ kind = "Kardus", room = "C", at = { 42.4, 11.6 }, opts = { s = 2.2 } },
		{ kind = "Kardus", room = "C", at = { 32.5, 11.4 }, opts = { s = 1.6 } },
		-- Kamar 2
		{ kind = "Kasur", room = "B", at = { 4.05, 16 }, face = "E", opts = { blanket = Color3.fromRGB(70, 80, 140) } },
		{ kind = "Lemari", room = "B", at = { 13.6, 20.5 }, face = "N" },
		{ kind = "Meja", room = "B", at = { 13.2, 11.5 }, face = "S" },
		{ kind = "Kursi", room = "B", at = { 13.2, 13.8 }, face = "N" },
		-- Dapur
		{ kind = "MejaDapur", room = "D", at = { 10, 1.35 }, face = "S" },
		{ kind = "Rak", room = "D", at = { 0.95, 7 }, face = "E" },
		{ kind = "Gentong", room = "D", at = { 4.6, 8.4 } },
		{ kind = "Meja", room = "D", at = { 11.5, 7.4 }, opts = { w = 4, d = 2.4, cloth = Color3.fromRGB(150, 40, 40) } },
		{ kind = "Kursi", room = "D", at = { 11.5, 9.0 }, face = "N" },
		-- Kamar Mandi
		{ kind = "BakMandi", room = "M", at = { 25.3, 1.55 }, face = "S" },
		{ kind = "Kloset", room = "M", at = { 28.4, 8.3 }, face = "W" },
		-- Kamar Kosong (the Penunggu's room, where the caught are held)
		{ kind = "Kursi", room = "P", at = { 37, 5 }, face = "S" },
		{ kind = "Kardus", room = "P", at = { 42.4, 1.6 }, opts = { s = 2 } },
		{ kind = "Kardus", room = "P", at = { 42.6, 3.8 }, opts = { s = 1.4 } },
		{ kind = "Kardus", room = "P", at = { 31.6, 1.6 }, opts = { s = 1.8 } },
	},
	wallItems = {
		{ kind = "Foto", room = "T", side = "W", at = 25.5, y = 5.6 },
		{ kind = "JamDinding", room = "T", side = "N", at = 2.8, y = 6.2 },
		{ kind = "Kalender", room = "T", side = "S", at = 13.4, y = 5 },
		{ kind = "Sekering", room = "L", side = "E", at = 11.5, y = 5 },
		{ kind = "JamDinding", room = "L", side = "W", at = 22, y = 6 },
		{ kind = "Kalender", room = "L", side = "E", at = 31, y = 5 },
		{ kind = "Foto", room = "L", side = "W", at = 32, y = 5.6 },
		{ kind = "Foto", room = "A", side = "W", at = 32.5, y = 5.8, opts = { w = 2, h = 2.6, frame = Color3.fromRGB(150, 120, 60) } },
		{ kind = "Foto", room = "P", side = "N", at = 37, y = 6 },
		{ kind = "Kalender", room = "B", side = "N", at = 6, y = 5.4 },
		{ kind = "Foto", room = "C", side = "S", at = 38, y = 5.8 },
	},
	-- floor spots for big items (Langka) and a few extra small ones
	loot = {
		{ room = "A", at = { 32.5, 30.5 }, classes = "Langka" },
		{ room = "C", at = { 33.5, 15.5 }, classes = "Langka" },
		{ room = "T", at = { 13.2, 31.5 }, classes = "Langka" },
		{ room = "B", at = { 9, 20.2 }, classes = "Langka,Antik" },
		{ room = "D", at = { 13.8, 8.5 }, classes = "Langka,Antik" },
		{ room = "P", at = { 33, 7.5 }, classes = "Antik,Rongsok" },
		{ room = "L", at = { 20.6, 2.4 }, classes = "Rongsok" },
	},
	pusaka = {
		{ room = "A", at = { 40.6, 32.6 }, y = 2.72, face = "N", surface = "meja" },
		{ room = "C", at = { 33.2, 20.6 }, y = 2.78, face = "N", surface = "meja" },
	},
	points = {
		Arrive = { at = { 23, 52 }, face = "N" },
		Truck = { at = { 19, 62 }, face = "S" },
		GhostHome = { at = { 26.2, 5.6 }, face = "W" },
		Cage = { at = { 34, 6.5 }, face = "N" },
	},
	cageRoom = "P",
	ghostHome = "P",
	-- loot drawn per night for a crew of three (scaled by crew size)
	loadout = { Rongsok = 8, Antik = 3, Langka = 1 },
	hidesActive = { 5, 7 },
	locked = { 0, 1 },
	roofs = { { rect = { 0, 0, 44, 34 }, rise = 6 } },
	exteriorBuild = function(parent: Instance, origin: Vector3)
		Exterior.build(parent, origin, {
			yard = { -8, -10, 52, 46 },
			fenceZ = 46,
			gate = { 16, 22 },
			path = { 17.5, 34, 20.5, 46 },
			porch = { 0, 34, 44, 38 },
			street = { -60, 48, 110, 72 },
			lamps = { { -20, 47, 0 }, { 30, 47, 0, 0.5 }, { 80, 47, 0 } },
			trees = { { -4, 40, 0.8 }, { 48, 41, 0.9 }, { -3, -5, 0.7 } },
		})
		local truck = Truck.build(CF(origin + V(19, 0, 62)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp" })
		truck.Parent = parent
	end,
}

-------------------------------------------------------------------------------------------
-- 2. Rumah Jahit Pak Darsa: medium, two floors, a tailor's shop in front, a creaking wooden
--    staircase (noise x1.5). Penjahit or Nyonya di Cermin.
-------------------------------------------------------------------------------------------
HouseData.Jahit = {
	id = "Jahit",
	origin = V(400, 0, 0),
	height = 10,
	wall = "Krem",
	exterior = "Kusam",
	creakyStairs = true,
	rooms = {
		-- ground floor
		{ id = "S", name = "Toko Jahit", rect = { 0, 30, 32, 40 }, floor = "Teraso", wall = "Putih" },
		{ id = "R", name = "Ruang Tengah", rect = { 0, 12, 20, 30 }, floor = "Ubin", wall = "Hijau" },
		{ id = "H", name = "Lorong", rect = { 20, 6, 26, 30 }, floor = "Ubin", wall = "Krem" },
		{ id = "G", name = "Tangga", rect = { 26, 6, 32, 30 }, floor = "Kayu", wall = "Kayu", noCeiling = true, lamp = false },
		{ id = "K", name = "Kamar Mandi", rect = { 20, 0, 26, 6 }, floor = "KamarMandi", wall = "Ubin" },
		{ id = "D", name = "Dapur", rect = { 0, 0, 20, 12 }, floor = "Semen", wall = "Kuning" },
		{ id = "U", name = "Gudang Kain", rect = { 26, 0, 32, 6 }, floor = "Semen", wall = "Kusam" },
		-- upper floor
		{ id = "Ga", name = "Bordes", level = 2, rect = { 26, 0, 32, 10 }, floor = "Kayu", wall = "Kayu" },
		{ id = "Gt", name = "Tangga", level = 2, rect = { 26, 10, 32, 30 }, floor = "Kayu", wall = "Kayu", noFloor = true },
		{ id = "Lt", name = "Lorong Atas", level = 2, rect = { 20, 0, 26, 30 }, floor = "Kayu", wall = "Krem" },
		{ id = "KU", name = "Kamar Utama", level = 2, rect = { 0, 0, 20, 12 }, floor = "Kayu", wall = "Merah" },
		{ id = "KJ", name = "Kamar Jahit", level = 2, rect = { 0, 12, 20, 22 }, floor = "Kayu", wall = "Biru" },
		{ id = "KA", name = "Kamar Tamu", level = 2, rect = { 0, 22, 20, 30 }, floor = "Kayu", wall = "Kuning" },
	},
	stairs = {
		{ level = 1, rect = { 26, 10, 32, 28 }, dir = "N" },
	},
	doors = {
		{ a = "S", b = "out", side = "S", main = true, number = "12", width = 4.5, color = Color3.fromRGB(60, 80, 70) },
		{ a = "S", b = "R", at = 10 },
		{ a = "S", b = "H", at = 23 },
		{ a = "S", b = "G", at = 29 },
		{ a = "H", b = "G", at = 26.5, arch = true },
		{ a = "R", b = "H", at = 21, lockable = true },
		{ a = "D", b = "H", at = 9 },
		{ a = "D", b = "out", side = "N", at = 3.5 },
		{ a = "K", b = "H", at = 23, lockable = true },
		{ a = "U", b = "K", at = 3, cage = true },
		{ a = "Ga", b = "Gt", width = 5, arch = true },
		{ a = "Ga", b = "Lt", at = 5, width = 6, arch = true },
		{ a = "KU", b = "Lt", at = 6, lockable = true },
		{ a = "KJ", b = "Lt", at = 17 },
		{ a = "KA", b = "Lt", at = 26, lockable = true },
	},
	windows = {
		{ room = "S", side = "S", at = 6, width = 5 },
		{ room = "S", side = "S", at = 26, width = 5 },
		{ room = "R", side = "W", at = 21 },
		{ room = "D", side = "W", at = 6 },
		{ room = "D", side = "N", at = 12, sill = 4.2 },
		{ room = "U", side = "E", at = 3, bars = true },
		{ room = "KU", side = "N", at = 8 },
		{ room = "KU", side = "W", at = 6 },
		{ room = "KJ", side = "W", at = 17 },
		{ room = "KA", side = "W", at = 26 },
		{ room = "KA", side = "S", at = 10 },
		{ room = "Lt", side = "N", at = 23, width = 2 },
	},
	furniture = {
		-- Toko Jahit
		{ kind = "Meja", room = "S", at = { 16, 32.4 }, face = "S", opts = { w = 6, d = 2, color = Color3.fromRGB(120, 84, 50) } },
		{ kind = "Manekin", room = "S", at = { 4, 36.5 }, face = "S" },
		{ kind = "Manekin", room = "S", at = { 8, 38 }, face = "S", opts = { color = Color3.fromRGB(40, 70, 120) } },
		{ kind = "Manekin", room = "S", at = { 27.5, 36.5 }, face = "S", opts = { color = Color3.fromRGB(230, 226, 214) } },
		{ kind = "RakKain", room = "S", at = { 0.95, 34.5 }, face = "E", opts = { w = 5 } },
		{ kind = "RakKain", room = "S", at = { 31.05, 34.5 }, face = "W", opts = { w = 5 } },
		{ kind = "CerminBesar", room = "S", at = { 4.5, 30.9 }, face = "S" },
		{ kind = "Gorden", room = "S", at = { 26, 38.5 }, face = "N", opts = { width = 5 } },
		-- Ruang Tengah
		{ kind = "Sofa", room = "R", at = { 10, 13.4 }, face = "S" },
		{ kind = "Meja", room = "R", at = { 10, 18 }, opts = { w = 3.6, d = 2.2, cloth = Color3.fromRGB(236, 230, 214) } },
		{ kind = "KursiRotan", room = "R", at = { 4, 18 }, face = "E" },
		{ kind = "Bufet", room = "R", at = { 3.5, 28.9 }, face = "N" },
		{ kind = "Lemari", room = "R", at = { 18.6, 14.2 }, face = "W" },
		{ kind = "Pajangan", room = "R", at = { 0.95, 24 }, face = "E" },
		{ kind = "TVMati", room = "R", at = { 15, 28.9 }, face = "N" },
		{ kind = "Karpet", room = "R", at = { 10, 18 }, opts = { w = 7, d = 5, color = Color3.fromRGB(110, 60, 30) } },
		-- Dapur
		{ kind = "MejaDapur", room = "D", at = { 12, 1.35 }, face = "S" },
		{ kind = "Rak", room = "D", at = { 0.95, 8 }, face = "E" },
		{ kind = "Gentong", room = "D", at = { 17.5, 2.8 } },
		{ kind = "Meja", room = "D", at = { 7, 8.8 }, opts = { w = 4, d = 2.4, cloth = Color3.fromRGB(60, 90, 140) } },
		-- Kamar Mandi
		{ kind = "BakMandi", room = "K", at = { 22.6, 1.55 }, face = "S" },
		-- Gudang Kain (the Penunggu's room)
		{ kind = "Kardus", room = "U", at = { 30.6, 1.4 }, opts = { s = 1.8 } },
		{ kind = "Kardus", room = "U", at = { 30.8, 4.6 }, opts = { s = 1.4 } },
		{ kind = "Manekin", room = "U", at = { 28, 1.2 }, face = "S", opts = { color = Color3.fromRGB(200, 30, 30) } },
		-- upstairs
		{ kind = "Kasur", room = "KU", at = { 5, 3.95 }, face = "S", opts = { blanket = Color3.fromRGB(150, 50, 60) } },
		{ kind = "Lemari", room = "KU", at = { 13.5, 1.45 }, face = "S" },
		{ kind = "MejaRias", room = "KU", at = { 15.5, 11.0 }, face = "N" },
		{ kind = "Meja", room = "KU", at = { 4, 10.6 }, face = "N", opts = { w = 3.4, d = 1.8 } },
		{ kind = "MejaJahit", room = "KJ", at = { 10, 13.4 }, face = "S" },
		{ kind = "Manekin", room = "KJ", at = { 2, 20.4 }, face = "E" },
		{ kind = "RakKain", room = "KJ", at = { 0.95, 15.5 }, face = "E" },
		{ kind = "Kardus", room = "KJ", at = { 18, 20.6 }, opts = { s = 1.8 } },
		{ kind = "Kasur", room = "KA", at = { 4.05, 26 }, face = "E", opts = { blanket = Color3.fromRGB(80, 100, 70) } },
		{ kind = "Lemari", room = "KA", at = { 14, 28.6 }, face = "N" },
		{ kind = "Meja", room = "KA", at = { 16.8, 23.4 }, face = "S" },
		{ kind = "Rak", room = "Lt", at = { 20.95, 14 }, face = "E", opts = { w = 3.6 } },
	},
	wallItems = {
		{ kind = "Kalender", room = "S", side = "N", at = 16, y = 5.5 },
		{ kind = "JamDinding", room = "S", side = "N", at = 19.5, y = 6.5 },
		{ kind = "Foto", room = "R", side = "W", at = 16, y = 5.6 },
		{ kind = "JamDinding", room = "R", side = "N", at = 3, y = 6.2 },
		{ kind = "Sekering", room = "H", side = "W", at = 15, y = 5 },
		{ kind = "Foto", room = "H", side = "W", at = 26, y = 5.6 },
		{ kind = "CerminKecil", room = "K", side = "W", at = 3.5, y = 5 },
		{ kind = "Foto", room = "KU", side = "W", at = 2.5, y = 5.8, opts = { w = 2, h = 2.6, frame = Color3.fromRGB(150, 120, 60) } },
		{ kind = "Kalender", room = "KJ", side = "S", at = 10, y = 5.4 },
		{ kind = "Foto", room = "Lt", side = "W", at = 24, y = 5.6 },
		{ kind = "JamDinding", room = "Lt", side = "E", at = 15, y = 6 },
		{ kind = "Foto", room = "KA", side = "N", at = 10, y = 5.8 },
	},
	loot = {
		{ room = "S", at = { 12, 37 }, classes = "Langka" },
		{ room = "S", at = { 20, 37.2 }, classes = "Langka,Antik" },
		{ room = "R", at = { 14.5, 24.5 }, classes = "Langka,Antik" },
		{ room = "KJ", at = { 5.5, 18.2 }, classes = "Langka" },
		{ room = "KJ", at = { 14.5, 18.2 }, classes = "Langka,Antik" },
		{ room = "KU", at = { 10, 7.5 }, classes = "Langka,Antik" },
		{ room = "D", at = { 16, 6 }, classes = "Antik,Rongsok" },
		{ room = "Lt", at = { 23, 22 }, classes = "Rongsok" },
		{ room = "Ga", at = { 31, 1 }, classes = "Rongsok" },
		{ room = "KA", at = { 10, 24 }, classes = "Antik,Rongsok" },
	},
	pusaka = {
		{ room = "KU", at = { 4, 10.6 }, y = 2.72, face = "N", surface = "meja" },
		{ room = "KJ", at = { 13, 13.4 }, y = 2.78, face = "S", surface = "meja" },
	},
	points = {
		Arrive = { at = { 21, 51 }, face = "N" },
		GhostHome = { at = { 10, 17.5 }, level = 2, face = "S" },
		HomeCermin = { at = { 12, 7 }, level = 2, face = "N" },
		Cage = { at = { 29, 3 }, face = "W" },
	},
	cageRoom = "U",
	ghostHome = "KJ",
	loadout = { Rongsok = 8, Antik = 4, Langka = 2 },
	hidesActive = { 5, 7 },
	locked = { 0, 2 },
	roofs = {
		{ rect = { 0, 0, 32, 30 }, rise = 6, y = 20 },
		{ rect = { 0, 30, 32, 40 }, flat = true, y = 10 },
	},
	exteriorBuild = function(parent: Instance, origin: Vector3)
		Exterior.build(parent, origin, {
			yard = { -6, -8, 38, 41 },
			fenceZ = 41,
			gate = { 2, 30 },
			street = { -60, 43, 100, 67 },
			lamps = { { -14, 42, 0 }, { 36, 42, 0, 0.6 }, { 84, 42, 0 } },
			trees = { { -3, -4, 0.7 }, { 36, -4, 0.8 } },
		})
		local truck = Truck.build(CF(origin + V(16, 0, 57)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp" })
		truck.Parent = parent
	end,
}

-------------------------------------------------------------------------------------------
-- 3. Ruko Toko Emas Cahaya: a narrow shophouse, three floors, low ceilings, the stairs
--    turning back on themselves floor by floor (two side-by-side shafts), the fuse box on
--    the third floor. Si Hitam, Anak di Plafon or the tailor.
-------------------------------------------------------------------------------------------
HouseData.Ruko = {
	id = "Ruko",
	origin = V(800, 0, 0),
	height = 9,
	wall = "Krem",
	exterior = "Kusam",
	rooms = {
		-- ground floor
		{ id = "T", name = "Toko Emas", rect = { 0, 24, 20, 40 }, floor = "Teraso", wall = "Kuning" },
		{ id = "B", name = "Ruang Belakang", rect = { 0, 6, 14, 24 }, floor = "Ubin", wall = "Hijau" },
		{ id = "D", name = "Dapur", rect = { 0, 0, 14, 6 }, floor = "Semen", wall = "Kuning" },
		{ id = "SA", name = "Tangga", rect = { 14, 0, 20, 24 }, floor = "Kayu", wall = "Kayu", noCeiling = true, lamp = false },
		-- second floor
		{ id = "SA2", name = "Bordes", level = 2, rect = { 14, 0, 20, 24 }, floor = "Kayu", wall = "Kayu", floorRects = { { 14, 18, 20, 24 } } },
		{ id = "SB", name = "Tangga", level = 2, rect = { 8, 0, 14, 24 }, floor = "Kayu", wall = "Kayu", noCeiling = true, lamp = false },
		{ id = "R2", name = "Ruang Keluarga", level = 2, rect = { 0, 24, 20, 40 }, floor = "Kayu", wall = "Krem" },
		{ id = "K2", name = "Ruang Kerja", level = 2, rect = { 0, 8, 8, 24 }, floor = "Kayu", wall = "Biru" },
		{ id = "S2", name = "Gudang Kecil", level = 2, rect = { 0, 0, 8, 8 }, floor = "Semen", wall = "Kusam" },
		-- third floor
		{ id = "SB3", name = "Bordes", level = 3, rect = { 8, 0, 14, 24 }, floor = "Kayu", wall = "Kayu", floorRects = { { 8, 0, 14, 8 } } },
		{ id = "L3", name = "Ruang Sembahyang", level = 3, rect = { 0, 24, 20, 40 }, floor = "Kayu", wall = "Merah" },
		{ id = "A3", name = "Kamar Anak", level = 3, rect = { 0, 0, 8, 24 }, floor = "Kayu", wall = "Kuning" },
		{ id = "W3", name = "Loteng", level = 3, rect = { 14, 0, 20, 24 }, floor = "Kayu", wall = "Kusam" },
	},
	stairs = {
		-- up from the kitchen toward the front, then from the living room toward the back
		{ level = 1, rect = { 14, 4, 20, 18 }, dir = "S" },
		{ level = 2, rect = { 8, 8, 14, 22 }, dir = "N" },
	},
	doors = {
		{ a = "T", b = "out", side = "S", main = true, number = "88", width = 4.5, at = 10, color = Color3.fromRGB(150, 150, 146) },
		{ a = "T", b = "B", at = 6 },
		{ a = "B", b = "D", at = 5 },
		{ a = "D", b = "SA", at = 2.5 },
		{ a = "D", b = "out", side = "N", at = 3 },
		{ a = "R2", b = "SA2", at = 17, arch = true },
		{ a = "R2", b = "SB", at = 11, arch = true },
		{ a = "R2", b = "K2", at = 4, lockable = true },
		{ a = "S2", b = "K2", at = 4, cage = true },
		{ a = "A3", b = "SB3", at = 4 },
		{ a = "W3", b = "SB3", at = 4, lockable = true },
		{ a = "L3", b = "A3", at = 4 },
		{ a = "L3", b = "W3", at = 17 },
	},
	windows = {
		{ room = "T", side = "S", at = 3.5, width = 4 },
		{ room = "T", side = "S", at = 16.5, width = 4 },
		{ room = "D", side = "N", at = 8 },
		{ room = "S2", side = "N", at = 4, bars = true },
		{ room = "R2", side = "S", at = 10, width = 6 },
		{ room = "L3", side = "S", at = 10, width = 6 },
		{ room = "W3", side = "N", at = 17 },
		{ room = "A3", side = "N", at = 4.5 },
	},
	furniture = {
		-- Toko Emas
		{ kind = "Etalase", room = "T", at = { 3.2, 32 }, face = "E", opts = { w = 6 } },
		{ kind = "Etalase", room = "T", at = { 16.8, 32 }, face = "W", opts = { w = 6 } },
		{ kind = "Etalase", room = "T", at = { 11, 25.2 }, face = "S", opts = { w = 4 } },
		{ kind = "Brankas", room = "T", at = { 1.6, 26.6 }, face = "E" },
		-- Ruang Belakang (the tailor sits here when he haunts the shop)
		{ kind = "MejaJahit", room = "B", at = { 9.6, 7.4 }, face = "S" },
		{ kind = "Lemari", room = "B", at = { 1.25, 16 }, face = "E" },
		{ kind = "Rak", room = "B", at = { 13.05, 16 }, face = "W", opts = { w = 3.6 } },
		{ kind = "Kardus", room = "B", at = { 12.4, 22.6 }, opts = { s = 1.8 } },
		-- Dapur
		{ kind = "MejaDapur", room = "D", at = { 9, 1.35 }, face = "S" },
		{ kind = "Gentong", room = "D", at = { 1.5, 4.6 } },
		-- second floor
		{ kind = "Sofa", room = "R2", at = { 1.6, 32 }, face = "E" },
		{ kind = "Meja", room = "R2", at = { 7.5, 32 }, opts = { w = 3.4, d = 2, cloth = Color3.fromRGB(236, 230, 214) } },
		{ kind = "TVMati", room = "R2", at = { 18.6, 32 }, face = "W" },
		{ kind = "Gorden", room = "R2", at = { 10, 38.5 }, face = "N", opts = { width = 6 } },
		{ kind = "Karpet", room = "R2", at = { 7.5, 32 }, opts = { w = 6, d = 6 } },
		{ kind = "Tingkap", room = "R2", at = { 14, 29 }, y = 7.95 },
		{ kind = "Meja", room = "K2", at = { 1.4, 18 }, face = "E", opts = { w = 3.4, d = 2 } },
		{ kind = "Kursi", room = "K2", at = { 3.6, 18 }, face = "W" },
		{ kind = "Lemari", room = "K2", at = { 1.45, 11 }, face = "E" },
		{ kind = "Kardus", room = "S2", at = { 6.5, 1.5 }, opts = { s = 1.8 } },
		-- third floor
		{ kind = "Meja", room = "L3", at = { 1.6, 32 }, face = "E", opts = { w = 4, d = 2, cloth = Color3.fromRGB(170, 30, 30) } },
		{ kind = "Pajangan", room = "L3", at = { 19.05, 32 }, face = "W" },
		{ kind = "Gorden", room = "L3", at = { 10, 38.5 }, face = "N", opts = { width = 6, color = Color3.fromRGB(200, 60, 50) } },
		{ kind = "Tingkap", room = "L3", at = { 10, 33 }, y = 7.95 },
		{ kind = "Kasur", room = "A3", at = { 2.45, 13 }, face = "S", opts = { blanket = Color3.fromRGB(60, 110, 160) } },
		{ kind = "Lemari", room = "A3", at = { 2.2, 1.45 }, face = "S" },
		{ kind = "Kardus", room = "A3", at = { 6.6, 20.4 }, opts = { s = 1.4 } },
		{ kind = "Tingkap", room = "A3", at = { 4, 18 }, y = 7.95 },
		{ kind = "Kardus", room = "W3", at = { 18.4, 2 }, opts = { s = 2.2 } },
		{ kind = "Peti", room = "W3", at = { 17.6, 10 }, opts = { s = 2.4 } },
		{ kind = "Tingkap", room = "W3", at = { 17, 5.5 }, y = 7.95 },
	},
	wallItems = {
		{ kind = "Kalender", room = "T", side = "W", at = 30, y = 5 },
		{ kind = "JamDinding", room = "T", side = "E", at = 36, y = 5.8 },
		{ kind = "Foto", room = "T", side = "N", at = 2.5, y = 5.2 },
		{ kind = "Foto", room = "B", side = "W", at = 10, y = 5 },
		{ kind = "Foto", room = "R2", side = "N", at = 7.5, y = 5.2 },
		{ kind = "JamDinding", room = "R2", side = "E", at = 28, y = 5.6 },
		{ kind = "Kalender", room = "K2", side = "W", at = 10, y = 5 },
		{ kind = "Sekering", room = "L3", side = "E", at = 28, y = 4.8 },
		{ kind = "Foto", room = "L3", side = "W", at = 32, y = 5.6, opts = { w = 2.2, h = 2.8, frame = Color3.fromRGB(170, 130, 50) } },
		{ kind = "Foto", room = "A3", side = "W", at = 8, y = 5 },
	},
	loot = {
		{ room = "T", at = { 10, 35.5 }, classes = "Langka" },
		{ room = "T", at = { 12, 29 }, classes = "Antik" },
		{ room = "R2", at = { 13, 27.6 }, classes = "Langka" },
		{ room = "L3", at = { 14, 36 }, classes = "Langka,Antik" },
		{ room = "B", at = { 8, 15 }, classes = "Antik,Langka" },
		{ room = "W3", at = { 17, 18 }, classes = "Langka,Antik" },
		{ room = "A3", at = { 5, 6.5 }, classes = "Antik,Rongsok" },
		{ room = "K2", at = { 6, 22.4 }, classes = "Rongsok" },
	},
	pusaka = {
		{ room = "L3", at = { 1.6, 32 }, y = 2.72, face = "E", surface = "meja" },
		{ room = "T", at = { 11, 25.2 }, y = 3.22, face = "S", surface = "etalase" },
	},
	points = {
		Arrive = { at = { 14, 50 }, face = "N" },
		GhostHome = { at = { 9.6, 9.8 }, face = "N" },
		Cage = { at = { 4, 4 }, level = 2, face = "S" },
	},
	cageRoom = "S2",
	ghostHome = "A3",
	loadout = { Rongsok = 10, Antik = 5, Langka = 2 },
	hidesActive = { 5, 7 },
	locked = { 1, 2 },
	roofs = { { rect = { 0, 0, 20, 40 }, flat = true } },
	exteriorBuild = function(parent: Instance, origin: Vector3)
		Exterior.build(parent, origin, {
			yard = { -1, -6, 21, 41 },
			fenceZ = 41,
			gate = { 0, 20 },
			street = { -50, 43, 70, 67 },
			lamps = { { -12, 42, 0 }, { 30, 42, 0, 0.5 }, { 60, 42, 0 } },
			trees = {},
		})
		local truck = Truck.build(CF(origin + V(8, 0, 57)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp" })
		truck.Parent = parent
	end,
}

-------------------------------------------------------------------------------------------
-- 4. Loji Kebon Jati: a big colonial house, two floors and a cellar. Juragan Tanah always
--    sleeps by the Pusaka keris in the cellar; with him Nyonya di Cermin or Si Hitam.
--    The origin sits 10 studs underground so the cellar is level 1.
-------------------------------------------------------------------------------------------
HouseData.Loji = {
	id = "Loji",
	origin = V(1200, -10, 0),
	height = 10,
	wall = "Putih",
	exterior = "Putih",
	pusakaFixed = "Keris",
	rooms = {
		-- cellar
		{ id = "BS", name = "Ruang Bawah", rect = { 0, 0, 30, 24 }, floor = "Semen", wall = "Bata" },
		{ id = "Tb", name = "Tangga Bawah", rect = { 30, 0, 36, 24 }, floor = "Semen", wall = "Bata", noCeiling = true, lamp = false },
		-- ground floor
		{ id = "Tb2", name = "Tangga Bawah", level = 2, rect = { 30, 0, 36, 24 }, floor = "Kayu", wall = "Krem", floorRects = { { 30, 0, 36, 6 } } },
		{ id = "DP", name = "Dapur", level = 2, rect = { 14, 0, 30, 14 }, floor = "Semen", wall = "Kuning" },
		{ id = "KB", name = "Kamar Bawah", level = 2, rect = { 0, 0, 14, 14 }, floor = "Ubin", wall = "Kusam" },
		{ id = "LG", name = "Lorong Tengah", level = 2, rect = { 0, 14, 30, 24 }, floor = "Teraso", wall = "Krem" },
		{ id = "RT", name = "Ruang Tamu", level = 2, rect = { 0, 24, 21, 40 }, floor = "Teraso", wall = "Putih" },
		{ id = "RM", name = "Ruang Makan", level = 2, rect = { 21, 24, 42, 40 }, floor = "Teraso", wall = "Hijau" },
		{ id = "Tn", name = "Tangga", level = 2, rect = { 36, 0, 42, 24 }, floor = "Kayu", wall = "Kayu", noCeiling = true, lamp = false },
		-- upper floor
		{ id = "Tn3", name = "Tangga", level = 3, rect = { 36, 0, 42, 24 }, floor = "Kayu", wall = "Kayu", floorRects = { { 36, 0, 42, 6 } } },
		{ id = "LA", name = "Lorong Atas", level = 3, rect = { 0, 0, 36, 8 }, floor = "Kayu", wall = "Krem" },
		{ id = "KU", name = "Kamar Utama", level = 3, rect = { 0, 8, 18, 24 }, floor = "Kayu", wall = "Merah" },
		{ id = "KT", name = "Kamar Tamu", level = 3, rect = { 18, 8, 36, 24 }, floor = "Kayu", wall = "Biru" },
		{ id = "KC", name = "Kamar Rias", level = 3, rect = { 0, 24, 18, 40 }, floor = "Kayu", wall = "Putih" },
		{ id = "BK", name = "Ruang Baca", level = 3, rect = { 18, 24, 42, 40 }, floor = "Kayu", wall = "Hijau" },
	},
	stairs = {
		{ level = 1, rect = { 30, 6, 36, 20 }, dir = "N" },
		{ level = 2, rect = { 36, 6, 42, 20 }, dir = "N" },
	},
	doors = {
		{ a = "BS", b = "Tb", at = 22, arch = true },
		{ a = "Tb2", b = "DP", at = 3, arch = true },
		{ a = "KB", b = "LG", at = 7, cage = true },
		{ a = "DP", b = "LG", at = 22 },
		{ a = "DP", b = "out", side = "N", at = 16 },
		{ a = "LG", b = "RT", at = 10 },
		{ a = "LG", b = "RM", at = 26, lockable = true },
		{ a = "RT", b = "RM", at = 32 },
		{ a = "RT", b = "out", side = "S", main = true, width = 4.5, color = Color3.fromRGB(70, 50, 30) },
		{ a = "RM", b = "out", side = "E", at = 32 },
		{ a = "Tn", b = "RM", at = 39, arch = true },
		{ a = "Tn3", b = "LA", at = 3, arch = true },
		{ a = "LA", b = "KU", at = 9, lockable = true },
		{ a = "LA", b = "KT", at = 27 },
		{ a = "KU", b = "KC", at = 9 },
		{ a = "KT", b = "BK", at = 27, lockable = true },
		{ a = "KC", b = "BK", at = 32 },
	},
	windows = {
		{ room = "RT", side = "S", at = 4, width = 4 },
		{ room = "RT", side = "W", at = 32 },
		{ room = "RM", side = "S", at = 32, width = 4 },
		{ room = "DP", side = "N", at = 25 },
		{ room = "KB", side = "W", at = 7, bars = true },
		{ room = "KU", side = "W", at = 16 },
		{ room = "KC", side = "W", at = 32 },
		{ room = "KC", side = "S", at = 9, width = 4 },
		{ room = "BK", side = "S", at = 30, width = 5 },
		{ room = "BK", side = "E", at = 32 },
		{ room = "LA", side = "N", at = 18 },
	},
	furniture = {
		-- cellar
		{ kind = "Meja", room = "BS", at = { 15, 2.4 }, face = "S", opts = { w = 4, d = 2, cloth = Color3.fromRGB(110, 20, 20), classes = "Rongsok" } },
		{ kind = "Lemari", room = "BS", at = { 28.75, 10 }, face = "W", opts = { color = Color3.fromRGB(80, 50, 30) } },
		{ kind = "Peti", room = "BS", at = { 3, 3 }, opts = { s = 3 } },
		{ kind = "Peti", room = "BS", at = { 3, 21 }, opts = { s = 3 } },
		{ kind = "Peti", room = "BS", at = { 9, 21.4 }, opts = { s = 2.4 } },
		{ kind = "Peti", room = "BS", at = { 25, 3 }, opts = { s = 3 } },
		{ kind = "Rak", room = "BS", at = { 0.95, 12 }, face = "E" },
		{ kind = "Gentong", room = "BS", at = { 21, 21 } },
		-- ground floor
		{ kind = "Kasur", room = "KB", at = { 4.05, 7 }, face = "E", opts = { blanket = Color3.fromRGB(90, 90, 90) } },
		{ kind = "Kursi", room = "KB", at = { 11, 4 }, face = "W" },
		{ kind = "MejaDapur", room = "DP", at = { 24, 1.35 }, face = "S" },
		{ kind = "Gentong", room = "DP", at = { 28, 12 } },
		{ kind = "Meja", room = "DP", at = { 20, 9 }, opts = { w = 4, d = 2.4, cloth = Color3.fromRGB(230, 226, 214) } },
		{ kind = "Rak", room = "DP", at = { 14.95, 8 }, face = "E" },
		{ kind = "Pajangan", room = "LG", at = { 0.95, 19 }, face = "E" },
		{ kind = "Lemari", room = "LG", at = { 17, 22.75 }, face = "N" },
		{ kind = "KursiRotan", room = "LG", at = { 27.6, 18 }, face = "W" },
		{ kind = "Sofa", room = "RT", at = { 1.6, 32 }, face = "E", opts = { color = Color3.fromRGB(70, 90, 70) } },
		{ kind = "Meja", room = "RT", at = { 8, 32 }, opts = { w = 3.6, d = 2.2, cloth = Color3.fromRGB(236, 230, 214) } },
		{ kind = "KursiRotan", room = "RT", at = { 13, 30 }, face = "W" },
		{ kind = "KursiRotan", room = "RT", at = { 13, 34 }, face = "W" },
		{ kind = "CerminBesar", room = "RT", at = { 16, 39.2 }, face = "N" },
		{ kind = "TVMati", room = "RT", at = { 19.6, 27 }, face = "W" },
		{ kind = "Gorden", room = "RT", at = { 4, 38.5 }, face = "N", opts = { width = 4 } },
		{ kind = "Bufet", room = "RT", at = { 16, 25.1 }, face = "S" },
		{ kind = "Karpet", room = "RT", at = { 8, 32 }, opts = { w = 8, d = 6, color = Color3.fromRGB(90, 30, 30) } },
		{ kind = "Meja", room = "RM", at = { 31, 32 }, opts = { w = 8, d = 4, cloth = Color3.fromRGB(240, 236, 226) } },
		{ kind = "Kursi", room = "RM", at = { 28, 29.2 }, face = "S" },
		{ kind = "Kursi", room = "RM", at = { 34, 29.2 }, face = "S" },
		{ kind = "Kursi", room = "RM", at = { 28, 34.8 }, face = "N" },
		{ kind = "Kursi", room = "RM", at = { 34, 34.8 }, face = "N" },
		{ kind = "Pajangan", room = "RM", at = { 41.05, 27 }, face = "W" },
		{ kind = "Bufet", room = "RM", at = { 31, 39.1 }, face = "N" },
		{ kind = "Lemari", room = "RM", at = { 23.5, 38.75 }, face = "N" },
		-- upper floor
		{ kind = "Rak", room = "LA", at = { 18, 0.95 }, face = "S" },
		{ kind = "Kasur", room = "KU", at = { 4.05, 16 }, face = "E", opts = { blanket = Color3.fromRGB(140, 30, 40) } },
		{ kind = "Lemari", room = "KU", at = { 16.75, 12 }, face = "W" },
		{ kind = "MejaRias", room = "KU", at = { 14, 23.2 }, face = "N" },
		{ kind = "Meja", room = "KU", at = { 4, 9.2 }, face = "S", opts = { w = 3, d = 1.8 } },
		{ kind = "Kasur", room = "KT", at = { 31.95, 16 }, face = "W", opts = { blanket = Color3.fromRGB(50, 70, 120) } },
		{ kind = "Lemari", room = "KT", at = { 20.2, 22.75 }, face = "N" },
		{ kind = "Meja", room = "KT", at = { 30, 9.2 }, face = "S" },
		{ kind = "CerminBesar", room = "KC", at = { 0.8, 29 }, face = "E" },
		{ kind = "CerminBesar", room = "KC", at = { 0.8, 35 }, face = "E" },
		{ kind = "CerminBesar", room = "KC", at = { 17.2, 28 }, face = "W" },
		{ kind = "MejaRias", room = "KC", at = { 14, 39.2 }, face = "N" },
		{ kind = "Lemari", room = "KC", at = { 6, 25.25 }, face = "S" },
		{ kind = "Gorden", room = "KC", at = { 9, 38.5 }, face = "N", opts = { width = 4 } },
		{ kind = "Rak", room = "BK", at = { 41.05, 28 }, face = "W" },
		{ kind = "Rak", room = "BK", at = { 24, 39.05 }, face = "N" },
		{ kind = "Rak", room = "BK", at = { 36, 39.05 }, face = "N" },
		{ kind = "Meja", room = "BK", at = { 30, 32 }, opts = { w = 4, d = 2.4 } },
		{ kind = "Kursi", room = "BK", at = { 30, 34.4 }, face = "N" },
		{ kind = "Pajangan", room = "BK", at = { 18.95, 36 }, face = "E" },
	},
	wallItems = {
		{ kind = "Foto", room = "LG", side = "N", at = 6, y = 5.6 },
		{ kind = "Foto", room = "LG", side = "N", at = 26, y = 5.6, opts = { w = 2.4, h = 3, frame = Color3.fromRGB(170, 130, 50) } },
		{ kind = "JamDinding", room = "LG", side = "S", at = 20, y = 6.2 },
		{ kind = "Kalender", room = "DP", side = "W", at = 4, y = 5 },
		{ kind = "Sekering", room = "DP", side = "E", at = 10, y = 5 },
		{ kind = "Foto", room = "RT", side = "N", at = 4, y = 6 },
		{ kind = "JamDinding", room = "RM", side = "N", at = 33, y = 6.4 },
		{ kind = "Foto", room = "KU", side = "W", at = 11, y = 6, opts = { w = 2, h = 2.6 } },
		{ kind = "Foto", room = "LA", side = "S", at = 6, y = 5.6 },
		{ kind = "Kalender", room = "LA", side = "S", at = 30, y = 5 },
		{ kind = "Foto", room = "BK", side = "N", at = 36, y = 6 },
		{ kind = "Foto", room = "BS", side = "N", at = 15, y = 6, opts = { w = 2.4, h = 3, frame = Color3.fromRGB(150, 120, 60) } },
	},
	loot = {
		{ room = "BS", at = { 8, 12 }, classes = "Langka" },
		{ room = "BS", at = { 20, 12 }, classes = "Langka,Antik" },
		{ room = "BS", at = { 25, 20 }, classes = "Langka" },
		{ room = "RT", at = { 16, 30 }, classes = "Langka" },
		{ room = "RM", at = { 38, 36 }, classes = "Langka,Antik" },
		{ room = "KU", at = { 9, 18 }, classes = "Antik" },
		{ room = "KT", at = { 26, 16 }, classes = "Langka" },
		{ room = "BK", at = { 25, 32 }, classes = "Antik,Langka" },
		{ room = "LA", at = { 30, 4 }, classes = "Rongsok" },
		{ room = "LG", at = { 5, 18 }, classes = "Antik" },
		{ room = "KC", at = { 9, 30 }, classes = "Antik,Rongsok" },
	},
	pusaka = {
		{ room = "BS", at = { 15, 2.4 }, y = 2.72, face = "S", surface = "altar" },
	},
	points = {
		Arrive = { at = { 15, 61 }, level = 2, face = "N" },
		GhostHome = { at = { 15, 19 }, level = 2, face = "S" },
		HomeCermin = { at = { 9, 32 }, level = 3, face = "W" },
		Cage = { at = { 8, 9 }, level = 2, face = "N" },
	},
	cageRoom = "KB",
	ghostHome = "LG",
	loadout = { Rongsok = 12, Antik = 6, Langka = 3 },
	hidesActive = { 6, 9 },
	locked = { 1, 2 },
	roofs = { { rect = { 0, 0, 42, 40 }, rise = 7 } },
	exteriorBuild = function(parent: Instance, origin: Vector3)
		local ground = V(origin.X, 0, origin.Z)
		Exterior.build(parent, ground, {
			yard = { -8, -10, 50, 52 },
			ground = { { -8, -10, 0, 52 }, { 42, -10, 50, 52 }, { 0, -10, 42, 0 }, { 0, 40, 42, 52 } },
			fenceZ = 52,
			gate = { 6, 14 },
			path = { 8.5, 40, 11.5, 52 },
			porch = { 0, 40, 42, 45 },
			street = { -60, 54, 110, 78 },
			lamps = { { -20, 53, 0 }, { 30, 53, 0, 0.5 }, { 80, 53, 0 } },
			trees = { { -4, 46, 1 }, { 46, 47, 1.1 }, { -4, 0, 0.9 }, { 46, -4, 1 } },
		})
		local truck = Truck.build(CF(ground + V(10, 0, 66)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp" })
		truck.Parent = parent
	end,
}

-------------------------------------------------------------------------------------------
-- 5. Rusun Blok C: a four-floor walk-up, six flats (three locked at random each night),
--    a stair core of two flights per floor turning at a landing at the back, a corridor
--    along the front of every floor, the store room on the roof floor. Any two Penunggu.
--    The pick-up waits down on the street, so every trip is long.
-------------------------------------------------------------------------------------------
do
	local rooms, doors, windows, furniture, wallItems, loot, stairs, landings = {}, {}, {}, {}, {}, {}, {}, {}
	local H = 10
	local function add(t, v)
		table.insert(t, v)
	end
	for level = 1, 4 do
		local core = { id = "S" .. level, name = "Tangga", level = level, rect = { 15, 0, 27, 24 }, floor = "Semen", wall = "Kusam", lamp = level == 1 }
		if level > 1 then
			core.floorRects = { { 15, 22, 27, 24 } }
		end
		if level < 4 then
			core.noCeiling = true
			-- up to the landing at the back, then back toward the front
			add(stairs, { level = level, rect = { 15, 8, 21, 22 }, dir = "N", rise = H / 2 })
			add(stairs, { level = level, rect = { 21, 8, 27, 22 }, dir = "S", y0 = H / 2, rise = H / 2 })
			add(landings, { level = level, rect = { 15, 0, 27, 8 }, y = H / 2 })
		end
		add(rooms, core)
		add(rooms, { id = "C" .. level, name = if level == 1 then "Lobi" else "Selasar " .. level, level = level, rect = { 0, 24, 36, 30 }, floor = "Teraso", wall = "Krem" })
		add(doors, { a = "C" .. level, b = "S" .. level, at = 21, arch = true })
		add(windows, { room = "C" .. level, side = "S", at = 8, width = 5 })
		add(windows, { room = "C" .. level, side = "S", at = 28, width = 5 })
		add(wallItems, { kind = "Foto", room = "C" .. level, side = "N", at = 3, y = 5.4 })
		add(wallItems, { kind = "Kalender", room = "C" .. level, side = "N", at = 33, y = 5 })
		if level <= 3 then
			-- two flats per floor, each a front room and a bedroom
			for _, side in { "W", "E" } do
				local x0, x1 = if side == "W" then 0 else 27, if side == "W" then 15 else 36
				local cx = (x0 + x1) / 2
				local id = level .. side
				local wall = ({ "Biru", "Hijau", "Kuning", "Merah", "Krem", "Putih" })[(level - 1) * 2 + (if side == "W" then 1 else 2)]
				add(rooms, { id = id, name = "Unit " .. level .. side, level = level, rect = { x0, 12, x1, 24 }, floor = "Ubin", wall = wall })
				add(rooms, { id = id .. "k", name = "Kamar " .. level .. side, level = level, rect = { x0, 0, x1, 12 }, floor = "Ubin", wall = wall })
				add(doors, { a = id, b = "C" .. level, at = cx, lockable = true, number = level .. (if side == "W" then "01" else "02") })
				add(doors, { a = id .. "k", b = id, at = cx })
				add(windows, { room = id .. "k", side = "N", at = cx })
				add(windows, { room = id .. "k", side = if side == "W" then "W" else "E", at = 6 })
				-- furniture
				local face = if side == "W" then "E" else "W"
				-- the narrow east flats get the bed along the wall so the room stays open
				local bedAt = if side == "W" then { x0 + 4.05, 6 } else { x1 - 2.45, 6 }
				local bedFace = if side == "W" then "E" else "N"
				add(furniture, { kind = "Kasur", room = id .. "k", at = bedAt, face = bedFace, opts = { blanket = if side == "W" then Color3.fromRGB(110, 50, 60) else Color3.fromRGB(60, 80, 120) } })
				add(furniture, { kind = "Lemari", room = id .. "k", at = { if side == "W" then x1 - 1.45 else x0 + 1.45, 3 }, face = if side == "W" then "W" else "E" })
				if side == "W" then
					-- the east flats are too narrow for a table between the doors
					add(furniture, { kind = "Meja", room = id, at = { cx, 16.2 }, opts = { w = 3, d = 2, cloth = Color3.fromRGB(230, 226, 214) } })
				end
				add(furniture, { kind = if side == "W" then "Sofa" else "KursiRotan", room = id, at = { if side == "W" then x0 + 1.6 else x1 - 1.4, 18 }, face = face })
				add(furniture, { kind = "TVMati", room = id, at = { if side == "W" then x1 - 1.6 else x0 + 1.6, 15 }, face = if side == "W" then "W" else "E" })
				add(furniture, { kind = "Kardus", room = id, at = { if side == "W" then x0 + 1.4 else x1 - 1.4, 13.4 }, opts = { s = 1.6 } })
				if (level + (if side == "W" then 0 else 1)) % 2 == 0 then
					add(furniture, { kind = "MejaRias", room = id .. "k", at = { cx, 1.05 }, face = "S" })
				else
					add(furniture, { kind = "Tingkap", room = id .. "k", at = { cx, 9 }, y = H - 1.05 })
				end
				add(wallItems, { kind = "Foto", room = id, side = "N", at = if side == "W" then x0 + 3 else x1 - 3, y = 5.4 })
				add(loot, { room = id, at = { cx + (if side == "W" then 3 else -2), 21 }, classes = "Langka,Antik" })
				add(loot, { room = id .. "k", at = { if side == "W" then cx + 4 else cx - 2.5, 10.4 }, classes = "Antik,Rongsok" })
			end
		end
	end
	-- the roof floor: drying room and the store room where the caught are held
	add(rooms, { id = "J4", name = "Jemuran", level = 4, rect = { 0, 0, 15, 24 }, floor = "Semen", wall = "Kusam" })
	add(rooms, { id = "G4", name = "Gudang Atap", level = 4, rect = { 27, 0, 36, 24 }, floor = "Semen", wall = "Kusam" })
	add(doors, { a = "J4", b = "C4", at = 7.5 })
	add(doors, { a = "G4", b = "C4", at = 31.5, cage = true })
	add(windows, { room = "J4", side = "N", at = 7.5, width = 4 })
	add(windows, { room = "G4", side = "E", at = 12, bars = true })
	add(furniture, { kind = "Gentong", room = "J4", at = { 3, 3 } })
	add(furniture, { kind = "Gentong", room = "J4", at = { 6, 3 } })
	add(furniture, { kind = "Rak", room = "J4", at = { 14.05, 12 }, face = "W" })
	add(furniture, { kind = "Kardus", room = "J4", at = { 2, 20 }, opts = { s = 2.2 } })
	add(furniture, { kind = "Tingkap", room = "J4", at = { 7.5, 12 }, y = H - 1.05 })
	add(furniture, { kind = "Kardus", room = "G4", at = { 34, 2 }, opts = { s = 2.2 } })
	add(furniture, { kind = "Peti", room = "G4", at = { 34, 6 }, opts = { s = 2.4 } })
	add(furniture, { kind = "Kursi", room = "G4", at = { 31.5, 12 }, face = "S" })
	add(furniture, { kind = "Lemari", room = "C1", at = { 1.45, 27 }, face = "E" })
	add(furniture, { kind = "Lemari", room = "C3", at = { 34.55, 27 }, face = "W" })
	add(furniture, { kind = "Gorden", room = "C2", at = { 28, 28.5 }, face = "N", opts = { width = 5 } })
	add(wallItems, { kind = "Sekering", room = "C1", side = "N", at = 12, y = 5 })
	add(wallItems, { kind = "JamDinding", room = "C1", side = "N", at = 27, y = 6 })
	add(doors, { a = "C1", b = "out", side = "S", at = 18, main = true, width = 4.5, color = Color3.fromRGB(90, 90, 96) })
	add(loot, { room = "J4", at = { 8, 18 }, classes = "Langka,Antik" })
	add(loot, { room = "C2", at = { 5, 27 }, classes = "Rongsok" })
	add(loot, { room = "C3", at = { 10, 27 }, classes = "Rongsok,Antik" })

	HouseData.Rusun = {
		id = "Rusun",
		origin = V(1600, 0, 0),
		height = H,
		wall = "Krem",
		exterior = "Kusam",
		rooms = rooms,
		doors = doors,
		windows = windows,
		furniture = furniture,
		wallItems = wallItems,
		loot = loot,
		stairs = stairs,
		landings = landings,
		pusaka = {
			{ room = "3Wk", at = { 7.5, 9.5 }, y = 0, face = "N", surface = "lantai" },
			{ room = "2W", at = { 7.5, 16.2 }, y = 2.72, face = "S", surface = "meja" },
		},
		points = {
			Arrive = { at = { 24, 52 }, face = "N" },
			GhostHome = { at = { 10, 27 }, level = 2, face = "E" },
			HomeCermin = { at = { 7.5, 6 }, level = 3, face = "N" },
			Cage = { at = { 31.5, 8 }, level = 4, face = "S" },
		},
		cageRoom = "G4",
		ghostHome = "C2",
		loadout = { Rongsok = 14, Antik = 7, Langka = 3 },
		hidesActive = { 7, 11 },
		locked = { 3, 3 },
		roofs = { { rect = { 0, 0, 36, 30 }, flat = true } },
		exteriorBuild = function(parent: Instance, origin: Vector3)
			Exterior.build(parent, origin, {
				yard = { -6, -8, 42, 44 },
				fenceZ = 44,
				gate = { 14, 24 },
				path = { 16.5, 30, 19.5, 44 },
				street = { -60, 46, 100, 70 },
				lamps = { { -20, 45, 0 }, { 30, 45, 0, 0.5 }, { 80, 45, 0 } },
				trees = { { -3, 36, 0.9 }, { 39, 37, 1 } },
			})
			local truck = Truck.build(CF(origin + V(19, 0, 59)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp" })
			truck.Parent = parent
		end,
	}
end

-------------------------------------------------------------------------------------------
-- F. Gudang Lelang Sentosa at night (Malam Pelunasan, GDD 9): racks of goods from every
--    house in four hall sections whose lights go out in turn, Juragan Sentosa who moves
--    only in the dark, safes full of cash (Ending A) and the furnace in the cellar where
--    the kept haunted items are burnt (Ending B). The origin is 12 studs down: level 1 is
--    the cellar.
-------------------------------------------------------------------------------------------
do
	local furniture = {}
	for _, s in { { 0, 0 }, { 24, 0 }, { 0, 24 }, { 24, 24 } } do
		local x0, z0 = s[1], s[2]
		local room = if z0 == 0 then (if x0 == 0 then "A" else "B") else (if x0 == 0 then "C" else "D")
		for _, p in { { 6, 6 }, { 18, 6 }, { 6, 18 }, { 18, 18 } } do
			table.insert(furniture, { kind = "RakGudang", room = room, at = { x0 + p[1], z0 + p[2] }, face = "S", opts = { w = 8 } })
		end
	end
	local more = {
		{ kind = "Lemari", room = "A", at = { 1.45, 12 }, face = "E" },
		{ kind = "Lemari", room = "C", at = { 1.45, 40 }, face = "E" },
		{ kind = "Lemari", room = "D", at = { 36, 46.55 }, face = "N" },
		{ kind = "Lemari", room = "L", at = { 58.55, 29 }, face = "W" },
		{ kind = "Lemari", room = "TU", at = { 31.45, 15 }, face = "E" },
		{ kind = "BrankasBesar", room = "Ar", at = { 55.7, 1.6 }, face = "S" },
		{ kind = "BrankasBesar", room = "K", at = { 58.4, 12 }, face = "W" },
		{ kind = "BrankasBesar", room = "TU", at = { 56, 28.4 }, face = "N" },
		{ kind = "Meja", room = "K", at = { 50, 14.9 }, face = "N", opts = { w = 3.4, d = 1.6, color = Color3.fromRGB(80, 50, 30) } },
		{ kind = "Tungku", room = "TU", at = { 42, 3.5 }, face = "S" },
		{ kind = "Peti", room = "TU", at = { 33, 3 }, opts = { s = 3 } },
		{ kind = "Peti", room = "TU", at = { 33, 27 }, opts = { s = 2.6 } },
		{ kind = "Peti", room = "G", at = { 50, 45 }, opts = { s = 3 } },
		{ kind = "Peti", room = "G", at = { 58, 34 }, opts = { s = 2.4 } },
	}
	for _, f in more do
		table.insert(furniture, f)
	end

	HouseData.Gudang = {
		id = "Gudang",
		origin = V(0, -12, -800),
		height = 12,
		wall = "Kusam",
		exterior = "Kusam",
		rooms = {
			-- cellar
			{ id = "TU", name = "Ruang Tungku", rect = { 30, 0, 60, 30 }, floor = "Semen", wall = "Bata" },
			{ id = "T1", name = "Tangga", rect = { 60, 0, 66, 24 }, floor = "Semen", wall = "Bata", noCeiling = true, lamp = false },
			-- hall and office
			{ id = "A", name = "Bagian A", level = 2, rect = { 0, 0, 24, 24 }, floor = "Gudang", wall = "Kusam" },
			{ id = "B", name = "Bagian B", level = 2, rect = { 24, 0, 48, 24 }, floor = "Gudang", wall = "Kusam" },
			{ id = "C", name = "Bagian C", level = 2, rect = { 0, 24, 24, 48 }, floor = "Gudang", wall = "Kusam" },
			{ id = "D", name = "Bagian D", level = 2, rect = { 24, 24, 48, 48 }, floor = "Gudang", wall = "Kusam" },
			{ id = "S", name = "Sel", level = 2, rect = { 48, 0, 54, 8 }, floor = "Semen", wall = "Bata" },
			{ id = "Ar", name = "Arsip", level = 2, rect = { 54, 0, 60, 8 }, floor = "Kayu", wall = "Kayu" },
			{ id = "K", name = "Kantor Sentosa", level = 2, rect = { 48, 8, 60, 16 }, floor = "Karpet", wall = "Kayu" },
			{ id = "L", name = "Loker Kru", level = 2, rect = { 48, 16, 60, 32 }, floor = "Semen", wall = "Hijau" },
			{ id = "G", name = "Gerbang Bongkar", level = 2, rect = { 48, 32, 60, 48 }, floor = "Gudang", wall = "Kusam" },
			{ id = "T2", name = "Tangga", level = 2, rect = { 60, 0, 66, 24 }, floor = "Kayu", wall = "Kayu", floorRects = { { 60, 18, 66, 24 } } },
		},
		stairs = {
			{ level = 1, rect = { 60, 4, 66, 18 }, dir = "S" },
		},
		doors = {
			{ a = "A", b = "B", at = 12, width = 8, arch = true },
			{ a = "C", b = "D", at = 36, width = 8, arch = true },
			{ a = "A", b = "C", at = 12, width = 8, arch = true },
			{ a = "B", b = "D", at = 36, width = 8, arch = true },
			{ a = "K", b = "B", at = 12 },
			{ a = "L", b = "D", at = 28 },
			{ a = "G", b = "D", at = 40, width = 6, arch = true },
			{ a = "K", b = "L", at = 54 },
			{ a = "S", b = "K", at = 51, cage = true },
			{ a = "Ar", b = "K", at = 57, lockable = true },
			{ a = "L", b = "T2", at = 21, arch = true },
			{ a = "TU", b = "T1", at = 2.5, arch = true },
			{ a = "G", b = "out", side = "S", main = true, width = 6, color = Color3.fromRGB(110, 110, 104) },
			{ a = "C", b = "out", side = "W", at = 36 },
		},
		windows = {
			{ room = "A", side = "N", at = 12, sill = 8, top = 11 },
			{ room = "B", side = "N", at = 36, sill = 8, top = 11 },
			{ room = "C", side = "W", at = 30, sill = 8, top = 11 },
			{ room = "S", side = "N", at = 51, bars = true },
		},
		furniture = furniture,
		wallItems = {
			{ kind = "Saklar", room = "A", side = "N", at = 4, y = 5 },
			{ kind = "Saklar", room = "B", side = "N", at = 44, y = 5 },
			{ kind = "Saklar", room = "C", side = "S", at = 4, y = 5 },
			{ kind = "Saklar", room = "D", side = "S", at = 30, y = 5 },
			{ kind = "Foto", room = "K", side = "N", at = 51, y = 6, opts = { w = 2.4, h = 3, frame = Color3.fromRGB(212, 170, 70) } },
			{ kind = "Kalender", room = "K", side = "S", at = 57, y = 5 },
			{ kind = "JamDinding", room = "L", side = "N", at = 50, y = 6.5 },
		},
		-- spots in the locker room where the kept haunted items wait (Ending B)
		loot = {
			{ room = "L", at = { 52.5, 19.5 }, classes = "Simpan" },
			{ room = "L", at = { 56.5, 19.5 }, classes = "Simpan" },
			{ room = "L", at = { 52.5, 23.5 }, classes = "Simpan" },
			{ room = "L", at = { 55.2, 23.5 }, classes = "Simpan" },
			{ room = "L", at = { 52.5, 27.5 }, classes = "Simpan" },
			{ room = "L", at = { 56.5, 27.5 }, classes = "Simpan" },
			{ room = "L", at = { 54.5, 30.5 }, classes = "Simpan" },
			{ room = "L", at = { 50.5, 30.5 }, classes = "Simpan" },
		},
		pusaka = {},
		points = {
			Arrive = { at = { 58, 60 }, level = 2, face = "N" },
			GhostHome = { at = { 36, 36 }, level = 2, face = "N" },
			HomeSentosa = { at = { 54, 12 }, level = 2, face = "S" },
			Cage = { at = { 51, 4 }, level = 2, face = "S" },
		},
		cageRoom = "S",
		ghostHome = "D",
		loadout = { Rongsok = 12, Antik = 6, Langka = 0 },
		hidesActive = { 4, 5 },
		locked = { 0, 0 },
		roofs = { { rect = { 0, 0, 66, 48 }, flat = true } },
		exteriorBuild = function(parent: Instance, origin: Vector3)
			local ground = V(origin.X, 0, origin.Z)
			Exterior.build(parent, ground, {
				yard = { -8, -8, 70, 56 },
				ground = { { -8, -8, 30, 56 }, { 66, -8, 70, 56 }, { 30, -8, 66, 0 }, { 30, 30, 66, 56 } },
				fenceZ = 56,
				gate = { 48, 64 },
				street = { -40, 58, 110, 82 },
				lamps = { { 20, 57, 0, 0.8 }, { 70, 57, 0, 0.8 } },
				trees = {},
				neighbours = false,
			})
			local truck = Truck.build(CF(ground + V(54, 0, 70)) * CFrame.Angles(0, math.pi, 0), { name = "PickUp" })
			truck.Parent = parent
		end,
	}
end

return HouseData
