// Renders the blocky ghost model sheets (SVG) and the "Model Hantu" tab from
// data/ghost-parts.json, so the pictures and part tables always match the data
// that the Roblox builder will use.
//
// Usage: node projects/nasgor-km13/tools/render-model-sheets.mjs
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const here = path.dirname(fileURLToPath(import.meta.url))
const data = JSON.parse(fs.readFileSync(path.join(here, '../data/ghost-parts.json'), 'utf8'))
const card = path.resolve(here, '../../../workspace/2026-10-21_nasgor-km13')
const assets = path.join(card, 'assets')
fs.mkdirSync(assets, { recursive: true })

const raw = new Map(data.models.map(model => [model.id, model]))
function resolveModel(id) {
  const model = raw.get(id)
  if (!model.variantOf) return model
  const base = resolveModel(model.variantOf)
  const parts = base.parts
    .filter(part => !(model.removeTells && part.tell))
    .map(part => ({ ...part, ...(model.overrides?.[part.name] ?? {}) }))
    .concat(model.add ?? [])
  return { ...base, ...model, parts }
}
const models = new Map(data.models.map(model => [model.id, resolveModel(model.id)]))
const ghosts = [...models.values()].filter(model => model.kind === 'hantu').sort((a, b) => a.night - b.night)

// Cabinet-style oblique projection: depth recedes up and to the right, so the
// front, top and right faces of every block are visible.
const DEPTH = 0.5
const ANGLE = Math.PI / 6
const OX = DEPTH * Math.cos(ANGLE)
const OY = DEPTH * Math.sin(ANGLE)
const PROJECTOR = [-OX, -OY, 1]
const VIEWS = {
  front: ([x, y, z]) => [-x, y, z],
  back: ([x, y, z]) => [x, y, -z],
  side: ([x, y, z]) => [-z, y, -x],
}
const VIEW_LABEL = { front: 'Depan', back: 'Belakang', side: 'Samping kanan' }
const MOTION_LABEL = {
  hop: 'lompat (kode)', float: 'melayang (kode)', scurry: 'lari kecil (kode)', heavy: 'napas berat (kode)',
  helmetBob: 'helm melayang (kode) + walk R6', reverseWalk: 'walk R6 diputar mundur', drip: 'walk R6 + tetes air',
  stiffIdle: 'idle kaku (kode)', mirrorSnap: 'kepala patah-patah (kode)', treeSway: 'goyang akar (kode)', none: '-',
}
const R6_NAMES = { KakiKiri: 'Left Leg', KakiKanan: 'Right Leg', LenganKiri: 'Left Arm', LenganKanan: 'Right Arm', Kepala: 'Head' }
const GROUP_ATTACH = { head: 'Head', helmet: 'Torso', armL: 'Left Arm', armR: 'Right Arm' }

const rad = degrees => degrees * Math.PI / 180
function rotate([x, y, z], [rx, ry, rz] = [0, 0, 0]) {
  const [a, b, c] = [rad(rx), rad(ry), rad(rz)]
  const x1 = x * Math.cos(c) - y * Math.sin(c)
  const y1 = x * Math.sin(c) + y * Math.cos(c)
  const x2 = x1 * Math.cos(b) + z * Math.sin(b)
  const z2 = -x1 * Math.sin(b) + z * Math.cos(b)
  return [x2, y1 * Math.cos(a) - z2 * Math.sin(a), y1 * Math.sin(a) + z2 * Math.cos(a)]
}
const project = ([x, y, z]) => [x + z * OX, y + z * OY]
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
const FACES = [
  { n: [1, 0, 0], i: [1, 3, 7, 5] }, { n: [-1, 0, 0], i: [0, 4, 6, 2] },
  { n: [0, 1, 0], i: [2, 3, 7, 6] }, { n: [0, -1, 0], i: [0, 1, 5, 4] },
  { n: [0, 0, 1], i: [4, 5, 7, 6] }, { n: [0, 0, -1], i: [0, 1, 3, 2] },
]

function geometry(part, view) {
  const map = VIEWS[view]
  const half = part.size.map(value => value / 2)
  const corners = Array.from({ length: 8 }, (_, i) => {
    const local = [(i & 1 ? 1 : -1) * half[0], (i & 2 ? 1 : -1) * half[1], (i & 4 ? 1 : -1) * half[2]]
    const r = rotate(local, part.rot)
    return map([r[0] + part.pos[0], r[1] + part.pos[1], r[2] + part.pos[2]])
  })
  const min = [0, 1, 2].map(k => Math.min(...corners.map(c => c[k])))
  const max = [0, 1, 2].map(k => Math.max(...corners.map(c => c[k])))
  const center = map(part.pos)
  let shapes
  if (part.shape === 'Ball' || part.shape === 'Cylinder') {
    shapes = [{ circle: project(center), r: part.size[1] / 2, shade: 1 }]
  } else {
    shapes = FACES.map(face => ({ face, normal: map(rotate(face.n, part.rot)) }))
      .filter(({ normal }) => dot(normal, PROJECTOR) < -1e-6)
      .map(({ face, normal }) => ({
        points: face.i.map(i => project(corners[i])),
        shade: 1 + 0.16 * normal[1] - 0.24 * normal[0],
      }))
  }
  const flat = shapes.flatMap(shape => shape.points ?? [[shape.circle[0] - shape.r, shape.circle[1] - shape.r], [shape.circle[0] + shape.r, shape.circle[1] + shape.r]])
  const screen = {
    min: [Math.min(...flat.map(p => p[0])), Math.min(...flat.map(p => p[1]))],
    max: [Math.max(...flat.map(p => p[0])), Math.max(...flat.map(p => p[1]))],
  }
  return { part, min, max, center, shapes, screen }
}

// Must `a` be painted before `b`? Separated boxes decide by axis; touching or
// nested boxes paint the one that protrudes further forward/right/up last.
function paintsBefore(a, b) {
  const eps = 1e-3
  if (a.max[2] <= b.min[2] + eps) return false
  if (b.max[2] <= a.min[2] + eps) return true
  if (a.max[0] <= b.min[0] + eps) return true
  if (b.max[0] <= a.min[0] + eps) return false
  if (a.max[1] <= b.min[1] + eps) return true
  if (b.max[1] <= a.min[1] + eps) return false
  return (a.min[2] - b.min[2] || b.max[0] - a.max[0] || b.max[1] - a.max[1]) > 0
}
const overlaps = (a, b) => a.min[0] < b.max[0] && b.min[0] < a.max[0] && a.min[1] < b.max[1] && b.min[1] < a.max[1]
function paintOrder(items) {
  const before = items.map(() => [])
  for (let i = 0; i < items.length; i++) {
    for (let j = i + 1; j < items.length; j++) {
      if (!overlaps(items[i].screen, items[j].screen)) continue
      if (paintsBefore(items[i], items[j])) before[j].push(i)
      else before[i].push(j)
    }
  }
  const done = items.map(() => false)
  const order = []
  while (order.length < items.length) {
    const ready = items.map((_, k) => k).filter(k => !done[k] && before[k].every(i => done[i]))
    const pool = ready.length ? ready : items.map((_, k) => k).filter(k => !done[k])
    pool.sort((x, y) => items[y].center[2] - items[x].center[2])
    done[pool[0]] = true
    order.push(items[pool[0]])
  }
  return order
}

const hex = ([r, g, b], f = 1) => '#' + [r, g, b].map(v => Math.max(0, Math.min(255, Math.round(v * f))).toString(16).padStart(2, '0')).join('')
const esc = text => String(text).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;')
const num = value => Number(value.toFixed(2))
const modelHeight = model => Math.max(...model.parts.map(part => part.pos[1] + part.size[1] / 2))
const modelWidth = model => Math.max(...model.parts.map(part => Math.abs(part.pos[0]) + part.size[0] / 2)) * 2

function panel(model, view, { highlight = true } = {}) {
  const items = paintOrder(model.parts.map(part => geometry(part, view)))
  const all = items.flatMap(item => [item.screen.min, item.screen.max])
  const min = [Math.min(...all.map(p => p[0])), Math.min(...all.map(p => p[1]), 0)]
  const max = [Math.max(...all.map(p => p[0])), Math.max(...all.map(p => p[1]))]
  return { model, view, items, min, max, highlight }
}

const R6_REFERENCE = [[-1, 0, 0, 2], [0, 0, 1, 2], [-1, 2, 1, 4], [-2, 2, -1, 4], [1, 2, 2, 4], [-0.62, 4, 0.62, 5.24]]
function drawPanel(p, ox, groundY, S) {
  const X = sx => ox + (sx - p.min[0]) * S
  const Y = sy => groundY - sy * S
  const out = []
  const width = p.max[0] - p.min[0]
  const centerX = X(p.min[0] + width / 2)
  const shadowW = Math.min(width, modelWidth(p.model)) * 0.5 * S
  if (p.model.noShadow) {
    out.push(`<ellipse cx="${num(centerX)}" cy="${num(groundY)}" rx="${num(shadowW)}" ry="${num(shadowW * 0.22)}" fill="none" stroke="#ff9f43" stroke-width="1.4" stroke-dasharray="5 4"/>`)
    out.push(`<text x="${num(centerX)}" y="${num(groundY + shadowW * 0.22 + 14)}" class="tell" text-anchor="middle">tanpa bayangan</text>`)
  } else {
    out.push(`<ellipse cx="${num(centerX)}" cy="${num(groundY)}" rx="${num(shadowW)}" ry="${num(shadowW * 0.22)}" fill="#000" opacity="0.45"/>`)
  }
  for (const item of p.items) {
    const { part } = item
    const neon = part.material === 'Neon'
    const opacity = part.transparency ? ` fill-opacity="${num(1 - part.transparency)}"` : ''
    const filter = neon ? ' filter="url(#glow)"' : ''
    for (const shape of item.shapes) {
      const fill = hex(part.color, neon ? 1.05 : shape.shade)
      const stroke = neon ? 'none' : hex(part.color, 0.55)
      if (shape.circle) {
        out.push(`<circle cx="${num(X(shape.circle[0]))}" cy="${num(Y(shape.circle[1]))}" r="${num(shape.r * S)}" fill="${fill}" stroke="${stroke}" stroke-width="0.8"${opacity}${filter}/>`)
      } else {
        const points = shape.points.map(([sx, sy]) => `${num(X(sx))},${num(Y(sy))}`).join(' ')
        out.push(`<polygon points="${points}" fill="${fill}" stroke="${stroke}" stroke-width="0.8" stroke-linejoin="round"${opacity}${filter}/>`)
      }
    }
  }
  if (p.highlight) {
    for (const item of p.items.filter(item => item.part.tell)) {
      const pad = 3
      const x = X(item.screen.min[0]) - pad
      const y = Y(item.screen.max[1]) - pad
      out.push(`<rect x="${num(x)}" y="${num(y)}" width="${num((item.screen.max[0] - item.screen.min[0]) * S + pad * 2)}" height="${num((item.screen.max[1] - item.screen.min[1]) * S + pad * 2)}" rx="3" fill="none" stroke="#ff9f43" stroke-width="1.3" stroke-dasharray="4 3"/>`)
    }
  }
  return out.join('\n')
}

function sheet({ title, subtitle, panels, labels, ruler = true, reference = true, legend = true, maxScale = 56 }) {
  const top = Math.max(...panels.map(p => p.max[1]), 5.3)
  const bottom = Math.min(...panels.map(p => p.min[1]))
  const S = Math.max(24, Math.min(maxScale, 400 / top))
  const gap = 56
  const left = ruler ? 74 : 32
  const headH = 86
  const steps = Math.ceil(top)
  const groundY = headH + steps * S + 22
  const refW = reference ? 4 * S + gap : 0
  let x = left
  const placed = panels.map(p => {
    const at = x
    x += (p.max[0] - p.min[0]) * S + gap
    return { p, at }
  })
  const width = Math.max(x - gap + refW + 32, 560)
  const height = groundY - bottom * S + (legend ? 78 : 58)
  const svg = []
  svg.push(`<svg xmlns="http://www.w3.org/2000/svg" width="${Math.ceil(width)}" height="${Math.ceil(height)}" viewBox="0 0 ${Math.ceil(width)} ${Math.ceil(height)}" font-family="Segoe UI, Roboto, Arial, sans-serif">`)
  svg.push(`<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0b1020"/><stop offset="1" stop-color="#1a2236"/></linearGradient>`)
  svg.push(`<filter id="glow" x="-200%" y="-200%" width="500%" height="500%"><feGaussianBlur stdDeviation="2.4" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`)
  svg.push(`<style>.t{fill:#f1ead8;font-size:22px;font-weight:700}.s{fill:#aab3c5;font-size:13px}.l{fill:#d9d2c0;font-size:13px;font-weight:600}.r{fill:#7d879b;font-size:11px}.tell{fill:#ff9f43;font-size:11px}</style></defs>`)
  svg.push(`<rect width="100%" height="100%" fill="url(#sky)"/>`)
  svg.push(`<rect x="0" y="${num(groundY)}" width="100%" height="${num(height - groundY)}" fill="#121722"/>`)
  svg.push(`<line x1="0" y1="${num(groundY)}" x2="${Math.ceil(width)}" y2="${num(groundY)}" stroke="#3a4560" stroke-width="1.5"/>`)
  svg.push(`<text x="24" y="38" class="t">${esc(title)}</text>`)
  if (subtitle) svg.push(`<text x="24" y="62" class="s">${esc(subtitle)}</text>`)
  if (ruler) {
    svg.push(`<line x1="44" y1="${num(groundY)}" x2="44" y2="${num(groundY - steps * S)}" stroke="#56627d" stroke-width="1"/>`)
    for (let i = 0; i <= steps; i++) {
      const y = groundY - i * S
      svg.push(`<line x1="40" y1="${num(y)}" x2="48" y2="${num(y)}" stroke="#56627d"/>`)
      if (S >= 30 || i % 2 === 0) svg.push(`<text x="36" y="${num(y + 4)}" class="r" text-anchor="end">${i}</text>`)
    }
    svg.push(`<text x="44" y="${num(groundY - steps * S - 10)}" class="r" text-anchor="middle">stud</text>`)
  }
  placed.forEach(({ p, at }, index) => {
    svg.push(drawPanel(p, at, groundY, S))
    const label = labels?.[index] ?? VIEW_LABEL[p.view]
    const cx = at + (p.max[0] - p.min[0]) * S / 2
    svg.push(`<text x="${num(cx)}" y="${num(groundY - bottom * S + 34)}" class="l" text-anchor="middle">${esc(label)}</text>`)
  })
  if (reference) {
    const ox = x - gap + gap * 0.6 + 2 * S
    for (const [x0, y0, x1, y1] of R6_REFERENCE) {
      svg.push(`<rect x="${num(ox + x0 * S)}" y="${num(groundY - y1 * S)}" width="${num((x1 - x0) * S)}" height="${num((y1 - y0) * S)}" fill="none" stroke="#6b7690" stroke-width="1.2" stroke-dasharray="4 3"/>`)
    }
    svg.push(`<text x="${num(ox)}" y="${num(groundY - bottom * S + 34)}" class="r" text-anchor="middle">Pemain R6 (~5 stud)</text>`)
  }
  if (legend) svg.push(`<text x="24" y="${num(height - 16)}" class="tell">Kotak putus-putus oranye = petunjuk (tell) yang harus dikenali pemain.</text>`)
  svg.push('</svg>')
  return svg.join('\n')
}

function write(name, content) {
  fs.writeFileSync(path.join(assets, name), content)
  return `assets/${name}`
}

const metaLine = model => `Rig: ${model.rig} · Gerak: ${MOTION_LABEL[model.motion]} · Tinggi ≈ ${num(modelHeight(model))} stud · Muncul: Malam ${model.night}`
const sheets = new Map()
for (const ghost of ghosts) {
  const panels = ghost.views.map(view => panel(ghost, view))
  sheets.set(ghost.id, write(`model-${ghost.id}.svg`, sheet({ title: `${ghost.name} — "${ghost.alias}"`, subtitle: metaLine(ghost), panels })))
}
write('lineup-hantu.svg', sheet({
  title: 'Lineup Hantu Nasi Goreng KM 13',
  subtitle: 'Semua anomali pada skala yang sama, urut sesuai malam kemunculan.',
  panels: ghosts.map(ghost => panel(ghost, 'front', { highlight: false })),
  labels: ghosts.map(ghost => `${ghost.name} (M${ghost.night})`),
  legend: false,
  maxScale: 30,
}))
const compare = (name, title, subtitle, entries) => write(name, sheet({
  title, subtitle,
  panels: entries.map(([id, view]) => panel(models.get(id), view)),
  labels: entries.map(([, , label]) => label),
}))
compare('banding-ucup-tuyul.svg', 'Ucup vs Tuyul', 'Ucup manusia: rambut, sandal, bayangan. Tuyul: botak, mata kuning, tanpa bayangan, memegang koin.', [['ucup', 'front', 'Ucup (manusia)'], ['tuyul', 'front', 'Tuyul (anomali)']])
compare('banding-bapak.svg', 'Pak Karto asli vs Bapak Palsu', 'Celemek miring, pupil kuning, bayangan berbentuk akar.', [['bapak_asli', 'front', 'Asli (foto di dompet)'], ['bapak_palsu', 'front', 'Palsu (Malam 7)']])
compare('banding-sari.svg', 'Mbak Sari asli vs palsu', 'Papan nama kosong di depan; lubang di punggung hanya terlihat dari belakang atau lewat cermin gerobak.', [['sari_asli', 'front', 'Asli · depan'], ['sari_palsu', 'front', 'Palsu · depan'], ['sari_asli', 'back', 'Asli · belakang'], ['sari_palsu', 'back', 'Palsu · belakang']])

// The Model Hantu tab is generated in full so the tables never drift from the data.
const attachFor = (model, part) => {
  if (model.rig !== 'R6') return part.group && part.group !== 'body' ? `grup ${part.group}` : 'Root'
  if (R6_NAMES[part.name]) return `**${R6_NAMES[part.name]}** (bagian rig)`
  if (part.size.join() === '2,2,1' && Math.abs(part.pos[0]) < 1e-6 && Math.abs(part.pos[1] - 3) < 0.1) return '**Torso** (bagian rig)'
  return GROUP_ATTACH[part.group] ?? 'Torso'
}
const fmt = values => values.map(value => num(value)).join(', ')
const lines = []
lines.push('# Model Hantu — Spesifikasi Blok Roblox')
lines.push('')
lines.push('> Tab ini dibuat otomatis oleh `projects/nasgor-km13/tools/render-model-sheets.mjs` dari `projects/nasgor-km13/data/ghost-parts.json`. Ubah data JSON-nya, lalu jalankan skrip lagi; gambar dan tabel akan ikut berubah.')
lines.push('')
lines.push('## Cara membaca')
lines.push('')
lines.push('- **Satuan stud.** Titik asal (0, 0, 0) ada di tanah, tepat di tengah kaki. Model menghadap **-Z** (sama dengan `LookVector` Roblox), jadi `X` negatif adalah sisi **kiri** karakter.')
lines.push('- **Ukuran** = `Part.Size`, **Posisi** = pusat part relatif ke titik asal, **Rotasi** = `CFrame.Angles` dalam derajat.')
lines.push('- **Rig Parts**: semua part ditempel ke satu `Root` lewat `Motor6D` supaya bisa digerakkan dengan kode (lihat tab Teknis & Animasi). **Rig R6**: pakai rig R6 standar agar animasi jalan bawaan Roblox bisa dipakai; kolom *Tempel ke* menunjukkan part R6 tempat aksesori dilas.')
lines.push('- Baris bertanda **⚠** adalah *tell*: petunjuk visual yang harus dikenali pemain sebelum memutuskan Layani atau Tutup Warung.')
lines.push('- Semua material bawaan Roblox (`SmoothPlastic`, `Fabric`, `Wood`, `Grass`, `Metal`, `Glass`, `Neon`). Tidak ada mesh atau decal yang wajib diunggah.')
lines.push('')
lines.push('![Lineup semua hantu pada skala yang sama](assets/lineup-hantu.svg)')
lines.push('')
lines.push('## Ringkasan')
lines.push('')
lines.push('| # | Hantu | Julukan | Rig | Gerak | Tinggi | Part | Malam |')
lines.push('|---|---|---|---|---|---|---|---|')
ghosts.forEach((ghost, index) => {
  lines.push(`| ${index + 1} | ${ghost.name} | ${ghost.alias} | ${ghost.rig} | ${MOTION_LABEL[ghost.motion]} | ${num(modelHeight(ghost))} | ${ghost.parts.length} | ${ghost.night} |`)
})
lines.push('')
ghosts.forEach((ghost, index) => {
  lines.push(`## ${index + 1}. ${ghost.name}`)
  lines.push('')
  lines.push(`**"${ghost.alias}"** · ${metaLine(ghost)}${ghost.noShadow ? ' · `CastShadow = false` di semua part' : ''}`)
  lines.push('')
  lines.push(`![Model sheet ${ghost.name}](${sheets.get(ghost.id)})`)
  lines.push('')
  if (ghost.colorNote) lines.push(`> ${ghost.colorNote}`, '')
  const tells = ghost.parts.filter(part => part.tell).map(part => `\`${part.name}\``)
  if (tells.length) lines.push(`**Tell pada model:** ${tells.join(', ')}.`, '')
  lines.push('| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |')
  lines.push('|---|---|---|---|---|---|---|')
  for (const part of ghost.parts) {
    const extras = [part.transparency ? `transp. ${part.transparency}` : '', part.shape ?? ''].filter(Boolean).join(', ')
    lines.push(`| ${part.tell ? '⚠ ' : ''}${part.name} | ${fmt(part.size)} | ${fmt(part.pos)} | ${part.rot ? fmt(part.rot) : '-'} | ${part.color.join(', ')} | ${part.material ?? 'SmoothPlastic'}${extras ? ` (${extras})` : ''} | ${attachFor(ghost, part)} |`)
  }
  const pivots = Object.entries(ghost.groups ?? {})
  if (pivots.length) lines.push('', `Pivot grup animasi: ${pivots.map(([name, group]) => `\`${name}\` (${fmt(group.pivot)})`).join(', ')}.`)
  lines.push('')
})
lines.push('## Perbandingan asli vs palsu')
lines.push('')
lines.push('Anomali terbaik adalah yang *hampir* normal. Tiga lembar ini dipakai tim art dan QA untuk memastikan perbedaannya terbaca, tapi tidak mencolok.')
lines.push('')
lines.push('![Ucup vs Tuyul](assets/banding-ucup-tuyul.svg)')
lines.push('')
lines.push('![Pak Karto asli vs Bapak Palsu](assets/banding-bapak.svg)')
lines.push('')
lines.push('![Mbak Sari asli vs palsu](assets/banding-sari.svg)')
lines.push('')
fs.writeFileSync(path.join(card, 'model-hantu.md'), lines.join('\n'))
console.log(`Rendered ${ghosts.length} model sheets, 1 lineup, 3 comparisons and model-hantu.md`)
