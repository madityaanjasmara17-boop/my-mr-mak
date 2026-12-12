# Lessons: grey-box blocking as the reference for AI video

Distilled from one published end-to-end build (a 30 s night drift race, 20
shots, made from a Blender grey-box and a video model). Sources and what was
changed for this workspace: [sources.md](sources.md). A shot-by-shot reading of
the finished film: [example-drift-race.md](example-drift-race.md).

## Why it works

- Text alone makes the model invent geography: in the source, the same prompt
  without the blocking put the driver into the car facing backwards, the camera
  on the wrong side, extra cars on the wrong ramp levels, and a bottle that
  popped with nothing hitting it. With the blocking video it came out "beat for
  beat, frame for frame".
- The model copies the blocking strictly, faults included: a wrong elbow came
  back as the same wrong elbow; a 0.5 s get-into-the-car became an impossible
  move; jerky camera keys read as zoom blurs.
- Precision is a dial: exact geometry → rigid adherence; simpler, less defined
  blocks → more freedom for the model. Choose per shot.

## Procedure the source used (and the workspace route)

| Step | Source | This workspace |
| --- | --- | --- |
| Story brief | five lines: Where / Opening / Beats / Time of day / Feeling, plus the hero shot | same, `brief.md` (Stage 0) |
| Storyboard | 6 B/W pencil frames with titles and motion arrows (Nano Banana 2) | Google Flow in AdFree Browser |
| Build | "use the six frames as reference … grey-box, name every object, 24 fps"; coloured only where identity matters | `blocking_scene.py` from `plan.json`, colour code BLACK/WHITE/YELLOW + red marks |
| Shots | one continuous world, 20 shot cameras, 720 frames at 24 fps (30 s), cameras `CAM_NN_Name` | shot mode: `CAM_NN_<id>` bound to timeline markers |
| Review | watch timing and cuts; find hidden objects; stills at key frames + preview, agent checks its own work | `visibility_problems`, `shot_still_*`, `blocking_full_*` |
| Revise | by frame numbers: "from frame 505 … clearly visible and in front" | same, rerun Stage 1 |
| Generate | one 30 s video reference (Seedance 2.5, 1080p) | Google Vids Edit tab, Omni 1080p Lanskap, segments of whole shots up to 10 s |
| Prompt | same chat that built the scene writes it: REFERENCES (tag → "match face, build and wardrobe exactly to this sheet; he drives …") + `Shot NN — (start–end s)` lines | `director.mjs prompts`: Character Mapping + timed shot list |
| Fix | only 3 sections: prompt fix, or re-animate in Blender; cut the clay video to those sections; cheap draft test first | regenerate only the segment; the shot table gives frames |
| Music | stock track chosen by the agent, placed in the Blender file to watch the blocking with it | ElevenLabs API → `plan.music.path` |

## Rules (each from a mistake made in the source)

1. **Hidden = missing.** An actor technically in view but under a ramp did not
   appear. Keep `must_see` actors in clear view; read `visibility_problems`.
2. **Look-alikes swap.** Two cars swapped bodies halfway. Different colour AND
   shape: sloped back + one stripe vs trunk + four round lights.
3. **Tiny moments get skipped.** The bottle-cap hit was skipped until the cap was
   bigger, bright red and the camera close enough to see the hit.
4. **More prompt is not better.** A doubled prompt (about 24,800 characters)
   came out weirder than about 12,000-13,000 on that model. Say what the
   blocking cannot show and stop.
5. **Crowds steal attention.** More background people → the main characters'
   looks drift. Fewer extras, simpler background objects.
6. **Real-time actions, eased cameras.** Retime anything a human could not do at
   that speed; smooth hard camera jumps.
7. **Keep a character in character.** The fix for the ending made the bored girl
   bored again (on her phone, holding the bottle out without looking), a
   bookend of her first shot — given as frame ranges plus a sketch.
8. **Fix parts.** Only the wrong sections were regenerated (about 6 s), not the
   whole 30 s.

## Cost reference from the source (for planning, not a limit)

Blender work by the agent (streets, garage, roof, two animated cars, every
camera, four rounds of changes): about $1.26 of a subscription share. Video:
one 30 s 1080p generation about 30,000 credits, plus two runs of the ~6 s fix
at about 6,000 each. A 4 s draft at 480p cost 800 credits there; Vids has no
draft mode, so generate the doubtful segment first.
