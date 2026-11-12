---
description: Pick Hyper3D, Blender or Roblox Studio for each asset or task, then make it (/hyper3d-blender-studio-router <assets or task> [plan])
argument-hint: <assets or task, e.g. "map desa, rumah warga, pocong, animasi lari"> [plan]
---

Run the `hyper3d-blender-studio-router` skill for: `$ARGUMENTS`

1. Read `.agents/skills/hyper3d-blender-studio-router/SKILL.md` and follow it.
2. Split the request into assets and tasks. For each, decide the tool with the
   skill's §2 order (moves → Blender; Roblox world, map or building → Studio;
   organic detail → Hyper3D then Blender; otherwise → Blender) and write one
   line per item in the execution plan:
   `<asset or task> · <Hyper3D / Blender / Studio> · <reason in a few words>`.
3. With the last word `plan`, stop after showing that route table. Without it,
   run every route as the skill's §3 says, checking each result before the
   next, and finish in the open Roblox Studio place (§4).
4. A blocker (Studio or Blender not connected, Hyper3D credits used up, a
   sign-in) → one line starting with `BLOCKED:` and stop.
