# Mandatory workflow (every agent, every project)

These rules override any default habit. They apply to Claude Code, Codex,
Antigravity/Gemini, OpenCode, Kimi and Command Code alike. A short request does not shorten
the workflow: "make a GDD for a war game" still means every document of the game
type, complete, with real images.

**Roles ([agent-roles.md](agent-roles.md)).** Claude plans, writes the
prompts, makes the Flow images itself in AdFree Browser, checks results, does
Blender, animation and Roblox, and is the only agent that reports the final
result and ends the work. **No agent switches work to another agent by itself**
— only when the user tells it to (`node scripts/switch.mjs …`, once, for that
task).

## 1. Three card types — the type decides the documents

A Workspace card is one of three types. The type is not decoration: it decides
which documents the card carries, and **only that type's skills apply** (section 2).

| Type | For | Documents |
| --- | --- | --- |
| **game** (`--type game`) | a game, Roblox or another engine, with a GDD or ZIP bundle | **Flexible, GDD-driven tabs** arranged by the AI — never locked to a fixed `1. GDD, 2. Visuals, …` template. **3 mandatory realtime documents ALWAYS exist**: **GDD** (`gdd.html` / `gdd.pdf` + per-place GDDs `P1`, `P2`, …), **Execution plan** (`execution-plan.md`), and **Execution log** (`execution-log.md`). All extra tabs (Visuals, Audio & SFX, Map, NPCs, Lore, UI, etc.) are added only when the GDD/bundle needs them. |
| **animation** (`--type animation`) | a novel, manga or anime: one story told in those forms | 1 · Characters & roles → `characters.html` · 2 · Novel → `novel.html` · 3 · Manga → `manga.html` · 4 · Anime → `anime.html` · 5 · Series bible → `series.md` · 6 · Execution log → `execution-log.md` · 7 · Execution plan → `execution-plan.md` · 8 · Cast & voices → `cast.html` |
| **other** (`--type other`) | everything else: learn a skill, read a link the user gave, a one-off task | 1 · Notes → `notes.md` · 2 · Sources → `sources.md` · 3 · Execution log → `execution-log.md` · 4 · Execution plan → `execution-plan.md` |

For **game** cards, NEVER force unused template tabs: let the GDD and ZIP bundle decide which extra tabs exist, while ALWAYS keeping **GDD**, **Execution plan**, and **Execution log** present and updated in realtime. For **animation** and **other** cards, create every document of the type even when the user asks for one of them.

### Game ZIP bundles & Places (`p1`, `p2`, …)

- **ZIP-first project extraction (replaces PDF-only extraction):** When the user provides a game `.zip` bundle containing GDDs (PDF/MD/HTML), visuals, sounds (BGM/voices/SFX), maps, manifests, or other assets, extract and handle **everything** with `node scripts/import-game-zip.mjs "<bundle.zip>"` (or `node scripts/place-cards.mjs "<bundle.zip>"`, or the **Import Game ZIP** button in Mr. Mak).
- **Places (`Place 1`, `Place 2`, …) & shorthand `p[angka]`:** Multi-place games live in a unified Mr. Mak game card with a first-class `places[]` switcher (`P1`, `P2`, `P3`, …). Every agent and Mr. Mak command MUST understand the shorthand **`p[angka]`** (`p1` = Place 1, `p2` = Place 2, `p3` = Place 3, case-insensitive) as an explicit Place reference. Calling `p1` or `p2` opens/targets that Place's GDD and assets immediately.

### The animation type

- **Characters & roles** comes first: every character in order **main →
  supporting → recurring**, with its role in the story, what it wants, its
  personality, its look and its reference image. One-scene extras stay out.
- **Novel**, **Manga** and **Anime** each open with the **index before the
  work**: arcs, their episodes (or chapters, or pages) and the **titles**, and
  only then the prose, the pages and the episodes. The anime index carries each
  episode's length (exactly 21:00) and the novel chapters it adapts.
- **Cast & voices** comes last and keeps, per character with a line, the photo,
  the description, the personality and the **playable sample of the first voice
  that character had in the first generated video**. That first voice is the
  character's sample from then on: it is never re-made and never swapped, so the
  character sounds the same in every later video. Characters are ordered main →
  supporting → recurring; one-scene extras are listed in one line at the bottom.
- The story rules stay as they are: the novel is written in arcs, the anime
  adapts it, one arc becomes 1-6 episodes of exactly 21:00, and the novel stays
  1-4 arcs ahead ([anime-series-adaptation](../.agents/skills/anime-series-adaptation/SKILL.md)).

### An anime's three cards: series, episodes, voices

An anime is tracked on three cards, all of type `animation`, so their tabs look
and work like every animation card made before them. The **scope** only chooses
which of the type's documents the card carries.

| Card | Documents | Made when |
| --- | --- | --- |
| **Series** | all eight: characters & roles, novel, manga, anime, series bible, log, plan, cast & voices | the anime starts |
| **Episode** | characters & roles, episode, cast & voices, log, plan | that episode is opened ("buka episode 3") |
| **Voices** | characters & roles, cast & voices, log, plan | once, with the series |

```bash
node scripts/anime-cards.mjs --series "<anime>" --start        # series card + voices card
node scripts/anime-cards.mjs --series "<anime>" --episode 3    # the card for episode 3
```

`--scope series|episode|voices` on `new-project-card.mjs` makes one card on its
own and implies `--type animation`; it never repurposes a card that already has
another scope. Changing a scope adds the documents the card is missing and never
deletes one it already has. The episode card carries that episode's cut list, its
cast, its own plan and log; the series card keeps the novel, the manga, the anime
index and the bible.

### The type is chosen once, and the first message decides it

- The agent may set the type itself, without asking: **if the user did not name
  one, the first message decides it**. A game request is `game`; a novel, manga,
  anime or episode request is `animation`; anything that is neither (learn a
  skill, read a link, explain something, a one-off task) is `other` — never a
  guess in favour of game.
- `node scripts/new-project-card.mjs` reads the first message when it is passed
  as `--request "<the user's first message>"`, and `--type` overrides it.
- The type can be changed later: `--type <game|animation|other>` on the script,
  `cardType` in the card's PATCH request, or the **Card type** row in the card's
  menu. Changing it **adds that type's missing documents** and keeps every
  existing tab; it never deletes anything.
- Cards made before types existed are `game`.

### The mandatory realtime documents

| Document | Must contain & realtime rule |
| --- | --- |
| **GDD** (required on every `game` card) | Project GDD (and per-place GDDs `P1`, `P2`, … when multi-place). Updated in realtime whenever design, mechanics, assets, or scope change — whether requested by the user or adjusted by AI initiative. |
| **Execution plan** (every type) | The whole plan from start to finish as `- [ ]` checklists by phase; tick `- [x]` only after verified. **Updated in realtime** on every completed item, scope change, user request, or AI-initiated change. |
| **Execution log** (every type — STRICTLY FORBIDDEN TO SKIP) | Newest entry first (`\| Time \| Duration \| Trigger \| Done \| Files / assets \| Checked \| Next \|`). After **every** action or change — whether user-requested (`User`) or AI-initiated (`AI`) — record immediately with exact timestamp (`YYYY-MM-DD HH:MM:SS`), elapsed duration (e.g. `45s`, `3m 10s`), trigger, what changed, files/assets touched, verification result, and next step. Use `node scripts/realtime-log.mjs --card <id> --duration "..." --trigger user\|ai --done "..." --files "..." --checked "..." --next "..."`. **Never skip or batch to the end.** |

**Every game has a tutorial for new players, in any genre and on any engine, even
when nobody asks for it.** The player learns the core loop by doing it in the real
game, one step at a time, and a returning player never sees it again.

Create the card and every document of its type first:

```bash
node scripts/new-project-card.mjs --title "War Game" --group "War Game" --request "buat game roblox horor"
node scripts/new-project-card.mjs --title "Hujan di Menara" --group "Hujan di Menara" --request "buat anime dari novel"
node scripts/new-project-card.mjs --title "Belajar Blender" --request "pelajari skill blender ini"
node scripts/new-project-card.mjs --id <card-id> --type animation   # change an existing card's type
```

The script never overwrites existing files and adds only the missing documents to
an existing card (`--id <card-id>`). Replace every `MRMAK-TODO` starter block
with real content. Mr. Mak shows "n/total docs · type" on the card until nothing
is missing or unfinished.

Update **GDD**, **Execution plan**, and **Execution log** in **realtime** on every single change — whether requested by the user or done on AI initiative. Skipping an update is strictly forbidden.

## 1a. Skills follow the card type

Every skill has a `card-type:` line in its `SKILL.md` front matter: `game`,
`animation`, `other`, or `any` for the ones that serve every type (Workspace
authoring, skill creation, Colab setup, the UI gates, the image-prompt rule).

- Work on a card **only with the skills of that card's type, plus `any`**. A game
  card does not open the novel-manga-anime skills; an animation card does not open
  the Roblox skills; an `other` card does not open either set.
- A skill of another type is not read, not activated and not mentioned as an
  option. If a step truly needs one (say a Roblox card needs a character voice
  rule), use the fixed process in this file instead of loading the other type's skill.
- No card yet, or the user asks a general question: use `any` skills only, and
  pick the card type with the first message before opening a typed skill.
- `npm run skills:list` lists every skill with its type (`-- --type <type>` narrows
  it to the skills one card type may use), and `npm run skills:check` fails when a
  skill has no valid `card-type:` line.

## 2. Reading files and saving tokens

- At the start of a chat, read nothing except what Mr. Mak's first message
  names: the digest of the previous chat (`inbox/handoffs/*-digest-*.md`) and
  the execution plan. Then summarize the previous chat in at most six lines.
  Mr. Mak names a digest only for a chat inside a group, and only of that
  group's latest chat. A chat without a group, or the first chat of a new
  group, gets no digest: read no earlier chat and wait for the task.
- Do not explore, list or read other repository files unless the user asks
  (for example by attaching a file) or the current plan item needs that exact
  file. Never read the whole repository "to get context".
- When the context window passes 70%, Mr. Mak asks for a handoff and opens a
  fresh chat that reads only the handoff, the plan and the log. Write the
  handoff completely so nothing has to be re-read.

## 3. Generation tools — fixed routes

Every agent, in a terminal or an IDE, uses these services **live in the user's own
AdFree Browser** with its existing sign-ins, through the `mrmak-adfree` tools or
`node scripts/adfree.mjs` ([adfree-live.md](adfree-live.md)). Claude Code gets the
same tools from the repository's `.mcp.json`; Chrome and Claude in Chrome are no
longer used.

Never use a separate browser (Chrome, chrome-devtools-mcp, Playwright, Puppeteer, remote
debugging, a headless browser, an IDE's built-in browser), curl or an API wrapper:
they lose the user's sign-in, and Google Flow answers an automated Chrome with
"unusual activity". Mr. Mak and new chats never open AdFree Browser: it opens only
when an agent uses a browser tool. If the bridge reports AdFree Browser or its AI
control cannot be reached, reply `BLOCKED:` with what it says, and stop.

| Need | Where | How |
| --- | --- | --- |
| Images (concepts, NPCs, props, maps, UI, textures/decals) | Google Flow — https://labs.google/fx/tools/flow | Write every prompt first as **numbered batch messages** (`Image 1: …`, `Image 2: …`, … at most 24 items in one message, the rest in the next message, all reference images attached and named by file), each item a **short caption under 25 words** ([simple-image-prompts](../.agents/skills/simple-image-prompts/SKILL.md)); one tab; download into the card folder (`visuals/`) |
| **Roblox NPCs, characters, props, weapons, vehicles, animations & world** (EVERYTHING for Roblox) | **Roblox Studio ONLY**, built by Claude in the open place (`roblox-studio` MCP) | **ZERO Blender, ZERO Hyper3D/Rodin, ZERO external AI 3D.** NPCs MUST either match the reference image (`R6/R15` + Part/Union/Accessory/Decal/Shirt/Pants kitbash, `store_image` + `generate_procedural_model`, `generate_avatar`, or `generate_mesh` + `generate_texture` + `auto_setup_avatar`) OR use default Roblox R6/R15 ([roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md), [roblox-npc-map-design](../.agents/skills/roblox-npc-map-design/SKILL.md)). Animations, props, buildings, terrain and maps all stay inside Roblox Studio (`generate_animation`, Roblox defaults, `KeyframeSequence`, `Motor6D.Transform`, `execute_luau`, `multi_edit`, `screen_capture`) |
| 3D models & hand-keyed animations, **non-Roblox & `animation` cards only** | **Blender**, built by hand in the open app | One part at a time ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)); hand-keyed animation ([animation-pipeline.md](animation-pipeline.md)). Never used for Roblox games |
| Songs, music, sound effects, ambience, UI sounds | ElevenLabs **API only** — `npm run voices` ([elevenlabs-api](../.agents/skills/elevenlabs-api/SKILL.md)), never the website | sfx and music by prompt, into `assets/<game>/audio/`; API keys rotate by themselves, used-up keys come back on the 1st |
| Character voices (dialogue, NPC lines, barks, mascot lines) | **MiniMax Audio website** — https://www.minimax.io/audio, live in AdFree Browser, **never an API** | Emotion, sound tags and pauses per line, one take per character cut into lines ([minimax-audio](../.agents/skills/minimax-audio/SKILL.md), [game-audio-workflow](../.agents/skills/game-audio-workflow/SKILL.md)). **Not during film/anime generation in Google Vids**: the lines are spoken in the Vids clips (Omni, 1080p, Lanskap) and that original sound is kept and joined into one film. **The final stage** cleans the joined film's voices on Cleanvoice and converts every character with a line to its sample with **Seed-VC** in the Colab notebook, one 3 s-gapped track per character, then puts every line back; the Workspace card gets the cast tab with photo and playable sample ([film-voice-cast](../.agents/skills/film-voice-cast/SKILL.md), [blender-flow-vids-director](../.agents/skills/blender-flow-vids-director/SKILL.md) Stage 5) |

How every asset is made is in [asset-pipeline.md](asset-pipeline.md). Follow
it step by step:

1. Claude writes the image prompts as one-line captions — under 25 words, no
   style words, identity from the reference
   ([simple-image-prompts](../.agents/skills/simple-image-prompts/SKILL.md)) —
   grouped into numbered batch messages (`Image 1: …`, `Image 2: …`), never one
   prompt per message.
2. Claude makes the images itself in Flow, in AdFree Browser, several per message:
   saved in the card (`visuals/`).
3. Claude checks the images and routes by target:
   - **Roblox games (100% Roblox Studio ONLY):** every NPC, character, animation,
     prop, weapon, vehicle, building, and map is built directly inside the open
     Roblox Studio ([roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md),
     [roblox-npc-map-design](../.agents/skills/roblox-npc-map-design/SKILL.md)).
     NPCs match the reference image or use default Roblox R6/R15, checked
     side-by-side in Studio via `screen_capture` and tested via `start_stop_play`.
     **Never use Blender, Hyper3D/Rodin, or external AI 3D for Roblox.**
   - **Non-Roblox & `animation` projects:** Claude models each asset in the open
     Blender **one part at a time** ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)):
     a character base body without clothes, hair or eyes → underwear → each
     garment → shoes → eyes → hair → each accessory; a car body → wheels →
     windows → …; shape checked with the reference behind, **details compared
     beside the model at the same angle**. An unclear image is never guessed:
     Claude asks Flow for that view or close-up. Then Claude rigs and keys
     non-Roblox animations by hand in Blender.

**Batch rule:** when two or more items need the same Flow step, submit all of
them, wait until every one is finished and checked, then move all of them to the
next step together. Google Flow: one tab (two tabs triggered "unusual activity"),
and one message carries **up to 24** numbered items, the rest in the next message,
one result per item (verified with 2 images, 2026-10-30). Details:
[asset-pipeline.md](asset-pipeline.md), batch rule. Parts of one model in
Blender (non-Roblox) never go in a batch: one part, checked, then the next.

Then:

1. **Roblox upload (2D images/audio only):** upload 2D decals/shirts/pants/UI
   images and audio with `upload_image` or the user's Open Cloud key
   (`node scripts/roblox-upload.mjs --file visuals/logo.png --type Decal --name "Logo"`).
   Record every returned asset ID in `assets/<game>/roblox-ids.md` and the
   execution log.
2. **Inside the open Roblox Studio** (Roblox Studio MCP): build every NPC,
   animation, prop, weapon, vehicle, map, script, and UI directly in the open
   place, verify with `screen_capture` and `start_stop_play`, and `save_place`.
3. **Roblox games ([roblox-gdd-ship](../.agents/skills/roblox-gdd-ship/SKILL.md)),
   always, without being asked:** the GDD has no lobby, menu or anything else the
   user did not ask for, and the player is playing the moment they join, with new
   players going through the tutorial while already playing. Every game has an admin
   panel that works only in Studio and never ships. The agent then does
   the whole release itself: game passes, developer products, regional pricing on
   every item, publish, icon, thumbnails and going public, until every check passes.

Other external providers (Hyper3D, Tripo, Meshy, Hunyuan 3D, Mixamo clips, Flow
video, Motion2MixamoRig, fal.ai, Higgsfield, procedural stand-ins) are not used
for Roblox (and external 3D sites are never opened).

**Blender (strictly non-Roblox & `animation` cards only — never Roblox):** every
non-Roblox Blender step runs in the Blender the user has open, through the
Blender MCP live tools (`execute_blender_code`,
`get_screenshot_of_window_as_image`, …). The agent looks at the viewport after
each change and fixes what it sees; the user can watch and correct. Never use
the `*_for_cli` tools and never run `blender`/`blender.exe` (`-b`,
`--background`, `--python`) from a terminal: a headless Blender works blind
and the user sees nothing. Start each non-Roblox Blender task with
`execute_blender_code` → `result = {"version": bpy.app.version_string}`; if it
does not answer, reply `BLOCKED: open Blender and connect the MCP add-on` and
stop (section 4). Headless is allowed only when the user asks for it, for
example a batch render or export from a `.blend` already checked in the app.

## 4. Blockers: tell the user and stop

If any of these happens, stop at once and tell the user in one or two short
sentences what is needed. **Do not look for an alternative** (another site,
another model, placeholder art, a terminal workaround) unless the user asks:

- generation credits, tokens or quota are used up;
- a site needs a sign-in, a captcha, a verification or a payment;
- AdFree Browser (or its AI control), Blender, Roblox Studio or an API key is not available;
- a permission is missing.

Reply with one line that starts with `BLOCKED:` and the reason, for example
`BLOCKED: Google Flow shows "no credits left" — top up or tell me to wait.`
Mr. Mak alerts the user on that line. A chat that got a task by the user's
switch writes the `BLOCKED:` line in its own chat and its report, and does not
switch back by itself.

## 5. Working time — do not stop early

Game projects take hours.

- Never say "done" while an execution plan item is unticked, code is untested,
  a model is missing or an animation is not in the engine. Only Claude says it,
  after checking; another agent that got a task by the user's switch writes
  its report and tells the user where it is, without switching back.
- When every item is ticked, verify: playtest, compare with the GDD, fix bugs,
  improve quality, and log it.
- Keep going without asking for confirmation between plan items. Ask only for
  real decisions that change the design, and for blockers (section 4).
