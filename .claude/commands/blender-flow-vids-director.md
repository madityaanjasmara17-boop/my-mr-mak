---
description: Blender blocking → Google Flow references → Google Vids segment prompts → voice cast → workspace cleanup (/blender-flow-vids-director <scene slug> [stage])
argument-hint: <scene slug> [init|blocking|check-assets|flow-brief|chain|prompts|voice-cast|cleanup]
---

Run the `blender-flow-vids-director` skill for: `$ARGUMENTS`

1. Read `.agents/skills/blender-flow-vids-director/SKILL.md` and follow it.
2. The first word is the scene slug. A second word starts at that stage; without
   one, go through every stage in order (init → Stage 1 blocking → Stage 2
   check-assets, and flow-brief only for what is missing → Stage 3 chaining →
   Stage 4 prompts → Stage 5 voice cast → Stage 6 cleanup), checking each result before the next.
3. Scripts: `node .agents/skills/blender-flow-vids-director/scripts/director.mjs <command> --scene <slug>`;
   `blocking_scene.py` and `chain_frame.py` run in the Blender the user has open
   through the Blender MCP. Generation in Google Flow and Google Vids happens in
   the user's own AdFree Browser, done by you; another agent only when the user
   tells you to switch it.
4. A blocker (Blender not connected, a sign-in, credits used up) → one line
   starting with `BLOCKED:` and stop.
