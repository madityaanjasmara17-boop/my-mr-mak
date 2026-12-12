# NPC architecture

Everything here assumes the rules in `SKILL.md`. Sources: [sources.md](sources.md).

## 1. Model anatomy

A moving NPC is one `Model`:

```
NPC (Model, PrimaryPart = HumanoidRootPart)
├── Humanoid                  -- behaviour, health, movement states
│   └── Animator              -- required to play animations
├── HumanoidRootPart          -- invisible driver part, NOT anchored
├── Head                      -- required for name/health display
├── Torso / UpperTorso ...    -- R6 or R15 parts, joined by Motor6D
├── Motor6D joints            -- exact R6/R15 names
└── (optional) BillboardGui, ProximityPrompt, Attachment
```

Hard requirements:

| Requirement | Why it breaks |
|---|---|
| `PrimaryPart` set to `HumanoidRootPart` | The model pivot stays in world space instead of following the moving rig |
| Root **unanchored** | Humanoid cannot move an anchored assembly |
| Model in `Workspace` | Nothing simulates in `ReplicatedStorage` |
| `Head` at Humanoid level | No name or health bar ever shows |
| `Animator` under Humanoid | `LoadAnimation` errors or animations don't replicate |
| `RequiresNeck = false` without a Neck | Humanoid dies instantly |
| One rig per game (R6 or R15) | Mixed rigs break animations and tools |

Static NPCs (vendors, signs) may be a single anchored `Model` with a `ProximityPrompt`
and no Humanoid at all. That is cheaper and cannot walk away.

## 2. Humanoid values that matter

| Property | Default | Recommended for NPCs |
|---|---|---|
| `WalkSpeed` | 16 | 8–12 ambient, 14–18 chaser, 0 for stationary |
| `JumpPower` (with `UseJumpPower = true`) | 50 | 50; or `UseJumpPower = false` + `JumpHeight = 7.2` |
| `MaxHealth` / `Health` | 100 | Per GDD; set both, never only Health |
| `DisplayDistanceType` | Viewer | `None` for ambient crowds, `Subject` for quest NPCs |
| `HealthDisplayType` | `DisplayWhenDamaged` | `AlwaysOff` for NPCs, `DisplayWhenDamaged` for enemies |
| `NameOcclusion` | NoOcclusion | `OccludeAll` so names don't show through walls |
| `AutoRotate` | true | true for walkers, false for turrets |
| `BreakJointsOnDeath` | true | false if you ragdoll or play a death animation |
| `RequiresNeck` | true | false for rigs without a Neck joint |
| `MaxSlopeAngle` | 89 | 45–60 for grounded NPCs |
| `EvaluateStateMachine` | true | false only if you drive states manually |

`Humanoid:MoveTo(position)` has an **8 second** timeout and fires `MoveToFinished`
with `reached = false` when it gives up. Always treat that as "re-path or give up", not
as success.

`Humanoid:TakeDamage(n)` respects force fields and invulnerability. Prefer it over
writing `Health` directly.

## 3. Animations

```lua
local animator = humanoid:FindFirstChildOfClass("Animator")
    or Instance.new("Animator", humanoid)

local idle = animator:LoadAnimation(idleAnimation)
idle.Looped = true
idle:Play()

local walk = animator:LoadAnimation(walkAnimation)
walk.Looped = true
walk:Play(0.2)          -- fade in
walk:AdjustSpeed(humanoid.WalkSpeed / 16)
walk:Stop(0.2)
```

Rules:

- Load on the **server** so every client sees the same animation.
- Author for the rig you ship: R15 animation on an R6 rig is broken.
- Keep a small track table per NPC (`idle`, `walk`, `attack`, `death`); stop the previous
  track when switching.
- Do not create a new `Animation` instance per NPC; reference one asset.
- `AnimationPriority` decides what wins: `Idle` < `Movement` < `Action` < `Action2`.
- For dozens of ambient NPCs, every Humanoid still needs its own `Animator`; stop
  their tracks beyond the distance tier to save CPU.

## 4. Spawning and despawning

```lua
local ServerStorage = game:GetService("ServerStorage")

local template = ServerStorage.NPCs.Guard
local npc = template:Clone()
npc:PivotTo(CFrame.new(0, 5, 0))
npc.Parent = workspace.NPCs

local humanoid = npc:WaitForChild("Humanoid")
local root = npc:WaitForChild("HumanoidRootPart")
```

- Spawn on the server only.
- Give each NPC an attribute or `CollectionService` tag (`"NPC"`, `"Enemy"`) for lookup.
- Cap the population: a spawner should check the live count before cloning.
- On death: stop the AI, disconnect connections, wait for the death animation, then
  `Debris:AddItem(npc, 5)`. Never leave dead Humanoids simulating.
- On round reset: destroy the whole NPC folder and respawn, instead of resetting each
  NPC by hand.

## 5. Perception

Distance alone is not perception. Use three checks:

```lua
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local ignore = { npc }
if workspace:FindFirstChild("Effects") then
    table.insert(ignore, workspace.Effects)
end
params.FilterDescendantsInstances = ignore
params.IgnoreWater = true

local function inRange(a, b, range)
    return (a - b).Magnitude <= range
end

local function inView(npcRoot, targetRoot, fovDegrees)
    local toTarget = targetRoot.Position - npcRoot.Position
    if toTarget.Magnitude < 0.1 then
        return true
    end
    local look = npcRoot.CFrame.LookVector
    return look:Dot(toTarget.Unit) >= math.cos(math.rad(fovDegrees * 0.5))
end

local function hasLineOfSight(npcRoot, targetRoot)
    local hit = workspace:Raycast(npcRoot.Position, targetRoot.Position - npcRoot.Position, params)
    return hit == nil or hit.Instance:IsDescendantOf(targetRoot.Parent)
end
```

- Cache the result for 0.2–0.5 s; do not raycast every frame per NPC.
- Prefer the nearest visible player, then stick to that target until it is lost for a
  few seconds (target stickiness prevents flickering).
- Ignore players who are dead, force-fielded, or in a safe zone.

## 6. State machine

```
Idle ──sees target──▶ Chase ──in attack range──▶ Attack
  ▲                     │                          │
  │                  lost 3–5 s                    │
  └──── Patrol ◀────────┘                          │
                                     target dead ──┘
```

Each state implements:

- `enter()` — stop tracks, reset timers, choose destination.
- `update(dt)` — perception, movement, attacks.
- `exit()` — stop movement (`humanoid:MoveTo(root.Position)`), clear timers.

Global rules:

- **Leash**: distance from spawn > `loseRange` → return home.
- **Attack windup**: damage applied after the animation's contact frame, with a second
  distance + line-of-sight check. This prevents hits through walls.
- **Cooldown**: per NPC, not per player, for melee; per player for projectiles.
- **Stagger**: on heavy damage, interrupt the attack (optional, per GDD).
- **Death**: one `Died` connection, guarded by a `dead` flag, so it never runs twice.

## 7. Pathfinding in practice

```lua
local path = PathfindingService:CreatePath({
    AgentRadius = 2,
    AgentHeight = 5,
    AgentCanJump = true,
    AgentCanClimb = false,
    WaypointSpacing = 6,
    Costs = { Water = 20, DangerZone = math.huge },
})
```

- `ComputeAsync` **yields**; call it in a task, not in the middle of a frame-critical
  loop.
- Check `path.Status == Enum.PathStatus.Success`; on failure, fall back to direct
  `MoveTo` if line of sight is clear, otherwise idle.
- Connect `path.Blocked` and re-path only if `blockedWaypointIndex` is ahead of the
  current waypoint.
- Handle `Enum.PathWaypointAction.Jump` with `humanoid.Jump = true` (or
  `ChangeState(Jumping)`) and wait for ground before the next waypoint.
- The first waypoint is usually the NPC's own position; skip it (and any waypoint
  within ~2 studs) when the path arrives.
- "Reached this waypoint" must be measured on the **XZ plane** (~3.5 studs), not in
  3D: waypoints sit on the floor while `HumanoidRootPart` sits 2–4 studs above it,
  so a 3D check fails forever, the NPC re-issues `MoveTo` at its own feet and
  stands still while every path reports `Success`. Jump waypoints are the
  exception — check those in 3D, or they get skipped.

Engine limits (official):

| Limit | Value |
|---|---|
| Direct start-to-finish distance | ≤ 3,000 studs |
| Nodes per computation | ≤ 20,000 |
| Vertical bounds | −65,536 to 65,536 studs |
| Default agent | radius 2, height 5 |

Long routes: chain 3–5 waypoint destinations instead of one 4,000-stud request.

Navigation helpers:

- `PathfindingModifier` with `Label = "DangerZone"` + `Costs.DangerZone = math.huge`
  makes NPCs avoid lava, deep water, spawn rooms.
- `PathfindingModifier.PassThrough = true` lets an NPC "hear" a player behind a door
  without being able to open it.
- `PathfindingLink` between two `Attachment`s handles boats, elevators, ladders and
  jumps that the nav mesh cannot express.

## 8. Streaming and client-side caveats

- The server always has the full world, so server AI is safe with `StreamingEnabled`.
- A `LocalScript` that pathfinds to an object may fail because that object has not
  streamed in. Use `Workspace.PersistentLoaded` or keep objectives in a
  `ModelStreamingMode = Persistent` model.
- NPCs that must always be visible on the client (quest giver) belong in a persistent
  model; ambient crowds can stream normally.
- `Workspace.StreamingMinRadius` / `StreamingTargetRadius` tune how much is loaded.

## 9. Dialogue and quests

Interaction flow:

1. `ProximityPrompt` on the NPC (`MaxActivationDistance = 8–10`,
   `RequiresLineOfSight = true`). A static vendor can be an anchored `Model` with no
   `Humanoid`; the prompt sits on its `PrimaryPart` or any `BasePart`.
2. Server `PromptTriggered`:
   - player alive and character present,
   - distance re-checked,
   - NPC not dead / not busy,
   - per-player cooldown (e.g. 1 s),
   - then read the quest state and choose a line.
3. `RemoteEvent:FireClient(player, npcModel, nodeId, text, choices)`.
4. Client shows the dialogue UI; choices fire back the **node id and choice index**,
   never "give me the reward".
5. Server accepts the choice only if it matches that player's active node and is within
   range, then writes quest progress.

Quest states: `NotStarted`, `InProgress`, `ReadyToTurnIn`, `Complete`. Store them per
player in a session-locked profile. Dialogue text can live in a `ModuleScript` for reuse,
but outcomes and quest flags stay in a server-owned table. The template keeps both on the
server so the client cannot read future branches.

Text above the head: `BillboardGui` + `TextLabel`, `AlwaysOnTop = false`,
`MaxDistance` 30–60. Filter any player-authored text with `TextService`.

## 10. Security checklist

- [ ] AI and damage on the server.
- [ ] Every remote validates distance, state, cooldown and ownership.
- [ ] No `Humanoid.Health` / `WalkSpeed` writes from the client.
- [ ] Quest rewards granted only by the server after state validation.
- [ ] `ProximityPrompt.Enabled` controlled by the server where it matters.
- [ ] NPC templates live in `ServerStorage`, not `ReplicatedStorage`.
- [ ] Rate-limit prompts per player (one interaction per second).
- [ ] Filter player text; never trust a client-supplied NPC id.

## 11. Performance

One scheduler for all NPCs:

```lua
local npcs = {}
local ACCUM = 0

RunService.Heartbeat:Connect(function(dt)
    ACCUM += dt
    if ACCUM < 0.1 then return end   -- 10 Hz AI tick is enough
    ACCUM = 0
    for _, npc in npcs do
        npc:update(0.1)
    end
end)
```

Distance tiers (check twice per second):

| Distance to nearest player | Behaviour |
|---|---|
| < 120 studs | Full AI at 10 Hz, animations, pathfinding |
| 120–250 studs | Direct `MoveTo` only, no pathfinding, ~3 Hz AI tick, animations on |
| > 250 studs | Frozen, animations stopped, no perception |

Path budget:

```lua
local MAX_PATHS_PER_SECOND = 20
local used = 0
task.spawn(function()
    while true do
        task.wait(1)
        used = 0
    end
end)

local function tryPath(...)
    if used >= MAX_PATHS_PER_SECOND then return nil end
    used += 1
    return computePath(...)
end
```

Also: `CanTouch = false` on decorative parts, `CastShadow = false` on small props,
`Humanoid.DisplayDistanceType = None` for crowds, and no per-NPC `Heartbeat`
connections.

## 12. Testing

- Studio **Play** with 2 players (`Test → Clients and Servers`) — catches client-side AI
  and replication bugs.
- Turn **StreamingEnabled** on and repeat.
- Enable **Navigation mesh** in Visualization Options and look for unreachable islands.
- Use **Network Emulation** (200 ms, 5% loss) to see stuck recovery.
- MicroProfiler: watch `Pathfinding` and `Humanoid` spikes when 30 NPCs chase.
- Walk every route with the default avatar; do not test with a 30-WalkSpeed admin avatar.
- Verify: NPC returns home, NPC gives up after the leash, death cleans up, respawn
  restores the population, no NPC falls through the floor at spawn.
