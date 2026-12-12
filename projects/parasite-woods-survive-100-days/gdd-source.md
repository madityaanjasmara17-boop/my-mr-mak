# PARASITE WOODS: SURVIVE 100+ DAYS

*GAME DESIGN DOCUMENT — ROBLOX STUDIO (REVISI V8 — TILE BEBAS AIR/POHON & ROBLOX R6)*

Spesifikasi desain lengkap gim *co-op forest survival* Roblox dengan generasi peta 100% acak tiap sesi, 10 lokasi 100×100 per biome biasa, 9 lokasi 100×100 + 1 Arena Bos 300×300 per biome bos, Meja Crafting Kayu & Besi, **Api Unggun Lvl 1–6** pembuka map 500–2500 studs, katalog lengkap **7 Class & 9 Musuh Roblox R6** berlabel, serta arsitektur optimasi anti-lag.

- **GENRE:** Co-op Forest Survival
- **PETA & BLUEPRINT:** 100% Acak (50 Model)
- **API UNGGUN:** Lvl 1–6 (500–2500 Studs)
- **TARGET BERTAHAN:** 100 Hari (Bisa Lebih)

---

## Daftar Isi

1. Ringkasan Konsep & Core Gameplay Loop *(Hal. 2)*
2. Arsitektur Peta 100% Acak, 10 Lokasi per Biome & Arena Bos 300×300 *(Hal. 2)*
3. Meja Crafting (Kayu & Besi) & Api Unggun Level 1–6 (500–2500 Studs) *(Hal. 9)*
4. Siklus Siang–Malam, Bloodmoon 10% & Pengganda Hari (×11) *(Hal. 11)*
5. Katalog 7 Class Lobby (10–100 Diamond) & NPC *(Hal. 12)*
6. Katalog 9 Musuh Monster Parasit & Tabel Minimal Hari Spawn *(Hal. 14)*
7. Sistem Chest Per-Player, Diamond Chest & Senjata Rahasia *(Hal. 17)*
8. Alur Cerita, 4 Secret Documents & Cutscene Sinematik *(Hal. 18)*
9. Optimasi Performa & Anti-Lag Roblox (Enemy Cap & Streaming) *(Hal. 19)*
10. Sistem Auto-Save Pagi, Load Data Lobby & Arsitektur Teknis *(Hal. 20)*

---

## 1. Ringkasan Konsep & Core Gameplay Loop

**Parasite Woods: Survive 100+ Days** adalah gim bertahan hidup multipemain Roblox untuk **1–6 pemain** berlatar hutan terinfeksi parasit. Setiap memulai sesi baru, server menyusun seluruh lokasi biome secara **100% acak (prosedural)** dari koleksi **50 blueprint** di `ServerStorage` mengelilingi lahan Base tanah kosong seluas 300×300 studs di pusat peta.

Progresi pembukaan peta dikendalikan oleh **Api Unggun (Campfire) Level 1–6** di Base yang memperluas batas eksplorasi secara bertahap dari **500 studs hingga 2500 studs**. Pemain menebang **Kayu** dan menambang **Besi** di siang hari (4 menit), melakukan crafting di **Meja Crafting Base**, mengalahkan Bos di Arena Bos 300×300 untuk membuka Ruangan Rahasia, serta membasmi seluruh monster parasit tiap malam menuju Hari 100+.

### Alur Permainan Inti (Core Loop)

1. **Lobby & Generasi 100% Acak:** Pemain memilih Class (10–100 Diamond) lalu memulai run baru (seluruh koordinat lokasi biome & blueprint diacak ulang) atau menekan **Load Data** untuk melanjutkan progres lama.
2. **Fase Siang (4 Menit):** Kumpulkan Kayu & Besi, buka chest per-pemain, selesaikan 3 objektif NPC Class, buat perlengkapan di Meja Crafting, dan tingkatkan **Api Unggun Lvl 1–6** untuk memperluas radius map (500–2500 studs).
3. **Fase Malam (Eliminasi Total):** Gelombang monster parasit menyerang Base dengan jumlah yang terus meningkat tiap hari tanpa batas (dikelola via *Active Enemy Cap* & *Object Pooling* agar bebas lag). Peluang **10% Bloodmoon** (musuh 5× lipat + buff stats + Mini-Boss).
4. **Transisi Pagi & Auto-Save:** Saat musuh terakhir mati, hari bertambah sesuai Pengganda Hari (maksimal ×11) dan seluruh kondisi dunia (seed acak, Api Unggun, storage, bangunan, NPC) disimpan otomatis.
5. **Evakuasi (Hari 100+):** Setelah 4 Secret Documents ditemukan dan helikopter dipanggil di Tower, pemain menekan tombol **Flare** di tanah pada Hari ≥ 100 untuk memicu cutscene escape, atau memilih bertahan lebih lama.

---

## 2. Arsitektur Peta 100% Acak, 10 Lokasi per Biome & Arena Bos 300×300

**Aturan Keras Generasi Acak:** Hanya **Base Tanah 300×300 studs** yang memiliki posisi tetap di titik tengah `(0, 0, 0)`. Seluruh slot biome di luar Base — termasuk posisi 3 Biome Biasa, Tower Radio, 4 Secret Documents, 3 NPC Class, serta kedua Biome Bos — **diacak 100% setiap kali memulai sesi baru** (baik koordinat slot maupun rotasi 0°/90°/180°/270°).

> **Klarifikasi Ukuran Lokasi untuk Implementasi (Anti Salah Paham)**
> Setiap biome memiliki **10 model blueprint lokasi terpisah** yang masing-masing **berukuran 100×100 studs** (bukan 1000×1000 studs). Khusus untuk 2 Biome Bos, 9 lokasi berukuran **100×100 studs** per lokasi dan 1 lokasi khusus Arena Bos berukuran **300×300 studs**. **Aturan Seamless:** Seluruh blueprint 100×100 wajib berupa daratan kering rata tanpa air/sungai/kolam dan tanpa pohon agar tepiannya menyatu natural saat diacak; pohon hutan di-scatter terpisah oleh skrip.

### Spesifikasi Zona Peta

| Zona / Biome | Kategori | Jumlah & Ukuran Lokasi | Konten & Aturan Penempatan |
| --- | --- | --- | --- |
| **Lahan Base Utama** | Pusat Tetap | 1 lokasi (300×300 studs) | Full tanah rata di `(0,0,0)`. Berisi **Meja Crafting, Api Unggun Lvl 1–6**, Kasur (maks 2), Mesin Waktu (maks 4), dan Flare Escape. |
| **Hutan Pinus Gelap** | Biome Biasa 1 | 10 lokasi terpisah (masing-masing 100×100 studs) | Sumber utama **Kayu**, batu, Common–Rare Chest, lore, dan NPC Explorer. Posisi acak di zona dalam/tengah. |
| **Lahan Spora Berkabut** | Biome Biasa 2 | 10 lokasi terpisah (masing-masing 100×100 studs) | Sumber bijih **Besi** & bahan kimia ammo, Uncommon–Epic Chest, serta lokasi Tower Radio (posisi acak). |
| **Perkemahan Terbengkalai** | Biome Biasa 3 | 10 lokasi terpisah (masing-masing 100×100 studs) | Sumber besi tua, Rare–Legendary Chest, Secret Documents, dan NPC Polisi/Engineer (posisi acak). |
| **Sarang Spora Raksasa** | Biome Bos 1 | 9 lokasi (100×100 studs) + 1 Arena Bos **(300×300 studs)** | Posisi acak di zona luar (terbuka Api Unggun Lvl 5). Arena 300×300 memuat Bos 1 & Ruangan Rahasia Terkunci. |
| **Reruntuhan Lab Parasit** | Biome Bos 2 | 9 lokasi (100×100 studs) + 1 Arena Bos **(300×300 studs)** | Posisi acak di zona terluar (terbuka Api Unggun Lvl 6 / 2500 studs). Arena 300×300 memuat Bos 2 & Ruangan Rahasia Terkunci. |

### Katalog Visual Area Utama (300×300), Biome Biasa (100×100) & 2 Arena Bos (300×300)

- **Area Base Utama — 300×300 Studs (Posisi Tetap 0,0,0):** Lahan Kosong Full Tanah Rata • Api Unggun Lvl 1–6 • Meja Crafting Kayu & Besi • Tombol Flare Escape

*Gambar 1A: Referensi visual Base Utama (300×300 studs) — lahan tanah kosong rata siap bangun di pusat peta.*

- **Biome Biasa 1: Hutan Pinus Gelap — 10 Lokasi Berbeda (Masing-Masing 100×100 Studs):**
  - **Baris Atas (1–5):** (1) Kabin Kayu • (2) Kawah Meteor Kecil • (3) Menara Pandang • (4) Gudang Penebang • (5) Reruntuhan Gerobak & Pagar
  - **Baris Bawah (6–10):** (6) Pos Penjaga Hutan • (7) Kapel Hutan Tua • (8) Gua Tambang Besi • (9) Truk Kayu • (10) Perkemahan NPC Explorer

*Gambar 1B: Katalog lengkap 10 lokasi 100×100 studs berbeda untuk Biome Biasa 1 (Hutan Pinus Gelap).*

- **Biome Biasa 2: Lahan Spora Berkabut — 10 Lokasi Berbeda (Masing-Masing 100×100 Studs):**
  - **Baris Atas (1–5):** (1) Rumah Kayu Tua • (2) Kawah Meteor Spora • (3) Menara Radio/Tower • (4) Reruntuhan Gudang • (5) Stasiun Generator Tua
  - **Baris Bawah (6–10):** (6) Truk Kontainer Karat • (7) Retakan Kristal Spora • (8) Pos Penelitian • (9) Tembok Karantina • (10) Gardu Listrik Tua

*Gambar 1C: Katalog lengkap 10 lokasi 100×100 studs berbeda untuk Biome Biasa 2 (Lahan Spora Berkabut).*

- **Biome Biasa 3: Perkemahan Terbengkalai — 10 Lokasi Berbeda (Masing-Masing 100×100 Studs):**
  - **Baris Atas (1–5):** (1) Rumah Barak Militer • (2) Kawah Meteor Logam • (3) Konvoi Truk Evakuasi • (4) Bunker Bawah Tanah Mini • (5) Helipad Retak
  - **Baris Bawah (6–10):** (6) Klinik Tenda Medis • (7) Gudang Senjata • (8) Menara Air Besi • (9) Pos Pemeriksaan Polisi • (10) Bengkel Mekanik

*Gambar 1D: Katalog lengkap 10 lokasi 100×100 studs berbeda untuk Biome Biasa 3 (Perkemahan Terbengkalai).*

- **Biome Bos 1: Sarang Spora Raksasa — 9 Lokasi Pendukung (100×100 Studs) + #10 Arena 300×300:**
  - **Baris 1 (1–3):** (1) Rumah Akar Spora • (2) Kawah Meteor Jamur • (3) Terowongan Spora | **Baris 2 (4–6):** (4) Koloni Telur Parasit • (5) Tumpukan Akar & Tulang • (6) Pos Peneliti Hancur | **Baris 3 (7–9):** (7) Monolit Jamur Raksasa • (8) Lubang Kristal Spora • (9) Gerbang Duri

*Gambar 1E: Katalog lengkap 9 lokasi pendukung 100×100 studs untuk Biome Bos 1 (lokasi ke-10 adalah Arena Bos 1 300×300 di bawah).*

- **Biome Bos 2: Reruntuhan Lab Parasit — 9 Lokasi Pendukung (100×100 Studs) + #10 Arena 300×300:**
  - **Baris 1 (1–3):** (1) Rumah Mess Ilmuwan • (2) Kawah Meteor Void Ungu • (3) Parabola Tumbang | **Baris 2 (4–6):** (4) Koridor Karantina Pecah • (5) Reaktor Kristal Retak • (6) Gudang Tabung Kering | **Baris 3 (7–9):** (7) Helipad Lab Hancur • (8) Pos Keamanan Baja • (9) Jalur Kereta Tambang

*Gambar 1F: Katalog lengkap 9 lokasi pendukung 100×100 studs untuk Biome Bos 2 (lokasi ke-10 adalah Arena Bos 2 300×300 di bawah).*

- **Area Bos 1: Kawah Sarang Spora Raksasa — 300×300 Studs (Posisi Acak):** Arena Fungal Parasite Behemoth (4× R6) + Pintu Baja Ruangan Rahasia Terkunci (2 Epic, 2 Diamond, 1 Secret Weapon)

*Gambar 1G: Referensi visual Arena Bos 1 (Lokasi #10 Biome Bos 1 — (300×300 studs) — kawah jamur beracun dengan pintu vault keycard di tebing belakang.*

- **Area Bos 2: Reruntuhan Lab Parasit — 300×300 Studs (Posisi Acak):** Arena Void Parasite Alpha (4,5× R6) + Pintu Bunker Baja Terkunci (2 Epic, 2 Diamond, 1 Secret Weapon)

*Gambar 1H: Referensi visual Arena Bos 2 (Lokasi #10 Biome Bos 2 — (300×300 studs) — reruntuhan laboratorium berkristal void ungu-merah dengan bunker hadiah kill bos.*

### Skema Konsep Peta 100% Acak & Radius Api Unggun

- **Batas Api Unggun Lvl 6 (Radius 2500 Studs — Seluruh Map Terbuka)**
- **Pusat Tetap:** `BASE TANAH 300 × 300 (Tetap 0,0,0)` — Meja Crafting (Kayu & Besi), Api Unggun Lvl 1–6, Kasur (2) • Mesin Waktu (4), Tombol Flare Escape — dikelilingi slot `? Acak 100×100`.
- **Progresi Api Unggun:** `Lvl 1 (500) → Lvl 2 (900) → Lvl 3 (1300) → Lvl 4 (1700) → Lvl 5 (2100) → Lvl 6 (2500)`
- **Aturan Peta 100% Acak (No Fixed Coords):**
  - Hanya Base 300×300 yang tetap di `(0,0,0)`.
  - Semua slot `? Acak` di-spawn random setiap mulai run baru (posisi & rotasi acak).
  - 3 Biome Biasa: masing-masing 10 lokasi terpisah berukuran 100×100 studs.
  - 2 Biome Bos: masing-masing 9 lokasi (100×100) + 1 Arena Bos (300×300).
- **Arena Bos 300×300 (Posisi Acak):** Di-spawn di arah acak (radius Lvl 5 & Lvl 6). Memiliki Ruangan Rahasia Terkunci berisi: `2× Epic Chest` • `2× Diamond Chest` • `1× Secret Weapon Chest (RPG / Laser)`.
- Semua 50 model blueprint disimpan di: `ServerStorage/Biomes/`

*Gambar 2: Skema konsep peta acak — hanya Base 300×300 di pusat yang tetap; seluruh slot 100×100 dan kedua Arena Bos 300×300 diacak koordinat serta arahnya setiap memulai run baru.*

### Daftar 10 Model Blueprint per Biome (Total 50 Model di ServerStorage)

| Biome & Ukuran Lokasi | 10 Model Blueprint yang Di-Generate Acak (Rumah, Meteor, Struktur & Arena) |
| --- | --- |
| **Biome Biasa 1:** **Hutan Pinus Gelap** *(10 lokasi terpisah, masing-masing 100×100 studs)* | (1) Kabin Kayu Terbengkalai, (2) Kawah Meteor Kecil, (3) Menara Pandang Kayu, (4) Gudang Penebang & Tumpukan Log, (5) Reruntuhan Gerobak & Pagar, (6) Pos Penjaga Hutan, (7) Kapel Hutan Tua, (8) Gua Tambang Besi Dangkal, (9) Truk Kayu Terbalik, (10) Perkemahan NPC Explorer. |
| **Biome Biasa 2:** **Lahan Spora Berkabut** *(10 lokasi terpisah, masing-masing 100×100 studs)* | (1) Rumah Kayu Tua, (2) Kawah Meteor Spora Kering, (3) Menara Radio / Tower Utama, (4) Reruntuhan Gudang Spora, (5) Stasiun Generator Tua Berkarat, (6) Bangkai Truk Kontainer Besi, (7) Retakan Kristal Spora Kering, (8) Pos Penelitian Lapangan, (9) Reruntuhan Tembok Karantina, (10) Gardu Listrik Tua. |
| **Biome Biasa 3:** **Perkemahan Terbengkalai** *(10 lokasi terpisah, masing-masing 100×100 studs)* | (1) Rumah Barak Militer, (2) Kawah Meteor Logam Langka, (3) Konvoi Truk Evakuasi Rusak, (4) Bunker Bawah Tanah Mini, (5) Helipad Darurat Retak, (6) Klinik Tenda Medis, (7) Gudang Senjata Terbuka, (8) Menara Air Besi, (9) Pos Pemeriksaan Polisi (NPC Polisi), (10) Bengkel Mekanik (NPC Engineer). |
| **Biome Bos 1:** **Sarang Spora Raksasa** *(9 lokasi 100×100 studs + 1 Arena Bos 300×300 studs)* | **9 Lokasi 100×100 studs (#1–#9):** (1) Rumah Tertutup Akar Spora, (2) Kawah Meteor Jamur Raksasa, (3) Terowongan Spora, (4) Koloni Telur Parasit, (5) Tumpukan Akar & Tulang, (6) Pos Peneliti Hancur, (7) Monolit Jamur Raksasa, (8) Lubang Kristal Spora Kering, (9) Gerbang Duri.<br>**(#10 Khusus 300×300 studs):** Kawah Sarang Agung Bos 1 — arena *Fungal Parasite Behemoth* + **Ruangan Rahasia Terkunci** (2 Epic, 2 Diamond, 1 Secret Weapon Chest). |
| **Biome Bos 2:** **Reruntuhan Lab Parasit** *(9 lokasi 100×100 studs + 1 Arena Bos 300×300 studs)* | **9 Lokasi 100×100 studs (#1–#9):** (1) Rumah Mess Ilmuwan, (2) Kawah Meteor Void Ungu, (3) Parabola Satelit Tumbang, (4) Koridor Karantina Pecah, (5) Reaktor Kristal Retak, (6) Gudang Tabung Kering, (7) Helipad Lab Hancur, (8) Pos Keamanan Baja, (9) Jalur Kereta Tambang.<br>**(#10 Khusus 300×300 studs):** Kompleks Inti Lab Bos 2 — arena *Void Parasite Alpha* + **Bunker Rahasia Terkunci** (2 Epic, 2 Diamond, 1 Secret Weapon Chest). |

---

## 3. Meja Crafting (Kayu & Besi) & Api Unggun Level 1–6

Di dalam Base tanah 300×300 studs tersedia **Meja Crafting (Crafting Bench)** dan **Api Unggun (Campfire) Utama** sejak Hari 1. Pemain mengumpulkan dua sumber daya inti — **Kayu (Wood)** dari penebangan pohon/reruntuhan serta **Besi (Iron)** dari batu bijih, kendaraan rusak, dan chest — untuk membuat bangunan, amunisi senjata rahasia, serta meningkatkan level Api Unggun.

### Tabel Crafting di Meja Crafting Base & Harga Bahannya

| Item / Bangunan | Kayu | Besi | Bahan Tambahan | Kategori & Fungsi |
| --- | --- | --- | --- | --- |
| **Barikade Kayu** | 10 | 0 | — | Pertahanan Base awal (HP 250). |
| **Dinding Besi Berduri** | 5 | 15 | — | Pertahanan kuat (HP 800, pantul damage). |
| **Menara Lampu Sorot** | 12 | 10 | — | Menerangi area Base saat malam & Bloodmoon. |
| **Turret Senapan Otomatis** | 15 | 35 | 2× Suku Cadang | Menembak otomatis monster parasit malam. |
| **Kotak Peluru Standar** | 0 | 8 | 1× Bubuk Mesiu | Isi ulang +30 peluru pistol / senapan. |
| **Medkit Lapangan** | 6 | 2 | 2× Kain / Perban | Memulihkan +60 HP pemain atau NPC. |
| **Kasur / Bed (Maks 2)** | 35 | 15 | 4× Kain | Pengganda Hari (+1 hari per kasur, maks +2). |
| **Mesin Waktu (Maks 4)** | 40 | 80 | 3× Inti Energi | Pengganda Hari (+1 hari per unit, maks +4). |
| **Roket RPG (×3)** | 0 | 18 | 2× Bubuk Mesiu, 1× Acid Sac | Amunisi khusus senjata rahasia **RPG**. |
| **Sel Energi Laser (×1)** | 0 | 22 | 2× Kristal Spora, 1× Baterai Lab | Amunisi khusus senjata rahasia **Laser**. |

### Sistem Api Unggun Level 1–6 (Model Berbeda & Pembukaan Map 500–2500 Studs)

**Api Unggun (Campfire)** di pusat Base berfungsi sebagai penerang, pusat kehangatan, sekaligus **penolak kabut parasit (Fog-of-War Barrier)**. Setiap kenaikan level mengganti model 3D Api Unggun secara langsung dari `ServerStorage/Campfires/Campfire_Lvl1..Lvl6` dan memperluas batas map yang dapat dijelajahi mulai **500 studs hingga 2500 studs**.

- **Lvl 1: Kayu Dasar** (500 studs) | **Lvl 2: Lingkar Batu** (900 studs) | **Lvl 3: Tungku Besi** (1.300 studs) | **Lvl 4: Menara Api** (1.700 studs) | **Lvl 5: Api Biru** (2.100 studs) | **Lvl 6: Api Agung** (2.500 studs)

*Gambar 3: Katalog 6 model 3D Api Unggun (Campfire) berbeda dari Level 1 hingga Level 6 beserta radius map yang terbuka.*

| Level | Model 3D Api Unggun | Radius Map | Biaya Upgrade | Area & Fitur Terbuka |
| --- | --- | --- | --- | --- |
| **Lvl 1** | Api Unggun Kayu Dasar | **500 studs** | Bawaan Hari 1 | Base 300×300 + ring lokasi acak terdekat. |
| **Lvl 2** | Api Unggun Lingkar Batu | **900 studs** | 30 Kayu, 20 Besi | Membuka zona eksplorasi dalam & NPC Explorer. |
| **Lvl 3** | Tungku Besi Berpanggangan | **1.300 studs** | 60 Kayu, 45 Besi | Membuka zona tengah (termasuk Tower Radio acak). |
| **Lvl 4** | Menara Brazier Batu & Besi | **1.700 studs** | 90 Kayu, 80 Besi, 2 Inti | Membuka seluruh 30 lokasi 3 Biome Biasa & 3 NPC Class. |
| **Lvl 5** | Mercusuar Api Biru | **2.100 studs** | 120 Kayu, 130 Besi, 4 Inti | Membuka zona **Biome Bos 1 & Arena Bos 1 (300×300)**. |
| **Lvl 6** | Altar Api Agung Zamrud | **2.500 studs** | 150 Kayu, 200 Besi, 6 Inti | Membuka penuh peta (2500 studs) & **Arena Bos 2 (300×300)**. |

---

## 4. Siklus Siang–Malam, Bloodmoon 10% & Pengganda Hari (×11)

- **Fase Siang (Durasi Tetap: 4 Menit):** Hitung mundur 240 detik ditampilkan di HUD. Sumber daya siang hari (kayu, besi, komponen crafting, item suplai) dan objektif NPC aktif. Aman untuk eksplorasi dan meningkatkan Api Unggun.
- **Fase Malam (Berbasis Eliminasi Total):** Tidak memiliki timer selesai. Gelombang monster parasit menyerang Base 300×300. Matahari hanya akan terbit kembali apabila **seluruh musuh yang tersisa (0 tersisa)** berhasil dibunuh.

### Infinite Night Scaling & Event Bloodmoon (10%)

Setiap hari yang terlewati terus menambah jumlah monster parasit malam tanpa batas dengan rumus `TotalMusuhMalam = 8 + (HariSekarang × 3)`. Saat memasuki malam, server melakukan undian peluang **10%** untuk memicu **Bloodmoon**.

> **Efek Malam Bloodmoon (Peluang 10% Setiap Malam)**
> 1. **Jumlah Musuh 5× Lipat:** Total musuh malam dikalikan 5 (dikelola via antrean *Active Cap* agar bebas lag).
> 2. **Buff Stats Ringan:** Seluruh monster parasit mendapat +15% HP, +15% Damage, dan +10% WalkSpeed.
> 3. **Bloodmoon Mini-Boss:** Memunculkan 1 bos level rendah (*Crimson Stalker*) yang lebih lemah daripada Bos 1 & Bos 2.

### Sistem Pengganda Hari (Day Multiplier — Maksimal ×11)

| Sumber Pengganda | Bonus / Unit | Batas Maks | Total Bonus | Cara Memperoleh |
| --- | --- | --- | --- | --- |
| **Siklus Normal (Base)** | +1 Hari | 1 | +1 Hari | Aktif otomatis sejak awal |
| **Secret Documents** | +1 Hari | 4 Dokumen | +4 Hari | Temukan di 4 lokasi acak |
| **Kasur (Bed) di Base** | +1 Hari | 2 Unit | +2 Hari | Craft di Meja Crafting |
| **Mesin Waktu (Time Machine)** | +1 Hari | 4 Unit | +4 Hari | Craft di Meja Crafting |
| **TOTAL MAKSIMAL** | — | — | **×11 Hari / Siklus** | **1 + 4 + 2 + 4 = 11** |

---

## 5. Katalog 7 Class Lobby (10–100 Diamond) & NPC

Pemain dapat membeli **7 Class permanen** di Lobby (harga 10–100 Diamond) dengan progresi Level 1–3. **Aturan Rig Wajib:** Seluruh pemain, NPC, dan 7 model Class wajib menggunakan **Roblox R6** (6 part balok klasik: `Head`, `Torso`, `Left/Right Arm`, `Left/Right Leg`; set `Game Settings → Avatar → R6 Only`, dilarang menggunakan R15 atau rig lain).

- **1. Explorer (20 Diamond):** Speed +10% • +5 Tas • Map Luas
- **2. Polisi (35 Diamond):** Pistol Awal • Reload +10% • Dmg +10%
- **3. Engineer (65 Diamond):** Diskon Craft • Bonus Ammo • Auto-Repair

*Gambar 4: Katalog Model Class Bagian 1 (Roblox R6) — Explorer, Polisi, dan Engineer (juga digunakan sebagai model 3 NPC Pemberi Objektif).*

- **4. Lumberjack (10 Dm):** Tebang Kayu +25%
- **5. Medic (45 Dm):** Medkit & Heal +20%
- **6. Hunter (80 Dm):** Radar & Crit +15%
- **7. Juggernaut (100 Dm):** HP +40% & Tank

*Gambar 5: Katalog Model Class Bagian 2 (Roblox R6) — Lumberjack, Medic, Hunter, dan Juggernaut.*

### Tabel Spesifikasi Level 1–3 Seluruh 7 Class Lobby

| Class | Harga | Level 1 | Level 2 | Level 3 |
| --- | --- | --- | --- | --- |
| **Lumberjack** | 10 Dm | Kecepatan tebang kayu +25% dengan kapak awal. | Bonus +20% drop kayu & besi dari sumber daya alam. | Serangan kapak berat dengan cleave area kecil. |
| **Explorer** | 20 Dm | Kecepatan gerak (Speed) +10% permanen. | Kapasitas tas bertambah +5 maks barang. | Membuka radius map (fog-of-war) jauh lebih luas. |
| **Polisi** | 35 Dm | Membawa Pistol awal, Reload Speed Pistol +10%, Damage Pistol +10%. | Kapasitas magazin pistol +30% dan stabilitas recoil. | Rompi taktis (+25 Armor) serta bonus headshot +15%. |
| **Medic** | 45 Dm | Membawa Medkit awal & kecepatan heal +20%. | Aura regenerasi HP lambat bagi rekan di area Base. | Revive instan rekan tim & memulihkan HP NPC sekutu. |
| **Engineer** | 65 Dm | Diskon biaya Kayu & Besi di Meja Crafting sebesar 15%. | Bonus +20% jumlah amunisi saat craft RPG & Laser. | Perbaikan otomatis (auto-repair) 25% HP dinding tiap pagi. |
| **Hunter** | 80 Dm | Radar mini mendeteksi posisi musuh & Bos terdekat. | Critical damage +15% terhadap seluruh monster parasit. | Dapat memasang 3 jebakan beruang (slow & bleed). |
| **Juggernaut** | 100 Dm | Max HP +40% dan pengurangan damage masuk 15%. | Kebal knockback dari serangan Bos & Mini-Boss. | Perisai kejut aktif otomatis saat malam Bloodmoon. |

### Sistem 3 Objektif NPC Class & Perintah Sekutu

Di lokasi biome acak terdapat **3 NPC pemberi objektif** yang menggunakan model NPC Class (NPC Explorer, NPC Polisi, dan NPC Engineer):

- **Objektif 1 (NPC Explorer):** Menemukan kompas dan 3 sampel spora di Hutan Pinus sebelum malam tiba.
- **Objektif 2 (NPC Polisi):** Membersihkan sarang parasit kecil di Perkemahan dan mengamankan kotak peluru.
- **Objektif 3 (NPC Engineer):** Mengumpulkan 4 suku cadang tungku untuk menyalakan pos api darurat.

**Pasca-Objektif:** NPC bergabung dengan pemain dan dapat diperintahkan melalui 3 mode: **Ikut Pemain** (eksplorasi & tempur), **Jaga Base** (pertahanan malam), atau **Cari Barang Siang Hari** (otomatis mengumpulkan kayu, besi, dan item yang muncul saat fase siang 4 menit lalu menyetorkannya ke Storage Base).

---

## 6. Katalog 9 Musuh Monster Parasit & Tabel Minimal Hari Spawn

Seluruh **9 entitas musuh monster parasit** (6 musuh gelombang malam Hari 1+ hingga 80+/100+, 1 Bloodmoon Mini-Boss, dan 2 Bos Utama berukuran raksasa) **wajib menggunakan rig Roblox R6** (6 part balok klasik). Khusus 2 Bos Utama ditampilkan terpisah pada gambar khusus berskala raksasa (4×–4,5× tinggi avatar R6 normal).

- **1. Parasite Zombie:** Min: Hari 1+ (Dasar)
- **2. Spore Spitter:** Min: Hari 5+ (Jarak Jauh)
- **3. Crimson Stalker:** Bloodmoon Mini-Boss (10%)

*Gambar 6: Katalog Musuh Bagian 1 (Roblox R6) — Parasite Zombie, Spore Spitter, dan Crimson Stalker (Bloodmoon Mini-Boss).*

- **4. Parasite Runner:** Min: Hari 15+
- **5. Blight Exploder:** Min: Hari 30+
- **6. Armored Brute:** Min: Hari 50+
- **7. Abyssal Overlord:** Min: Hari 80+

*Gambar 7: Katalog Musuh Bagian 2 (Roblox R6) — 4 Musuh Tier Menengah hingga Endgame dengan warna & wajah berbeda.*

- **8. Bos Utama 1: Fungal Parasite Behemoth:** Skala Raksasa 4× R6 • Respawn 15 Menit
- **9. Bos Utama 2: Void Parasite Alpha:** Skala Raksasa 4,5× R6 • Respawn 5 Malam

*Gambar 8: Katalog Khusus 2 Bos Utama Raksasa (Roblox R6) — dibandingkan dengan dummy avatar R6 ukuran normal (1×) berwarna abu-abu di tengah bawah untuk menunjukkan skala raksasa kedua bos.*

### Tabel Jadwal Minimal Hari Spawn (MinSpawnDay) & Spesifikasi Musuh

| Nama Musuh / Bos | Min Hari Spawn | Skala & Base HP | Perilaku Tempur, Ancaman & Drop Utama |
| --- | --- | --- | --- |
| **1. Parasite Zombie** | **Hari 1+** | 1× R6 (HP 100) | Menyerang jarak dekat berkelompok; muncul di semua malam dengan jumlah tanpa batas. Drop: *Parasite Tissue*. |
| **2. Spore Spitter** | **Hari 5+** | 1× R6 (HP 120) | Menembakkan proyektil asam dari luar dinding untuk melunakkan Barikade Kayu/Besi. Drop: *Acid Sac* (bahan RPG). |
| **3. Crimson Stalker** | **Bloodmoon** (Peluang 10%) | 1,3× R6 (HP 1.800) | Mini-Boss level rendah (lebih lemah dari Bos 1 & 2), sangat agresif melompati pagar rendah saat Bloodmoon. Drop: *Inti Energi*. |
| **4. Parasite Runner** | **Hari 15+** | 1× R6 (HP 90) | Kecepatan lari sangat tinggi (WalkSpeed 22), mencari celah barikade untuk memburu pemain/NPC. Drop: *Claw Shard*. |
| **5. Blight Exploder** | **Hari 30+** | 1,1× R6 (HP 180) | Meledak saat dekat dinding Base (damage ledakan tinggi ke struktur) + awan racun 5 dtk. Drop: *Bubuk Spora*. |
| **6. Armored Parasite Brute** | **Hari 50+** | **1,4× R6** (HP 650) | Musuh kuat berlapis armor baja; kebal 40% damage peluru pistol biasa, penghancur Dinding Besi & Turret. Drop: *Besi & Inti Energi*. |
| **7. Abyssal Parasite Overlord** | **Hari 80+** *(Dominan 100+)* | **1,6× R6** (HP 1.400) | Elit endgame; memanggil 2 Parasite Runner tiap 15 dtk & menembakkan gelombang energi jarak menengah. Efektif dilawan RPG/Laser. |
| **8. Fungal Parasite Behemoth** | **Biome Bos 1** (Respawn 15 Mnt) | **Raksasa 4× R6** (HP 5.500) | Berada di **Arena Bos 1 (300×300, posisi acak)**. Hantaman tanah raksasa & awan spora. Kill bos membuka Ruangan Rahasia Bos 1. |
| **9. Void Parasite Alpha** | **Biome Bos 2** (Respawn 5 Malam) | **Raksasa 4,5× R6** (HP 9.000) | Berada di **Arena Bos 2 (300×300, posisi acak)**. Serangan tentakel raksasa & dash cepat. Kill bos membuka Bunker Rahasia Bos 2. |

---

## 7. Sistem Chest Per-Player, Diamond Chest & Senjata Rahasia

Seluruh chest menggunakan sistem **Instanced Per-Player**. Server mencatat daftar `OpenedByUserIds` pada tiap ID chest sehingga apabila Pemain A membuka Chest #1, Pemain B tetap dapat membuka Chest #1 yang sama tanpa rebutan.

| Tier Chest | Lokasi Utama | Isi Loot & Aturan Khusus |
| --- | --- | --- |
| **Common – Uncommon** | Biome Biasa 1–3 | Kayu, besi tua, perban, peluru pistol, bahan crafting dasar. |
| **Rare** | Perkemahan & Lahan Spora | Senjata api standar, besi olahan, komponen turret, bahan Kasur. |
| **Epic** | Area Bahaya & Ruangan Bos (2×) | Inti Energi Mesin Waktu, cetak biru armor, bubuk mesiu & sel daya. |
| **Legendary** | Spawn Langka di Blueprint | Senjata tier tinggi, komponen upgrade Api Unggun Lvl 5–6 & Mesin Waktu. |
| **Diamond Chest** | Ruangan Bos (2×) & Spot Rahasia | Memunculkan tepat **3 Diamond fisik milik eksklusif pemain yang membukanya**. |
| **Secret Weapon Chest** | Ruangan Bos 1 & Bos 2 (1×) | Menjamin 1 senjata rahasia: **RPG Launcher** atau **Laser Cannon**. |

> **Validasi Teknis Diamond Chest (Private Visibility & Ownership)**
> Saat Pemain A membuka Diamond Chest, server men-spawn 3 Diamond dengan atribut `OwnerUserId = PlayerA.UserId`. `LocalScript` di klien pemain lain menyembunyikan objek (`Transparency = 1`, `CanCollide = false`, partikel mati) dan server menolak klaim jika `OwnerUserId ~= player.UserId`.

### Senjata Rahasia & Crafting Amunisi

- **RPG Launcher (Area Explosive):** Roket berdaya ledak luas untuk menyapu gerombolan 5× saat Bloodmoon. Amunisi *Roket RPG* hanya dapat dibuat di **Meja Crafting Base** (Besi, Bubuk Mesiu, Acid Sac).
- **Laser Cannon (Armor Piercing):** Sinar energi tinggi penembus pertahanan Bos 1 & Bos 2. Amunisi *Sel Energi Laser* hanya dapat dibuat di **Meja Crafting Base** (Besi, Kristal Spora, Baterai Lab).

---

## 8. Alur Cerita, 4 Secret Documents & Cutscene Sinematik

Alur cerita (*lore*) tersebar di berbagai lokasi acak peta berupa catatan, rekaman radio, dan **4 Secret Documents** utama mengenai eksperimen *Project Verdant*. Untuk menang (Escape), pemain harus: (1) mengumpulkan 4 Secret Documents, (2) memanggil helikopter di Tower Radio, dan (3) pada **Hari ≥ 100** menekan **tombol Escape berupa Flare di tanah Base**.

| Cutscene | Pemicu | Durasi | Arahan Kamera, Visual & Audio |
| --- | --- | --- | --- |
| **1. Terdampar di Hutan** | Mulai Sesi Baru (Hari 1) | 12 dtk | Kamera menyapu puncak pinus menuju Base 300×300 dan Api Unggun Lvl 1 yang menyala redup; suara radio statis terputus dan siluet parasit melintas. |
| **2. Kebangkitan Bloodmoon** | Malam Bloodmoon (10%) | 8 dtk | Kamera *low-angle* menyorot bulan merah raksasa naik di atas hutan; langit berubah merah pekat, sirene rendah berbunyi, dan Crimson Stalker memimpin gerombolan 5×. |
| **3. Pintu Vault Terbuka** | Kill Bos di Arena 300×300 | 7 dtk | Kamera menyorot pintu baja Ruangan Rahasia bergeser berat disertai asap dingin, memperlihatkan 2 Epic Chest, 2 Diamond Chest, dan 1 Secret Weapon Chest. |
| **4. Flare & Evakuasi Akhir** | Tekan Flare (Hari ≥ 100) | 15 dtk | *Close-up* tangan menyalakan Flare di tanah Base; asap merah membubung melewati Tower saat helikopter penyelamat turun menembus hujan dengan lampu sorot putih. |

*Gambar 9: Frame referensi Cutscene 2 (Kebangkitan Bloodmoon) — bulan merah raksasa menerangi barikade Base saat Crimson Stalker dan gerombolan parasit muncul.*

*Gambar 10: Frame referensi Cutscene 4 (Flare & Evakuasi Hari 100+) — penyintas menekan Flare di tanah sementara helikopter penyelamat turun di malam hari.*

---

## 9. Optimasi Performa & Anti-Lag Roblox (Enemy Cap & Streaming)

Karena jumlah musuh malam bertambah tanpa batas tiap hari (dan melonjak **5× lipat saat Bloodmoon**) pada peta luas hingga radius **2500 studs** berisi 50 blueprint, gim wajib menerapkan arsitektur optimasi berikut agar tetap stabil 60 FPS di PC maupun Mobile.

| Area Optimasi | Batas / Parameter Teknis | Implementasi Wajib di Roblox Studio (Luau) |
| --- | --- | --- |
| **Active Enemy Cap & Spawn Queue** | **Maks 40–50 musuh aktif bersamaan** di Workspace | Misal malam Bloodmoon memiliki total 300 musuh: hanya 45 musuh yang hadir di `Workspace` sekaligus; sisa 255 antre di `SpawnQueue` dan langsung muncul menggantikan musuh yang mati hingga total 0. |
| **Object Pooling Musuh & Proyektil** | Zero `:Clone()` / `:Destroy()` berulang saat tempur | Musuh yang mati tidak dihancurkan, melainkan di-reset HP-nya dan dipindahkan ke `CFrame.new(0, -500, 0)` di folder Pool untuk dipakai ulang oleh antrean berikutnya. |
| **Optimasi Humanoid & AI Tick** | Staggered AI Tick 0.4–0.6 dtk | Wajib pakai rig **Roblox R6** (hanya 6 part/5 Motor6D vs 15 part R15 sehingga jauh lebih ringan). Matikan state Humanoid tidak terpakai (`Climbing`, `Swimming`, `FallingDown`, `Ragdoll`, `Seated`). Hitung pathfinding secara bergiliran (bukan di `Heartbeat` tiap frame) dan set `PrimaryPart:SetNetworkOwner(nil)`. |
| **Client-Side VFX & Animasi** | Server = Logika, Client = Visual | Server hanya mengirim sinyal `RemoteEvent` (posisi hit, efek spora, ledakan RPG, animasi serang). Seluruh `ParticleEmitter`, `TweenService`, dan suara dirender lokal di Client. |
| **Workspace StreamingEnabled** | `MinRadius = 256`, `TargetRadius = 512` | Wajib aktifkan `Workspace.StreamingEnabled = true` dengan `StreamOutBehavior = Opportunistic` agar 50 blueprint dalam radius 2500 studs hanya dimuat di sekitar pemain. |
| **Part, Lighting & Debris Hygiene** | `CastShadow = false` pada prop kecil | Matikan `CanTouch`, `CanQuery`, dan `CastShadow` pada dedaunan/rumput/dekorasi. Batasi jumlah `PointLight` aktif (utamakan Api Unggun & lampu utama) dan bersihkan drop/proyektil otomatis via `Debris:AddItem`. |

---

## 10. Sistem Auto-Save Pagi, Load Data Lobby & Arsitektur Teknis

Seluruh perubahan dunia dicatat dan disimpan otomatis menggunakan `DataStoreService` (pola *session-locking* seperti ProfileStore) setiap kali matahari terbit (**Auto-Save Pagi Hari**) agar pemain dapat melanjutkan kapan saja lewat tombol **Load Data di Lobby**.

- **Data yang Disimpan Otomatis Tiap Pagi:** Seed & daftar koordinat acak seluruh 50 blueprint (termasuk posisi Arena Bos 300×300), Level **Api Unggun (1–6)** & radius map (500–2500 studs), status pohon/bijih besi, seluruh bangunan Base, Kasur (0–2), Mesin Waktu (0–4), isi Storage & Inventory, status chest per-`UserId`, status 3 NPC Class, 4 Secret Documents, status Tower, dan cooldown Bos 1 (15 mnt) & Bos 2 (5 malam).
- **Alur Load Data Lobby:** Host memilih slot simpanan di Lobby → menekan **Load Data** → server mengalokasikan `ReservedServer` via `TeleportService` → merekonstruksi seluruh lokasi acak & model Api Unggun sesuai snapshot → sesi lanjut tepat di pagi hari terakhir.

### Struktur Direktori Roblox Studio (Luau)

```text
ServerStorage/
  Biomes/
    Normal1_Pine/        -- 10 Lokasi Blueprint (masing-masing 100x100)
    Normal2_SporeWastes/ -- 10 Lokasi Blueprint (masing-masing 100x100)
    Normal3_Camp/        -- 10 Lokasi Blueprint (masing-masing 100x100)
    Boss1_SporeNest/     -- 9 Lokasi (100x100) + 1 Arena Bos 1 (300x300 + Vault)
    Boss2_DarkLab/       -- 9 Lokasi (100x100) + 1 Arena Bos 2 (300x300 + Vault)
  Campfires/           -- 6 Model 3D Api Unggun: Campfire_Lvl1 s/d Lvl6
  BaseProps/           -- CraftingBench, Bed, TimeMachine, FlareButton
  Enemies/             -- 9 Model Roblox R6 Only (Hari 1+ s/d 80+, Mini-Boss & 2 Bos)
  Classes/             -- 7 Model Roblox R6 Only (Lumberjack s/d Juggernaut)
  SecretWeapons/       -- Tool RPGLauncher & LaserCannon
ReplicatedStorage/
  Remotes/             -- CraftItem, UpgradeCampfire, ChestOpen, VFXEvent
  Modules/             -- CraftRecipes, CampfireConfig, ClassConfig, Loot
ServerScriptService/
  MapGenerator.server.lua      -- Acak 100% posisi & rotasi 50 blueprint tiap run
  CampfireManager.server.lua   -- Swap Api Unggun Lvl 1-6 & buka map 500-2500
  CraftingManager.server.lua   -- Validasi bahan Kayu & Besi di Meja Crafting
  EnemyPoolManager.server.lua  -- Active Cap 45 musuh + Object Pooling anti-lag
  DayNightCycle.server.lua     -- Siang 4 mnt, cek 0 musuh, Bloodmoon 10%
  AutoSaveManager.server.lua   -- Auto-Save pagi & Load Data dari Lobby
  ChestInstance.server.lua     -- Chest per-UserId & 3 Diamond private
StarterPlayerScripts/
  ClientVFX.client.lua         -- Render partikel, animasi musuh & cutscene lokal
  DiamondFilter.client.lua     -- Sembunyikan Diamond milik pemain lain
```
