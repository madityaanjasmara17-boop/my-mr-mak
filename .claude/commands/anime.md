---
description: Make or continue an anime series from its novel, 6 episodes of 21:00 per arc (/anime <series or request> [lanjut] [op-ed])
argument-hint: <series slug or what to make, e.g. "lanjutkan anime rumah sitaan" or "anime baru: hujan di menara"> [lanjut] [op-ed]
---

Run the `anime-series-adaptation` skill for: `$ARGUMENTS`

1. Read `.agents/skills/anime-series-adaptation/SKILL.md` and follow it. The story
   is a **novel in arcs**; the anime is adapted from it, never invented.
2. No series yet: `series.mjs init --series <slug>` and
   `node scripts/new-project-card.mjs --title "<Series>"`, then fill the bible and
   **write the first two novel arcs** before any episode.
3. An existing series: `series.mjs next --series <slug>` and follow it.
4. A batch under "buat anime" / "lanjutkan anime" is **always 6 episodes**, each
   **exactly 21:00**, traced to novel chapters; a shorter arc only with a written
   `short` reason and never more than 6 from one arc. Every episode goes through
   `konte.mjs check` → `board` → `plans` → blender-flow-vids-director →
   film-voice-cast.
5. **Right after planning the batch, write the next novel arc** — the novel stays
   **1-4 arcs ahead** and is never overtaken. `series.mjs next` names the arc.
6. Once episode 6 exists, make the **opening, the ending and both songs**:
   `series.mjs songs`, songs with the ElevenLabs API (`npm run voices -- music`),
   each video through `anime-director`. Record both in `anime.op_ed`.
7. `series.mjs check` must be green, then `series.mjs sheet --card workspace/<folder>`
   updates the **Series bible** tab. Log every finished episode and the OP/ED in the
   execution log.
8. Anime only: do not turn a series request into a short film.
