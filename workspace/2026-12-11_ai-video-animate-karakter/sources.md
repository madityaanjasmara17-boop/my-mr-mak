# AI Video Animate Karakter · Sources

Every link, file or book that was read, and what it gave. One row per source.

| Source | What it is | What it gave | Checked |
| --- | --- | --- | --- |
| `.simpan/elaina.jpg` | Foto karakter utama dari pengguna (768×1376) | Referensi penuh tubuh karakter Elaina berlatar putih untuk `reference_images` | Ya |
| `C:\Users\Admin\Downloads\animasi_tari_remaja_blocking.mp4` | Video referensi gerakan dari pengguna (1280×720, 30 fps, 16 dtk + audio) | Gerakan tarian blocking 3D + trek audio asli untuk uji end-to-end | Ya |
| `https://huggingface.co/Wan-AI/Wan2.1-VACE-1.3B-diffusers` | Model Wan2.1-VACE-1.3B format diffusers (Apache-2.0) | Pipeline all-in-one R2V + kontrol pose/depth + sambung video panjang yang muat di T4 (~5 GB VRAM) | Ya |
| `https://github.com/ali-vilab/VACE` | Repo resmi Alibaba VACE (`composition.py`, `pose.py`, `depth.py`, `UserGuide.md`) | Formula resmi `extension + control` (`mask=0` ekor + `mask=255` kontrol) dan spesifikasi DWPose/DepthV2 | Ya |
| `https://huggingface.co/Kijai/WanVideo_comfy` | Koleksi LoRA akselerasi Wan (`Wan2_1_self_forcing_dmd_1_3B_lora_rank_32_fp16.safetensors`, Apache-2.0) | LoRA 4–6 langkah tanpa CFG (~15× lebih cepat di Colab T4) | Ya |
| `https://huggingface.co/ali-vilab/VACE-Annotators` | Bobot resmi DWPose (`yolox_l.onnx`, `dw-ll_ucoco_384.onnx`) | Detektor pose tubuh, tangan, wajah sesuai distribusi latih VACE | Ya |
| `https://huggingface.co/depth-anything/Depth-Anything-V2-Small-hf` | Depth Anything V2 Small (Apache-2.0) | Sinyal depth/siluet padat untuk karakter blocking/non-manusia | Ya |
| `https://huggingface.co/Wan-AI/Wan2.2-Animate-2-14B-Distilled-Diffusers` | Kandidat pembanding 14B (Apache-2.0) | Diverifikasi butuh `flex_attention` + `torch.compile` (SM ≥ 8.0) & >30 GB bf16, tidak cocok T4 gratis | Ya |
| `tools/colab/ai-video/ai-video.ipynb` | Notebook T4 sebelumnya di workspace ini | Pola terbukti: subprocess UMT5 8-bit, uninstall `torchao`, LAB color-match & seam-smoothing antar-klip | Ya |
