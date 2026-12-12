# Tech Startup Empire · Rencana eksekusi

> Status 25 November 2026: desain selesai. Visual, aset 3D, audio, dan build menunggu izin pemilik. Jangan mulai Fase 2 sebelum pemilik memberi izin visual.

Tick `- [x]` hanya setelah item bekerja dan sudah diperiksa. Jangan hapus fase yang belum selesai.

## Fase 1 · Desain

- [x] GDD lengkap 17 bagian, 5.794 kata, 25 tabel
- [x] Blueprint peta: 12 plot, hub, layout plot, tampak samping, ukuran
- [x] Daftar aset visual: 3 NPC, 37 prop, 16 ikon, 4 aset rilis, tanpa gambar
- [x] Rencana eksekusi ini
- [x] Log eksekusi pertama
- [x] Pemeriksaan GDD dan creative-edge

## Fase 2 · Visual dan aset

Menunggu izin pemilik. Tidak ada gambar, model, atau audio yang dibuat pada 25 November 2026.

- [ ] Pemilik memberi izin visual (gerbang; jangan mulai tanpa ini)
- [ ] Batch Flow pertama: 12 ikon UI + 4 ikon toko + 4 aset halaman rilis = 20 gambar
- [ ] Blockout Studio: hub 80 × 80, 12 plot 50 × 50, jalan lingkar, jalan penghubung
- [ ] Shell tahap: garasi, studio, kampus, menara, mezzanine, dek atap
- [ ] Prop Studio: dropper Tier 1–6, conveyor, collector CPU/server, upgrader x2/x5, panel beli, terminal rilis, meja NPC
- [ ] Hub: air mancur, papan peringkat, altar IPO, toko, peti harian, Wall of Firsts
- [ ] NPC R15: Junior Dev, Senior Dev, QA Tester
- [ ] Animasi NPC: idle, walk, type, cheer, sip mug, check clipboard
- [ ] Audio ElevenLabs: musik 4 lapisan, SFX dropper, conveyor, collector, rilis, flop, IPO
- [ ] Upload Open Cloud dan masukkan ke Studio, catat ID di `assets/tech-startup-empire/roblox-ids.md`

## Fase 3 · Build

- [ ] Klaim plot, spawn di depan garasi, 12 plot per server
- [ ] Dropper, conveyor, collector, upgrader, object pool 40 part per plot
- [ ] Tombol beli, validasi harga dan prasyarat di server
- [ ] Jendela rilis: charge 0–300, freshness, bonus produk, lantai produk
- [ ] NPC hire/fire/assign, Senior Dev, QA Tester
- [ ] IPO, Rebirth Point, District 2, Dropper Tier 6
- [ ] DataStore, autosave 60 detik, session lock, BindToClose
- [ ] HUD, panel beli, terminal rilis, Products, Milestones, Shop
- [ ] Tutorial 8 langkah, keyboard dan sentuh, pemain baru saja
- [ ] Papan peringkat global dan server, peti harian
- [ ] Panel admin Studio-only dengan satu perintah per sistem

## Fase 4 · Verifikasi

- [ ] Playtest keyboard: beli, rilis, NPC, IPO
- [ ] Playtest sentuh: tombol 56 piksel, safe area, tutorial
- [ ] Tutorial sebagai pemain baru, lalu rejoin sebagai pemain lama
- [ ] Stress test 12 pemain, 12 plot, 480 part
- [ ] Ekonomi: pembelian pertama < 10 detik, rilis pertama < 3 menit, IPO 45–60 menit
- [ ] Anti-exploit: jarak 12 stud, rate limit 10/detik, server authority
- [ ] Perbaiki setiap bug yang ditemukan
- [ ] Bandingkan hasil dengan GDD dan blueprint

## Fase 5 · Rilis Roblox

- [ ] Ikon 512 × 512, 3 thumbnail 1920 × 1080, ikon pass dan produk (Flow)
- [ ] Game pass dan developer product dibuat dengan regional pricing, dibaca balik dari Roblox
- [ ] Harga di layar dari MarketplaceService, bukan angka tetap
- [ ] Release gate: panel admin dihapus, laporan 0 tersisa
- [ ] Publish, halaman rilis, public
- [ ] Semua cek di `roblox-gdd-ship/references/release.md` lulus

## Catatan

- Visual ditunda atas permintaan pemilik. Fase 2 tidak dimulai sampai ada izin.
- Tidak ada aset, peta, logo, atau musik dari game lain.
- Panel admin hanya di Studio dan tidak pernah ikut rilis.
- Setiap item yang selesai dicatat di `execution-log.md` pada hari yang sama.
