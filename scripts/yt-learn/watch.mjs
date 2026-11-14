#!/usr/bin/env node
// Watch a YouTube video live in the user's own AdFree Browser and save what an
// agent needs to learn from it: metadata, chapters, the full timed transcript,
// frames sampled from the player (near-duplicates dropped) and contact sheets.
// Nothing is installed and nothing is downloaded with yt-dlp: the page's own
// player decodes the video and the page's own session fetches the captions.
//
//   node scripts/yt-learn/watch.mjs <youtube-url> [--out <folder>] [--step 5]
//        [--from 4:30] [--to 6:00] [--dedupe 0.012] [--lang en] [--width 1920]
//        [--no-frames] [--no-transcript] [--keep-tab]
//
// The tab opens in the background; it comes to the front only while frames are
// taken (a hidden tab paints no new video frames) and the user's tab is given back.
//
// Output: workspace/<date>_yt-learn-<slug>/<videoId>/ (or --out, a name under
// workspace/ or an absolute folder; each video gets its own <videoId>/ inside):
//   meta.json, transcript.json, transcript.md, watch.md (reading order),
//   frames/NNNN_MMmSSs.jpg, sheets/sheet-NN.jpg (4x4, timestamps burned in),
//   frames.json (time, file, sheet, what was said at that moment).
// A range pass (--from/--to) writes frames-<from>-<to>/ and its own sheets and
// json beside the first pass, so a dense look never overwrites the overview.
import { mkdir, writeFile, readFile, rm } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Bridge } from '../adfree-bridge/client.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

// ---------- arguments ----------
const argv = process.argv.slice(2);
const flags = {};
const positional = [];
for (let i = 0; i < argv.length; i++) {
  const word = argv[i];
  if (!word.startsWith('--')) { positional.push(word); continue; }
  const key = word.slice(2);
  if (['no-frames', 'no-transcript', 'keep-tab', 'help'].includes(key)) flags[key] = true;
  else flags[key] = argv[++i];
}
if (flags.help || !positional[0]) {
  console.log(readFileHeader());
  process.exit(positional[0] ? 0 : 1);
}
function readFileHeader() {
  return 'Usage: node scripts/yt-learn/watch.mjs <youtube-url> [--out folder] [--step seconds] [--from m:ss] [--to m:ss]\n'
    + '       [--dedupe 0.012] [--lang en] [--width 1920] [--no-frames] [--no-transcript] [--keep-tab]';
}

const parseTime = value => {
  if (value === undefined || value === null || value === '') return undefined;
  const parts = String(value).split(':').map(Number);
  if (parts.some(Number.isNaN)) throw new Error(`Not a time: ${value} (use 312, 5:12 or 1:05:12).`);
  return parts.reduce((total, part) => total * 60 + part, 0);
};
const clock = seconds => {
  const s = Math.max(0, Math.floor(seconds));
  const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60;
  return h ? `${h}:${String(m).padStart(2, '0')}:${String(r).padStart(2, '0')}` : `${String(m).padStart(2, '0')}:${String(r).padStart(2, '0')}`;
};
const fileClock = seconds => clock(seconds).replace(/^(\d+):(\d+):(\d+)$/, '$1h$2m$3s').replace(/^(\d+):(\d+)$/, '$1m$2s');
const slug = text => String(text).toLowerCase().normalize('NFKD').replace(/[^\w\s-]/g, '').trim().replace(/[\s_]+/g, '-').replace(/-+/g, '-').slice(0, 48) || 'video';

function videoId(url) {
  const text = String(url).trim();
  if (/^[\w-]{11}$/.test(text)) return text;
  let parsed;
  try { parsed = new URL(text); } catch { throw new Error(`Not a YouTube link: ${url}`); }
  if (parsed.hostname.endsWith('youtu.be')) return parsed.pathname.slice(1, 12);
  if (parsed.searchParams.get('v')) return parsed.searchParams.get('v');
  const match = parsed.pathname.match(/\/(?:shorts|embed|live|v)\/([\w-]{11})/);
  if (match) return match[1];
  throw new Error(`Could not find the video id in ${url}`);
}

const id = videoId(positional[0]);
const watchUrl = `https://www.youtube.com/watch?v=${id}`;
const from = parseTime(flags.from);
const to = parseTime(flags.to);
const dedupe = flags.dedupe === undefined ? 0.012 : Number(flags.dedupe);
const maxWidth = flags.width === undefined ? 1920 : Number(flags.width);
const bridge = new Bridge({ client: `yt-learn-${process.pid}` });
let tabId;

const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
async function run(fn, arg, timeoutMs = 120000) {
  const expression = `(${fn.toString()})(${JSON.stringify(arg ?? null)})`;
  const { value } = await bridge.call('evaluate', { tabId, expression }, { timeoutMs });
  return value;
}

// ---------- page functions (run inside the YouTube tab) ----------
function pageState(wanted) {
  const player = document.getElementById('movie_player');
  const response = player?.getPlayerResponse?.() || window.ytInitialPlayerResponse;
  const video = document.querySelector('video');
  return {
    ready: !!(response?.videoDetails?.videoId === wanted && video),
    playability: response?.playabilityStatus?.status || null,
    reason: response?.playabilityStatus?.reason || null,
    ad: !!document.querySelector('#movie_player.ad-showing'),
  };
}

function pageSkipAd() {
  const button = document.querySelector('.ytp-skip-ad-button, .ytp-ad-skip-button, .ytp-ad-skip-button-modern');
  if (button) { button.click(); return 'skipped'; }
  return 'waiting';
}

function pageMeta() {
  const player = document.getElementById('movie_player');
  const response = player.getPlayerResponse?.() || window.ytInitialPlayerResponse;
  const details = response.videoDetails || {};
  const micro = response.microformat?.playerMicroformatRenderer || {};
  // Chapters: any chapterRenderer in the page data, wherever YouTube puts it today.
  const chapters = [];
  const seen = new Set();
  const walk = (node, depth) => {
    if (!node || typeof node !== 'object' || depth > 40) return;
    if (node.chapterRenderer) {
      const c = node.chapterRenderer;
      const start = Math.round((c.timeRangeStartMillis || 0) / 1000);
      const title = c.title?.simpleText || (c.title?.runs || []).map(r => r.text).join('');
      if (!seen.has(start)) { seen.add(start); chapters.push({ start, title }); }
    }
    for (const key in node) walk(node[key], depth + 1);
  };
  walk(window.ytInitialData, 0);
  chapters.sort((a, b) => a.start - b.start);
  const tracks = (response.captions?.playerCaptionsTracklistRenderer?.captionTracks || []).map(t => ({
    languageCode: t.languageCode, kind: t.kind || 'manual', name: t.name?.simpleText || (t.name?.runs || []).map(r => r.text).join(''), vssId: t.vssId,
  }));
  return {
    videoId: details.videoId, title: details.title, author: details.author, channelId: details.channelId,
    lengthSeconds: Number(details.lengthSeconds || 0), description: details.shortDescription || '',
    keywords: details.keywords || [], publishDate: micro.publishDate || null, category: micro.category || null,
    isLive: !!details.isLiveContent, chapters, captionTracks: tracks,
  };
}

async function pageTranscript(want) {
  const player = document.getElementById('movie_player');
  const video = document.querySelector('video');
  const wait = ms => new Promise(resolve => setTimeout(resolve, ms));
  performance.setResourceTimingBufferSize?.(10000);
  performance.clearResourceTimings?.();
  const button = document.querySelector('.ytp-subtitles-button');
  const wasOn = button?.getAttribute('aria-pressed') === 'true';
  const wasMuted = player.isMuted?.();
  const wasPaused = video.paused;
  player.loadModule?.('captions');
  await wait(400);
  const list = player.getOption?.('captions', 'tracklist') || [];
  const track = list.find(t => t.languageCode === want.languageCode && ((t.kind || 'manual') === want.kind)) || list.find(t => t.languageCode === want.languageCode);
  if (track) player.setOption('captions', 'track', track);
  if (!wasOn && button) button.click();
  if (wasPaused) { video.muted = true; await video.play().catch(() => {}); }
  let url = null;
  for (let i = 0; i < 60 && !url; i++) {
    await wait(250);
    // Captions already on (or the track list still empty) never fire a new
    // request: switch them off and on again so the player asks once more.
    if (button && (i === 8 || i === 30)) { button.click(); await wait(300); button.click(); }
    const hits = performance.getEntriesByType('resource').map(e => e.name).filter(n => n.includes('/api/timedtext') && n.includes(`lang=${want.languageCode}`));
    if (hits.length) url = hits[hits.length - 1];
  }
  if (wasPaused) { video.pause(); video.muted = false; if (wasMuted) player.mute?.(); else player.unMute?.(); }
  const nowOn = button?.getAttribute('aria-pressed') === 'true';
  if (button && nowOn !== wasOn) button.click();
  if (!url) return { error: 'The player did not request captions for this track.' };
  const full = new URL(url);
  full.searchParams.set('fmt', 'json3');
  full.searchParams.delete('tlang');
  const text = await (await fetch(full, { credentials: 'include' })).text();
  if (!text) return { error: 'YouTube sent empty captions.' };
  const data = JSON.parse(text);
  const segments = [];
  for (const event of data.events || []) {
    if (!event.segs) continue;
    const line = event.segs.map(s => s.utf8 || '').join('').replace(/\s+/g, ' ').trim();
    if (!line) continue;
    segments.push({ start: (event.tStartMs || 0) / 1000, duration: (event.dDurationMs || 0) / 1000, text: line });
  }
  return { segments };
}

async function pagePrepareFrames(options) {
  const player = document.getElementById('movie_player');
  const video = document.querySelector('video');
  try { player.setPlaybackQualityRange?.('hd1080', 'hd1080'); } catch { /* the player keeps its choice */ }
  player.pauseVideo?.();
  video.pause();
  const state = {
    wasMuted: player.isMuted?.(), last: null, cols: 4, rows: 4, slot: 0, sheetTimes: [],
    thumbW: 480, thumbH: 270, sheet: document.createElement('canvas'), full: document.createElement('canvas'), tiny: document.createElement('canvas'),
  };
  state.sheet.width = state.cols * state.thumbW;
  state.sheet.height = state.rows * state.thumbH;
  state.tiny.width = 32; state.tiny.height = 18;
  window.__ytLearn = state;
  window.__ytLearnFlush = () => {
    const s = window.__ytLearn;
    if (!s.slot) return null;
    const rowsUsed = Math.ceil(s.slot / s.cols);
    const out = document.createElement('canvas');
    out.width = s.sheet.width; out.height = rowsUsed * s.thumbH;
    out.getContext('2d').drawImage(s.sheet, 0, 0);
    const data = out.toDataURL('image/jpeg', 0.82);
    s.sheet.getContext('2d').clearRect(0, 0, s.sheet.width, s.sheet.height);
    s.slot = 0;
    const times = s.sheetTimes; s.sheetTimes = [];
    return { data, times };
  };
  window.__ytLearnGrab = async ({ t, dedupe, maxWidth, index }) => {
    const s = window.__ytLearn;
    const v = document.querySelector('video');
    const wait = ms => new Promise(resolve => setTimeout(resolve, ms));
    const p = document.getElementById('movie_player');
    // A hidden tab does not paint new video frames after a seek: every capture
    // would repeat the last picture. The caller brings the tab forward and retries.
    if (document.hidden) return { hidden: true };
    // YouTube may jump to the "continue watching" spot or resume by itself after
    // a seek, so the landing time is checked and the seek repeated if it drifted.
    for (let attempt = 0; attempt < 4; attempt++) {
      p.pauseVideo?.(); v.pause();
      await new Promise(resolve => {
        let finished = false;
        const done = () => { if (finished) return; finished = true; v.removeEventListener('seeked', done); resolve(); };
        v.addEventListener('seeked', done);
        if (attempt % 2) p.seekTo?.(t, true); else v.currentTime = t;
        setTimeout(done, 20000);
      });
      for (let i = 0; i < 60 && (v.readyState < 2 || !v.videoWidth); i++) await wait(100);
      if (Math.abs(v.currentTime - t) <= 1) break;
      await wait(300);
    }
    p.pauseVideo?.(); v.pause();
    await new Promise(resolve => (v.requestVideoFrameCallback ? (v.requestVideoFrameCallback(() => resolve()), setTimeout(resolve, 400)) : setTimeout(resolve, 150)));
    if (!v.videoWidth) return { error: 'no picture' };
    const scale = Math.min(1, maxWidth / v.videoWidth);
    s.full.width = Math.round(v.videoWidth * scale); s.full.height = Math.round(v.videoHeight * scale);
    s.full.getContext('2d').drawImage(v, 0, 0, s.full.width, s.full.height);
    const tctx = s.tiny.getContext('2d', { willReadFrequently: true });
    tctx.drawImage(s.full, 0, 0, 32, 18);
    const px = tctx.getImageData(0, 0, 32, 18).data;
    const sig = new Float32Array(32 * 18);
    let bright = 0;
    for (let i = 0; i < sig.length; i++) { sig[i] = (px[i * 4] * 0.299 + px[i * 4 + 1] * 0.587 + px[i * 4 + 2] * 0.114) / 255; bright += sig[i]; }
    bright /= sig.length;
    let diff = 1;
    if (s.last) { diff = 0; for (let i = 0; i < sig.length; i++) diff += Math.abs(sig[i] - s.last[i]); diff /= sig.length; }
    const actual = v.currentTime;
    if (diff < dedupe) return { kept: false, diff, actual, bright };
    s.last = sig;
    const data = s.full.toDataURL('image/jpeg', 0.88);
    // Thumbnail with the time burned in, onto the running 4x4 sheet.
    const ctx = s.sheet.getContext('2d');
    const x = (s.slot % s.cols) * s.thumbW, y = Math.floor(s.slot / s.cols) * s.thumbH;
    ctx.drawImage(s.full, x, y, s.thumbW, s.thumbH);
    const total = Math.floor(actual), h = Math.floor(total / 3600), m = Math.floor((total % 3600) / 60), sec = total % 60;
    const label = `#${index}  ${h ? `${h}:` : ''}${String(m).padStart(2, '0')}:${String(sec).padStart(2, '0')}`;
    ctx.font = 'bold 22px sans-serif';
    const w = ctx.measureText(label).width + 16;
    ctx.fillStyle = 'rgba(0,0,0,0.75)'; ctx.fillRect(x, y, w, 32);
    ctx.fillStyle = '#ffeb3b'; ctx.fillText(label, x + 8, y + 23);
    ctx.strokeStyle = '#000'; ctx.lineWidth = 2; ctx.strokeRect(x + 1, y + 1, s.thumbW - 2, s.thumbH - 2);
    s.sheetTimes.push({ index, t: actual });
    s.slot++;
    let sheet = null;
    if (s.slot === s.cols * s.rows) sheet = window.__ytLearnFlush();
    return { kept: true, diff, actual, bright, data, sheet, width: s.full.width, height: s.full.height };
  };
  return { ok: true, quality: player.getPlaybackQuality?.() || null };
}

function pageRestore() {
  const player = document.getElementById('movie_player');
  const state = window.__ytLearn;
  if (state) { if (state.wasMuted) player.mute?.(); else player.unMute?.(); }
  delete window.__ytLearn; delete window.__ytLearnGrab; delete window.__ytLearnFlush;
  return true;
}

// ---------- helpers ----------
const writeDataUrl = async (file, dataUrl) => {
  await mkdir(path.dirname(file), { recursive: true });
  await writeFile(file, Buffer.from(dataUrl.slice(dataUrl.indexOf(',') + 1), 'base64'));
};
const saidAt = (segments, t, half) => segments
  .filter(s => s.start <= t + half && s.start + Math.max(s.duration, 1) >= t - half)
  .map(s => s.text).join(' ').replace(/\s+/g, ' ').trim();

function chooseTrack(tracks, lang) {
  if (!tracks.length) return null;
  if (lang) return tracks.find(t => t.languageCode === lang && t.kind !== 'asr') || tracks.find(t => t.languageCode === lang) || null;
  const spoken = tracks.find(t => t.kind === 'asr')?.languageCode;
  return (spoken && tracks.find(t => t.languageCode === spoken && t.kind !== 'asr'))
    || tracks.find(t => t.kind === 'asr')
    || tracks.find(t => t.kind !== 'asr');
}

function transcriptMarkdown(meta, segments, track) {
  const lines = [`# Transcript: ${meta.title}`, '', `- Video: ${watchUrl}`, `- Channel: ${meta.author}`, `- Length: ${clock(meta.lengthSeconds)}`,
    `- Captions: ${track.name || track.languageCode} (${track.kind === 'asr' ? 'auto-generated: names, numbers and shortcuts may be misheard; check them against the frames' : 'written by the uploader'})`, ''];
  const chapters = meta.chapters.length ? meta.chapters : [{ start: 0, title: '' }];
  let chapterIndex = -1, block = [], blockStart = null;
  const flush = () => {
    if (!block.length) return;
    lines.push(`**[${clock(blockStart)}](https://youtu.be/${id}?t=${Math.floor(blockStart)})** ${block.join(' ').replace(/\s+/g, ' ').trim()}`, '');
    block = []; blockStart = null;
  };
  for (const segment of segments) {
    while (chapterIndex + 1 < chapters.length && segment.start >= chapters[chapterIndex + 1].start) {
      flush(); chapterIndex++;
      if (chapters[chapterIndex].title) lines.push(`## ${clock(chapters[chapterIndex].start)} ${chapters[chapterIndex].title}`, '');
    }
    if (blockStart === null) blockStart = segment.start;
    block.push(segment.text);
    if (segment.start - blockStart >= 30) flush();
  }
  flush();
  return lines.join('\n');
}

// ---------- main ----------
async function main() {
  const opened = await bridge.call('open', { url: watchUrl, newTab: true, background: true }, { timeoutMs: 90000 });
  tabId = opened.tabId;

  let state;
  const until = Date.now() + 45000;
  while (Date.now() < until) {
    state = await run(pageState, id).catch(() => null);
    if (state?.ready && !state.ad) break;
    if (state?.ad) await run(pageSkipAd).catch(() => null);
    await sleep(1000);
  }
  if (!state?.ready) throw new Error('BLOCKED: the YouTube player did not load in AdFree Browser.');
  if (state.playability && state.playability !== 'OK') {
    throw new Error(`BLOCKED: YouTube will not play this video here (${state.playability}${state.reason ? `: ${state.reason}` : ''}). A sign-in, age check or members-only video is the user's to open.`);
  }

  const meta = await run(pageMeta);
  const folderName = flags.out || `${new Date().toLocaleDateString('sv-SE')}_yt-learn-${slug(meta.title)}`;
  const base = path.isAbsolute(folderName) ? folderName : path.join(root, 'workspace', folderName);
  const dir = path.join(base, id);
  await mkdir(dir, { recursive: true });
  await writeFile(path.join(dir, 'meta.json'), JSON.stringify({ ...meta, url: watchUrl, watchedAt: new Date().toISOString() }, null, 1));
  console.log(`[meta] ${meta.title} — ${meta.author} — ${clock(meta.lengthSeconds)} — ${meta.chapters.length} chapters — ${meta.captionTracks.length} caption tracks`);

  // Transcript (kept if already saved, so a range pass does not fetch it again).
  let segments = [];
  const transcriptFile = path.join(dir, 'transcript.json');
  let transcriptNote = 'none';
  if (existsSync(transcriptFile) && !flags.lang) {
    segments = JSON.parse(await readFile(transcriptFile, 'utf8')).segments || [];
    transcriptNote = 'reused';
  } else if (!flags['no-transcript']) {
    const track = chooseTrack(meta.captionTracks, flags.lang);
    if (!track) {
      transcriptNote = 'missing';
      console.log('[transcript] this video has no captions. Speech needs Whisper in Google Colab (colab-ai-setup); frames still work.');
    } else {
      let result = await run(pageTranscript, track, 60000);
      if (result?.error) {
        // A background tab does not play, so the player never asks for the
        // captions. Bring the tab forward once, try again, give the user's tab back.
        const before = (await bridge.call('tabs').catch(() => [])).find(item => item.active);
        await bridge.call('tab_select', { tabId });
        await sleep(1500);
        result = await run(pageTranscript, track, 60000);
        if (before && before.tabId !== tabId) await bridge.call('tab_select', { tabId: before.tabId }).catch(() => {});
      }
      if (result?.error) { transcriptNote = 'failed'; console.log(`[transcript] ${result.error}`); }
      else {
        segments = result.segments;
        await writeFile(transcriptFile, JSON.stringify({ track, segments }, null, 1));
        await writeFile(path.join(dir, 'transcript.md'), transcriptMarkdown(meta, segments, track));
        transcriptNote = `${track.languageCode}${track.kind === 'asr' ? ' (auto)' : ''}`;
        console.log(`[transcript] ${segments.length} lines, ${track.languageCode}${track.kind === 'asr' ? ' auto-generated' : ''}`);
      }
    }
  }

  // Frames.
  const frames = [];
  const sheets = [];
  const ranged = from !== undefined || to !== undefined;
  const start = Math.max(0, from ?? 0);
  const end = Math.min(meta.lengthSeconds || Infinity, to ?? meta.lengthSeconds);
  const step = flags.step !== undefined ? Number(flags.step)
    : ranged ? 1 : Math.max(2, Math.min(10, Math.round((meta.lengthSeconds || 300) / 150)));
  const tag = ranged ? `-${fileClock(start)}-${fileClock(end)}` : '';
  const framesDir = path.join(dir, `frames${tag}`);
  const sheetsDir = path.join(dir, `sheets${tag}`);
  if (!flags['no-frames'] && meta.lengthSeconds) {
    // A repeated pass of the same range replaces its own earlier output only.
    await rm(framesDir, { recursive: true, force: true });
    await rm(sheetsDir, { recursive: true, force: true });
    await run(pagePrepareFrames, {});
    console.log(`[frames] ${clock(start)}–${clock(end)} every ${step}s, near-duplicates under ${dedupe} dropped`);
    // Video frames are painted only while the tab is visible, so the tab comes
    // to the front for this part and the user's tab is given back afterwards.
    const before = (await bridge.call('tabs').catch(() => [])).find(item => item.active);
    await bridge.call('tab_select', { tabId });
    let index = 0;
    const times = [];
    for (let t = start; t < end; t += step) times.push(Math.round(t * 1000) / 1000);
    if (!times.length || end - times[times.length - 1] > step / 2) times.push(Math.max(start, end - 0.5));
    for (const t of times) {
      let shot;
      for (let attempt = 0; attempt < 3; attempt++) {
        shot = await run(async a => window.__ytLearnGrab(a), { t, dedupe, maxWidth, index: index + 1 }, 60000);
        if (!shot?.hidden) break;
        await bridge.call('tab_select', { tabId });
        await sleep(800);
      }
      if (shot?.hidden) throw new Error('BLOCKED: the AdFree Browser window is minimized or covered, so the video does not paint frames. Leave it visible on screen and run again.');
      if (shot?.error) { console.log(`[frames] ${clock(t)}: ${shot.error}`); continue; }
      if (Math.abs(shot.actual - t) > Math.max(1.5, step / 2)) console.log(`[frames] wanted ${clock(t)} but the player stayed at ${clock(shot.actual)}`);
      if (shot.kept) {
        index++;
        if (index === 1) console.log(`[frames] picture ${shot.width}x${shot.height}`);
        const file = path.join(framesDir, `${String(index).padStart(4, '0')}_${fileClock(shot.actual)}.jpg`);
        await writeDataUrl(file, shot.data);
        frames.push({ index, t: Math.round(shot.actual * 100) / 100, time: clock(shot.actual), link: `https://youtu.be/${id}?t=${Math.floor(shot.actual)}`, file: path.relative(dir, file).replaceAll('\\', '/'), sheet: null, change: Math.round(shot.diff * 1000) / 1000, said: saidAt(segments, shot.actual, step / 2) });
      }
      if (shot.sheet) sheets.push(shot.sheet);
      if (times.indexOf(t) % 20 === 19) process.stdout.write(`[frames] ${clock(t)} / ${clock(end)}, kept ${index}\n`);
    }
    const last = await run(() => window.__ytLearnFlush());
    if (last) sheets.push(last);
    await run(pageRestore);
    if (before && before.tabId !== tabId) await bridge.call('tab_select', { tabId: before.tabId }).catch(() => {});
    for (let i = 0; i < sheets.length; i++) {
      const file = path.join(sheetsDir, `sheet-${String(i + 1).padStart(2, '0')}.jpg`);
      await writeDataUrl(file, sheets[i].data);
      for (const { index: n } of sheets[i].times) { const f = frames.find(x => x.index === n); if (f) f.sheet = path.relative(dir, file).replaceAll('\\', '/'); }
    }
    await writeFile(path.join(dir, `frames${tag}.json`), JSON.stringify({ videoId: id, from: start, to: end, step, dedupe, frames }, null, 1));
    console.log(`[frames] kept ${frames.length} of ${times.length} samples, ${sheets.length} sheets`);
  }

  // Reading order for the agent.
  const sheetRows = sheets.map((s, i) => `| sheets${tag}/sheet-${String(i + 1).padStart(2, '0')}.jpg | ${clock(s.times[0].t)}–${clock(s.times[s.times.length - 1].t)} | #${s.times[0].index}–#${s.times[s.times.length - 1].index} |`);
  const watch = [
    `# Watch: ${meta.title}`, '',
    `- Video: ${watchUrl}`, `- Channel: ${meta.author}${meta.publishDate ? ` · published ${meta.publishDate}` : ''}`, `- Length: ${clock(meta.lengthSeconds)}`,
    `- Transcript: ${transcriptNote === 'none' || transcriptNote === 'missing' || transcriptNote === 'failed' ? transcriptNote : 'transcript.md (' + transcriptNote + ')'}`, '',
    '## Chapters', '', ...(meta.chapters.length ? meta.chapters.map(c => `- [${clock(c.start)}](https://youtu.be/${id}?t=${c.start}) ${c.title}`) : ['- none in the video data']), '',
    `## Frames${ranged ? ` ${clock(start)}–${clock(end)}` : ''}`, '',
    frames.length ? `${frames.length} frames every ${step}s in frames${tag}/, details in frames${tag}.json (time, link, what was said).` : 'No frames in this pass.', '',
    ...(sheetRows.length ? ['| Sheet | Time | Frames |', '| --- | --- | --- |', ...sheetRows, ''] : []),
    '## Reading order', '',
    '1. meta.json description and the chapters above.',
    '2. transcript.md from start to end.',
    '3. Every sheet in order; open a full frame when a value, menu, shortcut or curve has to be read exactly.',
    '4. A fast or unclear moment: run again with --from/--to and --step 0.5 (or less).', '',
  ].join('\n');
  await writeFile(path.join(dir, ranged ? `watch${tag}.md` : 'watch.md'), watch);
  console.log(`[done] ${path.relative(root, dir)}`);
}

try {
  await main();
} catch (error) {
  console.error(error.message || error);
  process.exitCode = 1;
} finally {
  if (tabId !== undefined && !flags['keep-tab']) await bridge.call('tab_close', { tabId }).catch(() => {});
}
