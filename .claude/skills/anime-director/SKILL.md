---
name: anime-director
description: 'Direct an anime film or scene the way Japanese anime directors (kantoku / enshutsu) do, not Western film: theme and emotion per scene, jo-ha-kyu pacing, an e-konte (cut list) with shot size, angle, view, camera move, lens, Japanese dialogue, sound and time in seconds+frames, anime dialogue staging (180° line, over-the-shoulder, reaction cuts, off-screen lines, ma pauses), anime signature devices (pillow shots, holds, inserts of hands and feet, impact frames, postcard stills, match cuts) and a directing check. konte.mjs checks the konte, writes a readable storyboard and one blender-flow-vids-director plan per cut with the camera placed from the shot words. Use for "sutradara anime", "ganti sudut kamera", "atur percakapan", "storyboard / e-konte", "shot list anime", "bikin film anime", "sutradara episode", an OP/ED cut list, or before any anime video in Google Vids. A series (more than one episode, "buat anime", "lanjutkan anime") starts with anime-series-adaptation, not here.'
card-type: animation
---

# Anime director

Starting a **series** (more than one episode), or "buat anime" / "lanjutkan
anime"? Stop here and run
[anime-series-adaptation](../anime-series-adaptation/SKILL.md) first: the novel
arc is written before any cut list, one arc is 1-6 episodes of exactly 21:00,
"buat/lanjutkan anime" always makes 6 episodes, and once episode 6 exists the
opening, the ending and both songs are made. This skill then directs each
episode or each 90 s OP/ED cut list.

You are the *kantoku*: you decide what each cut makes the audience **feel**, then
how the camera shows it. Anime grammar, not Hollywood coverage: fewer, designed
cuts; feeling carried by the listener, hands, feet, sky and silence; motion spent
only where it matters. Dialogue is **Japanese**, spoken by the characters inside
the Google Vids clip itself and kept through every take and the join (no MiniMax
while generating, no per-take voice swap). After the join, the final stage
cleans the film's voices on Cleanvoice and converts every character with a line
to its own sample with Seed-VC in the Colab notebook
([film-voice-cast](../film-voice-cast/SKILL.md)), then puts every
line back at its exact time; that is the only place a voice is replaced. Each
character's `voice` is one short
description ("soft, clear young female voice, speaking Japanese") that goes into
every prompt unchanged so Vids keeps the voice close. The mandatory workflow
still applies: an **animation** card carries characters and roles, novel, manga,
anime, series bible, execution log, execution plan and cast & voices — or, for
one episode, characters, the episode, cast & voices, log and plan — and only
that type's skills are used.

Script: `scripts/konte.mjs` (Node), template `scripts/konte.example.json`.

```bash
node .agents/skills/anime-director/scripts/konte.mjs init  --film <slug>
node .agents/skills/anime-director/scripts/konte.mjs check --film <slug>
node .agents/skills/anime-director/scripts/konte.mjs board --film <slug>
node .agents/skills/anime-director/scripts/konte.mjs plans --film <slug> [--cut C003] [--force]
```

Files live in `mr_mak/productions/<film>/` (`konte.json`, `konte.md`); `plans`
writes `mr_mak/productions/<film>_<cut>/plan.json`, ready for
[blender-flow-vids-director](../blender-flow-vids-director/SKILL.md) Stage 1.

## 1. Intent before shots
- Logline, theme (one phrase), and per scene: **purpose** and **emotion** (from → to).
- Pacing **jo-ha-kyu**: jo = calm set-up (wide, long, quiet), ha = build and break
  (closer, shorter cuts, the turn), kyu = fast climax then release (the key image,
  then a held breath). Short stories: kishōtenketsu (set-up, development, twist, resolution).
- Pick 2–3 director references for the film (`style_refs`), never all at once:
  - **Miyazaki** – *ma*: pauses with life in them (sitting, wind, a sigh).
  - **Satoshi Kon** – editing designed in the storyboard; match cuts that jump place/time.
  - **Naoko Yamada / KyoAni** – camera-like lenses, shallow focus, hands and feet acting.
  - **Hosoda** – wide flat compositions, the same framing repeated to show change.
  - **Shinkai** – light, sky, weather, trains and wires as emotion; pillow shots.
  - **Dezaki** – postcard-memory freeze, split screen, the repeated triple take.
  - **Shinbo / SHAFT** – head tilt, stark graphic framing, dutch angles (sparingly).
  - **Anno** – long uncut static holds against rapid cutting, text cards.

## 2. The e-konte (`konte.json`)
Per cut: `id`, `seconds` (`4` or `"3+12"` = 3 s 12 frames), `beat`, `purpose`,
`size` ECU/CU/MCU/MS/MLS/FS/LS/ELS, `angle` eye/high/low/bird/top/worm, `dutch`,
`view` single/ots/two/profile/front/back/pov/free (+`over`, `pov`, `yaw`),
`subject` (id, ids, or `"room"`), `move` fix/handheld/shake/pan_l/pan_r/tilt_up/
tilt_down/tu/tb/dolly_in/dolly_out/track_l/track_r/follow/crane_up/crane_down/
orbit_l/orbit_r, `lens` (optional), `action`, `acting`, `devices`, `dialogue`
`[{who, ja, en, off, delivery}]`, `sfx`, `music`, `transition`, `bg` (cuts that
share a background reuse one environment photo — *kenyō*), `staging` / `moves_to`
(positions, kept for later cuts), `cross_axis`, `carry` (line runs over a J/L-cut).
Scene: `room`, `axis` `[a, b]`, `side` left/right, `staging`.

## 3. Changing the camera
The camera is placed by the script from the words: distance from size and lens,
height from angle, side from the scene axis. To change a shot, change the words
(size, angle, view, yaw, move) and run `plans --cut <id> --force`; never move the
camera by hand in a way that breaks the side. Rules:
- Open a scene on space (ELS/LS, pillow shot) unless confusion is the point.
- Close for feeling, wide for loneliness or the world; low = power, high = small, alone.
- A move must mean something (push in = realisation, pull back = isolation,
  BG slide = travel). Default is **FIX**: anime cameras rest.
- Cut between sizes that differ by two steps or an angle of 30°+; no jump cuts.

## 4. Dialogue staging (percakapan)
- Keep the camera on one side of the line between the two speakers; cross only on
  screen (orbit/track) or through a front/back cut.
- Build: two-shot → over-the-shoulder → singles as the tension rises; return to
  the two-shot when they reconcile.
- **Cut to the listener.** Put key lines off-screen (`off`) over the listener's face,
  back or hands — it is cheaper for lip sync and stronger emotionally.
- One line, one thought; a line must fit its cut (check computes ~7 morae/s).
- Leave **ma**: a silent cut (≥1.5 s) before or after the key line.
- Feelings without words: `insert` (hands), `feet`, `hold`, wind, light.

## 5. Check, board, plans
`check` fails on broken data and lines that do not fit, and warns on: no
establishing shot, jump cuts, three same sizes in a row, plain axis crossing, no
reaction cut, no ma, a device used 3+ times, missing jo/ha/kyu, all close, flat
rhythm; it prints the average shot length (TV anime ≈ 3–5 s). It also **fails a
cut of 15 s or more**: the camera changes in under 15 s so the film never drags
(split it into two cuts with another size or angle). Fix every FAIL and
answer every WARN (fix it, or keep it on purpose and say why in `purpose`).
`board` writes `konte.md` for review (TIME in seconds+frames, Blender thumbnails
once rendered). `plans` writes one director plan per cut: one segment of the
cut's own length, and in `plan.konte.vids` the Vids settings — **Model video
Omni, 1080p, Lanskap, Durasi video** = the cut rounded up to whole seconds
(up to 15 s); when that is longer than the cut, `plan.konte.trim` says what to
keep in the join.
Then per cut: blender-flow-vids-director Stages 1–4 (one Vids take per cut, no
cuts inside a take, the lines spoken in the take). Keep the Vids sound through
every take. Join all accepted cuts in order **with their audio** into one film
of one continuous duration (`vse_edit.py`, `crossfade=0`, `durations` from each
`trim`), following `transition`. Music/SFX via the ElevenLabs API only when the
user asks for them. **After the join**, run the voice cast
([film-voice-cast](../film-voice-cast/SKILL.md)): the joined film's voices are
cleaned on Cleanvoice, each kept character's lines become one track (3 s between
different cuts), the Seed-VC Colab notebook converts that
track to the character's sample (the user's, else the vault's, else the first
line in this film), and the converted lines go back at their original times.
Then the cast tab with photo,
description, personality and a playable sample goes into the Workspace card.

## 6. Review every take as the director
Does the cut do its `purpose`? Same side of the line as the cut before? Eyelines
meet across the cut? Props and hands continuous? Lips move only on on-screen lines?
No invented halo or effect? Feeling readable with the sound off? The line spoken
in Japanese, whole, in a voice that matches the character's other cuts? Reject
and regenerate before the next cut.
