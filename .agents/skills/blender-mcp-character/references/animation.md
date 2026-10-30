# Animation: Mixamo (or video) for the raw motion, you finish it

Two sources of raw motion, both landing on the Mixamo-named rig:

- **Mixamo** (mixamo.com, the user's Adobe sign-in): stock clips (idle, walk,
  run, jump, attacks, dances).
- **Motion2MixamoRig** (`tools/Motion2MixamoRig`, processes/animation-pipeline.md):
  a Flow reference video of one action -> motion on the rig.

Raw motion is never the deliverable. It slides, clips through the skirt and
jacket, ignores the hair and the hands, and does not loop cleanly.

## 1. Mixamo step by step

Mixamo runs in the signed-in browser the agent drives (Antigravity's browser
tool, or Claude in Chrome), like Flow and Hunyuan. Uploading the character
sends the user's model to Adobe: do it only when the brief or the user says
so. Sign-in, captcha or terms in Mixamo are the user's: `BLOCKED:` and stop.
A hand-keyed idle proves the rig works, but it is not a substitute for the
clips the GDD asks for.

1. Export the rest pose: `varsity_girl_tpose.fbx` (step 08): mesh + Mixamo
   bones, T-pose, scale applied, no animation, `add_leaf_bones=False`.
2. Upload to Mixamo. Because the bones already have Mixamo names, Mixamo
   recognises the skeleton and skips the auto-rigger. (A mesh without bones:
   Mixamo's auto-rigger asks for chin, wrists, elbows, knees, groin markers -
   place them on the front view, symmetry on, "Standard skeleton (65)" or
   fewer fingers if the hands are mittens.)
3. Pick clips. For each: set "In Place" for locomotion when the game moves
   the character, adjust "Character Arm-Space" if arms cut through the body
   or the puffy sleeves (raise it 5-15), "Overdrive"/speed as the GDD asks.
4. Download each clip: FBX Binary, **Without Skin**, 30 fps, keyframe
   reduction none.
5. In Blender import the FBX (Automatic Bone Orientation off, same scale). The
   imported armature has an Action; assign that Action to our `Rig`
   (same bone names, so it plays directly). If the names differ, retarget with
   Copy Rotation constraints (or a retarget add-on) and bake.
6. Rename the Action after the clip (`Idle`, `Walk`, `Jump_Start`), set its
   frame range, mark loops, delete the imported armature.

## 2. Finish what Mixamo leaves wrong

Work per clip in this order and look at every fix in a render or playblast:

1. **Range and loop**: first and last frame identical for loops; check the
   seam by playing across it (cycles modifier on the F-curves helps).
2. **Ground contact**: feet must not slide or float. Add IK foot targets,
   lock them during contact frames, bake back to FK. Check soles against the
   floor with the deformed shoe, not the bone.
3. **Clipping**: arms through the puffy sleeves/jacket, hands through the
   skirt, hair through the shoulders. Fix with small offsets on the shoulder
   and arm rotations (layer an additive action or NLA strip), never by moving
   the mesh.
4. **Hands**: Mixamo hands are stiff; key a relaxed finger curl, fists for
   attacks.
5. **Secondary motion**: hair chains, skirt, jacket hem, ahoge follow the
   body with a delay of 2-4 frames and overshoot (key them, or use spring
   bones and bake). Breathing on Spine1/Spine2 for idles.
6. **Timing and readability**: anticipation, contact, follow-through,
   recovery; the gameplay event frame (hit, footstep, release) recorded in
   seconds and frames.
7. **Root motion**: keep in-place unless the game wants root motion; then
   move the Hips/root forward and record the distance.

## 3. Keying through the MCP

```python
pb = arm.pose.bones["mixamorig:Spine1"]
pb.rotation_mode = "XYZ"
pb.rotation_euler = (math.radians(1.2), 0, 0)
pb.keyframe_insert("rotation_euler", frame=16)
```

Block the key poses first (contact, down, passing, up for a walk), check them
as stills, then in-betweens, then secondary motion. The worked example
`steps/08_idle_and_export.py` keys a 2 s breathing idle with arms down and a
delayed hair chain.

## 4. Export and check

- One FBX per clip set, `bake_anim=True`, only the clip's Action; plus the
  rest-pose FBX.
- Re-import into an empty scene: bone count, mesh still skinned, clip length
  in seconds, first/last frame, a few sampled poses compared with Blender.
- Record clip name, frames, fps, loop yes/no, root motion, event frames in the
  execution log.
