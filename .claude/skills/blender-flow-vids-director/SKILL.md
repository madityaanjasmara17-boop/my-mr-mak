---
name: blender-flow-vids-director
description: 'Direct a long video scene from Blender 3D blocking to Google Vids: a bpy blocking scene (flat-matte room, colour-coded character blocks BLACK main / WHITE second / YELLOW NPC or key object, camera on its own Bezier rail looking at an Empty on a separate rail) rendered to mr_mak/temp_disposable, reference photos in Google Flow (environment master from the Blender frame 1, 3-panel character sheet on #808080) skipped when the vault already has them, a verbatim Master Environment & Lighting Lock with last-frame chaining across 5-8 s segments, the per-segment Google Vids prompt format, and the asset-lifecycle cleanup (keepers to mr_mak/assets_vault, disposables deleted). Use for "blocking Blender ke Google Vids", "video panjang konsisten", "frame chaining", "prompt Google Vids per segmen", "bersihkan workspace mr mak", or any multi-segment AI video built from a Blender layout.'
---

# Blender → Flow → Vids director

One scene = one **slug** (`warung_malam_s01`). Everything lives under the
production root `mr_mak/` in the workspace (change it with `--root` or
`MRMAK_DIRECTOR_ROOT`):

```
mr_mak/
  temp_disposable/<scene>/      layout_temp_*, blocking_chunk_*, chain_frame_*, reroll_*   (deleted in Stage 5)
  productions/<scene>/          plan.json, blocking_timeline.json, flow_brief.md, vids_prompts.md
    characters/  environments/  blender_masters/  final_renders/  segments/
  assets_vault/                 characters/ environments/ blender_masters/ final_renders/  (permanent)
```

Scripts are in `scripts/` next to this file: `director.mjs` (Node, any agent),
`blocking_scene.py` and `chain_frame.py` (bpy, run in the Blender the user has
open through the Blender MCP `execute_blender_code`, never `blender -b`; no
answer → `BLOCKED: open Blender and connect the MCP add-on`). The repository's
mandatory workflow still applies: inside a project, the scene is an item of its
execution plan and every finished stage goes into the execution log.

```bash
node .agents/skills/blender-flow-vids-director/scripts/director.mjs init --scene <slug>
```

Then fill `productions/<slug>/plan.json` (template:
[plan.example.json](scripts/plan.example.json)): room, props, `look`, characters
with `role` and keyframes, camera rails, and the segments with their camera move
and action.

## Stage 1 — 3D blocking and camera (Blender)

Run `blocking_scene.py` with the plan (the call is in the script's header). It
builds a **new scene `BLK_<slug>`** and never touches the user's scenes:

- **Room**: box or cylinder with an open top (`"ceiling": true` closes it), props
  as boxes/cylinders, all flat matte (roughness 1, no specular). Walls and props
  stay in muted greys/browns so they never look like a character colour.
- **Characters**: one block each (body plus a nose that shows where it faces;
  `facing` 0 = toward Blender's front view, −Y). Colour code: **BLACK = main
  character, WHITE = second character, YELLOW = NPC or important object** (a prop
  with `"important": true` turns yellow). One main and one second at most, so each
  colour maps to exactly one sheet.
- **Camera rig**: `CAM_Blocking` rides the Bezier `CAM_Rail` (Follow Path, keyed
  `offset_factor`), and looks through Track To at the Empty `CAM_Target`, which
  rides its own Bezier `CAM_TargetRail`. Edit the path and the aim separately by
  moving curve points; `rail_keys` / `target_keys` (`[[frame, 0..1], …]`) change
  the timing (ease-in, holds).
- **Segments**: `seconds` per segment, **5–8 s each** (a warning otherwise).
  Segment k+1 starts on the frame segment k ends, the chain frame.
- **Renders** (Workbench = the viewport/OpenGL look: flat light so every colour
  stays exact, cavity lines for edges, a dark blue-grey sky, and backface
  culling so a wall between an outside camera and the room drops away like a
  dollhouse) into `temp_disposable/<slug>/`: `layout_temp_<slug>.png` (frame 1) and
  `blocking_chunk_<slug>_segNN.mp4` per segment.
- **Also writes** `blocking_timeline.json` (camera and each character at every
  segment's first and last frame, with frame position, distance, facing) and the
  reusable room master `blender_masters/<room>_layout_master.blend` + `.py`
  (rebuilds the room alone).

Check it before going on: viewport screenshot of `BLK_<slug>`, frame 1 PNG, and
each chunk's motion. Fix the plan and run again (it rebuilds the scene).

## Stage 2 — reference photos in Google Flow (skipped when they exist)

```bash
node .agents/skills/blender-flow-vids-director/scripts/director.mjs check-assets --scene <slug>
```

It looks in `assets_vault/environments/` (`<room>_env_master.*`) and
`assets_vault/characters/` (`<character id>_character_sheet.*`), and in this
production's own folders, writes every hit into the plan, and prints
`skip_stage2`. `maybe` lists look-alike files under `assets/`: ask the user
whether one of them is the same room or character before making a new one.

- **Everything found → skip Stage 2** and use the old photo and sheets.
- **Something missing →** `director.mjs flow-brief --scene <slug>` writes
  `flow_brief.md`: numbered batch messages (at most 24 items per Flow message),
  only for what is missing:
  - **A. Environment master**: frame 1 attached as the layout reference; locks
    architecture, wall and floor materials, prop places, key light direction,
    grading and the lens; an empty room (the colour blocks mark where people go).
  - **B. Character sheet**: one image, three panels side by side — close-up front,
    full body front, full body back — on neutral grey `#808080`.

  Send it yourself in Flow in the user's own AdFree Browser
  ([adfree-live](../adfree-live/SKILL.md)); another agent only when the user
  tells you to switch it. Check
  every result against its item before Stage 3; the room must match the
  layout reference, the three panels the same person.

## Stage 3 — consistency across segments

- **Master Environment & Lighting Lock**: one English block in
  `plan.environment_lock`. When empty, `flow-brief`/`prompts` build it once from
  `look` and write it into the plan, so it never changes afterwards. It is pasted
  **verbatim** into every segment; `prompts` fails if any copy differs.
- **Frame chaining**: segment 1 starts from the environment master photo
  (new or from the vault). Segment k ≥ 2 starts from the **last frame** of the
  accepted segment k−1, together with segment k's blocking video. After a
  segment is accepted, save it as `productions/<slug>/segments/<slug>_segNN.mp4`
  and run `chain_frame.py` (header shows the call) with
  `OUT_PATH = temp_disposable/<slug>/chain_frame_<slug>_segNN.png`. Never start
  segment k before k−1 is accepted: its last frame is k's first.

## Stage 4 — Google Vids prompts

```bash
node .agents/skills/blender-flow-vids-director/scripts/director.mjs prompts --scene <slug>
```

writes `vids_prompts.md`, one block per segment:

- **[Input Assets]** start frame (environment photo or the previous chain frame),
  the character sheets, the blocking video `blocking_chunk_<slug>_segNN.mp4`.
- **[Master Environment Lock]** the verbatim lock.
- **[Character Mapping]** BLACK/WHITE/YELLOW block → name → sheet file.
- **[Camera & Action Prompt]** the plan's camera move and action, timed to the
  segment, with the camera height, angle, aim, lens and every character's frame
  position at the start and the end (from `blocking_timeline.json`).
- **[End-Frame Hook]** camera and subjects in the last frame, held still, so the
  next segment joins seamlessly.

Generation runs one segment at a time in Google Vids in the user's AdFree Browser
(by Claude itself, like Flow). **Give Vids the Blender blocking itself, not only
text**: in the AI video clip panel pick the **Edit** tab, give
`blocking_chunk_<slug>_segNN.mp4` to its `input[type=file][accept^="video"]` with
`adfree_upload` (the first time Vids shows an upload-rights notice: the user
decides), and write an edit prompt that says to keep the camera, framing,
timing and positions exactly, maps every block (BLACK = main character, YELLOW =
key prop, white curved wall = railing, …) to the real thing, and repeats the
character and environment lock. Animate (image → video) ignores the camera
path, which made the camera drift away from Blender. Change the clip with
`button[aria-label="Hapus video"]` (visible on hover) before the next segment.
Send two takes per segment and keep the better one.

**Check every take before the next segment** (the user's rule): a contact sheet
of the take over its blocking chunk, plus the first and last frame large. Reject
a take for: a camera move that differs from the blocking, a border/vignette, a
prop that jumps (cup in hand ↔ table), a hand that undoes the previous
segment's action, a railing or wall that vanishes, an invented effect (glowing
halo ring), a changed costume. Write the continuity of every prop at each
segment end into the next prompt.

**Watermark**: Vids puts a translucent ✦ in the bottom-right corner. Remove it
from every accepted segment by reversing the alpha blend (no blur):
`node scripts/remove_vids_watermark.mjs learn --out <mask.json> <all takes>.mp4`
once, then `clean --mask <mask.json> --in <seg>.mp4 --out <seg>_clean.mp4`.
A rejected take is saved as `temp_disposable/<slug>/reroll_<slug>_segNN_<n>.mp4`
and the segment is generated again with the same block. Check each accepted
segment against the lock and the end-frame hook before chaining.

When every segment is accepted, join them into
`productions/<slug>/final_renders/<slug>_final.mp4` with
[vse_edit.py](../blender-video-editing/scripts/vse_edit.py) in Blender
(`crossfade=0`; the shared chain frames meet exactly) and watch the result.

## Stage 5 — workspace cleanup (after every finished production)

```bash
node .agents/skills/blender-flow-vids-director/scripts/director.mjs cleanup --scene <slug>
node .agents/skills/blender-flow-vids-director/scripts/director.mjs cleanup --scene <slug> --apply
```

The first line shows the plan, the second does it (without `--scene` it covers
every production under the root):

- **KEEP → `assets_vault/`**: `characters/` (3-panel sheets), `environments/`
  (Flow room masters), `blender_masters/` (`.blend` and `.py` room layouts),
  `final_renders/` (joined final videos). Never overwritten: a different file
  with the same name gets `-2`, an identical copy is only removed from the
  production.
- **DELETE**: `layout_temp_*.png`, `blocking_chunk_*.mp4`, `chain_frame_*.png`,
  `reroll_*.mp4`, Blender backups `*.blend1`, `*.blend2`, … anywhere under the
  root; then empty folders in `temp_disposable/`.
- **LEFT**: anything else (plan, timeline, prompts, accepted segments) stays and
  is listed. Delete only what the lists above name.

A shell without Node: `rm -rf mr_mak/temp_disposable/<slug>` and
`find mr_mak \( -name 'layout_temp_*.png' -o -name 'blocking_chunk_*.mp4' -o -name 'chain_frame_*.png' -o -name 'reroll_*.mp4' -o -name '*.blend[0-9]*' \) -delete`
after moving the keepers by hand.
