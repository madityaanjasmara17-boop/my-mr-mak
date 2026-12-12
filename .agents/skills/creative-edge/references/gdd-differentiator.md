# GDD differentiator

Every GDD has a **Differentiator** section right after the pitch. When the user
names a reference game ("seperti X", "mirip X tapi ..."), it is measured against
that game; otherwise against the top games of the genre. The goal is a game
that genre fans recognise in seconds and that nobody can call a copy.

## Template (copy into gdd.html as a section)

```
## Differentiator

Reference: <game(s) the user named, or "top games of <genre>">

### Reference DNA
Loved by its players:  <2-4 things players actually come back for>
Just habit:            <things the genre does because everyone does>

### Kept / Changed / Pembeda
| Element            | Reference does            | We do                          | Why |
| Kept   (DNA)       | ...                       | same job, our own form         | ... |
| Changed (twist)    | ...                       | ...                            | ... |
| Pembeda            | -                         | <the one differentiator>       | ... |

### Clone distance
| Axis               | Reference                 | Ours                           | Different? |
| Setting            |                           |                                | yes / no   |
| Core verb          |                           |                                |            |
| Goal               |                           |                                |            |
| Fail state         |                           |                                |            |
| Progression        |                           |                                |            |
| Signature mechanic |                           |                                |            |
| Art direction      |                           |                                |            |
| Monetization       |                           |                                |            |
Result: <n>/8 axes differ, <m> of them core rules  (needs >= 4 and >= 2 core)

### Pembeda
Pembeda: <one sentence a player says to a friend>
Five Fs: Fresh x/5 · Felt x/5 · Fit x/5 · Feasible x/5 · Fun x/5
Appears in: core loop · name · first 10 seconds · tutorial step · HUD ·
            thumbnail · store item · sound · ...
Tutorial teaches it by: <the step where the player first uses it>

### Banned defaults
<the default list from creative-edge §1 and what replaced each one>

### Not chosen (later)
<other good ideas, one line each - not in the plan unless the user asks>
```

The five **core-rule axes** are core verb, goal, fail state, progression and
signature mechanic. Setting, art direction and monetization change how a game
looks and sells; they do not make it a different game.

## Rules

- **The pembeda changes how the game is played.** A new theme, new art or new
  names alone is a reskin. Test: a blindfolded player who only hears the rules
  read aloud can tell the two games apart.
- **Keep the DNA on purpose.** The user named the reference because of
  something its players love. Find it and keep it, in our own form. Too far
  from the reference is a failure too: the user wanted "like X, but".
- **Felt in the first minute.** Roblox: in the first 10 seconds
  ([roblox-gdd-ship](../../roblox-gdd-ship/SKILL.md) "First 10 seconds"). A
  pembeda unlocked at level 20 is a late feature, not a differentiator.
- **One sentence, said by a player**, not by a marketer. "The house rearranges
  itself every time you blink", not "an innovative dynamic environment
  system".
- **It drives the store too.** Passes and products use the pembeda (a kentongan
  that warns once per round) instead of generic "2x Coins" only.
- **Never copy** names, characters, logos, art, music, levels, exact items or UI
  of the reference. Structure and feel can be borrowed; everything seen or
  heard is ours.
- Ideas the user did not ask for stay in "Not chosen (later)", never in the
  plan (roblox-gdd-ship §1).

## Worked example (fictional)

User: "buat game horror Roblox seperti game escape rumah hantu yang lagi viral".

**Default list (banned or twisted):** dark mansion (banned) · monster chases you
(twisted) · find keys to open doors (kept: DNA) · jump scares (twisted) ·
flashlight battery (banned) · numbered rooms (twisted).

**Lens ideas:**

1. local specificity → a night ronda shift in a kampung; you guard the pos.
2. time shift → the night ends at azan subuh; a real clock is the timer.
3. the other side → you are the ghost trying to get home before dawn.
4. hard constraint → you can only move while the kentongan is beaten.
5. inversion → the monster cannot see you; it hears your footsteps on the
   floor type (tile, wood, gravel).
6. combine needs → one player beats the kentongan rhythm, others move.
7. material → the map is drawn on a ronda roster book that fills in as you go.
8. exaggeration → every house you search makes the kampung one street longer.

**Scores (Fresh/Felt/Fit/Feasible/Fun):** idea 4 = 5/5/4/4/5 (23) · idea 5 =
4/4/5/5/4 (22) · idea 2 = 3/4/5/5/3 (20) · idea 1 = 3/5/5/4/3 (20).

**Pembeda:** "A horror escape where *you can only move while someone beats the
kentongan* - stop the rhythm and everyone freezes, but the thing in the dark
hears the beat too."

**Execution:** core loop (rhythm = movement budget) · name *Kentongan Malam* ·
first 10 seconds (the player spawns at the pos ronda holding the kentongan, the
HUD shows the beat) · tutorial step 2 "beat it to walk" · HUD rhythm ring ·
thumbnail (a hand on the kentongan, eyes in the dark behind) · store: "Kentongan
Bambu Wulung" cosmetic beat sound, "Satu Ketukan Gratis" developer product ·
sound: the beat echoes back wrong when the ghost is near.

**Clone distance:** setting yes · core verb yes (rhythm-gated movement) · goal
yes (survive until subuh, not reach the last door) · fail state yes (heard,
not caught on sight) · progression no (rooms → houses, same structure) ·
signature mechanic yes · art direction yes · monetization yes → **7/8, 4 core**.
Kept DNA: room-by-room tension, keys and locked doors, a run that gets harder.

## Quick examples of reskin vs real pembeda

| Reference genre | Reskin (fails) | Real pembeda (passes) |
| --- | --- | --- |
| Tycoon | "same tycoon, but a warung" | the warung only earns while you are away hiding from debt collectors who visit it |
| Obby | "obby with Indonesian buildings" | the course is a kite string; wind gusts are the checkpoints |
| Tower defense | "tower defense with ghosts" | towers are neighbours you recruit; each one has a sleep schedule |
| Simulator | "pet simulator with kucing kampung" | cats are never owned; they choose which player to follow by what you leave out |
| Horror chase | "chase game in a school" | the monster copies the last player who spoke in voice/text chat |
