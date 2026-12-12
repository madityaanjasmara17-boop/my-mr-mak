import { useState } from 'react'
import type { WorkspaceEntity } from '../types'
import { isDesktop } from '../desktop/client'
import { deleteWorkspaceStep } from '../lib/workspace'
import { collectEntityPlaces, parsePlaceRef, visibleStepIndices, type ResolvedPlace } from '../lib/places'
import BrowserSettings from './BrowserSettings'
import { EntityStatusButton } from './EntityControls'
import { OpenGroupControl } from '../desktop/Workflow'

interface TopbarProps {
  entity: WorkspaceEntity | null
  entities: WorkspaceEntity[]
  activePlace: number | null
  stepIndex: number
  onStep: (id: string, index: number, place?: number | null) => void
  onSelectPlace: (place: ResolvedPlace | null) => void
  onHome: () => void
  reportUrl: string | null
}

export default function Topbar({ entity, entities, activePlace, stepIndex, onStep, onSelectPlace, onHome, reportUrl }: TopbarProps) {
  // The tab waiting for a delete confirmation, by index and path.
  const [deleting, setDeleting] = useState<{ index: number; path: string } | null>(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [placeInput, setPlaceInput] = useState('')
  const [placeHint, setPlaceHint] = useState('')

  const places = collectEntityPlaces(entity, entities)
  const hasEmbeddedPlaces = !!(entity && Array.isArray(entity.places) && entity.places.length > 0)
  const currentPlaceNumber = hasEmbeddedPlaces ? activePlace : (entity?.placeNumber ?? null)
  const { primary, pinnedCore } = entity ? visibleStepIndices(entity, hasEmbeddedPlaces ? activePlace : null) : { primary: [], pinnedCore: [] }

  async function removeStep(target: WorkspaceEntity, index: number, path: string) {
    setBusy(true); setError('')
    try {
      await deleteWorkspaceStep(target.id, index, path)
      setDeleting(null)
      if (target.steps.length > 1) onStep(target.id, index < stepIndex ? stepIndex - 1 : index === stepIndex ? Math.min(index, target.steps.length - 2) : stepIndex, activePlace)
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'The tab could not be deleted. Try again.')
    } finally { setBusy(false) }
  }

  function submitPlaceShortcut(raw: string) {
    const num = parsePlaceRef(raw)
    if (!num) {
      if (/^(?:all|semua|overview|hub)$/i.test(raw.trim()) && hasEmbeddedPlaces) {
        onSelectPlace(null)
        setPlaceInput('')
        setPlaceHint('')
        return
      }
      setPlaceHint('Use p1, p2, …')
      return
    }
    const found = places.find(p => p.number === num)
    if (!found) {
      setPlaceHint(`No P${num} (${places.map(p => p.code).join(', ')})`)
      return
    }
    onSelectPlace(found)
    setPlaceInput('')
    setPlaceHint('')
  }

  const renderTab = (i: number, isCorePinned = false) => {
    if (!entity) return null
    const s = entity.steps[i]
    if (!s) return null
    if (deleting?.index === i && deleting.path === s.path) {
      return (
        <span key={i} className="step-tab-confirm" role="group" aria-label={`Delete ${s.name}`}>
          Delete “{s.name}” and its file?
          <button type="button" className="danger" disabled={busy} onClick={() => void removeStep(entity, i, s.path)}>Delete</button>
          <button type="button" disabled={busy} onClick={() => { setDeleting(null); setError('') }}>Cancel</button>
        </span>
      )
    }
    return (
      <span key={i} className={`step-tab-item${isCorePinned ? ' core-tab' : ''}`}>
        <button
          role="tab"
          aria-selected={i === stepIndex}
          className={`step-tab${i === stepIndex ? ' active' : ''}${isCorePinned ? ' step-tab-core' : ''}`}
          onClick={() => onStep(entity.id, i, hasEmbeddedPlaces ? activePlace : null)}
          title={s.name}
        >
          {s.name}
        </button>
        {isDesktop && !isCorePinned && (
          <button
            type="button"
            className="step-tab-delete"
            aria-label={`Delete ${s.name}`}
            title="Delete this tab (its file goes to the Recycle Bin)"
            onClick={() => { setDeleting({ index: i, path: s.path }); setError('') }}
          >
            ×
          </button>
        )}
      </span>
    )
  }

  return (
    <div className="topbar">
      <nav className="breadcrumb" aria-label="Breadcrumb">
        <button className="crumb-link" onClick={onHome}>
          Workspace
        </button>
        {entity && (
          <>
            <span className="crumb-sep">/</span>
            <span className="crumb-current">{entity.title}</span>
            <EntityStatusButton entity={entity} />
          </>
        )}
        {!isDesktop && <BrowserSettings />}
      </nav>

      {entity && places.length > 0 && (
        <div className="place-bar" role="navigation" aria-label="Game Places">
          <span className="place-bar-label">Places</span>
          <div className="place-pills" role="tablist" aria-label="Select Place">
            {hasEmbeddedPlaces && (
              <button
                type="button"
                role="tab"
                aria-selected={currentPlaceNumber === null}
                className={`place-pill place-pill-all${currentPlaceNumber === null ? ' active' : ''}`}
                onClick={() => onSelectPlace(null)}
                title="Project overview and shared documents"
              >
                Overview
              </button>
            )}
            {places.map(p => (
              <button
                type="button"
                key={p.code}
                role="tab"
                aria-selected={currentPlaceNumber === p.number}
                className={`place-pill${currentPlaceNumber === p.number ? ' active' : ''}`}
                onClick={() => onSelectPlace(p)}
                title={`${p.code.toUpperCase()} · ${p.name}${p.role ? ` (${p.role})` : ''} — call with "${p.code}"`}
              >
                <kbd className="place-key">{p.code.toUpperCase()}</kbd>
                <span className="place-name">{p.name}</span>
              </button>
            ))}
          </div>
          <form
            className="place-jump"
            onSubmit={event => { event.preventDefault(); submitPlaceShortcut(placeInput) }}
          >
            <input
              type="text"
              value={placeInput}
              onChange={event => { setPlaceInput(event.target.value); if (placeHint) setPlaceHint('') }}
              placeholder="p1, p2…"
              aria-label="Jump to place by shorthand (e.g. p1)"
              title="Type p1, p2, … and press Enter to open that Place's GDD"
            />
            {placeHint && <span className="place-jump-hint" role="status">{placeHint}</span>}
          </form>
        </div>
      )}

      {entity && (
        <div className="topbar-right">
          {isDesktop && <OpenGroupControl entity={entity} />}
          {entity.steps.length > 0 && (
            <div className="step-tabs" role="tablist">
              {primary.map(i => renderTab(i, false))}
              {primary.length > 0 && pinnedCore.length > 0 && <span className="step-tabs-sep" aria-hidden="true" />}
              {pinnedCore.map(i => renderTab(i, true))}
              {error && <span className="entity-menu-error" role="alert">{error}</span>}
            </div>
          )}
          {reportUrl && (
            <a
              className="open-ext"
              href={reportUrl}
              target="_blank"
              rel="noreferrer"
              title="Open report in a new tab"
            >
              ↗
            </a>
          )}
        </div>
      )}
    </div>
  )
}
