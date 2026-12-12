---
description: Design or redesign a UI that people actually like, not a generic AI look (/ui-taste <screen, page or file> [audit])
argument-hint: <what to design or the file to improve, e.g. "landing page Klip Studio" or "desktop/renderer/index.html"> [audit]
---

Run the `ui-taste` skill for: `$ARGUMENTS`

1. Read `.agents/skills/ui-taste/SKILL.md` and follow it, starting with
   `knowledge/ui-taste.md` (the user's own taste).
2. Choose the mode (persuade / operate / read / experience) and write the
   design brief before any code: direction, feeling, references, material,
   type, colour, shape, signature, motion, banned defaults. Never invent
   metrics, testimonials or logos.
3. Build with tokens and the craft rules, then pass the floor in
   `references/floor.md`: focus, keyboard, contrast, states, phone width,
   reduced motion.
4. Run `node .agents/skills/ui-taste/scripts/slop-audit.mjs <files>` and fix
   every FAIL. Every WARN is fixed or explained; a deliberate exception gets a
   `slop-ignore: <rule>` comment with the reason.
5. Render at 1440 px and 375 px, critique the screenshots with
   `references/critique.md`, and iterate until every rubric axis is 4 or more
   (at least two rounds). Do not judge UI from code.
6. With the last word `audit`, only audit and critique the existing UI and list
   the fixes, most important first, without changing files.
7. Deliver the screenshots, the brief, the audit result and the last scores.
