// World: the case room, the lab corner, the factory line and its night facade.
import * as THREE from "three";
import { LIGHTS, LOOK } from "./engine/lights";
import { TONE, CHAR, untone, twoTone } from "./engine/shade";
import { NOINK } from "./engine/ink";
import { Pool, Actor, Fx, q } from "./engine/actors";
import { ctex, rep, rng } from "./engine/paint";
import { Batch, boxGeo, V, lam, quad } from "./engine/build";
import { SHOTS } from "./story.js";

const ROOM = { x0: -10, x1: 10, z0: -12, z1: 8, h: 4.6 };
const BOARD = { z: -11.74, y0: 1.15, y1: 4.15, x0: -3.3, x1: 3.3 };
const FACT = { x0: 24, x1: 40, z0: -8, z1: 8, h: 6.4 };
const LAB = { x: 14.2, z: -6.2 };
const CELL = { x: -30, z: -1.6 };

// Stylised Europe in map-texture pixels (1024 x 640): the wall map and the table map share these
// shapes, so a pin placed in texture pixels always lands on the right country.
const MAP_FR = [
  [208, 318], [216, 306], [230, 300], [246, 297], [262, 298], [278, 302], [292, 309], [298, 320],
  [300, 334], [296, 348], [288, 362], [278, 374], [266, 386], [252, 394], [238, 392], [226, 384],
  [216, 372], [210, 358], [206, 342], [206, 330],
];
const MAP_DE = [
  [306, 282], [318, 272], [332, 266], [346, 264], [358, 266], [368, 272], [380, 280], [388, 292],
  [390, 306], [386, 320], [378, 330], [366, 338], [352, 344], [338, 344], [326, 338], [314, 330],
  [306, 320], [300, 308], [300, 294],
];
const MAP_AT = [
  [352, 352], [364, 346], [378, 344], [392, 346], [404, 352], [414, 358], [412, 368], [402, 376],
  [390, 380], [376, 382], [364, 378], [354, 370], [350, 360],
];

// ---------------- painted textures ----------------
const cork = () =>
  ctex("cork", 1024, 512, (g, r) => {
    g.fillStyle = "#5e452f"; g.fillRect(0, 0, 1024, 512);
    for (let i = 0; i < 5200; i++) {
      const s = 1 + r() * 3.4, v = 30 + r() * 40;
      g.fillStyle = `rgba(${v + 60},${v + 34},${v},${0.25 + r() * 0.5})`;
      g.fillRect(r() * 1024, r() * 512, s, s * (0.6 + r()));
    }
    for (let i = 0; i < 90; i++) {
      g.strokeStyle = `rgba(40,26,14,${0.08 + r() * 0.12})`; g.lineWidth = 1 + r() * 2;
      g.beginPath(); const x = r() * 1024, y = r() * 512; g.moveTo(x, y);
      g.quadraticCurveTo(x + 30 - r() * 60, y + 12 - r() * 24, x + 60 - r() * 120, y + 20 - r() * 40); g.stroke();
    }
  });

const plaster = () =>
  ctex("plasterD", 1024, 1024, (g, r) => {
    g.fillStyle = "#4b4840"; g.fillRect(0, 0, 1024, 1024);
    // broad damp patches, not a repeating motif
    for (let i = 0; i < 34; i++) {
      const x = r() * 1024, y = r() * 1024, rad = 80 + r() * 260;
      const gr = g.createRadialGradient(x, y, 0, x, y, rad);
      const dark = r() < 0.7;
      gr.addColorStop(0, dark ? "rgba(28,26,22,0.16)" : "rgba(126,116,98,0.08)");
      gr.addColorStop(1, "rgba(0,0,0,0)");
      g.fillStyle = gr; g.fillRect(x - rad, y - rad, rad * 2, rad * 2);
    }
    // old water streaks running down from the ceiling
    for (let i = 0; i < 18; i++) {
      const x = r() * 1024, w = 4 + r() * 22, h = 180 + r() * 620;
      const gr = g.createLinearGradient(0, 0, 0, h);
      gr.addColorStop(0, "rgba(24,22,18,0.20)"); gr.addColorStop(1, "rgba(24,22,18,0)");
      g.fillStyle = gr; g.fillRect(x, 0, w, h);
    }
    for (let i = 0; i < 9; i++) {
      let x = r() * 1024, y = r() * 860;
      g.strokeStyle = `rgba(20,18,16,${0.12 + r() * 0.14})`; g.lineWidth = 1 + r() * 1.4;
      g.beginPath(); g.moveTo(x, y);
      for (let k = 0; k < 5; k++) { x += (r() - 0.5) * 30; y += 18 + r() * 34; g.lineTo(x, y); }
      g.stroke();
    }
    for (let i = 0; i < 700; i++) {
      const v = 30 + r() * 30;
      g.fillStyle = `rgba(${v},${v - 2},${v - 6},${0.05 + r() * 0.1})`;
      g.fillRect(r() * 1024, r() * 1024, 1 + r() * 4, 1 + r() * 3);
    }
  });

const concrete = () =>
  ctex("concreteD", 1024, 1024, (g, r) => {
    g.fillStyle = "#4a4743"; g.fillRect(0, 0, 1024, 1024);
    for (let i = 0; i < 700; i++) {
      const v = 40 + r() * 50;
      g.fillStyle = `rgba(${v},${v - 2},${v - 6},${0.1 + r() * 0.3})`;
      g.beginPath(); g.arc(r() * 1024, r() * 1024, 1 + r() * 9, 0, 7); g.fill();
    }
    g.strokeStyle = "rgba(24,22,20,0.55)"; g.lineWidth = 3;
    for (let i = 1; i < 4; i++) { g.beginPath(); g.moveTo(0, i * 256); g.lineTo(1024, i * 256); g.stroke(); }
    for (let i = 1; i < 4; i++) { g.beginPath(); g.moveTo(i * 256, 0); g.lineTo(i * 256, 1024); g.stroke(); }
  });

const factoryWall = () =>
  ctex("factoryWallD", 1024, 512, (g, r) => {
    g.fillStyle = "#575751"; g.fillRect(0, 0, 1024, 512);
    // concrete panels: vertical seams every 256 px, a bevel on each panel
    for (let x = 0; x < 1024; x += 256) {
      g.fillStyle = "rgba(28,28,26,0.45)"; g.fillRect(x, 0, 3, 512);
      g.fillStyle = "rgba(150,150,140,0.08)"; g.fillRect(x + 3, 0, 4, 512);
    }
    g.fillStyle = "rgba(26,26,24,0.35)"; g.fillRect(0, 470, 1024, 42); // grime at the foot
    for (let i = 0; i < 120; i++) {
      const v = 34 + r() * 42;
      g.fillStyle = `rgba(${v},${v},${v - 4},${0.05 + r() * 0.16})`;
      g.beginPath(); g.ellipse(r() * 1024, r() * 512, 8 + r() * 60, 4 + r() * 24, r() * 3, 0, 7); g.fill();
    }
    for (let i = 0; i < 12; i++) {
      const x = r() * 1024, y = r() * 400, h = 60 + r() * 200;
      const gr = g.createLinearGradient(0, y, 0, y + h);
      gr.addColorStop(0, "rgba(26,24,20,0.18)"); gr.addColorStop(1, "rgba(26,24,20,0)");
      g.fillStyle = gr; g.fillRect(x, y, 5 + r() * 18, h);
    }
  });

const labTile = () =>
  ctex("labTileD", 512, 512, (g, r) => {
    g.fillStyle = "#9aa6a6"; g.fillRect(0, 0, 512, 512);
    const S = 64;
    for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) {
      const v = 196 + r() * 26;
      g.fillStyle = `rgb(${v},${v + 3},${v})`;
      g.fillRect(x * S + 2, y * S + 2, S - 4, S - 4);
      g.fillStyle = "rgba(255,255,255,0.25)"; g.fillRect(x * S + 4, y * S + 4, S - 8, 3);
      g.fillStyle = "rgba(60,70,68,0.08)"; g.fillRect(x * S + 4, y * S + S - 7, S - 8, 3);
    }
    for (let i = 0; i < 26; i++) {
      g.fillStyle = `rgba(70,80,72,${0.03 + r() * 0.08})`;
      g.beginPath(); g.ellipse(r() * 512, r() * 512, 8 + r() * 40, 5 + r() * 22, 0, 0, 7); g.fill();
    }
  });


const wood = () =>
  ctex("woodD", 1024, 512, (g, r) => {
    g.fillStyle = "#4d3727"; g.fillRect(0, 0, 1024, 512);
    for (let i = 0; i < 60; i++) {
      const y = r() * 512;
      g.strokeStyle = `rgba(${20 + r() * 30},${12 + r() * 20},${8 + r() * 12},${0.2 + r() * 0.3})`;
      g.lineWidth = 1 + r() * 5; g.beginPath(); g.moveTo(0, y);
      for (let x = 0; x <= 1024; x += 64) g.lineTo(x, y + Math.sin(x * 0.01 + i) * 4 + (r() - 0.5) * 3);
      g.stroke();
    }
    g.strokeStyle = "rgba(10,8,6,0.6)"; g.lineWidth = 3;
    for (let i = 1; i < 4; i++) { g.beginPath(); g.moveTo(0, i * 128); g.lineTo(1024, i * 128); g.stroke(); }
  });

const paper = () =>
  ctex("paperD", 256, 256, (g, r) => {
    g.fillStyle = "#e9dfc6"; g.fillRect(0, 0, 256, 256);
    for (let i = 0; i < 120; i++) {
      g.fillStyle = `rgba(120,100,70,${0.03 + r() * 0.07})`;
      g.fillRect(r() * 256, r() * 256, 1 + r() * 20, 1 + r() * 8);
    }
  });

const photoTex = (i        ) => {
  const seed = 11 + i * 7;
  return ctex(`photo${i}`, 192, 256, (g, r) => {
    const R = rng(seed);
    const scene = i % 8;
    g.fillStyle = "#e9e3d2"; g.fillRect(0, 0, 192, 256);
    g.fillStyle = "#22282a"; g.fillRect(10, 10, 172, 210);
    const sky = ["#6f7872", "#7b7a70", "#666f74", "#7d7568"][i % 4];
    g.fillStyle = sky; g.fillRect(12, 12, 168, 105);
    // haze bands
    g.fillStyle = "rgba(225,218,198,0.18)"; g.fillRect(12, 74, 168, 1.5);
    g.fillStyle = "rgba(225,218,198,0.1)"; g.fillRect(12, 52, 168, 1);
    // ground
    g.fillStyle = ["#5e5c50", "#545a58", "#6a6152", "#4f5554"][(i + 1) % 4]; g.fillRect(12, 105, 168, 117);

    if (scene === 0) { // house facade with one lit window
      g.fillStyle = "#3d403c"; g.fillRect(30, 55, 132, 130);
      g.fillStyle = "#2e322f"; g.beginPath(); g.moveTo(22, 58); g.lineTo(96, 22); g.lineTo(170, 58); g.fill();
      for (let wx = 44; wx < 145; wx += 40) for (let wy = 74; wy < 160; wy += 44) {
        g.fillStyle = (wx === 84 && wy === 118) ? "#e8c98a" : "#1b2020"; g.fillRect(wx, wy, 22, 28);
        if (wx === 84 && wy === 118) { g.fillStyle = "rgba(255,240,200,0.35)"; g.fillRect(wx - 5, wy - 4, 32, 36); }
      }
      g.fillStyle = "#24201c"; g.fillRect(83, 158, 24, 27);
    } else if (scene === 1) { // empty road under a street lamp
      g.fillStyle = "#262b2c"; g.beginPath(); g.moveTo(0, 222); g.lineTo(66, 105); g.lineTo(126, 105); g.lineTo(192, 222); g.fill();
      g.fillStyle = "rgba(220,210,188,0.3)"; g.fillRect(93, 104, 5, 118);
      g.fillStyle = "#191d1e"; g.fillRect(28, 40, 4, 82);
      g.fillStyle = "#f0d8a2"; g.beginPath(); g.arc(30, 40, 7, 0, 7); g.fill();
      g.fillStyle = "rgba(240,216,162,0.14)"; g.beginPath(); g.moveTo(30, 44); g.lineTo(-20, 222); g.lineTo(80, 222); g.fill();
    } else if (scene === 2) { // ajar door and stairwell
      g.fillStyle = "#33352f"; g.fillRect(28, 34, 136, 152);
      g.fillStyle = "#1a1c1a"; g.fillRect(58, 66, 72, 120);
      g.fillStyle = "#5d4c38"; g.beginPath(); g.moveTo(66, 70); g.lineTo(122, 82); g.lineTo(122, 186); g.lineTo(66, 186); g.fill();
      g.fillStyle = "rgba(226,196,142,0.6)"; g.fillRect(70, 74, 45, 108);
      g.fillStyle = "#2a2620"; g.fillRect(100, 74, 2, 108);
      g.fillStyle = "#c9a85a"; g.beginPath(); g.arc(106, 130, 2, 0, 7); g.fill();
    } else if (scene === 3) { // field, fence, bare tree
      g.fillStyle = "#6c6a55"; g.fillRect(12, 130, 168, 92);
      g.fillStyle = "#3a3025"; g.fillRect(62, 78, 7, 105);
      g.beginPath(); g.arc(65, 78, 26, 0, 7); g.fill();
      g.fillRect(48, 96, 36, 4); g.fillRect(30, 66, 30, 3);
      for (let x = 18; x < 178; x += 24) { g.fillStyle = "#3a3630"; g.fillRect(x, 152, 3, 28); }
      g.fillStyle = "#3a3630"; g.fillRect(12, 156, 168, 3); g.fillRect(12, 168, 168, 2);
    } else if (scene === 4) { // parked car on a wet street
      g.fillStyle = "#303538"; g.fillRect(12, 112, 168, 110);
      g.fillStyle = "#4f4a40"; g.beginPath(); g.moveTo(40, 150); g.lineTo(58, 120); g.lineTo(132, 120); g.lineTo(154, 150); g.fill();
      g.fillStyle = "#2c2a24"; g.beginPath(); g.arc(64, 154, 14, 0, 7); g.arc(132, 154, 14, 0, 7); g.fill();
      g.fillStyle = "#b9b29c"; g.fillRect(60, 126, 64, 18);
      g.fillStyle = "rgba(235,225,200,0.35)"; g.fillRect(42, 150, 110, 2);
      g.fillStyle = "#e8cf98"; g.fillRect(30, 70, 8, 80);
      g.beginPath(); g.arc(34, 70, 10, 0, 7); g.fill();
    } else if (scene === 5) { // empty room, window light
      g.fillStyle = "#4a463c"; g.fillRect(18, 32, 156, 184);
      g.fillStyle = "#1f2322"; g.fillRect(34, 44, 58, 68);
      g.fillStyle = "#b9c0b4"; g.fillRect(37, 47, 52, 62);
      g.fillStyle = "#2a2e2b"; g.fillRect(62, 47, 3, 62); g.fillRect(37, 74, 52, 3);
      g.fillStyle = "rgba(220,210,180,0.3)"; g.beginPath(); g.moveTo(90, 48); g.lineTo(174, 140); g.lineTo(174, 190); g.lineTo(90, 110); g.fill();
      g.fillStyle = "#2a2722"; g.fillRect(92, 142, 58, 12); g.fillRect(98, 154, 5, 40); g.fillRect(140, 154, 5, 40);
    } else if (scene === 6) { // railway platform
      g.fillStyle = "#3a3e3e"; g.fillRect(12, 12, 168, 105);
      g.fillStyle = "#1e2222"; g.fillRect(12, 90, 168, 26);
      g.fillStyle = "#6b6a60"; g.fillRect(12, 116, 168, 106);
      g.fillStyle = "#c9c2a8"; g.fillRect(12, 116, 168, 4);
      g.fillStyle = "#20241f"; g.fillRect(34, 44, 4, 70); g.fillRect(156, 44, 4, 70);
      g.fillStyle = "#e3d5ac"; g.fillRect(30, 42, 134, 3);
      for (let x = 34; x < 164; x += 26) { g.fillStyle = "#2c302c"; g.fillRect(x, 52, 2, 36); }
    } else { // back garden with shed
      g.fillStyle = "#3a3428"; g.fillRect(12, 30, 168, 188);
      g.fillStyle = "#1f1c16"; g.beginPath(); g.moveTo(44, 84); g.lineTo(96, 50); g.lineTo(148, 84); g.fill();
      g.fillStyle = "#4a4030"; g.fillRect(52, 84, 88, 94);
      g.fillStyle = "#2a241b"; g.fillRect(86, 120, 20, 58);
      g.fillStyle = "#6b6450"; g.fillRect(12, 178, 168, 40);
      for (let i2 = 0; i2 < 14; i2++) {
        g.fillStyle = "rgba(80,90,58,0.55)"; g.fillRect(12 + R() * 168, 170 + R() * 46, 2, 6 + R() * 8);
      }
    }

    // every photo has a thin white inner keyline, then a cream border with an evidence code
    g.strokeStyle = "rgba(240,234,214,0.55)"; g.lineWidth = 1; g.strokeRect(12, 12, 168, 210);
    g.fillStyle = "#e9e3d2"; g.fillRect(10, 222, 172, 24);
    g.fillStyle = "rgba(60,50,38,0.7)"; g.font = "10px ui-monospace, Consolas, monospace"; g.textAlign = "left";
    g.fillText(`TKP ${String(3 + i * 7).padStart(3, "0")} / ${1993 + (i % 16)}`, 15, 238);

    // photographic grain, vignette, scratches
    const vg = g.createRadialGradient(96, 110, 30, 96, 110, 140);
    vg.addColorStop(0, "rgba(0,0,0,0)"); vg.addColorStop(1, "rgba(10,8,6,0.45)");
    g.fillStyle = vg; g.fillRect(10, 10, 172, 236);
    for (let n = 0; n < 420; n++) {
      g.fillStyle = `rgba(235,228,210,${R() * 0.07})`;
      g.fillRect(10 + R() * 172, 10 + R() * 236, 1, 1);
    }
    for (let n = 0; n < 5; n++) {
      g.strokeStyle = `rgba(245,238,220,${0.05 + R() * 0.08})`; g.lineWidth = 1;
      const x = 12 + R() * 168; g.beginPath(); g.moveTo(x, 12); g.lineTo(x - 3 + R() * 6, 222); g.stroke();
    }
    g.strokeStyle = "rgba(20,18,14,0.35)"; g.lineWidth = 1; g.strokeRect(10, 10, 172, 236);
  });
};


const paintTyped = (g, r, chars = 18) => {
  g.fillStyle = "#ece2c8"; g.fillRect(0, 0, 512, 768);
  for (let i = 0; i < 70; i++) {
    g.fillStyle = `rgba(120,100,70,${0.015 + r() * 0.035})`;
    g.fillRect(r() * 512, r() * 768, 3 + r() * 40, 1 + r() * 5);
  }
  g.fillStyle = "#2b2620"; g.textAlign = "left";
  g.font = "700 22px ui-monospace, Consolas, monospace";
  g.fillText("POLIZEIPRÄSIDIUM", 40, 64);
  g.font = "15px ui-monospace, Consolas, monospace";
  g.fillText("SONDERKOMMISSION · AKTE 04 / 1993", 40, 92);
  g.fillStyle = "#8a2f27"; g.fillRect(40, 108, 432, 3);

  g.fillStyle = "#2b2620"; g.font = "700 17px ui-monospace, Consolas, monospace";
  const lines = [
    "TATORTE:   HEILBRONN · WIEN · GRAZ",
    "           PARIS · STRASSBURG · LINZ",
    "SPUR:      DNA / SPUR 22",
    "STATUS:    OFFEN",
  ];
  lines.forEach((s, i) => g.fillText(s, 40, 152 + i * 28));
  g.fillStyle = "rgba(43,38,32,0.4)"; g.fillRect(40, 270, 432, 1);

  g.textAlign = "center";
  g.font = "700 40px ui-monospace, Consolas, monospace";
  const name = ["WANITA", "TANPA", "WAJAH"];
  let left = chars;
  name.forEach((ln, i) => {
    const n = Math.max(0, Math.min(ln.length, left));
    if (n > 0) g.fillText(ln.slice(0, n), 256, 356 + i * 48);
    left -= ln.length;
  });
  g.fillStyle = "#8a2f27"; g.fillRect(132, 474, 248, 4);

  g.textAlign = "left"; g.fillStyle = "rgba(43,38,32,0.6)"; g.font = "13px ui-monospace, Consolas, monospace";
  for (let i = 0; i < 9; i++) g.fillRect(40, 520 + i * 18, 200 + (i % 4) * 55, 2);
  g.fillStyle = "rgba(43,38,32,0.5)"; g.fillRect(40, 700, 250, 1);

  // red confidential stamp, tilted
  g.save(); g.translate(360, 620); g.rotate(-0.16);
  g.strokeStyle = "rgba(138,47,39,0.72)"; g.lineWidth = 4; g.strokeRect(-92, -26, 184, 52);
  g.fillStyle = "rgba(138,47,39,0.78)"; g.font = "700 24px ui-monospace, Consolas, monospace"; g.textAlign = "center";
  g.fillText("VERTRAULICH", 0, 9); g.restore();

  g.strokeStyle = "rgba(90,80,60,0.28)"; g.lineWidth = 3; g.strokeRect(16, 16, 480, 736);
};

const typedPaper = () => ctex("typedPaper", 512, 768, (g, r) => paintTyped(g, r, 18));

const officerPhoto = () =>
  ctex("officerPhoto", 256, 384, (g, r) => {
    g.fillStyle = "#e4ddca"; g.fillRect(0, 0, 256, 384);
    g.fillStyle = "#2a3136"; g.fillRect(18, 18, 220, 336);
    // shoulders and uniform
    g.fillStyle = "#39433f"; g.beginPath(); g.moveTo(40, 354); g.lineTo(56, 232); g.lineTo(200, 232); g.lineTo(216, 354); g.fill();
    g.fillStyle = "#2d3630"; g.fillRect(96, 220, 64, 40);
    g.fillStyle = "#1f282b"; g.beginPath(); g.moveTo(128, 246); g.lineTo(112, 300); g.lineTo(144, 300); g.fill();
    g.fillStyle = "#c9c4b2"; g.fillRect(120, 252, 16, 54);
    // head
    g.fillStyle = "#b9a58c"; g.beginPath(); g.ellipse(128, 164, 38, 48, 0, 0, 7); g.fill();
    g.fillStyle = "#b1987d"; g.fillRect(114, 200, 28, 24);
    g.fillStyle = "#20282a"; g.beginPath(); g.ellipse(128, 140, 42, 22, 0, 0, 7); g.fill();
    // police cap
    g.fillStyle = "#1a2224"; g.fillRect(76, 118, 104, 16);
    g.fillStyle = "#222c2e"; g.beginPath(); g.moveTo(78, 122); g.lineTo(88, 92); g.lineTo(168, 92); g.lineTo(178, 122); g.fill();
    g.fillStyle = "#c9c4b2"; g.fillRect(100, 102, 56, 4);
    g.fillStyle = "#c9a94f"; g.beginPath(); g.arc(128, 110, 5, 0, 7); g.fill();
    g.fillStyle = "#141c1e"; g.beginPath(); g.ellipse(128, 126, 58, 8, 0, 0, 7); g.fill();
    // eyes, nose, mouth (plain, no expression)
    g.fillStyle = "#1b1f20"; g.beginPath(); g.arc(113, 160, 2.4, 0, 7); g.arc(143, 160, 2.4, 0, 7); g.fill();
    g.strokeStyle = "rgba(80,60,45,0.8)"; g.lineWidth = 1.5;
    g.beginPath(); g.moveTo(128, 164); g.lineTo(126, 178); g.lineTo(133, 179); g.stroke();
    g.beginPath(); g.moveTo(116, 192); g.lineTo(140, 192); g.stroke();
    // collar badges and shoulder flashes
    g.fillStyle = "#c9a94f"; g.fillRect(84, 258, 14, 18); g.fillRect(158, 258, 14, 18);
    g.fillStyle = "#7c8a74"; g.fillRect(62, 268, 26, 8); g.fillRect(168, 268, 26, 8);
    // photo grain, vignette, scratches
    const vg = g.createRadialGradient(128, 180, 40, 128, 180, 210);
    vg.addColorStop(0, "rgba(0,0,0,0)"); vg.addColorStop(1, "rgba(10,12,12,0.5)");
    g.fillStyle = vg; g.fillRect(18, 18, 220, 336);
    for (let i = 0; i < 500; i++) { g.fillStyle = `rgba(235,228,210,${r() * 0.06})`; g.fillRect(18 + r() * 220, 18 + r() * 336, 1, 1); }
    for (let i = 0; i < 3; i++) { g.strokeStyle = `rgba(240,232,210,${0.08 + r() * 0.08})`; g.lineWidth = 1; const x = 20 + r() * 216; g.beginPath(); g.moveTo(x, 18); g.lineTo(x - 2 + r() * 4, 354); g.stroke(); }
    g.strokeStyle = "rgba(230,224,205,0.3)"; g.lineWidth = 3; g.strokeRect(18, 18, 220, 336);
  });


const idCard = () =>
  ctex("idCard", 512, 320, (g) => {
    g.fillStyle = "#e7e4d8"; g.fillRect(0, 0, 512, 320);
    g.fillStyle = "#2f5d74"; g.fillRect(0, 0, 512, 54);
    g.fillStyle = "#eef2f0"; g.font = "700 25px ui-monospace, Consolas, monospace";
    g.fillText("STERILWERK", 22, 36);
    g.fillStyle = "#8fa9b4"; g.font = "15px ui-monospace, Consolas, monospace";
    g.fillText("MITARBEITERIN · SCHICHT 2", 300, 34);
    g.fillStyle = "#cfd8d2"; g.fillRect(28, 78, 118, 148);
    g.fillStyle = "#d9c4a8"; g.beginPath(); g.ellipse(87, 128, 27, 33, 0, 0, 7); g.fill();
    g.fillStyle = "#6b5a48"; g.beginPath(); g.ellipse(87, 108, 31, 18, 0, 0, 7); g.fill();
    g.fillStyle = "#d8e0dc"; g.beginPath(); g.ellipse(87, 98, 34, 15, 0, 0, 7); g.fill();
    g.fillStyle = "#d8e0dc"; g.fillRect(53, 92, 68, 9);
    g.fillStyle = "#3b4a52"; g.beginPath(); g.moveTo(50, 226); g.lineTo(60, 176); g.lineTo(114, 176); g.lineTo(124, 226); g.fill();
    g.fillStyle = "#1e2a30"; g.font = "700 24px ui-monospace, Consolas, monospace";
    g.fillText("MITARBEITERIN", 172, 112);
    g.fillStyle = "#4c5a5e"; g.font = "18px ui-monospace, Consolas, monospace";
    g.fillText("WATTE · ABFÜLLUNG", 172, 146);
    g.fillText("NR 0417", 172, 174);
    g.fillStyle = "#8a2f27"; g.fillRect(172, 200, 96, 5);
    for (let i = 0; i < 34; i++) {
      g.fillStyle = i % 3 ? "#26282a" : "#e7e4d8";
      g.fillRect(360 + i * 4, 88, i % 3 ? 2 : 3, 60);
    }
    g.strokeStyle = "rgba(40,50,50,0.25)"; g.lineWidth = 3; g.strokeRect(8, 8, 496, 304);
  });

const signTex = () =>
  ctex("factorySign", 1024, 256, (g) => {
    g.fillStyle = "#20262a"; g.fillRect(0, 0, 1024, 256);
    g.strokeStyle = "#3d4a50"; g.lineWidth = 6; g.strokeRect(10, 10, 1004, 236);
    g.fillStyle = "#d8cfb8"; g.font = "700 104px ui-monospace, Consolas, monospace"; g.textAlign = "center";
    g.fillText("STERILWERK", 512, 142);
    g.fillStyle = "rgba(216,207,184,0.62)"; g.font = "22px ui-monospace, Consolas, monospace";
    g.fillText("WATTE · SEIT 1968", 512, 190);
    g.fillStyle = "#9a2f2a"; g.fillRect(330, 210, 364, 5);
  });

// One painted Europe, used twice: the corkboard map at 1:1, and the table map zoomed into the
// German-speaking task-force region. The zoom is a redraw at high resolution, not an upscale.
const REGION = { x: 200, y: 250, w: 260, h: 152.3 };
const paintMap = (g, r, region = false) => {
  g.save();
  if (region) { const k = 2048 / REGION.w; g.scale(k, k); g.translate(-REGION.x, -REGION.y); }
  {
    g.fillStyle = "#d8cfb2"; g.fillRect(0, 0, 1024, 640);
    // faint graticule
    g.strokeStyle = "rgba(92,102,104,0.13)"; g.lineWidth = 1;
    for (let x = 64; x < 1024; x += 64) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, 640); g.stroke(); }
    for (let y = 48; y < 640; y += 64) { g.beginPath(); g.moveTo(0, y); g.lineTo(1024, y); g.stroke(); }

    const land = [
      [95, 440], [88, 410], [92, 385], [110, 360], [120, 335], [106, 312], [130, 300], [150, 285],
      [170, 276], [185, 261], [205, 250], [226, 236], [240, 211], [255, 191], [270, 200], [285, 160],
      [300, 120], [320, 95], [345, 80], [370, 90], [390, 120], [410, 150], [430, 140], [450, 120],
      [500, 110], [540, 130], [560, 150], [590, 160], [620, 175], [660, 190], [700, 210], [730, 235],
      [750, 255], [760, 280], [740, 305], [720, 315], [700, 330], [690, 350], [700, 370], [720, 390],
      [740, 410], [730, 430], [700, 440], [680, 460], [660, 450], [650, 470], [635, 445], [620, 430],
      [610, 450], [590, 470], [580, 490], [570, 510], [560, 530], [540, 520], [520, 500], [500, 480],
      [490, 455], [470, 440], [450, 420], [430, 440], [410, 460], [390, 480], [370, 500], [350, 520],
      [330, 535], [310, 520], [290, 500], [270, 480], [250, 460], [230, 445], [210, 430], [190, 420],
      [170, 430], [150, 440], [130, 450], [110, 460],
    ];
    g.beginPath();
    land.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y)));
    g.closePath();
    g.fillStyle = "#c6ba98"; g.fill();
    g.strokeStyle = "#887d5f"; g.lineWidth = 3; g.stroke();
    // a hand-drawn second coastline pass, slightly offset and lighter
    g.strokeStyle = "rgba(240,232,208,0.42)"; g.lineWidth = 1.2; g.stroke();

    // islands / peninsulas that make Europe recognisable
    const island = (pts) => {
      g.beginPath(); pts.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y))); g.closePath();
      g.fillStyle = "#c6ba98"; g.fill(); g.strokeStyle = "#887d5f"; g.lineWidth = 2; g.stroke();
    };
    island([[200, 205], [216, 214], [226, 235], [216, 256], [200, 260], [190, 240], [185, 220]]); // Britain
    island([[160, 222], [176, 220], [180, 240], [168, 256], [156, 244], [154, 230]]); // Ireland
    island([[145, 132], [163, 128], [172, 142], [157, 150], [142, 144]]); // Iceland
    island([[544, 520], [562, 524], [558, 540], [540, 534]]); // Sicily
    island([[500, 482], [508, 486], [506, 508], [497, 512], [494, 494]]); // Sardinia
    island([[504, 458], [512, 460], [512, 476], [505, 478], [501, 468]]); // Corsica
    island([[664, 452], [684, 450], [690, 458], [674, 462]]); // Crete
    island([[742, 420], [754, 418], [756, 428], [746, 432]]); // Cyprus

    // highlighted countries: France, Germany, Austria
    const country = (pts, color, alpha) => {
      g.beginPath(); pts.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y))); g.closePath();
      g.fillStyle = color; g.globalAlpha = alpha; g.fill(); g.globalAlpha = 1;
      g.strokeStyle = "rgba(60,48,32,0.55)"; g.lineWidth = region ? 1.1 : 2; g.stroke();
    };
    country(MAP_FR, "#4d6f88", region ? 0.5 : 0.78); // France
    country(MAP_DE, "#b1503e", region ? 0.5 : 0.78); // Germany
    country(MAP_AT, "#7b7b3c", region ? 0.5 : 0.78); // Austria

    // borders (thin, broken, ink)
    g.strokeStyle = "rgba(84,72,52,0.5)"; g.lineWidth = 1.2; g.setLineDash([5, 4]);
    const border = (pts) => { g.beginPath(); pts.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y))); g.stroke(); };
    border([[212, 386], [238, 400], [258, 396], [286, 402]]);
    border([[296, 308], [306, 330], [300, 352], [308, 378]]);
    border([[384, 298], [402, 300], [420, 292]]);
    border([[374, 330], [402, 334], [430, 326]]);
    border([[344, 346], [350, 366], [374, 383]]);
    border([[560, 150], [548, 190], [560, 230], [550, 260]]);
    border([[430, 440], [452, 430], [470, 440]]);
    border([[620, 430], [640, 410], [660, 420]]);
    g.setLineDash([]);

    // small city dots (the wall map carries no names; the table tags carry them)
    g.fillStyle = "rgba(70,56,38,0.72)";
    for (const [x, y] of [[330, 325], [405, 355], [420, 370], [270, 320], [305, 325], [370, 275], [400, 345],
      [385, 350], [295, 320], [315, 295], [365, 345], [325, 360], [315, 365], [310, 290], [340, 320], [310, 300]]) {
      g.beginPath(); g.arc(x, y, 2.6, 0, 7); g.fill();
    }

    // labels
    if (!region) {
    g.textAlign = "center";
    g.fillStyle = "rgba(45,38,28,0.88)"; g.font = "700 27px ui-monospace, Consolas, monospace";
    g.fillText("DEUTSCHLAND", 342, 250);
    g.fillText("FRANKREICH", 244, 420);
    g.fillText("ÖSTERREICH", 424, 400);
    g.fillStyle = "rgba(62,74,80,0.6)"; g.font = "italic 16px Georgia, serif";
    g.fillText("NORDSEE", 232, 228);
    g.fillText("OSTSEE", 500, 178);
    g.fillText("MITTELMEER", 430, 560);

    // title block + compass + scale
    g.textAlign = "left";
    g.fillStyle = "rgba(42,36,26,0.9)"; g.font = "700 30px Georgia, serif";
    g.fillText("EUROPA", 54, 54);
    g.fillStyle = "rgba(70,60,44,0.7)"; g.font = "13px ui-monospace, Consolas, monospace";
    g.fillText("BUNDESKRIMINALAMT · TATPERSONEN", 54, 76);
    g.fillRect(54, 84, 210, 1);
    g.textAlign = "right"; g.fillText("STAND 1993", 272, 100);

    g.save(); g.translate(920, 548);
    g.strokeStyle = "rgba(54,46,34,0.65)"; g.lineWidth = 1.5;
    g.beginPath(); g.arc(0, 0, 28, 0, 7); g.stroke();
    g.beginPath(); g.moveTo(0, -36); g.lineTo(5, -16); g.lineTo(-5, -16); g.closePath(); g.fillStyle = "rgba(54,46,34,0.65)"; g.fill();
    g.beginPath(); g.moveTo(0, 36); g.lineTo(5, 16); g.lineTo(-5, 16); g.closePath(); g.stroke();
    g.font = "700 12px ui-monospace, Consolas, monospace"; g.textAlign = "center"; g.fillText("N", 0, -42);
    g.restore();

    g.strokeStyle = "rgba(54,46,34,0.65)"; g.lineWidth = 1.4;
    g.beginPath(); g.moveTo(54, 600); g.lineTo(254, 600); g.stroke();
    for (let x = 54; x <= 254; x += 50) { g.beginPath(); g.moveTo(x, 594); g.lineTo(x, 600); g.stroke(); }
    g.textAlign = "left"; g.font = "11px ui-monospace, Consolas, monospace"; g.fillStyle = "rgba(54,46,34,0.6)";
    g.fillText("0", 52, 616); g.fillText("500 km", 222, 616);
    }
    // paper grain and a few foxing spots
    if (!region) {
      for (let i = 0; i < 260; i++) {
        g.fillStyle = `rgba(110,90,60,${0.02 + r() * 0.05})`;
        g.beginPath(); g.arc(r() * 1024, r() * 640, 1 + r() * 3, 0, 7); g.fill();
      }
      for (let i = 0; i < 18; i++) {
        g.fillStyle = `rgba(120,96,58,${0.04 + r() * 0.08})`;
        g.beginPath(); g.arc(r() * 1024, r() * 640, 3 + r() * 9, 0, 7); g.fill();
      }
    }
  }
  g.restore();

  if (region) {
    // device-pixel annotations: 2048 x 1200 for the 260 x 152.3 map crop
    // label block in the empty north-west corner of the crop
    g.textAlign = "left";
    g.fillStyle = "rgba(42,36,26,0.9)"; g.font = "700 44px Georgia, serif";
    g.fillText("TATORTE 1993 – 2009", 58, 96);
    g.fillStyle = "rgba(70,60,44,0.72)"; g.font = "19px ui-monospace, Consolas, monospace";
    g.fillText("SOKO · SPUR 22", 60, 128);
    g.fillStyle = "rgba(54,46,34,0.5)"; g.fillRect(58, 142, 214, 2);

    // compass, bottom right
    g.save(); g.translate(1948, 1096);
    g.strokeStyle = "rgba(54,46,34,0.6)"; g.lineWidth = 3;
    g.beginPath(); g.arc(0, 0, 44, 0, 7); g.stroke();
    g.beginPath(); g.moveTo(0, -58); g.lineTo(10, -24); g.lineTo(-10, -24); g.closePath();
    g.fillStyle = "rgba(54,46,34,0.7)"; g.fill();
    g.beginPath(); g.moveTo(0, 58); g.lineTo(10, 24); g.lineTo(-10, 24); g.closePath(); g.stroke();
    g.font = "700 20px ui-monospace, Consolas, monospace"; g.textAlign = "center";
    g.fillStyle = "rgba(54,46,34,0.8)"; g.fillText("N", 0, -70);
    g.restore();

    // scale bar, bottom left
    g.strokeStyle = "rgba(54,46,34,0.6)"; g.lineWidth = 3;
    g.beginPath(); g.moveTo(60, 1100); g.lineTo(268, 1100); g.stroke();
    for (let x = 60; x <= 268; x += 52) { g.beginPath(); g.moveTo(x, 1088); g.lineTo(x, 1100); g.stroke(); }
    g.font = "17px ui-monospace, Consolas, monospace"; g.fillStyle = "rgba(54,46,34,0.7)"; g.textAlign = "left";
    g.fillText("0", 56, 1128); g.fillText("50 km", 240, 1128);

    // fine paper grain, drawn at this scale so it reads as paper and not as stains
    for (let i = 0; i < 900; i++) {
      g.fillStyle = `rgba(110,90,60,${0.015 + r() * 0.035})`;
      g.beginPath(); g.arc(r() * 2048, r() * 1200, 0.8 + r() * 2.2, 0, 7); g.fill();
    }
    // the fold lines of a map that has been opened and closed for sixteen years
    g.strokeStyle = "rgba(120,104,74,0.16)"; g.lineWidth = 2;
    g.beginPath(); g.moveTo(1024, 0); g.lineTo(1024, 1200); g.stroke();
    g.beginPath(); g.moveTo(0, 600); g.lineTo(2048, 600); g.stroke();
    g.strokeStyle = "rgba(255,248,230,0.2)"; g.lineWidth = 1;
    g.beginPath(); g.moveTo(1026, 0); g.lineTo(1026, 1200); g.stroke();
    g.beginPath(); g.moveTo(0, 602); g.lineTo(2048, 602); g.stroke();
  }
};

const mapTex = () => ctex("euroMap", 1024, 640, (g, r) => paintMap(g, r, false));
const regionTex = () => ctex("regionMap", 2048, 1200, (g, r) => paintMap(g, r, true));


const labelTex = (txt        ) =>
  ctex(`label:${txt}`, 512, 256, (g) => {
    g.fillStyle = "#ece3cc"; g.fillRect(0, 0, 512, 256);
    g.strokeStyle = "rgba(90,80,60,0.35)"; g.lineWidth = 3; g.strokeRect(10, 10, 492, 236);
    g.fillStyle = "#2c2620"; g.font = "700 54px ui-monospace, Consolas, monospace"; g.textAlign = "center";
    g.fillText(txt, 256, 150);
  });

const boxTex = () =>
  ctex("swabBox", 512, 512, (g, r) => {
    g.fillStyle = "#d9d2c2"; g.fillRect(0, 0, 512, 512);
    g.fillStyle = "#b23a2f"; g.fillRect(0, 0, 512, 108);
    g.fillStyle = "#f2ece0"; g.font = "700 42px ui-monospace, Consolas, monospace"; g.textAlign = "center";
    g.fillText("STERILWERK", 256, 68);
    g.fillStyle = "#3a3630"; g.font = "700 40px ui-monospace, Consolas, monospace";
    g.fillText("100 WATTESTÄBCHEN", 256, 182);
    g.font = "23px ui-monospace, Consolas, monospace";
    g.fillText("STERIL · EINMALGEBRAUCH", 256, 222);
    g.strokeStyle = "#8a8272"; g.lineWidth = 2; g.strokeRect(30, 250, 452, 222);
    g.fillStyle = "#8a8272"; g.font = "20px ui-monospace, Consolas, monospace";
    g.fillText("LOT 04-22 / SCHICHT 2", 256, 296);
    g.fillStyle = "rgba(60,54,48,0.55)"; g.font = "14px ui-monospace, Consolas, monospace";
    g.fillText("STERILWERK GMBH · HEILBRONN", 256, 448);
    for (let i = 0; i < 18; i++) {
      g.strokeStyle = "rgba(90,80,64,0.12)"; g.lineWidth = 1;
      g.beginPath(); g.moveTo(r() * 512, 250 + r() * 220); g.lineTo(r() * 512, 250 + r() * 220); g.stroke();
    }
  });

const windowTex = () =>
  ctex("factoryWin", 256, 384, (g) => {
    g.fillStyle = "#1b2740"; g.fillRect(0, 0, 256, 384);
    g.fillStyle = "rgba(120,150,190,0.18)";
    for (let i = 0; i < 5; i++) g.fillRect(20 + i * 46, 40, 16, 300);
    g.fillStyle = "#0d1420";
    for (let i = 0; i < 3; i++) g.fillRect(0, 120 + i * 90, 256, 8);
  });

// ---------------- small props ----------------
const makeHelix = (rad, height, levels, color) => {
  const g = new THREE.Group();
  const mat = new THREE.MeshBasicMaterial({ color, transparent: true, opacity: 0.92, blending: THREE.AdditiveBlending, depthWrite: false });
  for (let i = 0; i < levels; i++) {
    const a = (i / levels) * Math.PI * 4, y = -height / 2 + (i / (levels - 1)) * height;
    for (const s of [0, Math.PI]) {
      const dot = new THREE.Mesh(new THREE.SphereGeometry(0.006, 6, 5), mat);
      dot.position.set(Math.cos(a + s) * rad, y, Math.sin(a + s) * rad); g.add(dot);
    }
    if (i % 2 === 0) {
      const rung = new THREE.Mesh(new THREE.BoxGeometry(rad * 2, 0.004, 0.004), mat);
      rung.position.y = y; rung.rotation.y = -a; g.add(rung);
    }
  }
  for (const y of [-height / 2, height / 2]) {
    const end = new THREE.Mesh(new THREE.BoxGeometry(rad * 2, 0.003, 0.003), mat);
    end.position.y = y; g.add(end);
  }
  return g;
};

// ---------------- world ----------------
export class World {
  root = new THREE.Group();
  pool = new Pool();
  actors = [];
  fxs = [];
  sky;
  skyMat;
  fog = new THREE.Fog("#1a1a20", 8, 60);
  hemi;
  sun;
  v = new THREE.Vector3();
  sph = new THREE.Sphere();
  fr = new THREE.Frustum();
  m4 = new THREE.Matrix4();
  dyn                      = {};

  constructor() {
    const R = this.root;
    this.skyMat = new THREE.ShaderMaterial({
      uniforms: { c0: { value: new THREE.Color() }, c1: { value: new THREE.Color() }, c2: { value: new THREE.Color() },
        c3: { value: new THREE.Color() }, c4: { value: new THREE.Color() }, e: { value: new THREE.Vector4() } },
      vertexShader: "varying vec3 vP; void main(){ vP = normalize(position); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
      fragmentShader: `uniform vec3 c0, c1, c2, c3, c4; uniform vec4 e; varying vec3 vP;
        void main(){ float el = asin(clamp(normalize(vP).y, -1.0, 1.0));
          vec3 c = mix(c0, c1, smoothstep(0.0, e.x, el));
          c = mix(c, c2, smoothstep(e.x, e.y, el));
          c = mix(c, c3, smoothstep(e.y, e.z, el));
          c = mix(c, c4, smoothstep(e.z, e.w, el));
          gl_FragColor = vec4(c, 1.0); }`,
      side: THREE.BackSide, depthWrite: false, fog: false,
    });
    this.sky = new THREE.Mesh(new THREE.SphereGeometry(1100, 48, 24), this.skyMat);
    this.sky.renderOrder = -1;
    this.sky.frustumCulled = false;
    this.sky.layers.set(NOINK);
    R.add(this.sky);

    this.hemi = new THREE.HemisphereLight("#cfe6ff", "#3a3040", 0.9);
    this.sun = new THREE.DirectionalLight("#fff0d6", 2.2);
    this.sun.castShadow = true;
    this.sun.shadow.mapSize.set(2048, 2048);
    R.add(this.hemi, this.sun, this.sun.target);

    const M = {
      floor: lam("floorD", () => ({ map: rep(concrete(), 3, 3) })),
      wall: lam("wallD", () => ({ map: rep(plaster(), 2, 1) })),
      factoryWall: lam("factWallD", () => ({ map: rep(factoryWall(), 4, 1.2) })),
      labTile: lam("labTileD", () => ({ map: rep(labTile(), 4, 1) })),
      ceil: lam("ceilD", () => ({ color: "#2a2826" })),
      cork: lam("corkD", () => ({ map: cork() })),
      wood: lam("woodD", () => ({ map: wood() })),
      paper: lam("paperD", () => ({ map: paper() })),
      dark: lam("darkD", () => ({ color: "#1c1a18" })),
      metal: lam("metalD", () => ({ color: "#6a6f74" })),
      steel: lam("steelD", () => ({ color: "#4c5157" })),
      concrete: lam("concD", () => ({ color: "#5b5852" })),
      cotton: lam("cottonD", () => ({ color: "#d9d2c0" })),
      red: lam("redD", () => ({ color: "#9a2f2a" })),
    };
    this.M = M;
    const b = new Batch();

    // ---- case room ----
    b.add(boxGeo(V(ROOM.x0, -0.1, ROOM.z0), V(ROOM.x1, 0, ROOM.z1), 2.4), M.floor);
    b.add(boxGeo(V(ROOM.x0, 0, ROOM.z0), V(ROOM.x1, ROOM.h, ROOM.z0 + 0.2), 2.6), M.wall);
    b.add(boxGeo(V(ROOM.x0, 0, ROOM.z0), V(ROOM.x0 + 0.2, ROOM.h, ROOM.z1), 2.6), M.wall);
    b.add(boxGeo(V(ROOM.x1 - 0.2, 0, ROOM.z0), V(ROOM.x1, ROOM.h, ROOM.z1), 2.6), M.wall);
    b.add(boxGeo(V(ROOM.x0, ROOM.h - 0.1, ROOM.z0), V(ROOM.x1, ROOM.h, ROOM.z1), 2.4), M.ceil);

    // dark wainscot and a chair rail: the room needs a floor line, and the plaster must stop
    // reading as a repeating pattern behind the board
    b.add(boxGeo(V(ROOM.x0 + 0.2, 0, ROOM.z0 + 0.2), V(ROOM.x1 - 0.2, 1.0, ROOM.z0 + 0.27), 0), M.wood);
    b.add(boxGeo(V(ROOM.x0 + 0.2, 1.0, ROOM.z0 + 0.2), V(ROOM.x1 - 0.2, 1.06, ROOM.z0 + 0.31), 0), M.dark);
    b.add(boxGeo(V(ROOM.x0 + 0.2, 0, ROOM.z0 + 0.2), V(ROOM.x0 + 0.27, 1.0, ROOM.z1), 0), M.wood);
    b.add(boxGeo(V(ROOM.x0 + 0.2, 1.0, ROOM.z0 + 0.2), V(ROOM.x0 + 0.31, 1.06, ROOM.z1), 0), M.dark);
    b.add(boxGeo(V(ROOM.x1 - 0.27, 0, ROOM.z0 + 0.2), V(ROOM.x1 - 0.2, 1.0, ROOM.z1), 0), M.wood);
    b.add(boxGeo(V(ROOM.x1 - 0.31, 1.0, ROOM.z0 + 0.2), V(ROOM.x1 - 0.2, 1.06, ROOM.z1), 0), M.dark);

    // corkboard + frame
    b.add(boxGeo(V(BOARD.x0 - 0.08, BOARD.y0 - 0.08, BOARD.z - 0.05), V(BOARD.x1 + 0.08, BOARD.y1 + 0.08, BOARD.z), 0), M.wood);
    b.add(boxGeo(V(BOARD.x0, BOARD.y0, BOARD.z), V(BOARD.x1, BOARD.y1, BOARD.z + 0.04), 0), M.cork);

    // table
    b.add(boxGeo(V(-1.9, 0.86, -3.6), V(1.9, 0.94, -1.4), 0), M.wood);
    for (const [x, z] of [[-1.75, -3.45], [1.75, -3.45], [-1.75, -1.55], [1.75, -1.55]])
      b.add(boxGeo(V(x - 0.05, 0, z - 0.05), V(x + 0.05, 0.86, z + 0.05), 0), M.dark);

    // files, boxes, chair
    b.add(boxGeo(V(5.6, 0, -10.6), V(6.6, 1.5, -9.2), 0), M.metal);
    b.add(boxGeo(V(6.9, 0, -10.4), V(7.9, 1.2, -9.0), 0), M.metal);
    b.add(boxGeo(V(-7.4, 0, -6.0), V(-6.4, 0.7, -5.0), 0), M.wood);
    b.add(boxGeo(V(2.0, 0, -1.0), V(2.5, 0.48, -0.4), 0), M.wood); // chair seat
    b.add(boxGeo(V(2.0, 0.48, -1.0), V(2.12, 1.2, -0.94), 0), M.wood);
    // the typist's side desk: keeps the typewriter off the map table
    b.add(boxGeo(V(2.15, 0.88, -2.85), V(3.05, 0.94, -2.25), 0), M.wood);
    for (const [x, z] of [[2.2, -2.8], [3.0, -2.8], [2.2, -2.3], [3.0, -2.3]])
      b.add(boxGeo(V(x - 0.04, 0, z - 0.04), V(x + 0.04, 0.88, z + 0.04), 0), M.dark);
    b.add(boxGeo(V(2.75, 0.94, -2.75), V(2.98, 0.97, -2.5), 0), M.paper);
    b.build(R);

    // ---- board contents ----
    const board = new THREE.Group(); board.position.set(0, 0, BOARD.z + 0.045); R.add(board);
    const map = new THREE.Mesh(new THREE.PlaneGeometry(1.9, 1.2), new THREE.MeshLambertMaterial({ map: mapTex() }));
    map.position.set(-1.5, 2.55, 0); board.add(map);

    // three highlighted countries on the map, lit one after another in shot 3; each glow is drawn
    // from the same polygon as the map itself, so the colour never drifts off the country.
    const glow = (name, pts, color) => {
      const m = new THREE.Mesh(new THREE.PlaneGeometry(1.9, 1.2), new THREE.MeshBasicMaterial({
        map: ctex(`glow:${name}`, 1024, 640, (g) => {
          g.clearRect(0, 0, 1024, 640);
          g.beginPath(); pts.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y))); g.closePath();
          g.fillStyle = color; g.fill();
          g.strokeStyle = "rgba(255,255,255,0.55)"; g.lineWidth = 5; g.stroke();
        }),
        transparent: true, opacity: 0, blending: THREE.AdditiveBlending, depthWrite: false,
      }));
      m.position.set(-1.5, 2.55, 0.02); m.visible = false; board.add(m); return m;
    };
    this.dyn.countries = [
      glow("de", MAP_DE, "#ff8a62"),
      glow("fr", MAP_FR, "#78b8e8"),
      glow("at", MAP_AT, "#e6e070"),
    ];

    this.dyn.photos = [];
    const R2 = rng(99);
    const spots = [
      [0.50, 3.55], [1.05, 3.50], [1.62, 3.55], [2.20, 3.50], [2.75, 3.52],
      [0.60, 2.90], [2.62, 2.88],
      [0.55, 2.25], [2.70, 2.22],
      [0.60, 1.60], [1.30, 1.55], [2.05, 1.60], [2.75, 1.55],
    ];
    spots.forEach(([x, y], i) => {
      const g = new THREE.Group();
      g.position.set(x + (R2() - 0.5) * 0.06, y, 0.01);
      const w = 0.34, h = 0.44;
      const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshLambertMaterial({ map: photoTex(i) }));
      m.position.y = -h / 2; g.add(m);
      g.rotation.z = (R2() - 0.5) * 0.14;
      board.add(g);
      this.dyn.photos.push({ g, base: g.rotation.x, z: g.position.z, row: i < 5 ? 0 : 1, x, y, w, h, drop: 0 });
      // pin
      const pin = new THREE.Mesh(new THREE.CylinderGeometry(0.012, 0.012, 0.03, 6), new THREE.MeshLambertMaterial({ color: "#c23b2e" }));
      pin.rotation.x = Math.PI / 2; pin.position.set(0, 0, 0.03); g.add(pin);
    });

    // six red dots that land on six cases in shot 4
    this.dyn.redDots = [0, 2, 5, 8, 10, 11].map((i) => {
      const [x, y] = spots[i];
      const m = new THREE.Mesh(new THREE.CircleGeometry(0.052, 20), new THREE.MeshBasicMaterial({ color: "#d03327" }));
      m.position.set(x, y - 0.22, 0.055); m.scale.setScalar(0.0001); m.visible = false; board.add(m);
      return m;
    });

    // red strings
    const stringMat = new THREE.MeshBasicMaterial({ color: "#a82820" });
    this.dyn.strings = [];
    const string = (x1, y1, x2, y2, slack = false) => {
      const dx = x2 - x1, dy = y2 - y1, L = Math.hypot(dx, dy);
      const m = new THREE.Mesh(new THREE.PlaneGeometry(0.009, L), stringMat);
      m.position.set((x1 + x2) / 2, (y1 + y2) / 2, 0.03);
      m.rotation.z = Math.atan2(dx, dy);
      m.userData = { rz: m.rotation.z, y: m.position.y, slack };
      board.add(m); this.dyn.strings.push(m);
    };
    string(1.55, 2.60, -1.50, 2.62, true);  // the suspect to the map
    string(1.55, 2.60, 2.20, 3.50, true);   // to the top-right photos
    string(1.55, 2.60, 0.60, 2.25, true);   // to the left-hand photo
    string(-1.50, 2.62, 0.50, 3.55);
    string(2.20, 3.50, 2.75, 3.55);
    string(-1.85, 2.95, 0.60, 1.60);
    string(0.50, 3.55, 0.60, 2.90);

    // the pale rectangle left behind when the silhouette comes off the board (shot 13)
    const blank = new THREE.Mesh(new THREE.PlaneGeometry(0.56, 0.78), new THREE.MeshLambertMaterial({
      map: ctex("blankPatch", 256, 384, (g) => {
        g.clearRect(0, 0, 256, 384);
        g.fillStyle = "#d6ccb2"; g.fillRect(4, 4, 248, 376);
        g.fillStyle = "rgba(255,250,232,0.5)"; g.fillRect(4, 4, 248, 12);
        g.strokeStyle = "rgba(70,60,45,0.45)"; g.lineWidth = 2; g.strokeRect(4, 4, 248, 376);
        g.fillStyle = "rgba(210,198,170,0.55)"; // tape at the corners
        g.fillRect(0, 0, 56, 18); g.fillRect(200, 0, 56, 18);
        g.fillRect(0, 366, 56, 18); g.fillRect(200, 366, 56, 18);
        g.fillStyle = "#3a342a"; g.beginPath(); g.arc(128, 15, 4, 0, 7); g.fill(); // the pin hole
        g.fillStyle = "rgba(120,104,78,0.10)";
        for (let i = 0; i < 30; i++) g.fillRect(20 + (i * 71) % 210, 30 + (i * 47) % 330, 4 + (i % 5) * 3, 2);
      }), transparent: true, opacity: 0, alphaTest: 0.02, depthWrite: false,
    }));
    blank.position.set(1.55, 2.60, 0.015); blank.rotation.z = -0.03; blank.visible = false;
    board.add(blank);
    this.dyn.blank = blank;

    // the faceless silhouette
    const sil = new THREE.Mesh(new THREE.PlaneGeometry(0.56, 0.78), new THREE.MeshLambertMaterial({
      map: ctex("faceless", 256, 384, (g) => {
        g.clearRect(0, 0, 256, 384);
        g.fillStyle = "#221d19";
        g.beginPath(); g.ellipse(128, 92, 52, 62, 0, 0, 7); g.fill();
        g.beginPath(); g.moveTo(128, 140); g.bezierCurveTo(74, 150, 44, 220, 40, 384);
        g.lineTo(216, 384); g.bezierCurveTo(212, 220, 182, 150, 128, 140); g.fill();
      }), transparent: true, opacity: 1, alphaTest: 0.35, depthWrite: false,
    }));
    sil.position.set(1.55, 2.60, 0.02); sil.rotation.z = -0.03;
    board.add(sil);
    this.dyn.sil = sil;

    const lab = new THREE.Mesh(new THREE.PlaneGeometry(0.30, 0.15), new THREE.MeshLambertMaterial({ map: labelTex("TANPA WAJAH"), transparent: true }));
    lab.position.set(1.55, 1.72, 0.02); board.add(lab);

    // ---- table: map + typewriter ----
    const tableMap = new THREE.Mesh(new THREE.PlaneGeometry(2.9, 1.7), new THREE.MeshLambertMaterial({ map: regionTex() }));
    tableMap.rotation.x = -Math.PI / 2; tableMap.position.set(0, 0.945, -2.5); R.add(tableMap);
    this.dyn.tableMap = tableMap;

    // pins and city tags on the table map (shots 8-9). Every pin is placed in map pixels, and
    // its label lies beside it on a short red thread, so the paper stays readable at a glance.
    const pinMat = new THREE.MeshLambertMaterial({ color: "#b83026" });
    const pinTop = new THREE.MeshLambertMaterial({ color: "#d9483a" });
    const mapPx = (px, py) => [-1.45 + ((px - REGION.x) / REGION.w) * 2.9, -3.35 + ((py - REGION.y) / REGION.h) * 1.7];
    const city = (name, px, py, ox, oz) => {
      const [x, z] = mapPx(px, py);
      const g = new THREE.Group(); g.position.set(x, 0.945, z); R.add(g);
      const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.006, 0.006, 0.075, 6), pinMat); stem.position.y = 0.038; g.add(stem);
      const head = new THREE.Mesh(new THREE.SphereGeometry(0.014, 8, 6), pinTop); head.position.y = 0.078; g.add(head);
      const tag = new THREE.Mesh(new THREE.PlaneGeometry(0.15, 0.055), new THREE.MeshLambertMaterial({
        map: ctex(`city:${name}`, 320, 112, (gg) => {
          gg.fillStyle = "#e6dcc2"; gg.fillRect(0, 0, 320, 112);
          gg.strokeStyle = "rgba(80,70,50,0.32)"; gg.lineWidth = 4; gg.strokeRect(5, 5, 310, 102);
          gg.fillStyle = "#2c2a24"; gg.font = "700 40px ui-monospace, Consolas, monospace"; gg.textAlign = "center";
          gg.fillText(name, 160, 72);
        }), side: THREE.DoubleSide,
      }));
      tag.rotation.x = -Math.PI / 2; tag.rotation.z = -0.06; tag.position.set(ox, 0.004, oz); g.add(tag);
      const L = Math.hypot(ox, oz);
      if (L > 0.02) {
        const th = new THREE.Mesh(new THREE.PlaneGeometry(0.004, L), new THREE.MeshBasicMaterial({ color: "#a82820" }));
        th.rotation.x = -Math.PI / 2; th.rotation.z = Math.atan2(-ox, -oz);
        th.position.set(ox / 2, 0.002, oz / 2); g.add(th);
      }
      return g;
    };
    [
      ["HEILBRONN", 316, 332, -0.12, -0.17],
      ["STRASBOURG", 296, 330, -0.13, 0.14],
      ["PARIS", 248, 320, -0.13, 0.02],
      ["WIEN", 400, 356, 0.15, -0.05],
      ["LINZ", 392, 352, 0.02, 0.16],
      ["GRAZ", 412, 372, 0.11, 0.15],
      ["SALZBURG", 376, 360, -0.17, 0.15],
      ["MÜNCHEN", 352, 336, 0.13, -0.15],
      ["ZÜRICH", 332, 352, -0.15, -0.12],
      ["BERLIN", 352, 284, 0.13, -0.09],
      ["KÖLN", 318, 300, -0.15, -0.10],
    ].forEach(([n, px, py, ox, oz]) => city(n, px, py, ox, oz));

    // typewriter (shot 7): the name is typed while the narrator says it
    const tw = new THREE.Group(); tw.position.set(2.6, 0.94, -2.55); R.add(tw);
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.56, 0.13, 0.34), M.dark); body.position.y = 0.065; tw.add(body);
    const deck = new THREE.Mesh(new THREE.BoxGeometry(0.52, 0.03, 0.3), M.metal); deck.position.y = 0.145; tw.add(deck);
    const platen = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.035, 0.5, 14), new THREE.MeshLambertMaterial({ color: "#22201c" }));
    platen.rotation.z = Math.PI / 2; platen.position.set(0, 0.3, -0.1); tw.add(platen);
    for (const s of [-1, 1]) {
      const knob = new THREE.Mesh(new THREE.CylinderGeometry(0.045, 0.045, 0.02, 12), M.metal);
      knob.rotation.z = Math.PI / 2; knob.position.set(s * 0.26, 0.3, -0.1); tw.add(knob);
    }
    // a fan of type bars under the platen
    for (let i = 0; i < 9; i++) {
      const bar = new THREE.Mesh(new THREE.BoxGeometry(0.006, 0.004, 0.14), M.metal);
      bar.position.set(-0.16 + i * 0.04, 0.2, -0.02); bar.rotation.y = (i - 4) * 0.06; tw.add(bar);
    }
    for (const s of [-1, 1]) { // ribbon spools
      const spool = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.035, 0.018, 12), new THREE.MeshLambertMaterial({ color: "#6d2822" }));
      spool.position.set(s * 0.18, 0.175, -0.06); tw.add(spool);
    }
    // three rows of round keys, the outer rows shifted like a real keyboard
    for (let r = 0; r < 3; r++) for (let c = 0; c < 10; c++) {
      const k = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.014, 0.012, 12), new THREE.MeshLambertMaterial({ color: "#cfc7b4" }));
      k.position.set(-0.198 + c * 0.044 + (r % 2) * 0.022, 0.172, -0.03 + r * 0.042);
      tw.add(k);
      this.dyn["key" + r + "_" + c] = k;
    }
    const space = new THREE.Mesh(new THREE.BoxGeometry(0.19, 0.01, 0.022), new THREE.MeshLambertMaterial({ color: "#b9b09c" }));
    space.position.set(0, 0.168, 0.09); tw.add(space);
    // live paper: the canvas is repainted as the name is typed
    const paperCv = document.createElement("canvas"); paperCv.width = 512; paperCv.height = 768;
    const paperG = paperCv.getContext("2d");
    const paperTex = new THREE.CanvasTexture(paperCv);
    paperTex.colorSpace = THREE.SRGBColorSpace; paperTex.anisotropy = 8;
    const paintPaper = (chars) => {
      paperG.setTransform(1, 0, 0, 1, 0, 0); paperG.clearRect(0, 0, 512, 768);
      paintTyped(paperG, rng(4242), chars); paperTex.needsUpdate = true;
    };
    paintPaper(0);
    const paperSheet = new THREE.Mesh(new THREE.PlaneGeometry(0.26, 0.39), new THREE.MeshLambertMaterial({ map: paperTex, side: THREE.DoubleSide }));
    paperSheet.position.set(0, 0.38, -0.105); paperSheet.rotation.x = -0.12; tw.add(paperSheet);
    this.dyn.typePaper = { paint: paintPaper, chars: 0 };
    this.dyn.typewriter = tw;

    // ---- evidence table (shot 5): the officer who was one of the six ----
    b.add(boxGeo(V(-7.15, 0.86, -6.45), V(-5.25, 0.93, -4.95), 0), M.wood);
    for (const [x, z] of [[-7.05, -6.35], [-5.35, -6.35], [-7.05, -5.05], [-5.35, -5.05]])
      b.add(boxGeo(V(x - 0.04, 0, z - 0.04), V(x + 0.04, 0.86, z + 0.04), 0), M.dark);
    b.add(boxGeo(V(-5.95, 0.93, -6.2), V(-5.55, 1.03, -5.95), 0), M.metal);
    b.build(R);

    const cap = new THREE.Group(); cap.position.set(-6.82, 0.94, -5.32); R.add(cap);
    const crown = new THREE.Mesh(new THREE.CylinderGeometry(0.145, 0.162, 0.095, 20), new THREE.MeshLambertMaterial({ color: "#242c30" }));
    crown.position.y = 0.05; cap.add(crown);
    const capTop = new THREE.Mesh(new THREE.SphereGeometry(0.146, 20, 10, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.MeshLambertMaterial({ color: "#2b3438" }));
    capTop.scale.y = 0.35; capTop.position.y = 0.096; cap.add(capTop);
    const band = new THREE.Mesh(new THREE.CylinderGeometry(0.163, 0.163, 0.016, 20), new THREE.MeshLambertMaterial({ color: "#b9963f" }));
    band.position.y = 0.012; cap.add(band);
    const visor = new THREE.Mesh(new THREE.BoxGeometry(0.24, 0.016, 0.13), new THREE.MeshLambertMaterial({ color: "#14181a" }));
    visor.position.set(0, 0.004, 0.17); visor.rotation.x = -0.12; cap.add(visor);
    const capBadge = new THREE.Mesh(new THREE.PlaneGeometry(0.05, 0.06), new THREE.MeshBasicMaterial({
      map: ctex("capBadge", 64, 80, (g) => {
        g.fillStyle = "#c8a74a"; g.beginPath(); g.moveTo(32, 4); g.lineTo(58, 20); g.lineTo(50, 62); g.lineTo(32, 76); g.lineTo(14, 62); g.lineTo(6, 20); g.fill();
        g.fillStyle = "#2b3033"; g.beginPath(); g.arc(32, 34, 10, 0, 7); g.fill();
      }), transparent: true,
    }));
    capBadge.position.set(0, 0.058, 0.151); cap.add(capBadge);

    const badge = new THREE.Mesh(new THREE.PlaneGeometry(0.17, 0.21), new THREE.MeshBasicMaterial({
      map: ctex("policeBadge", 128, 160, (g) => {
        g.clearRect(0, 0, 128, 160);
        g.fillStyle = "#c9a848"; g.beginPath(); g.moveTo(64, 6); g.lineTo(116, 38); g.lineTo(102, 128); g.lineTo(64, 154); g.lineTo(26, 128); g.lineTo(12, 38); g.fill();
        g.fillStyle = "#8a6f2a"; g.beginPath(); g.arc(64, 64, 24, 0, 7); g.fill();
        g.fillStyle = "#e3cd82"; g.beginPath();
        for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + (i * Math.PI) / 5, r = i % 2 ? 7 : 17; g.lineTo(64 + Math.cos(a) * r, 64 + Math.sin(a) * r); }
        g.fill();
        g.fillStyle = "#8a6f2a"; g.font = "700 14px ui-monospace, Consolas, monospace"; g.textAlign = "center"; g.fillText("POLIZEI", 64, 120);
      }), transparent: true, side: THREE.DoubleSide,
    }));
    badge.rotation.x = -Math.PI / 2 + 0.06; badge.rotation.z = -0.14; badge.position.set(-6.42, 0.938, -5.2); R.add(badge);

    const frame = new THREE.Group(); frame.position.set(-5.98, 1.11, -5.58); frame.rotation.set(-0.1, -0.16, 0.03); R.add(frame);
    const frameBack = new THREE.Mesh(new THREE.BoxGeometry(0.27, 0.35, 0.025), M.dark); frame.add(frameBack);
    const portrait = new THREE.Mesh(new THREE.PlaneGeometry(0.23, 0.31), new THREE.MeshLambertMaterial({ map: officerPhoto() }));
    portrait.position.z = 0.014; frame.add(portrait);
    const frameLeg = new THREE.Mesh(new THREE.BoxGeometry(0.03, 0.03, 0.12), M.dark);
    frameLeg.position.set(0, -0.14, -0.09); frame.add(frameLeg);

    // a manila case folder and a bagged swab: the case and the thing that framed her
    const folder = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.014, 0.3), M.paper);
    folder.position.set(-6.15, 0.939, -5.55); folder.rotation.y = 0.1; R.add(folder);
    const ebag = new THREE.Mesh(new THREE.PlaneGeometry(0.24, 0.15), new THREE.MeshBasicMaterial({ color: "#d8d4c8", transparent: true, opacity: 0.45, side: THREE.DoubleSide }));
    ebag.rotation.x = -Math.PI / 2; ebag.rotation.z = 0.2; ebag.position.set(-6.05, 0.943, -5.08); R.add(ebag);
    const eswab = new THREE.Mesh(new THREE.CylinderGeometry(0.006, 0.006, 0.2, 6), new THREE.MeshBasicMaterial({ color: "#ece5d4" }));
    eswab.rotation.z = Math.PI / 2; eswab.rotation.y = 0.2; eswab.position.set(-6.05, 0.948, -5.08); R.add(eswab);

    const deskLamp = new THREE.Group(); deskLamp.position.set(-6.9, 0.93, -6.02); R.add(deskLamp);
    const lbase = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.14, 0.035, 14), M.dark); lbase.position.y = 0.018; deskLamp.add(lbase);
    const larm = new THREE.Mesh(new THREE.BoxGeometry(0.032, 0.56, 0.032), M.dark);
    larm.position.set(0.08, 0.29, 0.08); larm.rotation.set(0.32, 0, -0.5); deskLamp.add(larm);
    const larm2 = new THREE.Mesh(new THREE.BoxGeometry(0.028, 0.4, 0.028), M.dark);
    larm2.position.set(0.3, 0.52, 0.17); larm2.rotation.set(0.2, 0, 1.0); deskLamp.add(larm2);
    const lshade = new THREE.Mesh(new THREE.ConeGeometry(0.145, 0.18, 14, 1, true), M.dark);
    lshade.position.set(0.47, 0.6, 0.22); lshade.rotation.set(0.2, 0, 0.35); deskLamp.add(lshade);
    const lbulb = new THREE.Mesh(new THREE.SphereGeometry(0.04, 8, 6), new THREE.MeshBasicMaterial({ color: "#ffdca8" }));
    lbulb.position.set(0.47, 0.515, 0.22); deskLamp.add(lbulb);
    const lampLight = new THREE.PointLight("#ffcf9a", 2.4, 3.2, 2);
    lampLight.position.set(0.47, 0.5, 0.22); deskLamp.add(lampLight);
    this.dyn.deskLamp = deskLamp;
    const evidenceLight = new THREE.PointLight("#ffcf9a", 3.2, 3.5, 2);
    evidenceLight.position.set(-6.45, 1.6, -5.35); R.add(evidenceLight);

    // ---- lab corner ----
    const LR = { x0: 11.9, x1: 16.5, z0: -8.7, z1: -3.5, h: 3.4 };
    b.add(boxGeo(V(LR.x0, -0.1, LR.z0), V(LR.x1, 0, LR.z1), 2.4), M.floor);
    b.add(boxGeo(V(LR.x0, 0, LR.z0), V(LR.x1, LR.h, LR.z0 + 0.2), 2.6), M.labTile);
    b.add(boxGeo(V(LR.x0, 0, LR.z0), V(LR.x0 + 0.2, LR.h, LR.z1), 2.6), M.labTile);
    b.add(boxGeo(V(LR.x1 - 0.2, 0, LR.z0), V(LR.x1, LR.h, LR.z1), 2.6), M.labTile);
    b.add(boxGeo(V(LR.x0, LR.h - 0.1, LR.z0), V(LR.x1, LR.h, LR.z1), 2.4), M.ceil);
    // bench
    b.add(boxGeo(V(LAB.x - 1.7, 0, LAB.z - 1.0), V(LAB.x + 1.7, 0.95, LAB.z + 1.0), 0), M.steel);
    b.add(boxGeo(V(LAB.x - 1.6, 0.95, LAB.z - 0.9), V(LAB.x + 1.6, 1.0, LAB.z + 0.9), 0), M.metal);
    // shelves on the back wall, with sample jars
    b.add(boxGeo(V(12.25, 1.78, -8.52), V(15.95, 1.82, -8.34), 0), M.metal);
    b.add(boxGeo(V(12.25, 2.42, -8.52), V(15.95, 2.46, -8.34), 0), M.metal);
    for (let i = 0; i < 9; i++) {
      const x = 12.45 + i * 0.36, h = 0.16 + (i % 3) * 0.04;
      b.add(boxGeo(V(x, 1.82, -8.44), V(x + 0.11, 1.82 + h, -8.33), 0), i % 3 === 0 ? M.red : M.concrete);
    }
    for (let i = 0; i < 7; i++) {
      const x = 12.6 + i * 0.42, h = 0.12 + (i % 2) * 0.05;
      b.add(boxGeo(V(x, 2.46, -8.44), V(x + 0.14, 2.46 + h, -8.31), 0), M.metal);
    }
    // a wrapped cotton bale on a pallet in the back corner: the thing the whole manhunt is about
    b.add(boxGeo(V(15.0, 0, -8.3), V(16.2, 0.12, -7.25), 0), M.wood);
    b.add(boxGeo(V(15.05, 0.12, -8.25), V(16.15, 0.82, -7.3), 0), M.cotton);
    b.build(R);
    // plastic wrap on the bale, and a red lot tag
    const wrap = new THREE.Mesh(new THREE.PlaneGeometry(1.06, 0.66), new THREE.MeshBasicMaterial({ color: "#eef0e6", transparent: true, opacity: 0.16, side: THREE.DoubleSide }));
    wrap.position.set(15.6, 0.47, -7.27); R.add(wrap);
    const baleTag = new THREE.Mesh(new THREE.PlaneGeometry(0.16, 0.1), new THREE.MeshBasicMaterial({ map: labelTex("LOT 22") }));
    baleTag.position.set(15.45, 0.6, -7.26); R.add(baleTag);

    // biohazard sign and a wall clock
    const bio = new THREE.Mesh(new THREE.PlaneGeometry(0.46, 0.32), new THREE.MeshBasicMaterial({
      map: ctex("bioSign", 320, 224, (g) => {
        g.fillStyle = "#e9e4d6"; g.fillRect(0, 0, 320, 224);
        g.strokeStyle = "#9a2f2a"; g.lineWidth = 8; g.strokeRect(6, 6, 308, 212);
        g.fillStyle = "#9a2f2a"; g.font = "700 30px ui-monospace, Consolas, monospace"; g.textAlign = "center";
        g.fillText("BIOGEFAHR", 160, 46);
        g.save(); g.translate(160, 116); g.fillStyle = "#9a2f2a";
        for (let i = 0; i < 3; i++) { g.rotate((Math.PI * 2) / 3); g.beginPath(); g.arc(0, -34, 22, 0, 7); g.fill(); }
        g.beginPath(); g.arc(0, 0, 12, 0, 7); g.fill(); g.restore();
        g.fillStyle = "#3a3630"; g.font = "700 20px ui-monospace, Consolas, monospace";
        g.fillText("SPUR 22 · ZUTRITT NUR BEFUGTE", 160, 198);
      }),
    }));
    bio.position.set(12.95, 2.55, -8.48); R.add(bio);
    const clock = new THREE.Mesh(new THREE.CircleGeometry(0.17, 24), new THREE.MeshBasicMaterial({
      map: ctex("labClock", 256, 256, (g) => {
        g.fillStyle = "#e8e3d4"; g.beginPath(); g.arc(128, 128, 124, 0, 7); g.fill();
        g.strokeStyle = "#2c2a24"; g.lineWidth = 8; g.stroke();
        g.fillStyle = "#2c2a24"; g.font = "700 22px ui-monospace, Consolas, monospace"; g.textAlign = "center";
        for (let i = 0; i < 12; i++) { const a = (i / 12) * Math.PI * 2; g.fillText(String(i === 0 ? 12 : i), 128 + Math.sin(a) * 94, 136 - Math.cos(a) * 94); }
        g.strokeStyle = "#2c2a24"; g.lineWidth = 7; g.beginPath(); g.moveTo(128, 128); g.lineTo(128, 64); g.stroke();
        g.lineWidth = 5; g.beginPath(); g.moveTo(128, 128); g.lineTo(176, 148); g.stroke();
      }),
    }));
    clock.position.set(15.55, 2.6, -8.48); R.add(clock);
    // cold ceiling tube over the bench
    const tube = new THREE.Mesh(new THREE.BoxGeometry(1.5, 0.05, 0.12), new THREE.MeshBasicMaterial({ color: "#e8f2f0" }));
    tube.position.set(14.2, 3.2, -6.2); R.add(tube);
    const tubeLight = new THREE.PointLight("#dff0ee", 2.6, 6, 2);
    tubeLight.position.set(14.2, 3.05, -6.2); R.add(tubeLight);

    const scope = new THREE.Group(); scope.position.set(LAB.x + 0.2, 1.0, LAB.z - 0.1); R.add(scope);
    const base = new THREE.Mesh(new THREE.CylinderGeometry(0.16, 0.2, 0.05, 16), M.dark); base.position.y = 0.025; scope.add(base);
    const arm = new THREE.Mesh(new THREE.BoxGeometry(0.07, 0.42, 0.07), M.dark); arm.position.set(0, 0.24, -0.06); scope.add(arm);
    const scopeTube = new THREE.Mesh(new THREE.CylinderGeometry(0.045, 0.055, 0.3, 12), M.metal);
    scopeTube.position.set(0, 0.46, 0.02); scopeTube.rotation.x = 0.18; scope.add(scopeTube);
    const stage = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.02, 0.2), M.metal); stage.position.set(0, 0.19, 0.06); scope.add(stage);
    const knob = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.035, 0.03, 10), M.red);
    knob.rotation.z = Math.PI / 2; knob.position.set(0.09, 0.32, -0.04); scope.add(knob);
    this.dyn.scope = scope;

    // swab rack
    const rack = new THREE.Group(); rack.position.set(LAB.x - 0.9, 1.0, LAB.z - 0.1); R.add(rack);
    const tray = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.03, 0.16), M.metal); rack.add(tray);
    for (let i = 0; i < 7; i++) {
      const s = new THREE.Mesh(new THREE.CylinderGeometry(0.005, 0.005, 0.22, 5), new THREE.MeshLambertMaterial({ color: "#d8d2c4" }));
      s.position.set(-0.13 + i * 0.044, 0.11, 0); s.rotation.x = 0.1; rack.add(s);
    }
    this.dyn.rack = rack;

    // glassware, a centrifuge and a tagged cotton sample on the bench
    const glassMat = new THREE.MeshLambertMaterial({ color: "#bcd6d2", transparent: true, opacity: 0.38, side: THREE.DoubleSide });
    const liquidMat = new THREE.MeshLambertMaterial({ color: "#8fb8a8", transparent: true, opacity: 0.55 });
    const beaker = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.05, 0.13, 14, 1, true), glassMat);
    beaker.position.set(13.0, 1.065, -6.2); R.add(beaker);
    const beerLiq = new THREE.Mesh(new THREE.CylinderGeometry(0.048, 0.046, 0.07, 14), liquidMat);
    beerLiq.position.set(13.0, 1.035, -6.2); R.add(beerLiq);
    const flask = new THREE.Mesh(new THREE.ConeGeometry(0.065, 0.12, 14, 1, true), glassMat);
    flask.position.set(13.15, 1.06, -6.62); R.add(flask);
    const flaskNeck = new THREE.Mesh(new THREE.CylinderGeometry(0.018, 0.022, 0.07, 10, 1, true), glassMat);
    flaskNeck.position.set(13.15, 1.155, -6.62); R.add(flaskNeck);
    const tubeRack = new THREE.Group(); tubeRack.position.set(13.38, 1.0, -6.8); R.add(tubeRack);
    const trBase = new THREE.Mesh(new THREE.BoxGeometry(0.24, 0.025, 0.1), M.metal); trBase.position.y = 0.012; tubeRack.add(trBase);
    for (let i = 0; i < 6; i++) {
      const t = new THREE.Mesh(new THREE.CylinderGeometry(0.011, 0.011, 0.14, 8, 1, true), glassMat);
      t.position.set(-0.09 + i * 0.036, 0.085, 0); tubeRack.add(t);
      const l = new THREE.Mesh(new THREE.CylinderGeometry(0.009, 0.009, 0.055, 8), liquidMat);
      l.position.set(-0.09 + i * 0.036, 0.04, 0); tubeRack.add(l);
    }
    const centrifuge = new THREE.Group(); centrifuge.position.set(15.02, 1.0, -6.32); R.add(centrifuge);
    const cBase = new THREE.Mesh(new THREE.BoxGeometry(0.26, 0.14, 0.22), M.metal); cBase.position.y = 0.07; centrifuge.add(cBase);
    const cLid = new THREE.Mesh(new THREE.CylinderGeometry(0.105, 0.11, 0.035, 16), M.steel); cLid.position.y = 0.16; centrifuge.add(cLid);
    const cKnob = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.014, 0.03, 8), M.red); cKnob.position.set(0, 0.19, 0); centrifuge.add(cKnob);
    const sample = new THREE.Group(); sample.position.set(15.2, 1.0, -5.82); R.add(sample);
    const sBale = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.26, 0.28), M.cotton); sBale.position.y = 0.13; sample.add(sBale);
    const sWrap = new THREE.Mesh(new THREE.BoxGeometry(0.35, 0.27, 0.29), new THREE.MeshBasicMaterial({ color: "#f2f4ea", transparent: true, opacity: 0.12, depthWrite: false }));
    sWrap.position.y = 0.13; sample.add(sWrap);
    const sTag = new THREE.Mesh(new THREE.PlaneGeometry(0.1, 0.065), new THREE.MeshBasicMaterial({ map: labelTex("SPUR 22") }));
    sTag.position.set(0.02, 0.16, 0.142); sample.add(sTag);


    // monitor with the DNA match + the employee ID that ends the manhunt
    const monitor = new THREE.Group(); monitor.position.set(14.55, 1.0, -6.56); R.add(monitor);
    const mbase = new THREE.Mesh(new THREE.BoxGeometry(0.4, 0.03, 0.24), M.dark); mbase.position.y = 0.015; monitor.add(mbase);
    const mstem = new THREE.Mesh(new THREE.BoxGeometry(0.07, 0.16, 0.07), M.dark); mstem.position.y = 0.11; monitor.add(mstem);
    const bezel = new THREE.Mesh(new THREE.BoxGeometry(0.84, 0.58, 0.06), M.dark); bezel.position.y = 0.42; monitor.add(bezel);
    const screen = new THREE.Mesh(new THREE.PlaneGeometry(0.76, 0.5), new THREE.MeshBasicMaterial({
      map: ctex("labScreen", 512, 320, (g) => {
        g.fillStyle = "#07131a"; g.fillRect(0, 0, 512, 320);
        g.strokeStyle = "rgba(80,190,210,0.16)"; g.lineWidth = 1;
        for (let x = 0; x < 512; x += 16) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, 320); g.stroke(); }
        for (let y = 0; y < 320; y += 16) { g.beginPath(); g.moveTo(0, y); g.lineTo(512, y); g.stroke(); }
        g.fillStyle = "#8fe6ee"; g.font = "700 22px ui-monospace, Consolas, monospace";
        g.fillText("DNA · ABGLEICH", 26, 42);
        g.fillStyle = "rgba(143,230,238,0.55)"; g.font = "16px ui-monospace, Consolas, monospace";
        g.fillText("PROBE 04 / SPUR 22", 26, 70);
        g.fillStyle = "#d8f6f8"; g.font = "700 46px ui-monospace, Consolas, monospace";
        g.fillText("99.98 %", 26, 270);
        g.fillStyle = "rgba(143,230,238,0.4)"; g.fillRect(26, 286, 300, 4);
        g.fillStyle = "#8fe6ee"; g.fillRect(26, 286, 296, 4);
      }),
    }));
    screen.position.set(0, 0.42, 0.034); monitor.add(screen);
    const helix = makeHelix(0.075, 0.34, 26, "#7fe4ef");
    helix.position.set(0, 0.42, 0.1); monitor.add(helix);
    this.dyn.helix = helix;

    // the employee card, hinged at its bottom edge so it can tilt up out of the bench light
    const idGroup = new THREE.Group();
    idGroup.position.set(13.95, 1.0, -5.92); idGroup.rotation.x = -1.32;
    R.add(idGroup);
    const id = new THREE.Mesh(new THREE.PlaneGeometry(0.36, 0.225), new THREE.MeshLambertMaterial({ map: idCard(), side: THREE.DoubleSide }));
    id.position.set(0, 0.114, 0.006); id.rotation.x = 0.05; idGroup.add(id);
    const idStand = new THREE.Mesh(new THREE.BoxGeometry(0.1, 0.022, 0.07), M.metal);
    idStand.position.set(0, 0.011, 0); idGroup.add(idStand);
    this.dyn.idCard = idGroup;

    const labBag = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 0.2), new THREE.MeshBasicMaterial({ color: "#cfd4ca", transparent: true, opacity: 0.4, side: THREE.DoubleSide }));
    labBag.rotation.x = -Math.PI / 2; labBag.position.set(13.85, 1.005, -6.15); R.add(labBag);
    const labSwab = new THREE.Mesh(new THREE.CylinderGeometry(0.006, 0.006, 0.22, 6), new THREE.MeshBasicMaterial({ color: "#ece5d4" }));
    labSwab.rotation.z = Math.PI / 2; labSwab.rotation.y = 0.3; labSwab.position.set(13.85, 1.012, -6.15); R.add(labSwab);

    // lab lamp
    const labLamp = new THREE.Mesh(new THREE.ConeGeometry(0.16, 0.2, 12, 1, true), M.dark);
    labLamp.position.set(LAB.x, 2.5, LAB.z); labLamp.rotation.x = Math.PI; R.add(labLamp);
    const labGlow = new THREE.Mesh(new THREE.SphereGeometry(0.05, 8, 6), new THREE.MeshBasicMaterial({ color: "#ffdca8" }));
    labGlow.position.set(LAB.x, 2.42, LAB.z); R.add(labGlow);
    const labLight = new THREE.PointLight("#ffd2a0", 7, 6, 2);
    labLight.position.set(LAB.x, 2.4, LAB.z + 0.2); R.add(labLight);

    // ---- factory hall ----
    b.add(boxGeo(V(FACT.x0, -0.1, FACT.z0), V(FACT.x1, 0, FACT.z1), 3), M.concrete);
    b.add(boxGeo(V(FACT.x0, 0, FACT.z0), V(FACT.x1, FACT.h, FACT.z0 + 0.2), 3), M.concrete);
    b.add(boxGeo(V(FACT.x0, 0, FACT.z0), V(FACT.x0 + 0.2, FACT.h, FACT.z1), 3), M.concrete);
    b.add(boxGeo(V(FACT.x0, 0, FACT.z1 - 0.2), V(FACT.x1, FACT.h, FACT.z1), 3), M.concrete);
    b.add(boxGeo(V(FACT.x0, FACT.h - 0.1, FACT.z0), V(FACT.x1, FACT.h, FACT.z1), 3), M.ceil);
    // conveyor
    b.add(boxGeo(V(24.5, 0.78, 0.2), V(39.5, 0.9, 1.4), 0), M.steel);
    for (let x = 25; x < 39.5; x += 0.6) b.add(boxGeo(V(x, 0.9, 0.24), V(x + 0.28, 0.915, 1.36), 0), M.metal);
    for (const x of [25.5, 30.5, 35.5]) b.add(boxGeo(V(x, 0, 0.3), V(x + 0.12, 0.78, 1.3), 0), M.dark);
    // stamp gantry: a single post behind the belt carries a cantilever beam, so nothing stands
    // between the lens and the press head
    b.add(boxGeo(V(32.15, 0, -0.55), V(32.4, 2.45, -0.3), 0), M.dark);
    b.add(boxGeo(V(32.15, 2.3, -0.55), V(32.4, 2.45, 1.05), 0), M.dark);
    b.add(boxGeo(V(31.95, 2.05, 0.6), V(32.55, 2.3, 0.9), 0), M.steel); // cylinder block
    b.build(R);

    const stamp = new THREE.Group(); stamp.position.set(32.27, 2.3, 0.75); R.add(stamp);
    const shaft = new THREE.Mesh(new THREE.CylinderGeometry(0.045, 0.045, 0.62, 10), M.metal);
    shaft.position.y = -0.31; stamp.add(shaft);
    const collar = new THREE.Mesh(new THREE.CylinderGeometry(0.065, 0.065, 0.06, 10), M.steel);
    collar.position.y = -0.62; stamp.add(collar);
    const head = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.18, 0.36), M.red); head.position.y = -0.68; stamp.add(head);
    const pad = new THREE.Mesh(new THREE.BoxGeometry(0.36, 0.02, 0.38), new THREE.MeshLambertMaterial({ color: "#5e1a16" }));
    pad.position.y = -0.775; stamp.add(pad);
    this.dyn.stamp = stamp;

    // conveyor boxes
    this.dyn.boxes = [];
    const boxMat = new THREE.MeshLambertMaterial({ map: boxTex() });
    for (let i = 0; i < 8; i++) {
      const m = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.4, 0.42), boxMat);
      m.position.set(25 + i * 1.7, 1.1, 0.8); R.add(m);
      this.dyn.boxes.push({ m, x0: 25 + i * 1.7 });
    }

    // factory windows (unlit night panes)
    const winMat = new THREE.MeshBasicMaterial({ map: windowTex() });
    for (let i = 0; i < 3; i++) {
      const w = new THREE.Mesh(new THREE.PlaneGeometry(1.1, 1.6), winMat);
      w.position.set(26.5 + i * 3.4, 3.4, FACT.z0 + 0.25); R.add(w);
    }

    // hanging lamps over the line
    this.dyn.lamps = [];
    for (let i = 0; i < 3; i++) {
      const lx = 27 + i * 4;
      const g = new THREE.Group(); g.position.set(lx, FACT.h - 0.1, 0.8); R.add(g);
      const cord = new THREE.Mesh(new THREE.CylinderGeometry(0.012, 0.012, 0.7, 5), M.dark); cord.position.y = -0.35; g.add(cord);
      const shade = new THREE.Mesh(new THREE.ConeGeometry(0.24, 0.26, 12, 1, true), M.dark); shade.position.y = -0.75; shade.rotation.x = Math.PI; g.add(shade);
      const bulb = new THREE.Mesh(new THREE.SphereGeometry(0.06, 8, 6), new THREE.MeshBasicMaterial({ color: "#ffd9a0" })); bulb.position.y = -0.7; g.add(bulb);
      this.dyn.lamps.push(g);
    }

    // ---- inspection bench (shot 12): an open box of swabs under the lamp ----
    b.add(boxGeo(V(36.65, 0.88, 3.95), V(38.15, 0.95, 5.25), 0), M.steel);
    for (const [x, z] of [[36.75, 4.05], [38.05, 4.05], [36.75, 5.15], [38.05, 5.15]])
      b.add(boxGeo(V(x - 0.04, 0, z - 0.04), V(x + 0.04, 0.88, z + 0.04), 0), M.dark);
    b.build(R);

    const openBox = new THREE.Group(); openBox.position.set(37.4, 0.955, 4.6); R.add(openBox);
    const obMat = new THREE.MeshLambertMaterial({ map: boxTex() });
    const obBody = new THREE.Mesh(new THREE.BoxGeometry(0.46, 0.1, 0.32), obMat); obBody.position.y = 0.05; openBox.add(obBody);
    const flap = (w, d, x, z, rx, rz) => {
      const m = new THREE.Mesh(new THREE.BoxGeometry(w, 0.012, d), new THREE.MeshLambertMaterial({ color: "#cfc7b5" }));
      m.position.set(x, 0.105, z); m.rotation.x = rx; m.rotation.z = rz; openBox.add(m);
    };
    flap(0.46, 0.14, 0, 0.21, 1.45, 0);
    flap(0.46, 0.14, 0, -0.21, -1.45, 0);
    flap(0.14, 0.32, 0.29, 0, 0, -1.45);
    flap(0.14, 0.32, -0.29, 0, 0, 1.45);
    for (let i = 0; i < 9; i++) {
      const s = new THREE.Mesh(new THREE.CylinderGeometry(0.0055, 0.0055, 0.2, 6), new THREE.MeshLambertMaterial({ color: "#f0e9d8" }));
      s.rotation.z = Math.PI / 2; s.rotation.y = 0.02 * i;
      s.position.set(0, 0.112, -0.11 + i * 0.026); openBox.add(s);
    }
    const inspectHelix = makeHelix(0.055, 0.3, 26, "#7fe4ef");
    inspectHelix.position.set(0, 0.31, 0); inspectHelix.visible = false; openBox.add(inspectHelix);
    this.dyn.inspectHelix = inspectHelix;
    this.dyn.openBox = openBox;

    const task = new THREE.Group(); task.position.set(37.4, 2.62, 4.6); R.add(task);
    const tCord = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 0.01, 0.55, 5), M.dark); tCord.position.y = 0.275; task.add(tCord);
    const tShade = new THREE.Mesh(new THREE.ConeGeometry(0.26, 0.24, 14, 1, true), M.dark); tShade.position.y = -0.02; tShade.rotation.x = Math.PI; task.add(tShade);
    const tBulb = new THREE.Mesh(new THREE.SphereGeometry(0.05, 8, 6), new THREE.MeshBasicMaterial({ color: "#ffe0b0" })); tBulb.position.y = -0.03; task.add(tBulb);
    const taskLight = new THREE.PointLight("#ffd8a8", 9, 5, 2); taskLight.position.set(0, -0.1, 0); task.add(taskLight);

    // ---- interrogation cell ----
    b.add(boxGeo(V(CELL.x - 3.5, -0.1, CELL.z - 3.5), V(CELL.x + 3.5, 0, CELL.z + 3.5), 2.4), M.floor);
    b.add(boxGeo(V(CELL.x - 3.5, 0, CELL.z - 3.5), V(CELL.x + 3.5, 3.4, CELL.z - 3.4), 2.6), M.wall);
    b.add(boxGeo(V(CELL.x - 3.5, 0, CELL.z - 3.5), V(CELL.x - 3.4, 3.4, CELL.z + 3.5), 2.6), M.wall);
    b.add(boxGeo(V(CELL.x + 3.4, 0, CELL.z - 3.5), V(CELL.x + 3.5, 3.4, CELL.z + 3.5), 2.6), M.wall);
    b.add(boxGeo(V(CELL.x - 3.5, 3.3, CELL.z - 3.5), V(CELL.x + 3.5, 3.4, CELL.z + 3.5), 2.4), M.ceil);
    b.add(boxGeo(V(CELL.x - 0.75, 0.72, CELL.z - 0.6), V(CELL.x + 0.75, 0.78, CELL.z + 0.9), 0), M.metal);
    for (const [x, z] of [[-0.65, -0.5], [0.65, -0.5], [-0.65, 0.8], [0.65, 0.8]])
      b.add(boxGeo(V(CELL.x + x - 0.03, 0, CELL.z + z - 0.03), V(CELL.x + x + 0.03, 0.72, CELL.z + z + 0.03), 0), M.dark);
    b.add(boxGeo(V(CELL.x - 0.35, 0, CELL.z + 1.7), V(CELL.x + 0.35, 0.45, CELL.z + 2.3), 0), M.wood);
    b.add(boxGeo(V(CELL.x - 0.35, 0.45, CELL.z + 2.24), V(CELL.x + 0.35, 1.15, CELL.z + 2.32), 0), M.wood);
    b.build(R);

    const cellLamp = new THREE.Group(); cellLamp.position.set(CELL.x, 3.3, CELL.z + 0.1); R.add(cellLamp);
    const cc = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 0.01, 0.5, 5), M.dark); cc.position.y = -0.25; cellLamp.add(cc);
    const cs = new THREE.Mesh(new THREE.ConeGeometry(0.2, 0.2, 12, 1, true), M.dark); cs.position.y = -0.55; cs.rotation.x = Math.PI; cellLamp.add(cs);
    const cg = new THREE.Mesh(new THREE.SphereGeometry(0.05, 8, 6), new THREE.MeshBasicMaterial({ color: "#ffe0b0" })); cg.position.y = -0.52; cellLamp.add(cg);
    this.dyn.cellLamp = cellLamp;

    // evidence bag on the cell table
    const bag = new THREE.Mesh(new THREE.PlaneGeometry(0.34, 0.22), new THREE.MeshBasicMaterial({ color: "#d8d4c8", transparent: true, opacity: 0.5, side: THREE.DoubleSide }));
    bag.rotation.x = -Math.PI / 2; bag.position.set(CELL.x + 0.1, 0.785, CELL.z + 0.1); R.add(bag);
    const swab = new THREE.Mesh(new THREE.CylinderGeometry(0.008, 0.008, 0.24, 6), new THREE.MeshBasicMaterial({ color: "#e8e2d2" }));
    swab.rotation.z = Math.PI / 2; swab.position.set(CELL.x + 0.1, 0.79, CELL.z + 0.1); R.add(swab);
    this.dyn.cellSwab = swab;

    // ---- factory exterior ----
    const EXT = { x: 64, z: 0 };
    b.add(boxGeo(V(EXT.x - 11, 0, EXT.z - 7), V(EXT.x + 11, 11, EXT.z + 7), 4), M.concrete);
    b.add(boxGeo(V(EXT.x - 11.2, 10.8, EXT.z - 7.2), V(EXT.x + 11.2, 11.2, EXT.z + 7.2), 0), M.dark);
    b.add(boxGeo(V(EXT.x + 7.5, 11, EXT.z - 1), V(EXT.x + 8.3, 15.5, EXT.z - 0.2), 0), M.dark);
    b.build(R);

    const litMat = new THREE.MeshBasicMaterial({ color: "#ffcf8a" });
    const darkWin = new THREE.MeshBasicMaterial({ color: "#1a1e24" });
    this.dyn.extWindows = [];
    for (let i = 0; i < 5; i++) {
      const w = new THREE.Mesh(new THREE.PlaneGeometry(0.55, 0.85), i === 2 ? litMat.clone() : darkWin);
      w.position.set(EXT.x - 4.2 + i * 2.1, 7.4 + (i % 2) * 1.4, EXT.z - 7.05);
      w.rotation.y = Math.PI;
      R.add(w); this.dyn.extWindows.push(w);
    }
    const sign = new THREE.Mesh(new THREE.PlaneGeometry(5.4, 1.18), new THREE.MeshBasicMaterial({ map: signTex(), color: "#9aa09c" }));
    sign.position.set(EXT.x, 9.95, EXT.z - 7.06); sign.rotation.y = Math.PI; R.add(sign);

    // one street lamp on the left: the only warm thing on the whole street
    const lampPost = new THREE.Group(); lampPost.position.set(60.3, 0, -10.8); R.add(lampPost);
    const lp = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.13, 7.2, 10), M.dark); lp.position.y = 3.6; lampPost.add(lp);
    const la = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.1, 0.1), M.dark); la.position.set(0.8, 7.15, 0); lampPost.add(la);
    const ls = new THREE.Mesh(new THREE.ConeGeometry(0.24, 0.2, 12, 1, true), M.dark); ls.position.set(1.55, 7.0, 0); ls.rotation.x = Math.PI; lampPost.add(ls);
    const lb = new THREE.Mesh(new THREE.SphereGeometry(0.07, 8, 6), new THREE.MeshBasicMaterial({ color: "#ffd9a2" })); lb.position.set(1.55, 6.95, 0); lampPost.add(lb);
    const streetLight = new THREE.PointLight("#ffca8a", 26, 28, 2); streetLight.position.set(1.55, 6.9, 0.2); lampPost.add(streetLight);
    for (let i = 0; i < 4; i++) {
      const w = new THREE.Mesh(new THREE.PlaneGeometry(1.3, 1.9), new THREE.MeshBasicMaterial({ color: "#11151d" }));
      w.position.set(EXT.x - 7.5 + i * 5, 2.2, EXT.z - 7.05); R.add(w);
    }
    // a doorway and a parked van give the facade a ground floor
    const door = new THREE.Mesh(new THREE.PlaneGeometry(2.4, 3.0), new THREE.MeshBasicMaterial({ color: "#0e1218" }));
    door.position.set(EXT.x - 2.6, 1.5, EXT.z - 7.04); door.rotation.y = Math.PI; R.add(door);
    const doorGlow = new THREE.Mesh(new THREE.PlaneGeometry(2.4, 0.12), new THREE.MeshBasicMaterial({ color: "#c9b48c" }));
    doorGlow.position.set(EXT.x - 2.6, 3.02, EXT.z - 7.03); doorGlow.rotation.y = Math.PI; R.add(doorGlow);
    // ground out there
    b.add(new THREE.PlaneGeometry(90, 60).rotateX(-Math.PI / 2), lam("groundD", () => ({ color: "#3a3a34" })), new THREE.Matrix4().makeTranslation(EXT.x, -0.02, EXT.z - 20));
    b.build(R);

    this.actorPool = [new Actor(R)];
    this.fxPool = [new Fx(R)];
  }

  actor(i) { while (this.actors.length <= i) this.actors.push(new Actor(this.root)); return this.actors[i]; }
  fx(i) { while (this.fxs.length <= i) this.fxs.push(new Fx(this.root)); return this.fxs[i]; }

  update(id, f, cam, scene) {
    const t = f / 30, s = SHOTS[id - 1], L = LIGHTS[s.light], K = LOOK[s.light];
    const focus = new THREE.Vector3(...cam.getWorldDirection(new THREE.Vector3()).multiplyScalar(5).add(cam.position));
    const dist = cam.position.distanceTo(focus);

    const az = THREE.MathUtils.degToRad(L.az), el = THREE.MathUtils.degToRad(L.el);
    const fw = cam.getWorldDirection(new THREE.Vector3());
    const hx = fw.x * Math.cos(az) - fw.z * Math.sin(az), hz = fw.z * Math.cos(az) + fw.x * Math.sin(az);
    const sunDir = new THREE.Vector3(hx * Math.cos(el), Math.sin(el), hz * Math.cos(el)).normalize();
    this.hemi.color.set(L.sky); this.hemi.groundColor.set(L.ground); this.hemi.intensity = L.hemiI;
    this.sun.color.set(L.sunCol); this.sun.intensity = L.sunI;
    const Rr = THREE.MathUtils.clamp(dist * 1.15 + 7, 12, 60);
    this.sun.position.copy(focus).addScaledVector(sunDir, 160);
    this.sun.target.position.copy(focus);
    const sc = this.sun.shadow.camera;
    sc.left = -Rr; sc.right = Rr; sc.top = Rr; sc.bottom = -Rr; sc.near = 20; sc.far = 380; sc.updateProjectionMatrix();
    this.sun.shadow.bias = L.bias; this.sun.shadow.normalBias = L.normalBias * (Rr / 12);
    this.sun.castShadow = true;

    TONE.uLitCol.value.set(...L.lit); TONE.uShadeCol.value.set(...L.shade); TONE.uShadeLift.value.set(...L.lift);
    TONE.uLambert.value = L.lambert; TONE.uSideK.value = L.sideK; TONE.uTerm.value = L.term;
    TONE.uBounce.value.set(...K.bounce); TONE.uSat.value = K.sat;
    CHAR.uCharTint.value.set(...L.charTint); CHAR.uCharShade.value = L.charShade; CHAR.uGrad.value = L.charGrad;
    CHAR.uBodyGrad.value = L.bodyGrad; CHAR.uSideTint.value.set(...L.sideTint);

    const su = this.skyMat.uniforms;
    K.sky.c.forEach((h, i) => untone(h, su["c" + i].value));
    const e = K.sky.e.map((d) => THREE.MathUtils.degToRad(d));
    su.e.value.set(e[1], e[2], e[3], e[4]);
    this.sky.position.copy(cam.position);
    untone(L.fog, this.fog.color); this.fog.near = L.fogNear; this.fog.far = L.fogFar;
    scene.fog = this.fog; scene.background = null;

    this.animate(id, f, t);
    const stage = this.stage(id, f, t, cam);

    this.fr.setFromProjectionMatrix(this.m4.multiplyMatrices(cam.projectionMatrix, cam.matrixWorldInverse));
    let ai = 0;
    const used = [];
    for (const p of stage.places) {
      if (!this.fr.intersectsSphere(this.sph.set(this.v.set(p.x, p.y, p.z), (p.r ?? 1.2)))) continue;
      const a = this.actor(ai++);
      const [w, h] = p.size ?? [300, 500];
      a.r = this.pool.req(p.key, w, h, p.k ?? 1, p.draw);
      a.mesh.visible = true;
      a.mesh.position.set(p.x, p.y, p.z);
      a.mesh.rotation.set(p.rx ?? 0, p.yaw ?? 0, p.roll ?? 0);
      const sc2 = p.scale ?? 1;
      a.mesh.scale.set(p.mirror ? -sc2 : sc2, sc2, sc2);
      used.push(a);
    }
    for (let i = ai; i < this.actors.length; i++) this.actors[i].mesh.visible = false;
    let fi = 0;
    const fused = [];
    for (const p of stage.fx) {
      if (!this.fr.intersectsSphere(this.sph.set(this.v.set(p.x, p.y, p.z), Math.max(p.w, p.h)))) continue;
      const e2 = this.fx(fi++);
      e2.r = this.pool.req(p.key, p.cw, p.ch, 1, p.draw);
      e2.use(!!p.soft);
      e2.mesh.visible = true;
      e2.mesh.position.set(p.x, p.y, p.z);
      if (p.flat) e2.mesh.rotation.set(-Math.PI / 2, 0, p.rot ?? 0);
      else { e2.mesh.quaternion.copy(cam.quaternion); e2.mesh.rotateZ(p.rot ?? 0); }
      e2.mesh.scale.set(p.w, p.h, 1);
      fused.push(e2);
    }
    for (let i = fi; i < this.fxs.length; i++) this.fxs[i].mesh.visible = false;
    this.pool.flush();
    for (const a of used) a.bind();
    for (const e2 of fused) e2.bind();
    return focus;
  }

  animate(id        , f        , t        ) {
    const d = this.dyn, s = SHOTS[id - 1];
    // shot 2: the case photos flip onto the board, one after another
    if (id === 2) {
      const u = Math.max(0, Math.min(1, (f - s.a) / 62));
      d.photos.forEach((p     , i        ) => {
        const k = Math.max(0, Math.min(1, u * 1.55 - (i % 6) * 0.055));
        p.g.rotation.x = (1 - k) * 1.45;
      });
    } else {
      d.photos.forEach((p     ) => { p.g.rotation.x = 0; });
    }
    // shot 3: three countries light up on the map, each a beat before its word
    const cue3 = [1, 29, 48];
    d.countries.forEach((m, i) => {
      const k = id === 3 ? Math.max(0, Math.min(1, (f - (s.a + cue3[i])) / 10)) : 0;
      m.material.opacity = 0.85 * k; m.visible = k > 0.001;
    });
    // shot 4: six red dots land on six cases
    d.redDots.forEach((m, i) => {
      const k = id === 4 ? Math.max(0, Math.min(1, (f - (s.a + 2 + i * 7)) / 5)) : 0;
      m.scale.setScalar(Math.max(0.0001, k)); m.visible = k > 0.001;
    });
    // shot 7: keys type the name; the paper fills in character by character
    const typing = id === 7 && f > s.a + 38 && f < s.a + 84;
    for (let r = 0; r < 3; r++) for (let c = 0; c < 10; c++) {
      const k = d["key" + r + "_" + c];
      if (!k) continue;
      const pulse = typing ? Math.max(0, Math.sin(f * 1.9 + r * 2.1 + c * 0.9)) : 0;
      k.position.y = 0.172 - 0.012 * pulse;
    }
    if (d.typePaper) {
      const chars = id < 7 ? 0 : Math.max(0, Math.min(16, Math.floor((f - (SHOTS[6].a + 40)) / 2.45)));
      if (chars !== d.typePaper.chars) { d.typePaper.chars = chars; d.typePaper.paint(chars); }
    }
    // shot 13: the silhouette has nothing behind it; the strings go slack and a pale rectangle remains
    if (d.sil) {
      const k = id === 13 ? Math.max(0, Math.min(1, (f - (s.a + 46)) / 34)) : 0;
      d.sil.material.opacity = 1 - k;
      d.sil.position.y = 2.60 - 0.24 * k;
      d.sil.rotation.z = -0.03 + 0.16 * k;
      d.sil.visible = k < 0.999;
      if (d.blank) {
        d.blank.visible = k > 0.001;
        d.blank.material.opacity = k;
        d.blank.position.y = 2.60 - 0.24 * k;
        d.blank.rotation.z = -0.03 + 0.16 * k;
      }
      d.strings.forEach((m, i) => {
        if (!m.userData.slack) return;
        m.scale.y = 1 - 0.05 * k;
        m.rotation.z = m.userData.rz + (i % 2 ? 0.05 : -0.045) * k;
        m.position.y = m.userData.y - 0.03 * k;
      });
    }
    // factory line
    d.boxes.forEach((b     , i        ) => {
      const off = ((t * 0.55 + i * 0.125) % 1);
      b.m.position.x = 24.8 + ((b.x0 - 25 + off * 1.7 + 8) % 14.4);
      b.m.position.y = 1.1 + 0.004 * Math.sin(t * 8 + i);
    });
    const sp = ((t * 0.74) % 1);
    d.stamp.position.y = 2.3 - (sp < 0.18 ? Math.sin((sp / 0.18) * Math.PI) * 0.22 : 0);
    d.lamps.forEach((g     , i        ) => { g.rotation.z = 0.035 * Math.sin(t * 0.9 + i); });
    d.cellLamp.rotation.z = 0.06 * Math.sin(t * 1.3);
    if (d.helix) { d.helix.rotation.y = t * 1.2; d.helix.position.y = 0.42 + 0.012 * Math.sin(t * 0.8); }
    if (d.inspectHelix) { d.inspectHelix.visible = id === 12; d.inspectHelix.rotation.y = t * 1.6; }
    // shot 10: the employee card tilts up out of the bench light as the lab names the owner
    if (d.idCard) {
      const k = id === 10 ? Math.max(0, Math.min(1, (f - (s.a + 62)) / 30)) : 0;
      const e = k * k * (3 - 2 * k);
      d.idCard.rotation.x = -1.32 + 1.32 * e;
    }
    // shot 14: the last lit window goes out on the final words
    if (id === 14) {
      const last = SHOTS[13].b - 1;
      const u = Math.max(0, Math.min(1, (f - (last - 16)) / 12));
      d.extWindows.forEach((w     , i        ) => { if (i === 2) w.material.color.setRGB(1 - u * 0.97, 0.81 - u * 0.78, 0.54 - u * 0.5); });
    }
  }

  stage(_id        , f        , t        , cam              ) {
    const places        = [], fx        = [];
    // dust in the light, drifting up
    for (let i = 0; i < 26; i++) {
      const seed = i * 13.7;
      const x = -1.6 + 3.2 * (((Math.sin(seed) + 1) / 2));
      const y = 0.4 + 2.6 * (((Math.sin(seed * 3.1) + 1) / 2));
      const z = -9.6 + 1.2 * Math.sin(t * 0.5 + seed);
      fx.push({ key: "dust", cw: 32, ch: 32, draw: (p     ) => { p.g.fillStyle = "rgba(255,238,205,0.9)"; p.g.beginPath(); p.g.arc(16, 16, 3, 0, 7); p.g.fill(); },
        x, y: (y + t * 0.05) % 3.2, z, w: 0.02, h: 0.02, soft: true });
    }
    return { places, fx };
  }
}
