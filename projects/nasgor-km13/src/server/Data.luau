-- Player profile in DataStore "NasgorKM13_v1", key "u_<UserId>". Saved with UpdateAsync
-- (with retries) at every checkpoint, on ending, when settings change and on leaving.
-- If DataStores are unavailable (Studio without API access) the profile lives in memory.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)

local Data = {}

local DEFAULT = {
	version = 1,
	reachedNight = 1,
	-- checkpoints["n"] = { savings, arrears, notes = { 1, 2 }, kindness }
	checkpoints = {} :: { [string]: any },
	endings = {} :: { [string]: boolean },
	seenPrologue = false,
	lemburBest = 0,
	settings = {
		subtitles = true,
		gentle = false,
		reduceFlash = false,
		sensitivity = 1,
		textSize = 2,
		volume = 1,
		dawn = "ayam",
		buttonsLeft = false, -- touch screens: action buttons on the left instead of the right
		lang = "auto", -- "auto" (by Roblox locale), "id" or "en"
	},
	stats = { served = 0, perfectNights = 0 },
	badges = {} :: { [string]: boolean },
	traktir = 0, -- "Traktir Ucup" donations (cosmetic sticker only)
	receipts = {} :: { [string]: boolean },
}

local store: DataStore? = nil
local storeOk = false
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DATASTORE)
	end)
	if ok then
		store = result
		storeOk = true
	else
		warn("[KM13] DataStore unavailable, progress stays in memory:", result)
	end
end

local profiles: { [number]: any } = {}

local function merge(defaults: any, saved: any): any
	if type(defaults) ~= "table" then
		if saved == nil then
			return defaults
		end
		return saved
	end
	local out = Util.copy(defaults)
	if type(saved) == "table" then
		for k, v in saved do
			if type(defaults[k]) == "table" and type(v) == "table" and next(defaults[k]) ~= nil then
				out[k] = merge(defaults[k], v)
			else
				out[k] = v
			end
		end
	end
	return out
end

local function key(player: Player): string
	return "u_" .. player.UserId
end

function Data.load(player: Player): any
	local saved = nil
	if storeOk and store and player.UserId > 0 then
		for attempt = 1, 3 do
			local ok, result = pcall(function()
				return (store :: DataStore):GetAsync(key(player))
			end)
			if ok then
				saved = result
				break
			else
				warn(`[KM13] load attempt {attempt} failed: {result}`)
				if tostring(result):find("Studio") or tostring(result):find("403") then
					storeOk = false
					break
				end
				task.wait(1.5 * attempt)
			end
		end
	end
	local profile = merge(DEFAULT, saved)
	profiles[player.UserId] = profile
	return profile
end

function Data.get(player: Player): any
	return profiles[player.UserId]
end

function Data.save(player: Player)
	local profile = profiles[player.UserId]
	if not profile or not storeOk or not store or player.UserId <= 0 then
		return
	end
	local snapshot = Util.copy(profile)
	task.spawn(function()
		for attempt = 1, 3 do
			local ok, err = pcall(function()
				(store :: DataStore):UpdateAsync(key(player), function()
					return snapshot
				end)
			end)
			if ok then
				return
			end
			warn(`[KM13] save attempt {attempt} failed: {err}`)
			task.wait(2 * attempt)
		end
	end)
end

function Data.release(player: Player)
	Data.save(player)
	task.delay(10, function()
		if not player.Parent then
			profiles[player.UserId] = nil
		end
	end)
end

-- Checkpoint written at the start of a night.
function Data.checkpoint(profile: any, night: number, cp: { [string]: any })
	profile.checkpoints[tostring(night)] = cp
	if night > profile.reachedNight then
		profile.reachedNight = night
	end
end

function Data.getCheckpoint(profile: any, night: number): { [string]: any }
	local cp = profile.checkpoints[tostring(night)]
	if cp then
		return Util.copy(cp)
	end
	return { savings = 0, arrears = 0, notes = {}, kindness = 0 }
end

function Data.reset()
	-- For tests: forget every in-memory profile.
	table.clear(profiles)
end

function Data.available(): boolean
	return storeOk
end

return Data
