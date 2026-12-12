# Rumah Sitaan: Setoran Tengah Malam

Roblox co-op extraction horror: a crew of one to four repo workers for Balai Lelang
Sentosa enters a seized house at night, loots it, carries the goods to the pick-up and
drives home before the house "closes". Every item taken raises the House Wrath and wakes
the Penunggu, ghosts with rules that can be learned and countered. Three nights make a
contract with a deposit target; missing it gets the crew fired. The design lives in the
Workspace card `workspace/2026-10-24_rumah-sitaan/` (`gdd.md`).

The game is implemented in Luau in `src/` and plays in the Studio place "10242026_2"
(PlaceId 103475162405573, `Config.PLACE_ID`). One place serves as both lobby and run. A
public server is the lobby yard in front of the warehouse: players walk into one of four
party-truck bays, the host sets the crew size and access, and the crew is teleported
into a new reserved server of the same place, which runs that crew's campaign. Studio
cannot teleport, so a Studio test starts the campaign directly in the warehouse
(`Config.LOBBY_IN_STUDIO = true` shows the lobby instead).

## Source layout

`default.project.json` maps the sources the way Rojo does:

| Folder | In the place | Contents |
|---|---|---|
| `src/shared` | `ReplicatedStorage.Shared` | Config (every tuning number, with its GDD section), Campaign (houses, contracts, modifiers, Mandor tiers, unlocks), Ghosts, Items, Tools, Net, Sounds, Util |
| `src/server` | `ServerScriptService.Server` (`init.server.luau` is the Script) | Campaign flow, the night director, houses, ghosts, loot, hiding, tools, interaction, save data, leaderboard, Studio debug hook |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` (`init.client.luau` is the LocalScript) | HUD, screens, controls, actions, flashlight, effects, audio, the mirror view |

Server modules:

- `Run`: the campaign. Warehouse, house vote and tool shop, the night, the appraisal
  (Taksir), deposit day (Hari Setor), endings, Mandor tiers and endless mode. It picks
  the night's Penunggu, preferring the pairs in `Campaign.PAIRS` when two are present.
- `Final`: Malam Pelunasan in the warehouse (Juragan Sentosa, the Tungku, the safe, the
  section lights) and its Ending A, B or C.
- `Lobby`: the public-server yard with party bays and the teleport to a reserved server.
- `Tutorial`: Malam Nol, the six-step training night with Mandor Udin.
- `Cosmetics`: the pick-up paint and the crew vest from Reputation levels.
- `Analytics`: the playtest metrics of GDD 15.1 as custom analytics events, plus the
  one-tap "was that fair?" survey after a capture.
- `Night`: the HouseDirector for one night. Clock, House Wrath and its phases, hunts,
  Rumah Menutup.
- `Crew`: per-player state and the push helpers (`Crew.cue`, `Crew.toast`,
  `Crew.pushSelf`).
- `Noise`: hearing. A sound is muffled by every wall (×0.5) and closed door (×0.3)
  between source and listener.
- `Doors`, `Loot`, `Hiding`, `Gear` (tools), `Interact` (the intent router), `Profile`
  (session-locked DataStore), `Leaderboard`.
- Ghosts:
  - `Haunt`: the registry, one thread per ghost.
  - `GhostAI`: shared behaviour (pathfinding through doors, hearing and sight, chase,
    search, capture, reactions to tools).
  - One module per Penunggu: `GhostBuKos`, `GhostPenjahit`, `GhostCermin`,
    `GhostHitam`, `GhostPlafon`, `GhostJuragan`, and `GhostSentosa` for the final night.
  - Helpers: `Mirrors`, `Plafon` (ceiling hatches), `Disturb` (Si Usil and Suara Palsu)
    and `GhostModels` (R6 rigs).
- The level: `Level`, `HouseData`, `HouseBuilder`, `Furniture`, `Exterior`, `Truck` and
  `Warehouse`.

Client modules: `State`, `UI`, `Controls`, `Actions` (crosshair target, tap or hold E),
`Hud`, `Audio`, `Flashlight`, `Fx` (also rain lightning and fog), `Screens` (lobby,
Persiapan, Taksir, Setor, Ending), `MirrorFx` (Nyonya inside the mirror, drawn in a
ViewportFrame) and `Lang`.

All player-facing text is written in Indonesian and passes through `Lang.t`. In English
(the "Bahasa" setting, or "Otomatis" with a non-Indonesian locale) `Lang` replaces the
Indonesian fragments listed in `src/shared/LangEn.luau`, longest first, with `%s` and
`%d` as placeholders. Add a pair there for every new string.

## The level

`Workspace.RumahSitaan` is built by code (`src/server/Level.luau`): every house with its
yard and street, plus the warehouse (Gudang Lelang Sentosa) with the lobby yard. The
server rebuilds it when `Config.LEVEL_VERSION` differs from the place's copy. **Bump
`LEVEL_VERSION` whenever house geometry or house data changes.**

Houses are data. `HouseData.luau` lists each house's room rectangles in local studs
(x east, z south, the street to +z). `HouseBuilder.luau` rasterises them on a 1-stud
grid per level and builds walls, doors, windows, floors, ceilings, stairs, roofs,
furniture and wall items. `HouseBuilder.index` turns the built model into the table the
night uses.

The fields of a house definition:

| Field | Meaning |
|---|---|
| `rooms` | `{ id, name, level?, rect = { x0, z0, x1, z1 }, floor, wall }`, plus `floorRects` (floor only part of the room, e.g. a stair landing), `noFloor`, `noCeiling` and `lamp = false` |
| `doors` | `{ a, b \| "out", side?, at?, width?, main?, cage?, lockable?, arch? }`; `arch` is an open doorway, `cage` the locked door of the room where caught players are held |
| `windows` | `{ room, side, at, width?, sill?, top?, bars? }` on an outer wall |
| `stairs`, `landings` | flights `{ level, rect, dir, y0?, rise? }` (dir = the way you walk going up) and half-landings `{ level, rect, y }` |
| `furniture`, `wallItems` | builders in `Furniture.luau`, placed by room and `face` |
| `loot`, `pusaka` | floor spots for big items and the possible Pusaka spots |
| `points` | `Arrive`, `GhostHome`, `HomeCermin`, `Cage`, ... |
| other | `cageRoom`, `ghostHome`, `loadout`, `hidesActive`, `locked`, `roofs`, `exteriorBuild` |

Loot is drawn per night from these lists, and so are the active hiding places, the locked
doors, the Pusaka spot and the Penunggu.

Houses sit side by side in one world:

| House | Origin |
|---|---|
| Petak | x 0 |
| Jahit | x 400 |
| Ruko | x 800 |
| Loji | (1200, -10, 0), so the cellar is level 1 |
| Rusun | x 1600 |
| Gudang (Malam Pelunasan) | (0, -12, -800) |
| Warehouse hub and lobby yard | z -400 |

Notes for editing houses:

- Ghosts use PathfindingService (agent radius 0.8, height 5.5, no jumping). Stair
  flights, doorways and gaps between furniture must leave room for that. After a change,
  run the `paths` debug command (below) for the house.
- A ghost that gets stuck re-paths. After three failures it fades out and reappears in
  the room of its goal (`GhostAI:phaseTo`). Ghosts are kept inside the house, so the yard
  and the street are safe.
- When creating an Attachment, set `Parent` before `WorldPosition` or `WorldCFrame`.

## A session

1. **Gudang.** Players spawn in the warehouse. On the crew board they vote for one of two
   offered houses, buy tools from the crew's cash (Kas), and press Ready.
2. **Night.** The crew drives to the house. They loot it: small items go in the bag,
   while Langka items take two hands, or two players. They bank the loot in the
   pick-up's bed and drive off (hold 3 s to start the engine) before the house closes.
   Caught players are held in the cage room and can be freed by holding the cage door for
   3 s. A player who is not freed in time becomes an Arwah who can knock to help.
3. **Taksir.** Each banked item is appraised. The crew chooses Jual (sell), Ruwat
   (cleanse) or Simpan (keep) for it. Selling a haunted item without cleansing it makes
   its ghost follow the crew (Ikutan): the next night starts with higher Wrath (+15 per
   item, at most 45).
4. After night 3 comes **Hari Setor**: the next contract, or fired (Ending C). After
   contract 4 comes Malam Pelunasan (Ending A or B), then Mode Tanpa Akhir for those who
   unlocked it.

Progress (Reputation, Buku Penunggu, endings, badges, Mandor tiers, the endless best, the
campaign checkpoint) is saved in the DataStore `RumahSitaan_v1`. The weekly endless
leaderboard uses OrderedDataStores named after `RumahSitaan_Endless_v1`. Without API
access (Studio) the profile lives in memory.

## Syncing into Studio

Open the place in Roblox Studio and stop any play test (Edit mode). Then run from the
repository root:

```sh
"/c/Users/Admin/AppData/Local/Mr. Mak Workspace/runtime/node.exe" projects/rumah-sitaan/tools/sync-studio.mjs [--setup] [--level]
```

- The script uses Studio's built-in MCP server (`%LOCALAPPDATA%\Roblox\mcp.bat`), so no
  Rojo plugin is needed. It pushes `src/shared`, `src/server` and `src/client`, and
  removes scripts that no longer exist in the sources.
- `--setup` applies the place settings: streaming off, first-person camera, walk speed
  12, no jumping, and removing the default Baseplate and SpawnLocation. It also tries
  `Lighting.Technology = Future`; if the output says to, set that by hand.
- `--level` rebuilds `Workspace.RumahSitaan` in Edit mode, so the map is visible and
  saved with the place.
- Node is not on PATH on this machine; use the bundled runtime above.
- Set `STUDIO_ID` when several Studio windows are open. Otherwise the script picks the
  window whose name holds the PlaceId.

Rojo also works (`rojo build default.project.json -o RumahSitaan.rbxlx`); `aftman.toml`
pins Rojo 7.7.0-rc.1.

## Testing in Studio

With `Config.TEST_UNLOCK_ALL = true` (the default), Studio tests start with every tool
and Mandor level unlocked. The unlock is never saved, and published servers ignore it.

In Studio only, the server creates `ServerStorage.RSDebug` (a BindableFunction). During a
play test, call it from the Server datamodel, for example with the command bar or an MCP
`execute_luau`:

```lua
local d = game.ServerStorage.RSDebug
d:Invoke("nightg", "Jahit", "Penjahit") -- a night in Jahit with exactly these ghosts
d:Invoke("wrath", 80)
d:Invoke("state")                       -- one-line summary of the run and the night
```

| Command | Effect |
|---|---|
| `state` | One-line summary: phase, contract, night, Kas, clock, Wrath, hunt, crew |
| `ready [house]` | Votes and readies every player (default: the first offered house) |
| `night <house>` | Starts a night in that house now |
| `nightg <house> "BuKos,Cermin"` | Starts a night with exactly the listed ghosts |
| `wrath <n>`, `clock <h>`, `kas <n>` | Sets House Wrath, the clock (hours, e.g. 26.5 = 02:30), the crew's cash |
| `tp <roomId>` | Moves the first player into a room of the current house |
| `ghost` | Each ghost's state, room and position |
| `loot`, `bankall` | Lists the night's items; banks every loose item into the pick-up's bed |
| `give <toolId> <uses>` | Gives the first player a tool (ids in `src/shared/Tools.luau`) |
| `pickup <itemId>`, `pickup pusaka` | Moves the first player to that item and picks it up |
| `bankhands`, `drop` | Banks what the first player carries; drops it |
| `noise <radius>`, `tpx "x,y,z"` | A sound at the first player; moves them to house-local coordinates |
| `mods "Kunci,Hujan" [contract]` | Sets the curse modifiers for the next night, and optionally the contract |
| `mandor <n>` | Sets the Mandor tier of the run |
| `hostage [s]`, `free` | Puts the first player in the cage (no solo loss); frees everyone caged |
| `arwah` | Turns the first player into an Arwah without ending a solo night |
| `hatches`, `fuse` | Opens every ceiling hatch; toggles the fuse box |
| `final [n]`, `burnall` | Starts Malam Pelunasan with n kept items; burns them all (Ending B) |
| `tutorial`, `tstep` | Starts Malam Nol; shows its current step |
| `home` | Puts every standing player in the cab and ends the night as driven home |
| `lost` | Ends the night with the whole crew lost |
| `end` | Ends the night as `home` without moving anyone into the cab |
| `taksirdone` | Finishes the appraisal, choosing Jual for every open item |
| `setor` | Makes the next appraisal end the contract (deposit day) |
| `ending A\|B\|C` | Plays an ending |
| `paths <house>` | Checks that every room is reachable from `GhostHome` with the ghosts' path settings (`ok` or `NOPATH` per room) |

Tips for driving a test through the Studio MCP tools:

- Click UI buttons with `user_mouse_input` and an `instance_path` (for example
  `LocalPlayer.PlayerGui.RSPrep.Card.Ready`). Raw x/y coordinates do not map.
- The first `screen_capture` after starting play is often black, so take a second one.

## Not tested yet

Studio's MCP drives one client, so these were checked only through the debug commands
or by reading the code. They need a test with two or more players (Studio's Test →
Clients and Servers, or a private server):

- Freeing a caged teammate by holding E on the cage door (the release itself was tested
  with `hostage` and `free`).
- Passing a Pusaka and the two-person carry of Langka items.
- The lobby teleport into a reserved server, which only works in a published place.
- Saving under the session lock, which needs Studio API access or a live server.

## Manual steps in Studio and on Roblox

Scripts cannot change these; set them once:

1. Game Settings → Security → **Enable Studio Access to API Services**, so saving works
   in Studio tests (otherwise progress lasts one session).
2. `Lighting.Technology = Future` in the Properties panel, if `--setup` could not set it.
3. Create the badges in the Creator Hub and put their ids in `src/shared/Config.luau`
   (`BADGES`). Badges with id 0 are not awarded.
4. Set `Config.TEST_UNLOCK_ALL = false` for a Studio test of the real progression
   (Reputation unlocks, the paint and the vests).
5. Save or publish the place. The level is stored in it.
