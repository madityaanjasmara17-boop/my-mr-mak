--!strict
-- ReplicatedStorage/InunakiShared/PlaceConfig.luau
-- Single source of truth for Place IDs and anti-swap server roles for
-- "Pos Jaga: Terowongan Inunaki" (Place 2: Kompleks Terowongan Lama Inunaki).
-- RULE: Lobby (P1) is ALWAYS the Start Place (Main Public Server).
--       Play  (P2) is ALWAYS a Sub-Place (Reserved Private Server ONLY).

export type PlaceRole = "LOBBY" | "PLAY"

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlaceConfig = {}

PlaceConfig.ROLES = table.freeze({
	LOBBY = "LOBBY" :: PlaceRole,
	PLAY = "PLAY" :: PlaceRole,
})

-- Canonical verified Universe & Place IDs (synced with projects/pos-jaga-terowongan-inunaki/places.json & AssetIds.luau)
PlaceConfig.UNIVERSE_ID = 10782067917
PlaceConfig.UniverseId = 10782067917
PlaceConfig.LOBBY_PLACE_ID = 98727808635834 -- P1 Start Place (LOBBY, Public Social Hub)
PlaceConfig.PLAY_PLACE_ID = 78528422610752 -- P2 Sub-Place (PLAY, Reserved Private Server ONLY)

-- Optional dynamic verification/fallback against ReplicatedStorage.InunakiShared.AssetIds (top-level keys)
do
	local sharedFolder = ReplicatedStorage:FindFirstChild("InunakiShared")
	local assetIdsModule = if sharedFolder then sharedFolder:FindFirstChild("AssetIds") else nil
	if assetIdsModule and assetIdsModule:IsA("ModuleScript") then
		local ok, assetIds = pcall(require, assetIdsModule)
		if ok and type(assetIds) == "table" then
			local a = assetIds :: any
			if PlaceConfig.LOBBY_PLACE_ID == 0 then
				if type(a.LobbyPlaceId) == "number" and a.LobbyPlaceId > 0 then
					PlaceConfig.LOBBY_PLACE_ID = a.LobbyPlaceId
				elseif type(a.Places) == "table" and type(a.Places.LobbyPlaceId) == "number" and a.Places.LobbyPlaceId > 0 then
					PlaceConfig.LOBBY_PLACE_ID = a.Places.LobbyPlaceId
				end
			elseif type(a.LobbyPlaceId) == "number" and a.LobbyPlaceId > 0 then
				assert(
					a.LobbyPlaceId == PlaceConfig.LOBBY_PLACE_ID,
					`[PlaceConfig] SWAP ERROR: AssetIds.LobbyPlaceId ({a.LobbyPlaceId}) disagrees with PlaceConfig.LOBBY_PLACE_ID ({PlaceConfig.LOBBY_PLACE_ID})!`
				)
			end
			if PlaceConfig.PLAY_PLACE_ID == 0 then
				if type(a.PlayPlaceId) == "number" and a.PlayPlaceId > 0 then
					PlaceConfig.PLAY_PLACE_ID = a.PlayPlaceId
				elseif type(a.Places) == "table" and type(a.Places.PlayPlaceId) == "number" and a.Places.PlayPlaceId > 0 then
					PlaceConfig.PLAY_PLACE_ID = a.Places.PlayPlaceId
				end
			elseif type(a.PlayPlaceId) == "number" and a.PlayPlaceId > 0 then
				assert(
					a.PlayPlaceId == PlaceConfig.PLAY_PLACE_ID,
					`[PlaceConfig] SWAP ERROR: AssetIds.PlayPlaceId ({a.PlayPlaceId}) disagrees with PlaceConfig.PLAY_PLACE_ID ({PlaceConfig.PLAY_PLACE_ID})!`
				)
			end
			if type(a.UniverseId) == "number" and a.UniverseId > 0 then
				assert(
					a.UniverseId == PlaceConfig.UNIVERSE_ID,
					`[PlaceConfig] UniverseId mismatch: AssetIds ({a.UniverseId}) vs PlaceConfig ({PlaceConfig.UNIVERSE_ID})!`
				)
			end
		end
	end
end

-- Place 2 Identity Markers (Anti-Swap Lock)
PlaceConfig.PlaceIdentity = "PLAY" :: PlaceRole
PlaceConfig.ExpectedPlaceRole = "PLAY" :: PlaceRole

-- Registered Play Sub-Places (NEVER equal to LOBBY_PLACE_ID)
PlaceConfig.PLAY_PLACES = table.freeze({
	Main = PlaceConfig.PLAY_PLACE_ID,
	P2 = PlaceConfig.PLAY_PLACE_ID,
})

-- Play Sub-Place accepts Reserved Private Servers (PrivateServerOwnerId == 0) ONLY.
PlaceConfig.ALLOW_VIP_ON_PLAY = false

function PlaceConfig.isLobbyPlaceId(placeId: number): boolean
	return placeId > 0 and PlaceConfig.LOBBY_PLACE_ID > 0 and placeId == PlaceConfig.LOBBY_PLACE_ID
end

function PlaceConfig.isPlayPlaceId(placeId: number): boolean
	if placeId <= 0 then
		return false
	end
	if PlaceConfig.PLAY_PLACE_ID > 0 and placeId == PlaceConfig.PLAY_PLACE_ID then
		return true
	end
	for _, id in PlaceConfig.PLAY_PLACES do
		if id > 0 and id == placeId then
			return true
		end
	end
	return false
end

function PlaceConfig.getPlayPlaceId(mapKey: string?): number
	if mapKey then
		local mapped = (PlaceConfig.PLAY_PLACES :: { [string]: number })[mapKey]
		if mapped and mapped > 0 then
			return mapped
		end
	end
	return PlaceConfig.PLAY_PLACE_ID
end

function PlaceConfig.assertValid()
	assert(
		PlaceConfig.PlaceIdentity == "PLAY" and PlaceConfig.ExpectedPlaceRole == "PLAY",
		"[PlaceConfig] SWAP ERROR: Place 2 PlaceConfig identity must be PLAY!"
	)
	if PlaceConfig.LOBBY_PLACE_ID > 0 and PlaceConfig.PLAY_PLACE_ID > 0 then
		assert(
			PlaceConfig.LOBBY_PLACE_ID ~= PlaceConfig.PLAY_PLACE_ID,
			"[PlaceConfig] SWAP ERROR: LOBBY_PLACE_ID and PLAY_PLACE_ID must be different places!"
		)
	end
	for key, playId in PlaceConfig.PLAY_PLACES do
		if playId > 0 and PlaceConfig.LOBBY_PLACE_ID > 0 then
			assert(
				playId ~= PlaceConfig.LOBBY_PLACE_ID,
				`[PlaceConfig] SWAP ERROR: PLAY_PLACES["{key}"] cannot equal LOBBY_PLACE_ID!`
			)
		end
	end
end

PlaceConfig.assertValid()

return table.freeze(PlaceConfig)
