# Rigging: bones where the body bends, weights that follow

Helpers: `scripts/rigkit.py` (`build_armature`, `bind_auto`, `rigid`,
`transfer_weights`, `weights_by_chains`, `pose_test`, `pose_reset`).
Worked example: `steps/07_rig.py` (80 bones, Mixamo names + hair chains).

## 1. General rules (every rig)

1. Model in rest pose: humanoids in T-pose or A-pose, animals standing with
   straight legs, wings spread. Apply scale and rotation (scale 1, rotation 0).
2. Put joints at the real pivots, from the joint list you used to model:
   shoulder ball, elbow, wrist, each finger knuckle, hip ball, knee, ankle,
   ball of the foot. Elbows and knees with a slight bend in the bend direction
   so IK knows which way to fold.
3. Bone roll: set the bend axis on purpose (`align_roll`): arms and fingers
   with Z up (in T-pose), spine and legs with Z forward (-Y). Mirror sides must
   behave the same: test that the same rotation lowers both arms.
4. Deform vs helper bones: `*_End` bones and finger tips (index 4) are
   `use_deform = False`. Control/IK bones never deform.
5. Weights by part type:
   - **Body (one connected mesh)**: automatic weights (bone heat). It fails on
     many loose pieces - that is one reason the body is one mesh.
   - **Clothes**: `transfer_weights(body, garment)` - nearest body surface,
     barycentric mix, max 4 influences.
   - **Skirts and dresses**: NOT transferred from the body. Transferred
     weights give the front centre to the left leg on one side and the right
     leg on the other, so a lifted leg tears a slit (seen in the first pose
     test, even with 55 % Hips blended in). Use `skirt_weights(...)`: mostly
     Hips, a leg share that grows toward the hem (max 0.45), and both legs
     blended smoothly across the centre line. Re-tested with the thigh raised
     55° and the knee bent 80°: the skirt drapes over the thigh, no slit.
     Long skirts and coats additionally get bone chains (or cloth physics) for
     running and kicks.
   - **Rigid parts** (head parts, eyes, buttons on a head, hair clips, weapons,
     helmets): `rigid(ob, arm, "mixamorig:Head")` - 100 % on one bone.
   - **Hair, tails, ribbons, capes**: `weights_by_chains` on extra bone chains,
     root bone above a height (here Head above z 1.36).
   - Before binding the body, switch chain bones (hair) to non-deform or the
     body's back takes hair weights (first try: 80 groups on the body instead
     of 52). Switch them back on afterwards.
6. Limit to 4 influences per vertex for games and normalise.
7. Bake projection modifiers (Shrinkwrap) before binding; Armature modifier
   first in the stack.
8. **Pose test before any animation**: arms down to A-pose (-55 to -62°),
   elbow 80-90°, knee 80-90° with the thigh raised, head turned 25°, spine
   twist, fingers curled. Render front and 3/4. Look for: candy-wrapper
   wrists, collapsing shoulders, cloth tearing, hair cutting through the body,
   detached soles, clipping. Fix weights, then test again.

## 2. Humanoid (Mixamo-compatible)

Bone names `mixamorig:` + `Hips, Spine, Spine1, Spine2, Neck, Head,
HeadTop_End, LeftShoulder, LeftArm, LeftForeArm, LeftHand,
LeftHand{Thumb,Index,Middle,Ring,Pinky}{1-4}, LeftUpLeg, LeftLeg, LeftFoot,
LeftToeBase, LeftToe_End` and the same for Right. Left = the character's left
(+X). Clips are keyed by hand on this rig (animation.md); these names also keep
it ready for stock clips if the user asks for them. Spine2 ends at the neck base; Head starts at the jaw hinge
height, not the chin. Extra bones (hair, skirt, breast, accessories) are
allowed beside them.

Checked on the worked example: `LeftArm` local X -55° lowers the arm,
`LeftForeArm` local Z -20..-80° bends forward, `RightUpLeg` X +55° lifts the
leg forward, `RightLeg` X -80° bends the knee, `Head` Y turns the head.

## 3. Four-legged animal (dog, horse, cat)

- Root/Hips at the pelvis; spine chain 3-4 bones to the chest; neck 2-3;
  head; jaw (separate, for the mouth); ears 1-2 each; tail chain 4-8.
- Front legs: shoulder blade (scapula, slides), upper arm, forearm, wrist
  (metacarpus), paw/toes. Hind legs: thigh, shin, **hock** (the "backward
  knee" is the ankle), metatarsus, paw/toes. Dogs and cats walk on the toes
  (digitigrade); horses on the tip (unguligrade, hoof bone).
- IK chains on all four legs with pole targets; foot roll controls.
- Weights: automatic on the body; fur clumps/mane via chains like hair;
  saddle/harness rigid on the spine bone under it.
- Pose tests: sit, lie down, turn the head back, lift a paw, tail curl.

## 4. Birds, wings, insects

Wing chain: shoulder, upper arm, forearm, hand + feather groups (each group
rigid on the bone where it attaches, or a chain for the long primaries). Legs
like the hind legs above. Insects: segment bones per body part, legs as
chains of 3-4.

## 5. Vehicles and mechanical props

No skinning: keep moving parts as separate objects with the pivot (origin) at
the hinge or hub (wheels at the hub centre, doors at the hinge, steering
wheel at the column, turret at its ring). In Blender parent them to a root
empty or bones with 100 % rigid weights; in Roblox use Motor6D/constraints.

## 6. Faces

Anime game faces: blend shapes (shape keys) for blink, smile, A/I/U/E/O
mouths - not bones - when the face is part of gameplay. Eyes as separate
meshes can rotate on their own bones (`LeftEye`, `RightEye`).
