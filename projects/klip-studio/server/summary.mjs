// Compact, token-efficient text view of the project (for the MCP agent).
import { projectDuration } from '../shared/core.mjs';
import { getLocks } from './store.mjs';
import { listJobs } from './jobs.mjs';

const n2 = (x) => (Math.round(x * 100) / 100).toString();
const SKIP = new Set(['id', 'trackId', 'start', 'dur', 'kind', 'mediaId', 'text', 'words']);

function clipLine(c, full) {
  const extra = {};
  for (const [k, v] of Object.entries(c)) if (!SKIP.has(k)) extra[k] = v;
  let s = `${c.id} ${n2(c.start)}-${n2(c.start + c.dur)}`;
  if (c.mediaId) s += ` ${c.mediaId}`;
  if (c.kind !== 'video' && c.kind !== 'text' && c.kind !== 'audio') s += ` ${c.kind}`;
  if (c.text != null) { const t = String(c.text).replace(/\n/g, '⏎'); s += ` "${full || t.length <= 40 ? t : t.slice(0, 38) + '…'}"`; }
  if (c.words && full) s += ` words:${c.words.length}`;
  const j = JSON.stringify(extra);
  if (j !== '{}') s += ' ' + j.replace(/"(\w+)":/g, '$1:');
  return s;
}

export function summary(p, { detail } = {}) {
  const st = p.settings; const want = new Set(Array.isArray(detail) ? detail : []);
  const all = detail === 'all';
  const L = [`P ${p.id} "${st.name}" rev ${p.rev} ${st.w}x${st.h}@${st.fps} bg${st.bg} dur ${n2(projectDuration(p))}s`];
  const media = Object.values(p.media);
  if (media.length) L.push('media: ' + media.map((m) => `${m.id} ${m.name} ${m.type}${m.dur ? ' ' + n2(m.dur) + 's' : ''}${m.w ? ` ${m.w}x${m.h}` : ''}${m.audio ? ' aud' : ''}`).join(' | '));
  L.push('tracks (bawah→atas):');
  for (const t of p.tracks) {
    const cl = Object.values(p.clips).filter((c) => c.trackId === t.id).sort((a, b) => a.start - b.start);
    const flags = ['main', 'muted', 'hidden', 'locked', 'subtitle'].filter((k) => t[k]).join(',');
    let head = ` ${t.id} ${t.type} "${t.name}"${flags ? ' [' + flags + ']' : ''}${t.style ? ' style' + JSON.stringify(t.style).replace(/"(\w+)":/g, '$1:') : ''}${t.volume != null && t.volume !== 1 ? ' vol' + t.volume : ''}`;
    const full = all || want.has(t.id);
    if (cl.length > 8 && !full) {
      L.push(`${head} ${cl.length} klip (detail:["${t.id}"] utk semua):`);
      for (const c of cl.slice(0, 3)) L.push('   ' + clipLine(c, want.has(c.id)));
      L.push('   …');
      for (const c of cl.filter((c) => want.has(c.id))) L.push('   ' + clipLine(c, true));
    } else {
      L.push(head + (cl.length ? ':' : ' (kosong)'));
      for (const c of cl) L.push('   ' + clipLine(c, full || want.has(c.id)));
    }
  }
  if (p.markers?.length) L.push(`markers: ${p.markers.length > 20 && !all ? p.markers.slice(0, 20).map((m) => n2(m.t)).join(',') + '…(' + p.markers.length + ')' : p.markers.map((m) => n2(m.t) + (m.label ? ':' + m.label : '')).join(',')}`);
  const locks = Object.entries(getLocks());
  if (locks.length) L.push('locks: ' + locks.map(([k, v]) => `${k} by ${v.actor} (${v.reason}, job ${v.owner})`).join('; '));
  const jobs = listJobs().filter((j) => j.status === 'running' || j.status === 'queued');
  if (jobs.length) L.push('jobs: ' + jobs.map((j) => `${j.id} ${j.kind} ${j.status} ${Math.round(j.progress * 100)}% ${j.msg || ''}`).join('; '));
  return L.join('\n');
}
