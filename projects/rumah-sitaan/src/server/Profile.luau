-- Player profile in DataStore Config.DATASTORE, key "u_<UserId>": Reputation, the Buku
-- Penunggu, endings, badges, Mandor tiers, the endless best, the campaign checkpoint and
-- settings. Saved with UpdateAsync (with retries) after every night, contract and ending,
-- every two minutes, and on leaving. Without DataStore access (Studio) the profile lives in
-- memory.
--
-- Session lock (GDD 13): the record carries `_lock = { job, at }`. A server only loads a
-- profile that is unlocked, its own, or stale (no heartbeat for LOCK_STALE seconds), so two
-- servers never write the same player at once, e.g. right after a teleport. A server whose
-- lock was taken over stops writing that profile.

local BadgeService = game:GetService("BadgeService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)

local Profile = {}

local DEFAULT = {
	version = 1,
	rep = 0,
	book = {} :: { [string]: any },
	endings = {} :: { [string]: boolean },
	badges = {} :: { [string]: boolean },
	campaigns = 0,
	mandorMax = 0,
	tutorialDone = false,
	endlessBest = 0,
	checkpoint = nil :: any,
	cosmetics = { paint = "Biru", uniform = "Kru" },
	settings = {
		subtitles = true,
		ripple = true,
		sensitivity = 1,
		volume = 1,
		lang = "auto",
		headbob = true,
	},
	stats = { nights = 0, banked = 0, caught = 0 },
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
		warn("[RumahSitaan] DataStore unavailable, progress stays in memory:", result)
	end
end

local profiles: { [number]: any } = {}
local lost: { [number]: boolean } = {}

local LOCK_STALE = 300
local LOCK_WAIT = 6
local AUTOSAVE = 120
local JOB = if game.JobId ~= "" then game.JobId else "studio"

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

local function lockedElsewhere(old: any): boolean
	local lock = type(old) == "table" and old._lock
	return type(lock) == "table" and lock.job ~= JOB and os.time() - (tonumber(lock.at) or 0) < LOCK_STALE
end

function Profile.load(player: Player): any
	local saved = nil
	if storeOk and store and player.UserId > 0 then
		for attempt = 1, LOCK_WAIT + 3 do
			local busy = false
			local ok, result = pcall(function()
				return (store :: DataStore):UpdateAsync(key(player), function(old)
					-- after LOCK_WAIT tries the old server is presumed dead and the lock is taken
					if lockedElsewhere(old) and attempt <= LOCK_WAIT then
						busy = true
						return nil
					end
					local rec = if type(old) == "table" then old else {}
					rec._lock = { job = JOB, at = os.time() }
					return rec
				end)
			end)
			if ok and not busy then
				saved = result
				break
			end
			if not ok then
				warn(`[RumahSitaan] load attempt {attempt} failed: {result}`)
				if tostring(result):find("Studio") or tostring(result):find("403") then
					storeOk = false
					break
				end
			end
			task.wait(if busy then 5 else 1.5 * attempt)
		end
	end
	local profile = merge(DEFAULT, saved)
	profile._lock = nil
	profiles[player.UserId] = profile
	lost[player.UserId] = nil
	return profile
end

function Profile.get(player: Player): any
	return profiles[player.UserId] or merge(DEFAULT, nil)
end

-- `release` writes the final copy and clears the lock for the next server.
local function write(player: Player, release: boolean)
	local profile = profiles[player.UserId]
	if not profile or not storeOk or not store or player.UserId <= 0 or lost[player.UserId] then
		return
	end
	local snapshot = Util.copy(profile)
	snapshot._lock = if release then nil else { job = JOB, at = os.time() }
	for attempt = 1, 3 do
		local stolen = false
		local ok, err = pcall(function()
			(store :: DataStore):UpdateAsync(key(player), function(old)
				if lockedElsewhere(old) then
					stolen = true
					return nil
				end
				return snapshot
			end)
		end)
		if stolen then
			lost[player.UserId] = true
			warn(`[RumahSitaan] profile of {player.UserId} is open on another server; this server stops saving it`)
			return
		end
		if ok then
			return
		end
		warn(`[RumahSitaan] save attempt {attempt} failed: {err}`)
		task.wait(2 * attempt)
	end
end

function Profile.save(player: Player)
	task.spawn(write, player, false)
end

function Profile.release(player: Player)
	task.spawn(write, player, true)
	task.delay(10, function()
		if not player.Parent then
			profiles[player.UserId] = nil
		end
	end)
end

-- Server shutdown: write and unlock every profile before the server closes.
function Profile.releaseAll(players: { Player })
	local pending = #players
	for _, player in players do
		task.spawn(function()
			write(player, true)
			pending -= 1
		end)
	end
	local t0 = os.clock()
	while pending > 0 and os.clock() - t0 < 20 do
		task.wait(0.2)
	end
end

task.spawn(function()
	while true do
		task.wait(AUTOSAVE)
		for userId in profiles do
			local player = game:GetService("Players"):GetPlayerByUserId(userId)
			if player then
				Profile.save(player)
			end
		end
	end
end)

function Profile.level(rep: number): number
	local level = 1
	for i, need in Config.REP_LEVELS do
		if rep >= need then
			level = i
		end
	end
	return level
end

function Profile.addRep(player: Player, amount: number): (number, boolean)
	local p = Profile.get(player)
	local before = Profile.level(p.rep)
	p.rep += math.floor(amount + 0.5)
	local after = Profile.level(p.rep)
	return p.rep, after > before
end

-- Buku Penunggu: stage 1 Tanda (met it), 2 Aturan (named it right), 3 Cara Lawan (named it
-- right twice, or learnt from being caught after naming it), 4 Kisah Pemilik (three times).
function Profile.bookEntry(player: Player, ghostId: string): any
	local p = Profile.get(player)
	local e = p.book[ghostId]
	if not e then
		e = { stage = 0, seen = 0, identified = 0, caught = 0 }
		p.book[ghostId] = e
	end
	return e
end

function Profile.bookUpdate(player: Player, ghostId: string): boolean
	local e = Profile.bookEntry(player, ghostId)
	local stage = 0
	if e.seen > 0 then
		stage = 1
	end
	if e.identified >= 1 then
		stage = 2
	end
	if e.identified >= 2 or (e.identified >= 1 and e.caught >= 1) then
		stage = 3
	end
	if e.identified >= 3 then
		stage = 4
	end
	local grew = stage > e.stage
	e.stage = math.max(e.stage, stage)
	if e.stage >= 4 then
		Profile.badge(player, "Book" .. ghostId)
	end
	return grew
end

function Profile.badge(player: Player, name: string)
	local p = Profile.get(player)
	if p.badges[name] then
		return
	end
	p.badges[name] = true
	local id = (Config.BADGES :: any)[name]
	if id and id ~= 0 then
		task.spawn(function()
			pcall(BadgeService.AwardBadge, BadgeService, player.UserId, id)
		end)
	end
end

function Profile.available(): boolean
	return storeOk
end

return Profile
