# Writing the novel arcs

The novel is the script supervisor. Every cut, every line and every new face in
the anime must already exist in prose, so nobody guesses. Read this before
writing `novel/A<n>.md`.

## 1. The arc is the unit

An **arc** is a complete promise-and-payoff: a want, an obstacle that escalates,
a turn where the hero learns or loses the wrong thing, and an ending that changes
the world enough that the next arc cannot start from the same place.

- **1-6 episodes of 21:00** adapt one arc. Six is the default batch; a shorter
  arc is allowed only with a recorded reason (`"short": "…"`).
- A 6-episode arc is roughly **8 chapters of 2,500-4,000 words** — about
  20,000-30,000 words. Chapters are scene-sized, not episode-sized: an episode
  covers 1-3 chapters and one chapter may span two episodes.
- Before writing, decide the **arc question** ("can she keep the promise without
  becoming her father?") and the **answer the arc gives** (yes, at a cost). If
  those two lines are not interesting, no amount of scene work saves it.

## 2. Structure that survives adaptation

Use **kishōtenketsu** inside the arc, and jo-ha-kyu inside each episode:

| Part | Chapters (8) | Job | What the anime does with it |
| --- | --- | --- | --- |
| Ki · introduction | 1-2 | the world as it is, the want, the ordinary that is about to break | episode 1 opens quiet and wide, ends on the break |
| Shō · development | 3-4 | the attempt, allies, rules of the obstacle, a small win | episodes 2-3, the "how it works" stretch |
| Ten · twist | 5-6 | the thing that was true is not, the cost lands on someone else | episodes 4-5, the change of direction |
| Ketsu · conclusion | 7-8 | the choice, the price, the world after | episode 6, the turn that opens the next arc |

Write the **turn** first, then the ending, then the opening. A novel written in
order tends to protect its hero; a novel written from the turn does not.

## 3. What the prose must contain (the anime reads it literally)

Per chapter, write these down in words — not as notes:

1. **Place and light**: the room, the weather, the time of day, where the light
   comes from. The anime's environment lock and Blender room come from here.
2. **Blocking**: who stands where, who is turned away, who holds what. This is
   the 180° line and the staging later, so write positions, not moods alone.
3. **Every spoken line**, whole, with who says it and how. If it is not in the
   prose, the character does not say it on screen. Inner thought stays inner:
   mark it `(thought)` so the anime keeps it out of the dialogue.
4. **The five senses of the key beat**: what is heard, what smells, what is cold.
   Sound design and SFX come from this.
5. **What changes**: at the end of every chapter, one thing is now different and
   cannot be undone. If nothing changed, the chapter is not needed.

## 4. The canon ledger

`anime.episodes` may only adapt what the arcs record, so each arc ends with its
`canon` list. Write facts, not summaries:

- who knows what, and from which chapter (`Mira learns the debt is her mother's, ch. 5`);
- what is physically changed (`the shrine door is cracked, left panel`);
- who is alive, missing, wounded, or no longer trusted;
- objects that move (`the blue notebook goes from Mira to Toma, ch. 7`);
- chains that must not be broken later (`the train only runs at 5:40`).

A new episode may not contradict a ledger line. If it must, the novel changes
first, then the ledger, then the anime.

## 5. Staying 1-4 arcs ahead

The lead is counted from the **newest arc the anime has reached**, not from a
field the agent typed. After every batch of episodes, write the next arc
immediately: `series.mjs next` prints exactly which one is due. Stop at four
written arcs ahead — the point of the lead is that a later episode can still
change the next arc. Five arcs of locked prose is a different, worse show than
four.

Order of work, never reversed:

1. novel arc written, status `written`, canon recorded;
2. `series.mjs check` green;
3. only then plan or shoot the episodes that adapt it.

## 6. A chapter, worked

```
Ch. 5 — The 5:40 (turn)
Rain on the shrine roof, 5:31 a.m., the light grey and coming from the east
window. Mira stands at the door with the blue notebook; Toma is on the step,
back to her, umbrella closed and dripping. She does not step out.
  MIRA: 「その電車、今日は来ないよ。」 (That train is not coming today.)
  TOMA: 「知ってる。」 (I know.)
  (thought) He knows. He has known since the funeral, and he let me run.
She puts the notebook down between them, on the dry stone, and does not look at
him. The 5:40 does not come. The rain stops at 5:44.
Change: she stops protecting him from the truth; the notebook is now his to take.
Canon: Toma knew since ch. 3; the notebook is on the shrine step, wet at one corner.
```

Everything the anime needs is in it: place, light, positions, the turn, two
lines, the sound, the object's new place, and what can never be undone.
