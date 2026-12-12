---
name: colored-manga-creator
description: 'Make full-color manga and webtoon pages end to end: synopsis and a per-panel chapter script, reusable character and background assets, a storyboard grid, panel images generated in Google Flow with the character reference attached, then page composition with speech bubbles and sound effects through compose-page.mjs. Use for "bikin manga", "komik berwarna", "manga warna", "webtoon", "lanjutkan chapter manga", "panel manga", "balon kata", or any request that ends in a colored manga page.'
card-type: animation
---

# Colored manga creator

A manga is made in five stages, in order. Panels are never drawn before the
script and the character references exist, and dialogue is never asked from the
image model: the picture carries the art, the page carries the words.

Read `AGENTS.md` and [the mandatory workflow](../../../processes/mandatory-workflow.md)
first. This skill owns the manga layer; it uses
[adfree-live](../adfree-live/SKILL.md) for Google Flow,
[simple-image-prompts](../simple-image-prompts/SKILL.md) for every prompt and
[creative-edge](../creative-edge/SKILL.md) for every creative choice. When the
manga adapts a novel or anime series, the novel is the source and
[anime-series-adaptation](../anime-series-adaptation/SKILL.md) keeps canon: no
character, place or line exists in the manga that the novel does not have.

## Where the files live

```text
mr_mak/productions/manga_<slug>/
├── story/
│   ├── synopsis.md            # premise, world, style anchor, chapter list
│   └── chapter_01_script.md   # one block per panel
├── assets/                    # PERMANENT. Never delete, never overwrite silently.
│   ├── style_guide.md         # lineart, palette, shading, lettering, page size
│   ├── characters/<name>/
│   │   ├── profile.json       # canon + reference paths + short caption
│   │   ├── sheet.png          # approved turnaround: front, 3/4, side, back
│   │   └── ref_face.png       # approved close-up of the face
│   └── backgrounds/<place>.png
├── chapters/ch_01/
│   ├── panels/                # p01-03.png, clean art, no text
│   ├── specs/                 # p01.json, p02.json … one page spec per page
│   └── pages/                 # p01.png … the render
└── temp/                      # DISPOSABLE: failed takes, experiments
```

A character another production also uses lives once, in
`mr_mak/assets_vault/characters/<name>/`, and `profile.json` points there. Copy
nothing into `assets/` twice.

The card itself is an animation card and needs its execution plan, its execution
log (updated after every finished item) and its series bible before the first
panel. The manga tab `manga.html` opens with the **index before the work** —
arcs, chapters, and every page with its title — and only then the pages; a new
arc sits on the card before a single panel of it is drawn.

## Stage 1 — Synopsis and chapter script

`story/synopsis.md` fixes the premise, the genre, the color tone (for example
`anime cel-shading`, `cinematic webtoon`, `watercolor manga`), the reading
direction (`rtl` for a standard manga, `ltr` or scrolling for a webtoon) and the
chapter list. Every artistic decision here goes through
[creative-edge](../creative-edge/SKILL.md): name the default answer, ban it,
pick one differentiator, and carry it everywhere.

`story/chapter_01_script.md` breaks the chapter into pages, and every page into
4–6 panels. One block per panel:

```markdown
### P01-03
- Shot: medium, low angle
- Cast: Ren (left), Mio (right, back to camera)
- Action: Ren grabs the rail, Mio turns her head
- Place and light: rooftop at dusk, orange rim, cool shadow
- Panel size: wide, the climax of the page
- Space: empty sky in the upper third for a bubble
- Text: Ren "Kau yang ambil kuncinya?" / SFX: creak
```

No panel exists without its place, its cast and its reason to be that size.

## Stage 2 — Character and background assets, once

Check `assets/characters/` and the vault **before** making anything. An existing
approved sheet is reused, never regenerated for a new chapter.

`profile.json` holds what the art must keep, not text to paste into Flow:

```json
{
  "name": "Ren",
  "canon": "18, spiky dark navy hair, sharp amber eyes, small scar on the left cheek, black cropped techwear jacket over white hoodie, silver chain",
  "palette": { "hair": "#1A2238", "eyes": "#F4A261", "jacket": "#111111" },
  "caption": "pemuda, rambut navy pendek, jaket techwear hitam, bekas luka pipi kiri. pose T, latar putih",
  "reference": {
    "sheet": "assets/characters/ren/sheet.png",
    "face": "assets/characters/ren/ref_face.png"
  }
}
```

- `caption` is 8–20 words, one subject, no style or quality words
  ([simple-image-prompts](../simple-image-prompts/SKILL.md)).
- `canon` is the checklist the finished panel is compared against.
- Make the sheet in Flow, live in the user's AdFree Browser, as **one numbered
  batch message**: every view of every character together, each item a short
  caption, the front view first and the later views as `gambar yang sama, …`.
  A character's first approved image is the identity for every later view.
- Approve the sheet before any panel uses it: same hair, same eyes, same
  garment, same palette as `profile.json`. A sheet that misses canon is a take
  to fix, not a new canon.

Backgrounds that repeat (classroom, bedroom, street) are saved once in
`assets/backgrounds/` and reused by path. Never describe the same place from
zero in a later chapter.

## Stage 3 — Storyboard grid

Decide the page before drawing panels:

- Vary panel size: one wide panel for the establishing shot or the climax, small
  panels for quick reactions.
- Leave negative space where a bubble will sit — sky, wall, hair, a dark
  corridor — so no bubble covers a face.
- Keep the reading flow: rows top to bottom, and inside a row right to left for
  `rtl`.
- Write the page's panel list into `chapters/ch_01/specs/p01.json` as the `rows`
  layout (see Stage 5) before the images exist, so every panel is generated for
  a known shape and aspect ratio.

## Stage 4 — Panels in Google Flow

Flow runs live in the user's own AdFree Browser
([adfree-live](../adfree-live/SKILL.md)). One step is one numbered batch
message, up to 24 items, all references attached and named by file — never one
prompt and a wait per panel.

Each item is a short caption, not a specification:

```text
Image 1: Ren, jaket techwear hitam, di atap. medium, low angle, senja, langit kosong di atas.
Image 2: Mio, rambut panjang coklat, punggung menghadap kamera. close-up bahu, atap, senja.
Image 3: atap sekolah, pagar besi, tangki air. wide, senja oranye.
```

- Identity comes from `sheet.png` or `ref_face.png`, attached, not from words.
  Never paste `canon` into Flow.
- Ask for the frame the storyboard needs: shot, place, one action. No style
  words — Flow has its house look, and `style_guide.md` is what the approved
  takes are compared against, not a prompt to paste.
- **No text in the picture.** Never ask for a bubble, a caption or lettering;
  lettering happens in Stage 5.
- Submit every panel of the step, wait once, then collect the whole batch.

Check every take against `profile.json` and the previous panel: hair color, eye
color, garment, lineart weight, palette. A take that drifts goes to `temp/` and
is regenerated with one fix clause, keeping every word that already worked.

## Stage 5 — Page composition, bubbles and sound effects

Panel renders are composed by the bundled script. It needs nothing but the
Chromium that `@playwright/test` already brings:

```bash
node .agents/skills/colored-manga-creator/scripts/compose-page.mjs \
  mr_mak/productions/manga_x/chapters/ch_01/specs/p01.json \
  --out mr_mak/productions/manga_x/chapters/ch_01/pages/p01.png
```

The spec is one page: `page` (size, dpi, reading, margin, gutter, border),
`rows` (row heights and their panels with `span`, `focus`, `zoom`, `fit`),
`bubbles` and `sfx`. Every position is a fraction of the page, so the same spec
renders at any size. The full schema, the five bubble styles and the run options
are in [references/page-spec.md](references/page-spec.md); start from
[scripts/page.example.json](scripts/page.example.json).

- `speech` — normal dialogue.
- `shout` — spiked balloon, raised voice.
- `thought` — scalloped cloud with a trail, inner monologue.
- `whisper` — dashed outline, quiet line.
- `narration` — square caption box, narration and time skips.

The script fits the text inside the shape, shrinks a line that overflows and
warns instead of silently cropping. It writes the exact page pixels (2480×3508
at 300 dpi for A4) and stamps the DPI, so the PNG prints at the right size.

Read the render back with `read_file` and judge the page as a reader would:
bubbles not covering faces, gutters even, the eye moving in reading order, the
climax panel the largest. Fix the spec, never the PNG by hand, and keep the spec
beside the page.

## Guardrails

- **Never overwrite an approved asset.** `sheet.png`, `ref_face.png` and
  `profile.json` change only when the user says so; a new costume is
  `sheet_casual.png`, not an overwrite.
- **Reuse before making.** Character, background and prop already in `assets/`
  or the vault → reuse that file.
- **No text from the image model.** Pictures stay clean; bubbles, SFX and page
  numbers come from the spec.
- **One look.** Everything follows `style_guide.md`; another manga's design,
  character or page is never copied — a reference supplies the need, not the
  look.
- **No silent gaps.** A missing panel, a panel that broke canon or a page whose
  text does not fit is reported, not hidden.

## Done

A chapter is finished when every page in `story/chapter_01_script.md` has a
render in `chapters/ch_01/pages/`, every render passed the canon check, the
execution log lists each finished item, and the card's manga tab (`manga.html`)
shows the page index and the pages. Then write the next chapter's script — the
script always stays ahead of the panels.
