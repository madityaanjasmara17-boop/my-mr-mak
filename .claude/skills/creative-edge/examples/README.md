# Examples

- [before-generic-gdd.md](before-generic-gdd.md) - what the probable answer
  looks like: every line survives the swap test, the store is defaults only,
  there is no Differentiator section. `generic-check.mjs --gdd` fails it.
- [after-differentiated-gdd.md](after-differentiated-gdd.md) - the same request
  through creative-edge: defaults named and banned, eight lens ideas scored, one
  pembeda executed in the loop, name, first 10 seconds, tutorial, HUD, store and
  sound, clone distance 7/8 with 4 core rules. It passes.

```bash
node .agents/skills/creative-edge/scripts/generic-check.mjs .agents/skills/creative-edge/examples/before-generic-gdd.md --gdd
node .agents/skills/creative-edge/scripts/generic-check.mjs .agents/skills/creative-edge/examples/after-differentiated-gdd.md --gdd
```

What the script cannot see and the human tests caught while writing the
"after" version: the first pembeda ("the house rearranges itself") failed the
Feasible score for Roblox streaming; "you play the ghost" scored lower on Fit
because the user wanted the escape structure of the reference; the store first
had only "2x Coins" until the effort test pointed at it.
