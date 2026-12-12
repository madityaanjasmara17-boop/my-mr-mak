# Chaos Santai: Siapa Tahan Terlama · Execution plan

Tick an item (`- [x]`) only after the item works and is checked. Keep every phase until the project is finished.

## Phase 1 · Design
- [x] GDD — written, creative-edge generic-check --gdd ran, 0 FAIL 0 WARN (clone 7/8 differ, 4 core rules), GDD §1 added "One player is enough", §9 renamed product to "Awan Putih"
- [ ] Visuals for every NPC, model and prop — none by design (GDD §11: no NPCs, weapons or enemies; HUD handled with ui-taste)
- [x] Map blueprint — written and verified

## Phase 2 · Assets
- [ ] Front T-pose image of every character and prop, numbered messages of at most 24 items each (Google Flow) — none: no characters, no props by design (GDD §11)
- [ ] Asset list with each model's route: detailed → AI 3D, simple or hard for AI 3D → Blender — none: no detailed models (chill style: soft pastel, no weapons/enemies)
- [ ] Detailed models in AI 3D, one front image each, then every detail compared beside the reference and fixed — none by design
- [ ] Simple models one part at a time — none by design
- [ ] Rig and every animation keyed by hand, no video, fixes — none by design (R6/R15 default players)
- [ ] Save in assets/<game>/ and insert into the open Roblox Studio — none by design (GDD §11: no enemies, no weapons, no other parts — only the island, the ball, sky)
- [ ] Roblox: Studio-only admin panel with one command per system — built always per roblox-gdd-ship, never shipped without release gate
- [ ] Songs, music and sound effects (ElevenLabs API) — chill piano music, soft wave/wind/ball chime sounds
- [ ] Character voices (MiniMax Audio website) — none by design (no characters with lines)

## Phase 3 · Build
- [ ] Map in the engine — island union, wave/tilt/wind/shake/ball (server scripts), HUD
- [ ] Core systems — chaos meter state machine, wave/tilt/shake/wind/ball events, round manager
- [ ] UI — HUD (Siapa Tahan Terlama, chaos dial, stand time, restart button, store button) with ui-taste brief
- [ ] Tutorial for new players, inside the real game — T1–T4 as in GDD §6, tested in Studio, returning player check after it

## Phase 4 · Verify
- [ ] Playtest every feature — run playtest: chaos events (wave, tilt, shake, wind, ball), no friction, ball push, wave, HUD, spawn
- [ ] Tutorial as a new player, and not shown again to a returning player
- [ ] Fix every bug found — re-run playtest after each fix round; when all green, write execution-log entry "All checks passed" and the GDD closes

## Phase 5 · Release (Roblox)
- [ ] Icon, thumbnails, pass and product icons (Google Flow) — soft pastel sky + wave + star ball icon, 3 thumbnails
- [ ] Game passes and developer products with regional pricing on, read back from Roblox — "Steady Hands", "Cold Feet", "Flat Walks", "Awan Putih"
- [ ] Release gate: admin panel removed, 0 left
- [ ] Publish, page, public — max players 100
- [ ] Every check in the release list passes
