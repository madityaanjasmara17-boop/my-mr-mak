# Klip Studio

Editor video lokal di browser (gaya CapCut) untuk dipakai sendiri. Semua jalan di komputer
ini: FFmpeg untuk render/ekspor, Whisper + penerjemah (ONNX, CPU) untuk subtitle, dan server
MCP supaya Claude bisa mengedit langsung.

## Menjalankan

```bash
cd projects/klip-studio
npm install        # sekali saja (FFmpeg ikut terpasang)
npm start          # buka http://127.0.0.1:5177
```

Atau klik ikon **Klip Studio** di Desktop (atau `Start Klip Studio.cmd`). Data proyek, cache, model AI dan hasil ekspor ada di
`data/` (tidak masuk git).

## Fitur

- **Timeline multi-track**: video/overlay (picture-in-picture), audio, teks/subtitle; seret
  pindah antar track, trim, snap/magnet, zoom, marker, mute/sembunyikan/kunci track, thumbnail
  dan waveform, klik kanan untuk menu.
- **Edit**: potong, hapus (± rapatkan), duplikat, bekukan frame, putar terbalik, kecepatan
  0,1–16x (pitch tetap), loop, pisahkan audio, crop, flip, rotasi, skala, posisi, opasitas,
  **keyframe** (posisi, skala, rotasi, opasitas, volume), latar blur, klip warna.
- **Warna**: 16 filter + intensitas, kecerahan, kontras, saturasi, suhu, hue, gamma, tajam,
  vignette, blur, grain, dan matriks warna hasil pencocokan referensi.
- **Efek**: blur, glitch, goyang, pixelate, cermin, RGB split, grain, vignette, flash, denyut,
  hitam-putih, negatif, sketsa, poster; **chroma key**; **mask** lingkaran/persegi/linear.
- **Animasi** masuk/keluar (fade, zoom, slide, spin, bounce, pop) dan **28 transisi**.
- **Teks**: font Windows, ukuran, warna, tepi, bayangan, kotak latar, jarak huruf, preset gaya,
  animasi teks (pop, slide, mesin ketik, karaoke kata-per-kata), impor/ekspor `.srt`.
- **Audio**: volume, fade, pengubah suara (chipmunk, deep, robot, echo, reverb, telepon,
  megafon), pitch, kurangi noise, normalisasi, deteksi beat.
- **Kanvas**: rasio Asli/16:9/9:16/1:1/4:3/3:4/4:5/21:9/2.35:1, FPS 24–60, warna latar.
- **Ekspor**: Asli, 4K, 2K, 1080p, 720p, 480p, 360p · MP4 H.264, HEVC, WebM VP9, MOV ProRes,
  GIF, MP3/WAV/M4A · kualitas, bitrate, encoder CPU / Intel QSV / NVENC / AMF.
- **Contoh bergerak**: setiap transisi, animasi, efek, filter dan animasi teks di panel memutar contoh asli yang dirender mesin ekspor.
- **Tampilan** gelap, cerah, atau ikuti sistem. Undo/redo, pintasan keyboard, autosave.

Preview di browser dibuat cepat; centang **Akurat** untuk melihat frame persis seperti hasil
ekspor (dirender FFmpeg).

## AI lokal (ringan, tanpa internet setelah model terunduh)

| Fitur | Cara kerja |
| --- | --- |
| Subtitle otomatis | Whisper (tiny/base/small) membaca audio campuran timeline, waktu per kata, kalimat dipotong rapi |
| Terjemahan otomatis / dua bahasa | OPUS-MT per pasangan bahasa, cadangan NLLB-200 (28 bahasa di UI) |
| Hapus hening, potong per adegan, beat | Analisis FFmpeg |
| Tiru referensi | Potongan adegan, durasi shot, rasio, fps, fade, beat; tiap shot dicocokkan ke momen yang sama di footage-mu (sidik jari frame) lalu warna disamakan dengan matriks RGB; skor kemiripan |
| Hapus latar | RMBG-1.4: foto → PNG transparan (±5 dtk), video → WebM transparan (masker per frame; Cepat/Halus/Terbaik) |
| Asisten | Kalimat bebas Indonesia/Inggris dipahami dengan model makna multibahasa kecil (multilingual-e5-small, ±50 ms), menampilkan proses berpikirnya, bisa beberapa langkah ("… lalu …"), dan bertanya balik bila ragu |

Uji nyata: audio 16 dtk → subtitle + terjemahan dalam ~13 dtk di CPU (model sudah terunduh).
Referensi buatan dari footage yang sama → potongan 100%, skor gaya 97,9%, SSIM piksel ~92%.

**Batas yang jujur:** kemiripan ~99% hanya mungkin bila footage-nya sama dengan yang dipakai
referensi. Dengan footage berbeda, yang bisa ditiru adalah struktur & gaya (potongan, durasi,
rasio, warna, transisi, teks). Teks/stiker di dalam video referensi tidak dibaca otomatis;
Claude menambahkannya lewat MCP setelah melihat contact sheet.

## MCP untuk Claude

Terdaftar di `.mcp.json` workspace sebagai `klip-studio` (server app ikut dijalankan otomatis).

| Tool | Guna |
| --- | --- |
| `klip_state` | Ringkasan proyek hemat token (hanya field non-default) |
| `klip_edit` | Op edit atomik (`klip_help` topic `ops` / `fields`) |
| `klip_frame` | Lihat frame akurat di waktu tertentu |
| `klip_export` | Ekspor resolusi/format apa pun |
| `klip_ai` | subtitles, translate, silence, scenes, beats, analyze_ref, apply_ref, compare_ref |
| `klip_view`, `klip_jobs`, `klip_project`, `klip_help` | gambar lokal, job, proyek, referensi |

## Tanpa bentrok

Semua edit (kamu di UI, Claude lewat MCP, AI lokal) lewat **satu antrean** di server, satu batch
pada satu waktu dan atomik (gagal = dibatalkan seluruhnya). Job AI lokal **mengunci** track yang
sedang ia isi; aktor lain mendapat pesan "terkunci" untuk item itu saja dan tetap bisa mengedit
yang lain. Edit dengan `baseRev` lama yang menimpa perubahan aktor lain ditolak sebagai
**konflik**. **Undo per aktor**: undo-mu tidak membatalkan pekerjaan Claude, dan sebaliknya. AI
berat jalan di proses terpisah, satu job sekali jalan, jadi editor tetap lancar.

## Tes

```bash
npm test
```
