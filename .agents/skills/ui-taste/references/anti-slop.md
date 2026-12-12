# Anti-slop catalogue

The tells that make a page read as "an AI made this in one shot". Each comes
with the fix. `scripts/slop-audit.mjs` detects the ones marked **[audit]**; the
rest need eyes on the screenshot.

The trap of every anti-slop effort is replacing one default with another. The
goal is not "avoid purple" or "avoid cream" - it is **every choice made on
purpose for this audience**, and visible care in the details. A page can use a
gradient, a card grid or a serif and still be excellent; it cannot use them
*because that is what the model always does*.

When a tell is deliberate, say so in the code and in the delivery:

```css
/* slop-ignore: repeating-stripes - audio waveform, not decoration */
```

or in markup:

```html
<div data-slop-ignore="radial-halo">...</div>
```

The audit skips only that rule on that line. A waiver without a reason is still
slop with a comment.

## 1. Whole-page defaults (the model's rotation)

These are the archetypes a model produces when the prompt does not force a
decision. They are legitimate for some briefs, but they are defaults, not
choices. If the brief names one, follow the brief exactly; if it leaves the
axis free, spend that freedom somewhere else.

| Default | What it looks like | Why it reads as slop | Fix |
| --- | --- | --- | --- |
| Purple gradient SaaS | Indigo-to-purple or purple-to-pink gradient, glass cards, glow orbs, white headline | The 2023-25 AI template; the gradient means nothing | Build the palette from the subject; use real imagery or one controlled light effect |
| Cream editorial | Background near `#F4F1EA`, high-contrast serif display, terracotta accent near `#D97757`, one italic word in the headline | The newer "tasteful AI" default; now as recognisable as purple | Keep it only for a bakery, book, restaurant or editorial brief that truly fits; otherwise choose another material |
| Dark neon | Near-black background, one acid-green or vermilion accent, glowing borders or status dots | The "developer tool" default; reads as a theme, not a brand | Keep dark if it suits the product, but desaturate the accent, remove glow, add real density and one ownable colour |
| Broadsheet | Hairline rules, zero radius, dense newspaper columns, tiny uppercase metadata | A style applied regardless of subject | Use rules and columns only where the content is editorial; otherwise choose a structure from the job |
| SaaS card kit | Every section chopped into identical rounded cards with the same soft shadow and gradient wash | Content loses hierarchy; everything weighs the same | Lead with the most important thing larger; use lists, tables, diagrams or full-bleed sections |
| Template chrome | Eyebrow above every heading, tracked all-caps labels, meta strings joined with `·`, `WORD — fragment` labels, tinted near-black `#0B0B0B`, mono micro-labels, `→` appended to every link | Chrome that appears whatever the subject | Remove it unless the content genuinely needs a label; write the useful words into the heading or sentence |
| Bento grid | A mosaic of rounded tiles with different content crammed into equal frames | Bento only works when the cells have genuinely different weights | Use it only when one cell deserves to dominate; otherwise compose sections with mass and rhythm |
| Hero metric | A huge number with a tiny label, three supporting stats and a gradient accent | A familiar landing-page template; the number often has no context | Lead with a metric only when it explains the product; give it a unit, a comparison and a source |
| Neobrutalist hard shadow | 2-4 px black borders and `4px 4px 0` shadows on every button and card | A 2023-24 default that now signals "AI tried a style" | Keep it for indie, zine or toy brands that fit; otherwise pick a depth language with more nuance |
| Centered everything | Centered hero, centered subtitle, centered section headings, centered cards | No reading rhythm, no focal point, no craft | Left-align reading text; center only short display moments |

## 2. Typography

| Tell | Why it reads as slop | Fix |
| --- | --- | --- |
| Inter / Roboto / Poppins / Montserrat / Open Sans / Geist as the only face **[audit: default-fonts]** | The default of every tool and template; unrelated products look alike | Pick a face for the feeling (see `directions.md`); keep a neutral sans only as the text face beside a display face with character |
| No font declared at all **[audit: no-font]** | Browser-default Times/Arial - nobody chose anything | Declare the stack and load the fonts |
| Gradient-filled headline text **[audit: gradient-text]** | Decoration instead of meaning; a common AI shortcut | Solid colour; emphasis through weight, size or one accent word |
| One italic serif word inside a roman headline | The 2025-26 "editorial" template move | Only when the whole direction is editorial, and not in every heading |
| Eyebrow / kicker / overline label above every heading **[audit: eyebrow-label]** | Adds a line that usually repeats the heading | Remove it, or put the useful words into the heading |
| Tracked all-caps labels everywhere **[audit: tracked-caps]** | Shouting labels with no hierarchy; a template tell | Sentence case, body face, one step smaller; keep uppercase for short codes only |
| Badge or pill above the main headline **[audit: badge-above-headline]** | Looks clickable and competes with the message | Remove it, or put the information in the sentence below |
| Icon tile stacked above a heading | The familiar AI feature-card pattern | Put the icon beside the heading, or remove its container |
| Tiny numbered section labels (`01`, `02`) without a sequence **[audit: numbered-labels]** | Numbers imply order that does not exist | Keep numbering only for steps, timelines or rankings |
| Oversized hero headline that fills the first screen | Leaves no room to explain the offer or show the action | Shorten it or reduce the size; the headline, one sentence and action must fit together |
| Flat type hierarchy | Headings and body look too similar, so the page is hard to scan | Clear differences in size, weight and spacing; 2-3 levels, not 6 |
| All-caps body text **[audit: all-caps-body]** | Tiring to read | Sentence case for body; uppercase only for short labels |
| Tiny interface text **[audit: tiny-text]** | Navigation and controls become hard to use | Body 16-18 px; dense tools 13-14 px; never below 12 px for reading |
| Crushed letter spacing | Letters become hard to distinguish | Loosen it, especially at small sizes; display tracking only at 40 px and up |
| Wide letter spacing on body text | Paragraphs become hard to read | Keep body near the font's default; save wide tracking for short labels |
| Justified body text **[audit: justified-text]** | Uneven gaps and rivers; a print habit that usually fails on the web | Align body text to the start; use hyphenation only with care |
| Lines 120 characters long **[audit: line-length]** | Tiring to read; the eye loses the next line | `max-width: 65ch` for reading text, 55-75 characters |
| A heading with a one-word stub last line | Reads unfinished | `text-wrap: balance`; adjust the measure |
| A paragraph ending on one word | Leaves a gap in the column | `text-wrap: pretty`; adjust the measure |
| One font for absolutely everything, with no variation | Flat and characterless | Vary size, weight, spacing and case before adding a second family; if still flat, add a display face |

### Faces worth reaching for (free on Google Fonts)

| Role | Options |
| --- | --- |
| Neutral-but-not-default sans | Plus Jakarta Sans (made in Jakarta by Tokotype), Manrope, Instrument Sans, Schibsted Grotesk, Hanken Grotesk, Onest, Figtree, DM Sans |
| Sans with character | Bricolage Grotesque, Familjen Grotesk, Sora, Syne, Unbounded, Archivo (wide and condensed), Darker Grotesque, Space Grotesk (overused - use with care) |
| Serif display | Fraunces, Young Serif, Gloock, DM Serif Display, Instrument Serif, Bodoni Moda, Playfair Display (overused) |
| Serif text | Newsreader, Literata, Source Serif 4, Spectral, Lora |
| Playful / game | Lilita One, Fredoka, Baloo 2, Bagel Fat One, Luckiest Guy, Titan One, Rubik (heavy weights) |
| Mono | JetBrains Mono, IBM Plex Mono, Martian Mono, Geist Mono, Space Mono |
| Atmospheric / horror | Cormorant Garamond, IM Fell English, Special Elite, Pirata One, UnifrakturMaguntia (titles only) |

## 3. Colour

| Tell | Fix |
| --- | --- |
| Indigo -> purple / purple -> pink gradients **[audit: purple-gradient]** | Brand colour from the audience and direction; gradients only when they mean something (sky, light, heat) and in-hue |
| Purple, fuchsia or indigo as the accent because it is the default | Choose an accent from the subject's world; test it against the category |
| Pure grey neutrals (#808080 family) with a random accent | Tint neutrals toward the accent hue (OKLCH chroma 0.005-0.02) |
| #000 text on #fff **[audit: pure-black-on-white]** | Near-black (#111-#1a1a1a or a tinted dark) on an off-white or white |
| Five accents, all saturated | One accent for actions/key data; semantic colours (success/warn/danger) separate and calmer |
| 30 hard-coded hex values **[audit: colour-sprawl]** | Tokens as CSS custom properties; every colour from the token list |
| Cream background + serif + terracotta accent, chosen by default **[audit: cream-serif-default]** | The new "tasteful AI" default. Fine for a bakery or a book - not as a reflex for a dev tool or a game |
| Dark mode = inverted light mode | Designed dark: base #0c0c0e-#16161a, surfaces lighter with elevation, accent desaturated, text #e8e8ea not #fff |
| Neon glow, blurred colour orbs, radial halo behind the hero **[audit: radial-halo]** | Use real imagery, product shots or one controlled light effect; a halo is not a focal point |
| Soft spotlight behind a section | Use spacing, contrast or a clear heading to guide attention |
| Dark mode with glowing borders and accents | Reduce the glow; useful information should stand out, not the chrome |
| Grey text on a coloured background | Use a darker tint of the surface or a light text colour; check contrast against the actual background |
| Colour-only status (red/green dot, coloured label) | Add an icon, a word or a pattern; never rely on hue alone |

## 4. Layout and space

| Tell | Fix |
| --- | --- |
| Centered hero, centered subtitle, two buttons, then three icon cards, then a testimonial, then pricing, then a CTA band | Keep the category's structure where it helps people, but vary rhythm: asymmetric hero, one wide feature, one dense comparison, one image-led band |
| Everything centered **[audit: centered-everything]** | Left-align reading text; center only short display moments |
| Three equal rounded cards in a row (`grid-cols-3`) **[audit: three-card-grid]** | Ask whether the content is really three equal things. Lead with the most important one larger, or use a list, a table or a diagram |
| Identical icon-heading-text card grids repeated down the page | Every point gets the same weight; the page becomes a texture | Group related ideas and vary the layout when the content needs different treatment |
| Bento grid for everything | Bento only when the cells really have different weights and content types |
| Card inside card inside card **[audit: nested-cards]** | Two levels of containment maximum; group with space instead of boxes |
| Side-tab accent border on every card **[audit: side-tab]** | A thick coloured stripe makes an ordinary card look like an alert. Remove it when there is no status to communicate |
| Hairline border plus a wide soft shadow on the same card **[audit: hairline-wide-shadow]** | Two depth languages fight; the surface loses its shape | Choose the edge or the shadow, not both |
| Hard offset shadow on every surface **[audit: hard-offset-shadow]** | The neobrutalist default; reads as a style applied by habit | Keep it only when the brand is genuinely brutalist; otherwise use a softer depth language |
| Decorative grid-line background **[audit: grid-background]** | Adds lines without helping anyone use the page | Keep grids for canvases, maps or measurement tasks |
| Repeating-gradient stripes filling empty space **[audit: repeating-stripes]** | Visual noise pretending to be texture | Use a plain surface, or a texture that belongs to the design |
| Same padding everywhere (24 px on all sides of all things) | Spacing does not show relationships | Tight inside groups, generous between them; a 4/8 px scale |
| Monotonous spacing | Hard to tell what belongs together | Related items close; groups farther apart; vary section rhythm |
| No focal point - every block shouts equally | The eye has nowhere to land | One hero element per screen, the rest visibly quieter |
| Huge empty hero with a tiny line of text | Whitespace frames nothing | Fill the hero with the real product or shorten the empty space |
| Heading closer to the previous section than to its own content | The heading appears to belong to the wrong block | More space above a heading than below it |
| One column much longer than the other at the top | A large accidental gap | Rebalance the content or move the longer block below both columns |
| Content overflowing its container or causing sideways scroll **[audit: viewport-overflow]** | Broken layout on a real device | Let text wrap and flex children shrink; use `minmax(0, 1fr)`, `min-width: 0`, `overflow-wrap` |
| Body text touching the page edge | Cramped and hard to read | Horizontal padding on the content container, checked at narrow widths |
| Cramped padding inside buttons and cards | Feels unfinished and hard to use | Enough padding to separate content from its container, from the spacing scale |
| Cards flush against the scroller edge | The first and last cards have no boundary | Matching space at both ends of a horizontal scroller |

## 5. Surfaces and components

| Tell | Fix |
| --- | --- |
| Big radius on everything **[audit: big-radius-everywhere]** | One radius family chosen by direction (0-2 px utilitarian, 6-10 px tool, 14-24 px friendly) and nested radii (inner = outer - padding) |
| Big blurry shadows **[audit: big-shadow]** | Small layered tinted shadows, or borders instead - pick one depth language |
| Glassmorphism on every panel **[audit: glass-everywhere]** | Blur only for a surface over moving content (a nav over images), once |
| Emoji as icons (rocket, sparkles, lightning) **[audit: emoji-icons]** | One icon set (Lucide, Phosphor, Tabler, or custom), one stroke width, sized to the text |
| Two or three primary buttons in one view | One primary per view; secondary and ghost for the rest |
| Default browser focus ring removed, nothing added **[audit: no-focus-style]** | `:focus-visible` with a 2 px ring in the accent, offset 2 px |
| Pill badges sprinkled everywhere | Badges only for real status |
| Generic stock avatars and "John D., CEO" | Real users, or no testimonials |
| Modal used for a task that needs a page | Use a page or a dedicated panel when the task has more than a few fields or needs scrolling |
| A menu or popover clipped by its container | Render the layer outside the clipping container; never let a container cut off an overlay |
| Text covered by an opaque layer | Move the layer or give the text clear space |
| An image hidden under a near-opaque overlay | Reduce the overlay until the image contributes, or remove it |
| Broken, empty or placeholder image | Add the intended asset and check it loads, or remove the image |

## 6. Motion

| Tell | Fix |
| --- | --- |
| Everything fades up on scroll with the same delay | One orchestrated load sequence or reveal, the rest instant |
| Infinite floating / pulsing elements **[audit: endless-motion]** | Motion only for feedback and state change |
| Pulsing status dot **[audit: pulsing-dot]** | Keep static status still; motion only signals activity that matters |
| Decorative blinking cursor **[audit: blinking-cursor]** | Remove it from static copy; keep it where people can type |
| Auto-scrolling marquee **[audit: marquee]** | Keep it still, or give people controls to pause and browse |
| Bounce or elastic easing **[audit: bounce-easing]** | Let dialogs and menus settle quickly; save playful motion for moments that suit the product |
| `transition: all` **[audit: transition-all]** | List the properties explicitly |
| Animating `width`, `height`, `top`, `left`, `margin` or `padding` **[audit: animate-layout]** | Animate `transform` and `opacity` only |
| Entrance animations that hide content until they run | Content visible by default; animation is an enhancement, not a requirement |
| No reduced-motion fallback **[audit: no-reduced-motion]** | `@media (prefers-reduced-motion: reduce)` turns movement into a fade or none |
| Autoplay motion longer than 5 s with no pause control | Add pause, stop or hide controls |

## 7. Copy and content

| Tell **[audit]** | Fix |
| --- | --- |
| Unlock, Elevate, Seamless, Supercharge, Revolutionize, Empower, Next-gen, Harness the power, Take it to the next level, Game-changer, Cutting-edge, World-class, Best-in-class, Industry-leading **[audit: buzzword-copy]** | Say what it does, for whom, with a number or a concrete noun |
| "Welcome to X" headline **[audit: welcome-headline]** | The value in one line |
| Lorem ipsum, "Feature one", placeholder names **[audit: placeholder-text]** | Real content |
| Title Case For Every Button And Heading | Sentence case |
| "Submit", "Click here", "Learn more" x 6 | Verb + object, specific link text |
| Repeated labels inside one card | Keep the label once, where it matters |
| Em-dash in every sentence **[audit: em-dash-overuse]** | Use a full stop between separate thoughts; vary punctuation |
| Forced contrast slogans ("Not a feature. A platform.", "Not just X. Y.") **[audit: forced-contrast]** | Explain the distinction when it matters; state the useful information directly |
| Calling something "theater" instead of explaining what is wrong **[audit: theater-copy]** | Name what is ineffective or misleading, and why |
| Invented metrics, testimonials, logo walls or case-study counts **[audit: unverified-proof]** | Use only real material; if it is missing, leave a slot and say what belongs there |
| Four bits of text explaining the same field | One label, one hint, one error; repetition adds reading without helping |
| An error that apologizes or blames the user | Say what happened, what to do, and offer retry |
| An empty state that only says "No data" | Explain what will appear and offer the action |
| A page with no next step | Every screen has a way forward or back |

## 8. Imagery

- Abstract 3D blobs, gradient meshes, floating glass shapes -> the real
  product, the project's own Flow images, or illustrations in one consistent
  style made for this page.
- Stock photos of people pointing at laptops -> real context or none.
- Rough SVG mascots and scenes built from circles and blocks -> a well-made
  illustration, a real photo, or nothing. Placeholder art makes a finished page
  feel unfinished.
- Images in random aspect ratios -> one or two ratios, `aspect-ratio` boxes,
  consistent crops.
- Jagged mask imitating a torn edge -> a prepared cut-out asset or a clean crop.
- A stock-library URL in production -> download and host the asset, or use the
  project's own images.

## 9. The "tasteful" traps

These are the second-order defaults, the looks a model reaches for when it has
been told to avoid the first-order defaults. They are not automatically wrong,
but they are not automatically good either.

- Cream paper + serif + terracotta + italic accent word.
- Near-black + acid green + mono metadata + grid lines.
- Broadsheet rules + zero radius + dense columns + tiny caps metadata.
- Bento + soft shadows + pastel gradient + rounded 24 px tiles.
- Neobrutalist borders + hard shadows + sticker badges.
- "Editorial" layout with a giant pull quote and no real content.
- "Luxury" layout with tiny grey text and enormous empty space.

The test is simple: **would a neighbouring prompt in the same category get this
exact combination?** If yes, change one decision and say which. The signature
element should come from the subject, not from a catalogue of approved looks.

## 10. What to do instead

Positive constraints work better than a list of prohibitions:

1. **Name the job.** One screen, one action, one focal point.
2. **Use the subject's material.** Its vocabulary, artefacts, places, tools,
   textures and numbers are where a distinctive look comes from.
3. **Borrow structure, not skin.** Study the category leaders for where things
   go; invent the surface.
4. **Commit to one signature.** One bold idea, executed in type, colour, shape
   and motion, beats ten timid ones.
5. **Design the states.** Empty, loading, error, first-run, long content,
   0/1/many. The states are the product.
6. **Remove one accessory.** Before shipping, take one thing away: a section,
   a colour, half the borders. Chanel's rule works on interfaces.
7. **Look at it.** A screenshot at 1440 and 375 px catches what code review
   never will.
