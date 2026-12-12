# Map blueprint — <map name>

Fill this in before opening Studio. The map is a gameplay diagram first and a
composition second. Every zone needs a reason to exist, and the critical path must be
walkable before any art is added.

| Field | Value |
|---|---|
| Game / place | |
| Genre | |
| One-line loop | |
| Players | |
| Target device | phone / tablet / PC / console |
| Rig | R6 / R15 |
| Owner | |
| Status | draft / blockout / art / QA / shipped |
| Last updated | |

**Reference:** what need does it supply (circulation, sightlines, distances)? It never
supplies the look. No layout, logo, texture or art is copied from another game.

---

## 1. Zones

| # | Zone | Purpose (verb) | Footprint X × Z | Height | Entry | Exit | Landmark | NPCs | Risk |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Spawn | see the first objective | | | — | | | | |
| 2 | | | | | | | | | |
| 3 | | | | | | | | | |
| 4 | | | | | | | | | |
| 5 | | | | | | | | | |

Rules:

- A zone is a gameplay beat, not a decoration. If it has no verb, delete it or merge it.
- Every zone has one landmark visible from its entrance.
- Interactables share one accent color used nowhere else.
- A dead end needs a reward, a secret or a scare.

---

## 2. Route graph

Draw it before building it. Nodes are zones; edges are routes.

```
Spawn ──▶ [Hub] ──▶ [Shop] ──▶ [Bridge] ──▶ [Camp] ──▶ [Boss]
             │                                  │
             └────────── optional loop ◀────────┘

Dead end: ____________ (reward: ____________)
```

| Route | From → To | Type | Width | Gate / requirement | Notes |
|---|---|---|---|---|---|
| Critical | | | | | |
| Critical | | | | | |
| Optional | | | | | |
| Dead end | | | | | |

- **Critical path** (must finish the loop): ______________________________
- **Optional loops** (reward exploration): ______________________________
- **Gates** (quest, key, power, payment): ______________________________
- **One-way drops / shortcuts** back to the hub: ______________________________

---

## 3. Critical-path timing

At the default walk speed of 16 studs/s. Add time for combat, puzzles and gates.

| Step | From → To | Walk distance (studs) | Walk time (s) | Gate / checkpoint | First-time player (s) |
|---|---|---|---|---|---|
| 1 | Spawn → | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |

Target: the first objective is visible and reachable in **under 20 seconds**. No stretch
longer than **60 seconds** without a landmark, an event or a decision.

---

## 4. NPC navigation plan

Choose the class before modelling (Rule 0). A vendor does not need pathfinding.

| NPC | Class | Rig | Home | Patrol / route | Agent R × H | Aggro / leash | Path budget | Dialogue ID |
|---|---|---|---|---|---|---|---|---|
| | Static / Ambient / Path / Combat / Cutscene / Crowd | R6 / R15 | | | 2 × 5 | | | |
| | | | | | | | | |
| | | | | | | | | |

Checks:

- [ ] Every patrol point is on the navigation mesh, not inside a prop.
- [ ] Routes are 6–10 studs wide; doors on NPC routes are 6 × 8.
- [ ] Long routes are split into chained destinations under 3,000 studs.
- [ ] Spawn-safe zone has no aggro and no NPC path through it.
- [ ] Quest NPCs sit in a persistent model when StreamingEnabled is on.
- [ ] Total active pathfinders fit the budget (20–40 mobile, 60–100 PC).

---

## 5. Blockout gate

Grey parts only. One material. Snap to the 4-stud grid. Final scale, no props.

- [ ] Spawn camera faces the first objective.
- [ ] Critical path is walkable without jumping where it should be.
- [ ] Jumps are 3–4 studs easy, 5–6 medium, 7–8 hard; nothing above 8 without a boost.
- [ ] Steps are 1 stud rise (2 maximum without jumping).
- [ ] Doors are 4 × 7; NPC doors 6 × 8.
- [ ] Interiors have ceilings of at least 10 studs and camera-safe corridors.
- [ ] Every zone entrance frames its landmark.
- [ ] Checkpoints sit before every difficulty spike and boss.
- [ ] No hole drops the player out of the world.
- [ ] Navigation mesh shows a route from spawn to every objective.

**Blockout walkthrough:** time from spawn to first objective: ______ s. Time to finish
the critical path: ______ min. Tested by: ____________ on ____________.

---

## 6. Art pass per zone

| Zone | Base palette (3–5 colors) | Accent | Materials | Landmark | Signage | Props / kit |
|---|---|---|---|---|---|---|
| | | | | | | |
| | | | | | | |
| | | | | | | |

- Chunky silhouettes, exaggerated props, no photoreal clutter.
- Reuse one modular kit with color, rotation and prop variation.
- `SmoothPlastic` for clean builds, `Plastic` for classic surfaces, `Neon` only for
  emissive accents.
- Signs use icons and short words, not paragraphs.
- No texture, decal, logo or model taken from another game.

---

## 7. Lighting and atmosphere

| Setting | Value | Why |
|---|---|---|
| `Lighting.Technology` | Future / ShadowMap / Voxel | device budget |
| `ClockTime` | | time of day |
| `Brightness` | | readability |
| `ExposureCompensation` | | |
| `Atmosphere.Density` | 0.2–0.4 | depth without milk |
| `Bloom.Intensity` | | neon accents only |
| Shadow-casting lights | ≤ 4 mobile / ≤ 8 PC | performance |
| Global color grade | | one grade, subtle |

- [ ] Night, sunset and interior lighting keep the critical path readable on a phone.
- [ ] No dark corner hides a required jump or a door.
- [ ] Lights have a visual source (lamp, window, neon strip).
- [ ] Lighting pass happens after geometry is locked.

---

## 8. Streaming and performance budget

| Budget | Mobile | PC | Planned |
|---|---|---|---|
| Visible parts | < 10k | < 30k | |
| Shadow-casting lights | ≤ 4 | ≤ 8 | |
| Active pathfinding NPCs | 20–40 | 60–100 | |
| Path requests / second | ≤ 30 | ≤ 80 | |
| Animated NPCs on screen | ~30 | ~80 | |
| Texture size | 1024 props | 2048 hero | |

- [ ] `Workspace.StreamingEnabled` on for maps over ~2,000 studs (new places default on).
- [ ] `StreamingMinRadius` 64, `StreamingTargetRadius` 512–1024.
- [ ] Quest NPCs and objectives in `Persistent` models.
- [ ] Static geometry anchored; decoration `CanTouch = false`, `CanQuery = false`.
- [ ] No stacked transparent parts; terrain kept to what the player sees.
- [ ] Collision groups keep NPCs and players from shoving props.

---

## 9. QA sign-off

- [ ] Walked the full critical path with the default avatar, no admin speed.
- [ ] Spawn → first objective is clear within 20 seconds.
- [ ] Every checkpoint and respawn tested.
- [ ] Two-player test: NPCs, dialogue and quest state stay correct.
- [ ] StreamingEnabled test: nothing gameplay-critical disappears.
- [ ] Mobile aspect ratio: HUD, signage and landmarks readable.
- [ ] Navigation mesh: spawn → every objective has a route.
- [ ] Part, light and path budgets measured in Studio.
- [ ] No z-fighting, floating props, inverted normals or parts sunk into terrain.
- [ ] No copied layout, logo, texture, UI or art from another game.

| Check | Result | Evidence |
|---|---|---|
| Critical path time | | |
| Spawn sightline | | |
| NPC navigation | | |
| Multiplayer | | |
| Mobile | | |
| Performance | | |

---

## 10. Open questions and dependencies

| Question / dependency | Owner | Needed by | Status |
|---|---|---|---|
| | | | |
| | | | |
| | | | |

**Definition of done:** every zone has a purpose and a landmark, the critical path is
walkable, the navigation mesh reaches every objective, the budgets are measured, and the
map has been played on a phone aspect ratio with the default camera.
