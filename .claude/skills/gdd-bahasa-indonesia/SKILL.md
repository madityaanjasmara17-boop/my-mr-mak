---
name: gdd-bahasa-indonesia
description: Menulis setiap GDD (game design document) di workspace ini dalam bahasa Indonesia yang natural dan bisa dibangun, bukan terjemahan kaku. Wajib dipakai setiap kali pengguna meminta GDD, "game design document", "rancangan game", "deskripsi game", "dokumen desain game", "GDD bahasa Indonesia", "GDD in Indonesian", atau meminta GDD lama diterjemahkan ke bahasa Indonesia, walaupun bahasa tidak disebut sama sekali. Skill ini mengatur bahasa, urutan bagian, istilah, dan gerbang mutu GDD; isi game tetap mengikuti roblox-gdd-ship (tanpa lobi atau menu, tutorial wajib, panel admin hanya di Studio, store, halaman rilis) dan creative-edge (satu pembeda, tabel kept/changed, clone distance). Jangan pakai skill ini untuk dokumen selain GDD, untuk menerjemahkan GDD lama tanpa diminta, atau saat pengguna jelas meminta bahasa lain.
card-type: game
---

# GDD dalam bahasa Indonesia

GDD dibaca oleh satu orang yang akan membangun game-nya, lalu oleh agent yang
mengerjakannya. Bahasa Indonesianya harus tepat dan bisa dibangun; bukan bahasa
pidato, bukan terjemahan. Kalau satu kalimat tidak mengubah apa yang dibangun,
kalimat itu tidak perlu ada.

## 0. Aturan dasar

- **Setiap GDD ditulis dalam bahasa Indonesia**, termasuk saat permintaan hanya
  "buat GDD" atau "game design document" tanpa menyebut bahasa. Ini instruksi
  tetap pemilik (17 November 2026), jadi pengecualian bahasa di
  [workspace-authoring](../workspace-authoring/SKILL.md) berlaku untuk GDD.
- Skill ini hanya mengatur **bahasa dan bentuk tulisan**. Isi tetap milik skill
  lain, dan skill lain menang kalau berbeda:
  - [roblox-gdd-ship](../roblox-gdd-ship/SKILL.md): game Roblox — pemain
    langsung bermain, tanpa lobi atau menu, tutorial wajib, panel admin hanya di
    Studio, store, halaman rilis.
  - [creative-edge](../creative-edge/SKILL.md): tepat satu pembeda, tabel
    kept/changed, clone distance, daftar default yang dilarang.
  - [mandatory workflow](../../../processes/mandatory-workflow.md): tetap lima
    dokumen, tutorial untuk pemain baru, plan dan log.
- Kalau pengguna dengan jelas meminta bahasa lain ("GDD bahasa Inggris", "write
  the GDD in English"), ikuti pengguna. Skill ini tidak memaksa.
- **Jangan menerjemahkan GDD lama tanpa diminta.** GDD baru langsung ditulis
  dalam bahasa Indonesia; jangan menulis bahasa Inggris dulu lalu
  menerjemahkannya per kalimat.
- Nama orang, tempat, warung, skill, item, judul, dan teks yang muncul di layar
  **tidak diterjemahkan**. Yang diterjemahkan hanya kalimat dokumennya.
- Dokumen lain dalam kartu memakai nama dan istilah yang sama. Kalau GDD ditulis
  dalam bahasa Indonesia, visuals, peta, plan, dan log ditulis dalam bahasa
  Indonesia juga, kecuali pengguna memilih lain; nama diri tetap satu bentuk di
  kelima dokumen.

## 1. Bentuk dokumen

- **GDD adalah dokumen keputusan.** Setiap bagian menjawab pertanyaan yang
  ditanyakan pembangun. Kalau sebuah paragraf tidak mengubah apa yang dibangun,
  hapus.
- **Panjang.** Game Roblox biasanya 8–20 halaman cetak; prototipe kecil 2–6.
  Bukan novel, bukan satu halaman.
- **Subjek.** "Pemain" di badan dokumen, kalimat aktif, waktu sekarang. Kutipan
  teks layar memakai "kamu" kalau game menyapa pemain dengan "kamu". Jangan
  mencampur "anda", "kamu", dan "pemain" untuk orang yang sama.
- **Satu istilah untuk satu konsep**, dari awal sampai akhir. Istilah asing yang
  dipakai pemain dipertahankan; daftarnya di
  [references/istilah.md](references/istilah.md).
- **Angka selalu punya satuan dan bisa diuji.** "Cepat" bukan angka.

## 2. Urutan bagian

Tulis dengan urutan ini. Template siap pakai ada di
[templates/gdd-id.html](templates/gdd-id.html).

| # | Bagian | Menjawab |
| --- | --- | --- |
| 1 | Identitas game | Judul, genre, platform, mode, durasi satu sesi, target pemain, rating usia, gaya visual (Roblox: R6 atau R15, tempat dari Parts/Terrain Roblox), bahasa game |
| 2 | Pitch | Pemain jadi siapa, melakukan apa, kenapa pemain mau memainkannya lagi — maksimal 3 paragraf |
| 3 | Pembeda | Satu pembeda terhadap game referensi; apa yang dipertahankan, apa yang diubah; clone distance; 10 detik pertama; default yang dilarang; ide yang belum dipakai |
| 4 | Pemain dan pengalaman | Siapa, di perangkat apa, sesi berapa lama, apa yang harus mereka rasakan, dan aturan yang membuktikannya; Roblox: bukti satu pemain cukup |
| 5 | Sepuluh detik pertama | Detik 0–10 dari join sampai aksi pertama; tidak ada klik untuk mulai (Roblox) |
| 6 | Alur permainan | Satu diagram atau tabel fase: durasi, aksi pemain, apa yang mengakhiri fase |
| 7 | Mekanik inti | Tiap mekanik: input → aturan → hasil → gagal, dengan angka |
| 8 | Tutorial pemain baru | Langkah, yang dilakukan pemain, syarat lulus, keyboard, sentuh; hanya pemain baru; tidak menjual |
| 9 | Progresi | Apa yang naik, kapan, seberapa cepat, apa yang terbuka di akhir |
| 10 | Ekonomi | Sumber uang, pengeluaran, harga, pendapatan per sesi, dan hitungannya |
| 11 | Kontrol | Setiap tombol untuk setiap perangkat yang didukung |
| 12 | UI dan HUD | Apa yang terlihat, kapan, di mana; layar apa saja; apa yang tidak pernah menutup permainan |
| 13 | Arah audio | Musik, SFX, ambience, suara karakter; kapan berubah dan apa pemicunya |
| 14 | Monetisasi | Game pass dan developer product: nama, isi, harga Robux, ikon; apa yang tidak dijual |
| 15 | Catatan teknis | Batas engine, data yang disimpan, server, performa, alat |
| 16 | Halaman rilis | Nama, deskripsi, genre, perangkat, maksimal pemain, prompt ikon dan thumbnail (Roblox) |
| 17 | Tidak ada di game ini kecuali kamu minta | Fitur yang sengaja ditolak, supaya tidak masuk ke plan |

Bagian 5, 8, 14, 16, dan perintah admin wajib untuk game Roblox. Untuk game di
luar Roblox, bagian 5 dan 16 menyesuaikan platform; bagian lain tetap.

## 3. Cara menulis

### 3.1 Tulis keputusan, bukan niat

Buruk:

> Pemain akan diberikan kemampuan dash yang membuat pergerakan terasa lebih
> dinamis dan seru.

Baik:

> Tekan Shift untuk dash 12 stud ke arah hadap. Dash berlangsung 0,25 detik,
> jeda 3 detik, dan tidak bisa dipakai sambil mengangkat barang. Saat dash,
> pemain kebal serangan selama 0,15 detik.

"dinamis" tidak bisa dibangun; "12 stud, 0,25 detik, jeda 3 detik" bisa.

### 3.2 Satu paragraf, satu pikiran

Maksimal empat kalimat. Kalau ada dua "dan" yang bisa menjadi baris tabel,
jadikan tabel. Pembaca GDD mencari angka, bukan prosa.

### 3.3 Aktif, subjek di depan

| Hindari | Pakai |
| --- | --- |
| "Dilakukan pemeriksaan jarak oleh server setiap 0,2 detik." | "Server memeriksa jarak setiap 0,2 detik." |
| "Merupakan tempat pemain menyimpan item." | "Pemain menyimpan item di peti." |
| "Terdapat tiga jenis musuh." | "Ada tiga jenis musuh." |

### 3.4 "Pemain", bukan "player" atau "anda"

- Di badan dokumen: **pemain**. "Para pemain" tidak perlu; "pemain" sudah jamak.
- Di kutipan teks layar: **kamu**, kalau game menyapa pemain dengan "kamu".
  Kalau game memilih "Anda" yang formal, pakai "Anda" di kutipan itu saja.
- Di badan dokumen, jangan mencampur "anda" dan "kamu"; untuk kutipan teks layar,
  pilih satu gaya sapaan dan pakai konsisten.
- "Player" hanya boleh muncul di nama sistem atau kutipan bahasa Inggris.

### 3.5 Angka, bukan kata sifat

- "cepat" → "16 stud/detik"; "lama" → "3 detik"; "mahal" → "1.200 Robux";
  "banyak" → "8 musuh per gelombang".
- Format Indonesia: "2,5 detik", "1.200 koin", "10.000 stud". Rentang memakai
  tanda pisah: "10–30 detik".
- Satuan ada di kepala tabel: "Harga (Robux)", "Jeda (detik)", "Jarak (stud)".
- Jangan menulis "sekitar" kalau angka bisa ditentukan. Kalau memang acak, tulis
  rentang dan cara undiannya.

### 3.6 Pertahankan istilah yang dipakai pemain

Pemain Indonesia menyebut "level", "boss", "damage", "cooldown", "spawn".
Menerjemahkan semuanya membuat GDD terdengar seperti buku teks dan menyulitkan
pencocokan dengan kode dan UI.

- **Pertahankan:** GDD, gameplay, NPC, UI, HUD, HP, damage, cooldown, spawn,
  respawn, hitbox, boss, level, item, skill, bug, buff, nerf, meta, build,
  playtest, checkpoint, game pass, developer product, Robux, stud, server,
  matchmaking, raid, dungeon, FPS, PvP, PvE, DPS, AoE, RNG, obby, tycoon,
  simulator, rebirth.
- **Terjemahkan:** pemain, mekanik, fitur, sistem, progresi, ekonomi, mata uang,
  hadiah, hukuman, syarat menang, syarat kalah, kurva kesulitan, kontrol,
  pengaturan, toko, pembelian, harga, gratis, pembaruan, rilis, keseimbangan,
  desain, dokumen, pengalaman pemain, target pemain, papan peringkat, peta,
  misi.
- **Jangan terjemahkan:** nama orang, tempat, warung, skill, item, judul, dan
  teks yang muncul di layar.
- Ragu? Tanya: "Apakah pemain Indonesia akan menyebutnya dalam bahasa Inggris
  saat bermain?" Kalau ya, pertahankan. Kalau tidak, terjemahkan.
- Istilah asing yang pertama kali muncul boleh diberi penjelasan singkat dalam
  tanda kurung: "cooldown (jeda pakai)".
- Daftar lengkap dan contoh: [references/istilah.md](references/istilah.md).

### 3.7 Jangan menerjemahkan bentuk kalimat Inggris

Kalimat Inggris yang diterjemahkan kata per kata selalu terdengar kaku. Tulis
aturannya dulu, lalu tulis kalimatnya dari nol.

| Jangan | Pakai |
| --- | --- |
| "Ini memungkinkan pemain untuk..." | "Dengan ini pemain bisa..." atau langsung "Pemain bisa..." |
| "Pemain diharuskan untuk..." | "Pemain harus..." |
| "Sangat disarankan agar..." | "Sebaiknya..." — atau putuskan saja |
| "Dalam rangka untuk..." | "Untuk..." |
| "Memberikan rasa..." | Hapus; tunjukkan aturannya |
| "Pada saat yang sama..." | "Saat bersamaan..." |

Kata yang paling sering membuat kalimat terasa terjemahan: "merupakan",
"terdapat", "hal ini", "yang mana", "dimana", "dilakukan oleh", "secara
otomatis", dan "akan" untuk aturan yang berlaku sekarang.

### 3.8 Judul satu bahasa

Jangan: "Core Loop / Alur Permainan", "Players (Pemain)", "Mechanics dan
Sistem". Pilih satu bahasa; istilah asing boleh di badan, bukan di judul. Judul
mengikuti tabel di bagian 2.

### 3.9 Dokumen dan teks layar itu dua hal

GDD berbahasa Indonesia; teks yang muncul di game mengikuti bahasa game yang
diputuskan di Identitas.

- Game bahasa Indonesia: kutip string aslinya, misalnya
  `"Angkat peti — E / TAP"`.
- Game bahasa Inggris: kutip string Inggrisnya, jelaskan dalam bahasa Indonesia.
  `"Pack the truck"` → peti masuk ke truk.
- Jangan menulis "tombol untuk mengangkat peti" kalau string aslinya sudah ada.
  String itulah yang dibangun.

### 3.10 Buang kata yang tidak mengubah apa pun

Kata yang dilarang sebagai klaim: "seru", "menegangkan", "unik", "inovatif",
"epik", "imersif", "mendalam", "tak terlupakan", "pengalaman yang berbeda",
"sesuai kebutuhan", "secara umum", "diharapkan", "nantinya", "TBD", "TODO".

Kalau ingin mengatakan "menegangkan", tulis aturan yang membuatnya tegang:

> Di lorong tanpa lampu, langkah pemain terdengar sampai 30 stud. Penunggu
> berhenti di ambang pintu, menunggu 2 detik, lalu masuk.

### 3.11 Angka di tabel, alasan di dekatnya

Tabel tanpa alasan hanyalah data. Setiap tabel nilai penting diberi satu kalimat
"kenapa" atau catatan desain. Harga "Truk Kedua 1.200 Robux" perlu alasan kenapa
di angka itu, bukan di 800 atau 1.600.

## 4. Contoh bagian yang sudah jadi

### 4.1 Mekanik: dash

| Aksi | Input | Aturan | Hasil | Gagal |
| --- | --- | --- | --- | --- |
| Dash | Shift / tombol dash | 12 stud ke arah hadap, 0,25 detik, jeda 3 detik | Melewati satu serangan; kebal 0,15 detik | Menabrak dinding: berhenti, jeda tetap berjalan |

Dash tidak bisa dipakai sambil mengangkat barang; itu yang membuat barang besar
terasa berat.

### 4.2 Tutorial: tiga langkah pertama

| Langkah | Yang dilakukan pemain | Lulus kalau | Keyboard | Sentuh |
| --- | --- | --- | --- | --- |
| 1 | Angkat peti pertama | Peti menempel di atas kepala | Tahan E | Tahan tombol angkat |
| 2 | Pasang peti di hookup | Peti terbuka menjadi lapak | E | TAP |
| 3 | Layani Bu Tini | Uang pertama masuk | E saat pembeli di depan | TAP |

Pemain baru melihat langkah 1 saat join; pemain lama tidak melihat teks ini lagi.

### 4.3 Pembeda: satu kalimat

"Game ini seperti [game referensi], tapi [satu hal yang tidak bisa dilakukan game
itu]."

> Seperti tycoon biasa, tapi seluruh pasar muat di satu truk: setiap malam
> pemain memilih apa yang dibawa, membangunnya di kampung baru, dan hanya yang
> ikut serta yang berkembang.

### 4.4 Sebelum dan sesudah

Buruk:

> Game ini memberikan pengalaman horor yang menegangkan dan imersif dengan
> suasana yang mencekam.

Baik:

> Di lorong tanpa lampu, langkah pemain terdengar sampai 30 stud. Penunggu
> berhenti di ambang pintu, menunggu 2 detik, lalu masuk. Kalau pemain menahan
> napas, penunggu berbalik; kalau tidak, ia menyerang.

## 5. Gerbang mutu sebelum GDD dikirim

**Isi**

- [ ] Pitch maksimal 3 paragraf: siapa pemainnya, apa yang dilakukan, kenapa
      berbeda.
- [ ] Tepat satu pembeda; muncul di 10 detik pertama, nama, UI, tutorial, dan
      toko.
- [ ] Tabel kept/changed dan clone distance ada; minimal 4 dari 8 sumbu berbeda,
      minimal 2 aturan inti.
- [ ] Setiap mekanik utama punya input → aturan → hasil → gagal, dengan angka.
- [ ] Alur permainan punya durasi per fase dan syarat akhir fase.
- [ ] Tutorial: hanya pemain baru, di dalam game, langkah + syarat lulus,
      keyboard + sentuh, tidak ada jalan buntu, tidak menjual.
- [ ] Progresi dan ekonomi dihitung; pendapatan per sesi, biaya, dan harga tidak
      bertabrakan.
- [ ] Kontrol lengkap untuk setiap perangkat yang didukung.
- [ ] Audio punya arah dan pemicu, bukan daftar lagu.
- [ ] Monetisasi punya harga, isi, dan batas; tidak ada pay-to-win yang tidak
      dijelaskan.
- [ ] Bagian "Tidak ada di game ini" ada isinya.
- [ ] Roblox: tanpa lobi atau menu, satu pemain cukup, ada perintah admin, store,
      dan halaman rilis.

**Bahasa**

- [ ] Tidak ada judul dua bahasa.
- [ ] Satu istilah untuk satu konsep, konsisten dari awal sampai akhir.
- [ ] Tidak ada "akan", "diharapkan", "nantinya", "TBD", "dsb." di dalam
      spesifikasi.
- [ ] Tidak ada klaim "seru/unik/menegangkan" tanpa aturan yang mendukungnya.
- [ ] Nama orang, tempat, item, dan teks layar tidak diterjemahkan.
- [ ] Baca keras; kalimat yang membuat lidah tersandung ditulis ulang.

**Berkas**

- [ ] `gdd.html` memakai `lang="id"`, `report.css`, dan tidak menyisakan
      `MRMAK-TODO`.
- [ ] Nama, istilah, dan angka sama dengan visuals, peta, plan, dan log.
- [ ] Tabel lebar bisa digeser di layar sempit; tidak ada teks yang terpotong.

## 6. Membuat GDD di kartu

1. Buat kartu dan lima dokumennya:

   ```bash
   node scripts/new-project-card.mjs --title "<Judul>" --group "<Grup>"
   ```

2. Salin kerangka [templates/gdd-id.html](templates/gdd-id.html) ke
   `workspace/<kartu>/gdd.html`, lalu ganti judul dan eyebrow.
3. Isi dari atas ke bawah. Hapus komentar penuntun; jangan sisakan placeholder.
4. Jalankan pemeriksa mekanis:

   ```bash
   node .agents/skills/gdd-bahasa-indonesia/scripts/periksa-gdd.mjs workspace/<kartu>/gdd.html
   ```

   Perbaiki yang dilaporkan. Skrip hanya menangkap yang mekanis; gerbang di
   bagian 5 tetap harus dibaca sendiri.
5. Pastikan dokumen lain memakai nama dan istilah yang sama. Tulis dalam bahasa
   Indonesia juga, kecuali pengguna memilih lain.
6. Perbarui execution plan dan log setelah bagian yang benar-benar selesai.

## 7. Menerjemahkan GDD lama

Kalau pengguna meminta GDD lama diterjemahkan:

1. Baca satu bagian sampai paham keputusannya, lalu tulis ulang dari keputusan
   itu. Jangan menerjemahkan kalimat per kalimat.
2. Pertahankan angka, tabel, nama diri, dan string UI. Kalau terjemahan membuat
   angka atau keputusan hilang, itu salah.
3. Jangan melunakkan keputusan menjadi "akan", "diharapkan", atau "sesuai
   kebutuhan". Kalau teks aslinya ragu, tulis keraguannya sebagai pertanyaan
   yang jelas.
4. Jalankan pemeriksa dan gerbang mutu seperti GDD baru.
5. Jangan menerjemahkan dokumen lain kecuali diminta; tapi samakan nama dan
   istilahnya.

## 8. Kalau ragu

- **Istilah:** cek [references/istilah.md](references/istilah.md). Kalau tidak
  ada, pakai kata yang dipakai pemain Indonesia dan tulis sekali di glosarium
  GDD.
- **Angka:** pilih angka yang bisa diuji sekarang; tulis sebagai keputusan.
  Jangan "TBD".
- **Bahasa teks layar:** ikuti keputusan di Identitas. Kalau belum ada, putuskan
  di GDD dan pakai konsisten.
- **Terasa terlalu Inggris:** baca keras, lalu tulis ulang dari desainnya, bukan
  dari kalimat Inggrisnya.
- **Terlalu panjang:** hapus kalimat yang tidak mengubah apa yang dibangun.
