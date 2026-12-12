---
name: roblox-place-cards
description: >-
  Mandatory whenever the user sends a game ZIP bundle (containing GDD PDFs/docs,
  visuals, audio/SFX/voices/BGM, maps, manifests) or one or more GDD PDFs for a
  multi-place Roblox game (Place 1 Lobby, Place 2 Gameplay, Place 3+, etc.), or
  calls a place by shorthand p[number] such as p1, p2, p3. Replaces old PDF-only
  extraction: imports the ENTIRE ZIP bundle (GDD, visuals, sound, maps, manifest)
  into ONE unified flexible Mr. Mak game card with first-class Places (P1, P2, …),
  AI-arranged flexible tabs depending on the GDD, and 3 mandatory realtime docs
  (GDD, Execution Plan, Execution Log). Recognizes p1, p2, p3, ... everywhere.
  Use for "import zip game", "ekstrak zip projek", "place 1", "place 2", "p1",
  "p2", "p3", "tambah place", "GDD place", "kerjakan p1", "lanjut p2", "baca gdd p2".
card-type: game
---

# Roblox game ZIP bundles & Places (`p1`, `p2`, …)

Replaces the old PDF-only extraction workflow. A Roblox game project now arrives
as a **complete `.zip` bundle** (GDD PDFs/docs per Place, visuals/concept art,
top-down maps, BGM, NPC voices, SFX, manifests, scripts) — or loose GDD PDFs —
and lives in **one unified, flexible Mr. Mak game card** with a built-in
**Places switcher (`P1`, `P2`, `P3`, …)**.

## Rule 1 · ZIP bundle arrives → extract EVERYTHING into a unified flexible game card

When the user provides a `.zip` bundle (path, drag-and-drop, or upload):

1. Run the full ZIP importer:

   ```powershell
   node scripts/import-game-zip.mjs "<path-to-bundle.zip>" [--title "<Game Title>"] [--group "<Chat Group>"]
   ```

   (`node scripts/place-cards.mjs "<path-to-bundle.zip>"` delegates to the same importer.)

2. The importer handles **everything automatically**:
   - Extracts all GDDs (`.pdf`, `.md`, `.html`), visuals (`.jpg`/`.png`/`.webp`),
     audio (`.mp3`/`.wav`/`.ogg` — BGM, voices, SFX), maps, manifests, models,
     and scripts into `workspace/<date>_<slug>/` AND mirrors engine assets into
     `assets/<slug>/` for Roblox Studio uploads.
   - Detects all Places (`Place 1` → `p1`, `Place 2` → `p2`, `Place 3` → `p3`, …)
     from PDF filenames, image folders, audio prefixes (`bgm_p1_`, `sfx_p2_`, …),
     and `ASSET_MANIFEST.txt`.
   - Registers `entity.places` so Mr. Mak's **Places bar** shows `Overview`,
     `P1 · <name>`, `P2 · <name>`, …, and clicking any `P<n>` pill opens that
     Place's GDD and assets directly.
   - Builds **flexible tabs** based ONLY on what the GDD & bundle actually contain
     (never locked to a rigid `1. GDD, 2. Visuals, 3. Log, 4. Map, 5. Plan` template!).
   - Guarantees the **3 mandatory realtime documents** always exist:
     1. **GDD** (`gdd.html` hub + per-place `places/p1/gdd.pdf`, `places/p2/gdd.pdf`, …)
     2. **Execution plan** (`execution-plan.md`)
     3. **Execution log** (`execution-log.md`, recording timestamp, exact elapsed
        duration, trigger `User`/`AI`, files, verification, and next step)
3. After importing, organize/refine the flexible tabs according to the actual GDD
   when the user asks to set up or work on the project — never leave generic
   filler tabs that do not match the game.

## Rule 2 · Shorthand `p[number]` (`p1`, `p2`, `p3`, …) works everywhere

Every agent and Mr. Mak control MUST recognize `p[number]` (case-insensitive:
`p1`, `P1`, `p2`, `P2`, `p3`, …) as an explicit reference to **Place `<number>`**:

- `"buka p1"`, `"lihat gdd p2"`, `"kerjakan p1"`, `"lanjut p2"`, `"ubah map p2"`, `"p1"` → immediately targets that Place's GDD and scope without asking `"Place berapa?"`.
- Only ask `"Place berapa? (p1 · <name>, p2 · <name>, …)"` when a multi-place
  project request does NOT name any place or `p[number]` and the task is scoped
  to a single Roblox Studio place.
- Query places or resolve a Place's GDD path with:

  ```powershell
  node scripts/place-cards.mjs --game "<game>" --list
  node scripts/place-cards.mjs --game "<game>" --gdd p1
  node scripts/place-cards.mjs --game "<game>" --gdd p2
  ```

- In Mr. Mak UI:
  - Click any **`P1`**, **`P2`** chip on the project card or topbar Place bar.
  - Type `p1` or `p2` in the Place jump box or Workspace search (`/` → `p2` → Enter).
  - Ask Mr. Mak directly: `"buka p1"`, `"gdd p2"`, `"open p2"`.

## Rule 3 · Realtime updates are strictly mandatory (NEVER skip)

Whenever **any** change happens — whether requested by the user (`--trigger user`)
or initiated by the AI (`--trigger ai`), on any Place (`--place p1`) or globally:

1. **Execution log (`execution-log.md`)**: update IMMEDIATELY in realtime with
   timestamp, exact duration, trigger (`User`/`AI`), what was done, files/assets
   touched, how it was checked, and next step:

   ```powershell
   node scripts/realtime-log.mjs --card "<card-id>" --place p1 --duration "1m 40s" --trigger user --done "..." --files "..." --checked "..." --next "..."
   ```

2. **Execution plan (`execution-plan.md`)**: tick completed items (`--plan-tick`)
   or add new items (`--plan-add --phase "..."`) immediately when work finishes
   or scope changes.
3. **GDD (`gdd.html` / place notes)**: update immediately whenever design,
   assets, SoundIds, or mechanics change.

## Rule 4 · Roblox Studio production rules stay active per Place

When building a Place (`p1`, `p2`, …) in Roblox Studio, follow:
- [roblox-npc-only](../roblox-npc-only/SKILL.md) (100% inside Roblox Studio, zero Blender / external 3D),
- [roblox-npc-map-design](../roblox-npc-map-design/SKILL.md),
- [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md) (tutorial, Studio-only admin panel, release gate),
- [roblox-lobby-private-server](../roblox-lobby-private-server/SKILL.md) whenever Place 1 is Lobby (Start Place) and Place 2+ are Gameplay sub-places in Reserved Private Servers.

Before editing Roblox Studio, verify the open Studio place matches the target
Place (`p1` vs `p2`). Never build `p2` assets inside `p1`'s Studio place.

## Script reference

| Command | Does |
| --- | --- |
| `node scripts/import-game-zip.mjs "<bundle.zip>"` | Extracts full ZIP bundle (GDDs, visuals, audio, maps, manifest) into one flexible game card with Places `P1`, `P2`, … |
| `node scripts/place-cards.mjs "<bundle.zip>"` | Same full ZIP import |
| `node scripts/place-cards.mjs --game "<g>" --list` | Lists all Places (`p1`, `p2`, …), names, roles, and GDD paths |
| `node scripts/place-cards.mjs --game "<g>" --gdd p1` | Prints exact GDD path for Place 1 (accepts `p1`, `p2`, `1`, `2`) |
| `node scripts/realtime-log.mjs --card "<id>" ...` | Appends realtime Execution Log entry with duration & trigger and updates Execution Plan |
