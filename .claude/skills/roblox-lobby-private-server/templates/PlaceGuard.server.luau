--!strict
-- ServerScriptService/PlaceGuard.server.luau
-- Install in BOTH places (Lobby Start Place and Play Sub-Place).
-- Prevents Lobby and Play places from ever getting swapped, and blocks live public joins on Play.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local PlaceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PlaceConfig"))
local PlaceIdentity = require(ServerScriptService:WaitForChild("PlaceIdentity"))

local role = PlaceIdentity.role
assert(role == "LOBBY" or role == "PLAY", `[PlaceGuard] Invalid PlaceIdentity.role: {tostring(role)}`)

-- Lock 1: Verify Workspace ExpectedPlaceRole attribute matches PlaceIdentity.role
local expectedAttr = Workspace:GetAttribute("ExpectedPlaceRole")
if expectedAttr == nil then
	Workspace:SetAttribute("ExpectedPlaceRole", role)
else
	assert(
		expectedAttr == role,
		`[PlaceGuard] SWAP ERROR: Workspace ExpectedPlaceRole="{tostring(expectedAttr)}" disagrees with PlaceIdentity.role="{role}"!`
	)
end

local isStudio = RunService:IsStudio()
local isReservedServer = (game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0)
local isVipServer = (game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0)

ReplicatedStorage:SetAttribute("ActivePlaceRole", role)
ReplicatedStorage:SetAttribute("IsPrivatePlayServer", role == "PLAY" and (isReservedServer or isStudio))

-- Lock 2: Live PlaceId & Server-Type Verification
if not isStudio and game.PlaceId > 0 then
	if PlaceConfig.UNIVERSE_ID > 0 and game.GameId > 0 then
		assert(
			game.GameId == PlaceConfig.UNIVERSE_ID,
			`[PlaceGuard] GameId mismatch: got {game.GameId}, expected {PlaceConfig.UNIVERSE_ID}`
		)
	end

	if role == "LOBBY" then
		assert(
			PlaceConfig.isLobbyPlaceId(game.PlaceId),
			`[PlaceGuard] SWAP ERROR: LOBBY scripts are running on PlaceId {game.PlaceId}, expected LOBBY_PLACE_ID {PlaceConfig.LOBBY_PLACE_ID}!`
		)
		assert(
			not PlaceConfig.isPlayPlaceId(game.PlaceId),
			`[PlaceGuard] SWAP ERROR: LOBBY running on PLAY_PLACE_ID ({game.PlaceId})!`
		)
		if isReservedServer then
			error("[PlaceGuard] SWAP ERROR: LOBBY Start Place was launched as a Reserved Match Server!")
		end
	elseif role == "PLAY" then
		assert(
			PlaceConfig.isPlayPlaceId(game.PlaceId),
			`[PlaceGuard] SWAP ERROR: PLAY scripts are running on PlaceId {game.PlaceId}, expected a PLAY_PLACES ID!`
		)
		assert(
			not PlaceConfig.isLobbyPlaceId(game.PlaceId),
			`[PlaceGuard] SWAP ERROR: PLAY scripts were published onto LOBBY Start Place ({game.PlaceId})!`
		)
	end
else
	print(`[PlaceGuard] Studio mode active — verified local role={role} (PlaceId={game.PlaceId}). Live PrivateServer guard armed.`)
end

-- Lock 3: Enforce Private/Reserved Server ONLY for Play Sub-Place in live servers
local function redirectToLobby(player: Player, reason: string)
	warn(`[PlaceGuard] Redirecting {player.Name} to LOBBY ({PlaceConfig.LOBBY_PLACE_ID}): {reason}`)
	player:SetAttribute("RejectedPublicPlayJoin", true)

	if PlaceConfig.LOBBY_PLACE_ID <= 0 then
		player:Kick("Please join this game from the main Lobby server.")
		return
	end

	local ok, err = pcall(function()
		-- NEVER set ReservedServerId when returning to Lobby
		TeleportService:TeleportAsync(PlaceConfig.LOBBY_PLACE_ID, { player })
	end)
	if not ok then
		warn(`[PlaceGuard] Redirect teleport failed for {player.Name}: {err}`)
		player:Kick("Play areas are private match servers. Please join through the main Lobby.")
	end
end

local function isValidPlayArrival(player: Player): (boolean, string)
	local allowedPrivate = isReservedServer or (PlaceConfig.ALLOW_VIP_ON_PLAY and isVipServer)
	if not allowedPrivate then
		return false, "public server detected on PLAY sub-place (PrivateServerId empty)"
	end

	local joinData = player:GetJoinData()
	if type(joinData) ~= "table" then
		return false, "missing JoinData"
	end

	if game.GameId > 0 and joinData.SourceGameId ~= game.GameId then
		return false, `unauthorized SourceGameId {tostring(joinData.SourceGameId)}`
	end

	local sourcePlaceId = joinData.SourcePlaceId
	local validSource = type(sourcePlaceId) == "number"
		and (PlaceConfig.isLobbyPlaceId(sourcePlaceId) or PlaceConfig.isPlayPlaceId(sourcePlaceId))
	if not validSource then
		return false, `unauthorized SourcePlaceId {tostring(sourcePlaceId)}`
	end

	local teleportData = joinData.TeleportData
	if type(teleportData) == "table" then
		if teleportData.targetPlaceRole ~= nil and teleportData.targetPlaceRole ~= "PLAY" then
			return false, `wrong targetPlaceRole {tostring(teleportData.targetPlaceRole)}`
		end
		if isReservedServer and type(teleportData.reservedServerId) == "string" and teleportData.reservedServerId ~= "" then
			if teleportData.reservedServerId ~= game.PrivateServerId then
				return false, "reservedServerId mismatch"
			end
		end
	end

	return true, "ok"
end

if role == "PLAY" and not isStudio then
	local function checkPlayPlayer(player: Player)
		local ok, reason = isValidPlayArrival(player)
		if not ok then
			redirectToLobby(player, reason)
		end
	end

	Players.PlayerAdded:Connect(checkPlayPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(checkPlayPlayer, player)
	end
end
