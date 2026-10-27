import path from 'node:path';
import { randomUUID } from 'node:crypto';
import { readPrompt } from './terminal-prompt.mjs';

export const GUARD_MINUTES = [0, 60, 120, 180, 240, 300, 360, 480];
const MAX_NUDGES = 150;
const IDLE_NUDGE = 3 * 60 * 1000;
const BLOCKED = /^\s*\**BLOCKED\**\s*:\s*(.+)$/im;
const supported = agent => ['claude', 'codex'].includes(agent);

export const guardElapsed = (guard, now = Date.now()) => !guard ? 0 : (guard.workedMs || 0) + (guard.status === 'active' && guard.activeSince ? Math.max(0, now - Date.parse(guard.activeSince)) : 0);
const minutes = ms => Math.floor(ms / 60000);

// A minimum working time for a chat. While it runs, an agent that ends its turn
// early is told to continue with the next item of the project's execution plan.
// It stops for a reply that starts with "BLOCKED:" (no credits, a sign-in, a
// captcha, a missing permission), for Ctrl+C, and when the time is reached.
// It also hands a chat over to a fresh one when its context window is nearly full.
export class WorkGuard {
  constructor({ repo, sessions, transcripts, handoffs, settings, card }) {
    Object.assign(this, { repo, sessions, transcripts, handoffs, settings, card });
    this.seen = new Map();
    this.pending = new Set();
  }

  start() {
    const now = new Date().toISOString();
    // Time while Mr. Mak was closed does not count as work.
    for (const session of this.sessions.items.values()) {
      const guard = session.workGuard;
      if (guard?.status === 'active') guard.activeSince = now;
      this.seen.set(session.id, { activity: session.activity, completionVersion: session.completionVersion });
    }
    this.listener = session => this.observe(session);
    this.sessions.on('session', this.listener);
    this.timer = setInterval(() => this.tick().catch(() => {}), 60000);
    this.timer.unref?.();
    return this;
  }
  close() { clearInterval(this.timer); if (this.listener) this.sessions.off('session', this.listener); }

  write(session, value) {
    session.workGuard = value ? { ...session.workGuard, ...value, updatedAt: new Date().toISOString() } : null;
    this.sessions.changed(session);
    return session.workGuard;
  }
  // Moves the running time into workedMs before a status change.
  settle(session, status, extra = {}) {
    const guard = session.workGuard;
    if (!guard) return null;
    return this.write(session, { ...extra, status, workedMs: guardElapsed(guard), activeSince: status === 'active' ? new Date().toISOString() : null });
  }

  // minutes 0 turns the guard off. A new chat with a first briefing message
  // stays armed until the user's own task starts its next turn.
  set(id, value, { brief = false, active = false, workedMs = 0 } = {}) {
    const session = this.sessions.get(id);
    const count = Number(value);
    if (!Number.isInteger(count) || count < 0 || count > 24 * 60) throw Object.assign(new Error('Choose a work time between 0 and 24 hours.'), { status: 400 });
    if (!count) { this.write(session, null); return null; }
    if (!supported(session.agent)) throw Object.assign(new Error('The work guard is available for Claude Code and Codex chats.'), { status: 400 });
    const running = session.workGuard && ['active', 'paused', 'armed'].includes(session.workGuard.status);
    if (running) return this.write(session, { minutes: count });
    const status = active || session.activity === 'working' ? 'active' : 'armed';
    return this.write(session, { minutes: count, status, workedMs, activeSince: status === 'active' ? new Date().toISOString() : null, brief: brief && status === 'armed', nudges: 0, reason: null, startedAt: new Date().toISOString() });
  }
  pause(id) { const session = this.sessions.get(id); if (session.workGuard?.status === 'active') this.settle(session, 'paused', { reason: 'Paused by you.' }); return session.workGuard; }
  resume(id) {
    const session = this.sessions.get(id), guard = session.workGuard;
    if (!guard) throw Object.assign(new Error('Set a work time first.'), { status: 400 });
    if (guard.status === 'active') return guard;
    this.settle(session, 'active', { reason: null, brief: false, nudges: guard.status === 'stopped' ? 0 : guard.nudges });
    // Continue right away when the agent is waiting.
    if (session.process && session.activity === 'idle') this.evaluate(session.id, 'resume').catch(() => {});
    return session.workGuard;
  }

  observe(publicSession) {
    const previous = this.seen.get(publicSession.id) || { activity: 'idle', completionVersion: publicSession.completionVersion };
    this.seen.set(publicSession.id, { activity: publicSession.activity, completionVersion: publicSession.completionVersion });
    let session;
    try { session = this.sessions.get(publicSession.id); } catch { return; }
    const guard = session.workGuard;
    if (guard?.status === 'armed' && !guard.brief && publicSession.activity === 'working' && previous.activity !== 'working') this.settle(session, 'active');
    if (publicSession.completionVersion > previous.completionVersion) { this.completed(session.id); return; }
    // A turn that ends without an answer was interrupted by the user.
    if (guard?.status === 'active' && previous.activity === 'working' && publicSession.activity === 'idle' && !this.pending.has(session.id)) this.settle(session, 'paused', { reason: 'Interrupted. Resume when you are ready.' });
    if (guard?.status === 'active' && ['exited', 'stopped'].includes(publicSession.status) && !this.sessions.closed) this.settle(session, 'paused', { reason: 'The chat stopped. Reconnect it and resume.' });
  }

  completed(id) {
    // The CLI writes the reply to its transcript just after the turn event.
    const timer = setTimeout(() => this.evaluate(id, 'completed').catch(() => {}), 1500);
    timer.unref?.();
  }

  async tick() {
    const now = Date.now();
    for (const session of this.sessions.items.values()) {
      const guard = session.workGuard;
      if (guard?.status !== 'active' || !session.process || session.activity !== 'idle') continue;
      const last = Math.max(Date.parse(guard.lastNudgeAt || 0), Date.parse(session.lastOutputAt || 0), Date.parse(session.lastInputAt || 0));
      if (now - last >= IDLE_NUDGE) await this.evaluate(session.id, 'idle').catch(() => {});
    }
  }

  async evaluate(id, reason) {
    if (this.pending.has(id)) return;
    this.pending.add(id);
    try { await this.decide(id, reason); } finally { this.pending.delete(id); }
  }

  async decide(id, reason) {
    let session;
    try { session = this.sessions.get(id); } catch { return; }
    if (!supported(session.agent) || !session.process || session.activity === 'working') return;
    const job = this.handoffs.state(id);
    if (['summarizing', 'opening'].includes(job?.status)) return;
    const value = await this.transcripts.read(session);
    const guard = session.workGuard;
    if (guard?.brief && reason === 'completed') { this.write(session, { brief: false }); return; }

    // Context window nearly full: summarize and continue in a fresh chat.
    const threshold = this.settings().autoHandoffPercent ?? 70;
    if (threshold > 0 && value.context?.percent >= threshold && !job) {
      const carry = guard && ['active', 'armed'].includes(guard.status) ? { minutes: Math.max(1, Math.ceil(guard.minutes - minutes(guardElapsed(guard)))), active: guard.status === 'active' } : null;
      if (guard) this.settle(session, 'handed-off', { reason: `Context ${value.context.percent}% full; continued in a fresh chat.` });
      this.notice(session, `${session.name}: context ${value.context.percent}% full. Writing a handoff and opening a fresh chat.`);
      this.handoffs.start(id, { carry });
      return;
    }
    if (guard?.status !== 'active') return;

    const last = [...(value.messages || [])].reverse().find(item => item.role === 'assistant')?.text || '';
    const blocked = BLOCKED.exec(last);
    if (blocked && reason !== 'resume') {
      this.settle(session, 'blocked', { reason: blocked[1].trim().slice(0, 300) });
      this.sessions.attend(id, `Blocked — ${blocked[1].trim().slice(0, 200)}`);
      return;
    }
    const elapsed = guardElapsed(guard);
    if (elapsed >= guard.minutes * 60000) {
      this.settle(session, 'done', { reason: `Worked ${minutes(elapsed)} of ${guard.minutes} minutes.` });
      this.notice(session, `${session.name}: work guard finished after ${minutes(elapsed)} minutes.`);
      return;
    }
    if ((guard.nudges || 0) >= MAX_NUDGES) { this.settle(session, 'stopped', { reason: `Stopped after ${MAX_NUDGES} reminders. Resume to continue.` }); return; }
    // A permission prompt or a question menu is the user's to answer.
    if (await readPrompt(this.sessions, id).catch(() => null)) return;
    const text = await this.message(session, elapsed);
    try { this.sessions.input(id, text, { coordinator: true, submit: true }); }
    catch { return; } // The user is typing; the next idle check retries.
    this.write(session, { nudges: (guard.nudges || 0) + 1, lastNudgeAt: new Date().toISOString() });
  }

  async message(session, elapsed) {
    const guard = session.workGuard;
    const card = await this.card(session).catch(() => null);
    const left = guard.minutes - minutes(elapsed);
    const lines = [
      `[Mr. Mak work guard] ${minutes(elapsed)} of ${guard.minutes} minutes worked, ${left} left. The work is not finished: do not stop and do not report it as done.`,
    ];
    if (card) {
      const absolute = relative => path.join(this.repo, relative);
      if (card.missing.length || card.unfinished.length) lines.push(`Workspace card ${absolute(card.folder)} still needs: ${[...card.missing, ...card.unfinished].join(', ')}. Create or finish these first (processes/mandatory-workflow.md).`);
      if (card.plan) lines.push(`Execution plan ${absolute(card.plan.path)}: ${card.plan.done}/${card.plan.total} done.${card.plan.next ? ` Next unchecked item: ${card.plan.next}.` : ''}`);
      if (card.log) lines.push(`Add an entry to the execution log ${absolute(card.log)} after each finished item.`);
    } else lines.push('Open this project\'s execution plan and execution log (the 5 workflow documents in its Workspace card; create them now if they do not exist).');
    lines.push(
      'Continue with the next unchecked item now. When every item is ticked, do a verification pass: run and playtest the game or tests, compare the result with the GDD, fix every bug and raise quality, and log what you checked.',
      'Stop only for a real blocker that needs me (generation credits or tokens used up, a sign-in, a captcha, a missing permission). Do not look for alternatives in that case: reply with one line starting with BLOCKED: and a short reason.',
    );
    return lines.join('\n');
  }

  notice(session, text) {
    this.sessions.emit('notice', { id: randomUUID(), sessionId: session.id, name: session.name, kind: 'work-guard', text, at: new Date().toISOString() });
  }
}
