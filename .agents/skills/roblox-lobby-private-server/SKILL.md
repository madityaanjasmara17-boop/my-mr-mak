---
name: roblox-lobby-private-server
description: >-
  Mandatory whenever a Roblox game has BOTH a lobby/hub and a separate play
  area ("ada lobby dan tempat main", party/tent/queue lobby, expedition/match/
  arena/dungeon/map sub-place), even when the user does not mention private
  servers, sub-places, or ReservedServer. Automatically configures the Main
  Server (Start Place) as the LOBBY and every Play Area as a separate Sub-Place
  running exclusively inside a Reserved Private Server, with five anti-swap
  ("jangan sampai ketukar") locks across config, runtime guards, teleports,
  Studio MCP edits, and publishing. Overrides single-place defaults in
  roblox-game while staying aligned with roblox-gdd-ship.
card-type: game
---

# Roblox Lobby (Main Server) + Play Area (Private Server) — Anti-Swap Architecture

Whenever a Roblox game has **both a lobby and a play area** ("ada lobby dan tempat main"), apply this architecture **automatically**, without waiting for the user to ask for sub-places or `ReservedServer`:

- **Main Server (Start Place) = `LOBBY` ONLY** — public, directly joinable from the Roblox game page.
- **Play Area (Sub-Place) = `PLAY` ONLY** — separate Sub-Place inside the same Universe, entered **exclusively via a Reserved Private Server** (`TeleportOptions.ReservedServerId`).
- **Never combine them in one public play server, and never swap them ("jangan sampai ketukar").**

Read alongside [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md) (instant playable spawn, tutorial, Studio-only admin panel, release), [roblox-game](../roblox-game/SKILL.md) (Roblox-native R6/R15 design, security, ProfileService), [roblox-npc-only](../roblox-npc-only/SKILL.md) (100% Studio assets), and [roblox-npc-map-design](../roblox-npc-map-design/SKILL.md).

---

## 0. When This Skill Triggers vs `roblox-gdd-ship`

| Situation | Rule |
|---|---|
| User did **not** ask for a lobby / hub / queue room | Follow [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md) §1: **no lobby**; spawn directly into play. |
| User **did** ask for a lobby + play area (or the GDD/brief has a lobby/camp/tents/queue/elevator leading to an expedition, match, arena, floor, or survival map) | **This skill is mandatory.** Keep the Lobby itself instant-entry (no title menu blocking spawn inside the Lobby), split Lobby (`Start Place`) and Play (`Sub-Place`), and enforce Reserved Private Servers for every Play run. |

**Multi-play maps:** If the game has multiple Play maps, difficulties, or floors (e.g. Forest, Hospital, Boss Floor), **every** Play map is a Sub-Place with `role = "PLAY"` and `requireReservedServer = true`. There is still only **one** Start Place (`LOBBY`).

---

## 1. Canonical Role Separation (NEVER Swap)

| Property | Main Server (`LOBBY`) | Play Server (`PLAY`) |
|---|---|---|
| **Roblox Place Type** | **Start Place** (`isStartPlace = true`) | **Sub-Place** (`isStartPlace = false`, created in Studio Asset Manager → Places) |
| **Server Mode** | Public Main Server (player VIP servers allowed if enabled; **never** reserved via matchmaking `ReservedServerId`) | **Reserved Private Server ONLY** (`TeleportOptions.ReservedServerId = HttpService:GenerateGUID(false)`) |
| **Runtime Server Check** | `PrivateServerOwnerId == 0` requires `PrivateServerId == ""` | Live server requires `PrivateServerId ~= ""` and `PrivateServerOwnerId == 0` |
| **Direct Website / Friend Join** | **Allowed** (main Experience Play button) | **Disabled** in Creator Dashboard Direct Access + **redirected to Lobby** by `PlaceGuard` |
| **Workspace Attribute** | `ExpectedPlaceRole = "LOBBY"` | `ExpectedPlaceRole = "PLAY"` |
| **PlaceIdentity Module** | `role = "LOBBY"` | `role = "PLAY"` |
| **Source Folder** | `projects/<game>/lobby/` (+ `shared/`) | `projects/<game>/play/` (+ `shared/`) |
| **Release Manifest** | `assets/<game>/release.json` (`placeId` = `lobbyPlaceId`) | `assets/<game>/release-play.json` (`placeId` = `playPlaceId`) |
| **Teleport Direction** | Teleports party → `PLAY_PLACE_ID` **with `ReservedServerId`** | Teleports finishers → `LOBBY_PLACE_ID` **WITHOUT `ReservedServerId`** |

**Hard rules (zero exceptions):**
1. **Never publish the Play world to the Start Place**, and never publish the Lobby world to a Play Sub-Place.
2. **Never teleport to a Play Sub-Place without `TeleportOptions.ReservedServerId`** — otherwise parties mix in public Play servers.
3. **Never set `ReservedServerId` when returning to the Lobby** — otherwise returning players get stranded alone in a private copy of the Lobby.
4. **One player is enough (`roblox-gdd-ship` kept):** A solo player in the Lobby MUST be able to enter a party pad/zone or press "Start Solo" and launch their own Private Play Server immediately without waiting for other players.

---

## 2. Five Anti-Swap ("Anti-Ketukar") Locks

Build all five locks into every Lobby + Play project using the files in `templates/` and `scripts/`:

### Lock 1 — Single Source of Truth (`PlaceConfig.luau` + `places.json`)
- Store `LOBBY_PLACE_ID` and `PLAY_PLACE_ID` (and optional `PLAY_PLACES` map) **only** in `ReplicatedStorage/Shared/PlaceConfig.luau` and `assets/<game>/places.json`.
- **Never** hardcode raw Place IDs in pad scripts, UI scripts, or end-of-round scripts.
- `PlaceConfig` asserts at require time (when IDs are populated `> 0`) that `LOBBY_PLACE_ID ~= PLAY_PLACE_ID` and no Play ID equals `LOBBY_PLACE_ID`.

### Lock 2 — Immutable Per-Place Identity (`PlaceIdentity.Lobby.luau` / `PlaceIdentity.Play.luau` + `Workspace` Attribute)
- Every place sets `Workspace:SetAttribute("ExpectedPlaceRole", "LOBBY" | "PLAY")` in Edit mode AND has its own `ServerScriptService/PlaceIdentity.luau`:
  - Lobby Start Place uses `templates/PlaceIdentity.Lobby.luau` (`-- PLACE_ROLE_MARKER: LOBBY`, `role = "LOBBY"`, `isStartPlace = true`).
  - Play Sub-Place uses `templates/PlaceIdentity.Play.luau` (`-- PLACE_ROLE_MARKER: PLAY`, `role = "PLAY"`, `isStartPlace = false`).
- Keep `PlaceIdentity.luau` local to each place's server folder (`projects/<game>/lobby/` vs `projects/<game>/play/`) — **never** share it in `ReplicatedStorage/Shared/`.

### Lock 3 — Boot-Time `PlaceGuard.server.luau` (Installed in BOTH Places)
Runs before match/lobby scripts start:
1. Checks `PlaceIdentity.role == Workspace:GetAttribute("ExpectedPlaceRole")`. If they disagree, errors immediately.
2. In live servers (`not RunService:IsStudio()` and `game.PlaceId > 0`):
   - **On `LOBBY`:** asserts `game.PlaceId == PlaceConfig.LOBBY_PLACE_ID` and `game.PlaceId ~= PlaceConfig.PLAY_PLACE_ID`. If `game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0`, warns critically (`LOBBY_RESERVED_BY_MISTAKE`: someone passed `ReservedServerId` with `LOBBY_PLACE_ID`).
   - **On `PLAY`:** asserts `PlaceConfig.isPlayPlaceId(game.PlaceId)` and `game.PlaceId ~= PlaceConfig.LOBBY_PLACE_ID`. Enforces **Private Server ONLY**:
     - Checks `game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0` (reserved server).
     - On `PlayerAdded`, inspects `player:GetJoinData()` (`SourceGameId == game.GameId`, `SourcePlaceId == PlaceConfig.LOBBY_PLACE_ID` or allowed Play stage, and `TeleportData.targetPlaceRole == "PLAY"`).
     - If a player ever lands in a live **public** Play instance (`game.PrivateServerId == ""`) or unauthorized direct join, **never let them stay or start a match** — immediately teleport them back to `PlaceConfig.LOBBY_PLACE_ID` (without `ReservedServerId`, with Kick fallback).
3. In Roblox Studio (`RunService:IsStudio()`): bypasses live PlaceId/PrivateServer redirects with a clear console banner so you can playtest either place directly with `start_stop_play`.

### Lock 4 — Centralized `PrivatePlayTeleport.luau`
All cross-place teleports MUST call `PrivatePlayTeleport` (`ServerScriptService` in both places):
- `teleportPartyToPrivatePlay(players, matchPayload)`:
  - Verifies caller is `"LOBBY"` (or `allowStageAdvance == true` from `"PLAY"`).
  - Verifies target `placeId` is a registered `"PLAY"` place and `placeId ~= PlaceConfig.LOBBY_PLACE_ID`.
  - Sets `teleportOptions.ReservedServerId = HttpService:GenerateGUID(false)` (current Roblox API — **do not** also set deprecated `ReservedServerAccessCode` or `ShouldReserveServer`, as they are mutually exclusive on `TeleportOptions`).
  - Sets structured `TeleportData` (`sourcePlaceRole`, `targetPlaceRole = "PLAY"`, `reservedServerId`, `partyLeaderUserId`, `partyMemberUserIds`, `matchConfig`).
  - Retries up to 3 times on transient errors and hooks `TeleportService.TeleportInitFailed` to unlock party pads cleanly.
- `teleportBackToLobby(players, summaryPayload)`:
  - Verifies target is `PlaceConfig.LOBBY_PLACE_ID` (`PlaceConfig.isLobbyPlaceId(target)`).
  - **Never** sets `ReservedServerId`, returning all players to the **Public Main Server (Lobby)**.
- **Studio simulation:** when `RunService:IsStudio()`, validates roles, IDs, and GUID generation, then logs `[PrivatePlayTeleport][Studio Sim]` without calling `TeleportAsync` (which is blocked in Studio playtests).

### Lock 5 — Studio MCP & Pre-Publish Gate (`verify-places.mjs`)
- **Before any Studio MCP write** (`execute_luau`, `multi_edit`, `save_place`): read `game.PlaceId`, `game.Name`, and `Workspace:GetAttribute("ExpectedPlaceRole")`. Confirm you are editing the intended Studio window (`LOBBY` vs `PLAY`) before touching anything.
- **Before any publish:**
  1. Run the `StudioOnly` Admin Panel release gate (`roblox-gdd-ship/references/release.md` §3) in **BOTH** places (`0` items left in Lobby AND `0` items left in Play).
  2. Run `node .agents/skills/roblox-lobby-private-server/scripts/verify-places.mjs assets/<game>/places.json --release assets/<game>/release.json --release-play assets/<game>/release-play.json` (and `--lobby <Lobby.rbxlx> --play <Play.rbxlx>` when exporting XML place files) to guarantee zero ID swaps and zero leaked admin panels.
  3. Publish **Lobby** to `lobby.placeId` (`Start Place`) and **Play** to `play.placeId` (`Sub-Place`). Never reuse one `.rbxlx` or Studio window across both targets.

---

## 3. Cross-Place Data & Security Rules

1. **Session-locked DataStore (`ProfileService` / `ProfileStore`):** All places in the same Universe share DataStores. Release/flush player profiles cleanly before teleporting and load with `"ForceLoad"` + `ListenToRelease` on arrival ([roblox-game/references/sharp-edges.md](../roblox-game/references/sharp-edges.md) SE-1).
2. **Never trust `TeleportData` for economy/items:** `player:GetJoinData()` is server-signed in transit, but clients can drop or replay payloads. Use `TeleportData` only for session routing (`reservedServerId`, `partyId`, `matchConfig`) and read currency/classes/inventory from the server DataStore or `MarketplaceService`.
3. **One Universe Monetization:** Passes and Developer Products belong to `universeId`. Run `scripts/roblox-release.mjs monetize` once on `release.json` (`universeId`), put the IDs in shared config, and handle `ProcessReceipt` safely in **both** places if purchases are offered in both.

---

## 4. End-to-End Build Order

1. **GDD & Map Blueprint:** Document Place 1 (`LOBBY` — Start Place, instant 3D spawn, solo-capable party pads/tents, tutorial, shop) and Place 2+ (`PLAY` — Sub-Place, Reserved Private Server only, core loop, return-to-lobby flow).
2. **Create Places in Studio:** Publish Start Place (`LOBBY`) first → open **Asset Manager → Places → Add New Place** → create Play Sub-Place (`PLAY`) → name both unmistakably → record IDs in `assets/<game>/places.json` and `PlaceConfig.luau`. See [references/creator-hub-multiplace.md](references/creator-hub-multiplace.md).
3. **Install Core Architecture in Both Places:** Copy/adapt `templates/PlaceConfig.luau` (Shared), `templates/PlaceIdentity.Lobby.luau` (Lobby `ServerScriptService/PlaceIdentity`), `templates/PlaceIdentity.Play.luau` (Play `ServerScriptService/PlaceIdentity`), `templates/PlaceGuard.server.luau` (both), `templates/PrivatePlayTeleport.luau` (both), plus the Studio-only Admin Panel (`roblox-gdd-ship` §2) in both places.
4. **Build Assets & Maps 100% Inside Studio:** Follow [roblox-npc-only](../roblox-npc-only/SKILL.md) and [roblox-npc-map-design](../roblox-npc-map-design/SKILL.md).
5. **Creator Dashboard Access Control:** Confirm Start Place (`LOBBY`) allows public join and Play Sub-Place (`PLAY`) blocks direct public joins (`Direct Access` restricted / teleport-only).
6. **Playtest Both Places in Studio:** Verify Lobby solo queue builds `ReservedServerId` targeting `PLAY_PLACE_ID` and Play return flow targets `LOBBY_PLACE_ID` without `ReservedServerId`, plus `PlaceGuard` banners pass with zero errors.
7. **Dual Release Gate + Verify + Publish:** Run Release Gate on both places → run `verify-places.mjs` → publish Lobby to `lobbyPlaceId` and Play to `playPlaceId` → run `roblox-release.mjs status` → reinstall Studio Admin Panels → report live multi-server teleport check for final user verification if client join cannot be driven by the agent.
