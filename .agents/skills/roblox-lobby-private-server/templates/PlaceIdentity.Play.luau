--!strict
-- ServerScriptService/PlaceIdentity.luau (for every PLAY Sub-Place / Reserved Private Server ONLY)
-- Install this file in Play's ServerScriptService as "PlaceIdentity" (never in ReplicatedStorage/Shared).
-- PLACE_ROLE_MARKER: PLAY

export type PlaceIdentity = {
	role: "LOBBY" | "PLAY",
	placeKey: string,
	isStartPlace: boolean,
}

local PlaceIdentity: PlaceIdentity = {
	role = "PLAY",
	placeKey = "Main", -- Match key in PlaceConfig.PLAY_PLACES if multiple Play maps exist
	isStartPlace = false,
}

return table.freeze(PlaceIdentity)
