# Google Vids prompts — hoshi_wo_musubu_c002

1 segments, 24 fps. Generate them in order in Google Vids (the user's own AdFree Browser).
After each accepted segment: save it as `mr_mak/productions/hoshi_wo_musubu_c002/segments/hoshi_wo_musubu_c002_segNN.mp4`, make its chain frame with `scripts/chain_frame.py`, then generate the next segment from that frame. A rejected take is saved as `mr_mak/temp_disposable/hoshi_wo_musubu_c002/reroll_hoshi_wo_musubu_c002_segNN_<n>.mp4`.
The Master Environment Lock below is identical in every segment: paste it verbatim.

## Segment 01 — 5 s (Blender frames 1–121, timeline 0–5 s)

**[Input Assets]**
- Start frame: `(environment photo missing)` (environment master photo)
- Character sheet: `(missing)`
- Blocking video: `mr_mak/temp_disposable/hoshi_wo_musubu_c002/blocking_chunk_hoshi_wo_musubu_c002_seg01.mp4` (motion and camera reference)

**[Master Environment Lock]**
```
MASTER ENVIRONMENT & LIGHTING LOCK - copy verbatim, never change. Location: the open top of an old stone bell tower above a sleeping city at night, the top of an old stone bell tower above a sleeping European-style city of tiled roofs, low stone parapet, bronze bell behind her. Key light: cool silver moonlight from camera left. Fill and ambient light: faint warm glow from the city windows far below. Time of day: late night, almost starless sky. Colour grading: deep indigo and grey-violet shadows, gold and pale violet highlights. Lens: 35 mm (full-frame equivalent), 16:9. Style: 2D Japanese anime, cel shading, clean fine line art, soft watercolour-like hand-painted background, sparkling light particles. The room, every prop, the light direction and colour, the grading and the lens stay identical in every shot; nothing is added, removed or moved except the characters.
```

**[Character Mapping]**
- BLACK block = Shizuku (main character) → looks exactly like `(sheet missing)`: young woman, very long dark-brown hair with loose strands and side bangs, soft violet eyes, gold eight-point star hairpin with a violet-blue crystal on the left side of her head (screen right when she faces the camera) with gold chain tassels, long gold-and-crystal drop earrings, off-shoulder white lace bodice, high black sheer collar and long black sheer sleeves covered in gold thorn-vine ornaments with small crystals. Never show the block itself.

**[Camera & Action Prompt]**
```
5-second shot. Camera: full shot (whole body, head to toe) of Shizuku, eye-level, locked-off camera, no movement at all (FIX), 35 mm lens. It starts with the camera at (0, 1.86, 0.88) m, 0.9 m high, eye level, aimed at (0, -1.6, 0.88), 35 mm lens and ends with the camera at (0, 1.86, 0.88) m, 0.9 m high, eye level, aimed at (0, -1.6, 0.88), 35 mm lens, moving smoothly with no cuts. Action: Shizuku stands at the parapet seen from behind, her long hair and black sleeves moving in the wind, looking up at the faint star. a quiet pause: nothing happens, only the ambient life of the place moves (ma). At the start: BLACK = Shizuku: centre, upper of frame, full shot (3.5 m from camera), back to the camera. At the end: BLACK = Shizuku: centre, upper of frame, full shot (3.5 m from camera), back to the camera.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera at (0, 1.86, 0.88) m, 0.9 m high, eye level, aimed at (0, -1.6, 0.88), 35 mm lens. BLACK = Shizuku: centre, upper of frame, full shot (3.5 m from camera), back to the camera. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
