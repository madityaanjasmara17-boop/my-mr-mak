# Sources

## Create a Walk Cycle animation in Blender

- Pierrick Picaut (P2 Design), published 2026-03-18, 19:05
- https://www.youtube.com/watch?v=SLh3hUIxv1s
- Watched 2026-11-14 with `scripts/yt-learn/watch.mjs`; study notes and frames in
  `workspace/2026-11-14_yt-learn-walk-cycle/`

| Part of the skill | From |
| --- | --- |
| Four key poses, frames 1 4 7 10 13, mirrored second step | pose card [00:18](https://youtu.be/SLh3hUIxv1s?t=18), overlay "a key pose every 6 frames: 1, 7, 13, 19, 25" [10:56](https://youtu.be/SLh3hUIxv1s?t=656) |
| 24 fps, one second per cycle | [03:55](https://youtu.be/SLh3hUIxv1s?t=235) |
| Contact: leg V, heel/toe up, body lowered a bit; contrapposto; arms at the extreme | [05:28](https://youtu.be/SLh3hUIxv1s?t=328) – [06:37](https://youtu.be/SLh3hUIxv1s?t=397) |
| Pitch forward against leaning back; smaller arms for a relaxed walk | [06:37](https://youtu.be/SLh3hUIxv1s?t=397) |
| Feet toward the centre line, elbows out | [07:12](https://youtu.be/SLh3hUIxv1s?t=432) |
| Passing: weight over the foot, hip raised on the supporting side, twist cleared, arm drag | [08:32](https://youtu.be/SLh3hUIxv1s?t=512) – [10:30](https://youtu.be/SLh3hUIxv1s?t=630) |
| Up: half way for the planted foot (linear speed), highest, heel up a little, arm straighter forward / bent back | [11:37](https://youtu.be/SLh3hUIxv1s?t=697) – [13:53](https://youtu.be/SLh3hUIxv1s?t=833) |
| Down: lowest, front foot flat, back foot pushed far back with the heel up, arms ease further | [14:36](https://youtu.be/SLh3hUIxv1s?t=876) – [16:21](https://youtu.be/SLh3hUIxv1s?t=981) |
| Foot swings out and twists in the air, toes out at contact | [17:30](https://youtu.be/SLh3hUIxv1s?t=1050) |
| One controller per motion (heel), CoG never twisted | [05:52](https://youtu.be/SLh3hUIxv1s?t=352), [12:42](https://youtu.be/SLh3hUIxv1s?t=762) |

Pose card at 00:18, side view: the green guide lines show the head highest on
10 (Up/Push) and lowest on 4 (Down), passing slightly above contact.

### Changed for this workspace

- The video poses a P2M rig by hand with IK feet, a heel controller and a CoG
  controller. Our characters use Mixamo-named FK rigs, so the skill adds the
  same kind of controls for the time of the animation (IK foot with a heel/ball
  pivot, knee poles) and bakes them back to FK for export.
- Clicking poses (pose library hands, Shift+E breakdowner, Ctrl+Shift+V mirror)
  becomes numbers in Python through the Blender MCP: the "half way" of the
  breakdowner is the linear slide of the planted foot, the mirror is the same
  table with left/right swapped.
- The video gives no numbers. The values in `scripts/walk_cycle.py` (stride
  0.62 L, hips −0.07 L on down, twist 8-9°, arm swing ±20°, foot pitch +18° /
  −42°) were set to match the pose card and checked in the try; they are a
  starting point to adjust per character.
- The free rig, its asset library and the course promotion are not used.
