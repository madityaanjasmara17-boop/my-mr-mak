---
name: blender-flow-vids-director
description: 'Direct a long video scene from Blender 3D blocking to Google Vids: a bpy blocking scene (flat-matte room, colour-coded character blocks BLACK main / WHITE second / YELLOW NPC or key object, camera on its own Bezier rail looking at an Empty on a separate rail) rendered to mr_mak/temp_disposable, reference photos in Google Flow (environment master from the Blender frame 1, 3-panel character sheet on #808080) skipped when the vault already has them, a verbatim Master Environment & Lighting Lock with last-frame chaining across segments of up to 10 s, the camera changing in under 15 s, the per-segment Google Vids Omni prompt format (1080p, Lanskap, duration set to the need, the clip''s own sound kept and joined into one film), the final voice cast (clean the joined film''s voices on Cleanvoice at app.cleanvoice.ai/beta, separating music first only when it must be kept, one track per character with 3 s between cuts, Seed-VC each character with a line to its sample in the Colab notebook, put every line back at its original time, Workspace cast tab with photo and playable sample), and the asset-lifecycle cleanup (keepers to mr_mak/assets_vault, disposables deleted). Also the story brief (Where/Opening/Beats/Time of day/Feeling) and Flow storyboard before blocking, shot mode (one continuous world, one camera per shot cut by timeline markers, timed shot-list prompts), the visibility check (what the camera cannot see the AI cannot see), look-alikes differing in shape, music in the blocking, and fixing only the wrong part. Use for "blocking Blender ke Google Vids", "grey box / clay render jadi video AI", "video referensi untuk AI video", "previs", "storyboard ke Blender", "banyak shot / adegan", "kamera AI salah arah", "video panjang konsisten", "frame chaining", "prompt Google Vids per segmen", "perbaiki satu bagian video AI", "bersihkan workspace mr mak", or any multi-shot or multi-segment AI video built from a Blender layout.'
card-type: animation
---

# Blender → Flow → Vids director

One scene = one **slug** (`warung_malam_s01`). Everything lives under the
production root `mr_mak/` in the workspace (change it with `--root` or
`MRMAK_DIRECTOR_ROOT`):

```
mr_mak/
  temp_disposable/<scene>/      layout_temp_*, blocking_chunk_*, chain_frame_*, reroll_*   (deleted in Stage 6)
  productions/<scene>/          plan.json, blocking_timeline.json, flow_brief.md, vids_prompts.md
    characters/  environments/  blender_masters/  final_renders/  segments/  voice/
  assets_vault/                 characters/ environments/ blender_masters/ final_renders/ voices/  (permanent)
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
[plan.example.json](scripts/plan.example.json) for one moving camera,
[plan.shots.example.json](scripts/plan.shots.example.json) for a cut sequence):
room, props, `look`, characters with `role` and keyframes, then either one
`camera` with `segments`, or `shots`.

**When this pipeline pays off** (and when to skip it): use it when timing, many
moving parts or one exact camera path matter (a chase, a dance, a fight, a
multi-shot reveal). One simple camera move on one subject: skip the blocking
and just prompt Vids. Learned from a published workflow, see
[references/lessons-blocking-to-ai-video.md](references/lessons-blocking-to-ai-video.md).

## Stage 0 — story brief and storyboard (before any Blender)

1. Write the scene as a story, five lines, into `productions/<slug>/brief.md`:
   **Where** (place + light sources), **Opening** (first image), **Beats** (what
   happens, in order), **Time of day** (and surface: wet asphalt, dust), **Feeling**
   (the emotion at the start and at the end). Add the **hero shot** in one line:
   the one image the scene exists for.
2. Storyboard it in Google Flow in the user's AdFree Browser
   ([adfree-live](../adfree-live/SKILL.md)): one black-and-white pencil-sketch
   frame per key beat (about 6 for a 30 s scene), 16:9, each with a short title
   ("FRAME 04 — drifting up the ramps") and arrows for camera and subject motion.
   Check each frame against its beat; keep them in `productions/<slug>/storyboard/`.
3. Turn the boards into the shot list in the plan: one `shots` entry per cut,
   each with `seconds` (or `start`/`end` frames), `camera_move`, `action`,
   `must_see` (ids of what the shot is about), and the camera `path`,
   `target_path`, `lens`. 24 fps. Name every object. **The camera changes in
   under 15 s** (the user's rule, so the film never drags): no shot holds one
   camera for 15 s or more — split a long beat into two shots with another size
   or angle. A single-camera plan of 15 s or more gets a warning too; use
   `shots` for it. Length per shot is whatever the beat needs below that.
4. **Sound during generation is the Google Vids original.** The characters speak
   their lines inside each Vids clip and that sound stays through every take and
   the join: no voice re-made in MiniMax while generating, no per-take voice
   swap. After the join, the final stage cleans the film audio on Cleanvoice
   (app.cleanvoice.ai/beta), separating music first only when it must be kept,
   and converts every kept character to its voice sample with Seed-VC in the
   Colab notebook
   ([film-voice-cast](../film-voice-cast/SKILL.md)), which is the only place a
   voice is replaced. Music or sound effects from the
   ElevenLabs API ([elevenlabs-api](../elevenlabs-api/SKILL.md)) only when the
   user asks for them; then generate the track now at the scene's length, put its
   path in `plan.music.path`, and the cuts land on its beats.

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
- **Segments**: `seconds` per segment, as long as the action needs, **up to
  10 s** (the Google Vids Omni Edit maximum — it will only take a 10-second
  segment of an uploaded clip; a warning above it). Segment k+1 starts
  on the frame segment k ends, the chain frame.
- **Renders** (Workbench = the viewport/OpenGL look: flat light so every colour
  stays exact, cavity lines for edges, a dark blue-grey sky, and backface
  culling so a wall between an outside camera and the room drops away like a
  dollhouse) into `temp_disposable/<slug>/`: `layout_temp_<slug>.png` (frame 1) and
  `blocking_chunk_<slug>_segNN.mp4` per segment. The chunk pass renders at 40 %
  and ~12 fps, and it **skips frames** (`frame_step`) instead of lowering fps over
  the same range: lowering fps alone stretches an 8 s segment into 16 s of slow
  motion, and Vids then reads a reference that plays at half speed. Check every
  chunk's `mvhd` duration against its segment (`scratch/mp4-duration.mjs`).
- **Also writes** `blocking_timeline.json` (camera and each character at every
  segment's first and last frame, with frame position, distance, facing) and the
  reusable room master `blender_masters/<room>_layout_master.blend` + `.py`
  (rebuilds the room alone).

**Shot mode** (`shots` in the plan): one continuous world, one camera per shot
(`CAM_NN_<id>`, each on its own rail and aim rail) bound to a timeline marker at
the shot's first frame, so the render cuts like an edit. Without `segments` in
the plan, segments are made from whole shots, up to 10 s each, cutting only on
shot boundaries (`opens_on_cut`: no chain frame needed). A shot of 15 s or more
is reported in `warnings`: cut it to a new camera. Extra outputs:
`shot_still_<slug>_NN.png` (middle frame of every shot), `blocking_full_<slug>.mp4`
(the whole cut, with the music), and in the timeline `shots` (each shot sampled
at first / middle / last frame) and `visibility_problems`.

Actors: `"body": "car"` makes a vehicle block (body, cabin, wheels, red rear
mark). **Two look-alike actors must differ in shape, not only colour** — the
video model swaps look-alikes mid-scene: give one `"mark": "stripe"` +
`"back": "trunk"` and the other `"mark": "dots"` + `"back": "sloped"`.

Check it before going on (each is a reason the AI copies a mistake):

1. `visibility_problems` is empty. Anything in frame but hidden behind geometry,
   or a `must_see` id that is not visible, is a fix in the blocking: **what the
   camera cannot see, the video model cannot see.** Move the actor in front, raise
   or move the camera.
2. Look at every `shot_still_*` and play `blocking_full_*`: human actions at
   real speed (getting into a car takes 2-3 s, not 0.5 s), camera moves eased
   (a hard jump between keys reads as a zoom blur, and Vids copies it), the key
   small object (a bottle cap, a key, a ring) big, bright red and close to the
   camera in the frame where it matters, poses right (a wrong elbow comes back as
   a wrong elbow).
3. Few extras: every background figure takes attention from the main characters.
4. Revise with frame numbers ("from frame 505 the hero car must be in front of
   the rival, clearly visible"), rerun, check again. Precise geometry gives rigid
   adherence; simpler, less defined blocks give Vids more freedom — choose per shot.

5. Camera faults show between keys: the check samples the middle frame too and
   reports a subject that leaves the frame mid-shot. A locked camera has the same
   point twice in `path`; the script places it still (Follow Path on a
   zero-length rail used to throw it into the actor). An open-topped place
   (tower, roof, balcony) needs low walls (`size[2]` ≈ 1.1) or every front shot
   faces a wall.

Viewport screenshot of `BLK_<slug>`, frame 1 PNG, and each chunk's motion too.
Fix the plan and run again (it rebuilds the scene).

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

- **Audit the facing before any take**: a character whose close-up camera sits
  behind them turns every reaction shot into the back of a head. Before Stage 4,
  list each shot where a character is framed inside 4.5 m and `dot(facing, toCamera)`
  is below −0.3 — that is a blocked-in-the-round mistake, not a style. The fix is
  usually the **facing**, not the camera: point the character at the person they
  speak to and the existing cameras become clean profiles (in this film 15
  back-to-camera close-ups became profiles by changing one facing value). Only
  move a camera when it is still behind the subject afterwards, and keep the
  180° line: a shot/reverse-shot pair puts each camera on the other player's side.
  Helper: `scratch/audit-facing.mjs <scene…>` prints the offenders per scene.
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

- **[Vids Settings]** the settings to pick in the Vids video panel before every
  take: **Model video `Omni`**, **Resolusi `1080p`**, **Rasio aspek `Lanskap`**,
  and on the Edit tab the **10-second segment** — Vids makes you mark a 10 s
  window of the uploaded clip, so a segment is never longer than 10 s.
- **[Input Assets]** start frame (environment photo or the previous chain frame),
  the character sheets, every prop sheet the segment's action names (a prop left
  out is a prop Vids invents: the hourglass was missing from the pedestal until
  its sheet was attached), the blocking video
  `blocking_chunk_<slug>_segNN.mp4`.
- **[Master Environment Lock]** the verbatim lock.
- **[Character Mapping]** BLACK/WHITE/YELLOW block → name → sheet file.
- **[Costume Lock]** one verbatim sentence naming the costume and, explicitly,
  what must **never** appear. A sheet alone is not enough: a take added a
  wide-brimmed witch hat that the approved design does not have, because the
  prompt described a hooded coat and nothing denied a hat.
- **[Camera & Action Prompt]** the plan's camera move and action, timed to the
  segment, with the camera height, angle, aim, lens and every character's frame
  position at the start and the end (from `blocking_timeline.json`).
- **[End-Frame Hook]** camera and subjects in the last frame, held still, so the
  next segment joins seamlessly.

In shot mode the Camera & Action block is a timed shot list, one line per shot
with times inside the clip — `Shot 03 — (1.5–3.0 s) <camera move>; <camera
place>. <action>. Start: … End: …` — and "hard cuts exactly at these times,
following the blocking video cut for cut". Keep the prompt tight: doubling a
prompt's length made results worse in the source workflow; add a sentence only
for something the blocking cannot show (a material, an emotion, a sound).

**An insert never says "out of frame"**: a hands / boots / hem close-up frames a
body part, and the root-based frame test calls the character absent, so the
prompt used to deny the very person whose hands fill the shot — and no sheet was
attached, so Vids invented the hands. Write instead "Only that body part of
<name> is in frame — no face, no full body", and attach that character's sheet.

**Fix a part, not the film**: when one shot is wrong, regenerate only the
segment that holds it. Prompt problem → change the prompt. Structural problem
(position, timing, pose, a new idea for a character) → change the blocking with
frame numbers (with a quick Flow sketch of the new beat when it is a new idea),
rerun Stage 1 and regenerate only that segment. The shot table gives the exact
frames, so no scene-cut detection is needed.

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

Vids "Edit video" (Omni) route, checked 2026-11-17: open
`docs.google.com/videos/create` → **Edit video** (or **Buat klip video AI** on an
open project) → tab **Edit**; open the settings chip (`Omni · 1080p · Lanskap`)
and set **Model video Omni, Resolusi 1080p, Rasio aspek Lanskap** — the chip
falls back to 720p after every reload, so check it before every take. The blocking clip goes to the
hidden `input[type=file][accept^="video"]`.

**A Vids Edit take is a 10-second segment, always.** The picker says *"Pilih
segmen 10 detik untuk diedit"*: an uploaded clip longer than 10 s is cut to a
10 s window, and the generated take comes back 10 s even when the segment asked
for 8. So (1) blocking segments are packed to 10 s or less, (2) a take is trimmed
to its segment's own length when the film is joined, and (3) the chain frame for
the next segment is read at the segment's end (`chain_frame.py` with
`AT_SECONDS`), never at the clip's end.

Materials go in by **dropping** them on `Tambahkan avatar atau bahan`
(`adfree_upload` with that ref — its Upload menu opens a Drive Picker the tools
cannot type into, and a .webp is refused **silently**: the drop reports success
and no chip ever appears, so convert every picture to a PNG copy first:
`node scratch/convert-vids-png.mjs` writes `visuals/vids_png/*.png` for the
environment masters, props and character sheets). The start frame is a material
too: environment master on the first segment, the previous chain frame after
that. **A chip appears only when Vids has processed the image, about 10 s
later**, and the drop button's ref changes after every drop, so take a fresh
snapshot and wait for the chip count to rise before the next one; the chip
arrives at the start of the prompt, so type the prompt after it. Count the chips
before pressing Buat: a take with a missing material keeps the layout but invents
the character.

**The Edit composer holds three references, and the drop target disappears
once the third chip lands** — a fourth drop reports `no sheet drop target`. So
attach the start frame, then only the characters who are actually in frame
(every `out of frame` character can lose their chip), then a prop the shot is
about. When a segment needs four, give up the prop and say so in the log rather
than spending the take on a missing character.

**A panel that has made a take shows the result, not the composer**
(`Sisipkan / Perpanjang / Edit / Buat ulang`), and closing and reopening it brings
the same result back. The only reset that returns the empty composer is a page
reload, then opening the clip panel again. The take's clip is saved in the
project, so the project's timeline accumulates takes unless they are deleted
after each one.

**Getting the mp4 out**: after a take, click **Sisipkan** — only then does the
clip get a real `<video src="https://contribution-rt.usercontent.google.com/...">`.
That URL refuses a cross-origin fetch (`adfree_save` fails with *Failed to
fetch*), but a `fetch` from the Vids page itself returns the mp4, so read the
bytes in the page and carry them out in base64 slices
(`scratch/grab-vids-clip.mjs`). File → Download → Video MP4 is the slower
alternative and does not always land in Downloads.

**A take that fails in seconds is not the prompt** — read the panel's own words.
Vids states *"Anda telah mencapai batas untuk membuat video di Vids."* when the
account's video-creation limit is used up: the panel then shows only `Coba lagi`
and `Hapus`, the chips and prompt survive, and every new segment fails the same
way in under a minute. That is a blocker, not a bad block: stop the queue and say
`BLOCKED:` with that sentence, and never spend the wait re-uploading chips or
rewriting prompts. Distinguish it from a genuine server fault, which arrives
after minutes of generating and leaves `Coba lagi` with no quota sentence
(`node scratch/vids-why.mjs <tab>` prints the panel's own words;
`node scratch/resume-take.mjs <out.mp4>` retries a failed take in place).
Poll the panel with a few booleans (`scratch/panel-state.mjs`) rather than a full
snapshot every five seconds: the heavy snapshot on a 10-minute take is what upsets
the browser renderer and loses the tab.

Omni sometimes **burns its own subtitles** for a spoken line and adds a
paper-edge frame: look at the frame at the line, and crop it away in the edit (a
120 % crop shifted up removes both) or pick the other take — but check the
hairpin/side of every accessory first, a cleaner take can flip it.

**One segment at a time by hand does not scale to a 21-minute cut**: a scene
runner does the loop in one background process — `node scratch/vids-run.mjs
<scene> [fromSeg] [toSeg]` — take → chain frame at the segment's own end → next
segment, stopping at the first blockage so a bad frame is never chained forward.
A take already newer than its blocking chunk is skipped, so the same command
resumes. `vids-take.mjs <scene> <seg> --reroll` generates again without touching
the accepted clip and keeps the rejected one as `reroll_<slug>_segNN_<n>.mp4`.
A `.jpg` material is accepted as-is; only `.webp` is refused.

**Check every take before the next segment** (the user's rule): a contact sheet
of the take over its blocking chunk, plus the first and last frame large. Reject
a take for: a camera move that differs from the blocking, a border/vignette, a
prop that jumps (cup in hand ↔ table), a hand that undoes the previous
segment's action, a railing or wall that vanishes, an invented effect (glowing
halo ring), a changed costume. Write the continuity of every prop at each
segment end into the next prompt.

**Watermark**: Vids puts a translucent ✦ in the bottom-right corner. Remove it
from every accepted segment by reversing the alpha blend (no blur):
`node .agents/skills/blender-flow-vids-director/scripts/remove_vids_watermark.mjs learn --out <mask.json> <all takes>.mp4`
once, then `clean --mask <mask.json> --in <seg>.mp4 --out <seg>_clean.mp4`.
A rejected take is saved as `temp_disposable/<slug>/reroll_<slug>_segNN_<n>.mp4`
and the segment is generated again with the same block. Check each accepted
segment against the lock and the end-frame hook before chaining.

**Sound**: keep each take's own Vids sound (the spoken lines, breaths,
ambience) exactly as generated. Do not re-make voices in MiniMax, do not swap or
regenerate audio at this stage; the joined film goes to
[film-voice-cast](../film-voice-cast/SKILL.md) next, where the audio is cleaned
on Cleanvoice and every kept character is converted to its own sample with
Seed-VC in the Colab notebook and put back at the same times. Write every
spoken line into the prompt as an on-screen line (who speaks, the words, the
delivery) and give each character the same short voice description in every
segment so Vids keeps the voice close; a take whose voice clearly changes,
mumbles or cuts a line is rejected like a visual fault.

When every segment is accepted, join them **with their audio** into one film,
`productions/<slug>/final_renders/<slug>_final.mp4`, one continuous duration:
[vse_edit.py](../blender-video-editing/scripts/vse_edit.py) in Blender
(`clips` = the cleaned segments in order, `fps` = the plan's fps, `crossfade=0`;
the shared chain frames meet exactly; it brings each movie's sound strip with
it). A segment whose Vids duration is longer than its blocking (whole seconds)
is cut to its blocking length in the same call with `durations` (seconds per
clip, `0` = whole clip; the sound is cut with it). Watch and listen to the result: no gap,
no doubled frame, no sound jump at a join, total length = the sum of the
segments.

## Stage 5 — voice cast (the last stage, after the join)

The joined film, not the separate segments, is the input: the picture is already
final and nothing is re-cut from here.

```bash
node .agents/skills/film-voice-cast/scripts/voicecast.mjs prep --scene <slug> \
  --film <joined final>.mp4 [--sample <id>=<file>]...
# clean: Cleanvoice (app.cleanvoice.ai/beta); separate music first only if it must stay:
# film_audio.wav → stems/vocals_clean.wav (+ background.wav)
node .agents/skills/film-voice-cast/scripts/voicecast.mjs split --scene <slug>
# Seed-VC Colab notebook (tools/colab/ai-voice-changer), every character with a
# line: Source = tracks/<id>_track.wav, Reference = samples/<id>.wav,
# Diffusion Steps 50, Length Adjust 1.0 → converted/<id>_track_vc.wav
node .agents/skills/film-voice-cast/scripts/voicecast.mjs assemble --scene <slug> --film <joined final>.mp4
node .agents/skills/film-voice-cast/scripts/voicecast.mjs cast --scene <slug> \
  --card workspace/<card folder> --film <joined final>.mp4
```

[film-voice-cast](../film-voice-cast/SKILL.md) has the exact Cleanvoice steps,
the Seed-VC Colab controls, the sample order (the user's sample,
else the vault, else the character's first line in this film), the 3 s gap
between different cuts and every check. The new film
is `final_renders/<name>_voiced.mp4` (copy the accepted one into the card's
`final/`); the card gets the `Cast & voices` tab with photo, name, description,
personality and a playable sample, ordered main → supporting → recurring NPC,
with one-scene NPCs left out. Do not join after this stage and do not skip it on
a finished film.

## Stage 6 — workspace cleanup (after every finished production)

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
