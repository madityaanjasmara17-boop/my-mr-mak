# Changelog

## Unreleased (update fork)

- Claude Code, Antigravity CLI and OpenCode CLI installed from winget (the user's request, 2026-11-23): `Anthropic.ClaudeCode` 2.1.330 (`claude`), `Google.AntigravityCLI` 1.5.14 (`agy`) and `Anomaly.OpenCode` 2.3.2 (`opencode`), all portable packages, so no Node.js install was needed. A portable winget package puts its executable in its own `Microsoft\WinGet\Packages\<id>` folder and only adds that folder to the **user** PATH, which a service that is already running never sees; `commandSearchRoots` in `platform.mjs` now also searches those package folders, so a newly installed CLI is detected without restarting the app. The flags Mr. Mak passes were checked against each CLI's own help.

- Every CLI installed through its desktop app is now detected (the user's report, 2026-11-23: all agents showed "Not installed"). Claude Desktop, the Codex app, OpenCode and Command Code each ship a private CLI build and never add it to PATH, so `resolveCommand` found none of them. `bundledCli` in `platform.mjs` now locates those builds (highest Claude version, newest Codex build, installed OpenCode app before a staged `*.update-*` copy, Command Code's `dist/index.mjs` on the running Node) and `agentCommand` in `agents.mjs` uses it for the inventory and for launching a chat, so detection and execution agree. A native `.exe` is started directly instead of through PowerShell. Kimi and Antigravity CLI stay unlisted because they are genuinely not installed. Files: `desktop/service/platform.mjs`, `agents.mjs`, `opencode.mjs`; tests in `desktop/service/test/platform.test.mjs`, `quick-actions.test.mjs`, `opencode.test.mjs`.

- An anime is tracked on three animation cards (the user's rule, 2026-11-20). The **series** card keeps all eight documents; an **episode** card is opened when that episode is opened and carries characters & roles, the episode itself (its cut list, cast and status), cast & voices, log and plan; a **voices** card is opened once with the series and carries characters & roles, cast & voices, log and plan. All three stay `cardType: animation`, so their tabs behave like every animation card made before them, and a new `scope` (`cardScope`, default `series`) says which of the type's documents the card carries. `node scripts/anime-cards.mjs --series "<anime>" --start` makes the series and voices cards, `--episode <n>` makes the card for one episode (reusing a card already made for it, whatever id it got), and `node scripts/new-project-card.mjs --scope episode|voices|series` makes one card on its own and refuses to repurpose a card that already has another scope. Files: `desktop/service/project-card.mjs` (`ANIMATION_SCOPES`, `cardScopeOf`, scope-aware `documentsFor`, `checkProjectCard` and `scaffoldProjectCard`), `scripts/new-project-card.mjs`, `scripts/anime-cards.mjs`, `server.mjs`, `src/types.ts`, `mandatory-workflow.md` ("An anime's three cards"), AGENTS.md, `anime-series-adaptation`, `anime-director`, `workspace-authoring`; test in `desktop/service/test/workflow.test.mjs`.

- Three Workspace card types, and the type decides the documents (the user's rule, 2026-11-20). **game** keeps the GDD set (GDD, visuals & models, execution log, map blueprint, execution plan). **animation** is for a novel, manga or anime: characters and their roles in order main → supporting → recurring, novel, manga and anime tabs that each open with their **arc, episode and title index before the work**, the series bible, execution log, execution plan, and a **cast & voices** tab whose sample per character is **the first voice that character had in the first generated video** (kept as it is, never re-made or swapped, so voices never drift). **other** is for everything that is neither — learning a skill, reading a link the user gave, a one-off task — with notes, sources, execution log and execution plan. The agent sets the type itself from the **first message** when the user does not name one (`detectCardType`, never a guess in favour of game) and may change it later with `--type`, a PATCH `cardType` or the **Card type** row in the card's menu; changing it adds that type's missing documents and keeps every existing tab. `node scripts/new-project-card.mjs` takes `--type` and `--request "<first message>"`, the desktop badge reads "n/total docs · type", and cards made before types existed are `game`. **Skills follow the card type**: every `SKILL.md` now declares `card-type: game`, `animation`, `other` or `any` (88 skills), a card only uses its own type plus `any`, and `npm run skills:list -- --type <type>` / `npm run skills:check` read and validate them (`scripts/skills.mjs`, checked in `npm run test:template`). Documents and code: `processes/mandatory-workflow.md` §1 and §1a, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `agent-roles.md`, `coordinator.md`, `workspace-authoring`, `anime-series-adaptation`, `anime-director`, `desktop/service/project-card.mjs`, `workspace.mjs`, `server.mjs`, `Workflow.tsx`.

- `ui-taste` is now a research-backed anti-slop gate (2026-11-18). It has three tiers (Floor, never ship; Reflex, a default that needs a written reason; Finish, craft detail), a mandatory quality floor (contrast, keyboard, focus, targets, forms, states, responsive, real facts, no dark patterns), four design modes (persuade, operate, read, experience), and an expanded catalogue of the 2025-26 model defaults: cream + serif + terracotta, dark + acid green, broadsheet, SaaS card kit, eyebrow labels, tracked caps, badge above the headline, numbered labels without a sequence, side-tab cards, hairline plus wide shadow, hard offset shadows, radial halos, pulsing dots, blinking cursors, marquees, bounce easing, animated layout properties, `transition: all`, disabled zoom and invented proof. `scripts/slop-audit.mjs` detects those and supports a reasoned in-place waiver (`slop-ignore: <rule>`); the critique adds a floor pass, a category-shelf test, an AI-article test and a fresh-eyes review. Sources: Anthropic frontend-design, Vercel Web Interface Guidelines, Hallmark, Impeccable, WCAG 2.2 and WAI-ARIA APG. The example now uses Instrument Sans and a clean audit. Google Antigravity reads the same `.agents/skills` folder, and the skill is also installed globally at `~/.gemini/config/skills/ui-taste`; `docs/skills.md` explains both locations.

- Hyper3D is MCP only (the user's rule, 2026-11-16): every Hyper3D step — generate, BANG split, retexture, rigging — runs through the **hyper3d MCP** (or the REST API for a script), and **hyper3d.ai is forbidden**. It is never opened in AdFree Browser or any other browser, not for a texture option (PBR Temperature 7, 8K, Face Restore, T/A pose), not to check a result, not for WorldGen. What only the website has (WorldGen, Partial Edit/Refine/Modify, ChatAvatar, OmniCraft Mesh Editor, the Skeleton tab) is unavailable: say so and use Blender (sculpt, texture, rig) or Roblox Studio/Blender (scenes); a website-only setting is skipped and written in the execution log, with colour and roughness fixed in Blender. MCP not connected → `BLOCKED: hyper3d MCP is not connected`. `hyper3d-blender-studio-router` (new hard rule and both mode rows), `hyper3d` (access, routing, workflows, WorldGen), `asset-pipeline.md` step 4A, `adfree-live.md`, `mandatory-workflow.md`, `3d-production-routing`, `deepseek-harness.md` (dsh has no website fallback), AGENTS.md and CLAUDE.md follow.

- Hyper3D texture settings (the user's rule, 2026-11-13; **superseded 2026-11-16: Hyper3D is MCP only and the website is never opened, so the four website-only settings are skipped and logged**): every model is coloured with PBR Temperature 7, 8K, Face Restore on, De-Light on and the T/A pose button on. The hyper3d MCP only has De-Light, so at that time the generate step ran on hyper3d.ai in AdFree Browser with every option set and checked before Generate, until the MCP offers them; the split and rig steps stay on the MCP. Router §3, `asset-pipeline.md` step 4A and `adfree-live.md` follow.

- Hyper3D route changed (the user's rule, 2026-11-13): every Hyper3D model is made from four views (front, back, left, right, one image each, made in Flow with the approved front as reference) at Extreme High (the tool's highest tier, logged, while the hyper3d MCP has no Extreme High) and maximum faces, then split into parts by Hyper3D's agent (`rodin_generate_bang`, a short part prompt such as hair, head, hands, body, legs, skirt, shoes: only the big pieces, one or two words each, no small details and never left and right, because a long prompt made parts go missing) and rigged down to every bone (`rodin_generate_rigging`, custom skeleton with a bone prompt for the whole body, jaw and mouth, eyes and eyelids, brows, hair chains, skirt, tail …). Both prompts are written for each character from its views; the router gives examples for a schoolgirl, a *pocong*, a zombie dog and a knight, never a template. Blender checks and fixes the rig and weights and keys the animations by hand on it. `hyper3d-blender-studio-router` §3, `asset-pipeline.md` (four-view Flow message, model list with part and bone prompts, step 4A, step 5 import, 6.1 rig, saved files), `animation-pipeline.md`, `mandatory-workflow.md`, AGENTS.md and `3d-production-routing` follow.

- Three workspace tools. `npm run doctor` checks every connection an agent depends on and says how to fix it: each MCP server from `~/.claude.json` and `.mcp.json` is started once and asked for its tools (missing folders such as an old `mcp-generator-web` path are caught before starting; Blender and Roblox Studio get a live probe), AdFree Browser is checked without opening it, Roblox, ElevenLabs, Colab and Drive keys and accounts are counted (never printed), plus Node, uv, Git and `node_modules`; `--quick`, `--only`, `--json`. `npm run assets` is the asset tracker: it finds every project's assets (route lines in the plan, `visuals/<asset>/`, `3d/`, `review/`, `assets/<game>/`, `roblox-ids.md`), keeps their pipeline status in `workspace/<card>/assets.json` (Ref → Model → Check → Rig → Anim → Export → Roblox; `set`, `add`, `list`) and rebuilds a new Asset Tracker card, a production board with one seven-station rail per asset, the busiest stage per project, filters by route and the evidence files per stage. `npm run tidy` lists Blender `.blend1` backups, empty files, fake images, duplicate files and root screenshots and, with `--apply`, sends them to the Recycle Bin; git-tracked files and `.env` are never touched. `asset-pipeline.md` has a new "Asset tracker and checks" section; tests in `scripts/test/asset-tracker.test.mjs` (`npm run test:tools`).

- New skill `ui-taste` (also `/ui-taste` for Claude and Command Code) because the agents' interfaces looked generic. Every UI now starts with a written brief (direction, three feeling words, real reference products, type, colour tokens, shape, one signature element, banned defaults), follows craft rules with concrete numbers, passes `scripts/slop-audit.mjs` (flags default-only fonts, purple/indigo gradients, gradient text, emoji icons, buzzword copy, lorem ipsum, missing focus and reduced-motion styles, token sprawl, glass and big radii everywhere, the cream + serif default) and gets at least two render-and-critique rounds at 1440 and 375 px against a ten-axis rubric. References: anti-slop catalogue, craft rules, ten design directions with palettes and Google Fonts, critique rubric, and a before/after Klip Studio example. The user's reactions are kept in `knowledge/ui-taste.md`. AGENTS.md, CLAUDE.md and `docs/skills.md` point to it.

- Switching only on the user's command (the user's rule, 2026-11-12). The `/switch` skill is removed (`.claude/commands/switch.md`, `.commandcode/commands/switch.md`, `.agents/workflows/switch.md`); `scripts/switch.mjs` and Mr. Mak's own `/switch` stay. Claude no longer sends image prompts to Gemini: it makes the Flow images (and Hunyuan 3D when named, Google Vids segments) itself in AdFree Browser. No agent hands work to another by itself — not to send prompts, ask for fixes, report or when blocked — only when the user says to switch. A switched chat's brief now tells a worker to write its report and tell the user where it is, and to hand back to Claude only on the user's word. CLAUDE.md, AGENTS.md, GEMINI.md, `agent-roles.md`, `mandatory-workflow.md`, `asset-pipeline.md`, the Blender, Hyper3D router, Flow-Vids and Roblox release skills and `director.mjs flow-brief` follow.

- New skill `hyper3d-blender-studio-router` (also `/hyper3d-blender-studio-router` for Claude and Command Code): decides per asset or task which tool makes it, without being told. Roblox Studio makes the world (maps, terrain, buildings, rooms, roads, obbies, lighting, gameplay objects, scripts, UI); Blender makes every animation and rig, simple or precise props, vehicles and curved building pieces, and checks and fixes every AI 3D model; Hyper3D (Rodin, through the hyper3d MCP) makes detailed organic models (characters, creatures, statues). Each item gets a `asset · tool · reason` line in the plan, every route ends in the open Studio place, and `3d-production-routing` points to it. The project rules follow: CLAUDE.md, AGENTS.md, GEMINI.md, `mandatory-workflow.md`, `asset-pipeline.md` (new step 4A in Hyper3D by Claude, new step 4C for the Studio world, Hunyuan 3D kept as step 4A-H only when the user names it), `agent-roles.md`, `adfree-live.md` and the Blender skills that named the old routes.

- Audio routes split by kind: songs, music, sound effects, ambience and UI sounds go through the ElevenLabs API (`npm run voices -- sfx|music`, `elevenlabs-api`); every character voice (dialogue, NPC lines, barks, mascot lines) is made by the agent on the MiniMax Audio website in AdFree Browser, never an API. `game-audio-workflow` has a new "Character voices" section for games, `mak-buddy-voice` and `elevenlabs-api` point at each other, and `split-voice.mjs` takes `--out <dir>` (with `--script` or `--keys`) to cut any character's take into lines without a Mak Buddy `character.json`. Mandatory workflow table, AGENTS.md, GEMINI.md, agent roles, the execution-plan template and the desktop hints follow.

- Every AI now works live in the user's own **AdFree Browser** instead of Chrome. New `mrmak-adfree` MCP tools and `node scripts/adfree.mjs` (same commands as before: open, snapshot, click, type, upload, save, ...) speak to AdFree Browser's local control API (127.0.0.1 with the token in `%APPDATA%adfree-browsermcp.json`) and add refs, upload through a site's upload button without the file window, saving files with the user's sign-in (other sites through a background tab), hover, drag and key combos on top of its eval command. Claude Code gets the tools from `.mcp.json`; the other AIs are registered at start-up, and their old `mrmak-chrome` and `chrome-devtools` entries are removed. Colab (`colab-connect.mjs`, `colab-accounts.mjs`) and the Drive login open in AdFree Browser. The Mr. Mak Chrome Bridge (extension, native host, `scripts/chrome.mjs`), the `chrome-devtools` server and the Claude in Chrome setting are removed; skill `chrome-live` is now `adfree-live` and `processes/chrome-live.md` is now `processes/adfree-live.md`.

- Chat History survives a freeze or forced restart. JSON state is flushed to the disk before it replaces the old file, so a power cut can no longer leave an empty or NUL-filled `sessions.json` that then read as "no chats" and was saved over. `sessions.json` and `settings.json` also keep a `.bak` copy; a damaged file falls back to it and is kept aside as `sessions.damaged-<time>.json`. Chats whose History entry is still lost come back from their saved screens at start-up (`session-recovery.mjs`), closed, with the name, agent, folder and native conversation the screen, an old `sessions.backup-*.json` or the Claude Code transcript gives.
- Deleting a chat removes all its files (saved screen, OpenCode and Antigravity records, IDE briefs and workspaces, /switch link) and records it in `deleted-chats.json`, so a file Windows kept locked never brings it back. Deleting a project also deletes the chats of its group whatever the letter case, chats working inside its folders, and the `projects/` and `assets/` folders its chats worked in (unless a chat of another group uses them), and drops it from pinned projects and the collapsed-group list. The delete dialog shows the chat checkbox whenever such chats exist.

- New skill `blender-flow-vids-director` (also `/blender-flow-vids-director` for Claude and Command Code): a long video scene from Blender blocking to Google Vids. `blocking_scene.py` builds a new `BLK_<scene>` scene from `plan.json` (flat-matte room and props, BLACK main / WHITE second / YELLOW NPC or key-object blocks, camera on its own Bezier rail tracking an Empty on a separate rail) and renders frame 1 and one blocking clip per 5-8 s segment to `mr_mak/temp_disposable/`, plus `blocking_timeline.json` and a reusable room master. `director.mjs` reuses vault sheets and rooms to skip Google Flow (`check-assets`), writes the Flow batch for what is missing (`flow-brief`: environment master from the layout frame, 3-panel character sheet on #808080), writes the per-segment Vids prompts with a verbatim Master Environment & Lighting Lock and end-frame hooks (`prompts`), and cleans up (`cleanup`: keepers to `mr_mak/assets_vault/`, disposables deleted, dry run first). `chain_frame.py` saves each accepted segment's last frame as the next start frame in Blender, without ffmpeg.

- Colab AIs no longer send results to Google Drive by themselves. The Drive cell (`drive-history`, `_kirim`, `simpan_ke_drive`, Colab Secrets `GDRIVE_*`) is removed from `colab-ai-setup`; the new first cell in `references/result-history.md` records every result in `/content/riwayat/` inside the runtime (`catat_hasil`), and the user picks which ones to download (`tampilkan_riwayat()`, `unduh_riwayat([...])`, or a Riwayat tab with a ZIP download in the Gradio UI). Agents never choose or download results for the user, except an output a calling skill needs for its next step. The `gdrive` MCP stays, used only when the user asks.

- New Colab AI `tools/colab/ai-video`: long, consistent video from character photos on a free Colab T4 (Wan2.1-VACE-1.3B, Apache-2.0, with the Self-Forcing 4-step LoRA). Each ±5 s clip continues from the last frames of the previous one with the character photos (1-4 angles, name taken from the file name and editable under the photo) as references, with colour matching at every join; a script line is a scene, and clips are generated until the total duration is reached (for example 24 minutes). Every clip goes to `MyDrive/Mr-Mak-Colab/ai-video/` the moment it exists, the project state lives in `proyek/<name>/` so a dropped runtime resumes from the last clip, and all clips are joined into one MP4. The text encoder runs in a separate process so the 15 GB T4 keeps its memory for the video. `open_colab_browser_connection` opens Colab with the Google account of a Colab tab the user already has open (`authuser`), or `COLAB_AUTHUSER`.

- Colab GPU account rotation: new skill `colab-gpu-rotation` and `scripts/colab-accounts.mjs`. When Colab's GPU usage limit hits one Google account, it is written to a limit log (`%USERPROFILE%\.mrmak\colab\`) and the work moves to the next account in the user's list; `open_colab_browser_connection` opens Colab with that account. Accounts in use are skipped so a running session is never disturbed: before opening Colab the Colab tabs in the user's Chrome are read, and an account with another agent's colab-mcp page, a notebook with a running or starting runtime (the user's own work), or a pick by another agent in the last 60 seconds is passed over; when none is free Colab is not opened. Colab's "too many sessions" also moves on, without a limit entry. `close-tabs` closes only colab-mcp pages, never the user's notebooks. An account leaves the log and is usable again once 24 hours have passed in real time: limits are stored as UTC moments from an internet clock (HTTP `Date` of Google and Cloudflare) and checked against it again, never against uptime or timers, so the time keeps running while the laptop is off. The colab hook spots the limit message in Colab results and prunes expired limits after every colab-mcp call. A single limited account is no longer a blocker in `colab-ai-setup`; only all accounts limited is.

- Google Drive for every agent: new `gdrive` MCP server (`scripts/gdrive.mjs`, also a terminal command) on the Drive API v3 with the user's own OAuth client, set up in their Chrome. It lists, searches, uploads local files straight from disk (images, video, .glb, any type) and downloads. A Google API key cannot write to Drive, so it is not used.
- Colab AIs send every generated result to `MyDrive/Mr-Mak-Colab/<name>/hasil/` the moment it is made, including results from a Gradio button (which never finishes a cell, so the old after-cell auto-save missed them): the Drive cell is now the first code cell, every generate function calls `_kirim([...])`, and the UI shows where each result went. The notebooks upload through the Google Drive API with the same "Mr. Mak Drive" OAuth client as the `gdrive` MCP, read from Colab Secrets `GDRIVE_CLIENT_ID`, `GDRIVE_CLIENT_SECRET`, `GDRIVE_REFRESH_TOKEN` (`node scripts/gdrive.mjs colab-secrets` prints them for the user to paste), and nothing else: there is no `drive.mount` fallback, so results from every Colab account land in one Drive, and a missing Secret or expired token stops the Drive cell with the fix instead. Applied to `tools/colab/ai-3d` and `tools/colab/ai-gambar 20b`; `colab-ai-setup` and its `drive-history` and `colab-notebook` references describe it and the gdrive check.

- Every skill now runs its AI models in Google Colab: any step that runs a model ourselves (Whisper transcription and dictation, SAM2, depth, pose or mocap extraction, background removal, upscaling, open TTS or voice clone, open image, video or 3D weights, local LLMs) goes through `colab-ai-setup` in the user's Colab, with the notebook kept in `tools/colab/<name>/`, instead of a local pip, venv, CUDA build, Ollama or Pinokio install. Updated `voice-dictation-setup` (model served from Colab, small client on the computer), `video-watch`, `img2threejs` (vision adapters), `image-reference-workflow`, `character-sheet-pipeline`, `materials-to-game`, `motion-reference-workflow`, `game-audio-workflow`, `fal-ai-generation`, `higgsfield-workflow` and `3d-production-routing`. Google Flow, Hunyuan 3D, ElevenLabs and paid services the user picks stay as they are.

- 3D models take one of two routes, picked per asset without being told: **detailed** ones (characters, creatures, animals, statues, sculpted props) are made with AI 3D in Hunyuan 3D from the front image, then checked beside the reference and fixed in Blender; **simple** ones and those AI 3D cannot make well (bottle, *gentong*, barrel, crate, furniture, cars, houses, buildings, map pieces) are built in Blender one part at a time. An AI 3D model still broken after one regenerate goes to Blender. Animation stays keyed by hand in Blender (`processes/asset-pipeline.md`, "Which route").

- A new chat reads only the latest chat of its own group. A chat without a group, or the first chat of a new group, reads no earlier chat, instead of the latest chat in the same folder.

- Google Flow messages now carry at most 24 numbered items, because Flow refuses more at a time. A bigger step continues in the next message with the numbers running on (`Image 25: …`). This replaces the earlier "no limit" rule.
- Mr. Mak and new chats no longer open Chrome. Chrome opens only when an AI uses a browser tool and it is closed.
- Every AI works live in the user's own Chrome, with its sign-ins: new Mr. Mak Chrome Bridge (extension and native host), available as the `mrmak-chrome` MCP tools and as `node scripts/chrome.mjs` in any terminal. Mr. Mak registers it for Antigravity CLI and IDE, Codex, Command Code, Kimi, OpenCode and VS Code (Claude Code keeps Claude in Chrome and can use the command), and removes `chrome-devtools` from them, which started a separate automated Chrome that Google Flow flagged as unusual activity. The extension is added once by hand: `node scripts/chrome.mjs setup`. See `processes/chrome-live.md`.
- New skill `roblox-gdd-ship`: a Roblox GDD has no lobby, menu or anything else not asked for and the player is playing the moment they join, with a required tutorial that new players go through inside the real game; every game gets an admin panel that works only in Studio and is removed by a release gate before each publish; the agent does the whole release itself, with regional pricing on every pass and product, read back from Roblox. `scripts/roblox-release.mjs` handles passes, products, the experience page, publish and going public.
- Every 3D model is now built by hand in Blender and every animation keyed by hand: Hunyuan 3D, Flow videos and Motion2MixamoRig left the route and return only when the user asks. Google Flow stays for reference images (`processes/asset-pipeline.md`, `processes/animation-pipeline.md`).
- New skill `blender-detail-parts`: models are built one part at a time without being told (base body without clothes, hair or eyes, underwear, each garment, shoes, eyes, hair, each accessory), each checked before the next. The reference behind the model is for shape only; details are compared beside the model at the same angle (`detailkit.py`). An unclear image goes to Google Flow instead of being guessed.
- Delete a project with everything linked to it: card settings → Delete project… lists what goes — the card, its `workspace/<folder>`, same-named `projects/<id>` and `assets/<id>` folders (all to the Recycle Bin; a folder another card shares stays), its chat group and, unless unticked, that group's chats.
- Delete one card (tab) inside a project with the × on the tab; its file goes to the Recycle Bin unless another tab opens it.
- Generation goes in numbered batches instead of one prompt per message: Google Flow gets every item of a step in one message, with no limit (`Image 1: …`, `Image 2: …`; videos as `Video 1 — reference <file>: …` with every reference image attached and named by file), one result per item, missing or failed numbers resent alone. Hunyuan 3D works down one numbered model list (`Model 1: <image> → <file>`) and submits every model at once, with no parallel limit (`processes/asset-pipeline.md`, batch rule).
- Assets follow one simple route: a front-view T-pose image and one video per animation from it in Google Flow, Hunyuan 3D from that single image, then Mixamo rig, animation, fixes and the open Roblox Studio (`processes/asset-pipeline.md`). The Charakuru-style breakdown, four views and Hunyuan Studio steps are gone.
- Command Code is a chat agent (`command-code`; `cmd` would open Windows' cmd.exe), reachable with `/switch command-code`; it reads AGENTS.md, `.agents/skills` and `.commandcode/commands`, which `npm run skills:sync` now fills.
- Removed the work guard (minimum work time, "[Mr. Mak work guard]" reminders, the Work time chip and settings). Mr. Mak still hands a chat over to a fresh one when its context passes the auto-handoff share, and still alerts you when an agent replies `BLOCKED:` (`desktop/service/auto-handoff.mjs`).
- `/switch antigravity`: the Antigravity IDE window now gets the whole brief as the agent's first message and starts on it. The IDE helper (1.0.9) pastes it into the chat box with `antigravity.addContext`, which waits for the agent panel, and sends it with `antigravity.triggerSend`, trying again until the agent's conversation starts. The old `sendPromptToAgentPanel` reached only Antigravity's earlier panel, so the brief never arrived; the brief stays on the clipboard, with Send again if the agent never took it.
- `/switch <agent> "<title>" <task>` (`scripts/switch.mjs`, or typed in a Mr. Mak chat) hands a task to another agent in a new chat named after the title, with its role and the command to hand back. Roles, the asset decomposition pipeline (Hunyuan 3D Studio order), the four-view Google Flow procedure, the batch rule and the animation pipeline (Flow video → Motion2MixamoRig → Blender) are in `processes/`.
- Removed the Claude Code IDE chat (and the short-lived Claude app chat): Claude works in Mr. Mak's own Claude Code chat with Claude in Chrome. Saved chats of those kinds reopen as Claude Code chats, resuming their conversation when it exists; a default agent set to them becomes Claude Code. `Start Mr. Mak IDE.cmd` starts with Claude Code.
- Claude Code IDE chats: an IDE window (Antigravity IDE, else VS Code) shows only Claude Code, started with Claude in Chrome so generation uses the user's own signed-in Chrome; reopening resumes the same conversation. `Start Mr. Mak IDE.cmd` now makes it the default; `node scripts/start-mode.mjs gemini` picks Antigravity IDE instead. Switch to IDE moves a Claude Code terminal chat here.
- Terminal chats get a Switch to IDE button: the chat continues in Antigravity IDE in the same folder and group, and the terminal tab stays in History. New chat labels say which agents can use a browser (Antigravity CLI: none; Claude Code: your Chrome).
- Claude Code chats open Chrome when it is closed, so Claude in Chrome can connect and use the user's own signed-in Chrome.
- IDE chats: New chat → Antigravity IDE or VS Code opens the IDE with only the agent chat (no explorer, editors, terminal or status bar) through the bundled Mr. Mak IDE helper, with the brief on the clipboard. The tab stays in Mr. Mak for groups and History and reopens the IDE on Enter. `Start Mr. Mak IDE.cmd` makes Antigravity IDE the default for new chats. The IDE agent can use a browser, which terminal CLIs cannot.
- The update app runs from `app-update/` in the repository; `Start Mr. Mak.cmd` opens only that copy.
- Mandatory agent workflow (`processes/mandatory-workflow.md`, linked from AGENTS.md, CLAUDE.md and GEMINI.md): every project has five documents — GDD, visuals, execution log, map blueprint and execution plan — created with `scripts/new-project-card.mjs`. Workspace cards show an "n/5 docs" badge that adds missing documents.
- Fixed generation routes in the user's signed-in Chrome: Google Flow (images, video), Hunyuan 3D (all models in one batch), ElevenLabs (audio); Blender for animation; `scripts/roblox-upload.mjs` uploads through Roblox Open Cloud. Blockers end with a `BLOCKED:` line and a stop. Claude Code chats start with Claude in Chrome (Settings).
- Minimum work time per chat (default 2 hours): an agent that ends its turn early is told to continue with the next execution-plan item. It pauses on `BLOCKED:`, Ctrl+C or an open permission prompt.
- Context meter in the chat status bar. At 70% (configurable) the chat writes a handoff and a fresh chat continues in the same group with the remaining work time, reading only the handoff, plan and log.
- New Claude Code and Codex chats read a digest of the previous chat in their group instead of exploring the repository.
- Groups panel with search, Open all chats, rename and delete. Deleting a group can delete its chats too; project files stay. A Workspace card links one chat group and opens all of its chats.
- API keys panel (Workspace rail) stores keys in the repository `.env`; values are never shown again.

## 0.5.2 - 2026-10-18

- Group chat tabs with named, coloured headers. Drag or collapse a group, manage it from a tab's right-click menu, and find groups in History. Deleting a group keeps its chats. Pinned tabs retain their separate order.
- Add an optional Conversation view for Claude Code and Codex, with Markdown, images, attachments, dictation, local file previews, read aloud and command completion. Terminal remains available for native CLI controls. Double-click or press F2 to rename a tab.
- Answer CLI menus in Conversation with one-use approvals bound to the current process and full visible prompt. Changed commands, repeated submissions and changes during menu navigation are rejected.
- Edit sent Claude messages through its native rewind. Full message labels must match exactly; ambiguous shortened labels require choosing in the terminal.
- Clear sent command drafts before switching to Terminal, so returning to Conversation cannot restore a command that was already delivered.
- List recent projects in New chat, pin favourite folders and filter History by project. Paired phones can select listed folders. Optional fresh-chat suggestions save a handoff and continue with the same agent and permission settings.
- Read Codex 0.163 completed-item transcripts and follow native rewinds or `/new`. Use `--no-daemon` when supported so each terminal stays linked to its conversation. Show the active model and compact CLI/background-agent events.
- Mobile Terminal defaults to wrapping text, with Fit and Actual modes available. Add Workspace pull-to-refresh and Android Chrome/Edge back navigation. Preserve report positions without replaying a stale restore on fragment navigation.
- Improve macOS keyboard layouts, Option/Meta settings, clipboard, Retina drag/drop, downloads, Finder/Trash operations, recall shortcuts, CLI paths and process cleanup. Validate bundled Node and ad-hoc app signatures. Developer ID signing and notarization are not included.
- Improve macOS setup documentation and local voice installation. Preserve accented Whisper transcripts on Windows.
- Reset alternate-screen and mouse-capture modes before restarting a CLI; let Claude exit gracefully before the bounded hard-stop fallback.
- Accept quoted Windows installation paths when updating.
- Update five official GitHub Actions at verified commit pins. Keep release dependency jobs read-only, without persisted checkout credentials or automatic npm caching.

## 0.5.1 - 2026-10-14

- Add Antigravity CLI chats with Google sign-in, reasoning effort, per-chat native history recovery and MCP inventory. Install `agy` separately, then choose it in New chat. Model access remains controlled by Google.
- Harden release jobs: build with read-only tokens and no saved Git credentials, separate dependency checks from tag publication, pin Actions to full commit hashes and disable npm caches in release workflows. Dependabot tracks the pinned Actions.
- Update the optional img2threejs vision environment to Transformers 5.10.0. Pin Hugging Face model revisions and verify MediaPipe downloads with SHA-256, including cached files.
- Validate conversation IDs and voice coordinator chat options on the server. Read malformed HTML reports without repeated backtracking.
- Launch native Windows CLI executables directly, avoiding the encoded PowerShell wrapper that triggered the reported Norton block. Command scripts still use the full PowerShell path.
- Improve macOS support: native app/DMG packaging, Finder and Dock behavior, Command-key shortcuts, drag and drop, microphone permission and a bundled Node runtime. A login-shell timeout keeps launch responsive. CI archives retain executable permissions.
- Start Windows agent chats through the full PowerShell path, even when its folder is missing from PATH.
- Support CLI selection copy through OSC 52 after a foreground selection or Copy gesture. Background output and clipboard read requests are rejected.
- Add `Setup.ps1 -Mode Update` for source builds. Run it in an external PowerShell window; it waits for you to quit, preserves custom installation folders and restarts the same repository.
- Improve mobile navigation and reconnect after sleep. Keep independent chat, report tab and scroll positions, including after reload. A message can reference the current report without attaching its contents.
- Preview and download shared conversation images and videos through paired, scoped access. Images support zoom and pan. Recent activity starts collapsed.
- Add optional local Whisper dictation on desktop and mobile, with one provider setting and recoverable recordings. Desktop dictation inserts text without pressing Enter. Updates preserve existing providers, models and appearance choices.
- Add optional local Read aloud with Michael and Emma voices. Cross-platform Python setup uses pinned model files and SHA-256 checks. No models are downloaded at app startup, and no cloud fallback is automatic.

- Click a card's status dot in the desktop Workspace to set Active, Done or Archived, change its category, or pin it. Changes save immediately; archived cards keep their files and can be restored through search or Show archive.
- Retry card saves when Windows briefly locks the registry, preserving the latest metadata and cleaning up unsuccessful temporary writes.
- Add left/right terminal arrows on phones for CLI menus such as reasoning effort. Keep all keys visible with touch-sized buttons that wrap on narrow screens.
- Close an agent chat from the phone after confirmation. Its desktop tab closes too; the saved conversation stays in History and the phone retains its unsent draft.

Thanks to @pbau3r-sfdy, @serhat1akman and @redDwarf03 for the contributions and reports. Outstanding security work remains tracked separately; this release does not close the full security review.

## 0.5.0 - 2026-10-09

- Resolve Windows short paths and linked repository roots before checking mobile report boundaries; external folders remain blocked.
- Keep mobile chat cards within the screen when previews contain long links or file paths; prevent sideways drift of the chat list.
- Dictate mobile messages with a microphone button, review the transcript before sending, and recover or download recordings after a failed transcription. Optional OpenRouter/OpenAI transcription uses keys on the computer.
- Allow QR scanners to open the mobile connection page, while keeping cross-site API requests, embedded pages and sockets blocked.
- Prepare Linux AppImages with a readable/executable launcher, verify final package permissions and run the bundled Node as a different user before upload. Pin Ubuntu 22.04 for a stable glibc baseline and remove the redundant Linux suffix from AppImage filenames.
- Connect a phone from Chats with a private Tailscale route, a short-lived QR code and desktop approval. View and revoke paired devices in the same panel.
- Read Codex and Claude conversations, use a live terminal view for supported agents, and send messages or images from a mobile web app. Desktop and phone selections stay independent.
- Keep drafts per chat and recover deliveries with persisted message receipts. Opening a phone never changes desktop terminal dimensions.
- Read Workspace HTML and Markdown reports through isolated previews with image enlargement and downloads. Add mobile checks to the shared Claude and Codex authoring skill.
- Update patched source-map-js and smol-toml dependencies.
- Update the MCP SDK to 1.32.1, which includes the OAuth credential issuer fix.

## 0.4.19 - 2026-10-05

- Talk to Mak now accepts pasted screenshots and attached images. Preview or
  remove them before sending; failed requests keep the draft and attachments.
  Codex receives the images as image inputs, and copies stay in your inbox.
- Shift+Enter adds a new line in Talk to Mak. Enter sends the message, and
  text composition with an input method does not submit it accidentally.
- Microphone and message errors can be dismissed. Closing an error does not
  request microphone access again.
- Coordinator-created chats respect the permission level selected in the UI.
  Project MCP connection checks also respect the agent's saved approval state.
- Added optional offline asset delivery manifests from
  [zedarvates](https://github.com/zedarvates) in
  [PR #11](https://github.com/witnesstodark/mr-mak-workspace/pull/11).
  Build a file manifest or verify a delivery's sizes and hashes without an
  account or network request. See the [manifest guide](scripts/asset-delivery/README.md).

**Update:** finish active tasks, quit Mr. Mak, then install the new package.
For a source build, follow the [update guide](docs/updating.md). The optional
manifest tool comes from the repository update. This release addresses #13,
#14 and #15; the taskbar-icon report (#16) and the wider security review (#5)
remain open.

## 0.4.18 - 2026-10-04

- Added Linux desktop packaging and release build automation, contributed by
  [rluders](https://github.com/rluders) in [PR #8](https://github.com/witnesstodark/mr-mak-workspace/pull/8).
- Added a project-adapter foundation with generic and Godot project detection,
  metadata, relevant files and optional editor/run commands when Godot is installed.
- Added optional Markdown knowledge sources with resolved-path boundary checks,
  plus integration-provider foundations. No external account is connected by default.
- Preserved Windows startup with canonical paths and OpenCode version detection,
  command discovery and session recovery during the platform refactor.
- Release assets now use a dedicated staging folder and explicit repository
  selection. The browser check retains card-loading coverage without HMR.

**Update:** quit Mr. Mak after active tasks finish and install the new Windows
package. Existing projects, chat history and settings remain in place. For
Preview or a source build, merge the update and follow [the update guide](docs/updating.md).
Linux packaging is covered by CI; macOS build automation is included but has
not been interactively validated. This release includes the 0.4.17 reading themes.

## 0.4.17 - 2026-10-02

- Added Dark, Light and System in Settings > Appearance. Light uses dark text
  on white across Workspace navigation, Files, Markdown and standard reports.
  Browser Preview also has a Settings button with the same theme choices.
- Theme changes apply immediately, persist after restart and preserve a report's
  scroll position and edits. System follows the device theme. Terminal palettes,
  images and custom game designs keep their own colors.

- Fixed browser preview failing to open every card after the normal setup
  created `public/workspace`. Shared report CSS now goes through the app's
  stylesheet pipeline instead of being requested as a JavaScript module.
- Fixed image dialogs closing immediately in development mode and kept them
  outside Markdown paragraphs, so enlarged images remain usable.
- Removed the Vite `__dirname` warning and clarified that Rust is needed only
  when compiling the native desktop app, not for browser preview.
- Browser checks now run the same workspace-link setup as `npm run dev`, and
  verify card navigation, shared dialog styling and recovery after a failed load.

**Update:** finish active tasks, quit Mr. Mak and install the Windows update.
For browser preview, merge the latest source, stop your Preview server, then
run `Setup.ps1 -Mode Preview` again and reload the browser. Dark remains the
default. Issue #1 stays open for confirmation from the reporter.

## 0.4.16 - 2026-10-01

- Added OpenCode to New chat, History and the default-agent setting. It runs the
  installed native CLI with its own providers, account login and model settings.
- OpenCode conversations keep their native session IDs for close/reopen and app
  restart. Native activity drives the working glow and unread completion marker.
  OpenCode 1.x and 2.x have separate observers; v2 terminals use private servers.
- OpenCode uses the existing tab colors, pinning, file drops, clipboard images,
  copy controls and fullscreen terminal scrolling. Voice can open OpenCode chats.
- Clarified subscription setup in README, Help and the setup guide. Claude Code
  and Codex can use eligible existing subscriptions without an API key. Optional
  voice uses a separately billed OpenAI API connection. OpenCode's selected
  providers determine its own authentication and billing.
- Setup now accepts OpenCode as the primary CLI. Permission auto-approval remains
  off by default; OpenCode's explicit deny rules remain in effect when enabled.

**Update:** finish active tasks, quit Mr. Mak and install the Windows update.
Install and configure OpenCode separately if you want to use it. Existing chats
and project content are preserved. The 0.4.14 skills pack is unchanged.

## 0.4.15 - 2026-09-30

- Fixed browser preview crashing on Markdown cards with links or images. Local
  document paths now resolve against the browser origin. A report error also
  leaves Workspace navigation available, with a reload option.
- Root `npm ci` now installs the local service dependencies too, so tests and
  source-based service startup work without an extra install command.
- Removed window authentication credentials from runtime diagnostics. Startup
  passes them directly to the desktop shell without saving them in the project.
- Updated the service's `fast-uri` dependency to 3.1.8, addressing
  [GHSA-hrr3-gc8f-f4qj](https://github.com/advisories/GHSA-hrr3-gc8f-f4qj).
- Added browser preview regression checks and a private security reporting guide.

**Update:** finish active tasks, quit Mr. Mak, then install the Windows update.
For browser preview, merge the source update, run `npm ci`, then restart Vite.
The skills pack from 0.4.14 is unchanged. The separate report in issue #5 remains
open while we await its private reproduction details; this release does not
claim to resolve that report.

## 0.4.14 - 2026-09-30

- Added six reusable agent workflows: game VFX, game UI, animation integration,
  level design, game audio and native visual review. Both Codex and Claude get
  complete project-local skills with the same resources.
- Improved Blender animation, motion references, feature handoffs and production
  routing. Added a separate skills ZIP with the supporting files and licences.
- Fixed Codex History recovery across local midnight and UTC date boundaries.
  Conversations with large metadata or a delayed first prompt can be discovered.
  Recovery checks the original conversation's identity rather than guessing from
  a shared project folder.

This release aligns the public and desktop version numbers at 0.4.14; it follows
public 0.1.2. Previous public releases remain available.

**Update:** quit the app after active tasks finish, then install the Windows
update and open your existing repository. New skills are repository content;
merge them separately or use the skills ZIP. See [the update guide](docs/updating.md).

## 0.1.2 - 2026-09-23

- Fixed mouse-wheel scrolling in fullscreen Claude Code chats after opening a tab or returning to it. Scrolling also survives reconnects.
- Terminal snapshots and saved screens now preserve the mouse protocol requested by the CLI. Codex and classic Claude keep their existing scrollback behavior.

**Update:** finish active tasks, quit Mr. Mak Workspace from its tray menu, then run the new Windows installer. Open your existing repository; project files, settings and chat history stay in place.

## 0.1.1 - 2026-09-22

- Web links in agent chats and Workspace cards now open in your default browser. Wrapped terminal links and named citations work too.
- The bottom terminal row stays visible above the connection bar, including the model and reasoning effort.
- New Codex and Claude chats default to `xhigh`. Existing saved effort choices are kept; task-specific voice requests can still select an appropriate effort.

**Update:** finish active tasks, quit Mr. Mak Workspace from its tray menu, then run the new Windows installer. Open it with your existing repository. Your project files, settings and chat history stay in place.

The installer updates the application. It does not replace the sample cards or your repository content. If you build from source, bring in this release's application changes and rebuild; keep your own Workspace files and context.

## 0.1.0

First public release with two connected desktop windows, CLI chats, four sample projects and fourteen shared skills.
