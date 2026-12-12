--!strict
-- ServerScriptService/InunakiServer/SessionDataStore.luau
-- Server-authoritative DataStore + Session Locking + TeleportData Parser + Checkpoint Spawner
-- for "Pos Jaga: Terowongan Inunaki" Place 2.
-- Compatible with Place 1 Lobby schema (PosJagaInunaki_PlayerData_v1 & PosJagaInunaki_Speedrun_v1).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("InunakiShared")
local GameData = require(SharedFolder:WaitForChild("GameData"))

local DATASTORE_NAME = "PosJagaInunaki_PlayerData_v1"
local SPEEDRUN_STORE_NAME = "PosJagaInunaki_Speedrun_v1"
local STALE_LOCK_SECONDS = 600
local MAX_RETRIES = 3

export type PlayerProfile = {
	HighestDayCheckpoint: number,
	UnlockedDayMax: number,
	Yen: number,
	UnlockedEndings: { [string]: boolean },
	EndingsUnlocked: { [string]: boolean },
	CollectedLore: { [string]: boolean },
	CompletedRuns: number,
	Cosmetics: {
		Owned: { [string]: boolean },
		Equipped: { [string]: string },
	},
	ComfortMode: boolean,
	SubtitleEnabled: boolean,
	MasterVolume: number,
	BgmVolume: number,
	BestTimeSec: number?,
	_SessionLockId: string?,
	_SessionLockTime: number?,
}

export type ParsedTeleportData = {
	startDay: number,
	partyLeaderId: number?,
	partyMembers: { number },
	cosmetics: { [string]: any },
	fromLobby: boolean,
}

local SessionDataStore = {}

local serverSessionId = HttpService:GenerateGUID(false)
local dataStore: DataStore? = nil
local speedrunStore: OrderedDataStore? = nil
local studioMemoryFallback = false
local fallbackWarned = false

local profiles: { [number]: PlayerProfile } = {}
local dirtyFlags: { [number]: boolean } = {}
local savingFlags: { [number]: boolean } = {}

do
	local ok1, ds = pcall(function()
		return DataStoreService:GetDataStore(DATASTORE_NAME)
	end)
	if ok1 and ds then
		dataStore = ds
	else
		studioMemoryFallback = true
	end

	local ok2, ods = pcall(function()
		return DataStoreService:GetOrderedDataStore(SPEEDRUN_STORE_NAME)
	end)
	if ok2 and ods then
		speedrunStore = ods
	end
end

local function cloneDefaultProfile(): PlayerProfile
	return {
		HighestDayCheckpoint = 1,
		UnlockedDayMax = 1,
		Yen = 0,
		UnlockedEndings = {
			Normal = false,
			True = false,
			Bad = false,
			Secret = false,
		},
		EndingsUnlocked = {
			Normal = false,
			True = false,
			Bad = false,
			Secret = false,
		},
		CollectedLore = {},
		CompletedRuns = 0,
		Cosmetics = {
			Owned = {},
			Equipped = {},
		},
		ComfortMode = false,
		SubtitleEnabled = true,
		MasterVolume = 0.85,
		BgmVolume = 0.75,
		BestTimeSec = nil,
		_SessionLockId = serverSessionId,
		_SessionLockTime = os.time(),
	}
end

local function reconcileProfile(raw: any): PlayerProfile
	local base = cloneDefaultProfile()
	if type(raw) ~= "table" then
		return base
	end

	local rawMaxDay = math.max(
		if type(raw.HighestDayCheckpoint) == "number" then raw.HighestDayCheckpoint else 1,
		if type(raw.UnlockedDayMax) == "number" then raw.UnlockedDayMax else 1
	)
	base.HighestDayCheckpoint = math.clamp(math.floor(rawMaxDay), 1, 7)
	base.UnlockedDayMax = base.HighestDayCheckpoint

	if type(raw.Yen) == "number" and raw.Yen >= 0 and raw.Yen == raw.Yen then
		base.Yen = math.floor(raw.Yen)
	end

	local function mergeEndings(source: any)
		if type(source) ~= "table" then
			return
		end
		for _, endingKey in { "Normal", "True", "Bad", "Secret" } do
			if source[endingKey] == true then
				base.UnlockedEndings[endingKey] = true
				base.EndingsUnlocked[endingKey] = true
			end
		end
	end
	mergeEndings(raw.UnlockedEndings)
	mergeEndings(raw.EndingsUnlocked)

	if type(raw.CollectedLore) == "table" then
		for loreId, owned in raw.CollectedLore do
			if type(loreId) == "string" and owned == true then
				base.CollectedLore[loreId] = true
			end
		end
	end

	if type(raw.CompletedRuns) == "number" and raw.CompletedRuns >= 0 then
		base.CompletedRuns = math.floor(raw.CompletedRuns)
	end

	if type(raw.Cosmetics) == "table" then
		if type(raw.Cosmetics.Owned) == "table" then
			for itemId, flag in raw.Cosmetics.Owned do
				if type(itemId) == "string" and flag == true then
					base.Cosmetics.Owned[itemId] = true
				end
			end
		end
		if type(raw.Cosmetics.Equipped) == "table" then
			for slot, itemId in raw.Cosmetics.Equipped do
				if type(slot) == "string" and type(itemId) == "string" then
					base.Cosmetics.Equipped[slot] = itemId
				end
			end
		end
	end
	-- P1 compatibility aliases
	if type(raw.OwnedCosmetics) == "table" then
		for itemId, flag in raw.OwnedCosmetics do
			if type(itemId) == "string" and flag == true then
				base.Cosmetics.Owned[itemId] = true
			end
		end
	end
	if type(raw.EquippedLoadout) == "table" then
		for slot, itemId in raw.EquippedLoadout do
			if type(slot) == "string" and type(itemId) == "string" then
				base.Cosmetics.Equipped[slot] = itemId
			end
		end
	end

	if type(raw.ComfortMode) == "boolean" then
		base.ComfortMode = raw.ComfortMode
	end
	if type(raw.SubtitleEnabled) == "boolean" then
		base.SubtitleEnabled = raw.SubtitleEnabled
	end
	if type(raw.MasterVolume) == "number" then
		base.MasterVolume = math.clamp(raw.MasterVolume, 0, 1)
	end
	if type(raw.BgmVolume) == "number" then
		base.BgmVolume = math.clamp(raw.BgmVolume, 0, 1)
	end
	if type(raw.BestTimeSec) == "number" and raw.BestTimeSec > 0 then
		base.BestTimeSec = math.floor(raw.BestTimeSec)
	end

	return base
end

local function makeStoreKey(userId: number): string
	return `player_{userId}`
end

local function warnFallbackOnce(errText: string)
	if not fallbackWarned then
		fallbackWarned = true
		warn(`[SessionDataStore] Studio/DataStore fallback active ({errText}). Using safe in-memory profile for this session.`)
	end
end

-- Parses TeleportData from Place 1 (or PlayAgain) defensively without trusting economy fields
function SessionDataStore.parseTeleportData(player: Player): ParsedTeleportData
	local parsed: ParsedTeleportData = {
		startDay = 1,
		partyLeaderId = nil,
		partyMembers = { player.UserId },
		cosmetics = {},
		fromLobby = false,
	}

	local ok, joinData = pcall(function()
		return player:GetJoinData()
	end)
	if not ok or type(joinData) ~= "table" then
		return parsed
	end

	local td = joinData.TeleportData
	if type(td) ~= "table" then
		return parsed
	end

	parsed.fromLobby = (td.sourcePlaceRole == "LOBBY")

	local rawStartDay = td.startDay
	if type(rawStartDay) ~= "number" and type(td.matchConfig) == "table" then
		rawStartDay = td.matchConfig.startDay
	end
	if type(rawStartDay) == "number" then
		parsed.startDay = math.clamp(math.floor(rawStartDay), 1, 7)
	end

	if type(td.partyLeaderId) == "number" then
		parsed.partyLeaderId = td.partyLeaderId
	elseif type(td.partyLeaderUserId) == "number" then
		parsed.partyLeaderId = td.partyLeaderUserId
	end

	local rawMembers = td.partyMembers or td.partyMemberUserIds
	if type(rawMembers) == "table" and #rawMembers > 0 then
		local cleanMembers: { number } = {}
		for _, uid in rawMembers do
			if type(uid) == "number" then
				table.insert(cleanMembers, uid)
			end
		end
		if #cleanMembers > 0 then
			parsed.partyMembers = cleanMembers
		end
	end

	local rawCosmetics = td.cosmetics or td.loadoutMap
	if type(rawCosmetics) == "table" then
		parsed.cosmetics = rawCosmetics
	end

	return parsed
end

local function isStudioDataStoreError(errText: string): boolean
	if not RunService:IsStudio() then
		return false
	end
	return string.find(errText, "Studio") ~= nil
		or string.find(errText, "API") ~= nil
		or string.find(errText, "502") ~= nil
		or string.find(errText, "403") ~= nil
		or string.find(errText, "publish") ~= nil
end

local function applyPlayerProfileAttributes(player: Player, profile: PlayerProfile)
	player:SetAttribute("HighestDayCheckpoint", profile.HighestDayCheckpoint)
	player:SetAttribute("Yen", profile.Yen)
	player:SetAttribute("ComfortMode", profile.ComfortMode)
	player:SetAttribute("SubtitleEnabled", profile.SubtitleEnabled)
end

-- Loads player profile via UpdateAsync with SessionLockId (safe Studio fallback if API disabled)
function SessionDataStore.loadPlayer(player: Player): (PlayerProfile, ParsedTeleportData)
	local userId = player.UserId
	local parsedTd = SessionDataStore.parseTeleportData(player)

	if profiles[userId] then
		applyPlayerProfileAttributes(player, profiles[userId])
		return profiles[userId], parsedTd
	end

	local loadedProfile: PlayerProfile? = nil
	local lastErr = ""

	if not studioMemoryFallback and dataStore then
		local key = makeStoreKey(userId)

		for attempt = 1, MAX_RETRIES do
			local ok, result = pcall(function()
				return (dataStore :: DataStore):UpdateAsync(key, function(oldData: any)
					local now = os.time()
					if type(oldData) == "table" then
						local existingLock = oldData._SessionLockId
						local lockTime = if type(oldData._SessionLockTime) == "number" then oldData._SessionLockTime else 0
						if existingLock and existingLock ~= serverSessionId and (now - lockTime) < STALE_LOCK_SECONDS then
							-- Another live server still holds the session lock; steal gracefully after retry
							if attempt < MAX_RETRIES then
								return nil
							end
						end
					end

					local reconciled = reconcileProfile(oldData)
					reconciled._SessionLockId = serverSessionId
					reconciled._SessionLockTime = now
					return reconciled
				end)
			end)

			if ok and type(result) == "table" then
				loadedProfile = reconcileProfile(result)
				break
			else
				lastErr = tostring(result)
				if isStudioDataStoreError(lastErr) then
					studioMemoryFallback = true
					warnFallbackOnce(lastErr)
					break
				end
				if attempt < MAX_RETRIES then
					task.wait(1.5 * attempt)
				end
			end
		end
	end

	local finalProfile = loadedProfile or cloneDefaultProfile()
	if not loadedProfile and not studioMemoryFallback then
		warnFallbackOnce(lastErr)
	end

	-- Apply cosmetics selected in Lobby only if owned (or Studio testing)
	if type(parsedTd.cosmetics) == "table" then
		for slot, itemId in parsedTd.cosmetics do
			if type(slot) == "string" and type(itemId) == "string" then
				if finalProfile.Cosmetics.Owned[itemId] or RunService:IsStudio() then
					finalProfile.Cosmetics.Equipped[slot] = itemId
				end
			end
		end
	end

	profiles[userId] = finalProfile
	dirtyFlags[userId] = false

	-- Expose safe read-only summary attributes on Player for HUD/UI
	applyPlayerProfileAttributes(player, finalProfile)

	return finalProfile, parsedTd
end

function SessionDataStore.getProfile(player: Player): PlayerProfile
	local existing = profiles[player.UserId]
	if existing then
		return existing
	end
	local profile = SessionDataStore.loadPlayer(player)
	return profile
end

-- Anti-spoofing check: requested startDay from TeleportData cannot exceed unlocked checkpoint
function SessionDataStore.validateRequestedStartDay(player: Player, requestedDay: number): number
	local clamped = math.clamp(math.floor(requestedDay), 1, 7)
	if RunService:IsStudio() then
		return clamped
	end
	local profile = SessionDataStore.getProfile(player)
	return math.clamp(clamped, 1, math.max(1, profile.HighestDayCheckpoint))
end

function SessionDataStore.updateSettings(player: Player, patch: { [string]: any })
	local profile = SessionDataStore.getProfile(player)
	if type(patch.ComfortMode) == "boolean" then
		profile.ComfortMode = patch.ComfortMode
		player:SetAttribute("ComfortMode", profile.ComfortMode)
		dirtyFlags[player.UserId] = true
	end
	if type(patch.SubtitleEnabled) == "boolean" then
		profile.SubtitleEnabled = patch.SubtitleEnabled
		player:SetAttribute("SubtitleEnabled", profile.SubtitleEnabled)
		dirtyFlags[player.UserId] = true
	end
	if type(patch.MasterVolume) == "number" then
		profile.MasterVolume = math.clamp(patch.MasterVolume, 0, 1)
		dirtyFlags[player.UserId] = true
	end
	if type(patch.BgmVolume) == "number" then
		profile.BgmVolume = math.clamp(patch.BgmVolume, 0, 1)
		dirtyFlags[player.UserId] = true
	end
end

function SessionDataStore.savePlayer(player: Player, releaseLock: boolean?): boolean
	local userId = player.UserId
	local profile = profiles[userId]
	if not profile then
		return false
	end

	-- NEVER pollute DataStore if Studio Admin Panel was used during this playtest
	if player:GetAttribute("StudioAdminUsed") == true then
		if releaseLock then
			profiles[userId] = nil
			dirtyFlags[userId] = nil
		end
		return true
	end

	if studioMemoryFallback or not dataStore then
		if releaseLock then
			profiles[userId] = nil
			dirtyFlags[userId] = nil
		end
		return true
	end

	if savingFlags[userId] then
		if releaseLock then
			local waitDeadline = os.clock() + 5.0
			while savingFlags[userId] and os.clock() < waitDeadline do
				task.wait(0.1)
			end
			-- Re-fetch profile in case another releaseLock save already cleared it
			profile = profiles[userId]
			if not profile then
				return true
			end
			if savingFlags[userId] then
				return false
			end
		else
			return false
		end
	end
	savingFlags[userId] = true

	local key = makeStoreKey(userId)
	local snapshot = reconcileProfile(profile)
	local savedOk = false

	for attempt = 1, MAX_RETRIES do
		local ok, err = pcall(function()
			(dataStore :: DataStore):UpdateAsync(key, function(oldData: any)
				local merged = reconcileProfile(oldData)
				merged.HighestDayCheckpoint = math.max(merged.HighestDayCheckpoint, snapshot.HighestDayCheckpoint)
				merged.UnlockedDayMax = merged.HighestDayCheckpoint
				merged.Yen = math.max(merged.Yen, snapshot.Yen)
				merged.CompletedRuns = math.max(merged.CompletedRuns, snapshot.CompletedRuns)

				for k, v in snapshot.UnlockedEndings do
					if v == true then
						merged.UnlockedEndings[k] = true
						merged.EndingsUnlocked[k] = true
					end
				end
				for loreId, v in snapshot.CollectedLore do
					if v == true then
						merged.CollectedLore[loreId] = true
					end
				end
				for itemId, v in snapshot.Cosmetics.Owned do
					if v == true then
						merged.Cosmetics.Owned[itemId] = true
					end
				end
				for slot, itemId in snapshot.Cosmetics.Equipped do
					merged.Cosmetics.Equipped[slot] = itemId
				end

				merged.ComfortMode = snapshot.ComfortMode
				merged.SubtitleEnabled = snapshot.SubtitleEnabled
				merged.MasterVolume = snapshot.MasterVolume
				merged.BgmVolume = snapshot.BgmVolume
				if snapshot.BestTimeSec and (not merged.BestTimeSec or snapshot.BestTimeSec < merged.BestTimeSec) then
					merged.BestTimeSec = snapshot.BestTimeSec
				end

				-- P1 compatibility mirror keys
				(merged :: any).OwnedCosmetics = merged.Cosmetics.Owned;
				(merged :: any).EquippedLoadout = merged.Cosmetics.Equipped

				if releaseLock then
					merged._SessionLockId = nil
					merged._SessionLockTime = nil
				else
					merged._SessionLockId = serverSessionId
					merged._SessionLockTime = os.time()
				end
				return merged
			end)
		end)

		if ok then
			savedOk = true
			dirtyFlags[userId] = false
			break
		else
			local errStr = tostring(err)
			if isStudioDataStoreError(errStr) then
				studioMemoryFallback = true
				warnFallbackOnce(errStr)
				savedOk = true
				break
			end
			if attempt < MAX_RETRIES then
				task.wait(1.5 * attempt)
			end
		end
	end

	savingFlags[userId] = nil
	if releaseLock then
		profiles[userId] = nil
		dirtyFlags[userId] = nil
	end
	return savedOk
end

function SessionDataStore.saveAllPlayers(releaseLock: boolean?)
	for _, player in Players:GetPlayers() do
		SessionDataStore.savePlayer(player, releaseLock)
	end
end

-- Auto-saves checkpoint day (CP-1..CP-7) for every active party member
function SessionDataStore.recordCheckpoint(day: number)
	local clamped = math.clamp(math.floor(day), 1, 7)
	for _, player in Players:GetPlayers() do
		local profile = SessionDataStore.getProfile(player)
		if clamped > profile.HighestDayCheckpoint then
			profile.HighestDayCheckpoint = clamped
			profile.UnlockedDayMax = clamped
			player:SetAttribute("HighestDayCheckpoint", clamped)
			dirtyFlags[player.UserId] = true
		end
		task.spawn(SessionDataStore.savePlayer, player, false)
	end
end

function SessionDataStore.recordLoreForParty(loreId: string)
	for _, player in Players:GetPlayers() do
		local profile = SessionDataStore.getProfile(player)
		if not profile.CollectedLore[loreId] then
			profile.CollectedLore[loreId] = true
			dirtyFlags[player.UserId] = true
		end
	end
end

-- Awards ending Yen, Ending unlock flag, Cosmetic reward, CompletedRuns, Speedrun entry, and saves immediately
function SessionDataStore.recordEnding(
	players: { Player },
	endingDef: {
		id: string,
		yenReward: number,
		cosmeticReward: string?,
	},
	elapsedSec: number,
	startedFromDay1: boolean
): { [number]: number }
	local totalsByUserId: { [number]: number } = {}
	local cleanElapsed = math.max(1, math.floor(elapsedSec))

	for _, player in players do
		if player.Parent == Players then
			local profile = SessionDataStore.getProfile(player)
			profile.Yen += endingDef.yenReward
			profile.CompletedRuns += 1
			profile.HighestDayCheckpoint = 7
			profile.UnlockedDayMax = 7
			profile.UnlockedEndings[endingDef.id] = true
			profile.EndingsUnlocked[endingDef.id] = true

			if endingDef.cosmeticReward and endingDef.cosmeticReward ~= "" then
				profile.Cosmetics.Owned[endingDef.cosmeticReward] = true
			end

			if startedFromDay1 and endingDef.id ~= "Bad" then
				if not profile.BestTimeSec or cleanElapsed < profile.BestTimeSec then
					profile.BestTimeSec = cleanElapsed
					if speedrunStore and not studioMemoryFallback and player:GetAttribute("StudioAdminUsed") ~= true then
						task.spawn(function()
							pcall(function()
								(speedrunStore :: OrderedDataStore):SetAsync(`speedrun_{player.UserId}`, cleanElapsed)
							end)
						end)
					end
				end
			end

			player:SetAttribute("Yen", profile.Yen)
			player:SetAttribute("HighestDayCheckpoint", profile.HighestDayCheckpoint)
			dirtyFlags[player.UserId] = true
			totalsByUserId[player.UserId] = profile.Yen

			SessionDataStore.savePlayer(player, false)
		end
	end

	return totalsByUserId
end

-- Resolves checkpoint spawn CFrame in Workspace.InunakiComplex.Checkpoints (Spawn_R01 / CP_1..CP_7 / R03)
function SessionDataStore.resolveCheckpointCFrame(day: number): CFrame
	local clamped = math.clamp(math.floor(day), 1, 7)
	local dayInfo = GameData.getDayInfo(clamped)
	local complex = Workspace:FindFirstChild("InunakiComplex")

	if complex then
		local checkpointsFolder = complex:FindFirstChild("Checkpoints")
		if checkpointsFolder then
			local candidates = if clamped == 1
				then { "Spawn_R01", "CP_1", "CP-1" }
				else { `CP_{clamped}`, `CP-{clamped}`, "CP_2", "Spawn_R01" }

			for _, name in candidates do
				local marker = checkpointsFolder:FindFirstChild(name)
				if marker then
					if marker:IsA("BasePart") then
						return marker.CFrame + Vector3.new(0, 3.5, 0)
					elseif marker:IsA("Model") then
						return marker:GetPivot() + Vector3.new(0, 3.5, 0)
					end
				end
			end
		end

		local roomsFolder = complex:FindFirstChild("Rooms")
		if roomsFolder then
			local roomModel = roomsFolder:FindFirstChild(dayInfo.spawnRoom)
			if roomModel then
				local anchor = roomModel:FindFirstChild("RoomAnchor", true)
				if anchor and anchor:IsA("BasePart") then
					return anchor.CFrame + Vector3.new(0, 3.5, 0)
				elseif roomModel:IsA("Model") then
					return roomModel:GetPivot() + Vector3.new(0, 3.5, 0)
				end
			end
		end
	end

	local roomDef = GameData.ROOMS[dayInfo.spawnRoom]
	local fallbackPos = if roomDef then roomDef.fallbackPos else Vector3.new(-130, 0.5, 64)
	return CFrame.new(fallbackPos + Vector3.new(0, 3.5, 0))
end

function SessionDataStore.teleportPlayerToCFrame(player: Player, targetCF: CFrame, indexOffset: number?)
	local character = player.Character
	if not character then
		return
	end
	local offset = indexOffset or 0
	local angle = offset * (math.pi / 2)
	local spread = if offset == 0 then Vector3.zero else Vector3.new(math.cos(angle) * 2.5, 0, math.sin(angle) * 2.5)
	character:PivotTo(targetCF + spread)
end

-- Serialize safe client-facing profile view
function SessionDataStore.getClientProfileSnapshot(player: Player): { [string]: any }
	local profile = SessionDataStore.getProfile(player)
	return {
		HighestDayCheckpoint = profile.HighestDayCheckpoint,
		Yen = profile.Yen,
		UnlockedEndings = table.clone(profile.UnlockedEndings),
		CollectedLore = table.clone(profile.CollectedLore),
		CompletedRuns = profile.CompletedRuns,
		Cosmetics = {
			Owned = table.clone(profile.Cosmetics.Owned),
			Equipped = table.clone(profile.Cosmetics.Equipped),
		},
		ComfortMode = profile.ComfortMode,
		SubtitleEnabled = profile.SubtitleEnabled,
		MasterVolume = profile.MasterVolume,
		BgmVolume = profile.BgmVolume,
		BestTimeSec = profile.BestTimeSec,
	}
end

game:BindToClose(function()
	if RunService:IsStudio() then
		SessionDataStore.saveAllPlayers(true)
		return
	end
	local doneCount = 0
	local allPlayers = Players:GetPlayers()
	local total = #allPlayers
	if total == 0 then
		return
	end
	for _, player in allPlayers do
		task.spawn(function()
			SessionDataStore.savePlayer(player, true)
			doneCount += 1
		end)
	end
	local deadline = os.clock() + 12
	while doneCount < total and os.clock() < deadline do
		task.wait(0.1)
	end
end)

return SessionDataStore
