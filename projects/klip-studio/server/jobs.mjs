// Background jobs. Lanes keep heavy work from competing: 'ai' runs one at a time,
// 'render' two at a time, 'media' (thumbs/proxies) two at a time.
import { EventEmitter } from 'node:events';

export const jobEvents = new EventEmitter();
const jobs = new Map();
const LANES = { ai: 1, render: 2, media: 2 };
const running = { ai: 0, render: 0, media: 0 };
const waiting = { ai: [], render: [], media: [] };
let seq = 0;

export function listJobs(all = false) {
  return [...jobs.values()].filter((j) => all || j.status === 'queued' || j.status === 'running' || Date.now() - j.ended < 120000)
    .map(pub);
}
export const getJob = (id) => (jobs.get(id) ? pub(jobs.get(id)) : null);
const pub = (j) => ({ id: j.id, kind: j.kind, label: j.label, actor: j.actor, lane: j.lane, status: j.status, progress: j.progress, msg: j.msg, error: j.error, result: j.result, started: j.started, ended: j.ended });

/** fn(job) receives job.{setProgress(p,msg), signal, id}; return value becomes job.result */
export function startJob({ kind, label, actor = 'user', lane = 'ai' }, fn) {
  const id = 'j' + (++seq);
  const ac = new AbortController();
  const job = {
    id, kind, label, actor, lane, status: 'queued', progress: 0, msg: '', signal: ac.signal, ac, ended: 0,
    setProgress(p, msg) { job.progress = Math.round(p * 1000) / 1000; if (msg) job.msg = msg; emit(job); },
  };
  let resolve; job.done = new Promise((r) => (resolve = r));
  job.run = async () => {
    job.status = 'running'; job.started = Date.now(); running[lane]++; emit(job);
    try { job.result = await fn(job); job.status = ac.signal.aborted ? 'cancelled' : 'done'; job.progress = 1; }
    catch (e) { job.status = ac.signal.aborted ? 'cancelled' : 'error'; job.error = e.message; }
    job.ended = Date.now(); running[lane]--; emit(job); resolve(pub(job)); pump(lane);
  };
  jobs.set(id, job);
  waiting[lane].push(job); emit(job); pump(lane);
  return job;
}

function pump(lane) {
  while (running[lane] < LANES[lane] && waiting[lane].length) {
    const j = waiting[lane].shift();
    if (j.ac.signal.aborted) { j.status = 'cancelled'; j.ended = Date.now(); emit(j); continue; }
    j.run();
  }
}

export function cancelJob(id) {
  const j = jobs.get(id); if (!j) return false;
  j.ac.abort();
  if (j.status === 'queued') { j.status = 'cancelled'; j.ended = Date.now(); emit(j); }
  return true;
}

export async function waitJob(id, timeoutMs = 600000) {
  const j = jobs.get(id); if (!j) throw new Error('job tidak ada');
  return Promise.race([j.done, new Promise((r) => setTimeout(() => r(pub(j)), timeoutMs))]);
}

let lastEmit = 0;
function emit(j) {
  const now = Date.now();
  if (j.status === 'running' && now - lastEmit < 150) return;
  lastEmit = now;
  jobEvents.emit('job', pub(j));
}
