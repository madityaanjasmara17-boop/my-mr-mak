import { lazy, Suspense, useCallback, useEffect, useMemo, useRef, useState } from 'react'
import type { WorkspaceEntity } from './types'
import { useWorkspace, archiveCutoff } from './lib/workspace'
import { parseHash, entityHash, resolveStep, type Route } from './lib/route'
import { collectEntityPlaces, findPlaceGddStepIndex, parsePlaceRef, type ResolvedPlace } from './lib/places'
import MakLogo from './components/MakLogo'
import Sidebar from './components/Sidebar'
import Topbar from './components/Topbar'
import HomeGrid from './components/HomeGrid'
import EntityControls from './components/EntityControls'
import ReportBoundary from './components/ReportBoundary'
import { contentUrl, isDesktop } from './desktop/client'

const Compare3D = lazy(() => import('./components/Compare3D'))
const ReportViewer = lazy(() => import('./components/ReportViewer'))

// Freshly-touched work always burns at the top: sort by `updated` (falls back
// to `created`), regardless of status — a report Mak just edited must not sink
// under long-lived "active" entities. Status only breaks ties.
const lastTouched = (e: WorkspaceEntity) => e.updated ?? e.created
const statusRank = (e: WorkspaceEntity) => (e.status === 'active' ? 0 : 1)
const byFreshness = (a: WorkspaceEntity, b: WorkspaceEntity) =>
  lastTouched(b).localeCompare(lastTouched(a)) || statusRank(a) - statusRank(b)

export default function App() {
  const { workspace, offline, lastSync, reload } = useWorkspace()
  const [route, setRoute] = useState<Route>(parseHash)
  const [query, setQuery] = useState('')
  const [showArchived, setShowArchived] = useState(false)
  const [collapsed, setCollapsed] = useState(
    () => isDesktop || localStorage.getItem('mak.sidebarCollapsed') === '1',
  )
  const searchRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    localStorage.setItem('mak.sidebarCollapsed', collapsed ? '1' : '0')
  }, [collapsed])

  const entities = useMemo(() => workspace?.entities ?? [], [workspace?.entities])
  const entity = entities.find(e => e.id === route.id) ?? null

  const requestedStep = entity && route.place !== null && route.step < 0
    ? findPlaceGddStepIndex(entity, route.place)
    : route.step

  const stepIndex = entity
    ? resolveStep(entity.steps.length, requestedStep, entity.defaultStep)
    : -1
  const step = entity?.steps[stepIndex]
  const activePlace = route.place ?? (step?.place ?? null)
  const reportUrl = entity && step ? contentUrl(`/workspace/${entity.folder}/${step.path}`) : null

  // Hash → state: entity links navigate natively; this also covers back/forward.
  useEffect(() => {
    const onHash = () => { setRoute(parseHash()); if (isDesktop) setCollapsed(true) }
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  // "/" focuses search; "[" toggles the sidebar (handy for a clean screen recording).
  useEffect(() => {
    const onKey = (ev: KeyboardEvent) => {
      const t = ev.target as HTMLElement | null
      const typing =
        t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.isContentEditable)
      if (typing) return
      if (ev.key === '/') {
        ev.preventDefault()
        searchRef.current?.focus()
      } else if (ev.key === '[') {
        ev.preventDefault()
        setCollapsed(v => !v)
      }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [])

  useEffect(() => {
    const placeSuffix = activePlace ? ` · P${activePlace}` : ''
    document.title = entity ? `Mr. Mak — ${entity.title}${placeSuffix}` : 'Mr. Mak — Workspace'
  }, [entity, activePlace])

  const goHome = useCallback(() => {
    history.pushState(null, '', window.location.pathname + window.location.search)
    setRoute({ id: null, place: null, step: -1 })
  }, [])

  const selectStep = useCallback((id: string, index: number, place: number | null = null) => {
    history.replaceState(null, '', entityHash(id, index, place))
    setRoute({ id, place, step: index })
  }, [])

  const selectPlace = useCallback((target: ResolvedPlace | null) => {
    if (!entity) return
    if (target === null) {
      const fallback = entity.defaultStep ?? 0
      history.pushState(null, '', entityHash(entity.id, fallback, null))
      setRoute({ id: entity.id, place: null, step: fallback })
      return
    }
    if (target.mode === 'sibling') {
      history.pushState(null, '', entityHash(target.entityId, 0, null))
      setRoute({ id: target.entityId, place: null, step: 0 })
      return
    }
    history.pushState(null, '', entityHash(entity.id, -1, target.number))
    setRoute({ id: entity.id, place: target.number, step: -1 })
  }, [entity])

  const jumpByQuery = useCallback((raw: string) => {
    const num = parsePlaceRef(raw)
    if (!num) return
    // Prefer the currently open card (or its sibling place cards) first.
    if (entity) {
      const currentPlaces = collectEntityPlaces(entity, entities)
      const hit = currentPlaces.find(p => p.number === num)
      if (hit) {
        selectPlace(hit)
        setQuery('')
        return
      }
    }
    // Otherwise jump if a single active project has that place number.
    const matches = entities.filter(e =>
      e.status !== 'archived' && (
        e.places?.some(p => p.number === num)
        || e.placeNumber === num
      ),
    )
    if (matches.length === 1) {
      const card = matches[0]
      const hash = card.places?.some(p => p.number === num)
        ? entityHash(card.id, -1, num)
        : entityHash(card.id, 0, null)
      window.location.hash = hash
      setQuery('')
    }
  }, [entity, entities, selectPlace])

  if (!workspace) {
    return (
      <div className="boot">
        <MakLogo size={76} />
      </div>
    )
  }

  const q = query.trim().toLowerCase()
  const searching = q.length > 0
  const cutoff = archiveCutoff()
  const isArchived = (e: WorkspaceEntity) =>
    e.status === 'archived' || (!e.pinned && !e.sample && lastTouched(e) < cutoff)
  const matchesQuery = (e: WorkspaceEntity) => {
    if (!searching) return true
    const placeFields = [
      ...(e.places ?? []).flatMap(p => [p.code, `p${p.number}`, `place ${p.number}`, p.name, p.role ?? '']),
      ...(e.placeNumber ? [`p${e.placeNumber}`, `place ${e.placeNumber}`, e.placeName ?? '', e.placeGameName ?? ''] : []),
    ]
    return [e.title, e.description, e.category, e.id, ...placeFields].some(
      s => s && s.toLowerCase().includes(q),
    )
  }

  const visible = entities.filter(
    e => matchesQuery(e) && (searching || showArchived || !isArchived(e)),
  )
  const archivedCount = entities.filter(isArchived).length

  const pinned = visible.filter(e => e.pinned).sort(byFreshness)
  const rest = visible.filter(e => !e.pinned).sort(byFreshness)
  const flat = showArchived || searching
  const grouped = new Map<string, WorkspaceEntity[]>()
  for (const e of rest) {
    const cat = flat ? 'by date' : e.category || 'other'
    if (!grouped.has(cat)) grouped.set(cat, [])
    grouped.get(cat)!.push(e)
  }

  return (
    <EntityControls entities={entities} onChanged={reload}>
      <div className={`app-layout${collapsed ? ' sidebar-collapsed' : ''}`} data-entity={route.id}>
        <Sidebar
          pinned={pinned}
          grouped={grouped}
          activeId={route.id}
          query={query}
          onQuery={setQuery}
          onQuerySubmit={jumpByQuery}
          searchRef={searchRef}
          archivedCount={archivedCount}
          showArchived={showArchived}
          onToggleArchived={() => setShowArchived(v => !v)}
          total={entities.length}
          offline={offline}
          lastSync={lastSync}
          onCollapse={() => setCollapsed(true)}
        />

        <button
          className="sidebar-reopen"
          onClick={() => setCollapsed(false)}
          title="Show menu — press Mr. Mak's nose ( [ )"
          aria-label="Show menu"
        >
          <MakLogo size={38} animated={route.id !== 'my-dream-game'} />
        </button>

        <main className="main">
          <Topbar
            entity={entity}
            entities={entities}
            activePlace={activePlace}
            stepIndex={stepIndex}
            onStep={selectStep}
            onSelectPlace={selectPlace}
            onHome={goHome}
            reportUrl={step?.viewer === 'compare3d' ? null : reportUrl}
          />

          <div className="content">
            <ReportBoundary key={reportUrl || 'home'} onHome={goHome}>
              {entity && reportUrl && step?.viewer === 'compare3d' ? (
                <Suspense fallback={<div className="boot"><MakLogo size={56} animated={false} /></div>}><Compare3D
                  key={reportUrl}
                  manifestUrl={reportUrl}
                  baseUrl={reportUrl.slice(0, reportUrl.lastIndexOf('/'))}
                /></Suspense>
              ) : entity && reportUrl ? (
                <Suspense fallback={<div className="boot"><MakLogo size={56} animated={false} /></div>}><ReportViewer key={reportUrl} url={reportUrl} title={step?.name ?? entity.title} relativePath={`workspace/${entity.folder}/${step?.path}`} /></Suspense>
              ) : (
                <HomeGrid
                  entities={entities}
                  pinned={pinned}
                  grouped={grouped}
                  offline={offline}
                  searching={searching}
                  query={query}
                  onImported={reload}
                />
              )}
            </ReportBoundary>
          </div>
        </main>
      </div>
    </EntityControls>
  )
}
