---
name: blender-walk-cycle
description: Key a walk cycle by hand in the open Blender through the MCP, the way animators block it - contact, down, passing, up for each foot on frames 1 4 7 10 13 16 19 22 (25 = 1) at 24 fps, second step mirrored, weight shift, contrapposto, arm drag, foot roll on heel and ball - on a Mixamo-named rig, with a temporary IK foot layer baked back to FK for export. Use for "buat animasi jalan", "walk cycle", "animasi berjalan", "jalan kaki karakter", "siklus jalan", "walk loop", "bikin karakter jalan di Blender", or the walk clip of any game character.
card-type: game, animation
---

# Walk cycle, keyed by hand

Learned from a tutorial (see [references/sources.md](references/sources.md)) and
adapted to this workspace: Blender 5.2 through the Blender MCP, Mixamo-named
rigs, no mocap, no video ([animation-pipeline](../../../processes/animation-pipeline.md)).
Slotted actions, F-curves and loop export rules are in
[blender-animation](../blender-animation/SKILL.md).

## The cycle in one table

24 fps, 24 frames = two steps = 1 second (a relaxed walk). A key pose every 3
frames; frame 25 repeats frame 1 so the loop closes. The second step (13-22) is
the first one **mirrored** left/right.

| Frame | Pose | Front-view weight | Body height | Hips / chest | Arms |
| --- | --- | --- | --- | --- | --- |
| 1 | **Contact** L | centred | a little low (legs spread) | hips twist so the front leg's hip leads; chest the opposite way | extreme: opposite arm forward, other back |
| 4 | **Down** L | over the left foot | **lowest** | as contact, a bit further | as contact, a bit further (easing into the extreme) |
| 7 | **Passing** L | well over the left foot, left hip **raised** | a little above contact | twist cleared (neutral) | crossing the body with drag: the back arm still slightly back |
| 10 | **Up** L | starts back to centre | **highest** | starts twisting the other way, subtle | arm swinging forward straighter, arm swinging back more bent |
| 13-22 | same four, mirrored (R) | | | | |
| 25 | = 1 | | | | |

The feet over the same 24 frames (L foot shown; R is the same, 12 frames later):

| Frame | Left foot |
| --- | --- |
| 1 | heel strike in front: toes up, rolls on the heel, toes turned out a little |
| 4 | flat, takes the weight (the knee bends here: the hardest pose to hold) |
| 7 | flat under the body, leg as straight as possible |
| 10 | behind, pushing: heel rises a little |
| 13 | far behind, on the ball, heel up |
| 16 | pushed as far back as it goes, heel high, knee bends (last push) |
| 19 | passing in the air: low (no wasted energy), swings slightly outward, twists in |
| 22 | reaching forward, toes coming up and turning out |

While a foot is on the ground (1 → 13) it slides back in a straight line at a
**constant speed** (in-place cycle); that is why the down and up poses of the
planted foot sit exactly half way between their neighbours. In the air it moves
on its own arc.

## Rules that make it read

1. Pose the four key poses first, keys **Constant**; judge them as stills,
   front and side. Splines only once the blocking reads.
2. The centre of gravity (Hips location) moves up/down, sideways and pitches
   forward; it is **never twisted** for this. Twist goes on the pelvis and the
   chest in opposite directions (contrapposto).
3. A relaxed pose leans back: pitch the body forward a few degrees.
4. Feet land almost one in front of the other: pull them toward the centre line
   (more for a feminine walk, wider for a big or heavy character).
5. Wide arm swings read as hurrying: keep them small for a relaxed walk.
   Elbows point a little outward, not straight back.
6. One control per motion: roll the foot with the heel/ball pivot only, never
   mix it with a second rotation on the same foot.

## Doing it through the MCP

The rig needs Mixamo names (`mixamorig:Hips` … `LeftToeBase`), T-pose rest,
Z or Y up, any scale. Run in the open Blender:

```python
import sys, importlib
sys.path.insert(0, r"<repo>/.agents/skills/blender-walk-cycle/scripts")
import walk_cycle; importlib.reload(walk_cycle)
walk_cycle.run(rig="<Armature>", action="<asset>_walk")            # 1. blocking, constant keys
walk_cycle.check(rig="<Armature>")                                  # 2. numbers
walk_cycle.run(rig="<Armature>", action="<asset>_walk", stage="spline")  # 3. Bezier, planted feet linear
walk_cycle.bake(rig="<Armature>")                                   # 4. FK keys only, controls removed
```

`run` adds a temporary control layer (`WC_LeftFoot`/`WC_RightFoot` IK targets
with the foot's rest orientation, `WC_*Pole` knee poles on the hips), writes
each key pose from the tables in the script (`STYLE`, `POSES`, `FOOT`: lengths
in leg lengths L, angles in degrees), lowers the hips by itself wherever a leg
would overstretch, keys frames 1-25 and builds the mirrored step. To change
the walk, change numbers there and run again: the action is rebuilt.

`check` returns, per foot, the lowest point above the ground, the most a leg is
stretched, and the slide speed of the planted foot per frame next to the
expected speed; and the pose difference between frames 1 and 25.

## Check after every stage

| Look | Right looks like |
| --- | --- |
| `setup` result `ik_gap_L` | < 0.001: the shin reaches the control (else the IK targets the wrong end; fix before keying) |
| Side view, frames 1 4 7 10 | an upside-down V on 1, lowest body on 4, legs together on 7, highest on 10 |
| Front view, 1 4 7 10 | weight over the planted foot on 4-7, its hip higher on 7 |
| `check` → `lowest_above_ground_L` | ≥ -0.005 (no sinking into the floor) |
| `check` → `max_leg_stretch` | ≤ 1.0 (no popping knees) |
| `check` → `plant_speed_per_frame_L` | every value close to `expected` (no sliding feet) |
| `check` → `loop` | < 0.001 (no pop at the seam) |
| Playback 1-24 looping | no hitch at 24 → 1; feet never skate |

Renders: Workbench, camera side and front, frames 1 4 7 10 13 16 19 22, as a
contact sheet; then a 2-loop playblast (see [blender-rendering](../blender-rendering/SKILL.md)).
Compare the side sheet with the pose card in `references/sources.md`.

## Mistakes

| Symptom | Cause | Fix |
| --- | --- | --- |
| Keys on 1 6 12 … poses feel off | key poses not every 3 frames | 1 4 7 10 13 16 19 22 25 |
| Character leans back | relaxed upper body | `POSES[*].hips.pitch` +2…+5 |
| Robotic, feet on rails | feet on their rest lines, no air arc | `feet_in` 0.7-0.8, `FOOT[6].side`, yaw on 0 / 7 |
| Hurried | arms swing too wide or stride too long | reduce `arm_*.swing`, `stride` |
| Knee pops straight | hips too high for the stride | lower `hips.up` (the script clamps, but the pose may then look stiff) |
| Foot slides | planted keys not linear / wrong spacing | `stage="spline"` keeps the planted part linear; `check` the speeds |
| Pop at the loop | frame 25 not equal to 1 | `run` keys 25 from the same pose; `loop_check.py` in blender-animation |

## Done

Blocking reads in the side and front sheets, `check` passes every line, the
spline pass plays without skating or pops, the action is baked to FK, named
`<asset>_walk`, and exported per [blender-animation](../blender-animation/SKILL.md)
(engine drops frame 25, in place unless the game uses root motion).
