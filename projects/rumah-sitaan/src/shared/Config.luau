-- Rumah Sitaan: Setoran Tengah Malam — tuning constants.
-- Every number here comes from the GDD (workspace/2026-10-24_rumah-sitaan/gdd.md); the
-- section is noted next to each block.

local RunService = game:GetService("RunService")

local Config = {}

Config.TITLE = "Rumah Sitaan"
Config.SUBTITLE = "Setoran Tengah Malam"
Config.LEVEL_VERSION = 19
Config.STUDIO = RunService:IsStudio()

-- The place is its own lobby: a public server is the yard of Balai Lelang Sentosa with
-- the party trucks, a reserved server runs one crew's campaign (GDD 13 "Lobby").
Config.PLACE_ID = 103475162405573
Config.MAX_CREW = 4
-- Studio normally skips the lobby; set true to test the party trucks there.
Config.LOBBY_IN_STUDIO = false

-- 5.1 Movement and noise --------------------------------------------------------------
Config.SPEED = {
	crouch = 6,
	walk = 12,
	run = 20,
	hands = 0.75, -- carrying with two hands: -25 %, no running
	heavy = 6, -- carrying a Langka item: slow, no running (anyone can carry it alone)
	trolley = 9,
	arwah = 9,
}
Config.STAMINA_MAX = 6
Config.STAMINA_RECOVER = 8 -- seconds from empty to full

-- Noise radius in studs for each action (5.1).
Config.NOISE = {
	crouch = 3,
	walk = 8,
	run = 24,
	doorFast = 14,
	doorSlow = 4,
	fragileHit = 20,
	drop = 18,
	throw = 30,
	horn = 40,
	cough = 30,
	breath = 6,
	drag = 12,
	trolley = 14,
	bell = 30,
	knock = 16,
	doorSlam = 16,
	weakBreath = 6,
}
Config.MUFFLE_WALL = 0.5 -- each wall between source and listener halves the radius
Config.MUFFLE_DOOR = 0.3 -- a closed door keeps 30 %
Config.RAIN_MUFFLE = 0.7

-- 5.1.1 Hiding and holding breath
Config.BREATH_MAX = 5
Config.BREATH_RECOVER = 1 -- seconds of air regained per second
Config.BREATH_NEAR = 8 -- a ghost this close can hear a hidden player breathe
Config.HIDE_LEARN = 3 -- a spot used this often is searched first

-- 5.2 Loot ------------------------------------------------------------------------------
Config.BAG_SLOTS = 4
Config.TOOL_SLOTS = 3
Config.FRAGILE_SPEED = 10
Config.FRAGILE_LOSS = 0.15
Config.FRAGILE_BREAK = 4
Config.THROW_SPEED = 38
Config.REACH = 9 -- interaction distance

-- 5.3 House Wrath ----------------------------------------------------------------------
Config.WRATH = {
	run = 0.2, -- per second of running
	doorFast = 1,
	fragileHit = 2,
	drop = 2,
	horn = 3,
	cough = 4,
	hour = 5,
	fuse = 15,
	captured = 10,
	hauntedLeave = 2,
	bell = 1,
}
Config.WRATH_DECAY_EVERY = 8
Config.WRATH_QUIET_RADIUS = 8
Config.PHASES = {
	{ id = "Tenang", min = 0 },
	{ id = "Gelisah", min = 25 },
	{ id = "Murka", min = 50 },
	{ id = "Perburuan", min = 75 },
	{ id = "Menutup", min = 100 },
}
Config.CLOCK_START = 23
Config.CLOCK_HOURS = 4
Config.SECONDS_PER_HOUR = 150
Config.HUNT_EVERY = { 60, 90 }
Config.HUNT_LENGTH = 20
Config.HUNT_WARNING = 3
Config.CLOSE_SECONDS = 60

-- 5.4 Caught, ghost (every mechanic works solo: no rescue, passing or two-person carry) --
Config.ATTACK_WARNING = 1.5 -- 8.2: no attack without at least this much warning
Config.CAPTURE_RANGE = 3.6
Config.KNOCK_COOLDOWN = 20
Config.KNOCK_DISTRACT = 0.5
Config.LOST_COST = 40
Config.ALL_LOST_RATE = 0.5

-- 5.5 Pick-up
Config.IGNITION_HOLD = 3

-- 5.6 Appraisal
Config.APPRAISE = {
	fake = 0.1,
	haunted = 0.2, -- Antik and up; Pusaka is always haunted
	fakeRate = 0.2,
	hauntedRate = 2,
	ruwatCost = 0.3,
	ikutanWrath = 15,
}

-- 7.3 Crew size scaling
Config.SCALE = {
	[1] = { target = 0.55, rareToAntique = true, charmDiscount = 0.3 },
	[2] = { target = 0.8 },
	[3] = { target = 1.0 },
	[4] = { target = 1.2, extraRare = 2, noiseWrath = 1.1 },
}

-- Interaction hold times
Config.HOLD = {
	doorSlow = 1.2,
	ignition = 3,
	cover = 3, -- covering a mirror
	hatch = 2,
	magnify = 4,
	fuse = 1,
	battery = 2,
}

-- Ghost defaults (each ghost module may change them)
Config.GHOST = {
	walk = 7,
	chase = 15,
	wrathBoost = 1.2, -- Murka and up: +20 %
	sight = 45,
	sightDark = 28,
	fov = 0.35, -- cos of half the view cone (~140 degrees)
	lose = 6, -- seconds without sight before a chase ends
}

-- Meta progress (10)
Config.REP_PER_VALUE = 0.1
Config.REP_IDENTIFY = 50
Config.REP_CONTRACT = 100
Config.REP_LEVELS = { 0, 150, 400, 800, 1400, 2200, 3200, 4500, 6000, 8000 }

Config.DATASTORE = "RumahSitaan_v1"
Config.LEADERBOARD = "RumahSitaan_Endless_v1"

-- Fill these in after creating the badges in the Creator Hub (0 = disabled).
Config.BADGES = {
	EndingA = 0,
	EndingB = 0,
	EndingC = 0,
	FirstContract = 0,
	BookBuKos = 0,
	BookPenjahit = 0,
	BookPlafon = 0,
	BookCermin = 0,
	BookHitam = 0,
	BookJuragan = 0,
}

-- Studio tests: start with every tool and Mandor level unlocked (never saved).
Config.TEST_UNLOCK_ALL = true

Config.ANIM = {
	walk = "rbxassetid://180426354",
	idle = "rbxassetid://180435571",
}

Config.COLORS = {
	paper = Color3.fromRGB(236, 228, 208),
	ink = Color3.fromRGB(32, 28, 24),
	amber = Color3.fromRGB(232, 170, 70),
	red = Color3.fromRGB(196, 54, 46),
	green = Color3.fromRGB(96, 170, 96),
	dim = Color3.fromRGB(150, 140, 125),
	panel = Color3.fromRGB(22, 20, 18),
}
-- Ping colours per crew slot (shapes differ too, 8.2.4)
Config.CREW_COLORS = {
	Color3.fromRGB(240, 196, 70),
	Color3.fromRGB(90, 190, 230),
	Color3.fromRGB(230, 110, 170),
	Color3.fromRGB(130, 220, 120),
}

return Config
