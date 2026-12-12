--!strict
-- ServerScriptService/PlaceIdentity.luau (for the LOBBY Start Place / Main Server ONLY)
-- Install this file in Lobby's ServerScriptService as "PlaceIdentity" (never in ReplicatedStorage/Shared).
-- PLACE_ROLE_MARKER: LOBBY

export type PlaceIdentity = {
	role: "LOBBY" | "PLAY",
	placeKey: string,
	isStartPlace: boolean,
}

local PlaceIdentity: PlaceIdentity = {
	role = "LOBBY",
	placeKey = "Lobby",
	isStartPlace = true,
}

return table.freeze(PlaceIdentity)
