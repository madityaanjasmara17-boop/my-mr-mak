import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { randomUUID } from 'node:crypto';

const LIMIT = 60000;
const clip = (text, max) => { const value = String(text || '').replace(/\r/g, '').trim(); return value.length > max ? `${value.slice(0, max)} …[cut]` : value; };
const sameFolder = (a, b) => process.platform === 'win32' ? path.resolve(a).toLowerCase() === path.resolve(b).toLowerCase() : path.resolve(a) === path.resolve(b);

// The chat a new chat continues from: the latest one in its group, otherwise the
// latest one in the same folder. Only chats with a readable conversation count.
export function previousChat(sessions, { group, cwd, exclude } = {}) {
  const candidates = sessions.filter(item => item.id !== exclude && ['claude', 'codex'].includes(item.agent) && item.nativeId && item.hasConversation);
  const latest = items => items.sort((a, b) => String(b.updatedAt).localeCompare(String(a.updatedAt)))[0] || null;
  return (group && latest(candidates.filter(item => item.group === group))) || (cwd && latest(candidates.filter(item => sameFolder(item.cwd, cwd)))) || null;
}

// Writes the previous chat's conversation, newest messages kept, to
// inbox/handoffs. The service builds it from the CLI transcript, so the new
// chat reads one bounded file instead of exploring the repository.
export async function writeDigest({ repo, session, transcripts, card }) {
  const { supported, messages = [], truncated } = await transcripts.read(session);
  if (!supported || !messages.length) return null;
  const lines = [];
  for (const message of messages) {
    if (message.role === 'system') continue;
    const text = clip(message.text, message.role === 'user' ? 1200 : 2000);
    if (text) lines.push(`### ${message.role === 'user' ? 'User' : 'Agent'}${message.at ? ` · ${message.at.slice(0, 16).replace('T', ' ')}` : ''}\n\n${text}\n`);
  }
  // Drop the oldest messages first when the conversation is long.
  let body = lines.join('\n');
  while (body.length > LIMIT && lines.length > 4) { lines.shift(); body = `…older messages left out…\n\n${lines.join('\n')}`; }
  const now = new Date(), folder = path.join(repo, 'inbox', 'handoffs');
  await mkdir(folder, { recursive: true });
  const name = (session.name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'chat').slice(0, 50);
  const file = path.join(folder, `${now.toISOString().slice(0, 10)}-digest-${name}-${randomUUID().slice(0, 8)}.md`);
  const header = [
    `# Previous chat: ${session.name}`, '',
    `- Agent: ${session.agent} · folder: ${session.cwd}${session.group ? ` · group: ${session.group}` : ''}`,
    `- Last active: ${session.updatedAt || session.createdAt}${truncated ? ' · long chat, only its latest part is included' : ''}`,
    card ? `- Workspace card: ${card.folder} · execution plan: ${card.plan?.path || 'missing'} · execution log: ${card.log || 'missing'}` : '- Workspace card: none linked yet',
    '', '---', '',
  ].join('\n');
  await writeFile(file, `${header}${body}\n`, 'utf8');
  return file;
}

// The first message of a new chat. One line, no double quotes: it is passed to
// the CLI as an argument (see initialPromptArgument).
export function briefPrompt({ digest, previous, card, repo }) {
  const name = previous.name.replace(/"/g, "'");
  const plan = card?.plan?.path ? path.join(repo, card.plan.path) : null;
  return [
    'Mr. Mak start rule: do not explore or read other files now.',
    `Read only the digest of the previous chat '${name}': \`${digest}\`${plan ? ` and the execution plan \`${plan}\`` : ''}.`,
    'Reply in the user language with at most 6 short lines: what that chat did, where it stopped, and the next step.',
    `Then wait for my task. For all work follow \`${path.join(repo, 'processes', 'mandatory-workflow.md')}\`.`,
  ].join(' ');
}
