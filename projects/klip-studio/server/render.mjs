// Canonical renderer: turns the project into one FFmpeg filter graph.
// Used for export, accurate preview frames (MCP + UI) and reference comparison.
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { withDefaults, outputSize, projectDuration, colorParams, evalProps, even } from '../shared/core.mjs';
import { FFMPEG, ffmpeg, run } from './media.mjs';

const FONTS_DIR = process.env.KLIP_FONTS || (process.platform === 'win32' ? 'C:/Windows/Fonts' : '/usr/share/fonts');
const f6 = (n) => (Math.round(n * 1e6) / 1e6).toString();
const hex = (c) => (c || '#000000').replace('#', '').padEnd(6, '0').slice(0, 6);

// ---------- expression builders (ffmpeg expr syntax) ----------
const EASE = {
  linear: (x) => x, in: (x) => `(${x})*(${x})`, out: (x) => `(1-(1-(${x}))*(1-(${x})))`, smooth: (x) => `(${x})*(${x})*(3-2*(${x}))`,
};
function kfExpr(keys, fallback, T) {
  if (!keys || !keys.length) return f6(fallback);
  let e = f6(keys[keys.length - 1][1]);
  for (let i = keys.length - 2; i >= 0; i--) {
    const [t0, v0] = keys[i], [t1, v1, ez] = keys[i + 1];
    const x = `clip((${T}-${f6(t0)})/${f6(Math.max(1e-3, t1 - t0))},0,1)`;
    e = `if(lt(${T},${f6(t1)}),${f6(v0)}+(${f6(v1 - v0)})*${EASE[ez || 'smooth'](x)},${e})`;
  }
  return `if(lt(${T},${f6(keys[0][0])}),${f6(keys[0][1])},${e})`;
}
function animTerms(type, P) {
  const q = `(1-${P})`;
  switch (type) {
    case 'fade': return { o: P };
    case 'zoom-in': return { s: `(0.6+0.4*${P})`, o: `min(1,${P}*2)` };
    case 'zoom-out': return { s: `(1+0.5*${q})`, o: `min(1,${P}*2)` };
    case 'slide-left': return { dx: q };
    case 'slide-right': return { dx: `(-${q})` };
    case 'slide-up': return { dy: q };
    case 'slide-down': return { dy: `(-${q})` };
    case 'spin': return { r: `(360*${q})`, s: `(0.3+0.7*${P})` };
    case 'bounce': return { dy: `(-0.45*sin(${P}*PI)*${q})`, o: `min(1,${P}*3)` };
    case 'pop': return { s: `if(lt(${P},0.7),${P}/0.7*1.12,1.12-0.12*(${P}-0.7)/0.3)` };
  }
  return {};
}
// Returns expression strings for x,y,scale,rotation,opacity in clip time T.
function propExprs(c, T) {
  const k = c.keyframes || {};
  const ex = { x: kfExpr(k.x, c.x, T), y: kfExpr(k.y, c.y, T), s: kfExpr(k.scale, c.scale, T), r: kfExpr(k.rotation, c.rotation, T), o: kfExpr(k.opacity, c.opacity, T) };
  const anim = { x: !!k.x, y: !!k.y, s: !!k.scale, r: !!k.rotation, o: !!k.opacity };
  const add = (a, isIn) => {
    if (!a || !(a.dur > 0)) return;
    const P = isIn ? `if(lt(${T},${f6(a.dur)}),${EASE.out(`clip(${T}/${f6(a.dur)},0,1)`)},1)`
      : `if(gt(${T},${f6(c.dur - a.dur)}),${EASE.in(`clip((${f6(c.dur)}-${T})/${f6(a.dur)},0,1)`)},1)`;
    const t = animTerms(a.type, P);
    if (t.dx) { ex.x = `(${ex.x}+${t.dx})`; anim.x = true; }
    if (t.dy) { ex.y = `(${ex.y}+${t.dy})`; anim.y = true; }
    if (t.s) { ex.s = `(${ex.s}*${t.s})`; anim.s = true; }
    if (t.r) { ex.r = `(${ex.r}+${t.r})`; anim.r = true; }
    if (t.o) { ex.o = `(${ex.o}*${t.o})`; anim.o = true; }
  };
  add(c.animIn, true); add(c.animOut, false);
  return { ex, anim };
}

function maxOf(keys, fallback, extra = 1) {
  const vals = keys && keys.length ? keys.map((k) => k[1]) : [fallback];
  return Math.max(...vals.map(Math.abs)) * extra;
}

// ---------- colour / effects chain ----------
function colorChain(c, H, T) {
  const cp = colorParams(c), f = [];
  if (Array.isArray(c.matrix) && c.matrix.length === 12) { // affine RGB colour match
    const m = c.matrix, o = (i) => Math.round(m[i] * 255);
    f.push(`colorchannelmixer=rr=${f6(m[0])}:rg=${f6(m[1])}:rb=${f6(m[2])}:gr=${f6(m[4])}:gg=${f6(m[5])}:gb=${f6(m[6])}:br=${f6(m[8])}:bg=${f6(m[9])}:bb=${f6(m[10])}`);
    if (o(3) || o(7) || o(11)) f.push(`lutrgb=r='clip(val+${o(3)},0,255)':g='clip(val+${o(7)},0,255)':b='clip(val+${o(11)},0,255)'`);
  }
  if (cp.brightness) { const k = Math.max(0, 1 + cp.brightness); f.push(`colorchannelmixer=rr=${f6(k)}:gg=${f6(k)}:bb=${f6(k)}`); }
  if (cp.contrast || cp.saturation || cp.gamma) f.push(`eq=contrast=${f6(1 + cp.contrast)}:saturation=${f6(Math.max(0, 1 + cp.saturation))}:gamma=${f6(Math.max(0.1, 1 + cp.gamma))}`);
  if (cp.temperature) f.push(`colortemperature=temperature=${Math.round(6500 - cp.temperature * 3500)}:mix=1`);
  if (cp.hue) f.push(`hue=h=${f6(cp.hue)}`);
  if (cp.sepia) { const s = cp.sepia, m = (a, b) => f6(a * s + b * (1 - s)); f.push(`colorchannelmixer=rr=${m(0.393, 1)}:rg=${m(0.769, 0)}:rb=${m(0.189, 0)}:gr=${m(0.349, 0)}:gg=${m(0.686, 1)}:gb=${m(0.168, 0)}:br=${m(0.272, 0)}:bg=${m(0.534, 0)}:bb=${m(0.131, 1)}`); }
  if (cp.invert > 0.5) f.push('negate');
  if (cp.sharpen) f.push(`unsharp=5:5:${f6(Math.min(5, cp.sharpen * 2))}`);
  if (cp.blur) f.push(`gblur=sigma=${f6(cp.blur * H * 0.02)}`);
  if (cp.vignette > 0) f.push(`vignette=angle=${f6(Math.min(1.5, cp.vignette * 1.2))}`);
  if (cp.grain) f.push(`noise=alls=${Math.round(Math.min(60, cp.grain * 40))}:allf=t`);
  for (const e of c.effects || []) {
    const k = e.intensity ?? 0.5;
    switch (e.type) {
      case 'blur': f.push(`gblur=sigma=${f6(k * H * 0.02)}`); break;
      case 'glitch': f.push(`rgbashift=rh=${Math.round(k * 16)}:bh=${-Math.round(k * 16)}:gv=${Math.round(k * 4)}`, `noise=alls=${Math.round(k * 25)}:allf=t`); break;
      case 'rgbsplit': f.push(`rgbashift=rh=${Math.round(k * 12)}:bh=${-Math.round(k * 12)}`); break;
      case 'grain': f.push(`noise=alls=${Math.round(k * 50)}:allf=t`); break;
      case 'vignette': f.push(`vignette=angle=${f6(k * 1.4)}`); break;
      case 'bw': f.push('hue=s=0'); break;
      case 'invert': f.push('negate'); break;
      case 'edge': f.push('edgedetect=mode=colormix:high=0.2'); break;
      case 'posterize': f.push(`lutrgb=r='floor(val/${Math.round(32 + k * 64)})*${Math.round(32 + k * 64)}':g='floor(val/${Math.round(32 + k * 64)})*${Math.round(32 + k * 64)}':b='floor(val/${Math.round(32 + k * 64)})*${Math.round(32 + k * 64)}'`); break;
      case 'flash': f.push(`eq=brightness='${f6(k * 0.6)}*pow(max(0,sin(${T}*${f6(e.speed || 6)})),8)':eval=frame`); break;
      case 'pulse': f.push(`eq=brightness='${f6(k * 0.15)}*sin(${T}*${f6(e.speed || 4)})':contrast='1+${f6(k * 0.2)}*sin(${T}*${f6(e.speed || 4)})':eval=frame`); break;
    }
  }
  return f;
}

// ---------- ASS text ----------
const assColor = (c) => { const h = hex(c); return `&H${h.slice(4, 6)}${h.slice(2, 4)}${h.slice(0, 2)}&`; };
const assAlpha = (o) => `&H${Math.round((1 - Math.max(0, Math.min(1, o))) * 255).toString(16).padStart(2, '0').toUpperCase()}&`;
const assTime = (t) => { t = Math.max(0, t); const h = Math.floor(t / 3600), m = Math.floor((t % 3600) / 60), s = (t % 60); return `${h}:${String(m).padStart(2, '0')}:${s.toFixed(2).padStart(5, '0')}`; };
const assEsc = (s) => String(s).replace(/\\/g, '\u29F5').replace(/\{/g, '(').replace(/\}/g, ')').replace(/\r?\n/g, '\\N');

function textBody(c, evStart) { // evStart: clip-relative start of this event
  const ai = c.textAnimIn || c.animIn, ms = (t) => Math.round((t - evStart) * 1000);
  const text = String(c.text ?? '');
  if (ai && ai.type === 'typewriter') {
    const chars = [...text], d = ai.dur || Math.min(1.5, c.dur * 0.6);
    return chars.map((ch, i) => {
      const t = (i / Math.max(1, chars.length)) * d;
      const e = ch === '\n' ? '\\N' : assEsc(ch);
      return t <= evStart ? e : `{\\alpha&HFF&\\t(${ms(t)},${ms(t) + 1},\\alpha&H00&)}${e}`;
    }).join('');
  }
  if (ai && ai.type === 'karaoke') {
    let words = c.words;
    if (!words || !words.length) {
      const ws = text.split(/(\s+)/).filter((w) => w.trim()); const total = ws.reduce((a, w) => a + w.length, 0) || 1; let t = 0;
      words = ws.map((w) => { const d = (w.length / total) * c.dur; const r = [t, t + d, w]; t += d; return r; });
    }
    const hl = assColor(c.highlight), base = assColor(c.color);
    return words.map(([s, e, w]) => {
      let tag = '';
      if (e <= evStart) tag = `{\\1c${base}}`;
      else if (s <= evStart) tag = `{\\1c${hl}\\t(${ms(e)},${ms(e) + 1},\\1c${base})}`;
      else tag = `{\\1c${base}\\t(${ms(s)},${ms(s) + 1},\\1c${hl})\\t(${ms(e)},${ms(e) + 1},\\1c${base})}`;
      return tag + assEsc(w);
    }).join(' ');
  }
  return assEsc(text);
}

function textEvents(c, W, H, offset, layer) { // offset = render range start (timeline)
  const times = new Set([0, c.dur]);
  const ai = c.textAnimIn || c.animIn, ao = c.textAnimOut || c.animOut;
  const step = 1 / 15;
  const addRange = (a, b) => { for (let t = a; t < b; t += step) times.add(Math.min(b, t)); times.add(b); };
  if (ai && ai.dur > 0 && !['typewriter', 'karaoke'].includes(ai.type)) addRange(0, Math.min(ai.dur, c.dur));
  if (ao && ao.dur > 0 && !['typewriter', 'karaoke'].includes(ao.type)) addRange(Math.max(0, c.dur - ao.dur), c.dur);
  if (c.fadeIn) addRange(0, c.fadeIn);
  if (c.fadeOut) addRange(c.dur - c.fadeOut, c.dur);
  for (const keys of Object.values(c.keyframes || {})) if (keys.length > 1) addRange(keys[0][0], keys[keys.length - 1][0]);
  const ts = [...times].filter((t) => t >= 0 && t <= c.dur).sort((a, b) => a - b);
  const fs = c.size * H, box = !!c.bg;
  const out = [];
  for (let i = 0; i < ts.length - 1; i++) {
    let t0 = ts[i]; const t1 = ts[i + 1];
    if (t1 - t0 < 0.005) continue;
    let absS = c.start + t0 - offset; const absE = c.start + t1 - offset;
    if (absE <= 0) continue;
    if (absS < 0) { t0 -= absS; absS = 0; } // render starts mid-event: re-base all relative times
    const a = evalProps(c, t0 + 1e-4), b = evalProps(c, Math.max(t0, t1 - 1e-4));
    const px = (p) => [Math.round(W / 2 + p.x * W), Math.round(H / 2 + p.y * H)];
    const [x0, y0] = px(a), [x1, y1] = px(b);
    const dms = Math.round((t1 - t0) * 1000);
    let tag = `{\\an5\\fn${c.font}\\fs${Math.round(fs)}\\b${c.bold ? 1 : 0}\\i${c.italic ? 1 : 0}\\u${c.underline ? 1 : 0}`;
    tag += `\\fsp${f6(c.letterSpacing * fs)}\\1c${assColor(c.color)}`;
    tag += box ? `\\3c${assColor(c.bg)}\\bord${f6(fs * 0.22)}\\shad0` : `\\3c${assColor(c.strokeColor)}\\bord${f6(c.strokeW * fs)}\\4c${assColor(c.shadowColor)}\\shad${f6(c.shadow * fs)}`;
    tag += (x0 !== x1 || y0 !== y1) ? `\\move(${x0},${y0},${x1},${y1})` : `\\pos(${x0},${y0})`;
    const al = (p) => `\\1a${assAlpha(p.opacity)}\\3a${assAlpha(box ? p.opacity * c.bgOpacity : p.opacity)}\\4a${assAlpha(p.opacity * 0.6)}`;
    tag += `\\fscx${f6(a.scale * 100)}\\fscy${f6(a.scale * 100)}\\frz${f6(-a.rotation)}${al(a)}`;
    if (Math.abs(b.scale - a.scale) > 1e-4 || Math.abs(b.rotation - a.rotation) > 1e-3 || Math.abs(b.opacity - a.opacity) > 1e-3)
      tag += `\\t(0,${dms},\\fscx${f6(b.scale * 100)}\\fscy${f6(b.scale * 100)}\\frz${f6(-b.rotation)}${al(b)})`;
    tag += '}';
    const margin = Math.round(W * (1 - c.wrap) / 2);
    out.push(`Dialogue: ${layer},${assTime(absS)},${assTime(absE)},${box ? 'B' : 'O'},,${margin},${margin},0,,${tag}${textBody(c, t0)}`);
  }
  return out;
}

function assFile(clips, W, H, offset) {
  const head = `[Script Info]\nScriptType: v4.00+\nPlayResX: ${W}\nPlayResY: ${H}\nScaledBorderAndShadow: yes\nWrapStyle: 0\nYCbCr Matrix: None\n\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\nStyle: O,Arial,48,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,1,0,0,0,100,100,0,0,1,2,0,5,0,0,0,1\nStyle: B,Arial,48,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,1,0,0,0,100,100,0,0,3,8,0,5,0,0,0,1\n\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n`;
  return head + clips.flatMap(({ c, layer }) => textEvents(c, W, H, offset, layer)).join('\n') + '\n';
}

// ---------- main graph builder ----------
/**
 * opts: { w, h, fps, from, to, audio, video, workDir }
 * returns { inputs: string[][], graph: string, hasV, hasA, dur }
 */
export function buildGraph(p, opts) {
  const W = opts.w, H = opts.h, FPS = opts.fps, total = opts.to ?? Math.max(projectDuration(p), 0.1);
  let from = opts.from || 0, to = Math.min(total, opts.to ?? total);
  if (to - from < 1 / FPS) to = from + 1 / FPS;
  const tracksById = Object.fromEntries(p.tracks.map((t) => [t.id, t]));
  const clips = Object.values(p.clips).map((c) => withDefaults(c, tracksById[c.trackId]));
  const byTrack = {};
  for (const c of clips) (byTrack[c.trackId] ||= []).push(c);
  for (const l of Object.values(byTrack)) l.sort((a, b) => a.start - b.start);

  // transition zones; widen the range so a cut never starts inside a transition
  const zones = [];
  for (const t of p.tracks) {
    const l = byTrack[t.id] || [];
    for (let i = 1; i < l.length; i++) {
      const c = l[i], prev = l[i - 1];
      if (c.transition && c.transition.type && Math.abs(prev.start + prev.dur - c.start) < 0.01) {
        const d = Math.min(c.transition.dur || 0.5, prev.dur, c.dur);
        c._tin = d; prev._tout = d; zones.push([c.start - d / 2, c.start + d / 2]);
      }
    }
  }
  const realFrom = from;
  for (const [a, b] of zones) { if (from > a && from < b) from = a; if (to > a && to < b) to = Math.min(total, b); }
  const L = to - from;
  const inputs = [], g = [];
  let n = 0; const lab = (p0) => `${p0}${n++}`;
  const addInput = (args) => { inputs.push(args); return inputs.length - 1; };
  const T = (A) => `(t+${f6(A)})`;
  const workDir = opts.workDir;

  const media = p.media;
  let base = lab('base');
  g.push(`color=c=0x${hex(p.settings.bg)}:s=${W}x${H}:r=${FPS}:d=${f6(L)},format=yuv420p[${base}]`);
  let hasV = false;

  const textGroup = [];
  let assN = 0;
  const flushText = () => {
    if (!textGroup.length) return;
    const name = `t${assN++}.ass`;
    fs.writeFileSync(path.join(workDir, name), assFile(textGroup.splice(0), W, H, from));
    const o = lab('b');
    g.push(`[${base}]ass=filename=${name}[${o}]`);
    base = o;
  };

  let layer = 0;
  for (const t of opts.video === false ? [] : p.tracks) {
    if (t.type === 'audio' || t.hidden) continue;
    const list = (byTrack[t.id] || []);
    if (t.type === 'text') {
      for (const c of list) if (c.start < to && c.start + c.dur > from && String(c.text ?? '').trim()) textGroup.push({ c, layer });
      layer++;
      continue;
    }
    flushText();
    // build segments for this visual track
    const segs = [];
    let cursor = from;
    for (const c of list) {
      const s0 = c.start - (c._tin ? c._tin / 2 : 0), s1 = c.start + c.dur + (c._tout ? c._tout / 2 : 0);
      if (s1 <= from || s0 >= to) continue;
      const a0 = Math.max(s0, from), a1 = Math.min(s1, to);
      const xf = c._tin && s0 >= from - 1e-6 && segs.length && segs[segs.length - 1].clip;
      if (!xf && a0 > cursor + 1e-4) segs.push({ gap: a0 - cursor });
      segs.push({ clip: c, a: a0 - c.start, b: a1 - c.start, xfade: xf ? { type: c.transition.type, d: c._tin } : null });
      cursor = a1;
    }
    if (!segs.some((s) => s.clip)) continue;
    if (cursor < to - 1e-4) segs.push({ gap: to - cursor });
    let acc = null, accLen = 0;
    for (const s of segs) {
      let label, len;
      if (s.gap) { label = lab('g'); len = s.gap; g.push(`color=c=black@0:s=${W}x${H}:r=${FPS}:d=${f6(len)},format=rgba,settb=1/${FPS}[${label}]`); }
      else { len = s.b - s.a; label = clipStream(s.clip, s.a, s.b); }
      if (!acc) { acc = label; accLen = len; continue; }
      const o = lab('s');
      if (s.xfade) {
        g.push(`[${acc}][${label}]xfade=transition=${s.xfade.type}:duration=${f6(s.xfade.d)}:offset=${f6(Math.max(0, accLen - s.xfade.d))},format=rgba,settb=1/${FPS}[${o}]`);
        accLen += len - s.xfade.d;
      } else { g.push(`[${acc}][${label}]concat=n=2:v=1:a=0,settb=1/${FPS}[${o}]`); accLen += len; }
      acc = o;
    }
    const o = lab('b');
    g.push(`[${base}][${acc}]overlay=format=auto:eof_action=pass:shortest=0[${o}]`);
    base = o; hasV = true; layer++;
  }
  flushText();
  const off = realFrom - from;
  g.push(opts.video === false ? `[${base}]nullsink` : `[${base}]${off > 1e-4 ? `trim=start=${f6(off)},setpts=PTS-STARTPTS,` : ''}format=yuv420p[vout]`);

  // ----- one visual clip → canvas-size RGBA stream of length (b-a) -----
  function clipStream(c, a, b) {
    const len = b - a, m = media[c.mediaId];
    const chain = [];
    let src;
    const sp = c.speed || 1;
    if (c.kind === 'color') {
      src = lab('c'); g.push(`color=c=0x${hex(c.color)}:s=${W}x${H}:r=${FPS}:d=${f6(len)},format=rgba[${src}]`);
      return place(c, src, a, len, { w: W, h: H }, []);
    }
    if (!m) throw new Error(`media untuk klip ${c.id} hilang`);
    if (c.kind === 'image' || m.type === 'image') {
      const k = addInput(['-loop', '1', '-framerate', String(FPS), '-t', f6(len + 0.1), '-i', m.path]);
      src = `${k}:v`; chain.push(`fps=${FPS}`, `trim=duration=${f6(len)}`, 'setpts=PTS-STARTPTS');
    } else if (c.kind === 'freeze') {
      const k = addInput([...(m.alpha ? ['-c:v', 'libvpx-vp9'] : []), '-ss', f6(Math.max(0, Math.min(c.in, m.dur - 0.05))), '-i', m.path]);
      src = `${k}:v`; chain.push('trim=end_frame=1', 'setpts=PTS-STARTPTS', `tpad=stop_mode=clone:stop_duration=${f6(len + 0.1)}`, `fps=${FPS}`, `trim=duration=${f6(len)}`, 'setpts=PTS-STARTPTS');
    } else {
      let s0, s1;
      if (c.reverse) { s0 = c.in + (c.dur - b) * sp; s1 = c.in + (c.dur - a) * sp; } else { s0 = c.in + a * sp; s1 = c.in + b * sp; }
      const pre = c.reverse ? Math.max(0, s1 - m.dur) / sp : Math.max(0, -s0) / sp;
      const ss = Math.max(0, s0), tt = Math.max(0.05, Math.min(m.dur, s1) - ss);
      const loop = c.loop || m.gif;
      const k = addInput([...(m.alpha ? ['-c:v', 'libvpx-vp9'] : []), ...(loop ? ['-stream_loop', '-1'] : []), '-ss', f6(loop ? 0 : ss), '-t', f6(loop ? len * sp + 0.1 : tt + 0.05), '-i', m.path]);
      src = `${k}:v`;
      chain.push('setpts=PTS-STARTPTS');
      if (c.reverse) chain.push('reverse');
      if (sp !== 1) chain.push(`setpts=PTS/${f6(sp)}`);
      chain.push(`fps=${FPS}`);
      if (pre > 1e-3) chain.push(`tpad=start_duration=${f6(pre)}:start_mode=clone`);
      chain.push(`tpad=stop_duration=${f6(len + 0.1)}:stop_mode=clone`, `trim=duration=${f6(len)}`, 'setpts=PTS-STARTPTS');
    }
    const { l, t, r, b: cb } = c.crop;
    let sw = m.w, sh = m.h;
    if (l || t || r || cb) { chain.push(`crop=w=iw*${f6(1 - l - r)}:h=ih*${f6(1 - t - cb)}:x=iw*${f6(l)}:y=ih*${f6(t)}`); sw *= 1 - l - r; sh *= 1 - t - cb; }
    chain.push(...colorChain(c, H, T(a)));
    const s = lab('v'); g.push(`[${src}]${chain.join(',')}[${s}]`);
    return place(c, s, a, len, { w: sw, h: sh });
  }

  // fit, chroma, mask, flip, scale/rotate/opacity animation, then overlay on a transparent canvas
  function place(c, s, a, len, dims) {
    const Tt = T(a);
    let fw, fh;
    if (c.fit === 'fill') { fw = W; fh = H; } else {
      const k = c.fit === 'cover' ? Math.max(W / dims.w, H / dims.h) : Math.min(W / dims.w, H / dims.h);
      fw = dims.w * k; fh = dims.h * k;
    }
    const { ex, anim } = propExprs(c, Tt);
    let canvas = lab('k');
    if (c.bgBlur > 0) {
      const s2 = lab('v'), s3 = lab('v');
      g.push(`[${s}]split[${s2}][${s3}]`); s = s2;
      g.push(`[${s3}]scale=${even(W * 1.0)}:${even(H)}:force_original_aspect_ratio=increase,crop=${W}:${H},gblur=sigma=${f6(c.bgBlur * 40 * H / 1080)},format=rgba[${canvas}]`);
    } else g.push(`color=c=black@0:s=${W}x${H}:r=${FPS}:d=${f6(len)},format=rgba[${canvas}]`);
    const ch = [];
    if (c.chroma) ch.push(`chromakey=color=0x${hex(c.chroma.color || '#00ff00')}:similarity=${f6(c.chroma.similarity ?? 0.3)}:blend=${f6(c.chroma.blend ?? 0.1)}`);
    ch.push('format=rgba');
    if (anim.s) {
      ch.push(`scale=w='max(2,${f6(fw)}*(${ex.s}))':h='max(2,${f6(fh)}*(${ex.s}))':eval=frame`);
    } else ch.push(`scale=${even(Math.max(2, fw * c.scale))}:${even(Math.max(2, fh * c.scale))}`);
    if (c.mask) {
      const mk = c.mask, cx = mk.x ?? 0.5, cy = mk.y ?? 0.5, rw = (mk.w ?? 0.6) / 2, rh = (mk.h ?? 0.6) / 2, fe = Math.max(0.001, mk.feather ?? 0.05);
      let d;
      if (mk.shape === 'rect') d = `max(abs(X/W-${f6(cx)})/${f6(rw)},abs(Y/H-${f6(cy)})/${f6(rh)})`;
      else if (mk.shape === 'linear') { const an = ((mk.angle || 0) * Math.PI) / 180; d = `(((X/W-${f6(cx)})*${f6(Math.sin(an))}+(Y/H-${f6(cy)})*${f6(Math.cos(an))})/${f6(fe)}+1)`; }
      else d = `hypot((X/W-${f6(cx)})/${f6(rw)},(Y/H-${f6(cy)})/${f6(rh)})`;
      let m = mk.shape === 'linear' ? `clip(1-(${d}-1),0,1)` : `clip((1-${d})/${f6(fe)},0,1)`;
      if (mk.invert) m = `(1-${m})`;
      ch.push(`geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='alpha(X,Y)*${m}'`);
    }
    if (c.flipH) ch.push('hflip');
    if (c.flipV) ch.push('vflip');
    if (anim.s) {
      const mx = maxOf(c.keyframes?.scale, c.scale, (c.animIn?.type === 'zoom-out' || c.animOut?.type === 'zoom-out') ? 1.5 : 1.15);
      ch.push(`pad=w=${even(fw * mx + 4)}:h=${even(fh * mx + 4)}:x='(ow-iw)/2':y='(oh-ih)/2':color=black@0:eval=frame`);
    }
    if (anim.r || c.rotation) ch.push(`rotate=a='(${ex.r})*PI/180':ow='hypot(iw,ih)':oh=ow:c=none`);
    if (anim.o) ch.push(`geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='alpha(X,Y)*clip(${ex.o.replace(/\bt\b/g, 'T')},0,1)'`);
    else if (c.opacity < 1) ch.push(`colorchannelmixer=aa=${f6(c.opacity)}`);
    if (c.fadeIn > 0 && a < c.fadeIn) ch.push(`fade=t=in:st=${f6(-a)}:d=${f6(c.fadeIn)}:alpha=1`);
    if (c.fadeOut > 0) ch.push(`fade=t=out:st=${f6(c.dur - c.fadeOut - a)}:d=${f6(c.fadeOut)}:alpha=1`);
    const s2 = lab('v'); g.push(`[${s}]${ch.join(',')}[${s2}]`);
    const o = lab('p');
    g.push(`[${canvas}][${s2}]overlay=x='(W-w)/2+(${ex.x})*W':y='(H-h)/2+(${ex.y})*H':eval=${anim.x || anim.y ? 'frame' : 'init'}:format=auto,format=rgba,setsar=1,settb=1/${FPS}[${o}]`);
    return o;
  }

  // ----- audio -----
  let hasA = false;
  if (opts.audio !== false) {
    const parts = [];
    for (const c of clips) {
      const t = tracksById[c.trackId], m = media[c.mediaId];
      if (!m || !m.audio || t.muted || c.muted || !['video', 'audio'].includes(c.kind) || t.hidden && t.type !== 'audio') continue;
      const rs = Math.max(from, c.start), re = Math.min(to, c.start + c.dur);
      if (re - rs < 0.01) continue;
      const a = rs - c.start, b = re - c.start, sp = c.speed || 1;
      const s0 = c.reverse ? c.in + (c.dur - b) * sp : c.in + a * sp;
      const k = addInput([...(c.loop ? ['-stream_loop', '-1'] : []), '-ss', f6(Math.max(0, s0)), '-t', f6((b - a) * sp + 0.02), '-vn', '-i', m.path]);
      const ch = ['asetpts=PTS-STARTPTS', 'aformat=sample_rates=48000:channel_layouts=stereo'];
      if (c.reverse) ch.push('areverse');
      let tempo = sp; while (tempo > 2) { ch.push('atempo=2'); tempo /= 2; } while (tempo < 0.5) { ch.push('atempo=0.5'); tempo /= 0.5; }
      if (Math.abs(tempo - 1) > 1e-4) ch.push(`atempo=${f6(tempo)}`);
      const fx = c.audioFx || {};
      const pitch = (fx.pitch || 0) + ({ chipmunk: 6, deep: -5 }[fx.voice] || 0);
      if (pitch) { const f = Math.pow(2, pitch / 12); ch.push(`asetrate=${Math.round(48000 * f)}`, 'aresample=48000', `atempo=${f6(1 / f)}`); }
      if (fx.voice === 'robot') ch.push("afftfilt=real='hypot(re,im)*sin(0)':imag='hypot(re,im)*cos(0)':win_size=512:overlap=0.75");
      if (fx.voice === 'echo') ch.push('aecho=0.8:0.85:250:0.4');
      if (fx.voice === 'reverb') ch.push('aecho=0.8:0.88:40|60|90:0.35|0.25|0.15');
      if (fx.voice === 'telephone') ch.push('highpass=f=400', 'lowpass=f=3200');
      if (fx.voice === 'megaphone') ch.push('highpass=f=600', 'lowpass=f=3000', 'acrusher=bits=8:mix=0.3');
      if (fx.denoise) ch.push('afftdn=nf=-25');
      if (fx.normalize) ch.push('loudnorm=I=-16:TP=-1.5:LRA=11');
      const vol = (t.volume ?? 1);
      if (c.keyframes?.volume) ch.push(`volume='${vol}*(${kfExpr(c.keyframes.volume, c.volume, T(a))})':eval=frame`);
      else if (c.volume * vol !== 1) ch.push(`volume=${f6(c.volume * vol)}`);
      if (c.fadeIn > 0 && a < c.fadeIn) ch.push(`afade=t=in:st=${f6(-a)}:d=${f6(c.fadeIn)}`);
      if (c.fadeOut > 0 && b > c.dur - c.fadeOut) ch.push(`afade=t=out:st=${f6(c.dur - c.fadeOut - a)}:d=${f6(c.fadeOut)}`);
      const delay = Math.round((rs - from) * 1000);
      if (delay > 0) ch.push(`adelay=${delay}:all=1`);
      const o = lab('a'); g.push(`[${k}:a]${ch.join(',')}[${o}]`); parts.push(o);
    }
    if (parts.length) {
      const mixed = parts.length > 1 ? `${parts.map((x) => `[${x}]`).join('')}amix=inputs=${parts.length}:normalize=0:dropout_transition=0,` : `[${parts[0]}]`;
      g.push(`${mixed}apad=whole_dur=${f6(L)},atrim=${f6(off)}:${f6(L)},asetpts=PTS-STARTPTS[aout]`);
      hasA = true;
    } else {
      g.push(`anullsrc=r=48000:cl=stereo,atrim=0:${f6(L - off)}[aout]`);
    }
  }
  return { inputs, graph: g.join(';\n'), hasV, hasA, dur: L - off };
}

function workdir() { const d = fs.mkdtempSync(path.join(os.tmpdir(), 'klip-')); return d; }
function cleanup(d) { if (process.env.KLIP_KEEP) return console.error("workdir", d); try { fs.rmSync(d, { recursive: true, force: true }); } catch {} }

function runGraph(built, workDir, outArgs, { duration, onProgress, signal } = {}) {
  fs.writeFileSync(path.join(workDir, 'graph.txt'), built.graph);
  const args = [];
  for (const i of built.inputs) args.push(...i);
  args.push('-filter_complex_script', 'graph.txt', ...outArgs);
  return new Promise((resolve, reject) => {
    ffmpegIn(workDir, args, { duration, onProgress, signal }).then(resolve, reject);
  });
}
async function ffmpegIn(cwd, args, o) {
  const prev = process.cwd();
  // ffmpeg resolves relative graph/ass names from its cwd; spawn with cwd option
  const { spawn } = await import('node:child_process');
  return new Promise((resolve, reject) => {
    const ps = spawn(FFMPEG, ['-hide_banner', '-nostdin', '-y', '-progress', 'pipe:1', '-nostats', ...args], { cwd, windowsHide: true });
    let err = '';
    ps.stderr.on('data', (d) => { err += d; if (err.length > 100000) err = err.slice(-50000); });
    ps.stdout.on('data', (d) => {
      const m = /out_time_us=(\d+)/.exec(d.toString());
      if (m && o.onProgress && o.duration) o.onProgress(Math.min(1, Number(m[1]) / 1e6 / o.duration));
    });
    if (o.signal) o.signal.addEventListener('abort', () => ps.kill('SIGKILL'), { once: true });
    ps.on('error', reject);
    ps.on('close', (code) => code === 0 ? resolve() : reject(new Error('render gagal: ' + err.split('\n').filter((l) => l && !/^\s/.test(l)).slice(-5).join(' | '))));
  });
}

// Render one frame (PNG/JPG) at timeline time t, width w (height from canvas aspect).
export async function renderFrame(p, t, { width = 640, out, format = 'jpg' } = {}) {
  const s = p.settings, h = even(width * s.h / s.w);
  const wd = workdir();
  try {
    const fps = s.fps;
    const built = buildGraph(p, { w: even(width), h, fps, from: t, to: t + 1 / fps, audio: false, workDir: wd });
    out ||= path.join(wd, 'f.' + format);
    await runGraph(built, wd, ['-map', '[vout]', '-frames:v', '1', '-update', '1', ...(format === 'jpg' ? ['-q:v', '3'] : []), out]);
    return fs.readFileSync(out);
  } finally { cleanup(wd); }
}

export const FORMATS = {
  mp4: { ext: 'mp4', label: 'MP4 (H.264)' }, hevc: { ext: 'mp4', label: 'MP4 (H.265/HEVC)' }, webm: { ext: 'webm', label: 'WebM (VP9)' },
  mov: { ext: 'mov', label: 'MOV (ProRes)' }, gif: { ext: 'gif', label: 'GIF' }, mp3: { ext: 'mp3', label: 'MP3 (audio)' },
  wav: { ext: 'wav', label: 'WAV (audio)' }, m4a: { ext: 'm4a', label: 'M4A/AAC (audio)' },
};
const QUALITY = { low: 28, medium: 23, high: 19, max: 15 };

/** opts: { res, fps, format, quality, bitrate (Mbps), out, from, to, encoder: 'cpu'|'qsv'|'nvenc'|'amf' } */
export async function exportVideo(p, opts, { onProgress, signal } = {}) {
  const s = p.settings;
  const { w, h } = outputSize(s, opts.res || 'original');
  const fps = Number(opts.fps || s.fps);
  const fmt = opts.format || 'mp4';
  const from = opts.from || 0, to = opts.to ?? projectDuration(p);
  if (to - from <= 0) throw new Error('timeline kosong');
  const audioOnly = ['mp3', 'wav', 'm4a'].includes(fmt);
  const wd = workdir();
  try {
    const built = buildGraph(p, { w, h, fps, from, to, audio: fmt !== 'gif', workDir: wd });
    const crf = QUALITY[opts.quality || 'high'] ?? 19;
    let out = [];
    if (fmt === 'gif') {
      built.graph += `;\n[vout]fps=${Math.min(fps, 20)},scale=${Math.min(w, 720)}:-2:flags=lanczos,split[ga][gb];[ga]palettegen=stats_mode=diff[gp];[gb][gp]paletteuse=dither=bayer:bayer_scale=4[gout]`;
      out = ['-map', '[gout]', '-loop', '0'];
    } else if (audioOnly) {
      out = ['-map', '[aout]', ...(fmt === 'mp3' ? ['-c:a', 'libmp3lame', '-q:a', '2'] : fmt === 'wav' ? ['-c:a', 'pcm_s16le'] : ['-c:a', 'aac', '-b:a', '256k'])];
    } else {
      out = ['-map', '[vout]', '-map', '[aout]', '-r', String(fps)];
      const br = opts.bitrate ? ['-b:v', `${opts.bitrate}M`, '-maxrate', `${opts.bitrate * 1.5}M`, '-bufsize', `${opts.bitrate * 2}M`] : null;
      if (fmt === 'mp4') {
        const enc = opts.encoder && opts.encoder !== 'cpu' ? `h264_${opts.encoder}` : 'libx264';
        const preset = opts.preset && opts.preset !== 'auto' ? opts.preset : (w * h > 2.5e6 ? 'veryfast' : w * h > 1.5e6 ? 'faster' : 'medium');
        out.push('-c:v', enc, ...(enc === 'libx264' ? ['-preset', preset, ...(br || ['-crf', String(crf)])] : (br || ['-q:v', String(crf), '-global_quality', String(crf)])), '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart');
      } else if (fmt === 'hevc') out.push('-c:v', 'libx265', '-preset', 'medium', ...(br || ['-crf', String(crf + 4)]), '-tag:v', 'hvc1', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart');
      else if (fmt === 'webm') out.push('-c:v', 'libvpx-vp9', '-row-mt', '1', '-deadline', 'good', '-cpu-used', '4', ...(br || ['-crf', String(crf + 9), '-b:v', '0']), '-c:a', 'libopus', '-b:a', '160k');
      else if (fmt === 'mov') out.push('-c:v', 'prores_ks', '-profile:v', '3', '-pix_fmt', 'yuv422p10le', '-c:a', 'pcm_s16le');
    }
    const ext = FORMATS[fmt]?.ext || 'mp4';
    const target = opts.out || path.join(path.resolve(import.meta.dirname, '..', 'data', 'exports'), `${(s.name || 'video').replace(/[^\w\- ]+/g, '_')}_${opts.res || 'asli'}_${Date.now().toString(36)}.${ext}`);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    await runGraph(built, wd, [...out, target], { duration: built.dur, onProgress, signal });
    return { path: target, w, h, fps, dur: built.dur };
  } finally { cleanup(wd); }
}

// Timeline audio mix → 16 kHz mono float32 file (for Whisper / analysis).
export async function renderAudioPcm(p, { from = 0, to, out, rate = 16000 } = {}) {
  const wd = workdir();
  try {
    const built = buildGraph(p, { w: 16, h: 16, fps: 10, from, to: to ?? projectDuration(p), video: false, workDir: wd });
    await runGraph(built, wd, ['-map', '[aout]', '-ac', '1', '-ar', String(rate), '-f', 'f32le', out]);
    return out;
  } finally { cleanup(wd); }
}

// Render a low-res copy (used for reference comparison).
export async function renderPreviewFile(p, { width = 320, fps = 10, out }) {
  const s = p.settings;
  return exportVideo(p, { res: Math.min(s.w, s.h) > 0 ? even(width * Math.min(s.w, s.h) / s.w) : 180, fps, format: 'mp4', quality: 'high', out, preset: 'veryfast' });
}
export { run, FFMPEG };
