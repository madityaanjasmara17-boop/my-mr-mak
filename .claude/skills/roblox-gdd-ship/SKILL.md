---
name: roblox-gdd-ship
description: Mandatory for every Roblox game, from the first GDD line to the live release, even when the user does not mention it. The GDD has no lobby, menu or anything else the user did not ask for and the player is playing the moment they join, with a required tutorial that new players go through while already playing. Every game gets an admin panel that works only in Studio and never ships. The agent then does the whole release itself - publish, game passes, developer products, regional pricing, icon, thumbnails, public - until every check passes.
card-type: game
---

# Roblox: playable at once, admin in Studio only, shipped by the agent

This skill wins over `roblox-game` and its genre templates where they differ (they
suggest lobbies, main menus and loading screens). Use them for how to build a
system, not for what the game contains.

Assets and places always follow `roblox-game` §Roblox-native design and
`roblox-npc-only`: every NPC, character, animation, prop, weapon, vehicle, and
place is built **100% inside Roblox Studio ONLY** (NPCs match the reference image
or use default Roblox R6/R15; zero Blender and zero external AI 3D), and never
another game's design, map, logo or IP.

## 1. The GDD: only what was asked, playable at once

**The player is playing the moment they join.** Spawn → in the game → first real
action within seconds.

**Never add these unless the user asked for them by name:**

- lobby, hub world, party or queue room, teleport to another place;
- main menu, title screen, Play button, loading screen that waits for a click;
- character or class select, intro cutscene, a tutorial on its own screen or map;
- settings screen, daily reward popup, shop that opens by itself, anything else
  that stands between joining and playing.

> **Exception when a lobby + play area IS requested ("ada lobby dan tempat main"):**
> Follow [roblox-lobby-private-server](../roblox-lobby-private-server/SKILL.md) automatically. The **Main Server (Start Place)** MUST be the public Lobby (with instant 3D spawn and solo-capable launch pads — no title menu gate), and the **Play Area** MUST be a separate Sub-Place running **exclusively in a Reserved Private Server**, with all anti-swap locks active so they never get swapped.

Features the user did not ask for stay out too. Ideas go in a short "Not in this
game unless you ask" list at the end of the GDD, never into the plan.

The GDD must contain:

| Section | What it says |
| --- | --- |
| **Differentiator** | Right after the pitch: the one pembeda against the reference game the user named (or the genre's top games), kept / changed table, clone distance of at least 4 of 8 axes with 2 core rules, and where the pembeda appears ([creative-edge](../creative-edge/SKILL.md) §5). It must be felt in the first 10 seconds |
| **First 10 seconds** | Second by second, from join to the first action. Nothing clicks to start |
| **Visual style** | Characters/NPCs built 100% inside Roblox Studio ONLY (`roblox-npc-only`: match reference image or default Roblox **R6/R15**), the place and all props/animations built in Studio (zero Blender, zero external AI 3D), and 3–5 rules that make it recognisable. No other game's map, art, logo or IP |
| **One player is enough** | The game runs with one player. A round game starts or joins the current round at once; nobody waits for others |
| **Tutorial** | Required in every game: each step, what the player does to pass it, and how it looks on touch and keyboard (below) |
| **Admin commands** | One command per system (§2) |
| **Store** | Every game pass and developer product: name, what it gives, Robux price, icon prompt (§3) |
| **Release page** | Name, description, genre, devices, max players, icon and thumbnail prompts (§3) |

The HUD and a small in-game Store button are part of play, not a menu: they never
pause the game, never cover it on join, and never open by themselves.

### The tutorial is required

**Every game has a tutorial for new players, whatever the genre, even when nobody
asks for it.** It happens inside the real game, so it never delays playing:

- **New players only.** Saved per player in the game's data, not on the device. A
  returning player never sees it again.
- **Learn by doing.** One short instruction at a time, shown in the HUD or in the
  world, with an arrow or highlight on the target. The next step comes when the player
  has actually done it. A step already done passes at once, so a fast player is never
  held back.
- **The whole core loop:** moving, the main action, the goal, how to win and lose,
  and what to do next. A player who finishes it knows how to play alone.
- **The controls of their device:** the real keys on keyboard, the real buttons on
  touch.
- **No dead ends:** dying, leaving or rejoining mid-way continues it. If a step
  cannot be done, it moves on rather than trapping the player.
- **It never sells.** No store and no purchase prompt until it is finished.
- **It counts as play:** no separate map or screen, and no click to begin.

**Check in Studio:** start Play and do nothing. If the character is not in the game
and able to act, with the first tutorial step on screen, it fails. Fix the game, not
the check. Then finish every step on keyboard and with the touch emulator, rejoin as
a returning player and confirm it does not come back.

## 2. The admin panel: Studio only

Build it **always, without being asked**, before the first system is tested, and
add a command whenever a system is added. Templates: `templates/` in this skill.

- **It lives outside the game's source:** `projects/<game>/studio-only/`, never in
  `src/` or anything Rojo builds. So a build from source cannot contain it.
- **In Studio** it is installed through the Roblox Studio MCP, with every instance
  tagged `StudioOnly` and every script starting with the marker
  `STUDIO_ONLY_ADMIN_PANEL`:
  - `ServerScriptService.StudioOnlyAdmin` → `AdminPanelServer` (Script) and
    `AdminCommands` (ModuleScript);
  - `StarterPlayer.StarterPlayerScripts.AdminPanelClient` (LocalScript).
- **Its remote and its interface are made at run time**, in Studio only. A live
  server never has them.
- **F2 or the ADMIN button** opens it.
- **It must not touch live data.** What the panel grants is never saved to the
  game's DataStores: the save code skips players the panel touched
  (`player:SetAttribute("StudioAdminUsed", true)`), or skips saving in Studio.

`AdminCommands` needs one command for every system in the GDD: money, levels,
waves, enemies, items, win, lose, restart the tutorial, jump to a tutorial step, each
game pass, each developer product. Each one
calls the game's own server function, so it tests the real code. Test passes and
products by calling the same grant function as the real purchase.

**Three layers keep it out of the game:**

1. It is not in the source (above).
2. **The release gate** removes it from the place before every publish
   ([release.md](references/release.md) §3) and must report 0 left.
   `scripts/roblox-release.mjs publish` also refuses a `.rbxlx` file with the marker.
3. If it ever reached a live server anyway, each script sees `IsStudio()` is false
   and removes itself before creating anything.

Layer 3 is the safety net, not the plan: **the panel still must not ship.**

## 3. The release: do all of it yourself

The owner's standing instruction (2026-11-04): publish, game passes, developer
products, prices, icon, thumbnails, description, regional pricing and making the
game public are done by the agent, **without asking**, and repeated until
everything is right. Follow [release.md](references/release.md). In short:

1. Art through Flow: icon, thumbnails, pass and product icons.
2. `scripts/roblox-release.mjs monetize`: every pass and product created **with
   regional pricing on**, then read back from Roblox.
3. Put the IDs in the game's config; prices on screen come from
   `MarketplaceService`, never hard-coded, so buyers see their regional price.
4. Playtest in Studio, including every purchase.
5. Release gate, publish, page, public.
6. Every check in release.md §7 passes, then reinstall the panel in Studio.

**Regional pricing is never skipped.** It counts as on only when Roblox reports it
back, not when the request succeeded.

## 4. What still stops you

Only these, as one `BLOCKED:` line naming what the user must do:

- sign-in, captcha, identity or age verification, a payment;
- a missing API key permission (the script names it);
- Studio or the extension is not available.

A screen that asks to accept terms or an agreement: ask in chat, one line, and wait.
Never spend Robux, buy ads or sponsorships, change payouts, or touch another game
or place. "Done" means every check passed; say plainly anything that could not be
checked.
