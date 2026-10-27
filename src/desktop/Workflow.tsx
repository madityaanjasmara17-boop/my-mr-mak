import { useEffect, useRef, useState } from 'react'
import { api, onServiceEvent, reportError, useDesktop, windowAction } from './client'
import type { ApiKey, CardCheck, ChatSession, ContextUsage, WorkGuard } from './types'
import type { WorkspaceEntity } from '../types'
import { Icon } from './Icons'
import { groupCounts, groupNames } from './chatOrder'
import { guardElapsed, workTimes } from './workGuard'
import './workflow.css'

const shortTime = (minutes: number) => minutes >= 60 ? `${Math.floor(minutes / 60)}h${minutes % 60 ? ` ${minutes % 60}m` : ''}` : `${minutes}m`
const statusText: Record<WorkGuard['status'], string> = {
  armed: 'Starts with your first task', active: 'Working', paused: 'Paused', blocked: 'Blocked', done: 'Finished', 'handed-off': 'Continued in a fresh chat', stopped: 'Stopped',
}

/** The minimum working time of a chat: elapsed against the target, with pause, resume and change. */
export function WorkGuardChip({ session }: { session: ChatSession }) {
  const [open, setOpen] = useState(false)
  const [, tick] = useState(0)
  const box = useRef<HTMLDivElement>(null)
  const guard = session.workGuard
  useEffect(() => { if (guard?.status !== 'active') return; const timer = window.setInterval(() => tick(value => value + 1), 30000); return () => window.clearInterval(timer) }, [guard?.status])
  useEffect(() => {
    if (!open) return
    const close = (event: PointerEvent) => { if (!box.current?.contains(event.target as Node)) setOpen(false) }
    window.addEventListener('pointerdown', close)
    return () => window.removeEventListener('pointerdown', close)
  }, [open])
  if (!['claude', 'codex'].includes(session.agent)) return null
  const send = (data: object) => api(`/sessions/${session.id}/guard`, data).catch(reportError)
  const worked = guard ? Math.floor(guardElapsed(guard) / 60000) : 0
  const percent = guard ? Math.min(100, Math.round(worked / guard.minutes * 100)) : 0
  return <div className="guard" ref={box}>
    <button className={`guard-chip ${guard ? guard.status : 'off'}`} onClick={() => setOpen(value => !value)} title={guard ? `${statusText[guard.status]} · ${worked} of ${guard.minutes} minutes${guard.reason ? `\n${guard.reason}` : ''}` : 'Minimum work time: off'} aria-label="Minimum work time">
      <Icon name="history" size={13} />{guard ? <><span>{shortTime(worked)} / {shortTime(guard.minutes)}</span><i style={{ width: `${percent}%` }} /></> : <span>Work time</span>}
    </button>
    {open && <div className="guard-menu" role="dialog" aria-label="Minimum work time">
      <strong>Minimum work time</strong>
      <p>While it runs, an agent that stops early is told to continue with the next item of the execution plan. It stops for a reply starting with BLOCKED: (credits used up, a sign-in, a captcha), for Ctrl+C, or when the time is reached.</p>
      {guard && <p className={`guard-state ${guard.status}`}>{statusText[guard.status]} · {worked} of {guard.minutes} min{guard.nudges ? ` · ${guard.nudges} reminders` : ''}{guard.reason ? <><br />{guard.reason}</> : null}</p>}
      <label>Work at least<select value={guard?.minutes || 0} onChange={event => { void send({ minutes: Number(event.target.value) }) }}>{workTimes.map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></label>
      {guard && <div className="guard-actions">{guard.status === 'active' ? <button onClick={() => void send({ action: 'pause' })}>Pause</button> : guard.status !== 'armed' && <button className="primary" onClick={() => void send({ action: 'resume' })}>Resume work</button>}<button onClick={() => void send({ minutes: 0 })}>Turn off</button></div>}
    </div>}
  </div>
}

/** How full the chat's context window is. A fresh chat takes over at the configured percentage. */
export function ContextMeter({ session }: { session: ChatSession }) {
  const [context, setContext] = useState<ContextUsage | null>(null)
  const [limit, setLimit] = useState(70)
  useEffect(() => {
    let alive = true
    if (!['claude', 'codex'].includes(session.agent)) return
    api<{ context: ContextUsage | null; autoHandoffPercent: number }>(`/sessions/${session.id}/stats`).then(value => { if (alive) { setContext(value.context); setLimit(value.autoHandoffPercent) } }).catch(() => {})
    return () => { alive = false }
  }, [session.id, session.agent, session.completionVersion])
  if (!context) return null
  const level = limit > 0 && context.percent >= limit ? 'full' : limit > 0 && context.percent >= limit - 15 ? 'near' : ''
  return <span className={`context-meter ${level}`} title={`Context: ${Math.round(context.used / 1000)}K of ${Math.round(context.window / 1000)}K tokens${limit ? `\nA fresh chat continues the work at ${limit}%` : ''}`}>ctx {context.percent}%</span>
}

/** Every group with search: open all of its chats, link it to a Workspace card, or delete it. */
export function GroupsPanel({ close }: { close: () => void }) {
  const state = useDesktop()
  const [query, setQuery] = useState('')
  const [cards, setCards] = useState<WorkspaceEntity[]>([])
  const [confirm, setConfirm] = useState<{ name: string; chats: boolean } | null>(null)
  const [busy, setBusy] = useState<string | null>(null)
  const [renaming, setRenaming] = useState<{ from: string; to: string } | null>(null)
  useEffect(() => {
    const load = () => api<{ entities: WorkspaceEntity[] }>('/workspace').then(value => setCards(value.entities || [])).catch(() => {})
    void load()
    return onServiceEvent(event => { if (event.type === 'workspace-changed') void load() })
  }, [])
  const counts = groupCounts(state.sessions)
  const q = query.trim().toLowerCase()
  const card = (group: string) => cards.find(item => item.chatGroup?.toLowerCase() === group.toLowerCase())
  const groups = groupNames(state.sessions).filter(name => !q || `${name} ${card(name)?.title || ''} ${state.sessions.filter(item => item.group === name).map(item => item.name).join(' ')}`.toLowerCase().includes(q))
  const run = async (name: string, action: () => Promise<unknown>) => { setBusy(name); try { await action() } catch (error) { reportError(error) } finally { setBusy(null) } }
  const openGroup = (name: string) => run(name, async () => { await api('/groups/open', { name }); close() })
  const link = (name: string, entityId: string) => run(name, async () => {
    const current = card(name)
    if (!entityId) { if (current) await api('/groups/link', { group: null, entityId: current.id }); return }
    await api('/groups/link', { group: name, entityId })
  })
  const remove = (name: string, chats: boolean) => run(name, async () => { await api('/groups/delete', { name, chats }); setConfirm(null) })
  const rename = (from: string, to: string) => run(from, async () => { if (to.trim() && to.trim() !== from) await api('/groups/rename', { from, to: to.trim() }); setRenaming(null) })
  return <section className="chat-history groups-panel" aria-label="Groups">
    <header><span><Icon name="chats" /><strong>Groups</strong><small>{groupNames(state.sessions).length} groups</small></span><button className="desk-icon" aria-label="Close groups" onClick={close}><Icon name="close" /></button></header>
    <div className="history-search"><Icon name="search" size={16} /><input autoFocus value={query} onChange={event => setQuery(event.target.value)} placeholder="Find a group, a chat in it, or its Workspace card…" aria-label="Search groups" /></div>
    <div className="history-list">{groups.map(name => {
      const count = counts[name] || { open: 0, history: 0 }, linked = card(name), total = count.open + count.history
      return <article key={name} className="group-row">
        <div className="group-row-head">
          {renaming?.from === name ? <form onSubmit={event => { event.preventDefault(); void rename(name, renaming.to) }}><input autoFocus value={renaming.to} maxLength={60} aria-label="English group name" onChange={event => setRenaming({ from: name, to: event.target.value })} /><button type="submit">Save</button><button type="button" onClick={() => setRenaming(null)}>Cancel</button></form>
            : <><strong>{name}</strong><small>{count.open} open · {count.history} in History</small></>}
        </div>
        <label className="group-row-card"><span>Workspace card</span><select value={linked?.id || ''} disabled={busy === name} onChange={event => void link(name, event.target.value)}><option value="">Not linked</option>{cards.filter(item => item.status !== 'archived' || item.id === linked?.id).map(item => <option key={item.id} value={item.id}>{item.title}{item.chatGroup && item.chatGroup !== name ? ` (linked to ${item.chatGroup})` : ''}</option>)}</select></label>
        <div className="group-row-actions">
          <button className="primary" disabled={busy === name} onClick={() => void openGroup(name)}><Icon name="chats" size={13} />Open all {total} {total === 1 ? 'chat' : 'chats'}</button>
          {linked && <button onClick={() => void run(name, () => api('/workspace/show', { entityId: linked.id }))}><Icon name="workspace" size={13} />Open card</button>}
          <button onClick={() => setRenaming({ from: name, to: name })}>Rename</button>
          <button className="danger" onClick={() => setConfirm({ name, chats: true })}>Delete…</button>
        </div>
        {confirm?.name === name && <div className="group-confirm" role="alert">
          <label><input type="radio" checked={confirm.chats} onChange={() => setConfirm({ name, chats: true })} />Delete the group and its {total} {total === 1 ? 'chat' : 'chats'} (tabs and History). Project files and folders stay.</label>
          <label><input type="radio" checked={!confirm.chats} onChange={() => setConfirm({ name, chats: false })} />Only remove the group; the chats stay ungrouped.</label>
          <div><button className="danger" disabled={busy === name} onClick={() => void remove(name, confirm.chats)}>{confirm.chats ? 'Delete group and chats' : 'Remove group'}</button><button onClick={() => setConfirm(null)}>Cancel</button></div>
        </div>}
      </article>
    })}{!groups.length && <p className="desk-muted">{q ? 'No matching groups.' : 'Right-click a tab and choose a group, or pick one in New chat.'}</p>}</div>
    <footer>Link a group to a Workspace card to open all of its chats from the card.</footer>
  </section>
}

/** Workspace: open every chat of the card's group, or choose the group first. */
export function OpenGroupControl({ entity }: { entity: WorkspaceEntity }) {
  const state = useDesktop()
  const [open, setOpen] = useState(false)
  const [draft, setDraft] = useState('')
  const [check, setCheck] = useState<CardCheck | null>(null)
  const box = useRef<HTMLDivElement>(null)
  const groups = groupNames(state.sessions)
  useEffect(() => {
    let alive = true
    const load = () => api<CardCheck>(`/workspace/entities/${encodeURIComponent(entity.id)}/check`).then(value => { if (alive) setCheck(value) }).catch(() => {})
    void load()
    const off = onServiceEvent(event => { if (event.type === 'workspace-changed') void load() })
    return () => { alive = false; off() }
  }, [entity.id, entity.updated])
  useEffect(() => {
    if (!open) return
    const close = (event: PointerEvent) => { if (!box.current?.contains(event.target as Node)) setOpen(false) }
    window.addEventListener('pointerdown', close)
    return () => window.removeEventListener('pointerdown', close)
  }, [open])
  const linked = entity.chatGroup
  const chats = linked ? state.sessions.filter(item => item.group?.toLowerCase() === linked.toLowerCase()).length : 0
  const link = async (group: string | null) => { try { await api('/groups/link', { group, entityId: entity.id }); window.dispatchEvent(new Event('mrmak-workspace-changed')); setOpen(false) } catch (error) { reportError(error) } }
  const openGroup = async () => {
    if (!linked) { setOpen(true); return }
    try { await api('/groups/open', { name: linked }); windowAction('chats') } catch (error) { reportError(error) }
  }
  const scaffold = async () => { try { await api('/workspace/scaffold', { id: entity.id, title: entity.title }); window.dispatchEvent(new Event('mrmak-workspace-changed')) } catch (error) { reportError(error) } }
  const docs = check ? 5 - check.missing.length : null
  return <div className="open-group" ref={box}>
    {check && <button className={`workflow-badge ${check.missing.length || check.unfinished.length ? 'incomplete' : 'ready'}`} title={[check.missing.length ? `Missing: ${check.missing.join(', ')}` : '', check.unfinished.length ? `Unfinished: ${check.unfinished.join(', ')}` : '', check.plan ? `Plan ${check.plan.done}/${check.plan.total}${check.plan.next ? ` · next: ${check.plan.next}` : ''}` : ''].filter(Boolean).join('\n') || 'All five workflow documents are present'} onClick={() => { if (check.missing.length) void scaffold() }}>{docs}/5 docs{check.plan ? ` · plan ${check.plan.done}/${check.plan.total}` : ''}{check.missing.length ? ' · add missing' : ''}</button>}
    <button className="open-group-button" onClick={() => void openGroup()} title={linked ? `Open every chat of the ${linked} group` : 'Choose the chat group of this card'}><Icon name="chats" size={14} />{linked ? <>Open group · {linked}{chats ? <small>{chats}</small> : null}</> : 'Link chat group'}</button>
    <button className="open-group-more" aria-label="Change chat group" onClick={() => setOpen(value => !value)}><Icon name="down" size={12} /></button>
    {open && <div className="open-group-menu" role="dialog" aria-label="Chat group of this card">
      <strong>Chat group</strong>
      <p>Open group opens every chat of this group in Chats, History included.</p>
      {groups.map(name => <button key={name} className={name === linked ? 'selected' : ''} onClick={() => void link(name)}>{name}<small>{state.sessions.filter(item => item.group === name).length}</small></button>)}
      <form onSubmit={event => { event.preventDefault(); if (draft.trim()) void link(draft.trim()) }}><input placeholder="New group name · English" value={draft} maxLength={60} onChange={event => setDraft(event.target.value)} aria-label="New group name" /><button type="submit" disabled={!draft.trim()}>Link</button></form>
      {linked && <button className="danger" onClick={() => void link(null)}>Unlink {linked}</button>}
    </div>}
  </div>
}

/** API keys stored in the repository .env. Values are write-only: the panel shows only whether a key is set. */
export function ApiKeysPanel({ onClose }: { onClose: () => void }) {
  const [keys, setKeys] = useState<ApiKey[]>([])
  const [drafts, setDrafts] = useState<Record<string, string>>({})
  const [busy, setBusy] = useState<string | null>(null)
  const [error, setError] = useState('')
  const [saved, setSaved] = useState('')
  useEffect(() => {
    const load = () => api<ApiKey[]>('/keys').then(setKeys).catch(reason => setError(String(reason.message || reason)))
    void load()
    return onServiceEvent(event => { if (event.type === 'keys-changed') void load() })
  }, [])
  const save = async (name: string, value: string) => {
    setBusy(name); setError(''); setSaved('')
    try {
      const key = await api<ApiKey>('/keys', { name, value })
      setKeys(current => current.map(item => item.name === name ? key : item))
      setDrafts(current => ({ ...current, [name]: '' }))
      setSaved(value ? `${key.label} saved.` : `${key.label} removed.`)
    } catch (reason) { setError(reason instanceof Error ? reason.message : String(reason)) } finally { setBusy(null) }
  }
  return <div className="files-panel workspace-settings api-keys"><header><h2>API keys</h2><button className="desk-icon" onClick={onClose} aria-label="Close API keys"><Icon name="close" size={17} /></button></header>
    <div className="settings-scroll">
      <p className="api-keys-intro">Saved in this repository's <code>.env</code>, which Git ignores. Agents never see the values: scripts such as <code>scripts/roblox-upload.mjs</code> read them directly. Google Flow, Hunyuan 3D and ElevenLabs run in your signed-in Chrome and need no key.</p>
      {keys.map(key => <section key={key.name} className="api-key">
        <h3>{key.label}<span className={key.configured ? 'set' : ''}>{key.configured ? key.hint || 'Set' : 'Not set'}</span></h3>
        <p>{key.note}</p>
        <form onSubmit={event => { event.preventDefault(); if (drafts[key.name]?.trim()) void save(key.name, drafts[key.name]) }}>
          <input type={key.plain ? 'text' : 'password'} autoComplete="off" spellCheck={false} placeholder={key.configured ? 'Paste a new value to replace it' : `Paste ${key.label}`} aria-label={key.label} value={drafts[key.name] || ''} onChange={event => setDrafts(current => ({ ...current, [key.name]: event.target.value }))} />
          <button type="submit" disabled={busy === key.name || !drafts[key.name]?.trim()}>Save</button>
          {key.configured && !/Encrypted/.test(key.hint || '') && <button type="button" className="danger" disabled={busy === key.name} onClick={() => void save(key.name, '')}>Remove</button>}
        </form>
      </section>)}
      {saved && <p className="api-keys-saved" role="status">{saved}</p>}
      {error && <p className="desk-error-inline" role="alert">{error}</p>}
    </div></div>
}
