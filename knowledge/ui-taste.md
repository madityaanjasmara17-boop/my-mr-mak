# UI taste - what this user likes and dislikes

Read by the [ui-taste](../.agents/skills/ui-taste/SKILL.md) skill before every
UI design. Newest entry first. Each entry: date, what the user reacted to, the
reaction, and the lesson for the next design. The user's taste beats every
default in the skill.

## 2026-12-06 - Roblox Shop & Loadout UI: 3D item models + real player avatar

- **Reaction:** rejected flat Unicode/primitive icons on item cards, raw snake_case IDs in loadout status text, and a crude blocky dummy NPC in the loadout preview ("kasih modelnya jika berbentuk item, dan pakai karakter player yg memakai loadout jgn npc kotak gitu").
- **Lesson:** in Roblox Shop/Loadout UIs, always render physical items as real Studio-native 3D models inside lit `ViewportFrame` showcases (gentle front-facing sway, never edge-on spinning), use miniature 3D slot tiles instead of raw ID strings, display the actual cloned player character (supporting R6, R15, `AnimationConstraint`, and `WrapLayer`) standing head-to-toe on a pedestal wearing their active loadout, and remember that Roblox `UIGradient` multiplies `BackgroundColor3` (always set gradient frames' `BackgroundColor3` to `255, 255, 255`).

## 2026-11-12 - generic AI UI rejected

- **Reaction:** the agents' UIs are often "generic, jelek, dan gak menarik" -
  made just to work and liked by AI because they are simple, without caring
  whether they look good.
- **Lesson:** never ship a first draft or a default look. Every UI starts with
  a written direction and a signature element, uses real content, passes the
  slop audit and at least two render-and-critique rounds, and is delivered with
  screenshots. "Simple" must mean low clutter with clear hierarchy, never plain
  or characterless.
