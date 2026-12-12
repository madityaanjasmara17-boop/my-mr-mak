# Hoshi Yomi no Tabiji (Anime Series) · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

**Target.** A Japanese-language anime series: Arc A1 = 6 episodes of exactly 21:00, plus an opening and an ending of 90 s each. Episode 1 is the pilot and must be finished first; Episodes 2–6 follow in the same pipeline. Nothing is called done until an episode plays end to end at 21:00 with Japanese dialogue and its verdict insert lands where the konte says.

---

## Phase 0 · Truth first (done before anything is produced)

- [x] Audit the previous session's files instead of trusting them; record what was fake (10 s ElevenLabs SFX passed off as OP/ED, mojibake Japanese in the novel and script, template-only konte for E02–E06)
- [x] Move the bogus OP/ED assets to `op_ed/_drafts/` and set `op_ed.op.audio|video` and `ed.audio|video` to `null`
- [x] Set honest episode statuses: E01 `boarded`, E02–E06 `planned`
- [x] Delete stale konte for E02–E06 rather than leave filler

## Phase 1 · Design

- [x] Series bible in `series.json`: premise, theme 善意は、結果にしか残らない, genre, style refs, three arcs, six episodes, ten characters with fixed voice lines
- [x] Differentiator chosen and enforced: the two-outcome ledger (gold / black, never undone) — the answer to "problem solved or worse"
- [x] Novel Arc A1 written (`novel/A1.md`, 8 chapters, Japanese dialogue, arc question + answer)
- [x] Novel Arc A2 written (`novel/A2.md`, 8 chapters) so the novel stays one arc ahead
- [x] Episode-to-chapter map with no chapter adapted twice (E01:[1,2] E02:[3] E03:[4] E04:[5] E05:[6,7] E06:[8])
- [x] Series design document (`gdd.html`)
- [x] Visuals document with every character, prop and place and its exact Flow prompt (`visuals.html`)
- [x] Map blueprint: route, calendar, and top-down room plans with metre coordinates (`map-blueprint.html`)
- [ ] Arc A3 outline promoted to prose **before** Episode 3 boards, so the novel never falls behind

## Phase 2 · Episode 1 boarding

- [x] E-konte authored: 10 scenes, 211 cuts, exactly 1260 s, average 6.0 s
- [x] `konte.mjs check` passes; three documented WARNs (S01B, S02, S02C have dialogue with no listener to cut to — each has a written reason in the scene `purpose`)
- [x] Readable storyboard board (`konte.md`, 64 KB)
- [x] One director plan per cut: ten scene plans `plan_S01…S05B.json` cover all 211 cuts, each cut with its camera rail and aim, lens, action, dialogue and character keys, reviewed against the map blueprint (the planning pass's visibility reports were fixed, not explained away)

## Phase 3 · Reference images (Google Flow, AdFree Browser)

- [x] Blocking set identified: Elia, Fio, crowd types, the hourglass, the windmill sail, the Zephyria valley, the mill-top platform
- [x] One numbered Flow batch message (≤24 items) with all 11 character sheets, 12 prop sheets and 8 environment masters — sent as 24 numbered items, then a second batch for what did not arrive
- [x] Wait once, download all, save to `visuals/`, and check each against its written description line for line
- [x] Re-generate only the failures, in a second batch, with the approved sheet attached (the five missing items, then Selena and Noa for printed view labels)
- [x] Approve the sheets (a sheet is approved only when face, costume, prop and line weight all match) — 32 figures, 32 with an image, all non-MC sheets redrawn from one-line captions

## Phase 4 · Blender blocking (mandatory before Vids)

- [x] Open the user's running Blender through the MCP add-on (never `blender -b`, never a CLI build)
- [x] Build the eight Episode 1 rooms to the metre sizes in `map-blueprint.html` — saved as reusable masters in `mr_mak/productions/tabi_no_majo_e01/blender_masters/`
- [x] Place proxy figures at the fixed heights (Elia 1.58, Livia 1.68, Fio 1.52) at the konte's staging coordinates
- [x] Set the cut camera from each plan (shot size, angle, lens, move) and render one blocking frame per cut — 211 stills, one per cut
- [x] Check every blocking frame against `konte.md`: eyelines, 180° line, the hourglass on the left hip, light direction per city — a numpy scan flagged every near-single-colour frame, and each one was read by eye
- [x] Fix and re-render failures before any Flow or Vids work is spent on that cut — 16 stamped frames down to 8 accepted extreme close-ups of the stand-in, plus four staging faults
- [x] Save the blocking renders to `blocking/` and keep the `.blend` per episode — stills and per-segment chunks in `temp_disposable/tabi_e01_*`, room masters per room

## Phase 5 · Google Vids generation (pilot first)

- [ ] Validate the route on one real cut (C001): Omni, 1080p, Lanskap, duration = the cut, Japanese dialogue in the prompt, character sheet + environment master attached
- [ ] Judge the take against the blocking frame and the lock; if the route cannot hold a face across cuts, stop and change the route before spending 211 generations
- [ ] Generate Episode 1 cut by cut, accepted takes only, into `segments/`
- [ ] Strip the watermark (`scripts/remove_vids_watermark.mjs`) and verify each accepted take's duration against its `trim`
- [ ] Same pipeline for Episodes 2–6 once their konte exists

## Phase 6 · Join and finish

- [ ] Join Episode 1 with `vse_edit.py` (crossfade 0, durations from each `trim`) to exactly 21:00
- [ ] Check the join: no black frame, no duplicated cut, audio continuous, verdict insert where the konte puts it
- [ ] Final voice stage on the joined film: Cleanvoice separation where music must stay, one track per character with 3 s between cuts, Seed-VC in Colab, lines back at their original times
- [ ] Publish the cast tab (photo, name, description, personality, playable sample, main → supporting → recurring NPC)
- [ ] `final_renders/tabi_no_majo_e01_final.mp4`, 1920×1080, 24 fps, stereo, 21:00 exact

## Phase 7 · OP and ED (only after Episode 6 exists)

- [ ] OP song 星の足跡, 90 s, Japanese lyrics, ElevenLabs API, at least two takes
- [ ] ED song 夜明けの灯火, 90 s, Japanese lyrics, at least two takes
- [ ] OP and ED videos directed through `anime-director` (cut list, then Vids) and joined at the head and tail of each episode
- [ ] Record both files in `series.json` and stop reporting them as missing

## Phase 8 · Series check

- [ ] `series.mjs check` green with every episode status true
- [ ] `konte.mjs check` green for every episode
- [ ] All six episodes exist at 21:00 with Japanese dialogue
- [ ] Workspace card holds the films, e-konte, character sheets and the series bible tab
- [ ] `workspace/workspace.json` updated with the card's real state

---

## Honest blockers, written where they happened

- **Blender MCP was not connected** during the boarding phase, so Phase 4 could not start. Blender blocking is not optional in this pipeline; the episode does not move to Vids without it.
- **OP/ED songs are deliberately absent.** They are due only after Episode 6, and the previous session's files were sound effects with song names on them.
