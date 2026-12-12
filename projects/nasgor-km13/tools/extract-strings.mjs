// Lists player-facing string literals in src/ (Indonesian text) and checks which ones
// still lack an English entry in data/lang-en.json.
//   node projects/nasgor-km13/tools/extract-strings.mjs            -> missing entries
//   node projects/nasgor-km13/tools/extract-strings.mjs --all      -> every candidate
import { existsSync, readFileSync, readdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const dict = existsSync(join(root, 'data', 'lang-en.json')) ? JSON.parse(readFileSync(join(root, 'data', 'lang-en.json'), 'utf8')) : {}

// Words that mark a string as Indonesian prose rather than an identifier or asset id.
const ID_WORDS = /\b(dan|yang|tidak|ini|itu|di|ke|dari|untuk|saja|sudah|belum|ada|aku|kamu|mas|bapak|le|ibu|nasi|goreng|malam|warung|terpal|tutup|buka|tekan|tahan|layani|tanya|senter|buku|catatan|aturan|pembeli|jangan|garam|kembali|pilih|mulai|lanjut|galeri|pengaturan|setoran|tanda|subuh|jam|lampu|menu|pesanan|gratis|kebaikan|pendapatan|tunggakan|selesai|aman|langkah|suara|bayangan|pohon|beringin|kucing|jangkrik|hujan|radio|gas|api|kompor|wajan|telur|pedas|sayur|sedikit|spesial|biasa|bungkus|makan|sini|terima|tolak|lari|kosmetik|toko|beli|dimiliki|traktir|ketuk|klik|untuk|lewati|putar|ulang|ending|cermin|ragu|sorot|kecil|sedang|besar|kiri|kanan|lembut|normal|kurangi|kedipan|sensitivitas|ukuran|teks|subtitle|isyarat|intensitas|volume|tombol|layar|sentuh|rekor|skor|mode|lembur|setengah|porsi|panggilan|masuk|memanggil|angkat|meong|tok|duk|hihihi|sreng|tek|derit|dengung|napas|bisikan|tetes|ayam|burung|pintu|bus|troli|klakson|rem|mesin|desis|daun|kayu|tik|gemerincing|piring|kertas|ponsel)\b/i

const results = new Map()
function scan(dir) {
  for (const name of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, name.name)
    if (name.isDirectory()) scan(p)
    else if (name.name.endsWith('.luau') && name.name !== 'GhostParts.luau' && name.name !== 'LangEn.luau') {
      const src = readFileSync(p, 'utf8')
      // "double" and 'single' quoted literals (no interpolation)
      const re = /"((?:[^"\\\n]|\\.)*)"|'((?:[^'\\\n]|\\.)*)'/g
      let m
      while ((m = re.exec(src))) {
        const lineStart = src.lastIndexOf('\n', m.index) + 1
        const line = src.slice(lineStart, src.indexOf('\n', m.index))
        if (/^\s*--/.test(line)) continue
        const raw = m[1] ?? m[2]
        const text = raw.replace(/\\n/g, '\n').replace(/\\"/g, '"').replace(/\\'/g, "'").replace(/\\\\/g, '\\')
        if (text.length < 2 || !/[a-zA-Z]/.test(text) || !ID_WORDS.test(text)) continue
        if (/^rbxasset|^[A-Z][A-Za-z0-9]+$|^[a-z][A-Za-z0-9]*$/.test(text)) continue
        if (!results.has(text)) results.set(text, p.slice(root.length + 1))
      }
    }
  }
}
scan(join(root, 'src'))

const all = process.argv.includes('--all')
let missing = 0
for (const [text, file] of results) {
  if (all || !(text in dict)) {
    missing += dict[text] ? 0 : 1
    console.log(JSON.stringify(text) + '   // ' + file.replace(/\\/g, '/'))
  }
}
console.error(`${results.size} candidate strings, ${missing} without an English entry`)
