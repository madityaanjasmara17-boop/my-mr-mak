# Google Vids prompts — S05B (風車の下で (Under the windmill), barn)

11 segments, 87.0 s, 24 fps. Set Model video **Omni**, Resolusi **1080p**, Rasio aspek **Lanskap**. Vids' Edit tab only edits a 10-second segment of the uploaded clip, so every segment here is 10 s or shorter and the whole clip is marked. Every line of Japanese dialogue is spoken inside the clip: the Vids sound is the final sound (no MiniMax voice, no swap at this stage).

Attach the blocking clip, the environment master and the character sheet in the **Edit** tab, then write the prompt below. Vids inserts the sheet as a chip: call it `@Gambar1`. Two takes per segment; keep the better one and check it against the blocking before the next segment.

## Segment 01 — 10 s (Blender frames 1–240, timeline 0–10 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg01.mp4` (camera and timing reference)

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
Shot 01 — (0–10 s) ELS, eye, fix. The hay barn under No. 7, one lantern, the mill's new turning noise coming through the ceiling. camera 2.7 m high, high angle looking down, 4.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 4.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 4.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, high angle looking down, 4.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 02 — 6 s (Blender frames 241–384, timeline 10–16 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg02.mp4` (camera and timing reference)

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
Shot 02 — (0–6 s) MS, eye, two, fix. Fio kicks a hay bale flat and drops a blanket on it. camera 1.4 m high, eye level, 3.8 m from what it looks at, 35 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 3.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, MS (medium shot), 3.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 3.9 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 3.8 m from what it looks at, 35 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): right third, middle of frame, full shot, 3.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, full shot, 3.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 03 — 10 s (Blender frames 385–624, timeline 16–26 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg03.mp4` (camera and timing reference)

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
Shot 03 — (0–5 s) MCU, eye, single. Fio thumps the flattened hay. camera 1.4 m high, eye level, 3.9 m from what it looks at, 61 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 3.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 3.9 m from camera, in profile, facing screen right.
    フィオ (Fio) (gruff, not looking at her): 「泊まれよ。床なら、ある」
Shot 04 — (5–10 s) MCU, eye, single. Elia sits on the hay and pushes her hood back. camera 1.4 m high, eye level, 3.7 m from what it looks at, 58 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (small, tired): 「……ありがとう」
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 1.4 m high, eye level, 3.7 m from what it looks at, 58 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 04 — 6 s (Blender frames 625–768, timeline 26–32 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg04.mp4` (camera and timing reference)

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
Shot 05 — (0–6 s) CU, eye, single, fix. Fio frozen on the ladder with one hand on the hatch, her shoulders up. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 05 — 6 s (Blender frames 769–912, timeline 32–38 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg05.mp4` (camera and timing reference)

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
Shot 06 — (0–6 s) MCU, eye, single. Fio is halfway up the ladder, not turning round. camera 1.4 m high, eye level, 3.9 m from what it looks at, 61 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 3.9 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, MCU (medium close-up), 3.9 m from camera, in profile, facing screen right.
    フィオ (Fio) (quick, embarrassed): 「名前、忘れないでよ」
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 3.9 m from what it looks at, 61 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): centre, middle of frame, full shot, 3.9 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 06 — 10 s (Blender frames 913–1152, timeline 38–48 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg06.mp4` (camera and timing reference)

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
Shot 07 — (0–5 s) MCU, eye, single. Elia looks up at her. camera 1.4 m high, eye level, 3.7 m from what it looks at, 58 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MCU (medium close-up), 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
    エリア・ヴェスペラ (Elia Vespera) (clear, formal): 「忘れない」
Shot 08 — (5–10 s) LS, eye, fix. Fio climbs the ladder and the hatch closes; the lantern swings. camera 2.7 m high, high angle looking down, 4.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 4.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, LS (long shot), 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, LS (long shot), 4.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 2.7 m high, high angle looking down, 4.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 07 — 6 s (Blender frames 1153–1296, timeline 48–54 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 6 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_notebook.webp` (the notebook)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg07.mp4` (camera and timing reference)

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
Shot 09 — (0–6 s) MS, eye, single, fix. Elia takes a small notebook from her pack and opens it on her knee. camera 1.4 m high, eye level, 3.7 m from what it looks at, 34.5 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 4.1 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, MS (medium shot), 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, MS (medium shot), 4.1 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 6 s: camera 1.4 m high, eye level, 3.7 m from what it looks at, 34.5 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 3.7 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): left third, middle of frame, full shot, 4.1 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 08 — 10 s (Blender frames 1297–1536, timeline 54–64 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 10 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/flow04_prop_hourglass.webp` (the eight-sided glass hourglass)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg08.mp4` (camera and timing reference)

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
Shot 10 — (0–5 s) CU, high, fix. Her pencil writes: ZEPHYRIA — 金 1 (Zephyria — gold 1). camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Only that body part of エリア・ヴェスペラ (Elia Vespera) is in frame - no face, no full body.
Shot 11 — (5–10 s) ECU, eye, fix. The hourglass on the hay, the gold grain burning low like a coal. camera 0.3 m high, eye level, 1.1 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 10 s: camera 0.3 m high, eye level, 1.1 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 09 — 8 s (Blender frames 1537–1728, timeline 64–72 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_notebook.webp` (the notebook)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg09.mp4` (camera and timing reference)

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
Shot 12 — (0–8 s) CU, eye, single, fix. Elia looks from the glass to the notebook and back. camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, CU (close-up), 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 1.4 m high, eye level, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, medium shot, 2.9 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 10 — 8 s (Blender frames 1729–1920, timeline 72–80 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 8 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_notebook.webp` (the notebook)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg10.mp4` (camera and timing reference)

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
Shot 13 — (0–8 s) ELS, high, fix. The lantern dims; Elia asleep sitting against the hay, notebook open on her chest. camera 2.7 m high, high angle looking down, 4.1 m from what it looks at, 18 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 4.2 m from camera, in profile, facing screen right. End: BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, ELS (extreme long shot), 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, ELS (extreme long shot), 4.2 m from camera, in profile, facing screen right.
```

**[End-Frame Hook]**
```
Final frame at 8 s: camera 2.7 m high, high angle looking down, 4.1 m from what it looks at, 18 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): centre, middle of frame, full shot, 4.1 m from camera, in profile, facing screen left; WHITE = フィオ (Fio): centre, middle of frame, full shot, 4.2 m from camera, in profile, facing screen right. The last second settles and holds this exact composition, so the next segment starts from this frame.
```

---

## Segment 11 — 7 s (Blender frames 1921–2088, timeline 80–87 s)

**[Vids Settings]** Model video **Omni** · Resolusi **1080p** · Rasio aspek **Lanskap** · **Edit** tab: upload the clip, then mark the whole 7 s as the 10-second segment · keep the clip's own sound

**[Input Assets]**
- Start frame: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/env_barn.webp` (environment master; this segment opens on a new shot, so no chain frame)
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_elias_mc.jpg` (BLACK = エリア・ヴェスペラ (Elia Vespera))
- Character sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/char_fio.webp` (WHITE = フィオ (Fio))
- Prop sheet: `workspace/2026-11-15_hoshi-yomi-no-tabiji-anime-series/visuals/prop_notebook.webp` (the notebook)
- Blocking video: `mr_mak/temp_disposable/tabi_e01_s05b/blocking_chunk_tabi_e01_s05b_seg11.mp4` (camera and timing reference)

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
Shot 14 — (0–7 s) CU, high, fix. The open notebook rising and falling with her breath, the pencil still in the gutter. camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. Start: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. End: BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame.
```

**[End-Frame Hook]**
```
Final frame at 7 s: camera 2.7 m high, high angle looking down, 2.9 m from what it looks at, 85 mm lens. BLACK = エリア・ヴェスペラ (Elia Vespera): out of frame; WHITE = フィオ (Fio): out of frame. The last second settles and holds this exact composition, so the next segment starts from this frame.
```
