# GAME DESIGN DOCUMENT (GDD)
# JUDUL GAME: THE WHISPERING WARD: PROTOCOL OBLIVION
**Platform:** Roblox (PC, Mobile, Tablet, Console)  
**Genre:** Psychological Cooperative Survival Horror  
**Target Audience:** Remaja & Dewasa (Pencinta atmosfer horor psikologis, puzzle taktis, dan co-op teamwork)  
**Core Experience:** Human-POV (First Person Immersive), Ketegangan Tanpa Jumpscare Murahan, Sistem Sanity & Suara Dinamis, 7 Ending Bercabang.

---

## 1. EXECUTIVE SUMMARY & CORE HOOK (MENGAPA GAME INI SERU & TIDAK GENERIK?)

### Masalah Game Horor Roblox Saat Ini (The Generic Problem):
1. **Klise Kumpulkan Kunci/Kertas:** Pemain hanya disuruh mengelilingi labirin gelap mencari 8 lembar kertas atau 5 kunci warna-warni sambil dikejar bot AI berkepala kartun konyol dengan jumpscare berisik.
2. **Tidak Ada Rasa Takut Psikologis:** Monster hanya mengandalkan kecepatan lari dan line-of-sight kaku.
3. **Pemain Bersikap Barbar / Kebal Rasa Takut:** Pemain sering lari-lari sambil bercanda karena tidak ada konsekuensi suara, nafas, atau isolasi.
4. **Single Ending Datar:** Menang hanya berarti "Anda lolos melalui pintu keluar", tanpa dampak pilihan moral.

### Solusi "The Whispering Ward" (Unsur Mengapa Game Ini Seru):
1. **The Sound & Breath Tether (Mekanik Nafas & Suara Jantung):**
   - Entitas ("The Listeners") bereaksi terhadap frekuensi audio biologis.
   - Karakter pemain memiliki detak jantung dan nafas yang terdengar. Saat panik atau kehabisan stamina, nafas memburu.
   - Mekanik **"Hold Breath"**: Pemain dapat menahan nafas saat bersembunyi di bawah meja atau loker. Namun jika bar oksigen habis, karakter akan terbatuk keras yang langsung memanggil entitas!
2. **Proximity Sanity System (Kewarasan Berbasis Jarak Tim):**
   - Berada sendirian di lorong gelap menguras Sanity dengan cepat. Sanity rendah memicu *Halusinasi Dinamis* (suara pintu terbuka palsu, bisikan audio spatial, bayangan palsu yang lari melintas).
   - Berada berdekatan dengan rekan tim (dalam radius 15 stud) memberikan efek *Comfort Aura* yang menstabilkan Sanity. Ini mendorong kerja sama tim alami.
3. **Asymmetric Environmental Puzzles (Bukan Sekadar Kunci):**
   - Teka-teki membutuhkan peran ganda: Satu pemain di Ruang Observasi memantau CCTV dan memberi tahu kapan sensor aktif, pemain lain menyusup ke laboratorium untuk mengambil sampel serum.
4. **7 Ending Konsekuensial (Moral & Tactical Choices):**
   - Ending ditentukan oleh: Apakah Anda mengkhianati tim? Berapa audio tape rahasia yang dikumpulkan? Apakah Sanity salah satu pemain habis di ruang ritual? Apakah Anda mengorbankan diri demi membuka gerbang rekan?

---

## 2. SETTING & CERITA (LORE)

Pada tahun 1984, Sanatorium Santa Agatha yang terisolasi di pegunungan bersalju dijadikan fasilitas riset rahasia pemerintah: **"Project Silentium"**. Proyek ini dipimpin oleh Dr. Alistair Finch untuk meneliti resonansi frekuensi otak manusia terhadap gelombang suara infra-rendah guna menghilangkan rasa takut.

Eksperimen gagal fatal. Gelombang suara tersebut merobek batas realitas, melepaskan entitas transdimensional bernama **"The Weeping Chorus"**. Seluruh staf dan pasien terperangkap dan lenyap, menyisakan koridor berdarah yang diselimuti kabut frekuensi aneh.

Pemain berperan sebagai Tim Penyelidik Independen (1-4 pemain) yang dikirim untuk memeriksa hilangnya sinyal fasilitas. Ketika elevator masuk runtuh, mereka terjebak di lantai bawah tanah dan harus bertahan hidup, memecahkan rahasia, dan memilih jalan keluar mereka.

---

## 3. CORE GAMEPLAY LOOP (HUMAN-POV)

```mermaid
flowchart TD
    A["Infiltrasi & Orientasi Awal<br/>(Lantai Basement Sanatorium)"] --> B["Eksplorasi & Manajemen Sumber Daya<br/>(Baterai Senter, Medkit, Penenang Sanity)"]
    B --> C["Tantangan Teka-Teki Reaktor & Terminal"]
    C --> D{"Interaksi Entitas 'The Listeners'"}
    D -- "Terdengar / Terdeteksi" --> E["Sembunyi & Tahan Nafas / Alihkan dengan Suara Radio"]
    D -- "Senyap & Kerja Sama" --> F["Penyelesaian Objektif Sektor"]
    E --> F
    F --> G{"Titik Pilihan Kritis di Sektor Akhir"}
    G --> H["Penentuan 1 dari 7 Ending"]
```

---

## 4. 7 ENDING BERSEJARAH (PERSYARATAN & DAMPAK)

| Ending | Nama Ending | Kategori | Persyaratan Eksekusi |
| :--- | :--- | :--- | :--- |
| **Ending 1** | **The Coward's Solo** | Bad / Egoist | Satu pemain mengaktifkan elevator evakuasi darurat tanpa menunggu rekan lain, mengunci gerbang dari luar. Rekan yang tertinggal tewas, pemain selamat tapi dihantui rasa bersalah selamanya di cutscene rumah sakit. |
| **Ending 2** | **The Martyr's Seal** | Heroic Martyr | Seorang pemain secara sukarela memasuki Ruang Dekontaminasi Beracun untuk menahan tuas pintu gerbang utama dari dalam agar rekan-rekannya bisa lolos sebelum ruangan terkunci otomatis selamanya. |
| **Ending 3** | **The Buried Truth** | Lore Investigation | Tim menemukan ke-6 Kaset Rekaman Dr. Alistair dan floppy disk enkripsi hitam, lalu mentransmisikannya via Terminal Satelit di atap sebelum keluar. Kebenaran fasilitas dibocorkan ke media dunia. |
| **Ending 4** | **The Abyssal Vessel** | Corrupted / Betrayal | Pemain yang memiliki Sanity 0 mencapai Altar Batu Hitam di ruang isolasi dan melakukan interaksi terlarang. Pemain tersebut bermutasi menjadi Avatar Entitas baru dan memburu sisa pemain lain. |
| **Ending 5** | **Total Oblivion** | Total Defeat | Waktu permainan habis atau seluruh Sanity pemain habis mencapai 0 secara bersamaan. Lampu seluruh fasilitas mati total, kabut hitam menelan ruangan, dan seluruh pemain menjadi bagian dari "The Weeping Chorus". |
| **Ending 6** | **The Chrono Paradox** | Sci-Fi Glitch | Memasukkan tanggal anomali (13-13-1984) ke dalam Konsol Frekuensi Inti. Fasilitas mengalami distorsi kuantum, layar memutih, dan semua pemain terbangun kembali di dalam van sebelum masuk sanatorium (Time Loop tak berujung). |
| **Ending 7** | **The Purified Dawn** | Golden True Ending | Keempat pemain selamat, berhasil menyalakan ketiga Pylon Radiasi UV tanpa ada yang tertinggal, melumpuhkan entitas utama, dan melarikan diri keluar gerbang tepat saat matahari terbit di atas pegunungan bersalju. |

---

## 5. FITUR SISTEM: MENU, MATCHMAKING GLOBAL & LOBBY PARTY

### A. Tampilan Menu Interaktif & Sinematik
- **Latar Belakang 3D Dinamis:** Kamera menyorot koridor rumah sakit terbengkalai dengan lampu neon berkedip lembut, kabut tipis volumetrik, dan rintik hujan di kaca jendela.
- **Audio Atmosferik:** Suara desau angin gunung, detak jam dinding tua, dan instrumen piano minor yang mencekam.
- **Navigasi Tab Ergonomis (Human-POV):**
  1. `[ QUICK PLAY (CARI TIM GLOBAL) ]`: Mencari pemain random dari seluruh server Roblox.
  2. `[ BUAT / GABUNG LOBBY TEMAN ]`: Membuat ruangan privat, mengundang teman Roblox, atau memasukkan Room Code 6-digit.
  3. `[ GALERI ENDING (ARCHIVES) ]`: Menampilkan 7 slot ending yang telah dibuka lengkap dengan sinopsis dan badge penghargaan.
  4. `[ PENGATURAN (SETTINGS) ]`: Slider Volume Master, SFX, Sensitivitas Kamera, Headbob On/Off, Grafis Rendah/Tinggi.
  5. Setiap menu memiliki tombol `[ X / KEMBALI ]` yang tegas dan tidak menjebak pemain mobile/tablet.

### B. Global Cross-Server Matchmaking (< 1 Menit)
- **Arsitektur:** Menggunakan `MemoryStoreService` (Sorted Map & Queue) dan `MessagingService` Roblox.
- **Mekanisme Pendaftaran:**
  1. Pemain menekan "Cari Tim". Pemain didaftarkan ke antrean global lintas server (`GlobalMatchQueue`).
  2. Sistem melakukan polling queue setiap 2 detik mencari kelompok 2-4 pemain.
  3. **Batas Waktu Maksimal 60 Detik:** Terdapat countdown timer visual di layar. Jika dalam 60 detik belum mencapai 4 pemain penuh, sistem otomatis memulai match dengan pemain yang telah terkumpul (minimal 1 atau 2 pemain) atau memprioritaskan server reserved baru.
  4. Begitu tim terbentuk, Server memanggil `TeleportService:ReserveServer` dan memindahkan semua pemain dari server manapun ke instansi game yang sama secara serentak.

### C. Lobby Party & Invite Teman Antar Server
- **Party Host Control:** Pemain yang membuat lobby menjadi Host.
- **Sistem Kode Lobby:** Menghasilkan 6 karakter alfanumerik unik (contoh: `WARD-84`).
- **Roblox Social Invite:** Membuka menu resmi `SocialService:PromptGameInvite(player)` sehingga pemain bisa langsung mengundang teman online di daftar pertemanan Roblox.
- **Cross-Server Teleportation:** Ketika teman menerima undangan atau memasukkan kode lobby dari server lain, `MessagingService` mengirim pesan sinkronisasi dan `TeleportService:TeleportToPlaceInstance` memindahkan teman tersebut langsung ke server dan ruangan host.

---

## 6. MEKANIK HUMAN-POV (BUKAN BOT ASAL JADI)

1. **True First-Person Camera Rig:**
   - Kamera terpasang di kepala karakter dengan spring-damping physics untuk subtle headbob realistis saat berjalan dan berlari (dapat diatur di settings).
   - Tubuh karakter tetap terlihat saat melihat ke bawah (True First Person Body Awareness).
2. **Dynamic Flashlight & Battery Decay:**
   - Senter bukan sekadar lampu sorot statis, melainkan memiliki physics beam yang goyang mengikuti gerakan tangan.
   - Baterai berkurang perlahan. Saat mendekati entitas, senter berkedip (flicker) sebagai indikator peringatan bahaya tanpa perlu jumpscare visual norak.
3. **Sound-Based Heartbeat & Breath:**
   - Detak jantung pemain membesar seiring penurunan Sanity atau kedekatan dengan bahaya.
   - Tombol `[ SPACE ]` saat bersembunyi mengaktifkan **"Tahan Nafas"** dengan indikator paru-paru di UI.
4. **Physical Tactile Interactions:**
   - Pintu dibuka dengan mendorong atau menahan engsel (bukan klik langsung tembus).
   - Interaksi menggunakan `ProximityPrompt` dengan ikon keyboard dan gamepad/touch responsif.
