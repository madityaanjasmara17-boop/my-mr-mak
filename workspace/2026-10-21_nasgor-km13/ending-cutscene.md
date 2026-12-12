# 7 Ending & Cutscene

> **Ringkasan.** Ada **7 ending**: 3 bisa terjadi di malam mana pun (mati, bangkrut, kabur) dan 4 ditentukan di Malam 7 (digantikan, pesugihan, pengorbanan, true ending). Setiap ending punya cutscene 55–110 detik, end card, dan badge. Tab ini juga berisi **cutscene prolog**, sehingga totalnya 8 cutscene (±10 menit). Data teknis untuk memutarnya ada di tab **Teknis & Animasi**.

![Alur 7 ending](assets/alur-ending.svg)

## 1. Syarat ending

| # | Ending | Tipe | Syarat | Dicek kapan | Durasi | Badge |
|---|---|---|---|---|---|---|
| E1 | **Pelanggan Terakhir** | Mati | 3 Tanda dalam satu malam, **atau** melayani Kembaran, **atau** gagal bertahan saat pengepungan | Saat Tanda ke-3 diberikan | ±55 dtk | *Tidak Pulang* |
| E2 | **Gulung Tikar** | Bangkrut | Tunggakan setoran ke-2 | Akhir Malam 2–6 | ±60 dtk | *Disita* |
| E3 | **Jalan Tanpa Ujung** | Rahasia | Setelah 02:00, berjalan melewati Patok KM 13 lalu menyelesaikan 3 putaran jalan; **atau** memilih *Lari* di Malam 7 | Saat putaran ke-3 selesai | ±75 dtk | *KM 13 Selamanya* |
| E4 | **Wajah Bapak** | Buruk | Melayani Bapak Palsu | Malam 7, 02:30 | ±70 dtk | *Bukan Bapak* |
| E5 | **Laris Manis** | Kelam | Menerima tawaran Mbah Beringin | Malam 7, 03:00 | ±85 dtk | *Pedagang Pintar* |
| E6 | **Penjaga KM 13** | Pahit-manis | Menolak tawaran, bertahan, lalu memilih *"Ambil aku. Lepaskan Bapak."* (butuh ≥ 4 Catatan) | Malam 7, 04:15 | ±85 dtk | *Penjaga* |
| E7 | **Bapak Pulang** | True ending | Menolak tawaran, bertahan, lalu *Masak Nasi Goreng Penebus* (butuh **7 Catatan + Kebaikan ≥ 2**) | Malam 7, 04:15 | ±110 dtk | *Subuh Pertama* |

**Urutan prioritas jika bersamaan:** E1 dicek lebih dulu (langsung saat Tanda ke-3), lalu E3 (saat putaran selesai), lalu E2 (hanya di akhir malam). Pada Malam 7 setoran tidak dicek.

**Detail jalan kabur (E3):** setelah pukul 02:00, berjalan melewati patok memulai loop yang **bisa dimainkan**. Di batas x = ±150, pemain dipindahkan ke sisi lain secara mulus sehingga warung kembali muncul di depan.

- **Putaran 1:** warung sama persis, kosong.
- **Putaran 2:** ada siluet Pak Karto memasak di gerobak.
- **Putaran 3:** yang memasak adalah avatar pemain sendiri dan ia menoleh.

Berbalik arah di putaran mana pun membawa pemain kembali ke warung dengan **+1 Tanda**. Patok selalu bertuliskan 13.

## 2. Konvensi cutscene

| Aspek | Aturan |
|---|---|
| Rasio | Letterbox 2.39:1 (bar hitam atas-bawah, tween 0,4 dtk) |
| Kamera | Titik **C1–C8** sesuai peta di GDD Utama §9 (Part tak terlihat di `Workspace.CameraPoints`). Close-up memakai `CFrame.lookAt` relatif terhadap aktor |
| Aktor | Dikloning dari `ReplicatedStorage.CutsceneActors` ke `Workspace.CutsceneStage` **di client**, dihapus setelah selesai |
| Dimas | Avatar pemain (rig R6) + celemek hijau tua dari part. Kembaran dan Ending 1/3/4 memakai avatar yang sama, jadi terasa personal |
| Set tambahan | Gudang rongsok (E2), interior rumah (E4, E7), restoran (E5) dibangun kecil di luar area main, misalnya di x = 1000 |
| Subtitle | Efek mesin ketik ±40 karakter/detik, di dalam bar bawah, nama pembicara berwarna |
| Lewati | Tahan Spasi / ketuk 1 detik. Hanya aktif jika ending itu pernah dilihat (disimpan di DataStore) |
| Mode Lembut | Shot jumpscare diganti fade ke hitam, tanpa zoom wajah dan tanpa stinger keras |
| End card | "ENDING n/7 — JUDUL" + satu kalimat + badge, lalu tombol *Main Lagi* (mengulang malam tempat ending terjadi dari checkpoint-nya) dan *Ke Lobi* (teleport ke place lobi 94201898220606) |

Kolom **Kamera** pada tabel di bawah memakai titik C1–C8 atau deskripsi kamera lokal. Kolom **Dtk** adalah detik mulai–selesai.

---

## Prolog — "Tiga Bulan Lalu" (±75 dtk)

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–5 | Hitam | Teks muncul perlahan | jangkrik, truk jauh | *"Jalan Lintas Kemuning, KM 13. Tiga bulan lalu."* |
| 2 | 5–12 | C7, dolly maju pelan | Terpal biru menyala sendirian di tengah gelap dan kabut | angin, dangdut lirih dari radio | — |
| 3 | 12–18 | C3, di belakang bahu Pak Karto | Pak Karto menggoreng, *tek-tek* tiga kali, memandang jalan kosong | *sreng*, *tek-tek* | — |
| 4 | 18–26 | Close-up tangan dari atas gerobak | Menulis cepat, merobek halaman, melipatnya | pena, kertas sobek | Pak Karto (berbisik): *"Maafin Bapak, Le."* |
| 5 | 26–32 | C4, menghadap beringin | Pohon berdesir tanpa angin; dua titik kuning menyala lalu padam | desir daun, dengung rendah | — |
| 6 | 32–38 | C5, dekat lampu | Lampu jalan berkedip satu... dua... tiga | dengung listrik | — |
| 7 | 38–42 | C3 | Pak Karto meraih tali terpal, tangannya berhenti, ia menoleh ke belakang | jangkrik berhenti | — |
| 8 | 42–44 | Hitam | — | derit kayu keras | — |
| 9 | 44–52 | C1, pagi kelabu | Gerobak utuh, wajan berasap, sepiring nasi goreng di meja, peci tergeletak di tanah | ayam berkokok jauh | *"Sukarto, 52 tahun. Hilang."* |
| 10 | 52–60 | C6, pan ke timur | Masa kini, malam. Dimas mendorong gerobak di bahu jalan sambil menelepon | roda gerobak, langkah | Ibu: *"Kalau capek, pulang ya, Mas."* · Dimas: *"Iya, Bu. Cuma sampai subuh. Dimas janji pulang."* |
| 11 | 60–68 | C3 | Dimas membuka laci gerobak, menemukan buku bertuliskan *"Untuk Le"* | laci, kertas | — |
| 12 | 68–75 | Tween ke kamera first-person | Judul dan jam muncul | *tek-tek* pertama | **NASI GORENG KM 13** · *Malam 1 · 22:00* |

---

## E1 — Pelanggan Terakhir (±55 dtk)

*Kamu menjadi pembeli berikutnya.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–3 | Kamera gameplay dikunci | Cap tangan ketiga menempel di etalase; semua lampu padam | *tik* lampu mati | — |
| 2 | 3–7 | Kamera gameplay diputar paksa 180° (1,2 dtk) | Hantu terakhir yang dilayani berdiri tepat di belakang Dimas (cadangan: Pocong) | napas dekat | — |
| 3 | 7–9 | Hitam | Mode Lembut: langsung fade | stinger pendek | — |
| 4 | 9–17 | C1, pagi | Gerobak kosong, wajan berasap, sepiring nasi goreng utuh, celemek Dimas di tanah — komposisi sama persis dengan prolog | ayam, motor lewat | — |
| 5 | 17–23 | Close-up aspal | Ponsel Dimas bergetar: *"IBU memanggil"* | getar | — |
| 6 | 23–33 | C3, malam berikutnya | Penjual baru (NPC acak) membuka warung | *tek-tek* | *"Malam berikutnya."* |
| 7 | 33–43 | C1, dolly maju | Dari kabut, avatar pemain (pucat, mata kosong, tanpa bayangan) berjalan pelan ke titik pembeli | tidak ada langkah | — |
| 8 | 43–50 | Close-up wajah avatar | Bibir bergerak | — | Avatar: *"Mas... nasi goreng satu. Jangan pakai garam."* |
| 9 | 50–55 | Hitam | End card | — | **ENDING 1/7 — PELANGGAN TERAKHIR** · *"Kamu tidak pulang."* |

---

## E2 — Gulung Tikar (±60 dtk)

*Warungnya disita, tapi pembelinya ikut pindah.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–6 | C1, pagi | Pikap hitam berhenti; Bang Jago dan dua anak buah turun | rem, pintu mobil | — |
| 2 | 6–14 | C3 | Bang Jago menunjuk gerobak | — | Bang Jago: *"Dua kali nunggak, Mas. Perjanjian ya perjanjian."* |
| 3 | 14–20 | Close-up Dimas | Dimas memeluk buku catatan Bapak | — | Dimas: *"Ini gerobak Bapak saya, Bang..."* |
| 4 | 20–28 | C5 | Gerobak diangkat ke bak pikap; papan menu jatuh | logam berderak | — |
| 5 | 28–36 | C8, sudut rendah | Dimas duduk di samping Patok KM 13; pikap menjauh | mesin menjauh | — |
| 6 | 36–42 | C4 | Daun beringin bergoyang seperti mengangguk | desir | — |
| 7 | 42–52 | Set gudang rongsok, malam | Gerobak di antara rongsokan; bohlamnya menyala sendiri | *tek-tek* dari dalam gudang | — |
| 8 | 52–56 | Close-up wajan | Wajan berputar pelan; nasi tiba-tiba ada di dalamnya. Di belakang gerobak, siluet pocong mengantre | *sreng* | — |
| 9 | 56–60 | Hitam | End card | — | **ENDING 2/7 — GULUNG TIKAR** · *"Warungnya pindah. Pembelinya ikut."* |

---

## E3 — Jalan Tanpa Ujung (±75 dtk)

*Dimulai setelah putaran ke-3 yang dimainkan pemain, atau setelah memilih Lari di Malam 7.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–6 | Kamera gameplay → C8 | Dimas melewati patok untuk keempat kalinya; angkanya tetap 13 | langkah, jangkrik | — |
| 2 | 6–14 | Tracking samping, mengikuti Dimas | Dimas berlari menembus kabut | napas memburu | — |
| 3 | 14–22 | C1 | Warung muncul lagi di depan. Di balik gerobak, "Dimas" memasak lalu menoleh | *tek-tek* | "Dimas": *"Mau pesan, Mas?"* |
| 4 | 22–30 | Close-up Dimas, lalu putar 180° | Dimas mundur dan menoleh; ujung jalan di belakangnya juga berakhir di warung yang sama | dengung | — |
| 5 | 30–40 | C7, crane naik tinggi | Dari atas, jalan tampak seperti pita berulang dengan warung yang sama setiap 300 stud (4 salinan set) | angin | — |
| 6 | 40–50 | C6, jump cut 3× | Ucup di halte melihat Dimas lewat, lalu lewat lagi, lalu lewat lagi | — | Ucup: *"Mas Dimas mau ke mana?"* |
| 7 | 50–62 | C7, makin tinggi | Titik kecil Dimas terus berjalan; lampu warung di kejauhan | angin | — |
| 8 | 62–70 | Close-up patok | Angka 13... 13... 13 | detak jam | — |
| 9 | 70–75 | Hitam | End card | — | **ENDING 3/7 — JALAN TANPA UJUNG** · *"Dari KM 13 tidak ada jalan pulang. Hanya jalan kembali."* |

---

## E4 — Wajah Bapak (±70 dtk)

*Yang pulang ke rumah bukan Dimas.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–6 | C3 | Dimas menyerahkan piring; tangan "Bapak" menerimanya | piring | Bapak Palsu: *"Makasih, Dimas."* |
| 2 | 6–10 | Close-up wajah Bapak | Warna kulit wajah ber-tween menjadi kayu, material berganti `Wood` | derit kayu | — |
| 3 | 10–16 | C2, wide | Akar gantung turun dari atap tenda dan melilit Dimas (siluet), layar memudar | desir, napas tertahan | — |
| 4 | 16–22 | C1, pagi | Dimas berdiri rapi di depan gerobak, tersenyum terlalu lebar | ayam berkokok | — |
| 5 | 22–32 | Set rumah, pintu depan | Ibu memeluk Dimas | — | Ibu: *"Mas... kamu pulang."* |
| 6 | 32–40 | Close-up dari balik bahu Ibu | Pupil Dimas berkilat kuning sesaat | dengung | Dimas: *"Iya, Bu. Bapak titip salam."* |
| 7 | 40–52 | C4, malam | Di kulit batang beringin muncul wajah kotak baru: wajah avatar pemain, mulut terbuka | bisikan: *"Bu... Bu..."* | — |
| 8 | 52–62 | C3, malam berikutnya | "Dimas" membuka warung; hantu-hantu mengantre dengan tenang | *tek-tek* | — |
| 9 | 62–70 | Hitam | End card | — | **ENDING 4/7 — WAJAH BAPAK** · *"Yang pulang bukan kamu."* |

---

## E5 — Laris Manis (±85 dtk)

*Perjanjian berlanjut ke generasi berikutnya.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–8 | C4 | Mbah Beringin menyodorkan sepiring nasi goreng bertabur kamboja | dengung, desir | Mbah: *"Satu suap. Itu tanda tanganmu."* |
| 2 | 8–14 | Close-up | Dimas menyuap | kunyah | — |
| 3 | 14–20 | C2 | Akar mundur, batang terbuka, Pak Karto jatuh lemas ke tanah — hidup | kayu terbelah | Pak Karto: *"Le... apa yang kamu lakukan..."* |
| 4 | 20–34 | Montase C1 / C3 / C5 | Warung penuh, antrean panjang, kaleng uang penuh, spanduk *"NASGOR KM 13 — CABANG 7"* | dangdut ceria, gemerincing uang | *"Bulan-bulan berikutnya."* |
| 5 | 34–42 | C3 | Pak Karto duduk di bangku, membelakangi pohon, tidak pernah bicara | — | — |
| 6 | 42–48 | Hitam | — | — | *"Dua puluh satu tahun kemudian."* |
| 7 | 48–60 | C1 | Restoran nasi goreng besar dengan lampu warna-warni; Dimas tua (avatar + rambut abu-abu dari part) melayani | ramai | — |
| 8 | 60–70 | C3 | Anak laki-laki kecil (anak Dimas, Bima) berlari ke belakang warung menuju beringin | tawa anak | Bima: *"Yah, pohonnya manggil Bima!"* |
| 9 | 70–78 | Close-up Dimas tua | Dimas menatap pohon, memejamkan mata, dan tidak mengejar | desir | Mbah (berbisik): *"Sudah waktunya."* |
| 10 | 78–85 | Hitam | End card | — | **ENDING 5/7 — LARIS MANIS** · *"Rezeki yang dipinjam selalu ditagih."* |

---

## E6 — Penjaga KM 13 (±85 dtk)

*Dimas menggantikan Bapak dan menjaga para arwah sampai mereka pulang.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–8 | C2 | Dimas keluar dari balik terpal dan berjalan ke beringin | langkah di kerikil | Dimas: *"Ambil aku. Lepaskan Bapak."* |
| 2 | 8–14 | C4 | Batang terbuka; Pak Karto jatuh dan merangkak | kayu terbelah | Pak Karto: *"Le! Jangan, Le!"* |
| 3 | 14–22 | Close-up dua tangan | Tangan Pak Karto meraih celemek Dimas; celemeknya terlepas di tangan Bapak | kain | — |
| 4 | 22–30 | C4 | Dimas masuk ke lubang batang; akar menutup perlahan | azan subuh sayup / ayam berkokok | Dimas: *"Bilang Ibu, Dimas pulang telat."* |
| 5 | 30–40 | C1, subuh | Pak Karto duduk memeluk celemek di depan gerobak; langit memutih | — | — |
| 6 | 40–50 | C3, siang (`ClockTime` 13) | Pak Karto berjualan siang hari. Papan baru: *"BUKA SIANG. MALAM TUTUP."* Ucup makan gratis | ramai siang | — |
| 7 | 50–64 | C4, malam | Di bawah beringin, warung kecil bercahaya biru transparan; Dimas (semi-transparan) menyajikan nasi goreng untuk para penumpang bus | *tek-tek* lembut | — |
| 8 | 64–74 | C2 | Para penumpang makan, tersenyum, lalu menjadi partikel cahaya; bus di seberang menghilang | lonceng angin | Penumpang: *"Terima kasih, Mas."* |
| 9 | 74–80 | Close-up Dimas | Dimas tersenyum ke kamera, lalu menoleh ke jalan menunggu pembeli berikutnya | jangkrik | — |
| 10 | 80–85 | Hitam | End card | — | **ENDING 6/7 — PENJAGA KM 13** · *"Ada yang harus menjaga mereka sampai pulang."* |

---

## E7 — Bapak Pulang (TRUE ENDING, ±110 dtk)

*Perjanjian putus karena seseorang akhirnya memberi tanpa menghitung.*

| # | Dtk | Kamera | Visual & aksi | Audio | Teks / dialog |
|---|---|---|---|---|---|
| 1 | 0–8 | C3 | Dimas memasak tanpa melirik kaleng uang; menabur garam kasar membentuk garis di depan gerobak | *sreng*, *tek-tek* pelan | Dimas: *"Ini gratis. Buat Bapak-Ibu semua."* |
| 2 | 8–16 | C1 | Dimas mengangkat terpal. Di bahu jalan, para penumpang bus berdiri diam (6–8 aktor + kabut agar ringan) | tetesan air | — |
| 3 | 16–26 | C2 | Dimas meletakkan piring di bangku dan kursi; para penumpang duduk dan makan | sendok, angin | Penumpang tua: *"Akhirnya... makan malam."* |
| 4 | 26–34 | C4 | Mbah Beringin mengamuk; akar menghantam tanah tetapi berhenti tepat di garis garam | kayu berderak | Mbah: *"ITU BUKAN UNTUK MEREKA!"* |
| 5 | 34–42 | Close-up kompor | Dimas membakar Surat Perjanjian; cap tangan hitam menguap menjadi asap | api | — |
| 6 | 42–50 | C2 | Langit memutih; para penumpang berubah menjadi partikel cahaya hangat yang naik; bus di seberang hilang | azan subuh sayup / ayam berkokok | — |
| 7 | 50–58 | C4 | Batang beringin terbelah; Mbah Beringin runtuh menjadi tumpukan kayu dan daun | kayu runtuh | — |
| 8 | 58–66 | Close-up | Pak Karto jatuh dari celah batang; Dimas menangkapnya | — | Pak Karto: *"Le..."* · Dimas: *"Bapak."* |
| 9 | 66–80 | C1, pagi cerah (`ClockTime` 6.5) | Dimas, Pak Karto, Ucup, dan Pak Min makan bersama di bangku; si Belang di kaki mereka | burung pagi | Pak Karto: *"Mulai besok kita buka siang saja, Le."* |
| 10 | 80–90 | C6 | Plakat baru di halte: *"Mengenang 23 penumpang Sinar Kemuning, 1998."* Sepiring nasi goreng dan kembang di depannya | angin pelan | — |
| 11 | 90–100 | Set rumah | Bu Ratmi membuka pintu; Pak Karto dan Dimas pulang bersama | — | Ibu: *"Pulang juga kalian."* |
| 12 | 100–106 | Hitam | End card | — | **ENDING 7/7 — BAPAK PULANG** · *"Utang lunas. Subuh pertama yang tenang."* |
| 13 | 106–110 | Pasca-kredit, C8 | Si Belang menatap kamera dan berkedip pelan | *meong* | — |

---

## 3. Daftar aset cutscene

| Aset | Dipakai di | Catatan |
|---|---|---|
| Aktor Pak Karto asli | Prolog, E5, E6, E7 | `bapak_asli` di data model |
| Aktor Dimas | Semua | Avatar pemain + celemek part; versi tua (E5) dan semi-transparan biru (E6) |
| Ibu, Bang Jago + 2 anak buah, Bima, Pak Min | E2, E4, E5, E7 | Rig R6 dengan `BodyColors` dan aksesori part |
| Mbah Beringin + varian runtuh | E5, E6, E7 | Varian runtuh = part yang sama dilepas `Motor6D`-nya dan diberi `AssemblyLinearVelocity` kecil |
| Penumpang Bus 98 ×8 | E6, E7 | 3 variasi baju, mata putih |
| Bus Sinar Kemuning | Malam 5, E3, E6, E7 | Model blok sederhana, 12 × 6 × 4 stud |
| Pikap Bang Jago | E2 | Model blok |
| Set gudang rongsok, interior rumah, restoran | E2, E4, E5, E7 | Set kecil di luar area main |
| Plakat halte | E7 | `SurfaceGui` dengan teks |

## 4. Checklist QA ending

- [ ] Setiap ending bisa dicapai dari checkpoint malam yang sesuai.
- [ ] Opsi Malam 7 tampil sesuai syarat; opsi Penebus abu-abu jika Kebaikan < 2 dengan teks *"Hatimu belum ikhlas."*
- [ ] Skip hanya aktif untuk ending yang sudah pernah dilihat.
- [ ] Mode Lembut menghapus shot jumpscare di E1 dan E4.
- [ ] Badge diberikan sekali per ending (server), galeri ter-update.
- [ ] Kamera kembali ke `Custom` dan HUD muncul lagi setelah keluar dari cutscene.
