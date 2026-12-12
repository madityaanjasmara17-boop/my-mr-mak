# Pesta Banting · Rencana eksekusi

Centang item (`- [x]`) hanya setelah selesai dikerjakan dan diverifikasi. Semua fase dipertahankan dari awal desain sampai rilis di Roblox.

## Daftar aset dan jalur pembuatan (Route table)

Setiap aset diputuskan alat pembuatannya sesuai aturan `hyper3d-blender-studio-router`:

- `Alun-Alun Banting (4 distrik, Teras Awal, pagar kaca pantul) · Studio · dunia tempat pemain berjalan dari Parts, Unions dan material Roblox`
- `Taman Bantal & Panggung Piñata Pusat · Studio · plaza tengah, zona bebas hantaman dan ubin gelembung`
- `Klaster properti rapuh (kaleng kerupuk, kaca gula, kubikel, meja, piring, printer, kursi, troli) · Studio · objek kotak/silinder cepat dari Parts dan kloning terstruktur`
- `Budi Bantal (NPC) · Hyper3D production → Blender · karakter R15 bermantel bantal; Gen-2.5-High Quad ringan, rig R15 & animasi di Blender`
- `Pak Mandor Pusing (NPC) · Hyper3D production → Blender · pekerja kantor R15 berdasi; Gen-2.5-High Quad ringan, rig R15 & animasi di Blender`
- `Kucing Karet (maskot taman) · Hyper3D production → Blender · bentuk organik membulat halus; rig & animasi pantul di Blender`
- `Piñata Kaleng Raksasa (bos acara) · Hyper3D production → Blender · kaleng kerupuk rumbai raksasa; cek skala & pecah bertahap di Studio`
- `6 Alat pukul mainan (Palu Busa, Guling Kapuk, Sapu Ijuk Turbo, Raket Nyamuk, Ketapel Semangka, Gada Kentongan) · Blender · prop pengukur tepat di genggaman R15`
- `Animasi ayun, lempar, guling Bola Pental, Pantul Balik, sapaan NPC · Blender · semua klip dikeyframe manual di Blender`
- `Musik marimba santai, SFX kaca pecah pentatonik, pop gelembung, boing, lonceng pesta · ElevenLabs API · audio non-suara karakter via npm run voices`
- `Gumaman reaksi NPC (Budi Bantal & Pak Mandor) · MiniMax Audio · suara karakter langsung di AdFree Browser`

---

## Fase 1 · Desain
- [x] GDD lengkap berbahasa Indonesia sesuai template, melewati `periksa-gdd.mjs` dan `creative-edge generic-check.mjs --gdd`
- [x] Blueprint peta lengkap skala stud untuk 80 pemain (`map-blueprint.html`)
- [x] Konsep visual, referensi karakter, ikon, dan thumbnail dibuat nyata di Google Flow dan dipasang di `visuals.html`

## Fase 2 · Aset
- [ ] Gambar tampak depan T-pose / tegak semua karakter dan prop dalam pesan batch bernomor (Google Flow)
- [ ] Tambahan 3 sudut pandang (`back`, `left`, `right`) untuk aset Hyper3D (`Budi Bantal`, `Pak Mandor`, `Kucing Karet`, `Piñata Kaleng`) dari gambar depan yang disetujui
- [ ] Model produksi di Hyper3D melalui MCP (`Gen-2.5-High`, Quad ringan), lalu diperiksa dan dirapikan di Blender
- [ ] Model presisi 6 alat pukul dibangun satu bagian demi satu bagian di Blender
- [ ] Rig R15 dan animasi manual di Blender untuk karakter, maskot, dan ayunan alat
- [ ] Simpan semua aset final ke `assets/pesta-banting/`, unggah lewat `scripts/roblox-upload.mjs`, dan catat ID di `roblox-ids.md`
- [ ] Panel admin khusus Studio (`projects/pesta-banting/studio-only/`) dengan 1 perintah per sistem (tag `StudioOnly` & penanda `STUDIO_ONLY_ADMIN_PANEL`)
- [ ] Musik dan efek suara dari ElevenLabs API + gumaman NPC dari MiniMax Audio

## Fase 3 · Bangun di Studio
- [ ] Blockout peta 360 × 360 stud di Roblox Studio terbuka dan uji jalan kaki / navigasi
- [ ] Bangun 4 distrik rapuh, Teras Awal, Taman Bantal, dan Jalur Lingkar Gelembung lengkap dengan pencahayaan sore (`ClockTime 16,5`)
- [ ] Sistem inti server: penghancuran klaster + regenerasi awan 45 detik, sistem Bola Pental 2,0 detik (bagi poin 100%/100%), Pantul Balik, dan siklus Pesta Server 95 detik (4 peristiwa)
- [ ] Render serpihan pecahan di klien (maks 180 part aktif) untuk performa stabil 80 pemain
- [ ] UI dan HUD tipis (<12% layar ponsel): Meteran Lega, Meteran Pesta Server, slot alat, Toko Mainan, dan Album Stiker
- [ ] Tutorial pemain baru 3 langkah langsung di Teras Awal (keyboard + sentuh, anti-buntu, tidak menjual sebelum selesai)

## Fase 4 · Verifikasi
- [ ] Playtest seluruh mekanik dan 4 peristiwa pesta bersama bot uji keramaian di Studio
- [ ] Uji tutorial sebagai pemain baru (keyboard dan emulator sentuh) dan pastikan tidak muncul lagi saat masuk ulang sebagai pemain lama
- [ ] Uji pembelian seluruh Game Pass dan Developer Product di Studio (`MarketplaceService:GetProductInfoAsync` & `ProcessReceipt`)
- [ ] Perbaiki semua bug dan ukur anggaran part (< 7.000) serta FPS rasio ponsel

## Fase 5 · Rilis (Roblox)
- [ ] Lengkapi dan verifikasi ikon 512×512, thumbnail 16:9, serta ikon setiap Pass dan Produk di Google Flow
- [ ] Terbitkan Game Pass dan Developer Product via `scripts/roblox-release.mjs monetize` dengan Regional Pricing aktif dan terbaca kembali
- [ ] Jalankan Release Gate: pastikan 0 skrip `StudioOnly` tersisa di place
- [ ] Publikasikan place, isi halaman rilis (maks 80 pemain), atur status Public, dan verifikasi seluruh cek rilis lulus
