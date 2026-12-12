--!strict
-- ServerScriptService/InunakiServer/PlaceGuard.server.luau
-- Anti-Swap Runtime Guard & Reserved Private Server Enforcer for Place 2 (PLAY).
-- Enforces all 5 anti-swap locks so P1 (Lobby) and P2 (Gameplay) can never be swapped,
-- and prevents unauthorized direct public joins onto Place 2 outside Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("InunakiShared")
local ServerFolder = ServerScriptService:WaitForChild("InunakiServer")

local PlaceConfig = require(SharedFolder:WaitForChild("PlaceConfig"))
local PlaceIdentity = require(ServerFolder:WaitForChild("PlaceIdentity"))
local PrivatePlayTeleport = require(ServerFolder:WaitForChild("PrivatePlayTeleport"))

local role = PlaceIdentity.role
assert(role == "PLAY", `[PlaceGuard] SWAP ERROR: Expected PlaceIdentity.role == "PLAY", got "{tostring(role)}"!`)

-- Anti-Swap Lock 1: Verify and stamp Workspace & ServerStorage role attributes
local function assertOrStampRoleAttribute(container: Instance, attrName: string, expected: string)
	local existing = container:GetAttribute(attrName)
	if existing == nil then
		container:SetAttribute(attrName, expected)
	else
		assert(
			existing == expected,
			`[PlaceGuard] SWAP ERROR: {container.Name}.{attrName}="{tostring(existing)}" disagrees with expected "{expected}"!`
		)
	end
end

assertOrStampRoleAttribute(Workspace, "PlaceIdentity", role)
assertOrStampRoleAttribute(Workspace, "ExpectedPlaceRole", role)
assertOrStampRoleAttribute(ServerStorage, "PlaceIdentity", role)
assertOrStampRoleAttribute(ServerStorage, "ExpectedPlaceRole", role)

local isStudio = RunService:IsStudio()
local isReservedServer = (game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0)
local isVipServer = (game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0)

ReplicatedStorage:SetAttribute("ActivePlaceRole", role)
ReplicatedStorage:SetAttribute("PlaceIdentity", role)
ReplicatedStorage:SetAttribute("IsPrivatePlayServer", isReservedServer or isStudio)

-- Anti-Swap Lock 2: Live UniverseId & PlaceId verification
if not isStudio and game.PlaceId > 0 then
	if PlaceConfig.UNIVERSE_ID > 0 and game.GameId > 0 then
		assert(
			game.GameId == PlaceConfig.UNIVERSE_ID,
			`[PlaceGuard] GameId mismatch: got {game.GameId}, expected {PlaceConfig.UNIVERSE_ID}`
		)
	end

	assert(
		PlaceConfig.isPlayPlaceId(game.PlaceId),
		`[PlaceGuard] SWAP ERROR: PLAY scripts are running on PlaceId {game.PlaceId}, expected PLAY_PLACE_ID {PlaceConfig.PLAY_PLACE_ID}!`
	)
	assert(
		not PlaceConfig.isLobbyPlaceId(game.PlaceId),
		`[PlaceGuard] SWAP ERROR: PLAY scripts were published onto LOBBY Start Place ({game.PlaceId})!`
	)
else
	print(
		`[PlaceGuard] Studio mode active — verified P2 role="{role}" (PlaceId={game.PlaceId}, ExpectedPlayId={PlaceConfig.PLAY_PLACE_ID}). Live ReservedServer guard armed.`
	)
end

-- Anti-Swap Lock 3: Redirect direct public joins back to Lobby Start Place
local function redirectToLobby(player: Player, reason: string)
	warn(`[PlaceGuard] Rejecting {player.Name} ({player.UserId}) from Place 2: {reason}`)
	player:SetAttribute("RejectedPublicPlayJoin", true)

	if PlaceConfig.LOBBY_PLACE_ID <= 0 then
		player:Kick("Area Terowongan Inunaki hanya dapat dimasuki melalui Lobby Pos Induk (Server Privat Party).")
		return
	end

	local ok, err = PrivatePlayTeleport.teleportBackToLobby({ player }, {
		summary = {
			redirectReason = reason,
			fromPlaceRole = "PLAY",
		},
	})
	if not ok then
		warn(`[PlaceGuard] Redirect to Lobby failed for {player.Name}: {tostring(err)}`)
		player:Kick("Area Terowongan Inunaki hanya dapat dimasuki melalui Lobby Pos Induk. Silakan bergabung dari halaman utama game.")
	end
end

local function validatePlayArrival(player: Player): (boolean, string)
	local allowedPrivate = isReservedServer or (PlaceConfig.ALLOW_VIP_ON_PLAY and isVipServer)
	if not allowedPrivate then
		return false, "public server detected on PLAY sub-place (PrivateServerId empty or unauthorized VIP)"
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

if not isStudio then
	local function checkPlayer(player: Player)
		local ok, reason = validatePlayArrival(player)
		if not ok then
			redirectToLobby(player, reason)
		end
	end

	Players.PlayerAdded:Connect(checkPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(checkPlayer, player)
	end
end
