# Architecture Survey & Engineering Blueprint
# Ranch Masters: From Farmstead to Dino & Dragon Sanctuary

> **Survey Date:** 2026-10-24  
> **Author:** Architecture Explorer (`teamwork_preview_explorer_survey_3`)  
> **Target Project:** `projects/peternakan-tycoon/`  
> **Reference Sibling:** `projects/nasgor-km13/`  
> **Authoritative Standards:** `C:\Users\Admin\.gemini\GEMINI.md`, `C:\Users\Admin\.gemini\role\game_dev.md`, `ORIGINAL_REQUEST.md`

---

## 1. Executive Summary & Architectural Vision

The objective of **Ranch Masters: From Farmstead to Dino & Dragon Sanctuary** is to deliver a production-grade, 8-player multiplayer Roblox fantasy tycoon and creature breeding simulator. Players progress across **4 Eras** (Farmstead, Wild Safari, Jurassic Dinos, and Mythic Dragons) across an extensive **1200×1200 world**. 

The system relies on five foundational technical pillars:
1. **Procedural `ServerStorage.AnimalTemplates` & Motor6D Animation**: All 18 species (54 model templates: `Baby_<Species>`, `Adult_<Species>`, `Egg_<Species>`) are constructed 100% by script without external mesh dependencies, utilizing exact part separations from `data/animal-parts.json` and animated via procedural trigonometric `Motor6D` rigs.
2. **Clean Rojo-Compatible Sibling Architecture**: Modeled directly on the proven architecture in `projects/nasgor-km13`, the codebase must transition from a flat directory into modular `src/shared`, `src/server`, and `src/client` folders mapped cleanly via `default.project.json`.
3. **Headless Studio Test Harness (`ServerStorage.RanchDebug`)**: A Studio-only `BindableFunction` dispatcher allowing end-to-end simulation of buying, feeding, incubating, growing, mutating, breeding, harvesting, selling, ranking up, mounting, and tutorial progression without requiring human manual clicking.
4. **Strict Roblox Compliance & Anti-Lag Laws**: Strict enforcement of rules from `GEMINI.md` and `role/game_dev.md`: Scale-only UI (0 pixel offset), `TextScaled = true`, `UIAspectRatioConstraint`, physical UI in `StarterGui` (no script-generated UI), explicit modal close buttons, Attachment-parented `ProximityPrompt`s (preventing camera culling), server network ownership, and timestamp-based cooldowns.
5. **Node.js Verification & Synchronized Workspace Deliverables**: Automated validation script (`verify-ranch.mjs`) ensuring 100% integrity of all Luau modules, formulas, UI rules, and synchronized updates to `workspace/2026-10-20_peternakan-tycoon/` (`codebase.html`, `bestiary.html`, `index.html`) and `workspace/workspace.json`.

---

## 2. Sibling Architecture Patterns (`projects/nasgor-km13`)

The sibling project `projects/nasgor-km13` provides a proven, highly modular architecture that has successfully passed full Studio synchronization and gameplay verification.

### 2.1 Rojo Layout & Container Mapping (`default.project.json`)

`nasgor-km13` organizes its source tree using standard Rojo DataModel mappings:

```json
{
  "name": "NasgorKM13",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "Shared": {
        "$path": "src/shared"
      }
    },
    "ServerScriptService": {
      "Server": {
        "$path": "src/server"
      }
    },
    "StarterPlayer": {
      "StarterPlayerScripts": {
        "Client": {
          "$path": "src/client"
        }
      }
    }
  }
}
```

#### Application to `peternakan-tycoon`:
For `peternakan-tycoon`, the same clean separation should be adopted:
- `ReplicatedStorage.Shared` (`src/shared`): Shared configs (`AnimalConfig.luau`), generated part tables (`AnimalParts.luau`), procedural builders (`AnimalModelBuilder.luau`), procedural animation controllers (`AnimalAnimationController.luau`), riding logic (`MountAndRidingShared.luau`), leash tools (`HerdingToolShared.luau`), and network remotes (`Net.luau`).
- `ServerScriptService.Server` (`src/server`): Entry point (`init.server.luau`), server services (`PlotManager.luau`, `Level.luau`, `AnimalGrowthAndMutationService.luau`, `EconomyAndShopService.luau`, `SkillAndRankService.luau`, `EventManager.luau`, `DataStoreManager.luau`), and the test harness (`Debug.luau`).
- `StarterPlayer.StarterPlayerScripts.Client` (`src/client`): Entry point (`init.client.luau`), client controllers (`TutorialController.luau`, `MountFlightClient.luau`, `UIController.luau`, `AudioClient.luau`, `WorldClient.luau`).
- `StarterGui`: Physical GUI models/folders referencing responsive screen designs.

---

### 2.2 Server Lifecycle & Dependency Injection (`init.server.luau`)

In `nasgor-km13/src/server/init.server.luau`:
1. **Network Initialization First**: `Net.setup()` runs before any services, creating all remotes in `ReplicatedStorage.Remotes`.
2. **Physics & Collision Groups**: Collision groups (`PhysicsService.RegisterCollisionGroup`) are established for NPC, Player, and Animal collisions.
3. **World & Template Building**: `Level.build()`, `Level.applyLighting()`, and `Actors.build()` run during boot so templates exist in `ServerStorage` prior to player connection.
4. **Context Dependency Injection (`ctx`)**: Services do not tightly couple via circular `require()`. Instead, an explicit context table `ctx` is constructed:
   ```luau
   local ctx = {
       Game = Game,
       Director = Director,
       Stall = Stall,
       Env = Env,
       Actors = Actors,
       Level = Level,
       Shop = Shop,
   }
   for _, module in { Game, Director, Stall, Env, Level } do
       if module.init then
           module.init(ctx)
       end
   end
   ```
5. **Heartbeat & Error Recovery**: The main loop runs under `RunService.Heartbeat` wrapped in `pcall`:
   ```luau
   RunService.Heartbeat:Connect(function(dt)
       local ok, err = pcall(Game.update, dt)
       if not ok then
           warn("[KM13] update:", err)
       end
   end)
   ```
6. **Graceful Shutdown**: `game:BindToClose()` iterates active players to flush DataStores with a safety timeout.
7. **Debug Harness Setup**: `Debug.setup(ctx)` is initialized at the end of the boot sequence.

---

### 2.3 Network Topology & Remote Management (`src/shared/Net.luau`)

In `nasgor-km13`, remote creation is centralized in `src/shared/Net.luau`:
- Eliminates hardcoded `Instance.new("RemoteEvent")` scattered across disparate server scripts.
- Eliminates client-side race conditions or `WaitForChild` infinite yielding.
- Server creates the `Remotes` folder and populates declared `RemoteEvent` and `RemoteFunction` instances.
- Client awaits the `Remotes` folder and retrieves typed remotes through helper methods `Net.event(name)` and `Net.func(name)`.

```luau
-- projects/nasgor-km13/src/shared/Net.luau pattern
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}
local EVENTS = { "FeedAnimal", "LeashToggle", "MountAnimal", "DismountAnimal", "ServerEventNotification", "TutorialStep" }
local FUNCTIONS = { "BuyAnimal", "SellAnimal", "HarvestByproduct", "UpgradeMachine", "UpgradeSkill", "BreedAnimals", "GetPlotInfo" }

local folder: Folder? = nil

local function getFolder(): Folder
    if folder then return folder end
    if RunService:IsServer() then
        local existing = ReplicatedStorage:FindFirstChild("Remotes")
        if existing then existing:Destroy() end
        local created = Instance.new("Folder")
        created.Name = "Remotes"
        for _, name in EVENTS do
            local remote = Instance.new("RemoteEvent")
            remote.Name = name
            remote.Parent = created
        end
        for _, name in FUNCTIONS do
            local remote = Instance.new("RemoteFunction")
            remote.Name = name
            remote.Parent = created
        end
        created.Parent = ReplicatedStorage
        folder = created
    else
        folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
    end
    return folder :: Folder
end

function Net.event(name: string): RemoteEvent
    return getFolder():WaitForChild(name) :: RemoteEvent
end

function Net.func(name: string): RemoteFunction
    return getFolder():WaitForChild(name) :: RemoteFunction
end

function Net.setup()
    getFolder()
end

return Net
```

---

### 2.4 Code Generation from Canonical JSON Data (`gen-ghostparts.mjs`)

In `nasgor-km13`, `tools/gen-ghostparts.mjs` reads `data/ghost-parts.json` and transpiles it into `src/shared/GhostParts.luau`. This ensures:
- Single Source of Truth (SSOT): All 3D part dimensions, positions, colors, and Motor6D attachments are maintained in JSON.
- Model sheets, documentation, and the live Luau game engine read identical coordinates without human transcription errors.
- In `peternakan-tycoon`, a similar `gen-animalparts.mjs` script transforms `data/animal-parts.json` into `src/shared/AnimalParts.luau`, providing `AnimalModelBuilder.luau` with exact part coordinates for all 18 species.

---

### 2.5 Studio Synchronization Workflow (`tools/sync-studio.mjs`)

`nasgor-km13/tools/sync-studio.mjs` connects directly to Roblox Studio's built-in MCP server via `execute_luau` with `datamodel_type: "Edit"`:
- Pushes `src/shared` to `ReplicatedStorage.Shared`.
- Pushes `src/server` to `ServerScriptService.Server`.
- Pushes `src/client` to `StarterPlayer.StarterPlayerScripts.Client`.
- Avoids external file watchers or unauthorized wrappers; adheres 100% to MCP standards.
- Re-executes level generation (`--level`) and model generation (`--models`) directly inside the Studio Edit session.

---

## 3. Debug Test Harness Pattern (`ServerStorage.RanchDebug`)

### 3.1 Design Philosophy & Sibling Benchmark

The sibling benchmark `ServerStorage.KM13Debug` demonstrates how play-tests and automated headless agents can drive game state directly from Studio's command bar or MCP sessions without needing client UI interactions.

### 3.2 Studio-Only Safety & Initialization Contract

`RanchDebug` must be strictly gated so that it **never** compiles or activates in live public production servers:

```luau
-- src/server/Debug.luau
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Debug = {}

function Debug.setup(ctx)
    if not RunService:IsStudio() then
        return
    end

    local old = ServerStorage:FindFirstChild("RanchDebug")
    if old then
        old:Destroy()
    end

    local fn = Instance.new("BindableFunction")
    fn.Name = "RanchDebug"

    local commands: { [string]: (...any) -> any } = { ... }

    fn.OnInvoke = function(cmd: string, ...)
        local handler = commands[cmd]
        if not handler then
            return { ok = false, error = "Unknown command: " .. tostring(cmd) }
        end
        local success, result = pcall(handler, ...)
        if not success then
            return { ok = false, error = tostring(result) }
        end
        return { ok = true, data = result }
    end

    fn.Parent = ServerStorage
end

return Debug
```

---

### 3.3 Required `RanchDebug` Command Inventory & Interface Contract

To enable 100% automated inspection and end-to-end verification across all core gameplay loops, `ServerStorage.RanchDebug` must implement the following commands:

| Command | Arguments | Return Value | Functional Description |
| :--- | :--- | :--- | :--- |
| `state` | `(player: Player?)` | `Table (RanchState)` | Returns comprehensive snapshot: active event, player cash, rank, SP, plot animal count, food machine level, active bounties. |
| `buy` | `(species: string, player: Player?)` | `Model (Animal)` | Simulates purchasing an animal, deducting cash (with skill discounts), spawning into pen, attaching Motor6D animation. |
| `feed` | `(animal: Model, player: Player?)` | `Table (Hunger, Happiness)` | Feeds target animal, restores Hunger to 100, grants +5 XP, triggers happiness increment. |
| `grow` | `(animal: Model, progressPercent: number?)` | `Number (GrowthProgress)` | Sets growth progress directly. If `progressPercent >= 100`, invokes `TriggerAdulthood` metamorphosis. |
| `adulthood`| `(animal: Model, forceMutation: string?)` | `Model (AdultAnimal)` | Forces immediate metamorphosis from `Baby_<Species>` to `Adult_<Species>` with optional forced mutation roll. |
| `mutate` | `(animal: Model, mutationTier: string)` | `Table (Mutation, Multiplier)` | Directly applies one of the 9 mutation tiers (`None`, `Albino`, `SpottedGold`, `Magma`, `Frostbite`, `ShadowPhantom`, `PureGold`, `CrystalAmethyst`, `CosmicVoid`) and updates visuals/NameTag. |
| `breed` | `(parentA: Model, parentB: Model, player: Player?)` | `Model (BabyAnimal)` | Executes same-species breeding in the plot's Breeding Lab, applying mutation inheritance rolls, super-baby weight bonus, and cooldowns. |
| `incubate` | `(species: string, plotIndex: number, fastForward: boolean?)` | `Table (Status, RemainingSec)` | Places Dino egg in Warm Fossil Incubator or Dragon egg on Sanctum Altar, with optional instant-hatch flag. |
| `harvest` | `(animal: Model, player: Player?)` | `Table (Byproduct, Value)` | Harvests passive byproduct (e.g. Chicken Eggs, Dragon Crystals), crediting player Cash and XP. |
| `sell` | `(animal: Model, player: Player?)` | `Table (Payout, XP, BountyBonus)` | Simulates sale at Grand Weighbridge, executing 6-factor pricing formula and crediting player. |
| `bounty` | `(action: "inspect" \| "refresh" \| "match", ...)` | `Table (Bounties)` | Inspects or forces active Royal Bounty contracts (`3.0x Cash + 2 SP`), or matches an animal for payout. |
| `rankUp` | `(targetRank: number, player: Player?)` | `Table (Rank, SP, MaxAnimals)` | Directly sets player Tamer Rank (1–10), unlocking max capacity, skill nodes, and rewarding earned SP. |
| `unlockSkill` | `(branch: string, level: number, player: Player?)` | `Table (Branch, Level, Modifiers)` | Directly unlocks skill nodes across `NutriMastery`, `ChronoGrowth`, `GeneSplicing`, or `Beastmastery`. |
| `mount` | `(animal: Model, player: Player?)` | `Boolean` | Simulates mounting animal's `SaddleSeat`, verifying speed multipliers and flight capabilities for winged species. |
| `tutorial` | `(step: number, player: Player?)` | `Table (CurrentStep, Status)` | Jumps to or completes FTUE tutorial step (1 to 8), including fast-tracked 10s starter pig and Step 8 InfernoDragon trial. |
| `event` | `(eventId: string?, action: "start" \| "stop")` | `Table (EventId, Modifiers)` | Triggers or clears 10-minute Server Events (`GoldenRush`, `TravelingSultan`, `MutagenicFog`, `SacredBeastRodeo`). |
| `clear` | `(player: Player?)` | `Boolean` | Resets player plot, clearing animals and resetting starter base for test idempotency. |

---

## 4. Roblox Mandatory Compliance Rules & Standards

Rigorous enforcement of protocols from `GEMINI.md` and `role/game_dev.md` is mandatory.

### 4.1 UI & GUI Laws (Anti-Squash / Anti-Ugly UI)

1. **Scale-Only Layout (`Offset = 0` Rule)**:
   - **Mandate**: All `Size` and `Position` properties across `ScreenGui`, `Frame`, `TextButton`, `ImageLabel`, etc., **MUST** use `UDim2.new(scaleX, 0, scaleY, 0)` or `UDim2.fromScale(scaleX, scaleY)`.
   - **Rationale**: Absolute pixel offsets cause UI to run off-screen on smartphones or look microscopically small on 4K monitors.
   - **Prohibition**: Never use pixel offsets (e.g., `UDim2.new(0, 450, 0, 300)`) for screen containers.

2. **Responsive Text Scaling (`TextScaled = true`)**:
   - **Mandate**: Every `TextLabel`, `TextButton`, and `TextBox` **MUST** have `TextScaled = true`.
   - **Rationale**: Prevents text truncation, wrapping overflow, or illegible fonts across mobile and tablet viewports.

3. **Aspect Ratio Preservation (`UIAspectRatioConstraint`)**:
   - **Mandate**: All primary UI containers, icon buttons, shop item cards, and HUD modals **MUST** contain a `UIAspectRatioConstraint`.
   - **Rationale**: Prevents elements from squashing or stretching into distorted ovals/rectangles when screen dimensions transition between ultra-wide monitors and portrait mobile screens.

4. **Physical UI in `StarterGui` (Ban on Script-Generated UI)**:
   - **Mandate**: GUI elements **MUST NOT** be dynamically instantiated via `Instance.new("ScreenGui")` or `Instance.new("Frame")` in client scripts. All UI templates must exist physically in `StarterGui`.
   - **Rationale**: Physical UI allows visual inspection, styling, positioning, and direct editing in Studio.
   - **Role of Client Script**: Client scripts act solely as **Controllers** that retrieve physical UI references via `WaitForChild("ElementName", 5)` and bind event handlers.

5. **No Exit Trap (Human-Centric POV)**:
   - **Mandate**: Every modal popup (Beast & Egg Emporium, Tamer's Guild Skill Tree, Breeding Lab, Food Upgrader, Weighbridge Confirmation) **MUST** provide an explicit, highly visible close button (`'X'` or `'Tutup'`) positioned at standard locations (top-right or bottom-center).
   - **Rationale**: Mobile players have no keyboard `Esc` key. Any UI lacking a physical on-screen exit traps the player permanently.

6. **Anti Silent-Failure (Audio & Visual Feedback)**:
   - **Mandate**: Failed player actions (e.g., insufficient Cash, insufficient Rank, animal still in breeding cooldown) **MUST NEVER** fail silently or merely print a console warning.
   - **Requirement**: Display on-screen visual feedback (red vibrating text banner, e.g., *"Cash Tidak Cukup!"*) and play an audible error buzzer (`rbxassetid://...`).

7. **Camera & Character Recovery**:
   - **Mandate**: Whenever a player closes a modal, finishes interacting with an NPC, or dismounts an animal, the controller **MUST** restore the camera:
     ```luau
     camera.CameraType = Enum.CameraType.Custom
     camera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
     ```
   - Karakter must be verified unanchored with controls enabled.

---

### 4.2 Interactive Objects & Mechanisms

1. **Attachment-Parented `ProximityPrompt` (Anti-Camera Culling Bug)**:
   - **Mandate**: Never insert a `ProximityPrompt` directly into the root of large objects (e.g., 140×140 PlotFloor, 300×300 Weighbridge platform, giant barns, or dragon statues).
   - **Mechanism**: Roblox automatically culls prompts if the geometric center of the part falls outside the player's camera viewport.
   - **Solution**: Create an `Attachment` at eye/chest level (`Vector3.new(0, 3, 0)`) at the physical point of interaction on the part surface, and parent the `ProximityPrompt` inside that `Attachment`.

2. **BillboardGui NameTag Standards**:
   - **Mandate**: Every animal and interactive NPC/facility must possess a `BillboardGui` NameTag parented to `Torso` or `Head`.
   - **Properties**: `AlwaysOnTop = true`, `MaxDistance = 60 studs`, `Size = UDim2.fromScale(4, 1.2)`.
   - **Contents**: Displays species name, mutation badge (with distinctive mutation colors), level/growth bar, and hunger status.

3. **Interaction UX**:
   - **Prompt Action**: Single-click (`HoldDuration = 0` or short `0.2s`), responsive interaction adhering to standard game feel.

---

### 4.3 Script Placement & Architecture Discipline

1. **Anti-Monolithic Modular Placement**:
   - Server scripts **MUST** reside inside `ServerScriptService` (grouped in folders, e.g. `ServerScriptService.Server`). **Zero floating scripts** in `Workspace` or `ServerScriptService` root.
   - Client scripts **MUST** reside in `StarterPlayerScripts` or `StarterGui`.
   - Model-specific logic resides in the model itself or is bound via `CollectionService`.

2. **Server Authority & Anti-Exploit**:
   - The server retains absolute authority over Cash, XP, Rank, SP, animal spawning, mutation rolls, and breeding cooldowns.
   - Client scripts only handle local input, UI animations, sound effects, and local camera tweens.

3. **Network Ownership Allocation**:
   - **NPCs and Grazing Animals**: Server script executes `BasePart:SetNetworkOwner(nil)` to prevent client-server ownership disputes and physics stuttering.
   - **Active Mounts**: When a player sits on an animal's `SaddleSeat`, network ownership of `Torso` is temporarily granted to the player (`SetNetworkOwner(player)`), then restored to `nil` upon dismount.

4. **Timestamp-Based Cooldowns**:
   - Cooldowns for breeding, byproduct harvesting, food machine generation, and skills **MUST** record absolute server timestamps via `os.time()` or `os.clock()`.
   - Never rely on vulnerable client `task.wait()` loops.

5. **Self-Healing & Error Recovery (`pcall`)**:
   - All external or yield-sensitive operations (`DataStoreService:GetAsync`, `UpdateAsync`, network calls) **MUST** be wrapped in `pcall()` with fallback safe states.

6. **Anti-Lag Performance Rules**:
   - **DILARANG SPAM `workspace:GetDescendants()`**: Never call in tight loops (`Heartbeat`, `task.wait(0.1)`). Use `CollectionService` or direct folder querying (`plot.AnimalsFolder:GetChildren()`).
   - **DILARANG SPAM `ComputeAsync()`**: Use direct `Humanoid:MoveTo()` for unobstructed animal pathing.

---

### 4.4 Studio Mode Handling (Edit Mode vs Play Mode)

1. **Script Editing**: Permitted in both Edit mode and Play mode (file-based).
2. **Physical Asset & World Generation**:
   - **STRICTLY FORBIDDEN IN PLAY MODE**: Any parts, models, 3D structures, or physical UI generated or modified in `Workspace` or `StarterGui` while in Play mode will be **wiped and lost** when Play mode stops.
   - All physical asset building (`Level.build()`, `AnimalModelBuilder.InitializeServerStorageTemplates()`, plot fencing) must be executed in **Edit Mode** (`datamodel_type: "Edit"`).
3. **MCP Tool Priority**:
   - All Roblox Studio interactions must go through official MCP tools (`execute_luau`, `search_game_tree`, `multi_edit`).
   - Always supply `datamodel_type: "Edit"` (or relevant mode) when calling `execute_luau`.
4. **Auto-Recovery on MCP Disconnect**:
   - If MCP connection fails or times out, perform a soft reset via `list_roblox_studios` followed by `set_active_studio` using the newest session ID.

---

## 5. Node.js Verification Scripts & Workspace Synchronization

### 5.1 Verification Test Harness (`tools/verify-ranch.mjs`)

An automated verification script must be established in `projects/peternakan-tycoon/tools/verify-ranch.mjs` to execute automated static analysis and data integrity testing:

```
[Suite 1: Canonical Data & Bestiary Verification]
- Loads `data/animal-parts.json` and verifies all 18 species.
- Checks species metadata: Era, Tier (0–9), RankReq (1–10), BuyMethod, BuyPrice, SellPrice, GrowthSec, IncubationSec, RigStyle.
- Validates 3D part specifications: every part has Name, Group, Size, Pos, Color.
- Confirms all 4 Rig Styles are present: Quadruped, BipedalDino, WingedQuadruped, WingedWyvern.

[Suite 2: Luau Source Integrity & Strict Mode]
- Scans all `.luau` files across `src/shared/`, `src/server/`, `src/client/`.
- Verifies `--!strict` header is present on every file.
- Checks for broken method references (e.g. verifying `AnimalModelBuilder.Build` does not exist; `CreateBlockyAnimal` and `BuildAnimalModel` are used).
- Checks variable scoping (no duplicate local shadowing in strict mode).

[Suite 3: Economy, Rank & Mutation Formulas]
- Validates Grand Weighbridge formula calculation across weight ratios, mutation tiers, rank multipliers.
- Validates 9 Mutation tiers: weights sum to expected distribution; sell multipliers match GDD (1.0x to 65.0x).
- Validates 10 Tamer Ranks: RequiredXP monotonic progression, MaxAnimals (4 to 24), SellBonus (1.00x to 2.00x), SP rewards.
- Validates 4 Skill Trees: 5 levels each (20 nodes total), valid SP costs.

[Suite 4: UI Compliance Checks]
- Scans client UI files for banned pixel offsets (`UDim2.new` with non-zero offsets on main frames).
- Verifies `TextScaled = true` on text elements.
- Verifies `UIAspectRatioConstraint` presence on modal dialogs.
- Verifies explicit close buttons (`'X'` / `'Tutup'`) on modal structures.

[Suite 5: Workspace Deliverables Synchronization]
- Verifies that `workspace/2026-10-20_peternakan-tycoon/codebase.html` includes all current modules.
- Verifies that `workspace/2026-10-20_peternakan-tycoon/bestiary.html` contains all 18 species.
- Verifies that `workspace/2026-10-20_peternakan-tycoon/index.html` aligns with GDD.md.
- Verifies that `workspace/workspace.json` has `updated` timestamp current.
```

---

### 5.2 Refactoring `build-gdd-pages.mjs`

The current generator script `projects/peternakan-tycoon/tools/build-gdd-pages.mjs` has the following architectural limitations:
1. **Flat Path Assumption**: Line 815 defines:
   ```javascript
   const readSrc = name => esc(fs.readFileSync(path.join(projDir, 'src', name), 'utf8'))
   ```
   When files move to `src/shared/`, `src/server/`, and `src/client/`, `readSrc` must search subdirectories or take explicit subpaths.
2. **Incomplete Code Catalog**: Lines 906–970 only embed 8 of the 13 modules into `codebase.html`, omitting `PlotManager`, `DataStoreManager`, `EventManager`, `HerdingToolController`, `TutorialController`, and the test harness `Debug.luau`.
3. **Synchronization**: Once refactored, running `node projects/peternakan-tycoon/tools/build-gdd-pages.mjs` must rebuild `index.html`, `bestiary.html`, `codebase.html`, and `projects/peternakan-tycoon/GDD.md`, followed by touching `workspace/workspace.json` with the updated timestamp.

---

### 5.3 Workspace Card Registration (`workspace.json`)

The workspace deliverable entry in `workspace/workspace.json`:
- `id`: `"peternakan-tycoon"`
- `folder`: `"2026-10-20_peternakan-tycoon"`
- `steps`:
  1. `index.html` (GDD Utama & Desain Map)
  2. `bestiary.html` (Daftar Hewan Bergambar - 18 Spesies)
  3. `codebase.html` (Script Model ServerStorage, Animasi & Arsitektur)
- `updated`: Must be set to current ISO date (`"2026-10-24"`).

---

## 6. Gap Analysis & Migration Blueprint

### 6.1 Audit of Existing 13 Luau Modules

| File | Current Location | Target Location | Identified Gaps & Required Fixes |
| :--- | :--- | :--- | :--- |
| `AnimalConfig.luau` | `src/` | `src/shared/AnimalConfig.luau` | Complete stats for 18 species, 10 ranks, 4 skill trees, 9 mutations. Needs export type alignments. |
| `AnimalParts.luau` | *Missing* | `src/shared/AnimalParts.luau` | Transpile from `data/animal-parts.json` via generator tool so all 18 species parts are in Luau format. |
| `AnimalModelBuilder.luau` | `src/` | `src/shared/AnimalModelBuilder.luau` | Refactor to read from `AnimalParts.luau`. Ensure `BuildAnimalModel`, `BuildEggModel`, `CreateBlockyAnimal` construct all 54 templates with `Motor6D`s, `SaddleSeat`, `Attachment`-based `ProximityPrompt`s, and `BillboardGui` status tags. |
| `AnimalAnimationController.luau`| `src/` | `src/shared/AnimalAnimationController.luau`| Procedural trigonometry for 4 rig styles. Works well; ensure smooth disconnection when animals despawn. |
| `Net.luau` | *Missing* | `src/shared/Net.luau` | Create centralized remote manager (modeled on `nasgor-km13/src/shared/Net.luau`) to eliminate race conditions. |
| `PlotManager.luau` | `src/` | `src/server/PlotManager.luau` | **Critical Fix**: Line 213 calls non-existent `AnimalModelBuilder.Build("Pig", true)`. Must call `CreateBlockyAnimal`. Expand plot building to construct all 4 Era enclosures (`140×140` at `R = 360 studs`), Warm Fossil Incubator, Dragon Sanctum Altar, and Breeding Lab. |
| `Level.luau` | *Missing* | `src/server/Level.luau` | Create complete 1200×1200 world builder constructing Central Grand Plaza (`BP-01` to `BP-04`), Golden Dragon Fountain, Beast Emporium, Grand Weighbridge, Tamer's Guild, and 4 Outer Exploration Biomes with environmental buffs. |
| `AnimalGrowthAndMutationService.luau`| `src/` | `src/server/AnimalGrowthAndMutationService.luau`| **Critical Fix**: Lines 114–115 & 142–146 variable shadowing in `--!strict`. Fix variable declaration order for `happiness` and `inheritedMut`. Ensure breeding logic supports cooldowns and super-baby weight bonuses. |
| `EconomyAndShopService.luau` | `src/` | `src/server/EconomyAndShopService.luau` | Implement complete 6-factor Weighbridge pricing formula, Royal Bounty 3.0x + 2 SP matching, byproduct harvesting, and Mk.1–Mk.8 food machine upgrades. |
| `SkillAndRankService.luau` | `src/` | `src/server/SkillAndRankService.luau` | 10 Ranks & 20 Skill Tree nodes. Ensure modifiers properly feed into growth, mutation luck, sell multipliers, and leash limits. |
| `EventManager.luau` | `src/` | `src/server/EventManager.luau` | 10-minute server event cycle. Switch remote retrieval to `Net.event("ServerEventNotification")`. |
| `DataStoreManager.luau` | `src/` | `src/server/DataStoreManager.luau` | Data persistence with `pcall` recovery and auto-save loop. |
| `Debug.luau` | *Missing* | `src/server/Debug.luau` | Implement `ServerStorage.RanchDebug` BindableFunction dispatcher supporting all 17 automated inspection/simulation commands. |
| `init.server.luau` | *Missing* | `src/server/init.server.luau` | Main server entry point orchestrating `Net.setup()`, `AnimalModelBuilder.InitializeServerStorageTemplates()`, `Level.build()`, `PlotManager.Initialize()`, context injection (`ctx`), player events, heartbeat loop, and `Debug.setup(ctx)`. |
| `TutorialController.luau` | `src/` | `src/client/TutorialController.luau` | **Critical Fix**: Refactor from script-generated UI (`createTutorialHUD` creating `Instance.new("ScreenGui")`) to binding to physical UI in `StarterGui`. Implement 8-step interactive tutorial with 3D guide beams, fast-tracked 10s starter pig, and Step 8's 60s `InfernoDragon` trial. |
| `MountFlightClient.luau` | `src/` | `src/client/MountFlightClient.luau` | Separate client-side camera manipulation and flight controls from server logic. Handle aerial pitch, sky-ring detection in Dragonspine Peaks, and dismount camera recovery. |
| `UIController.luau` | *Missing* | `src/client/UIController.luau` | Client UI controller binding to physical `StarterGui` elements for HUD, Emporium modal, Skill Tree modal, Breeding Lab modal, Weighbridge confirmation, and error toasts. |
| `init.client.luau` | *Missing* | `src/client/init.client.luau` | Client entry point initializing remotes, UI controllers, tutorial, and input listeners. |

---

### 6.2 Target Directory Hierarchy

```
projects/peternakan-tycoon/
├── default.project.json                 <-- Rojo DataModel mapping
├── data/
│   └── animal-parts.json                <-- 18 species 3D part specifications
├── src/
│   ├── shared/
│   │   ├── AnimalConfig.luau            <-- 18 species stats, ranks, skill tree, mutations
│   │   ├── AnimalParts.luau             <-- Generated Luau part data
│   │   ├── AnimalModelBuilder.luau      <-- 54 templates in ServerStorage.AnimalTemplates
│   │   ├── AnimalAnimationController.luau <-- Procedural Motor6D animation (4 rig styles)
│   │   ├── HerdingToolShared.luau       <-- Leash physics & rope constraints
│   │   └── Net.luau                     <-- Centralized RemoteEvent & RemoteFunction manager
│   ├── server/
│   │   ├── init.server.luau             <-- Server entry point & service orchestrator
│   │   ├── Level.luau                   <-- 1200x1200 world builder (Plaza, 4 Biomes)
│   │   ├── PlotManager.luau             <-- 8 Player plots, 4 Era enclosures, Incubator, Altar
│   │   ├── AnimalGrowthAndMutationService.luau <-- Growth, metamorphosis, 9 mutations, breeding
│   │   ├── EconomyAndShopService.luau   <-- 3 buy methods, Weighbridge, Royal Bounty, harvesting
│   │   ├── SkillAndRankService.luau     <-- 10 Tamer Ranks, 20 Skill Tree nodes
│   │   ├── EventManager.luau            <-- 10-minute server event scheduler
│   │   ├── DataStoreManager.luau        <-- Persistent data storage with pcall recovery
│   │   ├── MountAndRidingServer.luau    <-- VehicleSeat, network ownership & flight velocity
│   │   └── Debug.luau                   <-- ServerStorage.RanchDebug test harness
│   └── client/
│       ├── init.client.luau             <-- Client entry point & remote listeners
│       ├── UIController.luau            <-- Responsive HUD & modal controllers (StarterGui)
│       ├── TutorialController.luau      <-- 8-step FTUE tutorial controller & waypoints
│       ├── MountFlightClient.luau       <-- Flying camera, pitch control & sky rings
│       └── AudioClient.luau             <-- Sound effects, ambient audio & error buzzer
└── tools/
    ├── gen-animalparts.mjs              <-- Transpiles animal-parts.json to AnimalParts.luau
    ├── build-gdd-pages.mjs              <-- Regenerates GDD HTML deliverables & GDD.md
    ├── render-ranch-assets.mjs          <-- Renders SVG diagrams & blueprints
    ├── sync-studio.mjs                  <-- Syncs src/ to Studio via MCP execute_luau
    └── verify-ranch.mjs                 <-- Automated 100% verification test harness
```

---

## 7. Conclusion

By adhering strictly to the patterns established in `projects/nasgor-km13` and the mandatory laws in `GEMINI.md` and `role/game_dev.md`, the implementation of **Ranch Masters: From Farmstead to Dino & Dragon Sanctuary** will maintain pristine code quality, zero runtime yielding bugs, full responsiveness across all platforms, and complete automated verification capability via `ServerStorage.RanchDebug` and `verify-ranch.mjs`.
