# Mandatory workflow (every agent, every project)

These rules override any default habit. They apply to Claude Code, Codex,
Antigravity/Gemini, OpenCode and Kimi alike. A short request does not shorten
the workflow: "make a GDD for a war game" still means all five documents below,
complete, with real images.

## 1. The five documents — always all five

Every project has one Workspace card with these tabs, in this order:

| # | Tab | File | Must contain |
| --- | --- | --- | --- |
| 1 | GDD | `gdd.html` | Description: pitch, players, core loop, mechanics, progression, economy, controls, UI, audio direction, monetization, technical notes |
| 2 | Visuals & models | `visuals.html` | A generated image of **every** NPC, character, model, prop and key location, with its prompt; 3D previews and file paths when meshes exist |
| 3 | Execution log | `execution-log.md` | Newest entry first; one entry after **every** finished piece of work: time, what was done, files/assets, how it was checked, next step |
| 4 | Map blueprint | `map-blueprint.html` | Top-down map: zones, sizes/coordinates (studs for Roblox), spawns, paths, landmarks, NPC and prop placement |
| 5 | Execution plan | `execution-plan.md` | The whole plan from start to finish as `- [ ]` checklists by phase; tick `- [x]` only after the item works and was checked |

Create the card and all five files first:

```bash
node scripts/new-project-card.mjs --title "War Game" --group "War Game"
```

The script never overwrites existing files and adds only the missing tabs to
an existing card (`--id <card-id>`). Replace every `MRMAK-TODO` starter block
with real content. Mr. Mak shows "n/5 docs" on the card and its work guard keeps
reminding the agent until nothing is missing or unfinished.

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

- **Claude Code IDE chat** (New chat → Claude Code IDE, or `Start Mr. Mak IDE.cmd`):
  Claude Code fills an IDE window and uses the user's **own Chrome** with its
  existing sign-ins through Claude in Chrome. This is the default route.
- **Antigravity IDE chat** (New chat → Antigravity IDE):
  the agent uses the IDE's browser tool. The user signs in to Google Flow,
  Hunyuan 3D and ElevenLabs once in that browser window; it stays signed in.
- **Claude Code chat** with Claude in Chrome (Settings → Claude in Chrome): the
  user's own Chrome with its existing sign-ins. Mr. Mak opens Chrome when the
  chat starts; if the extension still is not connected, reply `BLOCKED:` and stop.
- A terminal chat without browser control (Antigravity CLI, Codex, OpenCode,
  Kimi) cannot generate there: reply `BLOCKED: this chat has no browser — open
  it as an Antigravity IDE chat` and stop.

| Need | Where | How |
| --- | --- | --- |
| Images (concepts, NPCs, props, maps, UI) and video for animation reference | Google Flow — https://labs.google/fx/tools/flow | Write every prompt first, then submit them all in one session; download into the card folder (`visuals/`) |
| 3D models | Hunyuan 3D — https://3d.hunyuan.tencent.com/creation | Queue **every** model at once (batch), not one by one; download GLB/FBX/OBJ into `assets/models/` |
| Sound effects, voices, music | ElevenLabs — https://elevenlabs.io | Generate all sounds in one session; download into `assets/audio/` |

Then:

1. **Animation:** rig and animate the downloaded models in Blender
   (`blender-game-animation` skill); export FBX per clip set.
2. **Roblox upload:** upload meshes, audio and images with the user's Open Cloud
   key (API keys button in Mr. Mak):
   `node scripts/roblox-upload.mjs --file assets/models/zombie.fbx --type Model --name "Zombie"`.
   Record every returned asset ID in the execution log.
3. **Finish in Roblox Studio** (Roblox Studio MCP): insert the assets, build the
   map from the blueprint, write the scripts, playtest.

Other providers (fal.ai, Higgsfield, procedural stand-ins) only when the user
asks for them.

## 4. Blockers: tell the user and stop

If any of these happens, stop at once and tell the user in one or two short
sentences what is needed. **Do not look for an alternative** (another site,
another model, placeholder art, a terminal workaround) unless the user asks:

- generation credits, tokens or quota are used up;
- a site needs a sign-in, a captcha, a verification or a payment;
- the Chrome extension, Blender, Roblox Studio or an API key is not available;
- a permission is missing.

Reply with one line that starts with `BLOCKED:` and the reason, for example
`BLOCKED: Hunyuan 3D shows "no credits left" — top up or tell me to wait.`
Mr. Mak's work guard pauses on that line and alerts the user.

## 5. Working time — do not stop early

Game projects take hours. Mr. Mak's work guard sets a minimum per chat
(default 2 hours; 3 hours or more when 3D generation and animation are
involved) and tells an agent that stops early to continue.

- Never say "done" while an execution plan item is unticked, code is untested,
  a model is missing or an animation is not in the engine.
- When every item is ticked, verify: playtest, compare with the GDD, fix bugs,
  improve quality, and log it.
- Keep going without asking for confirmation between plan items. Ask only for
  real decisions that change the design, and for blockers (section 4).
