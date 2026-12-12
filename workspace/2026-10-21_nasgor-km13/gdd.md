# NASI GORENG KM 13 — Game Design Document

**Anomaly Night Shift · Roblox · versi GDD 0.1 (21 Oktober 2026)**

> **Ringkasan.** Pemain menjadi Dimas, anak penjual nasi goreng yang hilang secara misterius, yang meneruskan gerobak ayahnya di pinggir Jalan Lintas Kemuning KM 13. Setiap malam ada pembeli yang datang; sebagian manusia, sebagian bukan. Pemain hanya punya dua pilihan utama: **LAYANI** atau **TUTUP WARUNG**. Salah melayani hantu memberi *Tanda*; terlalu sering tutup membuat warung bangkrut. Tujuh malam menuju Malam Satu Suro membuka **7 ending**, masing-masing dengan cutscene sendiri. Semua hantu dibuat dari blok Roblox sederhana dan digerakkan dengan animasi bawaan Roblox atau kode.

| Tab | Isi |
|---|---|
| **GDD Utama** (tab ini) | Konsep, mekanik, struktur malam, level, UI, audio, produksi |
| **Hantu & Anomali** | Bestiary: perilaku, tanda pengenal, konsekuensi, anomali lingkungan, pelanggan normal |
| **Model Hantu** | Model sheet blok + tabel part siap dibangun di Roblox Studio |
| **Cerita & Catatan** | Lore, karakter, alur 7 malam, teks 7 Catatan Bapak, catatan penjelasan |
| **7 Ending & Cutscene** | Syarat tiap ending + naskah shot-by-shot semua cutscene |
| **Teknis & Animasi** | ID animasi, kode Luau gerak hantu, cermin, cutscene, penyimpanan data |

---

## 1. Identitas game

| Item | Keputusan |
|---|---|
| Judul kerja | **Nasi Goreng KM 13** (judul Roblox: *Nasi Goreng KM 13: Anomaly Night Shift*) |
| Genre | Horor anomali / spot-the-difference, first person, berbasis keputusan |
| Platform | Roblox — PC, mobile, tablet, konsol |
| Mode | **Solo atau main bareng 2–4 pemain** lewat party di lobi (satu warung per reserved server, tanpa host; malam diambil dari anggota yang paling sedikit malamnya) |
| Durasi satu run | 7 malam × ±9 menit + cutscene ≈ 75–90 menit |
| Replay | 7 ending, galeri ending, badge, checkpoint per malam |
| Target pemain | 13+, penyuka horor ringan, cerita misteri, dan folklor Indonesia |
| Rating konten | Isi kuesioner *Maturity & Compliance* Roblox dengan jujur. Rancangan ini menghindari darah dan gore; yang ada adalah jumpscare, hantu folklor, dan tema kematian |
| Gaya visual | Blok Roblox klasik, part polos dengan material bawaan, lighting `Future`, kabut tebal, satu sumber cahaya hangat di warung |
| Bahasa | Indonesia (subtitle Inggris disiapkan lewat tabel lokalisasi) |
| Referensi genre | Pola "perhatikan yang berubah" ala *Exit 8*, *I'm on Observation Duty*, dan *That's Not My Neighbor*, dibawa ke warung kaki lima Indonesia |

## 2. Hook dan pilar desain

**Hook:** *"Pembeli selalu benar. Kecuali kalau dia bukan manusia."*

1. **Rutinitas yang akrab.** Bunyi *tek-tek* sutil di wajan, lampu bohlam di bawah terpal biru, kursi plastik merah. Horor bekerja paling baik kalau yang normal terasa sangat dikenal.
2. **Ragu itu mahal.** Setiap keputusan punya harga. Menutup warung untuk pembeli asli berarti rugi; melayani hantu memberi Tanda. Pemain tidak bisa "aman" dengan menutup terus.
3. **Folklor Nusantara dalam blok.** Pocong, kuntilanak, tuyul, genderuwo, dan hantu lokal KM 13 dibangun dari part sederhana khas Roblox. Seram dari *perilaku dan detail kecil*, bukan dari model rumit.
4. **Pilihan yang berbekas.** Tujuh ending dengan syarat jelas. Catatan Bapak dan tindakan kebaikan kecil menentukan apakah pemain bisa menyelamatkan ayahnya.

## 3. Premis singkat

Tiga bulan lalu **Pak Karto** hilang dari gerobaknya di KM 13. Wajannya masih hangat, sepiring nasi goreng masih utuh di meja. Ibu sakit dan utang menumpuk, jadi anaknya, **Dimas (19)**, meneruskan jualan di tempat yang sama. Di laci gerobak, Dimas menemukan buku catatan Bapak berisi aturan aneh: *jangan layani pembeli yang tidak mau garam, tutup terpal kalau lampu jalan berkedip tiga kali, jangan menoleh ke pohon beringin setelah jam dua.*

Tujuh malam lagi adalah **Malam Satu Suro**. Pohon beringin di belakang warung menunggu sesuatu yang dijanjikan Bapak dua puluh tahun lalu. Cerita lengkap ada di tab **Cerita & Catatan**.

## 4. Core loop

```
SATU PEMBELI (±20–40 detik)
  pembeli datang dari bahu jalan (S1 / S2)
        │
        ▼
  AMATI: wujud, langkah, bayangan, cermin gerobak, cara bicara, pesanan
        │
        ├── yakin normal ──► LAYANI ──► mini-game masak ──► bayar ──► uang +
        │
        ├── curiga ────────► TANYA / SENTER / CERMIN ──► putuskan
        │
        └── yakin anomali ─► TUTUP WARUNG ──► dengarkan sampai aman ──► BUKA LAGI

SATU MALAM (±9 menit, 22:00–04:30)
  briefing setoran ─► 8–12 pembeli + 1–3 anomali lingkungan ─► cari 1 Catatan Bapak
  ─► subuh ─► hitung setoran ─► simpan checkpoint ─► malam berikutnya

SATU RUN (7 malam)
  Malam 1–6 belajar aturan dan anomali baru ─► Malam 7 (Satu Suro) ─► 1 dari 7 ending
```

## 5. Mekanik inti

### 5.1 LAYANI — mini-game masak

Mini-game dibuat singkat (8–12 detik) supaya fokus pemain tetap pada pembeli.

| Langkah | Input PC | Umpan balik |
|---|---|---|
| 1. Tuang minyak | `E` | suara *cesss*, uap |
| 2. Masukkan bumbu & nasi | `E` | wajan berasap, partikel nasi |
| 3. Aduk 4× mengikuti ritme | `E` tepat saat ikon *tek* menyala | bunyi *tek-tek*, nasi berubah cokelat |
| 4. Tambahan pesanan | `1` telur, `2` pedas, `3` tanpa sayur, `4` garam sedikit | ikon di atas piring |
| 5. Sajikan | `E` | piring berpindah ke meja pembeli |

| Menu | Harga |
|---|---|
| Nasi goreng biasa | Rp 15.000 |
| Nasi goreng spesial (telur + ayam) | Rp 20.000 |
| Tambah telur | + Rp 3.000 |
| Tip cepat (disajikan < 12 detik) | + Rp 2.000 |
| Salah tambahan pesanan | − Rp 5.000 dan pembeli mengeluh |

### 5.2 TUTUP WARUNG

- **Tahan `F` selama 1,5 detik.** Terpal depan turun (tween 0,6 detik), lampu bohlam mati, layar gelap dengan vignette.
- Selama tertutup, pemain **hanya bisa mendengar**: ketukan di terpal, bisikan, lompatan menjauh, tawa memudar. Subtitle audio wajib aktif untuk aksesibilitas.
- Anomali pergi setelah 6–12 detik dan ditandai **isyarat aman**: suara kucing mengeong dan jangkrik kembali berbunyi.
- **Membuka sebelum isyarat aman = +1 Tanda** (anomali masih di depan gerobak).
- Menutup saat pembeli **normal** berdiri di depan: pembeli berkata *"Lho, tutup, Mas?"* dan pergi. Tidak ada Tanda, tetapi kehilangan penjualan.
- Menutup saat tidak ada apa-apa hanya membuang waktu (antrean pembeli bisa pergi).

### 5.3 PERIKSA — alat pemain

| Alat | Input | Fungsi |
|---|---|---|
| **Senter** | `Q` | Sorot kaki dan bayangan. Menyorot wajah pembeli normal membuat mereka silau dan bar sabar turun 20% |
| **Cermin gerobak** | toleh ke tiang kiri gerobak | Menampilkan pantulan pembeli lewat `ViewportFrame`. Beberapa anomali menunjukkan wujud asli di cermin |
| **Tanya** | `R` | Satu pertanyaan per pembeli dari 3 pilihan: *"Dari mana, Mas?"*, *"Biasanya pesan apa?"*, *"Garamnya gimana?"* |
| **Dengar** | otomatis | Langkah sandal (normal), hening (melayang), *duk-duk* (lompat), langkah berat (raksasa), tetesan air |

**Prinsip keadilan:** setiap anomali punya **minimal satu tanda visual dan satu tanda audio atau dialog**, terbaca dalam 5 detik pertama, dan tidak bergantung pada warna saja (aman untuk buta warna).

### 5.4 Anomali lingkungan

Di sela pembeli, sesuatu di sekitar warung berubah (lampu, patok KM, kucing, radio, kursi). Pemain harus **menutup warung dalam batas waktu** (10–20 detik, tergantung anomali). Jika terlambat: jumpscare kecil dan **+1 Tanda**. Daftar lengkap L01–L14 ada di tab **Hantu & Anomali**.

**Peringatan dini:** 3 detik sebelum anomali muncul, suara jangkrik **berhenti**. Ini isyarat konsisten yang diajarkan Catatan #1.

### 5.5 Tanda (nyawa malam)

Tanda adalah cap tangan hitam yang muncul di kaca etalase. **3 Tanda dalam satu malam = Ending 1 (Pelanggan Terakhir).** Tanda di-reset setiap malam.

| Sumber | Tanda |
|---|---|
| Melayani anomali biasa | +1 |
| Melayani Genderuwo | +2 |
| Melayani Kembaran | langsung Ending 1 |
| Melayani Bapak Palsu (Malam 7) | langsung Ending 4 |
| Melayani Tuyul | 0 Tanda, tetapi uang malam itu −50% |
| Telat menutup saat anomali lingkungan | +1 |
| Membuka terpal sebelum isyarat aman | +1 |
| Menatap pohon beringin > 1,5 detik setelah 02:00 (mulai Malam 2) | +1 |
| Membatalkan jalan kabur (lihat Ending 3) | +1 |

Umpan balik bertahap: **1 Tanda** = cap tangan di etalase; **2 Tanda** = lampu warung meredup dan terdengar napas di belakang pemain; **3 Tanda** = cutscene Ending 1.

### 5.6 Uang dan setoran

- **Setoran malam = 70% dari total nilai pesanan semua pembeli normal malam itu**, dibulatkan ke bawah ke kelipatan Rp 5.000, dan ditampilkan saat briefing.
- Gagal setoran = **1 tunggakan** ke rentenir (Bang Jago). **Tunggakan kedua = Ending 2 (Gulung Tikar)**, dicek di akhir Malam 2–6.
- Ruang toleransi 30% sengaja cukup untuk 2–3 kesalahan menutup atau satu kali memberi makan Ucup gratis.

### 5.7 Catatan Bapak

Tujuh halaman buku catatan Pak Karto, **satu per malam**, tersembunyi di sekitar warung. Halaman hanya muncul pada malamnya; jika terlewat, pemain bisa mengulang malam itu dari checkpoint. Mengambil catatan berarti meninggalkan gerobak (pembeli bisa menunggu dan bar sabar turun), jadi waktunya harus dipilih.

| # | Malam | Lokasi | Isi singkat |
|---|---|---|---|
| 1 | 1 | Laci gerobak (otomatis, tutorial) | Aturan dasar warung |
| 2 | 2 | Di bawah bangku panjang | Garam, kembang kamboja, Ucup |
| 3 | 3 | Terselip di tiang lampu jalan | Tuyul, Genderuwo, bus 1998 |
| 4 | 4 | Kaleng di dalam halte | Pengakuan perjanjian dengan beringin |
| 5 | 5 | Di bawah Patok KM 13 | Penumpang bus yang terjebak |
| 6 | 6 | Di balik cermin gerobak | "Bapak selalu memanggilmu *Le*" |
| 7 | 7, sebelum 02:00 | Lubang batang beringin | Resep Nasi Goreng Penebus |

Teks lengkap ada di tab **Cerita & Catatan**. Jumlah catatan membuka opsi di Malam 7 (lihat tab **7 Ending & Cutscene**).

### 5.8 Kebaikan

**Ucup**, anak pemulung yang tidur di halte, datang pada Malam 2, 4, dan 6 dengan uang Rp 2.000. Pemain bisa memilih **Layani Gratis** (Kebaikan +1, tanpa uang) atau Tutup Warung. Ucup adalah manusia; ia sengaja dibuat mirip Tuyul dari kejauhan supaya pemain belajar memeriksa sebelum menuduh. **Kebaikan ≥ 2** adalah salah satu syarat true ending.

### 5.9 Tek-tek

Tekan `T` untuk memukul wajan dengan sutil (*tek-tek-tek*) dan memanggil pembeli lebih cepat saat sepi. Mulai Malam 5, *tek-tek* setelah pukul 02:00 menaikkan peluang anomali berikutnya (diajarkan Catatan #5). Ini pilihan risiko demi setoran.

### 5.10 Stok dan gas

Stok dibuat ringan agar tidak mengalihkan fokus: 1 tabung gas 3 kg habis sekali per malam (Malam 3 ke atas). Mengganti tabung berarti berjongkok di belakang gerobak selama 4 detik, membelakangi jalan dan menghadap pohon beringin. Ini momen tegang yang dirancang.

### 5.11 Checkpoint dan penyimpanan

- Disimpan di awal setiap malam: nomor malam, uang, tunggakan, Catatan, Kebaikan, ending yang sudah terbuka.
- Tidak ada menu pilih malam. Setelah ending, MAIN LAGI mengulang malam ending itu dari checkpoint-nya, sehingga pemain bisa memburu ending lain tanpa mengulang dari awal.

## 6. Struktur 7 malam

Waktu game: **1 jam = 80 detik nyata**. Malam 1 berlangsung 22:00–01:00 (tutorial); Malam 2–7 berlangsung 22:00–04:30.

| Malam | Judul | Pembeli | Anomali pembeli (baru **tebal**) | Anomali lingkungan | Catatan | Beat cerita |
|---|---|---|---|---|---|---|
| 1 | Buka Lapak | 6 | **Pocong** | L01 lampu kedip 3× | #1 | Tutorial; telepon Ibu |
| 2 | Bau Kamboja | 9 | **Kuntilanak**, Pocong | L02 tek-tek dari gelap, L06 kucing berdiri | #2 | Ucup pertama kali datang |
| 3 | Tamu Besar | 10 | **Genderuwo**, **Tuyul**, Kuntilanak | L03 menu berubah, L07 radio 1998 | #3 | Gas habis pertama kali |
| 4 | Pesanan Antar | 11 | **Ojol Tanpa Kepala**, **Nenek Kaki Terbalik**, Tuyul, Pocong | L04 patok jadi 31, L05 wajan berisi kembang, L08 kursi menghadap beringin | #4 | Dimas tahu tentang perjanjian |
| 5 | Bus Terakhir | 12 | **Rombongan Bus 98**, **Mbak Sari Palsu**, Genderuwo, Kuntilanak, Nenek | L09 bus tanpa sopir lewat, L10 lampu merah, L11 hujan hanya di atas tenda | #5 | Bus 1998 berhenti di seberang |
| 6 | Wajah yang Sama | 12 | **Kembaran**, **Pak RT Palsu**, **Tio Palsu**, Ojol, Tuyul, Mbak Sari Palsu | L12 bayangan ganda, L13 telepon dari nomor Bapak, L14 Dimas kedua di ujung jalan | #6 | Bapak "menelepon" |
| 7 | Malam Satu Suro | 12 sampai 02:30 | Campuran semua + **Bapak Palsu**, **Mbah Beringin** | Campuran + pengepungan | #7 | Final; 6 ending tersedia |

Rasio anomali pembeli: 17% → 22% → 30% → 36% → 42% → 50% → 58%. Urutan pembeli diacak dengan seed per malam, tetapi anomali **baru** selalu muncul sekali di 1/3 awal malam dengan tanda yang paling jelas (perkenalan), lalu muncul lagi dengan tanda yang lebih halus.

## 7. Aturan Warung (kartu laminasi yang dilihat pemain)

Kartu ini bertambah setiap kali Catatan ditemukan. Di awal hanya aturan 1–3 yang terbaca.

1. Buka jam sepuluh malam. Tutup sebelum subuh.
2. Kalau jangkrik berhenti, siapkan tangan di terpal.
3. Lampu jalan berkedip tiga kali = turunkan terpal.
4. Yang tidak mau garam, bukan manusia. *(Yang minta garam sedikit belum tentu.)*
5. Pembeli tanpa bayangan jangan dilayani.
6. Jangan menoleh ke beringin setelah jam dua.
7. Jangan buka terpal sebelum kucing mengeong.
8. Kalau ada yang pesan "seperti biasa" dan kamu tidak kenal dia, tutup.
9. Bapak selalu memanggilmu *Le*.

## 8. Pelanggan normal

Pelanggan langganan membuat pemain hafal "versi asli", sehingga versi palsu di Malam 5–6 terasa menakutkan.

| Pelanggan | Ciri | Kebiasaan (tanda asli) | Muncul | Versi palsu |
|---|---|---|---|---|
| **Pak RT Joko** | batik cokelat, peci hitam | "Garamnya **dikit** aja, darah tinggi" | M1+ | M6: bilang "**jangan** pakai garam", tanpa bayangan |
| **Bang Ucok** | singlet, handuk leher, sopir truk | Spesial dua bungkus, bayar uang pas | M1+ | — |
| **Mbak Sari** | seragam perawat, topi bergaris biru, papan nama "SARI" | Makan di tempat, cerita soal shift | M2+ | M5: papan nama kosong, punggung berlubang di cermin |
| **Rendi** | jaket ojol tosca "JekNesia" (merek fiktif) | **Selalu melepas helm** saat memesan | M2+ | Lihat Ojol Tanpa Kepala (M4+) |
| **Tio** | hoodie abu, ransel, mahasiswa | Pedas, mengeluh soal skripsi | M2+ | M6: tudung menutup wajah, "skripsiku selesai tahun 1998" |
| **Pak Darto** | seragam satpam | Datang jam 01:00 tepat | M3+ | — |
| **Ucup** | anak kecil, kaos bola merah, sandal jepit | Uang Rp 2.000, malu-malu | M2, M4, M6 | Tuyul sering meniru dari jauh |

**Pembeli acak** dibangun dari rig R6 dengan `BodyColors` dari palet 12 warna kulit dan 20 kombinasi baju-celana, ditambah aksesori part sederhana (topi, helm, tas). Tidak ada aset katalog yang wajib dibeli atau diunggah.

## 9. Lokasi dan level

![Peta lokasi KM 13 dengan inset warung](assets/peta-km13.svg)

| Landmark | Posisi (stud) | Fungsi |
|---|---|---|
| Gerobak + tenda terpal biru | (0, 0), tenda 16 × 12 | Pusat permainan |
| Titik pembeli | (0, −3.4) | Tempat pembeli berdiri |
| Posisi pemain | (0, 3.4) | Kamera first-person menghadap jalan |
| Cermin gerobak | tiang kiri (−3.6, −0.9) | Alat periksa |
| Lampu jalan PJU | (11, −7) | Anomali L01 dan L10, Catatan #3 |
| Patok KM 13 | (20, −8) | Anomali L04, Catatan #5, batas jalan kabur |
| Halte tua | (−30, −6.5) | Tempat Ucup, Catatan #4 |
| Pohon beringin | (−4, 25), tajuk r = 13 | Rumah Mbah Beringin, Catatan #7 |
| Jurang + pagar penyok | z < −36 | Lokasi kecelakaan Bus 98 |
| Makam tua Blok C | (40–64, 4–32) | Alamat pesanan ojol hantu |
| Spawn pembeli S1 / S2 | (−68, −7.5) / (68, −7.5) | Pembeli berjalan di bahu jalan |
| Batas loop Ending 3 | x = ±150 | Teleport jalan tanpa ujung |

**Lighting yang direkomendasikan**

- `Lighting.Technology = Future`, `ClockTime = 0` selama malam (jam di HUD dikendalikan skrip, bukan langit), `Brightness = 0.4`, `Ambient = (20, 22, 30)`, `OutdoorAmbient = (35, 38, 50)`.
- **Atmosphere**: `Density 0.5`, `Offset 0.1`, `Color (40, 45, 60)`, `Decay (20, 22, 30)`, `Haze 1.5`, `Glare 0`. Saat ada objek Atmosphere, properti `Fog*` di Lighting tidak dipakai, jadi kabut diatur di Atmosphere saja.
- Lampu warung: `PointLight` Range 18, Brightness 2, Color (255, 214, 150). Lampu jalan: `SpotLight` Range 30, Angle 70, Color (255, 200, 120).
- `ColorCorrectionEffect`: Saturation −0.25, Contrast 0.1, TintColor (220, 225, 255). `BloomEffect` Intensity 0.6.
- Subuh (04:15–04:30): tween `ClockTime` 4.5 → 6 dan Atmosphere Color ke (120, 110, 130).

## 10. Kamera dan kontrol

Pemain berdiri di belakang gerobak. Kamera first-person (`CameraMode = LockFirstPerson`), kepala bisa menoleh ±160°, jadi berbalik penuh berarti melihat pohon beringin. Pemain bisa berjalan bebas di area tenda dan ke landmark untuk mengambil Catatan.

| Aksi | PC | Mobile | Konsol |
|---|---|---|---|
| Layani / langkah masak | `E` | tombol LAYANI | `ButtonX` |
| Tutup / buka warung | tahan `F` | tahan tombol merah | tahan `ButtonB` |
| Senter | `Q` | tombol senter | `ButtonY` |
| Tanya | `R` | tombol tanya | `DPadUp` |
| Tambahan pesanan | `1`–`4` | ikon di atas wajan | `DPad` |
| Tek-tek | `T` | tombol sutil | `ButtonL1` |
| Buku catatan | `Tab` | ikon buku | `ButtonSelect` |
| Menoleh / berjalan | mouse / WASD | geser layar / joystick | stik kanan / kiri |

Gunakan `ContextActionService` agar tombol mobile dibuat otomatis dan bisa dipindah dari menu pengaturan.

## 11. HUD dan UI

![Mockup HUD saat melayani pembeli](assets/hud-mockup.svg)

- **Kiri atas:** jam game, nomor malam, jam subuh.
- **Kanan atas:** uang / setoran dengan progress bar, tiga slot Tanda berbentuk cap tangan.
- **Atas kepala pembeli:** bar sabar (`BillboardGui`) dan balon dialog pesanan.
- **Bawah:** tombol LAYANI, TUTUP WARUNG (merah, tahan), SENTER, TANYA. Di mobile, tombol pindah ke sisi kanan.
- **Kiri bawah:** cermin gerobak (hanya terlihat saat pemain menoleh ke kiri).
- **Tanpa menu utama:** pemain masuk dari lobi dan langsung bermain. Panel jeda berisi Pengaturan, **Galeri Ending** (7 polaroid; yang belum terbuka berupa siluet; hanya saat main sendiri), toko kosmetik dan KE LOBI.
- **Pengaturan aksesibilitas:** subtitle untuk semua isyarat suara (default ON), intensitas jumpscare (Normal / Lembut: tanpa zoom wajah dan suara keras), kurangi kedipan cahaya, sensitivitas kamera, ukuran teks.

## 12. Desain audio

Semua suara diambil dari **Creator Store** dengan lisensi yang boleh dipakai, atau direkam sendiri lalu diunggah. Jangan memakai ID audio milik orang lain yang belum diverifikasi; sejak pembaruan privasi audio Roblox, banyak audio publik tidak bisa diputar di game lain.

| Isyarat | Arti bagi pemain |
|---|---|
| Jangkrik berhenti | Anomali akan muncul (3 detik) |
| Langkah sandal di kerikil | Pembeli kemungkinan manusia |
| Hening total saat pembeli mendekat | Melayang (Kuntilanak, Nenek) |
| *Duk... duk...* | Pocong |
| Tanah bergetar pelan | Genderuwo |
| Langkah kecil cepat + gemerincing koin | Tuyul |
| Tetes air | Penumpang Bus 98 |
| *Tek-tek* dari kegelapan saat pemain tidak memukul wajan | Anomali L02 |
| Kucing mengeong, jangkrik kembali | Aman membuka terpal |
| Azan subuh sayup / ayam berkokok | Malam selesai |

**Musik:** hampir tidak ada. Radio warung memutar dangdut lirih dan berita lalu lintas sebagai ambience normal. Perubahan isi radio adalah anomali L07.

**Catatan budaya:** azan subuh dipakai sebagai penanda waktu yang wajar dalam suasana Indonesia, diputar sayup dan tidak pernah dipakai untuk jumpscare. Opsi pengganti tersedia: ayam berkokok dan langit memutih.

## 13. Progres dan replay

- **7 badge ending** + badge tambahan: *Pelanggan Setia* (layani 50 pembeli normal), *Mata Elang* (satu malam tanpa salah), *Anak Bapak* (kumpulkan 7 Catatan). Cek kuota dan biaya pembuatan badge di Creator Hub sebelum produksi.
- **Galeri Ending** menampilkan polaroid, judul, dan tombol putar ulang cutscene.
- **Mode Lembur** (terbuka setelah true ending): malam tanpa akhir dengan semua anomali acak dan papan skor pribadi.

## 14. Monetisasi (opsional, etis)

- Game gratis. Tidak menjual petunjuk ending, Tanda tambahan, atau lewati malam.
- Game pass kosmetik: **Skin Gerobak** (gerobak biru klasik, gerobak motor), **Celemek Batik**, **Wajan Kuningan**, **Lampu Petromaks**.
- Satu developer product: **Traktir Ucup**, donasi kosmetik yang hanya menambah stiker di gerobak, tanpa efek gameplay.

## 15. Konten dan kepatuhan Roblox

- Tanpa darah, organ, atau luka. "Lubang" Sundel di punggung berupa ruang gelap dengan pinggiran ungu bercahaya.
- Tidak memakai merek asli: jaket ojol memakai merek fiktif *JekNesia*, kaleng uang adalah "kaleng biskuit" polos.
- Tema pesugihan dan kematian ditampilkan sebagai cerita rakyat, bukan ajakan.
- Jumpscare maksimal satu kali per kesalahan, dengan opsi intensitas Lembut.
- Server 1 pemain, sehingga tidak ada chat antarpemain di dalam run.

## 16. Produksi dan roadmap

| Milestone | Isi | Selesai jika |
|---|---|---|
| **M0 Prototipe** | Greybox KM 13, 1 pembeli normal, Pocong, Layani/Tutup, Tanda | Satu malam 4 menit bisa dimainkan dari awal sampai subuh |
| **M1 Vertical slice** | Malam 1–2 lengkap, mini-game masak, HUD, audio cue dasar, Catatan #1–2 | 5 playtester bisa menamai minimal 2 tanda Pocong dan Kunti tanpa diberi tahu |
| **M2 Semua anomali** | 11 hantu + 14 anomali lingkungan, cermin, Tanya, pelanggan langganan | Setiap anomali punya tanda visual dan audio; uji buta warna lolos |
| **M3 Cerita dan ending** | Malam 3–7, 7 Catatan, 7 ending, 8 cutscene, galeri, badge | Ketujuh ending tercapai dalam uji QA dengan checkpoint |
| **M4 Polish dan rilis** | Optimasi mobile, lokalisasi Inggris, kuesioner maturity, ikon dan thumbnail | 60 FPS di PC menengah, ≥ 30 FPS di HP kelas menengah, tanpa error di output server |

**Perkiraan tim kecil:** 1 programmer Luau, 1 builder/level designer, 1 penulis/desainer (bisa merangkap), dukungan audio paruh waktu. Seluruh model hantu dibangun dari part, jadi tidak membutuhkan modeler 3D.

## 17. Risiko dan mitigasi

| Risiko | Mitigasi |
|---|---|
| Pemain merasa anomali tidak adil | Aturan "1 visual + 1 audio/dialog", perkenalan jelas di 1/3 awal malam, playtest tebak-tanda |
| Pemain menutup warung untuk semua orang | Setoran 70% dan tunggakan; pelanggan langganan ikut kecewa |
| Monoton setelah Malam 3 | Setiap malam punya mekanik atau anomali baru dan satu beat cerita |
| Performa mobile | Part sederhana, `CastShadow` hanya untuk objek penting, partikel ≤ 30 per emitter, streaming dimatikan karena peta kecil |
| Animasi atau audio tidak bisa diputar | Hanya animasi milik Roblox atau milik sendiri; gerak hantu memakai kode (lihat tab Teknis) |
| Sensitivitas budaya | Folklor ditampilkan dengan hormat; azan tidak dipakai untuk menakut-nakuti; true ending menekankan keikhlasan, bukan ritual mistis |
