import { useRef, useState, type DragEvent } from 'react'
import type { WorkspaceEntity } from '../types'
import { categoryIcon } from '../lib/categories'
import { entityHash } from '../lib/route'
import { importZipProject, isDesktop } from '../desktop/client'
import MakCard from './MakCard'
import MakLogo from './MakLogo'

interface HomeGridProps {
  entities: WorkspaceEntity[]
  pinned: WorkspaceEntity[]
  grouped: Map<string, WorkspaceEntity[]>
  offline: boolean
  searching: boolean
  query: string
  onImported?: () => Promise<void> | void
}

function greeting(): string {
  const h = new Date().getHours()
  if (h < 5) return 'Burning the midnight oil, sir?'
  if (h < 12) return 'Good morning, sir.'
  if (h < 18) return 'Good day, sir.'
  return 'Good evening, sir.'
}

export default function HomeGrid({
  entities,
  pinned,
  grouped,
  offline,
  searching,
  query,
  onImported,
}: HomeGridProps) {
  const fileInput = useRef<HTMLInputElement>(null)
  const [importing, setImporting] = useState(false)
  const [dragActive, setDragActive] = useState(false)
  const [importNotice, setImportNotice] = useState('')
  const [importError, setImportError] = useState('')

  const activeCount = entities.filter(e => e.status === 'active').length
  const categoryCount = new Set(entities.map(e => e.category || 'other')).size
  const shown = pinned.length + [...grouped.values()].reduce((n, list) => n + list.length, 0)

  async function handleZipFile(file: File | undefined) {
    if (!file || importing) return
    if (!/\.zip$/i.test(file.name)) {
      setImportError('Select a .zip game bundle containing GDD, visuals, audio, and project assets.')
      return
    }
    setImporting(true)
    setImportError('')
    setImportNotice(`Extracting ${file.name}…`)
    try {
      const result = await importZipProject(file)
      await onImported?.()
      setImportNotice(`Imported "${result.entity.title}" (${result.counts.places || 1} place, ${result.counts.visuals} visuals, ${result.counts.audio} audio) in ${result.duration}.`)
      window.location.hash = entityHash(result.entity.id)
    } catch (reason) {
      setImportError(reason instanceof Error ? reason.message : 'ZIP bundle could not be imported.')
      setImportNotice('')
    } finally {
      setImporting(false)
    }
  }

  function onDragOver(event: DragEvent<HTMLDivElement>) {
    if (!isDesktop || !event.dataTransfer.types.includes('Files')) return
    event.preventDefault()
    event.dataTransfer.dropEffect = 'copy'
    setDragActive(true)
  }

  function onDrop(event: DragEvent<HTMLDivElement>) {
    if (!isDesktop) return
    event.preventDefault()
    setDragActive(false)
    const zip = Array.from(event.dataTransfer.files).find(f => /\.zip$/i.test(f.name))
    if (zip) void handleZipFile(zip)
    else if (event.dataTransfer.files.length) setImportError('Drop a .zip game bundle to create a project.')
  }

  return (
    <div
      className={`home${dragActive ? ' zip-drag-active' : ''}`}
      onDragOver={onDragOver}
      onDragLeave={event => { if (!event.currentTarget.contains(event.relatedTarget as Node | null)) setDragActive(false) }}
      onDrop={onDrop}
    >
      <header className="home-hero">
        <MakLogo size={84} />
        <div className="home-hero-copy">
          <h1 className="home-title">{greeting()}</h1>
          <p className="home-sub">
            <b>{activeCount}</b> active · <b>{entities.length}</b> projects ·{' '}
            <b>{categoryCount}</b> categories
            {offline && <span className="home-offline"> · workspace.json unreachable</span>}
          </p>
        </div>
        {isDesktop && (
          <div className="home-actions">
            <input
              ref={fileInput}
              type="file"
              accept=".zip,application/zip"
              hidden
              onChange={event => {
                void handleZipFile(event.target.files?.[0])
                event.target.value = ''
              }}
            />
            <button
              type="button"
              className="import-zip-btn"
              disabled={importing}
              onClick={() => fileInput.current?.click()}
              title="Import a game .zip bundle (GDD, visuals, audio, Places P1/P2…)"
            >
              {importing ? 'Importing ZIP…' : 'Import Game ZIP'}
            </button>
          </div>
        )}
      </header>

      {(importNotice || importError) && (
        <div className={`home-zip-feedback${importError ? ' error' : ''}`} role={importError ? 'alert' : 'status'}>
          <span>{importError || importNotice}</span>
          <button type="button" onClick={() => { setImportError(''); setImportNotice('') }} aria-label="Dismiss message">×</button>
        </div>
      )}

      {searching && (
        <p className="home-filter">
          {shown === 0 ? 'No matches for' : `${shown} match${shown === 1 ? '' : 'es'} for`}{' '}
          “{query.trim()}” — archive included
        </p>
      )}

      {pinned.length > 0 && (
        <section className="home-section">
          <div className="section-head">
            <span className="section-title">pinned</span>
            <span className="section-count">{pinned.length}</span>
          </div>
          <div className="card-grid">
            {pinned.map(e => (
              <MakCard key={e.id} entity={e} />
            ))}
          </div>
        </section>
      )}

      {[...grouped.entries()].map(([cat, list]) => (
        <section key={cat} className="home-section">
          <div className="section-head">
            <span className="section-title">
              {categoryIcon(cat)} {cat.replace(/-/g, ' ')}
            </span>
            <span className="section-count">{list.length}</span>
          </div>
          <div className="card-grid">
            {list.map(e => (
              <MakCard key={e.id} entity={e} />
            ))}
          </div>
        </section>
      ))}

      {shown === 0 && !searching && (
        <div className="home-empty">
          {offline
            ? 'Could not load workspace.json — is the public/workspace link in place? Run npm run dev again, sir.'
            : 'Nothing here yet. Import a game ZIP bundle or start a new project, sir.'}
        </div>
      )}
    </div>
  )
}
