// Export + media preparation jobs.
import { getProject, applyBatch } from './store.mjs';
import { startJob } from './jobs.mjs';
import { exportVideo } from './render.mjs';
import { makeThumbs, makeWave, makeProxy, needsProxy } from './media.mjs';
import { RES_LABEL } from '../shared/core.mjs';

export function exportJob(opts = {}) {
  const p = structuredClone(getProject()); // snapshot: later edits don't change a running export
  return startJob({ kind: 'export', label: `Export ${RES_LABEL[opts.res] || opts.res || 'Asli'} ${opts.format || 'mp4'}`, actor: opts.actor || 'user', lane: 'render' }, async (job) => {
    try { return await exportVideo(p, opts, { onProgress: (x) => job.setProgress(x, `${Math.round(x * 100)}%`), signal: job.signal }); }
    catch (e) {
      if (opts.encoder && opts.encoder !== 'cpu' && !job.signal.aborted) { // hardware encoder missing → CPU
        job.setProgress(0, 'encoder hardware gagal, pakai CPU');
        return exportVideo(p, { ...opts, encoder: 'cpu' }, { onProgress: (x) => job.setProgress(x), signal: job.signal });
      }
      throw e;
    }
  });
}

// Thumbnails, waveform and (for heavy/odd codecs) a 540p preview proxy.
export function prepareMedia(mediaId) {
  const p = getProject(); const m = p.media[mediaId]; if (!m) return;
  startJob({ kind: 'media', label: `Siapkan ${m.name}`, actor: 'system', lane: 'media' }, async (job) => {
    const t = await makeThumbs(m).catch(() => null);
    const w = await makeWave(m).catch(() => null);
    const patch = { thumbs: !!t, wave: !!w };
    if (m.thumbN) patch.thumbN = m.thumbN; else if (t && m.type === 'video') patch.thumbN = Math.max(1, Math.min(40, Math.ceil(m.dur / 1.5)));
    if (needsProxy(m)) { job.setProgress(0.2, 'membuat proxy pratinjau'); await makeProxy(m, { onProgress: (x) => job.setProgress(0.2 + 0.8 * x), signal: job.signal }); patch.proxy = true; }
    if (getProject() === p && p.media[mediaId]) await applyBatch([{ op: 'set', id: mediaId, ...patch }], 'system', { undoable: false, label: 'media siap' });
  });
}
