// Builds MidnightMart.rbxlx from source/map-data.mjs and the Luau in src/.
// No external tools: the XML is written directly so the map, the lighting and
// every script land in one place file that Roblox Studio opens.
//
//   node projects/midnight-mart-tycoon-defense/tools/build-place.mjs
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  CUSTOMER_SPAWN, GAME, NEON_SIGN, PADS, PALETTE, PATH_POINTS, PLAYER_SPAWN, REGISTER, SAFE,
  SHELF_SLOTS, STAFF_PATH_POINTS, WAVES, SHELVES, TOWERS, ENEMIES, TIERS, STORE_ITEMS,
} from '../source/map-data.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const outFile = path.join(root, 'build', 'MidnightMart.rbxlx');

const MATERIAL = {
  plastic: 256, smooth: 272, neon: 288, glass: 1568, concrete: 816,
  wood: 512, brick: 848, fabric: 1312, corroded: 1040, diamond: 1088, foil: 1200,
};
const SHAPE = { ball: 0, block: 1, cylinder: 2, wedge: 3, corner: 4 };
const FONT = { gotham: 17, gothamBold: 19, gothamBlack: 20, fredoka: 26, arcade: 13, code: 10, luckiest: 32, creepster: 23 };

const esc = (s) => String(s)
  .replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;')
  .replaceAll('"', '&quot;').replaceAll("'", '&apos;');

const hexToRgb = (hex) => {
  const h = hex.replace('#', '');
  return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
};
const color3uint8 = (hex) => {
  const [r, g, b] = hexToRgb(hex);
  return 0xff000000 + (r << 16) + (g << 8) + b;
};
const color3 = (hex) => {
  const [r, g, b] = hexToRgb(hex);
  return `<Color3 name="Color"><R>${(r / 255).toFixed(4)}</R><G>${(g / 255).toFixed(4)}</G><B>${(b / 255).toFixed(4)}</B></Color3>`;
};

const rad = (d) => (d * Math.PI) / 180;
function rotation(rx = 0, ry = 0, rz = 0) {
  const cx = Math.cos(rad(rx)), sx = Math.sin(rad(rx));
  const cy = Math.cos(rad(ry)), sy = Math.sin(rad(ry));
  const cz = Math.cos(rad(rz)), sz = Math.sin(rad(rz));
  const mul = (a, b) => [
    a[0] * b[0] + a[1] * b[3] + a[2] * b[6], a[0] * b[1] + a[1] * b[4] + a[2] * b[7], a[0] * b[2] + a[1] * b[5] + a[2] * b[8],
    a[3] * b[0] + a[4] * b[3] + a[5] * b[6], a[3] * b[1] + a[4] * b[4] + a[5] * b[7], a[3] * b[2] + a[4] * b[5] + a[5] * b[8],
    a[6] * b[0] + a[7] * b[3] + a[8] * b[6], a[6] * b[1] + a[7] * b[4] + a[8] * b[7], a[6] * b[2] + a[7] * b[5] + a[8] * b[8],
  ];
  const Ry = [cy, 0, sy, 0, 1, 0, -sy, 0, cy];
  const Rx = [1, 0, 0, 0, cx, -sx, 0, sx, cx];
  const Rz = [cz, -sz, 0, sz, cz, 0, 0, 0, 1];
  return mul(mul(Ry, Rx), Rz);
}
const cframe = (x, y, z, rx = 0, ry = 0, rz = 0) => {
  const m = rotation(rx, ry, rz);
  const n = (v) => (Math.abs(v) < 1e-9 ? '0' : v.toFixed(6));
  return `<CoordinateFrame name="CFrame"><X>${n(x)}</X><Y>${n(y)}</Y><Z>${n(z)}</Z>`
    + `<R00>${n(m[0])}</R00><R01>${n(m[1])}</R01><R02>${n(m[2])}</R02>`
    + `<R10>${n(m[3])}</R10><R11>${n(m[4])}</R11><R12>${n(m[5])}</R12>`
    + `<R20>${n(m[6])}</R20><R21>${n(m[7])}</R21><R22>${n(m[8])}</R22></CoordinateFrame>`;
};

let ref = 0;
const nextRef = () => `RBX${ref++}`;

function part(o) {
  const {
    name = 'Part', x = 0, y = 0, z = 0, sx = 1, sy = 1, sz = 1,
    color = PALETTE.wall, material = 'smooth', transparency = 0, shape = 'block',
    rx = 0, ry = 0, rz = 0, canCollide = true, anchored = true, reflectance = 0,
    children = '', castShadow = true,
  } = o;
  return `<Item class="Part" referent="${nextRef()}"><Properties>`
    + `<string name="Name">${esc(name)}</string><bool name="Anchored">${anchored}</bool>`
    + `<bool name="CanCollide">${canCollide}</bool><bool name="CastShadow">${castShadow}</bool>`
    + `<Color3uint8 name="Color3uint8">${color3uint8(color)}</Color3uint8>`
    + cframe(x, y, z, rx, ry, rz)
    + `<token name="Material">${MATERIAL[material] ?? MATERIAL.smooth}</token>`
    + `<float name="Reflectance">${reflectance}</float><float name="Transparency">${transparency}</float>`
    + `<Vector3 name="size"><X>${sx}</X><Y>${sy}</Y><Z>${sz}</Z></Vector3>`
    + `<token name="shape">${SHAPE[shape] ?? 1}</token>`
    + `<token name="TopSurface">0</token><token name="BottomSurface">0</token>`
    + `</Properties>${children}</Item>`;
}

function pointLight({ name = 'Lamp', color = PALETTE.neonWarm, brightness = 2, range = 18, enabled = true, shadows = false }) {
  return `<Item class="PointLight" referent="${nextRef()}"><Properties>`
    + `<string name="Name">${esc(name)}</string><bool name="Enabled">${enabled}</bool>`
    + `<bool name="Shadows">${shadows}</bool><float name="Brightness">${brightness}</float>`
    + `<float name="Range">${range}</float>${color3(color)}</Properties></Item>`;
}

function billboard({ name = 'Sign', text, color = PALETTE.neonCyan, size = [26, 5], y = 0, z = 0, x = 0, font = 'gothamBlack', scaled = true, maxDistance = 400, outline = true }) {
  return `<Item class="BillboardGui" referent="${nextRef()}"><Properties>`
    + `<string name="Name">${esc(name)}</string><bool name="AlwaysOnTop">false</bool>`
    + `<float name="Brightness">1</float><float name="LightInfluence">0</float>`
    + `<UDim2 name="Size"><XS>${size[0]}</XS><XO>0</XO><YS>${size[1]}</YS><YO>0</YO></UDim2>`
    + `<Vector3 name="StudsOffset"><X>${x}</X><Y>${y}</Y><Z>${z}</Z></Vector3>`
    + `<float name="MaxDistance">${maxDistance}</float><bool name="ResetOnSpawn">false</bool>`
    + `<token name="ZIndexBehavior">1</token></Properties>`
    + `<Item class="TextLabel" referent="${nextRef()}"><Properties>`
    + `<string name="Name">Text</string><string name="Text">${esc(text)}</string>`
    + `<bool name="TextScaled">${scaled}</bool><bool name="TextWrapped">true</bool>`
    + `<float name="BackgroundTransparency">1</float><float name="TextStrokeTransparency">${outline ? 0.2 : 1}</float>`
    + `<token name="Font">${FONT[font] ?? FONT.gothamBold}</token>${color3(color)}`
    + `<Color3 name="TextStrokeColor3"><R>0</R><G>0</G><B>0</B></Color3>`
    + `<UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2>`
    + `</Properties></Item></Item>`;
}

function model(name, children) {
  return `<Item class="Model" referent="${nextRef()}"><Properties><string name="Name">${esc(name)}</string></Properties>${children}</Item>`;
}
function folder(name, children) {
  return `<Item class="Folder" referent="${nextRef()}"><Properties><string name="Name">${esc(name)}</string></Properties>${children}</Item>`;
}

// ---------------------------------------------------------------- the street
function street() {
  const p = [];
  const mid = (GAME.plotOffsets[3] + GAME.plotWidth + 8 + (GAME.plotOffsets[0] - 8)) / 2;
  const width = 308;
  p.push(part({ name: 'Road', x: 146, y: -0.5, z: -12, sx: width, sy: 1, sz: 24, color: PALETTE.asphalt, material: 'concrete' }));
  p.push(part({ name: 'Sidewalk', x: 146, y: 0.3, z: 4, sx: width, sy: 0.6, sz: 8, color: PALETTE.sidewalk, material: 'concrete' }));
  p.push(part({ name: 'Curb', x: 146, y: 0.35, z: 0, sx: width, sy: 0.7, sz: 0.6, color: PALETTE.sidewalkLine, material: 'concrete' }));
  p.push(part({ name: 'Gutter', x: 146, y: 0.02, z: -0.9, sx: width, sy: 0.06, sz: 1.2, color: '#0d0f16', material: 'smooth', canCollide: false }));
  for (let i = 0; i < 22; i++) {
    p.push(part({ name: 'RoadDash', x: -6 + i * 14, y: 0.03, z: -14, sx: 6, sy: 0.06, sz: 0.5, color: PALETTE.asphaltLine, material: 'smooth', canCollide: false }));
  }
  p.push(part({ name: 'RoadLine', x: 146, y: 0.03, z: -20, sx: width, sy: 0.05, sz: 0.4, color: PALETTE.asphaltLine, material: 'smooth', canCollide: false }));
  for (let i = 0; i < 6; i++) {
    p.push(part({ name: 'Manhole', x: 30 + i * 46, y: 0.04, z: -8, sx: 0.12, sy: 4, sz: 4, color: '#20242c', material: 'diamond', shape: 'cylinder', rz: 90, canCollide: false }));
  }
  // Street lamps every 64 studs, warm pools of light on the sidewalk.
  for (const lx of [10, 90, 170, 250]) {
    p.push(part({ name: 'LampPole', x: lx, y: 8.6, z: -1.5, sx: 0.5, sy: 16, sz: 0.5, color: PALETTE.darkMetal, material: 'corroded' }));
    p.push(part({ name: 'LampArm', x: lx, y: 16.2, z: 0.6, sx: 0.4, sy: 0.4, sz: 4.4, color: PALETTE.darkMetal, material: 'corroded' }));
    p.push(part({
      name: 'LampHead', x: lx, y: 15.9, z: 2.6, sx: 1.8, sy: 0.5, sz: 1.6,
      color: PALETTE.neonWarm, material: 'neon', canCollide: false,
      children: pointLight({ color: PALETTE.neonWarm, brightness: 1.8, range: 26 }),
    }));
  }
  return model('Street', p.join(''));
}

// Silhouettes on the far side of the road so the street reads as a street.
function distance() {
  const p = [];
  const heights = [46, 34, 58, 40, 52, 30, 62, 44];
  heights.forEach((h, i) => {
    const x = -10 + i * 42;
    p.push(part({ name: 'Building', x, y: h / 2, z: -42, sx: 34, sy: h, sz: 26, color: '#0b121b', material: 'concrete' }));
    p.push(part({ name: 'NeonBand', x, y: 6, z: -28.8, sx: 34, sy: 0.5, sz: 0.2, color: i % 2 ? PALETTE.neonMagenta : PALETTE.neonCyan, material: 'neon', canCollide: false }));
    for (let w = 0; w < 3; w++) {
      p.push(part({
        name: 'Window', x: x - 10 + w * 10, y: 14 + (w % 2) * 8, z: -28.9, sx: 4.5, sy: 6, sz: 0.2,
        color: w % 2 ? '#3a4a63' : '#2c3a50', material: 'glass', transparency: 0.35, canCollide: false,
      }));
    }
  });
  return model('Distance', p.join(''));
}

// ---------------------------------------------------------------- one store
function plot(ox, label) {
  const p = [];
  const X = (v) => ox + v;
  const floorColor = PALETTE.floor;

  // Floor, in alternating tile bands, plus the marked enemy lane.
  p.push(part({ name: 'Floor', x: X(32), y: 0.3, z: 50, sx: 64, sy: 0.6, sz: 84, color: floorColor, material: 'smooth' }));
  for (let i = 0; i < 5; i++) {
    p.push(part({ name: 'TileBand', x: X(32), y: 0.61, z: 12 + i * 16, sx: 64, sy: 0.02, sz: 15, color: PALETTE.floorAlt, material: 'smooth', canCollide: false }));
  }
  for (let i = 0; i < PATH_POINTS.length - 1; i++) {
    const [x1, z1] = PATH_POINTS[i];
    const [x2, z2] = PATH_POINTS[i + 1];
    const horizontal = z1 === z2;
    p.push(part({
      name: 'PathMark', x: X((x1 + x2) / 2), y: 0.63, z: (z1 + z2) / 2,
      sx: horizontal ? Math.abs(x2 - x1) + 1 : 8, sy: 0.03, sz: horizontal ? 8 : Math.abs(z2 - z1) + 1,
      color: PALETTE.path, material: 'smooth', transparency: 0.55, canCollide: false,
    }));
  }
  // Queue lane, 8 studs east of the combat path.
  p.push(part({ name: 'QueueLine', x: X(40), y: 0.63, z: 67, sx: 0.4, sy: 0.05, sz: 8, color: '#6fb7ff', material: 'neon', transparency: 0.5, canCollide: false }));

  // Shell.
  p.push(part({ name: 'WallLeft', x: X(0.5), y: 9.3, z: 50, sx: 1, sy: 17.4, sz: 84, color: PALETTE.wall, material: 'concrete' }));
  p.push(part({ name: 'WallRight', x: X(63.5), y: 9.3, z: 50, sx: 1, sy: 17.4, sz: 84, color: PALETTE.wall, material: 'concrete' }));
  p.push(part({ name: 'WallBack', x: X(29), y: 9.3, z: 91.5, sx: 58, sy: 17.4, sz: 1, color: PALETTE.wall, material: 'concrete' }));
  p.push(part({ name: 'WallBackTop', x: X(61), y: 14.7, z: 91.5, sx: 6, sy: 6.6, sz: 1, color: PALETTE.wall, material: 'concrete' }));
  p.push(part({ name: 'WallFrontTop', x: X(32), y: 16, z: 7.5, sx: 64, sy: 4, sz: 1, color: PALETTE.wallTrim, material: 'concrete' }));
  p.push(part({ name: 'WallTrimLeft', x: X(0.6), y: 1.6, z: 50, sx: 1.2, sy: 2, sz: 84, color: PALETTE.wallTrim, material: 'concrete' }));
  p.push(part({ name: 'WallTrimRight', x: X(63.4), y: 1.6, z: 50, sx: 1.2, sy: 2, sz: 84, color: PALETTE.wallTrim, material: 'concrete' }));

  // Glass front, two bays around the always-open door.
  for (const [cx, w] of [[13, 26], [51, 26]]) {
    p.push(part({
      name: 'Glass', x: X(cx), y: 7.4, z: 7.5, sx: w, sy: 13.6, sz: 0.25,
      color: PALETTE.glass, material: 'glass', transparency: 0.5, reflectance: 0.18, canCollide: false,
    }));
  }
  for (const mx of [4, 13, 22, 42, 51, 60]) {
    p.push(part({ name: 'Mullion', x: X(mx), y: 7.4, z: 7.4, sx: 0.35, sy: 13.6, sz: 0.4, color: PALETTE.darkMetal, material: 'smooth' }));
  }
  for (const dx of [26, 38]) {
    p.push(part({ name: 'DoorColumn', x: X(dx), y: 7.4, z: 7.4, sx: 1, sy: 13.6, sz: 1, color: PALETTE.darkMetal, material: 'smooth' }));
  }
  p.push(part({ name: 'DoorHeader', x: X(32), y: 14.4, z: 7.4, sx: 13, sy: 0.8, sz: 1, color: PALETTE.darkMetal, material: 'smooth' }));
  p.push(part({ name: 'DoorMat', x: X(32), y: 0.64, z: 5, sx: 12, sy: 0.08, sz: 5, color: '#2f3a45', material: 'fabric', canCollide: false }));

  // Rolling shutter above the glass; the server lowers it at night.
  p.push(part({ name: 'Shutter', x: X(32), y: 15.2, z: 7.1, sx: 40, sy: 3.2, sz: 0.35, color: '#4a545f', material: 'diamond', canCollide: false }));
  p.push(part({ name: 'ShutterBox', x: X(32), y: 16.9, z: 7.1, sx: 42, sy: 1.4, sz: 0.9, color: PALETTE.darkMetal, material: 'corroded' }));

  // Ceiling, light panels and warm pools.
  p.push(part({ name: 'Ceiling', x: X(32), y: 18.3, z: 50, sx: 64, sy: 0.6, sz: 84, color: PALETTE.ceiling, material: 'concrete' }));
  let panel = 0;
  for (const [lx, lz] of [[14, 20], [32, 20], [50, 20], [14, 44], [32, 44], [50, 44], [14, 68], [32, 68], [50, 68]]) {
    panel += 1;
    p.push(part({
      name: 'LightPanel', x: X(lx), y: 17.95, z: lz, sx: 8, sy: 0.12, sz: 3,
      color: '#fff4d0', material: 'neon', canCollide: false,
      children: (panel % 2 === 1)
        ? pointLight({ name: 'PanelLight', color: '#ffe9b8', brightness: 0.9, range: 30 })
        : '',
    }));
  }
  // Cold blue over the freezer side, warm over the hot food counter.
  p.push(part({
    name: 'FridgeGlow', x: X(52), y: 8, z: 45, sx: 0.4, sy: 0.4, sz: 18,
    color: PALETTE.fridge, material: 'neon', canCollide: false,
    children: pointLight({ color: PALETTE.fridge, brightness: 1.2, range: 20 }),
  }));

  // Roomy interior shell above the shop.
  p.push(part({ name: 'Roof', x: X(32), y: 19.1, z: 50, sx: 66, sy: 1, sz: 86, color: '#151d26', material: 'concrete' }));
  for (const [px, pz, sx, sz] of [[32, 7.5, 66, 1], [32, 92.5, 66, 1], [0, 50, 1, 86], [64, 50, 1, 86]]) {
    p.push(part({ name: 'Parapet', x: X(px), y: 20.2, z: pz, sx, sy: 1.2, sz, color: '#101820', material: 'concrete' }));
  }
  p.push(part({ name: 'ACUnit', x: X(12), y: 20.4, z: 20, sx: 6, sy: 2.6, sz: 5, color: PALETTE.metal, material: 'diamond' }));
  p.push(part({ name: 'ACUnit', x: X(50), y: 20.4, z: 62, sx: 6, sy: 2.6, sz: 5, color: PALETTE.metal, material: 'diamond' }));

  // Awning over the sidewalk with a neon edge.
  p.push(part({ name: 'Awning', x: X(32), y: 10.2, z: 3.6, sx: 62, sy: 0.35, sz: 6.4, color: '#202b36', material: 'fabric' }));
  p.push(part({ name: 'AwningNeon', x: X(32), y: 10.2, z: 0.5, sx: 62, sy: 0.18, sz: 0.3, color: PALETTE.neonMagenta, material: 'neon', canCollide: false }));

  // Neon sign over the door.
  p.push(part({
    name: 'SignBoard', x: X(NEON_SIGN.x), y: 21.6, z: 6.8, sx: 40, sy: 6, sz: 0.8, color: PALETTE.signBlue, material: 'smooth',
    children: billboard({ name: 'StoreName', text: 'MIDNIGHT MART', color: '#7ff6ff', size: [34, 3.4], y: 0.6, z: -0.8, font: 'gothamBlack' })
      + billboard({ name: 'StoreSub', text: '24 JAM · BUKA TERUS', color: '#ff8ae6', size: [24, 1.5], y: -1.9, z: -0.8, font: 'gothamBold' }),
  }));
  p.push(part({ name: 'SignTop', x: X(32), y: 24.7, z: 6.4, sx: 41, sy: 0.4, sz: 0.4, color: PALETTE.neonCyan, material: 'neon', canCollide: false }));
  p.push(part({ name: 'SignBottom', x: X(32), y: 18.5, z: 6.4, sx: 41, sy: 0.4, sz: 0.4, color: PALETTE.neonCyan, material: 'neon', canCollide: false }));
  p.push(part({ name: 'SignSideL', x: X(11.6), y: 21.6, z: 6.4, sx: 0.4, sy: 6, sz: 0.4, color: PALETTE.neonMagenta, material: 'neon', canCollide: false }));
  p.push(part({ name: 'SignSideR', x: X(52.4), y: 21.6, z: 6.4, sx: 0.4, sy: 6, sz: 0.4, color: PALETTE.neonMagenta, material: 'neon', canCollide: false }));
  p.push(part({
    name: 'SignGlow', x: X(32), y: 21.6, z: 7.3, sx: 30, sy: 4, sz: 0.2, color: PALETTE.neonCyan, material: 'neon', transparency: 0.75, canCollide: false,
    children: pointLight({ color: PALETTE.neonCyan, brightness: 1.4, range: 26 }),
  }));

  // Shelf slots: a faint outline on the floor until a shelf is bought.
  for (const slot of SHELF_SLOTS) {
    p.push(part({
      name: `Slot_${slot.id}`, x: X(slot.x), y: 0.64, z: slot.z,
      sx: 10.5, sy: 0.03, sz: 14.5, color: '#a89e8c', material: 'smooth', transparency: 0.75, canCollide: false,
    }));
  }
  // Tower pads, glowing and named for the build code.
  for (const pad of PADS) {
    p.push(part({
      name: `Pad_${pad.id}`, x: X(pad.x), y: 0.78, z: pad.z, sx: 0.3, sy: 5.4, sz: 5.4,
      color: '#5fe0a0', material: 'neon', transparency: 0.35, shape: 'cylinder', rz: 90, canCollide: false,
    }));
    p.push(part({
      name: `PadBase_${pad.id}`, x: X(pad.x), y: 0.66, z: pad.z, sx: 0.12, sy: 6, sz: 6,
      color: '#26343f', material: 'diamond', shape: 'cylinder', rz: 90, canCollide: false,
    }));
  }

  // Checkout.
  p.push(part({ name: 'Counter', x: X(REGISTER.x), y: 2.6, z: REGISTER.z, sx: 16, sy: 4, sz: 5, color: PALETTE.darkMetal, material: 'smooth' }));
  p.push(part({ name: 'CounterTop', x: X(REGISTER.x), y: 4.75, z: REGISTER.z, sx: 16.4, sy: 0.32, sz: 5.4, color: PALETTE.wood, material: 'wood' }));
  p.push(part({
    name: 'Register', x: X(50), y: 5.6, z: 75, sx: 2.4, sy: 1.4, sz: 1.8, color: PALETTE.register, material: 'smooth',
    children: pointLight({ color: PALETTE.register, brightness: 0.8, range: 10 }),
  }));
  p.push(part({ name: 'RegisterScreen', x: X(50), y: 6.3, z: 74, sx: 1.6, sy: 0.9, sz: 0.15, color: '#8effc9', material: 'neon', canCollide: false, rx: -20 }));
  p.push(part({ name: 'Scanner', x: X(45), y: 5.2, z: 75, sx: 1.6, sy: 0.5, sz: 1.2, color: '#2b333d', material: 'diamond' }));
  p.push(part({ name: 'QueueSticker', x: X(40), y: 0.65, z: 67, sx: 0.04, sy: 3, sz: 3, color: '#6fb7ff', material: 'neon', transparency: 0.45, canCollide: false, shape: 'cylinder', rz: 90 }));

  // Back room: safe, crates, staff door.
  p.push(part({ name: 'SafeBody', x: X(32), y: 4.6, z: 88, sx: 12, sy: 8, sz: 5, color: '#2b333d', material: 'diamond', reflectance: 0.05 }));
  p.push(part({ name: 'SafeDoor', x: X(32), y: 4.6, z: 85.4, sx: 8, sy: 6.4, sz: 0.4, color: PALETTE.gold, material: 'corroded', reflectance: 0.1 }));
  p.push(part({
    name: 'SafeDial', x: X(32), y: 4.6, z: 85.1, sx: 0.25, sy: 1.6, sz: 1.6, color: '#ffe9a8', material: 'neon', shape: 'cylinder', ry: 90, canCollide: false,
    children: pointLight({ color: PALETTE.gold, brightness: 1, range: 12 }),
  }));
  p.push(part({ name: 'SafeTop', x: X(32), y: 8.8, z: 88, sx: 12.4, sy: 0.4, sz: 5.4, color: '#1d242c', material: 'diamond' }));
  for (const [cx, cz] of [[8, 87], [12, 84], [18, 88]]) {
    p.push(part({ name: 'Crate', x: X(cx), y: 2.6, z: cz, sx: 4, sy: 4, sz: 4, color: PALETTE.wood, material: 'wood' }));
    p.push(part({ name: 'CrateTape', x: X(cx), y: 2.6, z: cz, sx: 4.2, sy: 0.6, sz: 4.2, color: '#d8c9a8', material: 'smooth', canCollide: false }));
  }
  p.push(part({ name: 'StaffDoor', x: X(61), y: 6.6, z: 91.4, sx: 5.6, sy: 12, sz: 0.4, color: PALETTE.red, material: 'diamond' }));
  p.push(part({ name: 'StaffDoorFrame', x: X(61), y: 12.8, z: 91.4, sx: 6.4, sy: 0.8, sz: 0.7, color: PALETTE.darkMetal, material: 'corroded' }));
  p.push(part({ name: 'StaffLamp', x: X(61), y: 13.6, z: 90.8, sx: 1.2, sy: 0.4, sz: 0.6, color: '#ff6b6b', material: 'neon', canCollide: false }));

  // Plot sign so the four shops read apart on the street.
  p.push(part({
    name: 'PlotTag', x: X(4), y: 12.5, z: 9.2, sx: 1.2, sy: 3, sz: 0.3, color: PALETTE.neonCyan, material: 'neon', canCollide: false,
    children: billboard({ name: 'TagLabel', text: `TOKO ${label}`, color: '#bfefff', size: [6, 1.6], y: 0, z: 0.3, font: 'gothamBold', maxDistance: 90 }),
  }));

  // Player, customer and enemy anchors used by the server.
  const anchors = [
    part({ name: 'PlayerSpawnAnchor', x: X(PLAYER_SPAWN.x), y: PLAYER_SPAWN.y, z: PLAYER_SPAWN.z, sx: 1, sy: 1, sz: 1, color: '#ffffff', transparency: 1, canCollide: false, castShadow: false }),
    part({ name: 'RegisterAnchor', x: X(REGISTER.x), y: 3, z: REGISTER.z - 4, sx: 1, sy: 1, sz: 1, color: '#ffffff', transparency: 1, canCollide: false, castShadow: false }),
    part({ name: 'SafeAnchor', x: X(SAFE.x), y: 3, z: SAFE.z - 4, sx: 1, sy: 1, sz: 1, color: '#ffffff', transparency: 1, canCollide: false, castShadow: false }),
  ];

  return model(`Plot_${label}`, p.join('') + anchors.join(''));
}

// ---------------------------------------------------------------- back alley
function alley() {
  const p = [];
  p.push(part({ name: 'AlleyFloor', x: 146, y: -0.2, z: 101, sx: 308, sy: 0.6, sz: 18, color: '#191c23', material: 'concrete' }));
  p.push(part({ name: 'AlleyWall', x: 146, y: 4, z: 109.6, sx: 308, sy: 8, sz: 1, color: '#141b23', material: 'concrete' }));
  for (const ox of GAME.plotOffsets) {
    for (const bx of [8, 24, 40]) {
      p.push(part({ name: 'Bin', x: ox + bx, y: 4.1, z: 100, sx: 6, sy: 7, sz: 6, color: PALETTE.bin, material: 'smooth' }));
      p.push(part({ name: 'BinLid', x: ox + bx, y: 7.9, z: 100, sx: 6.4, sy: 0.5, sz: 6.4, color: '#2b3630', material: 'smooth' }));
    }
    p.push(part({ name: 'AlleyLamp', x: ox + 61, y: 9.5, z: 104, sx: 0.6, sy: 0.6, sz: 0.6, color: '#ff8a5a', material: 'neon', canCollide: false, children: pointLight({ color: '#ff8a5a', brightness: 0.8, range: 16 }) }));
  }
  // Service lane between the plots.
  for (const ox of [64, 140, 216]) {
    p.push(part({ name: 'ServiceLane', x: ox + 6, y: -0.1, z: 50, sx: 12, sy: 0.5, sz: 96, color: PALETTE.asphalt, material: 'concrete' }));
    p.push(part({ name: 'ServiceWall', x: ox + 0.4, y: 5, z: 50, sx: 0.8, sy: 10, sz: 96, color: '#141b23', material: 'concrete' }));
  }
  return model('BackAlley', p.join(''));
}

// ---------------------------------------------------------------- scripts
const CLASS_FOR = (file) => {
  if (file.endsWith('.server.luau')) return 'Script';
  if (file.endsWith('.client.luau')) return 'LocalScript';
  return 'ModuleScript';
};
const instanceName = (file) => file.replace(/\.(server|client)\.luau$/, '').replace(/\.luau$/, '');

function scriptsFrom(dir) {
  if (!existsSync(dir)) return '';
  return readdirSync(dir).sort().map((file) => {
    const full = path.join(dir, file);
    if (statSync(full).isDirectory()) {
      return folder(file, scriptsFrom(full));
    }
    if (!file.endsWith('.luau')) return '';
    const cls = CLASS_FOR(file);
    const source = readFileSync(full, 'utf8');
    return `<Item class="${cls}" referent="${nextRef()}"><Properties>`
      + `<string name="Name">${esc(instanceName(file))}</string>`
      + `<bool name="Disabled">false</bool>`
      + (cls === 'Script' ? '<token name="RunContext">0</token>' : '')
      + `<ProtectedString name="Source">${esc(source)}</ProtectedString></Properties></Item>`;
  }).join('');
}

// ---------------------------------------------------------------- MartData
function martDataLuau() {
  const lua = (v) => {
    if (Array.isArray(v)) return '{ ' + v.map(lua).join(', ') + ' }';
    if (v && typeof v === 'object') {
      return '{ ' + Object.entries(v).map(([k, val]) => `${/^[A-Za-z_]\w*$/.test(k) ? k : `["${k}"]`} = ${lua(val)}`).join(', ') + ' }';
    }
    if (typeof v === 'string') return `"${v}"`;
    return String(v);
  };
  const values = {
    Game: GAME, Shelves: SHELVES, Towers: TOWERS, Enemies: ENEMIES, Waves: WAVES,
    ShelfSlots: SHELF_SLOTS, Pads: PADS, PathPoints: PATH_POINTS, StaffPathPoints: STAFF_PATH_POINTS,
    PlayerSpawn: PLAYER_SPAWN, CustomerSpawn: CUSTOMER_SPAWN, Register: REGISTER, Safe: SAFE,
    Tiers: TIERS, StoreItems: STORE_ITEMS,
  };
  const header = '-- Generated by tools/build-place.mjs from source/map-data.mjs. Do not edit by hand.\n';
  return header + Object.entries(values).map(([k, v]) => `local ${k} = ${lua(v)}\n`).join('\n')
    + '\nreturn {\n' + Object.keys(values).map((k) => `\t${k} = ${k},`).join('\n') + '\n}\n';
}

// ---------------------------------------------------------------- assemble
const plotModels = GAME.plotOffsets.map((ox, i) => plot(ox, 'ABCD'[i])).join('');
const shared = scriptsFrom(path.join(root, 'src', 'shared')) + `<Item class="ModuleScript" referent="${nextRef()}"><Properties><string name="Name">MartData</string><ProtectedString name="Source">${esc(martDataLuau())}</ProtectedString></Properties></Item>`;
const server = scriptsFrom(path.join(root, 'src', 'server'));
const client = scriptsFrom(path.join(root, 'src', 'client'));

const spawns = GAME.plotOffsets.map((ox, i) => `<Item class="SpawnLocation" referent="${nextRef()}"><Properties>`
  + `<string name="Name">Spawn_${'ABCD'[i]}</string><bool name="Anchored">true</bool><bool name="CanCollide">true</bool>`
  + `<bool name="Enabled">true</bool><bool name="Neutral">true</bool><float name="Duration">0</float>`
  + `<float name="Transparency">1</float>`
  + cframe(ox + PLAYER_SPAWN.x, PLAYER_SPAWN.y, PLAYER_SPAWN.z)
  + `<Vector3 name="size"><X>6</X><Y>1</Y><Z>6</Z></Vector3></Properties></Item>`).join('');

const workspaceChildren = model('Map', street() + plotModels + alley() + distance()) + spawns;

const place = `<?xml version="1.0" encoding="utf-8"?>
<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
<Item class="Workspace" referent="${nextRef()}"><Properties><string name="Name">Workspace</string>`
  + `<bool name="FilteringEnabled">true</bool><bool name="StreamingEnabled">false</bool>`
  + `<float name="Gravity">196.2</float></Properties>${workspaceChildren}</Item>
<Item class="Lighting" referent="${nextRef()}"><Properties><string name="Name">Lighting</string>`
  + `<float name="Brightness">1.5</float><float name="ClockTime">1</float><float name="GeographicLatitude">0</float>`
  + `<Color3 name="Ambient"><R>0.1412</R><G>0.1569</G><B>0.2275</B></Color3>`
  + `<Color3 name="OutdoorAmbient"><R>0.2039</R><G>0.2275</G><B>0.3373</B></Color3>`
  + `<Color3 name="ColorShift_Top"><R>0.15</R><G>0.19</G><B>0.35</B></Color3>`
  + `<Color3 name="ColorShift_Bottom"><R>0.05</R><G>0.04</G><B>0.09</B></Color3>`
  + `<Color3 name="FogColor"><R>0.0431</R><G>0.0549</G><B>0.0941</B></Color3>`
  + `<float name="FogEnd">900</float><float name="FogStart">140</float>`
  + `<bool name="GlobalShadows">true</bool><bool name="Outlines">false</bool>`
  + `<token name="Technology">3</token><float name="EnvironmentDiffuseScale">0.6</float><float name="EnvironmentSpecularScale">0.6</float>`
  + `<float name="ExposureCompensation">-0.1</float>`
  + `</Properties>`
  + `<Item class="Atmosphere" referent="${nextRef()}"><Properties><string name="Name">Atmosphere</string>`
  + `<float name="Density">0.22</float><float name="Offset">0.15</float><float name="Glare">0.1</float><float name="Haze">2.2</float>`
  + `<Color3 name="Color"><R>0.45</R><G>0.5</G><B>0.7</B></Color3><Color3 name="Decay"><R>0.25</R><G>0.22</G><B>0.4</B></Color3>`
  + `</Properties></Item>`
  + `<Item class="BloomEffect" referent="${nextRef()}"><Properties><string name="Name">Bloom</string>`
  + `<float name="Intensity">0.35</float><float name="Size">26</float><float name="Threshold">1.05</float><bool name="Enabled">true</bool></Properties></Item>`
  + `<Item class="ColorCorrectionEffect" referent="${nextRef()}"><Properties><string name="Name">Grade</string>`
  + `<float name="Brightness">0</float><float name="Contrast">0.08</float><float name="Saturation">0.12</float>`
  + `<Color3 name="TintColor"><R>0.95</R><G>0.97</G><B>1</B></Color3><bool name="Enabled">true</bool></Properties></Item>`
  + `</Item>
<Item class="ReplicatedStorage" referent="${nextRef()}"><Properties><string name="Name">ReplicatedStorage</string></Properties>${folder('Shared', shared)}</Item>
<Item class="ServerScriptService" referent="${nextRef()}"><Properties><string name="Name">ServerScriptService</string><bool name="LoadStringEnabled">false</bool></Properties>${folder('Server', server)}</Item>
<Item class="StarterPlayer" referent="${nextRef()}"><Properties><string name="Name">StarterPlayer</string>`
  + `<bool name="EnableMouseLockOption">false</bool><float name="CameraMaxZoomDistance">40</float><float name="CameraMinZoomDistance">4</float>`
  + `<float name="CharacterWalkSpeed">16</float><float name="CharacterJumpPower">42</float>`
  + `</Properties><Item class="StarterPlayerScripts" referent="${nextRef()}"><Properties><string name="Name">StarterPlayerScripts</string></Properties>${folder('Client', client)}</Item></Item>
<Item class="SoundService" referent="${nextRef()}"><Properties><string name="Name">SoundService</string><float name="AmbientReverb">0</float><bool name="RespectFilteringEnabled">true</bool></Properties></Item>
<Item class="Players" referent="${nextRef()}"><Properties><string name="Name">Players</string><int name="MaxPlayers">4</int><bool name="CharacterAutoLoads">false</bool></Properties></Item>
</roblox>`;

mkdirSync(path.dirname(outFile), { recursive: true });
writeFileSync(outFile, place, 'utf8');
const kb = (Buffer.byteLength(place) / 1024).toFixed(0);
console.log(JSON.stringify({ file: path.relative(path.resolve(root, '..', '..'), outFile), parts: ref, kb: Number(kb) }, null, 2));
