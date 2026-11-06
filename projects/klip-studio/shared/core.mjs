// Shared by the server (Node) and the browser. Pure functions only.
// Units: seconds. Position x/y = offset of the clip centre from the canvas centre,
// as a fraction of canvas width/height (y positive = down). scale 1 = fitted size.

export const RESOLUTIONS = ['original', 2160, 1440, 1080, 720, 480, 360];
export const RES_LABEL = { original: 'Asli', 2160: '4K', 1440: '2K', 1080: '1080p', 720: '720p', 480: '480p', 360: '360p' };
export const FPS_LIST = [24, 25, 30, 50, 60];
export const ASPECTS = { '16:9': 16 / 9, '9:16': 9 / 16, '1:1': 1, '4:3': 4 / 3, '3:4': 3 / 4, '4:5': 4 / 5, '21:9': 21 / 9, '2.35:1': 2.35 };

export const CLIP_DEFAULTS = {
  in: 0, speed: 1, volume: 1, muted: false, fadeIn: 0, fadeOut: 0, reverse: false,
  x: 0, y: 0, scale: 1, rotation: 0, opacity: 1, flipH: false, flipV: false, fit: 'contain',
  crop: { l: 0, t: 0, r: 0, b: 0 },
  adjust: { brightness: 0, contrast: 0, saturation: 0, hue: 0, temperature: 0, sharpen: 0, vignette: 0, blur: 0, grain: 0, gamma: 0 },
  filter: null, matrix: null, effects: [], chroma: null, mask: null, bgBlur: 0, blend: 'normal',
  animIn: null, animOut: null, transition: null, keyframes: {},
  audioFx: { voice: null, pitch: 0, denoise: false, normalize: false },
  // text
  text: '', font: 'Arial', size: 0.065, color: '#ffffff', bold: true, italic: false, underline: false,
  strokeColor: '#000000', strokeW: 0.08, shadow: 0.0, shadowColor: '#000000', bg: null, bgOpacity: 0.6,
  letterSpacing: 0, textAnimIn: null, textAnimOut: null, words: null, highlight: '#ffd400', wrap: 0.9,
  color2: null,
};

export const TRACK_DEFAULTS = { muted: false, hidden: false, locked: false, volume: 1, style: null, subtitle: false };
export const SETTINGS_DEFAULTS = { name: 'Proyek Baru', w: 1920, h: 1080, fps: 30, bg: '#000000', aspect: '16:9' };

// Filter presets: adjust deltas + optional extra ffmpeg/css parts.
export const FILTERS = {
  vivid: { label: 'Vivid', adjust: { saturation: 0.45, contrast: 0.15 } },
  warm: { label: 'Hangat', adjust: { temperature: 0.45, saturation: 0.1 } },
  cool: { label: 'Dingin', adjust: { temperature: -0.45, saturation: 0.05 } },
  bw: { label: 'Hitam Putih', adjust: { saturation: -1, contrast: 0.15 } },
  sepia: { label: 'Sepia', sepia: 1 },
  vintage: { label: 'Vintage', adjust: { saturation: -0.3, contrast: -0.1, temperature: 0.3, brightness: 0.05 }, grain: 0.2 },
  cinematic: { label: 'Sinematik', adjust: { contrast: 0.2, saturation: -0.15, temperature: -0.15 }, vignette: 0.35 },
  fade: { label: 'Pudar', adjust: { contrast: -0.3, brightness: 0.08, saturation: -0.2 } },
  moody: { label: 'Moody', adjust: { brightness: -0.12, contrast: 0.25, saturation: -0.35 }, vignette: 0.4 },
  bright: { label: 'Cerah', adjust: { brightness: 0.18, contrast: 0.05, saturation: 0.1 } },
  film: { label: 'Film', adjust: { contrast: 0.1, saturation: -0.1, temperature: 0.15 }, grain: 0.35 },
  cyber: { label: 'Cyberpunk', adjust: { hue: -25, saturation: 0.4, contrast: 0.2, temperature: -0.3 } },
  golden: { label: 'Golden Hour', adjust: { temperature: 0.7, saturation: 0.2, brightness: 0.05 } },
  noir: { label: 'Noir', adjust: { saturation: -1, contrast: 0.45, brightness: -0.08 }, vignette: 0.5 },
  pastel: { label: 'Pastel', adjust: { saturation: -0.35, brightness: 0.15, contrast: -0.2 } },
  invert: { label: 'Negatif', invert: 1 },
};

export const EFFECTS = {
  blur: 'Blur', glitch: 'Glitch', shake: 'Goyang', pixelate: 'Pixelate', mirror: 'Cermin',
  rgbsplit: 'RGB Split', grain: 'Grain', vignette: 'Vignette', flash: 'Flash', pulse: 'Denyut',
  bw: 'Hitam Putih', invert: 'Negatif', edge: 'Sketsa', posterize: 'Poster',
};

export const ANIMS = ['fade', 'zoom-in', 'zoom-out', 'slide-left', 'slide-right', 'slide-up', 'slide-down', 'spin', 'bounce', 'pop'];
export const TEXT_ANIMS = ['fade', 'pop', 'slide-up', 'slide-down', 'slide-left', 'slide-right', 'typewriter', 'karaoke', 'zoom-out'];
export const TRANSITIONS = ['fade', 'dissolve', 'fadeblack', 'fadewhite', 'wipeleft', 'wiperight', 'wipeup', 'wipedown',
  'slideleft', 'slideright', 'slideup', 'slidedown', 'smoothleft', 'smoothright', 'circleopen', 'circleclose',
  'radial', 'pixelize', 'zoomin', 'hblur', 'distance', 'squeezeh', 'squeezev', 'diagtl', 'hlslice', 'vuslice', 'rectcrop', 'circlecrop'];
export const VOICES = ['chipmunk', 'deep', 'robot', 'echo', 'reverb', 'telephone', 'megaphone'];

export const isObj = (v) => v && typeof v === 'object' && !Array.isArray(v);
export function withDefaults(clip, track) {
  const base = structuredClone(CLIP_DEFAULTS);
  const style = track && track.style ? track.style : null;
  const out = Object.assign(base, style || {});
  for (const [k, v] of Object.entries(clip)) {
    if (isObj(v) && isObj(out[k])) out[k] = { ...out[k], ...v };
    else out[k] = v;
  }
  return out;
}

// Short side preset → output size keeping the canvas aspect.
export function outputSize(settings, res) {
  const { w, h } = settings;
  if (!res || res === 'original') return { w: even(w), h: even(h) };
  const short = Number(res);
  if (w >= h) return { w: even(short * w / h), h: even(short) };
  return { w: even(short), h: even(short * h / w) };
}
export const even = (n) => Math.max(2, Math.round(n / 2) * 2);

export function projectDuration(p) {
  let d = 0;
  for (const c of Object.values(p.clips)) d = Math.max(d, c.start + c.dur);
  return round3(d);
}
export const round3 = (n) => Math.round(n * 1000) / 1000;

// Easing used everywhere (keyframes + animations).
export function ease(kind, x) {
  x = Math.min(1, Math.max(0, x));
  if (kind === 'linear') return x;
  if (kind === 'in') return x * x;
  if (kind === 'out') return 1 - (1 - x) * (1 - x);
  return x * x * (3 - 2 * x); // smooth (default)
}

// keyframes: { prop: [[t, v, ease?], ...] }, t relative to clip start.
export function kfValue(keys, ct, fallback) {
  if (!keys || !keys.length) return fallback;
  if (ct <= keys[0][0]) return keys[0][1];
  for (let i = 0; i < keys.length - 1; i++) {
    const [t0, v0] = keys[i], [t1, v1, e] = keys[i + 1];
    if (ct < t1) return v0 + (v1 - v0) * ease(e || 'smooth', (ct - t0) / (t1 - t0));
  }
  return keys[keys.length - 1][1];
}

// Animation contributions for a clip-relative time.
// Returns {dx, dy, s, r, o} : additive offsets, multiplicative scale/opacity.
export function animContrib(c, ct) {
  const res = { dx: 0, dy: 0, s: 1, r: 0, o: 1 };
  const apply = (a, p) => { // p: 0 = hidden state, 1 = settled
    if (!a) return;
    const q = 1 - p;
    switch (a.type) {
      case 'fade': res.o *= p; break;
      case 'zoom-in': res.s *= 0.6 + 0.4 * p; res.o *= Math.min(1, p * 2); break;
      case 'zoom-out': res.s *= 1 + 0.5 * q; res.o *= Math.min(1, p * 2); break;
      case 'slide-left': res.dx += 1 * q; break;
      case 'slide-right': res.dx -= 1 * q; break;
      case 'slide-up': res.dy += 1 * q; break;
      case 'slide-down': res.dy -= 1 * q; break;
      case 'spin': res.r += 360 * q; res.s *= 0.3 + 0.7 * p; break;
      case 'bounce': res.dy += -0.15 * Math.sin(p * Math.PI) * (1 - p) * 3; res.o *= Math.min(1, p * 3); break;
      case 'pop': res.s *= p < 0.7 ? (p / 0.7) * 1.12 : 1.12 - 0.12 * ((p - 0.7) / 0.3); break;
    }
  };
  const ai = c.animIn || c.textAnimIn, ao = c.animOut || c.textAnimOut;
  if (ai && ai.dur > 0 && ct < ai.dur && !['typewriter', 'karaoke'].includes(ai.type)) apply(ai, ease('out', ct / ai.dur));
  if (ao && ao.dur > 0 && ct > c.dur - ao.dur && !['typewriter', 'karaoke'].includes(ao.type)) {
    apply(ao, ease('in', (c.dur - ct) / ao.dur));
  }
  return res;
}

export function evalProps(c, ct) {
  const k = c.keyframes || {};
  const a = animContrib(c, ct);
  let o = kfValue(k.opacity, ct, c.opacity) * a.o;
  if (c.fadeIn > 0 && ct < c.fadeIn) o *= ct / c.fadeIn;
  if (c.fadeOut > 0 && ct > c.dur - c.fadeOut) o *= Math.max(0, (c.dur - ct) / c.fadeOut);
  return {
    x: kfValue(k.x, ct, c.x) + a.dx,
    y: kfValue(k.y, ct, c.y) + a.dy,
    scale: kfValue(k.scale, ct, c.scale) * a.s,
    rotation: kfValue(k.rotation, ct, c.rotation) + a.r,
    opacity: Math.max(0, Math.min(1, o)),
    volume: kfValue(k.volume, ct, c.volume),
  };
}

// Combined colour adjustments for a clip (filter preset × intensity + manual adjust).
export function colorParams(c) {
  const adj = { ...CLIP_DEFAULTS.adjust, ...(c.adjust || {}) };
  const out = { ...adj, sepia: 0, invert: 0 };
  const f = c.filter && FILTERS[c.filter.name || c.filter];
  if (f) {
    const k = c.filter.intensity ?? 1;
    for (const [n, v] of Object.entries(f.adjust || {})) out[n] += v * k;
    if (f.sepia) out.sepia = f.sepia * k;
    if (f.invert) out.invert = f.invert * k;
    if (f.grain) out.grain += f.grain * k;
    if (f.vignette) out.vignette += f.vignette * k;
  }
  return out;
}

// Language codes for the translator (NLLB) and Whisper.
export const LANGS = {
  id: ['Indonesia', 'ind_Latn'], en: ['English', 'eng_Latn'], ms: ['Melayu', 'zsm_Latn'], jv: ['Jawa', 'jav_Latn'],
  su: ['Sunda', 'sun_Latn'], ja: ['日本語', 'jpn_Jpan'], ko: ['한국어', 'kor_Hang'], zh: ['中文', 'zho_Hans'],
  ar: ['العربية', 'arb_Arab'], hi: ['हिन्दी', 'hin_Deva'], th: ['ไทย', 'tha_Thai'], vi: ['Tiếng Việt', 'vie_Latn'],
  tl: ['Tagalog', 'tgl_Latn'], es: ['Español', 'spa_Latn'], pt: ['Português', 'por_Latn'], fr: ['Français', 'fra_Latn'],
  de: ['Deutsch', 'deu_Latn'], it: ['Italiano', 'ita_Latn'], ru: ['Русский', 'rus_Cyrl'], tr: ['Türkçe', 'tur_Latn'],
  nl: ['Nederlands', 'nld_Latn'], pl: ['Polski', 'pol_Latn'], uk: ['Українська', 'ukr_Cyrl'], fa: ['فارسی', 'pes_Arab'],
  bn: ['বাংলা', 'ben_Beng'], ur: ['اردو', 'urd_Arab'], ta: ['தமிழ்', 'tam_Taml'], sv: ['Svenska', 'swe_Latn'],
};

export function fmtTime(t, ms = true) {
  t = Math.max(0, t || 0);
  const m = Math.floor(t / 60), s = Math.floor(t % 60), f = Math.floor((t % 1) * 100);
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}${ms ? '.' + String(f).padStart(2, '0') : ''}`;
}
