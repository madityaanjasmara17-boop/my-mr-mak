# Lantai 10: Permainan Lift · Execution plan

**Mandatory realtime plan.** Update immediately on every completed step, scope adjustment, user request, or AI-initiated improvement. Tick `- [x]` only after verification.

- **Source bundle:** `Lantai10_PermainanLift_GDD_And_Assets_Bundle (3).zip` *(Full 20-Room Visual Edition V4 — upgraded from `(1).zip`)*
- **Places:** `p1` (`MenaraCakra_Lobby` — Start Place / Public Main Server), `p2` (`MenaraSungsang_Gameplay` — Sub-Place / Reserved Private Server)
- **Assets ready locally:** 2 GDD PDFs (25 pages: P1 11p V2 + P2 14p V4) · 35 visuals & maps (8 P1 + 20 P2 Rooms `R01–R20` + 7 P2 Map/Char/UI) · 17 audio files (2 BGM, 4 Voices, 11 SFX — byte-identical, all 17 Roblox SoundIds live)
- **Campaign scope (V4):** Mega Map `420×360` stud · 20 interconnected rooms (`R01–R20`) · 5 Sectors (`A–E`) · 5 Acts · 28 Objectives (`OBJ-01–OBJ-28`, 135–160 min) · 5 Auto-Save Checkpoints (`R02, R05, R11, R14, R19`) · 20 Lore (14 Notes + 6 Visual) · 5 Cutscenes · 4 Endings (`>=16/20` Lore for True Ending `02:15`)
- **Target engine:** 100% Roblox Studio (R6 Classic Blocky, zero Blender / external 3D)

## Phase 1 · ZIP Import, GDD Audit & Flexible Workspace Setup
- [x] Extract full ZIP bundle (GDD PDFs, 16 visuals, 17 audio files, manifest) into Workspace card and `assets/lantai-10-permainan-lift/`
- [x] Register `p1` (Lobby Menara Cakra) and `p2` (Gameplay Menara Sungsang) in Mr. Mak with `p[angka]` shorthand support
- [x] Read both full GDD PDFs (`GDD_Place1_Lobby_Menara_Cakra.pdf` 12p + `GDD_Place2_Gameplay_Menara_Sungsang.pdf` 13p)
- [x] Arrange flexible GDD-driven tabs: GDD Hub, `P1 · Lobby, NPCs & Shop`, `P2 · 20 Rooms & 28 Objectives`, `P2 · 20 Lore & 4 Endings`, per-place Visuals & Map, and per-place Roblox Sound tables
- [x] Upgrade card, PDFs, visuals, and manifest to **Full 20-Room Visual Edition (V4)** from `Lantai10_PermainanLift_GDD_And_Assets_Bundle (3).zip` (P1 V2 11p + P2 V4 14p, 35 visuals incl. 20 room renders `R01–R20`, `P2_mega_map_20_ruangan_5_sektor.jpg`, and `P2_ui_hud_objektif_bantuan_kanan_atas.jpg`, preserving all 17 live Roblox SoundIds, 9 monetization IDs, and GDD v1.1 decisions)

## Phase 2 · Roblox Asset Upload & ID Mapping
- [x] Create Roblox Experience with 2 Places (`MenaraCakra_Lobby` Start Place `74212063543693` + `MenaraSungsang_Gameplay` Sub-Place `117437777191047`, Universe `10781733170`) and record `LOBBY_PLACE_ID` & `PLAY_PLACE_ID` in `places.json` and `PlaceConfig.luau`
- [x] Upload Place 1 key visual assets (`07_custom_teleport_loading_screen.jpg` -> `rbxassetid://108589506586255`, `01_thumbnail_key_art.jpg` -> `rbxassetid://99285178904836`, `08_peta_topdown_lobby_menara_cakra.jpg` -> `rbxassetid://123083191424417`) to Roblox Asset Server
- [x] Upload Place 2 visual assets and fill remaining P2 Image/Decal IDs
- [x] Upload all 8 Place 1 audio assets (1 MP3 BGM, 2 WAV Voices, 5 WAV SFX) to Roblox Asset Server and populate `Roblox SoundId` table in `places/p1/audio.html`
- [x] Upload remaining 9 Place 2 audio assets and populate `places/p2/audio.html`

## Phase 3 · Build `p1` — Lobby Menara Cakra (Start Place · Roblox Studio Only)
- [x] Build the 6 Lobby Zones in R6 stud scale: Spawn Utama ("Menara Cakra — Est. 1988" + revolving glass door + rain windows + midnight city skyline), Meja Resepsionis (wall clock freezing at `02:14` every 5 min, interactive desk bell, empty key slot 504), Kafe & Toko Alat (espresso steam + glass artifact showcases), Pojok Urban Legend (`4-2-6-2-10-5` red-string corkboard + 3D red origami crane), Galeri Ending & Leaderboard (4 dynamic trophy pedestals + 2 live `SurfaceGui` boards + Like/Favorit CTA), and Zona 4 Lift Antrean (4 animated brass lifts, mechanical dials, 1–10 ritual buttons, glowing gold pads)
- [x] Build 4 R6 Lobby NPCs matching `04_lobby_npcs_r6_lineup.jpg`: Pak Darma, Mbak Rina, Bima, and Teknisi Hadi with server-validated dialogue, idle animation, & audio triggers (visually verified side-by-side in Studio)
- [x] Implement Art Deco Lobby HUD, Party Queue GUI (`Story` / `Normal` / `Cozy-Scare` + `+ UNDANG TEMAN` + Party Lore Boost), Buku Lore (`12/12`), Galeri Ending (`4/4`), and Shop & Loadout UI (Koin Cakra + 3D R6 ViewportFrame preview + non-P2W Gamepasses & Dev Product)
- [x] Implement `ElevatorQueueManager.server.lua` + `PrivatePlayTeleport.luau` (`4-2-6-2-10-5` ritual, `ReservedServerId` targeting `PLAY_PLACE_ID = 117437777191047`, `SetTeleportGui(CustomTeleportLoadingGui)`, `TeleportData`, 1.5s BGM fade-out + `sfx_p1_teleport_whoosh.wav`, 3x backoff retry 2s/4s/8s)
- [x] Build new-player interactive 3-step onboarding tutorial inside `p1` (non-blocking, golden 3D guide beam, DataStore persisted)
- [x] Make entrance glass door (`PintuPutarKaca`) static, add entrance/side/ceiling invisible walls + `PromptAnchor` on all 4 lifts, and implement Leader party creation (`[E]`), `Random` / `Friend Only` access (`IsFriendsWith`), player count (`1–4`), `30s` wait / automatic `5s` when full, and instant `MASUK LIFT` launch (saved Roblox Cloud v16)
- [x] Upgrade Shop & Loadout UI to gilded 1988 Art Deco showcase (`LobbyUIClient` + shared `CosmeticModels.luau`): Studio-native 3D models on all 5 physical item cards + Art Deco crest for non-physical Party Lore Boost, 4 miniature 3D Loadout slot tiles (zero raw IDs), live drag-to-rotate Dressing Mirror showing the player's actual avatar (R6/R15) wearing their active loadout + live try-on, clickable Koin Cakra info pill, and Art Deco Settings (`⚙`) modal with persistent ON/OFF toggle for `Karakter Game (Penjelajah)` vs Player's Own Avatar (default OFF, non-destructive live switching, forwarded in `TeleportData`); updated GDD v1.1 across `gdd.html`, `p1/systems.html`, `p2/narrative.html` (saved Roblox Cloud v21)

## Phase 4 · Build `p2` — Gameplay Menara Sungsang (Sub-Place · Reserved Private Server)
- [x] Implement `PrivateSessionManager.server.lua` + `ReplicatedFirst` (`CustomLoadingGui` + `PreloadAsync()`, ReservedServer anti-swap guard, 12s party ready timeout, respect `UseGameCharacter` opt-in setting without overriding player avatar by default, DataStore save before `TeleportAsync(LOBBY_PLACE_ID)`)
- [x] Build all 6 Floor-10 Zones in R6 stud scale: Lift Kedatangan (30s safe spawn), Koridor Utama Lantai 10 (4 lockers + curtains), Ruang Arsip & Mesin Ketik, Apartemen 504 Terkunci (keypad `5-0-4`), Balkon Langit Merah, and Ruang Panel Lift Utama
- [x] Build R6 Explorer tools (6 Key Items: Senter Kuningan, Kompas Frekuensi, Catatan Lore, Origami Bangau Merah, Jam Saku 02:14, Kartu Master Lift) and 4 R6 Entities matching `04_entitas_boss_npc_gameplay_r6.jpg` (Wanita Lantai 5, Bayangan Belboy, Penjaga Jam 02:14, Arwah Arsitek Suryo)
- [x] Implement 5 Cinematic Cutscenes (`Camera Rig & TweenService`: Pintu Dunia Balik 12s, Bayangan Lantai 5 10s, Gema 02:14 14s, Panel Menyala 9s, Epilog Pintu Pulang 15-18s)
- [x] Implement 12 Dual-Format Lore (8 Written Notes `#01-#08` + 4 Visual Lore clues), Soft-Scare (-6 dBFS ceiling + `Cozy-Scare` toggle), Solo/Party scaling (`[F] Tenangkan Teman`), and all 4 Endings (Normal, True `02:15`, Secret `Lantai 0`, Bad/Loop)
- [x] Implement in-match Dev Products (Teh Hangat 29 R$ max 1x/session, Petunjuk Kompas Arsitek 35 R$, Emote Lentera Party 49 R$)

## Phase 4B · V4 Upgrade in Roblox Studio (P1 V2 Checkpoints/20-Lore & P2 20-Room Mega Map)
- [ ] Upgrade `p1` (`74212063543693`) to V2 specs: 4-step Top-Right `Lobby Onboarding Helper` + free `[H] Bantuan Lobi` (`DPadUp`) + post-tutorial Campaign Progress Summary, expand Buku Lore & DataStore schema to `UnlockedLore[1..20]` + `HighestCheckpointAct (1..5)`, add Leader Lift choice **Mulai Baru (Babak 1) / Resume Checkpoint (Babak 2–5)** (`startAct` in `TeleportData`), enforce `StreamingEnabled=true` (`Min=96`, `Target=256`) + `ModelStreamingMode=Atomic` on 4 lifts, and verify R6 Anti-Glide animations on all 4 Lobby NPCs
- [x] Expand `p2` (`117437777191047`) to V4 Mega Map (`420×360` stud): build all 20 interconnected rooms (`R01–R20`) across 5 Sectors (`A–E`) matching `R01`–`R20` visual references and `P2_mega_map_20_ruangan_5_sektor.jpg` with `StreamingEnabled=true` (`Min=96`, `Target=256`) and per-sector preloading (saved Cloud v18)
- [x] Implement V4 5-Act / 28-Objective chain (`OBJ-01`–`OBJ-28`, 135–160 min) with Top-Right Smart Objective & `[H] Bantuan Petunjuk` HUD (10s 3D golden particle trail) matching `P2_ui_hud_objektif_bantuan_kanan_atas.jpg` (saved Cloud v18)
- [x] Implement 5 Auto-Save Checkpoints (`R02, R05, R11, R14, R19`) persisting active Objective (`OBJ-01..28`), 20 Lore, and Key Items to DataStore, plus `startAct (1..5)` resume spawn in `PrivateSessionManager` (saved Cloud v18)
- [x] Upgrade `p2` Lore & Cutscene locations to V4: expand to 20 Dual-Format Lore (14 Written + 6 Visual), move Cutscene 3 (*Gema Arsitek Suryo*) to `R14` Apartemen 504 (`OBJ-19`), place Clock `5-0-4` crack in `R11` Ruang Jaga Lt. 5 (`OBJ-14`), add free Teh Penenang in `R10` Klinik, and update True Ending `02:15` threshold to `>=16/20` Lore (saved Cloud v18)
- [x] Playtest `p2` V4 end-to-end in Roblox Studio (24/24 live E2E checks passed with 0 Luau errors: all 20 rooms, 28 objectives, Checkpoints 1–5 resume, `[H]` 10s golden trail, 20/20 Lore, 4 R6 Entities, 5 Cutscenes, 3 Dev Products, GDD v1.1 Avatar toggle, True Ending `02:15`, and Return-to-Lobby/Main Lagi sims; saved Cloud v18)
- [ ] Playtest `p1` V2 end-to-end in Roblox Studio once Place 1 (`74212063543693`) is opened & upgraded to V2

## Phase 5 · Anti-Swap Locks, Studio-Only Admin Panel & Playtest
- [x] Verify `p1` + `p2` anti-swap locks (`PlaceConfig`, `PlaceIdentity = LOBBY/PLAY`, `PlaceGuard`, `PrivatePlayTeleport`, `ExpectedPlaceRole = LOBBY/PLAY`, `release-play.json`, `verify-places.mjs` pass)
- [x] Build `p1` Studio-only Admin Panel (`StudioOnly` tagged, `RunService:IsStudio()` gated, mirrored to `projects/lantai-10-permainan-lift/studio-only/`) testing Koin, Daily Check-In, 12 Lore, 4 Endings, all Gamepasses/Dev Products, `02:14` Clock Freeze, Lift Launch, Tutorial & Zone Teleport
- [x] Build `p2` Studio-only Admin Panel (`StudioOnly` tagged, `RunService:IsStudio()` gated, mirrored to `projects/lantai-10-permainan-lift/studio-only/P2_README.luau`) testing 6 Zones, 3 Fuses, Apt 504, Key Artifacts, Origami Emas, 12 Lore, Cutscenes 1–4, Calm/Cozy-Scare/Penjelajah toggles, all 3 In-Match Dev Products, all 4 Endings, and Return-to-Lobby / Main Lagi teleport sims
- [x] Playtest `p1` end-to-end in Roblox Studio (0 script errors; verified HUD, Shop, Buku Lore, 4 Trophy Pedestals, `02:14` Clock Freeze, Tutorial, and Lift #1 `4-2-6-2-10-5` -> `ReservedServerId` teleport simulation targeting `117437777191047`)
- [x] Playtest `p2` end-to-end in Roblox Studio across 3 QA rounds (0 script errors; verified Cutscene 1 arrival & warm brass lift doors, 12/12 Lore + Parchment Reader, Apt 504 unlock, 3 Fuses + Boss Penjaga Jam 02:14 + Bayangan Belboy hunt + Wanita Lantai 5 + Arwah Suryo, all 3 Dev Products via `MarketplaceService:GetProductInfo` & 1x/session Teh Hangat cap, non-destructive `UseGameCharacter` ON/OFF & Cozy-Scare toggle, all 4 Endings incl. True Ending `02:15` Golden Dawn & Result Overlay, `sim_main_lagi` fresh ReservedServer GUID, and `sim_return_lobby` targeting `74212063543693`; saved Cloud v8)
- [ ] Live multi-server playtest after both Places are published: `p1` (`74212063543693`) live client join -> `ReserveServer` teleport -> `p2` (`117437777191047`) -> return to `p1` with live DataStore persistence

## Phase 6 · Release & Monetization
- [ ] Remove Studio-only Admin Panel completely (verify 0 remaining)
- [x] Create all 3 Game Passes (`2110837096` VIP 399 R$, `2111190941` Senter Lentera 149 R$, `2108247016` Tas Lore 249 R$) and all 6 Developer Products (`3740591332` Party Boost 49 R$, `3740591345` Skin Detektif 199 R$, `3740591355` Kompas Emas 100 R$, `3740591362` Teh Hangat 29 R$, `3740591369` Kompas Arsitek 35 R$, `3740591374` Emote Lentera 49 R$) on Universe `10781733170` with custom 512×512 icons, wire into `LobbyConfig.luau` + `roblox-ids.json`, and verify 9/9 via `MarketplaceService:GetProductInfo` in Studio Playtest (saved Cloud v22)
- [ ] Enable Managed / Regional Pricing on all 9 items (pending one-time creator acceptance of Managed Pricing terms in Creator Hub), set game icon/thumbnails, and publish both Places
