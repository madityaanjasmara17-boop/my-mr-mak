# AdFree Browser

Browser desktop (Chromium lewat Electron) yang memblokir iklan, pelacak, pop-up dan iklan
YouTube secara diam-diam, sehingga skrip pendeteksi adblock tidak menyadarinya. Punya akun
(profil) tanpa batas dengan profil default, dan latar tab baru dari foto atau video sendiri.

**Download:** [Windows](https://github.com/madityaanjasmara17-boop/adfree-browser-download/releases/latest/download/AdFree-Browser-Windows-Setup.exe) ·
[Android](https://github.com/madityaanjasmara17-boop/adfree-browser-download/releases/latest/download/AdFree-Browser-Android.apk) ·
[halaman download](https://github.com/madityaanjasmara17-boop/adfree-browser-download)

## Unduhan siap pakai

Setelah build, file ada di `dist/`:

- **Laptop/PC Windows:** `AdFree-Browser-Setup-<versi>.exe`. Jalankan, pilih folder, selesai;
  ada ikon di Desktop dan Start Menu, dan bisa di-uninstall dari Settings → Apps. Windows
  SmartScreen bisa memperingatkan karena installer belum ditandatangani sertifikat: klik
  "More info" → "Run anyway".
- **Android:** `AdFree-Browser-<versi>.apk`. Salin ke HP, buka, izinkan "Install unknown apps".

Membuat ulang:

```bash
npm run dist
```

```bash
npm run apk
```

`npm run apk` butuh Android SDK (build-tools + platform) dan JDK 17+; tanpa Gradle. Kunci
tanda tangan APK dibuat sekali di `android/.keystore/`. Simpan folder itu: APK versi
berikutnya hanya bisa dipasang menimpa versi lama jika ditandatangani kunci yang sama.

### Versi Android

Tampilan ala Chrome dengan animasi:

- **Toolbar**: beranda, kolom alamat dengan perisai (jumlah iklan diblokir, ketuk untuk
  mematikan di situs itu), tombol tab, menu ⋮. Kolom alamat memakai keyboard biasa (bukan
  keyboard aman/sandi) dan tidak memicu isi-otomatis sandi.
- **Saran dari riwayat**: saat mengetik di kolom alamat muncul pencarian dan situs yang pernah
  dibuka (yang sering dan baru dipakai paling atas). Ketuk untuk membuka, ↖ untuk menyalin ke
  kolom alamat, tekan lama untuk menghapus. Kotak cari di beranda membuka kolom alamat ini.
- **Tab baru langsung siap cari**: kolom alamat terfokus dan keyboard terbuka sendiri.
- **Jendela baru**: menu ⋮ atau tombol di layar Tab membuka AdFree kedua sebagai aplikasi
  terpisah, sehingga dua jendela bisa berjalan berdampingan (layar terpisah / jendela pop-up).
  Akun, bookmark, riwayat dan pemblokir sama; tab masing-masing.
- **Riwayat**: menu ⋮ → Riwayat, dikelompokkan per hari, bisa dicari, hapus satu-satu atau semua.
- **Tekan lama link/gambar**: buka di tab baru, tab latar belakang atau jendela baru, salin,
  bagikan, unduh gambar.
- **Menu**: baris ikon ← Undo (kembali) · → Redo (maju) · ☆ bookmark · unduhan · muat ulang,
  lalu Tab baru, Jendela baru, Buka lagi tab yang ditutup, Riwayat, Bookmark, Salin link,
  Bagikan, Tambah ke layar utama, Cari di halaman, Situs desktop, Blokir iklan di situs ini,
  Ganti akun, Setelan.
- **Tab**: grid kartu dengan gambar mini, geser untuk menutup, "Tab ditutup · URUNGKAN",
  Tutup semua.
- **Akun**: tiap akun punya login, cookie, tab dan bookmark sendiri; nama, email dan foto
  mengikuti akun Google yang dimasukkan; ganti akun membuka ulang browser sebentar.
- **Setelan**: akun, saklar blokir iklan dan YouTube, perbarui filter, situs yang diizinkan,
  latar beranda (foto/video/gradasi, gelapkan), situs desktop, mesin pencari, hapus data.
- **Beranda**: gradasi bergerak, maskot perisai yang berkedip dan bereaksi saat disentuh,
  pintasan berwarna, jumlah iklan diblokir.
- Pemblokir iklan (±94 ribu domain), YouTube tanpa iklan, pop-up ditolak, unduhan, layar penuh
  video. MCP server hanya ada di versi Windows.

## Menjalankan dari kode

```bash
cd projects/adfree-browser
npm install        # sekali saja
npm start
```

Atau klik dua kali `Start AdFree Browser.cmd`. Saat pertama dibuka, daftar filter diunduh
(±20–40 detik); setelah itu tersimpan dan browser langsung terbuka.

Data (profil, login, bookmark, latar, cache filter) ada di `%APPDATA%\adfree-browser\`.

## Fitur

- **Blokir iklan**: daftar uBlock Origin, EasyList, EasyPrivacy, cookie notice, ABPindo
  (Indonesia) dan uBO quick-fixes; diperbarui otomatis tiap 12 jam. Ikon perisai menghitung
  yang diblokir; klik untuk mematikan di situs itu saja.
- **Tidak terdeteksi**: gambar dan skrip iklan diganti pengganti kosong yang "berhasil dimuat",
  file umpan milik situs dibiarkan, elemen umpan tetap berukuran, CSS tak bisa dibaca halaman,
  CSP situs ditambal agar tak ada laporan pelanggaran, scriptlet anti-adblock uBO aktif.
- **YouTube**: data iklan dibuang sebelum pemutar membacanya; iklan yang lolos dibisukan dan
  dilompati; dialog "Ad blockers are not allowed" dihapus.
- **Akun**: avatar di kanan atas → **Tambahkan email** → halaman login Google terbuka di
  jendela baru. Setelah login, nama, email dan foto akun mengikuti akun Google itu (email yang
  dimasukkan jadi email utama akun tersebut). Tutup jendela tanpa login = tidak ada akun yang
  dibuat. Tambah sebanyak apa pun; tiap akun punya login, cookie, bookmark dan latar sendiri.
  Saat dibuka lagi, browser masuk ke **akun terakhir dipakai** (atau selalu akun default,
  pilih di Pengaturan → Umum).
- **AI & MCP**: AI (Claude, Codex, Gemini, Cursor, …) bisa memakai browser ini lewat MCP
  server: buka halaman, baca, klik, ketik, tangkapan layar, kelola akun. Lihat bagian MCP.
- **Latar tab baru**: tab baru → "Sesuaikan latar" → foto atau video sendiri, gradasi,
  gelapkan, blur. Per profil.
- **Saran seperti Chrome**: sejak huruf pertama, kolom alamat menampilkan saran pencarian dari
  mesin pencari yang dipilih (Google, Bing, Brave, DuckDuckGo; tanpa cookie), riwayat
  pencarian dan situs, serta situs terkenal. Situs terbaik dilengkapi langsung di kolom
  (ketik `cha` → `chatgpt.com`); huruf yang diketik tampil biasa, sisanya tebal; panah ↑/↓
  memilih dan menampilkan pilihan di kolom, Esc mengembalikan ketikan, Enter membuka,
  Shift+Delete menghapus dari riwayat. Jendela penyamaran tidak mencatat riwayat.
- **Tab baru langsung siap cari**: kolom alamat terfokus (juga setelah beranda selesai dimuat);
  kotak cari di beranda memindahkan ketikan ke kolom alamat beserta sarannya.
- **Jendela baru**: tombol "Jendela baru" di kanan atas (sebaris dengan tab) atau Ctrl+N.
- **Jendela AI**: AI yang memakai browser lewat MCP bekerja di jendelanya sendiri (latar tab
  kebiruan, lencana "Jendela AI"), dibuka tanpa merebut fokus. Tab dan jendela Anda tidak
  pernah dipindah, difokuskan atau dibuka-tutup oleh AI.
- **Lainnya**: bookmark (Ctrl+D), pintasan di tab baru, cari di halaman (Ctrl+F), unduhan,
  jendela penyamaran (Ctrl+Shift+N), bisukan tab, Picture-in-Picture, zoom, buka lagi tab
  (Ctrl+Shift+T), pilihan mesin pencari, pulihkan tab terakhir, hapus data profil.

## Pintasan

| Tombol | Aksi |
| --- | --- |
| Ctrl+T / Ctrl+W | Tab baru / tutup tab |
| Ctrl+N / Ctrl+Shift+N | Jendela baru / penyamaran |
| Ctrl+Shift+T | Buka lagi tab yang ditutup |
| Ctrl+L | Kolom alamat |
| Ctrl+D | Bookmark |
| Ctrl+F | Cari di halaman |
| Ctrl+Tab, Ctrl+1…9 | Pindah tab |
| Alt+← / Alt+→ / Alt+Home | Kembali / maju / beranda |
| F5, F11, F12 | Muat ulang, layar penuh, devtools |
| Ctrl+= / Ctrl+- / Ctrl+0 | Zoom |

## MCP server (untuk AI)

Cara termudah: buka **Pengaturan → AI & MCP → Salin prompt**, lalu tempel ke AI Anda. Prompt
itu tidak berisi path: AI mencari sendiri file servernya (lewat `launch.json` di folder data
AdFree Browser, atau mencari `mcp/server.mjs` di folder instalasi), lalu mendaftarkannya dengan
cara resmi aplikasinya (Claude Code, Codex, Gemini CLI, Claude Desktop, Cursor, Windsurf,
VS Code) dan mengujinya.

Manual (Claude Code):

```bash
claude mcp add adfree-browser --scope user -- node "<folder ini>/mcp/server.mjs"
```

Tool: `browser_state`, `browser_open`, `browser_navigate`, `browser_tab`, `browser_read`,
`browser_screenshot`, `browser_click`, `browser_type`, `browser_key`, `browser_scroll`,
`browser_wait`, `browser_eval`, `browser_profiles`, `browser_adblock`. Klik dan ketikan dikirim
sebagai input mouse/keyboard sungguhan. Jika browser belum terbuka, server membukanya sendiri.

Keamanan: API kontrol hanya mendengar di `127.0.0.1` dengan token acak di
`%APPDATA%\adfree-browser\mcp.json`; permintaan dari halaman web ditolak. Matikan kapan saja
di Pengaturan → AI & MCP.

## Jendela "Windows Security — Making sure it's you"

Muncul saat situs (misalnya login Google) meminta passkey atau kunci keamanan USB. AdFree
Browser kini mematikan permintaan itu secara default, jadi Google langsung meminta sandi.
Jika Anda memang memakai passkey, nyalakan di Pengaturan → Umum → Passkey & kunci keamanan.

## Batasan

- Google menolak login dari browser berbasis Electron ("This browser or app may not be
  secure"). Di halaman login Google, AdFree Browser (Windows) melengkapi tanda pengenal Chrome
  asli yang tidak dimiliki Electron; diuji: Google lanjut ke langkah akun. Google bisa mengubah
  aturannya kapan saja. Di Android login Google belum diuji.
  Nama/email akun dibaca dari Google dengan panggilan yang sama seperti Chrome (ListAccounts);
  diuji dengan contoh jawaban, belum dengan akun asli.
- DuckDuckGo tidak bisa dibuka dari jaringan di Indonesia (diblokir), jadi pilih mesin
  pencari lain.
- YouTube terus mengubah cara iklannya. Perbaikan datang lewat daftar uBO quick-fixes yang
  dibaca otomatis; jika YouTube bermasalah, matikan "buang data iklan" di Pengaturan (iklan
  tetap dilewati otomatis).

## Uji diri

```bash
npm run selftest -- --user-data=./.test-profile --out=./test-output
```

Membuka beberapa halaman uji (adblock-tester.com, fivefilters, YouTube), menyimpan tangkapan
layar dan `report.json`. `--api` menguji profil (tambah, default, edit, isolasi cookie).
`--urls=a,b,c`, `--wait=ms`, `--bg=<foto/video>` untuk uji latar.

## Lisensi pihak ketiga

Mesin filter: [@ghostery/adblocker](https://github.com/ghostery/adblocker) (MPL-2.0). Daftar
filter milik pembuatnya masing-masing (uBlock Origin GPL-3.0, EasyList GPL-3.0/CC BY-SA,
ABPindo).
