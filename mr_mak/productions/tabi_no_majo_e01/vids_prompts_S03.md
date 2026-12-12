# Google Vids prompts — S03 (七番の風車 (Windmill No. 7), valley)

21 segments, 136.0 s, 24 fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it `@Gambar1`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

## Segment 01 — 7 s (Blender frames 1–168, timeline 0–7 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg01.mp4` (camera and timing reference)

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
Shot 01 — (0–7 s) LS, low, tilt_up. The still sails of No. 7 against white sky; a rope ladder moving in the wind. camera 0.4 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, lower of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 0.4 m high, eye level, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, lower of frame, wide shot, 9.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 02 — 6 s (Blender frames 169–312, timeline 7–13 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg02.mp4` (camera and timing reference)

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
Shot 02 — (0–6 s) MS, eye, fix. Millers carrying sacks past her, not looking up at No. 7. camera 2.7 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.6 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.6 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 5.6 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 03 — 5 s (Blender frames 313–432, timeline 13–18 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg03.mp4` (camera and timing reference)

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
Shot 03 — (0–5 s) MCU, eye, single, fix. Elia watches the crowd's eyes slide off the dead mill. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 04 — 6 s (Blender frames 433–576, timeline 18–24 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg04.mp4` (camera and timing reference)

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
Shot 04 — (0–6 s) LS, high, fix. Water channels running between terraces; the channel under No. 7 dry. camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, wide shot, 9.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 05 — 5 s (Blender frames 577–696, timeline 24–29 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg05.mp4` (camera and timing reference)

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
Shot 05 — (0–5 s) MCU, eye, single, fix. Elia pulls her hood straight and takes the rope ladder. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 06 — 7 s (Blender frames 697–864, timeline 29–36 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg06.mp4` (camera and timing reference)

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
Shot 06 — (0–7 s) LS, low, back, tilt_up. She climbs the tower's outside; the ladder sways. camera 0.4 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, lower of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, lower of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 0.4 m high, low angle looking up, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, lower of frame, wide shot, 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, lower of frame, wide shot, 9.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 07 — 5 s (Blender frames 865–984, timeline 36–41 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg07.mp4` (camera and timing reference)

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
Shot 07 — (0–5 s) CU, high, fix. Her hands on the rope, knuckles white, embroidery cuff dirty. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Only that body part of エリア・ヴェスペラ (Elia Vespera) is in frame - no face, no full body.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 08 — 6 s (Blender frames 985–1128, timeline 41–47 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg08.mp4` (camera and timing reference)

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
Shot 08 — (0–6 s) MS, eye, single, fix. Fio straddling the jammed axle, wrench in hand, boots swinging over nothing. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, full shot, 5.4 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 09 — 5 s (Blender frames 1129–1248, timeline 47–52 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg09.mp4` (camera and timing reference)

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
Shot 09 — (0–5 s) CU, eye, single, fix. Grease on her cheek; she wipes it with her wrist, making it worse. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 10 — 6 s (Blender frames 1249–1392, timeline 52–58 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg10.mp4` (camera and timing reference)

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
Shot 10 — (0–6 s) MCU, eye, single, fix. Elia's head comes over the platform edge behind Fio. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 11 — 10 s (Blender frames 1393–1632, timeline 58–68 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg11.mp4` (camera and timing reference)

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
Shot 11 — (0–5 s) MS, eye, single. Fio points the wrench at Elia and nearly loses her balance. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left.
    フィオ (Fio) (shouting over wind): 「うわっ、魔女!? 危ない、降りて!」
Shot 12 — (5–10 s) MCU, eye, single. Elia steps onto the platform, steady. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (level, not unkind): 「危ないのは、そっち」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 12 — 6 s (Blender frames 1633–1776, timeline 68–74 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg12.mp4` (camera and timing reference)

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
Shot 13 — (0–6 s) LS, high, fix. The beam bracket, half out of its bolts, holding a fifteen-metre drop. camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 9.6 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 8.7 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, wide shot, 9.6 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 13 — 5 s (Blender frames 1777–1896, timeline 74–79 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg13.mp4` (camera and timing reference)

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
Shot 14 — (0–5 s) CU, eye, fix. A bolt’s shadow moving in its hole as the beam settles. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 14 — 6 s (Blender frames 1897–2040, timeline 79–85 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg14.mp4` (camera and timing reference)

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
Shot 15 — (0–6 s) MCU, eye, single. Fio slams the wrench against the axle housing. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left.
    フィオ (Fio) (fast, cracking): 「止まったら、街の水が全部止まるんだ!」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 15 — 10 s (Blender frames 2041–2280, timeline 85–95 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg15.mp4` (camera and timing reference)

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
Shot 16 — (0–5 s) CU, eye, single. She does not look at Elia while she says it. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left.
    フィオ (Fio) (furious, at the machine): 「父さんは病院で、私しかいない!」
Shot 17 — (5–10 s) MCU, eye, single, fix. Elia crouches to Fio's eye level; her hand hovers, then drops. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 16 — 7 s (Blender frames 2281–2448, timeline 95–102 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg16.mp4` (camera and timing reference)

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
Shot 18 — (0–7 s) CU, eye, fix. The axle housing; a thin trapped whistling comes out of the seam. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 17 — 10 s (Blender frames 2449–2688, timeline 102–112 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg17.mp4` (camera and timing reference)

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
Shot 19 — (0–5 s) MCU, eye, single. Elia puts her ear close to the metal. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (quiet, certain): 「風の精が、軸に絡んでる」
Shot 20 — (5–10 s) MCU, eye, single. Fio kicks the housing, gently, like a tired horse. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left.
    フィオ (Fio) (flat, tired): 「精? 錆びた歯車にしか見えない」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 18 — 5 s (Blender frames 2689–2808, timeline 112–117 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg18.mp4` (camera and timing reference)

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
Shot 21 — (0–5 s) CU, eye, single. Elia looks at the seam, not at Fio. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (soft, almost to herself): 「見えなくても、いる」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 19 — 6 s (Blender frames 2809–2952, timeline 117–123 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg19.mp4` (camera and timing reference)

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
Shot 22 — (0–6 s) MS, eye, two, fix. Both of them crouched at the axle, Fio's wrench between them. camera 1.4 m high, eye level, 5.4 m from what it looks at, 32 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.8 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 5.8 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.8 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 5.8 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 32 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, full shot, 5.8 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): left third, middle of frame, full shot, 5.8 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 20 — 5 s (Blender frames 2953–3072, timeline 123–128 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg20.mp4` (camera and timing reference)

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
Shot 23 — (0–5 s) MCU, eye, single. Elia holds out her hand for the wrench. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (steady): 「手を離して。私がやる」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 21 — 8 s (Blender frames 3073–3264, timeline 128–136 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s03/blocking_chunk_tabi_e01_s03_seg21.mp4` (camera and timing reference)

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
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 24 — (0–8 s) CU, eye, single, fix. Fio looks at the hand, then at the city below, then gives the wrench. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
