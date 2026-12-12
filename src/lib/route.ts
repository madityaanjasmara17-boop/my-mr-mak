// Hash routing:
//   #/<entityId>                -> card's default step
//   #/<entityId>/<stepIndex>    -> explicit step index
//   #/<entityId>/p<n>           -> Place n's GDD tab
//   #/<entityId>/p<n>/<step>    -> Place n scope with explicit step index
// Plain <a href> hash links do the navigation; App listens to hashchange.
import { parsePlaceRef } from './places'

export interface Route {
  id: string | null
  place: number | null
  step: number
}

export function parseHash(): Route {
  const raw = window.location.hash.replace(/^#\/?/, '')
  if (!raw) return { id: null, place: null, step: -1 }
  const parts = raw.split('/').filter(Boolean)
  const id = decodeURIComponent(parts[0] || '')
  if (!id) return { id: null, place: null, step: -1 }
  const second = parts[1]
  if (second && /^p0*\d{1,3}$/i.test(second)) {
    const place = parsePlaceRef(second)
    const stepRaw = parts[2] !== undefined ? Number(parts[2]) : -1
    return {
      id,
      place,
      step: Number.isInteger(stepRaw) && stepRaw >= 0 ? stepRaw : -1,
    }
  }
  const step = second !== undefined ? Number(second) : -1
  return {
    id,
    place: null,
    step: Number.isInteger(step) && step >= 0 ? step : -1,
  }
}

export function entityHash(id: string, step = -1, place: number | null = null): string {
  const base = `#/${encodeURIComponent(id)}`
  if (place !== null && Number.isInteger(place) && place >= 1) {
    return step >= 0 ? `${base}/p${place}/${step}` : `${base}/p${place}`
  }
  return step >= 0 ? `${base}/${step}` : base
}

export function resolveStep(count: number, requested: number, preferred?: number): number {
  const valid = (value: number | undefined): value is number =>
    typeof value === 'number' && Number.isInteger(value) && value >= 0 && value < count
  return valid(requested) ? requested : valid(preferred) ? preferred : count - 1
}
