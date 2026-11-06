// Real-time preview on a canvas. Mirrors the FFmpeg renderer closely; the "Akurat"
// switch shows the exact FFmpeg frame when paused.
import { S, refresh, fullClip, api } from './app.js';
import { evalProps, colorParams, projectDuration, kfValue } from '/shared/core.mjs';

const clamp = (v, a, b) => Math.max(a, Math.min(b, v));

export class Player {
  constructor(canvas, img) {
    this.cv = canvas; this.ctx = canvas.getContext('2d'); this.img = img;
    this.els = new Map(); this.imgs = new Map(); this.accurate = false; this.off = document.createElement('canvas');
    this.resize();
    new ResizeObserver(() => this.resize()).observe(canvas.parentElement);
  }
  resize() {
    if (!S.p) return setTimeout(() => this.resize(), 100);
    const st = S.p.settings, box = this.cv.parentElement.getBoundingClientRect();
    const k = Math.min((box.width - 20) / st.w, (box.height - 20) / st.h);
    const cw = Math.max(40, st.w * k), ch = Math.max(40, st.h * k), dpr = Math.min(2, devicePixelRatio || 1);
    this.cv.style.width = cw + 'px'; this.cv.style.height = ch + 'px';
    this.cv.width = Math.round(Math.min(st.w, cw * dpr)); this.cv.height = Math.round(this.cv.width * st.h / st.w);
    Object.assign(this.img.style, { width: cw + 'px', height: ch + 'px' });
    this._sz = st.w + 'x' + st.h;
    this.draw();
  }

  // ---------- media elements ----------
  mediaUrl(m) { return `/media/${m.id}/${m.proxy ? 'proxy' : 'file'}`; }
  el(c) {
    const m = S.p.media[c.mediaId]; if (!m) return null;
    if (m.type === 'image') {
      let im = this.imgs.get(m.id);
      if (!im) { im = new Image(); im.src = `/media/${m.id}/file`; im.onload = () => this.draw(); this.imgs.set(m.id, im); }
      return im;
    }
    const key = c.id + (m.proxy ? 'p' : '');
    let v = this.els.get(c.id);
    if (v && v._key !== key) { v.pause(); v.removeAttribute('src'); v.load(); this.els.delete(c.id); v = null; }
    if (!v) {
      v = document.createElement(c.kind === 'audio' ? 'audio' : 'video');
      v._key = key; v.preload = 'auto'; v.playsInline = true; v.crossOrigin = 'anonymous';
      v.src = c.kind === 'audio' ? `/media/${m.id}/file` : this.mediaUrl(m);
      v.addEventListener('seeked', () => { if (!S.playing) this.draw(); });
      v.addEventListener('loadeddata', () => this.draw());
      this.els.set(c.id, v);
    }
    return v;
  }
  srcTime(c, ct) {
    const sp = c.speed || 1;
    ct = clamp(ct, 0, c.dur - 0.001);
    return c.reverse ? c.in + (c.dur - ct) * sp : c.in + ct * sp;
  }

  // keep every media element at the right time / volume
  sync(t, playing) {
    const live = new Set();
    for (const c0 of Object.values(S.p.clips)) {
      if (!c0.mediaId) continue;
      const m = S.p.media[c0.mediaId]; if (!m || m.type === 'image') continue;
      const tr = S.p.tracks.find((x) => x.id === c0.trackId); if (!tr) continue;
      const pre = 0.6, active = t >= c0.start - pre && t < c0.start + c0.dur + 0.3;
      if (!active) continue;
      const c = fullClip(c0), v = this.el(c); if (!v) continue;
      live.add(c.id);
      if (c.kind === 'freeze') { if (Math.abs(v.currentTime - c.in) > 0.05 && !v.seeking) v.currentTime = c.in; v.muted = true; continue; }
      const inside = t >= c.start && t < c.start + c.dur;
      const ct = t - c.start, want = c.loop && m.dur ? (this.srcTime(c, ct) % m.dur) : this.srcTime(c, ct);
      const audible = inside && !c.muted && !tr.muted && !(tr.hidden && tr.type !== 'audio') && m.audio;
      v.muted = !audible;
      let vol = kfValue(c.keyframes?.volume, ct, c.volume) * (tr.volume ?? 1);
      if (c.fadeIn > 0 && ct < c.fadeIn) vol *= ct / c.fadeIn;
      if (c.fadeOut > 0 && ct > c.dur - c.fadeOut) vol *= (c.dur - ct) / c.fadeOut;
      v.volume = clamp(vol, 0, 1);
      if (playing && inside && !c.reverse) {
        const rate = clamp(c.speed || 1, 0.0625, 16);
        if (v.playbackRate !== rate) v.playbackRate = rate;
        v.preservesPitch = true;
        if (Math.abs(v.currentTime - want) > 0.3 && !v.seeking) v.currentTime = want;
        if (v.paused) v.play().catch(() => {});
      } else {
        if (!v.paused) v.pause();
        const tol = playing ? 0.12 : 0.5 / S.p.settings.fps;
        if (Math.abs(v.currentTime - want) > tol && !v.seeking) v.currentTime = want;
      }
    }
    for (const [id, v] of this.els) if (!live.has(id)) { if (!v.paused) v.pause(); if (!S.p.clips[id]) { v.removeAttribute('src'); v.load(); this.els.delete(id); } }
  }

  toggle() { S.playing ? this.pause() : this.play(); }
  play() {
    const d = projectDuration(S.p); if (d <= 0) return;
    if (S.playhead >= d - 0.02) S.playhead = 0;
    S.playing = true; this.t0 = performance.now(); this.p0 = S.playhead;
    this.img.hidden = true;
    const loop = () => {
      if (!S.playing) return;
      S.playhead = this.p0 + (performance.now() - this.t0) / 1000;
      if (S.playhead >= d) { S.playhead = d; this.pause(); return; }
      this.sync(S.playhead, true); this.compose(S.playhead);
      refresh('time');
      this.raf = requestAnimationFrame(loop);
    };
    loop();
  }
  pause() { S.playing = false; cancelAnimationFrame(this.raf); this.sync(S.playhead, false); refresh('time'); this.draw(); }
  seek(t) { if (S.playing) { this.p0 = t; this.t0 = performance.now(); } this.sync(t, S.playing); this.draw(); }

  draw() {
    if (!S.p) return;
    if (this._sz !== S.p.settings.w + 'x' + S.p.settings.h) return this.resize();
    if (!S.playing) this.sync(S.playhead, false);
    this.compose(S.playhead);
    if (this.accurate && !S.playing) {
      clearTimeout(this._acc);
      this._acc = setTimeout(async () => {
        const t = S.playhead, rev = S.p.rev;
        const r = await fetch(`/api/frame?t=${t}&w=${this.cv.width}`);
        if (!r.ok) return;
        const url = URL.createObjectURL(await r.blob());
        if (S.playhead === t && S.p.rev === rev && !S.playing) { this.img.src = url; this.img.hidden = false; }
      }, 180);
    } else this.img.hidden = true;
  }

  // ---------- compositing ----------
  compose(t) {
    const ctx = this.ctx, W = this.cv.width, H = this.cv.height, p = S.p;
    ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = 1; ctx.filter = 'none';
    ctx.fillStyle = p.settings.bg; ctx.fillRect(0, 0, W, H);
    for (const tr of p.tracks) {
      if (tr.type === 'audio' || tr.hidden) continue;
      const list = Object.values(p.clips).filter((c) => c.trackId === tr.id).sort((a, b) => a.start - b.start).map(fullClip);
      if (tr.type === 'text') { for (const c of list) if (t >= c.start && t < c.start + c.dur) this.drawText(c, t - c.start); continue; }
      for (let i = 0; i < list.length; i++) {
        const c = list[i], prev = list[i - 1], next = list[i + 1];
        const tin = c.transition?.type && prev && Math.abs(prev.start + prev.dur - c.start) < 0.01 ? Math.min(c.transition.dur || 0.5, prev.dur, c.dur) : 0;
        const tout = next?.transition?.type && Math.abs(c.start + c.dur - next.start) < 0.01 ? Math.min(next.transition.dur || 0.5, c.dur, next.dur) : 0;
        if (t < c.start - tin / 2 || t >= c.start + c.dur + tout / 2) continue;
        if (tin && t < c.start + tin / 2) { // c is coming in over prev
          const q = (t - (c.start - tin / 2)) / tin;
          this.transition(c.transition.type, q, () => this.drawClip(prev, t), () => this.drawClip(c, t));
        } else if (tout && t >= c.start + c.dur - tout / 2) continue; // drawn by next clip's transition
        else this.drawClip(c, t);
      }
    }
    ctx.restore();
  }

  transition(type, q, drawA, drawB) {
    const ctx = this.ctx, W = this.cv.width, H = this.cv.height;
    const clipRect = (x, y, w, h, f) => { ctx.save(); ctx.beginPath(); ctx.rect(x, y, w, h); ctx.clip(); f(); ctx.restore(); };
    const withAlpha = (a, f) => { ctx.save(); ctx.globalAlpha = a; f(); ctx.restore(); };
    switch (type) {
      case 'fadeblack': case 'fadewhite':
        if (q < 0.5) drawA(); else drawB();
        ctx.save(); ctx.globalAlpha = 1 - Math.abs(q - 0.5) * 2; ctx.fillStyle = type === 'fadeblack' ? '#000' : '#fff'; ctx.fillRect(0, 0, W, H); ctx.restore(); return;
      case 'wipeleft': drawA(); return clipRect(W * (1 - q), 0, W * q, H, drawB);
      case 'wiperight': drawA(); return clipRect(0, 0, W * q, H, drawB);
      case 'wipeup': drawA(); return clipRect(0, H * (1 - q), W, H * q, drawB);
      case 'wipedown': drawA(); return clipRect(0, 0, W, H * q, drawB);
      case 'slideleft': case 'smoothleft': ctx.save(); ctx.translate(-W * q, 0); drawA(); ctx.translate(W, 0); drawB(); ctx.restore(); return;
      case 'slideright': case 'smoothright': ctx.save(); ctx.translate(W * q, 0); drawA(); ctx.translate(-W, 0); drawB(); ctx.restore(); return;
      case 'slideup': ctx.save(); ctx.translate(0, -H * q); drawA(); ctx.translate(0, H); drawB(); ctx.restore(); return;
      case 'slidedown': ctx.save(); ctx.translate(0, H * q); drawA(); ctx.translate(0, -H); drawB(); ctx.restore(); return;
      case 'circleopen': case 'circlecrop': drawA(); ctx.save(); ctx.beginPath(); ctx.arc(W / 2, H / 2, Math.hypot(W, H) / 2 * q, 0, 7); ctx.clip(); drawB(); ctx.restore(); return;
      case 'circleclose': drawB(); ctx.save(); ctx.beginPath(); ctx.arc(W / 2, H / 2, Math.hypot(W, H) / 2 * (1 - q), 0, 7); ctx.clip(); drawA(); ctx.restore(); return;
      default: drawA(); withAlpha(q, drawB);
    }
  }

  cssFilter(c, H) {
    const cp = colorParams(c); const f = [];
    if (Array.isArray(c.matrix) && c.matrix.length === 12) f.push(`url(#${this.matrixFilter(c.matrix)})`);
    if (cp.brightness) f.push(`brightness(${Math.max(0, 1 + cp.brightness)})`);
    if (cp.contrast) f.push(`contrast(${1 + cp.contrast})`);
    if (cp.saturation) f.push(`saturate(${Math.max(0, 1 + cp.saturation)})`);
    if (cp.hue) f.push(`hue-rotate(${cp.hue}deg)`);
    if (cp.sepia) f.push(`sepia(${cp.sepia})`);
    if (cp.invert > 0.5) f.push('invert(1)');
    let blur = cp.blur * H * 0.02;
    for (const e of c.effects || []) {
      const k = e.intensity ?? 0.5;
      if (e.type === 'blur') blur += k * H * 0.02;
      if (e.type === 'bw') f.push('grayscale(1)');
      if (e.type === 'invert') f.push('invert(1)');
      if (e.type === 'flash') f.push(`brightness(${1 + k * 0.6 * Math.pow(Math.max(0, Math.sin(this._ct * (e.speed || 6))), 8)})`);
      if (e.type === 'pulse') f.push(`brightness(${1 + k * 0.15 * Math.sin(this._ct * (e.speed || 4))})`);
      if (e.type === 'glitch' || e.type === 'rgbsplit') f.push(`hue-rotate(${Math.sin(this._ct * 40) * k * 20}deg)`);
      if (e.type === 'posterize') f.push('contrast(1.4) saturate(1.3)');
      if (e.type === 'edge') f.push('grayscale(1) contrast(3) invert(1)');
    }
    if (blur) f.push(`blur(${blur.toFixed(1)}px)`);
    return f.length ? f.join(' ') : 'none';
  }

  // SVG feColorMatrix filter for the affine colour match (same maths as FFmpeg colorchannelmixer)
  matrixFilter(m) {
    const id = 'cm' + m.join('_').replace(/[^w]/g, 'x');
    if (!document.getElementById(id)) {
      let svg = document.getElementById('cmdefs');
      if (!svg) { svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); svg.id = 'cmdefs'; svg.setAttribute('width', 0); svg.setAttribute('height', 0); svg.style.position = 'absolute'; document.body.append(svg); }
      const f = document.createElementNS(svg.namespaceURI, 'filter'); f.id = id; f.setAttribute('color-interpolation-filters', 'sRGB');
      const fm = document.createElementNS(svg.namespaceURI, 'feColorMatrix'); fm.setAttribute('type', 'matrix');
      fm.setAttribute('values', [m[0], m[1], m[2], 0, m[3], m[4], m[5], m[6], 0, m[7], m[8], m[9], m[10], 0, m[11], 0, 0, 0, 1, 0].join(' '));
      f.append(fm); svg.append(f);
    }
    return id;
  }

  drawClip(c, t) {
    const ctx = this.ctx, W = this.cv.width, H = this.cv.height;
    const ct = t - c.start; this._ct = ct;
    let src, sw, sh;
    if (c.kind === 'color') { src = null; sw = W; sh = H; }
    else {
      src = this.el(c); if (!src) return;
      if (src instanceof HTMLImageElement) { if (!src.complete || !src.naturalWidth) return; sw = src.naturalWidth; sh = src.naturalHeight; }
      else { if (src.readyState < 2) return; sw = src.videoWidth; sh = src.videoHeight; }
    }
    const cr = c.crop; const sx = sw * cr.l, sy = sh * cr.t, cw = sw * (1 - cr.l - cr.r), chh = sh * (1 - cr.t - cr.b);
    const m = S.p.media[c.mediaId], dw = m?.w ? m.w * (1 - cr.l - cr.r) : cw, dh = m?.h ? m.h * (1 - cr.t - cr.b) : chh;
    let fw, fh;
    if (c.fit === 'fill') { fw = W; fh = H; } else { const k = c.fit === 'cover' ? Math.max(W / dw, H / dh) : Math.min(W / dw, H / dh); fw = dw * k; fh = dh * k; }
    const pr = evalProps(c, clamp(ct, 0, c.dur));
    if (c.bgBlur > 0 && src) {
      const k = Math.max(W / dw, H / dh);
      ctx.save(); ctx.filter = `blur(${(c.bgBlur * 40 * H / 1080).toFixed(1)}px)`;
      ctx.drawImage(src, sx, sy, cw, chh, (W - dw * k) / 2, (H - dh * k) / 2, dw * k, dh * k); ctx.restore();
    }
    let shake = [0, 0];
    for (const e of c.effects || []) if (e.type === 'shake' || e.type === 'glitch') { const k = (e.intensity ?? 0.5) * (e.type === 'glitch' ? 0.3 : 1); shake = [Math.sin(ct * 37) * W * 0.03 * k, Math.cos(ct * 29) * H * 0.03 * k]; }
    ctx.save();
    ctx.translate(W / 2 + pr.x * W + shake[0], H / 2 + pr.y * H + shake[1]);
    ctx.rotate(pr.rotation * Math.PI / 180);
    ctx.scale(c.flipH ? -1 : 1, c.flipV ? -1 : 1);
    ctx.globalAlpha = pr.opacity;
    const bw = fw * pr.scale, bh = fh * pr.scale;
    if (c.mask) this.maskPath(c.mask, bw, bh);
    ctx.filter = this.cssFilter(c, H);
    if (!src) { ctx.fillStyle = c.color || '#000'; ctx.fillRect(-bw / 2, -bh / 2, bw, bh); }
    else {
      const pix = (c.effects || []).find((e) => e.type === 'pixelate');
      if (c.chroma || pix) {
        const o = this.off, ow = Math.max(2, Math.round(pix ? bw / (4 + (pix.intensity ?? 0.5) * 40) : Math.min(bw, 480))), oh = Math.max(2, Math.round(ow * bh / bw));
        o.width = ow; o.height = oh; const oc = o.getContext('2d', { willReadFrequently: true });
        oc.drawImage(src, sx, sy, cw, chh, 0, 0, ow, oh);
        if (c.chroma) this.key(oc, ow, oh, c.chroma);
        ctx.imageSmoothingEnabled = !pix; ctx.drawImage(o, -bw / 2, -bh / 2, bw, bh); ctx.imageSmoothingEnabled = true;
      } else ctx.drawImage(src, sx, sy, cw, chh, -bw / 2, -bh / 2, bw, bh);
      if ((c.effects || []).some((e) => e.type === 'mirror')) { ctx.save(); ctx.beginPath(); ctx.rect(0, -bh / 2, bw / 2, bh); ctx.clip(); ctx.scale(-1, 1); ctx.drawImage(src, sx, sy, cw, chh, -bw / 2, -bh / 2, bw, bh); ctx.restore(); }
    }
    ctx.filter = 'none';
    const cp = colorParams(c);
    if (cp.temperature) { ctx.globalCompositeOperation = 'soft-light'; ctx.globalAlpha = pr.opacity * Math.min(1, Math.abs(cp.temperature) * 0.7); ctx.fillStyle = cp.temperature > 0 ? '#ff8a1e' : '#1e8aff'; ctx.fillRect(-bw / 2, -bh / 2, bw, bh); ctx.globalCompositeOperation = 'source-over'; }
    const vig = cp.vignette + (c.effects || []).filter((e) => e.type === 'vignette').reduce((s, e) => s + (e.intensity ?? 0.5), 0);
    if (vig > 0) { const g = ctx.createRadialGradient(0, 0, Math.min(bw, bh) * 0.25, 0, 0, Math.hypot(bw, bh) / 2); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, `rgba(0,0,0,${Math.min(0.95, vig * 0.9)})`); ctx.globalAlpha = pr.opacity; ctx.fillStyle = g; ctx.fillRect(-bw / 2, -bh / 2, bw, bh); }
    ctx.restore();
  }

  maskPath(mk, bw, bh) {
    const ctx = this.ctx, cx = ((mk.x ?? 0.5) - 0.5) * bw, cy = ((mk.y ?? 0.5) - 0.5) * bh, rw = (mk.w ?? 0.6) / 2 * bw, rh = (mk.h ?? 0.6) / 2 * bh;
    ctx.beginPath();
    if (mk.invert) ctx.rect(-bw, -bh, bw * 2, bh * 2);
    if (mk.shape === 'rect') ctx.rect(cx - rw, cy - rh, rw * 2, rh * 2);
    else if (mk.shape === 'linear') { const a = (mk.angle || 0) * Math.PI / 180; ctx.save(); ctx.translate(cx, cy); ctx.rotate(-a); ctx.rect(-bw * 2, -bh * 4, bw * 4, bh * 4); ctx.restore(); }
    else ctx.ellipse(cx, cy, Math.max(1, rw), Math.max(1, rh), 0, 0, Math.PI * 2);
    ctx.clip(mk.invert ? 'evenodd' : 'nonzero');
  }

  key(oc, w, h, ch) {
    const d = oc.getImageData(0, 0, w, h), a = d.data;
    const hx = (ch.color || '#00ff00').replace('#', ''), kr = parseInt(hx.slice(0, 2), 16), kg = parseInt(hx.slice(2, 4), 16), kb = parseInt(hx.slice(4, 6), 16);
    const ku = -0.169 * kr - 0.331 * kg + 0.5 * kb, kv = 0.5 * kr - 0.419 * kg - 0.081 * kb;
    // same distance as FFmpeg chromakey: UV distance normalised to 0..1
    const sim = ch.similarity ?? 0.3, bl = ch.blend ?? 0.1, norm = 255 * Math.SQRT2;
    for (let i = 0; i < a.length; i += 4) {
      const u = -0.169 * a[i] - 0.331 * a[i + 1] + 0.5 * a[i + 2], v = 0.5 * a[i] - 0.419 * a[i + 1] - 0.081 * a[i + 2];
      const dd = Math.hypot(u - ku, v - kv) / norm;
      if (dd < sim) a[i + 3] = 0; else if (bl > 0 && dd < sim + bl) a[i + 3] *= (dd - sim) / bl;
    }
    oc.putImageData(d, 0, 0);
  }

  drawText(c, ct) {
    const ctx = this.ctx, W = this.cv.width, H = this.cv.height;
    const pr = evalProps(c, ct); if (pr.opacity <= 0) return;
    const fs = c.size * H;
    ctx.save();
    ctx.font = `${c.italic ? 'italic ' : ''}${c.bold ? 700 : 400} ${fs}px "${c.font}", "Segoe UI", sans-serif`;
    ctx.letterSpacing = (c.letterSpacing * fs) + 'px';
    ctx.textBaseline = 'middle'; ctx.textAlign = 'left';
    const ai = c.textAnimIn || c.animIn;
    const text = String(c.text ?? '');
    // typewriter: lay out the full text (like libass) and reveal a prefix
    let visible = Infinity;
    if (ai?.type === 'typewriter') { const d = ai.dur || Math.min(1.5, c.dur * 0.6); const n = [...text].length; visible = ct >= d ? n : Math.floor(clamp(ct / d, 0, 1) * n) + 1; }
    // word wrap (same width limit as the ASS margins)
    const maxW = c.wrap * W, lines = [];
    for (const para of text.split('\n')) {
      let cur = '';
      for (const w of para.split(' ')) { const tryL = cur ? cur + ' ' + w : w; if (cur && ctx.measureText(tryL).width > maxW) { lines.push(cur); cur = w; } else cur = tryL; }
      lines.push(cur);
    }
    const lh = fs * 1.2, total = lh * lines.length;
    ctx.translate(W / 2 + pr.x * W, H / 2 + pr.y * H); ctx.rotate(pr.rotation * Math.PI / 180); ctx.scale(pr.scale, pr.scale);
    ctx.globalAlpha = pr.opacity;
    const fullW = lines.map((l) => ctx.measureText(l).width);
    let left = visible; const shown = lines.map((l) => { const ch = [...l]; const k = Math.max(0, Math.min(ch.length, left)); left -= ch.length + 1; return ch.slice(0, k).join(''); });
    const widths = shown.map((l) => ctx.measureText(l).width);
    if (c.bg) {
      const pad = fs * 0.22; ctx.save(); ctx.globalAlpha = pr.opacity * c.bgOpacity; ctx.fillStyle = c.bg;
      lines.forEach((l, i) => widths[i] && ctx.fillRect(-fullW[i] / 2 - pad, -total / 2 + i * lh - pad + (lh - fs) / 2, widths[i] + pad * 2, fs + pad * 2));
      ctx.restore();
    }
    let words = null;
    if (ai?.type === 'karaoke') words = c.words?.length ? c.words : null;
    let wi = 0;
    shown.forEach((l, i) => {
      const y = -total / 2 + i * lh + lh / 2, x0 = -fullW[i] / 2;
      if (!c.bg && c.strokeW > 0) { ctx.lineJoin = 'round'; ctx.lineWidth = c.strokeW * fs * 2; ctx.strokeStyle = c.strokeColor; ctx.strokeText(l, x0, y); }
      if (!c.bg && c.shadow > 0) { ctx.shadowColor = c.shadowColor; ctx.shadowOffsetX = ctx.shadowOffsetY = c.shadow * fs; }
      if (ai?.type === 'karaoke') {
        let x = x0; const ws = l.split(' ');
        const totalChars = text.replace(/\s+/g, '').length || 1;
        ws.forEach((w) => {
          let on;
          if (words && words[wi]) on = ct >= words[wi][0] && ct < words[wi][1];
          else { const before = text.split(/\s+/).slice(0, wi).join('').length; on = ct / c.dur >= before / totalChars && ct / c.dur < (before + w.length) / totalChars; }
          ctx.fillStyle = on ? c.highlight : c.color; ctx.fillText(w, x, y); x += ctx.measureText(w + ' ').width; wi++;
        });
      } else { ctx.fillStyle = c.color; ctx.fillText(l, x0, y); }
      ctx.shadowColor = 'transparent';
    });
    ctx.restore();
  }
}
