-- Game-wide constants. World coordinates follow the map in the GDD (studs, Y = ground,
-- the road lies toward -Z, the banyan toward +Z, the cart sits at the origin).

local Config = {}

Config.VERSION = "1.0.0"
Config.LEVEL_VERSION = 11

-- There is no title menu: a player starts playing as soon as they join (sent here from a
-- lobby place). MENU buttons go back to this lobby place when it is set (not in Studio);
-- with 0 they open the menu in this place. Teleport data from the lobby may pick a night
-- ({ night = 3 }), Mode Lembur ({ mode = "lembur" }) or a new game ({ new = true }).
Config.LOBBY_PLACE_ID = 94201898220606 -- "horor mr,mark", the experience's start place (lobby/)

-- Studio test aid: every night in Pilih Malam and every ending in the gallery is open
-- from the start (with Mode Lembur and skipping), without writing it to the saved
-- profile. Published servers ignore it.
Config.TEST_UNLOCK_ALL = true

-- Time --------------------------------------------------------------------------------
Config.SECONDS_PER_HOUR = 80 -- one game hour = 80 real seconds
Config.NIGHT_START = 22
Config.NIGHT1_END = 25 -- 01:00
Config.NIGHT_END = 28.5 -- 04:30
Config.DAWN_START = 28.25 -- 04:15
Config.STARE_HOUR = 26 -- 02:00
Config.NIGHT7 = {
	noteDeadline = 26, -- Catatan #7 must be taken before 02:00
	lastCustomer = 26.5, -- customers stop at 02:30
	bapak = 26.5, -- 02:30
	mbah = 27, -- 03:00
	final = 28.25, -- 04:15
}

-- Economy -----------------------------------------------------------------------------
Config.PRICE = {
	biasa = 15000,
	spesial = 20000,
	telur = 3000,
	tip = 2000,
	wrongExtras = 5000,
	ucup = 2000,
}
Config.QUOTA_RATE = 0.7
Config.TIP_SECONDS = 12
Config.MIN_COOK_SECONDS = 3.5

-- Customers ---------------------------------------------------------------------------
Config.PATIENCE = {
	normal = 38,
	anomaly = 42,
	queue = 45,
	flashPenalty = 0.2,
}
Config.MAX_ACTIVE_CUSTOMERS = 2
Config.WALK_SPEED = 8
Config.PLAYER_WALK_SPEED = 10

-- Stall -------------------------------------------------------------------------------
Config.CLOSE_HOLD = 1.5
Config.OPEN_HOLD = 0.9
Config.TARP_TWEEN = 0.6
Config.SAFE_MIN = 6
Config.SAFE_MAX = 12
Config.EMPTY_SAFE = 3
Config.GAS_SWAP_SECONDS = 4
Config.FIRE_SECONDS = 15 -- night 7 siege: tend the stove every 15 s
Config.FIRE_OUT_GRACE = 5 -- every 5 s without fire = +1 Tanda

-- Banyan ------------------------------------------------------------------------------
Config.STARE_SECONDS = 1.5
Config.STARE_WARN = 0.7
Config.STARE_COOLDOWN = 45
Config.STARE_CONE = math.cos(math.rad(17))

-- Endless road ------------------------------------------------------------------------
Config.LOOP_EDGE = 150
Config.LOOP_START_EAST = 20 -- Patok KM 13
Config.LOOP_START_WEST = -40

-- World -------------------------------------------------------------------------------
local V = Vector3.new
Config.POS = {
	counter = V(0, 0, -3.4),
	queueEast = V(3.6, 0, -7.2),
	queueWest = V(-3.6, 0, -7.2),
	shoulderEast = V(4, 0, -7.5),
	shoulderWest = V(-4, 0, -7.5),
	player = V(0, 0, 3.4),
	S1 = V(-68, 0, -7.5),
	S2 = V(68, 0, -7.5),
	halte = V(-29.5, 0, -6.5),
	banyan = V(-4, 0, 25),
	banyanHole = V(-4, 2.6, 21.7),
	banyanEyes = V(-4, 10.5, 21.5),
	makam = V(46, 0, 8),
	makamGate = V(38, 0, -4),
	lamp = V(11, 0, -7),
	patok = V(20, 0, -8),
	cat = V(9, 0, 6),
	gas = V(4.4, 0, 4.4),
	bahan = V(-4.7, 0, 4.4),
	behindPlayer = V(0, 0, 6.2),
	busStop = V(62, 0, -27),
	busEnd = V(-30, 0, -40),
	sideCart = V(4.6, 0, -0.6),
	stove = V(1.6, 2.75, 0),
	wok = V(1.6, 3.05, 0),
	tin = V(0.15, 2.85, -0.85),
	mirror = V(-3.65, 4.4, -0.9),
	tentMin = V(-8, 0, -5),
	tentMax = V(8, 0, 7),
	tarpZ = -2.1,
	roofY = 8.2,
}

-- Inside-the-tent test used by serving, the endless road and the siege.
function Config.insideTent(p: Vector3): boolean
	return p.X > -8 and p.X < 8 and p.Z > -2.1 and p.Z < 7
end

-- Where the player must stand to cook.
function Config.atCart(p: Vector3): boolean
	return p.X > -5.5 and p.X < 5.5 and p.Z > 0.8 and p.Z < 6.5
end

-- Camera points (position, look-at) for cutscenes and the menu.
Config.CAMERA = {
	C1 = { V(0, 5, -17), V(0, 3.4, 0) },
	C1Near = { V(0, 4.4, -9.5), V(0, 3.6, -2) },
	C2 = { V(-20, 7, 12), V(-2, 3, 5) },
	C3 = { V(1, 6.2, 7.6), V(0, 3.6, -6) },
	C4 = { V(-4, 4, 11), V(-4, 6.5, 25) },
	C5 = { V(16, 6, -17), V(2, 3, -1) },
	C6 = { V(-30, 5, -14), V(0, 3, -7) },
	C7 = { V(0, 22, -44), V(0, 2, 0) },
	C7High = { V(0, 70, -60), V(0, 0, 0) },
	C8 = { V(24, 1.6, -12), V(12, 3, -5) },
	Phone = { V(1.2, 1.6, -4.6), V(0.6, 0.05, -3.2) },
	Hands = { V(0.6, 5.7, 1.3), V(0.2, 2.6, -0.2) },
	Wok = { V(2.4, 4.4, 1.6), V(1.6, 3.0, 0) },
	Stove = { V(3, 4.2, 2.2), V(1.6, 2.8, 0) },
	Patok = { V(21.8, 1.8, -10.4), V(20, 1.6, -8) },
	Gameplay = { V(0, 4.6, 3.4), V(0, 4.4, -6) },
	Behind = { V(0, 4.6, 3.4), V(0, 4.4, 12) },
	-- Sets built far from the play area for cutscenes.
	House = { V(1000, 5, -12), V(1000, 4, 0) },
	HouseIn = { V(1003, 5.2, -4), V(999, 4.5, 2) },
	Warehouse = { V(1100, 6, -14), V(1100, 3, 0) },
	WokWarehouse = { V(1101.6, 4.4, -1.6), V(1100.6, 2.9, 0) },
	Restaurant = { V(1200, 6, -24), V(1200, 6.5, 0) },
}

-- Lighting ----------------------------------------------------------------------------
Config.LIGHTING = {
	ClockTime = 0,
	Brightness = 0.4,
	Ambient = Color3.fromRGB(20, 22, 30),
	OutdoorAmbient = Color3.fromRGB(35, 38, 50),
	EnvironmentDiffuseScale = 0.25,
	EnvironmentSpecularScale = 0.3,
	GlobalShadows = true,
	ExposureCompensation = 0,
}
Config.ATMOSPHERE = {
	Density = 0.5,
	Offset = 0.1,
	Color = Color3.fromRGB(40, 45, 60),
	Decay = Color3.fromRGB(20, 22, 30),
	Haze = 1.5,
	Glare = 0,
}
Config.DAWN_ATMOSPHERE = Color3.fromRGB(120, 110, 130)
Config.STALL_LIGHT = { Range = 18, Brightness = 2, Color = Color3.fromRGB(255, 214, 150) }
Config.STREET_LIGHT = { Range = 30, Angle = 70, Brightness = 3, Color = Color3.fromRGB(255, 200, 120) }

-- Animations owned by Roblox (playable in any experience). R6 rig.
Config.ANIM = {
	walk = "rbxassetid://180426354",
	idle = "rbxassetid://180435571",
	sit = "rbxassetid://178130996",
	wave = "rbxassetid://128777973",
	point = "rbxassetid://128853357",
	laugh = "rbxassetid://129423131",
	cheer = "rbxassetid://129423030",
}

-- Save data and services ----------------------------------------------------------------
Config.DATASTORE = "NasgorKM13_v1"

-- Fill these in after creating the badges in the Creator Hub (0 = disabled).
Config.BADGES = {
	E1 = 0,
	E2 = 0,
	E3 = 0,
	E4 = 0,
	E5 = 0,
	E6 = 0,
	E7 = 0,
	PelangganSetia = 0,
	MataElang = 0,
	AnakBapak = 0,
}

-- Optional cosmetic game passes and the "Traktir Ucup" developer product (0 = hidden).
Config.GAMEPASSES = {
	GerobakBiru = 0,
	CelemekBatik = 0,
	WajanKuningan = 0,
	LampuPetromaks = 0,
}
Config.PRODUCTS = {
	TraktirUcup = 0,
}

return Config
