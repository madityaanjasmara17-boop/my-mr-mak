// Converts data/ghost-parts.json into src/shared/GhostParts.luau so the game, Rojo and
// luau-lsp all read the same part list.  Run: node projects/nasgor-km13/tools/gen-ghostparts.mjs
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const data = JSON.parse(readFileSync(join(root, 'data', 'ghost-parts.json'), 'utf8'))

const IDENT = /^[A-Za-z_][A-Za-z0-9_]*$/
const KEYWORDS = new Set(['and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then', 'true', 'until', 'while', 'continue', 'type', 'export'])

function str(s) {
  return '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n') + '"'
}

function lua(value, indent = '') {
  if (value === null || value === undefined) return 'nil'
  if (typeof value === 'number') return Number.isInteger(value) ? String(value) : String(+value.toFixed(6))
  if (typeof value === 'boolean') return String(value)
  if (typeof value === 'string') return str(value)
  const next = indent + '\t'
  if (Array.isArray(value)) {
    if (value.every(v => typeof v !== 'object' || v === null)) return '{ ' + value.map(v => lua(v)).join(', ') + ' }'
    return '{\n' + value.map(v => next + lua(v, next) + ',').join('\n') + '\n' + indent + '}'
  }
  const entries = Object.entries(value)
  if (entries.length === 0) return '{}'
  return '{\n' + entries.map(([k, v]) => {
    const key = IDENT.test(k) && !KEYWORDS.has(k) ? k : '[' + str(k) + ']'
    return next + key + ' = ' + lua(v, next) + ','
  }).join('\n') + '\n' + indent + '}'
}

const out = `-- GENERATED from data/ghost-parts.json by tools/gen-ghostparts.mjs. Do not edit by hand.\n\nreturn ${lua(data)}\n`
writeFileSync(join(root, 'src', 'shared', 'GhostParts.luau'), out)
console.log('wrote src/shared/GhostParts.luau', out.length, 'bytes,', data.models.length, 'models')
