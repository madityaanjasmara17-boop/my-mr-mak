---
description: Design or redesign a UI that people actually like, not a generic AI look (/ui-taste <screen, page or file> [audit])
argument-hint: <what to design or the file to improve, e.g. "landing page Klip Studio" or "desktop/renderer/index.html"> [audit]
---

Run the `ui-taste` skill for: `$ARGUMENTS`

1. Read `.agents/skills/ui-taste/SKILL.md` and follow it, starting with
   `knowledge/ui-taste.md` (the user's own taste).
2. Write the design brief (direction, feeling, references, type, colour,
   shape, signature, motion, banned defaults) before any code.
3. Build, then run
   `node .agents/skills/ui-taste/scripts/slop-audit.mjs <files>` and fix every FAIL.
4. Render at 1440 px and 375 px, critique the screenshots with
   `references/critique.md`, and iterate until every rubric axis is 4 or more
   (at least two rounds).
5. With the last word `audit`, only audit and critique the existing UI and list
   the fixes, most important first, without changing files.
6. Deliver the screenshots, the brief, the audit result and the last scores.
