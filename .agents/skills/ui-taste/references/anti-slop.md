# Anti-slop catalogue

The tells that make a page read as "an AI made this in one shot". Each comes
with the fix. `scripts/slop-audit.mjs` detects the ones marked **[audit]**; the
rest need eyes on the screenshot.

The trap of every anti-slop effort is replacing one default with another. The
goal is not "avoid purple" - it is **every choice made on purpose for this
audience**, and visible care in the details.

## Typography

| Tell | Why it reads as slop | Fix |
| --- | --- | --- |
| Inter / Roboto / Poppins / Montserrat / Open Sans as the only face **[audit]** | The default of every tool and template | Pick a face for the feeling (see `directions.md`); keep a neutral sans only as the text face beside a display face with character |
| No font declared at all **[audit]** | Browser default Times/Arial - nobody chose anything | Declare the stack and load the fonts |
| Everything bold, or every heading the same weight | No hierarchy, shouting | Hierarchy from size + weight + colour; body 400, headings 600-800, labels 500 |
| 12 different font sizes **[audit]** | No scale | One modular scale, 6-8 steps |
| Display text with default tracking and line-height 1.5 | Loose, amateur headlines | Display: line-height 1.0-1.15, tracking -0.02 to -0.04 em |
| Lines 120 characters long | Tiring to read | `max-width: 65ch` for text |
| Gradient-filled headline text **[audit]** | Decoration instead of meaning | Solid colour; emphasis through weight, size or one accent word |
| One italic serif "accent word" in every headline | The 2025-26 template move | Only when the direction is editorial, and not in every heading |

## Colour

| Tell | Fix |
| --- | --- |
| Indigo -> purple / purple -> pink gradients **[audit]** | Brand colour from the audience and direction; gradients only when they mean something (sky, light, heat) and in-hue |
| Pure grey neutrals (#808080 family) with a random accent | Tint neutrals toward the accent hue (OKLCH chroma 0.005-0.02) |
| #000 text on #fff **[audit]** | Near-black (#111-#1a1a1a or a tinted dark) on an off-white or white |
| Five accents, all saturated | One accent for actions/key data; semantic colours (success/warn/danger) separate and calmer |
| 30 hard-coded hex values **[audit]** | Tokens as CSS custom properties; every colour from the token list |
| Cream background + serif + terracotta accent, chosen by default **[audit]** | The new "tasteful AI" default. Fine for a bakery or a book - not as a reflex for a dev tool or a game |
| Dark mode = inverted light mode | Designed dark: base #0c0c0e-#16161a, surfaces lighter with elevation, accent desaturated, text #e8e8ea not #fff |
| Neon glow and blurred colour orbs behind the hero | Use real imagery, product shots or one controlled light effect |

## Layout

| Tell | Fix |
| --- | --- |
| Centered hero, centered subtitle, two buttons, then three icon cards, then a testimonial, then pricing, then a CTA band | Keep the category's structure where it helps people, but vary rhythm: asymmetric hero, one wide feature, one dense comparison, one image-led band |
| Everything centered **[audit]** | Left-align reading text; center only short display moments |
| Three equal rounded cards in a row (`grid-cols-3`) **[audit]** | Ask whether the content is really three equal things. Lead with the most important one larger, or use a list, a table or a diagram |
| Bento grid for everything | Bento only when the cells really have different weights and content types |
| Card inside card inside card | Two levels of containment maximum; group with space instead of boxes |
| Same padding everywhere (24 px on all sides of all things) | Spacing proportional to relationship: tight inside groups, generous between them |
| No focal point - every block shouts equally | One hero element per screen, the rest visibly quieter |
| Huge empty hero with a tiny line of text | Whitespace should frame something; fill the hero with the real product |

## Components

| Tell | Fix |
| --- | --- |
| `rounded-2xl` / big radius on everything **[audit]** | One radius family chosen by direction (0-2 px utilitarian, 6-10 px tool, 14-24 px friendly) and nested radii (inner = outer - padding) |
| `shadow-2xl` / big blurry shadows **[audit]** | Small layered tinted shadows, or borders instead - pick one depth language |
| Glassmorphism on every panel **[audit]** | Blur only for a surface over moving content (a nav over images), once |
| Emoji as icons (rocket, sparkles, lightning) **[audit]** | One icon set (Lucide, Phosphor, Tabler, or custom), one stroke width, sized to the text |
| Two or three primary buttons in one view | One primary per view; secondary and ghost for the rest |
| Default browser focus ring removed, nothing added **[audit]** | `:focus-visible` with a 2 px ring in the accent, offset 2 px |
| Pill badges sprinkled everywhere | Badges only for real status |
| Generic stock avatars and "John D., CEO" | Real users, or no testimonials |

## Copy

| Tell **[audit]** | Fix |
| --- | --- |
| Unlock, Elevate, Seamless, Supercharge, Revolutionize, Empower, Next-gen, Harness the power, Take it to the next level, Game-changer, Cutting-edge | Say what it does, for whom, with a number or a concrete noun |
| "Welcome to X" headline | The value in one line |
| Lorem ipsum, "Feature one", placeholder names | Real content |
| Title Case For Every Button And Heading | Sentence case |
| "Submit", "Click here", "Learn more" x 6 | Verb + object, specific link text |

## Imagery

- Abstract 3D blobs, gradient meshes, floating glass shapes -> the real
  product, the project's own Flow images, or illustrations in one consistent
  style made for this page.
- Stock photos of people pointing at laptops -> real context or none.
- Images in random aspect ratios -> one or two ratios, `aspect-ratio` boxes,
  consistent crops.

## Motion

- Everything fades up on scroll with the same delay -> one orchestrated load
  sequence, the rest instant.
- Infinite floating / pulsing elements **[audit]** -> motion only for feedback
  and state change.
- No reduced-motion fallback **[audit]** -> `@media (prefers-reduced-motion: reduce)`.
- Bouncy springs on a serious tool -> ease-out 150-200 ms.
