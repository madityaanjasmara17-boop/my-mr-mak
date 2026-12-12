---
name: elevenlabs-api
description: Mandatory for every song, music track, sound effect, ambience, foley, UI sound and other non-character audio, even when the user does not mention ElevenLabs or the API. Generates only through the ElevenLabs API with `npm run voices` (scripts/elevenlabs/), never the ElevenLabs website or AdFree Browser. Character voices (dialogue, NPC lines, barks, grunts, a mascot's lines) are NOT made here - they are made on the MiniMax Audio website (minimax-audio, game-audio-workflow), unless the user asks for ElevenLabs. Rotates the user's many ElevenLabs API keys by itself - a key whose credits are used up is written in the "habis" log with the moment, the next key takes over the same request, and the log is emptied on the 1st of each month so those keys come back. Also use for "lagu", "musik", "backsound", "efek suara", "sound effect", "sfx", "ambience", "tambah api key elevenlabs", "ganti api key", "api key habis", "sisa kredit elevenlabs".
card-type: any
---

# ElevenLabs audio through the API, with key rotation

**What goes to ElevenLabs:** songs and music (with or without vocals), sound
effects, ambience, foley, UI sounds, stingers and any other audio that is not a
character speaking. **What does not:** a character's voice (dialogue, NPC lines,
barks, grunts and screams, a mascot's or a narrator-character's lines) is made
on the MiniMax Audio website in the user's AdFree Browser, never through an API
([minimax-audio](../minimax-audio/SKILL.md); game manifests:
[game-audio-workflow](../game-audio-workflow/SKILL.md), "Character voices"). The user set this on
2026-11-12. Use the cast file below for a character only when the user asks for
ElevenLabs by name.

All ElevenLabs audio is made through the API with
[`scripts/elevenlabs/voices.mjs`](../../../scripts/elevenlabs/voices.mjs)
(`npm run voices -- …`). Never open elevenlabs.io in AdFree Browser or any other
browser to generate, and never write an ElevenLabs call of your own outside this
script: every request has to go through the key rotation in
[`scripts/elevenlabs/keys.mjs`](../../../scripts/elevenlabs/keys.mjs).

## Generate

```bash
npm run voices -- sfx "metal door slams shut" --out assets/<game>/audio/sfx/door.mp3 --seconds 2
npm run voices -- music "tense horror ambience, slow pulse" --out assets/<game>/audio/music/chase.mp3 --seconds 60
npm run voices -- music "upbeat kids theme song, Indonesian lyrics about …" --out assets/<game>/audio/music/theme.mp3 --seconds 90
# only when the user asks for ElevenLabs voices by name:
npm run voices -- list                                   # premade voices: id, name, labels
npm run voices -- render <cast.json>                     # every line in a cast file
npm run voices -- render <cast.json> --only guard/alert --force
```

- Sound effects: describe the sound, its material and length (`--seconds`);
  ask for several short variations of a repeated sound (footsteps, hits)
  instead of one long take; a seamless ambience or engine hum takes `--loop`.
  Music: genre, mood, tempo, instruments, and for a song the language and what
  the lyrics are about.
- A cast file (only for voices the user asked ElevenLabs for); copy
  [`scripts/elevenlabs/cast.example.json`](../../../scripts/elevenlabs/cast.example.json)
  to `assets/<game>/audio/voices/cast.json` and set `outDir` to that folder.
  Each character has a `voiceId` taken from `list` (never from memory: retired
  voices fail with 402 on a free plan), `stability`, `similarityBoost`, an
  optional `languageCode` (`id` for Indonesian) and `lines`.
- `eleven_v4` is the default model. It takes delivery tags in the text
  (`[shouting]`, `[whispers]`, `[laughs]`, `[softly]`) and ellipses for pauses;
  it has no `style` or `speed` setting. Character drama: stability around 0.3,
  similarity 0.8. Narration: stability 0.7, similarity 0.5.
- A take that already exists is skipped, so a rerun never pays twice; `--force`
  redoes it. Every take is recorded in `manifest.json` (or `<file>.json` for sfx
  and music) with text, voice, settings, request id, characters billed, the
  key's last 4 characters and sha256, as `candidate`. Accepting, integrating and
  mixing follow [game-audio-workflow](../game-audio-workflow/SKILL.md).
- Listen to or review what came back before calling a take done; a file that
  exists is not a good performance.

## API keys

The user gives many API keys. They live outside the repository in
`~/.mrmak/elevenlabs/keys.json`, together with `ELEVENLABS_API_KEY` in
`.env.local` (made by `npx -y @elevenlabs/cli@latest onboard init`), which leads
the rotation.

- **Adding keys the user sends:** pipe them to the script on stdin, one per line
  or separated by spaces, and never write them into any file in the repository,
  a commit, a log or a reply:

  ```bash
  printf '%s\n' sk_… sk_… | npm run -s voices -- keys add
  ```

  Or `npm run voices -- keys add --file <path>` for a file the user made. After
  that, refer to a key only as `…last4`.
- `npm run voices -- keys list` shows each key, which one is current (`*`) and
  whether it is `aktif`, `habis sejak …` or `ditolak`.
  `keys check` also reads each key's remaining credits and logs a key at 0 as
  used up. `keys remove …last4` takes a key out of the rotation.

## How the rotation works

1. Every request uses the current key.
2. ElevenLabs says the credits are used up (`quota_exceeded`, also when a few
   credits remain but the request needs more): the key is written in the
   "habis" log with the moment and the month, the next usable key becomes
   current, and the **same** request is sent again. The run does not stop and
   nothing is paid twice.
3. **On the 1st of each month** (local midnight, read from an internet clock so
   a wrong laptop clock does not matter), the "habis" log is emptied the first
   time any `npm run voices` command runs, and those keys join the rotation
   again. `history.jsonl` keeps every add, switch, used-up and reset, without
   the keys themselves.
4. ElevenLabs refuses a key outright (401: invalid key, missing permission,
   unusual activity): it goes into `ditolak`, which the 1st does **not** empty.
   Tell the user which `…last4` was refused; remove or replace it.
5. A rate limit (429) is retried on the same key, then the next key is tried,
   without logging anything.
6. Every key used up or refused: the script prints
   `BLOCKED: semua API key ElevenLabs habis …` with the date they come back.
   Pass that line on to the user and stop, as the
   [mandatory workflow](../../../processes/mandatory-workflow.md) says. Do not
   look for other providers unless the user asks (MiniMax Audio is for character
   voices, not a fallback for music or sound effects).

## Checks

`node --test scripts/test/elevenlabs-keys.test.mjs` checks the rotation, the
reset on the 1st, refused keys and rate limits offline, without credits.
