# Animation: keyed by hand, no video

You make every clip yourself in Blender, keyframe by keyframe, on the Mixamo-named
rig. No Flow video, no Motion2MixamoRig, no mocap. Mixamo's stock clips only when
the user asks for them. The order and the checks are in
`processes/animation-pipeline.md`; this page is how to do them through the MCP.

## 1. Key poses first

Write each clip's key poses in words, with their frames, before keying anything
(clip list). Block only those poses, then look at them as stills from the front
and the side. Every pose must read from its silhouette. A pose you cannot picture
is an unclear reference: ask Flow for one still image of it, not a video.

Walk: contact, down, passing, up, for each foot. Idle: a small weight shift and
breathing, first and last frame identical. Attack: anticipation → action → hold →
recovery, strongest pose on the event frame.

## 2. Keying through the MCP

```python
pb = arm.pose.bones["mixamorig:Spine1"]
pb.rotation_mode = "XYZ"
pb.rotation_euler = (math.radians(1.2), 0, 0)
pb.keyframe_insert("rotation_euler", frame=16)
```

Keep one short pose table per clip in the step script
(`{frame: {bone: (x, y, z) degrees}}`) and apply it in a loop, so a pose can be
corrected by changing one number and re-running. Move the hips first, then spine,
then limbs, then hands, then hair and cloth. The worked example
`steps/08_idle_and_export.py` keys a 2 s breathing idle with arms down and a
delayed hair chain.

## 3. Finish every clip

Work per clip in this order and look at every fix in a render or playblast:

1. **Range and loop**: first and last frame identical for loops; check the
   seam by playing across it (cycles modifier on the F-curves helps).
2. **Ground contact**: feet must not slide or float. Add IK foot targets,
   lock them during contact frames, bake back to FK. Check soles against the
   floor with the deformed shoe, not the bone.
3. **Clipping**: arms through the puffy sleeves/jacket, hands through the
   skirt, hair through the shoulders. Fix with small offsets on the shoulder
   and arm rotations, never by moving the mesh.
4. **Hands**: key a relaxed finger curl, fists for attacks. A clip with stiff
   flat hands is not finished.
5. **Secondary motion**: hair chains, skirt, jacket hem, ahoge follow the
   body with a delay of 2-4 frames and overshoot (key them, or use spring
   bones and bake). Breathing on Spine1/Spine2 for idles.
6. **Timing and readability**: anticipation, contact, follow-through,
   recovery; the gameplay event frame (hit, footstep, release) recorded in
   seconds and frames.
7. **Root motion**: keep in-place unless the game wants root motion; then
   move the Hips/root forward and record the distance.

## 4. Export and check

- One FBX per clip set, `bake_anim=True`, only the clip's Action; plus the
  rest-pose FBX.
- Re-import into an empty scene: bone count, mesh still skinned, clip length
  in seconds, first/last frame, a few sampled poses compared with Blender.
- Record clip name, frames, fps, loop yes/no, root motion, event frames in the
  execution log.
