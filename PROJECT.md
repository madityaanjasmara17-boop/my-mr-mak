# Project: Ranch Masters — From Farmstead to Dino & Dragon Sanctuary

## Architecture
- **Framework & Runtime**: Roblox Luau (`--!strict`), Rojo 7+ project structure, Node.js v22 verification toolchain.
- **Service & Package Boundaries**:
  - `src/shared/`: Shared configs, data tables, transpiled bestiary part tables (`AnimalParts.luau`), client-server network definitions (`Net.luau`), and model procedural builders (`AnimalModelBuilder.luau`). Mapped to `ReplicatedStorage.Common`.
  - `src/server/`: Authoritative game loops (`MainServerController.luau`), plot & world level generators (`Level.luau`, `PlotManager.luau`), growth/feeding/mutation/breeding service (`AnimalGrowthAndMutationService.luau`), economy & shop service (`EconomyAndShopService.luau`), skill & rank service (`SkillAndRankService.luau`), server event manager (`EventManager.luau`), data persistence (`DataStoreManager.luau`), server-side mount/leash mechanics (`MountAndRidingServer.luau`), and Studio debug harness (`Debug.luau`). Mapped to `ServerScriptService.Core`.
  - `src/client/`: Procedural animation controller (`AnimalAnimationController.luau`), responsive HUD & modal controllers (`HUDController.luau`), leash & 3D flight controller (`MountFlightClient.luau`), and 8-step interactive tutorial controller (`TutorialController.luau`). Mapped to `StarterPlayer.StarterPlayerScripts.Client`.
  - Physical UI templates in `StarterGui` with Scale-only dimensions, `TextScaled = true`, and `UIAspectRatioConstraint`.
- **Data Flow**:
  - Client inputs -> `Net.luau` RemoteEvents/Functions -> Server validation -> State mutation -> Client UI/FX replication.
  - Zero client authority on economy, growth timers, breeding results, or rank progression.

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Rojo Project Configuration | `default.project.json` mapping `src/shared`, `src/server`, `src/client`, and `StarterGui` | M1 | Survey |
| 2 | Canonical Parts Code-Gen | `tools/gen-animalparts.mjs` transpiling `data/animal-parts.json` to `src/shared/AnimalParts.luau` | M1 | Survey |
| 3 | 18-Species Template Builder | `AnimalModelBuilder.luau` generating 54 templates in `ServerStorage.AnimalTemplates` | M1 | Survey / R1 |
| 4 | Procedural Motor6D Animation | Real-time procedural animation for Quadruped, BipedalDino, WingedQuadruped, WingedWyvern rigs | M1 | Survey / R1 |
| 5 | Central Grand Plaza (BP-01) | 300x300x45 plaza at (0,2,0) with Golden Dragon Fountain and 8 radial bridges | M2 | Survey / R2 |
| 6 | Beast & Egg Emporium (BP-02) | Emporium building at (-95,4,-75) with 3 shop wings and Pak Budi NPC | M2 | Survey / R2 |
| 7 | Grand Weighbridge & Bounty (BP-03) | Scale building at (95,4,-75) with live weight/payout display & 15m bounty board | M2 | Survey / R2 |
| 8 | Tamer's Guild Hall (BP-04) | Guild building at (-95,4,75) with leaderboard and skill displays | M2 | Survey / R2 |
| 9 | 8 Player 4-Era Ranch Plots (BP-05) | 8 plots at R=360 studs (140x140x65) with Farm, Safari, Dino, and Dragon zones | M2 | Survey / R2 |
| 10 | 4 Outer Exploration Biomes | South Meadow, East Forest, North Crater, West Dragonspine with proximity buffs | M2 | Survey / R2 |
| 11 | Upgradable Food Reactor | Mk.1 to Mk.8 Food Reactor placement and visual tier progression on plots | M2 | Survey / R2 |
| 12 | Plot Breeding Lab & Incubators | Dino Warm Fossil Incubator and Dragon Sanctum Altar placement on plots | M2 | Survey / R2 |
| 13 | Centralized Network Architecture | `src/shared/Net.luau` managing all RemoteEvents/RemoteFunctions | M3 | Survey / R3 |
| 14 | 3 Acquisition Methods | Direct Nursery spawn, Dino Fossil Incubator countdown, Dragon Altar ritual | M3 | Survey / R3 |
| 15 | Feeding & Growth System | Food consumption, happiness mechanics, Chrono-Growth acceleration | M3 | Survey / R3 |
| 16 | 9 Adult Mutation Tiers | Weighted mutation roll (sum 1000) with visual highlights and multipliers | M3 | Survey / R3 |
| 17 | Adult Breeding & Inheritance | Same-species breeding, cooldowns, mutation inheritance, super-baby bonus | M3 | Survey / R3 |
| 18 | Grand Weighbridge Sale Formula | Full mathematical sell formula matching Section 5 of GDD | M3 | Survey / R3 |
| 19 | Royal Bounty Board Contracts | 15-minute rotating contracts awarding 3.0x Cash and +2 SP | M3 | Survey / R3 |
| 20 | Periodic Byproduct Harvesting | $10 Chicken Eggs to $15,000,000 Astral Galaxy Cores collection | M3 | Survey / R3 |
| 21 | 10 Tamer Ranks Progression | 0 to 3,000,000 XP progression awarding 29 total Skill Points | M3 | Survey / R3 |
| 22 | 4 Skill Trees (20 Nodes) | NutriMastery, ChronoGrowth, GeneSplicing, Beastmastery (44 SP total) | M3 | Survey / R3 |
| 23 | 10-Minute Server Events | Rotating server events with global multiplier and visual stage alerts | M3 | Survey / R3 |
| 24 | Data Persistence | DataStoreManager with pcall self-healing, session caching, and auto-save | M3 | Survey / R3 |
| 25 | Physical StarterGui Setup | Scale-only, TextScaled=true, UIAspectRatioConstraint, Close buttons, visual feedback | M4 | Survey / R4 |
| 26 | Responsive HUD & Menus | Top/side HUD (Cash, Rank, XP, SP, Feed, Events) and interactive modal dialogs | M4 | Survey / R4 |
| 27 | Multi-Leash & Ground Riding | Leashing up to 3 animals, ground riding with [F], ride speed scaling | M4 | Survey / R4 |
| 28 | 3D Aerial Dragon Flight | Flight physics for 5 winged species with sky ring collision & boost | M4 | Survey / R4 |
| 29 | 8-Step Interactive Tutorial | Complete FTUE with golden beam waypoints, 10s SpottedGold pig, 60s InfernoDragon trial | M4 | Survey / R4 |
| 30 | Studio Debug Test Harness | `ServerStorage.RanchDebug` BindableFunction with 17 headless simulation commands | M5 | Survey / R5 |
| 31 | Automated Node.js Verification | `tools/verify-ranch.mjs` running 5 comprehensive test suites | M5 | Survey / R5 |
| 32 | Workspace Deliverables Sync | `tools/build-gdd-pages.mjs` syncing codebase.html, index.html, bestiary.html | M5 | Survey / R5 |
| 33 | Adversarial Coverage Hardening | White-box stress testing, edge-case coverage, and zero-defect gate | M5 | Survey / R5 |
| 34 | Forensic Integrity Audit | Systematic anti-cheat static and runtime validation by Forensic Auditor | M5 | Survey / R5 |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Architecture, Code-Gen & 54 Animal Templates | Features 1-4: Rojo layout, `tools/gen-animalparts.mjs`, `AnimalParts.luau`, `AnimalModelBuilder.luau`, 54 templates in `ServerStorage.AnimalTemplates`, Motor6D procedural animations | none | DONE |
| M2 | World Builder, Plaza & 4-Era Plots | Features 5-12: `Level.luau`, Central Plaza BP-01 to BP-04, 8 Player Plots BP-05 at R=360, 4 Era zones, Food Reactor Mk.1-8, 4 Outer Biomes with proximity buffs | M1 | DONE |
| M3 | Core Tycoon Gameplay, Mutation & Economy | Features 13-24: `Net.luau`, 3 Acquisition flows, feeding & growth, 9 mutation tiers, breeding, Weighbridge sale, Royal Bounty, Byproducts, 10 Ranks, 4 Skill Trees, Events, DataStore | M1, M2 | DONE |
| M4 | Responsive UI, Mount/Flight & 8-Step Tutorial | Features 25-29: Physical StarterGui, HUD/Modals, Multi-leash, Ground riding, 3D aerial flight, 8-Step FTUE tutorial with 10s pig & 60s InfernoDragon trial | M2, M3 | DONE |
| M5 | Final Milestone: Test Harness, Verification Suite & Hardening | Features 30-34: `ServerStorage.RanchDebug`, `verify-ranch.mjs`, `build-gdd-pages.mjs` sync, 100% E2E test pass, Tier 5 adversarial hardening, forensic audit | M1-M4 | IN_PROGRESS |

## Interface Contracts

### M1 ↔ M2 / M3 (`AnimalParts.luau` & `AnimalModelBuilder.luau`)
- `AnimalParts.SpeciesData[speciesName]`:
  `{ era: string, rig: string, parts: { [number]: PartSpec }, baseWeight: number, buyPrice: number, baseSellPrice: number, rideSpeed: number, flightCapable: boolean }`
- `AnimalModelBuilder.BuildAnimalModel(speciesName: string, isBaby: boolean): Model`:
  Constructs and returns model with RootPart, Motor6D hierarchy, SaddleSeat (if mountable), Attachment-based ProximityPrompt, and BillboardGui NameTag.
- `AnimalModelBuilder.BuildEggModel(speciesName: string): Model`:
  Constructs Egg model with pulsing attachment and interaction prompt.
- `AnimalModelBuilder.InitializeServerStorageTemplates(): Folder`:
  Builds `ServerStorage.AnimalTemplates` with all 54 templates.

### M2 ↔ M3 / M4 (`Level.luau` & `PlotManager.luau`)
- `Level.BuildWorld()`: Constructs Central Plaza, Biomes, and static environmental collision geometry.
- `PlotManager.GetPlot(plotIndex: number)`: Returns Plot folder with `Zones` (1-4), `Incubator`, `Altar`, `BreedingLab`, `FoodMachine`, and `SpawnCFrame`.
- `PlotManager.GetBiomeBuff(position: Vector3)`: Returns active biome buff (`"MeadowHappiness"`, `"JurassicIncubation"`, `"DragonFlightXP"`, or `nil`).

### M3 ↔ M4 (`Net.luau`)
- RemoteEvents:
  - `FeedAnimal`: `(animalId: string)`
  - `CollectFood`: `(plotIndex: number)`
  - `SellAnimal`: `(animalId: string)`
  - `ClaimBounty`: `(bountyId: string, animalId: string)`
  - `UnlockSkill`: `(treeName: string, nodeIndex: number)`
  - `StartBreeding`: `(parent1Id: string, parent2Id: string)`
  - `MountAnimal`: `(animalId: string, mountState: boolean)`
  - `LeashAnimal`: `(animalId: string)`
- RemoteFunctions:
  - `BuyEgg`: `(speciesName: string) -> boolean, string`
  - `GetPlayerData`: `() -> PlayerStateTable`

### All Modules ↔ M5 (`Debug.luau` & `ServerStorage.RanchDebug`)
- `ServerStorage.RanchDebug.OnInvoke(command: string, args: table) -> table`:
  - `InspectState`: `(player: Player) -> StateTable`
  - `SimulateBuy`: `(player: Player, species: string) -> boolean`
  - `SimulateIncubate`: `(player: Player, eggId: string, instant: boolean) -> boolean`
  - `SimulateFeed`: `(player: Player, animalId: string, count: number) -> boolean`
  - `SimulateGrow`: `(player: Player, animalId: string, forcedMutation: string?) -> boolean`
  - `SimulateBreed`: `(player: Player, p1: string, p2: string) -> boolean`
  - `SimulateSell`: `(player: Player, animalId: string) -> number`
  - `SimulateRankUp`: `(player: Player, targetRank: number) -> boolean`
  - `SimulateTutorialStep`: `(player: Player, step: number) -> boolean`

## Code Layout
```
projects/peternakan-tycoon/
├── default.project.json
├── data/
│   └── animal-parts.json
├── tools/
│   ├── gen-animalparts.mjs
│   ├── verify-ranch.mjs
│   ├── build-gdd-pages.mjs
│   └── render-ranch-assets.mjs
├── src/
│   ├── shared/
│   │   ├── AnimalConfig.luau
│   │   ├── AnimalParts.luau (transpiled)
│   │   ├── AnimalModelBuilder.luau
│   │   └── Net.luau
│   ├── server/
│   │   ├── MainServerController.luau
│   │   ├── Level.luau
│   │   ├── PlotManager.luau
│   │   ├── AnimalGrowthAndMutationService.luau
│   │   ├── EconomyAndShopService.luau
│   │   ├── SkillAndRankService.luau
│   │   ├── EventManager.luau
│   │   ├── DataStoreManager.luau
│   │   ├── MountAndRidingServer.luau
│   │   └── Debug.luau
│   └── client/
│       ├── AnimalAnimationController.luau
│       ├── HUDController.luau
│       ├── MountFlightClient.luau
│       └── TutorialController.luau
```
