--!strict
-- ServerScriptService/InunakiServer/PrivatePlayTeleport.luau
-- Centralized, swap-proof teleport module for Lobby (Public Start Place) <-> Play (Reserved Private Server).
-- All Return-to-Lobby and Play-Again teleports MUST route through this module.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local TeleportService = game:GetService("TeleportService")

local SharedFolder = ReplicatedStorage:WaitForChild("InunakiShared")
local ServerFolder = ServerScriptService:WaitForChild("InunakiServer")

local PlaceConfig = require(SharedFolder:WaitForChild("PlaceConfig"))
local PlaceIdentity = require(ServerFolder:WaitForChild("PlaceIdentity"))

export type PlayTeleportRequest = {
	mapKey: string?,
	partyLeaderUserId: number?,
	matchConfig: { [string]: any }?,
	allowStageAdvance: boolean?,
	existingReservedServerId: string?,
	onBeforeTeleport: ((Player) -> ())?,
	onTeleportFailed: (({ Player }, string) -> ())?,
}

export type ReturnLobbyRequest = {
	summary: { [string]: any }?,
	onBeforeTeleport: ((Player) -> ())?,
	onTeleportFailed: (({ Player }, string) -> ())?,
}

local MAX_RETRIES = 3
local RETRY_BACKOFF_SECONDS = { 2, 4, 6 }

local PrivatePlayTeleport = {}

local function filterConnectedPlayers(players: { Player }): { Player }
	local connected: { Player } = {}
	for _, player in players do
		if player and player.Parent == Players then
			table.insert(connected, player)
		end
	end
	return connected
end

local function teleportWithRetry(
	targetPlaceId: number,
	players: { Player },
	options: TeleportOptions?
): (boolean, string?)
	local remaining = filterConnectedPlayers(players)
	if #remaining == 0 then
		return false, "Tidak ada pemain aktif untuk teleport."
	end

	local lastError: string? = nil
	for attempt = 1, MAX_RETRIES do
		local ok, result = pcall(function()
			return TeleportService:TeleportAsync(targetPlaceId, remaining, options)
		end)
		if ok then
			return true, nil
		end

		lastError = tostring(result)
		warn(`[PrivatePlayTeleport] Attempt {attempt}/{MAX_RETRIES} to PlaceId {targetPlaceId} failed: {lastError}`)

		if attempt < MAX_RETRIES then
			local delaySec = RETRY_BACKOFF_SECONDS[attempt] or 2
			task.wait(delaySec)
			remaining = filterConnectedPlayers(remaining)
			if #remaining == 0 then
				return false, "Semua pemain keluar sebelum percobaan ulang teleport."
			end
		end
	end

	return false, lastError
end

-- Launches a fresh Reserved Private Server on Place 2 (used for PlayAgain or Lobby dispatch).
-- Uses modern TeleportOptions.ReservedServerId = HttpService:GenerateGUID(false) ONLY.
function PrivatePlayTeleport.teleportPartyToPrivatePlay(
	players: { Player },
	request: PlayTeleportRequest?
): (boolean, string?)
	local req: PlayTeleportRequest = request or {}
	local activePlayers = filterConnectedPlayers(players)
	if #activePlayers == 0 then
		return false, "Tidak ada pemain aktif."
	end

	-- Anti-swap guard 1: require LOBBY role unless explicitly advancing/restarting a match from PLAY
	if PlaceIdentity.role ~= PlaceConfig.ROLES.LOBBY and not req.allowStageAdvance then
		local msg = `[PrivatePlayTeleport] Refused Play teleport from role "{PlaceIdentity.role}" (expected LOBBY or allowStageAdvance)`
		warn(msg)
		return false, msg
	end

	-- Anti-swap guard 2: target MUST be PLAY_PLACE_ID and NEVER LOBBY_PLACE_ID
	local targetPlaceId = PlaceConfig.getPlayPlaceId(req.mapKey)
	if not RunService:IsStudio() then
		assert(targetPlaceId > 0, "[PrivatePlayTeleport] PLAY_PLACE_ID is not configured in PlaceConfig!")
		assert(
			not PlaceConfig.isLobbyPlaceId(targetPlaceId),
			"[PrivatePlayTeleport] SWAP ERROR: Attempted to launch Private Play Server on LOBBY_PLACE_ID!"
		)
		assert(
			PlaceConfig.isPlayPlaceId(targetPlaceId),
			`[PrivatePlayTeleport] Target PlaceId {targetPlaceId} is not registered in PlaceConfig.PLAY_PLACES!`
		)
	end

	local reservedServerId = if req.existingReservedServerId and req.existingReservedServerId ~= ""
		then req.existingReservedServerId
		else HttpService:GenerateGUID(false)

	local memberUserIds: { number } = {}
	for _, player in activePlayers do
		table.insert(memberUserIds, player.UserId)
	end

	local matchConfig = req.matchConfig or {}
	local startDay = if type(matchConfig.startDay) == "number" then matchConfig.startDay else 1

	local teleportOptions = Instance.new("TeleportOptions")
	teleportOptions.ReservedServerId = reservedServerId
	teleportOptions:SetTeleportData({
		sourcePlaceRole = PlaceIdentity.role,
		targetPlaceRole = PlaceConfig.ROLES.PLAY,
		reservedServerId = reservedServerId,
		partyLeaderId = req.partyLeaderUserId or activePlayers[1].UserId,
		partyLeaderUserId = req.partyLeaderUserId or activePlayers[1].UserId,
		partyMembers = memberUserIds,
		partyMemberUserIds = memberUserIds,
		startDay = startDay,
		difficultyScale = #activePlayers,
		mapKey = req.mapKey or "Main",
		matchConfig = matchConfig,
		issuedAt = os.time(),
	})

	if req.onBeforeTeleport then
		for _, player in activePlayers do
			pcall(req.onBeforeTeleport, player)
		end
	end

	if RunService:IsStudio() then
		print(
			`[PrivatePlayTeleport][Studio Sim] Simulated fresh ReservedServer teleport for {#activePlayers} player(s) -> PLAY PlaceId={targetPlaceId} ReservedServerId={reservedServerId}`
		)
		return true, reservedServerId
	end

	local ok, err = teleportWithRetry(targetPlaceId, activePlayers, teleportOptions)
	if not ok and req.onTeleportFailed then
		pcall(req.onTeleportFailed, activePlayers, err or "Teleport gagal")
	end
	return ok, if ok then reservedServerId else err
end

-- Returns players from Place 2 (PLAY) back to Place 1 (PUBLIC LOBBY Start Place).
-- NEVER sets ReservedServerId so players always rejoin the public social Lobby.
function PrivatePlayTeleport.teleportBackToLobby(
	players: { Player },
	request: ReturnLobbyRequest?
): (boolean, string?)
	local req: ReturnLobbyRequest = request or {}
	local activePlayers = filterConnectedPlayers(players)
	if #activePlayers == 0 then
		return false, "Tidak ada pemain aktif."
	end

	local lobbyPlaceId = PlaceConfig.LOBBY_PLACE_ID
	if not RunService:IsStudio() then
		assert(lobbyPlaceId > 0, "[PrivatePlayTeleport] LOBBY_PLACE_ID is not configured in PlaceConfig!")
		assert(
			PlaceConfig.isLobbyPlaceId(lobbyPlaceId) and not PlaceConfig.isPlayPlaceId(lobbyPlaceId),
			`[PrivatePlayTeleport] SWAP ERROR: Invalid LOBBY_PLACE_ID {lobbyPlaceId}`
		)
	end

	local teleportOptions = Instance.new("TeleportOptions")
	-- CRITICAL ANTI-SWAP RULE: NEVER set teleportOptions.ReservedServerId when returning to LOBBY!
	teleportOptions:SetTeleportData({
		sourcePlaceRole = PlaceIdentity.role,
		targetPlaceRole = PlaceConfig.ROLES.LOBBY,
		summary = req.summary or {},
		issuedAt = os.time(),
	})

	if req.onBeforeTeleport then
		for _, player in activePlayers do
			pcall(req.onBeforeTeleport, player)
		end
	end

	if RunService:IsStudio() then
		print(
			`[PrivatePlayTeleport][Studio Sim] Simulated Return-to-Lobby for {#activePlayers} player(s) -> PUBLIC LOBBY PlaceId={lobbyPlaceId}`
		)
		return true, nil
	end

	local ok, err = teleportWithRetry(lobbyPlaceId, activePlayers, teleportOptions)
	if not ok and req.onTeleportFailed then
		pcall(req.onTeleportFailed, activePlayers, err or "Gagal kembali ke Lobby")
	end
	return ok, err
end

function PrivatePlayTeleport.onTeleportInitFailed(
	callback: (Player, Enum.TeleportResult, string) -> ()
): RBXScriptConnection
	return TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
		warn(`[PrivatePlayTeleport] TeleportInitFailed for {player.Name}: {teleportResult.Name} — {errorMessage}`)
		callback(player, teleportResult, errorMessage)
	end)
end

return PrivatePlayTeleport
