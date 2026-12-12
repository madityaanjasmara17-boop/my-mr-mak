# Page spec

One JSON file is one page. Every geometry value is a **fraction of the page**
(`0` to `1`), so the same spec renders at any size: a 0.3-wide balloon is 744 px
on an A4 page and 324 px on a webtoon page. `margin`, `gutter`, `border` and text
sizes are fractions of the page **width**, so the paper edge and the type keep
proportion.

```json
{
  "id": "p01",
  "meta": { "title": "The rooftop", "chapter": "ch 01", "page": 1 },
  "page": { "size": "a4", "reading": "rtl" },
  "rows": [
    { "height": 0.8, "panels": [{ "src": "panels/p01-01.png", "focus": [0.5, 0.35] }] },
    { "height": 1.2, "panels": [{ "src": "panels/p01-02.png" }, { "src": "panels/p01-03.png" }] }
  ],
  "bubbles": [
    { "style": "speech", "at": [0.52, 0.09, 0.28, 0.08], "tail": [0.58, 0.19], "text": "Kau yang ambil kuncinya?" }
  ],
  "sfx": [{ "text": "BRAK!", "at": [0.30, 0.62, 0.20, 0.11], "size": 0.075, "color": "#f2c14e", "rotate": -7 }]
}
```

Relative image paths resolve against the folder of the spec file.

## `page`

| Key | Default | Meaning |
| --- | --- | --- |
| `size` | `"a4"` | A preset or `[width, height]` in pixels. |
| `dpi` | from the preset | Physical resolution stamped into the PNG. |
| `background` | `"#ffffff"` | Page paper. It shows in the gutters and the margin. |
| `reading` | `"rtl"` | `"rtl"` places the first panel of a row on the right (manga); `"ltr"` on the left (webtoon, left-to-right comic). |
| `margin` | `0.03` | White edge on all four sides. `0.03` of 2480 px is about 74 px. |
| `gutter` | `0.011` | Space between rows and between panels in a row. |
| `border` | `0.0022` | Panel outline. `0` draws no panel line at all. |
| `borderColor` | `"#111111"` | Panel outline colour. |
| `font`, `sfxFont` | system stack | Path to a `.ttf`/`.otf`, embedded in the page so a `file://` render never blocks it. |

Presets: `a4` (2480×3508, 300 dpi), `a4-150` (1240×1754, 150 dpi), `webtoon`
(1080×1920, 72 dpi), `square` (2048×2048, 300 dpi). Any explicit size up to
12000 px per side is allowed — a long webtoon strip can be `[1080, 7200]`.

## `rows`

Rows run top to bottom. A row is a horizontal band of panels.

| Row key | Meaning |
| --- | --- |
| `height` | Weight against the other rows. `1, 1` means equal bands; `0.6, 1.6` gives the second band almost three times the height. |
| `panels` | Left-to-right **visual** order. With `reading: "rtl"` the first panel listed is drawn rightmost and is read first. |

| Panel key | Default | Meaning |
| --- | --- | --- |
| `src` | required | Panel image. Missing files stop the render with their exact paths. |
| `span` | `1` | Weight of the panel's width inside the row. `1` and `2` gives a third and two thirds. |
| `focus` | `[0.5, 0.5]` | Which part of the image survives the crop, as a fraction of the image. A face in the upper third is `[0.5, 0.3]`. |
| `zoom` | `1` | Extra scale inside the frame, `1` or more. Use it to crop tighter without regenerating. |
| `fit` | `"cover"` | `"cover"` fills the frame and crops the overflow; `"contain"` fits the whole image and shows `background` around it. |
| `background` | `"#101014"` | Letterbox colour for `contain`. |

A page with no panels is valid and useful: `"rows": []` with `"border": 0` makes a
title page, a lettering test or a page that is one single illustration placed as
a bubble-free art page.

## `bubbles`

| Key | Default | Meaning |
| --- | --- | --- |
| `text` | required | The line. `\n` forces a break, otherwise it wraps. |
| `style` | `"speech"` | One of the five below. |
| `at` | required | `[x, y, width, height]` of the balloon box. |
| `tail` | required for `speech` and `shout` | `[x, y]` of the point the tail touches — the speaker's mouth, cheek or shoulder. |
| `size` | by style | Font size as a fraction of the page width. `0.0165` is about 41 px at A4. |
| `align` | by style | `"center"` for balloons, `"left"` for narration. |
| `fill` | `"#ffffff"` | Balloon paper. |
| `ink` | `"#101010"` | Text and outline colour. |
| `line` | by style | Outline thickness as a fraction of the page width. |
| `rotate` | `0` | Tilt the balloon in degrees, for a shout that leans. |

| Style | Shape | Use it for |
| --- | --- | --- |
| `speech` | Ellipse with a tapering tail | Normal dialogue. |
| `shout` | Spiked balloon with a tail | Raised voice, panic, impact. |
| `thought` | Scalloped cloud with a dotted trail | Inner monologue. The trail points at the thinker, never at the listener. |
| `whisper` | Dashed ellipse | A line said quietly, or heard from off-panel. |
| `narration` | Rectangle | Narration, time skips, page numbers. No tail. |

Rules the renderer enforces or reports:

- A balloon box may not overlap another balloon box; the spec is rejected with
  both indices.
- A `speech` or `shout` balloon without `tail` is rejected.
- Text is laid out inside a safe area that depends on the shape and shrinks
  until it fits. A balloon that shrinks below 75 % of its size, or still does not
  fit, is printed as a warning with its number: shorten the line or enlarge `at`.
- A tail that ends inside the balloon is ignored, because it has nothing to point
  at.

Keep balloons out of faces: the box is placed by the page, not by the picture,
so check the render and move the box — never the panel.

## `sfx`

| Key | Default | Meaning |
| --- | --- | --- |
| `text` | required | The sound, in caps for an impact. |
| `at` | required | `[x, y, width, height]`, the box the sound is fitted into. |
| `size` | `0.07` | Font size fraction of the page width. |
| `color` | `"#ffffff"` | Fill. |
| `ink` | `"#101010"` | Outline drawn behind the fill. |
| `rotate` | `0` | Tilt, for speed and impact. |
| `font` | `page.sfxFont` | A heavier face for this one sound. |

Sound effects are fitted to their box the same way text is, and report the same
warnings. Put them in the art, over an action, never over a face or a balloon.

## Running it

```bash
node .agents/skills/colored-manga-creator/scripts/compose-page.mjs <spec.json> [more.json …] [flags]
```

| Flag | Meaning |
| --- | --- |
| `--out <file.png>` | Where the render goes. Default: `../pages/<id>.png` next to the spec's folder — `chapters/ch_01/specs/p01.json` renders to `chapters/ch_01/pages/p01.png`. |
| `--html <file.html>` | Also keep the built page, for a look in a browser. |
| `--html-only` | Write the HTML and stop. No browser needed; screenshot it from the AdFree Browser if this machine has none. |
| `--scale <0.5>` | Halve the pixels for a quick look. The DPI is halved with it, so the physical size does not change. |
| `--dpi <300>` | Override the DPI stamped into the file. |

Several specs at once render each to its own default page. Every spec is
validated before anything is drawn: unknown keys, out-of-page boxes, overlapping
balloons, missing tails and missing images are all reported together by line.

The renderer uses the Chromium that `@playwright/test` already brings. If no
browser is installed on this machine:

```bash
npx playwright install chromium
```

## Checking the lettering before a chapter

Render one gallery page: five balloons, one of each style, with a short and a
long line, empty `rows`. Read the PNG back and judge the type size, the tails
and the outline weight against `style_guide.md`. Only then letter a real page.
