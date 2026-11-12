# Critique the screenshot

Judge the rendered page, never the code. Take screenshots at 1440 px and
375 px (and dark mode if the page has it), look at them at full size, then run
the quick tests and score the rubric. Write the scores down - vague praise
("looks clean") is not a review.

## Quick tests

1. **5-second test.** Look for five seconds, look away. Can you say what this
   is, who it is for and what to do next? If not, hierarchy or copy fails.
2. **Squint test.** Blur your eyes (or look at a 25 % thumbnail). There should
   be one clear focal point and an obvious reading order - not an even grey
   texture, and not five things shouting.
3. **Grayscale test.** Without colour, does hierarchy still work? If it relies
   on colour alone, fix size, weight and spacing.
4. **Remove-the-logo test.** Cover the name. Could this be any of a thousand
   other products? If yes, the surface has no identity - strengthen type,
   colour, imagery and the signature.
5. **Reference side by side.** Put a screenshot of a reference product next to
   yours at the same width. Where does yours look cheaper? Name the exact cause.
6. **Stress test.** Long names, big numbers, empty lists, error state, slow
   loading, 375 px, 200 % zoom, keyboard only (Tab through it - is focus always
   visible?).

## Rubric (1-5 each, every axis must reach 4)

| # | Axis | 5 means | Typical causes of a low score |
| --- | --- | --- | --- |
| 1 | First impression | Instantly appealing, calm, clearly "for me" | Clutter, no focal point, template feel |
| 2 | Hierarchy | One focal point, obvious reading order, the primary action is unmissable | Everything the same size, too many accents, two primary buttons |
| 3 | Typography | Faces fit the feeling; clear scale; comfortable reading | Default fonts, too many sizes, long lines, loose display text |
| 4 | Colour | Restrained palette, purposeful accent, good contrast in both themes | Random accents, grey-on-grey text, purple gradients, inverted dark mode |
| 5 | Space and alignment | Everything sits on a grid, spacing tells which things belong together | Equal padding everywhere, ragged edges, boxes in boxes |
| 6 | Identity | Recognisable even without the logo; the signature is executed throughout | Interchangeable with any template; the signature appears once and is forgotten |
| 7 | Content and copy | Real, specific, concise, in the user's language | Buzzwords, placeholders, "Welcome to", vague buttons |
| 8 | States and robustness | Hover, focus, empty, loading, error and long content all designed | Missing focus ring, blank empty states, layout jumps |
| 9 | Responsiveness | Phone layout designed on purpose, touch targets right | Desktop squeezed into a column, horizontal scroll, tiny tap targets |
| 10 | Accessibility | Contrast passes, keyboard works, motion respects preferences, alt text | Low contrast, focus removed, endless animation |

## Writing the critique

```
Round <n> - <1440 / 375 / dark>
Scores: 1:_ 2:_ 3:_ 4:_ 5:_ 6:_ 7:_ 8:_ 9:_ 10:_
Top 3 problems (most important first), each with the concrete fix:
1. ...
2. ...
3. ...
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
- If a competitor's page sat beside this one, which would people trust more, and why?
