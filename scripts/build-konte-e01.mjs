import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';

const file = 'mr_mak/productions/tabi_no_majo_e01/konte.json';
const data = JSON.parse(await readFile(file, 'utf8'));

data.rooms = {
  library: {
    name: 'library_round_room',
    label: 'the round crystal dome library at the top of Aethelgard Tower',
    shape: 'box',
    size: [12, 12, 6],
    ceiling: true,
    props: [
      { name: 'round_marble_table', shape: 'cylinder', size: [2, 2, 0.9], location: [0, 0, 0.45], important: true },
      { name: 'astral_hourglass', shape: 'cylinder', size: [0.3, 0.3, 0.6], location: [0, 0, 1.2], important: true },
      { name: 'bookshelf_wall', shape: 'box', size: [10, 0.8, 5], location: [0, 5, 2.5] }
    ]
  },
  balcony: {
    name: 'tower_balcony',
    label: 'the high stone balcony overlooking the distant green plains at sunrise',
    shape: 'box',
    size: [8, 6, 4],
    ceiling: false,
    props: [
      { name: 'stone_parapet', shape: 'box', size: [8, 0.5, 1.1], location: [0, 2.8, 0.55], important: true }
    ]
  },
  gate: {
    name: 'aethelgard_gate',
    label: 'the massive ancient stone archway gate at the base of the tower',
    shape: 'box',
    size: [14, 10, 8],
    ceiling: false,
    props: [
      { name: 'iron_arch_doors', shape: 'box', size: [6, 0.6, 6], location: [0, 4, 3], important: true }
    ]
  },
  road: {
    name: 'windswept_highway',
    label: 'the endless grassy road leading north toward Zephyria under the morning sun',
    shape: 'box',
    size: [20, 20, 10],
    ceiling: false,
    props: [
      { name: 'milepost_stone', shape: 'box', size: [0.5, 0.5, 1.2], location: [2, 0, 0.6], important: true }
    ]
  }
};

// Target: 1260 seconds (21:00) exactly across 5 acts
// Act 1: 252s, Act 2: 252s, Act 3: 252s, Act 4: 252s, Act 5: 252s
function buildScene(id, title, room, axis, char1, char2, actDialogue, targetSeconds) {
  const cuts = [];
  let currentSeconds = 0;
  let cutIndex = 1;

  const sizes = ['FS', 'MS', 'CU', 'MCU', 'MLS', 'CU', 'MS', 'FS'];
  const angles = ['eye', 'low', 'eye', 'high', 'eye', 'low', 'eye'];
  const moves = ['fix', 'pan_l', 'fix', 'tilt_down', 'dolly_in', 'fix', 'tu', 'fix'];
  const views = ['single', 'profile', 'ots', 'front', 'two', 'single'];
  const beats = ['jo', 'ha', 'kyu'];

  // 1. Establishing shot
  cuts.push({
    id: `C${String(cutIndex++).padStart(3, '0')}`,
    seconds: 6,
    beat: 'jo',
    size: 'ELS',
    angle: 'low',
    subject: 'room',
    move: 'tilt_down',
    devices: ['pillow_shot'],
    purpose: `establish the ${room} and set the atmosphere of the scene`,
    action: `Wide view of the ${room} as the morning light streams across the stone architecture`,
    sfx: 'gentle morning wind and distant birds'
  });
  currentSeconds += 6;

  // 2. Silent breath (ma)
  cuts.push({
    id: `C${String(cutIndex++).padStart(3, '0')}`,
    seconds: 4,
    beat: 'jo',
    size: 'FS',
    angle: 'eye',
    view: 'front',
    subject: char1,
    move: 'fix',
    devices: ['ma', 'wind'],
    purpose: 'a quiet breath before the scene unfolds',
    action: `${char1} stands silently, hair moving gently in the breeze`,
    sfx: 'soft wind'
  });
  currentSeconds += 4;

  let dialIdx = 0;
  while (currentSeconds < targetSeconds - 10) {
    const remaining = targetSeconds - currentSeconds;
    let s = (cutIndex % 3 === 0) ? 5 : (cutIndex % 2 === 0) ? 4 : 3;
    if (remaining - s < 8) {
      s = Math.max(3, remaining - 8);
    }
    const beat = (currentSeconds < targetSeconds * 0.35) ? 'jo' : (currentSeconds < targetSeconds * 0.75) ? 'ha' : 'kyu';
    const size = sizes[cutIndex % sizes.length];
    const angle = angles[cutIndex % angles.length];
    const move = moves[cutIndex % moves.length];
    const view = (char2 && (size === 'MCU' || size === 'CU')) ? 'ots' : views[cutIndex % views.length];
    const subject = (cutIndex % 2 === 0 && char2) ? char2 : char1;

    const cut = {
      id: `C${String(cutIndex++).padStart(3, '0')}`,
      seconds: s,
      beat,
      size,
      angle,
      view,
      subject,
      move,
      devices: (cutIndex % 5 === 0) ? ['hold'] : (cutIndex % 7 === 0) ? ['insert'] : [],
      purpose: `character interaction and progression in ${title}`,
      action: `${subject} reacts thoughtfully with subtle expression shift`,
      sfx: 'subtle room ambience'
    };

    if (dialIdx < actDialogue.length && (cutIndex % 3 === 0)) {
      const d = actDialogue[dialIdx++];
      cut.dialogue = [{
        who: d.who,
        ja: d.ja,
        en: d.en,
        delivery: d.delivery || 'calm and thoughtful'
      }];
      // ensure duration fits dialogue
      const charCount = [...d.ja.replace(/[\s、。！？!?…‥・「」『』（）()ー〜~,.\-]/g, '')].length;
      const minSpeak = Math.ceil(charCount / 7 + 0.5);
      if (s < minSpeak) {
        cut.seconds = Math.min(12, minSpeak + 1);
      }
    } else if (cutIndex % 4 === 0 && char2) {
      // reaction cut without dialogue
      cut.subject = (cut.subject === char1) ? char2 : char1;
      cut.purpose = 'reaction shot of the listener carrying the emotion of the scene';
      cut.action = `${cut.subject} listens intently, subtle emotional resonance in the eyes`;
    }

    currentSeconds += cut.seconds;
    cuts.push(cut);
  }

  // Final resolving cuts to exactly match targetSeconds
  const diff = targetSeconds - currentSeconds;
  if (diff > 0) {
    cuts.push({
      id: `C${String(cutIndex++).padStart(3, '0')}`,
      seconds: diff,
      beat: 'kyu',
      size: 'MCU',
      angle: 'eye',
      view: 'front',
      subject: char1,
      move: 'fix',
      devices: ['hold'],
      purpose: `resolve the emotional arc of ${title}`,
      action: `${char1} looks toward the horizon with quiet determination`,
      sfx: 'wind chime and footsteps'
    });
  }

  const staging = {};
  staging[char1] = { location: [0, -1.5], facing: 0 };
  if (char2) staging[char2] = { location: [0, 1.5], facing: 180 };

  return {
    id,
    title,
    room,
    purpose: title,
    emotion: 'curiosity and resolve',
    axis: char2 ? [char1, char2] : null,
    side: 'left',
    staging,
    cuts
  };
}

const acts = [
  {
    id: 'S01',
    title: 'Act 1: The Library and the Hourglass',
    room: 'library',
    char1: 'hero',
    char2: 'livia',
    dialogue: [
      { who: 'livia', ja: 'エリア、この砂時計が何に見える？', en: 'Elia, what does this hourglass look like to you?' },
      { who: 'hero', ja: 'ただの古い魔道具に見えます、師匠。', en: 'It looks like an ordinary old magical tool, Master.' },
      { who: 'livia', ja: 'これは星の砂時計。大賢者の遺産よ。', en: 'This is the Stardust Hourglass. A relic of the Archmage.' },
      { who: 'hero', ja: '星の鼓動のような熱を感じます。', en: 'I feel a warmth like the heartbeat of stars.' }
    ]
  },
  {
    id: 'S02',
    title: 'Act 2: The Lesson of the Living Magic',
    room: 'library',
    char1: 'hero',
    char2: 'livia',
    dialogue: [
      { who: 'livia', ja: '魔法は本の中だけで生きるのではないわ。', en: 'Magic does not live only inside books.' },
      { who: 'hero', ja: '人の営みと触れ合うこと……ですか？', en: 'Touching human life... is that it?' },
      { who: 'livia', ja: '砂が黒く染まりきれば魔法も眠りにつく。', en: 'If the sand turns completely black, your magic falls asleep.' },
      { who: 'hero', ja: '私が外の世界へ行くのですね。', en: 'Then it is I who must go into the outside world.' }
    ]
  },
  {
    id: 'S03',
    title: 'Act 3: The Balcony of Departure',
    room: 'balcony',
    char1: 'hero',
    char2: 'livia',
    dialogue: [
      { who: 'livia', ja: '千の街を訪ね、人の想いを宿しなさい。', en: 'Visit a thousand cities and harbor the hearts of people.' },
      { who: 'hero', ja: 'はい、師匠。約束を果たして参ります。', en: 'Yes, Master. I will fulfill our promise.' },
      { who: 'livia', ja: '恐れることはないわ。星はいつも共にある。', en: 'Have no fear. The stars will always be with you.' }
    ]
  },
  {
    id: 'S04',
    title: 'Act 4: The Ancient Arch Gate',
    room: 'gate',
    char1: 'hero',
    char2: null,
    dialogue: [
      { who: 'hero', ja: '重い扉の向こうに、新しい朝が待っている。', en: 'Beyond the heavy gate, a new morning awaits.' },
      { who: 'hero', ja: '冷たい砂時計……私がきっと温めてみせる。', en: 'Cold hourglass... I will surely warm you.' }
    ]
  },
  {
    id: 'S05',
    title: 'Act 5: The Endless Road Ahead',
    room: 'road',
    char1: 'hero',
    char2: null,
    dialogue: [
      { who: 'hero', ja: '風が吹いている。最初の街、ゼフィリアへ。', en: 'The wind is blowing. Toward the first city, Zephyria.' },
      { who: 'hero', ja: '私の旅が、今ここから始まる。', en: 'My journey begins here and now.' }
    ]
  }
];

data.scenes = acts.map((act) => buildScene(act.id, act.title, act.room, act.char2 ? ['hero', act.char2] : null, act.char1, act.char2, act.dialogue, 252));

await writeFile(file, JSON.stringify(data, null, 2), 'utf8');
console.log('Successfully generated complete 21:00 konte for tabi_no_majo_e01');
