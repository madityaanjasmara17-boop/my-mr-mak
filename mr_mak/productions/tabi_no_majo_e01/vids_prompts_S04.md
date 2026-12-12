# Google Vids prompts — S04 (星よ、結び目を解いて (Stars, untie the knot), milltop)

20 segments, 137.0 s, 24 fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it `@Gambar1`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

## Segment 01 — 6 s (Blender frames 1–144, timeline 0–6 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg01.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 01 — (0–6 s) LS, eye, fix. The platform: axle housing, tool box, coil of rope, sky on three sides. camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 02 — 6 s (Blender frames 145–288, timeline 6–12 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg02.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 02 — (0–6 s) MS, eye, two, fix. Elia kneels at the housing; Fio stands behind her, arms folded. camera 1.4 m high, eye level, 2.8 m from what it looks at, 26 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 3 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.8 m from what it looks at, 26 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, medium shot, 3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, medium shot, 3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 03 — 5 s (Blender frames 289–408, timeline 12–17 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_staff.webp` (the starwood staff)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg03.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 03 — (0–5 s) MCU, high, single, fix. Elia lays the starwood staff across her knees and puts both palms on the housing. camera 3.3 m high, high angle looking down, 2.7 m from what it looks at, 42.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 3.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 3.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 3.3 m high, high angle looking down, 2.7 m from what it looks at, 42.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 04 — 6 s (Blender frames 409–552, timeline 17–23 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg04.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 04 — (0–6 s) CU, eye, fix. Her palms on cold iron; the seam hums under them. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Only that body part of エリア・ヴェスペラ (Elia Vespera) is in frame - no face, no full body.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 05 — 10 s (Blender frames 553–792, timeline 23–33 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg05.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 05 — (0–5 s) MCU, eye, single, fix. Fio's arms come unfolded; she hears the hum. camera 1.4 m high, eye level, 2.9 m from what it looks at, 45.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen right.
Shot 06 — (5–10 s) CU, eye, single, fix. Elia closes her eyes; the wind drops around the platform. camera 1.4 m high, eye level, 2.7 m from what it looks at, 78.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 2.7 m from what it looks at, 78.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 06 — 7 s (Blender frames 793–960, timeline 33–40 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg06.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 07 — (0–7 s) MCU, low, single. Light gathers at the seam of the axle, thin and silver. camera 0.4 m high, low angle looking up, 2.7 m from what it looks at, 42.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (low, formal, unhurried): 「星よ、風の結び目を解いて」
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 0.4 m high, low angle looking up, 2.7 m from what it looks at, 42.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 07 — 6 s (Blender frames 961–1104, timeline 40–46 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg07.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 08 — (0–6 s) CU, eye, single. Her eyes open; they are full of small stars. camera 1.4 m high, eye level, 2.7 m from what it looks at, 78.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (quiet, final): 「ステラ・シルフィード」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.7 m from what it looks at, 78.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 08 — 5 s (Blender frames 1105–1224, timeline 46–51 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg08.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 09 — (0–5 s) ECU, eye, fix. The seam splits with gold light; a thread of wind shoots out and up. camera 1.2 m high, eye level, 1.1 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.2 m high, eye level, 1.1 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 09 — 6 s (Blender frames 1225–1368, timeline 51–57 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg09.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 10 — (0–6 s) LS, low, tilt_up. The released wind spirit spirals up past the sails, visible as a ribbon of light in dust. camera 0.4 m high, low angle looking up, 3.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.1 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, lower of frame, LS (long shot), 3.1 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 0.4 m high, low angle looking up, 3.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, lower of frame, full shot, 3.1 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 10 — 10 s (Blender frames 1369–1608, timeline 57–67 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg10.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 11 — (0–5 s) MCU, eye, single, fix. Fio's mouth open; her hair blown straight up. camera 1.4 m high, eye level, 2.9 m from what it looks at, 45.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen right.
Shot 12 — (5–10 s) CU, eye, fix. The gear teeth catch, shiver, and mesh. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 11 — 7 s (Blender frames 1609–1776, timeline 67–74 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg11.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 13 — (0–7 s) LS, low, crane_up. The four sails sweep past the camera and the platform shudders. camera 0.4 m high, low angle looking up, 3.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.1 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 1.8 m high, eye level, 3.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 12 — 10 s (Blender frames 1777–2016, timeline 74–84 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg12.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 14 — (0–5 s) MS, eye, two, handheld. Elia and Fio both grab the rail as the platform shakes; Fio is shouting something. camera 1.4 m high, eye level, 2.8 m from what it looks at, 26 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 3 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 2.9 m from camera, in profile, facing screen right.
Shot 15 — (5–10 s) CU, eye, single. Fio leans over the rail, shouting down at the city. camera 1.4 m high, eye level, 2.9 m from what it looks at, 84.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
    フィオ (Fio) (screaming, delighted): 「回った! 回ってる!」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 84.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 13 — 6 s (Blender frames 2017–2160, timeline 84–90 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg13.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 16 — (0–6 s) LS, high, fix. Below, sluice gates bang open one after another; white water runs down the channels. camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 14 — 10 s (Blender frames 2161–2400, timeline 90–100 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg14.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 17 — (0–5 s) MLS, eye, pan_l. People running along the terraces, pointing up at No. 7. camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 20 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MLS (medium long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, MLS (medium long shot), 3.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MLS (medium long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MLS (medium long shot), 3.2 m from camera, in profile, facing screen right.
Shot 18 — (5–10 s) MCU, eye, single, fix. Elia watches the crowd, not the sails. camera 1.4 m high, eye level, 2.7 m from what it looks at, 42.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 2.7 m from what it looks at, 42.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 15 — 6 s (Blender frames 2401–2544, timeline 100–106 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg15.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 19 — (0–6 s) MS, eye, single. Fio grabs Elia's sleeve with a greasy hand. camera 1.4 m high, eye level, 2.9 m from what it looks at, 27 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 2.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 2.9 m from camera, in profile, facing screen right.
    フィオ (Fio) (loud, happy, no ceremony): 「ありがとう! ねえ、あんた、名前は?」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 27 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, full shot, 3.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 16 — 5 s (Blender frames 2545–2664, timeline 106–111 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg16.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 20 — (0–5 s) MCU, eye, single. Elia smiles for the first time since the tower. camera 1.4 m high, eye level, 2.7 m from what it looks at, 42.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (simple): 「エリア」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.7 m from what it looks at, 42.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 17 — 6 s (Blender frames 2665–2808, timeline 111–117 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg17.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 21 — (0–6 s) CU, high, single. Elia asks it while looking down at the crowd. camera 3.3 m high, high angle looking down, 2.7 m from what it looks at, 78.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 3.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 3.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (light, almost a joke): 「……助けて、よかった?」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 3.3 m high, high angle looking down, 2.7 m from what it looks at, 78.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 18 — 6 s (Blender frames 2809–2952, timeline 117–123 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg18.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 22 — (0–6 s) MCU, eye, single. Fio thumps the rail as if the answer were obvious. camera 1.4 m high, eye level, 2.9 m from what it looks at, 45.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 2.9 m from camera, in profile, facing screen right.
    フィオ (Fio) (incredulous, laughing): 「はあ? 回ってるんだから、いいに決まってる」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 45.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 19 — 5 s (Blender frames 2953–3072, timeline 123–128 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg19.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 23 — (0–5 s) CU, eye, single, fix. Elia nods, slowly, and looks away. camera 1.4 m high, eye level, 2.7 m from what it looks at, 78.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.7 m from what it looks at, 78.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 20 — 9 s (Blender frames 3073–3288, timeline 128–137 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 9 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_milltop.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s04/blocking_chunk_tabi_e01_s04_seg20.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.
- WHITE block = フィオ (Fio) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp`: Windmill mechanic of Zephyria, a girl with brown hair in two short tails, a leather work apron. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
9-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 24 — (0–9 s) LS, eye, fix. The two of them on the platform, the sails turning behind them, the city loud below. camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 3.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 9 s: camera 2.7 m high, high angle looking down, 3.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
