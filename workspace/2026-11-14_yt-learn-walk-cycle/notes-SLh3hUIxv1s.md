# Notes: Create a Walk Cycle animation in Blender

- Link: https://www.youtube.com/watch?v=SLh3hUIxv1s
- Channel / date: Pierrick Picaut (P2 Design) · 2026-03-18
- Software and version seen: a then-new Blender 5.x release (asset library "P2M_library 5.x"), slotted actions in the Action Editor
- Goal of the lesson: block a basic 24-frame walk cycle from four key poses, without the Graph Editor
- Starting state: P2M "Regular" mannequin rig (IK feet with a heel controller, CoG/torso, hips, chest controllers), linked from an asset library and library-overridden
- Captions: auto-generated; frame numbers checked on the reference card at 00:18 and the overlay at 10:56

## Steps

| # | Time | What is done | Exact values | Why | Tag |
| --- | --- | --- | --- | --- | --- |
| 1 | [02:28](https://youtu.be/SLh3hUIxv1s?t=148) | Link the rig, Library Override → Make → Selected & Content | — | rig controls become editable | SAID+SHOWN |
| 2 | [03:26](https://youtu.be/SLh3hUIxv1s?t=206) | Relaxed closed hand from the pose library; Ctrl+click applies it mirrored to the other hand | — | hands set once, then ignored | SAID |
| 3 | [03:40](https://youtu.be/SLh3hUIxv1s?t=220) | Action Editor, new action with a clear name, new slot (auto-assigned) | — | clean action per clip | SAID |
| 4 | [03:55](https://youtu.be/SLh3hUIxv1s?t=235) | Cycle length one second | 24 fps; end frame 24 (later keys run 1–25, 25 = copy of 1) | a basic walk is ~1 s per cycle (2 steps) | SAID |
| 5 | [04:15](https://youtu.be/SLh3hUIxv1s?t=255) | Preferences → Animation → Only Insert Available; K → Whole Character on frame 1 | — | no stray keys on locked channels | SAID |
| 6 | [04:53](https://youtu.be/SLh3hUIxv1s?t=293) | Only torso, legs, arms; auto-key ON | — | keep the exercise to the big parts | SAID |
| 7 | [05:28](https://youtu.be/SLh3hUIxv1s?t=328) | **Contact** (frame 1): legs split front/back, back heel up, front toes up, CoG lowered a bit so the legs can spread; side view shows an upside-down V with the legs | — | extreme of the legs and arms | SAID+SHOWN (card "1 Contact") |
| 8 | [05:55](https://youtu.be/SLh3hUIxv1s?t=355) | Contrapposto: hips twist toward the back leg's side (points to the character's right when the left leg is forward), chest twists the opposite way. Do **not** twist the CoG/torso | — | hips and chest counter-rotate | SAID+SHOWN (overlay 06:00) |
| 9 | [06:20](https://youtu.be/SLh3hUIxv1s?t=380) | Arms: shoulder, upper arm, forearm, wrist each posed; arm opposite the front leg swings forward | hands farthest from the body here | the contact pose is the arm extreme | SAID |
| 10 | [06:37](https://youtu.be/SLh3hUIxv1s?t=397) | CoG rotated **forward** (pitch only) to fix the leaning-back look; arm amplitude reduced for a relaxed walk | — | relaxed pose reads as leaning back | SAID |
| 11 | [07:12](https://youtu.be/SLh3hUIxv1s?t=432) | Feet pushed slightly inward toward the centre line; elbows point slightly outward, arms twisted | regular man: slight; feminine: more; giant: feet wider | feet land almost one in front of the other | SAID+SHOWN (overlay 07:20 "Ground versus Air position") |
| 12 | [07:50](https://youtu.be/SLh3hUIxv1s?t=470) | Duplicate frame-1 keys to frame 13, Ctrl+C / Ctrl+Shift+V paste the **mirrored** pose; duplicate frame 1 to 25 | 1 → 13 mirrored, 1 → 25 identical | second step is the mirror of the first; loop closes | SAID+SHOWN (overlay 08:08) |
| 13 | [08:18](https://youtu.be/SLh3hUIxv1s?t=498) | Interpolation Constant (T) while blocking | — | judge poses, not in-betweens | SAID+SHOWN |
| 14 | [08:32](https://youtu.be/SLh3hUIxv1s?t=512) | **Passing** (frame 7): front foot flat under the body, carries the weight; CoG shifted sideways over that foot (front view); hips rotation cleared; back foot comes forward almost level with the planted one, kept low; body pushed up a little; chest rotation cleared; arms cross the body with drag (back arm still a bit back, front arm bent slightly forward); supporting leg as straight as possible; hip **raised** on the supporting side | — | half way through the step, feet closest | SAID+SHOWN (card "7 passing") |
| 15 | [10:30](https://youtu.be/SLh3hUIxv1s?t=630) | Copy pose → 12 frames later paste mirrored | 7 → 19 | | SAID |
| 16 | [10:50](https://youtu.be/SLh3hUIxv1s?t=650) | Keys on 1, 7, 13, 19, 25 ("a key pose every 6 frames") | | | SHOWN (overlay 10:56) |
| 17 | [11:01](https://youtu.be/SLh3hUIxv1s?t=661) | Keyframe types (R) to colour contact/passing/up/down | any type except Generated | readability of the dope sheet only | SAID+SHOWN |
| 18 | [11:37](https://youtu.be/SLh3hUIxv1s?t=697) | **Up/Push** (frame 10): breakdowner (Shift+E) on the planted foot, no mouse move = exactly half way; heel raised a bit; body pushed to its highest; CoG shifts toward the other side; swinging foot moved forward, kept low; foot rotated only with the **heel** controller | 10 = midway 7 → 13 | planted foot moves at linear speed; one controller per motion keeps editing easy | SAID+SHOWN (card "10 Up/Push", overlays 11:52, 12:16) |
| 19 | [13:18](https://youtu.be/SLh3hUIxv1s?t=798) | Hips, chest, arms half-way between neighbours; hips start twisting toward the front leg, chest opposite, subtle; forward-swinging arm straighter, backward-swinging arm more bent | | | SAID |
| 20 | [14:00](https://youtu.be/SLh3hUIxv1s?t=840) | Paste mirrored 12 frames later | 10 → 22 | | SAID |
| 21 | [14:36](https://youtu.be/SLh3hUIxv1s?t=876) | **Down** (frame 4): breakdowner on the front foot (midway), foot flat (clear heel and toe rotation), CoG **lowest**, back foot pushed as far back as possible with the heel up (last pose before it leaves the ground), back knee bends more | 4 = midway 1 → 7 | weight absorbed just after landing; bent supporting leg | SAID+SHOWN (card "4 Down") |
| 22 | [15:46](https://youtu.be/SLh3hUIxv1s?t=946) | Chest and arms like contact but pushed slightly further | | ease in: arms slow before reversing | SAID+SHOWN (overlay 16:16 "Ease in") |
| 23 | [16:21](https://youtu.be/SLh3hUIxv1s?t=981) | Paste mirrored 12 frames later | 4 → 16 | | SAID |
| 24 | [17:30](https://youtu.be/SLh3hUIxv1s?t=1050) | Final touch: on the ground the foot moves in a straight line; in the air it swings slightly outward on passing and twists inward, then rotates toes-out (Z) before contact, most at contact, straightening as it flattens | small angles | less robotic | SAID+SHOWN (overlay 07:20, 12:16 "Foot speed") |

## Principles

- Four key poses per step, a key every 3 frames at 24 fps: contact 1, down 4, passing 7, up 10, contact-mirrored 13; second step is the mirror, 25 = 1. — [00:18](https://youtu.be/SLh3hUIxv1s?t=18), [10:56](https://youtu.be/SLh3hUIxv1s?t=656)
- Body height: lowest on down, highest on up, passing a bit above contact. — card at 00:18 (green guide lines), [12:10](https://youtu.be/SLh3hUIxv1s?t=730), [14:36](https://youtu.be/SLh3hUIxv1s?t=876)
- Weight shifts sideways over the supporting foot (front view), hip raised on the supporting side. — [09:07](https://youtu.be/SLh3hUIxv1s?t=547), [10:15](https://youtu.be/SLh3hUIxv1s?t=615)
- Hips and chest counter-twist (contrapposto); neutral on passing. — [06:02](https://youtu.be/SLh3hUIxv1s?t=362), [09:41](https://youtu.be/SLh3hUIxv1s?t=581)
- Arms opposite to legs, drag on passing, ease into the extremes. — [10:15](https://youtu.be/SLh3hUIxv1s?t=615), [16:16](https://youtu.be/SLh3hUIxv1s?t=976)
- Planted foot slides back at constant (linear) speed → its midway poses are exact halves. — [12:10](https://youtu.be/SLh3hUIxv1s?t=730)
- Waste no energy: swinging foot stays close to the ground. — [09:41](https://youtu.be/SLh3hUIxv1s?t=581)
- One controller per motion (heel for foot roll), CoG never twisted, only up/down, sideways and forward pitch. — [05:52](https://youtu.be/SLh3hUIxv1s?t=352), [12:42](https://youtu.be/SLh3hUIxv1s?t=762)

## Pitfalls shown or mentioned

| Mistake | How it looks | Fix | Time |
| --- | --- | --- | --- |
| Auto-key off | pose lost when moving to another frame | turn auto-key on / key explicitly | [06:37](https://youtu.be/SLh3hUIxv1s?t=397) |
| Keys on the wrong frames | passing on 6 instead of 7 | key pose every 6 frames: 1, 7, 13, 19, 25 | [10:50](https://youtu.be/SLh3hUIxv1s?t=650) |
| Leaning back | relaxed upper body pulls the figure back | pitch the CoG forward | [06:37](https://youtu.be/SLh3hUIxv1s?t=397) |
| Arms too wide | reads as walking fast | reduce the swing for a relaxed walk | [06:50](https://youtu.be/SLh3hUIxv1s?t=410) |
| Feet on parallel rails | stiff, robotic | feet slightly toward the centre line; foot swings out in the air | [07:12](https://youtu.be/SLh3hUIxv1s?t=432), [17:30](https://youtu.be/SLh3hUIxv1s?t=1050) |
| Mixing foot and heel rotation | hard to edit | heel controller only | [12:42](https://youtu.be/SLh3hUIxv1s?t=762) |

## Checks the presenter uses

- Side and front reference cards of each pose next to the viewport — whole lesson
- Playback with Constant interpolation after each pose pair — [08:18](https://youtu.be/SLh3hUIxv1s?t=498), [10:30](https://youtu.be/SLh3hUIxv1s?t=630)

## Unclear / to verify

- No numbers for heights or angles in the video: measure on our rig in the try and write them into the skill.
- The end frame "24" vs keys up to 25: in a loop the last unique frame is 24, 25 repeats 1 → loop range 1–24 for playback and export.

## Conflicts with this workspace

- P2M rig with IK feet and a CoG controller → our rigs are Mixamo-named FK (`processes/animation-pipeline.md`). Add a temporary IK control layer (foot targets with heel pivot, knee poles, a CoG offset on `mixamorig:Hips`), key those, bake back to FK.
- Pose library hands, Shift+E breakdowner, Ctrl+Shift+V clicks → done in Python through the Blender MCP (pose tables, midway interpolation computed, mirrored pose from the left/right bone names).
- Free rig download → not used; our own rig from Hyper3D or `rigkit.py`.
- The "Alive" course and the rigging course are promotion: dropped.
