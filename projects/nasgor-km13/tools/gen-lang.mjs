// Converts data/lang-en.json (Indonesian source text -> English) into
// src/shared/LangEn.luau.  Run: node projects/nasgor-km13/tools/gen-lang.mjs
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const dict = JSON.parse(readFileSync(join(root, 'data', 'lang-en.json'), 'utf8'))

const str = s => '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n') + '"'
const lines = Object.entries(dict).map(([k, v]) => `\t[${str(k)}] = ${str(v)},`)
const out = `-- GENERATED from data/lang-en.json by tools/gen-lang.mjs. Do not edit by hand.\n-- Indonesian source text -> English.\n\nreturn {\n${lines.join('\n')}\n}\n`
writeFileSync(join(root, 'src', 'shared', 'LangEn.luau'), out)
console.log('wrote src/shared/LangEn.luau,', lines.length, 'entries')
