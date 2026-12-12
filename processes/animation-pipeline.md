# Animation pipeline: Roblox Studio (for Roblox) · Blender hand-keyed (non-Roblox)

Part of [asset-pipeline.md](asset-pipeline.md).

- **For Roblox games (`roblox-npc-only`):** ALL NPC/character animations are
  authored and played **100% inside Roblox Studio ONLY** — never use Blender,
  Hyper3D, or external mocap/FBX clips for Roblox. Use Roblox default R6/R15
  animations, `generate_animation` in Studio MCP, published `KeyframeSequence`
  clips from Studio Animation Editor, or deterministic `Motor6D.Transform` Luau
  motion ([roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md)).
- **For non-Roblox & `animation` targets:** Claude makes every animation itself
  in the open Blender, keyframe by keyframe. **No video.** Flow videos,
  Motion2MixamoRig and other mocap are out of the route, and Mixamo's stock
  clips are used only when the user asks for them.

| Step | Agent |
| --- | --- |
| A. Clip list with key poses | Claude |
| B. Rig in Blender | Claude |
| C. Key each clip by hand | Claude |
| D. Check and fix | Claude |
| E. Export, save to `assets/<game>/<asset>/`, send to the open Roblox Studio | Claude |

All of it runs in the Blender the user has open, through the Blender MCP live
tools. Keying from Python: [blender-mcp-character animation](../.agents/skills/blender-mcp-character/references/animation.md)
and the `blender-animation` skill (slotted actions, F-curves, game loops).

## A. Clip list (Claude)

From the GDD write one row per clip: name, length, loop or one-shot, root
motion or in place, the gameplay event frame (hit, release, footstep), and the
key poses in words. Example:

`skill_1 · 2.5 s · 30 fps · one-shot · in place · hit at 1.2 s · neutral → both
hands to the chest, weight back (0.5 s) → palms thrust forward at shoulder
height, weight forward (1.2 s) → hold (1.6 s) → neutral (2.5 s)`

A key pose you cannot picture from the words is an unclear reference: ask for a
**still image** of that pose in Flow (a numbered item with the character's front
image attached). A still only, never a video.

## B. The rig (non-Roblox Blender targets only)

Non-Roblox rigs are built in Blender (`blender-character-rigging`, `rigkit.py`):
skin with clean weights, fix garment weights, add chains for hair/skirt/cape/tail,
and run the stress-pose test below. (Roblox NPCs are rigged exclusively inside
Roblox Studio as R6/R15 or Studio `Motor6D` / `auto_setup_avatar` — never in
Blender.)

- Blender rigs: Mixamo bone names (`mixamorig:Hips`, `Spine`, `Spine1`, `Spine2`, `Neck`,
  `Head`, `LeftShoulder`, `LeftArm`, `LeftForeArm`, `LeftHand`, fingers,
  `LeftUpLeg`, `LeftLeg`, `LeftFoot`, `LeftToeBase`, and the same for Right).
  The T-pose is the rest pose.
- Extra chains for hair, skirt, tail, jaw and ears; those are keyed too.
- Creatures (four legs, wings): the matching bones keep those names, extra bones
  for the rest.
- Pose test before the first key: A-pose, bent elbow and knee, raised leg, turned
  head. Fix the weights first; a bad rig cannot be repaired with keys.

## C. Key each clip by hand (Claude)

Work per clip, in this order. Each stage ends with a look at renders, front and
side, and fixes before the next stage:

1. **Blocking:** only the key poses from the clip list, on their frames. Check
   them as stills. Each pose must read from its silhouette alone. A strike reads
   as anticipation → action → hold → recovery, with its strongest pose on the
   event frame.
2. **Breakdowns:** the in-between poses that carry the arcs. Walk and run:
   contact, down, passing, up, for each foot. Move the hips first, then spine,
   then limbs.
3. **Timing:** spacing that gives weight (slow in, fast through, overshoot on the
   heavy limbs), Bezier handles adjusted in the Graph Editor, no linear motion
   except where it is intended.
4. **Hands and face:** fingers (fists, open palms, relaxed curl), head look,
   blink and mouth when the rig has them.
5. **Secondary motion:** hair, skirt, jacket hem, tail, ahoge follow the body 2–4
   frames late and overshoot. Breathing on `Spine1`/`Spine2` for idles, weight
   shift on the hips. Key these by hand or bake a spring into those bones so it
   plays in any engine.

Name the action `<asset>_<clip>`. Save the `.blend` after every clip.

## D. Check and fix (Claude)

**Look at every clip and fix what is not right before it goes to Roblox.**
Render a contact sheet (every 2–4 frames, front and side) and play it in the
viewport at game speed. List the flaws, fix them, look again:

1. **Feet:** planted feet stay still and on the floor. No sliding, no floating,
   no floor penetration. Check the deformed shoe, not the bone.
2. **Spikes:** no one-frame jumps or flipped rotations in the Graph Editor.
3. **Drift:** in-place clips must not travel; root travel goes on the root bone
   only when the game uses root motion.
4. **Loops:** idle, walk and run have identical first and last poses and play
   across the seam without a pop (the Cycles modifier helps).
5. **Blending:** one-shots begin and end at the idle pose so clips blend.
6. **Penetration:** hands through the body or skirt, arms through sleeves, hair
   through shoulders. Fix with the pose, never by moving the mesh.
7. **Event frame:** the strongest pose lands exactly on the frame in the clip
   list.
8. **Readability:** from the in-game camera distance the clip reads in silhouette.

## E. Export and send (non-Roblox targets)

FBX/GLB of the non-Roblox rig with the clip(s): one action per clip, named
after the clip list, bake animation, no extra keys on unused bones, to
`assets/<project>/<asset>/<asset>.fbx` (or `.glb`). Re-import it into an empty
scene and check the bone count, the skin, the clip length and a few sampled
poses, then deliver to the target engine. (Roblox animations never leave Roblox
Studio.)

Log every clip (flaws found, fixes made, export file, Roblox ID) in the execution
log.

The retired video route (Flow video → Motion2MixamoRig, its Windows setup and
licence notes) is in git history: `git show b88a43f:processes/animation-pipeline.md`.
