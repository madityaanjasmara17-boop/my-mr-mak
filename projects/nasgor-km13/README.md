# Nasi Goreng KM 13

Roblox anomaly-horror game about a roadside fried-rice cart: serve the customers,
close the stall when something is not human, survive seven nights and reach one of
seven endings. The design lives in the Workspace card `workspace/2026-10-21_nasgor-km13/`
(GDD, ghost bible, model sheets, story, endings and cutscenes, technical notes).

The full game is implemented in Luau in `src/` and plays in the Studio place
"10212026_2" (PlaceId 125743505115813). The party lobby in `lobby/` is the experience's
start place, "horor mr,mark" (PlaceId 94201898220606); both places belong to universe
10772193537.

## Source layout

`default.project.json` maps the sources the way Rojo does:

| Folder | In the place | Contents |
|---|---|---|
| `src/shared` | `ReplicatedStorage.Shared` | Config, rules, nights and schedules, customers, notes, sounds, cutscene shot lists, ghost builder and motion |
| `src/server` | `ServerScriptService.Server` (`init.server.luau` is the Script) | Game flow, customer director, stall, environment anomalies, night 7, endless road, level builder, actors, save data, shop, Studio debug hook |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` (`init.client.luau` is the LocalScript) | HUD, screens and menus, cooking mini-game, world effects and mirror, cutscene player, audio, language layer |

Generated modules — do not edit by hand:

- `src/shared/GhostParts.luau` from `data/ghost-parts.json` (`tools/gen-ghostparts.mjs`)
- `src/shared/LangEn.luau` from `data/lang-en.json` (`tools/gen-lang.mjs`)

The level (`Workspace.KM13`) is built by code in `src/server/Level.luau`. The server
rebuilds it when `Config.LEVEL_VERSION` differs from the place's copy.

Every NPC (customers, ghosts, passengers, cutscene actors) is a plain Model in
`ServerStorage.KM13Models`, so it can be edited in Studio like any other model; the game
clones it. `sync-studio --models` writes the folder from the builders in
`src/server/Npc.luau`, which overwrites edits made in Studio. A model missing from the
folder is built by code instead. Dimas and the kembaran are made from the player's avatar
at runtime, so they are not stored.

NPCs walk straight lines on open ground and use pathfinding only where a post, the halte
or furniture is in the way (`Npc.route`). Dine-in customers sit on the bench or Kursi1,
eat, and leave the empty plate in the wash basin (`EmberCuci`); the basin is emptied when
the night ends.

## Starting, the lobby and pausing

There is no title menu and no night select. The game starts as soon as the party has
arrived: the prologue on a first visit, otherwise the last night reached (see Playing
together). Teleport data `{ mode = "lembur" }` starts Mode Lembur instead.

The pause panel (the "II" button, P on a keyboard, Start on a gamepad) holds settings,
the ending gallery (playing alone), the cosmetics shop and KE LOBI. Every way out (pause
panel, night summary, Mode Lembur, end card) teleports to the lobby place
(`Config.LOBBY_PLACE_ID`) behind a black "Kembali ke lobi..." screen. A failed teleport
says why on that screen and offers COBA LAGI. Studio cannot teleport, so there the screen
always says so.

Cutscenes are skipped with a left click on PC (the first second is ignored), or by holding
Space, the skip button or gamepad A.

An ending's end card has two buttons: MAIN LAGI plays the night of the ending again from
its checkpoint (progress is kept), and KE LOBI teleports to the lobby place
(`Config.LOBBY_PLACE_ID`, 94201898220606).

## The lobby (`lobby/`)

A roadside plaza at night with Pak Karto's cart, the big NASI GORENG KM 13 sign and four
party tents. `lobby/default.project.json` maps `lobby/src` the same way as the game.

- Standing in an empty tent shows the setup panel: pick the size and access, then BUAT
  PARTY makes the party with you as host (the server checks that you stand in that
  tent). Anyone else standing in that tent at that moment is moved out with a notice and
  may walk back in to join. Walking into a tent with a party joins it, and walking out
  leaves it.
- Around a tent you may not join (full, friends of the host only, removed by the host,
  already leaving) your client lowers the tarp walls, solid for your character only, with
  the reason on the front tarp. Members and players who may still join see them rolled
  up. The server still moves anyone who gets in anyway back out with a notice.
- The host sets the party size (1-4, never below the current member count) and access
  (`publik` or `teman`, friends of the host only), and can remove members and disband.
  When the host leaves, the next member becomes host.
- A party leaves on its own: 30 seconds after it was made, or 5 seconds once it is full
  (`COUNTDOWN_WAIT`, `COUNTDOWN_FULL`). A host who wants to go sooner sets the size to
  the current member count. The whole party is teleported together into one new reserved
  server of the game place with teleport data `{ party = { host, size, access, from } }`,
  so each player starts from their last night. A failed teleport restarts the 30 seconds.
  Studio cannot teleport, so there the party restarts with a notice instead.
- Tent signs and floor strips are drawn on each client (white empty, amber open, blue
  friends only, red full, green leaving). Lobby texts are Indonesian, with English for
  players whose Roblox locale is not Indonesian (`lobby/src/client/Lang.luau`).
- Constants (target place, countdown, tent positions) live in
  `lobby/src/shared/Config.luau`. `Workspace.Lobby` is rebuilt when
  `Config.LEVEL_VERSION` changes.

In Studio only, the lobby server creates `ServerStorage.LobbyDebug` with stand-in
players, so one client can test full tents, friends-only access, host hand-over and
removal:

```lua
local d = game.ServerStorage.LobbyDebug
d:Invoke("fake", 2, true) -- a stand-in joins tent 2, or makes a party there if it is empty
                          -- (true = friends with everyone)
d:Invoke("act", -101, "SetAccess", "teman") -- the stand-in host changes a setting
d:Invoke("drop", -101)    -- that stand-in leaves (by UserId)
d:Invoke("state")         -- one line per tent
```

## Playing together

A party of 1-4 plays one warung on its reserved server. There is no host: every player is
equal. The night and its checkpoint come from the save that has reached the fewest nights,
so nobody skips part of the story; whatever the party reaches (checkpoints, endings,
badges, served customers, the Lembur record) is saved for every member. The cart's
cosmetics show what any member owns.

- The night starts when the whole party has arrived and loaded (at most 25 s, then with
  whoever is there). MULAI, LANJUT KE MALAM, MAIN LAGI and the prologue wait for every
  player still in the game; a banner says "Menunggu pemain lain (1/2)". Players who left
  or pressed KE LOBI are not waited for, and LANJUT goes on after 60 s, MAIN LAGI after
  120 s, so one player away from the keyboard cannot hold the others.
- Everyone sees the same cutscene at the same time. Every player's character is hidden
  in it, and each client casts its own avatar as Dimas (`CutsceneActors.U<UserId>`), so
  Dimas never appears twice. Skipping and gentle mode follow each player's own save.
- Anyone can serve, close or open the stall, change the gas or tend the fire. Only the
  player who pressed LAYANI gets the cooking mini-game; another LAYANI gets "Temanmu
  sedang memasak". Hints that answer an action go to that player only.
- The kembaran and the twin by the road copy the player at the cart. The creeping
  pocong stands still while any player looks at it. The first player to choose in Mbah
  Beringin's dialog decides for everyone. A picked-up note opens the notebook for the
  finder; the others get a caption.
- On the endless road only the first player past the line loops; their client hides the
  other players meanwhile.
- In a party the pause panel does not stop the night, and the ending gallery is left
  out (a replay would stop the night).
- Players walk through each other. The warung closes when the last player leaves.

## Syncing into Studio

Open the place in Roblox Studio (Edit mode, not playing), then from the repository root:

```sh
"/c/Users/Admin/AppData/Local/Mr. Mak Workspace/runtime/node.exe" projects/nasgor-km13/tools/sync-studio.mjs [--setup] [--level] [--models]
```

- Uses Studio's built-in MCP server (`%LOCALAPPDATA%\Roblox\mcp.bat`), so no Rojo plugin
  is needed. It regenerates the two generated modules first.
- `--setup` applies place settings: streaming off, first-person camera, no automatic
  character spawn, and removes the default Baseplate and SpawnLocation.
- `--lobby` pushes `lobby/src` into the lobby place instead (it picks the Studio window
  whose name holds 94201898220606). With `--level` it rebuilds `Workspace.Lobby`; with
  `--setup` it turns streaming off and removes the default Baseplate and SpawnLocation.
- `--level` rebuilds `Workspace.KM13` in Edit mode so the map is visible and saved.
- `--models` rewrites `ServerStorage.KM13Models` (the stored NPC models, 40 of them) from
  the builders. Edits made to those models in Studio are lost.
- The folder and the level live only in the place, so save or publish it afterwards.
- Set `STUDIO_ID` when several Studio windows are open.

Rojo also works (`rojo build default.project.json -o NasgorKM13.rbxlx`); `aftman.toml`
pins Rojo 7.7.0-rc.1.

## Other tools

- `node projects/nasgor-km13/tools/render-model-sheets.mjs` — SVG model sheets and the
  "Model Hantu" tab from `data/ghost-parts.json`. Run it after changing the data.
- `node projects/nasgor-km13/tools/extract-strings.mjs` — lists player-facing Indonesian
  strings that have no English entry in `data/lang-en.json`.

## Language

Indonesian is the source text. English comes from `data/lang-en.json` (Indonesian →
English). The client binds every text label, world sign, speech bubble and prompt and
translates composite strings piece by piece (`src/client/Lang.luau`). Players choose
Otomatis/Auto, Indonesia or English in Pengaturan; Auto follows the Roblox locale.
Brand signs ("NASI GORENG KM 13", "NASI GORENG PAK KARTO") stay Indonesian on purpose.

## Testing in Studio

With `Config.TEST_UNLOCK_ALL = true` (the default), Studio opens every ending in the
gallery from the start, along with Mode Lembur and cutscene skipping. The unlock itself is never saved, and published servers ignore it. Nights
that are actually played still count as progress.

In Studio only, the server creates `ServerStorage.KM13Debug` (a BindableFunction).
During a play test, call it from the Server datamodel, for example with the command bar
or an MCP `execute_luau`:

```lua
local d = game.ServerStorage.KM13Debug
d:Invoke("start", 7, 7, 2) -- night, notes owned, kindness
d:Invoke("play")
d:Invoke("state")          -- one-line summary of the run
```

Commands: `state`, `start`, `play`, `clock`, `speed`, `spawn`, `spawnHere`, `clear`,
`serve`, `tarp`, `ask`, `env`, `mark`, `ending`, `endNight`, `menu`, `intent`, `night7`
(`"offer"` or `"final"`), `teleport`, `money`, `gasOut`, `refill`, `note`, `tek`, `own`
(cosmetics), `lembur` and `profile`.

`cut` plays a cutscene from a given shot for visual review; earlier shots only stage
their actors, without their delayed effects (fades, flashes): `d:Invoke("cut", "E4", 2)`.
Left-click or hold Space to skip to the end card.
Optional arguments: the last ghost kind for E1 (default `"pocong"`) and a hold in
seconds that keeps each shot's last frame on screen for screenshots, for example
`d:Invoke("cut", "E1", 2, "kuntilanak", 10)`. While holding, the client sets the
`ReviewShot` attribute of `PlayerGui.KM13Cutscene` to the held shot's number; setting
its `ReviewNext` attribute to that number ends the hold early, so a long hold can be
stepped through shot by shot. Both attributes reset when the cutscene starts.
Starting from a later shot stages the earlier events, and a camera tween that one of them
starts (E1 TurnAround) can still be running; start one shot earlier and step forward.

To preview the phone layout on PC, set the LocalPlayer attribute `KM13ForceTouch` to
`true` from the Client datamodel (Studio only); the HUD switches to the round touch
buttons at once.

## Manual steps in Studio and on Roblox

Scripts cannot change these; set them once:

1. Game Settings → Security → **Enable Studio Access to API Services**, so saving
   works in Studio tests (otherwise progress lasts one session).
2. `Lighting.Technology = Future` in the Properties panel.
3. Game Settings → Places → **Max players 4** for the game place (a lobby party is at
   most four).
4. Create the badges, game passes and the "Traktir Ucup" product in the Creator Hub and
   put their ids in `src/shared/Config.luau` (`BADGES`, `GAMEPASSES`, `PRODUCTS`). Items
   with id 0 stay hidden.
5. Set the experience's **source language to Indonesian** (Localization settings).
6. Publish the lobby place ("horor mr,mark") as the experience's start place, so new
   players arrive in the lobby. `Config.LOBBY_PLACE_ID` already points at it.
7. Save or publish the place (the level and `KM13Models` are stored in it).
