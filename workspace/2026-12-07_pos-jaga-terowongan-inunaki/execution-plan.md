# Pos Jaga: Terowongan Inunaki · Execution plan

**Mandatory realtime plan.** Update immediately on every completed step, scope adjustment, user request, or AI-initiated improvement. Tick `- [x]` only after verification.

- **Source bundle:** `PosJaga_TerowonganInunaki_GDD_And_Assets_Bundle.zip` (`59` files: `2` GDD PDFs, `40` visuals, `16` WAV audio tracks, `ASSET_MANIFEST.txt`)
- **Places:**
  - `p1` — **Pos Induk Proyek Inunaki** (Start Place · Public Social Lobby Hub · 12–20P · 180×150 studs · 5 Zona Z1–Z5)
  - `p2` — **Kompleks Terowongan Lama Inunaki** (Sub-Place · Private Reserved Server · 1–4P Co-Op · 460×360 studs · 20 Ruangan `R01–R20`, 5 Sektor A–E)
- **Campaign scope:** 7 Hari Slow-Burn · 28 Objektif (`OBJ-01..OBJ-28`, 155 menit) · 7 Auto-Save Checkpoints (`CP-1..CP-7` di R03) · 9 NPC/Entitas R6 (3 P1 + 6 P2, Anti-Gliding) · 4 Cutscene (`CS-01..CS-04`) · 4 Ending (Normal, True, Bad, Secret) · Audio `en-US` + Subtitle ID default
- **Production rule:** 100% inside Roblox Studio (`roblox-npc-only`, `roblox-npc-map-design`, `roblox-gdd-ship`, `roblox-lobby-private-server`, `roblox-open-cloud`) — ZERO Blender, ZERO external AI 3D.

---

## Phase 1 · ZIP Import, GDD Analysis & Workspace Card Setup
- [x] Extract full ZIP bundle (`59` files) into `workspace/2026-12-07_pos-jaga-terowongan-inunaki/` and mirror engine assets (`57` files) into `assets/pos-jaga-terowongan-inunaki/`
- [x] Read both official GDD PDFs completely (`GDD_Place1_Lobby_PosJaga_TerowonganInunaki.pdf` 12 hal. & `GDD_Place2_Gameplay_PosJaga_TerowonganInunaki.pdf` 26 hal.)
- [x] Arrange 12 flexible GDD-driven Mr. Mak tabs (`GDD Hub`, `P1` Lobby/NPCs/Shop + Visuals & Map + Audio & SFX, `P2` 20 Rooms & 28 Objectives + Entities/Cutscenes/4 Endings + Visuals & Map + Audio & SFX, plus mandatory realtime `Execution plan` & `Execution log`)
- [x] Register Places `p1` and `p2` in `workspace/workspace.json` and verify all media links, audio players, and JSON integrity

## Phase 2 · Roblox Experience Setup & Open Cloud Asset Upload
- [x] Create / bind Roblox Experience (Universe) with Start Place (`P1 · Pos Induk Proyek Inunaki`) and Sub-Place (`P2 · Kompleks Terowongan Lama Inunaki`) and record `UniverseId`, `P1 PlaceId`, `P2 PlaceId` in `gdd.html` & `assets/pos-jaga-terowongan-inunaki/roblox-ids.md`
- [x] Upload all 16 WAV audio assets (2 BGM, 4 en-US Voices, 10 SFX) via Roblox Open Cloud (`scripts/roblox-opencloud.mjs`), grant Experience Use permissions to the Universe, and update SoundIds in `places/p1/audio.html` & `places/p2/audio.html`
- [x] Upload required 2D visual assets (Thumbnail Key Art, Custom Teleport Loading Screen, Papan Proyek/Larangan/Ending Decals, UI Icons) and record Image/Decal IDs

## Phase 3 · Place 1 Build (`p1` · Pos Induk Proyek Inunaki — Start Place Lobby)
- [ ] Build 180×150 studs circular Lobby Hub following single official map `p1_02_master_map_lobby_resmi.jpg` across all 5 zones (`Z1` Kedatangan, `Z2` Briefing & Checkpoint, `Z3` Gudang Loadout, `Z4` Garasi 4 Bay Truk Patroli, `Z5` Arsip 4 Ending & Global Leaderboard) with Roblox Future lighting & mountain fog
- [ ] Build 3 anchored Classic R6 Lobby NPCs (`NPC_ForemanKenji` Z2, `NPC_ClerkSato` Z3, `NPC_ArchivistMei` Z5) with anti-gliding `Motor6D` idle/interact animations and audio + Indonesian subtitles
- [ ] Implement Top-Right Lobby Onboarding Helper (`PERSIAPAN SHIFT INUNAKI (0/3)` + `[H]` 10s golden floor arrow to Z4) so new players understand how to start in <25 seconds
- [ ] Implement server-authoritative DataStore (`ProfileStore` / `UpdateAsync()` + `SessionLockId`), Day 1–7 Checkpoint selector (`Board_Checkpoint7Days`), 100% Non-P2W Cosmetic Shop (`Skin_Lantern1988` 350 Yen, `Outfit_NeonRaincoat` 500 Yen, `Pass_VIPForemanPack` 149 R$, `Pass_ArchiveSoundtrack` 79 R$), and Ending Archive + `OrderedDataStore` Speedrun Leaderboard
- [ ] Implement 4 Patrol Truck Bays (`Pad_PatrolTruck_1..4`) with 1–4P party queue, 15s countdown, `ReserveServer()` + `TeleportAsync()` (3× retry `2s/4s/6s`), `SetTeleportGui()` custom loading screen, and all 5 `roblox-lobby-private-server` anti-swap locks
- [ ] Implement Studio-only Admin Panel (`RunService:IsStudio()` guarded, must never ship in release) and verify P1 QA Checklist + live Studio Playtest

## Phase 4 · Place 2 Build (`p2` · Kompleks Terowongan Lama Inunaki — Private Reserved Server)
- [x] Enforce Reserved Private Server runtime guard (`PrivateServerId ~= ""` & `PrivateServerOwnerId == 0`, kick/redirect to P1 if joined directly outside Studio) + `ReplicatedFirst` custom loading hold + `Workspace.StreamingEnabled = true` (`256/96/Opportunistic`, `ModelStreamingMode = Atomic` on key models)
- [x] Build 460×360 studs 20-Room Complex (`R01–R20`) across 5 sectors (`A–E`) following single official map `p2_00_mega_master_map_resmi.jpg`, ensuring 18–26 stud corridors, loop rotations via `R09`/`R12`, props, lighting, and every room's hiding spot
- [x] Build all 13 server-authoritative interactive world objects & anti-guessing puzzles (`Radio_ShiftDesk`, `Bed_AdvanceDay`, `Gen_MainDiesel`, `Safe_PumpRoom` `0417`, `Safe_Archive1988` `1988`, `Phone_SOSBooth`, `Levers_RailSignal` `ATAS-BAWAH-ATAS`, `Trunk_OldSedan` `7392`, `Box_ShrineOffering`, `Tray_MedicalCassette`, `Breakers_VaultR15` `2-1-3`, `Box_HeadmanAltar`, `Pedestals_WellR19`)
- [x] Build and wire all 28 chained objectives (`OBJ-01..OBJ-28`) across Days 1–7 (155 min) with 7 persistent Auto-Save Checkpoints at `R03` (`CP-1..CP-7`), Top-Right Objective & Free `[H]` 3D Golden Compass Helper HUD (10s duration, 12s cooldown), Exploration HUD, Lore/Keypad/Ending UI, and Solo vs 2–4P Co-Op scaling
- [x] Build all 6 Classic R6 Place 2 NPCs/Entities (`Kakek Genji`, `Turis Rina`, `Penjaga Bayangan`, `Warga Berkabut`, `Manifestasi SOS`, `Sesepuh Inunaki` Boss) with full anti-gliding R6 animation contracts (`Animator` / `Motor6D`), `PathfindingService`, sound detection, and Boss Phase 2
- [x] Wire 4 Cinematic Cutscenes (`CS-01..CS-04`), 4 Server-Authoritative Endings (Normal, True, Bad, Secret) with Yen/Badges/Unlockables, Return-to-Lobby teleport (`PLACE1_ID`), dynamic BGM (`0.25` H1–3 → `0.50` H4–7), Subtitle ID default, and `Reduce Flashing / Comfort Mode`
- [x] Implement Studio-only Admin Panel (day/objective jump, puzzle skip, entity toggle, ending trigger — must never ship)

## Phase 5 · End-to-End Verification & Multi-Place Playtest
- [ ] Verify Place 1 QA Checklist (3 NPCs anchored & animated, single map Z1–Z5, `[H]` arrow to Z4, 1–4P ReservedServer teleport with custom loading screen, 0 Luau/audio 403 errors)
- [x] Verify Place 2 QA Checklist (single map R01–R20, ≥18 stud corridors, all 28 objectives & `[H]` hints, all 6 R6 animation contracts, all puzzle clues physically verified, all 4 cutscenes & 4 endings + Return-to-Lobby)
- [x] Test Solo (1P auto-revive Kakek Genji H4–6) and Co-Op (2–4P Downed 35s / 3s revive + shared objective/code sync), cross-platform 3Cs (PC/Mobile/Gamepad), and `Reduce Flashing / Comfort Mode`
- [x] Fix every bug found and record every change in realtime in `execution-log.md`

## Phase 6 · Release & Live Ops (`roblox-gdd-ship` & `roblox-open-cloud`)
- [ ] Remove Studio-only Admin Panel from both P1 & P2 (verify 0 admin scripts remain)
- [ ] Create & configure Game Passes (`Pass_VIPForemanPack` 149 R$, `Pass_ArchiveSoundtrack` 79 R$) and Badges (4 Ending Badges) with Regional Pricing enabled on every paid item
- [ ] Upload Experience Icon & Thumbnails (`p1_01_thumbnail_key_art.jpg`, Lobby/Tunnel captures), publish both Places (`P1` Start Place + `P2` Sub-Place), set public, and verify end-to-end live join & teleport
