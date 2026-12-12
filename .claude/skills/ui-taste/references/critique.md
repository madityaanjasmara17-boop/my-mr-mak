# Critique the screenshot

Judge the rendered page, never the code. Take screenshots at 1440 px and
375 px (and dark mode if the page has it), look at them at full size, then run
the quick tests and score the rubric. Write the scores down - vague praise
("looks clean") is not a review.

## Before the visual critique

Two gates must pass first:

1. **Audit clean.** `node scripts/slop-audit.mjs <files>` reports no FAIL. Every
   WARN is either fixed or explained in the delivery.
2. **Floor pass.** The checklist in [floor.md](floor.md) passes on the rendered
   page: keyboard, focus, contrast, 320 px, 200% zoom, reduced motion, empty
   and error states.

A beautiful screenshot of a page that fails the floor is not a good page.

## Quick tests

1. **5-second test.** Look for five seconds, look away. Can you say what this
   is, who it is for and what to do next? If not, hierarchy or copy fails.
2. **Squint test.** Blur your eyes (or look at a 25% thumbnail). There should
   be one clear focal point and an obvious reading order - not an even grey
   texture, and not five things shouting.
3. **Grayscale test.** Without colour, does hierarchy still work? If it relies
   on colour alone, fix size, weight and spacing.
4. **Remove-the-logo test.** Cover the name. Could this be any of a thousand
   other products? If yes, the surface has no identity - strengthen type,
   colour, imagery and the signature.
5. **Category shelf test.** Put three real category leaders beside yours at the
   same width. Does yours belong on the shelf, or does it look like the cheap
   one? Name the exact cause: spacing, type scale, colour, imagery, density.
6. **AI-article test.** If this screenshot appeared in an article titled
   "AI-generated websites all look the same", would it be used as an example?
   If yes, change the default it shares with the others.
7. **Mode test.** Does the first screen do the job of its mode? A persuade page
   must explain and offer an action; an operate page must show the work; a read
   page must start reading; an experience page must establish a world and a way
   in.
8. **Stress test.** Long names, big numbers, empty lists, error state, slow
   loading, 375 px, 320 px, 200% zoom, keyboard only (Tab through it - is focus
   always visible?).
9. **Fresh-eyes test.** If a subagent or another model is available, give it
   only the screenshot, the mode and the three feeling words. Ask: what is this
   product, what should I do first, and which three things look cheapest? Do
   not explain or defend. Treat its list as data, not as a verdict.

## Rubric (1-5 each, every axis must reach 4)

| # | Axis | 5 means | Typical causes of a low score |
| --- | --- | --- | --- |
| 1 | First impression and job | Instantly appealing, calm, clearly "for me"; the first screen does its mode's job and shows the action | Clutter, no focal point, template feel, hero hides the action, operate screen opens with a marketing hero |
| 2 | Hierarchy | One focal point, obvious reading order, the primary action is unmissable | Everything the same size, too many accents, two primary buttons, every section shouting |
| 3 | Typography | Faces fit the feeling; clear scale; comfortable reading; display type has character | Default fonts, too many sizes, long lines, loose display text, all-caps labels, italic accent word |
| 4 | Colour | Restrained palette, purposeful accent, good contrast in both themes | Random accents, grey-on-grey text, purple gradients, inverted dark mode, neon glow |
| 5 | Space and alignment | Everything sits on a grid, spacing tells which things belong together | Equal padding everywhere, ragged edges, boxes in boxes, headings closer to the previous section |
| 6 | Identity and signature | Recognisable without the logo; one signature is executed throughout and belongs to the subject | Interchangeable with any template; the signature appears once and is forgotten; the look comes from a catalogue of "tasteful" defaults |
| 7 | Content and copy | Real, specific, concise, in the user's language; no invented proof | Buzzwords, placeholders, "Welcome to", vague buttons, fake metrics or testimonials |
| 8 | States and robustness | Hover, focus, empty, loading, error, long content and first-run all designed | Missing focus ring, blank empty states, layout jumps, broken empty/error states |
| 9 | Responsiveness | Phone layout designed on purpose, touch targets right, no sideways scroll | Desktop squeezed into a column, horizontal scroll, tiny tap targets, text touching the edge |
| 10 | Accessibility and trust | Contrast passes, keyboard works, motion respects preferences, labels and alt text present; no dark patterns | Low contrast, focus removed, endless animation, unlabeled controls, fake urgency or hidden costs |

## Writing the critique

```
Round <n> - <1440 / 375 / dark>
Scores: 1:_ 2:_ 3:_ 4:_ 5:_ 6:_ 7:_ 8:_ 9:_ 10:_
Top 3 problems (most important first), each with the concrete fix:
1. ...
2. ...
3. ...
What the reference does better: ...
What I will remove: ...
```

Fix those three, re-render, re-score. Stop only when every axis is 4 or 5 and
nothing in the quick tests fails. If an axis stays at 3 after two rounds, the
direction itself may be wrong - go back to the brief rather than polishing.

## Questions a senior designer would ask

- What is the one thing a visitor must do here, and is it the most visible thing?
- Why this font, this colour, this radius - for *this* audience?
- What would you remove? (Usually: one section, two colours, half the borders.)
- Where does the eye go first, second, third? Is that the order you intended?
- Which spacing values are not on the scale?
- Does the phone version feel designed or merely stacked?
- What happens with real data - a 40-character name, 0 results, 10 000 items?
- Which parts of this page could only belong to this product? If the answer is
  "none", the surface is still generic.
- If a competitor's page sat beside this one, which would people trust more, and why?
- If the signature element disappeared, would the page still have a point of
  view? If not, the signature is doing all the work and the rest is default.
