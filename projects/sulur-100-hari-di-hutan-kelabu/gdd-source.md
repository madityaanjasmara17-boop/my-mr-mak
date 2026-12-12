# SULUR: 100 Hari di Hutan Kelabu

*Game Design Document v1.0 · Roblox (Luau) · Survival open world co-op, 1–12 pemain*

## 1. Ringkasan Konsep

**Logline:** Helikopter tim survei jatuh di jantung Hutan Kelabu, kawasan karantina yang dikuasai parasit tumbuhan bernama **Sulur**. Bertahanlah 100 hari: nyalakan genset, buka peta, kalahkan dua bos, lalu pilih di hari terakhir: **kabur naik helikopter evakuasi** atau **menetap dan menjaga hutan**.

| Aspek | Keputusan |
| --- | --- |
| Genre | Survival open world, crafting, base defense, co-op PvE |
| Pemain | 1–12 per server (rekomendasi 8) |
| Waktu | 1 siklus = 6 menit siang + malam tanpa batas waktu (selesai saat semua musuh mati, ±3–6 menit). Dengan Multiplier Hari ×1 sampai ×11, 100 hari butuh 10–100 siklus (±2–20 jam), bisa disimpan dan dilanjutkan |
| Dunia | Random seed, makin luas lewat level genset: 300×300 sampai 1000×1000 stud |
| Hook | Siang membangun, malam bertahan, genset adalah jantung progres |

**Pilar desain**

1. **Siang bersiap, malam bertahan.** Ritme tiap hari jelas.
2. **Dunia baru tiap seed, tetap masuk akal.** Desa di dataran, tambang di gunung, dermaga di danau.
3. **Progres terlihat.** Genset naik level, dinding awan mundur, peta terbuka.
4. **Pilihan berarti.** Kabur atau menetap, dua akhir cerita berbeda.
5. **Mulus di HP maupun PC.** Optimasi adalah fitur inti sejak hari pertama.

## 2. Cerita dan Latar

**Latar.** Taman Nasional Rimba Kelabu, Zona Karantina 7. Tiga bulan lalu perusahaan riset Verdant Corp menguji *Proyek Akar*, tanaman penyubur militer yang ternyata tumbuh menjadi sulur hidup. Sulur menginfeksi hewan lalu manusia, dan mengendalikan tubuh mereka begitu gelap. Pemerintah menutup kawasan dan mematikan semua menara sinyal.

**Pemain** adalah relawan tim survei sipil. Helikopternya jatuh di lapangan kosong di tengah hutan. Yang selamat hanya satu genset rusak, satu meja kerja, dan satu radio setengah hidup.

**Radio Sari**, suara operator pusat evakuasi, memandu cerita lewat siaran harian. Sisa kisah terungkap lewat rekaman suara, catatan, dan brankas zona serta bos.

**Lima babak**

1. **Hari 1–10, Terdampar:** bertahan, perbaiki genset. Radio menangkap sinyal: evakuasi hanya datang di Hari 100.
2. **Hari 11–35, Jejak Verdant:** pos ranger, klinik desa, dan tambang membuka fakta Proyek Akar.
3. **Hari 36–65, Hutan Bangkit:** sulur makin agresif, infeksi menyebar ke danau dan gunung.
4. **Hari 66–90, Protokol Api:** terungkap bahwa setelah Hari 100 pemerintah akan membakar seluruh zona beserta isinya. Dua jalan keluar terbuka.
5. **Hari 91–100, Malam Terakhir:** kabur atau menetap di tengah serbuan terbesar.

## 3. Objektif Kabur Step-by-Step

Semua langkah tampil di menu **Objektif** dengan penanda arah di kompas. Kolom Hari adalah perkiraan pada multiplier ×1. Dengan Multiplier Hari (bagian 5) langkah-langkah ini tercapai dalam lebih sedikit malam.

| Langkah | Hari | Objektif | Hasil |
| --- | --- | --- | --- |
| 1 | 1–3 | Kumpulkan kayu dan batu, perbaiki genset (Lv1), nyalakan lampu base sebelum malam pertama | Zona Aman aktif, tutorial selesai |
| 2 | 3–10 | Buka Brankas Zona 1 (Kamp Penebang), ambil Inti Daya dan Kapasitor Radio | Radio menyala: Sinyal Evakuasi Hari 100. Genset Lv2 |
| 3 | 10–35 | Genset Lv3–Lv5, buka Brankas Zona 2–4 | Peta 500–700, blueprint senjata modern |
| 4 | 35–60 | Genset Lv6–Lv7, buka Brankas Zona 5–6, kumpulkan 3 Fragmen Peta Helipad dari Brankas Zona 4–6 | Lokasi Helipad terungkap di tepi peta |
| 5 | 60–80 | Buka Brankas Zona 7, genset Lv8, bangun jalur aman ke Helipad | Seluruh peta 1000×1000 terbuka |
| 6 | 80–90 | Kalahkan Bos 1 (Komandan Karantina) | Kode Evakuasi dan Kunci Helipad |
| 7 | 90–99 | Bangun Mercusuar Sinyal di Helipad, nyalakan, bertahan dari 3 Serbuan Sinyal | Evakuasi terkonfirmasi |
| 8 | 100 | Bunuh semua musuh di Malam Terakhir sambil menahan landasan, lalu pilih ending saat fajar | Ending A atau B |

## 4. Dua Ending

Pilihan dibuat di Hari 100 lewat terminal. Radio Sari menjelaskan konsekuensinya sejak Hari 90.

**Ending A: Evakuasi (Kabur).** Syarat: Mercusuar aktif dan Kode Evakuasi. Tahan landasan dari **Malam Terakhir** (Bloodmoon hanya jika roll 10% kena): bunuh semua musuhnya, lalu helikopter mendarat saat fajar dan pemain naik. Bonus 2 Chest Diamond di titik ending (6 diamond, aturan bagian 12) dan akses **Seed Terkunci** (ulang dunia yang sama dengan tantangan lebih berat). Epilog: pemain melihat hutan terbakar dari udara.

**Ending B: Menetap (Penjaga Rimba).** Syarat: kalahkan Bos 2 (Induk Sulur) di Fasilitas Akar untuk mendapat **Kode Pembatalan Protokol Api**, lalu masukkan di Terminal Base. Api batal, hutan tenang, base menjadi pemukiman. Bonus 2 Chest Diamond di titik ending (6 diamond, aturan bagian 12) dan lanjut ke **Mode Penjaga (Hari 101+)**: tanpa batas hari, serangan terus naik, NPC penyintas berdatangan, ada peringkat Penjaga.

**Aturan multiplayer:** tiap pemain memilih sendiri. Pemain yang menetap tanpa Kode Pembatalan gugur oleh Protokol Api (ending buruk “Abu”). Pemain yang tidak memilih sampai akhir Hari 100 dianggap menetap.

**Ending rahasia (opsional):** *Simbiosis*, menyuntik diri dengan serum Dr. Halim: kroco tidak menyerang di siang hari, tetapi evakuasi tertutup selamanya.

## 5. Siklus Harian, Malam, dan Multiplier Hari

- **Fajar:** pagi datang setelah musuh terakhir mati, dan Hari naik sesuai Multiplier Hari. Lakukan *Panen Fajar*: ambil drop Sisa Malam di sekitar base, perbaiki pagar, isi bensin genset. Peluang Bloodmoon di-roll sekarang dan peringatannya muncul (bagian 9). Setelah tiap 5 malam dibersihkan, Jatuhan Logistik juga turun sekarang (bagian 12).
- **Siang (6 menit):** jelajah zona, kumpulkan bahan, buka peti dan Brankas Zona, buru bos, crafting.
- **Senja:** sirene genset berbunyi, pemain kembali ke base dan memasang pertahanan.
- **Malam (tanpa batas waktu):** objektifnya membunuh semua musuh jatah malam itu, dan begitu musuh terakhir mati pagi langsung tiba. Musuh menyerbu per gelombang, menargetkan genset, pemain, dan sumber suara. Berburu di luar saat malam berisiko tinggi, tetapi drop bahan langkanya lebih besar.

**Statistik:** Lapar, Haus, Stamina, Suhu (malam dingin), dan **Infeksi** (naik di Kabut Spora). Mati menjatuhkan item di Kantong Jenazah, pemain respawn di base setelah 30 detik, rekan bisa me-revive.

### Malam: Bunuh Semua Musuh

Malam **tidak punya batas waktu**. Objektifnya satu: bunuh semua musuh jatah malam itu. Begitu musuh terakhir mati, pagi tiba.

- HUD menampilkan **Sisa Musuh X/Y** dan nomor gelombang.
- Saat sisa 5 musuh atau kurang, mereka ditandai di kompas supaya tidak ada yang bersembunyi.
- Musuh malam tidak bisa kabur dan tidak dihapus sebelum mati. Musuh yang tersangkut lebih dari 20 detik dipindah ke titik spawn dekat base.
- **Semua mati bersamaan:** tidak ada penalti. Semua pemain respawn di base setelah 30 detik dan malam berlanjut dengan sisa musuh yang sama.
- Tanpa timer, tekanan datang dari Lapar, Haus, Suhu, Infeksi, dan jumlah amunisi.

### Multiplier Hari (maks ×11)

Setiap pagi Hari naik sebanyak **Multiplier Hari**, bukan selalu +1. Rumusnya: 1 (dasar) + Objektif (maks 4) + Kasur (maks 2) + Mesin Hari (maks 4) = **maks ×11**. Contoh: dengan ×11, Hari 12 menjadi Hari 23 setelah satu malam dibersihkan.

| Sumber | Maks | Cara mendapat |
| --- | --- | --- |
| Dasar | +1 | Selalu ada setiap malam yang dibersihkan |
| Objektif Harian | +4 | 4 objektif acak tiap pagi (2 siang, 2 malam), tiap yang selesai +1. Contoh: bakar 1 Sarang Sulur, kumpulkan 30 Kayu, genset tetap di atas 50% HP semalam, tidak ada pemain mati semalam |
| Kasur | +2 | Kasur Jerami +1 (genset Lv3), Kasur Nyaman +2 (genset Lv5). Semua pemain aktif harus tidur di kasur saat siang masih ada, lalu siang langsung berakhir |
| Mesin Hari | +4 | Mk1 sampai Mk4, tiap tingkat +1, dibuka genset Lv4 sampai Lv7. Butuh listrik genset dan bensin tiap malam (5, 10, 15, 20) |
| **Total** | **×11** |  |

**Mesin Hari** adalah perangkat sisa Verdant yang menyinkronkan siklus Sulur, dirakit bertahap dari Besi dan Elektronik. Jika genset hancur semalam, bonusnya hangus malam itu.

**Aturan multiplier**

- **Batas Multiplier:** sebelum senja, pemain (suara mayoritas) bisa memasang batas ×1 sampai ×11 di Terminal Base, jadi percepatan bersifat opsional.
- **Risiko:** rumus musuh memakai Hari saat senja, jadi lompatan Hari membuat malam berikutnya lebih berat. Percepat bila base sudah siap.
- **Cerita tidak terlewat:** peristiwa dan siaran Radio Sari yang terlewati lompatan dipicu berurutan di pagi berikutnya.
- **Hari 100 ke atas:** Hari tidak dibatasi 100 dan terus naik. Malam Terakhir dimainkan pada malam pertama saat Hari sudah 100 atau lebih (lompatan boleh melewati 100). Pemain yang menetap lanjut ke Hari 101+ (Mode Penjaga).
- **Bloodmoon:** dilempar sekali per pagi, bukan per Hari yang dilompati.
- **Durasi:** 100 hari butuh 10 sampai 100 malam, tergantung rata-rata multiplier.

## 6. Base dan Genset

**Base awal:** lapangan kosong 60×60 stud di pusat peta. Meja Kerja (crafting table) di tengah, genset di sebelahnya. Tidak ada tembok. Pemain membangun sendiri: pagar, tembok, menara jaga, perangkap, turret.

**Genset** adalah sumber listrik sekaligus penentu progres. Butuh bensin. Menyala berarti lampu base, pagar listrik, turret, dan **Zona Aman** (kabut spora tidak masuk). Musuh menyerang genset di malam hari. Jika HP-nya habis, listrik padam dan turret mati, tetapi bisa diperbaiki (bukan game over).

| Lv | Peta terbuka | Syarat naik | Fitur baru |
| --- | --- | --- | --- |
| 1 | 300×300 | Awal: 3 Bensin, 2 Kabel | Lampu base, Meja Kerja, Zona Aman r35 |
| 2 | 400×400 | Inti Daya Zona 1, 20 Besi, 10 Kabel | Bengkel, Pagar Listrik |
| 3 | 500×500 | Inti Daya Zona 2, 40 Besi, 20 Bensin | Turret, Kasur Jerami |
| 4 | 600×600 | Inti Daya Zona 3, 15 Elektronik | Pandai Besi, Lab Amunisi, Mesin Hari Mk1 |
| 5 | 700×700 | Inti Daya Zona 4, 30 Elektronik, 30 Bensin | Radar (musuh di minimap), Kasur Nyaman, Mesin Hari Mk2 |
| 6 | 800×800 | Inti Daya Zona 5, 60 Besi, 20 Elektronik | Lampu Sorot, Menara Jaga, Mesin Hari Mk3 |
| 7 | 900×900 | Inti Daya Zona 6, 40 Elektronik, 50 Bensin | Pembersih Kabut (Zona Aman r80), Mesin Hari Mk4 |
| 8 | 1000×1000 | Inti Daya Zona 7, 80 Besi, 60 Elektronik | Bisa membangun Mercusuar Sinyal |

**Momen naik level:** layar bergetar, genset meraung, dinding awan mundur perlahan, notifikasi “Sektor Terbuka”, sel baru dibangun di balik awan.

## 7. Dunia Random Seed

**Cara kerja**

1. Saat Run dibuat, server mengambil **seed** (acak, atau diketik pemain, misalnya 48213). Seed sama menghasilkan dunia sama.
2. Dari seed dibuat **Blueprint** seluruh peta 1000×1000 berupa data saja, tanpa objek: ketinggian, kelembapan, tingkat infeksi, lokasi zona, jalan, sarang, lokasi Zona Kunci, bos, brankas, dan Titik Jatuhan Logistik (lahan terbuka).
3. Dunia dibagi **sel 50×50 stud**. Sel baru dibangun saat sudah terbuka oleh genset dan pemain mendekat.
4. **Validator** memastikan semua Zona Kunci, bos, dan Helipad bisa dijangkau dari base dan bahan penting cukup, serta ada minimal 1 Titik Jatuhan Logistik yang sah dan terjangkau di area yang sudah terbuka. Jika gagal, seed diacak ulang otomatis.

**Biome dan zona yang cocok**

| Biome | Zona yang boleh muncul |
| --- | --- |
| Hutan Pinus Padat | Pos Ranger, Perkemahan, Kamp Penebang, Pondok Pemburu |
| Dataran dan Lembah | Desa (rumah, ladang, lumbung), Kota Kecil Tua dengan jalan raya, Klinik Desa |
| Pegunungan dan Tebing | Tambang, Pos Radar, Gua, jalan serpentin |
| Rawa dan Danau | Dermaga, Rumah Panggung, Stasiun Pompa |
| Kawasan Infeksi (ring luar) | Lab Verdant, Pos Karantina, Fasilitas Akar, Sarang Sulur |

**Ukuran zona** acak: Kecil 100×100, Sedang 200×200, Besar 300×300. Opsi **Mode Ribuan** (500–2000 stud) untuk dunia lebih besar. Penempatan zona mengikuti aturan kemiringan, jarak dari air, tingkat infeksi, dan jarak minimum antar zona. Jalan menghubungkan semua zona. Karena dibangun per sel, zona besar boleh melewati batas peta: bagian yang terbuka dibangun, sisanya menunggu di balik dinding awan.

**Kuota tiap level baru:** minimal 1 sumber makanan, 1 sumber besi, 1 pos senjata, dan lokasi Zona Kunci atau bos terkait. Mulai Lv5 ditambah minimal 1 node Kristal Sulur (tambang atau gua) yang bisa dijangkau.

## 8. Crafting dan Senjata

**Stasiun:** Meja Kerja (awal), Bengkel (Lv2), Pandai Besi dan Lab Amunisi (Lv4). Blueprint didapat dari bos, brankas, dan peti. Item temuan bisa dibongkar jadi bahan.

**Bahan:** Kayu, Batu, Serat, Kain, Besi, Kabel, Elektronik, Bensin, Arang, Belerang, Kalium Nitrat, Selongsong, Getah Sulur, Daging, Air, Tanaman Obat, **Kristal Sulur**, **Darah Bulan**.

**Kristal Sulur** adalah bahan langka: ditambang dari node kristal di Tambang, Gua, dan Fasilitas Akar, ditemukan di Brankas Zona 5 (5 buah), dijatuhkan Elit T5 (peluang 15%), serta ada di Kotak Militer. Dipakai untuk Senapan Runduk dan Roket. **Darah Bulan** hanya didapat saat Bloodmoon (bagian 9).

### Peralatan dan Senjata Dasar

| Item | Bahan | Stasiun |
| --- | --- | --- |
| Kapak Batu | 3 Kayu, 2 Batu, 1 Serat | Meja Kerja |
| Busur dan 5 Panah | 4 Kayu, 3 Serat, 2 Batu | Meja Kerja |
| Molotov | 1 Botol, 1 Bensin, 1 Kain | Meja Kerja |
| Parang Besi | 3 Besi, 1 Kayu | Bengkel |
| Crossbow dan 5 Baut | 5 Besi, 3 Kayu, 2 Serat | Bengkel |
| Perangkap Beruang | 4 Besi, 2 Serat | Bengkel |
| Turret Otomatis | 10 Besi, 5 Kabel, 1 Motor, genset Lv3 | Bengkel |
| Penawar Spora | 2 Tanaman Obat, 1 Air Bersih | Meja Kerja |

**Senjata lain:** melee (Kapak Batu, Parang, Palu Godam, Katana), senyap jarak jauh (Ketapel, Busur, Crossbow), eksplosif (Molotov, Granat, Bom Pipa), jebakan (Perangkap Beruang, Paku Kayu, Ranjau, Pagar Listrik, Turret). Senjata punya daya tahan dan diperbaiki di Bengkel.

### Senjata Api

Semua senjata api memakai hitscan (bagian 13). Kolom **Suara** menentukan jarak musuh mendengar tembakan: Sedang 60 stud, Keras 100 stud, Sangat keras 150 stud. Pemain yang menembak di malam hari menarik gerombolan, jadi pilihan senjata ikut menentukan gaya bertahan.

| Senjata | Ammo | Magasin | Ciri | Suara |
| --- | --- | --- | --- | --- |
| Pistol | Peluru Pistol | 12 | Andalan awal, stabil, damage kecil | Sedang |
| Shotgun Pump | Peluru Shotgun | 6 | 6 pelet, sangat kuat jarak dekat, reload per butir | Keras |
| SMG Kompak | Peluru Pistol | 30 | Tembak cepat, recoil kecil, cocok membersihkan kroco | Sedang |
| Senapan Buru | Peluru 7,62 | 5 | Bolt-action, satu tembakan kuat dan akurat | Keras |
| M4 Karabin | Peluru 5,56 | 30 | Serbaguna: semi dan otomatis, recoil kecil | Keras |
| AK-47 | Peluru 7,62 | 30 | Damage tinggi per peluru, recoil besar, daya tahan paling awet | Sangat keras |
| Shotgun Otomatis | Peluru Shotgun | 12 | Semi-otomatis, pembersih gerombolan jarak dekat | Sangat keras |
| Senapan Runduk | Peluru Kaliber Berat | 5 | Satu tembakan, menembus 2 musuh, bonus headshot besar | Sangat keras |
| Senapan Mesin (LMG) | Peluru 7,62 | 60 | Rentetan panjang, laras memanas, gerak lambat saat menembak | Sangat keras |

**Resep senjata api** (semuanya di Pandai Besi dan butuh Blueprint). Brankas Zona memberi 1 senjata dari kolom Muncul dari yang cocok dengan nomor zonanya (acak di antara yang cocok), jadi tiap Run punya senjata andalan yang berbeda.

| Senjata | Bahan | Muncul dari |
| --- | --- | --- |
| Pistol | 6 Besi, 2 Elektronik | Zona 1–2 |
| Shotgun Pump | 8 Besi, 3 Kayu, 2 Elektronik | Zona 2–3 |
| SMG Kompak | 10 Besi, 4 Elektronik | Zona 3–4 |
| Senapan Buru | 8 Besi, 4 Kayu, 3 Elektronik | Zona 3–4, Pondok Pemburu |
| M4 Karabin | 14 Besi, 6 Elektronik | Zona 5–6 |
| AK-47 | 12 Besi, 4 Elektronik, 2 Kayu | Zona 5–6 |
| Shotgun Otomatis | 16 Besi, 8 Elektronik | Zona 6–7 |
| Senapan Runduk | 16 Besi, 8 Elektronik, 1 Kristal Sulur | Zona 6–7 |
| Senapan Mesin (LMG) | 24 Besi, 10 Elektronik | Zona 7, Bos 1 |

### Amunisi

| Item | Bahan | Stasiun |
| --- | --- | --- |
| Mesiu (x10) | 2 Arang, 1 Belerang, 1 Kalium Nitrat | Lab Amunisi |
| Peluru Pistol (x12), untuk Pistol dan SMG | 1 Mesiu, 12 Selongsong, 1 Besi | Lab Amunisi |
| Peluru Shotgun (x6), untuk kedua shotgun | 2 Mesiu, 6 Selongsong, 1 Kain | Lab Amunisi |
| Peluru 5,56 (x15), untuk M4 | 2 Mesiu, 15 Selongsong, 2 Besi | Lab Amunisi |
| Peluru 7,62 (x15), untuk AK-47, Senapan Buru, LMG | 3 Mesiu, 15 Selongsong, 3 Besi | Lab Amunisi |
| Peluru Kaliber Berat (x5), untuk Senapan Runduk | 3 Mesiu, 5 Selongsong, 4 Besi | Lab Amunisi |
| Baut Crossbow (x5) | 2 Besi, 2 Kayu, 1 Serat | Bengkel |

**Peluru Khusus.** Mengubah 10 peluru biasa jenis apa pun (kecuali Baut dan Roket) di Lab Amunisi, tanpa Selongsong baru.

| Peluru Khusus (x10) | Efek | Bahan tambahan |
| --- | --- | --- |
| Peluru Api | Membakar target 5 detik, efek padam saat hujan | 2 Belerang, 1 Bensin |
| Peluru Tembus | Menembus 2 musuh, mengurangi kekebalan depan Bongkah | 2 Besi, 1 Elektronik |
| Peluru Darah Bulan | Damage +50%, kuat melawan Elit dan bos | 1 Darah Bulan |

### Senjata Rahasia: RPG Pemusnah (Bos 1)

Hanya ada 2 bos, dan tiap bos menjatuhkan satu senjata rahasia: RPG Pemusnah (Bos 1) dan Laser Pemangkas (Bos 2).

Peluncur roket milik Komandan Karantina, dibawa untuk membakar Sarang Sulur sebelum Protokol Api. Tidak tercantum di menu Objektif maupun daftar blueprint, jadi pemain menemukannya sebagai kejutan di akhir.

| Aspek | Aturan |
| --- | --- |
| Cara dapat | Jatuh sebagai **Peti Senjata Rahasia** saat Bos 1 (Komandan Karantina) dikalahkan. Pasti jatuh, bukan peluang. Tidak ada di Brankas Zona, peti dunia, Jatuhan Logistik, maupun bos yang respawn |
| Isi peti | Untuk pembuka pertama (1 per Run): RPG Pemusnah, 2 Roket HE, 3 Kristal Sulur. Untuk setiap pemain yang membuka: blueprint 3 jenis Roket |
| Jumlah | 1 RPG per Run. Bisa diberikan antar pemain. Jika pemegangnya mati, RPG ikut jatuh di Kantong Jenazah |
| Senjata | 1 roket per magasin, reload 3,5 detik, bawa maksimal 6 Roket, tanpa daya tahan |
| Suara | Sangat keras, menarik musuh dalam 200 stud |
| Keamanan | Ledakan tidak melukai pemain dan tidak merusak struktur base, hanya mendorong |

**Roket (ammo khusus RPG).** Hanya bisa dibuat, tidak pernah ditemukan di peti atau jatuhan musuh. Dibuat di Lab Amunisi, 20 detik per roket, dan listrik genset harus menyala. Bahannya sengaja mahal dan memakai bahan langka (Kristal Sulur, Darah Bulan), jadi tiap tembakan adalah keputusan. Roket boleh dibuat pemain mana pun lalu diberikan ke pemegang RPG.

| Roket | Efek | Bahan per 1 roket |
| --- | --- | --- |
| Roket HE | Ledakan area radius 10 stud, damage besar ke gerombolan dan bos | 8 Besi, 4 Elektronik, 3 Mesiu, 2 Bensin, 1 Kristal Sulur |
| Roket Api | Ledakan kecil lalu kubangan api 8 detik, membakar Sarang Sulur dalam 1 tembakan, padam saat hujan | 6 Besi, 3 Elektronik, 2 Mesiu, 6 Bensin, 1 Kristal Sulur |
| Roket Darah Bulan | Ledakan radius 14 stud, damage 2× Roket HE, amunisi terkuat di game | 10 Besi, 5 Elektronik, 3 Mesiu, 2 Kristal Sulur, 1 Darah Bulan |

### Senjata Rahasia: Laser Pemangkas (Bos 2)

Prototipe senjata Verdant yang dibuat sebagai pengaman Proyek Akar, ditelan Induk Sulur saat fasilitas jatuh. Seperti RPG, tidak tercantum di menu Objektif maupun daftar blueprint.

| Aspek | Aturan |
| --- | --- |
| Cara dapat | Jatuh sebagai **Peti Senjata Rahasia** saat Bos 2 (Induk Sulur) dikalahkan. Pasti jatuh, bukan peluang. Tidak ada di Brankas Zona, peti dunia, Jatuhan Logistik, maupun bos yang respawn |
| Isi peti | Untuk pembuka pertama (1 per Run): Laser Pemangkas, 3 Sel Daya. Untuk setiap pemain yang membuka: blueprint Sel Daya |
| Jumlah | 1 Laser per Run. Bisa diberikan antar pemain. Jika pemegangnya mati, Laser ikut jatuh di Kantong Jenazah |
| Senjata | Sinar lurus yang menembus hingga 8 musuh. Tanpa peluru dan tanpa daya tahan, memakai meter Energi yang habis setelah ±8 detik menembak terus |
| Isi ulang | Pakai **Sel Daya** (instan), atau berdiri di Zona Aman genset yang menyala (±5 detik) |
| Efek | Damage kecil tiap tick tetapi menusuk satu garis, ×2 melawan Sarang Sulur dan sulur penghalang |
| Suara | Sedang |
| Keamanan | Sinar tidak melukai pemain dan tidak merusak struktur base |

**Sel Daya** dibuat di Lab Amunisi dan listrik genset harus menyala.

| Item | Bahan | Stasiun |
| --- | --- | --- |
| Sel Daya (x3) | 3 Elektronik, 3 Kabel, 1 Bensin | Lab Amunisi |

## 9. Malam, Spawn, dan Bloodmoon

**Rumus jumlah musuh per malam:**

⌈ 8 × (1 + 0.10 × (Hari − 1)) × (1 + 0.25 × (Pemain aktif − 1)) ⌉, lalu ×2 saat Bloodmoon. Hasil ini adalah total musuh satu malam dan tidak punya batas atas. Angka 100 hanya berlaku untuk musuh yang hidup bersamaan (lihat Batas spawn).

Contoh: Hari 1 solo = 8 musuh. Hari 50 solo = 48. Hari 100 solo = 88 (176 jika Bloodmoon). Hari 100 dengan 8 pemain = 240 (480 jika Bloodmoon).

**Batas spawn:** maksimal 100 musuh hidup bersamaan agar ringan (termasuk Bloodmoon). Ini bukan batas jumlah per malam: jatah di atas 100 antre dalam gelombang dan muncul saat jumlah musuh hidup berkurang, jadi jumlah gelombang mengikuti jatah malam. Malam selesai saat seluruh jatah mati. Kesulitan juga naik lewat tier komposisi dan statistik (+1% HP dan +0.5% damage per Hari). Musuh muncul di luar jarak pandang, 60–120 stud dari base atau pemain, dengan animasi muncul yang berbeda tiap jenis (bagian 10).

| Hari | Kroco (T1) | Menengah (T2) | Berat (T3–T4) | Elit (T5) |
| --- | --- | --- | --- | --- |
| 1–10 | 100% | - | - | - |
| 11–25 | 70% | 30% | - | - |
| 26–50 | 40% | 30% | 30% | - |
| 51–75 | 20% | 30% | 40% | 10% |
| 76–100 | 10% | 25% | 45% | 20% |

**Bloodmoon (10% per malam).** Peringatan muncul **di pagi hari yang sama**: saat fajar server melakukan roll 10%. Jika kena, layar menampilkan “PERINGATAN: BULAN DARAH MALAM INI”, Radio Sari bicara, langit pagi memerah, burung berhenti berkicau, dan hitung mundur muncul di HUD. Efek malamnya: musuh ×2 (batas 100 hidup bersamaan tetap berlaku), komposisi naik satu tier, 1 Elit Merah per 20 musuh, kabut dan langit merah, drop bahan langka ×2, serta item eksklusif **Darah Bulan** (bahan peluru dan senjata terbaik). Rekomendasi: aman di Hari 1–3. Peluangnya tetap 10% di semua Hari, termasuk Malam Terakhir.

## 10. Musuh, Zona Kunci, dan Bos

**Musuh**

| Tier | Nama | Mulai hari | Ciri |
| --- | --- | --- | --- |
| T1 | Terinfeksi Pejalan | 1 | Lambat, banyak, melee |
| T1 | Gagak Spora | 1 | Kecil, terbang, menyerbu berkelompok |
| T2 | Pelari | 11 | Cepat, rapuh, mengejar pemain |
| T2 | Serigala Terinfeksi | 14 | Berkelompok, mengepung |
| T3 | Peludah Asam | 26 | Jarak jauh, merusak pagar |
| T3 | Penyergap Pohon | 28 | Bersembunyi di pohon, menyergap |
| T3 | Pelolong | 30 | Menjerit, memanggil gerombolan |
| T4 | Gembung | 35 | Meledak jadi kabut spora |
| T4 | Bongkah | 40 | Tank, kebal dari depan, merobohkan tembok |
| T4 | Pemburu Kabut | 50 | Nyaris tak terlihat, mengincar pemain yang terpisah |
| T5 | Ahli Sulur | 55 | Memanggil kroco dan membuat sulur penghalang |
| T5 | Berserker | 60 | Cepat, mengamuk saat HP rendah |

**Animasi muncul.** Tiap jenis musuh punya animasi muncul sendiri. Selama animasi (1 sampai 2,5 detik, durasi diacak) musuh kebal dan belum menyerang, jadi pemain sempat melihat dan bereaksi. Untuk performa, hanya 5 animasi berat yang berjalan bersamaan, sisanya memakai versi singkat (fade-in). Semua dibuat dari tween dan partikel ringan.

| Musuh | Animasi muncul |
| --- | --- |
| Terinfeksi Pejalan | Merangkak keluar dari tanah, tangan muncul lebih dulu |
| Gagak Spora | Kepompong sulur di pohon meletus, gagak terbang berhamburan |
| Pelari | Melompat dari balik pohon sambil berguling |
| Serigala Terinfeksi | Menerobos keluar dari semak sambil melolong |
| Peludah Asam | Naik dari kubangan lendir hijau yang menggelegak |
| Penyergap Pohon | Menjatuhkan diri dari tajuk pohon |
| Pelolong | Tanah retak, ia berdiri menjerit dan layar bergetar singkat |
| Gembung | Menggembung dari akar sampai membesar seperti balon |
| Bongkah | Merobek tanah dan mendobrak keluar, debu mengepul |
| Pemburu Kabut | Mewujud pelan dari kabut, siluet makin jelas |
| Ahli Sulur | Berputar di pusaran sulur yang menyusut ke tubuhnya |
| Berserker | Memecah kepompong sulur sambil meraung |
| Elit Merah (Bloodmoon) | Disambar petir merah dari langit |

Siang hari musuh jarang, hanya di zona dan **Sarang Sulur**. Sarang yang dibakar mengurangi spawn malam di wilayah sekitarnya.

**Zona Kunci**

Tiap sektor genset Lv1–Lv7 punya satu Zona Kunci yang menyimpan **Brankas Zona** berisi Inti Daya untuk naik level (bagian 12). Ini bukan bos: zona dijaga gerombolan penghuni dan satu Sarang Sulur Besar yang harus dibakar dulu sebelum brankas bisa dibuka. Zona Kunci N ada di area yang terbuka pada genset Lv N.

| # | Zona Kunci | Lokasi | Petunjuk kode dan cerita |
| --- | --- | --- | --- |
| 1 | Kamp Penebang | Hutan pinus | Kode di papan jadwal tebang, rekaman penebang pertama yang terinfeksi |
| 2 | Lembah Berkabut | Lembah | Kode di jurnal ranger yang mengejar kawanan serigala |
| 3 | Rawa | Rawa | Kode di peta penelitian jamur milik ahli botani |
| 4 | Klinik Desa | Dataran | Kode di rekam medis Dr. Halim, awal mula serum |
| 5 | Tambang Gunung | Pegunungan | Kode di buku catatan mandor, kristal mulai tumbuh |
| 6 | Gua | Pegunungan | Kode di dinding gua, jejak peneliti Verdant |
| 7 | Danau Dalam | Danau | Kode di log Stasiun Pompa, bukti kabut racun |

**Bos (hanya 2)**

| # | Bos | Lokasi | Mekanik unik |
| --- | --- | --- | --- |
| 1 | Komandan Karantina | Pos Karantina (ring luar) | Tentara terinfeksi, senapan mesin, bom asap, salvo roket (peluncurnya jatuh sebagai Senjata Rahasia) |
| 2 | Induk Sulur | Fasilitas Akar (jantung hutan) | 3 fase, akar menyerang dari seluruh arena, boss final, menelan prototipe laser Verdant |

Hanya ada 2 bos di seluruh game, keduanya di ring terluar setelah genset Lv8. Pada kill pertama, Bos 1 menjatuhkan Kode Evakuasi dan Peti Senjata Rahasia berisi RPG Pemusnah, Bos 2 menjatuhkan Kode Pembatalan dan Peti Senjata Rahasia berisi Laser Pemangkas (bagian 8). Bos respawn setelah dikalahkan: **Bos 1 setiap 15 menit** (dihitung sejak bos mati, timernya ikut disimpan di data Run) dan **Bos 2 setiap 5 malam** (dihitung per malam yang dibersihkan, bukan per Hari, jadi tidak terpengaruh Multiplier Hari). Bos yang respawn datang sebagai versi lebih lemah dan memunculkan 2 Chest Diamond lagi, tetapi tanpa Peti Senjata Rahasia dan tanpa kode (hanya kill pertama). Chest dari kill sebelumnya hilang saat bosnya respawn. Chest dari respawn adalah chest baru, jadi pemain yang sudah membuka chest kill sebelumnya tetap bisa membuka chest baru ini 1×.

## 11. Class (Dibeli dengan Diamond)

**Diamond** adalah mata uang meta yang permanen di akun. Sumbernya hanya Chest Diamond (Zona Kunci, bos, dan ending), dan diamond diambil satu per satu (bagian 12). Class dibeli sekali di lobi dan dipilih saat memulai Run.

| Class | Harga (diamond) | Pasif | Skill aktif | Kelemahan |
| --- | --- | --- | --- | --- |
| Penyintas | Gratis | Stamina +10% | Perban cepat | Tanpa keunggulan khusus |
| Penebang | 100 | Panen kayu ×2, kapak +30% | Tebasan Putar (area) | Lambat |
| Pemulung | 100 | Loot +25%, tas +5 slot | Pindai Peti (40 stud) | HP kecil |
| Pemburu | 100 | Busur +25%, senyap | Panah Pelacak (tandai musuh) | Lemah jarak dekat |
| Teknisi | 500 | Turret dan pagar listrik −30% biaya, perbaikan 2× | Turret Portabel | Senjata api lemah |
| Medis | 500 | Penawar +50%, revive cepat | Suar Penyembuh (area) | Damage rendah |
| Penembak Jitu | 500 | Headshot +50%, zoom | Tembakan Tembus | Reload lambat |
| Prajurit Karantina | 1000 | HP +30%, senjata api +15% | Tameng Rentetan | Berisik, stamina cepat habis |
| Botanis | 1000 | Kebal Kabut Spora, getah jadi penawar | Sulur Sekutu (tanaman menyerang musuh) | Fisik lemah |
| Bayangan | 1000 | Senyap, serangan dari belakang ×3 | Lenyap di Kabut (6 detik) | HP rendah |

## 12. Hadiah Zona Kunci dan Bos: Brankas, Diamond, Peti Rahasia

### Aturan Semua Chest

Berlaku untuk chest apa pun: peti dunia, Jatuhan Logistik, Brankas Zona, Chest Diamond, dan Peti Senjata Rahasia.

- **Satu kali per pemain.** Tiap chest hanya bisa dibuka 1× oleh tiap pemain. Chest tidak hilang saat satu pemain membukanya: jika Pemain A sudah membuka Chest Diamond bos, Pemain B tetap bisa membukanya selama B belum pernah membukanya.
- **Isi pribadi.** Isi dihitung terpisah untuk tiap pemain, jadi loot tidak bisa direbut rekan.
- **Item misi hanya 1 per Run.** Inti Daya, Kapasitor Radio, Fragmen Peta Helipad, dan senjata rahasia hanya masuk ke pembuka pertama dan boleh diberikan ke rekan.
- **Dicatat per pemain di server** dan ikut tersimpan di data Run (bagian 13 dan 15).

### Diamond

1 **Chest Diamond** berisi 3 diamond.

- **Sumber:** tiap Zona Kunci punya 1 Chest Diamond (3 diamond), tiap bos yang dikalahkan memunculkan 2 Chest Diamond (6 diamond), dan tiap ending memberi 2 Chest Diamond.
- **Diambil satu per satu.** Diamond tidak langsung masuk ke akun. Saat chest dibuka, 3 diamond muncul di sekitar chest dan pemain harus mengklik tiap diamond (1/1) untuk mengambilnya.
- **Pribadi.** Diamond hanya bisa dilihat dan diambil pemilik chest itu. Pemain lain tidak melihat diamond itu sama sekali, dan server menolak klaim dari pemain yang bukan pemiliknya.
- Diamond yang belum diambil tetap menunggu pemiliknya selama Run berjalan.

### Hadiah Zona Kunci

1. **Brankas Zona:** setelah Sarang Sulur Besar di Zona Kunci terbakar, kompas menunjuk ruang tersembunyi di zona itu (ruang bawah tanah, balik panel dinding, dan sejenisnya). Dibuka dengan **kode 3 digit** dari petunjuk di zona itu.
2. **Isi Brankas Zona:** untuk setiap pemain yang membuka: 1 senjata sesuai nomor zona (kolom Muncul dari, bagian 8), amunisi, 1–2 blueprint, dan rekaman cerita. Untuk pembuka pertama (item misi): 1 **Inti Daya** (untuk naik ke genset Lv N+1), Fragmen Peta Helipad (Zona 4–6), dan Kapasitor Radio (Zona 1).
3. **Chest Diamond Zona:** di ruang yang sama ada 1 Chest Diamond tanpa kode (3 diamond).

### Hadiah Bos

1. **Bos mati:** muncul **2 Chest Diamond** (6 diamond bagi tiap pemain yang membuka keduanya), terbuka untuk semua pemain di server.
2. **Hanya pada kill pertama:** muncul juga **Peti Senjata Rahasia** (Bos 1: RPG Pemusnah, Bos 2: Laser Pemangkas, bagian 8). Kode Evakuasi (Bos 1) dan Kode Pembatalan (Bos 2) masuk ke Jurnal semua pemain yang berkontribusi damage, bukan lewat chest.
3. Bos yang respawn mengikuti aturan bagian 10: tiap respawn memunculkan 2 Chest Diamond baru, dan tiap pemain bisa membukanya 1× meski sudah membuka chest dari kill sebelumnya.

**Kotak di dunia:** Kayu (umum), Besi (sedang), Militer (langka, di Pos Karantina dan Lab), Jatuhan Logistik (berisiko, tapi isi terbaik, aturan lengkap di bawah). Isi mengikuti tier area dan nomor hari. Semua kotak ini ikut aturan chest di atas (1× per pemain, isi diacak per pemain).

### Jatuhan Logistik

Supply drop sisa evakuasi Verdant yang dijatuhkan ke hutan. Ini satu-satunya peti dunia yang turun terjadwal dan terlihat dari jauh, jadi pemain memilih: ambil sekarang dengan risiko gerombolan atau tunggu.

| Aspek | Aturan |
| --- | --- |
| Jadwal | Turun saat fajar setelah malam ke-5, ke-10, ke-15, dan seterusnya dibersihkan. Dihitung per malam yang dibersihkan, bukan per Hari, jadi tidak terpengaruh Multiplier Hari. Jatuhan tidak pernah hilang: yang lama tetap di lokasinya dan masih bisa dibuka pemain yang belum membukanya |
| Lokasi | Selalu di lahan terbuka di atas tanah: lapangan, padang rumput, lapangan sekolah atau bola, atau jalan raya lebar. **Tidak pernah di atas bangunan**, atap, atau dek, dan tidak di dalam bangunan, air, lereng curam, Zona Aman base, maupun Zona Kunci. Hanya di area yang sudah dibuka genset, minimal 80 stud dari base |
| Cara memilih titik | Blueprint seed menyimpan kandidat Titik Jatuhan (data saja, bagian 7). Saat Jatuhan turun, server memilih satu kandidat acak yang memenuhi syarat lokasi, lalu memeriksanya dengan raycast dari atas ke bawah: titik hanya sah jika yang tertabrak adalah tanah, bukan Part bangunan. Titik yang gagal diganti kandidat lain (maksimal 10 kali, jika semua gagal dipakai kandidat sah terdekat) |
| Pengumuman | Radio Sari memberi tahu semua pemain. Asap flare terlihat dari jauh dan penanda muncul di kompas dan peta, dan hilang bagi pemain yang sudah membukanya. Penanda dibuat dari data, bukan dari objek, jadi tetap jalan saat chest belum ter-stream |
| Turun | Chest turun dengan parasut dan asap selama ±10 detik (tween dan partikel ringan di klien). Baru bisa dibuka setelah mendarat |
| Risiko | Saat mendarat, suaranya menarik musuh dalam 150 stud dan memunculkan satu gerombolan penjaga kecil: ±25% jatah musuh malam pada Hari itu, komposisi mengikuti tabel tier bagian 9, batas 100 musuh hidup bersamaan tetap berlaku. Gerombolan hanya muncul sekali saat mendarat |
| Aturan chest | Ikut aturan semua chest: 1× per pemain dan isi pribadi. Jatuhan tidak hilang saat satu pemain membukanya |

**Isi (diacak per pemain, jumlah naik mengikuti Hari):**

- 1 senjata api dari kolom Muncul dari (bagian 8), diambil dari zona terbuka tertinggi atau satu zona di bawahnya, beserta amunisinya (±3 magasin).
- 1–2 blueprint yang belum dimiliki pemain.
- Bahan langka dalam jumlah besar: Besi, Elektronik, Bensin. Kristal Sulur (1–2) mulai genset Lv5.
- Penawar Spora.

**Tidak berisi:** item misi (Inti Daya, Kapasitor Radio, Fragmen Peta Helipad), Peti Senjata Rahasia (RPG dan Laser), Darah Bulan, dan diamond. Diamond tetap hanya dari Chest Diamond (bagian 11).

## 13. Optimasi Anti-Lag

**Prinsip utama: bagian peta yang belum terbuka tidak pernah dibuat.** Bukan sekadar disembunyikan.

1. **Pembangunan malas per sel.** Hanya sel yang sudah terbuka dan dekat pemain yang dibangun. Sel jauh dikembalikan ke pool. Pembangunan dibatasi ±3 ms per frame lewat antrean, jadi tidak ada freeze saat peta terbuka.
2. **Streaming Roblox.** Aktifkan StreamingEnabled dengan StreamingTargetRadius ±350 stud dan StreamingMinRadius kecil. Objek penting (genset, meja kerja, bos) diset ModelStreamingMode Persistent. Objek jauh otomatis hilang dari klien.
3. **Kabut sebagai penutup render.** Atmosphere dan kabut menutup jarak pandang ±300 stud, sehingga pop-in tak terlihat dan suasana makin seram.
4. **Dinding awan putih.** Cincin awan (mesh dan partikel) di tepi peta yang terbuka, dirender di klien hanya saat pemain dalam 200 stud dari batas, ditambah dinding collision tak kasatmata agar tak bisa keluar. Saat genset naik level, dinding mundur lewat tween sementara sel baru dibangun di baliknya.
5. **AI musuh berjenjang.** Dekat (<80 stud): AI dan animasi penuh. Menengah (80–200): gerak lurus ke target tanpa pathfinding. Jauh (>200 stud dari pemain mana pun): musuh siang dibekukan lalu dikembalikan ke pool, sedangkan musuh malam tidak pernah dihapus sebelum mati (yang tersangkut lebih dari 20 detik dipindah ke titik spawn dekat base). AI diperbarui ±10 kali per detik dan diacak antar musuh, target dicari lewat spatial grid, pathfinding dibatasi anggaran per detik.
6. **Anggaran spawn.** Plafon musuh hidup, antrean gelombang, spawn maksimal 3 per detik, pooling untuk musuh, peluru, dan angka damage. Jatah malam mengikuti rumus bagian 9 tanpa batas atas, tetapi hanya 100 musuh hidup bersamaan dan hanya 5 animasi muncul berat sekaligus.
7. **Tempur ringan.** Peluru hitscan (raycast) diverifikasi server, efek visual dibuat di klien, partikel dan suara serentak dibatasi. Shotgun memakai 6 raycast per tembakan dan laju tembak semua senjata divalidasi server. Laser Pemangkas memakai satu raycast tembus (maksimal 8 target) tiap 0,1 detik, dan sinar visualnya dibuat di klien. Roket adalah satu-satunya proyektil fisik: digerakkan skrip lurus (tanpa physics), maksimal 6 aktif bersamaan di server, dan ledakannya dihitung lewat pengecekan area dengan spatial grid. Bila memakai Explosion bawaan Roblox, DestroyJointRadiusPercent diset 0 agar struktur base tidak hancur.
8. **Aturan aset.** MeshPart low-poly, Anchored bila statis, CanCollide, CanTouch, dan CanQuery dimatikan untuk dedaunan dan dekorasi, tanpa Union, shadow dimatikan untuk benda kecil, satu skrip pengatur pusat (bukan ribuan skrip kecil).
9. **Penjaga kualitas otomatis.** Jika FPS klien turun atau Heartbeat server naik, game menurunkan kepadatan dedaunan, partikel, dan frekuensi AI bertahap. Ada profil khusus HP.
10. **Simpan murah.** Yang disimpan hanya seed dan perubahan (struktur pemain, bos mati dan timer respawnnya, peti yang sudah dibuka tiap pemain, Jatuhan Logistik yang masih ada), bukan seluruh dunia.
11. **Diamond pribadi.** Diamond dibuat sebagai visual di klien pemilik saja (bukan Part di workspace), jadi tidak terkirim ke pemain lain dan tidak menambah beban server. Server hanya menyimpan daftar diamond per pemain.

| Target performa | Nilai |
| --- | --- |
| FPS PC / HP menengah | 60 / ≥30 |
| Part terlihat di layar | < 15.000 |
| Musuh hidup bersamaan | ≤ 100 (jatah malam tanpa batas atas) |
| Heartbeat server rata-rata | < 12 ms |
| Waktu muat awal Run | < 15 detik |

## 14. Fitur Seru Tambahan

- **Kabut Spora dan meter Infeksi:** di luar Zona Aman saat malam, meter naik. Penuh = halusinasi musuh palsu lalu HP terkuras. Sembuh dengan Penawar atau Botanis.
- **Sistem suara:** tembakan (jangkauan sesuai kolom Suara tiap senjata, bagian 8), genset, palu, dan api menarik musuh. Busur, Crossbow, dan jebakan senyap, hujan menyamarkan suara.
- **Jatuhan Logistik:** supply drop tiap 5 malam di lapangan terbuka (tidak pernah di atas bangunan), berisik dan menarik gerombolan, isinya bagus (aturan lengkap di bagian 12).
- **Pedagang Kabut:** NPC misterius muncul di senja tiap ±7 hari, menukar bahan langka dengan blueprint, lenyap sebelum tengah malam.
- **Cuaca dan event:** hujan (api padam), badai petir (listrik genset tidak stabil), kabut tebal (Pemburu Kabut aktif lebih awal).
- **Teman Anjing “Ranger”:** diselamatkan dari kandang Pos Ranger, mengendus peti dan memperingatkan musuh.
- **Jurnal dan Peta Penyintas:** peta terisi otomatis, catatan cerita terkumpul.
- **Mode tambahan:** Hardcore (mati = Run berakhir, diamond ×2), Tanpa Senjata Api (RPG dan Laser ikut dinonaktifkan), Speedrun 50 Hari, Seed Harian.
- **Pencapaian:** Hari 100 tanpa mati, Pembakar Sarang, Bloodmoon ×3 tanpa kehilangan genset.

## 15. Sistem Teknis

**Modul Luau:** WorldSeedService, CellStreamer, DayNightService, SpawnDirector, EnemyAI, GensetService, CraftingService, WeaponService (senjata, amunisi, proyektil roket, sinar laser), ClassService, ObjectiveService, SaveService.

**Simpan data (DataStore):** profil akun (diamond, class dimiliki, statistik, pencapaian) dan data Run (seed, hari, level genset, langkah objektif, bos yang dikalahkan dan timer respawnnya, peti yang sudah dibuka tiap pemain, Jatuhan Logistik yang masih ada dan hitungan malamnya, struktur base terkompresi, inventori).

**Multiplayer:** 1–12 pemain per server. Run disimpan di server privat berkode agar bisa dilanjutkan. Pemain boleh masuk dan keluar, jumlah musuh mengikuti pemain aktif.

**Keamanan:** server memegang otoritas atas damage, crafting, diamond, dan pembelian class. RemoteEvent dibatasi laju, jarak dan waktu divalidasi. Buka chest dan klik diamond dikirim klien sebagai permintaan, lalu server memeriksa pemilik, jarak, dan status buka sebelum memberi diamond.

## 16. Roadmap dan Angka yang Bisa Diubah

1. **Prototipe:** base, genset Lv1–2, siklus hari-malam, 3 musuh, crafting dasar, 1 Zona Kunci, 1 bos.
2. **Dunia:** seed, biome, sel streaming, dinding awan, validator.
3. **Progres:** genset Lv1–8, Zona Kunci 1–7, brankas, diamond, class.
4. **Konten:** semua musuh, kedua bos, cerita, objektif, dua ending.
5. **Polish:** optimasi di HP, balancing, audio, UI, playtest.

**Angka awal yang bisa diubah:** durasi hari, 8 musuh dasar, +10% per hari, +25% per pemain, batas musuh hidup bersamaan 100 (jatah malam tanpa batas atas), batas Multiplier Hari ×11 (objektif 4, kasur 2, Mesin Hari 4), peluang Bloodmoon 10%, harga class, ukuran peta per level, isi tiap Chest Diamond, jeda respawn bos (15 menit dan 5 malam), jeda Jatuhan Logistik (5 malam) beserta isi dan jumlah gerombolan penjaganya, bahan tiap senjata dan peluru, harga tiga jenis Roket, radius dan damage RPG, batas bawa 6 Roket, damage dan durasi energi Laser.
