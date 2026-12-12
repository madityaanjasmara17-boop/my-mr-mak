# Hantu & Anomali — Bestiary KM 13

> **Ringkasan.** Ada **12 entitas** (10 hantu pembeli, 2 versi palsu pelanggan langganan, dan bos Mbah Beringin) serta **14 anomali lingkungan**. Setiap hantu punya *tell* visual, *tell* audio atau dialog, konsekuensi jika dilayani, dan cara pergi jika warung ditutup. Spesifikasi blok tiap model ada di tab **Model Hantu**.

![Lineup semua hantu pada skala yang sama](assets/lineup-hantu.svg)

## Prinsip desain anomali

1. **Satu visual + satu audio atau dialog.** Pemain yang tidak bisa mendengar tetap bisa menang dengan mata, dan sebaliknya (subtitle isyarat suara selalu tersedia).
2. **Perkenalan dulu, lalu dihaluskan.** Anomali baru muncul pertama kali dengan semua tanda jelas. Kemunculan berikutnya hanya memakai 1–2 tanda.
3. **Bukan hanya warna.** Tanda utama selalu berupa bentuk, posisi, gerak, atau suara, bukan perbedaan warna saja.
4. **Palsu harus bisa dibandingkan.** Versi palsu pelanggan langganan hanya berbeda pada kebiasaan yang sudah diajarkan di malam sebelumnya.
5. **Hantu Roblox, seram karena perilaku.** Model sederhana; ketakutan datang dari cara bergerak, berhenti, menatap, dan berbicara.

## Ringkasan entitas

| # | Entitas | Malam | Tell utama | Dilayani | Ditutup |
|---|---|---|---|---|---|
| 1 | Pocong "Mas Bungkus" | 1+ | melompat, tanpa kaki, *duk-duk* | +1 Tanda | lompat menjauh |
| 2 | Kuntilanak "Mbak Kunti" | 2+ | melayang, kelopak kamboja, tawa | +1 Tanda | tawa memudar ke beringin |
| 3 | Tuyul "Si Botak" | 3+ | botak, tanpa bayangan, koin | uang −50% | lari ke gelap |
| 4 | Genderuwo "Bang Gede" | 3+ | terlalu tinggi, bergetar, suara berat | +2 Tanda | terpal didorong |
| 5 | Ojol Tanpa Kepala | 4+ | helm tidak pernah dilepas, alamat makam | +1 Tanda | klakson pelan |
| 6 | Nenek Kaki Terbalik "Mbah Sumi" | 4+ | kaki menghadap belakang, kemenyan | +1 Tanda | sandal diseret ke beringin |
| 7 | Rombongan Bus 98 | 5+ | basah, serempak, tiket 1998 | +1 Tanda | pintu bus menutup |
| 8 | Mbak Sari Palsu | 5+ | papan nama kosong, punggung berlubang di cermin | +1 Tanda | troli berderit |
| 9 | Kembaran "Si Kembar" | 6+ | avatar pemain sendiri | **Ending 1** | ketukan meniru tek-tek |
| 10 | Pak RT Palsu & Tio Palsu | 6 | kebiasaan langganan berubah | +1 Tanda | pergi tanpa bayangan |
| 11 | Bapak Palsu | 7 | memanggil "Dimas", datang dari beringin | **Ending 4** | memohon dari balik terpal |
| 12 | Mbah Beringin | 7 (sekilas 2–6) | bos cerita | — | — |

---

## 1. Pocong — "Mas Bungkus"

![Model sheet Pocong](assets/model-pocong.svg)

- **Malam:** 1+ (anomali tutorial).
- **Datang:** melompat dari arah S1 di bahu jalan, berhenti tepat di titik pembeli, badan sedikit bergoyang.
- **Tell visual:** tidak punya kaki, tali di kepala dan bawah kafan, noda tanah di kain bagian bawah.
- **Tell audio/dialog:** *duk... duk...* tanpa suara sandal. Pesanan: *"Nasi goreng... dibungkus... yang rapat ya, Mas. Jangan pakai garam."*
- **Jawaban Tanya:** "Dari mana?" → *"Dari... bawah."*
- **Jika dilayani:** membayar dengan selembar daun waru basah, kaleng uang berbau tanah. **+1 Tanda.**
- **Jika ditutup:** empat lompatan menjauh, sunyi, lalu kucing mengeong.
- **Gerak:** kode `hop` — lompat 1 stud, 1,5 lompatan per detik, sedikit miring saat mendarat.
- **Variasi lanjutan (Malam 4):** berdiri diam di ujung jalan dan hanya berpindah saat kamera pemain tidak mengarah kepadanya.

## 2. Kuntilanak — "Mbak Kunti"

![Model sheet Kuntilanak](assets/model-kuntilanak.svg)

- **Malam:** 2+.
- **Datang:** dari arah halte, melayang ±0,5 stud di atas kerikil tanpa suara; kelopak kamboja jatuh di belakangnya.
- **Tell visual:** celah di bawah gaun (paling jelas dengan senter), rambut menutup wajah, satu mata merah di celah rambut, kembang kamboja di kepala.
- **Tell audio/dialog:** hening total saat mendekat; tawa *hihihi* setiap kali pemain memalingkan kepala. Pesanan: *"Nasinya jangan pakai garam, Mas. Taburi kembang saja... hihihi."*
- **Jika dilayani:** makan sambil membelakangi pemain; tawa terdengar di telinga kiri; kelopak tertinggal di piring. **+1 Tanda.**
- **Jika ditutup:** bayangan melayang melintas di terpal, tawa memudar ke arah beringin.
- **Gerak:** kode `float` — naik turun 0,15 stud, goyang badan 5°, kepala miring 15° perlahan.
- **Variasi lanjutan (Malam 5):** tanpa kelopak kamboja; hanya celah di bawah kaki dan tidak ada langkah.

## 3. Tuyul — "Si Botak"

![Model sheet Tuyul](assets/model-tuyul.svg)

- **Malam:** 3+.
- **Datang:** lari kecil dari kegelapan, sering dari **samping** gerobak, bukan dari titik pembeli. Kadang tidak memesan dan langsung mengambil koin saat pemain sibuk memasak.
- **Tell visual:** botak, kulit hijau keabu-abuan, mata kuning, **tanpa bayangan**, memegang koin emas.
- **Tell audio/dialog:** langkah kecil cepat dan gemerincing koin. Menirukan Ucup: *"Mas... aku lapar..."*, tetapi tidak pernah menyebut nama dan menawarkan "koin emas".
- **Jika dilayani:** tidak memberi Tanda, tetapi **uang malam itu berkurang 50%**; tawa cekikikan menjauh.
- **Jika ditutup:** lari ke gelap, gemerincing memudar.
- **Gerak:** kode `scurry` — badan memantul cepat, lengan berayun cepat.
- **Desain:** pasangan dari Ucup. Lihat perbandingan di bawah.

![Ucup vs Tuyul](assets/banding-ucup-tuyul.svg)

## 4. Genderuwo — "Bang Gede"

![Model sheet Genderuwo](assets/model-genderuwo.svg)

- **Malam:** 3+.
- **Datang:** tanah bergetar halus, bau asap kretek (partikel asap). Berdiri terlalu dekat; kepalanya lebih tinggi dari terpal sehingga pemain harus mendongak.
- **Tell visual:** tinggi ±8,5 stud, berbulu gelap, mata merah menyala.
- **Tell audio/dialog:** suara berat bergema. Pesanan: *"Sepuluh porsi. Makan sini. Aku masuk ke dalam, ya."*
- **Jika dilayani:** berjalan ke belakang gerobak dan berdiri di belakang pemain sampai subuh; napas berat terdengar terus. **+2 Tanda.**
- **Jika ditutup:** bayangan besar di terpal, terpal menggembung didorong, lalu langkah berat menjauh.
- **Gerak:** kode `heavy` — dada naik turun, lengan berayun berat, kepala menunduk.

## 5. Ojol Tanpa Kepala — "Driver Pesanan Makam"

![Model sheet Ojol Tanpa Kepala](assets/model-ojol.svg)

- **Malam:** 4+.
- **Datang:** motor blok tanpa suara mesin dan tanpa lampu berhenti di bahu jalan; pengemudi berjalan ke gerobak.
- **Tell visual:** **tidak pernah melepas helm** (Rendi asli selalu melepas helm), helm melayang sedikit di atas kerah, celah terlihat jika disenter, visor gelap total, kotak antar berembun.
- **Tell audio/dialog:** pesanan bungkus untuk *"Makam Kemuning, Blok C nomor 13."* Tanya "Dari mana?" → *"Antar pesanan, Mas. Yang pesan sudah nunggu lama sekali."*
- **Jika dilayani:** motor pergi ke arah makam tanpa suara. Ponsel Dimas menerima notifikasi: *"Pesanan selesai. Penilaian ★★★★★ — Almarhum."* **+1 Tanda.**
- **Jika ditutup:** klakson pelan sekali, lalu sepi.
- **Gerak:** walk R6 bawaan + kode `helmetBob` (helm terayun sedikit tidak sinkron dengan badan).

## 6. Nenek Kaki Terbalik — "Mbah Sumi"

![Model sheet Nenek Kaki Terbalik](assets/model-nenek.svg)

- **Malam:** 4+.
- **Datang:** perlahan dari arah makam, membawa bakul kembang tujuh rupa; asap kemenyan tipis mengikuti.
- **Tell visual:** sandal dan jari kaki **menghadap ke belakang** (terlihat dari samping atau dengan senter); jejak kaki di kerikil mengarah menjauh padahal ia mendekat; mulut merah sirih.
- **Tell audio/dialog:** sandal diseret. Pesanan: *"Satu bungkus, Nak. Buat cucu saya yang tinggal di pohon."*
- **Jika dilayani:** meninggalkan satu kembang di etalase; malam itu lampu jalan berkedip lebih sering. **+1 Tanda.**
- **Jika ditutup:** suara sandal diseret menjauh ke arah **beringin**, bukan ke jalan.
- **Gerak:** walk R6 yang diputar mundur, badan sedikit membungkuk (lihat tab Teknis).

## 7. Rombongan Bus 98 — "Penumpang Sinar Kemuning"

![Model sheet Penumpang Bus 98](assets/model-penumpang98.svg)

- **Malam:** 5+ (event).
- **Datang:** bus tua "Sinar Kemuning" berhenti di seberang tanpa lampu dan tanpa suara mesin. Tiga penumpang menyeberang bersamaan, langkahnya serempak sempurna.
- **Tell visual:** baju basah meneteskan air, kulit pucat kebiruan, mata putih tanpa pupil, pakaian gaya 90-an, tiket bertanggal **1 Suro 1998**.
- **Tell audio/dialog:** tetesan air; ketiganya berbicara serempak: *"Tiga porsi. Cepat ya, Mas. Busnya mau berangkat."*
- **Jika dilayani:** membayar dengan uang kertas lama yang basah; bus melaju ke arah jurang lalu hilang. **+1 Tanda.**
- **Jika ditutup:** pintu bus menutup, dengung mesin yang tidak pernah menjauh, lalu berhenti tiba-tiba.
- **Gerak:** walk R6 bawaan dengan kecepatan 0,7 dan tanpa jeda antarpenumpang + partikel tetes air.
- **Desain:** satu-satunya anomali yang **sedih**, bukan jahat. Catatan #5 menjelaskan bahwa mereka terjebak oleh perjanjian beringin. Di true ending, merekalah yang menerima Nasi Goreng Penebus. Tiga variasi warna baju (kemeja kotak biru, kebaya ibu-ibu hijau, seragam SMA putih-abu) memakai struktur part yang sama.

## 8. Mbak Sari Palsu — "Sundel Berseragam"

![Model sheet Mbak Sari Palsu](assets/model-sari_palsu.svg)

- **Malam:** 5+.
- **Datang:** dari arah kota seperti Mbak Sari biasa.
- **Tell visual:** papan nama **kosong**; di cermin gerobak terlihat lubang gelap di punggung; tidak pernah membalikkan badan (berjalan mundur saat pergi).
- **Tell audio/dialog:** *"Shiftku belum selesai, Mas. Sudah lama sekali."* Mbak Sari asli bercerita tentang pasien dan makan di tempat.
- **Jika dilayani:** berbalik untuk pergi, lubang di punggung terlihat dari dekat (jumpscare lembut, tanpa darah). **+1 Tanda.**
- **Jika ditutup:** suara troli rumah sakit berderit menjauh.
- **Gerak:** kode `stiffIdle` (kepala tidak pernah bergerak) + walk R6 diputar mundur saat pergi.

![Mbak Sari asli vs palsu](assets/banding-sari.svg)

## 9. Kembaran — "Si Kembar"

![Model sheet Kembaran](assets/model-kembaran.svg)

- **Malam:** 6+.
- **Datang:** dari arah S2, langkahnya meniru pemain.
- **Tell visual:** memakai **avatar pemain sendiri** (diambil dari `HumanoidDescription`), mata terlalu besar, senyum terlalu lebar. Kepalanya menoleh mengikuti kepala pemain secara terbalik seperti cermin. Di cermin gerobak, wajahnya kosong.
- **Tell audio/dialog:** memakai nama tampilan pemain: *"Nasi goreng seperti biasa, ya, [DisplayName]."*
- **Jika dilayani:** **langsung Ending 1** — dia bertukar tempat dengan pemain.
- **Jika ditutup:** mengetuk terpal tiga kali dengan ritme yang sama seperti *tek-tek* pemain.
- **Gerak:** kode `mirrorSnap` (kepala patah 90° lalu kembali), walk R6 bawaan.

## 10. Pelanggan langganan palsu (Malam 6)

| Palsu | Asli | Tell |
|---|---|---|
| **Pak RT Palsu** | "Garamnya **dikit** aja, darah tinggi" | Bilang "**jangan** pakai garam"; tidak punya bayangan di bawah lampu |
| **Tio Palsu** | Hoodie dibuka, mengeluh soal skripsi | Tudung menutup wajah; *"Skripsiku sudah selesai... tahun 1998."* |

Keduanya memakai rig R6 dan model pelanggan asli; yang berubah hanya dialog, bayangan (`CastShadow = false`), atau satu aksesori. Dilayani **+1 Tanda**.

## 11. Bapak Palsu

![Model sheet Bapak Palsu](assets/model-bapak_palsu.svg)

- **Malam:** 7, pukul 02:30.
- **Datang:** dari arah **pohon beringin**, bukan dari jalan.
- **Tell visual:** celemek miring, pupil kuning saat lampu berkedip, bayangan di bawah lampu berbentuk akar.
- **Tell audio/dialog:** memanggil *"Dimas"* dengan nama lengkap. Pak Karto asli selalu memanggil *"Le"* (Catatan #6). Pesanan: *"Nasi goreng seperti biasa."*
- **Jika dilayani:** **Ending 4 — Wajah Bapak.**
- **Jika ditutup:** dari balik terpal terdengar suara Bapak memohon, *"Le... buka, Le... Bapak kedinginan..."*, lalu berubah menjadi derit kayu. Ini ujian emosional, bukan ujian penglihatan.
- **Gerak:** kode `stiffIdle` + walk R6.

![Pak Karto asli vs Bapak Palsu](assets/banding-bapak.svg)

## 12. Mbah Beringin — "Penunggu KM 13"

![Model sheet Mbah Beringin](assets/model-mbah_beringin.svg)

- **Sekilas (Malam 2–6):** jika pemain menatap pohon beringin lebih dari 1,5 detik setelah pukul 02:00, terlihat siluet bermata kuning di antara cabang. **+1 Tanda.**
- **Malam 7, pukul 03:00:** "pohon berdiri" — model keluar dari batang, menawarkan perjanjian (dialog lengkap di tab Cerita).
- **Pengepungan 03:00–04:15:** Mbah Beringin mengitari tenda, akar gantung mengetuk terpal, anomali lain mencoba masuk. Pemain harus menjaga terpal tertutup dan api kompor tetap menyala (tahan `E` di kompor setiap 15 detik). Api padam lebih dari 5 detik = +1 Tanda.
- **Gerak:** kode `treeSway` — akar gantung berayun dengan fase berbeda, lengan cabang mengayun pelan, kepala condong ke arah pemain.

---

## Anomali lingkungan (L01–L14)

Semua anomali lingkungan didahului **jangkrik berhenti** 3 detik sebelumnya. Respons yang benar selalu **Tutup Warung**, kecuali L05 (batalkan masakan lalu tutup).

| ID | Nama | Malam | Yang terlihat / terdengar | Batas waktu | Jika terlambat |
|---|---|---|---|---|---|
| L01 | Lampu kedip 3× | 1+ | Lampu jalan berkedip tepat tiga kali | 12 dtk | Kepala kuntilanak terbalik muncul di atas lampu, +1 |
| L02 | Tek-tek dari gelap | 2+ | Bunyi sutil dari arah halte padahal pemain tidak memukul wajan | 15 dtk | Siluet gerobak kedua di halte, +1 |
| L03 | Papan menu berubah | 3+ | "NASI GORENG" menjadi "NASI GORENG ARWAH", harga "1 NYAWA" | 15 dtk | Papan jatuh, +1 |
| L04 | Patok KM 31 | 4+ | Angka di patok berubah 13 → 31 | 20 dtk | Langkah di belakang pemain, +1 |
| L05 | Wajan berisi kembang | 4+ | Saat memasak, nasi berubah menjadi kelopak kamboja | 10 dtk | +1, masakan gagal |
| L06 | Kucing berdiri | 2+ | Kucing oranye berdiri dengan dua kaki dan menatap pemain | 15 dtk | Kucing berbicara, *"Bapakmu titip salam"*, +1 |
| L07 | Radio 1998 | 3+ | Radio memutar berita kecelakaan bus 1 Suro 1998 | 15 dtk | Penyiar menyebut nama "Sukarto", +1 |
| L08 | Kursi menghadap beringin | 4+ | Semua kursi plastik berputar menghadap pohon | 20 dtk | +1 |
| L09 | Bus tanpa sopir | 5+ | Bus lewat pelan tanpa sopir, lampu kabin hijau | 12 dtk | Penumpang di jendela melambai, +1 |
| L10 | Lampu jalan merah | 5+ | Cahaya PJU berubah merah | 10 dtk | Sesuatu jatuh di atas terpal, +1 |
| L11 | Hujan di atas tenda saja | 5+ | Hujan deras di terpal, jalan tetap kering | 15 dtk | Air menetes merah muda dari terpal (bukan darah; warna kembang), +1 |
| L12 | Bayangan ganda | 6+ | Bayangan pemain ada dua; yang kedua bergerak terlambat | 15 dtk | +1 |
| L13 | Telepon dari Bapak | 6+ | HP berdering, layar "BAPAK" | 15 dtk (jangan diangkat) | Jika diangkat: napas, lalu *"Le... jangan buka terpal..."*, +1 |
| L14 | Dimas kedua | 6+ | Di ujung jalan berdiri sosok bercelemek sama seperti pemain | 15 dtk | Sosok itu tiba-tiba ada di titik pembeli, +1 |

## Tangga kehalusan tanda

| Tingkat | Contoh | Dipakai |
|---|---|---|
| Jelas | Pocong melompat, Genderuwo setinggi terpal | Perkenalan anomali |
| Sedang | Kunti tanpa kelopak, Tuyul dari samping gerobak | Kemunculan kedua |
| Halus | Papan nama kosong, celemek miring, "dikit" vs "jangan" garam | Malam 5–7 |
| Emosional | Suara Bapak memohon dari balik terpal | Malam 7 saja |

## Pelanggan normal

Daftar pelanggan langganan, kebiasaannya, dan versi palsunya ada di **GDD Utama §8**. Pembeli acak memakai rig R6 berwarna polos dengan aksesori part; mereka **selalu** punya langkah sandal, bayangan, dan menjawab pertanyaan dengan wajar (contoh: *"Dari pabrik, Mas, baru pulang shift."*).
