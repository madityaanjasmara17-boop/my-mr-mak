# SULUR: 100 Hari di Hutan Kelabu · Rencana Eksekusi

Centang (`- [x]`) hanya setelah fitur atau aset benar-benar selesai, dijalankan, dan diverifikasi.

## Daftar Rute Aset 3D dan Dunia (`asset · tool · reason`)

- `peta-hutan-kelabu` · Studio · terrain 5 biome, jalan raya, sel 50×50 stud, dan Dinding Awan paling ringan di engine
- `bangunan-zona-dan-base` · Studio · seluruh bangunan (Pos Ranger, Kamp Penebang, Klinik, Tambang, Pos Karantina, Fasilitas Akar, Helipad, pagar, menara) terbuat dari Parts/Terrain
- `penyintas` · Hyper3D (detail) → Blender · karakter R15 default; 4 view Flow, detail + bake + rig R15 di Blender
- `anjing-ranger` · Hyper3D (detail) → Blender · anjing pendamping organik berbulu; 4 view Flow, cleanup + rig quadruped di Blender
- `pedagang-kabut` · Hyper3D (production) → Blender · NPC berkerudung statis; Quad 6k + rig R15/statis di Blender
- `terinfeksi-pejalan` · Hyper3D (production) → Blender · kroco T1 organik; Quad 6k, optimasi ≤10k tris + rig R15
- `gagak-spora` · Hyper3D (production) → Blender · burung terinfeksi bersayap; Quad 5k + rig sayap di Blender
- `pelari` · Hyper3D (production) → Blender · musuh T2 organik; Quad 6k + rig R15
- `serigala-terinfeksi` · Hyper3D (production) → Blender · serigala T2 empat kaki; Quad 6k + rig quadruped
- `peludah-asam` · Hyper3D (production) → Blender · makhluk T3 berkantung spora; Quad 7k + rig R15
- `penyergap-pohon` · Hyper3D (production) → Blender · makhluk T3 berkamuflase sulur; Quad 7k + rig R15
- `pelolong` · Hyper3D (production) → Blender · makhluk T3 mulut lebar; Quad 7k + rig R15 dan rahang
- `gembung` · Hyper3D (production) → Blender · makhluk T4 menggelembung; Quad 7k + rig R15
- `bongkah` · Hyper3D (detail) → Blender · tank T4 kulit kayu batu & akar; Quad 20k + bake Normal/AO + ≤12k tris + rig R15
- `pemburu-kabut` · Hyper3D (production) → Blender · penguntit T4 bercakar panjang; Quad 7k + rig R15
- `ahli-sulur` · Hyper3D (detail) → Blender · elit T5 berjubah akar hidup; Quad 20k + bake + ≤12k tris + rig R15
- `berserker` · Hyper3D (detail) → Blender · elit T5 berotot sulur merah; Quad 20k + bake + ≤12k tris + rig R15
- `komandan-karantina` · Hyper3D (detail) → Blender · Boss 1 berzirah militer retak; Quad 25k + bake Normal/AO + ≤15k tris + rig R15
- `induk-sulur` · Hyper3D (detail) → Blender · Boss 2 massa akar & bunga spora raksasa; Quad 25k + bake + ≤15k tris + rig boss
- `genset-base` · Blender · mesin geometris bersudut tepat & kipas berputar (1 bagian per waktu)
- `mesin-hari` · Blender · perangkat silinder & panel indikator presisi Mk1–Mk4
- `turret-otomatis` · Blender · dudukan tripod & laras berputar terpisah
- `rpg-pemusnah` · Blender · peluncur roket lurus presisi & teropong
- `laser-pemangkas` · Blender · prototipe senapan energi & tabung daya terpisah
- `senjata-api-9` · Blender · 9 senjata api (Pistol sampai LMG) dengan magasin presisi
- `jatuhan-logistik` · Blender · peti suplai logam militer bersudut & kait parasut
- `brankas-zona` · Blender · brankas baja dengan pintu berengsel & keypad 3 digit
- `animasi-karakter-dan-musuh` · Blender · semua klip gerak hand-keyed (tebang, tembak, reload, 13 animasi muncul, serang, mati)

---

## Fase 1 · Desain & Blueprint
- [x] Impor naskah GDD sumber ke `projects/sulur-100-hari-di-hutan-kelabu/gdd-source.md`
- [x] Rapikan `gdd.html` dalam bahasa Indonesia (17 bagian wajib, Pembeda & Jarak Klon, Tutorial, Kontrol, Monetisasi, Perintah Admin, Halaman Rilis, lulus `periksa-gdd.mjs` & `generic-check.mjs --gdd`)
- [x] Susun `map-blueprint.html` (skema dunia Random Seed 2.000×2.000 stud tanpa lokasi zona tetap, layout Base Awal 200×200 stud, metrik Roblox Studio)
- [x] Susun daftar rute aset dan `prompts.md` (<25 kata per item, lulus `check-prompts.mjs`)

## Fase 2 · Visual & Referensi Google Flow
- [x] Hasilkan batch gambar konsep/T-pose di Google Flow lewat AdFree Browser dan simpan ke `visuals/` (21/21 gambar Batch 1 tersimpan & diperiksa)
- [ ] Hasilkan Batch 2 (`penyergap-pohon`, `pelolong`, ikon item toko, dan 4 sudut `back`/`left`/`right` untuk 7 model Hyper3D mode detail)
- [x] Lengkapi `visuals.html` dengan seluruh gambar Batch 1 yang terverifikasi (perbarui lagi saat Batch 2 masuk)

## Fase 3 · Model 3D, Rig, dan Animasi
- [ ] Konfirmasi estimasi kredit Hyper3D dengan pengguna lalu jalankan `hyper3d` MCP (`Gen-2.5-High`, Quad, 1 generasi per aset)
- [ ] Perbaiki mesh AI, tambah detail gratis (mata/mulut 3D, sculpt, bake Normal/AO), dan optimasi ke anggaran tris Roblox di Blender
- [ ] Modelkan prop presisi dan 9 senjata api + Senjata Rahasia di Blender (satu bagian per waktu)
- [ ] Rig R15 / quadruped dan key seluruh animasi secara manual di Blender
- [ ] Ekspor ke `assets/sulur-100-hari-di-hutan-kelabu/` dan unggah via `scripts/roblox-upload.mjs`

## Fase 4 · Audio
- [ ] Hasilkan ambience hutan, sirene genset, suara tembakan (60–200 stud), dan tema boss lewat ElevenLabs API (`npm run voices`)
- [ ] Hasilkan suara siaran Radio Sari dan Pedagang Kabut di situs MiniMax Audio (AdFree Browser)

## Fase 5 · Implementasi Dunia & Sistem Roblox Studio
- [ ] Bangun `studio-only/` panel admin khusus Roblox Studio (`StudioOnly`, `STUDIO_ONLY_ADMIN_PANEL`, F2 / ADMIN)
- [ ] Bangun blockout peta 2.000×2.000 stud, generator 5 biome acak per seed, Base Awal 200×200 stud, dan modul 7 Zona Kunci di Roblox Studio
- [ ] Implementasi `WorldSeedService`, `CellStreamer` (50×50 stud), Validator Seed, dan Dinding Awan
- [ ] Implementasi `DayNightService` (malam tanpa timer, Multiplier ×1–×11, Bloodmoon), `GensetService` (Lv1–Lv8), dan `SpawnDirector` (batas 100 aktif)
- [ ] Implementasi `EnemyAI` (12 tipe musuh + 13 animasi muncul + 2 Boss), `CraftingService`, `WeaponService` (9 senjata api, RPG Pemusnah, Laser Pemangkas), dan `ClassService` (10 Class di Meja Perlengkapan Base)
- [ ] Implementasi HUD/UI bebas lobi, Tutorial 5 langkah pemain baru, `SaveService` (DataStore & server privat berkode), dan integrasi Toko (harga dinamis `MarketplaceService`)

## Fase 6 · Verifikasi & Playtest
- [ ] Uji Studio Start Play tanpa klik apa pun: pemain langsung di lapangan base dan langkah 1 tutorial aktif
- [ ] Uji tutorial lengkap di keyboard dan emulator sentuh HP, lalu uji ulang masuk sebagai pemain lama (tutorial tidak muncul lagi)
- [ ] Uji seluruh 17 perintah admin, pembelian uji Game Pass / Developer Product, serta Ending A, Ending B, dan Simbiosis
- [ ] Profil performa: FPS PC 60 / HP ≥ 30, part terlihat < 15.000, musuh aktif ≤ 100, server Heartbeat < 12 ms

## Fase 7 · Rilis Roblox
- [ ] Hasilkan ikon 512×512, 3+ thumbnail 1920×1080, dan ikon item toko lewat Google Flow
- [ ] Buat seluruh Game Pass dan Developer Product dengan Regional Pricing aktif dan terverifikasi (`scripts/roblox-release.mjs monetize`)
- [ ] Jalankan Release Gate (0 script `StudioOnly` tersisa), terbitkan place, lengkapi halaman rilis, dan buka ke Publik (`scripts/roblox-release.mjs status` lulus penuh)
- [ ] Pasang kembali panel admin `StudioOnly` di Studio pasca-publish
