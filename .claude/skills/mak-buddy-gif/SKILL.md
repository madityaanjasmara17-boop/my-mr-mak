---
name: mak-buddy-gif
description: 'Make an animation for a Mak Buddy desktop character with Google Vids, never with code: a short clip generated in Google Vids from the character''s own picture on a green screen, turned into a GIF with no background by projects/mak-buddy/tools/make-gif.mjs, checked frame by frame, and registered so the running app plays it once and goes back to idle. Use for "buat animasi karakter", "tambah animasi Mak Buddy", "gif dari google vids", "animasi idle/jalan/nari/ngomong", a brief from Mak Buddy''s "Minta AI membuatkan" button, or any new or fixed animation of a Mak Buddy character.'
---

# Mak Buddy animation from Google Vids

Every animation of a Mak Buddy character is **generated in Google Vids**. Never
draw, tween or script the motion in code, Blender or a canvas: code only removes
the background and registers the result. Motion direction comes from
[mak-buddy-cute-motion](../mak-buddy-cute-motion/SKILL.md): read it before
writing a prompt.

Paths below are relative to the repository. The app is `projects/mak-buddy`.

## 0. What you get

A brief (from the app's **Minta AI membuatkan** button, or the user) names the
character id, the animation name, its **type** and what the user wants. Types:

| type | plays | starts and ends |
| --- | --- | --- |
| `idle` | loops, the base she always returns to | the neutral standing pose |
| `fidget` | once, then idle | the neutral standing pose |
| `dance` | once, then idle | the neutral standing pose |
| `greet`, `pat`, `emote` | once, then idle (`emote` needs `--moods`) | the neutral standing pose |
| `walk` | loops while she moves; she is flipped for the other direction | mid-stride, facing **right** in profile or 3/4 |
| `talk` | loops while she speaks; it pauses on frame 1 between words | the neutral pose, mouth closed on frame 1 |
| `think`, `sleep` | loops | a pose of its own |
| `drag` | loops while lifted | dangling, held from above |
| `fall`, `land` | loop / once | falling / landing in the neutral pose |

A one-shot clip **must end in the same pose it started in**, the neutral pose
of the idle clip, so the jump back to idle is invisible.

## 1. Read the character

```bash
node projects/mak-buddy/bin/buddy.mjs state
```

Open `projects/mak-buddy/characters/<id>/character.json` (name, persona,
existing animations) and look at the reference picture it names. The start
frames for Vids are in `characters/<id>/src/`:

- `<id>-greenscreen-16x9.png`, `<id>-greenscreen-9x16.png`: the character on
  pure green `#00FF00`, full body, centred, feet near the bottom.

If they are missing, make them from the cutout (no AI involved):

```bash
F=projects/mak-buddy/node_modules/ffmpeg-static/ffmpeg.exe
C=projects/mak-buddy/characters/<id>
"$F" -y -f lavfi -i color=c=0x00ff00:s=1280x720:d=1 -i "$C/ref/cutout.png" -filter_complex "[1]scale=-1:600[c];[0][c]overlay=x=(W-w)/2:y=H-h-50" -frames:v 1 "$C/src/<id>-greenscreen-16x9.png"
```

**Green rule:** the character may not contain green. If she does, use a pure
magenta `#FF00FF` screen everywhere instead (start frame and prompt).

## 2. Write the prompts

One prompt per animation, in English, all written before generating. Each one:

```
Animate this exact character. Keep her design identical to the image: same
face, hair, outfit, colours and proportions; anime cel-shaded 2D look.
Background: a flat, pure chroma-key green (#00FF00) screen filling the whole
frame, no floor, no shadow, no gradient, no props, no particles, no text.
Camera: locked, front view, no zoom, no pan, no cut. Her whole body stays inside
the frame the whole time with green space around her; never crop the head,
hands or feet.
Motion (<seconds> s): <the beat-by-beat motion from mak-buddy-cute-motion>.
She starts and ends in the same relaxed standing pose: arms down, hands
loosely in front, feet together, facing the camera.
```

Add the type's own line from the table above (walk: "walking in place to the
right, in profile, the camera follows so she stays centred"; talk: "talking
cheerfully, mouth moving, small hand gestures, no sound needed").

The reference picture is a T-pose; say "arms down, relaxed" in every prompt so
no clip keeps the T-pose.

## 3. Generate in Google Vids

Live in the user's own AdFree Browser ([adfree-live](../adfree-live/SKILL.md),
`mrmak-adfree` tools or `node scripts/adfree.mjs`), never another browser.

1. `adfree_profiles`, then `adfree_open https://docs.google.com/videos/` with a
   `profileId` that has a Google account. A sign-in page means:
   `BLOCKED: sign in to Google in AdFree Browser so Google Vids can be used.` and stop.
2. Home → **Create AI videos** opens a new video with the **AI video clip**
   panel. Pick the **Animate** tab (image → video). Give the start frame to the
   panel's `input[type=file]` with `adfree_upload` (never click an upload button).
3. Settings button (`button[aria-label^="Generation settings"]`): model Omni,
   720p, Landscape; the duration slider runs 3–15 s, one arrow key = 1 s (click
   the slider handle, then `arrowleft`/`arrowright`, then `escape`). Check the
   button's label says the length you want.
4. Paste the prompt into `[aria-label="Add your image, then describe what should
   happen in your video."]` (`adfree_type` with `paste` and `clear`), wait for
   `button[aria-label="Generate"]:not([disabled])`, click it **by selector** (the
   panel moves, so x/y clicks miss), and check it went: the box collapses and one
   more **Cancel** button exists. Then `button[aria-label="Expand"]`, the next
   prompt, Generate. The image stays attached between prompts, and many clips
   generate at once (21 in about 6 minutes, 2026-11-11). Each takes ~35 s.
5. Clips stay in the panel in the order they were sent. When no **Cancel** is
   left, read every `video` element's `currentSrc` and `duration` in that order
   (durations confirm the order) and `adfree_save` each to
   `projects/mak-buddy/characters/<id>/src/<animation id>.mp4`. Unsaved clips are
   discarded when the tab closes.

**Start from the neutral pose, not the T-pose.** Generate the first idle clip
from the green-screen T-pose picture, take a frame where she stands relaxed
(`ffmpeg -ss 2 -i src/idle-a.mp4 -frames:v 1 src/<id>-neutral-16x9.png`) and use
that frame as the start image of every other clip. Every clip then starts in the
same pose, at the same size and place, which is what makes the return to idle
invisible. Cut the first clip's T-pose part with `--start`.

Vids puts a small ✦ watermark in the bottom-right corner; make-gif removes loose
bits like it. If a clip still comes out much wider than her, run it again with
`--speck 0.05`.

Used-up quota, a captcha or a payment page: one `BLOCKED:` line and stop.

## 4. Turn it into a GIF with no background

```bash
node projects/mak-buddy/tools/make-gif.mjs projects/mak-buddy/characters/<id>/src/<anim>.mp4 \
  --character <id> --id <anim> --label "<Name>" --type <type> [--moods senang] [--start 0.3 --end 4.6] [--replace]
```

It keys out the green (also between hair strands), removes the watermark,
crops, writes `anim/<anim>.gif`, measures her from the first frame (the shared
neutral pose) so every clip has the same size, ground line and centre, writes the contact sheet `src/<anim>-sheet.png`, and registers the
animation in `character.json`. The running app picks it up by itself.

Clips are 24 fps by default (the Vids frame rate); the app decodes one frame
ahead and cross-fades between clips, and an idle-time action waits for the idle
loop to come back to its first frame before it starts. Keep every command that
made a character's GIFs in `characters/<id>/src/rebuild-gifs.sh`, so they can
all be rebuilt when the tool changes.

Options that fix common problems: `--loop-find 0.7` cuts a cycle (walking)
where it looks most like its first frame; `--start/--end` cut off a slow start or a
pose that drifts at the end (a walk clip that turns before walking: keep only
the walking part; a camera that zooms in late: cut before it);
`--char-height 594` when the trimmed clip no longer starts standing (sleep: her
standing height in source pixels, from the idle clip); `--boomerang` makes a seamless loop out of an idle
clip that does not end where it began; `--tolerance 45` for a darker or noisy
green; `--format webp` for soft hair edges (animated WebP instead of GIF).

## 5. Check before calling it done

Open the contact sheet image and look at it, every time:

- No green left anywhere (edges, between hair strands, under the arms).
- Same character as the reference: face, hair colours, ribbons, outfit. A clip
  that changed her design is regenerated, not kept.
- Whole body in every frame; the tool prints a `warning` when she touches the
  edge.
- First and last frame match the neutral pose (one-shot types).
- Size about 200–900 KB. Bigger: `--height 360` or `--fps 10`.

Then play it on the desktop and let her say it is ready:

```bash
node projects/mak-buddy/bin/buddy.mjs anim <anim>
node projects/mak-buddy/bin/buddy.mjs say "Animasi barunya sudah jadi, lihat deh!" --mood senang
```

A failed check: fix the prompt and generate again (keep the rejected mp4 as
`src/<anim>-reject-<n>.mp4`), never patch the motion in code.

## A first set for a new character

`idle` (2), `fidget` (3–4: stretch, hair twirl, yawn, peek, giggle), `dance` (1–2),
`walk`, `talk`, `think`, `greet`, `pat`, one `emote` per mood that matters
(`senang`, `ngambek`, `marah`, `sedih`, `malu`, `kaget`), `drag`, `land`, `sleep`.
Until a type has a clip, the app shows her still picture for it.
