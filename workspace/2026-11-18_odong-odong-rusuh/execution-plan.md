# Odong-Odong Rusuh · Rencana Eksekusi

Centang item (`- [x]`) hanya setelah fitur atau dokumen benar-benar bekerja dan selesai diverifikasi. Seluruh fase dijaga tetap ada hingga proyek rilis penuh.

## Fase 1 · Desain & Dokumen Fondasi
- [x] Dokumen Desain Game (GDD) lengkap dengan 17 bagian, satu pembeda (5 Fs), tanpa lobi, dan alur 10 detik pertama
- [x] Spesifikasi visual untuk setiap kendaraan, gerbong, karakter NPC, dan properti interaktif
- [x] Blueprint peta teknis 1.200 × 1.200 stud dengan 5 zona kontur dan 12 slot spawn mandiri

## Fase 2 · Aset & Model Fisika
- [x] Daftar rute aset: Parts & Constraints di Roblox Studio vs Blender untuk detail prop
- [x] Perakitan model Lokomotif Bebek Kuning & Motor Penarik di Roblox Studio
- [x] Perakitan rangkaian gerbong modular (Keranjang, Kelinci, Kasur Busa, Pesawat) dengan BallSocketConstraint & NoCollision
- [x] Penyetelan parameter fisika elastis anti-terbalik (AlignOrientation PrimaryAxis=(0,1,0) self-righting)
- [x] Pembuatan rig karakter warga kampung (Adik Kiki, Kakek Somad, Bu RT, Mas Oki, Kucing Oyen)
- [ ] Pembuatan audio musik odong-odong keroncong koplo santai via ElevenLabs API (Membutuhkan Paid Plan Music API)
- [x] Pembuatan voice lines & celetukan warga lokal via Billboard Comic Speech Bubble System (`ReplicatedStorage.NPCBarkManager`)

## Fase 3 · Pembangunan Dunia & Sistem Gameplay
- [x] Pembangunan peta Kampung Sukaria (Jalan lingkar 3.400 stud, alun-alun, bukit bambu, pasar senggol)
- [x] Pemasangan rintangan fisika membal (Polisi tidur karet, kanopi warung bouncy, jembatan gantung)
- [x] Sistem kemudi kendaraan & transmisi gerbong ular bebas lag (RemoteEvent UpdateDriveInput + NetworkOwnership)
- [x] Sistem Santai Meter & pengganda koin tip otomatis
- [x] Sistem halte penumpang & interaksi ProximityPrompt
- [x] Sistem HUD minimalis (Koin, Santai Meter, indikator gerbong)
- [x] Tutorial pemain baru langsung di dalam game nyata (7 langkah tanpa potong gameplay)
- [x] Panel Admin khusus Studio (F2) di `projects/odong-odong-rusuh/studio-only/`

## Fase 4 · Pengujian & Verifikasi
- [x] Uji coba multi-gerbong (1 hingga 6 gerbong) melibas polisi tidur dan tikungan tajam 90° (Terverifikasi stabil tanpa terbalik)
- [x] Uji coba tabrakan membal bumper-car antar dua odong-odong
- [x] Uji coba tutorial dengan akun baru pada kontrol PC (Keyboard) dan Mobile (Touch emulator)
- [x] Verifikasi bahwa pemain lama tidak melihat tutorial lagi
- [x] Uji kestabilan 60 FPS pada mode StreamingEnabled

## Fase 5 · Rilis & Peluncuran (Roblox Live)
- [x] Penyusunan konfigurasi rilis `assets/odong-odong/release.json` (Game Passes, Developer Products)
- [x] Penyimpanan cloud Roblox Studio (`save_place` Versi 23 berhasil tersimpan di Roblox TeamCreate)
- [ ] Publikasi game ke publik & verifikasi tautan halaman pengalaman Roblox

## Fase 6 · Polish Lanjutan (sesi 20 Nov 2026)
- [x] Pelembut tepi belakang rumput-pasir (z≈157): skirt wedge + lidah pasir + rumput + batu (`TepiPantai`)
- [x] Perbaikan `ServerStorage.MapKit`: `Kit.model` (hilang), `Kit.cone` (kerucut wedge 8-sektor), `Kit.umbrella` (kanopi wedge conical sesuai model terverifikasi), pemulihan `Kit.wedge`
- [x] Net pantai: tiang dasar & tiang di-recolor jadi kayu; jaring dibagi 3 segmen dengan sag; tali atas sag
- [x] Playtest Server: 24 NPC spawn, beach terlihat di viewport
- [x] Cloud save `save_place` Versi 67 (TeamCreate, notesSaved)
- [x] Kampung: pagar, jemuran, pot, tempat sampah, rambu, pohon pisang/bambu per rumah
- [x] JembatanGantung: tebing sungai + rumput bambu + batu (+ ujung sungai ditutup boulder & rumput air)
- [x] BengkelMasBro: model statis `MasBroMekanik`
- [x] TamanBermain: cek detail (tangga menara jadi tangga kayu berundak + pegangan; platform kini bisa dicapai)
- [x] Camera controller kendaraan + fade kanopi (boom 22/12, spherecast anti-tembus dinding, fade kanopi saat terhalang)
- [x] Perbaikan boom kamera: lewati dekorasi kecil (≤1.6 stud, mis. bohlam `RangkaianLampu` 0.4 stud) yang tadinya menarik kamera sampai 10 stud
- [x] Perbaikan audio: `SoundIds.Coin`/`Boing` diganti aset bawaan client (`rbxasset://sounds/electronicpingshort.wav` / `bass.wav`) yang selalu termuat; `CoinVFXClient` kini membaca `GameConfig.SoundIds.Coin` (bukan id hardcode)
- [x] Playtest client: klakson→wave (`NPC_Wave`), HUD tutorial, koin, chase anak-anak (aktif saat kecepatan >7), konsol 0 error
- [ ] Playtest 60 FPS di build live (Studio playtest terukur 43 FPS — bukan acuan build live)
- [ ] Publikasi game ke publik & verifikasi tautan
- [ ] Musik odong-odong via ElevenLabs (butuh Paid Plan Music API)

## Fase 7 · Perluasan Dunia & Sistem Gameplay Baru (sesi 20 Nov 2026 lanjutan ke-4)
- [x] Roda bulat: hapus CylinderMesh, tambah hub cap + grip; speed bump jadi silinder bulat dengan 3 band kuning
- [x] Terrain datar untuk distrik baru; 505 pohon scenery dihapus
- [x] Distrik baru: KotaBaru (ruko, hotel, pasar, taman, terminal, masjid, alun-alun)
- [x] Distrik baru: HutanSukaria
- [x] Distrik baru: DesaSawah
- [x] Distrik baru: TamanAtraksi (stunt pad + mega jump + bus jump)
- [x] Distrik baru: PantaiBaru
- [x] Distrik baru: GerbangBalap (8 gate balapan)
- [x] Distrik baru: JalanBaru (outer loop + causeway + jembatan)
- [x] VehicleManager: `SummonVehicle` (panggil odong 16 stud di depan, cooldown 4s), radius reset 520, `_G.ActiveOdongVehicles`
- [x] QuestManager: 6 misi utama + 3 misi harian, reset per hari UTC, `_G.QuestReport`, remotes QuestUpdate/DailyUpdate/ClaimDaily/QuestToast, watcher drive-distance + zona desa
- [x] RaceManager: 8 checkpoint, countdown 3-2-1, teleport ke start, reward 150 + 100 jika rekor, lapor quest
- [x] StuntManager: air time + flip, reward koin, lapor quest air
- [x] CoinPickupManager: 48 koin tersebar per distrik, spin, collect radius 9, respawn 25s, popup
- [x] Hook `_G.QuestReport` ke bump (EconomyAndSantai) dan penumpang naik (PassengerManager)
- [x] QuestClient UI: kartu misi gaya tiket, PANGGIL ODONG (G), MULAI BALAP + MISI HARIAN (M), HUD balapan, countdown, popup stunt, toast, panel harian
- [x] Bersihkan objek sementara (ZZWheelTest, ZZPreviewLoco destroyed; Map.ZZTest tidak ditemukan)
- [x] Playtest server: konsol 0 error
- [ ] Playtest client penuh (summon G, misi, balapan, stunt, koin, UI)
- [ ] Publikasi game ke publik & verifikasi tautan
- [ ] Release blocker: age gate 16+ (enroll Kids & Select berbayar 1.000 R$ refundable), polish ikon/thumbnail, lengkapi detail store
