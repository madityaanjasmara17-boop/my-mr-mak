# RUMAH SITAAN — Game Design Document

**Co-op Extraction Horror · Roblox · versi GDD 0.1 (24 Oktober 2026)**

> **Ringkasan.** Pemain adalah kru angkut baru di **Balai Lelang Sentosa**, perusahaan yang menyita rumah-rumah yang pemiliknya hilang. Tiap malam kru (1–4 pemain) masuk ke satu rumah sitaan, **menjarah barang berharga, membawanya ke bak pick-up, lalu pulang sebelum rumah "menutup"**. Setiap barang yang diambil membuat **Amarah Rumah** naik dan membangunkan **Penunggu**, hantu dengan aturan yang bisa dipelajari dan dilawan. Tiga malam membentuk satu **Kontrak** dengan target setoran; gagal setor berarti dipecat dan run berakhir. Inti serunya satu pertanyaan yang terus diulang: ***"Ambil satu lagi, atau pulang sekarang?"***

| Bagian | Isi |
|---|---|
| 1–3 | Identitas, hook, pilar, premis |
| 4 | **Core loop** (4 lapis) dan alasan kenapa seru |
| 5 | Mekanik inti: suara, barang, Amarah Rumah, tertangkap, pick-up, taksir, alat |
| 6 | Penunggu (6 utama + 3 gangguan) |
| 7 | Rumah, kampanye, ekonomi, modifier |
| 8 | Tantangan: kurva kesulitan, aturan keadilan, Tingkat Mandor |
| 9–12 | Ending, progres meta, UI/kontrol/audio, onboarding |
| 13–15 | Teknis Roblox, lingkup MVP, metrik playtest dan risiko |

---

## 1. Identitas game

| Item | Keputusan |
|---|---|
| Judul kerja | **Rumah Sitaan** (judul Roblox: *Rumah Sitaan: Setoran Tengah Malam*) |
| Genre | Co-op extraction horror (jarah lalu kabur), first person, push-your-luck |
| Platform | Roblox: PC, mobile, tablet, konsol |
| Mode | Solo atau 2–4 pemain lewat party di lobi (satu reserved server per kru) |
| Durasi | 1 malam ≈ 10 menit · 1 Kontrak (3 malam + belanja) ≈ 35–40 menit · kampanye 4 Kontrak + Malam Pelunasan ≈ 3 jam · setelahnya Mode Tanpa Akhir |
| Target pemain | 13+, penyuka horor co-op, *Doors*, *Lethal Company*, *R.E.P.O.* |
| Konten | Tanpa darah dan gore. Ketegangan dari suara, gelap, kejaran, dan jumpscare yang diberi tanda lebih dulu |
| Gaya visual | Interior rumah Indonesia 1980–2000an: ubin teraso, gorden renda, kalender bergambar, TV tabung, lemari jati. Lighting `Future`, gelap pekat, sumber cahaya utama dari senter |
| Bahasa | Indonesia, dengan tabel lokalisasi untuk Inggris |

## 2. Hook dan pilar desain

**Hook:** *"Semakin banyak yang kamu ambil, semakin rumah ingin kamu tinggal."*

1. **Serakah adalah pilihan.** Setiap barang memberi uang **dan** risiko. Pemain tidak pernah dipaksa mengambil Pusaka; mereka tergoda.
2. **Hantu punya aturan.** Tiap Penunggu punya cara mengenali dan cara melawan. Pemain yang belajar akan selamat; pemain yang asal lari akan tertangkap.
3. **Rumah membalas.** Amarah Rumah naik terlihat dan terdengar: lampu, pintu, jam dinding, napas di dinding. Pemain selalu tahu seberapa jauh mereka mendorong.
4. **Saling butuh, tetap bisa solo.** Barang besar diangkat berdua, teman yang tersandera bisa diselamatkan, dan tugas bisa dibagi. Solo tetap seimbang lewat skala target dan alat khusus.
5. **Adil tapi kejam.** Tidak ada kematian tanpa peringatan. Kalau pemain mati, ia tahu kenapa dan tahu apa yang harus dilakukan berbeda.

## 3. Premis singkat

Balai Lelang Sentosa milik **Juragan Sentosa** meminjamkan uang dengan bunga ringan kepada keluarga-keluarga yang terdesak. Tidak ada yang pernah gagal bayar, karena para peminjam selalu **hilang** sebelum jatuh tempo. Rumah mereka lalu disita bersama isinya.

Pemain baru saja direkrut sebagai kru angkut, dengan utang uang muka pick-up kepada Sentosa. Pekerjaannya sederhana: kosongkan rumah pada malam hari, jangan banyak tanya. Lama-lama kru menemukan pola. Barang tertentu "berpenghuni", setiap rumah menyimpan kisah pemiliknya, dan semua barang terbaik dikirim ke ruang bawah tanah Gudang Lelang, bukan ke balai lelang. Pada Malam Pelunasan kru harus memilih: melunasi utang dan menjadi bagian dari Sentosa, atau membakar semuanya.

---

## 4. Core loop

Core loop berlapis empat. Setiap lapis punya **keputusan**, **risiko**, dan **imbalan** sendiri.

```
LAPIS 1 · DETIK (10–30 detik)  ─ "Aman nggak?"
  DENGAR (langkah, mesin jahit, ketukan) ─► LIHAT (senter, cermin, plafon)
        ─► PILIH: ambil barang / diam / sembunyi / lari / pakai alat

LAPIS 2 · SATU TRIP (1–3 menit)  ─ "Satu lagi atau balik ke mobil?"
  masuk dari pick-up ─► cari barang ─► angkat (Amarah naik) ─► bawa pulang ke bak
        ─► barang di bak = AMAN (terhitung) · barang di tangan = HILANG kalau tertangkap

LAPIS 3 · SATU MALAM (±10 menit, 23:00–03:00)  ─ "Ambil Pusaka atau tidak?"
  briefing (riwayat rumah = petunjuk Penunggu) ─► 3–5 trip ─► kenali Penunggu
        ─► [opsional] ambil Pusaka = Perburuan langsung ─► PULANG
        ─► Taksir di gudang (bersih / palsu / berpenghuni) ─► jual ─► Kas Kru

LAPIS 4 · SATU KONTRAK (3 malam)  ─ "Belanja alat atau simpan uang?"
  target setoran diumumkan ─► belanja alat dari Kas ─► pilih 1 dari 2 rumah tiap malam
        ─► HARI SETOR: Kas ≥ target → kontrak berikutnya (target naik)
                       Kas < target → DIPECAT → run berakhir (Ending C)
```

### 4.1 Kenapa loop ini seru

| Rasa | Sumber dalam desain |
|---|---|
| **Tegang** | Barang di tangan belum aman sampai masuk bak. Setiap trip pulang adalah taruhan kecil |
| **Serakah** | Pusaka bernilai 3–5× barang lain, tetapi langsung memicu Perburuan |
| **Pintar** | Penunggu diacak dari daftar per rumah; kru yang membaca petunjuk lebih cepat memilih alat dan rute yang tepat |
| **Kerja sama** | Lemari jati butuh dua orang; Pusaka bisa dioper antarpemain saat dikejar; teman yang tersandera bisa diselamatkan |
| **Lucu-panik** | Barang rapuh pecah saat terbentur, teman menjatuhkan guci saat lari, klakson dibunyikan di saat salah. Momen yang enak diceritakan ulang |
| **Kemajuan** | Target naik tiap kontrak, rumah makin besar, Penunggu baru muncul, Buku Penunggu terisi |

### 4.2 Kenapa loop ini menantang

- **Tekanan tiga arah:** waktu (jam 03:00), Amarah (naik tiap barang), dan target (naik tiap kontrak). Pemain tidak bisa sekadar main aman, karena terlalu hati-hati berarti gagal setor.
- **Belanja alat memakan Kas yang sama dengan setoran.** Alat bagus membuat malam lebih mudah, tetapi bisa membuat kru gagal di Hari Setor.
- **Penunggu yang benar-benar berbeda.** Aturan yang menyelamatkan dari satu Penunggu justru mencelakakan di rumah lain (diam menyelamatkan dari Penjahit, tetapi diam terlalu lama di bawah plafon memanggil Anak di Plafon).
- **Kekalahan permanen di level kontrak**, tetapi progres meta (Reputasi, Buku Penunggu) tetap, jadi gagal tetap terasa sebagai belajar.

---

## 5. Mekanik inti

### 5.1 Gerak dan suara

Penunggu mendengar **lingkar suara** dari setiap aksi. Lingkar suara terlihat sebagai riak tipis di tepi layar (dapat dimatikan pada mode Sulit).

| Aksi | Radius suara (stud) | Amarah | Catatan |
|---|---|---|---|
| Jongkok jalan | 3 | 0 | Kecepatan 6 |
| Jalan | 8 | 0 | Kecepatan 12 |
| Lari | 24 | +0,2/detik | Kecepatan 20, stamina 6 detik, pulih 8 detik |
| Buka pintu cepat | 14 | +1 | Ketuk `E` |
| Buka pintu pelan | 4 | 0 | Tahan `E` 1,2 detik |
| Barang rapuh terbentur | 20 | +2 | Nilai barang −15% |
| Barang jatuh / dilempar | 18–30 | +2 | Bisa sengaja dipakai sebagai umpan |
| Klakson pick-up | 40 (luar rumah) | +3 | Memanggil teman, juga memanggil Penunggu ke pintu depan |
| Batuk (napas habis saat menahan napas) | 30 | +4 | Lihat 5.1.1 |

Suara yang menembus dinding diredam 50%, pintu tertutup 70%. Hujan (modifier) meredam semua suara 30%.

#### 5.1.1 Sembunyi dan tahan napas

- Tempat sembunyi: lemari, kolong kasur, balik gorden, kamar mandi. Setiap rumah punya 6–12.
- Saat Penunggu mendekat (≤ 8 stud), pemain bisa **menahan napas** (tahan `Spasi`, maksimal 5 detik). Melepas terlalu cepat membuat napas terdengar (radius 6). Melewati 5 detik memicu batuk.
- **Penunggu belajar dalam satu malam:** tempat sembunyi yang dipakai tiga kali akan diperiksa lebih dulu. Ini mendorong pemain berpindah dan membuat malam terasa makin sempit.

### 5.2 Barang

| Kelas | Contoh | Nilai (Rp ribu) | Cara bawa | Amarah saat diangkat |
|---|---|---|---|---|
| **Rongsok** | jam weker, sendok perak, radio transistor, kaset | 10–30 | Tas, 4 slot | +1 |
| **Antik** | piring keramik, gramofon, lukisan, lampu gantung | 40–90 | Dua tangan, **rapuh**, tidak bisa lari | +3 |
| **Langka** | lemari jati, mesin jahit tua, guci besar, sepeda onthel | 100–200 | **Dua pemain** (solo: troli atau diseret pelan, radius suara 12) | +6 |
| **Pusaka** | kotak perhiasan, keris, foto keluarga berbingkai emas, timbangan emas | 300–500 | Dua tangan, maksimal 1 per rumah | **+35 dan memicu Perburuan** |

- **Kecepatan saat membawa:** dua tangan −25% dan tidak bisa lari; Langka berdua −40%.
- **Barang rapuh** retak saat benturan dengan kecepatan > 10 stud/detik: −15% per benturan, pecah total pada benturan keempat.
- **Pusaka** selalu dijaga tanda yang jelas: cahaya lilin, bunga melati, atau foto pemilik menghadap barang itu. Pemain tidak pernah mengambilnya tanpa sadar.

### 5.3 Amarah Rumah

Amarah adalah meter 0–100 yang dipegang server. Inilah "jam bahaya" yang menyatukan semua sistem.

**Sumber kenaikan:** barang diangkat (tabel 5.2), suara (tabel 5.1), setiap jam game (+5), menyalakan sekering (+15), pemain tertangkap (+10), membawa barang Berpenghuni keluar dari ruangan asalnya (+2).

**Penurunan:** −1 setiap 8 detik saat tidak ada suara di atas radius 8. Amarah **tidak pernah turun di bawah lantai** = jumlah Amarah dari semua barang yang sudah diangkat. Menjarah menaikkan bahaya secara permanen; diam hanya meredam bahaya dari suara.

| Amarah | Fase | Perilaku Penunggu | Tanda untuk pemain |
|---|---|---|---|
| 0–24 | **Tenang** | Patroli pelan, jarang terlihat | Jangkrik, detik jam dinding |
| 25–49 | **Gelisah** | Mendatangi sumber suara; gangguan kecil mulai | Pintu terbanting, lampu kedip, jam berhenti sesaat |
| 50–74 | **Murka** | Aktif mencari, kecepatan +20%, kemampuan khusus aktif | Jangkrik berhenti, napas berat di dinding, foto keluarga berbalik |
| 75–99 | **Perburuan berkala** | Tiap 60–90 detik ada **Perburuan** 20 detik: Penunggu tahu posisi suara terakhir tiap pemain | 3 detik sebelumnya: semua lampu padam lalu berdenyut merah, gong rendah |
| 100 | **Rumah Menutup** | Semua pintu keluar terkunci kecuali satu (acak). 60 detik untuk keluar; Penunggu terus berburu | Angin dingin dan suara azan subuh samar dari arah pintu yang terbuka |

**Waktu:** jam game 23:00–03:00, 1 jam = 150 detik nyata (10 menit total). Pukul 03:00 Amarah langsung menjadi 100. Setelah 60 detik Rumah Menutup, semua pemain yang masih di dalam tertangkap.

**Sekering:** setiap rumah punya kotak sekering. Menyalakannya membuat lampu menyala (lebih mudah melihat dan melemahkan Si Hitam), tetapi menambah Amarah +15 dan mengaktifkan barang elektronik berhantu (TV, radio). Keputusan ini sengaja tidak punya jawaban benar yang tetap.

### 5.4 Tertangkap, tersandera, dan arwah

1. **Peringatan:** setiap serangan diawali tanda minimal 1,5 detik (lihat 8.2).
2. **Tertangkap:** pemain diseret ke **Kamar Penunggu** (ruangan terkunci tertentu di peta). Barang yang dibawa jatuh di titik tangkap. Amarah +10.
3. **Tersandera (45 detik):** teman bisa membuka Kamar Penunggu dengan menahan interaksi 3 detik. Pemain yang dibebaskan berstatus **Lemah** selama 20 detik (tidak bisa lari, napas terdengar).
4. **Hilang:** jika tidak diselamatkan, pemain menjadi **Arwah** sampai malam selesai. Arwah melayang pelan, tidak bisa mengangkat barang, dan bisa **Mengetuk** sekali tiap 20 detik untuk menunjukkan barang atau bahaya. Ketukan juga terdengar oleh Penunggu (50% peluang mengalihkan), jadi tetap berguna dan tetap berisiko.
5. **Biaya:** setiap pemain yang Hilang saat malam selesai mengurangi Kas Rp 40 ribu (biaya pemulihan).
6. **Seluruh kru Hilang:** malam selesai, dan isi bak pick-up hanya dihargai 50% (Juragan mengirim sopir pengganti).

**Solo:** tidak ada penyelamatan. Tertangkap langsung mengakhiri malam dengan aturan "seluruh kru Hilang", kecuali pemain membawa **Jimat Cadangan** (lolos sekali). Target setoran solo disesuaikan (7.3).

### 5.5 Pick-up dan pulang

- Pick-up diparkir di depan rumah. **Barang hanya terhitung setelah masuk bak.** Nilai bak terlihat di papan kapur di samping mobil.
- **Pulang:** semua pemain yang masih hidup masuk kabin, lalu satu pemain menahan `E` 3 detik di kunci kontak. Pemain yang ditinggal (tersandera) menjadi Hilang.
- Pulang lebih awal diperbolehkan kapan saja. Kru tidak perlu mengosongkan rumah; mereka hanya perlu cukup untuk target.

### 5.6 Taksir dan jual

Setelah pulang, kru berada di **Gudang Lelang**. Setiap barang dibuka satu per satu di meja taksir (animasi singkat, bisa dilewati).

| Hasil | Peluang | Efek |
|---|---|---|
| **Bersih** | 70% | Nilai normal (dikurangi retak) |
| **Palsu** | 10% | Nilai 20%. Bisa dicek di dalam rumah dengan Kaca Pembesar |
| **Berpenghuni** | 20% (Antik ke atas; Pusaka selalu) | Nilai ×2, lalu pilih: **Jual** (malam berikutnya dimulai dengan Amarah +15 dan satu gangguan tambahan, "Ikutan"), **Ruwat** (bayar 30% nilainya, dijual normal), atau **Simpan** di loker kru (tidak menghasilkan uang; dibutuhkan untuk Ending B) |

Hasil jual masuk **Kas Kru**, satu dompet bersama untuk belanja alat dan setoran. Ini membuat setiap pembelian menjadi keputusan bersama.

### 5.7 Alat

Dibeli di Gudang sebelum malam dimulai. **Setiap pemain hanya bisa membawa 3 alat** (senter tidak dihitung), sehingga kru harus membagi peran.

| Alat | Harga | Fungsi | Kelemahan |
|---|---|---|---|
| Senter standar | gratis | Baterai 180 detik | Menyorot Wanita di Cermin membuatnya sadar |
| Baterai cadangan | 15 | +180 detik | Mengganti butuh 2 detik |
| Senter Kuat | 60 | Membekukan Si Hitam, menyilaukan Penunggu lain 2 detik | Baterai 120 detik |
| Garam Kasar | 25 | Ditabur di ambang pintu: menahan Penunggu 15 detik (sekali pakai) | Juragan Tanah hanya tertahan 5 detik |
| Lonceng Kuningan | 40 | Penunggu dalam 12 stud mundur 3 detik | Radius suara 30 |
| Kamera Polaroid | 70 | Blitz menampakkan Penunggu tak terlihat dan membuat Wanita di Cermin kembali ke cermin; 4 film | Butuh 1 detik membidik |
| HT | 30 | Bicara dan ping lintas lantai | Gangguan "Suara Palsu" bisa meniru ping HT |
| Troli Lipat | 80 | Membawa 1 barang Langka sendirian | Radius suara 14 di ubin |
| Kaca Pembesar | 35 | Cek Palsu atau Berpenghuni di tempat (4 detik) | Pemain diam selama mengecek |
| Kain Kafan Bekas | 45 | Bungkus barang Berpenghuni: Amarah saat diangkat ÷2 | Sekali pakai |
| Jimat Cadangan | 90 | Lolos sekali dari tangkapan | Maksimal 1 per pemain per malam |

---

## 6. Penunggu

Setiap rumah memilih **1 Penunggu Utama secara acak dari daftar rumah itu** (lihat 7.1), ditambah gangguan kecil sesuai fase Amarah. Briefing hanya memberi **riwayat pemilik rumah** sebagai petunjuk, sehingga kru harus mengenali Penunggu dari tanda-tandanya dalam 2–3 menit pertama.

Setiap Penunggu dirancang dengan rumus yang sama: **1 tanda suara + 1 tanda visual + 1 tanda lingkungan → 1 aturan → 1–2 cara lawan.**

### 6.1 Penunggu utama

| Penunggu | Petunjuk briefing | Tanda | Aturan | Cara lawan |
|---|---|---|---|---|
| **Bu Kos** | "Pemilik kos, hilang 2017 saat menagih" | Ketukan 3× dan *"Bayar kos!"*; gemerincing kunci; bau minyak kayu putih (uap hijau samar) | Memeriksa kamar yang **pintunya terbuka**. Melihat pemain berlari = langsung mengejar | Tutup pintu di belakangmu; jalan, jangan lari. **Penunggu tutorial** |
| **Pak Darsa, Penjahit** | "Penjahit, buta sejak muda, hilang 2019" | Ritme mesin jahit dari jauh. **Saat ritme berhenti, ia sedang berjalan.** Benang merah melintang di lorong | **Buta.** Hanya berburu dengan suara, tetapi pendengarannya 2× lebih tajam | Jongkok, lempar barang sebagai umpan, tahan napas. Senter tidak berpengaruh |
| **Anak di Plafon** | "Anak bungsu yang tidak pernah ditemukan" | Garukan dan tawa kecil di atas kepala; debu jatuh dari plafon; tingkap plafon terbuka | Saat Murka, menyerang pemain yang **sendirian** (tidak ada teman dalam 10 stud) dan diam lebih dari 6 detik | Bergerak berpasangan; Lonceng; tarik tali untuk menutup tingkap plafon (solo) |
| **Nyonya di Cermin** | "Istri pemilik, tidak pernah keluar rumah" | Cermin berembun; bisikan namamu; pantulan bergerak terlambat | Muncul di permukaan memantul (cermin, TV mati, kaca jendela). **Menatap pantulannya > 2 detik** membuatnya keluar dan berburu | Jangan menatap; tutupi cermin dengan kain (3 detik); blitz Polaroid mengembalikannya ke cermin |
| **Si Hitam** | "Rumah ini sering mati lampu sejak 1998" | Senter berkedip saat ia dekat; dingin (napas pemain berembun); bayangan tanpa sumber | **Hanya bergerak saat tidak terkena cahaya.** Disorot cahaya = membeku | Senter (baterai jadi sumber daya), nyalakan sekering, berdiri di area lampu. Paling berbahaya saat baterai habis |
| **Juragan Tanah** | Selalu ada di rumah yang memiliki **Pusaka berat** | Tidur di kursi goyang di samping Pusaka; dengkur berat | **Tidur sampai Pusaka diangkat**, lalu mengejar pembawa Pusaka tanpa henti. Lambat, tetapi mendobrak pintu dan tidak terkecoh umpan | Oper Pusaka antarpemain (ia selalu berganti target ke pembawa baru); garam (5 detik); rencanakan rute sebelum mengangkat |

### 6.2 Gangguan kecil (semua rumah)

| Gangguan | Muncul di | Efek | Respons |
|---|---|---|---|
| **Si Usil** | Gelisah ke atas | Makhluk kecil mencuri 1 barang dari tas pemain yang diam > 10 detik, lalu kabur sambil terkikik | Kejar dan tangkap (ia menjatuhkan barang saat disenter) |
| **Pintu Hidup** | Gelisah ke atas | Pintu terbanting sendiri, radius suara 16 di lokasi pintu | Bisa dimanfaatkan: Penunggu bergerak ke arah pintu itu |
| **Suara Palsu** | Murka ke atas | Meniru suara atau ping HT teman: *"Sini, ada lemari bagus!"* | Kata sandi kru, atau cek posisi teman di peta pick-up. Ping asli berwarna; ping palsu selalu putih |

### 6.3 Kombinasi Penunggu

Mulai Kontrak 3, rumah besar memakai **2 Penunggu Utama** sekaligus. Kombinasi dipilih agar aturannya saling menekan:

- **Penjahit + Si Hitam:** butuh cahaya agar Si Hitam diam, tetapi harus diam agar Penjahit tidak datang.
- **Anak di Plafon + Nyonya di Cermin:** harus berpasangan, tetapi pasangan yang menatap cermin membahayakan berdua.
- **Juragan Tanah + Si Hitam:** pelarian Pusaka melewati lorong gelap.

---

## 7. Rumah, kampanye, dan ekonomi

### 7.1 Rumah

Tata letak tiap rumah tetap (agar bisa dipelajari), tetapi **barang, tempat sembunyi aktif, pintu terkunci, posisi Pusaka, dan Penunggu diacak dengan seed per malam**.

| # | Rumah | Ukuran | Daftar Penunggu | Total nilai barang | Ciri |
|---|---|---|---|---|---|
| 1 | **Rumah Petak Gang Mawar** | Kecil, 1 lantai, 7 ruang | Bu Kos | ±450 | Tutorial, lorong lurus, banyak pintu |
| 2 | **Rumah Jahit Pak Darsa** | Sedang, 2 lantai | Penjahit, Nyonya di Cermin | ±800 | Toko jahit di depan, tangga kayu berderit (radius suara ×1,5) |
| 3 | **Ruko Toko Emas Cahaya** | Sempit, 3 lantai, tangga putar | Si Hitam, Anak di Plafon, Penjahit | ±1.100 | Sekering di lantai 3; plafon rendah |
| 4 | **Loji Kebon Jati** | Besar, 2 lantai + ruang bawah | Juragan Tanah (tetap) + Nyonya di Cermin atau Si Hitam | ±1.600 | Rumah kolonial, banyak cermin, Pusaka keris di ruang bawah |
| 5 | **Rusun Blok C** | 4 lantai, 6 unit (3 terkunci acak) | 2 dari semua Penunggu | ±2.000 | Vertikal; pick-up di bawah, jadi trip terasa jauh |
| F | **Gudang Lelang Sentosa** | Khusus | Semua + Juragan Sentosa | — | Malam Pelunasan |

### 7.2 Kampanye

Setiap malam kru memilih **1 dari 2 rumah yang ditawarkan**: rumah yang lebih kecil dan aman, atau rumah yang lebih kaya dan berbahaya.

| Kontrak | Target setoran (Rp ribu, 3 pemain) | Rumah ditawarkan | Modifier |
|---|---|---|---|
| 1 · Minggu Pertama | 450 | Petak, Jahit | Tidak ada |
| 2 · Musim Hujan | 900 | Jahit, Ruko | Hujan Deras di 1 malam |
| 3 · Bulan Mati | 1.500 | Ruko, Loji | 1 modifier acak tiap malam |
| 4 · Jatuh Tempo | 2.200 | Loji, Rusun | 2 modifier acak tiap malam |
| Pelunasan | 1 malam di Gudang Lelang | Gudang | Lihat Bagian 9 |

Hari Setor dilakukan di akhir malam ketiga. Target dipotong dari Kas, sisanya dibawa ke kontrak berikutnya.

### 7.3 Skala jumlah pemain

| Pemain | Target setoran | Barang Langka | Catatan |
|---|---|---|---|
| 1 | ×0,55 | Diganti Antik (kecuali Pusaka) | Jimat Cadangan −30% harga, Anak di Plafon memakai aturan tingkap |
| 2 | ×0,80 | Normal | — |
| 3 | ×1,00 | Normal | Baseline penyeimbangan |
| 4 | ×1,20 | +2 barang Langka | Amarah dari suara ×1,1 (kru besar lebih berisik) |

### 7.4 Ekonomi: sasaran penyeimbangan

Rumus kasar: **hasil wajar per malam ≈ 45–55% dari total nilai rumah** untuk kru 3 orang yang bermain cukup hati-hati.

| Kontrak | Hasil wajar 3 malam | Target | Ruang untuk alat dan kesalahan |
|---|---|---|---|
| 1 | ±650 | 450 | Lega: belajar dan mencoba alat |
| 2 | ±1.150 | 900 | Cukup: 1 malam buruk masih aman |
| 3 | ±1.750 | 1.500 | Ketat: perlu 1 Pusaka atau rumah besar |
| 4 | ±2.500 | 2.200 | Sangat ketat: Pusaka hampir wajib, belanja alat harus tepat |

Tujuannya: Kontrak 1–2 bisa lolos tanpa Pusaka, sedangkan Kontrak 3–4 **membuat pemain memilih mengambil risiko**. Di situlah klimaks permainan.

### 7.5 Modifier "Malam Terkutuk"

| Modifier | Efek |
|---|---|
| Hujan Deras | Suara −30%, pandangan jendela kabur, petir menerangi sesaat |
| Listrik Padam | Sekering rusak; Si Hitam lebih sering muncul |
| Tamu Kedua | Tambah 1 Penunggu Utama acak |
| Rumah Lapar | Amarah ×1,3, nilai barang ×1,3 |
| Kabut | Senter hanya 60% jarak |
| Malam Jumat Kliwon | Pusaka ×2 nilai, Perburuan 2× lebih sering |
| Kunci Hilang | 2 pintu tambahan terkunci; kunci tersebar di rumah |

---

## 8. Tantangan dan keadilan

### 8.1 Kurva ketegangan dalam satu malam

```
Amarah
100 |                                         ████ Rumah Menutup / kabur
 75 |                               ▄▄▄▄██████
 50 |                     ▄▄▄▄▄▄████          ← ambil Pusaka (opsional)
 25 |          ▄▄▄▄▄▄█████
  0 |▄▄▄▄▄▄████
    +----------------------------------------------► waktu
     0–2 mnt     2–5 mnt        5–8 mnt       8–10 mnt
     orientasi   jarah ringan   kenali &      klimaks:
     & kenali    + trip         jarah besar   Pusaka atau pulang
```

### 8.2 Aturan keadilan

1. **Tidak ada kematian tanpa tanda.** Setiap serangan didahului isyarat audio unik ≥ 1,5 detik dan isyarat visual (subtitle audio wajib tersedia).
2. **Setiap Penunggu punya minimal satu cara lawan tanpa alat berbayar.**
3. **Pusaka tidak pernah wajib di Kontrak 1–2.**
4. **Tanda tidak bergantung pada warna saja** (aman untuk buta warna).
5. **Layar kematian menjelaskan penyebab** dalam satu kalimat: *"Pak Darsa mendengar pintu yang dibuka cepat."* Kalimat ini juga mengisi Buku Penunggu.
6. **Jumpscare hanya terjadi saat pemain benar-benar tertangkap**, tidak sebagai kejutan acak.

### 8.3 Tingkat Mandor (kesulitan untuk replay)

Setelah menyelesaikan kampanye pertama, kru membuka **Tingkat Mandor 1–10**. Setiap tingkat menambahkan satu aturan permanen, mirip sistem *Heat* pada *Hades*:

| Tingkat | Aturan tambahan |
|---|---|
| 1 | Target +10% |
| 2 | Lingkar suara tidak terlihat |
| 3 | Penunggu belajar tempat sembunyi setelah 2 kali, bukan 3 |
| 4 | Barang rapuh pecah pada benturan ketiga |
| 5 | Tersandera 30 detik, bukan 45 |
| 6 | Selalu ada 1 modifier |
| 7 | Rumah Menutup hanya 40 detik |
| 8 | Taksir Palsu 20% |
| 9 | Briefing tidak memberi petunjuk riwayat rumah |
| 10 | Satu nyawa: Hilang = keluar dari kontrak |

### 8.4 Penguasaan pemain (mastery)

| Pemula | Mahir |
|---|---|
| Lari setiap mendengar suara | Jongkok, membaca ritme mesin jahit, memakai umpan |
| Mengambil barang terdekat | Merencanakan rute: barang Langka dekat pintu dulu, Pusaka paling akhir |
| Menyalakan sekering di awal | Menyalakan sekering hanya saat Si Hitam terkonfirmasi |
| Membawa semua alat sendiri | Membagi peran: pengangkut, penjaga cahaya, pengintai dengan HT |
| Menjual semua Berpenghuni | Memilih Jual, Ruwat, atau Simpan sesuai target dan jalur ending |

---

## 9. Ending

| Ending | Syarat | Isi |
|---|---|---|
| **A · Mandor Baru** | Lunasi target Pelunasan (1.000) dan keluar dari Gudang | Juragan Sentosa menyerahkan kunci gudang kepada pemain. Kalender di dinding menunjukkan nama-nama peminjam berikutnya. Ending gelap |
| **B · Lelang Terakhir** *(true ending)* | Menyimpan ≥ 5 barang Berpenghuni sepanjang kampanye, lalu membawanya ke Tungku di ruang bawah Gudang pada Malam Pelunasan | Barang dibakar, para pemilik rumah yang hilang terlihat pulang satu per satu, Juragan Sentosa menjadi barang lelang terakhir |
| **C · Barang No. 47** | Gagal di Hari Setor mana pun, atau seluruh kru Hilang di Gudang | Katalog lelang berikutnya menampilkan avatar pemain sebagai "patung antik". Run berakhir; Reputasi tetap disimpan |

Ending B sengaja **bertentangan dengan ekonomi**: barang yang disimpan tidak menghasilkan uang, sehingga kru harus bermain lebih berani untuk tetap lolos target.

**Malam Pelunasan (Gudang Lelang):** rak-rak barang dari semua rumah sebelumnya, dengan semua Penunggu yang pernah ditemui kru (maksimal 3 aktif sekaligus) dan Juragan Sentosa yang bergerak hanya saat lampu gudang dimatikan bergiliran. Kru membawa barang ke Tungku (Ending B) atau mengumpulkan uang tunai dari brankas (Ending A).

## 10. Progres meta

Progres meta memberi **variasi dan pengetahuan, bukan kekuatan mentah**, agar tantangan tetap terjaga.

- **Reputasi** (XP): nilai bak ÷ 10, +50 tiap Penunggu yang dikenali dengan benar, +100 tiap kontrak lunas.
- **Level Reputasi** membuka: alat baru di toko (Polaroid, Troli, Kain Kafan), seragam dan cat pick-up, Tingkat Mandor, dan Mode Tanpa Akhir.
- **Buku Penunggu:** halaman tiap Penunggu terisi bertahap (tanda → aturan → cara lawan → kisah pemilik) dari pengamatan dan dari penyebab kematian. Mengisi penuh satu halaman membuka badge dan potongan cerita.
- **Mode Tanpa Akhir:** kontrak terus berlanjut dengan target +25% per kontrak dan papan peringkat kru mingguan.

## 11. UI, kontrol, dan audio

### 11.1 HUD

HUD dibuat minimal agar ketegangan datang dari dunia game:

- **Jam tangan:** waktu hanya terlihat saat pemain melirik pergelangan (`T`), atau sebagai ikon kecil pada mode mudah.
- **Indikator Amarah:** ikon rumah kecil dengan 5 tingkat retakan (tanpa angka). Tanda diegetik di dunia game tetap menjadi sumber utama.
- **Tas:** 4 slot di kiri bawah; barang di tangan terlihat di layar.
- **Lingkar suara:** riak tipis di tepi layar.
- **Ping:** `G` menandai barang atau bahaya dengan warna pemain.

### 11.2 Kontrol

| Aksi | PC | Mobile | Gamepad |
|---|---|---|---|
| Gerak / lihat | WASD / mouse | Joystick kiri / geser layar | Stik kiri / kanan |
| Lari | `Shift` | Tombol lari | L3 |
| Jongkok | `C` / `Ctrl` | Tombol jongkok | B |
| Interaksi / angkat | `E` (tahan untuk pelan) | Tombol tangan | X |
| Lempar / jatuhkan | Klik kiri / `Q` | Tombol lempar | R2 / Y |
| Senter | `F` | Tombol senter | L1 |
| Alat 1–3 | `1` `2` `3` | Roda alat | D-pad |
| Tahan napas | `Spasi` (tahan) | Tombol napas (muncul saat bersembunyi) | A |
| Ping | `G` | Tombol ping | R1 |
| Jam tangan | `T` | Ketuk jam di pojok | View |

### 11.3 Audio sebagai mekanik

| Isyarat | Arti |
|---|---|
| Jangkrik berhenti | Masuk fase Murka |
| Gong rendah dan lampu berdenyut | Perburuan 3 detik lagi |
| Ritme mesin jahit berhenti | Pak Darsa sedang berjalan |
| Ketukan 3× | Bu Kos di lorong ini |
| Garukan di atas kepala | Anak di Plafon mengincar pemain |
| Napas pemain berembun | Si Hitam dekat |
| Azan subuh samar | Arah pintu keluar saat Rumah Menutup |
| Klakson pendek 2× | Teman memanggil ke pick-up |

Semua isyarat penting memakai audio spasial dan **subtitle arah** (misalnya *"[ketukan, kiri]"*).

## 12. Onboarding: Malam Nol (±6 menit)

Pemain pertama kali masuk ke Rumah Petak bersama **Mandor Udin** yang memberi instruksi lewat HT. Setiap langkah mengajarkan satu hal dalam praktik, tanpa layar teks panjang:

1. Ambil jam weker dan masukkan ke bak → **barang aman hanya di bak**.
2. Angkat piring keramik, jatuhkan dengan sengaja → **barang rapuh dan suara**.
3. Dengar ketukan 3×, tutup pintu, lihat Bu Kos lewat → **Penunggu punya aturan**.
4. Bersembunyi di lemari dan tahan napas → **sembunyi**.
5. Lihat kotak perhiasan bercahaya lilin; Mandor berkata *"Itu jangan dulu."* → **Pusaka dan godaannya**.
6. Pulang, taksir, dan lihat satu barang Berpenghuni → **pilihan Jual / Ruwat / Simpan**.

Kontrak 1 langsung dimulai setelahnya.

---

## 13. Arsitektur teknis Roblox

| Sistem | Lokasi | Tanggung jawab |
|---|---|---|
| `HouseDirector` | ServerScriptService | Seed malam, Amarah, fase, jam game, Perburuan, Rumah Menutup |
| `NoiseService` | Server | Menerima event suara dari aksi yang divalidasi server, menghitung redaman dinding (raycast ke dinding/pintu), meneruskannya ke Penunggu |
| `PenungguAI` | Server, satu modul per Penunggu | State machine `Patrol → Investigate → Hunt → Capture → Return`; `PathfindingService` dengan modifier pintu; persepsi dari suara dan raycast pandangan; memori tempat sembunyi |
| `LootService` | Server | Spawn barang dari tabel per rumah, nilai, retak berdasarkan kecepatan benturan, Taksir |
| `CarryService` | Server + client | Angkat satu dan dua orang (`AlignPosition`/`AlignOrientation`), oper Pusaka, kepemilikan jaringan |
| `CrewRun` | Server | Kas, kontrak, Hari Setor, ending, skala jumlah pemain |
| `ProfileData` | Server | Reputasi, Buku Penunggu, badge, Tingkat Mandor dengan DataStore (sesi terkunci, misalnya ProfileStore) |
| `Lobby` | Place terpisah | Party 1–4 pemain → `TeleportService:ReserveServer` ke place rumah |
| Client | StarterPlayerScripts | Senter, lingkar suara, subtitle, HUD, kontrol mobile (`ContextActionService`) |

**Prinsip:** server memegang semua yang memengaruhi menang atau kalah (Amarah, nilai barang, tangkapan). Client hanya mengirim niat aksi; server memeriksa jarak dan cooldown. Penunggu memakai `SetNetworkOwner(nil)`.

**Opsional (perlu diverifikasi pada API saat implementasi):** fitur "Penunggu mendengar suara mikrofon" bagi pemain yang memakai voice chat, menggunakan API audio baru Roblox (`AudioDeviceInput` + `AudioAnalyzer`). Fitur ini harus bisa dimatikan dan tidak boleh menjadi syarat untuk menang.

## 14. Lingkup MVP dan milestone

| Milestone | Isi | Kriteria selesai |
|---|---|---|
| **M1 · Vertical slice** | Rumah Petak, Bu Kos, 12 jenis barang, pick-up, Amarah 5 fase, Taksir, 1 kontrak | Kru 2 orang menyelesaikan kontrak dan melaporkan *"mau main lagi"* di playtest |
| **M2 · Loop lengkap** | Rumah Jahit, Penjahit, Nyonya di Cermin, toko alat (6 alat), tersandera dan arwah, lobi party | Kontrak 1–2 seimbang terhadap target 7.4 |
| **M3 · Kedalaman** | Ruko dan Loji, Si Hitam, Anak di Plafon, Juragan Tanah, modifier, Buku Penunggu | Kontrak 3–4 dapat diselesaikan oleh kru berpengalaman sekitar 40–50% |
| **M4 · Kampanye** | Gudang Lelang, 3 ending, Reputasi, badge, Tingkat Mandor 1–5 | Seluruh kampanye bisa diselesaikan dari awal sampai akhir |
| **M5 · Live** | Rusun, Mode Tanpa Akhir, Tingkat Mandor 6–10, papan peringkat, lokalisasi Inggris | Stabil di server publik dengan 4 pemain dan perangkat mobile |

## 15. Metrik playtest dan risiko

### 15.1 Metrik yang diukur

| Metrik | Sasaran | Jika meleset |
|---|---|---|
| Kru yang lolos Kontrak 1 pada percobaan pertama | 75–85% | Turunkan target atau Amarah dari suara |
| Kru yang lolos Kontrak 4 pada kampanye pertama | 25–40% | Atur hasil wajar di 7.4 |
| Malam yang **mencoba** Pusaka (Kontrak 3–4) | ≥ 50% | Naikkan nilai Pusaka atau beri petunjuk rute |
| Rata-rata trip ke pick-up per malam | 3–5 | Terlalu sedikit = rumah terlalu berbahaya; terlalu banyak = terlalu aman |
| Kematian yang pemain anggap "tidak adil" (survei singkat) | < 10% | Perpanjang tanda serangan, perjelas audio |
| Penyebab kematian per Penunggu | Tidak ada yang > 40% dari total | Penunggu tersebut terlalu sulit dibaca |
| Sesi rata-rata | ≥ 30 menit | Perpendek briefing atau Taksir |

### 15.2 Risiko

| Risiko | Mitigasi |
|---|---|
| Fisika angkat berdua tidak stabil di mobile atau ping tinggi | Mode angkat berdua berbasis "slot" (barang menempel di antara dua pemain) sebagai cadangan |
| Pemain solo merasa terlalu berat | Skala 7.3, Jimat lebih murah, aturan tingkap Anak di Plafon |
| Pemain mengulang rumah kecil terus (farming) | Rumah kecil berhenti ditawarkan di Kontrak 3–4; target naik |
| Penunggu terasa sama | Rumus tanda→aturan→lawan wajib unik, dan aturan satu Penunggu tidak boleh menjadi solusi universal |
| Rating konten | Isi kuesioner Maturity & Compliance dengan jujur; tanpa darah dan gore |
