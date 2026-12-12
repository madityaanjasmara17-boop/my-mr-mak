# Layangan Putus · Execution plan

The whole project from design to a public Roblox game. Tick an item (`- [x]`) only after it works and was checked. Keep every phase until the project is finished.

## Phase 1 · Design
- [x] GDD: pitch, players, first 10 seconds, one-player check, core loop, flying, Gesek duel, chase, streak, sky events, 20 kites, characters, 9-step tutorial, progression and economy, controls, UI, audio, store, admin commands, technical notes, release page
- [x] Map blueprint: Kampung Atap site plan, zones, 12 player and 6 NPC rooftops with coordinates, props and landmarks, reachability checks
- [x] Visuals tab: all 60 image prompts (7 characters, 20 kites, 16 props and buildings, 4 locations, icon, 3 thumbnails, 9 store icons) with file paths and 3D routes
- [ ] Images generated in Google Flow (Gemini, AdFree Browser, 3 messages: 24 + 24 + 12) — brief `inbox/handoffs/layangan-putus-images.md`
- [ ] Claude checks every image; regenerate what fails; design review that numbers in the GDD match the blueprint

## Phase 2 · Assets

Asset list and routes:

- `kak_rara` · AI 3D · face, ponytail, clothes
- `ucok` · AI 3D · face, hair, clothes
- `dewi` · AI 3D · cap, face, clothes
- `gilang_gilung` · AI 3D · face, hair; one model, two shirt colours
- `bang_jago` · AI 3D · hair, headband, printed shirt, reel
- `pak_darto` · AI 3D · peci, moustache, batik, sarong
- `bocah_pengejar` · AI 3D · face, hair, pole; colour variants
- 20 kites (`kite_koran` … `kite_bulan_purnama`) · Blender · flat panels on a bamboo frame plus tail, texture painted from the image
- `gulungan_kaleng`, `gulungan_emas`, `galah`, `sepeda_ontel` · Blender · simple hand props
- `roof_spot`, `house_small`, `house_two_storey`, `toko_dewi`, `warung`, `menara_air`, `pos_ronda`, `jembatan_bambu` · Blender · architecture, modular kit
- `beringin`, `pisang`, `jemuran`, `antena_tv` · Blender · simple scenery and snag points

Clip list (keyed by hand in Blender, no video):

- NPC `idle` · 2 s · loop
- NPC `fly_pull` · 1 s · loop · arms pull the string back on 0.5 s
- NPC `fly_release` · 1.2 s · loop · arms forward, string paying out
- NPC `cheer` · 1.5 s · one-shot · jump at 0.4 s (on a cut)
- NPC `angry` · 1.5 s · one-shot · stamp at 0.6 s (when cut)
- Chaser `run` · 0.7 s · loop
- Chaser `reach_pole` · 0.8 s · one-shot · pole at full reach on 0.4 s
- Pak Darto `serve` · 1.6 s · one-shot · hands over at 0.9 s
- Bang Jago `taunt` · 2 s · one-shot
- Player `fly_pull` / `fly_release` / `galah_swing` · R15 overrides for the player's own avatar
- Kite `flutter` and tail `wave` · loop (bones in the tail mesh)

- [ ] Detailed characters in Hunyuan 3D from the front T-pose images (Gemini), every detail compared beside the reference and fixed in Blender
- [ ] Kites built in Blender part by part (frame, panels, tail with bones), 20 GLBs under 1k tris each
- [ ] Props and building kit built in Blender part by part
- [ ] Rig every character at the R15 joints and key the clip list by hand
- [ ] Save each asset in `assets/layangan-putus/<asset>/`, upload with Open Cloud, record IDs in `assets/layangan-putus/roblox-ids.md`
- [ ] Music and sound effects through the ElevenLabs API (`npm run voices`) into `assets/layangan-putus/audio/`
- [ ] Character voice lines on the MiniMax Audio website (Kak Rara, Ucok, Dewi, twins, Bang Jago, Pak Darto, chaser barks)

## Phase 3 · Build
- [ ] Project scaffold `projects/layangan-putus/` (Rojo: shared, server, client) and `studio-only/` for the admin panel
- [ ] Studio-only admin panel with every command from GDD §15, installed through the Studio MCP, `StudioOnly` tags and marker
- [ ] Map from the blueprint: sawah, north kampung, field, south kampung, river, bridges, water tower, warung, pos ronda, 18 rooftops with poles and ladders
- [ ] Rooftop assignment on join, spawn on own roof, free on leave
- [ ] Kite simulation: server 20 Hz, tarik/ulur/steer, wind, zones, reel limit, Beam strings
- [ ] String crossing detection and Gesek duel with the needle, server-checked timing
- [ ] Falling kites, landing prediction, snagging, river float, catch by touch and galah
- [ ] Tie-off when leaving the pole, auto-defence at 50%
- [ ] NPC rivals (Ucok, Dewi, twins) with skill ratings; NPC chasers with pathfinding
- [ ] Streak, Raja Langit crown, bounty, 10-cut reward
- [ ] Sky events: Angin Kencang, Layangan Emas, Bang Jago boss with shared damage
- [ ] Collection, duplicates to coins, equip
- [ ] Warung: benang, reel, chase gear
- [ ] Save: DataStore profile with retries, admin flag skips saving
- [ ] UI: HUD, altitude bar, wind, event banner, Gesek bar, touch buttons, Koleksi, Warung, Toko, minimap
- [ ] Tutorial: 9 steps in the real game, new players only, saved in the profile, self-repairing, no store until finished
- [ ] Audio and VFX on the real events (cut twang, "Putusss!", landing, coins, rarity fanfare)

## Phase 4 · Store and release
- [ ] Icon, thumbnails, pass and product icons from the Flow images
- [ ] `scripts/roblox-release.mjs monetize`: 4 passes and 5 products with regional pricing on, read back from Roblox
- [ ] IDs in the game config; prices on screen from MarketplaceService
- [ ] Every purchase tested in Studio through the same grant function
- [ ] Release gate: admin panel removed, 0 left; publish; page (name, description, genre, devices, 12 players); public
- [ ] Every check in `release.md` §7 passes; admin panel reinstalled in Studio

## Phase 5 · Verify
- [ ] Studio: start Play and do nothing — character on the roof, kite in the air, tutorial step 1 on screen
- [ ] Finish the tutorial on keyboard and with the touch emulator; rejoin as a returning player, no tutorial
- [ ] Solo playtest of 15 minutes: duels, chases, every sky event, boss beaten alone at Benang 5
- [ ] Compare the game with the GDD and the blueprint, fix what differs, log it
