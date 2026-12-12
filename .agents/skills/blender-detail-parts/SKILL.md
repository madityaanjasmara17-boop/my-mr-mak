---
name: blender-detail-parts
description: 'Mandatory for every non-Roblox model built in Blender from a reference (simple props, vehicles, curved building pieces, characters, and buildings for a target that is not Roblox), and for editing existing .blend objects strictly without unrequested changes ("sesuai gambar", "tanpa improvisasi", "jangan ubah bagian lain"), even when the user does not mention it. Never use Blender for Roblox NPCs or Roblox assets (use roblox-npc-only inside Roblox Studio). Builds the model one part at a time (base body without clothes, hair or eyes, then underwear, each garment, shoes, eyes, hair, each accessory), checks each part before the next, compares details such as hair style, eyes and accessories beside the model at the same angle instead of with the reference behind it, and asks Google Flow when an image is unclear.'
card-type: game, animation
---

# Blender: one part at a time, details compared side by side

Two habits made models lose their detail: building everything at once, and
judging details against a reference the model was covering. This skill replaces
both. Modeling methods per part are in
[blender-mcp-character](../blender-mcp-character/SKILL.md); all of it runs in the
Blender the user has open.

## 1. The reference behind the model gives only the shape

A reference behind the model is covered by the model wherever they overlap. Only
the outline stays visible, so it tells you the shape and nothing else.

| Job | Where the reference goes | Tool |
| --- | --- | --- |
| **Shape:** proportions, outline, landmark heights, placement | Behind the model | `add_reference` + `compare` (IoU) |
| **Details:** hair style and strands, eyes, face, accessories, seams, patterns, shoes, hems | **Beside the model, same angle** | `add_reference_beside` + `detail_compare` |

A good silhouette score proves nothing about details. Never call a detail right
because it lines up with the reference behind it.

"Same angle" means all of these match: the view (front to front, side to side,
back to back), the scale, the crop and the camera type. The model's front is
compared with the reference photo's front, **every detail one by one**, and the
same for each other view the part shows in. A view with no reference is a reason
to ask Flow (§4), not a reason to skip it.

## 2. One part at a time

Do this **without being told**, every time. The user should never have to ask for
the base body first. Never build two parts in one step, and do not ask for
approval between parts: keep going until the model is finished or a real blocker
stops you (`BLOCKED:`).

Humanoid order, each line is its own step or several:

| # | Part | Rule |
| --- | --- | --- |
| 1 | **Base body** | Head, ears, neck, torso, arms, hands with fingers, legs, feet. A plain neutral mannequin: no clothes, no hair, no eyes |
| 2 | **Underwear** | Plain base layer fitted to the body |
| 3 | **Clothes** | One garment per step, inside to outside: shirt, skirt or trousers, jacket, then collars, cuffs and belts |
| 4 | **Shoes** | Socks, then one shoe built and checked, then mirrored |
| 5 | **Eyes** | Eyeballs, iris and pupil, lids and lashes, brows, mouth. The eye and the inside of the mouth have their own order, numbers and rig: `blender-eyes-mouth` |
| 6 | **Hair** | Scalp cap, back mass, sides, bangs, special strands, one group per step |
| 7 | **Accessories** | One per step: hair clips, jewellery, badges, weapons |

Creature: body → teeth and claws → eyes → fur or scales → extras. Vehicle or prop:
main body → each separate component → small details. Write the list for the asset
in hand and split further whenever a part has its own details. If a part is
missing from the reference, it does not get invented.

Every part has its own:

- collection `P<NN>_<Part>`, with objects named for what they are (`Shoe_Sole_R`);
- script `assets/blender/steps/NN_<part>.py`, which rebuilds only that part;
- review folder `review/<asset>/NN_<part>/`;
- line in `assets/blender/<asset>-parts.md`, and an execution log entry.

Give each part its basic colours as you build it, picked from the reference,
because details cannot be judged in grey. Finished materials and baking come
after the last part.

## 2a. Editing an existing `.blend` file — zero improvisation

When modifying an existing model (`"sesuai gambar"`, `"tanpa improvisasi"`, `"jangan ubah bagian lain"`), the reference image and explicit user instructions are the **only** source of truth:

1. **No unrequested changes:** never add extra geometry, modifiers (`Subdivision`, `Bevel`, `Smooth`, `Mirror`), retopology, object renames, moved origins/pivots, applied transforms, unit changes, material replacements, or "cleanups" on parts the user did not ask to edit.
2. **Record before touching anything:** inspect existing objects via `get_objects_summary` / `get_object_detail_summary` (names, transforms, modifiers, vertex counts) and save a backup copy (`bpy.ops.wm.save_as_mainfile(..., copy=True)`) before destructive edits.
3. **Verify untouched parts at the end:** every object the user did not ask to modify must keep its exact name, transform, modifiers, and vertex count. Report both what changed and what was intentionally left untouched.
4. **Never guess missing detail:** if shape, size, colour, or scope is unclear, ask one specific question or generate the missing view/close-up in Google Flow live in AdFree Browser (§4).

## 3. The gate of each part

Run this loop per part. The next part starts only after it passes.

1. **Read the reference first.** Crop the part from every view that shows it and
   write down each visible detail: count, size, position, colour, shape. That list
   is what you are building. Nothing unclear on it (§4).
2. **Build only this part.** Hide whatever gets in its way (`hide_set`), not by
   deleting.
3. **Compare, beside, same angle,** from every view on the list:

   ```python
   exec(open(r"<repo>/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
   exec(open(r"<repo>/.agents/skills/blender-detail-parts/scripts/detailkit.py").read())

   REF_F = Ref(1024, 1536, center_px=512, floor_px=1480, top_px=60, height_m=1.6)
   # live in the viewport, same scale, next to the model (numpad 1):
   add_reference_beside(".../hero-front-tpose.png", "REFB_front", REF_F, "front")
   # the check image, reference on the left, model on the right:
   result = detail_compare(".../hero-front-tpose.png", REF_F, "front",
                           box=(430, 90, 600, 230), out=".../review/hero/07_eyes/front.png",
                           engine="BLENDER_EEVEE", scale=4)
   ```

   `box` is in the reference's pixels, so the same crop comes out of both sides.
   **One crop per detail, zoomed until it can be read**, never one wide picture
   for the whole part: bangs, each hair lock, iris, lash line, each button, each
   clip. Open every image and give each detail on your list its own row in
   `<asset>-parts.md`:

   | Detail | View | Reference | Compare image | Reference shows | Model shows | Result |
   | --- | --- | --- | --- | --- | --- | --- |
   | Bangs | front | hero-front-tpose.png | front_bangs.png | 7 locks, longest between the eyes | 5 locks, even length | fix |
   | Bangs | front | hero-front-tpose.png | front_bangs_2.png | 7 locks, longest between the eyes | 7 locks, longest between the eyes | match |

   Write what you actually see on both sides: count, size, position, colour,
   shape. "Looks similar" is not a result. The part passes only when the latest
   row of every detail says `match`.
   A reference that is not straight-on (a 3/4 close-up from Flow): turn a camera
   with `shot(...)` until the model is at the same angle, then put the crop and the
   shot in `side_by_side`.
4. **Fix every difference, then compare again.** Too small, wrong count, wrong
   position, missing detail: fix it now, not later. A part keeps no known
   differences; the only exception is a contradiction between two references, which
   goes in the log (follow the main view).
5. **Check it against the parts under it:** no poke-through at hems, collars, the
   scalp line, the shoe opening.
6. **Save and log.** `bpy.ops.wm.save_mainfile()`; write the views compared, what
   was fixed and the triangle count in `<asset>-parts.md`.

Each check is its own MCP call: build in one, render in the next, read the image
in a third. Also look at the viewport after each change
(`get_screenshot_of_window_as_image`).

## 4. An unclear image goes to Google Flow

Never guess a detail. Ask Flow when:

- it is blurry or too small to count or read at full zoom;
- something covers it (hair over the ear, a sleeve over a bracelet);
- the view does not exist (no side, no back, no underside of a shoe);
- two references disagree and neither settles it.

Ask for exactly what is missing, for several parts in one numbered message (at most
24 items per message). Before the first part, look over the whole reference and
put every unclear detail of every part in that one message; never send one item
and wait for it, then the next (`adfree-live` step 8):

```
Generate 2 images, one per item, in this order. Each item uses only the attached
image it names, and shows the SAME character, identical design and colours.
Image 1 — reference hero-front-tpose.png: the hair of this character seen from
directly behind, whole hair in frame, plain light grey background, even light.
Image 2 — reference hero-front-tpose.png: close-up of this character's right eye
from directly in front, plain light grey background, even light.
```

Send it yourself in Google Flow in the user's AdFree Browser
([asset pipeline](../../../processes/asset-pipeline.md) step 2; another agent
only when the user tells you to switch it), and save the results as
`visuals/<asset>/<asset>-<view or part>.png`. Check each one against the approved
image first: if it changed the design, the approved image wins and the item goes
again. Then continue the same part.

Flow is for reference images only, never for a video or a model. The base body
needs no image of its own: take it from the visible skin and clothed outline, and
never ask Flow for an undressed character.

## 5. Forbidden

- Building several parts in one step, or the whole character at once.
- Waiting for the user to ask for the next part.
- Judging a detail with the reference behind the model.
- Comparing at different angles or scales, or skipping a view that shows the part.
- Passing a part from one wide picture, or without a row for every detail.
- Starting a new part while the current one has a known difference.
- Guessing what an unclear image shows.
- Using Blender for any Roblox NPC or Roblox game asset (use `roblox-npc-only` inside Roblox Studio), or pasting the reference on the model as a texture.

## 6. After the last part

Hand over to the `blender-mcp-character` phases: finished materials, game build
and bake, rig, hand-keyed animation (`processes/animation-pipeline.md`), export,
then its [review checklist](../blender-mcp-character/references/review-checklist.md)
and `blender-asset-qa`. Only Claude reports the final result to the user.
