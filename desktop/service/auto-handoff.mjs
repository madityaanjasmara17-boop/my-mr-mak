import { randomUUID } from 'node:crypto';

const BLOCKED = /^\s*\**BLOCKED\**\s*:\s*(.+)$/im;

// After each finished turn of a Claude Code or Codex chat: when its context
// window passes the configured share, the chat writes a handoff and continues
// in a fresh chat; a reply that starts with "BLOCKED:" alerts the user.
export class AutoHandoff {
  constructor({ sessions, transcripts, handoffs, settings }) {
    Object.assign(this, { sessions, transcripts, handoffs, settings });
    this.seen = new Map();
    this.pending = new Set();
  }

  start() {
    for (const session of this.sessions.items.values()) this.seen.set(session.id, session.completionVersion);
    this.listener = session => {
      const previous = this.seen.get(session.id) ?? session.completionVersion;
      this.seen.set(session.id, session.completionVersion);
      // The CLI writes the reply to its transcript just after the turn event.
      if (session.completionVersion > previous) { const timer = setTimeout(() => this.evaluate(session.id).catch(() => {}), 1500); timer.unref?.(); }
    };
    this.sessions.on('session', this.listener);
    return this;
  }
  close() { if (this.listener) this.sessions.off('session', this.listener); }

  async evaluate(id) {
    if (this.pending.has(id)) return;
    this.pending.add(id);
    try { await this.decide(id); } finally { this.pending.delete(id); }
  }

  async decide(id) {
    let session;
    try { session = this.sessions.get(id); } catch { return; }
    if (!['claude', 'codex'].includes(session.agent) || !session.process || session.activity === 'working') return;
    const job = this.handoffs.state(id);
    if (['summarizing', 'opening'].includes(job?.status)) return;
    const value = await this.transcripts.read(session);
    const threshold = this.settings().autoHandoffPercent ?? 70;
    if (threshold > 0 && value.context?.percent >= threshold && !job) {
      this.sessions.emit('notice', { id: randomUUID(), sessionId: id, name: session.name, kind: 'handoff', text: `${session.name}: context ${value.context.percent}% full. Writing a handoff and opening a fresh chat.`, at: new Date().toISOString() });
      this.handoffs.start(id);
      return;
    }
    const last = [...(value.messages || [])].reverse().find(item => item.role === 'assistant')?.text || '';
    const blocked = BLOCKED.exec(last);
    if (blocked) this.sessions.attend(id, `Blocked — ${blocked[1].trim().slice(0, 200)}`);
  }
}
