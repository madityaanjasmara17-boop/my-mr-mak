import { useState } from 'react'
import type { WorkspaceEntity } from '../types'
import { isDesktop } from '../desktop/client'
import { deleteWorkspaceStep } from '../lib/workspace'
import BrowserSettings from './BrowserSettings'
import { EntityStatusButton } from './EntityControls'
import { OpenGroupControl } from '../desktop/Workflow'

interface TopbarProps {
  entity: WorkspaceEntity | null
  stepIndex: number
  onStep: (id: string, index: number) => void
  onHome: () => void
  reportUrl: string | null
}

export default function Topbar({ entity, stepIndex, onStep, onHome, reportUrl }: TopbarProps) {
  // The tab waiting for a delete confirmation, by index and path.
  const [deleting, setDeleting] = useState<{ index: number; path: string } | null>(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  async function removeStep(entity: WorkspaceEntity, index: number, path: string) {
    setBusy(true); setError('')
    try {
      await deleteWorkspaceStep(entity.id, index, path)
      setDeleting(null)
      // Keep the open tab open; when it was the deleted one, open its neighbour.
      if (entity.steps.length > 1) onStep(entity.id, index < stepIndex ? stepIndex - 1 : index === stepIndex ? Math.min(index, entity.steps.length - 2) : stepIndex)
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'The tab could not be deleted. Try again.')
    } finally { setBusy(false) }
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

      {entity && (
        <div className="topbar-right">
          {isDesktop && <OpenGroupControl entity={entity} />}
          {entity.steps.length > 0 && (
            <div className="step-tabs" role="tablist">
              {entity.steps.map((s, i) => deleting?.index === i && deleting.path === s.path ? (
                <span key={i} className="step-tab-confirm" role="group" aria-label={`Delete ${s.name}`}>
                  Delete “{s.name}” and its file?
                  <button type="button" className="danger" disabled={busy} onClick={() => void removeStep(entity, i, s.path)}>Delete</button>
                  <button type="button" disabled={busy} onClick={() => { setDeleting(null); setError('') }}>Cancel</button>
                </span>
              ) : (
                <span key={i} className="step-tab-item">
                  <button
                    role="tab"
                    aria-selected={i === stepIndex}
                    className={`step-tab${i === stepIndex ? ' active' : ''}`}
                    onClick={() => onStep(entity.id, i)}
                    title={s.name}
                  >
                    {s.name}
                  </button>
                  {isDesktop && (
                    <button
                      type="button"
                      className="step-tab-delete"
                      aria-label={`Delete ${s.name}`}
                      title="Delete this card (its file goes to the Recycle Bin)"
                      onClick={() => { setDeleting({ index: i, path: s.path }); setError('') }}
                    >
                      ×
                    </button>
                  )}
                </span>
              ))}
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
