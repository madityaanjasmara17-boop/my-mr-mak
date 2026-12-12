import type { WorkspaceEntity } from '../types'
import { entityHash } from '../lib/route'
import { categoryIcon } from '../lib/categories'
import { contentUrl } from '../desktop/client'
import { EntityStatusButton } from './EntityControls'

/**
 * The design-system card: glass surface over the aura, gradient edge
 * (pink→purple; amber when pinned), glow + lift on hover.
 */
export default function MakCard({ entity }: { entity: WorkspaceEntity }) {
  const steps = entity.steps.length
  const places = entity.places ?? []
  return (
    <div className="entity-card-wrap" data-card={entity.id}>
      <a
        href={entityHash(entity.id)}
        className={`mak-card entity-card${entity.pinned ? ' pinned' : ''}`}
        data-entity={entity.id}
      >
        <div className="card-top">
          <span className="chip">
            <span aria-hidden="true">{categoryIcon(entity.category)}</span>
            {entity.category || 'other'}
          </span>
          {places.length > 0 && (
            <span className="chip chip-places" title={`Places: ${places.map(p => `${p.code.toUpperCase()} ${p.name}`).join(', ')}`}>
              {places.length} {places.length === 1 ? 'place' : 'places'}
            </span>
          )}
          {entity.pinned && <span className="chip chip-pin">pinned</span>}
        </div>

        <div className="card-project-title">
          {entity.icon && <img className="card-project-icon" src={contentUrl(`/workspace/${entity.folder}/${entity.icon}`)} width="48" height="48" alt="" loading="lazy" decoding="async" />}
          <h3 className="card-title">{entity.title}</h3>
        </div>

        {entity.description && <p className="card-desc">{entity.description}</p>}

        {places.length > 0 && (
          <div className="card-places" aria-label="Quick open place GDD">
            {places.map(p => (
              <span
                key={p.code}
                role="link"
                tabIndex={0}
                className="card-place-chip"
                title={`Open ${p.code.toUpperCase()} · ${p.name} GDD`}
                onClick={event => {
                  event.preventDefault()
                  event.stopPropagation()
                  window.location.hash = entityHash(entity.id, -1, p.number)
                }}
                onKeyDown={event => {
                  if (event.key === 'Enter' || event.key === ' ') {
                    event.preventDefault()
                    event.stopPropagation()
                    window.location.hash = entityHash(entity.id, -1, p.number)
                  }
                }}
              >
                <kbd>{p.code.toUpperCase()}</kbd>
                <span>{p.name}</span>
              </span>
            ))}
          </div>
        )}

        <div className="card-foot">
          <span>
            {steps} tab{steps === 1 ? '' : 's'}
          </span>
          <span>·</span>
          <span>{entity.updated ?? entity.created}</span>
          <span className="card-open" aria-hidden="true">
            open →
          </span>
        </div>
      </a>
      <EntityStatusButton entity={entity} />
    </div>
  )
}
