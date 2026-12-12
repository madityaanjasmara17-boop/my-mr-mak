# Sources

Checked on **2026-11-20**. Engine limits, defaults and documentation paths change; re-check
the linked page before relying on a number in production.

The skill is based on Roblox's own documentation first. The GitHub projects below were
used as independent references for structure and persistence patterns. **No third-party
code is copied into the templates**; the templates are original implementations.

---

## Official Roblox Creator Docs

| Source | Used for |
|---|---|
| [Characters](https://create.roblox.com/docs/characters) | R6/R15 rigs, Humanoid, character setup, NPC overview |
| [Pathfinding](https://create.roblox.com/docs/characters/pathfinding) | `PathfindingService`, agent parameters, waypoints, `Blocked`, modifiers, links, request limits |
| [Name and health display](https://create.roblox.com/docs/characters/name-health-display) | Why `Head` must exist at Humanoid level, display distances and occlusion |
| [Design for Roblox](https://create.roblox.com/docs/production/game-design/design-for-roblox) | Roblox-native readability, scale and audience expectations |
| [Environment](https://create.roblox.com/docs/environment) | Terrain, lighting and atmosphere index |
| [Lighting](https://create.roblox.com/docs/environment/lighting) | `Technology`, `ClockTime`, `Atmosphere`, `Bloom`, shadow budgets |
| [Streaming](https://create.roblox.com/docs/workspace/streaming) | `StreamingEnabled`, radii, persistent models, client caveats |
| [Humanoid](https://create.roblox.com/docs/reference/engine/classes/Humanoid) | `MoveTo`, `MoveToFinished`, `TakeDamage`, display and state properties |
| [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator) | Loading and playing animation tracks on the server |
| [PathfindingService](https://create.roblox.com/docs/reference/engine/classes/PathfindingService) | `CreatePath`, `ComputeAsync`, path status and limits |
| [PathfindingModifier](https://create.roblox.com/docs/reference/engine/classes/PathfindingModifier) | Costs, labels, pass-through behaviour |
| [PathfindingLink](https://create.roblox.com/docs/reference/engine/classes/PathfindingLink) | Ladders, boats, elevators and jumps the nav mesh cannot express |
| [ProximityPrompt](https://create.roblox.com/docs/reference/engine/classes/ProximityPrompt) | Interaction range, line of sight, hold duration and `Triggered` |
| [CollectionService](https://create.roblox.com/docs/reference/engine/classes/CollectionService) | Tagging NPCs and talkable models |
| [Scripting security](https://create.roblox.com/docs/scripting/security) | Server authority, remote validation, never trusting the client |
| [Testing modes](https://create.roblox.com/docs/studio/testing-modes) | Multiplayer testing with two or more clients |

The documentation source is public:
[Roblox/creator-docs](https://github.com/Roblox/creator-docs). The raw markdown was used
for research; the canonical pages above are the links to keep.

---

## GitHub references

| Project | License | What it was used for |
|---|---|---|
| [ahmicy/simplepath](https://github.com/ahmicy/simplepath) | MIT | An independent A* pathfinding implementation for Roblox; checked how paths, waypoints and agent costs are structured. No code copied. |
| [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | Apache-2.0 | Session-locked player profiles; the recommended persistence pattern for quest state. No code copied. |
| [Roblox/creator-docs](https://github.com/Roblox/creator-docs) | Roblox documentation repository | Source of the official pages above. |

If you vendor code from either project, keep its license and copyright notice. A GitHub
star count is not a quality guarantee; review the code and its last commit before
depending on it.

---

## What was verified, and what is a budget

**Verified from Roblox documentation or engine behaviour**

- Pathfinding request limits, agent parameters, `Blocked`, `PathfindingModifier` and
  `PathfindingLink`.
- Character anatomy: `Humanoid`, `Animator`, `HumanoidRootPart`, `Head`, R6/R15 part names.
- `Humanoid:MoveTo` has an 8-second timeout and reports failure through `MoveToFinished`.
- `ProximityPrompt` range, line of sight and `Triggered` behaviour.
- Streaming radii and the fact that server AI still sees the whole world.
- Default walk speed 16 studs/s, gravity 196.2, terrain voxel 4 studs.
- Jump height and distance derived from the default jump power and gravity: about
  6–7 studs high and 8 studs far at walk speed.

**Design budgets, not engine limits**

- Active pathfinders per device, path requests per second, visible part counts, animated
  NPC counts and shadow-light counts. These are targets chosen for a stable frame rate;
  measure them on the actual place and device.
- Door, corridor, room, arena and obby sizes. They are minimums for readability and
  traversal, not hard engine constraints.
- The 20-second first-objective target and 60-second landmark spacing are design rules,
  not Roblox requirements.

**Re-check before shipping**

- `StreamingMinRadius` and `StreamingTargetRadius` defaults.
- Pathfinding node and distance limits.
- Any material, lighting technology or API that changed since the checked date.
- The exact mobile and PC budgets on the target experience, with the real avatar and
  the real map loaded.

---

## Research notes

- The official docs are the authority. A blog post, a YouTube tutorial or a Toolbox model
  does not override them.
- A GitHub repository is a reference, not a dependency. The skill does not require any
  package, and the templates run with Roblox services only.
- Numbers in `SKILL.md` and `references/map-design.md` that are budgets are labelled as
  such; numbers from the engine are labelled as limits or defaults.
- No map layout, logo, texture, UI or art from another game is included or recommended.
  A reference supplies the need, never the look.
