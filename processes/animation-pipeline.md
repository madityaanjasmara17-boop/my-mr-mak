# Animation pipeline: Flow video → Mixamo rig → Motion2MixamoRig → fixes

Part of [asset-pipeline.md](asset-pipeline.md). Each clip is
generated as a video from the character's front T-pose image (several clips
per numbered Flow message), turned into
motion on the character's Mixamo rig, checked, and fixed in Blender until it
is game-ready. The video gives timing and body mechanics; the fixes make it
clean.

| Step | Agent |
| --- | --- |
| A. Clip list and video prompts | Claude (in the step-1 brief) |
| B. Reference video per clip in Google Flow, from the front T-pose image | Gemini |
| C. Mixamo rig of the Hunyuan model | Claude |
| D. Motion2MixamoRig: video → motion on the rig | Claude |
| E. Check, fix, save to `assets/<game>/<asset>/`, send to the open Roblox Studio | Claude |

## A. Clip list (Claude)

From the GDD write one row per clip: name, length, loop or one-shot, root
motion or in place, the gameplay event frame (hit, release, footstep), and the
video prompt. Example: `skill_1 · 2.5 s · one-shot · in place · hit at 1.2 s`.

## B. Reference videos in Google Flow (Gemini)

One video per clip. **Only that one action moves; everything else stays
still.** Batch rule applies (Flow: one job in flight, one tab), and clips go
in numbered batch messages ([asset-pipeline.md](asset-pipeline.md), batch
rule): up to 4 clips per message, every reference image attached to that
message, each item naming its own reference file.

Camera rules for every reference video (the user's rule, 2026-10-29):

- **Front angle**: the camera looks at the character from the front, at chest
  height, for the whole clip.
- **The camera follows the character**: when the character steps, jumps or
  turns, the camera moves with it (tracking shot) and keeps the same distance
  and height — no zoom in or out, no orbit, no cuts.
- **The character stays in the centre of the frame**, head to toe visible with
  a margin above the head and below the feet, in every frame.

A following camera hides how far the character travels, so the extracted clip
plays roughly in place; give travelling clips their root motion in the clip
list (step A) and add it in step E when the game uses root motion.

1. Attach the front T-pose image Gemini generated for every asset the message
   names (`<card>/visuals/<asset>/<asset>-front-tpose.png`), with exactly
   those file names.
2. **Check every reference before submitting:** each item's named file is
   attached, it is the image of the asset that clip belongs to, it matches the
   identity block of the brief, and it is the approved result, not an older
   attempt. Note the check per item in the report. Never submit a video with
   an unchecked or wrong reference.
3. Message to Flow's agent, one numbered item per clip (the item text written
   out in full each time):

   ```
   Generate 2 videos, one per item, in this order. Each item uses only the
   attached image it names.
   Video 1 — reference zombie_dog-front-tpose.png: Create a <5–8> second video
   of the character in zombie_dog-front-tpose.png. …(item text below)…
   Video 2 — reference girl_pink-front-tpose.png: Create a <5–8> second video
   of the character in girl_pink-front-tpose.png. …(item text below)…
   ```

   Item text:

   ```
   The SAME character as its reference image,
   identical design and colours. Camera: front view at chest height; the camera
   follows the character's movement so the character always stays in the
   centre of the frame, at the same distance — no zoom, no orbit, no cuts. The
   whole body, head to toe, is visible with a margin in every frame. Plain
   light grey background, even light. Exactly one person, no other people or
   objects. Action: the character stands in a relaxed neutral stance, then
   performs <ONE action, described precisely: "a right-hand punch forward with
   a step of the left foot">, then returns to the same neutral stance and holds
   still. Nothing else moves: no talking, no extra gestures, no effects or
   particles covering the body.
   ```

   Example for "skill 1": `… Action: she stands relaxed, raises both hands to
   her chest, then thrusts both palms forward at shoulder height as if
   releasing an energy blast, holds for half a second, then returns to the
   relaxed stance and stays still.`
4. Reject and regenerate when any part of the body leaves the frame, the
   character drifts away from the centre, the camera zooms, cuts or shows the
   character from the side or back, a second person appears, limbs blur badly,
   or the design changes or is another item's character. (The first test clip
   zoomed in on the legs for about a second; the upper body was guessed
   there.) Count the videos against the items and resend only the failed or
   missing numbers.
5. Save `<card>/visuals/<asset>/<asset>-<clip>.mp4` and add it to `visuals.html`.
6. All clips done → report → `/switch claude "<project> · images and videos"`.

## C. The rig (Claude)

Motion2MixamoRig writes motion onto a **Mixamo-rigged** character FBX. The
character needs Mixamo bone names (`mixamorig:Hips`, `Spine`, `Spine1`,
`Spine2`, `Neck`, `Head`, `LeftShoulder`, `LeftArm`, `LeftForeArm`,
`LeftHand`, fingers, `LeftUpLeg`, `LeftLeg`, `LeftFoot`, `LeftToeBase`, and
the same for Right).

- Default: upload the prepared mesh (asset-pipeline step 5.1, FBX) to
  mixamo.com in the user's Chrome (their Adobe account) and auto-rig it; the
  T-pose from the image makes the marker placement easy. Download the rigged
  FBX in T-pose, without animation. Sign-in needed → `BLOCKED:`.
- Creatures Mixamo cannot rig (four legs, wings): rig in Blender with Mixamo
  names for the matching bones (spine, neck, head, legs) and extra bones for
  tail, jaw and ears; Motion2MixamoRig then drives only the Mixamo bones.
- Export `tools/Motion2MixamoRig/assets/mixamo/<asset>.fbx` with the character
  in its T-pose rest pose, scale applied.

## D. Motion2MixamoRig (Claude)

Repository: https://github.com/MaxLiu22/Motion2MixamoRig (command-line
version 0.1.8; the Blender add-on is macOS-only so far). Cloned in this repo
at `tools/Motion2MixamoRig/` (Git ignores it, with its weights and the user's
SMPL-X and Mixamo files). It runs GVHMR to recover a 3D human (SMPL-X) from the video,
then retargets it onto the Mixamo skeleton.

### Setup on this PC (Windows, CPU only)

This PC has no NVIDIA GPU (Intel UHD 620), no system Python, and only ~5 GB
free on C:. So everything lives on D: and runs on the CPU:

```bash
cd "tools/Motion2MixamoRig"
# Python 3.13 that ships with Blender 5.1, so no system install is needed
"/c/Program Files/Blender Foundation/Blender 5.1/5.1/python/bin/python.exe" -m venv .venv
export PIP_CACHE_DIR="$PWD/../.pip-cache" TMP="$PWD/../.tmp" TEMP="$PWD/../.tmp"
.venv/Scripts/python.exe -m pip install --upgrade pip setuptools wheel
.venv/Scripts/python.exe -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
.venv/Scripts/python.exe -m pip install "numpy>=1.26"
.venv/Scripts/python.exe -m pip install --no-build-isolation "chumpy==0.70"
# gvhmr's "preproc" extra pulls cython-bbox, which needs Microsoft C++ Build
# Tools; gvhmr's code never imports it. Install the extras without it:
.venv/Scripts/python.exe -m pip install "gvhmr[rtmpose]>=1.6" lapx "pycolmap>=0.6" "ultralytics>=8.2" yacs opencv-python einops scipy timm smplx scikit-image
.venv/Scripts/python.exe -m pip install --no-deps -e .
.venv/Scripts/m2mr doctor
```

Installed on 2026-10-29 exactly like this: torch 2.15.0+cpu, gvhmr 1.6.1,
`pip check` clean, `m2mr doctor` reports gvhmr, torch, cv2 and numpy OK. The
venv takes ~1.6 GB. Still missing before the first run: `SMPLX_NEUTRAL.npz`,
a Mixamo FBX, an input video, and (optional) ffmpeg. If a run fails on a
missing `cython_bbox` module after all, ask the user before installing the
Build Tools (system change).

Files the **user** must download (gated sites, their own accounts):

| File | Put it at | From |
| --- | --- | --- |
| `SMPLX_NEUTRAL.npz` | `tools/Motion2MixamoRig/assets/body_models/smplx/` | https://smpl-x.is.tue.mpg.de (register) |
| The character's Mixamo FBX | `tools/Motion2MixamoRig/assets/mixamo/` | step C, or mixamo.com |
| `MANO_RIGHT.pkl` (only for fingers) | `tools/Motion2MixamoRig/assets/body_models/mano/` | https://mano.is.tue.mpg.de |

The first run downloads ~5 GB of GVHMR weights into `weights/` (another
~2.7 GB for `--detect-hands`). On a CPU a 30 s clip takes ~8–15 min the first
time, ~3–5 min later; our 5–8 s clips are faster.

### Run

```bash
cd tools/Motion2MixamoRig
.venv/Scripts/m2mr doctor
.venv/Scripts/m2mr run --video "<card>/visuals/girl_pink/girl_pink-skill_1.mp4" --rig assets/mixamo/girl_pink.fbx
# same motion on another character without extracting again:
.venv/Scripts/m2mr run --skeleton outputs/<run>/skeleton_motion.npz --rig assets/mixamo/other.fbx
# self-intersection check with a visual report
.venv/Scripts/m2mr diagnose outputs/<run> --visualize
```

What this PC needs (first real run, 2026-10-29, 8 s dance clip → Vampire
Girl, see `outputs/20261029_215739_anime-girl-dance/`):

- **One thread only.** With default threading the HMR2 image-feature step
  crashes the process (exit 139, Windows access violation in native threads).
  Always run with
  `export OMP_NUM_THREADS=1 MKL_NUM_THREADS=1` (and the caches on D:,
  `HF_HOME`, `TORCH_HOME`, `XDG_CACHE_HOME`, `TMP` under `tools/`). Extraction
  of 239 frames then took ~25 min (tracking ~5 min, features ~9 min).
- **A Blender-exported "Mixamo" FBX with old clips in it fails** with
  `rest FK mismatch … bind-rotation composition is wrong`. Export a rest-pose
  copy first: open the `.blend`, clear the actions, `pose_position = 'REST'`,
  FBX export with `bake_anim=False`, `add_leaf_bones=False`,
  `apply_scale_options='FBX_SCALE_ALL'`, `armature_nodetype='NULL'`
  (`assets/mixamo-alt/vampire-girl-rest.fbx` was made this way).
- `motion2mixamorig/mixamo/ybot_retarget.py` is patched locally: the "rig
  FRONT disagrees" check used 1e-6° and failed on float noise (7e-6°); it now
  allows 1e-3°. Re-apply after updating the clone.
- When the extraction is done but the rig fails, rerun only the retarget with
  `--skeleton outputs/<run>/skeleton_motion.npz` (~3 min).
- The video must keep the whole body in frame: in the test clip the camera
  zooms to the legs (about 5–6 s) and the upper body is guessed there.

Output in `outputs/<time>_<clip>/`: `mixamo_character.glb` (skinned, animated),
`skeleton_motion.npz` (reuse with `--skeleton`), `diagnostics.json`, previews
in `videos/` (`compare.mp4` = video / rig / human / character). Feet are
pinned by default (`--no-foot-lock` turns it off). ffmpeg is recommended
(without it the preview videos do not play in a browser).

Licences: the code is Apache-2.0, but SMPL-X is non-commercial by default and
GVHMR is research-only. Treat the raw clips as non-commercial; a game that
earns money needs the motion re-keyed or another source. Tell the user.

## E. Check and fix in Blender (Claude)

**Look at every clip and fix what is not right before it goes to Roblox** (the
user's rule since 2026-10-30; it replaces "deliver the raw clip only"). Keep
the raw action untouched, fix in a copy, always comparing with the reference
video side by side (`compare.mp4`). Watch it from the front and the side at
game speed, list the flaws, fix them, watch again:

1. **Import** `mixamo_character.glb`, set the scene FPS from `run.json`, the
   timeline to frames 0 … n − 1. Hide the bone display spheres. Rename the
   action `<asset>_<clip>_raw`; duplicate it to `<asset>_<clip>` and edit the copy.
2. **Feet:** plant feet that should stand still (leg IK to the floor contact,
   no stretching), remove foot sliding and floor penetration.
3. **Noise and spikes:** in the Graph Editor, find jumps (one-frame spikes,
   flipped rotations) and repair them; smooth jitter on the spine, neck and
   arms (Smooth Keys / Decimate), keep the sharp accents of the action.
4. **Drift:** in-place clips must not travel; move root travel to the root
   bone only when the game uses root motion.
5. **Loops:** idle/walk/run must match first and last pose; remove the drift at
   the seam.
6. **Action shape:** a skill reads as anticipation → action → hold →
   recovery. Strengthen the anticipation, put the strongest pose on the event
   frame from the clip list, and make sure the recovery returns to the idle
   pose so clips blend.
7. **What the video could not give:** fingers (fists, open palms), head look,
   breathing, weight shift, follow-through on hair, cloth and tail (bake spring
   motion into those bones so it plays in any engine).
8. **Penetration:** `m2mr diagnose` lists hand-in-body and similar contacts;
   fix the worst frames.
9. **Check:** play it from the front and the side at game speed; watch it on
   the in-game camera distance; the clip must read in silhouette.
10. **Export:** FBX of the rig with the clip(s) (one action per clip, named
    after the clip list), bake animation, no extra keys on unused bones, to
    `assets/<game>/<asset>/<asset>.fbx` (asset-pipeline step 5.3). Send it to
    the Roblox Studio place that is open (asset-pipeline step 5.4): import the
    clips through the Animation Editor onto the inserted rig, publish, log the
    animation IDs, set the event markers named in the clip list.

Log every clip (raw run folder, flaws found, fixes made, export file, Roblox
ID) in the execution log.
