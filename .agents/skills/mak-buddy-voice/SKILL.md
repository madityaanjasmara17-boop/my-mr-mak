---
name: mak-buddy-voice
description: 'Make the voice of a Mak Buddy desktop character yourself on the MiniMax Audio website (minimax.io/audio) in the user''s own AdFree Browser: use or clone the user''s voice there (for example "elaina"), write her template lines (greeting, pat, lift, drop, wake, task, done, error) in Indonesian, English and Japanese with MiniMax emotions, sound tags and pauses, generate each language in one go, save the files and cut them into one line each. Chat replies are never spoken. Use for "suara karakter", "ganti suara", "suara template", "clone suara", "minimax audio", "suara loli / remaja / tsundere", "versi jepang / inggris", "rekam ulang suara", or any voice work on a Mak Buddy character.'
---

# Mak Buddy voice: template lines made on MiniMax Audio

A Mak Buddy character speaks **only her fixed reactions**, from files recorded
once. Chat replies are text and animation only, never spoken, and no voice model
runs on the computer. The voice is made **by you, on the MiniMax Audio website**,
live in the user's own signed-in AdFree Browser
([adfree-live](../adfree-live/SKILL.md): `mrmak-adfree` tools). The user chose
this on 2026-11-12 over ElevenLabs (whose free plan refuses young library voices
through the API), and on the same day set the rule for every project: a
character's voice always comes from the MiniMax Audio website, never an API,
while songs, music and sound effects (a squeak when she is lifted, a pop, a
jingle) come from the ElevenLabs API (`npm run voices -- sfx|music`,
[elevenlabs-api](../elevenlabs-api/SKILL.md)). Use ElevenLabs for her voice
(`tools/make-voice.mjs`) only when the user asks for it by name. Game
characters follow the same website steps with their own file layout
([game-audio-workflow](../game-audio-workflow/SKILL.md), "Character voices").

## Where things live

- `characters/<id>/character.json`
  - `lines.<kind>[]`: `{ "mood": "ngambek", "say": "…", "say_en": "…", "say_ja": "…" }`
    plus `audio`, `audio_en`, `audio_ja`, written by `split-voice.mjs`.
    Kinds: `greet`, `pat`, `lift`, `drop`, `wake`, `task`, `done`, `error`.
  - `voice.minimax`: `{ "voice": "elaina", "model": "speech-2.8-hd" }`.
- `characters/<id>/voice/minimax-script.json`: one entry per line with `key`
  (`greet-1` …), the MiniMax `emotion` and the tagged text per language
  (`id`, `en`, `ja`). This is what gets pasted; keep it in sync with `lines`.
- Recordings: `voice/minimax-<lang>-*.mp3` (the whole takes) and the cut lines in
  `voice/lines/` (Indonesian), `voice/lines-en/`, `voice/lines-ja/`.
- The app plays the language chosen in Settings → Suara (`settings.voice.language`).

## 1. Open MiniMax Audio and check the account

```
adfree_tabs                      → a tab on minimax.io/audio already open? use it
adfree_open https://www.minimax.io/audio/text-to-speech  (profileId of the signed-in profile)
adfree_screenshot
```

The page must show the credits counter and an avatar. A sign-in page means
`BLOCKED: masuk ke MiniMax Audio di AdFree Browser dulu.` and stop; never sign in
for the user. Used-up credits are `BLOCKED:` too. Roughly one credit per
character: 18 lines in three languages cost about 3,000 credits.

## 2. The voice

- **The user's own voice** (for example `elaina`): Settings panel on the right →
  Voice → the swap icon → My Voices → pick it. Check the Voice box shows its name.
- **A new voice from a recording** ("clone suara"): MiniMax Audio → Voice Clone
  (left menu). Give the recording with `adfree_upload` (never click the upload
  button yourself), name it after the character, confirm, then select it as
  above. 10 s to 5 min of clean speech; tell the user which file you used.
- **A new voice from a description**: MiniMax Audio → Voice Design, describe the
  age, personality and tone that fit the character (her picture and persona:
  a teenage tsundere is bright, quick and bratty, not an adult narrator), listen
  through the user and save the one they like.

Model: **speech-2.8-hd** (the Model box at the top). Speed 1, Pitch 0, Volume 1
unless the user asks.

## 3. Write the script

Lines: 3–12 spoken words, at most three per kind, the same meaning and attitude in
all three languages (a tsundere stays tsundere: "B-bukan berarti aku nungguin,
ya!" / "N-not that I was waiting for you or anything!" /
「べ、別に待ってたわけじゃないんだからね！」). Then mark each line up with the three
tools MiniMax gives, which make it sound natural:

- **Emotion**, one per line: `happy`, `sad`, `angry`, `fearful`, `disgusted`,
  `surprised`, `neutral`, `fluent`. Mood → emotion: senang/manja/malu → happy,
  ngambek/marah → angry, sedih/ngantuk → sad, kaget → surprised, takut →
  fearful, normal → neutral.
- **Sound tags** in round brackets, usually at the start of a line:
  `(laughs)`, `(chuckle)`, `(sighs)`, `(snorts)`, `(gasps)`, `(groans)`,
  `(inhale)`, `(exhale)`, `(breath)`, `(sniffs)`, `(emm)`, `(humming)`,
  `(pant)`, `(clear-throat)`, `(coughs)`, `(lip-smacking)`, `(hissing)`,
  `(sneezes)`, `(burps)`. A tsundere: `(snorts)` before "Hmph", `(gasps)` when
  startled, `(chuckle)` when smug.
- **Pauses** `<#0.3#>` (seconds) inside a line, where a person would breathe or
  hesitate.

Pasted text uses MiniMax's own format, and the editor turns it into chips:

```
(snorts){angry} Hmph, akhirnya kamu datang juga. <#0.4#> B-bukan berarti aku nungguin, ya! {/angry}<#2#> (sighs){sad} Kamu telat. …{/sad}
```

Lines are joined with `<#2#>` (a 2-second pause) so the take can be cut later.
**At most 15 emotions per generation:** send lines 1–15 as take A and the rest
as take B. Write the takes from the script:

```bash
node -e "const s=require('./projects/mak-buddy/characters/<id>/voice/minimax-script.json');const f=(l,g)=>{const m=/^(\([a-z-]+\))\s*(.*)$/.exec(l[g]);return m?m[1]+'{'+l.emotion+'} '+m[2]+' {/'+l.emotion+'}':'{'+l.emotion+'} '+l[g]+' {/'+l.emotion+'}'};for(const g of ['id','en','ja']){require('fs').writeFileSync('scratch-'+g+'-a.txt',s.lines.slice(0,15).map(l=>f(l,g)).join('<#2#> '));require('fs').writeFileSync('scratch-'+g+'-b.txt',s.lines.slice(15).map(l=>f(l,g)).join('<#2#> '))}"
```

(Write those files in your scratchpad, not the repository.)

## 4. Generate, take by take

For each language and take:

1. Clear the editor (the eraser icon right of the character counter).
2. Click into the editor and `adfree_type` with `textFile` and `paste: true`.
   The tool may report that the text "did not reach the box": the editor turned
   the tags into chips. Check instead:
   `[...document.querySelectorAll('[contenteditable=true] .emotion-element')].map(e => e.dataset.emotion)`
   must list the emotions of the take in order.
3. Set the language explicitly; auto-detect reads Indonesian as Malay. The
   language box is an ant-select; open it with a `mousedown` on its
   `.ant-select-selector` and click the `.ant-select-item-option` whose text is
   `Indonesian`, `English` or `Japanese` (in `adfree_evaluate`). Check the box
   shows that language.
4. Click **Generate** and wait until the button no longer says "Click to Stop".
5. Get the file: the player's `blob:` address cannot be saved. The real file is
   on MiniMax's CDN, listed by the page's own History request. Once per page
   load, install a small hook in `adfree_evaluate` that records the responses
   of XHR/fetch requests whose URL contains `history_list`; then click
   Settings → History and read the newest item's `audio_url`
   (`https://cdn.hailuoai.video/…/…_speech-2.8-hd.mp3`) and check its `text`
   starts with this take. `adfree_save` it to
   `projects/mak-buddy/characters/<id>/voice/minimax-<lang>-<a|b>.mp3`.
6. Pause the page's player if it starts playing on the user's speakers.

## 5. Cut and link

```bash
node projects/mak-buddy/tools/split-voice.mjs projects/mak-buddy/characters/<id>/voice/minimax-<lang>-a.mp3 --character <id> --lang <lang> --to 15
node projects/mak-buddy/tools/split-voice.mjs projects/mak-buddy/characters/<id>/voice/minimax-<lang>-b.mp3 --character <id> --lang <lang> --from 15
```

It finds the 2-second gaps, cuts one file per line with a short fade, writes
`voice/lines*/<key>.mp3` and the `audio*` field of each line. It refuses when the
number of gaps does not match the number of lines: then a pause inside a line was
too long, so lower it and generate again, or pass `--gap` (default 1.8 s; the `<#2#>` gaps measure about 2.35 s, and a sigh plus a pause inside a line can pass 1.2 s).

## 6. Check before calling it done

You cannot listen, so check what you can, and let the user listen:

- Every line has its file and its `audio*` field, in all three languages.
- Each cut is 1.5–7 s; a cut that holds two lines means a gap was missed.
- MiniMax credits went down by about the number of characters sent.
- Play one line on the desktop: `node projects/mak-buddy/bin/buddy.mjs line greet`.
- Tell the user which voice and model you used, that Settings → Suara plays every
  line, and log it in the project's execution log.
