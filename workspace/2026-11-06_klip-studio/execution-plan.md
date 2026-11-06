# Klip Studio · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

## Phase 1 · Design
- [x] Dokumen desain produk (tab GDD), peta arsitektur, tampilan
- [x] Pilih teknologi ringan: Node tanpa framework, UI vanilla, FFmpeg bawaan npm, AI ONNX di CPU

## Phase 2 · Inti editor
- [x] Model proyek, satu antrean edit atomik, undo per aktor, lock, konflik, autosave
- [x] Op edit: import, add/set/move/trim/split/delete/cut_range/duplicate/freeze/detach/keyframe/subtitle/marker/settings
- [x] Renderer FFmpeg: transform, crop, keyframe, animasi, 28 transisi, filter, efek, chroma, mask, teks ASS, audio
- [x] Ekspor Asli/4K/2K/1080p/720p/480p/360p, MP4/HEVC/WebM/MOV/GIF/MP3/WAV/M4A, CPU/QSV/NVENC/AMF
- [x] Thumbnail, waveform, proxy 540p

## Phase 3 · UI
- [x] Preview kanvas + mode Akurat (frame FFmpeg)
- [x] Timeline multi-track (drag, trim, snap, zoom, marker, transisi, drop media)
- [x] Inspector per jenis klip + pengaturan proyek, panel kiri (media, audio, teks, efek, filter, transisi, AI, asisten, referensi)
- [x] Tema gelap / cerah / sistem, dialog ekspor, aktivitas & indikator "Claude sedang mengedit"

## Phase 4 · AI lokal & MCP
- [x] Subtitle otomatis Whisper + terjemahan (OPUS-MT/NLLB), deteksi bahasa, mode dua bahasa
- [x] Hapus hening, potong adegan, deteksi beat, asisten perintah
- [x] Referensi: analisis, pencocokan shot, mode isi kanvas, matriks warna, skor kemiripan
- [x] Server MCP (9 tool) terdaftar di `.mcp.json`

## Phase 5 · Verify
- [x] Tes otomatis `npm test` (render, ekspor, undo per aktor, lock, konflik, rollback, bahasa)
- [x] Uji UI di browser: semua panel & tab inspector, potong/undo/filter, tema cerah
- [x] Uji ekspor semua format & resolusi
- [ ] Uji tool MCP langsung dari sesi Claude baru (perlu restart sesi agar `klip-studio` termuat)
- [ ] Uji dengan video asli milik pengguna (4K panjang, ucapan bahasa Indonesia, referensi nyata)
