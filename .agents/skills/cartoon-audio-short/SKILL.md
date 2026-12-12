---
name: cartoon-audio-short
description: Membuat video kartun animasi vertikal 1080x1920 pendek lengkap dengan subtitle sinkron yang rapi. Menawarkan 10 ide, menulis naskah, lalu mengubah voiceover pengguna menjadi video MP4 jadi dengan musik dan efek suara (SFX) pada 50% level suara. Gunakan untuk segala permintaan video kartun pendek, YouTube Shorts/Reels/TikTok kartun, atau cerita animasi vertikal.
card-type: animation
---

# Kartun pendek: ide → naskah → voiceover → MP4 jadi

Tampilan: karakter kartun 2D datar berkepala kacang ("kartu" yang digambar di kanvas dengan garis tepi ungu plum) di dunia 3D penuh warna dengan garis tinta hitam, tekstur lukisan, depth-of-field, kamera yang meluncur mulus, serta subtitle sinkron bergaya kartun yang rapi dan mudah dibaca. Output berupa 1080x1920, 30 fps, dengan durasi persis sepanjang voiceover. Suara pengguna tidak diubah. Latar musik dan SFX disintesis dan berada pada **50% dari level suara**. Teruji pada "The Soldier Who Never Left" (19,7 detik, 8 shot).

## Aturan

* Cerita, karakter, dan shot selalu orisinal. Jangan pernah meniru video kreator lain shot demi shot. Tawarkan sudut pandang orisinal atas ide yang sama sebagai gantinya.

* Tidak ada tokoh nyata yang masih hidup sebagai karakter, serta tidak ada maskot atau logo merek.

* **Subtitle (takarir) aktif secara default** (kecuali pengguna meminta tanpa subtitle), disinkronkan persis dengan voiceover:

  * Pecah teks menjadi potongan singkat **3–6 kata** (maksimal 2 baris) agar nyaman dibaca cepat di format vertikal 9:16.

  * Gunakan tipografi sans-serif tebal yang bersih (mis. Inter Bold / DejaVu Sans Bold, \~54–60 px pada lebar 1080) dengan warna putih/krem hangat, garis tepi tinta gelap (`#16121c`) tebal, dan kotak pil gelap semi-transparan tipis agar tetap kontras di atas latar terang maupun gelap.

  * Sorot 1–2 kata kunci penting atau kata klimaks/twist dengan warna aksen yang cocok dengan suasana adegan (mis. kuning hangat `#ffd15c` atau merah aksen pada momen tegang).

  * Tempatkan di **zona aman bawah-tengah** (sekitar 76–82% tinggi layar, margin kiri-kanan minimal 80 px) agar tidak terpotong UI Shorts/Reels/TikTok dan tidak menutupi wajah karakter maupun teks diegetik.

  * Teks diegetik (pesan ukiran, papan tanda) tetap diperbolehkan dan harus terbaca dengan benar (tidak terbalik/cermin).

* Jangan pernah mengedit atau mengubah tempo suara. Gambar disesuaikan waktunya dengan suara, dan setiap reaksi visual muncul 0–3 frame sebelum katanya terucap.

* **Level audio:** latar musik berada di 50% dari level suara (−6 dB, gated RMS). SFX berada di 50% atau sedikit lebih rendah, dengan puncak (peak) dibatasi agar tidak ada hentakan suara yang menonjol di atas narasi. Selalu lakukan mixing dengan `mix.py`, jangan secara manual. Jangan gunakan ducking atau kompresi yang mengubah rasio ini; hanya satu linear gain ditambah peak limiter yang diterapkan pada keseluruhan mix.

* Selalu beri tahu perkembangan kepada pengguna dengan daftar tugas. Kirimkan lembar kontak gambar diam (stills contact sheet) sebelum proses render panjang dimulai.

## Tahap 1: Penerimaan awal (selalu pertama)

Jika file audio sudah dilampirkan, langsung lompat ke Tahap 4. Jika naskah juga diberikan, gunakan untuk pengaturan waktu (timing).
Jika belum, ajukan satu AskUserQuestion (atau teks biasa jika alat tersebut tidak tersedia): **"Dari mana Anda ingin memulai?"**

* **Voiceover sudah siap**: minta pengguna mengunggahnya, beserta teks naskahnya jika ada (naskah membuat timing jadi presisi). Lanjut ke Tahap 4 setelah diterima.

* **Sudah punya naskah, butuh voiceover**: rapikan naskah sesuai Tahap 3 jika perlu, berikan kembali beserta tips rekaman, minta unggahan audio, lalu lanjut ke Tahap 4.

* **Butuh ide video dan naskah**: lanjut ke Tahap 2.
  Tanyakan juga target durasi jika belum disebutkan. Default-nya adalah 20–30 detik; 45–60 detik diperbolehkan.

## Tahap 2: 10 ide video

Berikan tepat 10 ide dalam satu balasan, bernomor, dan minta pengguna membalas dengan nomor pilihan (atau "lagi"). Setiap ide memuat:

* **Judul** (5–8 kata, memancing rasa ingin tahu, mis. "Prajurit yang Tak Pernah Pergi").

* **Kalimat pembuka (Hook)**: kalimat lisan pertama, sebuah paradoks yang dinyatakan sebagai fakta ("Seorang pria menjual Menara Eiffel. Dua kali.").

* **Twist** dalam satu baris (akhir ironis yang menutup video).

* **Alasan bagus untuk dianimasikan**: 2–3 momen visual besar (runtuhnya sesuatu, pengungkapan, kejar-kejaran).

* **Fakta atau legenda**: nyatakan dengan jelas apakah ini sejarah terdokumentasi, kisah yang masih diperdebatkan, atau cerita rakyat.

Yang membuat sebuah ide "sempurna" untuk format ini:

* Satu cerita mengejutkan dengan sebab-akibat fisik yang bisa diperlihatkan.

* Karakter orang biasa yang jelas, taruhan yang terus meningkat, dan twist di kalimat terakhir.

* Latar yang bisa dibangun dari bentuk 3D sederhana ditambah kartu kartun (kota, jembatan, kapal, kastel, gurun, laboratorium, istana).

* Variasikan ke-10 ide di berbagai era dan tema: kuno, abad pertengahan, 1800-an, modern, sains, hewan, penemuan, bencana, hukum aneh, kebetulan beruntung.

* Untuk apa pun yang disajikan sebagai fakta, verifikasi fakta utamanya lewat pencarian web sebelum menawarkannya. Jangan sajikan legenda viral sebagai fakta. Jika pengguna tetap menginginkannya, bingkai dengan "menurut legenda".

* Tidak ada tokoh nyata yang masih hidup sebagai bahan olok-olok, tidak ada konten grafis, dan tidak ada muatan politik.

## Tahap 3: Naskah (setelah pengguna memilih)

Tulis narasinya saja (tanpa petunjuk adegan di dalam teks yang diucapkan), dengan kecepatan sekitar 3,7 kata/detik: 20 detik ≈ 75 kata, 30 detik ≈ 110 kata, 60 detik ≈ 220 kata. Formula:

1. **Hook** (kalimat 1, tanpa basa-basi): fakta yang absurd.

2. **Latar** dalam 1–2 baris: kapan, di mana, siapa, beserta satu detail konkret.

3. **Eskalasi**, 2–4 ketukan, masing-masing makin besar. Orang lain meragukan atau mengejek. Gunakan satu lelucon yang dibesar-besarkan.

4. **Misteri atau titik balik**: "Tapi saat..." / "Soalnya," memperkenalkan mekanisme sebenarnya, sering kali dengan analogi sehari-hari.

5. **Twist / klimaks**: singkat, ironis, dan menjadi kata-kata terakhir video.
   Gunakan bahasa lisan yang lugas dan natural, kalimat sekitar 8–15 kata, serta tulis angka dalam bentuk kata. Jangan pernah mendeskripsikan apa yang sudah dilihat penonton.

Lalu balas dengan:

* Naskah dalam blok yang mudah disalin, lengkap dengan jumlah kata dan estimasi durasi.

* Satu paragraf rencana visual (daftar shot yang akan dianimasikan).

* Tips rekaman: satu suara narator yang stabil dan hangat; format mp3 atau wav tidak masalah, beri jeda alami di akhir kalimat, dan ekspor tanpa musik. Jika pengguna ingin suara AI alih-alih merekam sendiri, ikuti aturan audio Mr. Mak (`minimax-audio` untuk suara narator/karakter, atau `elevenlabs-api` hanya jika pengguna meminta ElevenLabs).

* Ajakan: **"Unggah voiceover jika sudah siap dan saya akan membuatkan video lengkapnya."**
  Simpan teks naskah final. Teks ini menjadi acuan timing di Tahap 4, sehingga tidak diperlukan pengenalan suara (speech recognition). Jika pengguna merekam versi yang diubah, minta teks finalnya.

## Tahap 4: Bangun video (setelah voiceover diunggah)

Kerjakan semuanya dari sini tanpa berhenti. Bertanya hanya jika timing tidak bisa diselesaikan.

### 4.0 Ambil kit (atau Jalur Cadangan Otomatis Python + FFmpeg)

Periksa apakah folder `kit/` tersedia di `.agents/skills/cartoon-audio-short/kit/` (sudah disertakan di repo ini), bersama Node 22.6+ dan Playwright/Chromium.

* **Jika `kit/` + Node 22.6+ + Playwright tersedia**: perlakukan `kit/` sebagai read-only lalu jalankan `bash .agents/skills/cartoon-audio-short/kit/tools/setup.sh ~/shorts/<slug>` (di Windows bisa lewat Git Bash, atau jalankan langkah Python/FFmpeg di bawah) dan gunakan Chromium Playwright dengan `--use-angle=swiftshader --enable-unsafe-swiftshader --ignore-gpu-blocklist`.

* **Jalur Cadangan Otomatis (WAJIB jika `kit/`, Node 22.6+, Playwright, atau internet tidak tersedia)**: **JANGAN pernah berhenti atau menolak merender MP4.** Langsung bangun pipeline render mandiri menggunakan Python (`pycairo` atau `Pillow`, `opencv-python`, `numpy`, `scipy`) dan `ffmpeg` yang sudah terpasang di lingkungan eksekusi:

  * `engine.py`: kamera proyeksi 3D perspektif, objek 3D kotak/prisma/silinder dengan shading toon 2-langkah dan garis tinta hitam, tekstur lukisan/grain halus, kabut cakrawala, komposit DOF blur (OpenCV Gaussian blur pada lapisan latar), serta lapisan renderer subtitle bergaya kartun yang bersih dan kontras.

  * `characters.py`: kartu karakter kartun 2D datar berkepala kacang dengan garis tepi ungu plum (`#4c1d45`), bayangan kontak, kedipan mata, gerakan `idle`, ekspresi, kostum, dan properti.

  * `scenes.py` + `render.py`: fungsi murni `render_frame(f)` untuk setiap shot (termasuk overlay subtitle sinkron per frame), pembuat lembar kontak gambar diam (`sheet.jpg`), dan render paralel lintas inti CPU (`ProcessPoolExecutor`) dengan dukungan `RESUME=1`.

  * `audio.py` + `mix.py` + `finish.sh`: sintesis musik latar dan SFX di Python, penguncian level gated-RMS (`−6,0 dB` untuk musik, `≤ −6,0 dB` dan puncak `≤ 0,7×` suara untuk SFX, tanpa ducking/kompresi), normalisasi linear tunggal ke \~−14 LUFS + peak limiter −1 dBFS, encode H.264 CRF 17 + AAC, serta pemeriksaan QA frame hitam & rentang beku.

### 4.1 Timing & Pemetaan Subtitle

Jika `timing.py` tersedia, jalankan `python3 timing.py voice.mp3 script.txt --out work`.

* Jika `timing.py` atau whisper tidak tersedia, dekode `voice.mp3` lewat `ffmpeg` ke PCM float32 16 kHz mono di Python, hitung energi RMS per 20 ms (hop 10 ms), deteksi segmen ucapan di atas ambang `−38 dB` (gabungkan jeda `< 180 ms`), lalu selaraskan frasa naskah secara presisi ke stempel frame (`total frame = round(durasi × 30)`).

* Bagi setiap segmen ucapan menjadi entri subtitle singkat **3–6 kata** dengan rentang `(start_frame, end_frame)` yang akurat sesuai durasi suku kata, dan tandai kata kunci/twist yang perlu disorot warna aksen.

* Tanpa ASR dan tanpa naskah (dan jika transkrip tidak tersedia), minta naskahnya.

* Pastikan jeda shot jatuh di akhir kalimat dan reaksi visual muncul 0–3 frame sebelum katanya terucap.

### 4.2 Rencana shot (`work/PLAN.md` sebelum kode)

Buat satu baris per shot: frame, kata-kata, latar, pencahayaan, gerakan kamera, karakter/pose/ekspresi, efek, dan isyarat SFX.

* Frame 0 sudah langsung berupa gambar hook.

* Biasanya satu shot per frasa. Gabungkan frasa sangat pendek ke shot berikutnya.

* Ilustrasikan setiap kalimat secara harfiah. Properti yang membawa leluconnya.

* Variasikan ukuran shot: hook MCU → wide reveal → two-shot → insert close-up pada objek kunci → reaction close-up → gerakan lingkungan untuk klimaks.

* Gunakan pencahayaan untuk ritme cerita: siang untuk kondisi normal, keemasan untuk kemunduran atau drama, biru malam untuk penjelasan. Lompatan waktu mendapat kilatan putih 6 frame.

* Kalimat twist mendapat sting (musik berhenti, hentakan nada rendah, push-in dengan roll). Klimaks fisik pada shot terakhir mendarat tepat di kata terakhir.

### 4.3 Dunia (`web/main.js` atau `engine.py` + `scenes.py`)

* Bangun dunia dari bentuk 3D sederhana penuh warna dengan shading toon 2-langkah, garis tinta hitam, tekstur lukisan, dan kabut cakrawala.

* Latar belakang: perbukitan, gunung bersalju, pepohonan, bangunan jauh, awan lukisan, serta elemen dinamis berporos (runtuhan, benda jatuh, pintu, mata bor, proyektor).

* Teks diegetik harus selalu terbaca benar (tidak terbalik/mirrored).

### 4.4 Karakter (`web/roman.js` → `web/toon.js` atau `characters.py`)

* Karakter digambar sebagai kartu 2D datar berkepala kacang dengan garis tepi ungu plum (`#4c1d45`), bayangan kontak di lantai, beragam kostum/topi/properti, pose lengan ekspresif, dan wajah yang hidup.

* Pastikan bagian wajah, teks diegetik, dan zona subtitle (76–82% tinggi layar) tidak saling menutupi.

### 4.5 Gerakan: mulus dan hidup (`web/motion.js` atau `engine.py`)

* **Kamera**: luncuran smootherstep, `easeOut` untuk pengungkapan dan whip, lintasan melengkung, kemiringan (roll) 3–5° untuk drama, dan guncangan flip-shake 7 frame untuk benturan. Setiap jeda tetap merayap pelan agar tidak ada rentang statis ≥0,4 detik.

* **Kontinuitas**: utamakan gerakan berkelanjutan; hard cut hanya untuk perpindahan tempat atau waktu (dengan kilatan putih 6 frame bila perlu).

* **Karakter tidak pernah membeku**: terapkan `idle(f, seed)`, kedipan berkala, dan anggukan/gelengan kepala.

* **Lensa**: DOF blur pada close-up dan medium, fokus pada karakter; wide shot tetap tajam.

### 4.6 Cek tampilan (sebelum render penuh)

Render gambar diam (stills) di tengah tiap shot ditambah transisi dan aksi utama, lalu susun menjadi lembar kontak (`stills/sheet_a.jpg`). Periksa secara visual dan perbaiki jika ada:

* Objek/pagar/gulungan yang menutupi wajah karakter.

* Teks diegetik atau subtitle terbalik, terpotong tepi bingkai 9:16, kurang kontras, atau menabrak wajah karakter.

* Panel/elemen shot berikutnya yang bocor masuk sebelum pan dimulai.
  Sertakan lembar kontak bersama hasil akhir (atau kirimkan sebelum render penuh).

### 4.7 Suara (`audio.py` → stems → `mix.py`)

Tulis tabel cue untuk cerita. `audio.py` hanya menghasilkan stems (`music.wav`, `sfx.wav`).

* Musik: loop singkat bergaya mars/misteri (kick/snare, bas petik, brass/pad). Berhenti di kalimat twist, lalu drone rendah berlanjut.

* SFX pada kejadian (dalam frame/30): whoosh, thunk, rumble, gesekan, ting, sting twist, derit, gelembung, bel, proyektor, dll.

* Lakukan mixing dengan `mix.py`: musik tepat pada 50% dari gated RMS suara (−6,0 dB) dan SFX pada 50% atau di bawahnya dengan puncak dibatasi 0,7× puncak suara. Pastikan output mencetak level terukur sebelum lanjut ke encoding.

### 4.8 Render + penyelesaian

* Render seluruh frame `0` sampai `N-1` beserta overlay subtitle sinkron (dukungan `RESUME=1` agar tahan gangguan).

* Jalankan `finish.sh`: terapkan satu linear gain ke sekitar −14 LUFS ditambah peak limiter −1 dBFS, encode H.264 CRF 17 + AAC (`yuv420p`, `+faststart`), lalu jalankan QA `blackdetect`, `freezedetect` (perbaiki jika ada rentang beku ≥0,4 detik atau frame hitam), dan cek loudness akhir.

* Tampilkan MP4 final (dan lembar kontak) kepada pengguna disertai ringkasan singkat, lalu tawarkan versi tanpa subtitle, penyesuaian, atau ide berikutnya dari daftar.