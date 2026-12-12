# Notes: Claude + Blender Fixed AI Video's Biggest Problem

- Link: https://www.youtube.com/watch?v=b5RI-tdtyE0
- Channel / date: Artlist · 2026-11-11 (watched 2026-11-14)
- Software seen: Blender 5.2.3 LTS, official Blender Lab MCP server + Claude desktop extension (.mcpb), Artlist (Nano Banana 2 for storyboard images, Seedance 2.5 video), Premiere Pro (Scene Edit Detection), Artlist stock music via the Artlist MCP
- Goal of the lesson: plan a complex multi-shot AI video as a grey-box Blender blocking, then use the clay render as a **video reference** so the AI keeps camera paths, timing and positions.
- Starting state: empty Blender (cube, camera, light), character sheets already made in Artlist.
- Captions: auto (en). "Sea Dance / C Dance" = Seedance; "star.artlist.io" = `*.artlist.io`; "ball cap moment" = bottle cap. Checked on frames.

## Steps

| # | Time | What is done | Exact values | Why | Tag |
| --- | --- | --- | --- | --- | --- |
| 1 | [01:22](https://youtu.be/b5RI-tdtyE0?t=82) | Install Blender MCP add-on: drag the file into Blender twice | 1st drag = adds to extension library, 2nd = installs; shows as "MCP" | — | SAID |
| 2 | [01:43](https://youtu.be/b5RI-tdtyE0?t=103) | Claude extension (.mcpb) into Claude desktop Settings → Desktop app → Extensions, then fully quit + reopen | desktop app only, not browser | closing the window is not a reset | SAID+SHOWN |
| 3 | [02:06](https://youtu.be/b5RI-tdtyE0?t=126) | If Claude can't see Blender: Preferences → Add-ons → MCP → Start MCP Bridge Server; allow Online Access under System | — | most common cause | SAID+SHOWN #19 |
| 4 | [02:19](https://youtu.be/b5RI-tdtyE0?t=139) | Add Artlist custom connector + allow domain `*.artlist.io` under Capabilities | — | needed later for music search | SAID+SHOWN #22 |
| 5 | [02:37](https://youtu.be/b5RI-tdtyE0?t=157) | Test: "What do you see in my Blender scene?" → cube, camera, light | — | connection check | SAID |
| 6 | [03:23](https://youtu.be/b5RI-tdtyE0?t=203) | Describe the scene as a story synopsis | **Where / Opening / Beats / Time of day / Feeling** | the model needs story beats, not buttons | SAID+SHOWN #30 |
| 7 | [03:44](https://youtu.be/b5RI-tdtyE0?t=224) | Literal first prompt: short film, grey boxes; basic idea; camera wishes; drift scenes coming at camera; hero shot (bottle cap popped by spoiler at the finish line) | — | — | SHOWN #32 |
| 8 | [03:51](https://youtu.be/b5RI-tdtyE0?t=231) | **Storyboard first**: 6 pencil-sketch frames generated (Nano Banana 2 through Artlist), each titled ("FRAME 04 Drifting up the ramps"), arrows drawn for camera/car motion | 6 frames, B/W pencil, motion arrows | the blocking follows the boards | SHOWN #33-#37 (not said) |
| 9 | [04:19](https://youtu.be/b5RI-tdtyE0?t=259) | Build prompt: use the six frames as reference; spiral garage 5 levels, concrete pillars, rooftop with checkered finish line; two low-poly cars hero yellow / rival purple; the driver + the girl with a beer; FPV camera following the storyboard frame by frame; grey-box, **name every object, 24 fps** | 24 fps | — | SHOWN #37 |
| 10 | [04:09](https://youtu.be/b5RI-tdtyE0?t=249) | Said version: "very low poly blocked out, grey clay render, only coloured elements for important details and to tell cars and people apart" | — | colour = identity | SAID |
| 11 | [04:26](https://youtu.be/b5RI-tdtyE0?t=266) | Result in Blender: `garage_drift_v4.blend`, objects Garage_Spiral, Deck_Pillars, Car_Rival, Car_Hero, Camera_FPV; rival car = purple box + **4 round red tail lights**; hero = yellow box + **one red stripe** tail light; spoilers as flat planes | "Scene ready · 9 objects · 24 fps" | distinct shapes | SHOWN #38 |
| 12 | [05:43](https://youtu.be/b5RI-tdtyE0?t=343) | Claude reports: Garage_Spiral 5 levels 24 pillars; Car_Artlist (yellow) + Car_R34 (purple); driver, girl, beer bottle; **20 shot cameras** from the storyboard | **20 shots, 720 frames at 24 fps (30 s)**; one continuous world, cameras cut | — | SHOWN #49 |
| 13 | [04:37](https://youtu.be/b5RI-tdtyE0?t=277) | Review the blocking before generating: timing and cuts | driver gets in the car in **0.5 s = too fast**; "bolt action" camera moves read as **zoom blurs** | a human can't do it; the AI copies it | SAID+SHOWN #41-42 |
| 14 | [05:20](https://youtu.be/b5RI-tdtyE0?t=320) | Catch hidden objects: yellow car hidden under the ramp from frame 505 | "if the camera can't see it, Seedance won't either" | fix it in the blocking | SAID+SHOWN #46 |
| 15 | [05:50](https://youtu.be/b5RI-tdtyE0?t=350) | Revisions with frame numbers: "Slow the camera down on the spiral entry and make the drift into the garage tighter" → Retimed CAM_11_SpiralEntry frames 420-456; drift line frames 385-420 | camera names `CAM_NN_Name` | precise edits | SHOWN #50 |
| 16 | [06:11](https://youtu.be/b5RI-tdtyE0?t=371) | "Everything is good. But at frame 505 onwards I can't see the yellow car. It needs to be clearly visible and in front of the purple car" → moved Car_Artlist in front, frames 505-720 | — | — | SAID+SHOWN #53 |
| 17 | [06:04](https://youtu.be/b5RI-tdtyE0?t=364) | Give Claude a folder: "Render a few stills and a preview into this folder, then check your own work" → 4 stills at frames 91, 391, 421, 661 + `garage_drift_v5_preview.mp4`, each checked | stills at shot key frames | self-check | SAID+SHOWN #52 |
| 18 | [06:11](https://youtu.be/b5RI-tdtyE0?t=371) | Export `garage_drift_v5_blocking.mp4` frames 1-720 | — | the video reference | SHOWN #55 |
| 19 | [06:18](https://youtu.be/b5RI-tdtyE0?t=378) | Artlist video: Video Reference = blocking mp4; Seedance 2.5; **16:9 / 1080p / 30 s** | — | — | SHOWN #54 |
| 20 | [06:25](https://youtu.be/b5RI-tdtyE0?t=385) | In the **same chat**: clay render + 5 reference sheets (Jordan hero 4-panel, Curtis rival 4-panel, pink-hair girl, hero car, rival car multi-view); who's who; who drives which car; look & feel ("moody industrial alley at night, lit only by streetlights", "warm") + location reference images | sheets = 4 panels: full front, face close-up, back, side | it built every shot, so it knows the scene | SAID+SHOWN #56,#60 |
| 21 | [07:14](https://youtu.be/b5RI-tdtyE0?t=434) | Character tags: give the tag ids, get the prompt back with tags in place; pasting auto-attaches the 5 sheets ("12 references tagged automatically") | `@character-242323` etc. | no manual uploads | SAID+SHOWN #63-64 |
| 22 | [07:21](https://youtu.be/b5RI-tdtyE0?t=441) | Prompt structure: **REFERENCES** block (tag — role; "Match his face, build and wardrobe exactly to this character sheet. He drives @car"), then **Shot NN — (start–end s)** camera position + move + subject action + timing beats inside the shot ("At 0:13.6 one fast whip pan … stops dead by 0:14") | shots 0.7-4 s each | the model gets time anchors per shot | SHOWN dense 07:22 |
| 23 | [07:49](https://youtu.be/b5RI-tdtyE0?t=469) | First generation: "beat for beat, frame for frame" with the blocking; the bottle pop did not land | — | — | SAID |
| 24 | [08:38](https://youtu.be/b5RI-tdtyE0?t=518) | Same prompt **without** the blocking video: gets in the car facing backwards, camera on the wrong side, car loses control, spiral has too many cars in the wrong places, bottle pops without being hit | — | proof the reference is the fix | SAID+SHOWN #79-84 |
| 25 | [09:55](https://youtu.be/b5RI-tdtyE0?t=595) | Fix only 3 sections. Prompt problem → quick fix in the prompt. Bigger change → re-animate in Blender | sections marked BEGINNING / MIDDLE / END on the timeline | cheaper than regenerating 30 s | SAID+SHOWN #87 |
| 26 | [10:23](https://youtu.be/b5RI-tdtyE0?t=623) | New idea for the girl: bored, on her phone, casually holds the bottle out for the spoiler to clip (bookend of her first shot). Made an annotated storyboard sketch ("disinterested · on her phone", "casually holds it up", "spoiler clips the cap") and gave frame ranges: "Frames 602-650: she's disinterested, on her phone, blowing a bubble. Frame 653: she c…" | frames 602-650, 653 | character consistency | SAID+SHOWN #90-91 |
| 27 | [10:54](https://youtu.be/b5RI-tdtyE0?t=654) | Wrong elbow in the blocking → Seedance copied the same bend ("gazelle leg") | — | **clay adherence is strict** | SAID+SHOWN #94-95 |
| 28 | [11:12](https://youtu.be/b5RI-tdtyE0?t=672) | Rule: exact geometry → rigid adherence; simpler, less defined elements → more freedom ("Make the elements simpler and less defined") | — | choose per shot | SAID+SHOWN #98 |
| 29 | [11:35](https://youtu.be/b5RI-tdtyE0?t=695) | Cut the clay video to just the 3 sections with Premiere **Scene Edit Detection** (Apply a cut at each detected cut point) → `garage_drift_short.mp4` 0:04 | 3 cuts, ~4-6 s total | regenerate only these | SAID+SHOWN #100-102 |
| 30 | [11:54](https://youtu.be/b5RI-tdtyE0?t=714) | "Here's the shorter version, just 3 scenes now. Give me a new prompt on the same reference structure, with the same character tags" | same REFERENCES block | — | SHOWN #102 |
| 31 | [12:07](https://youtu.be/b5RI-tdtyE0?t=727) | Test unsure sections in **draft 480p**: 800 credits for 4 s vs 30,000 for 30 s at 1080p; then "Render in 1080p" | — | cheap test first | SAID+SHOWN #105-106 |
| 32 | [12:28](https://youtu.be/b5RI-tdtyE0?t=748) | Download, paste the fixed sections over the old ones in the editor | — | — | SAID+SHOWN #107 |
| 33 | [12:57](https://youtu.be/b5RI-tdtyE0?t=777) | Music drives the story: Claude searched Artlist stock (top 3: High End Narcissism · OLLiGAN · Breakbeat 127 BPM "best fit", HELL FM 120 BPM, Scared Inside 140 BPM), downloaded it and **placed it into the Blender project** to watch the blocking with music | 120-140 BPM breakbeat | music sets the cut rhythm | SAID+SHOWN #113-120 |
| 34 | [14:10](https://youtu.be/b5RI-tdtyE0?t=850) | Tip 1: look-alikes get swapped (cars swapped bodies) → different colours **and** shapes (sloped back + single stripe vs trunk + 4 round lights) | — | — | SAID+SHOWN #122 |
| 35 | [14:25](https://youtu.be/b5RI-tdtyE0?t=865) | Tip 2: tiny moments get skipped → cap made bigger, bright red, camera moved close enough to see the hit | — | — | SAID+SHOWN #123-125 |
| 36 | [14:41](https://youtu.be/b5RI-tdtyE0?t=881) | Tip 3: more prompt isn't better: doubled prompt (24,800 chars) got weirder; ~12-13k chars was best **for Seedance** | — | — | SAID+SHOWN #126 |
| 37 | [14:55](https://youtu.be/b5RI-tdtyE0?t=895) | Tip 4: crowds steal attention from the main characters → fewer extras / complex background objects | attention bar 33 % → 29 % shown | — | SAID+SHOWN #128-129 |
| 38 | [15:14](https://youtu.be/b5RI-tdtyE0?t=914) | When to skip: one simple camera move on one subject → just prompt. Worth it when **timing, many moving parts, a specific camera path** matter | — | — | SAID+SHOWN #131 |
| 39 | [15:26](https://youtu.be/b5RI-tdtyE0?t=926) | Cost: Blender work (streets, garage, roof, both cars animated, every camera, 4 rounds of changes) ≈ $1.26 of a Max 5x plan at 80 % use; Artlist 30 s 1080p ≈ 30,000 credits (said "3,000" — misspoken; description and frame say 30,000) + 2 × ~6 s fix runs 6,000 each = 42,000 | — | — | SAID+SHOWN #140 |
| 40 | [00:00](https://youtu.be/b5RI-tdtyE0?t=0) | Opener edit: every shot shown first as blocking then wiped to the final (vertical split wipe) | — | before/after reveal | SHOWN dense 00:00 |

## The finished film, shot by shot (30 s, 07:49-08:19 in the video)

Read at 0.25 s steps. Times are seconds into the film.

| Shot | t (s) | Picture | Camera | Purpose |
| --- | --- | --- | --- | --- |
| 1 | 0.0-2.0 | Jordan walks along the wet industrial street toward the black hero car | medium, slight track with him | introduce hero |
| 2 | 2.0-3.5 | He opens the door and drops into the driver's seat ("ARTLIST" windshield banner) | medium-wide from the front quarter, slight push | action beat (real-time, not 0.5 s) |
| 3 | 3.5-3.8 | Whip/blur past the car side with him at the wheel | fast lateral move | energy transition |
| 4 | 3.8-4.0 | Two cars from behind, girl visible between them | low behind cars | geography |
| 5 | 4.0-5.0 | Exhaust pipe close-up, rumble | macro, low | insert shot |
| 6 | 5.0-6.5 | Curtis in the purple car, sunglasses, tattooed arm on the wheel | side through window | introduce rival |
| 7 | 6.5-7.0 | Jordan's eyes over the steering wheel | tight ECU through windshield | tension |
| 8 | 7.0-7.8 | Girl blows a pink bubble over her phone | close-up, then rack/blur | introduce the girl |
| 9 | 7.8-8.5 | Two cars from behind, girl between them, smoke starts | wide, low, centred (symmetry) | start line |
| 10 | 8.5-9.0 | Rear wheels spinning, smoke (both cars) | low tyre close-ups | burnout |
| 11 | 9.0-10.5 | Girl between the headlights, cars launch past her, smoke walls | ground-level wide from the front, cars pass both sides of lens | launch |
| 12 | 10.5-12.3 | Hero car flank slides past the lens, rival behind, sideways | ground-level, inches from the wheel | drift at camera |
| 13 | 12.3-13.5 | Both cars drift around a far corner by a brick factory | locked wide at street corner edge | geography + speed |
| 14 | 13.5-14.0 | Whip pan blur / red tail-light streak | whip pan | cut on motion |
| 15 | 14.0-14.6 | Cars disappear into smoke toward the spiral garage | locked behind, low | travel |
| 16 | 14.6-15.6 | Hand on the shifter, feet on the pedals (inserts) | interior inserts | driver detail |
| 17 | 15.6-16.7 | Two cars from high behind racing toward the garage entrance beams | high rear | approach |
| 18 | 16.7-17.4 | Straight down between two concrete beams, cars flash through side by side | top-down locked | graphic shot |
| 19 | 17.4-19.0 | Cars drift onto the spiral ramp, smoke | from the open shaft, panning | enter spiral |
| 20 | 19.0-21.0 | Spiral seen from the centre looking down, cars as fragments circling | top-down, rising | the "tunnel" image |
| 21 | 21.0-25.0 | Elevator shot: camera rises with the cars, looking across the shaft; cars drift in and out of frame per level | vertical crane in the shaft centre, horizontal look | signature move |
| 22 | 25.0-26.5 | Girl's legs walking, bottle in hand, rooftop crowd and city lights | low tracking from behind | rooftop arrival |
| 23 | 26.5-29.0 | Girl holds the bottle out; cars arrive; hero spoiler clips the cap; foam pops | static medium side, bottle at frame centre | hero shot |
| 24 | 29.0-30.0 | Cap flying, foam, rival car passing in smoke | same frame held | button |

(The fixed version used later at [00:12](https://youtu.be/b5RI-tdtyE0?t=12) / [14:00](https://youtu.be/b5RI-tdtyE0?t=840): girl sits on the rooftop rail by the checkered finish line, on her phone blowing a bubble, holds the bottle out without looking.)

## Principles

- The blocking video is a skeleton the model follows "beat for beat"; text alone invents geography — [08:32](https://youtu.be/b5RI-tdtyE0?t=512)
- What the camera cannot see, the model cannot see — [05:20](https://youtu.be/b5RI-tdtyE0?t=320)
- The model copies blocking errors (pose, speed, camera jerk) — [04:47](https://youtu.be/b5RI-tdtyE0?t=287), [10:54](https://youtu.be/b5RI-tdtyE0?t=654)
- Geometry precision is a dial: exact = rigid adherence, simple = freedom — [11:12](https://youtu.be/b5RI-tdtyE0?t=672)
- One continuous world with many shot cameras, edited by camera cuts — [15:45](https://youtu.be/b5RI-tdtyE0?t=945)
- Same agent from blocking to prompt; it knows every shot — [06:39](https://youtu.be/b5RI-tdtyE0?t=399)
- Fix sections, not the whole film; test cheap first — [10:00](https://youtu.be/b5RI-tdtyE0?t=600)
- Music is chosen at the blocking stage and drives the edit — [12:33](https://youtu.be/b5RI-tdtyE0?t=753)

## Pitfalls

| Mistake | How it looks | Fix | Time |
| --- | --- | --- | --- |
| Human action too fast in blocking | gets in the car in 0.5 s | retime to real speed | 04:47 |
| Jerky camera keys | reads like a zoom blur | smooth eased moves | 04:54 |
| Object hidden behind geometry | car missing in the AI shot | move it into clear view, in front | 05:20 |
| Wrong pose in blocking | AI copies the bent elbow | fix the pose or simplify the figure | 10:54 |
| Look-alike objects | cars swap bodies mid-race | different colour AND shape marks | 14:10 |
| Tiny key moment | cap hit skipped | bigger, bright red, camera closer | 14:25 |
| Over-long prompt | weirder result | cut back (12-13k chars was best on Seedance) | 14:41 |
| Crowded background | main characters drift | fewer extras | 14:55 |

## Checks the presenter uses

- Watch the blocking for timing and cuts before any generation — 04:37
- Stills at shot key frames + a preview mp4 into a folder, checked by the agent — 06:04
- Compare the generation with the blocking side by side — 08:24 (#72)

## Conflicts with this workspace

- Seedance 2.5 on Artlist (one 30 s video reference) → Google Vids Edit tab in AdFree Browser with the blocking chunk, segments 5-8 s, cut at shot boundaries (existing skill, AGENTS.md routes).
- Nano Banana 2 storyboard on Artlist → Google Flow in AdFree Browser.
- Artlist character tags → our Character Mapping (block colour + shape → name → sheet file) in each segment prompt.
- Premiere Scene Edit Detection → not needed: the plan knows every shot's frames; cut the blocking with the shot table (or Blender VSE / Klip Studio).
- Artlist stock music via MCP → ElevenLabs API (`npm run voices`, elevenlabs-api skill) placed in the blocking scene's sequencer.
- Draft 480p → Vids has no draft mode; the cheap test is generating the one segment in question first.
- Blender MCP install steps → this workspace already connects Blender through the Blender MCP; Claude desktop extension steps not needed.
