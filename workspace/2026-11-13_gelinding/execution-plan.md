# Gelinding · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

Code: `projects/gelinding/` (Rojo: `src/shared`, `src/server`, `src/client`), admin panel in `projects/gelinding/studio-only/` only. Assets: `assets/gelinding/<asset>/`.

## Asset routes (hyper3d-blender-studio-router)

`asset · tool · reason`, decided per asset; the full list with prompts is in `visuals.html`.

- Mbah Sri, Pak Ucup, 8 warga · Hyper3D (Rodin) → Blender check · detailed faces, hair, clothes
- Kucing Oren, Ayam Kampung, Kambing, Sapi · Hyper3D → Blender check · detailed creatures with fur and feathers
- Ayam Emas · Blender (gold material on the checked Ayam Kampung) · same shape, new material
- Bola Gulali + 11 skins · Blender · a sphere with materials and stuck-item shell
- Ketapel Bambu, Truk Gulali, Gerobak Mbah Sri · Blender, part by part · simple hard-surface pieces
- 13 + 13 + 12 small/medium props of zones 1–3 · Blender, part by part · simple, precise or hard for AI 3D
- Vehicles, trees, carousel, ferris wheel, stage, ships, crane, tank, seaplane, train, bridge, cloud (zones 4–6) · Blender, part by part · hard-surface or repeated shapes
- Ruko, menara jam, masjid, joglo, tugu, gudang, mercusuar, pelelangan, dermaga, pabrik es, menara pandang, rumah gadang, tongkonan, candi kecil/besar, air terjun, kebun teh, bendungan, bukit kapur, desa lereng, danau kawah, puncak gunung · Roblox Studio · buildings and terrain chunks of the Roblox world
- Pulau Manis (terrain, roads, 6 zones, 5 gates, sea) · Roblox Studio · the map

## Phase 1 · Design
- [x] GDD (`gdd.html`): 18 sections, tutorial, store, admin commands, release page
- [x] Map blueprint (`map-blueprint.html`): zones, gates, spawns, tutorial path, landmarks, density
- [x] Visuals tab with 124 numbered prompts and the route of every asset (`visuals.html`, `assets.json`)
- [x] All 124 images made in Google Flow (6 messages: 24 + 24 + 24 + 24 + 24 + 14 with 10 redos), saved in `visuals/<id>/`, each checked against its prompt; bad ones regenerated; 3 thumbnails redone at 16:9

## Phase 2 · Assets
- [ ] Back, left and right views of the 15 Hyper3D characters and animals (Flow, same batch rule)
- [ ] Hyper3D: one numbered model list, all 15 started one after the other at Extreme High with 4 views, then part split + full rig with prompts per character, into `assets/gelinding/<id>/`
- [ ] Each Hyper3D model compared detail by detail beside its reference in Blender at the same angle; fixes; regenerate once if broken, else rebuild that part in Blender
- [ ] Blender (open app, one part at a time, blender-detail-parts): Bola Gulali + 11 skin materials + stuck-item shell texture
- [ ] Blender: Ketapel Bambu, Truk Gulali, Gerobak Mbah Sri
- [ ] Blender: 38 props of zones 1–3
- [ ] Blender: 28 props of zones 4–6
- [ ] Blender QA (blender-asset-qa) for every model; Roblox budgets (props < 1k tris, large < 5k with LOD)
- [ ] Animations keyed by hand in Blender: avatar run-on-ball + balance + launch scream (R15), Mbah Sri idle/wave/cheer/stir, warga walk/run-away/cheer-on-ball/umbrella float, cat/chicken/goat/cow idle + flee, Pak Ucup wave; no video
- [ ] Export (blender-export-pipelines, Roblox), upload with Open Cloud, IDs in `assets/gelinding/roblox-ids.md`
- [ ] Music and sound effects through the ElevenLabs API (`npm run voices`): 6 zone music layers, event, gate sting, launch fanfare, night; plop scale, roll rumble, duk, brak, slingshot, star, animals, vehicles, crowd
- [ ] Character voices on the MiniMax Audio website: Mbah Sri (tutorial, tips, gates, first launch), warga shouts and cheers, Pak Ucup, "NEMPEL!" variants

## Phase 3 · Build (open Roblox Studio)
- [ ] Rojo project `projects/gelinding/` with server, client, shared
- [ ] Studio-only admin panel installed (AdminPanelServer, AdminCommands, AdminPanelClient, tagged `StudioOnly`, marker `STUDIO_ONLY_ADMIN_PANEL`), F2 / ADMIN, with every command in GDD §15
- [ ] Island blockout in Studio: terrain, sea, 6 zones, 5 gates, roads and the truck loop at the blueprint coordinates
- [ ] Studio buildings and terrain chunks, piece by piece
- [ ] Player data profile (DataStore, autosave 60 s, retries, skip when `StudioAdminUsed`)
- [ ] Ball movement: client-owned ball, run-on-top avatar, jump, boost, speed formula, camera zoom, sea respawn, server speed check
- [ ] Per-player item world: zone item lists, client instancing, Absorb validation, 90 s respawn, stuck-item display (80 / 40) and shell
- [ ] Growth formula, gates per player, "perlu N" labels
- [ ] Crash (3% loss, pick-up 10 s) and NEMPEL (1.25× / 3×, shield, safe zone)
- [ ] Moving items: chickens, cat, goats, cows, warga flee AI; vehicles on splines
- [ ] Lempar ke Langit: slingshot, flight camera, star in the server sky, Bintang formula and bonus, respawn
- [ ] Events: Hujan Kelereng, Ayam Emas, Truk Gulali, Malam Bintang
- [ ] Upgrades at Mbah Sri's carts, Album with 96 stickers and skins
- [ ] HUD and panels through ui-taste (candy direction, size bar signature), touch buttons, gamepad
- [ ] Tutorial (9 steps, saved per player, repair after 45 s, store hidden, NEMPEL immunity)
- [ ] Store: 5 passes and 6 products granted through ProcessReceipt with a receipt log; prices from MarketplaceService
- [ ] Audio wired (music layers per zone, sfx, voice lines with subtitles)

## Phase 4 · Verify
- [ ] Start Play and do nothing: the character is on the ball in the game with tutorial step 1 on screen
- [ ] Tutorial finished on keyboard and with the touch emulator; rejoin as a returning player: it does not come back
- [ ] Every admin command works and calls the real server function
- [ ] Timeline check against GDD §9 (gates at 2–3, 5–6, 10–12, 20–25, 35–40, 50–60 min) and tune density / 0.8 factor
- [ ] Performance on a phone-size device: item count, stuck items, streaming
- [ ] Fix every bug found, log each fix

## Phase 5 · Release (Roblox)
- [ ] Icon, 3 thumbnails, 5 pass and 6 product icons (Flow images 110–124), checked
- [ ] `scripts/roblox-release.mjs monetize`: 5 passes and 6 products with regional pricing on, read back from Roblox
- [ ] IDs in the game config; every purchase playtested in Studio
- [ ] Release gate: admin panel removed, 0 left; publish; page (name, description, genre, devices, 16 players, icon, thumbnails); public
- [ ] Every check in release.md §7 passes; admin panel reinstalled in Studio
