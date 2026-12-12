# Roblox map design

A Roblox map is a gameplay diagram that happens to be built from Parts. Plan the diagram
first, then build. Sources: [sources.md](sources.md).

## 1. Scale

Everything is measured in studs. 1 stud ≈ 0.28 m.

| Element | Studs | Notes |
|---|---|---|
| Player character height | ~5 | R15 avatars vary slightly |
| Character width | ~2 | Use 2 as the collision radius |
| Walk speed | 16 studs/s | Sprint ~24 |
| Jump height | ~6–7 | JumpPower 50, gravity 196.2 |
| Jump distance | ~8 | At walk speed; ~10 with sprint |
| Comfortable step | 1 rise | 2 is the maximum without jumping |
| Door opening | 4 × 7 | 6 × 8 if NPCs must pass through |
| Corridor | 6–10 wide | Nav agent radius is 2 |
| Interior ceiling | 10–14 | Below 10 the camera clips |
| House footprint | 24 × 24 | Per floor, 12–14 studs tall |
| Street | 20–32 wide | Sidewalk 4–6 |
| Plaza / hub | 60–100 across | Landmark in the middle |
| Boss arena | 100–140 across | Room to strafe and dodge |
| Obby platform | 8 × 8 to 12 × 12 | Landing zone, not a pixel |
| Terrain voxel | 4 | Detail smaller than 4 studs is wasted |

Consequences people get wrong:

- A 2-stud door is a mail slot. A 4-stud door is player-tight; NPCs need 6.
- A 6-stud corridor is the minimum for a 2-stud-radius agent, not a comfortable one.
- A 20-stud "boss room" is a closet.
- A 1-stud terrain detail disappears; terrain is a 4-stud grid.
- A 12-stud gap is impossible without a speed boost or a jump pad.

## 2. World limits

- Keep the playable area near the origin; a few thousand studs is comfortable. Very
  large coordinates lose floating-point precision and make physics and camera jitter. If
  a map must be bigger, move the action instead of building one endless plane.
- Pathfinding requests are capped at **3,000 studs** and **20,000 nodes**. Split long
  routes into chained destinations.
- `Workspace.Gravity` is 196.2 by default. Changing it changes every jump metric above;
  re-test gaps if you do.
- Terrain and parts can coexist, but do not bury thousands of parts under terrain.

## 3. The blockout method

1. **Write the loop** in one sentence.
2. **List zones**: name, purpose, size, entry, exit, landmark.
3. **Draw the graph** on paper: nodes = zones, edges = routes. Mark critical path,
   optional loops, dead ends.
4. **Block out in Studio** with one grey material, snapped to a 4-stud grid, at final
   scale. No textures, no props, no lighting yet.
5. **Traverse it** with the default avatar. If a jump feels hard to you, it is brutal for
   a mobile player.
6. **Check the navigation mesh** with NPCs in mind.
7. **Art pass** zone by zone.
8. **Lighting pass** after geometry is locked.
9. **Performance pass** and **QA pass**.

A blockout that is fun in grey is a good map. A blockout that is boring in grey will not
be saved by textures.

## 4. Layout patterns by genre

### Obby / tower

- Linear chain with a visible next platform; never a blind leap.
- Difficulty ramp: 3–4 easy jumps, 2–3 medium, 1 hard, then a checkpoint.
- Checkpoint every 5–8 obstacles; respawn at the last checkpoint, not the start.
- Kill plane below the course, plus a visual reason (lava, void, water).
- Landmark at the top visible from the bottom.

### Tycoon

- Plot grid, 60 × 60 per plot, aligned so every plot sees the shared shop.
- Conveyor → collector → purchase pad flow, one direction, no crossing.
- Build pads ordered by price and reachable without leaving the plot.
- Shared center: shop, upgrade, leaderboard. Short walk from every plot.

### Simulator

- Hub with the sell point and the shop at the center.
- Concentric zones gated by power, each with its own palette and landmark.
- Fast travel unlocked progressively; the walk back is never the content.
- Egg/pet areas off the main ring so they don't block traffic.

### Roleplay town

- Street grid, 24–32 stud streets, sidewalks, 4–6 building types reused with variations.
- One plaza landmark (fountain, statue, tower) visible from spawn.
- Interiors only where gameplay exists; a door that opens onto nothing is worse than a
  closed door.
- Spawn faces the plaza, not a wall.

### Horror

- Corridors 8–12 wide, sightlines broken every 20–30 studs.
- 2–3 safe rooms with clear lighting and a different material palette.
- One looping route so the player can escape without a map.
- Darkness is a tool, not a setting: keep the critical path readable.
- No dead end without a reward or a scare.

### PvP arena

- 80–120 studs across, symmetric or rotationally fair.
- Cover every 15–20 studs, three lanes, one height advantage per side.
- Spawns opposite, with a clear first rotation.
- No one-way sightline into a spawn.

### Dungeon

- Room-and-corridor graph: combat → puzzle → reward, repeated.
- Corridors 8–10 wide, rooms 30–50, boss room 100+.
- One secret per wing, never required for progression.
- A visible exit landmark from every room.

## 5. Wayfinding

The player should never be lost in the first 10 seconds, and rarely after.

- **Landmark per zone**: one tall, bright or glowing silhouette visible from the spawn
  and from the zone entrance.
- **Spawn sightline**: the first objective is in front of the camera at spawn.
- **Color coding**: each zone gets a base color; interactables get one shared accent
  color used nowhere else.
- **Light leading lines**: lamps, neon strips, windows and terrain shapes point down the
  critical path.
- **Signage**: `SurfaceGui` with icons, not paragraphs. Younger players read less.
- **Breadcrumbs**: coins, lights, arrows, NPCs facing the route.
- **Negative space**: an open plaza reads as "hub"; clutter reads as "decor".
- **Framing**: doorways and arches frame the next landmark.

## 6. Composition

- **Three layers**: foreground prop, midground play space, background silhouette.
- **Scale contrast**: a 60-stud tower next to a 10-stud stall makes both readable.
- **Silhouette test**: the zone should be identifiable as a black shape.
- **Grid discipline**: snap modular pieces to 4 studs; seams and z-fighting come from
  free-floating parts.
- **Repetition with variation**: reuse a kit, vary color, rotation and props. Hand-built
  every building is how maps never finish.

## 7. Terrain

- Terrain is for organic ground: hills, cliffs, caves, beaches, water.
- Built architecture stays as Parts; terrain walls make bad interiors.
- `Terrain:FillBlock(cframe, size, material)` for mass, `FillBall` for caves and hills,
  `ReplaceMaterial` for repainting, `SetMaterialColor` for custom ground colors.
- Water: `Terrain.WaterWaveSize`, `WaterWaveHeight`, `WaterWaveSpeed`; water is not a
  kill plane by default — add damage or a current.
- Terrain collision is precise. Use a flat Part floor under built architecture and keep
  terrain for ground the player actually sees.
- Test slopes with the default avatar. The default `Humanoid.MaxSlopeAngle` is 89, but
  steep terrain still reads as a wall, and custom rigs may use a lower value.

## 8. Lighting

- Pick the technology your target device can afford. `Future` for hero shots and small
  maps; `ShadowMap` / `Voxel` for large mobile maps.
- `Lighting.ClockTime` sets the mood: 14 = afternoon, 18 = sunset, 0 = night.
- `Atmosphere` for haze and depth; keep density low (0.2–0.4) or the map turns milky.
- `ColorCorrection` per zone for a subtle tint; one global grade is usually enough.
- `Bloom` for neon accents, threshold high enough that daylight does not glow.
- Shadow-casting lights: 4–8 maximum. Point lights without shadows are much cheaper.
- Test with the default camera and on a phone: dark corners that look great on a monitor
  are unplayable outdoors.

## 9. Streaming and performance

- Confirm `Workspace.StreamingEnabled` is on (new places default to on); use it for maps
  larger than ~2,000 studs.
- `StreamingMinRadius` 64 and `StreamingTargetRadius` 512–1024 are sensible defaults.
- Quest NPCs and objectives that client scripts must find belong in
  `ModelStreamingMode = Persistent` models.
- Static geometry: `Anchored = true` on everything that never moves.
- Decoration: `CanTouch = false`, `CanQuery = false`, `CastShadow = false`.
- Budgets: < 10k visible parts on mobile, < 30k on PC; few unique materials; texture
  memory under control (1024 for props, 2048 for hero assets).
- Avoid stacking transparent parts; overdraw is the mobile killer.
- Use `PhysicsService` collision groups so NPCs and players don't shove decorative props.
- LOD: `MeshPart.RenderFidelity = Automatic`; decimate distant props.

## 10. Spawn, respawn and safety

- `SpawnLocation` faces the first objective; `Neutral = true` unless teams matter.
- Spawn is a safe zone: no enemy AI aggro inside it, no fall damage, no void.
- Checkpoints at every difficulty spike and before every boss.
- Invisible walls only where the player would otherwise fall out of the world; give them
  a visible boundary (cliff, fence, water).
- Kill plane below the map, plus a respawn that does not lose progress unfairly.
- Test the respawn path: player dies at the boss, how many seconds to get back?

## 11. QA pass

- [ ] Walk the critical path with the default avatar, no admin speed.
- [ ] Navigation mesh: spawn → every objective has a route.
- [ ] Every door, corridor and stair traversable by a 2-stud-radius NPC.
- [ ] No z-fighting, floating props, or parts sunk into terrain.
- [ ] Camera does not clip through walls in tight interiors.
- [ ] Mobile aspect ratio: UI, signage and landmarks still readable.
- [ ] Spawn sightline shows the first objective.
- [ ] Checkpoints and respawn tested.
- [ ] Out-of-bounds: no hole drops the player into the void.
- [ ] Performance stats: FPS, part count, draw calls, memory.
- [ ] Streaming on: nothing gameplay-critical disappears.
- [ ] Lighting: night/sunset still readable on a phone.
- [ ] No copied layout, logo, texture or art from another game.
