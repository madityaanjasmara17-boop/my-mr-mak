// Kabur dari Tom: the house as data. Every coordinate is in studs, house-local:
// x east, z south, y up, floor of the ground level at y = 0. build-docs.mjs checks
// this data (overlaps, doors, reachability, distance to the nearest refuge) and draws
// the blueprint from it. The same data becomes HouseData.luau in the Roblox build.

export const LEVELS = [
  { id: 'attic', name: 'Attic', y: 76 },
  { id: 'upper', name: 'Upper floor', y: 38 },
  { id: 'ground', name: 'Ground floor', y: 0 },
  { id: 'cellar', name: 'Cellar', y: -36 },
];

export const ROOMS = [
  // Ground floor
  { id: 'nest', level: 'ground', name: 'Nest', rect: [-24, 120, 0, 160], use: 'Spawn and cheese drop. Jerry only, behind the arched hole. Safe from Tom.' },
  { id: 'living', level: 'ground', name: 'Living room', rect: [0, 96, 96, 180], use: 'First room out of the Nest. Sofa, armchair, fireplace, parrot cage.' },
  { id: 'hall', level: 'ground', name: 'Hall', rect: [96, 60, 144, 180], use: 'The exposed crossing between the Nest and the Study. Stairs up and down.' },
  { id: 'study', level: 'ground', name: 'Study (vault room)', rect: [144, 108, 240, 180], use: 'Locked. Holds the safe with the cheese.' },
  { id: 'dining', level: 'ground', name: 'Dining room', rect: [0, 24, 96, 96], use: 'Long table: open floor under it, cover from Tom\'s eye line.' },
  { id: 'pantry', level: 'ground', name: 'Pantry', rect: [96, 24, 144, 60], use: 'Small link between dining room, hall and kitchen.' },
  { id: 'kitchen', level: 'ground', name: 'Kitchen', rect: [144, 24, 240, 108], labelAt: [170, 46], use: 'Cat flap, the way out of the house at the end of a run.' },
  // Cellar
  { id: 'cellar', level: 'cellar', name: 'Main cellar', rect: [96, 84, 192, 168], use: 'Foot of the cellar stairs. Dark.' },
  { id: 'boiler', level: 'cellar', name: 'Boiler room', rect: [192, 84, 240, 168], use: 'Fuse box for the safe\'s power (Normal and up).' },
  { id: 'wine', level: 'cellar', name: 'Wine cellar', rect: [0, 96, 96, 168], use: 'Racks and barrels. Pipe up to the dining room.' },
  { id: 'coal', level: 'cellar', name: 'Coal room', rect: [96, 24, 192, 84], use: 'Dead end with a pipe up to the pantry.' },
  // Upper floor
  { id: 'landing', level: 'upper', name: 'Landing', rect: [96, 60, 144, 180], use: 'Top of the stairs. Pull-down ladder to the attic.' },
  { id: 'tomroom', level: 'upper', name: 'Tom\'s bedroom', rect: [0, 96, 96, 180], use: 'Tom\'s bed and nap spot. Likely place of the safe key.' },
  { id: 'child', level: 'upper', name: 'Child\'s room', rect: [0, 24, 96, 96], use: 'Toys, crib, toy chest. Crawl up to the attic.' },
  { id: 'bath', level: 'upper', name: 'Bathroom', rect: [144, 24, 240, 72], use: 'Clawfoot tub. Drain pipe down to the kitchen.' },
  { id: 'library', level: 'upper', name: 'Library', rect: [144, 72, 240, 180], use: 'Bookshelves and fallen books. Long sight lines.' },
  { id: 'linen', level: 'upper', name: 'Linen closet', rect: [96, 24, 144, 60], use: 'Small dead end with item spots.' },
  // Attic
  { id: 'attic', level: 'attic', name: 'Attic', rect: [24, 36, 216, 168], use: 'Spider corner in the north-west. Tom comes up on Hard and above only.' },
];

// Floor space taken by the stair flights, not walkable on that level.
export const VOIDS = [
  { level: 'ground', rect: [126, 92, 144, 144], name: 'Main stairs' },
  { level: 'upper', rect: [126, 92, 144, 144], name: 'Stairwell' },
  { level: 'cellar', rect: [126, 92, 144, 144], name: 'Cellar stairs' },
];

// axis 'x': the wall lies on x = at, the opening runs along z around center. axis 'z': the reverse.
export const DOORS = [
  { id: 'd-living-hall', a: 'living', b: 'hall', axis: 'x', at: 96, center: 130, width: 12 },
  { id: 'd-dining-hall', a: 'dining', b: 'hall', axis: 'x', at: 96, center: 78, width: 12 },
  { id: 'd-dining-living', a: 'dining', b: 'living', axis: 'z', at: 96, center: 48, width: 16, note: 'Double door' },
  { id: 'd-dining-pantry', a: 'dining', b: 'pantry', axis: 'x', at: 96, center: 42, width: 12 },
  { id: 'd-pantry-kitchen', a: 'pantry', b: 'kitchen', axis: 'x', at: 144, center: 42, width: 12 },
  { id: 'd-pantry-hall', a: 'pantry', b: 'hall', axis: 'z', at: 60, center: 120, width: 12 },
  { id: 'd-hall-kitchen', a: 'hall', b: 'kitchen', axis: 'x', at: 144, center: 78, width: 12 },
  { id: 'd-hall-study', a: 'hall', b: 'study', axis: 'x', at: 144, center: 160, width: 12, locked: true, note: 'Steel plate with padlock. Brass key.' },
  { id: 'd-cellar-boiler', a: 'cellar', b: 'boiler', axis: 'x', at: 192, center: 126, width: 12 },
  { id: 'd-cellar-wine', a: 'wine', b: 'cellar', axis: 'x', at: 96, center: 130, width: 12 },
  { id: 'd-cellar-coal', a: 'coal', b: 'cellar', axis: 'z', at: 84, center: 160, width: 12 },
  { id: 'd-landing-tomroom', a: 'tomroom', b: 'landing', axis: 'x', at: 96, center: 130, width: 12 },
  { id: 'd-landing-child', a: 'child', b: 'landing', axis: 'x', at: 96, center: 78, width: 12 },
  { id: 'd-landing-linen', a: 'linen', b: 'landing', axis: 'z', at: 60, center: 110, width: 12 },
  { id: 'd-landing-bath', a: 'landing', b: 'bath', axis: 'x', at: 144, center: 66, width: 12 },
  { id: 'd-landing-library', a: 'landing', b: 'library', axis: 'x', at: 144, center: 82, width: 12 },
  { id: 'd-nest', a: 'nest', b: 'living', axis: 'x', at: 0, center: 140, width: 4, jerryOnly: true, note: 'Arched mouse hole into the Nest' },
];

// Links between levels that both Tom and Jerry use. Length is the walking length.
export const STAIRS = [
  { id: 's-main', name: 'Main stairs', a: ['hall', 135, 147], b: ['landing', 135, 89], length: 64 },
  { id: 's-cellar', name: 'Cellar stairs', a: ['hall', 135, 89], b: ['cellar', 135, 147], length: 63 },
  { id: 's-attic', name: 'Attic ladder', a: ['landing', 110, 116], b: ['attic', 110, 116], length: 38, tomFrom: 'hard' },
];

// Mouse tunnels: Jerry only. Tom can stand at either end, never inside.
export const TUNNELS = [
  { id: 'T1', a: ['nest', -12, 122], b: ['dining', 2, 60], length: 64, name: 'Nest to dining room' },
  { id: 'T2', a: ['living', 94, 170], b: ['hall', 98, 170], length: 4, name: 'Through the living room wall' },
  { id: 'T3', a: ['dining', 70, 94], b: ['wine', 70, 98], length: 40, name: 'Pipe, dining room to wine cellar' },
  { id: 'T4', a: ['kitchen', 238, 96], b: ['boiler', 238, 96], length: 40, name: 'Pipe, kitchen to boiler room' },
  { id: 'T5', a: ['bath', 200, 26], b: ['kitchen', 200, 26], length: 42, name: 'Drain, bathroom to kitchen sink' },
  { id: 'T6', a: ['child', 20, 94], b: ['tomroom', 20, 98], length: 4, name: 'Through the bedroom wall' },
  { id: 'T7', a: ['library', 220, 74], b: ['bath', 220, 70], length: 4, name: 'Through the library wall' },
  { id: 'T8', a: ['child', 2, 50], b: ['attic', 30, 50], length: 60, name: 'Chimney crack to the attic' },
  { id: 'T9', a: ['landing', 98, 170], b: ['tomroom', 94, 170], length: 4, name: 'Through the landing wall' },
  { id: 'T10', a: ['coal', 140, 26], b: ['pantry', 140, 26], length: 40, name: 'Pipe, coal room to pantry' },
];

// Hiding spots. under = low furniture, Tom can only swipe a paw in. inside = a container Jerry climbs into.
export const HIDES = [
  { id: 'h-sofa', room: 'living', x: 24, z: 164, type: 'under', name: 'Under the sofa', asset: 'sofa' },
  { id: 'h-armchair', room: 'living', x: 24, z: 114, type: 'under', name: 'Under Tom\'s armchair', asset: 'armchair' },
  { id: 'h-hearth-boot', room: 'living', x: 62, z: 170, type: 'inside', name: 'Old boot by the fireplace', asset: 'boot' },
  { id: 'h-sideboard', room: 'dining', x: 10, z: 32, type: 'under', name: 'Under the sideboard', asset: 'sideboard' },
  { id: 'h-tureen', room: 'dining', x: 84, z: 32, type: 'inside', name: 'Fallen soup tureen', asset: 'tureen' },
  { id: 'h-diningchair', room: 'dining', x: 40, z: 84, type: 'inside', name: 'Tin behind the dining chair', asset: 'tin' },
  { id: 'h-console', room: 'hall', x: 102, z: 68, type: 'under', name: 'Under the console table', asset: 'console' },
  { id: 'h-bootrack', room: 'hall', x: 102, z: 112, type: 'inside', name: 'Boot on the rack', asset: 'boot' },
  { id: 'h-umbrella', room: 'hall', x: 136, z: 172, type: 'inside', name: 'Umbrella stand', asset: 'umbrella_stand' },
  { id: 'h-cereal', room: 'pantry', x: 132, z: 32, type: 'inside', name: 'Cereal box', asset: 'cereal_box' },
  { id: 'h-pot', room: 'kitchen', x: 154, z: 34, type: 'inside', name: 'Overturned pot', asset: 'pot' },
  { id: 'h-stove', room: 'kitchen', x: 172, z: 98, type: 'under', name: 'Under the stove', asset: 'stove' },
  { id: 'h-kitchentin', room: 'kitchen', x: 230, z: 62, type: 'inside', name: 'Tin in the low cupboard', asset: 'tin' },
  { id: 'h-desk', room: 'study', x: 172, z: 122, type: 'under', name: 'Under the desk', asset: 'desk' },
  { id: 'h-books', room: 'study', x: 196, z: 170, type: 'inside', name: 'Gap in the book stack', asset: 'book_stack' },
  { id: 'h-cabinet', room: 'study', x: 230, z: 116, type: 'under', name: 'Under the filing cabinet', asset: 'filing_cabinet' },
  { id: 'h-paint', room: 'cellar', x: 110, z: 158, type: 'inside', name: 'Empty paint can', asset: 'paint_can' },
  { id: 'h-crate', room: 'cellar', x: 178, z: 96, type: 'under', name: 'Under the crate', asset: 'crate' },
  { id: 'h-cellarcrate', room: 'cellar', x: 176, z: 160, type: 'under', name: 'Under the second crate', asset: 'crate' },
  { id: 'h-cellarshelf', room: 'cellar', x: 104, z: 92, type: 'under', name: 'Under the low shelf', asset: 'shelf' },
  { id: 'h-boiler', room: 'boiler', x: 228, z: 158, type: 'under', name: 'Behind the boiler', asset: 'boiler' },
  { id: 'h-rack', room: 'wine', x: 12, z: 126, type: 'under', name: 'Under the wine rack', asset: 'wine_rack' },
  { id: 'h-barrel', room: 'wine', x: 72, z: 158, type: 'inside', name: 'Split barrel', asset: 'barrel' },
  { id: 'h-scuttle', room: 'coal', x: 108, z: 34, type: 'inside', name: 'Coal scuttle', asset: 'coal_scuttle' },
  { id: 'h-shelf', room: 'coal', x: 178, z: 70, type: 'under', name: 'Under the shelf', asset: 'shelf' },
  { id: 'h-basket', room: 'landing', x: 104, z: 146, type: 'inside', name: 'Laundry basket', asset: 'laundry_basket' },
  { id: 'h-bed', room: 'tomroom', x: 30, z: 140, type: 'under', name: 'Under Tom\'s bed', asset: 'bed' },
  { id: 'h-slipper', room: 'tomroom', x: 84, z: 170, type: 'inside', name: 'Old slipper', asset: 'boot' },
  { id: 'h-chest', room: 'child', x: 12, z: 32, type: 'inside', name: 'Toy chest', asset: 'toy_chest' },
  { id: 'h-crib', room: 'child', x: 80, z: 36, type: 'under', name: 'Under the crib', asset: 'crib' },
  { id: 'h-horse', room: 'child', x: 80, z: 84, type: 'under', name: 'Under the rocking horse', asset: 'rocking_horse' },
  { id: 'h-tub', room: 'bath', x: 172, z: 44, type: 'under', name: 'Under the clawfoot tub', asset: 'tub' },
  { id: 'h-bookgap', room: 'library', x: 152, z: 110, type: 'inside', name: 'Gap in the bottom shelf', asset: 'bookshelf' },
  { id: 'h-readchair', room: 'library', x: 228, z: 130, type: 'under', name: 'Under the reading chair', asset: 'armchair' },
  { id: 'h-libbooks', room: 'library', x: 170, z: 170, type: 'inside', name: 'Fallen book stack', asset: 'book_stack' },
  { id: 'h-linen', room: 'linen', x: 110, z: 32, type: 'inside', name: 'Bottom linen shelf', asset: 'shelf' },
  { id: 'h-trunk', room: 'attic', x: 44, z: 150, type: 'under', name: 'Under the trunk', asset: 'trunk' },
  { id: 'h-hat', room: 'attic', x: 196, z: 48, type: 'inside', name: 'Old hat', asset: 'old_hat' },
  { id: 'h-doll', room: 'attic', x: 120, z: 56, type: 'inside', name: 'Dollhouse', asset: 'dollhouse' },
  { id: 'h-attcrate', room: 'attic', x: 196, z: 150, type: 'under', name: 'Under the crate', asset: 'crate' },
  { id: 'h-attbox', room: 'attic', x: 120, z: 150, type: 'inside', name: 'Tin among the boxes', asset: 'tin' },
];

// Spots a run can use for key items and gadgets. The solver picks them per seed.
export const ITEM_SPOTS = [
  ['i01', 'living', 60, 110], ['i02', 'living', 84, 158], ['i03', 'hall', 104, 150],
  ['i04', 'dining', 60, 42], ['i05', 'dining', 10, 88], ['i06', 'pantry', 104, 30],
  ['i07', 'kitchen', 160, 62], ['i08', 'kitchen', 228, 40], ['i09', 'cellar', 170, 150],
  ['i10', 'cellar', 110, 100], ['i11', 'boiler', 206, 100], ['i12', 'wine', 20, 110],
  ['i13', 'wine', 70, 140], ['i14', 'coal', 150, 30], ['i15', 'landing', 104, 70],
  ['i16', 'tomroom', 76, 110], ['i17', 'tomroom', 10, 170], ['i18', 'child', 30, 70],
  ['i19', 'child', 70, 50], ['i20', 'bath', 220, 30], ['i21', 'library', 160, 150],
  ['i22', 'library', 220, 100], ['i23', 'linen', 130, 50], ['i24', 'attic', 100, 130],
  ['i25', 'attic', 180, 90], ['i26', 'attic', 44, 70],
].map(([id, room, x, z]) => ({ id, room, x, z }));

// Code notes: a run shows one digit on each of as many spots as the code has digits.
export const NOTE_SPOTS = [
  { id: 'n1', room: 'hall', x: 106, z: 176, name: 'Back of a fallen photo frame' },
  { id: 'n2', room: 'living', x: 72, z: 176, name: 'Scratched into the hearth' },
  { id: 'n3', room: 'dining', x: 30, z: 30, name: 'Under a fallen plate' },
  { id: 'n4', room: 'kitchen', x: 210, z: 104, name: 'Fallen calendar' },
  { id: 'n5', room: 'wine', x: 40, z: 160, name: 'Chalk on a barrel' },
  { id: 'n6', room: 'child', x: 50, z: 30, name: 'Toy blackboard' },
  { id: 'n7', room: 'library', x: 190, z: 176, name: 'Open book on the floor' },
  { id: 'n8', room: 'attic', x: 40, z: 60, name: 'Inside the spider\'s corner' },
];

// Tom's patrol points. from = the first mode that uses the point.
export const TOM_POINTS = [
  ['p01', 'hall', 110, 170], ['p02', 'hall', 110, 70], ['p03', 'living', 50, 140], ['p04', 'dining', 50, 60],
  ['p05', 'kitchen', 190, 66], ['p06', 'pantry', 120, 42], ['p07', 'cellar', 150, 124], ['p08', 'boiler', 216, 124],
  ['p09', 'wine', 50, 130], ['p10', 'coal', 150, 54], ['p11', 'landing', 110, 100], ['p12', 'tomroom', 50, 140],
  ['p13', 'child', 50, 60], ['p14', 'bath', 190, 50], ['p15', 'library', 190, 124], ['p16', 'linen', 120, 42],
  ['p17', 'attic', 120, 100, 'Hard and up'], ['p18', 'study', 190, 140, 'Once the Study is open'],
].map(([id, room, x, z, note]) => ({ id, room, x, z, note }));

// Mousetrap spots, along the walls because that is where mice run.
export const TRAP_SPOTS = [
  ['t01', 'living', 90, 110], ['t02', 'living', 40, 176], ['t03', 'hall', 100, 136], ['t04', 'hall', 122, 100],
  ['t05', 'hall', 100, 90], ['t06', 'dining', 92, 60], ['t07', 'dining', 6, 56], ['t08', 'pantry', 138, 54],
  ['t09', 'kitchen', 148, 90], ['t10', 'kitchen', 226, 76], ['t11', 'cellar', 122, 150], ['t12', 'cellar', 188, 130],
  ['t13', 'wine', 90, 120], ['t14', 'coal', 170, 80], ['t15', 'landing', 100, 90], ['t16', 'tomroom', 90, 120],
  ['t17', 'child', 90, 90], ['t18', 'library', 148, 90], ['t19', 'bath', 148, 60], ['t20', 'attic', 110, 104],
].map(([id, room, x, z]) => ({ id, room, x, z }));

// Fixed set pieces with their gameplay role.
export const SET_PIECES = [
  { id: 'spawn', room: 'nest', x: -12, z: 140, name: 'Jerry spawn', role: 'Every run and every new day starts here', mark: 'spawn' },
  { id: 'drop', room: 'nest', x: -18, z: 150, name: 'Cheese drop', role: 'Delivered cheese piles up here, visible from the bed', mark: 'goal' },
  { id: 'safe', room: 'study', x: 216, z: 168, name: 'Floor safe', role: 'Holds the cheese. 14 × 14 × 18 studs', mark: 'goal' },
  { id: 'dial', room: 'study', x: 206, z: 164, name: 'Book steps to the dial', role: 'Stack of books, climbed to reach the dial 9 studs up', mark: 'prop' },
  { id: 'padlock', room: 'hall', x: 141, z: 160, name: 'Padlock plate', role: 'Brass key opens the Study', mark: 'lock' },
  { id: 'fusebox', room: 'boiler', x: 236, z: 126, name: 'Fuse box', role: 'Fuse powers the safe (Normal and up)', mark: 'lock' },
  { id: 'flap', room: 'kitchen', x: 192, z: 26, name: 'Cat flap', role: 'Exit of the Last Run. Hold 3 seconds to unlatch', mark: 'goal' },
  { id: 'cage', room: 'living', x: 90, z: 102, name: 'Parrot cage', role: 'Parrot sees 36 studs. Guards the door to the hall', mark: 'npc' },
  { id: 'web', room: 'attic', x: 52, z: 66, name: 'Spider web', role: 'Spider home. Guards spot i26 and note n8', mark: 'npc' },
  { id: 'tombed', room: 'tomroom', x: 40, z: 150, name: 'Tom\'s nap spot A', role: 'Bed', mark: 'npc' },
  { id: 'tomchair', room: 'living', x: 30, z: 120, name: 'Tom\'s nap spot B', role: 'Armchair', mark: 'npc' },
  { id: 'tomstart', room: 'library', x: 190, z: 124, name: 'Tom start, day 1', role: 'Later days: the patrol point farthest from the Nest', mark: 'npc' },
];

// Floor patches that always creak, and vases that fall when brushed.
export const CREAK = [
  { room: 'hall', rect: [98, 118, 124, 136] },
  { room: 'dining', rect: [40, 40, 60, 60] },
  { room: 'kitchen', rect: [180, 70, 204, 88] },
  { room: 'landing', rect: [98, 100, 124, 118] },
  { room: 'library', rect: [180, 120, 204, 146] },
];
export const VASES = [
  ['v1', 'living', 88, 176], ['v2', 'hall', 100, 124], ['v3', 'dining', 92, 88],
  ['v4', 'landing', 100, 174], ['v5', 'library', 236, 176], ['v6', 'tomroom', 90, 100],
].map(([id, room, x, z]) => ({ id, room, x, z }));
