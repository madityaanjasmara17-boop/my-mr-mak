-- Playtest metrics (GDD 15.1) as Roblox custom analytics events, logged per player:
--   ContractResult  1 passed, 0 failed; fields: contract, attempt number
--   PusakaTried     1 if a Pusaka was lifted that night, else 0 (contract 3 and later)
--   PickupTrips     trips that banked something into the pick-up that night
--   Caught          1 per capture; fields: ghost, cause
--   CaughtFair      the answer to the short survey after a capture (1 fair, 0 unfair); field: ghost
--   SessionMinutes  minutes in the server, logged on leaving
-- Session length and retention also come from the Roblox engagement dashboards.

local AnalyticsService = game:GetService("AnalyticsService")

local Analytics = {}

local trips = 0
local pusakaTried = false
local joinedAt: { [Player]: number } = {}

local function log(player: Player, name: string, value: number, fields: { any }?)
	local custom = nil
	if fields then
		custom = {}
		for i, v in fields do
			custom[(Enum.AnalyticsCustomFieldKeys :: any)["CustomField0" .. i].Name] = tostring(v)
		end
	end
	local ok, err = pcall(function()
		AnalyticsService:LogCustomEvent(player, name, value, custom)
	end)
	if not ok then
		warn("[RumahSitaan] analytics", name, err)
	end
end

function Analytics.nightStart()
	trips = 0
	pusakaTried = false
end

function Analytics.trip()
	trips += 1
end

function Analytics.pusaka()
	pusakaTried = true
end

function Analytics.nightEnd(players: { Player }, contract: number)
	for _, player in players do
		log(player, "PickupTrips", trips, { "Kontrak " .. contract })
		if contract >= 3 then
			log(player, "PusakaTried", if pusakaTried then 1 else 0, { "Kontrak " .. contract })
		end
	end
end

function Analytics.contract(player: Player, contract: number, passed: boolean, attempt: number)
	log(player, "ContractResult", if passed then 1 else 0, { "Kontrak " .. contract, "Percobaan " .. math.min(attempt, 5) })
end

function Analytics.caught(player: Player, ghostId: string, cause: string)
	log(player, "Caught", 1, { ghostId, cause })
end

function Analytics.fair(player: Player, ghostId: string, fair: boolean)
	log(player, "CaughtFair", if fair then 1 else 0, { ghostId })
end

function Analytics.joined(player: Player)
	joinedAt[player] = os.clock()
end

function Analytics.left(player: Player)
	local t = joinedAt[player]
	joinedAt[player] = nil
	if t then
		log(player, "SessionMinutes", math.floor((os.clock() - t) / 60 + 0.5))
	end
end

return Analytics
