import { mkdir, writeFile } from 'node:fs/promises';

const opDir = 'mr_mak/productions/tabi_no_majo_op';
const edDir = 'mr_mak/productions/tabi_no_majo_ed';

await mkdir(opDir, { recursive: true });
await mkdir(edDir, { recursive: true });

// OP Konte: exactly 90 seconds, 22 cuts
const opCuts = [
  { id: 'C001', seconds: 4, beat: 'jo', size: 'ELS', angle: 'low', subject: 'room', move: 'tilt_down', devices: ['pillow_shot'], purpose: 'establish dawn sky and rising sun over the continent', action: 'Sunrise light breaks over golden cloud banks', sfx: 'acoustic guitar intro' },
  { id: 'C002', seconds: 4, beat: 'jo', size: 'FS', angle: 'eye', view: 'back', subject: 'hero', move: 'fix', devices: ['wind', 'ma'], purpose: 'Elia looking out from the cliff edge', action: 'Elia stands at the cliff edge, her cape and ribbons billowing in the dawn wind', sfx: 'morning wind' },
  { id: 'C003', seconds: 4, beat: 'jo', size: 'CU', angle: 'eye', view: 'profile', subject: 'hero', move: 'fix', devices: ['eye_shine'], purpose: 'close up of Elia confident, curious gaze', action: 'Elia smiles softly, her violet eyes reflecting the golden horizon', sfx: 'flute melody joins' },
  { id: 'C004', seconds: 4, beat: 'jo', size: 'MCU', angle: 'low', view: 'front', subject: 'hero', move: 'tu', devices: ['insert'], purpose: 'detail of the stardust hourglass on her hip', action: 'Camera pushes in on the stardust hourglass glowing with swirling golden light', sfx: 'magical chime' },
  { id: 'C005', seconds: 5, beat: 'ha', size: 'FS', angle: 'low', view: 'front', subject: 'hero', move: 'dolly_in', devices: ['text_card'], purpose: 'title card drops as the main rhythm kicks in', action: 'Elia raises her wand and casts a shining constellation arc across the screen revealing the title', sfx: 'full drums and bass hit' },
  { id: 'C006', seconds: 4, beat: 'ha', size: 'LS', angle: 'bird', subject: 'room', move: 'pan_r', devices: [], purpose: 'vivid panoramic view of Windmill City Zephyria', action: 'Dozens of white windmills spin under brilliant blue sky as birds take flight', sfx: 'energetic violin run' },
  { id: 'C007', seconds: 4, beat: 'ha', size: 'MS', angle: 'eye', view: 'front', subject: 'hero', move: 'fix', devices: [], purpose: 'Fio waving energetically from a high gear beam', action: 'Elia flies past, waving to the mechanic girl Fio who cheers holding a wrench', sfx: 'rhythm driving forward' },
  { id: 'C008', seconds: 4, beat: 'ha', size: 'MLS', angle: 'low', subject: 'room', move: 'track_r', devices: [], purpose: 'water canals of Caelum with illuminated paper lanterns', action: 'Water spray rises as boats glide beneath decorated bridges under dusk sky', sfx: 'flowing water sweep' },
  { id: 'C009', seconds: 4, beat: 'ha', size: 'MCU', angle: 'eye', view: 'front', subject: 'hero', move: 'fix', devices: ['reflection'], purpose: 'Elia smiling at children along the canal', action: 'Elia creates tiny floating starlight bubbles that children chase on the pier', sfx: 'chime glissando' },
  { id: 'C010', seconds: 5, beat: 'ha', size: 'FS', angle: 'low', subject: 'room', move: 'crane_up', devices: [], purpose: 'towering brass gears of Chronos clock tower', action: 'Camera cranes up the towering clock face as the giant brass pendulum swings majestically', sfx: 'rhythmic clock beat' },
  { id: 'C011', seconds: 4, beat: 'ha', size: 'CU', angle: 'eye', view: 'ots', subject: 'hero', move: 'fix', devices: [], purpose: 'meeting craftsman Albert in the workshop', action: 'Albert looks up from his watch workbench with a warm nod of gratitude', sfx: 'warm accordion phrase' },
  { id: 'C012', seconds: 4, beat: 'ha', size: 'LS', angle: 'eye', subject: 'room', move: 'pan_l', devices: ['light_rays'], purpose: 'crystal terrace of Lumeria sparkling in morning sun', action: 'Hundreds of glass wind chimes shimmer as rainbow light refracts across the frame', sfx: 'crystalline chime cascade' },
  { id: 'C013', seconds: 4, beat: 'ha', size: 'MS', angle: 'eye', view: 'profile', subject: 'hero', move: 'fix', devices: [], purpose: 'Selena placing the prism vial on Elia staff', action: 'Blind maiden Selena gently fastens the rainbow prism vial onto the staff tip', sfx: 'strings soaring' },
  { id: 'C014', seconds: 4, beat: 'kyu', size: 'MLS', angle: 'low', view: 'front', subject: 'noa', move: 'fix', devices: ['petals'], purpose: 'introducing painter girl Noa in the purple bellflower meadow', action: 'Noa turns around, holding her wooden paintbrush with a bright joyful smile', sfx: 'chorus crescendo build' },
  { id: 'C015', seconds: 5, beat: 'kyu', size: 'FS', angle: 'eye', view: 'two', subject: 'hero', move: 'follow', devices: ['wind'], purpose: 'Elia and Noa running together through the meadow', action: 'Elia and Noa run laughing through swaying purple flowers as starlight swirls around them', sfx: 'chorus peak swell' },
  { id: 'C016', seconds: 4, beat: 'kyu', size: 'MS', angle: 'low', view: 'front', subject: 'hero', move: 'crane_up', devices: ['lens_flare'], purpose: 'flying above the sea of clouds toward northern peaks', action: 'Elia glides upwards on her staff, trailing stardust across the cloud sea', sfx: 'soaring brass fanfare' },
  { id: 'C017', seconds: 4, beat: 'kyu', size: 'ELS', angle: 'bird', subject: 'room', move: 'dolly_in', devices: [], purpose: 'breathtaking aurora dancing across northern night sky', action: 'Vast emerald and violet aurora ribbons wave majestically over snow-covered castles', sfx: 'ethereal choir harmony' },
  { id: 'C018', seconds: 4, beat: 'kyu', size: 'CU', angle: 'low', view: 'front', subject: 'hero', move: 'fix', devices: ['eye_shine'], purpose: 'Elia looking up at the aurora with boundless wonder', action: 'Elia smiles, catching a falling snowflake on her fingertip', sfx: 'soft bell resolve' },
  { id: 'C019', seconds: 5, beat: 'kyu', size: 'FS', angle: 'eye', view: 'two', subject: 'hero', move: 'fix', devices: ['hold'], purpose: 'Elia and Noa standing together at the mountain pass', action: 'Noa holds up her sketch of their journey as Elia rests her hand on Noa shoulder', sfx: 'gentle acoustic strum' },
  { id: 'C020', seconds: 4, beat: 'kyu', size: 'MLS', angle: 'low', view: 'back', subject: 'hero', move: 'tb', devices: ['ma'], purpose: 'the two walking forward into the snowy highway', action: 'The two small travelers walk side by side down the winding road into the snowy distance', sfx: 'soft footsteps on snow' },
  { id: 'C021', seconds: 3, beat: 'kyu', size: 'MCU', angle: 'eye', view: 'front', subject: 'hero', move: 'fix', devices: ['hold'], purpose: 'Elia turning back with a parting smile', action: 'Elia looks back over her shoulder, smiling warmly at the camera', sfx: 'final piano chord' },
  { id: 'C022', seconds: 3, beat: 'kyu', size: 'ELS', angle: 'low', subject: 'room', move: 'fix', devices: ['hold'], purpose: 'final held frame on the glowing hourglass resting on the stone marker', action: 'The stardust hourglass stands on the milestone, its golden sands flowing peacefully into the fade', sfx: 'subtle wind fade out' }
];

const opData = {
  film: 'tabi_no_majo_op',
  title: '星詠みの旅路 (Tabi no Majo) — OP 星の足跡 (Hoshi no Ashiato)',
  fps: 24,
  resolution: [1920, 1080],
  logline: 'Opening theme for Tabi no Majo: Elia journey through windmills, floating markets, clocktowers, and into the northern snow.',
  theme: 'The wonder and melancholy of an endless journey',
  style_refs: ['Makoto Shinkai: vast sky and light', 'Kyoto Animation: delicate hand and hair acting'],
  look: { style: '2D Japanese anime opening, high-energy cinematic, vivid sky and particle effects' },
  environment_lock: '',
  characters: [
    { id: 'hero', label: 'エリア (Elia)', role: 'main', height: 1.58, description: '17-year-old wandering witch, silver-blue hair, wide witch hat, starry violet eyes', sheet: null, voice: null },
    { id: 'noa', label: 'ノア (Noa)', role: 'second', height: 1.54, description: '16-year-old mute painter girl, black hair, emerald eyes, sketchbook', sheet: null, voice: null }
  ],
  rooms: {
    opening_world: {
      name: 'opening_world',
      label: 'composite fantasy continent vistas from sunrise tower to snow mountain pass',
      shape: 'box',
      size: [24, 24, 12],
      props: [{ name: 'hilltop_marker', shape: 'cylinder', size: [1, 1, 1.5], location: [0, 0, 0.75], important: true }]
    }
  },
  scenes: [
    {
      id: 'S01',
      title: 'Opening Theme: Hoshi no Ashiato',
      room: 'opening_world',
      purpose: 'OP sequence: introduce the wandering witch, her stardust lantern, the cities, and her companion',
      emotion: 'exhilaration and wonder',
      axis: ['hero', 'noa'],
      side: 'left',
      staging: {
        hero: { location: [0, -1], facing: 0 },
        noa: { location: [1.2, 0.5], facing: 0 }
      },
      cuts: opCuts
    }
  ]
};

// ED Konte: exactly 90 seconds, 18 cuts with dynamic rhythm
const edCuts = [
  { id: 'C001', seconds: 6, beat: 'jo', size: 'ELS', angle: 'low', subject: 'room', move: 'tilt_down', devices: ['pillow_shot'], purpose: 'quiet lake reflecting the twilight sky and first evening stars', action: 'Deep purple twilight over calm lake water with ripples catching starlight', sfx: 'distant night bird and water lapping' },
  { id: 'C002', seconds: 4, beat: 'jo', size: 'FS', angle: 'eye', view: 'front', subject: 'hero', move: 'fix', devices: ['ma'], purpose: 'Elia and Noa sitting together by the small campfire', action: 'The campfire crackles gently between them, warming their faces in amber light', sfx: 'crackling fire embers' },
  { id: 'C003', seconds: 4, beat: 'jo', size: 'MCU', angle: 'eye', view: 'profile', subject: 'hero', move: 'fix', devices: ['hold'], purpose: 'Elia sipping warm herbal tea from a wooden mug', action: 'Elia cradles the steaming mug in both hands, taking a slow sip with relaxed shoulders', sfx: 'gentle acoustic guitar and cello' },
  { id: 'C004', seconds: 3, beat: 'jo', size: 'CU', angle: 'low', view: 'front', subject: 'noa', move: 'fix', devices: ['eye_shine'], purpose: 'Noa turning the page of her sketchbook', action: 'Noa dips her wooden brush into water and paints a soft wash of watercolor', sfx: 'soft brush strokes' },
  { id: 'C005', seconds: 4, beat: 'ha', size: 'CU', angle: 'eye', view: 'single', subject: 'hero', move: 'fix', devices: ['insert', 'postcard'], purpose: 'illustration of Fio smiling covered in engine grease', action: 'The page shows a vivid watercolor painting of Fio laughing beside windmill gears', sfx: 'warm piano arpeggio' },
  { id: 'C006', seconds: 5, beat: 'ha', size: 'MCU', angle: 'eye', view: 'single', subject: 'noa', move: 'fix', devices: ['insert'], purpose: 'illustration of the blue lotus boat on Caelum canal', action: 'The page turns to show the boy in Caelum holding his blue water lotus flower', sfx: 'cello phrase' },
  { id: 'C007', seconds: 4, beat: 'ha', size: 'MS', angle: 'eye', view: 'single', subject: 'hero', move: 'fix', devices: ['insert', 'postcard'], purpose: 'illustration of Albert holding his watchmaker tweezers', action: 'Watercolor illustration of grandfather Albert smiling in the warm clock tower', sfx: 'gentle celesta notes' },
  { id: 'C008', seconds: 6, beat: 'ha', size: 'MLS', angle: 'eye', view: 'single', subject: 'noa', move: 'fix', devices: ['insert'], purpose: 'illustration of Selena weaving colored light at her terrace', action: 'Watercolor illustration of Selena holding the singing glass chimes at dawn', sfx: 'soft acoustic strum' },
  { id: 'C009', seconds: 7, beat: 'ha', size: 'MS', angle: 'eye', view: 'front', subject: 'hero', move: 'dolly_in', devices: [], purpose: 'Elia smiling warmly as she looks at the memories', action: 'Elia leans her head against Noa shoulder, looking at all the portraits with gratitude', sfx: 'strings swell gently' },
  { id: 'C010', seconds: 4, beat: 'ha', size: 'FS', angle: 'low', view: 'two', subject: 'hero', move: 'fix', devices: ['hold'], purpose: 'the two girls sharing a quiet moment of companionship', action: 'Noa giggles silently and points to a doodle of Elia sleeping with her witch hat tilted', sfx: 'warm melody phrase' },
  { id: 'C011', seconds: 3, beat: 'kyu', size: 'MCU', angle: 'low', view: 'front', subject: 'hero', move: 'tu', devices: ['insert'], purpose: 'close up of the stardust hourglass glowing beside the fire', action: 'The stardust hourglass pulses with a soft golden-violet heartbeat glow', sfx: 'crystalline chime' },
  { id: 'C012', seconds: 7, beat: 'kyu', size: 'FS', angle: 'low', view: 'front', subject: 'hero', move: 'crane_up', devices: [], purpose: 'rising above the campsite as the starry night expands', action: 'The camera rises above the trees, revealing the vast starlit sky reflected in the lake', sfx: 'full string ensemble resolve' },
  { id: 'C013', seconds: 4, beat: 'kyu', size: 'CU', angle: 'eye', view: 'front', subject: 'hero', move: 'fix', devices: ['eye_shine'], purpose: 'Elia looking up at the sky with peaceful resolve', action: 'Elia whispers a silent thank you to the stars above', sfx: 'vocal breath release' },
  { id: 'C014', seconds: 4, beat: 'kyu', size: 'CU', angle: 'eye', view: 'front', subject: 'noa', move: 'fix', devices: ['hold'], purpose: 'Noa closing her sketchbook and closing her eyes peacefully', action: 'Noa closes the sketchbook with a content smile and snuggles into her wool scarf', sfx: 'piano resolving notes' },
  { id: 'C015', seconds: 6, beat: 'kyu', size: 'FS', angle: 'eye', view: 'two', subject: 'hero', move: 'fix', devices: ['ma'], purpose: 'the fire embers floating upward into the dark blue sky', action: 'A few bright embers drift up toward the Milky Way as the campsite grows quiet', sfx: 'soft breeze and crackling ember' },
  { id: 'C016', seconds: 7, beat: 'kyu', size: 'FS', angle: 'low', view: 'front', subject: 'hero', move: 'tb', devices: ['hold'], purpose: 'the two resting peacefully by the dying fire', action: 'Elia and Noa asleep under a shared warm blanket, the lantern glowing softly between them', sfx: 'final celesta chords' },
  { id: 'C017', seconds: 6, beat: 'kyu', size: 'ELS', angle: 'low', subject: 'room', move: 'fix', devices: ['pillow_shot'], purpose: 'wide view of the peaceful lake under the moon', action: 'Moonlight paints a silver path across the calm water as night deepens', sfx: 'deep stillness' },
  { id: 'C018', seconds: 6, beat: 'kyu', size: 'CU', angle: 'low', view: 'front', subject: 'hero', move: 'fix', devices: ['hold'], purpose: 'last frame holds on the stardust hourglass gently glowing', action: 'The stardust hourglass pulses once more in the quiet night, holding its warm light until the end', sfx: 'last bell fades into silence' }
];

const edData = {
  film: 'tabi_no_majo_ed',
  title: '星詠みの旅路 (Tabi no Majo) — ED 夜明けの灯火 (Yoake no Tomoshibi)',
  fps: 24,
  resolution: [1920, 1080],
  logline: 'Ending theme for Tabi no Majo: a quiet evening by the campfire and sketches of the journey.',
  theme: 'Reflecting on the memories of people met along the road',
  style_refs: ['Sousou no Frieren ED: quiet contemplative art', 'Miyazaki: warmth of small everyday moments'],
  look: { style: '2D Japanese anime ending, soft pastel watercolor texture, serene evening campfire glow' },
  environment_lock: '',
  characters: [
    { id: 'hero', label: 'エリア (Elia)', role: 'main', height: 1.58, description: '17-year-old wandering witch', sheet: null, voice: null },
    { id: 'noa', label: 'ノア (Noa)', role: 'second', height: 1.54, description: '16-year-old mute painter girl', sheet: null, voice: null }
  ],
  rooms: {
    campsite: {
      name: 'campsite_evening',
      label: 'quiet grassy campsite beside a calm forest lake under twilight sky',
      shape: 'box',
      size: [14, 14, 6],
      props: [
        { name: 'campfire', shape: 'cylinder', size: [0.8, 0.8, 0.4], location: [0, 0, 0.2], important: true },
        { name: 'log_bench', shape: 'box', size: [3, 0.6, 0.5], location: [0, -1.5, 0.25], important: true }
      ]
    }
  },
  scenes: [
    {
      id: 'S01',
      title: 'Ending Theme: Yoake no Tomoshibi',
      room: 'campsite',
      purpose: 'ED sequence: quiet reflection at the campfire, showing Noa sketchbook of everyone they met',
      emotion: 'nostalgia, peace and warmth',
      axis: ['hero', 'noa'],
      side: 'left',
      staging: {
        hero: { location: [-0.8, -1.5], facing: 0 },
        noa: { location: [0.8, -1.5], facing: 0 }
      },
      cuts: edCuts
    }
  ]
};

await writeFile(`${opDir}/konte.json`, JSON.stringify(opData, null, 2), 'utf8');
await writeFile(`${edDir}/konte.json`, JSON.stringify(edData, null, 2), 'utf8');
console.log('Successfully rebuilt OP (22 cuts, 90.0s) and ED (18 cuts, 90.0s)');
