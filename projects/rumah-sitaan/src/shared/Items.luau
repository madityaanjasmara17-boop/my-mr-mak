-- Loot catalogue (GDD 5.2) and the part-built models for each item.
-- Values are in thousands of rupiah. `box` is the collision box (studs), the item's origin
-- is the bottom centre of that box. Part specs: s = shape (B block, C cylinder lying on X,
-- Y upright cylinder, S sphere, W wedge), size, pos (centre), c = colour, m = material,
-- r = rotation in degrees, t = transparency.

local Items = {}

export type ItemDef = {
	id: string,
	name: string,
	class: string,
	value: { number },
	box: { number },
	parts: { any },
	electronic: boolean?,
	note: string?,
}

Items.CLASSES = {
	Rongsok = { carry = "bag", wrath = 1, color = Color3.fromRGB(170, 160, 140), label = "Rongsok" },
	Antik = { carry = "hands", wrath = 3, fragile = true, color = Color3.fromRGB(110, 170, 210), label = "Antik" },
	Langka = { carry = "heavy", wrath = 6, color = Color3.fromRGB(200, 140, 80), label = "Langka" },
	Pusaka = { carry = "hands", wrath = 35, hunt = true, color = Color3.fromRGB(235, 190, 70), label = "Pusaka" },
}

local GOLD = { 212, 170, 70 }
local BRASS = { 181, 148, 72 }
local SILVER = { 196, 198, 204 }
local TEAK = { 112, 70, 38 }
local DARKWOOD = { 72, 44, 26 }
local CREAM = { 232, 224, 200 }
local BLACK = { 28, 26, 26 }

local list: { ItemDef } = {
	-- Rongsok: bag, 4 slots
	{
		id = "JamWeker", name = "Jam Weker", class = "Rongsok", value = { 10, 22 }, box = { 0.9, 1.05, 0.5 },
		parts = {
			{ s = "C", size = { 0.45, 0.8, 0.8 }, pos = { 0, 0.5, 0 }, c = { 170, 40, 36 }, r = { 0, 90, 0 } },
			{ s = "C", size = { 0.05, 0.62, 0.62 }, pos = { 0, 0.5, -0.24 }, c = CREAM, r = { 0, 90, 0 } },
			{ s = "S", size = { 0.28, 0.28, 0.28 }, pos = { -0.24, 0.95, 0 }, c = BRASS, m = "Metal" },
			{ s = "S", size = { 0.28, 0.28, 0.28 }, pos = { 0.24, 0.95, 0 }, c = BRASS, m = "Metal" },
			{ s = "B", size = { 0.6, 0.1, 0.1 }, pos = { 0, 0.06, 0 }, c = BRASS, m = "Metal" },
		},
	},
	{
		id = "SendokPerak", name = "Sendok Perak", class = "Rongsok", value = { 15, 30 }, box = { 1.1, 0.3, 0.55 },
		parts = {
			{ s = "B", size = { 1.1, 0.22, 0.55 }, pos = { 0, 0.11, 0 }, c = { 120, 30, 40 }, m = "Fabric" },
			{ s = "B", size = { 0.9, 0.06, 0.08 }, pos = { 0, 0.25, -0.12 }, c = SILVER, m = "Metal" },
			{ s = "B", size = { 0.9, 0.06, 0.08 }, pos = { 0, 0.25, 0 }, c = SILVER, m = "Metal" },
			{ s = "B", size = { 0.9, 0.06, 0.08 }, pos = { 0, 0.25, 0.12 }, c = SILVER, m = "Metal" },
		},
	},
	{
		id = "RadioTransistor", name = "Radio Transistor", class = "Rongsok", value = { 15, 28 }, box = { 1.4, 0.95, 0.45 },
		electronic = true,
		parts = {
			{ s = "B", size = { 1.4, 0.9, 0.45 }, pos = { 0, 0.45, 0 }, c = { 140, 96, 60 }, m = "Wood" },
			{ s = "B", size = { 0.7, 0.6, 0.05 }, pos = { -0.25, 0.45, -0.23 }, c = { 60, 56, 50 }, m = "Fabric" },
			{ s = "C", size = { 0.06, 0.3, 0.3 }, pos = { 0.42, 0.55, -0.24 }, c = CREAM, r = { 0, 90, 0 } },
			{ s = "B", size = { 0.05, 1.2, 0.05 }, pos = { 0.6, 1.4, 0.1 }, c = SILVER, m = "Metal", r = { 0, 0, -12 } },
		},
	},
	{
		id = "Kaset", name = "Tumpukan Kaset", class = "Rongsok", value = { 10, 18 }, box = { 0.75, 0.5, 0.5 },
		parts = {
			{ s = "B", size = { 0.7, 0.14, 0.45 }, pos = { 0, 0.07, 0 }, c = BLACK },
			{ s = "B", size = { 0.7, 0.14, 0.45 }, pos = { 0.02, 0.21, 0.01 }, c = { 200, 60, 50 }, r = { 0, 8, 0 } },
			{ s = "B", size = { 0.7, 0.14, 0.45 }, pos = { -0.02, 0.35, 0 }, c = { 60, 90, 160 }, r = { 0, -6, 0 } },
		},
	},
	{
		id = "AsbakKuningan", name = "Asbak Kuningan", class = "Rongsok", value = { 12, 24 }, box = { 0.9, 0.3, 0.9 },
		parts = {
			{ s = "Y", size = { 0.25, 0.9, 0.9 }, pos = { 0, 0.12, 0 }, c = BRASS, m = "Metal", r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.08, 0.6, 0.6 }, pos = { 0, 0.26, 0 }, c = { 120, 96, 50 }, m = "Metal", r = { 0, 0, 90 } },
		},
	},
	{
		id = "PialaKecil", name = "Piala Kecil", class = "Rongsok", value = { 14, 26 }, box = { 0.6, 1.2, 0.6 },
		parts = {
			{ s = "B", size = { 0.55, 0.25, 0.55 }, pos = { 0, 0.12, 0 }, c = DARKWOOD, m = "Wood" },
			{ s = "Y", size = { 0.5, 0.12, 0.12 }, pos = { 0, 0.5, 0 }, c = GOLD, m = "Metal", r = { 0, 0, 90 } },
			{ s = "S", size = { 0.5, 0.45, 0.5 }, pos = { 0, 0.92, 0 }, c = GOLD, m = "Metal" },
		},
	},
	{
		id = "DompetKulit", name = "Dompet Kulit", class = "Rongsok", value = { 10, 20 }, box = { 0.7, 0.15, 0.45 },
		parts = {
			{ s = "B", size = { 0.7, 0.12, 0.45 }, pos = { 0, 0.06, 0 }, c = { 90, 52, 30 }, m = "Leather" },
			{ s = "B", size = { 0.1, 0.13, 0.46 }, pos = { 0.2, 0.065, 0 }, c = { 70, 40, 22 }, m = "Leather" },
		},
	},
	{
		id = "JamTangan", name = "Jam Tangan Tua", class = "Rongsok", value = { 18, 30 }, box = { 0.5, 0.15, 0.5 },
		parts = {
			{ s = "Y", size = { 0.1, 0.42, 0.42 }, pos = { 0, 0.07, 0 }, c = SILVER, m = "Metal", r = { 0, 0, 90 } },
			{ s = "B", size = { 0.16, 0.05, 0.9 }, pos = { 0, 0.03, 0 }, c = { 60, 40, 30 }, m = "Leather" },
		},
	},

	-- Antik: two hands, fragile, no running
	{
		id = "PiringKeramik", name = "Piring Keramik", class = "Antik", value = { 40, 60 }, box = { 1.5, 0.3, 1.5 },
		parts = {
			{ s = "Y", size = { 0.16, 1.5, 1.5 }, pos = { 0, 0.08, 0 }, c = { 236, 238, 240 }, m = "Glass", r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.17, 1.1, 1.1 }, pos = { 0, 0.09, 0 }, c = { 60, 90, 170 }, r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.18, 0.7, 0.7 }, pos = { 0, 0.1, 0 }, c = { 236, 238, 240 }, r = { 0, 0, 90 } },
		},
	},
	{
		id = "Gramofon", name = "Gramofon", class = "Antik", value = { 60, 90 }, box = { 1.6, 2.0, 1.6 },
		parts = {
			{ s = "B", size = { 1.5, 0.6, 1.5 }, pos = { 0, 0.3, 0 }, c = TEAK, m = "Wood" },
			{ s = "Y", size = { 0.05, 1.2, 1.2 }, pos = { 0, 0.63, 0 }, c = BLACK, r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.9, 0.18, 0.18 }, pos = { 0.45, 1.0, 0.3 }, c = BRASS, m = "Metal", r = { 0, 0, 0 } },
			{ s = "Y", size = { 0.5, 0.6, 0.6 }, pos = { 0.45, 1.55, -0.1 }, c = BRASS, m = "Metal", r = { 0, 90, 60 } },
			{ s = "Y", size = { 0.25, 1.1, 1.1 }, pos = { 0.45, 1.75, -0.35 }, c = GOLD, m = "Metal", r = { 0, 90, 60 } },
		},
	},
	{
		id = "Lukisan", name = "Lukisan Pemandangan", class = "Antik", value = { 50, 80 }, box = { 2.4, 1.8, 0.25 },
		parts = {
			{ s = "B", size = { 2.4, 1.8, 0.2 }, pos = { 0, 0.9, 0 }, c = GOLD, m = "Wood" },
			{ s = "B", size = { 2.1, 1.5, 0.22 }, pos = { 0, 0.9, 0 }, c = { 70, 110, 80 } },
			{ s = "B", size = { 2.1, 0.6, 0.23 }, pos = { 0, 1.35, 0 }, c = { 150, 170, 200 } },
			{ s = "W", size = { 0.24, 0.6, 1.0 }, pos = { -0.3, 0.95, 0 }, c = { 60, 80, 60 }, r = { 0, 90, 0 } },
		},
	},
	{
		id = "LampuGantung", name = "Lampu Gantung Kristal", class = "Antik", value = { 55, 85 }, box = { 1.6, 1.8, 1.6 },
		parts = {
			{ s = "Y", size = { 0.1, 1.5, 1.5 }, pos = { 0, 0.5, 0 }, c = BRASS, m = "Metal", r = { 0, 0, 90 } },
			{ s = "Y", size = { 1.6, 0.12, 0.12 }, pos = { 0, 1.0, 0 }, c = BRASS, m = "Metal", r = { 0, 0, 90 } },
			{ s = "S", size = { 0.5, 0.7, 0.5 }, pos = { 0, 0.3, 0 }, c = { 230, 240, 250 }, m = "Glass", t = 0.3 },
			{ s = "S", size = { 0.25, 0.4, 0.25 }, pos = { 0.6, 0.25, 0 }, c = { 230, 240, 250 }, m = "Glass", t = 0.3 },
			{ s = "S", size = { 0.25, 0.4, 0.25 }, pos = { -0.6, 0.25, 0 }, c = { 230, 240, 250 }, m = "Glass", t = 0.3 },
			{ s = "S", size = { 0.25, 0.4, 0.25 }, pos = { 0, 0.25, 0.6 }, c = { 230, 240, 250 }, m = "Glass", t = 0.3 },
			{ s = "S", size = { 0.25, 0.4, 0.25 }, pos = { 0, 0.25, -0.6 }, c = { 230, 240, 250 }, m = "Glass", t = 0.3 },
		},
	},
	{
		id = "VasBunga", name = "Vas Bunga Cina", class = "Antik", value = { 45, 70 }, box = { 0.9, 1.6, 0.9 },
		parts = {
			{ s = "S", size = { 0.9, 1.1, 0.9 }, pos = { 0, 0.55, 0 }, c = { 236, 238, 240 }, m = "Glass" },
			{ s = "Y", size = { 0.5, 0.45, 0.45 }, pos = { 0, 1.3, 0 }, c = { 236, 238, 240 }, m = "Glass", r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.2, 0.92, 0.92 }, pos = { 0, 0.6, 0 }, c = { 50, 80, 160 }, r = { 0, 0, 90 } },
		},
	},
	{
		id = "TekoKeramik", name = "Teko Keramik", class = "Antik", value = { 40, 60 }, box = { 1.2, 0.9, 0.8 },
		parts = {
			{ s = "S", size = { 0.8, 0.7, 0.8 }, pos = { 0, 0.38, 0 }, c = { 220, 210, 190 }, m = "Glass" },
			{ s = "Y", size = { 0.5, 0.12, 0.12 }, pos = { 0.45, 0.45, 0 }, c = { 220, 210, 190 }, r = { 0, 0, -50 } },
			{ s = "S", size = { 0.2, 0.15, 0.2 }, pos = { 0, 0.78, 0 }, c = { 150, 60, 50 } },
		},
	},
	{
		id = "JamDinding", name = "Jam Dinding Bandul", class = "Antik", value = { 60, 90 }, box = { 1.2, 2.6, 0.5 },
		parts = {
			{ s = "B", size = { 1.2, 2.6, 0.45 }, pos = { 0, 1.3, 0 }, c = DARKWOOD, m = "Wood" },
			{ s = "C", size = { 0.05, 0.8, 0.8 }, pos = { 0, 2.0, -0.23 }, c = CREAM, r = { 0, 90, 0 } },
			{ s = "B", size = { 0.7, 1.0, 0.05 }, pos = { 0, 0.85, -0.23 }, c = { 200, 220, 230 }, m = "Glass", t = 0.5 },
			{ s = "Y", size = { 0.05, 0.3, 0.3 }, pos = { 0, 0.6, -0.2 }, c = GOLD, m = "Metal", r = { 90, 0, 0 } },
		},
	},

	-- Langka: two players (solo: drag slowly)
	{
		id = "LemariJati", name = "Lemari Jati Ukir", class = "Langka", value = { 140, 200 }, box = { 3, 4.2, 1.6 },
		parts = {
			{ s = "B", size = { 3, 4.2, 1.6 }, pos = { 0, 2.1, 0 }, c = TEAK, m = "Wood" },
			{ s = "B", size = { 1.35, 3.4, 0.1 }, pos = { -0.72, 2.2, -0.8 }, c = { 132, 86, 48 }, m = "WoodPlanks" },
			{ s = "B", size = { 1.35, 3.4, 0.1 }, pos = { 0.72, 2.2, -0.8 }, c = { 132, 86, 48 }, m = "WoodPlanks" },
			{ s = "B", size = { 3.2, 0.3, 1.8 }, pos = { 0, 4.25, 0 }, c = DARKWOOD, m = "Wood" },
			{ s = "S", size = { 0.15, 0.15, 0.15 }, pos = { -0.12, 2.2, -0.88 }, c = BRASS, m = "Metal" },
			{ s = "S", size = { 0.15, 0.15, 0.15 }, pos = { 0.12, 2.2, -0.88 }, c = BRASS, m = "Metal" },
		},
	},
	{
		id = "MesinJahit", name = "Mesin Jahit Tua", class = "Langka", value = { 110, 170 }, box = { 2.6, 3.0, 1.4 },
		parts = {
			{ s = "B", size = { 2.6, 0.15, 1.4 }, pos = { 0, 2.3, 0 }, c = TEAK, m = "Wood" },
			{ s = "B", size = { 0.12, 2.2, 1.2 }, pos = { -1.1, 1.15, 0 }, c = BLACK, m = "Metal" },
			{ s = "B", size = { 0.12, 2.2, 1.2 }, pos = { 1.1, 1.15, 0 }, c = BLACK, m = "Metal" },
			{ s = "B", size = { 2.2, 0.1, 0.9 }, pos = { 0, 0.3, 0 }, c = BLACK, m = "Metal" },
			{ s = "B", size = { 1.4, 0.5, 0.4 }, pos = { 0, 2.6, 0 }, c = BLACK, m = "Metal" },
			{ s = "B", size = { 0.35, 0.7, 0.4 }, pos = { 0.55, 2.95, 0 }, c = BLACK, m = "Metal" },
			{ s = "B", size = { 1.2, 0.3, 0.35 }, pos = { 0, 3.15, 0 }, c = BLACK, m = "Metal" },
			{ s = "C", size = { 0.1, 0.7, 0.7 }, pos = { 0.85, 2.85, 0 }, c = SILVER, m = "Metal" },
			{ s = "B", size = { 0.6, 0.06, 0.05 }, pos = { -0.1, 2.85, -0.21 }, c = GOLD },
		},
	},
	{
		id = "GuciBesar", name = "Guci Besar", class = "Langka", value = { 120, 180 }, box = { 1.9, 2.8, 1.9 },
		parts = {
			{ s = "S", size = { 1.9, 2.2, 1.9 }, pos = { 0, 1.2, 0 }, c = { 120, 60, 40 }, m = "Slate" },
			{ s = "Y", size = { 0.6, 1.0, 1.0 }, pos = { 0, 2.45, 0 }, c = { 120, 60, 40 }, m = "Slate", r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.3, 1.95, 1.95 }, pos = { 0, 1.4, 0 }, c = { 200, 160, 70 }, r = { 0, 0, 90 } },
		},
	},
	{
		id = "SepedaOnthel", name = "Sepeda Onthel", class = "Langka", value = { 100, 160 }, box = { 4.4, 3.0, 0.7 },
		parts = {
			{ s = "C", size = { 0.12, 2.2, 2.2 }, pos = { -1.3, 1.1, 0 }, c = BLACK, m = "Rubber", r = { 0, 90, 0 } },
			{ s = "C", size = { 0.12, 2.2, 2.2 }, pos = { 1.3, 1.1, 0 }, c = BLACK, m = "Rubber", r = { 0, 90, 0 } },
			{ s = "B", size = { 2.6, 0.12, 0.12 }, pos = { 0, 1.5, 0 }, c = { 40, 50, 40 }, m = "Metal", r = { 0, 0, 10 } },
			{ s = "B", size = { 0.12, 1.4, 0.12 }, pos = { -0.4, 1.7, 0 }, c = { 40, 50, 40 }, m = "Metal", r = { 0, 0, -15 } },
			{ s = "B", size = { 0.12, 1.4, 0.12 }, pos = { 1.1, 1.9, 0 }, c = { 40, 50, 40 }, m = "Metal" },
			{ s = "B", size = { 0.7, 0.18, 0.35 }, pos = { -0.55, 2.45, 0 }, c = { 60, 40, 30 }, m = "Leather" },
			{ s = "B", size = { 0.12, 0.12, 0.9 }, pos = { 1.1, 2.6, 0 }, c = SILVER, m = "Metal" },
		},
	},
	{
		id = "TVTabung", name = "TV Tabung", class = "Langka", value = { 100, 150 }, box = { 2.2, 1.9, 1.8 },
		electronic = true,
		parts = {
			{ s = "B", size = { 2.2, 1.8, 1.8 }, pos = { 0, 0.9, 0 }, c = { 90, 66, 44 }, m = "Wood" },
			{ s = "B", size = { 1.5, 1.2, 0.05 }, pos = { -0.25, 0.95, -0.9 }, c = { 30, 36, 34 }, m = "Glass" },
			{ s = "C", size = { 0.06, 0.2, 0.2 }, pos = { 0.8, 1.3, -0.9 }, c = SILVER, r = { 0, 90, 0 } },
			{ s = "C", size = { 0.06, 0.2, 0.2 }, pos = { 0.8, 0.9, -0.9 }, c = SILVER, r = { 0, 90, 0 } },
			{ s = "B", size = { 0.05, 1.0, 0.05 }, pos = { -0.3, 2.2, 0.2 }, c = SILVER, m = "Metal", r = { 0, 0, 25 } },
			{ s = "B", size = { 0.05, 1.0, 0.05 }, pos = { 0.3, 2.2, 0.2 }, c = SILVER, m = "Metal", r = { 0, 0, -25 } },
		},
	},

	-- Pusaka: two hands, one per house, always guarded by visible signs, starts a hunt
	{
		id = "KotakPerhiasan", name = "Kotak Perhiasan", class = "Pusaka", value = { 300, 420 }, box = { 1.2, 0.8, 0.8 },
		parts = {
			{ s = "B", size = { 1.2, 0.55, 0.8 }, pos = { 0, 0.28, 0 }, c = { 100, 20, 30 }, m = "Fabric" },
			{ s = "B", size = { 1.24, 0.22, 0.84 }, pos = { 0, 0.66, 0 }, c = { 120, 26, 36 }, m = "Fabric" },
			{ s = "B", size = { 1.26, 0.06, 0.86 }, pos = { 0, 0.56, 0 }, c = GOLD, m = "Metal" },
			{ s = "B", size = { 0.18, 0.18, 0.05 }, pos = { 0, 0.5, -0.42 }, c = GOLD, m = "Metal" },
		},
	},
	{
		id = "Keris", name = "Keris Pusaka", class = "Pusaka", value = { 350, 500 }, box = { 0.5, 2.2, 0.5 },
		parts = {
			{ s = "B", size = { 0.5, 0.15, 0.5 }, pos = { 0, 0.07, 0 }, c = DARKWOOD, m = "Wood" },
			{ s = "B", size = { 0.18, 1.4, 0.12 }, pos = { 0, 0.85, 0 }, c = { 96, 60, 30 }, m = "Wood" },
			{ s = "W", size = { 0.12, 0.25, 0.45 }, pos = { 0, 1.62, 0 }, c = { 96, 60, 30 }, m = "Wood", r = { 0, 90, 0 } },
			{ s = "B", size = { 0.14, 0.45, 0.14 }, pos = { 0, 1.95, 0 }, c = GOLD, m = "Metal", r = { 0, 0, 12 } },
		},
	},
	{
		id = "FotoKeluarga", name = "Foto Keluarga Berbingkai Emas", class = "Pusaka", value = { 300, 400 }, box = { 1.6, 2.0, 0.3 },
		parts = {
			{ s = "B", size = { 1.6, 2.0, 0.2 }, pos = { 0, 1.0, 0 }, c = GOLD, m = "Metal" },
			{ s = "B", size = { 1.3, 1.7, 0.22 }, pos = { 0, 1.0, 0 }, c = { 110, 96, 80 } },
			{ s = "B", size = { 0.3, 0.4, 0.23 }, pos = { -0.35, 1.25, 0 }, c = { 60, 50, 44 } },
			{ s = "B", size = { 0.3, 0.45, 0.23 }, pos = { 0.05, 1.25, 0 }, c = { 60, 50, 44 } },
			{ s = "B", size = { 0.25, 0.3, 0.23 }, pos = { 0.4, 1.15, 0 }, c = { 60, 50, 44 } },
		},
	},
	{
		id = "TimbanganEmas", name = "Timbangan Emas", class = "Pusaka", value = { 320, 450 }, box = { 1.6, 1.6, 0.7 },
		parts = {
			{ s = "B", size = { 0.7, 0.15, 0.7 }, pos = { 0, 0.07, 0 }, c = GOLD, m = "Metal" },
			{ s = "Y", size = { 1.2, 0.1, 0.1 }, pos = { 0, 0.7, 0 }, c = GOLD, m = "Metal", r = { 0, 0, 90 } },
			{ s = "B", size = { 1.5, 0.08, 0.08 }, pos = { 0, 1.3, 0 }, c = GOLD, m = "Metal" },
			{ s = "Y", size = { 0.05, 0.55, 0.55 }, pos = { -0.7, 0.85, 0 }, c = GOLD, m = "Metal", r = { 0, 0, 90 } },
			{ s = "Y", size = { 0.05, 0.55, 0.55 }, pos = { 0.7, 0.85, 0 }, c = GOLD, m = "Metal", r = { 0, 0, 90 } },
		},
	},
}

-- Special items that never spawn as ordinary loot.
local special: { ItemDef } = {
	-- keys scattered in the house on a "Kunci Hilang" night; each opens one locked door
	{
		id = "KunciRumah", name = "Kunci Pintu", class = "Rongsok", value = { 0, 0 }, box = { 0.6, 0.15, 0.4 },
		special = true, key = true,
		parts = {
			{ s = "Y", size = { 0.08, 0.35, 0.35 }, pos = { -0.15, 0.06, 0 }, c = { 181, 148, 72 }, m = "Metal", r = { 0, 0, 90 } },
			{ s = "B", size = { 0.4, 0.05, 0.08 }, pos = { 0.12, 0.05, 0 }, c = { 181, 148, 72 }, m = "Metal" },
		},
	},
	-- cash bundles from the safes on Malam Pelunasan (Ending A)
	{
		id = "UangTunai", name = "Gepok Uang Tunai", class = "Rongsok", value = { 110, 160 }, box = { 1.0, 0.45, 0.6 },
		special = true,
		parts = {
			{ s = "B", size = { 1.0, 0.4, 0.55 }, pos = { 0, 0.2, 0 }, c = { 150, 110, 140 } },
			{ s = "B", size = { 0.12, 0.42, 0.57 }, pos = { 0, 0.21, 0 }, c = { 230, 220, 190 } },
		},
	},
}

Items.list = list
Items.byId = {} :: { [string]: ItemDef }
Items.byClass = {} :: { [string]: { ItemDef } }
for _, def in list do
	Items.byId[def.id] = def
	Items.byClass[def.class] = Items.byClass[def.class] or {}
	table.insert(Items.byClass[def.class], def)
end
for _, def in special do
	Items.byId[def.id] = def
end

local SHAPES = {
	B = Enum.PartType.Block,
	C = Enum.PartType.Cylinder,
	Y = Enum.PartType.Cylinder,
	S = Enum.PartType.Ball,
}

-- Builds the item model: an invisible collision box "Handle" (PrimaryPart) with the visual
-- parts welded to it. The model pivot is the bottom centre of the box.
function Items.build(id: string): Model
	local def = Items.byId[id]
	assert(def, "unknown item " .. tostring(id))
	local model = Instance.new("Model")
	model.Name = def.id
	local box = Vector3.new(def.box[1], def.box[2], def.box[3])
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = box
	handle.Transparency = 1
	handle.CFrame = CFrame.new(0, box.Y / 2, 0)
	handle.CanCollide = true
	handle.Anchored = true
	handle.Parent = model
	model.PrimaryPart = handle
	for i, spec in def.parts do
		local p: BasePart
		if spec.s == "W" then
			p = Instance.new("WedgePart")
		else
			local part = Instance.new("Part")
			part.Shape = SHAPES[spec.s] or Enum.PartType.Block
			p = part
		end
		p.Name = "P" .. i
		p.Size = Vector3.new(spec.size[1], spec.size[2], spec.size[3])
		local rot = spec.r or { 0, 0, 0 }
		p.CFrame = CFrame.new(spec.pos[1], spec.pos[2], spec.pos[3])
			* CFrame.Angles(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
		p.Color = Color3.fromRGB(spec.c[1], spec.c[2], spec.c[3])
		p.Material = (Enum.Material :: any)[spec.m or "SmoothPlastic"]
		p.Transparency = spec.t or 0
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
	end
	model.WorldPivot = CFrame.new(0, 0, 0)
	return model
end

-- Joins the visual parts to the handle so the model can be unanchored as one body.
function Items.weldUp(model: Model)
	local handle = model.PrimaryPart :: BasePart
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p ~= handle and not p:FindFirstChild("ItemWeld") then
			local w = Instance.new("WeldConstraint")
			w.Name = "ItemWeld"
			w.Part0 = handle
			w.Part1 = p
			w.Parent = p
		end
	end
end

function Items.valueRange(def: ItemDef): string
	return string.format("%d–%d", def.value[1], def.value[2])
end

return Items
