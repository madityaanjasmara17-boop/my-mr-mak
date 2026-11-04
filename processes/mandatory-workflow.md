# Mandatory workflow (every agent, every project)

These rules override any default habit. They apply to Claude Code, Codex,
Antigravity/Gemini, OpenCode, Kimi and Command Code alike. A short request does not shorten
the workflow: "make a GDD for a war game" still means all five documents below,
complete, with real images.

**Roles ([agent-roles.md](agent-roles.md)).** Claude plans, writes the
prompts, checks results, does Blender, animation and Roblox, and is the only
agent that reports the final result and ends the work. Gemini (Antigravity
IDE) does the long browser generation work; when its tasks are done, or it is
blocked, it **must** hand back to Claude — never stop or go idle. Hand work over with
`/switch <agent> "<title>" <task>` (`node scripts/switch.mjs …`).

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
- Do not explore, list or read other repository files unless the user asks
  (for example by attaching a file) or the current plan item needs that exact
  file. Never read the whole repository "to get context".
- When the context window passes 70%, Mr. Mak asks for a handoff and opens a
  fresh chat that reads only the handoff, the plan and the log. Write the
  handoff completely so nothing has to be re-read.

## 3. Generation tools — fixed routes

Use these services in a **signed-in browser the agent can drive**. Never drive
them through a terminal, curl, a headless browser or an API wrapper: that loses
the user's sign-in.

- **Claude Code chat** (New chat → Claude Code, or `Start Mr. Mak IDE.cmd`) with
  Claude in Chrome (Settings → Claude in Chrome): the user's **own Chrome** with
  its existing sign-ins. Mr. Mak opens Chrome when the chat starts; if the
  extension still is not connected, reply `BLOCKED:` and stop. This is the
  default route.
- **Antigravity IDE chat** (New chat → Antigravity IDE):
  the agent uses the IDE's browser tool. The user signs in to Google Flow and
  ElevenLabs once in that browser window; it stays signed in.
- A terminal chat without browser control (Antigravity CLI, Codex, OpenCode,
  Kimi, Command Code) cannot generate there: reply `BLOCKED: this chat has no browser — open
  it as an Antigravity IDE chat` and stop.

| Need | Where | How |
| --- | --- | --- |
| Images (concepts, NPCs, props, maps, UI, modeling references) | Google Flow — https://labs.google/fx/tools/flow | Write every prompt first as **numbered batch messages** (`Image 1: …`, `Image 2: …`, … all items in one message, no limit, all reference images attached and named by file); one tab; download into the card folder (`visuals/`) |
| 3D models | **Blender only**, built by hand in the open app | One part at a time ([blender-detail-parts](../.agents/skills/blender-detail-parts/SKILL.md)). No image-to-3D service |
| Animation | **Blender only**, keyed by hand | [animation-pipeline.md](animation-pipeline.md). No video, no mocap |
| Sound effects, voices, music | ElevenLabs — https://elevenlabs.io | Generate all sounds in one session; download into `assets/audio/` |

How every asset is made is in [asset-pipeline.md](asset-pipeline.md). Follow
it step by step:

1. Claude writes the image prompts, grouped into numbered batch messages
   (`Image 1: …`, `Image 2: …`), never one prompt per message, and sends them
   to Gemini with `/switch`.
2. Gemini makes the images in Flow, several per message: **front view, T-pose**
   first, then whatever other views or close-ups the brief asks for, saved in
   the card.
3. Claude checks the images and writes each asset's part list.
4. Claude models every asset in Blender **one part at a time, without being
   told**: base body without clothes, hair or eyes → underwear → each garment →
   shoes → eyes → hair → each accessory. Shape is checked with the reference
   behind the model; **details are compared beside the model at the same
   angle**, because a reference behind the model is hidden by it. An unclear
   image is never guessed: Claude asks Flow for that view or close-up.
5. Claude rigs the model in Blender, keys every animation by hand, looks at the
   result and fixes what is not right, saves everything in
   `assets/<game>/<asset>/`, uploads with the API and inserts it into the Roblox
   Studio place that is open.

**Batch rule:** when two or more items need the same Flow step, submit all of
them, wait until every one is finished and checked, then move all of them to the
next step together. Google Flow: one tab (two tabs triggered "unusual activity"),
and one message carries **all** the numbered items, no limit, one result per item
(verified with 2 images, 2026-10-30). Details:
[asset-pipeline.md](asset-pipeline.md), batch rule. Parts of one model in Blender
never go in a batch: one part, checked, then the next.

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

Other providers (Hunyuan 3D, Mixamo clips, Flow video, Motion2MixamoRig, fal.ai,
Higgsfield, procedural stand-ins) only when the user asks for them.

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
- the Chrome extension, Blender, Roblox Studio or an API key is not available;
- a permission is missing.

Reply with one line that starts with `BLOCKED:` and the reason, for example
`BLOCKED: Google Flow shows "no credits left" — top up or tell me to wait.`
Mr. Mak alerts the user on that line. A worker chat
(Gemini) writes the `BLOCKED:` line and then still switches back to Claude
with the blocker in its report, so Claude knows where the work stands.

## 5. Working time — do not stop early

Game projects take hours.

- Never say "done" while an execution plan item is unticked, code is untested,
  a model is missing or an animation is not in the engine. Only Claude says it,
  after checking; every other agent hands back with `/switch claude`.
- When every item is ticked, verify: playtest, compare with the GDD, fix bugs,
  improve quality, and log it.
- Keep going without asking for confirmation between plan items. Ask only for
  real decisions that change the design, and for blockers (section 4).
