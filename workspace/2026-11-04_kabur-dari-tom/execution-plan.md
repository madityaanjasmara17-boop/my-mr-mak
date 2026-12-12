# Kabur dari Tom · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished. Asset paths: `assets/kabur-dari-tom/<asset>/`. Source: `projects/kabur-dari-tom/`.

## Phase 1 · Design
- [x] GDD (`gdd.html`), including First 10 seconds, One player, Tutorial, Admin commands, Store, Release page
- [x] Map blueprint from data, with the map checks passing (`map-blueprint.html`, `source/check-map.mjs`)
- [x] Prompts for every NPC, model, prop, location and release image (`visuals.html`, `source/assets-data.mjs`)
- [x] Image brief for Gemini (`inbox/handoffs/kabur-dari-tom-images.md`)
- [ ] Owner decides the public name (Tom and Jerry are Warner Bros. characters; GDD, top note)

## Phase 2 · Images (Google Flow, Gemini)
- [ ] All 82 images generated in one numbered message, missing items resent, saved under `visuals/`
- [ ] Claude opens every image and checks it against its prompt and the GDD; failures sent back with exact fixes
- [ ] `visuals.html` rebuilt and showing every image with its prompt
- [ ] Part list written for each model (`assets/blender/<asset>-parts.md`), naming the image that shows each part
- [ ] Extra views requested for every part no image shows clearly: Tom, Jerry and each creature at least side and back, as one numbered message with the front images attached

## Phase 3 · Grey box (Roblox Studio, no final art)
- [ ] Project folder `projects/kabur-dari-tom/` with `src/` and sync to the open Studio
- [ ] `studio-only/` admin panel installed, tagged `StudioOnly`, opens with F2 in Play
- [ ] `HouseData.luau` from `map-data.mjs`; level builder makes all 18 rooms on 4 levels from it
- [ ] Custom mouse character at 3 studs, first-person camera, walk, sneak, sprint, stamina, jump
- [ ] Check: Play and touch nothing puts the character in the Nest and able to act (first tutorial step on screen once phase 9 has it)
- [ ] Re-run the refuge check on the real level with furniture blocks in place; fix anything above 64 studs
- [ ] Check Tom's PathfindingService route to every patrol point with radius 3, height 16
- [ ] Commands `jerry.*`, `run.*` in the panel

## Phase 4 · Core systems
- [ ] Settings module: all values of GDD section 10, read from `GameSettings.Mode`; commands `mode`, `tune`, `tune.reset`, `mode.show`
- [ ] Every mode applies in Play: check each of the 7 with `mode.show` and one playthrough step
- [ ] Noise: radii, wall and floor muffling, hearing multiplier; commands `noise.*`
- [ ] Tom brain: Nap, Patrol, Investigate, Search, Chase, Grab, Camp, Stunned, Rage; commands `tom.*`
- [ ] Tom senses: sight cone and notice meter, hearing, smell
- [ ] Tom director: patrol pull by level, day-start distance and grace
- [ ] Hiding: under and inside, Tom's check by mode; commands `hide.*`
- [ ] Mouse holes: all 10 tunnels, camping, paw, other-end ambush, plugs; commands `hole.*`
- [ ] Days: capture, wake, carry-over rules, last-day ending, auto new run
- [ ] Items: seed solver with the blueprint's placement rules, one-item carry, pick up, drop, throw; commands `item.*`
- [ ] Solver check: 1,000 seeds, every one winnable and obeying the rules
- [ ] Locks: Study plate, fuse, safe key, code notes, dial; commands `lock.*`
- [ ] Cheese: wedge carry, slow, scent, drop, delivery in the Nest; commands `cheese.*`
- [ ] Last Run and cat flap latch, escape ending
- [ ] Traps and vases; commands `trap.*`, `vase.reset`
- [ ] Gadgets: marble, pepper
- [ ] Matchbox and darkness; commands `match.give`, `light.set`
- [ ] Parrot and spider; commands `parrot.*`, `spider.*`
- [ ] Whole game playable from join to escape in grey box, on Normal

## Phase 5 · Models (Blender, in the open app)
Each model: one part at a time, each part compared beside the reference at the same angle, `blender-asset-qa`, triangle budget, saved per `processes/asset-pipeline.md`.
- [ ] Jerry: base body, eyes, neckerchief, whiskers, tail; first-person paws
- [ ] Tom: base body, eyes, torn ear, whiskers, claws, tail, collar
- [ ] Parrot, spider
- [ ] Items: cheese, brass key, safe key, fuse, code note, dish cloth, matchbox, marble, pepper shaker, mousetrap
- [ ] Locks and goal: safe with door, padlock plate, fuse box, cat flap door, mouse hole, Nest set
- [ ] Hiding furniture, living and dining: sofa, armchair, boot, sideboard, tureen, tin
- [ ] Hiding furniture, hall, pantry, kitchen: console, umbrella stand, cereal box, pot, stove
- [ ] Hiding furniture, Study and cellar: desk, filing cabinet, book stack, paint can, crate, boiler, wine rack, barrel, coal scuttle, shelf
- [ ] Hiding furniture, upper floor and attic: laundry basket, bed, toy chest, crib, rocking horse, tub, bookshelf, trunk, old hat, dollhouse
- [ ] House kit and dressing: wall and floor kit, stairs and ladder, dining set, kitchen set, fireplace, cage, rug, vase, spider web

## Phase 6 · Rigging and animation (Blender, keyed by hand, no video)
- [ ] Tom rig, pose test
- [ ] Tom clips from GDD section 15, each checked front and side at game speed
- [ ] Jerry rig and body clips
- [ ] Jerry paws rig and clips
- [ ] Parrot rig and clips
- [ ] Spider rig and clips

## Phase 7 · Into Roblox
- [ ] Every model exported and uploaded with `scripts/roblox-upload.mjs`, IDs in `assets/kabur-dari-tom/roblox-ids.md`
- [ ] Models inserted into the open Studio at their blueprint positions, replacing the grey box
- [ ] Animations imported, published, playing from the Animators
- [ ] Refuge and path checks run again with final collision

## Phase 8 · Audio (ElevenLabs)
- [ ] All Tom, Jerry, interaction, creature and ambience sounds from GDD section 15, in one session
- [ ] Music: Nest, Tom near, chase, Last Run, two endings
- [ ] Uploaded and mapped to their events; footsteps positioned in 3D and readable through walls

## Phase 9 · UI and teaching
- [ ] HUD: day, mode, cheese, digits, stamina, crosshair, noise ring, prompts
- [ ] Mobile buttons and context button; computer keys
- [ ] Dial view
- [ ] Tutorial: all 11 steps of GDD section 12 in the real run, with arrow or highlight, keyboard and touch text, Tom held back until step 8
- [ ] Tutorial progress saved per player (Profile), skipped for `StudioAdminUsed`; commands `tutorial.*`
- [ ] Tutorial check: first step on screen when Play starts and nothing is touched
- [ ] Tutorial check: every step finished on keyboard, and again with the touch emulator
- [ ] Tutorial check: caught, left and rejoined mid-way continues it; a step left alone for 90 seconds moves on; a returning player never sees it; no Store button until it ends
- [ ] Hints after the tutorial, each once per run, off in Extreme and Nightmare
- [ ] Chalk drawings in the Nest by device
- [ ] Indonesian text with English through `Lang`
- [ ] Checked at phone and desktop sizes in Studio

## Phase 10 · Verify and balance
- [ ] Full run won in every mode with the panel off during play, Practice to Nightmare
- [ ] Each panel command run once and its result seen
- [ ] Chase table of GDD section 10 measured in play; values corrected where they differ
- [ ] Run length and first capture on Normal compared with the targets of GDD section 5
- [ ] Performance on a phone-sized emulated device: frame time and memory logged
- [ ] Fix every bug found, then run the affected checks again

## Phase 11 · Release (Roblox)
- [ ] Owner's decision on the public name applied everywhere (Phase 1)
- [ ] Icon, thumbnails, pass and product icons checked and copied to `assets/kabur-dari-tom/release/` (Google Flow, Phase 2)
- [ ] `assets/kabur-dari-tom/release.json` written from GDD sections 16 and 18
- [ ] Game passes and developer products created with regional pricing on, read back from Roblox (`scripts/roblox-release.mjs monetize`)
- [ ] IDs in the game's config; on-screen prices from `MarketplaceService`
- [ ] Every purchase tested in Studio
- [ ] Release mode set on `GameSettings.Mode`
- [ ] Release gate: admin panel removed, 0 left
- [ ] Publish, page (genre, devices, max players 1, questionnaire), public
- [ ] Every check in `roblox-gdd-ship/references/release.md` §7 passes
- [ ] Admin panel reinstalled in Studio
- [ ] Owner joins the live game once and tries one purchase (the agent cannot drive a live join)
