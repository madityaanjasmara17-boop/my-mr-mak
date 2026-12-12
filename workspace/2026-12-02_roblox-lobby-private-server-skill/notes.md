# Roblox Lobby Private Server Skill · Notes

## Request

Original request:

> BUATLAH SKILL MISAL GAME ROBLOX ADA LOBBY DAN TEMPAT MAIN MAKA KAMU HARUS OTOMATIS MEMBUAT PRIVATE SERVER UNTUK TEMPAT MAIN DAN SERVER UTAMA SEBAGAI TEMPAT LOBBY DAN JGN SAMPAI KETUKAR

English summary: Create a workspace skill so that whenever a Roblox game has both a Lobby and a Play Area ("tempat main"), the agent must automatically put the Lobby on the Main Server (Start Place) and the Play Area on a dedicated Private Server (Reserved Server in a Sub-Place), with hard guards so the two places and server modes can never get swapped ("jangan sampai ketukar").

## What was found

1. **`roblox-gdd-ship` interaction:** `roblox-gdd-ship` forbids adding a lobby unless the user asks for one by name. When the user or GDD *does* ask for a lobby and play area (e.g., co-op party tents/zones, match/dungeon/expedition queues), a multi-place architecture is needed, and without a strict skill agents risk:
   - Putting both Lobby and Play Area in a single shared server/place, or
   - Creating two places and teleporting via plain `TeleportAsync` (dumping parties into shared public Play servers), or
   - Swapping the Start Place and Sub-Place, swapping `LOBBY_PLACE_ID` and `PLAY_PLACE_ID`, publishing `.rbxlx` files to the wrong place ID, or calling `ReservedServerId` on the return-to-lobby teleport.
2. **Current Roblox `TeleportOptions` API (verified on `create.roblox.com`):**
   - `TeleportOptions.ReservedServerId` (paired with `HttpService:GenerateGUID(false)`) is the current active way to spin up and route players to a dedicated Reserved Private Server via `TeleportService:TeleportAsync()`.
   - Legacy `ReserveServer` / `ReserveServerAsync` + `ReservedServerAccessCode` and `ShouldReserveServer` are deprecated and mutually exclusive with `ReservedServerId` (mixing them raises an error).
   - Inside a live server, `game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0` identifies a Reserved Server (`PrivateServerOwnerId ~= 0` identifies a player-owned VIP server).
   - `player:GetJoinData()` on the server provides `SourceGameId`, `SourcePlaceId`, and server-signed `TeleportData`, though clients can drop or replay payloads — so currency/inventory must always use session-locked DataStores (`ProfileService`/`ProfileStore`) rather than trusting `TeleportData`.
3. **Workspace skill conventions (`skill-creator`, `scripts/skills.mjs`, `scripts/check-template.mjs`):**
   - Author skills under `.agents/skills/<kebab-name>/SKILL.md` with `card-type: game`.
   - Keep `.claude/skills/` and `.commandcode/commands/` synchronized via `node scripts/sync-skills.mjs --prune`.
   - Update `docs/skills.md` and `scripts/check-template.mjs` (skill count `83 -> 84`).

## Decisions

1. **Skill name & scope:** `roblox-lobby-private-server` (`card-type: game`), triggered automatically whenever a Roblox game has both a lobby/hub/party queue and a separate play area ("ada lobby dan tempat main").
2. **Canonical split:**
   - **Main Server (`Start Place`) = `LOBBY`:** Public joinable entry point (supports player VIP servers if enabled, never reserved as a match server), instant 3D Lobby spawn, solo-capable party/queue zones ("one player is enough").
   - **Play Area (`Sub-Place`) = `PLAY`:** Secondary place inside the same Experience/Universe, **Reserved Private Server ONLY** (`TeleportOptions.ReservedServerId = HttpService:GenerateGUID(false)`), Direct Access blocked in Creator Hub and guarded at runtime.
3. **Five Anti-Swap ("Anti-Ketukar") Locks:**
   - Lock 1: Single canonical config (`PlaceConfig.luau` + `assets/<game>/places.json`) forbidding duplicate IDs.
   - Lock 2: Per-place immutable identity (`PlaceIdentity.luau` + `Workspace` attribute `ExpectedPlaceRole`).
   - Lock 3: Boot-time `PlaceGuard.server.luau` enforcing role/PlaceId match and redirecting accidental live public Play joins back to `LOBBY_PLACE_ID` (with safe Studio playtest bypass).
   - Lock 4: Centralized `PrivatePlayTeleport.luau` forcing `ReservedServerId` on Lobby -> Play and forbidding `ReservedServerId` on Play -> Lobby.
   - Lock 5: Pre-publish verification (`scripts/verify-places.mjs` + Studio MCP pre-write check + Release Gate on both places).

## Open questions

- None; all Roblox API behaviors and workspace skill conventions were verified against local files and `create.roblox.com`.
