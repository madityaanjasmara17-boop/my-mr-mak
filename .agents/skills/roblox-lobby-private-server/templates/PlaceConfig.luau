--!strict
-- ReplicatedStorage/Shared/PlaceConfig.luau
-- Single source of truth for Place IDs and server roles.
-- NEVER hardcode raw Place IDs in other scripts; always require this module.
-- RULE: Lobby is ALWAYS the Start Place (Main Server); Play is ALWAYS a Sub-Place (Reserved Private Server).

export type PlaceRole = "LOBBY" | "PLAY"

local PlaceConfig = {}

PlaceConfig.ROLES = table.freeze({
	LOBBY = "LOBBY" :: PlaceRole,
	PLAY = "PLAY" :: PlaceRole,
})

-- Replace 0s with your published Universe / Place IDs (matching assets/<game>/places.json).
PlaceConfig.UNIVERSE_ID = 0
PlaceConfig.LOBBY_PLACE_ID = 0 -- Start Place (Main Server = Public Lobby)
PlaceConfig.PLAY_PLACE_ID = 0 -- Primary Play Sub-Place (Reserved Private Server ONLY)

-- Add extra Play sub-places here if the game has multiple maps/modes/floors.
-- Every entry here MUST be a PLAY Sub-Place (never equal to LOBBY_PLACE_ID).
PlaceConfig.PLAY_PLACES = table.freeze({
	Main = PlaceConfig.PLAY_PLACE_ID,
})

-- Set true only if you explicitly sell/enable VIP servers on Play and want VIP joins allowed there.
-- Default false: Play accepts Reserved Private Servers (PrivateServerOwnerId == 0) ONLY.
PlaceConfig.ALLOW_VIP_ON_PLAY = false

function PlaceConfig.isLobbyPlaceId(placeId: number): boolean
	return placeId > 0 and placeId == PlaceConfig.LOBBY_PLACE_ID
end

function PlaceConfig.isPlayPlaceId(placeId: number): boolean
	if placeId <= 0 then
		return false
	end
	if placeId == PlaceConfig.PLAY_PLACE_ID then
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
	if mapKey and PlaceConfig.PLAY_PLACES[mapKey] and PlaceConfig.PLAY_PLACES[mapKey] > 0 then
		return PlaceConfig.PLAY_PLACES[mapKey]
	end
	return PlaceConfig.PLAY_PLACE_ID
end

function PlaceConfig.assertValid()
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
