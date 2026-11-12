---
name: ui-taste
description: Mandatory before building, restyling or reviewing any user interface - web and landing pages, app screens, dashboards, desktop panels (Mr. Mak, Klip Studio, Mak Buddy), HTML pages with their own look, artifacts, game menus mocked in HTML - even when the user only says "buat UI", "bikin tampilan", "landing page", "dashboard", "percantik", "redesign", "UI-nya jelek", "kurang menarik" or "generic". Chooses a real design direction from what the category's best products do, writes a short design brief with concrete tokens before any code, builds with craft rules, runs the slop audit, then renders the page at desktop and phone width and critiques the screenshot against a rubric, iterating until it would satisfy a senior designer. Never ships the first draft or a default AI look (Inter + purple gradient + three rounded cards, or the newer default of cream + serif + terracotta).
---

# UI taste

AI-made UI looks generic for two reasons: every decision (font, colour, layout,
copy) gets the statistically average answer, and nobody looks at the rendered
result before calling it done. This skill fixes both.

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

## 0. Scope and what wins

- Inside an existing product, its design system wins: Workspace reports use
  `workspace/_shared/report.css` ([workspace-authoring](../workspace-authoring/SKILL.md)),
  apps keep their tokens. Use this skill to raise quality *within* that system,
  never to bolt on a second theme. A free-standing design (a game demo, a
  landing page, a new app) picks its own direction.
- Game HUDs and menus: visual direction here, engine integration in
  [game-ui-workflow](../game-ui-workflow/SKILL.md).
- Charts: follow a dataviz skill when one is available.
- Read [knowledge/ui-taste.md](../../../knowledge/ui-taste.md) first: it holds
  what this user has liked and disliked. Their taste beats every default below.

## 1. Understand before drawing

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
4. **Real content.** Real text, numbers, names and images from the project
   (Flow images, screenshots, the GDD). Write the actual copy. No lorem ipsum,
   no "Feature One", no fake testimonials.

## 2. Design brief - before any code

```
Direction:  <name> - <one sentence>
Feeling:    <3 words>
References: <products> - borrowing <layout pattern / detail>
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
idea, executed everywhere, beats ten timid ones.

## 3. Build with the craft rules

Full rules with numbers: [references/craft.md](references/craft.md). The ones
that matter most:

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
  (says what to do), long text, 0 / 1 / many items, phone width.
- **Copy is specific.** The headline says what it does for whom. Buttons are a
  verb plus an object ("Buat proyek", not "Submit"). No "Unlock, Elevate,
  Seamless, Supercharge, Revolutionize, Empower, Next-gen".
- **Motion is quiet.** 120-200 ms for UI, ease-out in, ease-in out, transform
  and opacity only, one orchestrated load sequence at most, and
  `prefers-reduced-motion` respected.

## 4. Slop audit

```bash
node .agents/skills/ui-taste/scripts/slop-audit.mjs <file-or-folder> [...]
```

It flags the tells in [references/anti-slop.md](references/anti-slop.md):
default-only fonts, purple/indigo gradients, gradient text, emoji icons,
buzzword copy, lorem ipsum, missing focus styles, missing reduced-motion,
untokenised colour/size/radius sprawl, glass everywhere, the cream-and-serif
default and more. Fix every **FAIL**. A **WARN** may stay only when the brief
chose it on purpose - say so in the delivery. A clean audit is necessary, not
sufficient: it cannot see whether the page is beautiful. Step 5 can.

## 5. Look at it - render, critique, iterate

Never judge UI from the code. Render the real page and screenshot it at
**1440 px and 375 px** wide (plus dark mode when the page has one), in the
project's allowed browser - AdFree Browser per
[processes/adfree-live.md](../../../processes/adfree-live.md) - or in the app's
own window for desktop UI. Then critique the screenshot with
[references/critique.md](references/critique.md):

- 5-second test, squint test, grayscale test, "remove the logo" test.
- Score the ten rubric axes 1-5. **Every axis must reach 4.** Write the three
  biggest problems, fix them, re-render, re-score.
- At least **two rounds** for anything new. The first render is a draft, never
  the delivery.
- Put the reference product's screenshot beside yours. If yours looks cheaper,
  find out exactly why (usually spacing, type scale or too many colours) and fix
  that, not something else.

[examples/](examples/README.md) has a before/after pair - a one-shot AI page
and the same product made with this skill - and lists what each critique round
caught that the audit could not.

## 6. Deliver

Show the final desktop and phone screenshots, the brief (direction, fonts,
palette, signature), the audit result, the last rubric scores, and anything not
verified. When the user reacts ("jelek", "bagus", "terlalu ramai", "suka yang
ini"), add a dated line to [knowledge/ui-taste.md](../../../knowledge/ui-taste.md)
with what they reacted to and why, so the next design starts from their taste.
