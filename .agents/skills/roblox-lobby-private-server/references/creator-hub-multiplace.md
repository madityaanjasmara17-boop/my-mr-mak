# Creator Hub & Multi-Place Setup Guide

Step-by-step guide for creating, configuring, verifying, and publishing a Roblox Experience with **Start Place = Lobby (Main Server)** and **Sub-Place = Play Area (Reserved Private Server)**.

---

## 1. Creating the Two Places in Roblox Studio

1. Open the **Lobby** project in Roblox Studio first (never start by publishing the Play map as the root place).
2. Publish the Lobby as the Experience's **Start Place**:
   - **File → Publish to Roblox** → Create new Experience (or overwrite your game's Start Place).
   - Name the place clearly, e.g. `<GameName> - Lobby (Main)`.
   - Record `game.GameId` (`universeId`) and `game.PlaceId` (`lobbyPlaceId`).
3. Create the **Play** sub-place inside the same Universe:
   - Open **View → Asset Manager → Places**.
   - Right-click inside **Places → Add New Place**.
   - Rename the new sub-place clearly, e.g. `<GameName> - Play (Private)`.
   - Right-click the new sub-place → **Copy Asset ID** (`playPlaceId`).
   - Confirm `lobbyPlaceId !== playPlaceId`!
4. Right-click `<GameName> - Play (Private)` in Asset Manager to open it in its **own** Studio window.
5. Save `assets/<game>/places.json` immediately (from `templates/places.example.json`) and update `ReplicatedStorage/Shared/PlaceConfig.luau` in **both** places.

---

## 2. Setting `ExpectedPlaceRole` & Studio Verification

In **Lobby Studio window** (`game.PlaceId == lobbyPlaceId`), run via Studio MCP `execute_luau`:

```luau
workspace:SetAttribute("ExpectedPlaceRole", "LOBBY")
return {
    placeId = game.PlaceId,
    gameId = game.GameId,
    role = workspace:GetAttribute("ExpectedPlaceRole"),
}
```

In **Play Studio window** (`game.PlaceId == playPlaceId`), run via Studio MCP `execute_luau`:

```luau
workspace:SetAttribute("ExpectedPlaceRole", "PLAY")
return {
    placeId = game.PlaceId,
    gameId = game.GameId,
    role = workspace:GetAttribute("ExpectedPlaceRole"),
}
```

**Before ANY subsequent `execute_luau`, `multi_edit`, or publish**, run a quick read-only check on the active Studio window (`return { placeId = game.PlaceId, name = game.Name, role = workspace:GetAttribute("ExpectedPlaceRole") }`) so edits never land in the wrong place!

---

## 3. Creator Dashboard Access Control (Stop Direct Public Joins on Play)

In Roblox Creator Hub (`https://create.roblox.com`) via AdFree Browser:

1. Open **Creations → `<Your Experience>` → Audience → Access Settings** (or Place settings for each place).
2. **Start Place (`LOBBY`):**
   - Keep **Direct Access** enabled / public so players joining from the Roblox Experience page always enter the **Main Lobby Server**.
   - Optional: enable **Private Servers (VIP Servers)** on the Experience if you want friends to buy/use free private Lobby servers; `PlaceGuard` allows player VIP servers (`PrivateServerOwnerId ~= 0`) on Lobby while still spinning up isolated `ReservedServerId` instances (`PrivateServerOwnerId == 0`) when launching into the Play Sub-Place.
3. **Play Sub-Place (`PLAY`):**
   - Configure **Direct Access Control** on the Play Sub-Place so players **cannot** directly deep-link or "Join Friend" into a public Play server from the website (teleport-only entry from within the Experience).
   - Keep `PlaceGuard.server.luau` active in the Play Sub-Place as a hard runtime fallback: anyone arriving without `game.PrivateServerId ~= ""` in a live server is teleported straight back to `PlaceConfig.LOBBY_PLACE_ID`.

---

## 4. Dual-Place Release Manifests (`release.json` + `release-play.json`)

Because `scripts/roblox-release.mjs` operates on one `placeId` per manifest:

- `assets/<game>/release.json` holds `universeId`, `placeId: <lobbyPlaceId>`, `experience`, `gamePasses`, and `developerProducts`.
- `assets/<game>/release-play.json` holds `universeId`, `placeId: <playPlaceId>` (used only if publishing `Play.rbxlx` via Open Cloud).
- `assets/<game>/places.json` links both and is checked by `verify-places.mjs` before publishing:

```bash
node .agents/skills/roblox-lobby-private-server/scripts/verify-places.mjs \
  assets/<game>/places.json \
  --release assets/<game>/release.json \
  --release-play assets/<game>/release-play.json
```

If publishing `.rbxlx` files, also pass `--lobby assets/<game>/Lobby.rbxlx --play assets/<game>/Play.rbxlx` so the script checks XML `ExpectedPlaceRole` attributes and ensures zero `STUDIO_ONLY_ADMIN_PANEL` markers in either file.

---

## 5. Studio Playtest vs Live Testing

- **In Roblox Studio (`start_stop_play`):**
  - `TeleportService:TeleportAsync` cannot switch places inside Studio.
  - `PrivatePlayTeleport.luau` detects `RunService:IsStudio()`, runs all anti-swap assertions (`role == "LOBBY"`, `targetPlaceId == PLAY_PLACE_ID`, `targetPlaceId ~= LOBBY_PLACE_ID`), generates a real GUID for `ReservedServerId`, logs `[PrivatePlayTeleport][Studio Sim]`, and triggers an optional Studio debug callback so pad countdowns and UI transitions can still be verified end-to-end.
  - Open and playtest **Play Studio window** directly (`start_stop_play`) as well: `PlaceGuard.server.luau` detects Studio mode and lets you test spawning, monsters/gameplay, tutorial/admin commands, and the Return-to-Lobby trigger (`[PrivatePlayTeleport][Studio Sim] Return -> LOBBY_PLACE_ID`).
- **On Published Live Servers:**
  - Verify **Experience Version History** for **both** places (`LOBBY` Start Place and `PLAY` Sub-Place) shows the latest published versions.
  - Confirm joining from the Experience Play button lands in **Lobby** (`game.PlaceId == lobbyPlaceId`, `game.PrivateServerId == ""`), starting a solo/party run teleports to **Play** (`game.PlaceId == playPlaceId`, `game.PrivateServerId ~= ""`, `game.PrivateServerOwnerId == 0`), and returning lands back in **Lobby** (`game.PlaceId == lobbyPlaceId`, `game.PrivateServerId == ""`).
