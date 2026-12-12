# Sources

## "Claude + Blender Fixed AI Video's Biggest Problem" — Artlist

- Link: https://www.youtube.com/watch?v=b5RI-tdtyE0 (published 2026-11-11, watched 2026-11-14, 17:17)
- Study folder: `workspace/2026-11-14_yt-learn-video-scenes/` (notes, transcript, frames, dense passes)
- Software in the video: Blender 5.2.3 LTS with the Blender Lab MCP server, Artlist (Nano Banana 2, Seedance 2.5), Premiere Pro.

| Skill part | From (timestamp) |
| --- | --- |
| Stage 0 story brief (Where/Opening/Beats/Time of day/Feeling) | [03:23](https://youtu.be/b5RI-tdtyE0?t=203), frame at 03:30 |
| Storyboard frames before blocking | frames at 03:51-04:19 (shown, not said) |
| Grey-box, name every object, 24 fps, colour only for identity | [04:09](https://youtu.be/b5RI-tdtyE0?t=249), frame at 04:19 |
| One world, 20 shot cameras, 720 frames, `CAM_NN_Name` | frames at 05:43-05:50 |
| Timing/camera review (0.5 s get-in, zoom-blur camera) | [04:37](https://youtu.be/b5RI-tdtyE0?t=277) |
| Hidden object rule | [05:20](https://youtu.be/b5RI-tdtyE0?t=320) |
| Revisions by frame number | [05:47](https://youtu.be/b5RI-tdtyE0?t=347) |
| Stills + preview self-check | [06:04](https://youtu.be/b5RI-tdtyE0?t=364) |
| REFERENCES + `Shot NN — (start–end s)` prompt | [06:39](https://youtu.be/b5RI-tdtyE0?t=399), dense pass 07:10-07:42 |
| With vs without blocking | [08:32](https://youtu.be/b5RI-tdtyE0?t=512) |
| Fix only parts; prompt vs re-animate | [09:48](https://youtu.be/b5RI-tdtyE0?t=588) |
| Strict adherence (elbow), precision dial | [10:54](https://youtu.be/b5RI-tdtyE0?t=654) |
| Draft test cost | [12:07](https://youtu.be/b5RI-tdtyE0?t=727) |
| Music placed in the blocking | [12:33](https://youtu.be/b5RI-tdtyE0?t=753) |
| Four pitfalls | [14:03](https://youtu.be/b5RI-tdtyE0?t=843) |
| When to skip | [15:14](https://youtu.be/b5RI-tdtyE0?t=914) |
| Cost | [15:26](https://youtu.be/b5RI-tdtyE0?t=926) |
| Shot-by-shot film | dense pass 07:49-08:19 at 0.25 s |

## Changed for this workspace, and why

- Seedance 2.5 / Artlist → Google Vids Edit tab in the user's AdFree Browser
  (AGENTS.md: fixed web tools live in AdFree Browser; Vids is the workspace's AI
  video route). Vids Omni Edit clips are 10 s (1080p, Lanskap; the picker says
  "Pilih segmen 10 detik untuk diedit"), so the cut is split into segments of whole
  shots instead of one 30 s reference, and the camera changes in under 15 s.
- Nano Banana 2 storyboard → Google Flow (the workspace's image route).
- Artlist character tags → Character Mapping (block → name → sheet file), since
  Vids has no tags.
- Premiere Scene Edit Detection → not needed: the shot table holds every frame.
- Artlist stock music → ElevenLabs API (music route in AGENTS.md).
- Draft 480p → no Vids equivalent; generate the doubtful segment first.
- Blender MCP / Claude extension install steps → this workspace already connects
  Blender through its own MCP.
- The source's "~12-13k characters" is that model's number, kept as a warning
  against bloat, not as a limit for Vids.
