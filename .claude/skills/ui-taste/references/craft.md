# Craft rules

Numbers that make an interface feel designed. Break a rule only when the brief
says why.

## Typography

- **Families.** One display face with character + one text face, or one
  superfamily with real weight range. A mono only for code, data or a
  deliberate technical voice. Three families is the absolute maximum.
- **Scale.** Modular: ratio 1.2-1.25 for dense apps and dashboards, 1.333 for
  products, 1.5-1.618 for marketing and editorial. 6-8 steps total.
  Example (1.25, base 16): 12.8 / 16 / 20 / 25 / 31 / 39 / 49 / 61.
- **Body.** 16-18 px on the web (15-16 px in dense tools, never below 14 px
  for reading text), line-height 1.5-1.65, measure 55-75 ch.
- **Display.** line-height 1.0-1.15, tracking -0.02 to -0.04 em at 40 px and
  up. Small uppercase labels: +0.04 to +0.08 em tracking, 11-13 px, weight 500-600.
- **Weights.** Body 400, UI labels 500, headings 600-800. Avoid 300 for body
  text on screens. Use only the weights you load.
- **Colour levels.** Text, muted text (about 60-70 % contrast of text), faint
  (for hints). Never more than three greys for text.
- **Details.** `text-wrap: balance` on headings, `text-wrap: pretty` on
  paragraphs; `font-variant-numeric: tabular-nums` for tables, prices, timers;
  real quotes and dashes (" " ' ' - -); `hanging-punctuation` where supported;
  `-webkit-font-smoothing: antialiased` on dark backgrounds.
- **Loading fonts.** Google Fonts with `display=swap` and only the weights
  used; a fallback stack with similar metrics.

### Faces worth reaching for (free on Google Fonts)

| Role | Options |
| --- | --- |
| Neutral-but-not-default sans | Plus Jakarta Sans (made in Jakarta by Tokotype), Manrope, Instrument Sans, Schibsted Grotesk, Hanken Grotesk, Onest, Figtree, Geist, DM Sans |
| Sans with character | Bricolage Grotesque, Familjen Grotesk, Sora, Syne, Unbounded, Archivo (wide and condensed), Darker Grotesque, Space Grotesk (overused - use with care) |
| Serif display | Fraunces, Young Serif, Gloock, DM Serif Display, Instrument Serif, Bodoni Moda, Playfair Display (overused) |
| Serif text | Newsreader, Literata, Source Serif 4, Spectral, Lora |
| Playful / game | Lilita One, Fredoka, Baloo 2, Bagel Fat One, Luckiest Guy, Titan One, Rubik (heavy weights) |
| Mono | JetBrains Mono, IBM Plex Mono, Martian Mono, Geist Mono, Space Mono |
| Atmospheric / horror | Cormorant Garamond, IM Fell English, Special Elite, Pirata One, UnifrakturMaguntia (titles only) |

## Colour

- **Build order:** neutrals -> text levels -> accent -> semantic -> data.
- **Neutrals** tinted toward the accent hue (OKLCH chroma 0.005-0.02). A
  neutral scale of 10-12 steps; surfaces use 2-3 of them.
- **Accent** used for: the primary action, links, selection, focus, the one
  key number. Roughly 60 % background / 30 % surface and text / 10 % accent.
- **Contrast.** Body text >= 4.5:1, large text and UI parts >= 3:1. Check
  the accent on both light and dark surfaces; the accent for text may need a
  darker (light mode) or lighter (dark mode) variant than the accent for fills.
- **Dark mode.** Base #0c0c0e-#16161a (tinted), raised surfaces +3-6 %
  lightness each level, borders as white at 6-12 % alpha, text #e6e6e8-#f0f0f2,
  accent 10-20 % less saturated, shadows mostly replaced by lighter surfaces.
- **Semantic** colours separate from the brand: success, warning, danger, info,
  each with a subtle background and a strong text variant.
- Write colours as CSS custom properties and use only those.

## Space and layout

- **Scale:** 4, 8, 12, 16, 24, 32, 48, 64, 96, 128 px. Nothing in between.
- **Proximity:** inner spacing < spacing between siblings < spacing between
  groups < spacing between sections (roughly x1, x2, x3-4, x6-8).
- **Grid:** 12 columns, 1120-1280 px content width for marketing, fluid for
  apps; reading text never full width. Align edges - every element should line
  up with something.
- **Containment:** prefer space, then a divider, then a background change, and
  only then a bordered box. Two levels maximum.
- **Focal point:** one per screen, created by size, contrast, colour or
  isolation - not all four at once.
- **Rhythm:** alternate dense and airy sections; change layout pattern from
  section to section; let one element break the grid on purpose.
- **Density by audience:** pro tools (editors, dashboards, Mr. Mak) can be
  dense - 28-32 px rows, 13-14 px text - as long as alignment is perfect.
  Consumer and marketing pages breathe.
- **Responsive:** design the 375 px layout on purpose, not by stacking. Touch
  targets >= 44 x 44 px. No horizontal scroll. Test 768 and 1440 as well.

## Components

- **Buttons.** Height 32-36 (dense) / 40-44 (default) / 48-56 (hero). Padding
  x = 1.5-2.5 x height/3. One primary per view. Icon + label optically centred
  (icons often need 1 px nudge). Pressed state moves or darkens.
- **Inputs.** Same height as buttons beside them; visible label above (not
  placeholder-as-label); clear focus ring; error text under the field saying
  how to fix it.
- **Radius family.** e.g. 4 / 8 / 12 or 10 / 16 / 24 or 0 / 2. Nested
  radius = outer radius - padding.
- **Depth.** Borders: 1 px, low-contrast (neutral 200 light / white 8 % dark).
  Shadows: layered and tinted, e.g.
  `0 1px 2px rgb(16 12 40 / .06), 0 4px 12px rgb(16 12 40 / .06)`.
  Pick one language for a page.
- **Icons.** One set, one stroke width (1.5 or 2), sized to the line height of
  the adjacent text (16-20 px), coloured like the text beside them.
- **Tables.** Left-align text, right-align numbers, tabular figures, row
  height consistent, hover row, sticky header for long tables, no zebra plus
  borders plus boxes all at once.
- **Navigation.** Current location always visible; 5-7 top-level items max.

## States checklist

hover - active/pressed - focus-visible - disabled - loading (skeleton in the
real layout, or an inline spinner in the button) - empty (illustration or
icon, one line of help, the action) - error (what happened, what to do, retry)
- success (quiet confirmation) - offline - long names and numbers - 0, 1, 2,
many items - first-run.

## Copy

- Headline: what it does + for whom, under ~10 words. Subline: the proof or
  the how.
- Buttons and menu items: verb + object, sentence case.
- Numbers beat adjectives ("Render 4 clips in 2 minutes" over "Blazing fast").
- Match the user's language: Indonesian UI copy for Indonesian users, natural
  and casual where the brand is casual ("Yuk mulai", not stiff translations).
- Error messages blame the situation, never the user.

## Imagery and illustration

- Real product screenshots in a device or a clean frame, project art from
  Flow, or illustrations made for this page in one style.
- Consistent aspect ratios and crops; `aspect-ratio` boxes to prevent layout
  shift; `loading="lazy"` below the fold.
- Texture (grain, paper, halftone) at low opacity can add warmth - once, as a
  deliberate signature.

## Motion

- Durations: 100-150 ms micro (hover, press), 150-250 ms components (menus,
  toasts), 250-400 ms page and large panels.
- Easing: ease-out (`cubic-bezier(.2,.8,.2,1)`) entering, ease-in leaving,
  linear only for progress.
- Animate `transform` and `opacity`. Stagger a load sequence by 40-80 ms per
  item, once.
- `@media (prefers-reduced-motion: reduce)` turns movement into fades or none.

## Details that read as expensive

- Optical alignment (icons, quotes, the first letter of big headings).
- Consistent baselines across columns.
- `::selection` in the brand colour; styled scrollbars in tools.
- Favicon and page title set; Open Graph image for public pages.
- Hairline dividers that stop at the content edge.
- Numbers that line up; units in a lighter weight.
- Hover states that feel instant (no 300 ms delays on small controls).
- Nothing jumps while loading.
