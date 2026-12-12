---
name: film-voice-cast
description: 'Final stage of a film or animation made from generated clips: join every clip first, then clean the joined film''s voices on Cleanvoice (https://app.cleanvoice.ai/beta), separating music/SFX first on a free separator only when they must be kept (never MiniMax), cut each character''s lines, join that character''s lines into one track with 3 s between different cuts, convert every character with a line to their voice sample with Seed-VC in the Colab notebook, and put the converted lines back at the exact original times. Publishes the cast into the Workspace card as a tab with photo, name, description, personality and a playable voice sample, ordered main → supporting → recurring NPC; a one-scene NPC is left out. Use for "suara karakter film", "samakan suara karakter", "pisahkan suara film", "sampel suara karakter", "Seed-VC", "Cleanvoice", "voice cast", or the last stage of any Vids/anime/Blender film.'
card-type: animation
---

# Film voice cast — the last stage

The film is joined **before** this stage: all accepted clips, with their own sound,
in one continuous video ([blender-flow-vids-director](../blender-flow-vids-director/SKILL.md)
Stage 4, [anime-director](../anime-director/SKILL.md)). This skill then replaces
only the spoken lines: the picture, the cuts, the background music and the sound
effects stay exactly as they are. Cleaning runs on Cleanvoice
(https://app.cleanvoice.ai/beta); when music/SFX must be kept, separate them
first on a free separator and clean only the vocals. The voice change runs in
the Seed-VC Colab notebook. After it, the cleanup stage may run.

Everything runs under `mr_mak/productions/<scene>/voice/`:

```
voice/
  script.json              lines with their cut windows, from konte.json
  film_audio.wav           the joined film's own audio
  stems/
    vocals.wav             voices + any bleed (only when music must be kept)
    background.wav         music, SFX, ambience (kept unchanged)
    vocals_clean.wav       Cleanvoice output, voice only ← split reads this
  samples_user/            what the user gave, <id>.wav or <id>_clean.wav
  samples/                 the anchor actually used, <id>.wav (≤25 s)
  lines/<id>/<line>.wav    every cut line, one file
  tracks/<id>_track.wav    that character's whole part, 3 s between cuts
  converted/<id>_track_vc.wav   Seed-VC Full Output, same length as its track
  samples_final/<id>.wav   the converted voice as heard in the film (card sample)
  converted_lines/<id>/…   the converted lines put back
  film_audio_voiced.wav    new mix: converted voices + background
  report.md
```

The script is `scripts/voicecast.mjs` (Node, ffmpeg). Run it from the repository
root; `--root` changes the production root (default `mr_mak` or
`MRMAK_DIRECTOR_ROOT`).

```bash
# 1. read the joined film + konte, copy the user's samples
node .agents/skills/film-voice-cast/scripts/voicecast.mjs prep \
  --scene <scene> --film <joined final>.mp4 [--sample <id>=<file>]...

# 2. after Cleanvoice (and a separator first only when music must be kept)
node .agents/skills/film-voice-cast/scripts/voicecast.mjs split --scene <scene> [--keep]

# 3. after Seed-VC for every character
node .agents/skills/film-voice-cast/scripts/voicecast.mjs assemble \
  --scene <scene> --film <joined final>.mp4 [--video <other cut>.mp4]...

# 4. the Workspace card
node .agents/skills/film-voice-cast/scripts/voicecast.mjs cast \
  --scene <scene> --card workspace/<card folder> [--film <joined final>.mp4]

node .agents/skills/film-voice-cast/scripts/voicecast.mjs status --scene <scene>
```

Options: `--gap-cut 3` (seconds between lines of different cuts), `--gap-line 1`
(two lines in the same cut), `--ffmpeg <path>`.

## 1. Prep

`prep` writes `script.json` from `productions/<scene>/konte.json` (every line,
who says it, its cut and its `[start, end]` window), copies the film's audio to
`film_audio.wav`, and copies each `--sample <id>=<file>` to
`samples_user/<id>.wav`. A sample is also accepted by dropping the file at
`samples_user/<id>.wav` (clean) or `<id>_clean.wav` (already separated) before
`prep`; `--sample` is the same thing in one command.

The joined film must be the version with the **original Vids/Flow sound**, before
any manual voice swap. If a previous edit already put another voice in the final,
use the earlier joined version as `--film`; converting twice changes the voice
twice.

If the printed `warnings` says the konte length differs from the film, the line
windows are off. Fix `konte.json` (or the hand-written `script.json`) and run
`prep` again before separating audio.

## 2. Clean the audio — Cleanvoice (https://app.cleanvoice.ai/beta)

Cleaning runs on Cleanvoice in the user's AdFree Browser. It removes hum, hiss,
wind, traffic, music beds, room echo and background voices while keeping the
spoken words; with the content edits off it does not cut or rewrite them. The
result must leave `vocals_clean.wav` in `voice/stems/` (the voice-only file
`split` reads) and `background.wav` (music/SFX to mix back).

1. Open https://app.cleanvoice.ai/beta in AdFree Browser. Guest uploads work
   without an account (audio up to 30 minutes, video up to 10); a new account
   gets 30 free minutes. A sign-in wall, a captcha, used-up free minutes or a
   paid-only download is `BLOCKED:` and a stop.
2. **No music/SFX to keep**: upload `voice/film_audio.wav` directly. Keep
   **Clean Audio** on; leave **Keep Music** off so music is treated as noise.
   Leave filler-word, stutter and silence removal **off**: those cut content and
   break the line timing. Download the result and save it as
   `stems/vocals_clean.wav`. Write a silent `background.wav` of the film's
   length with the bundled ffmpeg:
   `projects\mak-buddy\node_modules\ffmpeg-static\ffmpeg.exe -f lavfi -i anullsrc=r=48000:cl=mono -t <film seconds> voice\stems\background.wav`
3. **Music/SFX must stay**: Cleanvoice does not return the removed music as a
   separate stem. Separate first on a free separator (`https://vocalremover.org`,
   or `https://mvsep.com` in its free queue) into `stems/vocals.wav` and
   `stems/background.wav`; upload only `stems/vocals.wav` to Cleanvoice, and
   save its download as `stems/vocals_clean.wav`. The instrumental stays as
   `background.wav`, unchanged.
4. The cleaned file must keep the film's duration. A shorter or longer file
   means a content edit was on: turn every cut/removal off and run it again.

Play both stems before `split`: the voice stem must hold every line and no
music; the background must hold the music, wind, bells and effects and **no
understandable line**. A line that still has bleed is uploaded to Cleanvoice
again.

## 3. Split into one track per character

```bash
node .agents/skills/film-voice-cast/scripts/voicecast.mjs split --scene <scene>
```

`split` finds speech in `vocals_clean.wav`, assigns every speech region to the
scripted line inside its cut window, cuts `lines/<id>/<line>.wav`, and joins each
character's lines into `tracks/<id>_track.wav`:

- **3 s of silence between lines from different cuts** (`--gap-cut`), so a
  character heard at 0:10 and again at 1:20 becomes one track with one 3 s gap.
- 1 s between two lines in the same cut (`--gap-line`).
- The sample is taken in this order: `samples_user/<id>_clean.wav` →
  `samples_user/<id>.wav` → `mr_mak/assets_vault/voices/<id>/voice_sample.wav`
  (the voice kept from an earlier film) → the character's **first line(s) of this
  film**, at least 3 s, at most 25 s. That last one is the rule: when the user
  gives no sample, the first generated voice becomes the sample.

Listen to **every** `tracks/<id>_track.wav`, whole, before the voice change:

- the right person on every line, no other character, no narrator;
- whole words, no clipped start or end;
- no music, no bell, no wind; a line that still has bleed is sent through the
  denoise pass again;
- the 3 s gaps are silent, not a tail or a reverb.

`lines.json` reports `missing` lines and `unassigned` speech-like sounds outside
every scripted line. Fix a wrong `who`, a wrong cut window or add an extra line
in `lines.json`, then run `split --keep`; it keeps the hand labels and rebuilds
the tracks. Do not continue with a missing line.

## 4. Convert every character with a line — Seed-VC Colab notebook

Run the changer in Google Colab through `colab-mcp`, in the user's own AdFree
Browser and Google account ([colab-ai-setup](../colab-ai-setup/SKILL.md)). The
notebook is `tools/colab/ai-voice-changer/ai-voice-changer.ipynb`. This is the
only voice generator in this stage: no MiniMax, no ElevenLabs voice, no other
TTS, unless the user asks.

For **every character with a line**, including a one-scene NPC: its line is still
part of the film and `assemble` needs its converted track. A one-scene NPC is
left out of the Workspace cast later, but its voice is converted here like every
other. Each character's track is its own `tracks/<id>_track.wav`; never put two
characters in one conversion.

1. Open the notebook in Colab and set **Runtime → Change runtime type → T4 GPU**.
   **Run all**. It clones Seed-VC at the fixed commit and installs its
   dependencies while keeping Colab's torch.
2. Upload every `voice/tracks/<id>_track.wav` and `voice/samples/<id>.wav` at
   once (or one ZIP) when the notebook asks.
3. The notebook runs `inference.py` for each pair:
   - **Source Audio**: the character's whole track, all lines and the 3 s gaps;
   - **Reference Audio**: `samples/<id>.wav` — the user's sample, the vault
     voice, or the first line; the model clips it to 25 s;
   - **Diffusion Steps 50**, **Length Adjust 1.0** (never change it),
     **Inference CFG Rate 0.7**, **F0 off** for speech, FP16 on. F0 is turned
     on only for a character in the notebook's `SINGING` set, with auto F0
     adjust and pitch shift 0.
4. It writes `converted/<id>_track_vc.wav` and `converted.zip`. Download the ZIP
   and put the WAVs in `voice/converted/`; the names matter: `assemble` reads
   `<id>_track_vc.wav`.
5. Listen to every converted track: same words, same timing, the character's
   voice, no new noise.

Do all characters in one session before `assemble`. A source over 30 s is
processed in 30 s chunks with a 5 s overlap; listen to the joins. A reference
clipped at 25 s is normal; a reference under 1 s is not usable, use the vault or
the first line instead. A Colab sign-in, a GPU limit on every rotated account,
AdFree's AI control being off, or a failing cell: reply `BLOCKED:` with what it
says and stop.

## 5. Put the voice back — assemble

```bash
node .agents/skills/film-voice-cast/scripts/voicecast.mjs assemble \
  --scene <scene> --film <joined final>.mp4 [--video <alternate cut>.mp4]...
```

For every character, `assemble` cuts each converted line out of
`converted/<id>_track_vc.wav` at its original `track_start`, scales the offset if
Seed-VC returned a slightly different length, restores the loudness of the
original line, fades 15 ms, and writes it at the original film time over the
denoised voice stem. It then mixes that with `stems/background.wav` and writes:

- `voice/film_audio_voiced.wav` — the new audio;
- `voice/samples_final/<id>.wav` — the converted voice heard in the film, the
  sample the Workspace card plays;
- `final_renders/<name>_voiced.mp4` — the video stream copied, only the audio
  replaced, for the film and every `--video`;
- `voice/report.md` — track length, converted length and ratio per character.

Watch and listen to the whole `*_voiced.mp4`:

- the film length is unchanged and the picture has no re-encode;
- every line starts where it did, lips and line agree, nothing is doubled;
- the voice is the same in every cut, no character speaks with two voices;
- music and effects are at their old level, no hole where a line was;
- the report's `ratio` is within ±3 % for every character. A bigger difference
  means Length Adjust was not 1.0: convert that character again and re-run.

After the check, copy the accepted `*_voiced.mp4` into the project card's
`final/` folder as the deliverable, next to the old cut, so the Workspace card
holds the film people watch.

If one line is late, early or cut, fix that line's `start`/`end` in `lines.json`,
run `split --keep`, and convert only that character again. Do not re-cut the
whole film.

## 6. The Workspace card — cast, photo, sample

```bash
node .agents/skills/film-voice-cast/scripts/voicecast.mjs cast \
  --scene <scene> --card workspace/<card folder> [--film <joined final>.mp4]
```

It writes `cast/NN_<id>/` for every kept character and the `cast.html` tab:

```
cast/
  01_<id>/
    photo.png             close-up panel of the character sheet, else a film frame
    profile.json          id, name, role, importance, description, personality,
                          voice (language, description, sample, anchor), scenes,
                          cuts, lines, productions
    voice_sample.wav      the converted voice in the film — playable in Mr. Mak
    voice_reference.wav   the anchor used by Seed-VC (user, vault, or first line)
  cast.html               the tab, ordered main → supporting → recurring NPC
```

- **Order**: main character → supporting/antagonist → recurring NPC → extra.
  Within a rank: more scenes, then more lines, then who appears first.
- **One-scene NPC is not saved** (a merchant met once). Their line was still
  converted in Stage 4, so the film keeps one voice; only their cast folder and
  tab entry are left out. A character with two or more scenes is kept even when
  the role is `npc`; a main or supporting character is always kept, even with one
  scene.
- **Photo**: `cast/NN_<id>/photo.png` is kept if it exists; else the left
  (close-up) panel of `<id>_character_sheet.*` from the production, the vault or
  the card's `visuals/`; else a frame of the film at the first line.
- **Sample**: the main player is `voice_sample.wav` (the converted voice in the
  film); the second, quieter player is `voice_reference.wav` (the anchor). Both
  are downloadable. Before `assemble` has run, `voice_sample.wav` holds the
  reference so the card still has something to play. The anchor is also copied to
  `mr_mak/assets_vault/voices/<id>/voice_sample.wav` so the next film keeps the
  same voice without asking again.
- **Registry**: `workspace/workspace.json` gets the tab
  `<n> · Cast & voices` and a new `updated` date. If the card is not in the
  registry, the command says so; register the card first.

Open `cast.html` at desktop and phone width (390 px and 768 px) in the Mr. Mak
Workspace: every photo opens its preview and downloads, every audio player plays
its own sample, the order is right, and one-scene NPCs appear only in the
`Not kept` line at the bottom. A missing photo or a silent player is a failed
check, not a cosmetic one.

## Rules that do not bend

- The picture is never touched. Only audio is replaced; the video stream is
  copied, so the film's length, cuts and frames stay exact.
- The background stem goes back unchanged. Music, wind, bells and effects are not
  re-generated and not deleted.
- The 3 s gap is between **different cuts**; two lines in one cut keep 1 s.
- The user's sample wins. Without one, the vault sample wins. Without both, the
  character's first line in this film is the sample.
- A one-scene NPC is not a cast entry. Do not create a folder for them.
- The Seed-VC Colab notebook is the only converter here. Never MiniMax,
  ElevenLabs or another TTS.
- Cleaning runs on Cleanvoice (https://app.cleanvoice.ai/beta) in AdFree
  Browser; when music/SFX must be kept, separate them first on a free separator
  and clean only the vocals. The voice change runs in Google Colab through
  `colab-mcp`. Never MiniMax for the cleaning, never Chrome or a headless
  browser unless the user asks.
- Every finished item goes into the project's execution log; the Workspace card
  is the report. A film is not finished while a character with a line has no
  converted track, a kept character has no sample in its folder, or the cast tab
  is missing.
