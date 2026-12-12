-- Lobby constants. The lobby is the experience's start place ("horor mr,mark",
-- PlaceId 94201898220606); parties leave from its four tents for the game place.

local Config = {}

Config.VERSION = "1.0.0"
Config.LEVEL_VERSION = 2

-- Where a party goes: the Nasi Goreng KM 13 place in the same experience.
Config.GAME_PLACE_ID = 125743505115813

-- Party tents ---------------------------------------------------------------------------
Config.MAX_PARTY = 4
-- A party leaves on its own: COUNTDOWN_WAIT seconds after it was made, or COUNTDOWN_FULL
-- seconds after it filled up, whichever comes first.
Config.COUNTDOWN_WAIT = 30
Config.COUNTDOWN_FULL = 5
Config.TELEPORT_TIMEOUT = 20 -- a party still here after this long is reopened
Config.TENT_SIZE = 14 -- square floor, in studs
Config.EXIT_MARGIN = 1.5 -- a member leaves once they are this far outside the floor
-- Seen from the spawn (looking toward +Z), +X is on the left: Party 1 is leftmost. The
-- wide middle aisle keeps the cart and the big sign in view.
Config.TENTS = {
	Vector3.new(42, 0, 14),
	Vector3.new(20, 0, 14),
	Vector3.new(-20, 0, 14),
	Vector3.new(-42, 0, 14),
}
Config.TENT_COLORS = {
	Color3.fromRGB(36, 92, 170), -- blue tarp, like the stall in the game
	Color3.fromRGB(214, 112, 36),
	Color3.fromRGB(44, 128, 78),
	Color3.fromRGB(160, 44, 48),
}

-- Party access and its default (the first entry).
Config.ACCESS = { "publik", "teman" }

-- Tarp walls: lowered on a client whose player may not join that tent, and solid only
-- there (each client sets the collision for its own character).
Config.WALL_TWEEN = 0.5
Config.WALL_TRANSPARENCY = 0.3

Config.SPAWN = Vector3.new(0, 0, -12)

-- A little brighter than the game: the lobby has to stay readable.
Config.LIGHTING = {
	ClockTime = 0,
	Brightness = 1,
	Ambient = Color3.fromRGB(40, 42, 56),
	OutdoorAmbient = Color3.fromRGB(70, 74, 96),
	EnvironmentDiffuseScale = 0.3,
	EnvironmentSpecularScale = 0.3,
	GlobalShadows = true,
	ExposureCompensation = 0.2,
}
Config.ATMOSPHERE = {
	Density = 0.38,
	Offset = 0.1,
	Color = Color3.fromRGB(40, 45, 60),
	Decay = Color3.fromRGB(20, 22, 30),
	Haze = 1.2,
	Glare = 0,
}
Config.STREET_LIGHT = { Range = 34, Angle = 75, Brightness = 3, Color = Color3.fromRGB(255, 200, 120) }
Config.TENT_LIGHT = { Range = 20, Brightness = 2.2, Color = Color3.fromRGB(255, 214, 150) }

return Config
