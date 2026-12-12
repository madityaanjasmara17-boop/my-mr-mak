# DeepSeek Harness

DeepSeek Harness (`dsh`) is DeepSeek's open-source agent app. Mr. Mak uses the
official **desktop app** (not the npm developer build). It works in its own
folder, **deepseek projek** (beside this repository), the Mr. Mak way, with
copies of the Mr. Mak projects, tools and skills.

## Install, update, open

```bash
npm run dsh:install
```

```bash
npm run dsh:update
```

```bash
npm run dsh
```

- `dsh:install` downloads the Windows installer only from `download.deepseek.com`,
  checks its Authenticode signature (Hangzhou DeepSeek Artificial Intelligence
  Co., Ltd.) and installs it in `%LOCALAPPDATA%\Programs\DeepSeek Harness`. Then
  it runs the setup below.
- `dsh:update` installs the newest release when there is one and runs the setup
  again (new skills, new MCP servers, plugin changes). The app also updates
  itself.
- `npm run dsh:setup` runs only the setup, without a download. Close DeepSeek
  Harness first: the app rewrites its workspace list while it runs.

## What the setup does

| Part | Where |
| --- | --- |
| `dsh` command (the app's own CLI, same version as the app) | `%LOCALAPPDATA%\MrMak\dsh\bin` on your PATH |
| **deepseek projek** as the default workspace, so the app and New Session open there | `~/.dsh/storages/workspace.json` |
| Every skill: this repo's `.agents/skills` + Claude's user skills (`~/.claude/skills`: docx, pdf, xlsx, pptx, deep-research, …) | `~/.dsh/skills`; deepseek projek's own `.agents/skills` is read directly |
| MCP servers from deepseek projek's `.mcp.json` (AdFree Browser, Google Drive, Klip Studio, Colab, Blender, Roblox Studio, REA) plus **agents** (OpenCode and Command Code) | `~/.dsh/cordis.patch.yml`, between the `mrmak` markers |
| Plugins **Workspace** (project board) and **Latar** (background) | `tools/dsh-workspace`, `tools/dsh-background`, copied into the desktop and web profiles |
| Tuned defaults, written once (your later choices in the app are kept): new sessions on **DeepSeek V4 Pro, high effort**; official bundles **session titles**, **session search** and **Auto review** switched on | each profile's `cordis.patch.yml` (`mrmak-defaults` block) and `package.json` |

`MRMAK_DSH_PROJECT` points the setup at another folder.

All Roblox game work (NPCs, characters, animations, props, buildings, maps) runs
100% inside the open Roblox Studio via the `Roblox_Studio` MCP (`roblox-npc-only`).
An MCP server whose app is closed (Blender for non-Roblox/animation tasks,
Roblox Studio for Roblox games) only logs an error; the rest still works. DeepSeek
Harness waits for every MCP server before it opens, so a start takes about
30–40 seconds; Colab's server is the slowest (about 8 s, twice).

## deepseek projek

`D:\Data Dari C\1.projek\claude projek\deepseek projek` is a separate copy, so
work there does not change Mr. Mak:

- `workspace/` (cards and documents), `projects/` (without `node_modules`),
  `assets/`, `mr_mak/`, `.agents/skills/`, `processes/`, `knowledge/`,
  `context/`, `docs/`, `scripts/`, `tools/`, `.env*`.
- Left out: build folders (`node_modules`, `dist`, `.git`) and Klip Studio's
  downloaded AI models (1.7 GB). The Klip Studio MCP still uses the Mr. Mak copy,
  which has its dependencies and models.
- Its `AGENTS.md` is the Mr. Mak rule book with one change: **DeepSeek Harness
  takes the role Claude has in Mr. Mak** (planner, maker, reviewer, finisher).
- `npm run card -- --title "…"` makes a project card with every document of its
  type (game, animation or other), as in Mr. Mak. It is a git repository with
  nothing committed yet.

## Workspace page

**Workspace** in the dsh sidebar is the project board of deepseek projek:

- Every card of `workspace/workspace.json`, newest first, with its progress
  taken from the ticked boxes of its execution plan; filter Aktif / Selesai /
  Semua and search.
- A card's steps (GDD, visuals, execution log, map blueprint, execution plan)
  open in the page: HTML reports with their stylesheets, images and videos (read
  from disk), Markdown with checkboxes and tables.
- **Panel kanan** opens the document in dsh's own preview beside a conversation.
- **Lanjutkan di sesi baru** starts a session in deepseek projek with a prompt to
  read the project's plan and log and do the next item; review and send it.

## OpenCode and Command Code

The `agents` MCP server (`deepseek projek/tools/agent-bridge/mcp.mjs`) gives
DeepSeek Harness five tools: `agent_start`, `agent_status`, `agent_result`,
`agent_stop`, `agent_list`. Each task runs in the background; its log and report
are kept in `deepseek projek/.agents-bridge/jobs/`.

- Used **only when you tell DeepSeek Harness to** ("suruh opencode bikin …",
  "pakai command code untuk …"), like switching in Mr. Mak.
- By default the agent may edit files; other actions follow that CLI's own
  permission rules. Say so explicitly if a task should run with full access.
- Both read deepseek projek's `AGENTS.md`, `.agents/skills` and MCP servers
  (`opencode.json`, `.mcp.json`).
- `npm run test:agents` in deepseek projek checks the bridge without spending
  credits.

DeepSeek's own ACP subagent package (`@deepseek-ai/dsh-subagent-acp`) is still at
`0.0.1-rc.1` and does not fit dsh 0.2, so the bridge is used instead.

## Models through an API (OpenAI- or Anthropic-compatible)

DeepSeek Harness takes any model API in **Settings → Models → Add model
provider → Custom model API**: give a Provider ID, the endpoint, the protocol
(**OpenAI Chat Completions**, **OpenAI Responses**, **Anthropic Messages** or
**Gemini API**), the API key, then **Fetch available models**. The key is stored
in `~/.dsh/.credentials.yaml`, never in the patch files.

- OpenAI-compatible endpoints end in `/v1` (for example `https://coarena.ai/api/v1`).
- Anthropic-compatible endpoints are the API root without `/v1/messages`
  (for example `https://coarena.ai/api`).

### Coarena

Coarena's free Model API is set up as two providers with one key
(`COARENA_API_KEY`):

| Provider | Protocol | Endpoint |
| --- | --- | --- |
| Coarena (OpenAI-compatible) | OpenAI Chat Completions | `https://coarena.ai/api/v1` |
| Coarena (Anthropic-compatible) | Anthropic Messages | `https://coarena.ai/api` |

Each has every Coarena model (Claude, DeepSeek, Gemini, GLM, Grok, Kimi, Qwen,
…) with its context size, image input and thinking levels. New sessions use
DeepSeek V4.1 Flash on Coarena; pick another in the composer's model menu.

```bash
npm run dsh:coarena
```

refreshes both lists from Coarena (close DeepSeek Harness first; it also runs
with every `npm run dsh:setup`, so edits to the Coarena models in Settings →
Models are replaced by Coarena's current list). Notes:

- Coarena models accept 128k tokens. The REA MCP server is left out of dsh
  because its 207 tools alone are larger than that; a new session starts at
  about 54k tokens (rules, skills, tools).
- On the Anthropic route the thinking level has no "off": Claude 5.x refuses
  `thinking: disabled`.
- A new key: change it in Settings → Models on either Coarena provider (both use
  the same reference).

### Mode tugas panjang (switch in Plugins)

Small-window models (Coarena: 128k context, 16.4k output per reply) are fine for
big projects when the work is split up.

- **Mode tugas panjang** is a switch in **Plugins → Installed plugins**. While it
  is on, DeepSeek Harness keeps the small-window rules in deepseek projek's
  `AGENTS.local.md` (memory in the plan and log files, one plan item per
  session, files written in parts of about 400 lines, reading in ranges, broad
  reading handed to a subagent). The rules say they apply only to models with
  ≤128k context or ≤16k output, so larger models ignore them. Switching it off
  deletes the file; it applies to new sessions. OpenCode and Command Code do not
  read `AGENTS.local.md`, so they are never affected.
- **Later summarizing** needs no switch because it touches nothing else: only the
  two Coarena providers declare 50k more window, so dsh summarizes near 96k
  instead of 46k (its rule, `min(80% of W, W − output − 64k)`, fires at 46k for
  128k, before a session has even started). A request that still overflows is
  caught by dsh, summarized and retried. Other models keep their own settings.
- **Claude-only skills** (Chrome, built-in browser, computer use, Claude Docs,
  memory import, morning, Google Workspace) are left out of dsh: it has no tools
  for them.

### MCP servers on/off

Each MCP server is its own small bundle, listed in **Plugins → Installed
plugins** as **MCP · Roblox Studio**, **MCP · Blender**, **MCP · AdFree
Browser**, **MCP · Google Colab**, **MCP · Google Drive**, **MCP · Klip Studio**
and **MCP · OpenCode & Command Code**, each with its own switch. A server that is
off sends no tools with any request: Roblox Studio is about 21k tokens, Blender
about 5k, AdFree Browser about 3k. Switch it back on before work that needs it.
These switches work for every model, and setup keeps them (a bundle is switched
on only the first time setup adds it). The bundles live in each profile's
`mrmak-bundles/` folder.

## Secrets: API keys hidden from the AI

Agents can read files and run commands as your Windows user, so keys are kept
out of their reach in three layers. Scripts that need keys still work.

| Layer | What it does |
| --- | --- |
| **Vault** | Keys live in `%LOCALAPPDATA%\MrMak\vault\vault.dpapi`, encrypted with Windows DPAPI, outside every workspace. deepseek projek has no plaintext `.env` any more (its keys were moved in; Mr. Mak's own `.env` is unchanged). |
| **secret-run** | `node scripts/secret-run.mjs <task> [args]` in deepseek projek gives the keys to that task's script only (`voices` = ElevenLabs, `roblox-upload`, `roblox-release`, `roblox-devproduct`), in a clean environment, and replaces every key in the output with `[RAHASIA]`. Each task's scripts are fingerprinted: a changed script gets no keys until you approve it. `npm run voices -- …` already goes through it. |
| **Pelindung rahasia** | A switch in **Plugins → Installed plugins** (on by default). It refuses tool calls that reach for `.env` files, credential/token/auth files, `~/.mrmak` key stores, `~/.dsh/.credentials.yaml`, SSH keys, the vault, environment dumps or DPAPI decryption, and replaces every known key value (also in base64, hex and URL-encoded form) with `[RAHASIA]` in tool results before the model sees them. |

Managing keys (each opens a Windows dialog that only you can answer; the value
never passes through the AI):

```bash
node scripts/secret-run.mjs --add ELEVENLABS_API_KEY
```

```bash
node scripts/secret-run.mjs --approve voices
```

`--list` shows key names, `--tasks` the tasks, `--remove NAME` deletes one.
Run them in deepseek projek.

Limits, honestly: the agent runs as your own Windows user, so a determined,
deliberately obfuscated attempt could still decrypt the vault; these layers
stop accidental leaks, prompt-injection tricks and every ordinary way of
reading a key, but they are not a separate-account boundary. Keep **Pelindung
rahasia** on and do not give a session **Full access** without a reason.
OpenCode and Command Code do not get the dsh switch; they follow the same rule
in `AGENTS.md`, and there is no plaintext key left in deepseek projek for them
to find.

## First start

1. Open DeepSeek Harness (`npm run dsh` or the Start menu).
2. Sign in with a DeepSeek account or add your DeepSeek API key (Settings →
   Models). Nobody else can do this step for you.
3. Work in deepseek projek; open **Workspace** for the project board.

## Changing the background

Click **Latar** in the sidebar: seven presets (Aurora Selatan, Fajar Bromo, Kota
Hujan, Laut Dalam, Batik Kawung, Malam Kode, Kertas Washi) or your own picture
(file or link), with dim, blur and panel strength, matching light/dark mode and
slow motion. **Matikan latar** returns to the plain look.

## Permissions and long work

New sessions start in **Workspace write** (asks before going outside the
folder). For long unattended game work pick **Auto** in the session's
permission menu: each tool call is checked by the model before it runs. **Full
access** never asks; use it only when you mean it.

## Notes

- DeepSeek Harness is still marked *preview* by DeepSeek. It can edit files and
  run commands in the workspace you give it.
- `dsh plugin …` (pnpm) may remove the Mr. Mak plugins from a profile. Run
  `npm run dsh:setup` again to put them back.
- The plugins are plain JavaScript. After changing one, run `npm run dsh:setup`
  and restart DeepSeek Harness.
