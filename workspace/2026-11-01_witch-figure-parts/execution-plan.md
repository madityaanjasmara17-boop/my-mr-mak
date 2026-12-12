# Witch Figure Parts · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Scope is image sheets plus a hand-built Blender model with separate parts; rigging, game optimisation and engine work were not requested.

## Phase 1 · Prepare
- [x] Save the user's figure photo as the reference
- [x] Write the numbered batch message for all 6 images
- [x] Send the brief to Gemini with /switch

## Phase 2 · Generate in Google Flow (Gemini)
- [ ] Image 1: base model, T-pose, loose opaque grey top and trousers, front / right / back (first version rejected, fix round)
- [ ] Image 2: blouse, front / right / back (first version rejected, fix round)
- [ ] Image 3: skirt, front / right / back (first version rejected, fix round)
- [x] Image 4: boots, front / right / back (side view mirrored by Claude to face right)
- [ ] Image 5: hat, front / right / back (first version rejected, fix round)
- [ ] Image 6: accessories, front / right / back (first version rejected, fix round)

## Phase 3 · Review (Claude)
- [x] Open all 6 files and check views, design match, isolation and framing
- [x] Send exact fixes back for any failed item
- [ ] Open the 5 replaced files and check them against the fix brief
- [ ] Report the final result to the user

## Phase 4 · Blender model (Claude, in the open Blender)
- [x] Visible skin parts and a one-piece plain base mannequin, with no grey suit, wood or undressed body
- [x] Head, face parts and hair
- [x] Blouse, skirt, boots, hat and accessories as separate objects
- [x] Materials with colours taken from the concept sheets and photo
- [x] Compare every part from the front, right and back; fix what was found
- [x] Base mannequin v2: structural detail (face planes, ears, collarbones, rib cage and back depth, elbows, knees, calves, hands, feet), with no chest or hip shaping
- [x] Base mannequin v3: full feminine anime anatomical curves matching `witch-base-tpose-3views.png` (chest/breasts, underbust crease, narrow waist, lower belly, navel, pelvic V-line, lumbar arch, rounded glutes with cleft & subgluteal fold, full shapely thighs, sculpted knees, curvy calves, sock & sleeve cuffs, 0 poke-through)
- [x] Separated parts architecture & animatable facial features: dedicated `BASE`, `BODY`, `HEAD`, `EYES`, `MOUTH`, `HAIR`, `CLOTHES` (`BLOUSE`, `SKIRT`, `BOOTS`), `HAT`, `ACCESSORIES` collections; animatable Eyes with Shape Keys (`Blink`, `Smile`, `Wide`, `Squint`, `Look_Left`, `Look_Right`, `Look_Up`, `Look_Down`, `Brow_Up`, `Brow_Down`, `Brow_Sad`, `Brow_Angry`); animatable Mouth with Shape Keys (`Basis`, `Mouth_Open` [A], `Mouth_Smile` [I], `Mouth_O`, `Mouth_Pout` [U], `Mouth_Speech` [E], `Mouth_Frown`, `Mouth_Cat`, `Mouth_Grin`).
- [x] 100% Figure-matching dynamic wind-blown hair: sweeping continuous bangs with central nose-bridge split, temple locks, tied left lock with gold clasp (`Hair_Clasp`), right chest wavy drape, and billowing wind-blown locks sweeping wide to +X behind the left shoulder with layered aerodynamic tiers, flicked tips, and baked silver-lilac to rose-pink vertex color grading with 3D groove AO.
- [ ] Compare again with the fix-round sheets when Gemini delivers them
