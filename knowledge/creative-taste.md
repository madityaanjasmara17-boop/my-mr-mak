# Creative taste - what this user finds fresh or boring

Read by the [creative-edge](../.agents/skills/creative-edge/SKILL.md) skill
before every concept, GDD, UI signature, name or character. Newest entry first.
Each entry: date, what the user reacted to, the reaction, and the lesson for
the next idea. The user's taste beats every default in the skill. UI-specific
reactions also go to [ui-taste.md](ui-taste.md).

## 2026-11-16 - short image prompts beat long ones

- **Reaction:** the user compared Google Flow results and said the simple
  prompt ("seorang gadis penyihir dengan memakai rok, jubah, rambut putih,
  remaja. no background, dengan 3 sudut depan samping belakang") makes pictures
  that are prettier than the agents' long, detailed prompts.
- **Lesson:** an image prompt is a caption, not a specification. Give the
  subject and one to three design words, then only the view, pose or background
  words the picture needs; never add style, quality, lighting or camera words.
  Identity comes from the attached reference. Under 25 words, always
  ([simple-image-prompts](../.agents/skills/simple-image-prompts/SKILL.md)).

## 2026-11-14 - generic, boring and too-similar work rejected

- **Reaction:** the agents should be more creative in everything - UI, buttons,
  design, GDD planning - and never generic, ordinary or boring for the player.
  A game GDD needs **one differentiator** and must not be too similar to the
  game it is modelled on. "Jangan malas": the user counts the UI and every
  detail, and notices work that is "asal jadi", like an AI that does not care.
- **Lesson:** every creative output names its default answer and bans it,
  generates ideas through lenses, and delivers one chosen pembeda executed in
  at least three places. A GDD shows the Differentiator section (kept / changed,
  clone distance at least 4 of 8 axes with 2 core rules) and passes
  `generic-check.mjs --gdd`. The weakest detail (third button, empty state,
  store item names) gets the same care as the hero.
