---
name: roblox-npc-map-design
description: >
  Build Roblox NPCs that actually work (R6/R15 Humanoid rig, server-authoritative AI,
  PathfindingService, patrol/chase/attack, dialogue, spawning, performance) and design
  Roblox-style maps (stud scale, blockout, navigation, terrain, lighting, streaming).
  Use for any NPC, mob, enemy, boss, vendor, quest giver, companion, crowd or pet, and
  for any Roblox map, level, obby, tycoon plot, simulator world, roleplay town, dungeon
  or lobby-free spawn area.
card-type: game
---

# Roblox NPCs and map design

Read [roblox-npc-only](../roblox-npc-only/SKILL.md) first: **every Roblox NPC,
character, rig, animation, prop, and map is built 100% inside Roblox Studio
ONLY** (zero Blender, zero Hyper3D/external AI 3D, and every NPC either matches
its reference image or uses default Roblox R6/R15). Read
[roblox-game](../roblox-game/SKILL.md) for Roblox-native design (R6/R15 only, no
other game's art), [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md) for the shipping
rules (no lobby unless asked, tutorial inside the game, Studio-only admin panel), and
[roblox-lobby-private-server](../roblox-lobby-private-server/SKILL.md) whenever the
game has both a lobby and a play area (Main Server = Lobby Start Place; Play Area =
Reserved Private Server Sub-Place, never swapped). This skill adds the two things those do not cover: **how an NPC is wired and scripted
correctly**, and **how a Roblox map is planned and built**.

Sources are listed in [references/sources.md](references/sources.md) (official Roblox
Creator Docs plus vetted GitHub projects).

---

## Build order

**NPC**

1. Write the class, role, rig (R6/R15), stats and dialogue id in the GDD before modelling.
2. Build and rig the NPC **inside Roblox Studio ONLY** ([roblox-npc-only](../roblox-npc-only/SKILL.md) — matching the reference image or default R6/R15, never Blender or external AI 3D); validate the anatomy in Rule 1 and verify side-by-side with `screen_capture`.
3. Keep the template in `ServerStorage`, spawn it on the server, then tag the spawned
   model `NPC`.
4. Add the controller, tune its attributes, add a patrol route if it walks one.
5. Add dialogue only if it talks; use the server session + client panel templates.
6. Test with two players, StreamingEnabled on, and a phone aspect ratio; profile the AI.

A static vendor stops after step 3: anchored model, no Humanoid, tag it `Talkable` and
add a `ProximityPrompt`.

**Map**

Loop → zones → paper graph → blockout at final scale → traversal test → navigation test
→ art pass → lighting pass → performance pass → QA. Details in Rule 7.

---

## Rule 0 — pick the NPC class before modelling anything

Most broken NPCs are the wrong class for the job. Choose first, build second.

| Class | Use for | Rig | AI | Cost |
|---|---|---|---|---|
| **Static** | Vendor, quest giver, sign, statue | Anchored Model, optional Humanoid | None, `ProximityPrompt` only | Cheapest |
| **Ambient** | Town crowd, animals, background life | Humanoid + Animator | Waypoint loop or `MoveTo`, no pathfinding | Low |
| **Path agent** | Guard, wanderer, escort, patrol | Humanoid + Animator | `PathfindingService` | Medium |
| **Combat** | Enemy, mob, boss | Humanoid + Animator | Perception + state machine + pathfinding | High |
| **Cutscene** | Scripted scene actor | Anchored or Humanoid | `TweenService` / animation only | Low |
| **Crowd prop** | Dozens of distant NPCs | `AnimationController` or no rig | None | Lowest |

A vendor does not need pathfinding. A boss does not need 60 clones. Write the class in
the GDD next to the NPC name.

---

## Rule 1 — the rig must be valid before any script runs

Every moving NPC is a `Model` with:

- `Humanoid` (child of the Model, same level as the parts)
- `HumanoidRootPart` as `PrimaryPart`
- R6 parts (`Head`, `Torso`, `Left Arm`, `Right Arm`, `Left Leg`, `Right Leg`) or R15
  parts (15 standardized MeshParts: `Head`, `UpperTorso`, `LowerTorso`, upper/lower
  arms, hands, upper/lower legs and feet) joined by `Motor6D`
- `Animator` inside the `Humanoid`
- **nothing anchored**; keep the rig's normal collision (`HumanoidRootPart.CanCollide =
  false`, body parts as authored so the Humanoid can stand)

Checklist before scripting:

- [ ] `Model.PrimaryPart` is `HumanoidRootPart`, so spawn placement and pivots follow
      the rig (without it the model pivot stays in world space).
- [ ] `HumanoidRootPart` is **not** anchored (an anchored root is the #1 "NPC won't
      move" cause).
- [ ] The model is in `Workspace` (or a folder under it), never in `ReplicatedStorage`.
- [ ] `Head` exists and is at the same level as the `Humanoid`, or the name/health
      display never appears.
- [ ] `Humanoid.RequiresNeck = false` when the rig has no `Neck` Motor6D.
- [ ] The rig matches the game's one rig choice (R6 **or** R15), never mixed.
- [ ] Animations were authored inside Roblox Studio for that rig (default R6/R15, `generate_animation`, published Studio clip, or procedural `Motor6D.Transform`); an R15 animation on R6 looks broken.

Full anatomy and property values: [references/npc-architecture.md](references/npc-architecture.md).

---

## Rule 2 — AI runs on the server, always

The client may show effects, camera shake and dialogue UI. It never decides where an NPC
walks, who it attacks or how much damage it deals.

- AI loop lives in a `Script` in `ServerScriptService`.
- Damage, aggro, loot, quest completion and dialogue state are server-validated.
- Any `RemoteEvent` checks: player alive, character exists, distance to NPC, NPC state,
  cooldown. A client that fires 1,000 times gets nothing.
- The client never sets `Humanoid.WalkSpeed`, `Health` or `MaxHealth` on an NPC.

Client-side AI looks fine in single-player Studio and falls apart the moment two players
join, because each client sees a different NPC.

---

## Rule 3 — pathfinding is requested, not spammed

Correct pattern (full code in [templates/npc-controller.luau](templates/npc-controller.luau)):

1. `PathfindingService:CreatePath{ AgentRadius = 2, AgentHeight = 5,
   AgentCanJump = true, WaypointSpacing = 6 }`.
2. `path:ComputeAsync(start, goal)` inside `pcall`; require
   `path.Status == Enum.PathStatus.Success`.
3. Walk the waypoints with `Humanoid:MoveTo`, jump on
   `waypoint.Action == Enum.PathWaypointAction.Jump`. Decide "reached" on the XZ
   plane (~3.5 studs) — waypoints sit on the floor and `HumanoidRootPart` sits
   studs above it, so a 3D check never passes and the NPC walks in place.
4. Re-path when: `path.Blocked` fires ahead of the current waypoint, the target moved
   more than ~8 studs, or the NPC has not moved ~1 stud in 2 seconds. Stuck
   detection must be suspended in the attack state, where standing still is the
   point — otherwise every attack ends in a jump.
5. Hard limits from the engine: **3,000 studs** direct start-to-finish distance, **20,000
   nodes** per computation, agent parameters must be satisfiable. Long maps need chained
   waypoints, not one 5,000-stud request.
6. `ComputeAsync` yields. Run each request in a task, or one NPC stalls every other NPC
   sharing the scheduler; [templates/npc-controller.luau](templates/npc-controller.luau)
   does this and caps the whole game at 24 paths per second.

Never call `ComputeAsync` every frame. Budget: one request per NPC per 0.5–1 s, and a
global cap (about 20–40 active pathfinders on mobile, more on PC).

Navigation-friendly geometry is part of map design, not an afterthought: see Rule 8.

---

## Rule 4 — behaviour is a state machine, not a pile of `if`s

Minimum states: `Idle`, `Patrol`, `Investigate`, `Chase`, `Attack`, `Flee`, `Dead`.
Each state has an enter action, an exit action and a timeout.

Perception is distance **plus** line of sight **plus** a field-of-view check:

```lua
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local ignore = { npcModel }
if workspace:FindFirstChild("Effects") then
    table.insert(ignore, workspace.Effects)
end
params.FilterDescendantsInstances = ignore
params.IgnoreWater = true

local function canSee(origin, targetPart)
    local delta = targetPart.Position - origin
    local hit = workspace:Raycast(origin, delta, params)
    return hit == nil or hit.Instance:IsDescendantOf(targetPart.Parent)
end
```

Add a leash: if the NPC is more than `loseRange` from its spawn or loses sight for
3–5 s, it returns home instead of chasing across the whole map. This one rule prevents
most "all mobs piled on one player" bugs.

---

## Rule 5 — dialogue and quests are server state

- Interaction: `ProximityPrompt` (`MaxActivationDistance` 8–10,
  `RequiresLineOfSight = true`, `HoldDuration` 0 for talk, 1–2 for actions).
- Server listens to `PromptTriggered`, re-checks distance, NPC state and a per-player
  cooldown, then fires a `RemoteEvent` with the active node, text and choices.
- The server records the active node for that player. A choice is only accepted for the
  node it was sent with, so a client cannot skip ahead to a later branch.
- The client renders the dialogue box and typewriter effect; the server owns the quest
  flag. Never let the client say "quest complete".
- Persist quest state with a session-locked store (ProfileStore), not raw `DataStore`
  writes from the client.
- Speech above the head: `BillboardGui` + `TextLabel` (reliable on every device).
  `TextChatService:DisplayBubble` is optional and chat-setting dependent.

Starter implementation:
[templates/npc-dialogue-server.luau](templates/npc-dialogue-server.luau) and
[templates/npc-dialogue-client.luau](templates/npc-dialogue-client.luau).

---

## Rule 6 — performance is designed in

| Budget | Mobile target | PC target |
|---|---|---|
| Active pathfinding NPCs | 20–40 | 60–100 |
| NPCs with animations on screen | ~30 | ~80 |
| Path requests per second (whole game) | ≤ 30 | ≤ 80 |
| Visible parts | < 10k | < 30k |
| Shadow-casting lights | ≤ 4 | ≤ 8 |

Techniques, in order of payoff:

1. **Distance tiers** — full AI within 120 studs, direct `MoveTo` only at 120–250,
   dormant beyond 250. Check the tier twice per second, not per frame.
2. **One Heartbeat loop for all NPCs**, not one per NPC. Iterate a list and run each
   NPC's `update(dt)`.
3. **Path budget queue** — a single scheduler that allows N computations per second.
4. **`Humanoid.DisplayDistanceType = None`** for ambient NPCs; no name/health queries.
5. **`CanTouch = false`, `CanQuery = false`, `CastShadow = false`** on decorative parts.
6. **Streaming** on large maps; NPC AI stays server-side because the server always has
   the full world.
7. **Pool and reuse** NPC models instead of `Instance.new` per spawn.

---

## Rule 7 — a Roblox map is planned on paper, then blocked out

Workflow, in order:

1. **One-line loop.** "Player spawns, sees the shop, buys a sword, crosses the bridge,
   fights the boss." The map serves that sentence.
2. **Zone list.** Name, function, approximate size in studs, entry and exit, landmark.
3. **Paper graph.** Zones are nodes, routes are edges. Mark the critical path, optional
   loops and dead ends. No zone without a reason.
4. **Blockout at final scale** (grey parts, 4-stud grid) using the metrics table in
   [references/map-design.md](references/map-design.md).
5. **Traversal test** with the default avatar: walk speed 16, jump height ~7 studs.
6. **Navigation test** with Navigation mesh on: every objective reachable, no agent
   stuck on a 1-stud lip.
7. **Art pass** per zone: palette, materials, props, signage.
8. **Lighting pass** last, after geometry is final.
9. **Performance pass**: part count, draw calls, lights, streaming.
10. **QA pass**: spawn, respawn, checkpoints, out-of-bounds, mobile controls.

---

## Rule 8 — Roblox map metrics (memorise these)

| Thing | Value |
|---|---|
| 1 stud | 0.28 m |
| Default character height | ~5 studs |
| Walk speed | 16 studs/s |
| Jump height / distance | ~6–7 studs / ~8 studs |
| Comfortable step | 1 stud rise (2 max without jumping) |
| Door | 4 wide × 7 high (6 × 8 for NPC traffic) |
| Interior corridor | 6–10 wide, ceiling ≥ 10 |
| Obby gap | 3–4 easy, 5–6 medium, 7–8 hard, 9+ needs a boost |
| Terrain voxel | 4 studs |
| Streaming radius | 64 min / 1024 target (defaults) |

A human-sized door is not 2 studs. A "big" boss room is 80–120 studs across, not 20.

More: scale, layout patterns per genre, terrain, lighting, streaming and QA in
[references/map-design.md](references/map-design.md).

---

## Rule 9 — the Roblox look

Roblox maps read as Roblox when they follow these, and read as a foreign game when they
don't:

- **Chunky, readable shapes.** Simple silhouettes, exaggerated props, no photoreal
  clutter.
- **Bold limited palette.** 3–5 base colors per zone plus one accent for interactables.
- **Studs and Plastic.** Classic surfaces on top faces where it fits; `SmoothPlastic`
  for clean modern builds; `Neon` only for emissive accents.
- **Landmark per zone.** One tall or glowing silhouette visible from the spawn.
- **Clear critical path.** The player should never ask "where do I go?" in the first
  10 seconds.
- **Roblox proportions.** Blocky trees, wide roads, oversized signs, no 8-head human
  architecture.
- **Never copy another game's map, logo, texture or layout.** A reference supplies the
  need (a bridge, a shop), never the look.

---

## Gates — do not call it done before these pass

**NPC gate**

- [ ] Model has Humanoid + Animator + PrimaryPart, nothing anchored.
- [ ] NPC is server-spawned and server-simulated.
- [ ] Path computed with pcall, status checked, blocked path re-computed.
- [ ] Stuck detection and leash implemented.
- [ ] Damage/quest/dialogue validated on the server.
- [ ] Death stops AI, cleans up connections, removes the model.
- [ ] Tested with 2+ players and with StreamingEnabled on.
- [ ] Budgets from Rule 6 respected.

**Map gate**

- [ ] Every zone has a purpose and a landmark.
- [ ] Critical path walkable without jumping where it should be.
- [ ] Navigation mesh shows a route from spawn to every objective.
- [ ] No invisible walls without visual justification; no fall-out-of-map holes.
- [ ] Spawn faces the first objective.
- [ ] Checkpoints/respawn placed at difficulty spikes.
- [ ] Lighting and atmosphere support readability, not just mood.
- [ ] Part/light budget and streaming configured.
- [ ] Tested on phone aspect ratio and with the default camera.

**Anti-patterns that fail review**

Anchored root · NPC in ReplicatedStorage · LocalScript AI · `ComputeAsync` per frame ·
no blocked-path handling · no stuck detection · client-side damage · `while true do`
without `task.wait` · one Heartbeat per NPC · name display on 50 ambient NPCs · 2-stud
doors · 12-stud ceilings in a house · copying another game's map · terrain everywhere
when parts would be cheaper.

---

## Files

- [references/npc-architecture.md](references/npc-architecture.md) — rig, Humanoid
  properties, animations, spawning, perception, states, pathfinding, dialogue, security,
  performance, testing.
- [references/map-design.md](references/map-design.md) — scale, blockout, genre layouts,
  wayfinding, terrain, lighting, streaming, budgets, QA.
- [references/sources.md](references/sources.md) — official docs and GitHub projects this
  skill is based on.
- [templates/npc-controller.luau](templates/npc-controller.luau) — production-shaped
  server NPC controller: distance tiers, patrol, perception, chase, attack, re-path,
  stuck recovery, death cleanup.
- [templates/npc-dialogue-server.luau](templates/npc-dialogue-server.luau) —
  server-validated `ProximityPrompt` dialogue with a per-player active node, cooldown and
  quest hook.
- [templates/npc-dialogue-client.luau](templates/npc-dialogue-client.luau) — dialogue
  panel, typewriter, click-to-skip, number keys, gamepad selection and touch support.
- [templates/map-blueprint.md](templates/map-blueprint.md) — the map plan to fill in
  before opening Studio.
