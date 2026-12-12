# AI Video Animate Karakter · Notes

## Request
Pengguna meminta AI video di Google Colab yang pasti berjalan di sana, memakai model paling konsisten, terbaik, tetapi generatenya tetap cepat, dengan sistem generate video panjang (dengan cara apa pun), dan wajib mengetes karakter utama `.simpan/elaina.jpg` agar bergerak mengikuti video referensi `C:\Users\Admin\Downloads\animasi_tari_remaja_blocking.mp4`.

## What was found
- **Runtime Google Colab pengguna:** Colab Free **Tesla T4 (14.6 GB VRAM usable, SM 7.5)**, **RAM 12.7 GB**, **Disk bebas 112.5 GB**, PyTorch 2.14.1+cu130.
- **Karakter utama (`elaina.jpg`):** 768×1376 RGB, full-body anime girl (rambut perak panjang, pita hitam-merah, mata merah, jubah penyihir hitam dengan tepi emas dan bagian dalam merah, sweter rajut putih + pita hitam, rok lipit merah, sepatu bot hitam-merah bersayap, latar putih bersih).
- **Video referensi (`animasi_tari_remaja_blocking.mp4`):** 1280×720, 30 fps, 480 frame, durasi 16,0 detik, memiliki trek audio; menampilkan karakter blocking 3D menari di panggung neon gelap dengan variasi jarak kamera (full body & medium zoom).
- **Perbandingan kandidat model open-source untuk Colab T4:**
  - `Wan-Animate-2-14B-Distilled` (Apache-2.0): membutuhkan `flex_attention` + `torch.compile` (SM ≥ 8.0) dan bobot 14B (~32 GB bf16 / ~10.4 GB GGUF Q4) + KV cache → OOM/gagal di T4 SM 7.5 dengan RAM 12.7 GB.
  - `Wan2.2-Animate-14B` GGUF Q4 (Apache-2.0): 10.5–11.5 GB bobot saja di atas RAM 12.7 GB, offload sangat lambat (~20–40 menit per klip 3–5 detik → berjam-jam untuk 16 detik).
  - `Wan2.2-Fun-5B-Control` (Apache-2.0): 10 GB transformer + belum ada LoRA 4-step resmi untuk 5B-Control → terlalu lambat di T4.
  - **`Wan2.1-VACE-1.3B` + LoRA `Self-Forcing DMD 1.3B` (4–6 langkah) + DWPose / Depth Anything V2 (Apache-2.0):** muat penuh di VRAM T4 (~5 GB), 0 swap, ~2–2.5 menit per klip 5 detik, mendukung secara native `reference_images` (kunci karakter) + `video` (kontrol gerak pose/depth) + `mask` (sambung ekor antar-segmen untuk video panjang tanpa batas durasi).

## Decisions
- Memilih **Wan2.1-VACE-1.3B** (`Wan-AI/Wan2.1-VACE-1.3B-diffusers`) + LoRA **Self-Forcing DMD 1.3B** (`Kijai/WanVideo_comfy`) + **DWPose** (`ali-vilab/VACE-Annotators`) + **Depth Anything V2 Small** (`depth-anything/Depth-Anything-V2-Small-hf`), seluruhnya berlisensi **Apache-2.0**.
- Menjalankan UMT5-XXL 8-bit text encoder pada proses Python terpisah agar VRAM 100% bebas untuk diffusion & VAE.
- Membangun mesin video panjang: pemecahan otomatis video referensi menjadi segmen 81 frame bertumpang-tindih (overlap terkalibrasi dengan VAE temporal Wan 4×), kunci `reference_images` karakter di setiap segmen, `mask=0` pada ekor klip sebelumnya + `mask=255` pada sinyal kontrol gerak di sisa segmen, LAB color-matching + smoothing sambungan, checkpoint/resume per segmen di disk, opsi perpanjangan durasi target (loop/ping-pong/multi-video), dan muxing audio asli.
- Menyimpan notebook di `tools/colab/ai-video-animate/ai-video-animate.ipynb` (tidak menimpa `tools/colab/ai-video/`).

## Open questions
- Bandingkan secara visual di Colab hasil ekstraksi gerak **DWPose** vs **Depth Anything V2** pada `animasi_tari_remaja_blocking.mp4` (karena karakter blocking 3D berbentuk kotak) untuk memilih mode default terbaik.
