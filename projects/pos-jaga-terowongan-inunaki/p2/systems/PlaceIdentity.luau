--!strict
-- ServerScriptService/InunakiServer/PlaceIdentity.luau
-- Dedicated identity marker for Place 2 (PLAY Sub-Place / Reserved Private Server ONLY).
-- NEVER install this module inside ReplicatedStorage or the Lobby Start Place.
-- PLACE_ROLE_MARKER: PLAY

export type PlaceIdentity = {
	role: "LOBBY" | "PLAY",
	placeKey: string,
	placeCode: string,
	placeName: string,
	isStartPlace: boolean,
}

local PlaceIdentity: PlaceIdentity = {
	role = "PLAY",
	placeKey = "Main",
	placeCode = "P2",
	placeName = "Kompleks Terowongan Lama Inunaki",
	isStartPlace = false,
}

return table.freeze(PlaceIdentity)
