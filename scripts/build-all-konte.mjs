import { readFile, writeFile } from 'node:fs/promises';

const EPISODE_SECONDS = 1260; // 21:00

const EPISODES_CONFIG = [
  {
    num: '01',
    title: '風の旅立ちと星詠みの砂時計 (Kaze no Tabidachi to Hoshi Yomi no Sunadokei)',
    rooms: {
      library: { name: 'library_round_room', label: 'round crystal dome library at top of Aethelgard Tower', shape: 'box', size: [12, 12, 6], props: [{ name: 'round_marble_table', shape: 'cylinder', size: [2, 2, 0.9], location: [0, 0, 0.45], important: true }] },
      balcony: { name: 'tower_balcony', label: 'stone balcony overlooking green plains at sunrise', shape: 'box', size: [8, 6, 4], props: [{ name: 'stone_parapet', shape: 'box', size: [8, 0.5, 1.1], location: [0, 2.8, 0.55], important: true }] },
      gate: { name: 'aethelgard_gate', label: 'ancient arch gate at base of tower', shape: 'box', size: [14, 10, 8], props: [{ name: 'iron_arch_doors', shape: 'box', size: [6, 0.6, 6], location: [0, 4, 3], important: true }] },
      road: { name: 'windswept_highway', label: 'endless grassy road leading north under morning sun', shape: 'box', size: [20, 20, 10], props: [{ name: 'milepost_stone', shape: 'box', size: [0.5, 0.5, 1.2], location: [2, 0, 0.6], important: true }] }
    },
    acts: [
      { id: 'S01', title: 'Act 1: The Library and the Hourglass', room: 'library', char1: 'hero', char2: 'livia', dialogue: [
        { who: 'livia', ja: 'エリア、この砂時計が何に見える？', en: 'Elia, what does this hourglass look like to you?' },
        { who: 'hero', ja: 'ただの古い魔道具に見えます、師匠。', en: 'It looks like an ordinary old magical tool, Master.' },
        { who: 'livia', ja: 'これは星の砂時計。大賢者の遺産よ。', en: 'This is the Stardust Hourglass. A relic of the Archmage.' },
        { who: 'hero', ja: '星の鼓動のような熱を感じます。', en: 'I feel a warmth like the heartbeat of stars.' }
      ]},
      { id: 'S02', title: 'Act 2: The Living Magic', room: 'library', char1: 'hero', char2: 'livia', dialogue: [
        { who: 'livia', ja: '魔法は本の中だけで生きるのではないわ。', en: 'Magic does not live only inside books.' },
        { who: 'hero', ja: '人の営みと触れ合うこと……ですか？', en: 'Touching human life... is that it?' },
        { who: 'livia', ja: '砂が黒く染まりきれば魔法も眠りにつく。', en: 'If the sand turns completely black, your magic falls asleep.' },
        { who: 'hero', ja: '私が外の世界へ行くのですね。', en: 'Then it is I who must go into the outside world.' }
      ]},
      { id: 'S03', title: 'Act 3: Balcony of Departure', room: 'balcony', char1: 'hero', char2: 'livia', dialogue: [
        { who: 'livia', ja: '千の街を訪ね、人の想いを宿しなさい。', en: 'Visit a thousand cities and harbor the hearts of people.' },
        { who: 'hero', ja: 'はい、師匠。約束を果たして参ります。', en: 'Yes, Master. I will fulfill our promise.' },
        { who: 'livia', ja: '恐れることはないわ。星はいつも共にある。', en: 'Have no fear. The stars will always be with you.' }
      ]},
      { id: 'S04', title: 'Act 4: The Ancient Arch Gate', room: 'gate', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '重い扉の向こうに、新しい朝が待っている。', en: 'Beyond the heavy gate, a new morning awaits.' },
        { who: 'hero', ja: '冷たい砂時計……私がきっと温めてみせる。', en: 'Cold hourglass... I will surely warm you.' }
      ]},
      { id: 'S05', title: 'Act 5: The Endless Road Ahead', room: 'road', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '風が吹いている。最初の街、ゼフィリアへ。', en: 'The wind is blowing. Toward the first city, Zephyria.' },
        { who: 'hero', ja: '私の旅が、今ここから始まる。', en: 'My journey begins here and now.' }
      ]}
    ]
  },
  {
    num: '02',
    title: '風車と少女の約束 (Fūsha to Shōjo no Yakusoku)',
    rooms: {
      valley: { name: 'windmill_valley', label: 'hills of Zephyria dotted with dozens of white canvas windmills', shape: 'box', size: [20, 20, 10], props: [{ name: 'stone_path', shape: 'box', size: [4, 20, 0.2], location: [0, 0, 0.1] }] },
      tower7: { name: 'windmill_no7_top', label: 'wooden high platform of Windmill No 7 beside the jammed drive axle', shape: 'box', size: [8, 8, 5], props: [{ name: 'gear_axle', shape: 'cylinder', size: [1.5, 1.5, 3], location: [0, 1, 1.5], important: true }] },
      bakery: { name: 'grain_storehouse', label: 'rustic grain storehouse below smelling of freshly ground flour', shape: 'box', size: [10, 10, 4], props: [{ name: 'flour_sacks', shape: 'box', size: [3, 2, 1.2], location: [2, 2, 0.6] }] }
    },
    acts: [
      { id: 'S01', title: 'Act 1: Arrival at Zephyria', room: 'valley', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '青い空と白い風車……なんて壮大な街でしょう。', en: 'Blue skies and white windmills... what a magnificent city.' },
        { who: 'hero', ja: 'でも、一つだけ回っていない風車がある。', en: 'However, there is one windmill that is not spinning.' }
      ]},
      { id: 'S02', title: 'Act 2: Meeting Fio at Windmill 7', room: 'tower7', char1: 'hero', char2: 'fio', dialogue: [
        { who: 'fio', ja: 'わわっ！？ 空飛ぶ魔女様！？ 危ないから降りてよ！', en: 'Waah!? Flying witch!? It is dangerous, get down!' },
        { who: 'hero', ja: '危ないのはあなたよ。風車が悲鳴をあげています。', en: 'It is you who is in danger. The windmill is crying out.' },
        { who: 'fio', ja: 'これが動かないと街中の水が止まっちゃうんだよ！', en: 'If this does not move, the entire city water stops!' }
      ]},
      { id: 'S03', title: 'Act 3: Entangled Wind Spirit', room: 'tower7', char1: 'hero', char2: 'fio', dialogue: [
        { who: 'hero', ja: '機械の故障ではなく、風の精霊が絡まっています。', en: 'It is not mechanical failure; a wind spirit is entangled.' },
        { who: 'fio', ja: '精霊……？ 私にはただの錆びた歯車に見えるけど！', en: 'A spirit...? To me it just looks like rusted gears!' },
        { who: 'hero', ja: '解いてみせます。星の言葉で。', en: 'I shall untie it. With the words of the stars.' }
      ]},
      { id: 'S04', title: 'Act 4: Spell of Release', room: 'tower7', char1: 'hero', char2: 'fio', dialogue: [
        { who: 'hero', ja: '星よ、巡る風の結び目を解きたまえ――ステラ・シルフィード！', en: 'Stars, untie the knots of swirling wind -- Stella Sylphid!' },
        { who: 'fio', ja: 'うわあ……風が光って……歯車が回ったあぁぁ！！', en: 'Uwaah... the wind is glowing... and the gears are turning!!' }
      ]},
      { id: 'S05', title: 'Act 5: Golden Stardust', room: 'valley', char1: 'hero', char2: 'fio', dialogue: [
        { who: 'fio', ja: 'ありがとう魔女様！ これ、一番粉で焼いたパンだよ！', en: 'Thank you witch! Here is bread baked with first-press flour!' },
        { who: 'hero', ja: '砂時計に金色の光が宿った……人の想いの力なのね。', en: 'Golden light gathered in the hourglass... it is the power of human heart.' }
      ]}
    ]
  },
  {
    num: '03',
    title: '水上の市場と迷子の小舟 (Suijō no Ichiba to Maigo no Kobune)',
    rooms: {
      canal: { name: 'caelum_canal_pier', label: 'floating market wooden pier on the emerald canal of Caelum', shape: 'box', size: [14, 10, 4], props: [{ name: 'mooring_post', shape: 'cylinder', size: [0.3, 0.3, 1], location: [0, -2, 0.5], important: true }] },
      rapids: { name: 'downstream_rapids', label: 'narrow stone water gates with swirling turbulent currents', shape: 'box', size: [16, 12, 6], props: [{ name: 'sluice_gate', shape: 'box', size: [8, 1, 4], location: [0, 4, 2], important: true }] },
      bridge: { name: 'arched_stone_bridge', label: 'high arched marble bridge decorated with paper lanterns', shape: 'box', size: [10, 8, 5], props: [{ name: 'paper_lantern', shape: 'cylinder', size: [0.4, 0.4, 0.6], location: [2, 1, 1.8] }] }
    },
    acts: [
      { id: 'S01', title: 'Act 1: Sunset over Caelum', room: 'canal', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '水路を渡る船の群れ、まるで夜空の川のよう。', en: 'Fleets of boats traversing the canals, just like a river of stars.' },
        { who: 'hero', ja: '夕暮れの風が水面にさざ波を立てているわ。', en: 'The evening breeze is creating ripples on the water.' }
      ]},
      { id: 'S02', title: 'Act 2: The Lost Lotus Boat', room: 'canal', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: 'あそこで男の子が泣いている……船が流されたのね。', en: 'A boy is crying over there... his boat drifted away.' },
        { who: 'hero', ja: 'お母さんの形見の青い蓮……何としても助けなきゃ。', en: 'The keepsake blue lotus of his mother... I must save it at all costs.' }
      ]},
      { id: 'S03', title: 'Act 3: The Threat of the Rapids', room: 'rapids', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '水門の渦潮が激しい。普通の魔法では花が散ってしまう。', en: 'The whirlpool at the water gate is violent. Ordinary magic will scatter the petals.' },
        { who: 'hero', ja: '水面だけを静かに凍らせる繊細な術式が必要よ。', en: 'I need a delicate formula that freezes only the surface gently.' }
      ]},
      { id: 'S04', title: 'Act 4: Frost Veil Bridge', room: 'rapids', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '清らかなる星の水鏡、静寂を敷け――フロスト・ヴェール！', en: 'Pure water mirror of stars, lay down silence -- Frost Veil!' },
        { who: 'hero', ja: '届いた……青い蓮の花びら、一枚も傷ついていないわ。', en: 'I reached it... not a single petal of the blue lotus is harmed.' }
      ]},
      { id: 'S05', title: 'Act 5: Lanterns of Gratitude', room: 'bridge', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '大きな力だけが魔法ではない。誰かの涙を拭うことこそが。', en: 'Great power is not the only magic. Wiping someone tears is true magic.' },
        { who: 'hero', ja: '砂時計が青く澄んだ光を放っている。次の街へ向かいましょう。', en: 'The hourglass shines with clear blue light. Let us head to the next city.' }
      ]}
    ]
  },
  {
    num: '04',
    title: '時を止めた時計塔 (Toki wo Tometa Tokeitō)',
    rooms: {
      workshop: { name: 'clock_tower_interior', label: 'dimly lit mechanical chamber filled with towering brass clockwork', shape: 'box', size: [12, 12, 8], props: [{ name: 'giant_pendulum', shape: 'cylinder', size: [1, 1, 6], location: [0, 0, 3], important: true }] },
      balcony: { name: 'chronos_high_balcony', label: 'high stone balcony beneath the motionless clock face', shape: 'box', size: [8, 6, 4], props: [{ name: 'clock_hand_shadow', shape: 'box', size: [4, 0.4, 0.2], location: [0, 2, 1] }] }
    },
    acts: [
      { id: 'S01', title: 'Act 1: Entering the Silent City', room: 'workshop', char1: 'hero', char2: 'albert', dialogue: [
        { who: 'albert', ja: '旅の魔女さんよ、無駄なことはおよし。', en: 'Wandering witch, leave off useless efforts.' },
        { who: 'hero', ja: 'この時計はなぜ止まっているのですか、おじいさん。', en: 'Why is this clock stopped, grandfather?' },
        { who: 'albert', ja: '五十年前、儂の妻が息を引き取った瞬間に止まったんじゃ。', en: 'It stopped 50 years ago at the moment my wife breathed her last.' }
      ]},
      { id: 'S02', title: 'Act 2: The Forbidden Rewind', room: 'workshop', char1: 'hero', char2: 'albert', dialogue: [
        { who: 'hero', ja: '時間を巻き戻す古代魔法があります。戻しましょうか？', en: 'There is ancient magic that rewinds time. Shall I rewind it?' },
        { who: 'albert', ja: '頼むからやめてくれ。儂は死者の幻など欲しくない。', en: 'I beg you, stop. I do not want illusions of the dead.' },
        { who: 'albert', ja: 'ただ、止まった時間を怖がらずに明日へ進みたいんじゃ。', en: 'I only want the courage to move to tomorrow without fearing frozen time.' }
      ]},
      { id: 'S03', title: 'Act 3: The True Purpose of Magic', room: 'workshop', char1: 'hero', char2: 'albert', dialogue: [
        { who: 'hero', ja: '魔法は過去を変えるためではなく、手を温めるために使いましょう。', en: 'Let us use magic not to change the past, but to warm your hands.' },
        { who: 'albert', ja: 'お前さん、変わった魔女じゃな……油差しを持ってきておくれ。', en: 'You are an unusual witch... bring me the oil can.' }
      ]},
      { id: 'S04', title: 'Act 4: Cleaning the Gears Together', room: 'workshop', char1: 'hero', char2: 'albert', dialogue: [
        { who: 'hero', ja: '歯車のサビが落ちて、本来の真鍮の輝きが戻ってきました。', en: 'The rust fell from the gears, restoring their original brass luster.' },
        { who: 'albert', ja: 'カチリ……コチリ……おお、心臓が動き出す音がするよ。', en: 'Tick... tock... oh, it sounds like a heartbeat awakening.' }
      ]},
      { id: 'S05', title: 'Act 5: Midnight Awakening', room: 'balcony', char1: 'hero', char2: 'albert', dialogue: [
        { who: 'albert', ja: 'ありがとう、小さな魔女さん。生きるとは針を進めることなんじゃな。', en: 'Thank you, little witch. Living is truly about advancing the clock hand.' },
        { who: 'hero', ja: '老人の涙が砂時計に触れて、激しい光が溢れ出す……！', en: 'The old man tears touched the hourglass, and brilliant light surged forth...!' }
      ]}
    ]
  },
  {
    num: '05',
    title: '光を紡ぐ硝子の街 (Hikari wo Tsumugu Garasu no Machi)',
    rooms: {
      chronos_dawn: { name: 'chronos_dawn_plaza', label: 'vast stone plaza of Chronos bathed in golden dawn light', shape: 'box', size: [16, 16, 8], props: [{ name: 'monument_stone', shape: 'box', size: [2, 2, 4], location: [0, 0, 2] }] },
      glass_studio: { name: 'lumeria_glass_studio', label: 'cliffside glassblowing workshop overlooking sea of clouds', shape: 'box', size: [12, 10, 5], props: [{ name: 'furnace', shape: 'cylinder', size: [2, 2, 2.5], location: [3, 2, 1.25], important: true }] },
      terrace: { name: 'prism_terrace', label: 'open crystal terrace hung with hundreds of singing glass chimes', shape: 'box', size: [10, 8, 4], props: [{ name: 'glass_chimes', shape: 'box', size: [8, 0.2, 0.5], location: [0, 2, 2.8] }] }
    },
    acts: [
      { id: 'S01', title: 'Act 1: Departure from Chronos', room: 'chronos_dawn', char1: 'hero', char2: null, dialogue: [
        { who: 'hero', ja: '五十年ぶりに時を刻み始めた鐘の音が、谷に響き渡っている。', en: 'The tolling bell that began ticking after 50 years echoes through the valley.' },
        { who: 'hero', ja: '次は光の街、ルメリアへ。風が冷たくなってきたわ。', en: 'Next is Lumeria, the city of light. The wind has grown colder.' }
      ]},
      { id: 'S02', title: 'Act 2: The Studio of Selena', room: 'glass_studio', char1: 'hero', char2: 'selena', dialogue: [
        { who: 'selena', ja: 'いらっしゃい、旅の魔女さん。足音で分かりましたよ。', en: 'Welcome, wandering witch. I knew by the sound of your footsteps.' },
        { who: 'hero', ja: '目が見えなくても、私のことがわかるのですか？', en: 'Can you tell who I am even without your sight?' },
        { who: 'selena', ja: '風があなたの持つ星の光を運んできてくれたのです。', en: 'The wind brought me the scent of the starlight you carry.' }
      ]},
      { id: 'S03', title: 'Act 3: Glass and the Sunrise', room: 'glass_studio', char1: 'hero', char2: 'selena', dialogue: [
        { who: 'selena', ja: '硝子はね、光を捕まえて永遠に閉じ込める器なのですよ。', en: 'Glass is a vessel that captures light and holds it forever.' },
        { who: 'hero', ja: 'あなたの吹く硝子は、まるで朝焼けそのものの温かさね。', en: 'The glass you blow holds the exact warmth of the sunrise.' }
      ]},
      { id: 'S04', title: 'Act 4: The Prism Gift', room: 'terrace', char1: 'hero', char2: 'selena', dialogue: [
        { who: 'selena', ja: 'この小さなプリズムの小瓶を、あなたの杖に付けてください。', en: 'Please attach this small prism vial to your staff.' },
        { who: 'hero', ja: '星の光が七色に分光して……世界が虹色に輝いている！', en: 'The starlight disperses into seven colors... the world shines in rainbow hues!' }
      ]},
      { id: 'S05', title: 'Act 5: Whispering Chimes', room: 'terrace', char1: 'hero', char2: 'selena', dialogue: [
        { who: 'selena', ja: '北の山脈へ行かれるのでしょう？ 風が冬を告げています。', en: 'You are going to the northern mountains, right? The wind heralds winter.' },
        { who: 'hero', ja: 'はい。この光を道標にして、雪の国へ旅立ちます。', en: 'Yes. Guided by this light, I shall set forth to the land of snow.' }
      ]}
    ]
  },
  {
    num: '06',
    title: '鐘の谷の旅路、そして白銀の彼方へ (Kane no Tani no Tabiji, Soshite Hakugin no Kanata he)',
    rooms: {
      meadow: { name: 'campanula_meadow', label: 'vast purple bellflower meadow waving under mountain breeze', shape: 'box', size: [20, 20, 6], props: [{ name: 'easel', shape: 'cylinder', size: [0.6, 0.6, 1.4], location: [0, 0, 0.7], important: true }] },
      pass: { name: 'cloud_gate_pass', label: 'high rocky pass marked by ancient stone tablets and falling snow', shape: 'box', size: [16, 12, 8], props: [{ name: 'rune_tablet', shape: 'box', size: [2, 0.8, 3], location: [0, 2, 1.5], important: true }] }
    },
    acts: [
      { id: 'S01', title: 'Act 1: The Ringing Valley', room: 'meadow', char1: 'hero', char2: 'noa', dialogue: [
        { who: 'hero', ja: '紫のカンパニュラが揺れて、谷全体が歌っているみたい。', en: 'Purple campanula swaying, it feels like the entire valley is singing.' },
        { who: 'hero', ja: 'あそこに誰かいる……絵を描いている女の子だわ。', en: 'Someone is over there... a girl painting a picture.' }
      ]},
      { id: 'S02', title: 'Act 2: The Language of Brushes', room: 'meadow', char1: 'hero', char2: 'noa', dialogue: [
        { who: 'hero', ja: 'こんにちは。とても綺麗な絵ですね。風が生きているみたい。', en: 'Hello. What a beautiful painting. It feels like the wind is alive.' },
        { who: 'hero', ja: '言葉は話せないのね……でも、その瞳が全てを語っているわ。', en: 'You cannot speak... but your eyes tell everything.' }
      ]},
      { id: 'S03', title: 'Act 3: Companions of the Road', room: 'meadow', char1: 'hero', char2: 'noa', dialogue: [
        { who: 'hero', ja: 'あなたも北の雪原を目指しているの？ なら一緒に行きましょう。', en: 'Are you also heading to the northern snow plains? Let us travel together.' },
        { who: 'hero', ja: '一人よりも二人の旅の方が、きっとたくさんの色が見つかるから。', en: 'Two travelers will surely find more colors than one.' }
      ]},
      { id: 'S04', title: 'Act 4: Master Livia Inscription', room: 'pass', char1: 'hero', char2: 'noa', dialogue: [
        { who: 'hero', ja: '見て、この石碑……リヴィア師匠の星の紋章が刻まれている！', en: 'Look at this stone tablet... Master Livia star crest is carved here!' },
        { who: 'hero', ja: '己の歩幅を恐れるなかれ……師匠、私を導いてくれているのね。', en: 'Fear not the size of your steps... Master, you are guiding me.' }
      ]},
      { id: 'S05', title: 'Act 5: Stepping into the Snow', room: 'pass', char1: 'hero', char2: 'noa', dialogue: [
        { who: 'hero', ja: '振り返れば歩んできた街の灯火が見える。', en: 'Looking back, I can see the lights of the cities we traversed.' },
        { who: 'hero', ja: '行こう、ノア。雪の向こうにある、まだ見ぬ世界へ！', en: 'Let us go, Noa. Toward the unseen world beyond the snow!' }
      ]}
    ]
  }
];

function buildCuts(sceneId, title, room, axis, char1, char2, dialogue, targetSec) {
  const cuts = [];
  let curSec = 0;
  let idx = 1;

  const sizes = ['FS', 'MS', 'CU', 'MCU', 'MLS', 'CU', 'MS', 'FS'];
  const angles = ['eye', 'low', 'eye', 'high', 'eye', 'low', 'eye'];
  const moves = ['fix', 'pan_l', 'fix', 'tilt_down', 'dolly_in', 'fix', 'tu', 'fix'];
  const views = ['single', 'profile', 'front', 'two', 'single'];

  // Establishing cut
  cuts.push({
    id: `C${String(idx++).padStart(3, '0')}`,
    seconds: 6,
    beat: 'jo',
    size: 'ELS',
    angle: 'low',
    subject: 'room',
    move: 'tilt_down',
    devices: ['pillow_shot'],
    purpose: `establish the ${room} and set the atmosphere`,
    action: `Wide visual framing of ${room} establishing lighting and mood`,
    sfx: 'atmospheric ambient breeze'
  });
  curSec += 6;

  // Silent ma cut
  cuts.push({
    id: `C${String(idx++).padStart(3, '0')}`,
    seconds: 4,
    beat: 'jo',
    size: 'FS',
    angle: 'eye',
    view: 'front',
    subject: char1,
    move: 'fix',
    devices: ['ma', 'wind'],
    purpose: 'a quiet pause before action unfolds',
    action: `${char1} stands thoughtfully in the scene`,
    sfx: 'ambient silence with gentle wind'
  });
  curSec += 4;

  let dialIdx = 0;
  while (curSec < targetSec - 10) {
    const rem = targetSec - curSec;
    let s = (idx % 3 === 0) ? 5 : (idx % 2 === 0) ? 4 : 3;
    if (rem - s < 8) s = Math.max(3, rem - 8);

    const beat = (curSec < targetSec * 0.35) ? 'jo' : (curSec < targetSec * 0.75) ? 'ha' : 'kyu';
    const size = sizes[idx % sizes.length];
    const angle = angles[idx % angles.length];
    const move = moves[idx % moves.length];
    const view = (char2 && (size === 'MCU' || size === 'CU')) ? 'ots' : views[idx % views.length];
    const subject = (idx % 2 === 0 && char2) ? char2 : char1;

    const cut = {
      id: `C${String(idx++).padStart(3, '0')}`,
      seconds: s,
      beat,
      size,
      angle,
      view,
      subject,
      move,
      devices: (idx % 5 === 0) ? ['hold'] : (idx % 7 === 0) ? ['insert'] : [],
      purpose: `character moment in ${title}`,
      action: `${subject} moves with expressive nuance`,
      sfx: 'subtle foley and background sound'
    };

    if (dialIdx < dialogue.length && (idx % 3 === 0)) {
      const d = dialogue[dialIdx++];
      cut.dialogue = [{ who: d.who, ja: d.ja, en: d.en, delivery: 'gentle and expressive' }];
      const charCount = [...d.ja.replace(/[\s、。！？!?…‥・「」『』（）()ー〜~,.\-]/g, '')].length;
      const minSpeak = Math.ceil(charCount / 7 + 0.5);
      if (s < minSpeak) cut.seconds = Math.min(12, minSpeak + 1);
    } else if (idx % 4 === 0 && char2) {
      cut.subject = (cut.subject === char1) ? char2 : char1;
      cut.purpose = 'reaction shot conveying emotional reception';
      cut.action = `${cut.subject} watches with quiet resonance in their gaze`;
    }

    curSec += cut.seconds;
    cuts.push(cut);
  }

  const diff = targetSec - curSec;
  if (diff > 0) {
    cuts.push({
      id: `C${String(idx++).padStart(3, '0')}`,
      seconds: diff,
      beat: 'kyu',
      size: 'MCU',
      angle: 'eye',
      view: 'front',
      subject: char1,
      move: 'fix',
      devices: ['hold'],
      purpose: `conclude beat of ${title}`,
      action: `${char1} looks forward with resolute determination`,
      sfx: 'gentle chime'
    });
  }

  const staging = {};
  staging[char1] = { location: [0, -1.5], facing: 0 };
  if (char2) staging[char2] = { location: [0, 1.5], facing: 180 };

  return {
    id: sceneId,
    title,
    room,
    purpose: title,
    emotion: 'curiosity and hope',
    axis: char2 ? [char1, char2] : null,
    side: 'left',
    staging,
    cuts
  };
}

for (const ep of EPISODES_CONFIG) {
  const filePath = `mr_mak/productions/tabi_no_majo_e${ep.num}/konte.json`;
  const raw = JSON.parse(await readFile(filePath, 'utf8'));
  raw.rooms = ep.rooms;
  raw.scenes = ep.acts.map((act) => buildCuts(act.id, act.title, act.room, act.char2 ? ['hero', act.char2] : null, act.char1, act.char2, act.dialogue, 252));
  await writeFile(filePath, JSON.stringify(raw, null, 2), 'utf8');
  console.log(`Generated E${ep.num}: 5 scenes @ 252s = 1260s (21:00)`);
}
