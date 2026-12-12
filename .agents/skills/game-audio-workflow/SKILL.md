---
name: game-audio-workflow
description: 'Build and review game sound banks, map chosen takes to real events, and prepare or verify runtime playback with timing, repetition and mix limits. Routes every sound: music, songs, sound effects, foley, ambience and UI cues through the ElevenLabs API; every character voice (dialogue, NPC lines, unit barks, grunts, a mascot) made by the agent on the MiniMax Audio website in the user''s AdFree Browser, never an API. Use for "suara karakter", "suara NPC", "dialog", "voice line", "voice over karakter", "clone suara", "minimax audio", unit voices, foley, impacts, UI cues and ambience.'
card-type: game
---

# Game audio workflow

Start with an event inventory and native motion/gameplay references. Separate
unit voice, movement/gear, weapon air, material impact, victim reaction, UI,
strategic alerts, music and ambience. A good recording can still be wrong for
the event, camera distance or crowd mix.

## Prepare and select material

For each event, record its meaning, motion anchor, source or generation route,
desired length and review state. Reuse the user's chosen provider, voice and
references. Inspect current tool capabilities instead of copying a stale model
identifier. The fixed routes, set by the user on 2026-11-12:

| Sound | Tool |
| --- | --- |
| Music, songs, sound effects, foley, impacts, ambience, UI cues, stingers | ElevenLabs, **API only** (`npm run voices -- sfx|music`, [elevenlabs-api](../elevenlabs-api/SKILL.md)) |
| A character's voice: dialogue, NPC lines, unit barks, grunts, screams, a mascot or narrator-character | **MiniMax Audio website**, made by you live in the user's AdFree Browser, **never an API** (below) |
| Dialogue in a film or anime made in Google Vids | **The Vids clip's own sound while generating**, kept through every take and joined into one film — no MiniMax, no per-take swap. The **final stage** cleans the joined film's voices on Cleanvoice, separating music first only when it must stay, and converts every character with a line to its sample with Seed-VC in the Colab notebook (3 s between different cuts, one track per character), and puts every line back; the card gets the cast tab with photo and playable sample ([film-voice-cast](../film-voice-cast/SKILL.md), [blender-flow-vids-director](../blender-flow-vids-director/SKILL.md) Stage 5) |

Use ElevenLabs for a character only when the user asks for it by name.
An open-source model run by ourselves instead of a hosted service runs in Google
Colab ([colab-ai-setup](../colab-ai-setup/SKILL.md)), never installed on this computer. That covers open TTS, voice clone,
sound effect, music and stem-separation models. Keep generation IDs to recover pending jobs without duplicating them.

Use stable take IDs and direct local playback. Keep source, audition edit and
runtime file distinct. Record cut points, fades, gain/pitch/time changes and
source hashes. A compressed preview is not a lossless production master.
Review actual samples for clipping, silence, format, duration and loop seams;
technical checks do not establish the desired performance or tone.

Keep candidate, liked-for-comparison, accepted, integrated and mix-reviewed
states separate. Preserve rejected history without presenting it as selected.
Do not normalize or replace an accepted original silently. One accepted source
may map to multiple events without duplicate files.

## Character voices: MiniMax Audio website

Every character voice is made by you on https://www.minimax.io/audio, live in
the user's own signed-in AdFree Browser ([adfree-live](../adfree-live/SKILL.md),
`mrmak-adfree` tools). No MiniMax API, no API key, no voice model on this
computer. The website steps (account check, picking or cloning a voice, the
editor, language box, Generate, getting the mp3 from the History request) are
the same as [minimax-audio](../minimax-audio/SKILL.md) sections 1, 2 and 4;
follow them there. What differs for a game:

1. **Script:** `assets/<game>/audio/voices/minimax-script.json`, one entry per
   line: `{ "character": "guard", "key": "guard-alert-1", "event": "alert",
   "emotion": "angry", "id": "(gasps) Siapa di sana?! <#0.3#> Keluar!" }`, plus
   `en`/`ja` only when the GDD asks for those languages. Lines are short and
   match the event (a bark is 1–6 words); keep the GDD's tone per character.
2. **Markup:** one MiniMax emotion per line, sound tags such as `(gasps)`,
   `(sighs)`, `(laughs)`, `(pant)`, and `<#0.3#>` pauses where a person would
   breathe, exactly as in [minimax-audio](../minimax-audio/SKILL.md) section 3.
3. **Voice per character:** the user's own voice when they name one, otherwise
   Voice Design from the character's picture, age and personality (save it under
   the character's name) or Voice Clone from a recording the user gives. Record
   which voice each character uses in the script file. Model `speech-2.8-hd`.
4. **Takes:** one take per character and language, lines joined with `<#2#>`,
   at most 15 emotions per take (lines 16+ go in the next take). Save each take
   to `assets/<game>/audio/voices/<character>/minimax-<lang>-<a|b>.mp3`.
5. **Cut** into one file per line:

   ```bash
   node projects/mak-buddy/tools/split-voice.mjs assets/<game>/audio/voices/<character>/minimax-id-a.mp3 --out assets/<game>/audio/voices/<character> --keys guard-alert-1,guard-alert-2,guard-hit-1
   ```

   It refuses when the gaps found do not match the keys; lower long pauses
   inside lines and generate again, or pass `--gap`.
6. Record each line as a `candidate` take (voice, model, emotion, text, file,
   sha256) in `assets/<game>/audio/voices/manifest.json`, then select and
   integrate it like any other take below. A sign-in page or used-up credits
   is `BLOCKED:` and a stop.

## Follow the real event

Split an attack into optional effort, swing air, confirmed material contact and
recipient reaction. A cancelled attack produces no contact sound. A death voice
is separate from the body's actual landing. Footsteps follow planted-foot events
or the project's verified distance/phase system; an arbitrary timer or a full
audition loop may drift from the animation.

Play one appropriate speaker for a group command, with per-speaker repetition
limits. Repeated path updates may affect movement without repeating the voice.
Choose concurrency, variation and distance limits from the actual mix. Coalesce
related alerts and fire a match result once from the authoritative result event,
not whenever the HUD refreshes. Do not add a parry cue without a real parry event.

## Integrate and listen

Use the project's mixer groups and persistent settings. Verify pause, mute,
scene changes, interruption, visibility and source cleanup. Audition at gameplay
distance and with a representative crowd, then check normal device output.
Preserve the user's mix; do not replay unrelated narration during a focused test.

Deliver an event-to-file manifest, provenance/licences, original and derived
files, selected states, event anchors, native listening capture and open mix
decisions. Name which checks were technical and which were listened to.

Example: a robot's walk, swing, metal impact and shutdown. Successful delivery
keeps the impact conditional on a hit, aligns steps, limits crowd repetition and
preserves the approved takes. Dependencies: an audio editor or FFmpeg for edits,
chosen generation/stock tools when requested, and engine access for integration.
