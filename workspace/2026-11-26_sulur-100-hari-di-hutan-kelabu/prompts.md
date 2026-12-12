# SULUR: 100 Hari di Hutan Kelabu · Daftar Prompt Google Flow

Semua prompt memakai format caption pendek di bawah 25 kata tanpa kata gaya/kualitas/pencahayaan (`simple-image-prompts`), dikirim dalam satu batch bernomor (maksimal 24 item per pesan di Google Flow).

## Pesan Batch 1 (21 gambar: karakter, musuh, bos, properti utama, ikon & thumbnail)

```text
Hasilkan 21 gambar, satu gambar per nomor, dengan urutan persis berikut.
Image 1: karakter roblox r15 relawan survei, jaket lapangan oranye kelabu, ransel kecil. tampak depan, pose T, latar abu-abu terang.
Image 2: anjing gembala cokelat kelabu memakai syal oranye survei. berdiri empat kaki, tampak samping, latar abu-abu terang.
Image 3: karakter roblox r15 pedagang misterius berjas hujan gelap berkerudung, memegang lentera hijau. tampak depan, pose T, latar abu-abu terang.
Image 4: karakter roblox r15 terinfeksi pejalan, pakaian sobek kelabu, sulur hijau tumbuh di bahu. tampak depan, pose T, latar abu-abu terang.
Image 5: gagak hitam bermata hijau spora dengan akar berduri di sayap. tampak depan, sayap terbuka, latar abu-abu terang.
Image 6: karakter roblox r15 makhluk kurus cepat, kulit pucat keabu-abuan, sulur hijau melilit kaki. tampak depan, pose T, latar abu-abu terang.
Image 7: serigala kelabu kurus bermata hijau menyala, duri akar di punggung. berdiri empat kaki, tampak samping, latar abu-abu terang.
Image 8: karakter roblox r15 makhluk bungkuk berkulit hijau kelabu, kantung lendir neon di leher. tampak depan, pose T, latar abu-abu terang.
Image 9: karakter roblox r15 tubuh menggelembung transparan berisi spora hijau menyala, akar di kaki. tampak depan, pose T, latar abu-abu terang.
Image 10: monster raksasa roblox berbalut kulit kayu batu tebal dan akar besar di dada. tampak depan, pose T, latar abu-abu terang.
Image 11: karakter roblox r15 ramping abu-abu pucat setengah tembus pandang, cakar panjang. tampak depan, pose T, latar abu-abu terang.
Image 12: karakter roblox r15 bertudung jubah akar hidup, membawa tongkat sulur berduri hijau. tampak depan, pose T, latar abu-abu terang.
Image 13: karakter roblox r15 berotot besar terlilit sulur merah gelap, dua tanduk akar. tampak depan, pose T, latar abu-abu terang.
Image 14: boss karakter roblox r15 komandan karantina, baju zirah militer hijau retak, helm visor pecah. tampak depan, pose T, latar abu-abu terang.
Image 15: boss monster tumbuhan raksasa tumpukan akar tebal dan bunga spora besar bermata hijau. tampak depan, latar abu-abu terang.
Image 16: genset listrik industri kuning kelabu berkarat dengan lampu sorot atas dan tangki bensin. tampak tiga perempat, latar abu-abu terang.
Image 17: peluncur roket militer hijau tua laras tunggal tebal dengan pegangan oranye. tampak samping, latar abu-abu terang.
Image 18: senapan energi prototipe putih abu-abu dengan tabung kristal hijau menyala. tampak samping, latar abu-abu terang.
Image 19: peti suplai logam militer putih oranye berparasut terbuka sedikit dengan asap suar hijau. tampak tiga perempat, latar abu-abu terang.
Image 20: karakter roblox r15 menyalakan genset kuning di hutan kelabu berkabut, makhluk sulur hijau di belakang. di tengah lingkaran.
Image 21: tim pemain roblox r15 bertahan di balik pagar kayu dan turret malam hari melawan gelombang makhluk sulur di kabut.
```

## Pemetaan Berkas Keluaran Batch 1

- `Image 1` → `visuals/penyintas/penyintas-front-tpose.png`
- `Image 2` → `visuals/anjing-ranger/anjing-ranger-front.png`
- `Image 3` → `visuals/pedagang-kabut/pedagang-kabut-front-tpose.png`
- `Image 4` → `visuals/terinfeksi-pejalan/terinfeksi-pejalan-front-tpose.png`
- `Image 5` → `visuals/gagak-spora/gagak-spora-front-tpose.png`
- `Image 6` → `visuals/pelari/pelari-front-tpose.png`
- `Image 7` → `visuals/serigala-terinfeksi/serigala-terinfeksi-front.png`
- `Image 8` → `visuals/peludah-asam/peludah-asam-front-tpose.png`
- `Image 9` → `visuals/gembung/gembung-front-tpose.png`
- `Image 10` → `visuals/bongkah/bongkah-front-tpose.png`
- `Image 11` → `visuals/pemburu-kabut/pemburu-kabut-front-tpose.png`
- `Image 12` → `visuals/ahli-sulur/ahli-sulur-front-tpose.png`
- `Image 13` → `visuals/berserker/berserker-front-tpose.png`
- `Image 14` → `visuals/komandan-karantina/komandan-karantina-front-tpose.png`
- `Image 15` → `visuals/induk-sulur/induk-sulur-front.png`
- `Image 16` → `visuals/genset-base/genset-base-ref.png`
- `Image 17` → `visuals/rpg-pemusnah/rpg-pemusnah-ref.png`
- `Image 18` → `visuals/laser-pemangkas/laser-pemangkas-ref.png`
- `Image 19` → `visuals/jatuhan-logistik/jatuhan-logistik-ref.png`
- `Image 20` → `visuals/release/game-icon.png`
- `Image 21` → `visuals/release/thumb-1.png`

## Pesan Batch 2 (23 gambar: 2 musuh baru + 3 sudut tambahan untuk 7 model detail Hyper3D dengan referensi Batch 1)

Lampirkan 7 berkas referensi terverifikasi dari Batch 1 saat mengirim pesan ini: `penyintas-front-tpose.png`, `anjing-ranger-front.png`, `bongkah-front-tpose.png`, `ahli-sulur-front-tpose.png`, `berserker-front-tpose.png`, `komandan-karantina-front-tpose.png`, `induk-sulur-front.png`.

```text
Hasilkan 23 gambar, satu gambar per nomor, dengan urutan persis berikut.
Image 22: karakter roblox r15 makhluk berkamuflase sulur pohon, kulit kayu hijau kelabu, cangkang sulur di punggung. tampak depan, pose T, latar abu-abu terang.
Image 23: karakter roblox r15 makhluk mulut lebar menganga penuh gigi jarum, sulur tipis di leher. tampak depan, pose T, latar abu-abu terang.
Image 24 — reference penyintas-front-tpose.png: gambar yang sama, tampak belakang, pose T, latar abu-abu terang.
Image 25 — reference penyintas-front-tpose.png: gambar yang sama, tampak kiri, pose T, latar abu-abu terang.
Image 26 — reference penyintas-front-tpose.png: gambar yang sama, tampak kanan, pose T, latar abu-abu terang.
Image 27 — reference anjing-ranger-front.png: gambar yang sama, berdiri empat kaki, tampak depan lurus, latar abu-abu terang.
Image 28 — reference anjing-ranger-front.png: gambar yang sama, berdiri empat kaki, tampak belakang, latar abu-abu terang.
Image 29 — reference anjing-ranger-front.png: gambar yang sama, berdiri empat kaki, tampak kiri, latar abu-abu terang.
Image 30 — reference bongkah-front-tpose.png: gambar yang sama, tampak belakang, pose T, latar abu-abu terang.
Image 31 — reference bongkah-front-tpose.png: gambar yang sama, tampak kiri, pose T, latar abu-abu terang.
Image 32 — reference bongkah-front-tpose.png: gambar yang sama, tampak kanan, pose T, latar abu-abu terang.
Image 33 — reference ahli-sulur-front-tpose.png: gambar yang sama, tampak belakang, pose T, latar abu-abu terang.
Image 34 — reference ahli-sulur-front-tpose.png: gambar yang sama, tampak kiri, pose T, latar abu-abu terang.
Image 35 — reference ahli-sulur-front-tpose.png: gambar yang sama, tampak kanan, pose T, latar abu-abu terang.
Image 36 — reference berserker-front-tpose.png: gambar yang sama, tampak belakang, pose T, latar abu-abu terang.
Image 37 — reference berserker-front-tpose.png: gambar yang sama, tampak kiri, pose T, latar abu-abu terang.
Image 38 — reference berserker-front-tpose.png: gambar yang sama, tampak kanan, pose T, latar abu-abu terang.
Image 39 — reference komandan-karantina-front-tpose.png: gambar yang sama, tampak belakang, pose T, latar abu-abu terang.
Image 40 — reference komandan-karantina-front-tpose.png: gambar yang sama, tampak kiri, pose T, latar abu-abu terang.
Image 41 — reference komandan-karantina-front-tpose.png: gambar yang sama, tampak kanan, pose T, latar abu-abu terang.
Image 42 — reference induk-sulur-front.png: gambar yang sama, tampak belakang, latar abu-abu terang.
Image 43 — reference induk-sulur-front.png: gambar yang sama, tampak kiri, latar abu-abu terang.
Image 44 — reference induk-sulur-front.png: gambar yang sama, tampak kanan, latar abu-abu terang.
```

## Pemetaan Berkas Keluaran Batch 2

- `Image 22` → `visuals/penyergap-pohon/penyergap-pohon-front-tpose.png`
- `Image 23` → `visuals/pelolong/pelolong-front-tpose.png`
- `Image 24` → `visuals/penyintas/penyintas-back.png`
- `Image 25` → `visuals/penyintas/penyintas-left.png`
- `Image 26` → `visuals/penyintas/penyintas-right.png`
- `Image 27` → `visuals/anjing-ranger/anjing-ranger-headon.png`
- `Image 28` → `visuals/anjing-ranger/anjing-ranger-back.png`
- `Image 29` → `visuals/anjing-ranger/anjing-ranger-left.png`
- `Image 30` → `visuals/bongkah/bongkah-back.png`
- `Image 31` → `visuals/bongkah/bongkah-left.png`
- `Image 32` → `visuals/bongkah/bongkah-right.png`
- `Image 33` → `visuals/ahli-sulur/ahli-sulur-back.png`
- `Image 34` → `visuals/ahli-sulur/ahli-sulur-left.png`
- `Image 35` → `visuals/ahli-sulur/ahli-sulur-right.png`
- `Image 36` → `visuals/berserker/berserker-back.png`
- `Image 37` → `visuals/berserker/berserker-left.png`
- `Image 38` → `visuals/berserker/berserker-right.png`
- `Image 39` → `visuals/komandan-karantina/komandan-karantina-back.png`
- `Image 40` → `visuals/komandan-karantina/komandan-karantina-left.png`
- `Image 41` → `visuals/komandan-karantina/komandan-karantina-right.png`
- `Image 42` → `visuals/induk-sulur/induk-sulur-back.png`
- `Image 43` → `visuals/induk-sulur/induk-sulur-left.png`
- `Image 44` → `visuals/induk-sulur/induk-sulur-right.png`

## Pesan Batch 3 (7 ikon item toko 512×512)

```text
Hasilkan 7 gambar, satu gambar per nomor, dengan urutan persis berikut.
Image 45: ransel kanvas hijau tua dengan lencana kompas emas. objek roblox, di tengah lingkaran, latar polos.
Image 46: senter taktis logam kuning-kelabu menyala sinar hijau lembut. objek roblox, di tengah lingkaran, latar polos.
Image 47: radio genggam hijau dengan antena kecil dan gelombang sinyal. objek roblox, di tengah lingkaran, latar polos.
Image 48: tiga jaket lapangan survei warna oranye hijau putih berjajar. objek roblox, di tengah lingkaran, latar polos.
Image 49: kotak medis kecil putih bertanda daun hijau dan perban. objek roblox, di tengah lingkaran, latar polos.
Image 50: suar tabung merah menyala asap oranye di kotak logam. objek roblox, di tengah lingkaran, latar polos.
Image 51: kantong kain kelabu berisi kristal berlian biru menyala. objek roblox, di tengah lingkaran, latar polos.
```

## Pemetaan Berkas Keluaran Batch 3

- `Image 45` → `visuals/shop/pass-tas-lapangan-ranger.png`
- `Image 46` → `visuals/shop/pass-senter-kabut-verdant.png`
- `Image 47` → `visuals/shop/pass-radioset-pencari-peti.png`
- `Image 48` → `visuals/shop/pass-kulit-kosmetik-penjaga.png`
- `Image 49` → `visuals/shop/prod-peti-darurat-penawar.png`
- `Image 50` → `visuals/shop/prod-suar-revive-lapangan.png`
- `Image 51` → `visuals/shop/prod-kantong-25-diamond.png`
