---
name: minimax-audio
description: 'Mandatory for every character voice (dialogue, NPC lines, unit barks, grunts, screams, mascot reactions, narrator-character lines), made live on the MiniMax Audio website (https://www.minimax.io/audio) in the user''s signed-in AdFree Browser — never an API. Covers account/credit check, selecting/cloning/designing a voice (speech-2.8-hd), MiniMax emotion/sound-tag/pause markup, chip verification, explicit language selection, extracting CDN audio_url from history_list, and cutting multi-line takes with split-voice.mjs. Not for songs/music/SFX (use elevenlabs-api) and not during Google Vids film generation (use film-voice-cast at the final stage). Triggers: "suara karakter", "suara NPC", "dialog", "voice line", "clone suara", "minimax audio", "ganti suara", "suara maskot".'
card-type: any
---

# Character voices on MiniMax Audio (live in AdFree Browser)

Every character's spoken voice (game dialogue, NPC lines, unit barks, grunts, screams, mascot reactions, or narrator-character lines) is generated **by you, live on the MiniMax Audio website** in the user's own signed-in AdFree Browser ([adfree-live](../adfree-live/SKILL.md): `mrmak-adfree` tools or `node scripts/adfree.mjs`).

- **No MiniMax API** and no local TTS/voice-clone model on this computer.
- **Not for music or SFX:** songs, music, sound effects, ambience, foley and UI cues go through the ElevenLabs API ([elevenlabs-api](../elevenlabs-api/SKILL.md)). Use ElevenLabs for a character's voice only when the user explicitly asks for ElevenLabs by name.
- **Not during Google Vids film generation:** films and anime made in Google Vids keep their original Vids clip sound while generating, and then convert every kept character's voice at the final stage on Cleanvoice + Seed-VC ([film-voice-cast](../film-voice-cast/SKILL.md)).
- For game event mapping, manifests (`candidate` / `accepted` / `integrated`), and runtime mix rules, follow [game-audio-workflow](../game-audio-workflow/SKILL.md).

## 1. Open MiniMax Audio and check the account

```text
adfree_tabs                                          # reuse an open minimax.io/audio tab if present
adfree_open https://www.minimax.io/audio/text-to-speech   # pass --profileId for the signed-in profile if needed
adfree_screenshot
```

The page must show the user's credits counter and avatar. A sign-in screen or exhausted credits means `BLOCKED: masuk ke MiniMax Audio (atau isi kredit) di AdFree Browser dulu.` and stop — never sign in for the user or switch to another provider.

## 2. Choose, clone, or design the voice (`speech-2.8-hd`)

- **Existing user voice** (e.g. `elaina`): Right Settings panel → **Voice** → swap icon → **My Voices** → pick it, then verify the Voice box displays that name.
- **New voice from a recording ("clone suara"):** Left menu → **Voice Clone**. Upload a clean 10 s – 5 min speech file with `adfree_upload` (never click the file-chooser button directly with `adfree_click`), name it after the character, confirm, then select it as above. Record which recording file was used.
- **New voice from a description:** Left menu → **Voice Design**. Describe age, personality, and tone fitting the character's design and persona, preview with the user, save under the character's name, and select it.
- **Settings:** Model **`speech-2.8-hd`** (top Model selector). Leave **Speed `1`**, **Pitch `0`**, and **Volume `1`** unless the user asks otherwise.

## 3. Write the script and MiniMax markup

Where script & output files live:
- **Game characters:** `assets/<game>/audio/voices/minimax-script.json` and `assets/<game>/audio/voices/<character>/minimax-<lang>-<a|b>.mp3`
- **Mak Buddy mascots:** `projects/mak-buddy/characters/<id>/character.json` + `projects/mak-buddy/characters/<id>/voice/minimax-script.json` and `voice/minimax-<lang>-<a|b>.mp3`

Keep lines short (1–6 words for game barks; 3–12 spoken words for mascot/dialogue lines) and mark each line up with MiniMax's three expression tools:

- **Emotion (one per line):** `{happy}`, `{sad}`, `{angry}`, `{fearful}`, `{disgusted}`, `{surprised}`, `{neutral}`, `{fluent}` ... `{/emotion}`.
- **Sound tags (in round brackets, usually right before `{emotion}`):** `(laughs)`, `(chuckle)`, `(sighs)`, `(snorts)`, `(gasps)`, `(groans)`, `(inhale)`, `(exhale)`, `(breath)`, `(sniffs)`, `(emm)`, `(humming)`, `(pant)`, `(clear-throat)`, `(coughs)`, `(lip-smacking)`, `(hissing)`, `(sneezes)`, `(burps)`.
- **Pauses:** `<#0.3#>`–`<#0.5#>` (seconds) inside a line for natural breathing or hesitation; **`<#2#>`** between separate lines so `split-voice.mjs` can detect clean cut gaps.

Example take text (write scratch text files into your scratchpad directory, never inside the repository):

```text
(snorts){angry} Hmph, akhirnya kamu datang juga. <#0.4#> B-bukan berarti aku nungguin, ya! {/angry}<#2#> (sighs){sad} Kamu telat. {/sad}
```

**Batch limit:** at most **15 emotions per generation** (lines 1–15 in take `a`, lines 16–30 in take `b`, etc.).

## 4. Generate and download the real CDN MP3

For each language (`id`, plus `en`/`ja` when requested) and take:

1. **Clear the editor** using the eraser icon to the right of the character counter.
2. **Paste the take:** click into the `[contenteditable=true]` editor and call `adfree_type` with `textFile` and `paste: true`. MiniMax immediately turns `{emotion}` and `<#...#>` tags into chip elements, so `adfree_type` may report that the plain text "did not reach the box". Verify the chips instead via `adfree_evaluate`:

   ```javascript
   [...document.querySelectorAll('[contenteditable=true] .emotion-element')].map(e => e.dataset.emotion)
   ```

   Confirm the returned list matches the take's emotions in exact order.
3. **Set the language explicitly:** auto-detect frequently mistakes Indonesian for Malay. Open the Ant Design select dropdown with a `mousedown` on `.ant-select-selector` and click the `.ant-select-item-option` for `Indonesian`, `English`, or `Japanese` via `adfree_evaluate`. Verify the box shows the selected language.
4. **Generate:** click **Generate** and wait until the button stops saying "Click to Stop".
5. **Save the real CDN MP3 (never `blob:`):** the web player's `blob:` URL cannot be saved cleanly. Install a lightweight XHR/fetch capture hook once per page load via `adfree_evaluate` that records responses whose URL includes `history_list`, then open **Settings → History**, read the newest entry, verify its `text` starts with this take, grab `audio_url` (e.g. `https://cdn.hailuoai.video/..._speech-2.8-hd.mp3`), and download it with `adfree_save` to `minimax-<lang>-<a|b>.mp3`.
6. **Pause the web player** if it auto-plays through the user's speakers.

## 5. Cut into per-line clips and verify

Use `projects/mak-buddy/tools/split-voice.mjs` (uses `ffmpeg-static` silencedetect at `-40 dB`):

```bash
# Game characters (writes <out>/<key>.mp3):
node projects/mak-buddy/tools/split-voice.mjs assets/<game>/audio/voices/<character>/minimax-id-a.mp3 \
  --out assets/<game>/audio/voices/<character> --keys guard-alert-1,guard-alert-2,guard-hit-1
# (or pass --script assets/<game>/audio/voices/minimax-script.json --to 15)

# Mak Buddy mascot (writes voice/lines*/<key>.mp3 and links character.json):
node projects/mak-buddy/tools/split-voice.mjs projects/mak-buddy/characters/<id>/voice/minimax-<lang>-a.mp3 --character <id> --lang <lang> --to 15
node projects/mak-buddy/tools/split-voice.mjs projects/mak-buddy/characters/<id>/voice/minimax-<lang>-b.mp3 --character <id> --lang <lang> --from 15
```

If `split-voice.mjs` reports a line count mismatch, an internal pause exceeded `--gap` (default `1.8` s; `<#2#>` usually measures ~`2.35` s). Lower internal pauses and regenerate, or adjust `--gap` carefully only after verifying where the silence fell.

Before reporting or moving on:
- Confirm every expected `<key>.mp3` exists and has normal duration (no merged double lines, no clipped start/end).
- Confirm MiniMax credits decreased consistently with the submitted characters.
- For games, record each cut line as `candidate` (voice, model, emotion, text, file, sha256) in `assets/<game>/audio/voices/manifest.json` per [game-audio-workflow](../game-audio-workflow/SKILL.md).
- Name the MiniMax voice name and model used, and let the user audition the lines directly.
