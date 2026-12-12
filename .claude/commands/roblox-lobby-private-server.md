---
description: Split any Roblox game that has a Lobby and a Play Area so Start Place (Main Server) = Lobby and Sub-Place = Reserved Private Server, with anti-swap locks (/roblox-lobby-private-server <game>)
argument-hint: <game folder or place brief, e.g. "parasite-woods">
---

Run the `roblox-lobby-private-server` skill for: `$ARGUMENTS`

1. Read `.agents/skills/roblox-lobby-private-server/SKILL.md` and
   `references/creator-hub-multiplace.md`.
2. Ensure the Experience has **two separate Places** inside the same Universe:
   - **Start Place (Main Server) = `LOBBY`** (public joinable entry point, `ExpectedPlaceRole = "LOBBY"`, `PlaceIdentity.Lobby.luau`).
   - **Sub-Place = `PLAY`** (Reserved Private Server ONLY via `TeleportOptions.ReservedServerId = HttpService:GenerateGUID(false)`, Direct Access disabled in Creator Hub, `ExpectedPlaceRole = "PLAY"`, `PlaceIdentity.Play.luau`).
3. Install `PlaceConfig.luau` (`ReplicatedStorage/Shared`), the matching `PlaceIdentity`, `PlaceGuard.server.luau`, and `PrivatePlayTeleport.luau` (`ServerScriptService`) in both places, plus session-locked DataStore (`ProfileService`/`ProfileStore`) and the Studio-only admin panel (`roblox-gdd-ship`).
4. Before any Studio MCP write, verify `game.PlaceId` and `ExpectedPlaceRole` on the active Studio window so Lobby and Play can never get swapped.
5. Before publishing, pass the `StudioOnly` release gate (`0` items left) in **both** places and run `node .agents/skills/roblox-lobby-private-server/scripts/verify-places.mjs` on `assets/<game>/places.json` and the release manifests/place files.
