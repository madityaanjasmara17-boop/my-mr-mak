# Midnight Mart: Tycoon Defense · Execution plan

The whole project from design to a public Roblox game. Tick an item (`- [x]`) only after it works and was checked. Keep every phase until the project is finished.

## Phase 1 · Design
- [x] GDD: pitch, players, first 10 seconds, one-player check, core loop, mechanics, 20 waves and 4 bosses, progression, economy, tutorial, controls, UI, audio, store, technical notes, release page
- [x] Visuals for every NPC, enemy, character, model, prop and key location, each with its prompt
- [x] Map blueprint: four-plot site plan, one plot at scale, path, shelves, pads, spawns, checks
- [x] Design review: numbers in the GDD match the blueprint, no lobby or menu, player is playing at second 0

## Phase 2 · Assets
- [x] Front-view T-pose image of every character and enemy, numbered messages of at most 24 items each (Google Flow in the user's Chrome)
- [x] Image of every prop, shelf, tower and key location, with prompts (Google Flow)
- [x] Asset list with each model's route: detailed characters and creatures → AI 3D; shelves, counters, carts, buildings and map pieces → Blender
- [ ] Detailed models in Hunyuan 3D, one front image each, every detail compared beside the reference and fixed (AI 3D + Blender)
- [x] NPC v2 in Blender: customer, shoplifter, Karen and guard modeled as shaped characters (lofted bodies, faces, hair, clothes, shoes, accessories) on the same R15 joints; 15 GLB parts and a colour atlas each, with a manifest of sizes and offsets
- [x] Characters built in the open Blender from the measured `r15.obj` template (2 × 1 torso, 1.2 head, 1 wide limbs, 5.19 studs): customer, shoplifter, Karen, guard; `assets/midnight-mart/r15/characters.blend`
- [x] Rig every humanoid at the R15 joints and key walk, run and idle by hand in Blender; baked to `clips.json` and played in game by `ClipPlayer` (no video, no mocap)
- [ ] Save each asset in `assets/midnight-mart/<asset>/`, upload with Open Cloud, record IDs in `assets/midnight-mart/roblox-ids.md` (NPC v2 GLBs and atlases exported to `npc-v2-export/`; upload blocked on the Studio MCP asset scopes and upload folder)
- [ ] Audio: sound effects and music in ElevenLabs, saved in `assets/midnight-mart/audio/`
- [x] Roblox: Studio-only admin panel, one command per system, driven through the Studio MCP bridge and used in testing

## Phase 3 · Build
- [x] Project scaffold `projects/midnight-mart-tycoon-defense/` (shared, server, client, studio-only rules), one builder writes the whole place
- [x] Map: four plots, street, sidewalk, store shell, back alley, neon sign, shutters, shell lighting
- [x] Plot system: assign a free plot on join, free it on leave, restore the saved layout
- [x] Economy: cash, sales, restock cost, wave rewards, early-start bonus, server authority
- [x] Shelves: buy, stock, upgrade to level 5, empty-shelf penalty, auto-stocker pass (purchase wiring pending IDs)
- [x] Waves: 20-wave night, day phase, checkpoint waves, bosses at 5/10/15/20, staff door from wave 16
- [x] Enemies: eight types plus the Inspector's clipboards, fixed waypoint path, shoplift-and-flee, leak damage, boss abilities
- [x] Towers: seven defenses, pads, targeting, upgrade, sell, barricade HP, Inspector disable
- [x] Rating and endings: leak damage, closed store, retry at checkpoint, morning and Store Tier +1
- [x] Save: DataStore profile with pcall and an offline fallback while the place is unpublished
- [x] UI: HUD, build mode, shelf context, register prompt, STORE panel, tutorial banner with highlight
- [ ] Use the Blender NPC meshes in game: `Characters.build` creates the invisible R15 anchors plus welded MeshParts from the manifest, with the block fallback kept for the other kinds
- [x] Tutorial: 10 steps, in the real store, new players only, self-healing when a step is already done, no store until finished
- [ ] Store: game passes and developer products need real IDs, prices from MarketplaceService
- [ ] Audio and VFX hooked to the real events (ka-ching, scanner, wave start, boss, loss, morning)

## Phase 4 · Verify
- [x] Playtest with nothing touched: character at the register, HUD, tutorial step 1, cash 300
- [x] Buy shelf → restock → customer sale → wave 1 → enemies walk the path and leak (rating drops)
- [ ] Playtest all 20 waves, all four bosses, both endings, wave 16 staff entry
- [ ] Tutorial as a new player on keyboard, then with the touch emulator; rejoin as a returning player
- [ ] One player is enough: confirm with a joined second player that plots stay independent
- [ ] Purchases: every pass and product grants once, no double grant, regional price shown
- [ ] Mobile at 390 px and 768 px: readable HUD, reachable buttons, no overlap, build mode usable
- [ ] Performance: 40 enemies and 12 towers on a phone profile, no frame collapse
- [ ] Fix every bug found and log it

## Phase 5 · Release (Roblox)
- [ ] Icon, three thumbnails, pass and product icons (Google Flow)
- [ ] Game passes and developer products created with regional pricing on, then read back from Roblox
- [ ] Put the IDs in the game config; prices on screen come from MarketplaceService
- [ ] Release gate: admin panel removed from the place, 0 left; publish refuses a file with the marker
- [ ] Publish, set the page, make the game public
- [ ] Every check in `references/release.md` §7 passes, then reinstall the panel in Studio
