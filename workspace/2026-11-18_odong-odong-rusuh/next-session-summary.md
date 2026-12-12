# Odong-Odong Rusuh — Ringkasan Sesi Lanjutan

Tanggal: 20 Nov 2026. Place ID 84432299119420, universe 10777493049. Studio mode: Edit.

## Selesai
- 16 NPC R15 dibangun ulang di `Workspace.Map.ActiveNPCs` (KucingOyen tetap). Animasi idle/walk/run/sit via `ServerScriptService.OdongServer.NPCAnimator`. Wajah blink client di `StarterPlayerScripts.OdongClient.NPCFaceBlink`.
- `ServerStorage.MapKit` (~700 baris) builder prop alam + pasar + pantai + sawah + jembatan.
- `Workspace.Map.Scenery`: 133 pohon cincin + 258 pohon bukit, 3 gunung jauh + ridge + headland. FogStart 260, FogEnd 1500.
- `Workspace.Map.Sawah`: 4 padi, kanal, saung, sawah penuh.
- `Workspace.Map.AlunAlun.PohonBeringin`: beringin 195 part + lampu gantung baru (strand sagging).
- SpawnBays ditone-down: mat transparent, garis cream tipis.
- `PasarSenggol`: +6 los pasar Kit.stall, jalur jalan bertegel, peti/karung, lampu gantung, tempat sampah.
- `PantaiKelapa`: payung canopy conical 8 rusuk, +2 perahu pasir + 1 perahu dermaga, rumput bukit, batu, kayu apung, kerang, busa bergelombang.
- `TutorialWayfindingClient`: waypoint ring diganti cincin neon 22-segmen + beam; highlight fill 0.85.
- `ZZTest` (RumahUji) masih ada.
- Part total ~5,411.

## Selesai (sesi 20 Nov 2026 lanjutan)
- Beach back edge (z≈157) softened: folder `TepiPantai` dengan 24 skirt wedge + 28 lidah pasir + 22 rumput + 18 batu.
- `ServerStorage.MapKit`: `Kit.model` yang hilang ditambahkan; `Kit.cone` dibuat ulang sebagai kerucut wedge 8-sektor; `Kit.umbrella` dibangun ulang persis model terverifikasi (kanopi wedge conical R=4.9 H=2.3, valance, finial); `Kit.wedge` yang terhapus dipulihkan.
- Net pantai: tiang dasar & tiang di-recolor jadi kayu; jaring dibagi 3 segmen dengan sag tengah; tali atas sag.
- Playtest Server: 24 NPC spawn tanpa error; viewport beach terverifikasi. Cloud save Versi 67 (TeamCreate, notesSaved).

## Selesai (sesi 20 Nov 2026 lanjutan ke-2)
- 16 `Map.Kampung.RumahN.Kebun` dibangun ulang dengan `Kit.kampungYard` (~249 part/rumah): pagar 3 sisi + gerbang, pohon pisang, bambu, jemuran, pot, tempat sampah, rambu, bedeng sayur, batu pijakan, plus ayam & tumpukan kayu hasil selamat dari `HalamanBelakang` (folder itu dikosongkan).
- `Map.JembatanGantung.BendunganSungai` (312 part): kedua ujung sungai ditutup boulder field + batu tepi air + kerikil + rumpun rumput air, `DasarSungai` tenggelam. `BatuUjung` lama (10 batu mengambang) dihapus.
- `BengkelMasBro.MasBroMekanik` diverifikasi lengkap (R15 + topi + kunci inggris, `PrimaryPart = HumanoidRootPart`) sehingga wayfinding punya target.
- `TamanBermain`: `AnakTangga` yang menumpuk vertikal (5 papan tanpa undakan, platform tak bisa dicapai) diganti `TanggaMenara` — 8 blok kayu berundak + pegangan kayu 2 sisi.
- `VehicleCameraClient`: guard kursi diperluas (`VehicleSeat` lokomotif **atau** `Seat` gerbong lewat `PrimaryPart` bernama `Chassis`/`CartChassis`), dan boom diganti `Spherecast` agar kamera berhenti di depan dinding (clamp lama 6.5 bisa menembus dinding).
- Playtest client: boom 22/12 stabil, klakson memicu `NPC_Wave` (PakHar), koin & tutorial jalan, konsol bersih. `save_place` Versi 74.

## Selesai (sesi 20 Nov 2026 lanjutan ke-3)
- Audio koin & boing diperbaiki. `SoundIds.Coin` → `rbxasset://sounds/electronicpingshort.wav` (0.72 s) dan `SoundIds.Boing` → `rbxasset://sounds/bass.wav` (1.01 s): aset bawaan client, jadi tidak bergantung pada asset id milik akun lain (yang dulu gagal dengan "Asset type does not match requested type"). 16 kandidat `rbxasset://sounds/*` diuji `IsLoaded` lebih dulu; 4 di antaranya (`swoosh`, `impact_generic`, `plasticimpact`) ternyata tidak ada.
- `CoinVFXClient` kini `require` `GameConfig` dan memakai `config.SoundIds.Coin`, jadi id koin tidak lagi di-hardcode di dua tempat.
- Boom kamera diperbaiki: spherecast dulu berhenti pada bohlam `Map.AlunAlun.PohonBeringin.RangkaianLampu` berukuran 0.4×0.5×0.4 di ketinggian 9, sehingga boom kolaps dari 25.1 ke 10.0 dan pandangan driver tertutup atap. Sekarang sweep melewati bagian berukuran ≤1.6 stud (maks 5 bagian per frame, filter dibuat ulang tiap frame) dan hanya berhenti di geometri besar.
- Playtest client: boom 25.1 saat diam dan 26.1 saat jalan, `CameraType.Scriptable`, chime koin `loaded=true playing=true`, konsol client & server 0 error. `save_place` Versi 76 (TeamCreate).

## Selesai (sesi 20 Nov 2026 lanjutan ke-4)
- Perluasan dunia: terrain datar untuk distrik baru; 505 pohon scenery dihapus.
- Roda bulat (hapus CylinderMesh, tambah hub cap + grip); speed bump jadi silinder bulat dengan 3 band kuning.
- Distrik baru: KotaBaru (ruko, hotel, pasar, taman, terminal, masjid, alun-alun), HutanSukaria, DesaSawah, TamanAtraksi (stunt pad + mega jump + bus jump), PantaiBaru, GerbangBalap (8 gate balapan), JalanBaru (outer loop + causeway + jembatan).
- VehicleManager: `SummonVehicle` (panggil odong 16 stud di depan, cooldown 4s), radius reset 520, `_G.ActiveOdongVehicles`.
- QuestManager: 6 misi utama + 3 misi harian, reset per hari UTC, `_G.QuestReport`, remotes QuestUpdate/DailyUpdate/ClaimDaily/QuestToast, watcher drive-distance + zona desa.
- RaceManager: 8 checkpoint, countdown 3-2-1, teleport ke start, reward 150 + 100 jika rekor, lapor quest.
- StuntManager: air time + flip, reward koin, lapor quest air.
- CoinPickupManager: 48 koin tersebar per distrik, spin, collect radius 9, respawn 25s, popup.
- Hook `_G.QuestReport` ke bump (EconomyAndSantai) dan penumpang naik (PassengerManager).
- QuestClient UI: kartu misi gaya tiket, PANGGIL ODONG (G), MULAI BALAP + MISI HARIAN (M), HUD balapan, countdown, popup stunt, toast, panel harian.
- Bersihkan objek sementara: `Workspace.ZZWheelTest`, `Workspace.ZZPreviewLoco` destroyed; `Workspace.Map.ZZTest` tidak ditemukan.
- Playtest server: konsol 0 error (NPCDirector 24 npcs, NPCAnimator ready).

## Selesai (sesi 20 Nov 2026 lanjutan ke-5)
- Bug fix kritis: `VehicleManager` hung pada `WaitForChild("SummonVehicle")` karena remote tidak pernah dibuat → sekarang dibuat via ensureRemote; kendaraan kini spawn (VehicleSeats=1).
- Tambah loop existing players di VehicleManager agar kendaraan spawn di Studio playtest.
- QuestClient: daily panel accent bar 5x tinggi (UDim2 scale 5→0,5px) diperbaiki.
- QuestClient: hapus `card.Visible=true` prematur; card muncul setelah QuestUpdate.
- CoinPickupManager: hapus double-count daily coin (explicit QuestReport "coin" dihapus, hookCoins menangani).
- Verifikasi: StartRace flow OK (RaceHud visible + countdown 3), SummonVehicle fired tanpa error, console 0 error.

## Belum
- Publikasi publik: `roblox-release.mjs status` → 404 karena `ROBLOX_CREATOR_ID` di `.env` (11711659940) bukan pemilik place (8242146670); browser AdFree juga belum login Roblox.
- Playtest client penuh (summon G, misi, balapan, stunt, koin, UI) — belum diuji.
- Playtest 60 FPS di build live (Studio playtest 43 FPS, bukan acuan).
- Musik odong-odong via ElevenLabs (butuh Paid Plan Music API).
- Musik latar masih `rbxassetid://1843404009`; belum diganti lagu odong-odong sendiri.
- Release blocker menunggu konfirmasi user: age gate 16+ (enroll Kids & Select berbayar 1.000 R$ refundable), polish ikon/thumbnail, lengkapi detail store.

## Next move
1. Playtest client penuh: summon odong (G), misi (kartu tiket + toast), balapan (gate/checkpoint + countdown + HUD), stunt (air+flip popup), koin (spin + collect + respawn), panel harian (M) + AMBIL. Perhatikan Output error.
2. Publikasi game (user tekan Alt+P; agent tidak bisa `save_place` publish). Pastikan semua check lulus.
3. Buat API key Open Cloud di akun pemilik place (8242146670) dengan scope `universe:read/write`, `universe-places:write`, `legacy-universe:manage`, `game-pass:*`, `developer-product:*`, lalu `node scripts/roblox-release.mjs experience|monetize|public assets/odong-odong/release.json`.
4. Atau login Roblox di browser AdFree lalu atur visibilitas lewat Creator Hub.
5. Konfirmasi release blocker: age gate 16+ (enroll Kids & Select berbayar 1.000 R$ refundable), polish ikon/thumbnail, lengkapi detail store.
6. Playtest 60 FPS setelah live.
7. Ganti musik latar dengan lagu odong-odong ElevenLabs setelah paket Paid Plan tersedia.

## Catatan teknis
- `require()` cache: clone module dulu (`module:Clone()`, rename, require, destroy).
- `Kit.bamboo` adalah fungsi builder, bukan warna; warna bambu = `C(186,194,122)`.
- Studio MCP screenshot menampilkan jendela game; frame bisa stale 1-2.
- Studio sedang Edit mode, bukan Play, saat terakhir dicek.
- Tutorial ring kuning besar adalah client-only, tidak terlihat di server DataModel.
- Objek sementara `Workspace.ZZWheelTest`, `Workspace.ZZPreviewLoco`, `Workspace.Map.ZZTest` sudah dibersihkan (20 Nov 2026 lanjutan ke-4).