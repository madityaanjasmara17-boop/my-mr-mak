# Google Vids prompts — S05 (金の粒 (The gold grain), valley)

19 segments, 129.0 s, 24 fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it `@Gambar1`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

## Segment 01 — 7 s (Blender frames 1–168, timeline 0–7 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg01.mp4` (camera and timing reference)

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
Shot 01 — (0–7 s) LS, eye, fix. The mill street at dusk, water in every channel, sails turning gold. camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 8.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, wide shot, 8.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 02 — 6 s (Blender frames 169–312, timeline 7–13 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg02.mp4` (camera and timing reference)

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
Shot 02 — (0–6 s) MS, eye, two, follow. Fio leads Elia along the terrace, talking with both hands. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 5.7 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, full shot, 5.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 5.4 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 03 — 10 s (Blender frames 313–552, timeline 13–23 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg03.mp4` (camera and timing reference)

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
Shot 03 — (0–5 s) MCU, eye, single. Fio mimes the spell badly, arms wide. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
    フィオ (Fio) (bright, proud): 「父さんが戻ったら、全部話す。魔女が来たって」
Shot 04 — (5–10 s) MCU, eye, single, fix. Elia's smile does not reach her eyes. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 04 — 6 s (Blender frames 553–696, timeline 23–29 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg04.mp4` (camera and timing reference)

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
Shot 05 — (0–6 s) CU, eye, fix. The hourglass at her belt: the bottom of the sand has begun to shine. camera 1 m high, eye level, 1.8 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1 m high, eye level, 1.8 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 05 — 5 s (Blender frames 697–816, timeline 29–34 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg05.mp4` (camera and timing reference)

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
Shot 06 — (0–5 s) MCU, eye, single, fix. Elia stops mid-step; Fio keeps talking, two paces on. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 06 — 7 s (Blender frames 817–984, timeline 34–41 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg06.mp4` (camera and timing reference)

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
Shot 07 — (0–7 s) ECU, high, dolly_in. Inside the glass: one grain glowing gold like a coal among silver. camera 1.8 m high, high angle looking down, 1.1 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 1.8 m high, high angle looking down, 1.1 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 07 — 6 s (Blender frames 985–1128, timeline 41–47 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg07.mp4` (camera and timing reference)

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
Shot 08 — (0–6 s) CU, eye, single, fix. Elia's face, lit from below by the gold, and not happy. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 08 — 10 s (Blender frames 1129–1368, timeline 47–57 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg08.mp4` (camera and timing reference)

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
Shot 09 — (0–5 s) MCU, eye, single. Fio comes back a step, bread in one hand. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
    フィオ (Fio) (noticing, concerned): 「どうした? 手、止まってる」
Shot 10 — (5–10 s) MCU, eye, single. Elia covers the glass with her palm. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (quiet, wrong): 「ううん。……金になった」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 09 — 6 s (Blender frames 1369–1512, timeline 57–63 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg09.mp4` (camera and timing reference)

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
Shot 11 — (0–6 s) MS, eye, single. Fio looks at the covered lantern, then at Elia's face. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, MS (medium shot), 5.4 m from camera, in profile, facing screen right.
    フィオ (Fio) (honestly puzzled): 「金? いいことじゃないの」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, full shot, 5.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 5.4 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 10 — 6 s (Blender frames 1513–1656, timeline 63–69 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg10.mp4` (camera and timing reference)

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
Shot 12 — (0–6 s) CU, eye, single, fix. Elia looks at her; her mouth opens; nothing comes. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 11 — 7 s (Blender frames 1657–1824, timeline 69–76 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg11.mp4` (camera and timing reference)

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
Shot 13 — (0–7 s) LS, eye, fix. The street behind them: people carrying flour sacks, children running, the mills turning. camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 8.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, eye level, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 8.3 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, wide shot, 8.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 12 — 10 s (Blender frames 1825–2064, timeline 76–86 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg12.mp4` (camera and timing reference)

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
Shot 14 — (0–5 s) CU, high, fix. Fio pushes a warm flatbread into Elia's free hand. camera 1.9 m high, high angle looking down, 1.8 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
Shot 15 — (5–10 s) MCU, eye, single. Fio pushes it again when Elia hesitates. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
    フィオ (Fio) (gruff, kind): 「食べなよ。あんた、顔が白い」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 13 — 6 s (Blender frames 2065–2208, timeline 86–92 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg13.mp4` (camera and timing reference)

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
Shot 16 — (0–6 s) MS, eye, two, fix. They stand at the channel rail, Fio eating, Elia holding bread and not eating. camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.5 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 5.5 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 5.5 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 5.5 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 5.4 m from what it looks at, 50 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, full shot, 5.5 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, full shot, 5.5 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 14 — 5 s (Blender frames 2209–2328, timeline 92–97 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg14.mp4` (camera and timing reference)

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
Shot 17 — (0–5 s) CU, eye, single, fix. Elia's thumb finds the gold through the glass; she presses it, once. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 15 — 8 s (Blender frames 2329–2520, timeline 97–105 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg15.mp4` (camera and timing reference)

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
Shot 18 — (0–8 s) ELS, high, fix. The whole valley, sails turning red in the last light, one gold glint on a terrace. camera 2.7 m high, eye level, 13.8 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 2.7 m high, eye level, 13.8 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, wide shot, 13.4 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 16 — 7 s (Blender frames 2521–2688, timeline 105–112 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg16.mp4` (camera and timing reference)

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
Shot 19 — (0–7 s) LS, eye, back, fix. Elia walks out of the mill street alone, hourglass in her hand. camera 1.4 m high, eye level, 8.6 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.6 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 8.8 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 8.6 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, LS (long shot), 8.8 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 1.4 m high, eye level, 8.6 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 8.6 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, wide shot, 8.8 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 17 — 6 s (Blender frames 2689–2832, timeline 112–118 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg17.mp4` (camera and timing reference)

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
Shot 20 — (0–6 s) ECU, high, fix. The gold grain at the bottom of the glass, the silver sand waiting above it. camera 1.8 m high, high angle looking down, 1.1 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.8 m high, high angle looking down, 1.1 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 18 — 10 s (Blender frames 2833–3072, timeline 118–128 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg18.mp4` (camera and timing reference)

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
10-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 21 — (0–11 s) ELS, high, fix. The ridge road in blue dusk, dust, one figure walking south-east. camera 2.7 m high, eye level, 13.8 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, eye level, 13.8 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, wide shot, 13.4 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 19 — 1 s (Blender frames 3073–3096, timeline 128–129 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 1 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_valley.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05/blocking_chunk_tabi_e01_s05_seg19.mp4` (camera and timing reference)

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
1-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 21 — (-10–1 s) ELS, high, fix. The ridge road in blue dusk, dust, one figure walking south-east. camera 2.7 m high, eye level, 13.8 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 13.4 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 1 s: camera 2.7 m high, eye level, 13.8 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, wide shot, 13.4 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, wide shot, 13.4 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
