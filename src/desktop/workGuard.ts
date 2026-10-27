import type { WorkGuard } from './types'

export const workTimes: [number, string][] = [[0, 'Off'], [60, '1 hour'], [120, '2 hours · game'], [180, '3 hours · game with 3D and animation'], [240, '4 hours'], [300, '5 hours'], [360, '6 hours'], [480, '8 hours']]
/** Worked time, including the running stretch of an active guard. The service counts the same way. */
export const guardElapsed = (guard: WorkGuard, now = Date.now()) => (guard.workedMs || 0) + (guard.status === 'active' && guard.activeSince ? Math.max(0, now - Date.parse(guard.activeSince)) : 0)
