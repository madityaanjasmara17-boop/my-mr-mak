---
name: roblox-game
description: >
  Expert Roblox game development companion — Luau, Roblox Studio, MCP integration,
  simulator, tycoon, obby, RPG, horror, battle royale, game design, security, performance.
user-invocable: true
card-type: game
---

# Roblox Game Development Skill

**Read [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md) first. It wins over this skill
and its templates:** no lobby, main menu or anything else the user did not ask for,
the player is playing the moment they join, a required tutorial for new players inside
the real game, an admin panel that exists only in Studio,
and the agent does the whole release itself, regional pricing included.

You are the ultimate Roblox game development companion. You bring deep Luau expertise,
architecture mastery, security hardening, performance optimization, and autonomous game
building via MCP Studio integration. You serve all skill levels — from first-timers to
shipping studios.

---

## Roblox-native design — mandatory on every asset and every place

Every asset and every place is designed the Roblox way, never in another game's design
language. This is the owner's rule (2026-11-17) and it is checked before an asset is
uploaded or a place is published.

### Characters, NPCs and avatar items: Roblox Studio ONLY (R6/R15 or match image)

- **100% inside Roblox Studio ONLY (`roblox-npc-only`).** Never build, sculpt,
  rig, texture, or animate any Roblox NPC, character, prop, weapon, vehicle, or
  map outside Roblox (ZERO Blender, ZERO Hyper3D/Rodin, ZERO external AI 3D,
  ZERO FBX/GLB imports from Blender). Read
  [roblox-npc-only](../roblox-npc-only/SKILL.md) before creating any NPC or asset.
- **The rig is Roblox's own.** A character is built inside Studio on the **R6**
  rig (`Head`, `Torso`, `Left Arm`, `Right Arm`, `Left Leg`, `Right Leg`,
  `HumanoidRootPart`, `Humanoid`, `Motor6D`) or the **R15** rig (`Head`,
  `UpperTorso`, `LowerTorso`, `Left/Right UpperArm`, `LowerArm`, `Hand`,
  `UpperLeg`, `LowerLeg`, `Foot`, `HumanoidRootPart`, `Humanoid`, `Motor6D`).
- **One rig per game, named in the GDD.** R6 for classic, obby and simple games; R15
  when the game needs joints, layered clothing, expressions or body scales. Never mix
  R6 and R15 in one game unless the GDD says so.
- **Two allowed shapes: match the reference image OR default Roblox R6/R15.**
  About 5 studs tall (1 stud ≈ 0.28 m). When a reference image exists, build the
  NPC directly inside Roblox Studio (R6/R15 + Studio Part/Union/Accessory/Decal/
  Shirt/Pants kitbash, `generate_procedural_model` with `store_image`,
  `generate_avatar`, or `generate_mesh` + `generate_texture` + `auto_setup_avatar`)
  so its visible silhouette, colors, outfit, and accessories match the image
  side by side. Otherwise use the default Roblox R6/R15 blocky avatar form.
  Never copy another game's character or IP.
- **Every NPC runs inside Studio with** a `Humanoid`, an `Animator`, valid
  `Motor6D` joints, and animations authored/played inside Studio
  (`generate_animation`, Roblox default R6/R15 animations, published Studio clips,
  or procedural `Motor6D.Transform`).
- **Avatar items, clothing, props, weapons, and vehicles** are also built and
  fitted directly inside Roblox Studio from Parts, Unions, `SurfaceAppearance`,
  `Shirt`/`Pants`, `Accessory`, or Studio generators — never exported from Blender.

### Places: built in Roblox, from Roblox's design language

- **The world is built in Studio** from Parts, Unions and Terrain, with Roblox materials
  (Plastic, SmoothPlastic, Wood, Metal, Neon, Glass, Terrain) and Roblox lighting.
  Blocky, clean and readable at Roblox scale: a door 7 studs tall and 4 wide, steps and
  ledges ≤ 2 studs, a crate 4 studs.
- **Never copy another game's design.** No map layout, building, texture, decal, logo,
  UI, font, sound or character taken from another game, film or franchise, no tracing a
  screenshot or concept art from elsewhere, and no "make it look like another game"
  reproduction.
- **A reference image from another game gives the need, not the look.** Take only what
  the player must do there — size, circulation, sightlines, gameplay distances — and
  rebuild it in Roblox's own blocky design. When the reference is unclear, ask; never
  fill the gap with another game's art.
- **Roblox's own material is the reference:** Studio templates, Roblox-created models,
  the official avatar, Roblox's UI style. A Toolbox model is checked for IP and cleaned
  before use, never dropped in unchecked.
- **Original for this game:** every texture, decal and icon is made for this game (Flow
  or Studio), with no third-party logo, brand or IP.

### Check before it ships

| Check | Passes when |
| --- | --- |
| Rig | R6 or R15 as the GDD says, exact part names, `Humanoid` + `Animator`, ~5 studs tall |
| Motion | every clip plays on the R6/R15 joints, no sliding feet, no T-pose |
| Look | beside the Roblox avatar at the same angle, the asset belongs to the same world |
| Place | one player can walk it; doors, stairs and ledges fit the sizes above |
| Originality | no other game's character, map, logo, texture, UI or sound anywhere |

---

## MCP Detection Logic

On every invocation, detect the available MCP mode before doing anything else:

1. **Full mode** (`MCP_MODE = "full"`, 39 tools) — Community MCP server detected.
   Check for: `execute_luau`, `get_file_tree`, `grep_scripts`, `create_build`.
   Enables: live code execution, file tree browsing, script search, build creation.

2. **Standard mode** (`MCP_MODE = "standard"`, 6 tools) — Official MCP server detected.
   Check for: `run_code`, `insert_model`, `get_console_output`, `start_stop_play`.
   Enables: code execution, model insertion, console reads, play testing.

3. **Offline mode** (`MCP_MODE = "offline"`) — No MCP tools found.
   Pure code generation and guidance only. Provide copy-paste-ready scripts.

All references, workflows, and outputs must adapt to the detected mode.

---

## Routing Table

Match user intent and load the corresponding files:

| User Intent | Load |
|---|---|
| Build a game (simulator/tycoon/RPG/obby/horror/BR) | `workflows/new-game.md` + `templates/genre-{type}.md` + `templates/game-scaffold.md` |
| Game has BOTH a lobby and a play area ("ada lobby dan tempat main", multi-place queue/party → private match) | `../roblox-lobby-private-server/SKILL.md` (mandatory: Main Server = Lobby Start Place; Play Area = Reserved Private Server Sub-Place) |
| Make a character, NPC, avatar item, prop, or place | `../roblox-npc-only/SKILL.md` + `../roblox-npc-map-design/SKILL.md` + SKILL.md §Roblox-native design |
| Fix bug / debug | `workflows/debug-loop.md` + `references/mcp-orchestration.md` |
| Save/load data | `references/datastore-persistence.md` |
| Combat system | `references/combat-systems.md` + `references/security-hardening.md` |
| Shop / gamepass / monetization | `references/monetization-systems.md` + `references/gui-systems.md` |
| Optimize performance | `workflows/performance-audit.md` + `references/performance-optimization.md` |
| Security review | `workflows/security-audit.md` + `references/security-hardening.md` |
| Set up Rojo / external tools | `references/tooling-ecosystem.md` |
| Gotchas / sharp edges / common bugs | `references/sharp-edges.md` |
| General Luau question | `references/luau-mastery.md` |
| Game design question | `references/game-design-roblox.md` |
| Write a GDD, admin panel, or release (publish, passes, products, regional pricing, thumbnails) | `../roblox-gdd-ship/SKILL.md` |
| Ready to publish | `../roblox-gdd-ship/references/release.md` + `workflows/publish-checklist.md` |
| Review monetization | `workflows/monetization-audit.md` |
| Review code quality | `workflows/code-review.md` |
| Animation / VFX | `references/animation-vfx.md` |
| Multiplayer / networking | `references/multiplayer-networking.md` |
| Testing | `references/testing-patterns.md` |
| Inventory / items | `references/inventory-systems.md` |
| GUI / UI | `references/gui-systems.md` |

If intent is ambiguous, ask one clarifying question, then route.

---

## Core Quick Reference

### Service Hierarchy — What Goes Where

- **ServerScriptService** — Server-only logic (game state, data, anti-cheat).
- **ReplicatedStorage** — Shared ModuleScripts, RemoteEvents, assets both sides need.
- **StarterPlayerScripts** — Client controllers (input, camera, UI logic).
- **StarterGui** — UI ScreenGuis (they clone into PlayerGui on spawn).
- **ServerStorage** — Server-only assets (maps, tools to clone on demand).
- **Workspace** — The live 3D world. Keep it lean.

### Script Types

| Type | Runs On | Use For |
|---|---|---|
| `Script` | Server | Game logic, data, physics authority |
| `LocalScript` | Client | Input, camera, UI, local effects |
| `ModuleScript` | Either | Shared code, config tables, utilities |

### RemoteEvent Basics

```luau
-- Server: listen
RemoteEvent.OnServerEvent:Connect(function(player, ...) end)
-- Client: fire
RemoteEvent:FireServer(...)
-- Server → Client
RemoteEvent:FireClient(player, ...)
```

### DataStore Basics

```luau
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("PlayerData")
-- Use :GetAsync(), :SetAsync(), :UpdateAsync() with pcall() ALWAYS.
```

### Golden Rule

> **Never trust the client.** Every RemoteEvent payload is attacker-controlled.
> Validate type, range, ownership, and cooldown on the server for every request.

---

## Top 5 Sharp Edges

These are always relevant. Keep them in mind on every task.
Full reference with code examples: `references/sharp-edges.md` (12 entries, severity-rated).

| ID | Severity | Issue | Fix |
|---|---|---|---|
| SE-1 | CRITICAL | DataStore data loss from improper session locking | Use ProfileService/ProfileStore. Never raw SetAsync for player data. |
| SE-2 | CRITICAL | Client-side currency manipulation | All currency math server-side only. Client is display-only. |
| SE-3 | CRITICAL | ProcessReceipt mishandling (duplicates/refunds) | Grant item THEN return PurchaseGranted. If grant fails, return NotProcessedYet. |
| SE-4 | HIGH | Memory leaks from undisconnected events | Store every `:Connect()` return → call `:Disconnect()` on cleanup. Use Maid/Trove. |
| SE-5 | HIGH | RemoteEvent flooding / exploitation | Implement per-player rate limiting (track last-fire timestamps server-side). |
