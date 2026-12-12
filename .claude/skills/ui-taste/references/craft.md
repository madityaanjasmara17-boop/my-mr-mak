# Craft rules

Numbers that make an interface feel designed. Break a rule only when the brief
says why. The usability floor (contrast, focus, keyboard, forms, states) is in
[floor.md](floor.md); this file is about the visual and interaction craft that
makes the floor feel expensive.

## Start with tokens

Declare the system before styling components:

```css
:root {
  --bg: ...;
  --surface: ...;
  --surface-raised: ...;
  --text: ...;
  --text-muted: ...;
  --border: ...;
  --accent: ...;
  --accent-contrast: ...;
  --success: ...;
  --warning: ...;
  --danger: ...;
  --radius-sm: ...;
  --radius-md: ...;
  --radius-lg: ...;
  --space-1: ...;
  --font-display: ...;
  --font-text: ...;
  --font-mono: ...;
}
```

Every colour, family, size, radius and spacing value in the page should resolve
to one of these. A component that invents a `#3b82f6` is a component that will
not survive a theme change.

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

### Avoid these type defaults

- Inter, Roboto, Poppins, Montserrat, Open Sans or Geist as the only face.
- An italic serif word inside an otherwise roman headline.
- An all-caps eyebrow or kicker above every heading.
- Tracked all-caps labels used as a decorative system.
- A badge or pill above the main headline.
- A gradient-filled headline.
- A headline so large the first screen has no room for the offer or the action.
- Numbered section labels (`01`, `02`) when the content is not a sequence.
- Justified body text and lines longer than 80 characters.
- Tiny grey metadata at 10-11 px.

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
- Prefer OKLCH for perceptual scales. Test the actual rendered result; a
  mathematically tidy palette can still look muddy.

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
- **First screen:** the headline, one sentence and the primary action fit at
  1280 x 800 without scrolling. About 80 words on that screen is enough.
- **Container:** cap and centre it. At 1920 px the gutters grow; the measure
  and the grids do not stretch to the edges.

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
- **Overlays.** Dialogs and popovers render outside clipping containers; a
  menu is never cut off by a card or a scroll area.

## States checklist

hover - active/pressed - focus-visible - disabled - loading (skeleton in the
real layout, or an inline spinner in the button) - empty (illustration or
icon, one line of help, the action) - error (what happened, what to do, retry)
- success (quiet confirmation) - offline - long names and numbers - 0, 1, 2,
many items - first-run.

## Interaction details that read as craft

- Focus rings appear instantly, are never hidden under a sticky header, and
  use the accent with a 2 px offset.
- Loading buttons keep their label and add a spinner, so the layout does not
  jump.
- Errors focus the first invalid field and sit next to it.
- Hover states are instant on small controls (no 300 ms delay); tooltips
  delay the first time and open instantly for peers.
- Toasts do not steal focus, use a polite live region, and disappear without
  requiring a click.
- The primary action keeps its name through the flow: "Publish" produces
  "Published".
- Destructive actions are confirmed or undoable.
- Filters, tabs, pagination and expanded panels are in the URL, and
  Back/Forward restores them.
- Empty states explain what will appear and offer the first action.

## Accessibility details

- Contrast is checked on the rendered page, including disabled text and
  placeholders (placeholders still need to be readable, even if quieter).
- Every icon-only control has an accessible name.
- Status is not colour-only; add an icon or a word.
- `prefers-reduced-motion` is a real alternative, not `animation: none` that
  leaves content invisible.
- The page works at 200% zoom and at 320 px wide.
- Keyboard order follows the visual order.

## Copy

- Headline: what it does + for whom, under ~10 words. Subline: the proof or
  the how.
- Buttons and menu items: verb + object, sentence case.
- Numbers beat adjectives ("Render 4 clips in 2 minutes" over "Blazing fast").
- Match the user's language: Indonesian UI copy for Indonesian users, natural
  and casual where the brand is casual ("Yuk mulai", not stiff translations).
- Error messages blame the situation, never the user.
- One label, one hint, one error per field. Do not explain the same thing four
  times.

## Imagery and illustration

- Real product screenshots in a device or a clean frame, project art from
  Flow, or illustrations made for this page in one style.
- Consistent aspect ratios and crops; `aspect-ratio` boxes to prevent layout
  shift; `loading="lazy"` below the fold.
- Texture (grain, paper, halftone) at low opacity can add warmth - once, as a
  deliberate signature.
- No abstract blobs, rough SVG mascots, stock people pointing at laptops or
  placeholder illustrations.

## Motion

- Durations: 100-150 ms micro (hover, press), 150-250 ms components (menus,
  toasts), 250-400 ms page and large panels.
- Easing: ease-out (`cubic-bezier(.2,.8,.2,1)`) entering, ease-in leaving,
  linear only for progress. Avoid overshoot and bounce unless the brand is
  genuinely playful.
- Animate `transform` and `opacity`. Never animate layout properties.
- Stagger a load sequence by 40-80 ms per item, once. No scroll fade-up on
  every section.
- `@media (prefers-reduced-motion: reduce)` turns movement into fades or none.
- Content is visible with scripting off; an entrance animation never gates it.

## Details that read as expensive

- Optical alignment (icons, quotes, the first letter of big headings).
- Consistent baselines across columns.
- `::selection` in the brand colour; styled scrollbars in tools.
- Favicon and page title set; Open Graph image for public pages.
- Hairline dividers that stop at the content edge.
- Numbers that line up; units in a lighter weight.
- Hover states that feel instant (no 300 ms delays on small controls).
- Nothing jumps while loading.
- A designed empty state, not a blank rectangle.
- One signature element that appears in the hero and echoes once or twice
  later, never ten times.
