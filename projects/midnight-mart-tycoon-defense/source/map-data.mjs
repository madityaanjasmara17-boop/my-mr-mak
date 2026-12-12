// Midnight Mart: Tycoon Defense - single source of truth for the map and the
// gameplay tables. The place builder (tools/build-place.mjs) turns this into
// MidnightMart.rbxlx and into the generated Luau module Shared/MartData.

export const GAME = {
  id: 'midnight-mart-tycoon-defense',
  title: 'Midnight Mart: Tycoon Defense',
  plotWidth: 64,
  plotDepth: 102,
  plotGap: 12,
  plotOffsets: [0, 76, 152, 228],
  streetZ: -24,
  sidewalkZ: 0,
  facadeZ: 8,
  backRoomZ: 80,
  backWallZ: 92,
  alleyEndZ: 110,
  ceilingY: 18,
  maxPlayers: 4,
  daySeconds: 30,
  waveStartDelay: 4,
  checkpointWaves: [1, 6, 11, 16],
};

export const PALETTE = {
  asphalt: '#14161f',
  asphaltLine: '#4a4f5e',
  sidewalk: '#2a2e38',
  sidewalkLine: '#3b4150',
  wall: '#1d2a36',
  wallTrim: '#25384a',
  floor: '#cfc6b4',
  floorAlt: '#b8ae9c',
  path: '#8e8676',
  ceiling: '#33404d',
  neonCyan: '#2ee6ff',
  neonMagenta: '#ff3bd4',
  neonWarm: '#ffd27a',
  glass: '#8fdcff',
  metal: '#59636f',
  darkMetal: '#2b333d',
  bin: '#3c4a3a',
  gold: '#f5c542',
  register: '#ffd34d',
  fridge: '#8fd8ff',
  wood: '#6b4b31',
  red: '#c8402f',
  signBlue: '#0d1a24',
};

export const SHELVES = [
  { id: 'noodle', name: 'Rak Mie Instan', tier: 1, cost: 0, stock: 30, unitCost: 4, sale: 10, color: '#e0b23c' },
  { id: 'soda', name: 'Kulkas Soda', tier: 1, cost: 250, stock: 40, unitCost: 6, sale: 15, color: '#5fb7ff' },
  { id: 'snack', name: 'Rak Camilan', tier: 2, cost: 600, stock: 50, unitCost: 8, sale: 20, color: '#e8734a' },
  { id: 'icecream', name: 'Freezer Es Krim', tier: 3, cost: 1200, stock: 60, unitCost: 10, sale: 28, color: '#8fd8ff' },
  { id: 'magazine', name: 'Rak Majalah', tier: 4, cost: 2000, stock: 80, unitCost: 12, sale: 36, color: '#c68ce8' },
  { id: 'hotfood', name: 'Counter Makanan Panas', tier: 5, cost: 3500, stock: 100, unitCost: 15, sale: 50, color: '#ff9a3c' },
];

export const TOWERS = [
  { id: 'mop', name: 'Ember Pel', tier: 1, cost: 120, damage: 10, range: 4, rate: 8, kind: 'trap', stun: 2, color: '#6fb7ff' },
  { id: 'fan', name: 'Kipas Freezer', tier: 1, cost: 150, damage: 3, range: 10, rate: 1, kind: 'cone', slow: 0.3, color: '#8fd8ff' },
  { id: 'soda', name: 'Turret Soda', tier: 2, cost: 200, damage: 12, range: 22, rate: 1.2, kind: 'single', color: '#ff5a5a' },
  { id: 'scanner', name: 'Price Scanner', tier: 3, cost: 250, damage: 0, range: 18, rate: 1, kind: 'mark', mark: 6, color: '#7bffb0' },
  { id: 'guard', name: 'Satpam', tier: 3, cost: 350, damage: 18, range: 6, rate: 1, kind: 'melee', hp: 400, color: '#3c5a8a' },
  { id: 'speaker', name: 'Speaker Toa', tier: 4, cost: 400, damage: 25, range: 14, rate: 3, kind: 'pulse', fear: 5, color: '#ffd34d' },
  { id: 'barricade', name: 'Barikade Troli', tier: 1, cost: 100, damage: 0, range: 5, rate: 0, kind: 'wall', hp: 500, color: '#b9b2a4' },
  { id: 'pad9', name: 'Pad Ekstra', tier: 5, cost: 2500, damage: 0, range: 0, rate: 0, kind: 'pad', color: '#5fe0a0' },
];

export const ENEMIES = {
  shoplifter: { name: 'Pencuri', hp: 60, speed: 8, leak: 8, steal: 40, target: 'shelf', reward: 20 },
  raccoon: { name: 'Rakun', hp: 35, speed: 12, leak: 3, steal: 2, target: 'shelf', reward: 12 },
  trolley: { name: 'Pendorong Troli', hp: 220, speed: 5, leak: 15, steal: 0, target: 'safe', reward: 45 },
  zombie: { name: 'Pelanggan Zombie', hp: 140, speed: 6, leak: 10, steal: 0, target: 'safe', revive: 70, reward: 35 },
  robber: { name: 'Perampok Bertopeng', hp: 900, speed: 7, leak: 25, steal: 0, target: 'safe', boss: true, reward: 260 },
  karen: { name: 'Karen', hp: 1200, speed: 5, leak: 25, steal: 0, target: 'safe', boss: true, buff: 16, reward: 300 },
  raccoonking: { name: 'Raja Rakun', hp: 1500, speed: 6, leak: 25, steal: 0, target: 'safe', boss: true, summon: 8, reward: 340 },
  inspector: { name: 'Inspektur', hp: 2200, speed: 4, leak: 40, steal: 0, target: 'safe', boss: true, disable: 6, shield: 3, reward: 450 },
};

export const WAVES = [
  { wave: 1, enemies: [['shoplifter', 2]], boss: null },
  { wave: 2, enemies: [['shoplifter', 3]], boss: null },
  { wave: 3, enemies: [['shoplifter', 5]], boss: null },
  { wave: 4, enemies: [['shoplifter', 4], ['raccoon', 2]], boss: null },
  { wave: 5, enemies: [['robber', 1], ['shoplifter', 3]], boss: 'robber' },
  { wave: 6, enemies: [['shoplifter', 5], ['raccoon', 2]], boss: null },
  { wave: 7, enemies: [['shoplifter', 4], ['trolley', 1]], boss: null },
  { wave: 8, enemies: [['shoplifter', 6], ['raccoon', 3]], boss: null },
  { wave: 9, enemies: [['shoplifter', 4], ['trolley', 2], ['raccoon', 2]], boss: null },
  { wave: 10, enemies: [['karen', 1], ['shoplifter', 4]], boss: 'karen' },
  { wave: 11, enemies: [['shoplifter', 6], ['zombie', 1]], boss: null },
  { wave: 12, enemies: [['raccoon', 5], ['trolley', 2]], boss: null },
  { wave: 13, enemies: [['shoplifter', 6], ['zombie', 2]], boss: null },
  { wave: 14, enemies: [['trolley', 3], ['zombie', 2], ['shoplifter', 4]], boss: null },
  { wave: 15, enemies: [['raccoonking', 1], ['raccoon', 4]], boss: 'raccoonking' },
  { wave: 16, enemies: [['shoplifter', 5], ['zombie', 2], ['trolley', 1]], boss: null, staff: true },
  { wave: 17, enemies: [['raccoon', 6], ['zombie', 3]], boss: null, staff: true },
  { wave: 18, enemies: [['trolley', 3], ['zombie', 3], ['shoplifter', 4]], boss: null, staff: true },
  { wave: 19, enemies: [['shoplifter', 8], ['zombie', 3], ['raccoon', 3], ['trolley', 2]], boss: null, staff: true },
  { wave: 20, enemies: [['inspector', 1], ['shoplifter', 4], ['zombie', 3], ['trolley', 2], ['raccoon', 3]], boss: 'inspector', staff: true },
];

export const SHELF_SLOTS = [
  { id: 'S1', x: 9, z: 23, faces: 'east' },
  { id: 'S2', x: 55, z: 23, faces: 'west' },
  { id: 'S3', x: 9, z: 45, faces: 'east' },
  { id: 'S4', x: 55, z: 45, faces: 'west' },
  { id: 'S5', x: 9, z: 67, faces: 'east' },
  { id: 'S6', x: 55, z: 67, faces: 'west' },
  { id: 'S7', x: 20, z: 78, faces: 'north', tier: 4 },
  { id: 'S8', x: 44, z: 78, faces: 'north', tier: 5 },
];

export const PADS = [
  { id: 1, x: 22, z: 16, tier: 1 },
  { id: 2, x: 42, z: 30, tier: 2 },
  { id: 3, x: 58, z: 44, tier: 2 },
  { id: 4, x: 42, z: 56, tier: 3 },
  { id: 5, x: 6, z: 44, tier: 3 },
  { id: 6, x: 32, z: 36, tier: 4, onPath: true },
  { id: 7, x: 32, z: 58, tier: 4, onPath: true },
  { id: 8, x: 32, z: 78, tier: 2 },
  { id: 9, x: 54, z: 66, tier: 5, pass: 199 },
];

export const PATH_POINTS = [
  [32, -18], [32, 0], [32, 12], [32, 24], [48, 24], [48, 48],
  [16, 48], [16, 68], [32, 68], [32, 80], [32, 86],
];

export const STAFF_PATH_POINTS = [
  [66, 106], [61, 102], [61, 34], [48, 34],
];

export const PLAYER_SPAWN = { x: 48, y: 3, z: 78 };
export const CUSTOMER_SPAWN = { x: 32, z: -4 };
export const REGISTER = { x: 48, z: 75 };
export const SAFE = { x: 32, z: 86 };
export const NEON_SIGN = { x: 32, y: 19, z: 5.5 };

export const TIERS = [
  { tier: 1, reputation: 0, hpScale: 1 },
  { tier: 2, reputation: 60, hpScale: 1.15 },
  { tier: 3, reputation: 180, hpScale: 1.3 },
  { tier: 4, reputation: 400, hpScale: 1.45 },
  { tier: 5, reputation: 800, hpScale: 1.6 },
];

export const STORE_ITEMS = [
  { id: 'vip', name: 'VIP Card', type: 'pass', price: 149 },
  { id: 'stocker', name: 'Auto-Stocker', type: 'pass', price: 99 },
  { id: 'pad', name: 'Extra Build Pad', type: 'pass', price: 199 },
  { id: 'cash1000', name: 'Pocket Cash', type: 'product', price: 25, cash: 1000 },
  { id: 'cash6000', name: 'Cash Crate', type: 'product', price: 99, cash: 6000 },
  { id: 'repair', name: 'Emergency Repair', type: 'product', price: 15, rating: 50 },
  { id: 'double', name: 'Double Shift', type: 'product', price: 35, double: 600 },
];
