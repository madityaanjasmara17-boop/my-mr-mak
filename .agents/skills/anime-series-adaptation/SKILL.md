---
name: anime-series-adaptation
description: 'Run an anime series from a novel instead of inventing scenes: write the novel in arcs, keep it 1-4 arcs ahead of the anime, adapt one arc per batch of 6 episodes of exactly 21:00 (or a recorded short arc of 1-5), trace every episode and every line back to novel chapters, keep one series bible for faces, voices and canon, and once episode 6 exists make the opening and ending songs and their videos. Use for "bikin anime", "buat anime", "lanjutkan anime", "anime seri", "novel lalu anime", "biar cerita konsisten", "opening dan ending", "lagu opening", "jangan asal nebak", a new anime project, or any request that starts or continues an anime series.'
card-type: animation
---

# Anime series adaptation

The anime is made **from the novel**, never straight from the request. The novel
holds the truth; the episodes only show part of it. That is what keeps a long
series consistent: nobody has to guess what happens next, because it is already
written.

Read `AGENTS.md` and [the mandatory workflow](../../../processes/mandatory-workflow.md)
first. This skill adds the series layer above
[anime-director](../anime-director/SKILL.md) (the e-konte),
[blender-flow-vids-director](../blender-flow-vids-director/SKILL.md) (Blender →
Flow → Vids) and [film-voice-cast](../film-voice-cast/SKILL.md) (the final voice
stage). It replaces none of them: every episode is made through them.

## The rules

These are the user's, fixed on 2026-11-14:

1. **Novel first, in arcs.** Before any episode is planned, the arc it adapts is
   prose in `novel/`, with chapters, a turn and its canon recorded.
2. **One arc = 1-6 episodes.** A batch under "buat anime" / "lanjutkan anime" is
   **always 6 episodes** of 21:00. A shorter arc only with a written reason
   (`"short": "…"`); never more than 6 from one arc.
3. **Every episode is exactly 21:00** (1,260 s) of story. If the OP and ED are
   cut into the episodes, the story body is 21:00 minus them, and the field says
   so.
4. **The novel stays 1-4 arcs ahead of the anime.** After every batch, write the
   next arc **immediately** — the novel must never be overtaken ("tidak kebalap
   sama anime"). Past four written arcs, stop writing ahead.
5. **Once 6 episodes exist, the opening, the ending and both songs are made.**
   They are the next required deliverable, not an extra.
6. **No invented material.** Every character, place, prop and spoken line on
   screen exists in the novel and in the series bible. A new idea is written into
   the novel first, then the bible, then the anime.
7. **Anime only.** "Film" here means the anime series; do not turn a series
   request into a short film or a one-off. Every creative choice still goes
   through [creative-edge](../creative-edge/SKILL.md).

## Workflow

### 1. Series bible

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs init --series <slug>
node scripts/new-project-card.mjs --title "<Series>" --group "<chat group>"
```

Fill `mr_mak/series/<slug>/series.json`, replacing every `MRMAK-TODO`:

- `title`, `premise`, `genre` — the premise is one sentence: who wants what, what
  blocks it, and the one thing that makes this story only this story.
- `novel.arcs` — one entry per arc: `id` (A1, A2…), `title`, `status`
  (`written` / `planned`), `chapters`, `episodes`, `file`, `summary`, `canon`.
- `anime` — `current_arc`, `batch_episodes` (6), `theme`, `style_refs`,
  `episodes`, `op_ed`.
- `characters` — the bible of faces: `id`, `label`, `role`, `height`,
  `description`, `voice`, `sheet`. One fixed `voice` description per character
  is reused in every Vids prompt so the voice does not drift between episodes.

### 2. Write the novel arc — before the episodes

Read [references/novel-arcs.md](references/novel-arcs.md). For each arc:

- write `mr_mak/series/<slug>/novel/A<n>.md`: about 8 chapters for a 6-episode
  arc, kishōtenketsu (introduction, development, turn, conclusion), and every
  chapter ends with something that cannot be undone;
- put the spoken lines in the prose, whole, with `(thought)` for what stays
  inner — a line that is not written is never spoken on screen;
- write place, light, positions and sounds in words: the environment lock, the
  Blender room and the SFX are read off this prose;
- record `canon`: who knows what, what is broken or moved, who is missing;
- set the arc `"status": "written"`.

The first batch needs the arc it adapts written **and** the next one on the way.
Write two arcs before episode 1: the one on screen and the one that takes over.

### 3. Plan the batch — always 6 episodes of 21:00

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs next --series <slug>
node .agents/skills/anime-series-adaptation/scripts/series.mjs scaffold --series <slug>
```

`next` prints the six episode slots that are still unwritten and the novel arc
that is due right after them. `scaffold` writes
`mr_mak/productions/<series>_eNN/konte.json` with the bible characters already in
it — the scenes and cuts are still to write.

Per episode in `series.json`: `id`, `title`, `arc`, `chapters` (which novel
chapters it adapts — one chapter is never adapted twice), `seconds` (1260),
`status`, `promise` (what the first minute promises and the last minute pays).

An **episode of 21:00** is not one long scene:

- about **250-420 cuts** at a TV anime average of 3-5 s; `konte.mjs` will tell
  you the average, so write in acts;
- **five acts** with a turn at ~5:00, ~10:00, ~15:00 and a last-act climb —
  episode 1 and episode 6 get the strongest openings;
- **not every chapter is a scene and not every scene is a chapter**: an episode
  covers 1-3 chapters; split a chapter across two episodes only at a real turn;
- the **episode ends on a new question**, not on a summary. Episode 6 ends on the
  image that opens the next arc.

### 4. Make each episode

Each episode is a normal film production, in order:

1. `konte.mjs check --film <series>_eNN` — fix every FAIL, answer every WARN.
2. `konte.mjs board` and `konte.mjs plans` → one Blender/Vids plan per cut.
3. [blender-flow-vids-director](../blender-flow-vids-director/SKILL.md) Stages
   1-4 for every cut of the episode: blocking, Flow references, Vids takes, the
   join into one 21:00 film with its own Vids sound.
4. [film-voice-cast](../film-voice-cast/SKILL.md) on the joined episode.
5. The episode is `done` only when it plays 21:00, every line is in it, and its
   canon matches the ledger.

Reference photos and sheets come from the series bible, not from scratch each
episode: the same character sheet, the same environment master, the same voice.
That reuse is why the series looks like one series.

### 5. After the sixth episode — opening and ending

The rule: **episode 6 exists → OP, ED and both songs are made.** Check first:

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs songs --series <slug>
node .agents/skills/anime-series-adaptation/scripts/series.mjs check --series <slug>
```

- **Songs**: ElevenLabs **API only**, `npm run voices -- music "…" --out
  mr_mak/series/<slug>/op_ed/op.mp3 --seconds 90`
  ([elevenlabs-api](../elevenlabs-api/SKILL.md)). Write the brief first: genre,
  BPM, instruments, vocal type, mood, structure and language; then the lyrics with
  the meaning beside each line. At least two takes each, keep the better one.
  Songs are not character voices, so this is the API route, never MiniMax.
- **Videos**: the OP and the ED each get their own e-konte through
  [anime-director](../anime-director/SKILL.md) — 90 s, 18-30 cuts, no dialogue, so
  [film-voice-cast](../film-voice-cast/SKILL.md) does not run on them. The OP
  promises the arc without spoiling past it and lands its chorus on the title
  card; the ED holds one place, shows the arc's cost and holds its last frame.
- Record `audio` and `video` paths in `anime.op_ed` — the check **warns** while
  episode 6 is still in production and **fails** once episode 6 is marked `done`
  without them.
- If the OP and ED are cut into the episodes, set `"embedded": true` and both
  lengths, and the story body becomes 21:00 minus them (the check enforces it).

### 6. Write the next arc immediately

The moment the batch is planned (not after it is animated — the anime must never
catch up with the prose):

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs next --series <slug>
```

Write the arc `next` names, set it `written`, record its canon, then
`series.mjs check`. Repeat until the novel is **four** arcs ahead, then stop.
The check counts the lead from the newest arc the anime has actually reached, so
it cannot be faked with a field.

### 7. Card and report

An anime is tracked on **three Workspace cards of type `animation`**
([mandatory workflow](../../../processes/mandatory-workflow.md), "An anime's three
cards"):

```bash
node scripts/anime-cards.mjs --series <slug> --start        # series card + voices card
node scripts/anime-cards.mjs --series <slug> --episode 3    # the card for episode 3
```

- **Series** — all eight documents. `series.md` is its **5 · Series bible** tab
  and `anime.html` is the **4 · Anime** index; the cast tab keeps each
  character's first video voice as its playable sample
  ([film-voice-cast](../film-voice-cast/SKILL.md)).
- **Episode** — opened when the episode is opened: characters & roles, the
  episode (cut list, cast, status), cast & voices, log and plan.
- **Voices** — once with the series: characters & roles, cast & voices, log and
  plan.

A card of another type never uses this skill ([mandatory workflow](../../../processes/mandatory-workflow.md),
"Skills follow the card type"). The bible tab is written with:

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs sheet --series <slug> --card workspace/<folder>
```

`series.md` becomes the **5 · Series bible** tab: arcs, the current arc, the
lead, the episodes and their status, the OP/ED, the character bible and the canon
ledger, with the check output at the bottom. Update the execution log after every
finished episode and after the OP/ED; tick the execution plan as you go.

## Checks that must be green

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs check --series <slug>
```

It fails on: an arc on screen that is not written; fewer than 1 or more than 4
written arcs ahead; an arc with more than 6 episodes or fewer than the batch
without a `short` reason; an episode whose length is not 21:00 (or 21:00 minus
the embedded OP/ED); a planned, boarded or animated episode with no konte; a
konte that does not add up to its episode; a character or a spoken line that is
not in the bible; a chapter adapted twice or outside its arc; and, once episode 6
is marked `done`, a missing OP/ED title, brief, song file or video file. It also
runs the real `konte.mjs check` on every episode that has a konte, so the
directing rules fail here too.

Warnings are decisions, not noise: a thin arc, a missing novel lead, chapters
nobody adapts, an OP/ED length away from 90 s, a voice description missing. Fix
it, or keep it on purpose and say why.

## Do not

- Do not plan episode 1 before the arc exists in prose. This is the one rule the
  whole skill is for.
- Do not adapt the whole novel in one batch. One arc per batch, 6 episodes, then
  the next arc.
- Do not let the anime outrun the novel, and do not write five arcs ahead.
- Do not make the OP/ED with MiniMax or a character voice; songs are ElevenLabs.
- Do not reuse a character sheet or a voice from memory: take the file path from
  the series bible, so every episode uses the same one.
- Do not call the series done while an episode is short of 21:00, the OP or ED is
  missing after episode 6, or the novel has no written arc ahead.
