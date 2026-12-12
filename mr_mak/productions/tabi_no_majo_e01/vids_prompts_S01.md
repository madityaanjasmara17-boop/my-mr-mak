# Google Vids prompts — S01 (この砂時計は、何に見える (What does this hourglass look like?), library)

40 segments, 268.0 s, 24 fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it `@Gambar1`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

## Segment 01 — 8 s (Blender frames 1–192, timeline 0–8 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg01.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 01 — (0–8 s) ELS, eye, fix. Dawn light through the stained-glass dome; dust turning slowly in the beams; the round library asleep. camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 02 — 7 s (Blender frames 193–360, timeline 8–15 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg02.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 02 — (0–7 s) LS, high, crane_down. From the dome down to the marble table: two women standing, one at the window, one at the table. camera 4.1 m high, high angle looking down, 5.1 m from what it looks at, 20.5 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.5 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.8 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 03 — 6 s (Blender frames 361–504, timeline 15–21 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg03.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 03 — (0–6 s) MS, eye, back, fix. Livia at the arched window, hands folded behind her white-and-gold robe; the morning makes her a silhouette. camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 04 — 10 s (Blender frames 505–744, timeline 21–31 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg04.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 04 — (0–5 s) MCU, eye, single, fix. Elia at the marble table, hood pushed back on her shoulders, beside the silver graduation scroll; she is trying not to look pleased. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
Shot 05 — (5–10 s) ECU, high, fix. The eight-sided glass hourglass on brass feet, alone inside the protective circle, half full of silver sand. camera 2.7 m high, high angle looking down, 1.5 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, high angle looking down, 1.5 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 05 — 9 s (Blender frames 745–960, timeline 31–40 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 9 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg05.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
9-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 06 — (0–5 s) MCU, eye, single. Livia speaks without turning from the window. camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (calm, testing): 「この砂時計は、何に見える?」
Shot 07 — (5–9 s) CU, eye, single, fix. Elia's eyes come up from the glass. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 9 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 06 — 5 s (Blender frames 961–1080, timeline 40–45 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg06.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 08 — (0–5 s) MCU, eye, single. Elia answers the way a student answers. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (careful, polite): 「古い魔道具、です」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 07 — 6 s (Blender frames 1081–1224, timeline 45–51 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg07.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 09 — (0–6 s) CU, eye, single. She touches the air above the lantern without touching it. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (quieter, honest): 「でも、星の鼓動みたいに、温かい」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 08 — 8 s (Blender frames 1225–1416, timeline 51–59 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg08.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 10 — (0–8 s) MS, eye, single, fix. Livia's reflection in the window glass; she does not move. camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 09 — 10 s (Blender frames 1417–1656, timeline 59–69 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg09.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 11 — (0–6 s) MCU, eye, single. Livia turns her head a few degrees. camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (flat, final): 「お前の手がしたことだけを、覚える」
Shot 12 — (6–10 s) CU, eye, single, fix. Elia's fingers tighten on the edge of the table. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 10 — 6 s (Blender frames 1657–1800, timeline 69–75 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg10.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 13 — (0–6 s) MCU, eye, single. Livia folds one hand over the other behind her back. camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (flat, final): 「何を思ったかは、覚えない」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 11 — 5 s (Blender frames 1801–1920, timeline 75–80 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg11.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 14 — (0–5 s) CU, eye, single. Elia asks it to the back of Livia's head. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (quiet, dry throat): 「……私が、間違えたら?」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 12 — 6 s (Blender frames 1921–2064, timeline 80–86 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg12.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 15 — (0–6 s) MS, eye, single. Livia's hand closes on nothing. camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (no comfort in it): 「砂は黒くなる。金には戻らない」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 13 — 5 s (Blender frames 2065–2184, timeline 86–91 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg13.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 16 — (0–5 s) CU, eye, single, fix. The star glint in Elia's eyes goes still. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 14 — 8 s (Blender frames 2185–2376, timeline 91–99 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg14.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 17 — (0–8 s) LS, low, tilt_up. The bell rope in the stairwell; above it, the dome brightening. camera 0.4 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 0.4 m high, low angle looking up, 5.1 m from what it looks at, 20.5 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 15 — 10 s (Blender frames 2377–2616, timeline 99–109 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg15.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 18 — (0–5 s) CU, eye, fix. A little dust jumps off the edge of a shelf with the bell. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
Shot 19 — (5–10 s) MCU, eye, single. Elia holds her ground. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (careful, and a little cruel): 「先生は、間違えたことが?」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 16 — 10 s (Blender frames 2617–2856, timeline 109–119 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg16.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 20 — (0–11 s) MS, eye, single, fix. Livia at the window, absolutely still. camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 17 — 1 s (Blender frames 2857–2880, timeline 119–120 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 1 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg17.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
1-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 20 — (-10–1 s) MS, eye, single, fix. Livia at the window, absolutely still. camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MS (medium shot), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 1 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 31 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 18 — 6 s (Blender frames 2881–3024, timeline 120–126 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg18.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 21 — (0–6 s) CU, eye, single. Livia's eyes lower for the first time. camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (very quiet): 「三つ、黒い粒が残っている」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 19 — 5 s (Blender frames 3025–3144, timeline 126–131 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg19.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 22 — (0–5 s) MCU, eye, single, fix. Elia's mouth opens and closes. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 20 — 6 s (Blender frames 3145–3288, timeline 131–137 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg20.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 23 — (0–6 s) CU, eye, single. Livia's reflection looks back at Elia from the window. camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (even, terrible): 「街の名前を、今も言える」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 21 — 10 s (Blender frames 3289–3528, timeline 137–147 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg21.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 24 — (0–5 s) MS, eye, single. Elia steps forward into the light patch. camera 1.4 m high, eye level, 4.5 m from what it looks at, 41 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 4.5 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 4.5 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (firm, young): 「じゃあ、私は聞きます」
Shot 25 — (5–10 s) MCU, eye, single. Livia turns from the window. camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (dry, not unkind): 「聞いても、答えは変わる」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 22 — 5 s (Blender frames 3529–3648, timeline 147–152 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg22.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 26 — (0–5 s) CU, eye, single. Elia meets her eyes. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (quiet, stubborn): 「それでも、聞きます」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 23 — 7 s (Blender frames 3649–3816, timeline 152–159 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg23.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 27 — (0–7 s) LS, eye, two, fix. Livia at the window, Elia at the table, the hourglass in the middle of the frame. camera 1.5 m high, eye level, 4.7 m from what it looks at, 26 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 5.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.4 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 5.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.4 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 1.5 m high, eye level, 4.7 m from what it looks at, 26 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, full shot, 5.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.4 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 24 — 5 s (Blender frames 3817–3936, timeline 159–164 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg24.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 28 — (0–5 s) MCU, eye, single, fix. Livia looks at her for a long moment. camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, MCU (medium close-up), 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.5 m high, eye level, 3.3 m from what it looks at, 52 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, full shot, 3.4 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 25 — 6 s (Blender frames 3937–4080, timeline 164–170 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg25.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 29 — (0–6 s) CU, eye, single. Livia's chin lifts toward the door. camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
    リヴィア (Livia) (warm for one second, then gone): 「行け、エリア。千の街へ」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 26 — 6 s (Blender frames 4081–4224, timeline 170–176 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg26.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 30 — (0–6 s) MS, eye, single, fix. Elia bows, hood pushed back, hourglass hanging from her hand. camera 1.4 m high, eye level, 4.5 m from what it looks at, 41 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 4.5 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 4.5 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.5 m from what it looks at, 41 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.5 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 27 — 6 s (Blender frames 4225–4368, timeline 176–182 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg27.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 31 — (0–6 s) MCU, eye, single, fix. Elia stays bowed a beat too long. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 28 — 8 s (Blender frames 4369–4560, timeline 182–190 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg28.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 32 — (0–8 s) LS, low, fix. The stained glass flares as the sun clears the ridge; the room fills with colour. camera 0.4 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 0.4 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 29 — 6 s (Blender frames 4561–4704, timeline 190–196 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg29.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 33 — (0–6 s) CU, eye, single, fix. Livia's gold eyes, tired; she looks at the empty window. camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.5 m high, eye level, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 30 — 5 s (Blender frames 4705–4824, timeline 196–201 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg30.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 34 — (0–5 s) MCU, eye, single. Elia smiles; her eyes are wet. camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 4.2 m from camera, in profile, facing screen right.
    エリア・ヴェスペラ (Elia Vespera) (bright, too bright): 「行ってきます、先生」
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 1.4 m high, eye level, 4.2 m from what it looks at, 65 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 31 — 7 s (Blender frames 4825–4992, timeline 201–208 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg31.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
7-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 35 — (0–7 s) ELS, high, fix. The tower from outside, one window lit, green plains to the horizon. camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 32 — 10 s (Blender frames 4993–5232, timeline 208–218 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg32.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 2 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 36 — (0–6 s) LS, eye, track_r. Elia walks the long corridor past the shelves, small in it. camera 2.7 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 5 m from camera, in profile, facing screen right.
Shot 37 — (6–10 s) CU, high, fix. Her boots on marble, the embroidered hem swinging. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Only that body part of エリア・ヴェスペラ (Elia Vespera) is in frame - no face, no full body.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 33 — 6 s (Blender frames 5233–5376, timeline 218–224 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg33.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 38 — (0–6 s) MS, eye, single, fix. Elia stops at the tall door, hand raised. camera 1.4 m high, eye level, 4.5 m from what it looks at, 41 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 4.5 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 4.5 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 4.5 m from what it looks at, 41 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.5 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 34 — 5 s (Blender frames 5377–5496, timeline 224–229 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 5 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg34.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
5-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 39 — (0–5 s) CU, eye, fix. Her hand closes on the iron ring; the ring is cold. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Only that body part of エリア・ヴェスペラ (Elia Vespera) is in frame - no face, no full body.
```

**[End-Frame Hook]**
```
Final frame at 5 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 35 — 6 s (Blender frames 5497–5640, timeline 229–235 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg35.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 40 — (0–6 s) CU, low, fix. The hourglass at her belt, silver sand chiming as she moves. camera 0.5 m high, eye level, 1.7 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 0.5 m high, eye level, 1.7 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 36 — 8 s (Blender frames 5641–5832, timeline 235–243 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg36.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
8-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 41 — (0–8 s) ELS, eye, fix. The corridor in perspective; Elia tiny at the far end. camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 37 — 6 s (Blender frames 5833–5976, timeline 243–249 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg37.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 42 — (0–6 s) LS, eye, fix. The door swings shut behind her, slow, without a hand. camera 2.7 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, LS (long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, LS (long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 20.5 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 38 — 10 s (Blender frames 5977–6216, timeline 249–259 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg38.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
10-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 43 — (0–13 s) ELS, high, fix. The empty library; dust settles; the chair is still pushed back. camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 39 — 3 s (Blender frames 6217–6288, timeline 259–262 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 3 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg39.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
3-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 43 — (-10–3 s) ELS, high, fix. The empty library; dust settles; the chair is still pushed back. camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. Start: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right. End: WHITE = リヴィア (Livia): right third, middle of frame, ELS (extreme long shot), 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, ELS (extreme long shot), 5.3 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 3 s: camera 2.7 m high, eye level, 5.1 m from what it looks at, 18 mm lens. WHITE = リヴィア (Livia): right third, middle of frame, wide shot, 6.1 m from camera, in profile, facing screen right; BLACK = エリア・ヴェスペラ (Elia Vespera): left third, middle of frame, full shot, 5.3 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 40 — 6 s (Blender frames 6289–6432, timeline 262–268 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow01_env_aethelgard_library.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp` (WHITE = リヴィア (Livia))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s01/blocking_chunk_tabi_e01_s01_seg40.mp4` (camera and timing reference)

**[Master Environment Lock]**
```
Approved reference masters in workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/ : char_elias_mc.jpg (Elia — the user's own design, used as-is), char_livia.webp (Livia), char_fio.webp (Fio), char_toto.webp (Toto), char_olga.webp (Olga), char_albert.webp (Albert), char_mina.webp (Mina), char_selena.webp (Selena), char_noa.webp (Noa), char_karl.webp (Karl), char_crowd.webp (townsfolk), flow04_prop_hourglass.webp (the hourglass, with gold and black grains). Each segment's environment master is named in its own [Input Assets] line. Look: 2D Japanese anime, cel shading, clean line art, hand-painted backgrounds, muted palette with one warm accent.
```

**[Character Mapping]**
- WHITE block = リヴィア (Livia) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_livia.webp`: Archmage of Aethelgard, a woman in a white-and-gold robe, long ash-blonde hair, a gold-tipped staff in one hand. Never show the block itself.
- BLACK block = エリア・ヴェスペラ (Elia Vespera) → looks exactly like `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg`: 17-year-old witch, 1.58 m, long straight silver-white hair to the waist with one loose strand standing up, red eyes, a red-and-black ribbon tied on the left side of her head, long black hooded coat with red lining and fine gold trim on the sleeves and hem, a small gold hourglass emblem hanging at her chest, white ribbed turtleneck with a black ribbon bow, red pleated skirt with a thin white trim, bare legs, black-and-red ankle boots with small black wing ornaments, starwood staff. Never show the block itself.

**[Costume Lock]**
```
Costume lock: Elia wears exactly what char_elias_mc.jpg shows - long straight silver-white hair to the waist, red eyes, a red-and-black ribbon tied on the left of her head, long black hooded coat with red lining and gold trim, white ribbed turtleneck with a black ribbon bow, red pleated skirt with white trim, black-and-red ankle boots with small wings. She has NO hat: never a pointed hat, never a wide-brimmed hat, never a witch hat, nothing on her head but the ribbon. The hood belongs to the coat and stays down unless the shot says it is up. Livia wears the white-and-gold robe and carries the gold-tipped staff. The hourglass is the eight-sided glass lantern on brass feet from flow04_prop_hourglass.
```

**[Camera & Action Prompt]**
```
6-second clip, 1 shot(s), hard cuts exactly at these times, following the blocking video cut for cut:
Costume exactly as the sheets: Elia in the black hooded coat, white turtleneck, red pleated skirt and winged boots, no hat on her head; Livia in the white-and-gold robe with her staff.
Shot 44 — (0–6 s) CU, high, fix. The silver scroll alone on the marble, its ribbon lifting in the draught. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. End: WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. WHITE = リヴィア (Livia): out of frame; BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
