---
name: ui-taste
description: Mandatory before building, restyling or reviewing any user interface - web and landing pages, app screens, dashboards, desktop panels (Mr. Mak, Klip Studio, Mak Buddy), HTML pages with their own look, artifacts, game menus mocked in HTML - even when the user only says "buat UI", "bikin tampilan", "landing page", "dashboard", "percantik", "redesign", "UI-nya jelek", "kurang menarik" or "generic". This is the anti-slop gate. It bans the default AI look (Inter-only, purple or indigo gradients, glass everywhere, emoji icons, three identical rounded cards, eyebrow labels, bento by reflex, cream + serif + terracotta, dark neon, invented metrics) and requires a written direction, one signature element, the hard quality floor, the slop audit, and at least two render-and-critique rounds. Never ship a first draft or a template look.
card-type: any
---

# UI taste

AI-made UI looks cheap for two reasons: every decision (font, colour, layout,
copy) gets the statistically average answer, and nobody looks at the rendered
result before calling it done. This skill fixes both. It is deliberately strict:
a page that clears it should look like the best product in its category, not
like a model's default output.

What people actually like is measurable. Visitors judge a page within about
50 ms, mostly on two things: **low visual complexity** and **prototypicality**
(it looks like a good example of its category). Atypical layouts are not rated
beautiful; cluttered ones never are. So the formula is:

> **Familiar structure, distinctive surface, obsessive detail.**

- *Structure* follows what the best products in the category do, so people
  instantly know where things are.
- *Surface* - type, colour, imagery, copy and one signature element - gives it
  an identity nobody would mistake for a template.
- *Detail* - spacing, alignment, states, motion - is what makes it feel
  expensive instead of "asal jadi".

The defaults rotate. Purple gradients, cream editorial, dark neon, neobrutalist
hard shadows and bento grids are all the same failure with different paint:
a decision made by habit instead of for this brief. Banning one default only to
land on the next one is still slop.

## The three tiers

**Floor - never ship.** Contrast, focus, keyboard use, reduced motion, real
facts, a working phone layout, honest states. Non-negotiable. The full list is
in [references/floor.md](references/floor.md).

**Reflex - do not ship without a written reason.** The defaults a model reaches
for: Inter-only, purple gradients, glass, three equal cards, eyebrow labels,
cream + serif + terracotta, dark plus acid green, bento, hero-metric layout,
invented proof. If the brief genuinely needs one, say so in the delivery and
make it specific. The catalogue is in
[references/anti-slop.md](references/anti-slop.md).

**Finish - craft detail.** Optical alignment, tabular numbers, correct curly
quotes, consistent hairline rules, a designed empty state. Fix it when you can
see it. A clean audit is necessary, never sufficient.

## 0. Scope and what wins

- Inside an existing product, its design system wins: use the project's
  tokens and components. In this workspace, Workspace reports use
  `workspace/_shared/report.css` and the `workspace-authoring` skill, and apps
  keep their tokens. Use this skill to raise quality *within* that system,
  never to bolt on a second theme. A free-standing design (a game demo, a
  landing page, a new app) picks its own direction.
- If the user names a specific look, their words win. This skill governs the
  parts they left free.
- Game HUDs and menus: visual direction here, engine integration in the
  project's game UI skill when it has one. In this workspace:
  `game-ui-workflow`.
- Charts: follow a dataviz skill when one is available.
- Read the project's `knowledge/ui-taste.md` if it exists (in this workspace:
  `knowledge/ui-taste.md`). It holds what this user has liked and disliked. If
  there is no such file, start from the defaults here and keep a local taste log
  beside the project. The user's taste beats every default below.

## 1. Choose the mode

The same visual rules do not produce the same page for a landing page and a
dashboard. Name the dominant job before drawing, then follow the mode's rules in
[references/modes.md](references/modes.md):

| Mode | Typical product | First screen must do |
| --- | --- | --- |
| **Persuade** | landing, campaign, sales | explain the offer and make the action obvious |
| **Operate** | app, dashboard, editor, admin | put the work itself on screen, no decorative hero |
| **Read** | docs, report, article, changelog | make the title, summary and structure scannable |
| **Experience** | game menu, portfolio, interactive story | establish a world and one clear way in |

Most products mix two modes. Pick the one that owns the first screen and say so
in the brief.

## 2. Understand before drawing

Write these down (in the reply, or in `DESIGN.md` beside the code for larger work):

1. **Who and what job.** The user, the one job of this screen, the single most
   important action. Everything else is secondary and must look secondary.
2. **Three feeling words.** Concrete, not "modern, clean, sleek" (those words
   are banned - they describe every template). Good: "warm, handmade, kampung";
   "precise, fast, nocturnal"; "chunky, loud, toy-like"; "quiet, expensive,
   editorial".
3. **Category and 2-3 real references** the audience already uses and likes.
   Note what they share in *layout* (keep that - it is prototypicality) and
   what makes each *recognisable* (learn from that, don't copy it).
   [references/directions.md](references/directions.md) lists directions with
   reference products; when unsure, look at the real sites.
4. **Material inventory.** Separate what is *real* (names, numbers, prices,
   screenshots, photos, quotes with attribution) from what is *absent*. Never
   invent a metric, testimonial, logo, case-study count or product screenshot.
   If material is missing, design a slot for it and say what belongs there.
5. **Real content.** Real text, numbers, names and images from the project
   (Flow images, screenshots, the GDD). Write the actual copy. No lorem ipsum,
   no "Feature One", no fake testimonials.

## 3. Design brief - before any code

```
Mode:       <persuade / operate / read / experience>
Direction:  <name> - <one sentence>
Feeling:    <3 words>
References: <products> - borrowing <layout pattern / detail>
Material:   real <...> / absent <...>
Type:       display <font> / text <font> / mono <font or none>
            scale ratio <1.2-1.618>, body <px>, line-height, measure
Colour:     bg, surface, text, muted, border, accent (where it is used), semantic
            light AND dark values when the page needs both
Shape:      radius scale, depth language (borders OR shadows), density
Signature:  the one thing people will remember
Motion:     what moves, duration, easing (and the reduced-motion fallback)
Banned:     the defaults this design must not fall back to
```

Choose the direction on purpose. When two directions both fit, build only the
hero / main screen in both, screenshot them side by side, and choose by eye (or
let the user choose). The **signature** is mandatory: oversized numerals, a
ticket-stub card shape, a hand-drawn underline, a batik-derived border, a
chunky toy button, a grain texture, an unusual but readable grid - one bold
idea, executed everywhere, beats ten timid ones. Find it with
[creative-edge](../creative-edge/SKILL.md): name the default and ban it,
generate ideas through lenses, score them and pick one - never the first idea.
Button personalities and delight moments:
[creative-edge references/ui-signature-ideas.md](../creative-edge/references/ui-signature-ideas.md).

## 4. Build with the craft rules

Full rules with numbers: [references/craft.md](references/craft.md). The ones
that matter most:

- **Tokens first.** Every colour, font, radius and spacing step comes from a
  declared token set. No literal colour or `font-family` outside the token
  block. This is what makes a page feel like one system instead of a collage.
- **Type does most of the work.** One display face with character plus one
  text face (or one superfamily). Body 16-18 px, line-height 1.5-1.65,
  55-75 characters per line. Display tight (line-height 1.0-1.15, tracking
  -0.02 to -0.04 em). Hierarchy from size + weight + colour together, not bold
  everywhere. `text-wrap: balance` on headings, tabular numbers in data.
- **Colour from neutrals up.** Tint the greys toward the accent hue; never
  pure #000 on pure #fff. One accent, used for actions and key data only.
  Contrast at least 4.5:1 for text. Dark mode is designed, not inverted:
  surfaces get *lighter* as they rise, the accent is desaturated.
- **Space shows structure.** A 4/8 px scale; related things close, groups far
  apart; separate with space before lines, lines before boxes. At most two
  levels of containment - no card in a card in a card. One focal point per
  screen; vary section rhythm so a page is not a stack of identical bands.
- **One depth language.** Hairline borders *or* soft layered shadows, one
  radius family, one icon set at one stroke width. No emoji as interface icons
  unless the brand is deliberately playful.
- **Every state exists.** Hover, active, focus-visible, disabled, loading
  (skeleton in the real layout), empty (helps and offers the action), error
  (says what to do), long text, 0 / 1 / many items, phone width. A control
  without states is not finished.
- **Copy is specific.** The headline says what it does for whom. Buttons are a
  verb plus an object ("Buat proyek", not "Submit"). No "Unlock, Elevate,
  Seamless, Supercharge, Revolutionize, Empower, Next-gen".
- **Motion is quiet.** 120-200 ms for UI, ease-out in, ease-in out, transform
  and opacity only, one orchestrated load sequence at most, and
  `prefers-reduced-motion` respected.
- **The first screen fits.** The headline, one sentence and the primary action
  are visible at 1280 x 800 without scrolling. A hero that needs a scroll to
  show its button is a navigation problem disguised as a design.

## 5. Slop audit

```bash
node <skill-dir>/scripts/slop-audit.mjs <file-or-folder> [...]
```

In this workspace, `<skill-dir>` is `.agents/skills/ui-taste`.

It flags the tells in [references/anti-slop.md](references/anti-slop.md):
default-only fonts, purple/indigo gradients, gradient text, emoji icons,
buzzword copy, lorem ipsum, missing focus styles, missing reduced-motion,
untokenised colour/size/radius sprawl, glass everywhere, the cream-and-serif
default, eyebrow labels, identical card grids, side-tab cards, hard offset
shadows, radial halos, pulsing dots, blinking cursors, marquees, bounce
easing, animated layout properties, `transition: all`, disabled zoom, and more.

Fix every **FAIL**. A **WARN** may stay only when the brief chose it on purpose;
say so in the delivery and in the design brief. A deliberate exception can be
waived in place with `slop-ignore: <rule>` (or `data-slop-ignore="<rule>"`) and
a reason; the waiver documents a choice, it does not hide one. An **INFO** is a
question, not a verdict. A clean audit is necessary, not sufficient: it cannot
see whether the page is beautiful. Step 6 can.

## 6. Look at it - render, critique, iterate

Never judge UI from the code. Render the real page and screenshot it at
**1440 px and 375 px** wide (plus dark mode when the page has one), in the
project's allowed browser. In this workspace, use AdFree Browser per
`processes/adfree-live.md`, or the app's own window for desktop UI. Then
critique the screenshot with [references/critique.md](references/critique.md):

- 5-second test, squint test, grayscale test, "remove the logo" test.
- Score the ten rubric axes 1-5. **Every axis must reach 4.** Write the three
  biggest problems, fix them, re-render, re-score.
- At least **two rounds** for anything new. The first render is a draft, never
  the delivery.
- Put the reference product's screenshot beside yours. If yours looks cheaper,
  find out exactly why (usually spacing, type scale or too many colours) and fix
  that, not something else.
- If a fresh-context reviewer is available, give it only the screenshot, the
  mode and the three feeling words. Ask what the product is, what to do first,
  and which three things look cheapest. Do not defend the work; fix the list.

[examples/](examples/README.md) has a before/after pair - a one-shot AI page
and the same product made with this skill - and lists what each critique round
caught that the audit could not.

## 7. Deliver

Show the final desktop and phone screenshots, the brief (mode, direction, fonts,
palette, signature), the audit result, the last rubric scores, and anything not
verified. When the user reacts ("jelek", "bagus", "terlalu ramai", "suka yang
ini"), add a dated line to the project's taste log, in this workspace
`knowledge/ui-taste.md`, with what they reacted to and why, so the next design
starts from their taste.

## The hard bans

These are the short version. The reasons and the full list are in
[references/anti-slop.md](references/anti-slop.md); the usability floor is in
[references/floor.md](references/floor.md).

1. No default-only typeface (Inter, Roboto, Poppins, Montserrat, Open Sans,
   Geist alone) and no undeclared font stack.
2. No purple/indigo gradient, gradient headline text, neon glow or glass
   everywhere.
3. No cream + high-contrast serif + terracotta by reflex.
4. No three identical rounded cards, identical icon-card grid or bento layout
   chosen by habit.
5. No eyebrow/kicker label above every heading, no tracked all-caps labels, no
   badge above the headline, no numbered labels without a real sequence.
6. No card inside a card inside a card. Two levels of containment maximum.
7. No emoji as interface icons. One icon set, one stroke width.
8. No buzzwords, "Welcome to", lorem ipsum, "Feature One" or placeholder names.
9. No invented metric, testimonial, logo, case-study count or screenshot.
10. No centered reading text, no 120-character lines, no justified body copy.
11. No missing `:focus-visible`, no `outline: none` without a visible
    replacement, no keyboard trap.
12. No motion without `prefers-reduced-motion`, no `transition: all`, no
    animated layout properties, no infinite decorative motion.
13. No low-contrast text, no pure #000 on #fff, no colour-only meaning.
14. No untested phone layout, horizontal scroll, tiny tap targets or
    placeholder-as-label forms.
15. No first draft delivered. No UI delivered without screenshots.

## Sources

The principles here are adapted from Anthropic's frontend-design skill, the
Vercel Web Interface Guidelines, Hallmark, Impeccable, WCAG 2.2 and the
WAI-ARIA Authoring Practices. What each one contributed, with links: 
[references/sources.md](references/sources.md).
