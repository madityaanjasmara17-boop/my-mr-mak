--!strict
-- ServerScriptService/PrivatePlayTeleport.luau
-- Centralized, swap-proof teleport module for Lobby <-> Reserved Private Play Servers.
-- NEVER call TeleportService:TeleportAsync directly in pad/UI/round scripts; always use this module.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local TeleportService = game:GetService("TeleportService")

local PlaceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PlaceConfig"))
local PlaceIdentity = require(ServerScriptService:WaitForChild("PlaceIdentity"))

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
local RETRY_DELAY_SECONDS = 2

local PrivatePlayTeleport = {}

local function filterConnectedPlayers(players: { Player }): { Player }
	local connected = {}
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
		return false, "No connected players to teleport"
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
			task.wait(RETRY_DELAY_SECONDS)
			remaining = filterConnectedPlayers(remaining)
			if #remaining == 0 then
				return false, "All players disconnected before retry"
			end
		end
	end

	return false, lastError
end

-- Teleports a solo player or party from LOBBY into a dedicated Reserved Private Server on PLAY.
function PrivatePlayTeleport.teleportPartyToPrivatePlay(
	players: { Player },
	request: PlayTeleportRequest?
): (boolean, string?)
	local req: PlayTeleportRequest = request or {}
	local activePlayers = filterConnectedPlayers(players)
	if #activePlayers == 0 then
		return false, "No connected players"
	end

	-- Anti-swap guard 1: caller role must be LOBBY (unless explicit multi-stage Play progression)
	if PlaceIdentity.role ~= PlaceConfig.ROLES.LOBBY and not req.allowStageAdvance then
		local msg = `[PrivatePlayTeleport] Refused Play teleport from role "{PlaceIdentity.role}" (expected LOBBY)`
		warn(msg)
		return false, msg
	end

	-- Anti-swap guard 2: target PlaceId must be a Play Sub-Place and NEVER LOBBY_PLACE_ID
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

	-- Create or reuse a ReservedServerId GUID (current Roblox API; do NOT mix ReservedServerAccessCode/ShouldReserveServer)
	local reservedServerId = if req.existingReservedServerId and req.existingReservedServerId ~= ""
		then req.existingReservedServerId
		else HttpService:GenerateGUID(false)

	local memberUserIds = {}
	for _, player in activePlayers do
		table.insert(memberUserIds, player.UserId)
	end

	local teleportOptions = Instance.new("TeleportOptions")
	teleportOptions.ReservedServerId = reservedServerId
	teleportOptions:SetTeleportData({
		sourcePlaceRole = PlaceIdentity.role,
		targetPlaceRole = PlaceConfig.ROLES.PLAY,
		reservedServerId = reservedServerId,
		partyLeaderUserId = req.partyLeaderUserId or activePlayers[1].UserId,
		partyMemberUserIds = memberUserIds,
		mapKey = req.mapKey or "Main",
		matchConfig = req.matchConfig or {},
		issuedAt = os.time(),
	})

	if req.onBeforeTeleport then
		for _, player in activePlayers do
			pcall(req.onBeforeTeleport, player)
		end
	end

	if RunService:IsStudio() then
		print(
			`[PrivatePlayTeleport][Studio Sim] Would teleport {#activePlayers} player(s) to PLAY PlaceId={targetPlaceId} ReservedServerId={reservedServerId}`
		)
		return true, reservedServerId
	end

	local ok, err = teleportWithRetry(targetPlaceId, activePlayers, teleportOptions)
	if not ok and req.onTeleportFailed then
		pcall(req.onTeleportFailed, activePlayers, err or "Teleport failed")
	end
	return ok, if ok then reservedServerId else err
end

-- Teleports players from PLAY back to the Public Main Server (LOBBY).
-- NEVER sets ReservedServerId so players always return to the shared public Lobby.
function PrivatePlayTeleport.teleportBackToLobby(
	players: { Player },
	request: ReturnLobbyRequest?
): (boolean, string?)
	local req: ReturnLobbyRequest = request or {}
	local activePlayers = filterConnectedPlayers(players)
	if #activePlayers == 0 then
		return false, "No connected players"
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
		print(`[PrivatePlayTeleport][Studio Sim] Would return {#activePlayers} player(s) to PUBLIC LOBBY PlaceId={lobbyPlaceId}`)
		return true, nil
	end

	local ok, err = teleportWithRetry(lobbyPlaceId, activePlayers, teleportOptions)
	if not ok and req.onTeleportFailed then
		pcall(req.onTeleportFailed, activePlayers, err or "Return teleport failed")
	end
	return ok, err
end

-- Helper hook so lobby queues can unlock pads if TeleportService emits TeleportInitFailed.
function PrivatePlayTeleport.onTeleportInitFailed(
	callback: (Player, Enum.TeleportResult, string) -> ()
): RBXScriptConnection
	return TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
		warn(`[PrivatePlayTeleport] TeleportInitFailed for {player.Name}: {teleportResult.Name} — {errorMessage}`)
		callback(player, teleportResult, errorMessage)
	end)
end

return PrivatePlayTeleport
