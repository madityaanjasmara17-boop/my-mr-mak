# Google Vids prompts — S02C (最初の夜 (The first night), camp)

14 segments, 93.0 s, 24 fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it `@Gambar1`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

## Segment 01 — 8 s (Blender frames 1–192, timeline 0–8 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg01.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 01 — (0–8 s) ELS, low, fix. A stone shelf above the dark plains, a small fire, stars thick overhead. camera 0.4 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 5.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 5.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 0.4 m high, eye level, 5.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 02 — 6 s (Blender frames 193–336, timeline 8–14 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg02.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 02 — (0–6 s) MS, eye, profile, fix. Elia sits cross-legged by the fire with bread and hard cheese on a cloth. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.4 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 03 — 5 s (Blender frames 337–456, timeline 14–19 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg03.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 03 — (0–5 s) CU, high, fix. Bread torn by hand; the knife resting on the cloth. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): left third, upper of frame, CU (close-up), 3.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): left third, upper of frame, CU (close-up), 3.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): left third, upper of frame, full shot, 3.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 04 — 6 s (Blender frames 457–600, timeline 19–25 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg04.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 04 — (0–6 s) MCU, eye, single, fix. She chews, looking at nothing, and lets herself smile. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 05 — 7 s (Blender frames 601–768, timeline 25–32 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg05.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 05 — (0–7 s) LS, low, tilt_up. Up from the fire to the whole star field; a satellite moves across it. camera 0.4 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 5.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 5.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 0.4 m high, low angle looking up, 5.1 m from what it looks at, 20.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 06 — 5 s (Blender frames 769–888, timeline 32–37 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg06.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 06 — (0–5 s) CU, eye, single, fix. Elia's eyes moving across the sky, mouthing a name. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 07 — 6 s (Blender frames 889–1032, timeline 37–43 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg07.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 07 — (0–6 s) MCU, eye, single. She says it to the fire, then rubs her face. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left.
    エリア・ヴェスペラ (Elia Vespera) (half a laugh, then not): 「千の街。……多いな」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 08 — 6 s (Blender frames 1033–1176, timeline 43–49 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg08.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 08 — (0–6 s) ECU, high, fix. The hourglass in the firelight: silver sand, and nothing else. camera 2.7 m high, high angle looking down, 1.5 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, high angle looking down, 1.5 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 09 — 10 s (Blender frames 1177–1416, timeline 49–59 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg09.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 09 — (0–5 s) MCU, eye, single, fix. Elia lifts her head; her hand stops over the bread. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left.
Shot 10 — (5–10 s) LS, eye, pan_r. The fire's light edge: grass moving, then nothing. camera 2.7 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 5.7 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 5.7 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, eye level, 5.2 m from what it looks at, 20.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.7 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 10 — 6 s (Blender frames 1417–1560, timeline 59–65 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_staff.webp` (the starwood staff)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg10.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 11 — (0–6 s) MCU, eye, single, fix. Elia exhales, sets the bread down, and puts the staff across her knees. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 11 — 7 s (Blender frames 1561–1728, timeline 65–72 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_staff.webp` (the starwood staff)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg11.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 12 — (0–7 s) MS, eye, single, fix. She sits with the staff and the small fire, awake, until the frame fades. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.4 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 12 — 8 s (Blender frames 1729–1920, timeline 72–80 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg12.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 13 — (0–8 s) ELS, high, fix. The same shelf at dawn, the fire in white ash, Elia asleep sitting up. camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 5.7 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 5.7 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.7 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 13 — 7 s (Blender frames 1921–2088, timeline 80–87 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg13.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 14 — (0–7 s) MS, high, fix. Elia asleep sitting up, the white ash of the fire beside her boot. camera 2.7 m high, eye level, 5.1 m from what it looks at, 47 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.7 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.7 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 47 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.7 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 14 — 6 s (Blender frames 2089–2232, timeline 87–93 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_camp.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s02c/blocking_chunk_tabi_e01_s02c_seg14.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 15 — (0–6 s) MS, eye, profile, fix. She stretches, packs the cloth, kicks out the ash. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.4 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
