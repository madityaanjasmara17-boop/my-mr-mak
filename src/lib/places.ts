import type { WorkspaceEntity, WorkspaceStep } from '../types'

export interface ResolvedPlace {
  number: number
  code: string
  name: string
  role?: string
  gddPath?: string
  gddSource?: string
  entityId: string
  mode: 'embedded' | 'sibling'
}

/**
 * Parses place shorthand ("p1", "P2", "place 1", "tempat 2", "1") to a 1-based place number.
 */
export function parsePlaceRef(input: string | number | null | undefined): number | null {
  if (typeof input === 'number' && Number.isInteger(input) && input >= 1 && input <= 999) return input
  const raw = String(input ?? '').trim()
  if (!raw) return null
  if (/^\d{1,3}$/.test(raw)) {
    const n = Number(raw)
    return n >= 1 ? n : null
  }
  const match = /^(?:p|place|tempat|plc)[\s._-]*0*(\d{1,3})$/i.exec(raw)
  if (!match) return null
  const n = Number(match[1])
  return n >= 1 && n <= 999 ? n : null
}

/**
 * Returns all places associated with an entity: either its embedded `places[]`
 * or sibling legacy place cards sharing `placeGame`.
 */
export function collectEntityPlaces(entity: WorkspaceEntity | null, entities: WorkspaceEntity[]): ResolvedPlace[] {
  if (!entity) return []
  if (Array.isArray(entity.places) && entity.places.length > 0) {
    return [...entity.places]
      .filter(p => Number.isInteger(p.number) && p.number >= 1)
      .sort((a, b) => a.number - b.number)
      .map(p => ({
        number: p.number,
        code: p.code || `p${p.number}`,
        name: p.name || `Place ${p.number}`,
        role: p.role,
        gddPath: p.gddPath,
        gddSource: p.gddSource,
        entityId: entity.id,
        mode: 'embedded' as const,
      }))
  }
  if (entity.placeGame && Number.isInteger(entity.placeNumber)) {
    return entities
      .filter(item => item.placeGame === entity.placeGame && Number.isInteger(item.placeNumber))
      .sort((a, b) => (a.placeNumber ?? 0) - (b.placeNumber ?? 0))
      .map(item => ({
        number: item.placeNumber!,
        code: `p${item.placeNumber!}`,
        name: item.placeName || `Place ${item.placeNumber!}`,
        gddPath: item.steps.find(s => /\bgdd\b/i.test(s.name) || /\.pdf$/i.test(s.path))?.path,
        gddSource: item.gddSource,
        entityId: item.id,
        mode: 'sibling' as const,
      }))
  }
  return []
}

export function isCoreStep(step: WorkspaceStep): boolean {
  if (step.kind === 'plan' || step.kind === 'log') return true
  const base = step.path.split(/[?#]/)[0]
  return base === 'execution-plan.md' || base === 'execution-log.md'
}

export function findPlaceGddStepIndex(entity: WorkspaceEntity, placeNumber: number): number {
  const place = entity.places?.find(p => p.number === placeNumber)
  if (place?.gddPath) {
    const exact = entity.steps.findIndex(s => s.path.split(/[?#]/)[0] === place.gddPath)
    if (exact >= 0) return exact
  }
  const byKind = entity.steps.findIndex(s => s.place === placeNumber && (s.kind === 'gdd' || /\bgdd\b/i.test(s.name)))
  if (byKind >= 0) return byKind
  return entity.steps.findIndex(s => s.place === placeNumber)
}

/**
 * Returns the tab indices to display in the topbar for a given active place:
 * - When `activePlace` is set (embedded multi-place card): place-scoped tabs first,
 *   followed by always-pinned core tabs (Execution plan, Execution log).
 * - When `activePlace` is null (All / Overview): project-wide tabs first; if there are
 *   no project-wide tabs, falls back to showing all tabs.
 */
export function visibleStepIndices(entity: WorkspaceEntity, activePlace: number | null): { primary: number[]; pinnedCore: number[] } {
  const hasEmbeddedPlaces = Array.isArray(entity.places) && entity.places.length > 0
  if (!hasEmbeddedPlaces) {
    return { primary: entity.steps.map((_, i) => i), pinnedCore: [] }
  }
  const pinnedCore: number[] = []
  const primary: number[] = []
  if (activePlace !== null) {
    entity.steps.forEach((step, index) => {
      if (step.place === activePlace) primary.push(index)
      else if (!step.place && isCoreStep(step)) pinnedCore.push(index)
    })
    return { primary, pinnedCore }
  }
  entity.steps.forEach((step, index) => {
    if (!step.place) {
      if (isCoreStep(step)) pinnedCore.push(index)
      else primary.push(index)
    }
  })
  if (primary.length === 0 && pinnedCore.length === 0) {
    return { primary: entity.steps.map((_, i) => i), pinnedCore: [] }
  }
  return { primary, pinnedCore }
}
