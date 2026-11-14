# Mandatory workflow (every agent, every project)

These rules override any default habit. They apply to Claude Code, Codex,
Antigravity/Gemini, OpenCode, Kimi and Command Code alike. A short request does not shorten
the workflow: "make a GDD for a war game" still means all five documents below,
complete, with real images.

**Roles ([agent-roles.md](agent-roles.md)).** Claude plans, writes the
prompts, makes the Flow images itself in AdFree Browser, checks results, does
Blender, animation and Roblox, and is the only agent that reports the final
result and ends the work. **No agent switches work to another agent by itself**
— only when the user tells it to (`node scripts/switch.mjs …`, once, for that
task).

## 1. The five documents — always all five

Every project has one Workspace card with these tabs, in this order:

| # | Tab | File | Must contain |
| --- | --- | --- | --- |
| 1 | GDD | `gdd.html` | Description: pitch, players, core loop, mechanics, **tutorial for new players**, progression, economy, controls, UI, audio direction, monetization, technical notes |
| 2 | Visuals & models | `visuals.html` | A generated image of **every** NPC, character, model, prop and key location, with its prompt; 3D previews and file paths when meshes exist |
| 3 | Execution log | `execution-log.md` | Newest entry first; one entry after **every** finished piece of work: time, what was done, files/assets, how it was checked, next step |
| 4 | Map blueprint | `map-blueprint.html` | Top-down map: zones, sizes/coordinates (studs for Roblox), spawns, paths, landmarks, NPC and prop placement |
| 5 | Execution plan | `execution-plan.md` | The whole plan from start to finish as `- [ ]` checklists by phase; tick `- [x]` only after the item works and was checked |

**Every game has a tutorial for new players, in any genre and on any engine, even
when nobody asks for it.** The player learns the core loop by doing it in the real
game, one step at a time, and a returning player never sees it again.

Create the card and all five files first:

```bash
node scripts/new-project-card.mjs --title "War Game" --group "War Game"
```

The script never overwrites existing files and adds only the missing tabs to
an existing card (`--id <card-id>`). Replace every `MRMAK-TODO` starter block
with real content. Mr. Mak shows "n/5 docs" on the card until nothing is
missing or unfinished.

Update the execution log **every time** something is finished — not at the end.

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
| Images (concepts, NPCs, props, maps, UI, modeling references) | Google Flow — https://labs.google/fx/tools/flow | Write every prompt first as **numbered batch messages** (`Image 1: …`, `Image 2: …`, … at most 24 items in one message, the rest in the next message, all reference images attached and named by file); one tab; download into the card folder (`visuals/`) |
| 3D models, **detailed** (characters, creatures, animals, statues, sculpted props) | **AI 3D**: Hyper3D (Rodin), run by Claude (Hunyuan 3D only when the user names it) | **Production mode** for many Roblox characters/NPCs and props Studio cannot make (*gentong*, trees): hyper3d MCP only, `Gen-2.5-High`, clean light Quad topology, rig and animation in Blender. **Detail mode** for hero characters: website or MCP (MCP only and the rig in Blender once the user has told Claude to separate the parts): four views per model (front, back, left, right) at Extreme High, from **one numbered model list** (`Model 1: <images> → <file>`): every model started one after the other without waiting, then split into parts and rigged down to every bone by Hyper3D's agent with part and bone prompts written for that character, saved into the card's `3d/`; then checked and fixed in Blender ([asset-pipeline.md](asset-pipeline.md) step 4A) |
| **The Roblox world** (maps, terrain, roads, buildings, houses, rooms, obbies) | **Roblox Studio**, built by Claude in the open place | Blockout first, then piece by piece ([asset-pipeline.md](asset-pipeline.md) step 4C) |
| 3D models, **exact or hard for AI 3D** (bottle, furniture with curves, weapons, cars, curved building pieces; plain props Parts can make are built in Studio) | **Blender**, built by hand in the open app | One part at a time ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)) |
| Which of the three makes an asset or task | [hyper3d-blender-studio-router](../.agents/skills/hyper3d-blender-studio-router/SKILL.md) | Decided without being told, one `asset · tool · reason` line per item in the plan |
| Animation | **Blender only**, keyed by hand | [animation-pipeline.md](animation-pipeline.md). No video, no mocap |
| Songs, music, sound effects, ambience, UI sounds | ElevenLabs **API only** — `npm run voices` ([elevenlabs-api](../.agents/skills/elevenlabs-api/SKILL.md)), never the website | sfx and music by prompt, into `assets/<game>/audio/`; API keys rotate by themselves, used-up keys come back on the 1st |
| Character voices (dialogue, NPC lines, barks, mascot lines) | **MiniMax Audio website** — https://www.minimax.io/audio, live in AdFree Browser, **never an API** | Emotion, sound tags and pauses per line, one take per character cut into lines ([game-audio-workflow](../.agents/skills/game-audio-workflow/SKILL.md), Mak Buddy: [mak-buddy-voice](../.agents/skills/mak-buddy-voice/SKILL.md)). **Not for films/anime made in Google Vids**: the lines are spoken in the Vids clips (Omni, 1080p, Lanskap) and that original sound is kept and joined into one film ([blender-flow-vids-director](../.agents/skills/blender-flow-vids-director/SKILL.md)) |

How every asset is made is in [asset-pipeline.md](asset-pipeline.md). Follow
it step by step:

1. Claude writes the image prompts, grouped into numbered batch messages
   (`Image 1: …`, `Image 2: …`), never one prompt per message.
2. Claude makes the images itself in Flow, in AdFree Browser, several per message: **front view, T-pose**
   first, then whatever other views or close-ups the brief asks for, saved in
   the card.
3. Claude checks the images and, **without being told**, picks each asset's
   route ([asset-pipeline.md](asset-pipeline.md), "Which route"): **detailed →
   AI 3D in Hyper3D**, **the Roblox world → Studio**, **simple or hard for AI
   3D → Blender**. It writes the numbered model list for the AI 3D assets, the
   part list for the Blender assets and the piece list for the Studio world.
4. **AI 3D:** Claude starts every AI 3D model in Hyper3D. Production mode
   (many Roblox NPCs, props Studio cannot make): MCP only, `Gen-2.5-High`, clean
   light Quad topology, rigged and animated in Blender. Detail mode (hero
   characters): four views at Extreme High / High, then Hyper3D's agent splits
   it into parts and rigs it down to every bone, each prompt written for that
   character — or, once the user has told Claude to separate the parts, MCP
   only and the rig in Blender.
   **Blender:** while those jobs run Claude models every Blender asset **one part at
   a time**: a character base body without clothes, hair or eyes → underwear →
   each garment → shoes → eyes → hair → each accessory; a car body → wheels →
   windows → …. **Studio:** Claude builds the map and every building in the
   open place, blockout first, then floor → walls → roof → doors → windows → ….
   Shape is checked with the reference behind the model; **details are
   compared beside the model at the same angle**, because a reference behind
   the model is hidden by it. An unclear image is never guessed: Claude asks
   Flow for that view or close-up.
5. Claude imports every AI 3D model into Blender, compares each detail beside
   the reference at the same angle and fixes it there (a model still broken
   after one regenerate goes to Blender, part by part).
6. Claude rigs the model in Blender (a Hyper3D model keeps its Hyper3D rig,
   checked and fixed in Blender), keys every animation by hand, looks at the
   result and fixes what is not right, saves everything in
   `assets/<game>/<asset>/`, uploads with the API and inserts it into the Roblox
   Studio place that is open.

**Batch rule:** when two or more items need the same Flow step, submit all of
them, wait until every one is finished and checked, then move all of them to the
next step together. Google Flow: one tab (two tabs triggered "unusual activity"),
and one message carries **up to 24** numbered items, the rest in the next message,
one result per item (verified with 2 images, 2026-10-30). Details:
[asset-pipeline.md](asset-pipeline.md), batch rule. Hyper3D: every model of
the list started at once, then waited for together. Parts of one model in Blender never go in
a batch: one part, checked, then the next.

Then:

1. **Roblox upload:** upload meshes, audio and images with the user's Open Cloud
   key (API keys button in Mr. Mak):
   `node scripts/roblox-upload.mjs --file assets/<game>/zombie/zombie.fbx --type Model --name "Zombie"`.
   Record every returned asset ID in `assets/<game>/roblox-ids.md` and the
   execution log.
2. **Into the open Roblox Studio** (Roblox Studio MCP): insert every uploaded
   asset into the Workspace of the place that is open now, build the map from
   the blueprint, write the scripts, playtest.
3. **Roblox games ([roblox-gdd-ship](../.agents/skills/roblox-gdd-ship/SKILL.md)),
   always, without being asked:** the GDD has no lobby, menu or anything else the
   user did not ask for, and the player is playing the moment they join, with new
   players going through the tutorial while already playing. Every game has an admin
   panel that works only in Studio and never ships. The agent then does
   the whole release itself: game passes, developer products, regional pricing on
   every item, publish, icon, thumbnails and going public, until every check passes.

Other providers (other AI 3D generators, Mixamo clips, Flow video,
Motion2MixamoRig, fal.ai, Higgsfield, procedural stand-ins) only when the user
asks for them.

**Blender: always the open app.** Every Blender step (modeling, import,
rigging, animation, fixes, checks) runs in the Blender the user has open,
through the Blender MCP live tools (`execute_blender_code`,
`get_screenshot_of_window_as_image`, …). The agent looks at the viewport after
each change and fixes what it sees; the user can watch and correct. Never use
the `*_for_cli` tools and never run `blender`/`blender.exe` (`-b`,
`--background`, `--python`) from a terminal: a headless Blender works blind
and the user sees nothing. Start each Blender task with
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
