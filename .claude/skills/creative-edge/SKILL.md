---
name: creative-edge
description: Mandatory for every creative decision, even when the user does not ask for creativity - game concepts and every GDD, game mechanics, levels and maps, UI screens, buttons, icons, HUDs, menus, logos, mascots, characters, names, titles, taglines, copy, thumbnails, trailers, anime scenes and project plans. Breaks the AI habit of giving the statistically average answer - names the obvious default and bans it, generates ideas through deliberate lenses, picks ONE differentiator ("satu pembeda") and executes it everywhere, then runs the boredom audit before delivery. For a GDD it compares the game with the reference game the user named (kept / changed / the one differentiator, clone-distance table), so the game is recognisably of its genre but never a near-copy, never generic and never boring. Also use for "lebih kreatif", "jangan generic", "jangan biasa", "kasih pembeda", "ide unik", "beda dari game X", "bikin seperti game X tapi", "tombol keren", "desain menarik", "membosankan", "monoton", "asal jadi".
card-type: any
---

# Creative edge

An AI left alone gives the most probable answer: the coin, the upgrade shop, the
purple gradient, the pill button with an arrow, the game called "Shadow Realm".
Each one is reasonable; together they make work the user has seen a hundred
times. The user notices and counts every one of them - the buttons, the
spacing, the name, the loop - and reads them as "the AI did not care".

This skill replaces the probable answer with a chosen one. It does not replace
craft: UI still goes through [ui-taste](../ui-taste/SKILL.md), Roblox games
still follow [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md). It decides *what
idea* those skills build.

> **Familiar where it helps people, different where they will notice, and one
> difference that nobody else has.**

## 0. Where it applies

Every output with a creative choice in it: a game concept or GDD, a mechanic, a
level, a UI screen, one button, an icon set, a mascot, a character, a name, a
tagline, a thumbnail, an anime cut, even the shape of a plan. Small items get
the short loop (§2, one pass); a GDD, a new product or a whole UI gets every
step. The user's own idea always wins: when they already chose the
differentiator, sharpen it, never replace it.

Read [knowledge/creative-taste.md](../../../knowledge/creative-taste.md) first:
what this user found fresh, boring or "terlalu mirip". Their reactions beat
every rule below.

## 1. Name the default, then ban it

Before any idea, write down the answer every AI would give - the **default
list**. For a horror escape game: dark house, chasing monster, find keys, jump
scares, flashlight. For a button: rounded pill, gradient, arrow icon, "Get
Started". Writing them is what lets you avoid them.

Then mark each default as **keep** (it is genre DNA the player expects - the
key that opens a door), **twist** (keep the job, change the form) or **ban**.
Most defaults should be twisted or banned. Nothing reaches the delivery as a
default nobody decided on.

## 2. Diverge with lenses, never with "brainstorm"

"Think of creative ideas" returns the same defaults again. Force new angles
with the lenses in [references/lenses.md](references/lenses.md): inversion,
transplant from another genre or a non-game world, local specificity, a hard
constraint, a material or physical metaphor, scale or time shift, emotion
first, the enemy's point of view, exaggeration, removing the core thing.

- For a GDD, a product, a mascot or a whole UI: at least **8 raw ideas from at
  least 4 different lenses**, written as one line each. For a single button,
  name or icon: at least **4 ideas from 2 lenses**. More is welcome; there is
  no upper limit.
- Raw ideas may be strange. Do not judge while generating.
- Local specificity is a strong lens for this user's work (kampung, warung,
  angkot, ronda malam, mudik, gentong, layangan, pasar malam, wayang, batik,
  sinetron, ojol), used when it fits the project - never pasted on as a theme.

## 3. Converge: pick ONE differentiator

Score every raw idea 1-5 on the five Fs:

| F | Question |
| --- | --- |
| **Fresh** | Has the user, or a player of the reference game, already seen this? 5 = never in this genre |
| **Felt** | Does the player or viewer notice it in the first minute (UI: first 5 seconds) without being told? |
| **Fit** | Does it serve the core job and the genre, so fans still recognise what it is? |
| **Feasible** | Can we build it with our tools (Roblox Studio for Roblox games, Blender for non-Roblox/animation, Google Flow, ElevenLabs, MiniMax, HTML/CSS) in this project's time? |
| **Fun** | Does it make a moment someone will retell or screenshot? |

Pick the idea with the best total **and no score under 3**. That is the
**pembeda** (the one differentiator). One, not five: one strong difference
executed everywhere beats five weak ones. Other good ideas go in a short
"Later / not chosen" list, never silently into the build.

Write it as one sentence a player would say to a friend:
"It's a horror escape where *the house rearranges itself every time you blink*."
If that sentence still describes the reference game, it is not a
differentiator - go back to §2.

## 4. Execute it everywhere

A differentiator that lives in one paragraph is decoration. It must reach:

- **Game:** the core loop (not only the skin), the name, the first 10 seconds,
  the tutorial, one signature mechanic or enemy, the HUD, the thumbnail and
  icon, the store item names and a sound.
- **UI:** the signature element of the ui-taste brief, the primary button, the
  empty state, the loading state, the success moment, the copy voice.
- **Character or mascot:** silhouette, one prop or habit, how it moves, how it
  talks.

List where it appears. If it appears in fewer than three places, it is not
executed yet.

## 5. GDD: different from the reference game

When the user names a game ("seperti game X", "mirip X tapi"), the GDD gets a
**Differentiator** section near the top, built with
[references/gdd-differentiator.md](references/gdd-differentiator.md):

1. **Reference DNA** - what players of the reference love (keep that: it is why
   the user named it) and what is just habit.
2. **Kept / Changed / Pembeda** table.
3. **Clone-distance table** across eight axes (setting, core verb, goal, fail
   state, progression, signature mechanic, art direction, monetization). The
   game must differ on **at least four axes, and at least two of them must be
   core rules** (core verb, goal, fail state, progression, signature mechanic).
   A new setting and new art on the same loop is a reskin, not a new game.
4. The pembeda sentence, its five-F scores, where it appears (§4), and how the
   tutorial teaches it.
5. **Never copy** the reference's name, characters, logo, art, music, levels or
   exact items. Borrow structure and feel, invent everything you can see or
   hear.

Without a named reference, compare with the top games of the genre instead.

## 6. UI, buttons and visual design

Process and craft come from [ui-taste](../ui-taste/SKILL.md). This skill adds:

- The **signature** in the brief comes from §2-3, not from the first idea.
- Every interactive element gets a personality: idle, hover, press (a physical
  answer: it sinks, stamps, clicks, tears), focus and a success moment.
  Ideas and the CSS behind them:
  [references/ui-signature-ideas.md](references/ui-signature-ideas.md).
- One **delight moment** per screen that nobody asked for and everybody notices
  (a stamp on save, a gentong lid that pops open on a reward, a number that
  rolls like an odometer) - quiet, fast and respecting reduced motion.
- Game UI follows the game's pembeda: a horror game's buttons are not a
  dashboard's buttons.

## 7. Boredom audit - before anything is delivered

Run the checks in [references/boredom-audit.md](references/boredom-audit.md):

- **Swap test** - swap in another game's or product's name. If nothing breaks,
  it is generic.
- **Retell test** - can a player tell a friend what is different in one
  sentence?
- **First-minute test** - is the pembeda felt in the first minute (UI: 5 s)?
- **Default count** - how many §1 defaults survived without a decision? Zero.
- **Effort test** - would the user find a part that looks "asal jadi"? Fix it.

For text deliverables (GDD, pitch, copy, plans) also run:

```bash
node .agents/skills/creative-edge/scripts/generic-check.mjs <file-or-folder> [...] [--gdd]
```

It flags generic phrases in English and Indonesian ("fun and engaging",
"immersive", "seru dan menantang", "Shadow Realm"), feature lists without a
twist, and with `--gdd` checks that the Differentiator section, the clone-
distance table and the pembeda sentence exist. Fix every **FAIL**. A clean run
is necessary, not sufficient - the human tests above decide.

## 8. Work like it matters - no lazy shortcuts

- Never deliver the first idea as the only idea. Show the default list you
  banned and the pembeda you chose, in a few lines, so the user can see the
  thinking and redirect.
- Visual work is looked at, not imagined: render, screenshot, critique (ui-taste
  §5) - at least two rounds.
- When a choice is genuinely the user's (two pembeda that change the whole
  game), show both in one line each and recommend one. Otherwise decide.
- When the user reacts ("bosen", "mirip banget", "nah ini beda", "keren"), add a
  dated line to [knowledge/creative-taste.md](../../../knowledge/creative-taste.md).

## 9. Deliver

With the work, say in a short block: the banned defaults, the pembeda sentence
and its scores, where it appears, the clone-distance result (GDD), the
generic-check result, and anything not verified.
